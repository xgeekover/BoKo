#!/bin/bash
# AUTO-P4-01 런처(자동 대리 점검 — MAN-P4-01 객관 몫, Queen D-052·D-073 · PHASE4_STEP2_BRIEF §4.3).
# 실제 셸을 **창 모드**로 띄우고(p4_main.gd) 대본(p4_plans.gd)을 사람과 같은 입력 길(Viewport.push_input)로 밟은 뒤 분석기로 판정한다.
# 사용:
#   tools/development/auto_playcheck/run_p4_flow.sh [--plan p3_shell] [--fault <고장>] [--size 1280x720] [--headless]
#       [--module-root res://tests/fixtures/modules/p3_engine[,<루트2>…]] [--out <폴더>] [--save first_run_done|empty|worlds_done:<k>] [--timeout <초>]
#   --module-root 쉼표 목록 = 개발 인수 --module-root= 여러 번(차례대로)
#   (P5-D) 월드 대본(p4_worlds.gd — 월드 데이터에서 만든다): w<n>_full(map.order n번째 월드) · all_worlds(모든 월드 한 실행) ·
#   (P5-I2) w<n>_kbd(w<n>_full과 같되 「변수 만들기」 = 키보드 Tab → Enter — 기본값은 w<n>_full과 같음).
#   --save·--module-root·--timeout을 주지 않으면 대본에 맞춘 기본: p3_shell = first_run_done · p3_engine 견본 · 600 s /
#   w1_full·all_worlds = empty(첫 실행 화면부터) · res://modules · 1800 s(all_worlds 3600 s) / w<n>_full(n ≥ 2) = worlds_done:<n-1>(앞 월드를 모두 끝낸
#   저장 — p4_main.gd) · res://modules · 1800 s.
#   고장(검출기 고장 시험): crash · log_error · stuck · not_found · covered · blank(빈 그림 — 창 실행에서만 판정) · wrong_value(⑥ 값·목적지 — P4-FT)
# 산출물: <out>/{events.jsonl, meta.json, shots/*.png, stdout.log, launch.json, summary.json, summary.md}
#   기본 out = build/evidence/P4/auto_p4_01/<UTC시각>-<커밋>[-<고장>]/(git 무시). 마지막 줄 = 분석기 `AUTO_P4_01_VERDICT RESULT: …`.
# 잠긴 화면에서는 창이 그리지 못해 그림 판정이 "판정 안 함"이 된다(창 실행 대기 — 결과는 참고). 격리 HOME을 쓴다 — 시작 저장 = 기본
# "첫 실행을 마친 저장"(p4_main.gd --save=first_run_done, P4-I1 — Queen D-084 묶음 A), 첫 실행 화면부터 밟으려면 --save empty.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
PLAN="p3_shell"; FAULT=""; SIZE="1280x720"; HEADLESS=0; NO_WINDOW=0; MODROOT=""; OUT=""; SAVE=""; TIMEOUT=""; HOME_DIR=""
while [ $# -gt 0 ]; do
  case "$1" in
    --plan) PLAN="$2"; shift 2 ;;
    --fault) FAULT="$2"; shift 2 ;;
    --size) SIZE="$2"; shift 2 ;;
    --headless) HEADLESS=1; shift ;;
    --no-window) NO_WINDOW=1; shift ;;   # (D-193) 창 없이 진짜로 그림(macOS — tools/development/art/run_shot.sh와 같은 길). 그림 확인용 — 창 게이트를 대신하지 않는다
    --module-root) MODROOT="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --save) SAVE="$2"; shift 2 ;;
    --timeout) TIMEOUT="$2"; shift 2 ;;
    --home) HOME_DIR="$2"; shift 2 ;;   # (0.4.0) 격리 HOME을 이 폴더로(남긴다) — 껐다 켜기: run_studio_walk.sh가 같은 폴더로 두 번 띄운다
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) echo "usage: run_p4_flow.sh [--plan P] [--fault F] [--size WxH] [--headless|--no-window] [--module-root R[,R2]] [--out DIR] [--save first_run_done|empty|worlds_done:K] [--timeout S]" >&2; exit 2 ;;
  esac
