#!/bin/bash
# P4 창 모드 게이트 실행(P4-I2 — "창 실행 대기": 화면이 잠긴 동안 만들고, 화면 잠금이 풀린 기계에서 사람이(Queen) 그대로 한 번 돌린다).
# 하는 일:
#   1) 화면 잠금 확인(macOS `ioreg -n Root -d1` CGSSessionScreenIsLocked) — 잠겨 있으면 돌리지 않고 끝(종료 3: 창 실행 대기 그대로)
#   2) 커밋된 깨끗한 트리 확인(G1 — 게이트 실행 조건) — 아니면 끝(종료 4)
#   3) `tools/ci/run_ci.sh --phase 4 --windowed --w2` 한 번(C0~C10 + W1 창 suite + W2 화면 순회·기준 그림 후보) → build/ci/<run_id>/
#   4) 시연 그림 모으기: W1 창 suite의 SCN-04 창 짝 시험(tests/ui/test_w1_playthrough_windowed.gd)이 남긴 build/evidence/P4/demo/<UTC>/shots/*.png
#      (첫 실행 → 오프닝 → 허브 첫 진입 → s01 보상 → 미션마다 허브 변화 → 다음 섬 카드 → 끝 월드맵)를 build/evidence/P4/demo/gate_<run_id>/로 복사
#   5) 요약 줄: run_id · CI_VERDICT · W1 단계 시간(초 — 단계 6 타임아웃 개정 자료, 지금 한도 W1 1200 s) · C6 시간 · 그림 수
# 사용: tools/development/run_windowed_gate.sh [--allow-dirty]   (--allow-dirty = 2) 건너뜀 — 연습용, 게이트 증거로 쓰지 않는다)
# 그림은 사람이 직접 열어 본다(W2 후보·시연 그림 = 사람 확인 대기 — Queen D-079 D-Q2).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
ALLOW_DIRTY=0
[ "${1:-}" = "--allow-dirty" ] && ALLOW_DIRTY=1
if command -v ioreg > /dev/null 2>&1; then
  if ioreg -n Root -d1 | grep -q '"CGSSessionScreenIsLocked"=Yes'; then
    echo "WINDOWED_GATE RESULT: WAITING reason=screen_locked (창 실행 대기 — 화면 잠금을 풀고 다시)"
    exit 3
  fi
fi
if [ "$ALLOW_DIRTY" = "0" ] && [ -n "$(git -C "$REPO" status --porcelain --untracked-files=no)" ]; then
  echo "WINDOWED_GATE RESULT: WAITING reason=dirty_tree (커밋된 깨끗한 트리에서만 — G1)"
  exit 4
fi
STAMP_BEFORE="$(date -u +%Y%m%dT%H%M%S)"
cd "$REPO" || exit 2
"$REPO/tools/ci/run_ci.sh" --phase 4 --windowed --w2 | tee "$REPO/build/windowed_gate_last.log"
CODE=${PIPESTATUS[0]}
RUN_DIR="$(ls -1dt "$REPO"/build/ci/*/ 2>/dev/null | head -1)"
RUN_ID="$(basename "${RUN_DIR%/}")"
DEMO_SRC="$(ls -1dt "$REPO"/build/evidence/P4/demo/*T*/ 2>/dev/null | head -1)"
DEMO_DST="$REPO/build/evidence/P4/demo/gate_$RUN_ID"
SHOTS=0
if [ -n "$DEMO_SRC" ] && [ -d "$DEMO_SRC/shots" ]; then
  mkdir -p "$DEMO_DST"
  cp -R "$DEMO_SRC"/. "$DEMO_DST"/
  SHOTS=$(ls -1 "$DEMO_DST/shots" 2>/dev/null | wc -l | tr -d ' ')
fi
python3 -I - "$RUN_DIR" "$RUN_ID" "$SHOTS" "$STAMP_BEFORE" <<'PY'
import json, os, sys
run_dir, run_id, shots, since = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
def secs(stage):
    try:
        run = json.load(open(os.path.join(run_dir, "run.json")))
    except Exception:
        return "?"
    for s in run.get("stages", []):
        if s.get("id") == stage:
            return "%.1f" % (s.get("duration_ms", 0) / 1000.0)
    return "?"
verdict = "?"
try:
    verdict = json.load(open(os.path.join(run_dir, "verdict.json"))).get("result", "?")
except Exception:
    pass
print("WINDOWED_GATE RESULT: %s run_id=%s W1_s=%s C6_s=%s W2_s=%s demo_shots=%s (W1 한도 1200 s — 넘으면 단계 6 개정 자료)" % (
    verdict, run_id, secs("W1"), secs("C6"), secs("W2"), shots))
PY
exit "$CODE"
