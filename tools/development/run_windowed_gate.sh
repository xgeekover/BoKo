#!/bin/bash
# 창 모드 게이트 실행(P4-I2 처음 · P5-T `--phase` 인수 — "창 실행 대기": 화면이 잠긴 동안 만들고, 화면 잠금이 풀린 기계에서 사람이(Queen) 그대로 한 번 돌린다).
# 하는 일:
#   1) 화면 잠금 확인(macOS `ioreg -n Root -d1` CGSSessionScreenIsLocked) — 잠겨 있으면 돌리지 않고 끝(종료 3: 창 실행 대기 그대로)
#   1b) (P6-T — Q-PA-7 · D-108) 주 모니터 크기 확인: macOS `system_profiler -json SPDisplaysDataType`의 주 모니터(`spdisplays_main`)
#      논리 크기(= 시스템 설정 "UI Looks like" `_spdisplays_resolution`, 없으면 화소 `_spdisplays_pixels`)가 2560×1440 미만이면 돌리지 않고 끝
#      (종료 5: `WAITING reason=display_too_small` — W2가 2560×1080·1920×1200 창을 찍는데 작은 주 모니터에서는 macOS가 창을 줄여
#      ~2시간 실행이 끝에서 W2 size_mismatch 하나로 버려진다. D-101 · D-108 1회차). 크기를 못 읽으면 `display_unknown`(종료 5). macOS 밖은 건너뜀(P8).
#      논리 크기로 재는 까닭: 통과가 확인된 것은 배율 1 모니터 2560×1440(D-108 2회차)뿐 — 배율 2(Retina) 화면의 화소 기준 통과는 확인 안 됨, 보수적으로.
#   2) 커밋된 깨끗한 트리 확인(G1 — 게이트 실행 조건) — 아니면 끝(종료 4)
#   3) `tools/ci/run_ci.sh --phase <N> --windowed --w2` 한 번(C0~C10 + W1 창 suite + W2 화면 순회·기준 그림 후보) → build/ci/<run_id>/
#      (P5-T: N = --phase 인수, 기본 4. N ≥ 5면 `--rehearsal`도 — G-3 플러그 리허설 단계 PR, 그리고 CI가 CU 단계(G-1·G-1′ 목록)를 스스로 돈다)
#   4) 시연 그림 모으기: W1 창 suite의 SCN-04 창 짝 시험(tests/ui/test_w1_playthrough_windowed.gd)이 남긴 build/evidence/P4/demo/<UTC>/shots/*.png
#      (첫 실행 → 오프닝 → 허브 첫 진입 → s01 보상 → 미션마다 허브 변화 → 다음 섬 카드 → 끝 월드맵)를 build/evidence/P4/demo/gate_<run_id>/로 복사
#   5) 요약 줄: run_id · CI_VERDICT · W1 단계 시간(초 — 타임아웃 개정 자료, 지금 한도 W1 3000 s — tools/ci/ci_pipeline.py TIMEOUTS에서 읽어 적는다) · C6 시간 · 그림 수
# 사용: tools/development/run_windowed_gate.sh [--phase N] [--allow-dirty] [--preflight]
#   --allow-dirty = 2) 건너뜀 — 연습용, 게이트 증거로 쓰지 않는다
#   --preflight   = 1) · 1b) · 2) 확인만 하고 끝(`WINDOWED_GATE RESULT: READY …` 종료 0 — 2시간 실행 전에 조건만 본다)
#   시험용 환경 변수 BOKO_DISPLAY_PROFILE_JSON=<파일>: 1b)가 system_profiler 대신 이 JSON(같은 꼴)을 읽는다(검사 자체 시험용 — 게이트 실행에 쓰지 않는다).
# 그림은 사람이 직접 열어 본다(W2 후보·시연 그림 = 사람 확인 대기 — Queen D-079 D-Q2).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
ALLOW_DIRTY=0
PHASE=4
PREFLIGHT=0
NEED_W=2560; NEED_H=1440
while [ $# -gt 0 ]; do
  case "$1" in
    --allow-dirty) ALLOW_DIRTY=1; shift ;;
    --phase) PHASE="$2"; shift 2 ;;
    --preflight) PREFLIGHT=1; shift ;;
    *) echo "usage: run_windowed_gate.sh [--phase N] [--allow-dirty] [--preflight]" >&2; exit 2 ;;
  esac
done
case "$PHASE" in ''|*[!0-9]*) echo "usage: --phase takes a number" >&2; exit 2 ;; esac
EXTRA=()
[ "$PHASE" -ge 5 ] && EXTRA=(--rehearsal)
if command -v ioreg > /dev/null 2>&1; then
  if ioreg -n Root -d1 | grep -q '"CGSSessionScreenIsLocked"=Yes'; then
    echo "WINDOWED_GATE RESULT: WAITING reason=screen_locked (창 실행 대기 — 화면 잠금을 풀고 다시)"
    exit 3
  fi
fi
DISPLAY_NOTE="display=skipped(not macOS)"
if [ "$(uname)" = "Darwin" ]; then
  # 1b) 주 모니터 논리 크기 — 한 줄 "<W> <H> <근거>" 또는 "? ? <까닭>"
  if [ -n "${BOKO_DISPLAY_PROFILE_JSON:-}" ]; then
    PROFILE="$(cat "$BOKO_DISPLAY_PROFILE_JSON" 2>/dev/null)"; PROFILE_SRC="file"
  else
    PROFILE="$(system_profiler -json SPDisplaysDataType 2>/dev/null)"; PROFILE_SRC="system_profiler"
  fi
  MAIN="$(printf '%s' "$PROFILE" | python3 -I -c '
