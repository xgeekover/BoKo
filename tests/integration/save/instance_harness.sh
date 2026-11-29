#!/bin/bash
# 다중 인스턴스 하네스(TEST_PLAN §3.7 IT-SL-11 "바깥 하네스 tests/integration/save/instance_harness.sh" · IT-SL-12 ③) — 실제 게임 프로세스 2개.
# 실제 앱 부팅 경로 그대로(main.tscn → App.boot → CompositionRoot → GodotPlatformAdapter·InstanceLock·FileSaveStorage·FileLogSink),
# 격리 HOME(tools/ci/g — DT-5), headless, 모든 Godot 호출에 외부 시간 제한. 디버그 빌드 개발 인수 --auto-quit=<초>(App — T16으로 끝냄).
#   refuse : A를 부팅해 메인 메뉴에 둔 채 B 실행 → B = BOOT_ERROR(already_running) 표식 뒤 스스로 종료, B가 BoKo 파일·logs/에 쓴 것 0,
#            owner.json의 token은 A의 것 그대로, A는 이후 정상 종료(T16 — 잠금 해제). (IT-SL-11 · LK-5)
#   kill   : A를 부팅해 메인 메뉴에서 SIGKILL → 잠금(boko.lock/owner.json)이 남음 → STALE_WAIT 초 뒤 B 부팅 → acquired_stale(WARN 1) →
#            정상 부팅(메인 메뉴)·정상 종료(잠금 해제). (IT-SL-12 ③ · LK-3·LK-4)
# 저장(수정 라운드 B-10 — IT-SL-11 "A는 이후 저장·종료 정상", IT-SL-12 "정상 부팅·저장"): A·B는 디버그 개발 인수 --save-probe로 정상 부팅 직후와
#   T16 직전에 진행 저장(save_now)을 한 번씩 한다 → 표식 `dev save probe {"code":"dev_save_probe","conflict":false,"result":0,"tag":…}`와
#   saves/slot_1.json 갱신(크기·mtime·sha256 중 mtime 이상 바뀜)·충돌 사본(slot_1.*conflict*) 0으로 판정한다.
# 사용: instance_harness.sh <refuse|kill> --home <빈 폴더> --out <로그 폴더> [--stale-wait <초, 기본 35>]
# 출력: 줄마다 `INSTANCE_HARNESS CHECK <이름> PASS|FAIL <근거>` · 마지막 `INSTANCE_HARNESS RESULT: PASS|FAIL mode=<m> checks=<n> failed=<f>`
# macOS·Linux(bash·perl·python3). Windows·Linux 실기기 판정은 P8(TEST_PLAN IT-SL-11 마지막 문장).
set -u
MODE="${1:-}"; shift || true
HOME_DIR=""; OUT=""; STALE_WAIT=35
while [ $# -gt 0 ]; do
  case "$1" in
    --home) HOME_DIR="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --stale-wait) STALE_WAIT="$2"; shift 2 ;;
    *) echo "INSTANCE_HARNESS RESULT: FAIL mode=$MODE reason=usage arg=$1"; exit 2 ;;
  esac
done
if [ -z "$HOME_DIR" ] || [ -z "$OUT" ] || { [ "$MODE" != "refuse" ] && [ "$MODE" != "kill" ]; }; then
  echo "INSTANCE_HARNESS RESULT: FAIL mode=$MODE reason=usage"; exit 2
