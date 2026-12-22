#!/bin/bash
# 릴리스 스모크(TEST_PLAN 6.2절 REQ-PROC-182 ⓐ · 7.2절 SMOKE · D-166 결정 2 — P8-P). macOS · Linux 공용. Windows는 smoke_release.ps1 초안.
# 출시 **패키지 파일**(dmg · tar.gz)에서 게임을 꺼내 격리 HOME에서 켜 보고 로그를 읽는다. 진짜 사용자 저장 폴더는 읽지도 쓰지도 않는다.
#
# 하는 일:
#   1) 묶음 검사  package_release.py --verify(패키지 해시 = SHA256SUMS = manifest)
#   2) 꺼내기     패키지에서 사본을 만들고 파일 목록 해시를 적는다(macOS는 codesign 확인도)
#   3) as_shipped 아무것도 더하지 않은 사본을 --headless --quit-after로 켠다(가족이 받는 바이트 그대로)
#   4) harness    실행 파일 옆에 override.cfg(→ smoke_probe.gd)를 두고 한 번 더 — 엔진 안에서 본 상태 · 창 닫기와 같은 정상 종료. 끝나면 override.cfg를 지운다
#   5) windowed   (--windowed일 때만) 사본을 실제 창으로 짧게. 창 자물쇠(git 공통 폴더 boko_windowed.lock) · 화면 안 잠김 · 사람 입력 없음 90 s가 맞을 때만 —
#                 아니면 돌리지 않고 "창 실행 대기"(실패가 아니다)
#   6) 되돌림     남은 인스턴스 잠금(boko.lock — --quit-after는 앱 종료 길을 건너뛴다)을 치우고, 사본의 파일 목록 해시가 처음과 같은지 · 패키지 해시가 그대로인지 확인
#   7) 기록       <묶음>/SMOKE_<os>_<날짜>.md(TEST_PLAN 7.1절 칸). 저장소에 넣는 것은 package_release.sh --install-records
# 실행마다 HOME이 새 폴더라 잠금이 다음 실행을 막지 않는다. 로그 판정 = judge_smoke.py(오류 줄 허용 목록 없음).
# 사용: tools/release/smoke_release.sh --release build/release/<판> [--windowed] [--keep-work]
# 마지막 줄: `RELEASE_SMOKE RESULT: PASS|TEST_ONLY|FAIL os=<os> runs=<n> windowed=<pass|waiting:<까닭>|not_requested|fail> …`
# 종료: 0 PASS · 1 FAIL · 2 사용법 · 3 TEST_ONLY(시험용 묶음) · 5 헤드리스는 통과했으나 창 실행 대기.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
RELEASE=""; WINDOWED=0; KEEP=0
while [ $# -gt 0 ]; do
  case "$1" in
    --release) RELEASE="${2:-}"; shift 2 || shift ;;
    --windowed) WINDOWED=1; shift ;;
    --keep-work) KEEP=1; shift ;;
    *) RELEASE=""; break ;;
  esac
