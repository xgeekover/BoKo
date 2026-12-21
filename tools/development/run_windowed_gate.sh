#!/bin/bash
# 창 모드 게이트 실행(P4-I2 처음 · P5-T `--phase` 인수 — "창 실행 대기": 화면이 잠긴 동안 만들고, 화면 잠금이 풀린 기계에서 사람이(Queen) 그대로 한 번 돌린다).
# 하는 일:
#   0) (P7-T — 조사 PA E-4 ① · PLAN 위험 R-11) 다른 Godot · CI 프로세스 0 확인: 이 스크립트 자신 · 조상(부른 셸 · caffeinate 등) · 자손을 뺀
#      프로세스 가운데 ① 실행 파일 이름(`ps -o comm`의 마지막 조각)이 godot* · boko*(대소문자 무시 — 벤치 런처 MC-1과 같은 꼴, 명령줄은 보지 않음:
#      저장소 경로 …/Boko/…가 든 셸을 세지 않게 — N-D13) ② 셸 · 파이썬 · perl이 실행 중인 스크립트 파일 이름이 CI · 벤치 스크립트
#      (run_ci.sh · ci_pipeline.py · run_tests.sh · run_windowed_gate.sh · run_matrix.sh · run_bench.sh · run_scn06_repeat.sh · selftest_live.*)
#      인 것이 하나라도 있으면 돌리지 않고 끝(종료 6: `WAITING reason=other_godot` — 다른 작업 트리 CI · 열린 편집기가 W1 · UX-A08 시간을 흔든다,
#      E-4: 튄 값 10개 중 7개가 동시 CI). 프로세스 목록을 못 읽으면 `WAITING reason=others_unknown`(종료 6). `--preflight`와 게이트 시작이 같은 검사다.
#      첫 확인으로 둔 까닭: 화면 잠금과 무관하게 판별되게(검사 자체 시험이 잠긴 화면에서도 돈다 — tests/unit/tools/test_ci_tools_p7.gd).
#   1) 화면 잠금 확인(macOS `ioreg -n Root -d1` CGSSessionScreenIsLocked) — 잠겨 있으면 돌리지 않고 끝(종료 3: 창 실행 대기 그대로)
#   1b) (P6-T — Q-PA-7 · D-108 · P7-T2 — Q-I2-3 · D-155) 모니터 = 게이트 조건 **단일 2560×1440**인지 확인: macOS `system_profiler -json SPDisplaysDataType`의
#      켜진 모니터 수(`spdisplays_online`이 no가 아닌 것)와 주 모니터(`spdisplays_main`) 논리 크기(= 시스템 설정 "UI Looks like" `_spdisplays_resolution`,
#      없으면 화소 `_spdisplays_pixels`)가 **모니터 하나 · 정확히 2560×1440**이 아니면 돌리지 않고 끝(종료 5: `WAITING reason=monitor main=<W>x<H>
#      displays=<n> need=single 2560x1440` — 실패가 아니라 "창 실행 대기"). 까닭: ① 작은 주 모니터에서는 macOS가 W2 2560×1080·1920×1200 창을 줄여
#      ~2시간 실행이 끝에서 W2 size_mismatch 하나로 버려진다(D-101 · D-108 1회차 — 예전 이름 `display_too_small`) ② 1920×1080 모니터(Dock을 뺀 높이
#      ≈ 971)에서는 UX-A03이 줄인 창(1600×1200 · 1280×1024 · 3840×1080)이 제품 최소 1280×720 아래로 계산돼 "건너뜀(창 조건)"이 되고(P7-T2),
#      둘째 모니터가 있으면 창이 어느 쪽에 있느냐로 줄인 크기가 바뀐다(P7-I2 5절 ② — 실행 중 2560 모니터가 빠짐) ③ 더 큰 모니터는 창 15의 real ·
#      scaled 갈림이 게이트 기록과 달라진다(같은 조건 비교가 안 됨). 크기를 못 읽으면 `display_unknown`(종료 5). macOS 밖은 건너뜀(P8).
#      논리 크기로 재는 까닭: 통과가 확인된 것은 배율 1 모니터 2560×1440(D-108 2회차)뿐 — 배율 2(Retina) 화면의 화소 기준 통과는 확인 안 됨, 보수적으로.
#      게이트 실행 뒤(3) 끝) 같은 값을 다시 읽어 달라졌으면 `WINDOWED_GATE WARNING monitor_changed before=… after=…` 한 줄(종료 코드는 그대로 —
#      실행 중 모니터가 바뀐 증거는 Queen이 보고 버린다).
#   2) 커밋된 깨끗한 트리 확인(G1 — 게이트 실행 조건) — 아니면 끝(종료 4)
#   3) `tools/ci/run_ci.sh --phase <N> --windowed --w2` 한 번(C0~C10 + W1 창 suite + W2 화면 순회·기준 그림 후보) → build/ci/<run_id>/
#      (P5-T: N = --phase 인수, 기본 4. N ≥ 5면 `--rehearsal`도 — G-3 플러그 리허설 단계 PR, 그리고 CI가 CU 단계(G-1·G-1′ 목록)를 스스로 돈다)
#   4) 시연 그림 모으기: W1 창 suite의 SCN-04 창 짝 시험(tests/ui/test_w1_playthrough_windowed.gd)이 남긴 build/evidence/P4/demo/<UTC>/shots/*.png
#      (첫 실행 → 오프닝 → 허브 첫 진입 → s01 보상 → 미션마다 허브 변화 → 다음 섬 카드 → 끝 월드맵)를 build/evidence/P4/demo/gate_<run_id>/로 복사
#   5) 요약 줄: run_id · CI_VERDICT · W1 단계 시간(초 — 타임아웃 개정 자료, 한도는 숫자를 여기 적지 않고 tools/ci/ci_pipeline.py TIMEOUTS에서 읽어 적는다) · C6 시간 · 그림 수
# 사용: tools/development/run_windowed_gate.sh [--phase N] [--allow-dirty] [--preflight]
#   --allow-dirty = 2) 건너뜀 — 연습용, 게이트 증거로 쓰지 않는다
#   --preflight   = 0) · 1) · 1b) · 2) 확인만 하고 끝(`WINDOWED_GATE RESULT: READY …` 종료 0 — 2시간 실행 전에 조건만 본다. 조건이 어긋나면 같은
#                   `WAITING reason=…` 줄 · 같은 종료 코드 — 모니터면 `reason=monitor` 종료 5)
#   시험용 환경 변수 BOKO_DISPLAY_PROFILE_JSON=<파일>: 1b)가 system_profiler 대신 이 JSON(같은 꼴)을 읽는다(검사 자체 시험용 — 게이트 실행에 쓰지 않는다).
#   시험용 환경 변수 BOKO_PS_SNAPSHOT_JSON=<파일>: 0)이 ps 대신 이 JSON `{"self_pid": n, "processes": [{"pid", "ppid", "comm", "args"}…]}`을
#     읽는다(검사 자체 시험용 — 게이트 실행에 쓰지 않는다. self_pid가 없으면 이 스크립트의 pid).
# 종료 코드: 0 READY/게이트 PASS · 2 사용법 · 3 화면 잠김 · 4 더러운 트리 · 5 모니터(reason=monitor · display_unknown) · 6 다른 Godot · CI · 그 밖 = run_ci.sh 종료 코드.
# 그림은 사람이 직접 열어 본다(W2 후보·시연 그림 = 사람 확인 대기 — Queen D-079 D-Q2).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
ALLOW_DIRTY=0
PHASE=4
PREFLIGHT=0
NEED_W=2560; NEED_H=1440; NEED_DISPLAYS=1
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
# 0) 다른 Godot · BoKo 실행 파일 · CI 프로세스 0 — 줄: "CLEAR <뺀 수>" | "UNKNOWN <까닭>" | "OTHER <pid> <kind> <이름> <명령줄>"… + "FOUND <godot> <ci>"
OTHERS="$(python3 -I - "$$" "${BOKO_PS_SNAPSHOT_JSON:-}" <<'PY'
import json, os, re, subprocess, sys
CI_SCRIPTS = {"run_ci.sh", "ci_pipeline.py", "run_tests.sh", "run_windowed_gate.sh", "run_matrix.sh", "run_bench.sh",
              "run_scn06_repeat.sh", "selftest_live.sh", "selftest_live.py"}
