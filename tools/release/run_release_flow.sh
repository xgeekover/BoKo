#!/bin/bash
# 릴리스 앱 자동 대리 점검(TEST_PLAN 7.2절 AUTO-P8-01 · AUTO-P8-02 — D-052 · Queen D-178). macOS 전용. MAN-P8-01 · 02(사람)를 대신하지 않는다.
# 출시 dmg에서 꺼낸 앱 **사본**을 바이트 그대로 두고, 네트워크를 막은 채(sandbox-exec) 격리 HOME에서 실제 창으로 돌린다:
#   1) plan    빈 저장 → 언어 카드 → 네 섬 44스테이지를 블록으로 조립 · 실행 → 저장 → 상점 · 설정 · 배움 노트 · 보호자 공간(대본 p6_full — 저장소와 같은 대본. `--plan p6_tour` = 첫 섬만)
#   2) second  1)이 도는 동안 같은 HOME으로 두 번째 실행 → 막히는지(held)
#   3) resume  끝낸 뒤 같은 HOME으로 다시 켬 → 「이어하기」가 보임 · 언어를 바꿨다가 되돌림 · 이어하기로 들어감
#   3-1) move  다른 빈 HOME에서 한 번 켰다 끈 뒤 saves 폴더만 옮겨 넣고 다시 켬 → 「이어하기」(설치 안내 5절 "다른 컴퓨터로 기록 옮기기")
#   4) 도는 동안 2초마다 그 프로세스가 연 인터넷 소켓 수 · 로그 개인정보(사용자 이름 · 집 경로 · 컴퓨터 이름) · 게임 사본 바이트가 앞뒤로 같은지
#   5) 격리 속성(내려받은 파일 표시)을 붙인 사본을 spctl이 거부하는지 — 앱을 열지는 않는다. 서명이 온전한지 먼저 본다(깨진 서명도 "거부"다)
# 판정 = judge_flow.py(없는 증거는 통과가 아니다 — BUG-0141). 실행은 모두 창 닫기와 같은 길로 끝낸다. 집 폴더 이름에 가짜 사용자 이름을 심어 로그에 새는지 본다.
# 창 자물쇠 · 화면 안 잠김 · 사람 입력 없음 90 s가 맞을 때만. 운영체제 입력을 흉내 내지 않는다(대본 입력 = 게임 뷰포트 안).
# 사용: tools/release/run_release_flow.sh --release build/release/<판> [--plan p6_full|p6_tour]
# 산출물: <묶음>/flow/{plan,resume}/(사건 · 그림 · 요약) · <묶음>/AUTO-P8-01_macos_<날짜>.md · AUTO-P8-02_macos_<날짜>.md
# 마지막 줄: `RELEASE_FLOW RESULT: PASS|FAIL|WAITING …` → 0 · 1 · 5
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../.." && pwd)"
RELEASE=""; PLAN="p6_full"; SIZE="1920x1080"
while [ $# -gt 0 ]; do
  case "$1" in
    --release) RELEASE="${2:-}"; shift 2 ;; --plan) PLAN="$2"; shift 2 ;; --size) SIZE="$2"; shift 2 ;;
    *) echo "usage: run_release_flow.sh --release build/release/<version> [--plan P] [--size WxH]" >&2; exit 2 ;;
  esac
done
[ "$(uname -s)" = "Darwin" ] || { echo "macOS only" >&2; exit 2; }
case "$PLAN" in   # 대본마다 시간 한도 · 끝나고 저장에 남아야 하는 끝낸 스테이지 수 · 기록에 적을 이름
  p6_full) LIMIT=6000; NEED=44; WHAT="네 섬 44스테이지 처음부터 끝까지" ;;
  p6_tour) LIMIT=2400; NEED=12; WHAT="첫 섬 12스테이지" ;;
  *) echo "plan must be p6_full or p6_tour" >&2; exit 2 ;;
