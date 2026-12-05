#!/bin/bash
# 자동 대리 점검 런처(PHASE2_AUTO_CHECK_BRIEF — Queen D-052: 사람 점검 MAN-P2-02·03·효과음 표의 객관적으로 잴 수 있는 몫을 자동으로).
# 실제 셸(main.tscn → App.boot → 메인 메뉴 → 「탐험 시험」 클릭)을 창 모드로 띄우고 키·마우스 이벤트로 보코를 움직인다(playcheck_main.gd).
# 사용:
#   tools/development/auto_playcheck/run_playcheck.sh [--modes "fps_rt fps mutation scripts bot audio audio_mutation"]
#       [--seeds "11 22 33"] [--minutes 10] [--rows "02-1,02-3"] [--out <폴더>] [--size 1280x720] [--no-import]
#   tools/development/auto_playcheck/run_playcheck.sh --analyze-only <run 폴더>     # Godot 없이 분석만 다시
# 실행 모드(모드마다 새 격리 HOME — 첫 실행 상태 · 진짜 사용자 폴더·편집기 설정을 건드리지 않는다):
#   fps_rt         fixed-fps 확인용 **실시간** 실행(vsync 기본, 대본 = fps)
#   fps            같은 대본을 --fixed-fps 60 --disable-vsync로(물리 틱이 프레임마다 정확히 1번인지·물리 간격이 같은지 analyze가 비교)
#   mutation · scripts · bot(씨앗마다 bot_s<씨앗>)   --fixed-fps 60 --disable-vsync --audio-driver Dummy(스피커로 소리를 내지 않음)
#   audio · audio_mutation   Movie Maker(--write-movie <모드 폴더>/movie.avi — 오디오가 프레임마다 1/60 s씩 섞여 들어간다, 고정 60 fps)
# 산출물: <out>/run.json · <out>/<모드>/{frames.jsonl, events.jsonl, meta.json, stdout.log, shots/*.jpg[, movie.avi]} ·
#   <out>/summary.json · <out>/summary.md(analyze_playcheck.py). 기본 out = 저장소 build/evidence/P2/auto/<UTC시각>-<커밋>/(git 무시).
# 주의: 성능 측정 등 다른 Godot 실행과 겹치지 않게 돌린다(이 스크립트는 기다리지 않는다). 인터넷을 쓰지 않는다.
# bash 3.2(macOS 기본)에서 돈다.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
MODES="fps_rt fps mutation scripts bot audio audio_mutation"
SEEDS="11 22 33"
MINUTES=10
ROWS=""
SIZE="1280x720"
OUT=""
DO_IMPORT=1
ANALYZE_ONLY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --modes) MODES="$2"; shift 2 ;;
    --seeds) SEEDS="$2"; shift 2 ;;
    --minutes) MINUTES="$2"; shift 2 ;;
    --rows) ROWS="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --size) SIZE="$2"; shift 2 ;;
    --no-import) DO_IMPORT=0; shift ;;
    --analyze-only) ANALYZE_ONLY="$2"; shift 2 ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    *) echo "usage: run_playcheck.sh [--modes \"…\"] [--seeds \"…\"] [--minutes N] [--rows …] [--out DIR] [--size WxH] [--no-import] | --analyze-only DIR" >&2
       exit 2 ;;
  esac
done
if [ -n "$ANALYZE_ONLY" ]; then
  exec python3 -I "$HERE/analyze_playcheck.py" "$ANALYZE_ONLY"
