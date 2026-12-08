#!/bin/bash
# 강제 종료 하네스(TEST_PLAN §3.7 IT-SL-10 "바깥 하네스 kill_harness.sh — IT-SL-08과 같은 것") — 실제 게임 프로세스. P4-G 단계 3.
# 실제 앱 부팅 경로 그대로(main.tscn → App.boot → CompositionRoot → GodotPlatformAdapter·InstanceLock·FileSaveStorage·FileLogSink),
# 격리 HOME(tools/ci/g — DT-5), headless, 모든 Godot 호출에 외부 시간 제한. 개발용 월드 런처 인수(MODULE_SYSTEM §8.1 — 디버그 빌드):
#   --only-module=adventure_island(→ 개발 저장 user://dev/) --start=stage:adventure_island.s01 + App 개발 인수 --dev-solve[=quit]
#   (퍼즐 화면이 열리면 그 스테이지 기준 해답을 편집 연산으로 넣고 실행 단추를 누른다 — 제품 길).
#   ending : (IT-SL-10, P4) A = 성공 저장 로그 줄(`save` INFO "saved" reason stage_success) 직후·결과 연출 중에 SIGKILL →
#            디스크: 저장 파일이 온전한 boko.save JSON이고 그 스테이지 성공이 있음 →
#            (오래된 잠금 STALE_WAIT 초 뒤) B = 같은 HOME으로 다시 실행 → 불러오기 status = loaded(복구·새로 만듦 아님) · 손상 보관 0 · 성공 기록 있음 →
#            대조 C = 새 HOME에서 같은 실행을 끝까지(--dev-solve=quit — 결과 연출 뒤 T16) → A(죽은 뒤)와 C의 진행(지갑·XP·그 스테이지 기록·미션·
#            꾸미기·업적)이 같다 = 보상 중복 0·누락 0(원자적 저장 ADR-0007 · QD-12 확정·저장이 연출보다 먼저).
#   (P6 IT-SL-08 "플레이 중 강제 종료"는 같은 틀에 모드를 더한다 — 이 파일 공유.)
# 사용: kill_harness.sh ending --home <빈 폴더> --out <로그 폴더> [--stale-wait <초, 기본 20>]
# 출력: 줄마다 `KILL_HARNESS CHECK <이름> PASS|FAIL <근거>` · 마지막 `KILL_HARNESS RESULT: PASS|FAIL mode=<m> checks=<n> failed=<f>`
# macOS·Linux(bash·python3). Windows는 P8.
set -u
MODE="${1:-}"; shift || true
HOME_DIR=""; OUT=""; STALE_WAIT=20
while [ $# -gt 0 ]; do
  case "$1" in
    --home) HOME_DIR="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --stale-wait) STALE_WAIT="$2"; shift 2 ;;
    *) echo "KILL_HARNESS RESULT: FAIL mode=$MODE reason=usage arg=$1"; exit 2 ;;
  esac
done
if [ -z "$HOME_DIR" ] || [ -z "$OUT" ] || [ "$MODE" != "ending" ]; then
  echo "KILL_HARNESS RESULT: FAIL mode=$MODE reason=usage"; exit 2