esac
TOOL=(python3 -I "$HERE/package_release.py")
MOUNT=""; WORK=""; LOCK=""; EXE=""
cleanup() {
  [ -z "$EXE" ] || pkill -f "^$EXE" 2>/dev/null          # 끊겼을 때 이 점검이 켠 사본만(임시 폴더 안 경로) 끝낸다 — 남의 게임은 건드리지 않는다
  [ -z "$MOUNT" ] || { hdiutil detach "$MOUNT" -force >/dev/null 2>&1; rmdir "$MOUNT" 2>/dev/null; }
  [ -z "$LOCK" ] || rmdir "$LOCK" 2>/dev/null
  [ -z "$WORK" ] || rm -rf "$WORK"
}
trap cleanup EXIT
fail() { echo "RELEASE_FLOW RESULT: FAIL reason=$1"; exit 1; }
wait_state() { echo "RELEASE_FLOW RESULT: WAITING reason=$1"; exit 5; }
field() { python3 -I -c 'import json,sys
v=json.load(open(sys.argv[1],encoding="utf-8"))
for k in sys.argv[2].split("."): v=v[k]
print(v)' "$RELEASE/release_manifest.json" "$1"; }

[ -d "$RELEASE" ] || fail "release_folder_missing"
RELEASE="$(cd "$RELEASE" && pwd)"
"${TOOL[@]}" --verify "$RELEASE" >/dev/null || fail "package_verify"
COMMIT="$(field commit)"; VERSION="$(field core_version)"; PACKAGE="$(field packages.macos.name)"; SHA="$(field packages.macos.sha256)"
! ioreg -n Root -d1 | grep -q '"CGSSessionScreenIsLocked"=Yes' || wait_state "screen_locked"
IDLE=$(( $(ioreg -c IOHIDSystem -d 4 | sed -n 's/.*"HIDIdleTime" = \([0-9]*\).*/\1/p' | head -n 1) / 1000000000 ))
[ "$IDLE" -ge 90 ] || wait_state "human_input_${IDLE}s_ago"
WLOCK="$(git -C "$REPO" rev-parse --path-format=absolute --git-common-dir)/boko_windowed.lock"
mkdir "$WLOCK" 2>/dev/null || wait_state "windowed_lock_held"
LOCK="$WLOCK"

WORK="$(mktemp -d "$(dirname "$RELEASE")/_flow.XXXXXX")"
CANARY="bokocanary$RANDOM$RANDOM"                       # 심어 둔 사용자 이름 — 게임 로그에 나오면 집 경로가 샌 것이다
HOME_A="$WORK/$CANARY/home"; HOME_B="$WORK/$CANARY/home2"; mkdir -p "$WORK/game" "$HOME_A/tmp"
MOUNT="$(mktemp -d)"
hdiutil attach -readonly -nobrowse -noautoopen -mountpoint "$MOUNT" "$RELEASE/$PACKAGE" >/dev/null 2>&1 || fail "dmg_attach"
ditto "$MOUNT/BoKo.app" "$WORK/game/BoKo.app" || fail "copy_app"
ditto "$MOUNT/BoKo.app" "$WORK/quarantined/BoKo.app" || fail "copy_app"
hdiutil detach "$MOUNT" >/dev/null 2>&1 || hdiutil detach "$MOUNT" -force >/dev/null 2>&1; rmdir "$MOUNT"; MOUNT=""
GAME="$WORK/game/BoKo.app"; BIN="$GAME/Contents/MacOS"; EXE="$(find "$BIN" -type f -maxdepth 1)"
BEFORE="$("${TOOL[@]}" --tree-hash "$GAME")"

# --- 격리 속성: 내려받은 앱으로 표시한 사본을 Gatekeeper가 거부하는가(열지 않음) ---
xattr -r -w com.apple.quarantine "0083;$(printf %x "$(date +%s)");Safari;" "$WORK/quarantined/BoKo.app"
codesign --verify --deep --strict "$WORK/quarantined/BoKo.app" >/dev/null 2>&1; SIGNED=$?
SPCTL="$(spctl --assess --type execute -v "$WORK/quarantined/BoKo.app" 2>&1 | sed "s#$WORK/quarantined/##g" | tr '\n' ' ')"
case "$SPCTL" in *rejected*) GATE="거부(rejected) — 가이드의 첫 실행 경고가 나오는 상태" ;; *) GATE="거부하지 않음" ;; esac

