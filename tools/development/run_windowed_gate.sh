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
#   1b) (P6-T — Q-PA-7 · D-108 · P7-T2 — Q-I2-3 · D-155 · D-158) 모니터 = 게이트 조건 **단일 2560×1440**(기본 — `--monitor <W>x<H>`로 바꿈, 아래)인지 확인: macOS `system_profiler -json SPDisplaysDataType`의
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
#      `--monitor <W>x<H>`(P7-T2 — 사용자 D-158: Phase 7 창 게이트 = 지금의 단일 1920×1080 모니터): 기대 크기만 바꾼다 — 모니터 **하나**는 그대로 요구하고
#      크기가 다르거나 둘 이상이면 같은 `WAITING reason=monitor`. 기대 · 실제 모니터를 READY 줄 · 끝 요약(`WINDOWED_GATE MONITOR`)에 남긴다.
#      2560×1440이 아닌 모니터에서는 UX-A03의 일부 창이 "건너뜀(창 조건)"이 된다(1920×1080: 3840×1080 · 1600×1200 · 1280×1024 — 그 크기는 headless UX-A08이 봄) →
#      끝 요약 `WINDOWED_GATE UX_A03 … status=PASS_WITH_SKIPS` + 창마다 `WINDOWED_GATE UX_A03_SKIP <창> … reason=…`(통과로 세지 않고 건너뜀 · 까닭으로 남김).
#      W2도 같다(Queen D-160): 쓸 수 있는 화면에 안 들어가 창이 줄어든 해상도(1920×1080 모니터: 1920×1080 · 2560×1080 · 1920×1200)는 ui_w2.sh · ui_baseline.gd가
#      건너뜀(창 조건)으로 세고(`W2_RESULT: PASS_WITH_SKIPS … skipped=…` · 판정 W2 = warn) 끝 요약 `WINDOWED_GATE W2 status=PASS_WITH_SKIPS …` + `WINDOWED_GATE W2_SKIP <해상도> reason=…`.
#   2) 커밋된 깨끗한 트리 확인(G1 — 게이트 실행 조건) — 아니면 끝(종료 4)
#   2b) (Queen D-206) 시험 이름표 확인(`check_required_tests.py --tags` — 원본 글만, 1초 안) — 빠짐 · 중복 · 고아 · 자리 · 고친 결함의 회귀 시험.
#      어긋나면 돌리지 않고 끝(종료 8: `WAITING reason=test_tags`). 까닭: 0.5.1 게이트 2회차가 시험을 모두 통과하고도 세 시간 뒤 중복 하나로 떨어졌다.
#   3) `tools/ci/run_ci.sh --phase <N> --windowed --w2` 한 번(C0~C10 + W1 창 suite + W2 화면 순회·기준 그림 후보) → build/ci/<run_id>/
#      (P5-T: N = --phase 인수, 기본 4. N ≥ 5면 `--rehearsal`도 — G-3 플러그 리허설 단계 PR, 그리고 CI가 CU 단계(G-1·G-1′ 목록)를 스스로 돈다)
#   4) 시연 그림 모으기: W1 창 suite의 SCN-04 창 짝 시험(tests/ui/test_w1_playthrough_windowed.gd)이 남긴 build/evidence/P4/demo/<UTC>/shots/*.png
#      (첫 실행 → 오프닝 → 허브 첫 진입 → s01 보상 → 미션마다 허브 변화 → 다음 섬 카드 → 끝 월드맵)를 build/evidence/P4/demo/gate_<run_id>/로 복사
#   5) 요약 줄(P7-T2 — 앞에 `WINDOWED_GATE MONITOR` · `WINDOWED_GATE UX_A03` · `WINDOWED_GATE W2` 줄, 마지막 줄에 monitor= · ux_a03= · w2=): run_id · CI_VERDICT · W1 단계 시간(초 — 타임아웃 개정 자료, 한도는 숫자를 여기 적지 않고 tools/ci/ci_pipeline.py TIMEOUTS에서 읽어 적는다) · C6 시간 · 그림 수
#   6) (Queen D-204) `--displays N`(N ≥ 2)을 선언했을 때만: 모니터가 실행 중 바뀌지 않았고 **창이 모두 주 모니터에 있었는지**(tools/development/gate_displays.py)를
#      보고, 아니면 게이트가 PASS여도 종료 7(증거로 쓰지 않는다). 한 대일 때는 창이 갈 곳이 하나라 보지 않는다.
# 사용: tools/development/run_windowed_gate.sh [--phase N] [--allow-dirty] [--preflight] [--monitor <W>x<H>] [--displays <1-4>]
#   --displays    = 켜진 모니터 수(기본 1 — 하나). 둘을 켜 둔 컴퓨터에서 그대로 돌릴 때 **미리 선언**한다. 주 모니터 크기는 똑같이 요구하고, 위 6)이 더해진다.
#   --monitor     = 1b)의 기대 크기(기본 2560x1440 · 모니터 하나는 그대로 요구 — D-158 Phase 7 = `--monitor 1920x1080`)
#   --allow-dirty = 2) 건너뜀 — 연습용, 게이트 증거로 쓰지 않는다
#   --preflight   = 0) · 1) · 1b) · 2) · 2b) 확인만 하고 끝(`WINDOWED_GATE RESULT: READY …` 종료 0 — 2시간 실행 전에 조건만 본다. 조건이 어긋나면 같은
#                   `WAITING reason=…` 줄 · 같은 종료 코드 — 모니터면 `reason=monitor` 종료 5)
#   시험용 환경 변수 BOKO_DISPLAY_PROFILE_JSON=<파일>: 1b)가 system_profiler 대신 이 JSON(같은 꼴)을 읽는다(검사 자체 시험용 — 게이트 실행에 쓰지 않는다).
#   시험용 환경 변수 BOKO_PS_SNAPSHOT_JSON=<파일>: 0)이 ps 대신 이 JSON `{"self_pid": n, "processes": [{"pid", "ppid", "comm", "args"}…]}`을
#     읽는다(검사 자체 시험용 — 게이트 실행에 쓰지 않는다. self_pid가 없으면 이 스크립트의 pid).
#   시험용 환경 변수 BOKO_SCREEN_LOCK_STATE=locked|unlocked: **--preflight일 때만** 1)이 ioreg 대신 이 값을 쓴다(P7-T2 — 화면이 잠긴 CI에서도 1b) 모니터
#     시험이 1)에서 멈추지 않게. 게이트 실행(--preflight 없음)에서는 무시하고 늘 ioreg를 본다 — 잠금 확인을 건너뛰는 길이 되지 않게).
# 종료 코드: 0 READY/게이트 PASS · 2 사용법 · 3 화면 잠김 · 4 더러운 트리 · 5 모니터(reason=monitor · display_unknown) · 6 다른 Godot · CI · 7 선언한 여러 모니터의 끝 확인 실패(위 6)) · 8 시험 이름표(위 2b)) · 그 밖 = run_ci.sh 종료 코드.
# 그림은 사람이 직접 열어 본다(W2 후보·시연 그림 = 사람 확인 대기 — Queen D-079 D-Q2).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
ALLOW_DIRTY=0
PHASE=4
PREFLIGHT=0
NEED_W=2560; NEED_H=1440; NEED_DISPLAYS=1; NEED_FROM="default"; NEED_KIND="single"
USAGE="usage: run_windowed_gate.sh [--phase N] [--allow-dirty] [--preflight] [--monitor <W>x<H>] [--displays <1-4>]"
while [ $# -gt 0 ]; do
  case "$1" in
    --allow-dirty) ALLOW_DIRTY=1; shift ;;
    --phase) PHASE="${2:-}"; [ $# -ge 2 ] && shift 2 || shift ;;
    --preflight) PREFLIGHT=1; shift ;;
    --monitor)
      MON="${2:-}"; NEED_W="${MON%%x*}"; NEED_H="${MON#*x}"; NEED_FROM="option"
      case "$MON" in *x*) ;; *) NEED_W="" ;; esac
      case "$NEED_W:$NEED_H" in :*|*:|*[!0-9:]*) echo "$USAGE (--monitor takes <W>x<H>, e.g. 1920x1080)" >&2; exit 2 ;; esac
      shift 2 ;;
    --displays)
      case "${2:-}" in [1-4]) NEED_DISPLAYS="$2" ;; *) echo "$USAGE (--displays takes 1 to 4)" >&2; exit 2 ;; esac
      [ "$NEED_DISPLAYS" = "1" ] || NEED_KIND="main-of-$NEED_DISPLAYS"
      shift 2 ;;
    *) echo "$USAGE" >&2; exit 2 ;;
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
LOCK_STATE="unknown"
if [ "$PREFLIGHT" = "1" ] && { [ "${BOKO_SCREEN_LOCK_STATE:-}" = "locked" ] || [ "${BOKO_SCREEN_LOCK_STATE:-}" = "unlocked" ]; }; then
  LOCK_STATE="$BOKO_SCREEN_LOCK_STATE"   # 시험용(--preflight만 — 머리 주석)
