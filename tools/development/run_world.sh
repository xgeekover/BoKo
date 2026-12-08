#!/bin/bash
# 개발용 월드 런처(MODULE_SYSTEM §8.1 · OD-14 ⑥ — P4-G 단계 3): 모듈 하나만 발견·등록해 그 월드를 바로 연다(디버그 빌드 전용 — 릴리스 빌드는
# 인수를 무시하고 경고만 남긴다). 실제 부팅과 같은 코드 경로(App.boot → CompositionRoot — AppConfig.module_filter·start_route·dev_save·dev_unlock_all).
#   tools/development/run_world.sh <module_id>                        # 그 섬의 허브부터(--start=hub)
#   tools/development/run_world.sh <module_id> <stage_id>             # 그 스테이지 퍼즐부터(--start=stage:<stage_id>)
#   tools/development/run_world.sh <module_id> --map                  # 월드맵부터(--start=world_map)
#   추가 옵션: --unlock-all(잠금 무시 — 개발 저장에서만) · --solve(퍼즐이 열리면 기준 해답 실행 — App --dev-solve) · --no-deps ·
#             --module-root=<res://…>(고정 견본 루트) · --headless(창 없이) · --fresh(개발 기록 지우기) · --size WxH
# 저장 = 개발 저장(user://dev/ — --only-module이면 언제나, 아이의 진짜 기록 user://saves/를 건드리지 않는다). 점검용 HOME = build/manual_home
# (run_game.sh와 같은 곳 — git 제외). Godot 찾기·버전 확인·가져오기(--import)는 run_game.sh와 같다. Windows = run_world.ps1.
# 주의: 허브 입구 검사(SceneManager §7.4 S5)는 제품 GodotModuleProbe로 모듈 씬을 다시 본다 — 씬 규칙 위반·마커 없음이면 월드맵으로 돌아온다.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
if [ $# -lt 1 ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
  sed -n '2,11p' "$0"; exit 0
fi
MODULE="$1"; shift
START="--start=hub"
SIZE="1280x720"
FRESH=0
HEADLESS=()
EXTRA=()
while [ $# -gt 0 ]; do
  case "$1" in
    --map) START="--start=world_map"; shift ;;
    --unlock-all) EXTRA+=(--unlock-all); shift ;;
    --solve) EXTRA+=(--dev-solve); shift ;;
    --no-deps) EXTRA+=(--no-deps); shift ;;
    --module-root=*) EXTRA+=("$1"); shift ;;
    --headless) HEADLESS=(--headless); shift ;;
    --fresh) FRESH=1; shift ;;
    --size) SIZE="$2"; shift 2 ;;
    --*) echo "모르는 옵션: $1 (도움말: $0 --help)" >&2; exit 2 ;;
    *) START="--start=stage:$1"; shift ;;
  esac
done
case "$MODULE" in
  *[!a-z0-9_]*|"") echo "module_id는 소문자·숫자·밑줄만: $MODULE" >&2; exit 2 ;;
esac
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
if [ ! -x "$GODOT_BIN" ]; then
  echo "Godot을 찾지 못했어요(GODOT_BIN 또는 PATH의 godot — Godot 4.7.2)." >&2
  exit 1
fi
VERSION="$("$GODOT_BIN" --version 2>/dev/null | head -n 1)"
case "$VERSION" in
  4.7.2.*) ;;
  *) echo "Godot 버전이 4.7.2가 아니에요(지금: ${VERSION:-알 수 없음})." >&2; exit 1 ;;
esac
HOME_DIR="$REPO/build/manual_home"
if [ "$FRESH" = "1" ] && [ -d "$HOME_DIR" ]; then
  rm -rf "$HOME_DIR"
  echo "개발 기록을 지웠어요(처음 상태로 열어요)."
fi
mkdir -p "$HOME_DIR/Library/Application Support/Godot" "$HOME_DIR/.local/share" "$HOME_DIR/.config"
export HOME="$HOME_DIR" XDG_DATA_HOME="$HOME_DIR/.local/share" XDG_CONFIG_HOME="$HOME_DIR/.config"
cd "$REPO" || exit 1
"$GODOT_BIN" --headless --path . --import > /dev/null 2>&1
W="${SIZE%x*}"; H="${SIZE#*x}"
echo "모듈 $MODULE 만 켜고 엽니다: $START ${EXTRA[*]+${EXTRA[*]}}"
exec "$GODOT_BIN" ${HEADLESS[@]+"${HEADLESS[@]}"} --path . --resolution "${W}x${H}" -- "--only-module=$MODULE" "$START" --dev-save ${EXTRA[@]+"${EXTRA[@]}"}