GODOT_BIN="${GODOT_BIN:-$(command -v godot)}"
"$GODOT_BIN" --headless --path "$REPO" --script res://tools/release/make_flow_pack.gd -- "$WORK/flow.pck" > "$WORK/pack.log" 2>&1 || fail "flow_pack"
printf '(version 1)\n(allow default)\n(deny network*)\n' > "$WORK/offline.sb"
OUT="$RELEASE/flow"; rm -rf "$OUT"; mkdir -p "$OUT/plan" "$OUT/resume" "$OUT/move"
run_game() { # $1 mode, $2 limit, $3 대본 인수(override.cfg의 배열 글), 나머지 = 엔진 인수. 게임은 켜질 때 override.cfg를 한 번 읽으므로 도는 게임에는 영향이 없다
  local mode="$1" limit="$2" script_args="$3"; shift 3
  printf '; BoKo release flow check only - never part of a package\n[autoload]\n\nBoKoReleaseFlow="*%s"\n\n[boko_flow]\n\nmode="%s"\npack="%s"\nargs=PackedStringArray(%s)\n' \
    "$HERE/flow_probe.gd" "$mode" "$WORK/flow.pck" "$script_args" > "$BIN/override.cfg"
  env -i PATH=/usr/bin:/bin HOME="$GAME_HOME" TMPDIR="$GAME_HOME/tmp" LANG=ko_KR.UTF-8 \
    /usr/bin/sandbox-exec -f "$WORK/offline.sb" /usr/bin/perl "$REPO/tools/ci/to" "$limit" "$EXE" "$@" < /dev/null
}
GAME_HOME="$HOME_A"; SOCK_MAX=0; SOCK_SAMPLES=0; SECOND="none"
watch() { # $1 = 실행 pid — 도는 동안 인터넷 소켓 수를 센다. 첫 표본 20개 뒤 두 번째 실행을 한 번 해 본다
  local n pid
  while kill -0 "$1" 2>/dev/null; do
    pid="$(pgrep -f "^$EXE" | head -n 1)"
    if [ -n "$pid" ]; then
      if [ "$(lsof -nP -p "$pid" 2>/dev/null | wc -l)" -gt 1 ]; then   # 그 프로세스를 정말 본 표본만 센다(lsof가 없거나 실패하면 0개로 보이므로)
        n="$(lsof -nP -a -i -p "$pid" 2>/dev/null | tail -n +2 | wc -l | tr -d ' ')"
        SOCK_SAMPLES=$((SOCK_SAMPLES + 1)); [ "$n" -le "$SOCK_MAX" ] || SOCK_MAX="$n"
      fi
      if [ "$SECOND" = "none" ] && [ "$SOCK_SAMPLES" -ge 20 ]; then
        run_game second 60 "" --headless > "$OUT/second.stdout.log" 2>&1
        SECOND="$(sed -n 's/.*mode=second outcome=\([a-z]*\).*/\1/p' "$OUT/second.stdout.log" | head -n 1)"; SECOND="${SECOND:-no_line}"
      fi
    fi
    sleep 2
  done
}
judge() { # $1 폴더 $2 종료 코드
  printf '{ "plan": "%s", "fault": "", "headless": false, "size": "%s", "commit": "%s", "exit": %s }\n' "$1" "$SIZE" "${COMMIT:0:7}" "$2" > "$OUT/$1/launch.json"
  python3 -I "$REPO/tools/development/auto_playcheck/analyze_p4_flow.py" "$OUT/$1" --exit "$2" | tail -n 1
}
join_err() { cat "$OUT/$1/stderr.log" >> "$OUT/$1/stdout.log"; rm -f "$OUT/$1/stderr.log"; }   # 한 파일에 바로 섞으면 줄이 서로 끊긴다. --verbose는 끝날 때 남은 것의 이름을 적게 하려고 켠다
keep_logs() { cp "$1"/logs/boko*.log "$OUT/$2/" 2>/dev/null; }   # 넘어간 로그(boko.1.log)까지. 없으면 판정이 떨어뜨린다
T0=$(date +%s)
run_game plan "$LIMIT" "\"--out=$OUT/plan\", \"--plan=$PLAN\", \"--save=empty\"" --verbose --windowed --resolution "$SIZE" > "$OUT/plan/stdout.log" 2> "$OUT/plan/stderr.log" &
RUN=$!; watch "$RUN"; wait "$RUN"; C1=$?; join_err plan
V1="$(judge plan "$C1")"; WALL=$(( $(date +%s) - T0 )); echo "[flow] plan exit=$C1 wall=${WALL}s second=$SECOND sockets=$SOCK_MAX/$SOCK_SAMPLES :: $V1"
USERDIR="$HOME_A/Library/Application Support/BoKo"
LOCK_LEFT="$([ -d "$USERDIR/boko.lock" ] && echo 남음 || echo 없음)"; rm -rf "$USERDIR/boko.lock"
keep_logs "$USERDIR" plan
STAGES="$(python3 -I - "$USERDIR" <<'PY'
import glob, json, sys
best = -1
for f in glob.glob(sys.argv[1] + "/**/*.json", recursive=True):
    try:
        d = json.load(open(f, encoding="utf-8"))
    except Exception:
        continue
    if isinstance(d, dict) and d.get("format") == "boko.save":
        best = max(best, sum(1 for s in ((d.get("progress") or d).get("stages") or {}).values() if s.get("completed")))