import json, re, sys
def wh(text):
    m = re.match(r"\s*(\d+)\s*x\s*(\d+)", text or "")
    return (int(m.group(1)), int(m.group(2))) if m else None
try:
    gpus = json.load(sys.stdin).get("SPDisplaysDataType", [])
except Exception:
    print("? ? unreadable_profile"); sys.exit(0)
mains = [d for g in gpus for d in g.get("spdisplays_ndrvs", []) if d.get("spdisplays_main") == "spdisplays_yes"]
if len(mains) != 1:
    print("? ? main_displays=%d" % len(mains)); sys.exit(0)
size = wh(mains[0].get("_spdisplays_resolution")) or wh(mains[0].get("_spdisplays_pixels"))
print("%d %d looks_like" % size if size else "? ? no_size")
')"
  MAIN_W="${MAIN%% *}"; REST="${MAIN#* }"; MAIN_H="${REST%% *}"
  case "$MAIN_W$MAIN_H" in
    ''|*[!0-9]*)
      echo "WINDOWED_GATE RESULT: WAITING reason=display_unknown source=$PROFILE_SRC detail=${MAIN##* } need=${NEED_W}x${NEED_H} (창 실행 대기 — 주 모니터 크기를 못 읽음: 모니터가 켜진 macOS 세션에서 다시)"
      exit 5 ;;
  esac
  if [ "$MAIN_W" -lt "$NEED_W" ] || [ "$MAIN_H" -lt "$NEED_H" ]; then
    echo "WINDOWED_GATE RESULT: WAITING reason=display_too_small main=${MAIN_W}x${MAIN_H} need=${NEED_W}x${NEED_H} source=$PROFILE_SRC (창 실행 대기 — 주 모니터를 ${NEED_W}×${NEED_H} 이상으로: 작으면 W2 큰 창이 줄어 size_mismatch, D-108)"
    exit 5
  fi
  DISPLAY_NOTE="display=${MAIN_W}x${MAIN_H}>=${NEED_W}x${NEED_H}(source=$PROFILE_SRC)"
fi
echo "WINDOWED_GATE CHECK $DISPLAY_NOTE"
if [ "$ALLOW_DIRTY" = "0" ] && [ -n "$(git -C "$REPO" status --porcelain --untracked-files=no)" ]; then
  echo "WINDOWED_GATE RESULT: WAITING reason=dirty_tree (커밋된 깨끗한 트리에서만 — G1)"
  exit 4
fi
if [ "$PREFLIGHT" = "1" ]; then
  echo "WINDOWED_GATE RESULT: READY phase=$PHASE $DISPLAY_NOTE (잠금 풀림 · 모니터 · 트리 확인만 — --preflight, 실행 안 함)"
  exit 0
fi
STAMP_BEFORE="$(date -u +%Y%m%dT%H%M%S)"
cd "$REPO" || exit 2
"$REPO/tools/ci/run_ci.sh" --phase "$PHASE" --windowed --w2 ${EXTRA[@]+"${EXTRA[@]}"} | tee "$REPO/build/windowed_gate_last.log"
CODE=${PIPESTATUS[0]}
RUN_DIR="$(ls -1dt "$REPO"/build/ci/*/ 2>/dev/null | head -1)"
RUN_ID="$(basename "${RUN_DIR%/}")"
DEMO_SRC="$(ls -1dt "$REPO"/build/evidence/P*/demo/*T*/ 2>/dev/null | head -1)"
DEMO_DST="$REPO/build/evidence/P$PHASE/demo/gate_$RUN_ID"
SHOTS=0
if [ -n "$DEMO_SRC" ] && [ -d "$DEMO_SRC/shots" ]; then
  mkdir -p "$DEMO_DST"
  cp -R "$DEMO_SRC"/. "$DEMO_DST"/
  SHOTS=$(ls -1 "$DEMO_DST/shots" 2>/dev/null | wc -l | tr -d ' ')
fi
python3 -I - "$RUN_DIR" "$RUN_ID" "$SHOTS" "$STAMP_BEFORE" "$PHASE" "$REPO/tools/ci/ci_pipeline.py" <<'PY'
import json, os, re, sys
run_dir, run_id, shots, since, phase, pipeline = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6]
def w1_limit():   # 한도는 CI 파이프라인 TIMEOUTS가 정본 — 안내문이 숫자를 따로 들고 있으면 어긋난다(조사 Q-PA-7: 2900 vs 3000)
    try:
        m = re.search(r'"W1":\s*(\d+)', open(pipeline, encoding="utf-8").read())
        return m.group(1) if m else "?"
    except Exception:
        return "?"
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
print("WINDOWED_GATE RESULT: %s phase=%s run_id=%s W1_s=%s C6_s=%s W2_s=%s PR_s=%s demo_shots=%s (W1 한도 %s s — 실측 × 5가 넘으면 개정)" % (
    verdict, phase, run_id, secs("W1"), secs("C6"), secs("W2"), secs("PR"), shots, w1_limit()))
PY
exit "$CODE"