done
[ -n "$RELEASE" ] || { echo "usage: smoke_release.sh --release build/release/<version> [--windowed] [--keep-work]" >&2; exit 2; }
case "$(uname -s)" in Darwin) OS="macos" ;; Linux) OS="linux" ;; *) echo "RELEASE_SMOKE RESULT: FAIL reason=unsupported_os"; exit 1 ;; esac
TOOL=(python3 -I "$HERE/package_release.py")
QUIT_HEADLESS=300
QUIT_WINDOWED=480
WORK=""; LOCK=""; MOUNT=""
say() { echo "[smoke] $*"; }
cleanup() {
  if [ -n "$MOUNT" ]; then hdiutil detach "$MOUNT" -force >/dev/null 2>&1; rmdir "$MOUNT" 2>/dev/null; fi
  [ -z "$LOCK" ] || rmdir "$LOCK" 2>/dev/null
  if [ -n "$WORK" ] && [ "$KEEP" -eq 0 ]; then rm -rf "$WORK"; fi
}
trap cleanup EXIT
fail() { echo "RELEASE_SMOKE RESULT: FAIL os=$OS reason=$1"; exit 1; }
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
field() { python3 -I -c 'import json,sys
v=json.load(open(sys.argv[1],encoding="utf-8"))
for k in sys.argv[2].split("."): v=v[k]
print(str(v).lower() if isinstance(v,bool) else v)' "$RELEASE/release_manifest.json" "$1"; }

# --- 1) 묶음 검사 ---------------------------------------------------------------------------------------------------------------------------
[ -d "$RELEASE" ] || fail "release_folder_missing"
RELEASE="$(cd "$RELEASE" && pwd)"
"${TOOL[@]}" --verify "$RELEASE" || fail "package_verify"
COMMIT="$(field commit)"; VERSION="$(field core_version)"; DIRTY="$(field git_dirty)"
PACKAGE="$(field "packages.$OS.name")"
PACKAGE_SHA="$(field "packages.$OS.sha256")"
MODULES="$(field module_full | sed -n 's/.* loaded=\([0-9][0-9]*\).*/\1/p')"
[ -n "$MODULES" ] || fail "module_count_unknown"
WORK="$(mktemp -d "$(dirname "$RELEASE")/_smoke.XXXXXX")" || fail "work_folder"
case "$WORK" in "${HOME:-/nonexistent}"/Library/*) fail "work_folder_in_user_library" ;; esac

# --- 2) 꺼내기 ------------------------------------------------------------------------------------------------------------------------------
mkdir -p "$WORK/game" "$WORK/logs"
if [ "$OS" = "macos" ]; then
  MOUNT="$(mktemp -d)"                                             # 외장 디스크 위 폴더에는 macOS가 붙여 주지 않는다 → 시스템 임시 폴더
  hdiutil attach -readonly -nobrowse -noautoopen -mountpoint "$MOUNT" "$RELEASE/$PACKAGE" > "$WORK/logs/attach.log" 2>&1 || fail "dmg_attach"
  IN_PACKAGE="$("${TOOL[@]}" --tree-hash "$MOUNT/BoKo.app")" || fail "tree_hash"
  ditto "$MOUNT/BoKo.app" "$WORK/game/BoKo.app" || fail "copy_app"
  hdiutil detach "$MOUNT" > /dev/null 2>&1 || hdiutil detach "$MOUNT" -force > /dev/null 2>&1 || fail "dmg_detach"
  rmdir "$MOUNT"
  MOUNT=""
  GAME="$WORK/game/BoKo.app"
  BIN_DIR="$GAME/Contents/MacOS"
  EXE="$(find "$BIN_DIR" -type f -maxdepth 1)"
  codesign --verify --deep --strict "$GAME" || fail "codesign"
  USER_DIR="Library/Application Support/BoKo"
else
  tar -xzf "$RELEASE/$PACKAGE" -C "$WORK/game" || fail "untar"
  GAME="$WORK/game/BoKo"
  BIN_DIR="$GAME"
  EXE="$GAME/BoKo.x86_64"
  IN_PACKAGE="$("${TOOL[@]}" --tree-hash "$GAME")" || fail "tree_hash"
  USER_DIR=".local/share/BoKo"
fi
[ -x "$EXE" ] || fail "executable_missing"
BEFORE="$("${TOOL[@]}" --tree-hash "$GAME")" || fail "tree_hash"
[ "$BEFORE" = "$IN_PACKAGE" ] || fail "copy_differs_from_package"
[ ! -e "$BIN_DIR/override.cfg" ] || fail "override_in_package"
say "game copy = package contents ($BEFORE)"

# --- 실행 하나: $1 = 이름, $2 = headless|windowed, 나머지 = 판정 선택지. 결과 줄을 RUNS에 모은다 -------------------------------------------------
RUNS=(); BAD=0; LOCKS=""
one_run() {
  local label="$1" mode="$2" home="$WORK/home_$1" out="$WORK/logs/$1.stdout.log" code line
  shift 2
  mkdir -p "$home/.local/share" "$home/.config" "$home/tmp"
  local args=(--quit-after "$QUIT_WINDOWED")
  [ "$mode" = "windowed" ] || args=(--headless --quit-after "$QUIT_HEADLESS")
  case " $* " in *" --probe "*) args=(--headless) ;; esac          # 하네스는 스스로 창 닫기 알림으로 끝낸다
  local env_run=(env -i PATH=/usr/bin:/bin HOME="$home" TMPDIR="$home/tmp" LANG=en_US.UTF-8 XDG_DATA_HOME="$home/.local/share" XDG_CONFIG_HOME="$home/.config")
  [ "$OS" = "macos" ] || env_run+=(DISPLAY="${DISPLAY:-}" WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-}" XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-}")
  "${env_run[@]}" /usr/bin/perl "$REPO/tools/ci/to" 90 "$EXE" "${args[@]}" < /dev/null > "$out" 2>&1
  code=$?
  # 게임이 격리 HOME 밖에 쓰고 있다면 여기에 로그가 없다 → judge가 log_missing으로 떨어뜨린다
  cp "$home/$USER_DIR/logs/boko.log" "$WORK/logs/$label.boko.log" 2>/dev/null
  cp "$home/$USER_DIR/logs/module_report.json" "$WORK/logs/$label.module_report.json" 2>/dev/null
  line="$(python3 -I "$HERE/judge_smoke.py" --label "$label" --exit "$code" --stdout "$out" --log "$WORK/logs/$label.boko.log" \
    --report "$WORK/logs/$label.module_report.json" --modules "$MODULES" "$@")" || BAD=1
  if [ -d "$home/$USER_DIR/boko.lock" ]; then
    rm -rf "$home/$USER_DIR/boko.lock"
    LOCKS="$LOCKS $label:left_and_removed"
    case " $* " in *" --probe "*) line="$line lock=left"; BAD=1 ;; esac      # 정상 종료 길은 잠금을 스스로 풀어야 한다
  else
    LOCKS="$LOCKS $label:none_left"
  fi
  RUNS+=("$line")
  say "$line"
}

one_run as_shipped headless
OVERRIDE="$BIN_DIR/override.cfg"
printf '; BoKo release smoke only (tools/release/smoke_release.sh) - never part of a package\n[autoload]\n\nBoKoReleaseSmoke="*%s"\n' "$HERE/smoke_probe.gd" > "$OVERRIDE"
one_run harness headless --probe
rm -f "$OVERRIDE"

# --- 창 실행(조건이 맞을 때만) ------------------------------------------------------------------------------------------------------------------
WINDOW_STATE="not_requested"
if [ "$WINDOWED" -eq 1 ]; then
  WINDOW_STATE=""
  if [ "$OS" = "macos" ]; then
    if ioreg -n Root -d1 | grep -q '"CGSSessionScreenIsLocked"=Yes'; then WINDOW_STATE="waiting:screen_locked"; fi
    IDLE_S="$(ioreg -c IOHIDSystem -d 4 | sed -n 's/.*"HIDIdleTime" = \([0-9]*\).*/\1/p' | head -n 1)"
    IDLE_S=$(( ${IDLE_S:-0} / 1000000000 ))
    [ -n "$WINDOW_STATE" ] || [ "$IDLE_S" -ge 90 ] || WINDOW_STATE="waiting:human_input_${IDLE_S}s_ago"
  fi
  if [ -z "$WINDOW_STATE" ]; then
    WLOCK="$(git -C "$REPO" rev-parse --path-format=absolute --git-common-dir)/boko_windowed.lock"
    if mkdir "$WLOCK" 2>/dev/null; then
      LOCK="$WLOCK"
      one_run windowed windowed --windowed
      rmdir "$LOCK"; LOCK=""
      case "${RUNS[${#RUNS[@]}-1]}" in "SMOKE_RUN windowed PASS"*) WINDOW_STATE="pass" ;; *) WINDOW_STATE="fail" ;; esac
    else
      WINDOW_STATE="waiting:windowed_lock_held"
    fi
  fi