print(best)
PY
)"
run_game resume 180 "\"--out=$OUT/resume\"" --verbose --windowed --resolution "$SIZE" > "$OUT/resume/stdout.log" 2> "$OUT/resume/stderr.log" &
RUN=$!; watch "$RUN"; wait "$RUN"; C2=$?; join_err resume
V2="$(judge resume "$C2")"; RLINE="$(grep -h 'RELEASE_FLOW_PROBE mode=resume locale' "$OUT/resume/stdout.log" | head -n 1)"
echo "[flow] resume exit=$C2 stages_saved=$STAGES $RLINE :: $V2"
keep_logs "$USERDIR" resume
# --- 기록 옮기기: 새 컴퓨터처럼 빈 HOME에서 한 번 켰다 끄고, saves만 바꿔 넣은 뒤 다시 켠다 ---
GAME_HOME="$HOME_B"; mkdir -p "$GAME_HOME/tmp"; NEWDIR="$GAME_HOME/Library/Application Support/BoKo"
run_game second 60 "" --headless > "$OUT/move/first_open.stdout.log" 2>&1
FIRST="$(sed -n 's/.*mode=second outcome=\([a-z]*\).*/\1/p' "$OUT/move/first_open.stdout.log" | head -n 1)"
rm -rf "$NEWDIR/boko.lock" "$NEWDIR/saves"; cp -R "$USERDIR/saves" "$NEWDIR/saves" 2>/dev/null
run_game resume 180 "\"--out=$OUT/move\"" --verbose --windowed --resolution "$SIZE" > "$OUT/move/stdout.log" 2> "$OUT/move/stderr.log" &
RUN=$!; watch "$RUN"; wait "$RUN"; C3=$?; join_err move
V3="$(judge move "$C3")"; MLINE="$(grep -h 'RELEASE_FLOW_PROBE mode=resume locale' "$OUT/move/stdout.log" | head -n 1)"
keep_logs "$NEWDIR" move
echo "[flow] move exit=$C3 first_open=${FIRST:-none} $MLINE :: $V3"
rm -f "$BIN/override.cfg"
AFTER="$("${TOOL[@]}" --tree-hash "$GAME")"; SAME="$([ "$AFTER" = "$BEFORE" ] && echo 예 || echo 아니오)"
python3 -I - "$WORK/facts.json" "$C1" "$C2" "$C3" "$V1" "$V2" "$V3" "$FIRST" "$SECOND" "$STAGES" "$NEED" "$SOCK_MAX" "$SOCK_SAMPLES" "$BEFORE" "$AFTER" "$SPCTL" "$SIGNED" \
  "$CANARY" "$(id -un)" "$(hostname -s)" "$(scutil --get ComputerName 2>/dev/null)" <<'PY'