fi
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
G="$REPO/tools/ci/g"; TO="$REPO/tools/ci/to"
mkdir -p "$HOME_DIR" "$OUT"
export BOKO_GODOT_HOME="$HOME_DIR"
if [ "$(uname)" = "Darwin" ]; then USERDIR="$HOME_DIR/Library/Application Support/BoKo"; else USERDIR="$HOME_DIR/.local/share/BoKo"; fi
CHECKS=0; FAILED=0
check() {   # check <name> <0|1 ok> <detail>
  CHECKS=$((CHECKS + 1))
  if [ "$2" = "0" ]; then echo "INSTANCE_HARNESS CHECK $1 PASS $3"; else FAILED=$((FAILED + 1)); echo "INSTANCE_HARNESS CHECK $1 FAIL $3"; fi
}
snapshot() {   # snapshot <out.json> — USERDIR 아래 파일마다 크기·수정 시각(ns)·SHA-256
  python3 -I - "$USERDIR" "$1" <<'PY'
import hashlib, json, os, sys
root, out = sys.argv[1], sys.argv[2]
files = {}
for d, _, names in os.walk(root):
    for n in names:
        p = os.path.join(d, n)
        rel = os.path.relpath(p, root).replace(os.sep, "/")
        st = os.stat(p)
        with open(p, "rb") as f:
            files[rel] = {"size": st.st_size, "mtime_ns": st.st_mtime_ns, "sha256": hashlib.sha256(f.read()).hexdigest()}
json.dump(files, open(out, "w"), indent=1, sort_keys=True)
PY
}
owner_field() {   # owner_field <field> — boko.lock/owner.json 값(없으면 빈 줄)
  python3 -I - "$USERDIR/boko.lock/owner.json" "$1" <<'PY'
import json, sys
try:
    print(json.load(open(sys.argv[1])).get(sys.argv[2], ""))
except Exception:
    print("")
PY
}
probe_ok() {   # probe_ok <log> <boot|quit> — 그 순간의 save_now가 OK(0)이고 충돌 아님
  grep -Eq "dev save probe .*\"conflict\":false,\"result\":0,\"tag\":\"$2\"" "$1"
}
slot_mtime() {   # 진행 저장 파일 수정 시각(ns) — 없으면 빈 줄
  python3 -I -c 'import os,sys; p=sys.argv[1]; print(os.stat(p).st_mtime_ns if os.path.exists(p) else "")' "$USERDIR/saves/slot_1.json"
}
conflict_copies() {   # 충돌 사본 수(SM-8 — slot_1.<conflict-…>)
  ls "$USERDIR/saves" 2>/dev/null | grep -c 'conflict'
}
wait_marker() {   # wait_marker <log> <grep -E 패턴> <초>
  local i=0
  while [ "$i" -lt $(($3 * 10)) ]; do
    grep -Eq "$2" "$1" 2>/dev/null && return 0
    sleep 0.1; i=$((i + 1))
  done
  return 1
}
stop_watchdog() { pkill -P "$WD" 2>/dev/null; { kill "$WD"; wait "$WD"; } 2>/dev/null; }
MENU_MARK='transition finished .*"kind":"main_menu"'
A_SEC=15
# ---------------------------------------------------------------- A 시작(백그라운드 — g가 exec하므로 $!가 Godot PID) + 감시견
"$G" --headless --path "$REPO" -- --auto-quit=$A_SEC --save-probe > "$OUT/a.log" 2>&1 < /dev/null &
A_PID=$!
( sleep $((A_SEC + 90)); kill -9 "$A_PID" 2>/dev/null ) 2>/dev/null &
WD=$!
if wait_marker "$OUT/a.log" "$MENU_MARK" 60; then check a_main_menu 0 "A reached the main menu"; else
  check a_main_menu 1 "A did not reach the main menu (see a.log)"; kill -9 "$A_PID" 2>/dev/null; stop_watchdog
  echo "INSTANCE_HARNESS RESULT: FAIL mode=$MODE checks=$CHECKS failed=$FAILED"; exit 1
fi
A_TOKEN="$(owner_field token)"; A_STARTED="$(owner_field started_unix)"; A_OWNER_PID="$(owner_field pid)"
[ -n "$A_TOKEN" ] && check a_lock 0 "boko.lock/owner.json written by A (token ${A_TOKEN:0:6}…)" || check a_lock 1 "no owner.json after A boot"
if wait_marker "$OUT/a.log" 'dev save probe .*"tag":"boot"' 30 && probe_ok "$OUT/a.log" boot && [ -n "$(slot_mtime)" ]; then
  check a_boot_save 0 "A saved progress after boot (save_now OK, saves/slot_1.json)"
else
  check a_boot_save 1 "A boot save probe not OK: $(grep 'dev save probe' "$OUT/a.log" | head -1)"
fi
A_SAVE_MTIME="$(slot_mtime)"

if [ "$MODE" = "refuse" ]; then
  snapshot "$OUT/before.json"
  "$TO" 60 "$G" --headless --path "$REPO" -- --auto-quit=2 > "$OUT/b.log" 2>&1 < /dev/null
  B_EXIT=$?
  snapshot "$OUT/after.json"
  [ "$B_EXIT" = "0" ] && check b_exit 0 "B exited by itself (exit 0)" || check b_exit 1 "B exit=$B_EXIT"
  grep -q 'already running' "$OUT/b.log" && grep -Eq 'transition finished .*"kind":"boot_error"' "$OUT/b.log" \
    && check b_boot_error 0 "B showed BOOT_ERROR already_running" || check b_boot_error 1 "no already_running BOOT_ERROR marker in b.log"
  grep -q '"code":"already_running"' "$OUT/b.log" && check b_marker_code 0 "already_running code logged" || check b_marker_code 1 "no already_running code"
  # B가 BoKo 파일에 쓴 바이트 0 — owner.json은 A의 하트비트(5 s)가 refreshed_unix를 바꿀 수 있어 token·pid·started_unix로 본다
  python3 -I - "$OUT/before.json" "$OUT/after.json" > "$OUT/diff.txt" <<'PY'