fi

# --- 되돌림 확인 -----------------------------------------------------------------------------------------------------------------------------
AFTER="$("${TOOL[@]}" --tree-hash "$GAME")"
[ "$AFTER" = "$BEFORE" ] || { say "game copy changed during the run"; BAD=1; }
[ "$(sha "$RELEASE/$PACKAGE")" = "$PACKAGE_SHA" ] || { say "package file changed"; BAD=1; }
if [ "$OS" = "macos" ]; then codesign --verify --deep --strict "$GAME" || BAD=1; fi

# --- 기록 ----------------------------------------------------------------------------------------------------------------------------------
if [ "$BAD" -ne 0 ]; then VERDICT="FAIL"; CELL="실패"
elif [ "$DIRTY" = "true" ]; then VERDICT="TEST_ONLY"; CELL="시험용 묶음(출시 아님) — 로그 검사는 통과"
else VERDICT="PASS"; CELL="통과"; fi
case "$WINDOW_STATE" in
  pass) WINDOW_CELL="통과" ;; fail) WINDOW_CELL="실패" ;; not_requested) WINDOW_CELL="돌리지 않음(헤드리스만)" ;;
  *) WINDOW_CELL="창 실행 대기(${WINDOW_STATE#waiting:}) — 돌리지 않음" ;;