done
case "$PLAN" in
  p3_shell) D_SAVE="first_run_done"; D_ROOT="res://tests/fixtures/modules/p3_engine"; D_TIMEOUT=600 ;;
  all_worlds) D_SAVE="empty"; D_ROOT="res://modules"; D_TIMEOUT=3600 ;;
  w1_full) D_SAVE="empty"; D_ROOT="res://modules"; D_TIMEOUT=1800 ;;
  p6_tour) D_SAVE="empty"; D_ROOT="res://modules"; D_TIMEOUT=2400 ;;
  p6_menu|p6_kbd) D_SAVE="worlds_done:1"; D_ROOT="res://modules"; D_TIMEOUT=900 ;;
  p6_bells|p6_bells:*) D_SAVE="worlds_done:all"; D_ROOT="res://modules"; D_TIMEOUT=1800 ;;
  p6_full) D_SAVE="empty"; D_ROOT="res://modules"; D_TIMEOUT=6000 ;;
  p6_full_kbd) D_SAVE="worlds_done:all"; D_ROOT="res://modules"; D_TIMEOUT=1500 ;;
  st_make|st_again) D_SAVE="worlds_done:1"; D_ROOT="res://modules"; D_TIMEOUT=900 ;;
  p6_boko) D_SAVE="worlds_done:all"; D_ROOT="res://modules"; D_TIMEOUT=1800 ;;
  w[0-9]*_full|w[0-9]*_kbd)
    N="${PLAN#w}"; N="${N%_full}"; N="${N%_kbd}"
    case "$N" in *[!0-9]*|'') echo "bad plan: $PLAN" >&2; exit 2 ;; esac
    D_SAVE="worlds_done:$((N - 1))"; D_ROOT="res://modules"; D_TIMEOUT=1800 ;;
  *) D_SAVE="first_run_done"; D_ROOT="res://tests/fixtures/modules/p3_engine"; D_TIMEOUT=600 ;;
esac
SAVE="${SAVE:-$D_SAVE}"; MODROOT="${MODROOT:-$D_ROOT}"; TIMEOUT="${TIMEOUT:-$D_TIMEOUT}"
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
COMMIT="$(git -C "$REPO" rev-parse --short=7 HEAD 2>/dev/null || echo unknown)"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="${OUT:-$REPO/build/evidence/P4/auto_p4_01/$STAMP-$COMMIT${FAULT:+-$FAULT}}"
HOME_DIR="${HOME_DIR:-$OUT/home}"
# (0.5.0) 상대 경로로 받아도 절대 경로로 — HOME이 상대 경로면 user://도 상대가 되어 스튜디오 폴더를 만들지 못한다(완성한 무대가 목록에 안 나타나 st_make가 sm_finish에서 멈춘다)
case "$OUT" in /*) ;; *) OUT="$PWD/$OUT" ;; esac
case "$HOME_DIR" in /*) ;; *) HOME_DIR="$PWD/$HOME_DIR" ;; esac
mkdir -p "$OUT" "$HOME_DIR/Library/Application Support/Godot" "$HOME_DIR/.local/share" "$HOME_DIR/.config"
if [ "$HEADLESS" = "1" ]; then DISP=(--headless); else DISP=(--windowed --resolution "$SIZE"); fi
if [ "$NO_WINDOW" = "1" ]; then
  PORT=$((20000 + RANDOM % 20000)); python3 -I "$REPO/tools/development/art/debug_sink.py" "$PORT" "$SIZE" & SINK=$!
  trap 'kill $SINK 2>/dev/null' EXIT; sleep 0.4
  DISP=(--display-driver embedded --embedded --remote-debug "tcp://127.0.0.1:$PORT" --rendering-driver opengl3 --rendering-method gl_compatibility
    --resolution "$SIZE" --audio-driver Dummy)
fi
# (P6-D — 브리프 §1 "월드 열거 = 출시 월드 목록 + 표에 없는 월드 = 경고") 출시 월드 표(tests/module/content_rules.json release_worlds)를 개발 인수로 넘긴다 —
# 대본은 모듈 루트 데이터로 월드를 열거하고, 표에 없는 월드·표에 있는데 없는 월드는 사건 release_worlds · 표준 출력 WARN 줄(판정 아님 — 요약에 적음)
RELEASE="$(python3 -I -c 'import json,sys; print(",".join(json.load(open(sys.argv[1])).get("release_worlds", [])))' "$REPO/tests/module/content_rules.json" 2>/dev/null || true)"
ROOT_ARGS=()
IFS=',' read -r -a _roots <<< "$MODROOT"
for r in "${_roots[@]}"; do ROOT_ARGS+=(--module-root="$r"); done
T0=$(date +%s)
( export HOME="$HOME_DIR" XDG_DATA_HOME="$HOME_DIR/.local/share" XDG_CONFIG_HOME="$HOME_DIR/.config"
  cd "$REPO" && /usr/bin/perl "$REPO/tools/ci/to" "$TIMEOUT" "$GODOT_BIN" --path "$REPO" "${DISP[@]}" \
    --script res://tools/development/auto_playcheck/p4_main.gd -- --out="$OUT" --plan="$PLAN" "${ROOT_ARGS[@]}" --save="$SAVE" \
    ${FAULT:+--fault=$FAULT} ${RELEASE:+--release-worlds=$RELEASE} > "$OUT/stdout.log" 2>&1 < /dev/null )
CODE=$?
printf '{ "plan": "%s", "fault": "%s", "headless": %s, "size": "%s", "commit": "%s", "exit": %s, "wall_s": %s }\n' \
  "$PLAN" "$FAULT" "$([ "$HEADLESS" = 1 ] && echo true || echo false)" "$SIZE" "$COMMIT" "$CODE" "$(( $(date +%s) - T0 ))" > "$OUT/launch.json"
rm -rf "$OUT/home"
python3 -I "$HERE/analyze_p4_flow.py" "$OUT" --exit "$CODE"