fi
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
[ -x "$GODOT_BIN" ] || { echo "[playcheck] Godot not found (GODOT_BIN / PATH)" >&2; exit 1; }
VERSION="$("$GODOT_BIN" --version 2>/dev/null | head -n 1)"
case "$VERSION" in 4.7.2.*) ;; *) echo "[playcheck] Godot 4.7.2 required (found: ${VERSION:-unknown})" >&2; exit 1 ;; esac
COMMIT="$(git -C "$REPO" rev-parse --short=7 HEAD 2>/dev/null || echo unknown)"
DIRTY=false; [ -n "$(git -C "$REPO" status --porcelain --untracked-files=no 2>/dev/null)" ] && DIRTY=true
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="${OUT:-$REPO/build/evidence/P2/auto/$STAMP-$COMMIT}"
mkdir -p "$OUT"
printf '{\n "run_id": "%s",\n "commit": "%s",\n "dirty": %s,\n "godot": "%s",\n "modes": "%s",\n "seeds": "%s",\n "bot_minutes": %s,\n "size": "%s",\n "started_utc": "%s"\n}\n' \
  "$STAMP-$COMMIT" "$COMMIT" "$DIRTY" "$VERSION" "$MODES" "$SEEDS" "$MINUTES" "$SIZE" "$STAMP" > "$OUT/run.json"

isolated_home() {  # $1 폴더 → HOME·XDG를 그 폴더로(내보내기 템플릿 등은 필요 없다)
  mkdir -p "$1/Library/Application Support/Godot" "$1/.local/share" "$1/.config"
  export HOME="$1" XDG_DATA_HOME="$1/.local/share" XDG_CONFIG_HOME="$1/.config"
}

if [ "$DO_IMPORT" = "1" ]; then
  ( isolated_home "$OUT/_import_home"; cd "$REPO" && /usr/bin/perl "$REPO/tools/ci/to" 600 "$GODOT_BIN" --headless --path "$REPO" --import \
      > "$OUT/import.log" 2>&1 < /dev/null )
  echo "[playcheck] import exit=$?"
fi

run_one() {  # $1 이름(폴더) $2 모드 $3 시간 제한(s) $4 실행 방식(fixed|realtime|movie) [나머지 = 사용자 인수]
  local name="$1" mode="$2" limit="$3" how="$4"
  shift 4
  local dir="$OUT/$name"
  rm -rf "$dir"
  mkdir -p "$dir"
  local eng=()
  case "$how" in
    fixed) eng=(--fixed-fps 60 --disable-vsync --audio-driver Dummy) ;;
    realtime) eng=(--audio-driver Dummy) ;;
    movie) eng=(--write-movie "$dir/movie.avi") ;;
  esac
  local t0; t0=$(date +%s)
  ( isolated_home "$dir/home"; cd "$REPO" && /usr/bin/perl "$REPO/tools/ci/to" "$limit" "$GODOT_BIN" --path "$REPO" --windowed \
      --resolution "$SIZE" "${eng[@]}" --script res://tools/development/auto_playcheck/playcheck_main.gd -- --mode="$mode" --out="$dir" \
      ${1+"$@"} > "$dir/stdout.log" 2>&1 < /dev/null )
  local code=$?
  local t1; t1=$(date +%s)
  printf '{ "name": "%s", "mode": "%s", "how": "%s", "exit": %s, "wall_s": %s }\n' "$name" "$mode" "$how" "$code" "$((t1 - t0))" > "$dir/launch.json"
  echo "[playcheck] $name exit=$code wall=$((t1 - t0))s $(grep 'AUTO_PLAYCHECK RESULT' "$dir/stdout.log" | tail -n 1)"
}

for m in $MODES; do
  case "$m" in
    fps_rt) run_one fps_rt fps 300 realtime ;;
    fps) run_one fps fps 300 fixed ;;
    mutation) run_one mutation mutation 900 fixed ;;
    scripts) run_one scripts scripts 3000 fixed ${ROWS:+--rows=$ROWS} ;;
    bot) for s in $SEEDS; do run_one "bot_s$s" bot 3000 fixed --seed="$s" --minutes="$MINUTES"; done ;;
    audio) run_one audio audio 900 movie ;;
    audio_mutation) run_one audio_mutation audio_mutation 900 movie ;;
    *) echo "[playcheck] unknown mode $m" >&2 ;;
  esac
done
python3 -I "$HERE/analyze_playcheck.py" "$OUT"
echo "[playcheck] out = build/evidence/P2/auto/$(basename "$OUT")"