elif command -v ioreg > /dev/null 2>&1; then
  if ioreg -n Root -d1 | grep -q '"CGSSessionScreenIsLocked"=Yes'; then LOCK_STATE="locked"; else LOCK_STATE="unlocked"; fi
fi
if [ "$LOCK_STATE" = "locked" ]; then
  echo "WINDOWED_GATE RESULT: WAITING reason=screen_locked (창 실행 대기 — 화면 잠금을 풀고 다시)"
  exit 3
fi
DISPLAY_NOTE="display=skipped(not macOS) need=$NEED_KIND ${NEED_W}x${NEED_H}(from=$NEED_FROM)"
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
      echo "WINDOWED_GATE RESULT: WAITING reason=display_unknown source=$PROFILE_SRC detail=$WHY displays=$N_DISP need=$NEED_KIND ${NEED_W}x${NEED_H} need_from=$NEED_FROM (창 실행 대기 — 주 모니터 크기를 못 읽음: 모니터가 켜진 macOS 세션에서 다시)"
      exit 5 ;;
  esac
  if [ "$MAIN_W" != "$NEED_W" ] || [ "$MAIN_H" != "$NEED_H" ] || [ "$N_DISP" != "$NEED_DISPLAYS" ]; then
    echo "WINDOWED_GATE RESULT: WAITING reason=monitor main=${MAIN_W}x${MAIN_H} displays=$N_DISP need=$NEED_KIND ${NEED_W}x${NEED_H} source=$PROFILE_SRC need_from=$NEED_FROM (창 실행 대기 — 게이트 모니터 조건 = 모니터 하나 · 논리 ${NEED_W}×${NEED_H}: 작으면 W2 큰 창이 줄어 size_mismatch(D-108) · UX-A03 줄인 창이 최소 1280×720 아래로 계산돼 건너뜀, 둘 이상이면 창이 놓인 모니터에 따라 결과가 바뀜(Q-I2-3))"
    exit 5
  fi
  DISPLAY_NOTE="display=$NEED_KIND ${MAIN_W}x${MAIN_H}(source=$PROFILE_SRC) need=$NEED_KIND ${NEED_W}x${NEED_H}(from=$NEED_FROM)"