fi
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
G="$REPO/tools/ci/g"; TO="$REPO/tools/ci/to"
HOME_C="$HOME_DIR/control"
HOME_A="$HOME_DIR/killed"
mkdir -p "$HOME_A" "$HOME_C" "$OUT"
userdir() {   # userdir <HOME> — 그 HOME의 BoKo user://
  if [ "$(uname)" = "Darwin" ]; then echo "$1/Library/Application Support/BoKo"; else echo "$1/.local/share/BoKo"; fi
}
DEV_A="$(userdir "$HOME_A")/dev"
DEV_C="$(userdir "$HOME_C")/dev"
STAGE="adventure_island.s01"
LAUNCH=(--only-module=adventure_island "--start=stage:$STAGE" --dev-save)
SAVE_MARK='\[BoKo INFO\] save: saved .*"reason":"stage_success"'
CHECKS=0; FAILED=0
check() {   # check <name> <0|1 ok> <detail>
  CHECKS=$((CHECKS + 1))
  if [ "$2" = "0" ]; then echo "KILL_HARNESS CHECK $1 PASS $3"; else FAILED=$((FAILED + 1)); echo "KILL_HARNESS CHECK $1 FAIL $3"; fi
}
wait_marker() {   # wait_marker <log> <grep -E 패턴> <초>
  local i=0
  while [ "$i" -lt $(($3 * 20)) ]; do
    grep -Eq "$2" "$1" 2>/dev/null && return 0
    sleep 0.05; i=$((i + 1))
  done
  return 1
}
finish() {
  R=PASS; [ "$FAILED" -gt 0 ] && R=FAIL
  echo "KILL_HARNESS RESULT: $R mode=$MODE checks=$CHECKS failed=$FAILED"
  [ "$R" = "PASS" ]
  exit $?
}
save_probe() {   # save_probe <dev 폴더> — 저장 파일 상태 한 줄(JSON): ok·status·stage 기록·tmp·corrupt 보관 수
  python3 -I - "$1" "$STAGE" <<'PY'
import json, os, sys
d, sid = sys.argv[1], sys.argv[2]
saves = os.path.join(d, "saves")
out = {"exists": False, "json": False, "format": "", "completed": False, "best_stars": 0, "tmp": False, "corrupt": 0}
p = os.path.join(saves, "slot_1.json")
if os.path.isdir(saves):
    names = os.listdir(saves)
    out["tmp"] = "slot_1.json.tmp" in names
    out["corrupt"] = len([n for n in names if "corrupt" in n])
if os.path.exists(p):
    out["exists"] = True
    try:
        doc = json.load(open(p, encoding="utf-8"))
        out["json"] = True
        out["format"] = doc.get("format", "")
        st = doc.get("progress", {}).get("stages", {}).get(sid, {})
        out["completed"] = bool(st.get("completed", False))
        out["best_stars"] = int(st.get("best_stars", 0) or 0)
    except Exception as e:
        out["error"] = str(e)
print(json.dumps(out, sort_keys=True))
PY
}
progress_of() {   # progress_of <dev 폴더> <out.json> — 보상·진행 비교용(시각·초안·위치·통계 제외)
  python3 -I - "$1/saves/slot_1.json" "$STAGE" "$2" <<'PY'
import json, sys
doc = json.load(open(sys.argv[1], encoding="utf-8"))
sid = sys.argv[2]
st = dict(doc.get("progress", {}).get("stages", {}).get(sid, {}))
st.pop("first_cleared_at", None)
missions = {}
for k, v in doc.get("progress", {}).get("missions", {}).items():
    missions[k] = {"state": v.get("state"), "current_stage_id": v.get("current_stage_id")}
out = {"coins": doc.get("wallet", {}).get("coins"), "xp_total": doc.get("xp_total"), "stage": st, "missions": missions,
       "cosmetics": sorted(doc.get("inventory", {}).get("cosmetics_owned", [])), "achievements": sorted(doc.get("achievements", {}).keys())}
json.dump(out, open(sys.argv[3], "w"), sort_keys=True, indent=1)
PY
}

# ---------------------------------------------------------------- A: 성공 저장 직후 SIGKILL(결과 연출 중)
BOKO_GODOT_HOME="$HOME_A" "$G" --headless --path "$REPO" -- "${LAUNCH[@]}" --dev-solve > "$OUT/a.log" 2>&1 < /dev/null &
A_PID=$!
( sleep 150; kill -9 "$A_PID" 2>/dev/null ) 2>/dev/null &
WD=$!
if wait_marker "$OUT/a.log" "$SAVE_MARK" 120; then
  kill -9 "$A_PID" 2>/dev/null
  wait "$A_PID" 2>/dev/null
  check a_killed_after_success_save 0 "A SIGKILLed right after the stage_success save line"
else
  kill -9 "$A_PID" 2>/dev/null; wait "$A_PID" 2>/dev/null
  pkill -P "$WD" 2>/dev/null; kill "$WD" 2>/dev/null
  check a_killed_after_success_save 1 "no stage_success save line in a.log (dev solve: $(grep -c 'dev solve' "$OUT/a.log"))"
  finish