import json, sys
a = sys.argv[2:]
num = lambda v: int(v) if v.lstrip("-").isdigit() else None
json.dump({"exits": dict(zip(("plan", "resume", "move"), map(num, a[0:3]))), "verdicts": dict(zip(("plan", "resume", "move"), a[3:6])), "first": a[6], "second": a[7],
           "stages": num(a[8]), "need": num(a[9]), "sockets": num(a[10]), "samples": num(a[11]), "hash_before": a[12], "hash_after": a[13], "spctl": a[14],
           "signature": num(a[15]), "canary": a[16], "names": a[16:]}, open(sys.argv[1], "w", encoding="utf-8"), ensure_ascii=False)
PY
JUDGE="$(python3 -I "$HERE/judge_flow.py" --flow "$OUT" --facts "$WORK/facts.json" | tail -n 1)"; echo "[flow] $JUDGE"
part() { printf '%s\n' "$JUDGE" | sed -n "s/.*[ ]$1=\([^ ]*\).*/\1/p"; }
P1="$(part p1)"; P2="$(part p2)"; ERRS="$(part errors)"; KNOWN="$(part known)"; LEAKS="$(part leaks)"
SAVED="$(cd "$USERDIR" && ls -d saves logs settings.json 2>/dev/null | tr '\n' ' ')"
for d in plan resume move; do sed -i '' -e "s#$WORK#<work>#g" -e "s#$RELEASE#<release>#g" -e "s#$REPO#<repo>#g" "$OUT/$d/stdout.log" "$OUT/$d/events.jsonl" "$OUT/$d/summary.json" "$OUT/$d/summary.md" 2>/dev/null; done
NOW="$(date '+%Y-%m-%d %H:%M')"; DAY="$(date +%Y-%m-%d)"
head_rows() {
  echo "| 항목 | 값 |"; echo "|---|---|"
  echo "| 커밋 | $COMMIT |"; echo "| 빌드 | Core $VERSION · 출시 $PACKAGE(SHA-256 $SHA)에서 꺼낸 사본 — 앱 파일은 바이트 그대로 · 실행 파일 옆에 점검 대본을 붙이는 \`override.cfg\`를 두었다가 지움 |"
  echo "| 기기 | 개발 머신 · macOS $(sw_vers -productVersion) · $(uname -m) · 창 $SIZE |"
  echo "| 실행자 | 자동(tools/release/run_release_flow.sh) |"; echo "| 일시 | $NOW |"; echo "| 결과 | $1 |"
}
cell() { [ "$1" = PASS ] && echo 통과 || echo 실패; }
{ echo "# AUTO-P8-01 — 릴리스 앱 실행 자동 대리 점검(macOS)"; echo; head_rows "$(cell $P1)"; echo
  echo "| # | 확인 | 기대 | 결과 |"; echo "|---|---|---|---|"
  echo "| 1 | 내려받은 것으로 표시한 앱을 Gatekeeper가 막는가(spctl) · 서명은 온전한가(codesign) | 거부 · 온전 | $GATE · 서명 검사 종료 코드 $SIGNED |"
  echo "| 2 | 끝낸 뒤 다시 켜짐 · 저장 자리 | 켜짐 · 집 폴더 아래 Library/Application Support/BoKo | 종료 코드 $C2 · $SAVED |"
  echo "| 3 | 켜져 있을 때 두 번째 실행 | 막힘(held) | $SECOND |"
  echo "| 4 | 게임 로그에 사용자 이름(심어 둔 가짜 이름 포함) · 바깥 경로 · 컴퓨터 이름 | 0줄 | ${LEAKS}줄 |"
  echo "| 4-1 | 표준 출력과 게임 로그의 오류 줄(끝낼 때 엔진이 적는 줄까지) | 0줄 | ${ERRS}줄 · 따로 센 알려진 결함의 종료 줄 ${KNOWN}(BUG-0142 — 이야기 장면을 볼 때마다 작은 객체가 앱이 꺼질 때까지 남음. 남은 것의 이름과 개수가 그 결함과 똑같을 때만) |"
  echo "| 5 | 게임 사본 바이트 앞뒤 같음 | 예 | $SAME(내용 해시 ${BEFORE:0:16}…) |"; echo
  echo "세 실행 모두 창 닫기와 같은 길로 끝냈다. 첫 실행 뒤 인스턴스 잠금: $LOCK_LEFT."
  echo "자동 기록이다. 사람이 하는 실행 확인(MAN-P8-01)을 대신하지 않는다 — 경고 창을 사람이 지나가는 일은 보지 않았다."
} > "$RELEASE/AUTO-P8-01_macos_$DAY.md"
{ echo "# AUTO-P8-02 — 릴리스 앱 핵심 기능 자동 대리 점검(macOS · 네트워크 막음)"; echo; head_rows "$(cell $P2)"; echo
  echo "| # | 확인 | 결과 |"; echo "|---|---|---|"
  echo "| 1 | 시작 · 언어 카드 · 월드 선택 · 블록 조립 · 실행 · 보상 · 상점 · 설정 · 배움 노트 · 보호자 공간 — $WHAT(대본 $PLAN, ${WALL}초) | \`$V1\` |"
  echo "| 2 | 저장된 끝낸 스테이지 수 | $STAGES(기대 $NEED 이상) |"
  echo "| 3 | 다시 켜 「이어하기」 · 언어 바꾸고 되돌리기 | \`$V2\` · \`$RLINE\` |"
  echo "| 4 | 다른 빈 폴더에서 한 번 켠 뒤 saves 폴더만 옮김 → 「이어하기」 | \`$V3\` · \`$MLINE\` |"
  echo "| 5 | 네트워크 | sandbox-exec로 모두 막음 · 도는 동안 연 인터넷 소켓 최대 $SOCK_MAX(2초마다 · 그 프로세스를 본 표본 $SOCK_SAMPLES — 그 사이의 짧은 시도는 막히기만 하고 여기에 적히지 않는다) |"; echo
  echo "입력은 게임 화면 안으로 넣은 자동 입력이다. 재미 · 읽힘 · 손맛은 보지 못한다 — 사람 확인(MAN-P8-02)을 대신하지 않는다."
} > "$RELEASE/AUTO-P8-02_macos_$DAY.md"
R=PASS; [ "$P1$P2" = PASSPASS ] || R=FAIL
[ -n "$P1" ] || P1=NO_LINE; [ -n "$P2" ] || P2=NO_LINE
echo "RELEASE_FLOW RESULT: $R auto_p8_01=$P1 auto_p8_02=$P2 stages=$STAGES second=$SECOND sockets=$SOCK_MAX leaks=$LEAKS errors=$ERRS known=$KNOWN wall=${WALL}s"
[ "$R" = PASS ]