fi
echo "WINDOWED_GATE CHECK $DISPLAY_NOTE"
if [ "$ALLOW_DIRTY" = "0" ] && [ -n "$(git -C "$REPO" status --porcelain --untracked-files=no)" ]; then
  echo "WINDOWED_GATE RESULT: WAITING reason=dirty_tree (커밋된 깨끗한 트리에서만 — G1)"
  exit 4
fi
# 2b) 이름표 규칙(R1 · R2) — 세 시간 뒤 판정에서야 떨어지던 것을 여기서(D-206)
TAGS="$(python3 -I "$REPO/tools/ci/check_required_tests.py" --tags --phase "$PHASE" 2>&1)"; TAGS_CODE=$?
echo "WINDOWED_GATE CHECK $(printf '%s\n' "$TAGS" | tail -1)"
if [ "$TAGS_CODE" != "0" ]; then
  printf '%s\n' "$TAGS" | sed '$d'
  echo "WINDOWED_GATE RESULT: WAITING reason=test_tags (시험 이름표가 규칙에 어긋남 — 돌려도 판정 R1 · R2에서 떨어진다. 고치고 다시)"
  exit 8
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
python3 -I - "$RUN_DIR" "$RUN_ID" "$SHOTS" "$STAMP_BEFORE" "$PHASE" "$REPO/tools/ci/ci_pipeline.py" \
    "$NEED_KIND ${NEED_W}x${NEED_H}" "$NEED_FROM" "$DISPLAY_BEFORE" "${DISPLAY_AFTER:-$DISPLAY_BEFORE}" <<'PY' | tee -a "$REPO/build/windowed_gate_last.log"
import glob, json, os, re, sys
run_dir, run_id, shots, since, phase, pipeline = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6]
need, need_from, disp_before, disp_after = sys.argv[7], sys.argv[8], sys.argv[9], sys.argv[10]
# (P7-T2 — D-158) 기대 · 실제 모니터
if disp_before:
    b = (disp_before.split() + ["?"] * 4)[:4]
    got = "%sx%s displays=%s" % (b[0], b[1], b[2])
    got_short = "%sx%s" % (b[0], b[1])
    after = "same" if disp_after == disp_before else "changed(%s)" % " ".join(disp_after.split()[:3])
else:
    got, got_short, after = "skipped(not macOS)", "skipped", "-"
print("WINDOWED_GATE MONITOR need=%s(from=%s) got=%s after=%s" % (need, need_from, got, after))
need = need.split()[-1]
# (P7-T2 — D-158) UX-A03 건너뜀(창 조건)은 통과로 세지 않는다: W1 로그의 UX_A03_WINDOW_SKIP · UX_A03_STOPS 줄 + 창 XML의 그 시험 결과
try:
    w1 = open(os.path.join(run_dir, "logs", "W1_gdunit_wnd.log"), encoding="utf-8", errors="replace").read()
except OSError:
    w1 = ""