fi
pkill -P "$WD" 2>/dev/null; { kill "$WD"; wait "$WD"; } 2>/dev/null
grep -q 'dev solve finished' "$OUT/a.log" && check a_killed_during_ending 1 "the outcome presentation had already finished (run_finished logged)" \
  || check a_killed_during_ending 0 "killed during the outcome presentation (no run_finished yet)"
grep -q '"code":"dev_solve"' "$OUT/a.log" && check a_dev_solve 0 "A ran the reference solution through the run button" || check a_dev_solve 1 "no dev solve line"
A_DISK="$(save_probe "$DEV_A")"
echo "KILL_HARNESS INFO a_disk $A_DISK"
echo "$A_DISK" | grep -q '"exists": true, "format": "boko.save"' && echo "$A_DISK" | grep -q '"json": true' \
  && check a_save_intact 0 "slot_1.json is a whole boko.save JSON after the kill" || check a_save_intact 1 "save after kill: $A_DISK"
echo "$A_DISK" | grep -q '"completed": true' && check a_success_on_disk 0 "stage success already on disk (saved before the presentation — QD-12)" \
  || check a_success_on_disk 1 "stage success not on disk: $A_DISK"

# ---------------------------------------------------------------- C: 대조 — 새 HOME에서 같은 실행을 끝까지(결과 연출 뒤 T16)
BOKO_GODOT_HOME="$HOME_C" "$TO" 150 "$G" --headless --path "$REPO" -- "${LAUNCH[@]}" --dev-solve=quit > "$OUT/c.log" 2>&1 < /dev/null &
C_PID=$!
# ---------------------------------------------------------------- B: A의 잠금이 오래될 때까지 기다린 뒤 같은 HOME으로 다시 실행
sleep "$STALE_WAIT"
BOKO_GODOT_HOME="$HOME_A" "$TO" 90 "$G" --headless --path "$REPO" -- --only-module=adventure_island --dev-save --auto-quit=2 \
  > "$OUT/b.log" 2>&1 < /dev/null
B_EXIT=$?
[ "$B_EXIT" = "0" ] && check b_exit 0 "B exit 0" || check b_exit 1 "B exit=$B_EXIT"
grep -Eq 'boot finished .*"save":"loaded"' "$OUT/b.log" && check b_loaded 0 "B loaded the save as is (status loaded — not recovered, not new)" \
  || check b_loaded 1 "B boot line: $(grep 'boot finished' "$OUT/b.log" | head -1)"
B_DISK="$(save_probe "$DEV_A")"
echo "KILL_HARNESS INFO b_disk $B_DISK"
echo "$B_DISK" | grep -q '"corrupt": 0' && check no_corruption 0 "no corrupt-* copies after relaunch" || check no_corruption 1 "$B_DISK"
echo "$B_DISK" | grep -q '"completed": true' && check b_success_kept 0 "stage success kept after relaunch" || check b_success_kept 1 "$B_DISK"
grep -q '\[BoKo ERROR\]' "$OUT/b.log" && check b_no_error 1 "B logged an ERROR" || check b_no_error 0 "B BokoLog ERROR 0"
wait "$C_PID"; C_EXIT=$?
[ "$C_EXIT" = "0" ] && grep -q 'dev solve finished' "$OUT/c.log" && check c_control_run 0 "control run finished the presentation and quit (T16)" \
  || check c_control_run 1 "control run exit=$C_EXIT"
if [ -f "$DEV_C/saves/slot_1.json" ] && [ -f "$DEV_A/saves/slot_1.json" ]; then
  progress_of "$DEV_A" "$OUT/progress_killed.json"
  progress_of "$DEV_C" "$OUT/progress_control.json"
  if cmp -s "$OUT/progress_killed.json" "$OUT/progress_control.json"; then
    check reward_once 0 "killed-then-relaunched progress == control run (coins·XP·stage·missions·cosmetics·achievements — reward once)"
  else
    check reward_once 1 "progress differs: killed=$(tr -d '\n ' < "$OUT/progress_killed.json") control=$(tr -d '\n ' < "$OUT/progress_control.json")"
  fi
else
  check reward_once 1 "missing save file (killed: $(ls "$DEV_A/saves" 2>/dev/null | tr '\n' ' ') control: $(ls "$DEV_C/saves" 2>/dev/null | tr '\n' ' '))"
fi
finish
