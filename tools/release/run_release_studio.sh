#!/bin/bash
# 릴리스 앱에서 스튜디오 걷기(STUDIO.md S-1 · S-5의 출시 몫 — Core 0.4.0). macOS 전용. run_release_flow.sh(섬 넷)가 보지 않는 스튜디오를 본다.
# 출시 dmg에서 꺼낸 앱 사본을 네트워크를 막은 채(sandbox-exec) 격리 HOME에서 실제 창으로 세 번 켠다:
#   1) st_make         첫 섬을 끝낸 저장에서 만들기 · 풀기 · 이름 짓기 · 되돌리기
#   2) st_again        같은 HOME으로 다시 켬 — 그대로 있는지 · 다시 풀기 · 복사 · 지우고 되돌리기 · 섬 진행이 같은지
#   3) st_again_moved  다른 HOME에 saves와 studio 폴더만 옮긴 뒤 켬(설치 안내 5절 "다른 컴퓨터로 기록 옮기기")
# 대본 = 저장소의 st_plans.gd(run_studio_walk.sh와 같음). 게임에 붙이는 길 = flow_probe.gd(앱 사본 옆 override.cfg — 출시 바이트는 그대로).
# 사용: tools/release/run_release_studio.sh --release build/release/<판> [--size 1280x720]
# 산출물: build/evidence/STUDIO/release/<UTC시각>-<판>/(git 무시). 지우는 것 없음 — 앱 사본은 임시 폴더에 남는다.
# 마지막 줄: `RELEASE_STUDIO RESULT: PASS|FAIL|WAITING …` → 0 · 1 · 5
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../.." && pwd)"
RELEASE=""; SIZE="1280x720"
while [ $# -gt 0 ]; do
  case "$1" in
    --release) RELEASE="${2:-}"; shift 2 ;; --size) SIZE="$2"; shift 2 ;;
    *) echo "usage: run_release_studio.sh --release build/release/<version> [--size WxH]" >&2; exit 2 ;;
  esac
