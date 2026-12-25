#!/bin/bash
# 게임 그림 찍기 — **창이 뜨지 않고 쓰던 앱의 초점도 뺏지 않는다**(macOS, 진짜 그래픽 칩으로 그림. 그림 다듬기 — D-193).
#   tools/development/art/run_shot.sh <이름> [--size 1280x720] [--out <폴더>] [게임 개발 인수 …] [--shot-… 인수]
#   예) 섬 전체:   run_shot.sh isle --only-module=adventure_island --no-deps --start=hub --unlock-all --shot-quality=medium --shot-ui=0 \
#                    "--shot-cams=30,24,34,0,0,0,45;-2,3,14,2,2,-10,60"
#       퍼즐:      run_shot.sh s03 --only-module=adventure_island --start=stage:adventure_island.s03 --unlock-all --shot-locale=ko
#       월드맵:    run_shot.sh map --start=world_map --dev-save --unlock-all        메인 메뉴: run_shot.sh menu
# 찍기 인수 = shot.gd 머리글. 저장 = 격리 HOME(<out>/home_<이름> — 끝나면 지움). 그림 = <out>/<이름>[_번호].png · 기록 <out>/<이름>.log
# 원리: Godot embedded 디스플레이 드라이버(편집기에 끼우는 게임 창) + 로컬 디버그 소켓(debug_sink.py, 127.0.0.1만). 창 크기 시험 · 입력 시험을 대신하지 않는다.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../../.." && pwd)"
[ $# -ge 1 ] || { sed -n '2,11p' "$0"; exit 2; }
NAME="$1"; shift
SIZE="1280x720"; OUT="$REPO/build/art"; SCRIPT="res://tools/development/art/shot.gd"; ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --size) SIZE="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --script) SCRIPT="$2"; shift 2 ;;      # 다른 찍기 대본(예: 꾸미기 목록 그림 굽기 bake_cosmetic_pictures.gd)
    *) ARGS+=("$1"); shift ;;
  esac
done
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
case "$OUT" in /*) ;; *) OUT="$PWD/$OUT" ;; esac      # HOME이 상대 경로면 user://도 상대가 된다
H="$OUT/home_$NAME"; rm -rf "$H"; mkdir -p "$H/Library/Application Support/Godot" "$H/.local/share" "$H/.config"
PORT=$((20000 + RANDOM % 20000))
python3 -I "$HERE/debug_sink.py" "$PORT" "$SIZE" & SINK=$!
trap 'kill $SINK 2>/dev/null' EXIT
sleep 0.4
( export HOME="$H" XDG_DATA_HOME="$H/.local/share" XDG_CONFIG_HOME="$H/.config"
  cd "$REPO" && /usr/bin/perl "$REPO/tools/ci/to" "${SHOT_TIMEOUT:-90}" "$GODOT_BIN" --path "$REPO" --display-driver embedded --embedded \
    --remote-debug "tcp://127.0.0.1:$PORT" --rendering-driver opengl3 --rendering-method gl_compatibility --resolution "$SIZE" --audio-driver Dummy \
    --script "$SCRIPT" -- --shot-out="$OUT" --shot-name="$NAME" ${ARGS[@]+"${ARGS[@]}"} > "$OUT/$NAME.log" 2>&1 < /dev/null )
CODE=$?
rm -rf "$H"
grep -E '^SHOT|SCRIPT ERROR|Parse Error|^ERROR' "$OUT/$NAME.log" | head -20
exit $CODE
