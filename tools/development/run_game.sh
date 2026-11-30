#!/bin/bash
# BoKo를 이 Mac에서 바로 열기(개발 중 수동 점검용 — 사용자 점검 MAN-P2-02·03, docs/phase-reports/PHASE2_MANUAL_CHECKS.md).
#   tools/development/run_game.sh                 # 창 1280×720로 게임 열기(디버그 빌드 — 메인 메뉴에 「탐험 시험」 버튼이 보인다)
#   tools/development/run_game.sh --size 1600x900 # 창 크기 바꾸기(화면보다 크면 macOS가 줄인다)
#   tools/development/run_game.sh --fresh         # 점검용 기록(저장·설정)을 지우고 처음 상태로 열기
# 하는 일: ① Godot 4.7.2 찾기(GODOT_BIN → PATH의 godot → /opt/homebrew/bin/godot — tools/ci/g와 같은 순서) ② 가져오기(--import, 처음엔
#   1분쯤 · 그다음엔 몇 초 — 코드가 바뀌어도 맞게) ③ 게임 실행. 점검용 기록은 저장소 안 build/manual_home/(git 제외)에만 쓴다 —
#   이 Mac의 진짜 BoKo 폴더(~/Library/Application Support/BoKo)와 Godot 편집기 설정은 건드리지 않는다. 인터넷을 쓰지 않는다.
# 끝내기: 게임 메인 메뉴의 「끝내기」, 또는 창을 닫는다(⌘Q). 게임이 남긴 기록 파일: build/manual_home/…/BoKo/logs/boko.log
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
SIZE="1280x720"
FRESH=0
while [ $# -gt 0 ]; do
  case "$1" in
    --size) SIZE="$2"; shift 2 ;;
    --fresh) FRESH=1; shift ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "모르는 옵션: $1 (도움말: $0 --help)" >&2; exit 2 ;;
  esac
done
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
if [ ! -x "$GODOT_BIN" ]; then
  echo "Godot을 찾지 못했어요. 개발자에게 'brew install --cask godot'(Godot 4.7.2)을 부탁해 주세요." >&2
  exit 1
fi
VERSION="$("$GODOT_BIN" --version 2>/dev/null | head -n 1)"
case "$VERSION" in
  4.7.2.*) ;;
  *) echo "Godot 버전이 4.7.2가 아니에요(지금: ${VERSION:-알 수 없음}). 개발자에게 알려 주세요." >&2; exit 1 ;;
esac
HOME_DIR="$REPO/build/manual_home"
if [ "$FRESH" = "1" ] && [ -d "$HOME_DIR" ]; then
  rm -rf "$HOME_DIR"
  echo "점검용 기록을 지웠어요(처음 상태로 열어요)."
fi
mkdir -p "$HOME_DIR/Library/Application Support/Godot" "$HOME_DIR/.local/share" "$HOME_DIR/.config"
export HOME="$HOME_DIR" XDG_DATA_HOME="$HOME_DIR/.local/share" XDG_CONFIG_HOME="$HOME_DIR/.config"
cd "$REPO" || exit 1
echo "게임을 준비하고 있어요… (처음에는 1분쯤 걸려요)"
if ! "$GODOT_BIN" --headless --path "$REPO" --import > "$HOME_DIR/import.log" 2>&1; then
  echo "준비(가져오기)에 실패했어요. $HOME_DIR/import.log 파일을 개발자에게 보내 주세요." >&2
  exit 1
fi
echo "게임을 열어요. 창이 뜨면 메인 메뉴에서 「탐험 시험」을 눌러 주세요."
exec "$GODOT_BIN" --path "$REPO" --windowed --resolution "$SIZE"