done
[ "$(uname -s)" = "Darwin" ] || { echo "macOS only" >&2; exit 2; }
TOOL=(python3 -I "$HERE/package_release.py")
MOUNT=""; LOCK=""; EXE=""
cleanup() {
  [ -z "$EXE" ] || pkill -f "^$EXE" 2>/dev/null          # 이 점검이 켠 사본만(임시 폴더 안 경로)
  [ -z "$MOUNT" ] || hdiutil detach "$MOUNT" -force >/dev/null 2>&1
  [ -z "$LOCK" ] || rmdir "$LOCK" 2>/dev/null
}
trap cleanup EXIT
fail() { echo "RELEASE_STUDIO RESULT: FAIL reason=$1"; exit 1; }
wait_state() { echo "RELEASE_STUDIO RESULT: WAITING reason=$1"; exit 5; }
field() { python3 -I -c 'import json,sys
v=json.load(open(sys.argv[1],encoding="utf-8"))
for k in sys.argv[2].split("."): v=v[k]
print(v)' "$RELEASE/release_manifest.json" "$1"; }

[ -d "$RELEASE" ] || fail "release_folder_missing"
RELEASE="$(cd "$RELEASE" && pwd)"
"${TOOL[@]}" --verify "$RELEASE" >/dev/null || fail "package_verify"
COMMIT="$(field commit)"; VERSION="$(field core_version)"; PACKAGE="$(field packages.macos.name)"
! ioreg -n Root -d1 | grep -q '"CGSSessionScreenIsLocked"=Yes' || wait_state "screen_locked"
IDLE=$(( $(ioreg -c IOHIDSystem -d 4 | sed -n 's/.*"HIDIdleTime" = \([0-9]*\).*/\1/p' | head -n 1) / 1000000000 ))
[ "$IDLE" -ge 90 ] || wait_state "human_input_${IDLE}s_ago"
WLOCK="$(git -C "$REPO" rev-parse --path-format=absolute --git-common-dir)/boko_windowed.lock"
mkdir "$WLOCK" 2>/dev/null || wait_state "windowed_lock_held"
LOCK="$WLOCK"

OUT="$REPO/build/evidence/STUDIO/release/$(date -u +%Y%m%dT%H%M%SZ)-$VERSION"
WORK="$(mktemp -d)"; HOME_A="$WORK/a"; HOME_B="$WORK/b"; DATA="Library/Application Support/BoKo"
mkdir -p "$OUT" "$WORK/game" "$HOME_A/tmp" "$HOME_B/tmp" "$HOME_B/$DATA"
MOUNT="$(mktemp -d)"
hdiutil attach -readonly -nobrowse -noautoopen -mountpoint "$MOUNT" "$RELEASE/$PACKAGE" >/dev/null 2>&1 || fail "dmg_attach"
ditto "$MOUNT/BoKo.app" "$WORK/game/BoKo.app" || fail "copy_app"
hdiutil detach "$MOUNT" >/dev/null 2>&1 || hdiutil detach "$MOUNT" -force >/dev/null 2>&1; MOUNT=""
GAME="$WORK/game/BoKo.app"; BIN="$GAME/Contents/MacOS"; EXE="$(find "$BIN" -type f -maxdepth 1)"
BEFORE="$("${TOOL[@]}" --tree-hash "$GAME")"

GODOT_BIN="${GODOT_BIN:-$(command -v godot)}"
"$GODOT_BIN" --headless --path "$REPO" --script res://tools/release/make_flow_pack.gd -- "$WORK/flow.pck" > "$OUT/pack.log" 2>&1 || fail "flow_pack"
# 시작 저장 = 첫 섬을 끝낸 저장(run_p4_flow.sh의 st_make와 같은 함수). 앱이 아니라 저장소의 엔진이 격리 HOME에 쓴다
printf 'extends SceneTree\n\nfunc _init() -> void:\n\tvar main: GDScript = load("res://tools/development/auto_playcheck/p4_main.gd")\n\tvar ok: bool = main.call(&"seed_worlds_done", "user://", int(Time.get_unix_time_from_system()), 1)\n\tprint("SEED ok=%%s" %% ok)\n\tquit(0 if ok else 1)\n' > "$WORK/seed.gd"
HOME="$HOME_A" "$GODOT_BIN" --headless --path "$REPO" --script "$WORK/seed.gd" > "$OUT/seed.log" 2>&1 || fail "seed_save"
[ -f "$HOME_A/$DATA/saves/slot_1.json" ] || fail "seed_save_missing"
printf '(version 1)\n(allow default)\n(deny network*)\n' > "$WORK/offline.sb"

run() { # $1 이름, $2 대본, $3 HOME → 0 = 통과
  local d="$OUT/$1" code verdict errors
  mkdir -p "$d"
  printf '; BoKo release studio check only - never part of a package\n[autoload]\n\nBoKoReleaseFlow="*%s"\n\n[boko_flow]\n\nmode="plan"\npack="%s"\nargs=PackedStringArray("--out=%s", "--plan=%s")\n' \
    "$HERE/flow_probe.gd" "$WORK/flow.pck" "$d" "$2" > "$BIN/override.cfg"
  env -i PATH=/usr/bin:/bin HOME="$3" TMPDIR="$3/tmp" LANG=ko_KR.UTF-8 \
    /usr/bin/sandbox-exec -f "$WORK/offline.sb" /usr/bin/perl "$REPO/tools/ci/to" 900 "$EXE" --verbose --windowed --resolution "$SIZE" > "$d/stdout.log" 2> "$d/stderr.log" < /dev/null
  code=$?
  cat "$d/stderr.log" >> "$d/stdout.log"
  cp "$3/$DATA"/logs/boko*.log "$d/" 2>/dev/null
  printf '{ "plan": "%s", "fault": "", "headless": false, "size": "%s", "commit": "%s", "exit": %s }\n' "$2" "$SIZE" "${COMMIT:0:7}" "$code" > "$d/launch.json"
  verdict="$(python3 -I "$REPO/tools/development/auto_playcheck/analyze_p4_flow.py" "$d" --exit "$code" | tail -n 1)"
  [ -s "$d/stdout.log" ] && [ -s "$d/boko.log" ] || { echo "[studio] $1 exit=$code logs_missing"; return 1; }   # 없는 기록은 깨끗한 기록이 아니다(BUG-0141)
  errors="$(cat "$d/stdout.log" "$d"/boko*.log | grep -c 'ERROR')"
  echo "[studio] $1 exit=$code errors=$errors :: $verdict"
  case "$verdict" in *"RESULT: PASS"*) [ "$code" = 0 ] && [ "$errors" = 0 ] ;; *) false ;; esac
}
files() { find "$1/$DATA/studio" -maxdepth 1 -name 'st_*.json' 2>/dev/null | wc -l | tr -d ' '; }
A=FAIL; B=FAIL; C=FAIL
run st_make st_make "$HOME_A" && A=PASS
MADE="$(files "$HOME_A")"
cp -R "$HOME_A/$DATA/saves" "$HOME_A/$DATA/studio" "$HOME_B/$DATA/" 2>/dev/null
cp "$HOME_A/$DATA/st_progress.json" "$HOME_B/$DATA/" 2>/dev/null          # 대본이 섬 진행을 견주려고 적어 둔 쪽지(게임 파일 아님)
run st_again st_again "$HOME_A" && B=PASS
run st_again_moved st_again "$HOME_B" && C=PASS
SAME="$([ -n "$BEFORE" ] && mv "$BIN/override.cfg" "$WORK/override.last.cfg" && [ "$("${TOOL[@]}" --tree-hash "$GAME")" = "$BEFORE" ] && echo yes || echo no)"
R=FAIL; [ "$A$B$C$SAME" = PASSPASSPASSyes ] && [ "$MADE" = 1 ] && R=PASS
echo "RELEASE_STUDIO RESULT: $R make=$A again=$B moved=$C made_files=$MADE app_unchanged=$SAME version=$VERSION commit=${COMMIT:0:7} out=${OUT#"$REPO"/}"
[ $R = PASS ]