esac
RECORD="$RELEASE/SMOKE_${OS}_$(date +%Y-%m-%d).md"
if [ "$OS" = "macos" ]; then HOST_OS="macOS $(sw_vers -productVersion) · $(uname -m)"; else HOST_OS="Linux $(uname -r) · $(uname -m)"; fi
{
  echo "# SMOKE — 릴리스 빌드 자동 스모크($OS)"
  echo
  echo "| 항목 | 값 |"
  echo "|---|---|"
  echo "| 커밋 | $COMMIT |"
  echo "| 빌드 | Core $VERSION · 릴리스 패키지에서 꺼낸 사본(바이트 그대로) |"
  echo "| 패키지 | $PACKAGE |"
  echo "| 패키지 SHA-256 | $PACKAGE_SHA |"
  echo "| 기기 | 개발 머신 · $HOST_OS |"
  echo "| 실행자 | 자동(tools/release/smoke_release.sh) |"
  echo "| 일시 | $(date '+%Y-%m-%d %H:%M') |"
  echo "| 결과 | $CELL |"
  echo "| 창 실행 | $WINDOW_CELL |"
  echo "| 남은 인스턴스 잠금 | ${LOCKS# } |"
  echo "| 게임 바이트 | 실행 앞뒤 같음: $([ "$AFTER" = "$BEFORE" ] && echo 예 || echo 아니오) (파일 목록 해시 $BEFORE) |"
  echo
  echo "자동 기록이다. 사람이 하는 실행 확인(MAN-P8-01)을 대신하지 않는다."
  echo
  echo '```'
  for r in "${RUNS[@]}"; do echo "$r"; done
  echo '```'
} > "$RECORD"
"${TOOL[@]}" --check-record "$RECORD" || { rm -f "$RECORD"; fail "local_name_in_record"; }
if [ "$BAD" -ne 0 ]; then KEEP=1; say "logs kept in $(basename "$(dirname "$RELEASE")")/$(basename "$WORK")/logs"; fi
echo "RELEASE_SMOKE RESULT: $VERDICT os=$OS runs=${#RUNS[@]} windowed=$WINDOW_STATE commit=${COMMIT:0:7} record=$(basename "$RECORD")"
case "$VERDICT:$WINDOW_STATE" in FAIL:*) exit 1 ;; TEST_ONLY:*) exit 3 ;; *:waiting:*) exit 5 ;; *) exit 0 ;; esac