INTERP = re.compile(r"^((ba|z|da|k)?sh|python[0-9.]*|Python|perl[0-9.]*)$")
me, snap = int(sys.argv[1]), sys.argv[2]
def ps(fields):
    return subprocess.run(["ps", "-A", "-o", fields], stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=30).stdout
try:
    if snap:
        doc = json.load(open(snap, encoding="utf-8"))
        me = int(doc.get("self_pid", me))
        procs = [(int(p["pid"]), int(p["ppid"]), str(p.get("comm", "")), str(p.get("args", ""))) for p in doc["processes"]]
    else:
        args = {}
        for line in ps("pid=,args=").splitlines():
            part = line.strip().split(None, 1)
            if part and part[0].isdigit():
                args[int(part[0])] = part[1] if len(part) > 1 else ""
        procs = []
        for line in ps("pid=,ppid=,comm=").splitlines():
            part = line.strip().split(None, 2)
            if len(part) >= 2 and part[0].isdigit() and part[1].isdigit():
                procs.append((int(part[0]), int(part[1]), part[2] if len(part) > 2 else "", args.get(int(part[0]), "")))
except Exception as e:
    print("UNKNOWN %s" % type(e).__name__); sys.exit(0)
if not procs:
    print("UNKNOWN empty_process_list"); sys.exit(0)