skips = re.findall(r"^UX_A03_WINDOW_SKIP (\S+) combos_per_stop=(\d+) stops=(\d+) reason=(.*)$", w1, re.M)
stops = re.search(r"^UX_A03_STOPS (\d+) combos_per_stop=(\d+) .*?skipped_window_combos=(\d+)", w1, re.M)
case = "NOT_RUN"
for x in glob.glob(os.path.join(run_dir, "gdunit_wnd", "**", "results.xml"), recursive=True):
    xml = open(x, encoding="utf-8", errors="replace").read()
    for m in re.finditer(r'<testcase\b[^>]*\bname="test_no_clipping_or_overlap_matrix"[^>]*?(?:/>|>(.*?)</testcase>)', xml, re.S):
        body = m.group(1) or ""
        case = "FAILED" if ("<failure" in body or "<error" in body) else ("SKIPPED" if "<skipped" in body else "PASSED")
status = "PASS_WITH_SKIPS" if case == "PASSED" and skips else {"PASSED": "PASS", "FAILED": "FAIL", "SKIPPED": "SKIPPED", "NOT_RUN": "NOT_RUN"}[case]
if stops:
    n_stops, per_stop, skipped = int(stops.group(1)), int(stops.group(2)), int(stops.group(3))
    counts = "stops=%d combos_per_stop=%d measured=%d skipped=%d" % (n_stops, per_stop, n_stops * per_stop - skipped, skipped)
else:
    skipped = sum(int(s[1]) * int(s[2]) for s in skips)
    counts = "stops=? measured=? skipped=%d" % skipped
print("WINDOWED_GATE UX_A03 status=%s %s skipped_windows=%s (건너뜀(창 조건) = 통과 아님 — 그 창 크기는 headless UX-A08이 봄, D-158)" % (
    status, counts, ",".join(s[0] for s in skips) or "-"))
for s in skips:
    print("WINDOWED_GATE UX_A03_SKIP %s combos=%d reason=%s" % (s[0], int(s[1]) * int(s[2]), s[3].strip()))
# (P7-T2 — D-160) W2 건너뜀(창 조건)도 통과로 세지 않는다: W2 로그의 W2_SKIP 줄 · 마지막 W2_RESULT 줄
try:
    w2 = open(os.path.join(run_dir, "logs", "W2_ui_w2.log"), encoding="utf-8", errors="replace").read()
except OSError:
    w2 = ""
w2_skips = re.findall(r"^W2_SKIP (\S+) got=(\S+) reason=(.*)$", w2, re.M)
w2_res = re.findall(r"^W2_RESULT: (PASS_WITH_SKIPS|PASS|FAIL) (.*)$", w2, re.M)
w2_status = w2_res[-1][0] if w2_res else "NOT_RUN"
w2_screen = re.findall(r"^\[w2\] screen=(\S+)", w2, re.M)
print("WINDOWED_GATE W2 status=%s screen=%s skipped=%s%s (건너뜀(창 조건) = 통과 아님 — D-160)" % (
    w2_status, w2_screen[-1] if w2_screen else "?", ",".join(s[0] for s in w2_skips) or "-",
    (" " + re.sub(r" skipped=\S+$", "", w2_res[-1][1].strip())[:140]) if w2_res else ""))
for s in w2_skips:
    print("WINDOWED_GATE W2_SKIP %s got=%s reason=%s" % (s[0], s[1], s[2].strip()))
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
print("WINDOWED_GATE RESULT: %s phase=%s run_id=%s monitor=%s(need %s) ux_a03=%s(skipped %d) w2=%s(skipped %d) W1_s=%s C6_s=%s W2_s=%s PR_s=%s demo_shots=%s (W1 한도 %s s — 실측 × 5가 넘으면 개정)" % (
    verdict, phase, run_id, got_short, need, status, skipped, w2_status, len(w2_skips), secs("W1"), secs("C6"), secs("W2"), secs("PR"), shots, w1_limit()))
PY
if [ "$NEED_DISPLAYS" != "1" ] && [ -n "$DISPLAY_BEFORE" ]; then
  python3 -I "$HERE/gate_displays.py" "$RUN_DIR" "$NEED_W" "$NEED_H" | tee -a "$REPO/build/windowed_gate_last.log"
  if [ "${PIPESTATUS[0]}" != "0" ] || [ "${DISPLAY_AFTER:-}" != "$DISPLAY_BEFORE" ]; then
    echo "WINDOWED_GATE WARNING displays_not_as_declared (모니터 ${NEED_DISPLAYS}대를 선언했는데 도는 동안 바뀌었거나 창이 주 모니터 밖에 있었음 — 창 결과를 증거로 쓰지 않는다)"
    [ "$CODE" = "0" ] && CODE=7
  fi
fi
exit "$CODE"