import json, sys
a, b = json.load(open(sys.argv[1])), json.load(open(sys.argv[2]))
boko = ["saves/slot_1.json", "saves/slot_1.json.tmp", "saves/slot_1.json.bak", "settings.json", "settings.json.tmp", "settings.json.bak", "logs/boko.log", "logs/module_report.json"]
bad = [f for f in boko if a.get(f) != b.get(f)]
new_logs = sorted(set(k for k in b if k.startswith("logs/")) ^ set(k for k in a if k.startswith("logs/")))
other = sorted(k for k in set(a) | set(b) if a.get(k) != b.get(k) and k not in boko and not k.startswith("boko.lock/") and not k.startswith("logs/"))
print("BOKO_CHANGED " + (",".join(bad) or "none"))
print("LOGS_DIFF " + (",".join(new_logs) or "none"))
print("OTHER_CHANGED " + (",".join(other) or "none"))
PY
  grep -q '^BOKO_CHANGED none$' "$OUT/diff.txt" && check b_wrote_nothing 0 "BoKo files unchanged (size·mtime·sha256)" || check b_wrote_nothing 1 "$(grep BOKO_CHANGED "$OUT/diff.txt")"
  grep -q '^LOGS_DIFF none$' "$OUT/diff.txt" && check logs_unchanged 0 "no new/renamed file in logs/" || check logs_unchanged 1 "$(grep LOGS_DIFF "$OUT/diff.txt")"
  echo "INSTANCE_HARNESS INFO $(grep OTHER_CHANGED "$OUT/diff.txt") (engine caches — not judged, U-AR-22)"
  [ "$(owner_field token)" = "$A_TOKEN" ] && [ "$(owner_field started_unix)" = "$A_STARTED" ] && [ "$(owner_field pid)" = "$A_OWNER_PID" ] \
    && check token_kept 0 "owner.json token/pid/started_unix still A's" || check token_kept 1 "owner.json changed owner"
  # A는 이후 정상 종료(--auto-quit → T16: flush → 잠금 해제 → quit 0)
  wait "$A_PID"; A_EXIT=$?
  stop_watchdog
  [ "$A_EXIT" = "0" ] && check a_exit 0 "A quit normally (exit 0)" || check a_exit 1 "A exit=$A_EXIT"
  grep -q 'auto-quit' "$OUT/a.log" && check a_t16 0 "A went through T16 (auto-quit)" || check a_t16 1 "no T16 line in a.log"
  [ ! -e "$USERDIR/boko.lock" ] && check a_released 0 "A released the lock" || check a_released 1 "boko.lock left after A quit"
  grep -q '\[BoKo ERROR\]' "$OUT/a.log" && check a_no_error 1 "A logged an ERROR" || check a_no_error 0 "A BokoLog ERROR 0"
  # QD-13 "A는 이후 저장·종료 정상": 거부된 B 뒤에도 A의 T16 직전 저장이 PRIMARY에 됨(충돌 사본 0)
  if probe_ok "$OUT/a.log" quit && [ "$(slot_mtime)" != "$A_SAVE_MTIME" ] && [ "$(conflict_copies)" = "0" ]; then
    check a_saves_after_refusal 0 "A saved again before quitting (save_now OK, slot_1.json updated, conflict copies 0)"
  else
    check a_saves_after_refusal 1 "A quit save: $(grep 'dev save probe .*"tag":"quit"' "$OUT/a.log" | head -1) conflicts=$(conflict_copies)"
  fi
else
  kill -9 "$A_PID" 2>/dev/null; wait "$A_PID" 2>/dev/null
  stop_watchdog
  [ "$(owner_field token)" = "$A_TOKEN" ] && check lock_left 0 "killed A left boko.lock/owner.json" || check lock_left 1 "no lock left after SIGKILL"
  sleep "$STALE_WAIT"
  "$TO" 60 "$G" --headless --path "$REPO" -- --auto-quit=2 --save-probe > "$OUT/b.log" 2>&1 < /dev/null
  B_EXIT=$?
  [ "$B_EXIT" = "0" ] && check b_exit 0 "B exit 0" || check b_exit 1 "B exit=$B_EXIT"
  # IT-SL-12 "정상 부팅·저장": 회수한 B의 저장이 PRIMARY에 됨(A가 남긴 잠금·지문 처리로 충돌 사본으로 새지 않음)
  if probe_ok "$OUT/b.log" boot && probe_ok "$OUT/b.log" quit && [ "$(slot_mtime)" != "$A_SAVE_MTIME" ] && [ "$(conflict_copies)" = "0" ]; then
    check b_saves_after_reclaim 0 "B saved progress after reclaiming the lock (boot·quit save_now OK, slot_1.json updated, conflict copies 0)"
  else
    check b_saves_after_reclaim 1 "B saves: $(grep 'dev save probe' "$OUT/b.log" | tr '\n' ' ') conflicts=$(conflict_copies)"
  fi
  N_STALE="$(grep -c 'lock_stale' "$OUT/b.log")"
  [ "$N_STALE" = "1" ] && check b_stale_warn 0 "WARN lock_stale x1" || check b_stale_warn 1 "lock_stale lines=$N_STALE"
  grep -Eq "$MENU_MARK" "$OUT/b.log" && check b_main_menu 0 "B booted to the main menu" || check b_main_menu 1 "B did not reach the main menu"
  grep -q '\[BoKo ERROR\]' "$OUT/b.log" && check b_no_error 1 "B logged an ERROR" || check b_no_error 0 "B BokoLog ERROR 0"
  [ ! -e "$USERDIR/boko.lock" ] && check b_released 0 "B released its lock" || check b_released 1 "boko.lock left after B quit"
fi
R=PASS; [ "$FAILED" -gt 0 ] && R=FAIL
echo "INSTANCE_HARNESS RESULT: $R mode=$MODE checks=$CHECKS failed=$FAILED"
[ "$R" = "PASS" ]