parent = {p[0]: p[1] for p in procs}
mine = {me}
x = me
while x in parent and parent[x] > 0 and parent[x] not in mine:   # 조상: 부른 셸 · caffeinate · 터미널 …
    x = parent[x]; mine.add(x)
kids = {}
for pid, ppid, _, _ in procs:
    kids.setdefault(ppid, []).append(pid)
todo = [me]
while todo:                                                      # 자손: 이 파이썬 · ps
    for k in kids.get(todo.pop(), []):
        if k not in mine:
            mine.add(k); todo.append(k)
def script_of(cmd):
    toks = cmd.split()
    if not toks:
        return ""
    first = os.path.basename(toks[0])
    if first in CI_SCRIPTS:
        return first
    if not INTERP.match(first):
        return ""
    i = 1
    while i < len(toks) and toks[i].startswith("-"):
        if toks[i] in ("-c", "-m"):
            return ""                                            # 명령 문자열 · 모듈 — 스크립트 파일이 아니다(그 자식이 걸린다)
        i += 1
    return os.path.basename(toks[i]) if i < len(toks) else ""
found = {"godot": 0, "ci": 0}
for pid, ppid, comm, cmd in sorted(procs):
    if pid in mine:
        continue
    exe = os.path.basename(comm.strip()).lower()
    script = script_of(cmd)
    kind = "godot" if exe.startswith(("godot", "boko")) else "ci" if script in CI_SCRIPTS else ""
    if kind:
        found[kind] += 1
        print("OTHER %d %s %s %s" % (pid, kind, exe if kind == "godot" else script, " ".join(cmd.split())[:160]))
print("FOUND %d %d" % (found["godot"], found["ci"]) if found["godot"] + found["ci"] else "CLEAR %d" % (len(mine) - 1))
PY
)"
case "$OTHERS" in
  UNKNOWN*)
    echo "WINDOWED_GATE RESULT: WAITING reason=others_unknown detail=${OTHERS#UNKNOWN } (창 실행 대기 — 프로세스 목록을 못 읽음: ps가 되는 세션에서 다시)"
    exit 6 ;;
  CLEAR*)
    echo "WINDOWED_GATE CHECK others=0 (다른 Godot · BoKo 실행 파일 · CI 프로세스 없음 — 자기 · 조상 · 자손 ${OTHERS#CLEAR }개 뺌)" ;;
  *)
    LAST="$(printf '%s\n' "$OTHERS" | tail -1)"
    printf '%s\n' "$OTHERS" | sed -n 's/^OTHER \([0-9]*\) \([a-z]*\) \([^ ]*\) \(.*\)$/WINDOWED_GATE OTHER pid=\1 kind=\2 name=\3 cmd=\4/p' | head -20
    PIDS="$(printf '%s\n' "$OTHERS" | sed -n 's/^OTHER \([0-9]*\) .*/\1/p' | head -20 | paste -sd, -)"
    set -- $LAST
    echo "WINDOWED_GATE RESULT: WAITING reason=other_godot godot=${2:-?} ci=${3:-?} pids=$PIDS (창 실행 대기 — 다른 Godot · BoKo · CI가 끝난 뒤 다시: 동시 실행은 W1 · UX-A08 시간을 흔든다, 조사 PA E-4)"
    exit 6 ;;
esac
if command -v ioreg > /dev/null 2>&1; then
  if ioreg -n Root -d1 | grep -q '"CGSSessionScreenIsLocked"=Yes'; then
    echo "WINDOWED_GATE RESULT: WAITING reason=screen_locked (창 실행 대기 — 화면 잠금을 풀고 다시)"
    exit 3
  fi
fi
DISPLAY_NOTE="display=skipped(not macOS)"
# 1b) 모니터 읽기 — 한 줄 "<W> <H> <켜진 모니터 수> <근거>" 또는 "? ? ? <까닭>"(시험용 BOKO_DISPLAY_PROFILE_JSON이 있으면 그 파일)
read_display() {
  local profile
  if [ -n "${BOKO_DISPLAY_PROFILE_JSON:-}" ]; then
    profile="$(cat "$BOKO_DISPLAY_PROFILE_JSON" 2>/dev/null)"
  else
    profile="$(system_profiler -json SPDisplaysDataType 2>/dev/null)"
  fi
  printf '%s' "$profile" | python3 -I -c '
import json, re, sys
def wh(text):
    m = re.match(r"\s*(\d+)\s*x\s*(\d+)", text or "")
    return (int(m.group(1)), int(m.group(2))) if m else None
try:
    gpus = json.load(sys.stdin).get("SPDisplaysDataType", [])
except Exception:
    print("? ? ? unreadable_profile"); sys.exit(0)
shown = [d for g in gpus for d in g.get("spdisplays_ndrvs", []) if d.get("spdisplays_online") != "spdisplays_no"]
mains = [d for d in shown if d.get("spdisplays_main") == "spdisplays_yes"]
if len(mains) != 1:
    print("? ? %d main_displays=%d" % (len(shown), len(mains))); sys.exit(0)
size = wh(mains[0].get("_spdisplays_resolution")) or wh(mains[0].get("_spdisplays_pixels"))
print("%d %d %d looks_like" % (size + (len(shown),)) if size else "? ? %d no_size" % len(shown))
'
}
DISPLAY_BEFORE=""
if [ "$(uname)" = "Darwin" ]; then
  PROFILE_SRC="system_profiler"; [ -n "${BOKO_DISPLAY_PROFILE_JSON:-}" ] && PROFILE_SRC="file"
  DISPLAY_BEFORE="$(read_display)"
  read -r MAIN_W MAIN_H N_DISP WHY <<< "$DISPLAY_BEFORE"   # read — "?"가 파일 이름 글롭으로 펼쳐지지 않게
  MAIN_W="${MAIN_W:-?}"; MAIN_H="${MAIN_H:-?}"; N_DISP="${N_DISP:-?}"; WHY="${WHY:-?}"
  case "$MAIN_W$MAIN_H" in
    ''|*[!0-9]*)
      echo "WINDOWED_GATE RESULT: WAITING reason=display_unknown source=$PROFILE_SRC detail=$WHY displays=$N_DISP need=single ${NEED_W}x${NEED_H} (창 실행 대기 — 주 모니터 크기를 못 읽음: 모니터가 켜진 macOS 세션에서 다시)"
      exit 5 ;;
  esac
  if [ "$MAIN_W" != "$NEED_W" ] || [ "$MAIN_H" != "$NEED_H" ] || [ "$N_DISP" != "$NEED_DISPLAYS" ]; then
    echo "WINDOWED_GATE RESULT: WAITING reason=monitor main=${MAIN_W}x${MAIN_H} displays=$N_DISP need=single ${NEED_W}x${NEED_H} source=$PROFILE_SRC (창 실행 대기 — 게이트 모니터 조건 = 모니터 하나 · 논리 ${NEED_W}×${NEED_H}: 작으면 W2 큰 창이 줄어 size_mismatch(D-108) · UX-A03 줄인 창이 최소 1280×720 아래로 계산돼 건너뜀, 둘 이상이면 창이 놓인 모니터에 따라 결과가 바뀜(Q-I2-3))"
    exit 5
  fi
  DISPLAY_NOTE="display=single ${MAIN_W}x${MAIN_H}(source=$PROFILE_SRC)"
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
if [ -n "$DISPLAY_BEFORE" ]; then
  DISPLAY_AFTER="$(read_display)"
  if [ "$DISPLAY_AFTER" != "$DISPLAY_BEFORE" ]; then
    read -r BW BH BN _ <<< "$DISPLAY_BEFORE"; read -r AW AH AN _ <<< "$DISPLAY_AFTER"
    B="${BW}x${BH} displays=${BN}"; A="${AW:-?}x${AH:-?} displays=${AN:-?}"
    echo "WINDOWED_GATE WARNING monitor_changed before=\"$B\" after=\"$A\" (실행 중 모니터가 바뀜 — 창 결과를 게이트 증거로 쓰기 전에 Queen 확인, Q-I2-3)"
  fi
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
