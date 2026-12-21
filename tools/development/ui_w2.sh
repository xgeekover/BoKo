#!/bin/bash
# W2 화면 순회 · 기준 그림 비교(P4-D — PLAN 부록 C E-7 · UI_UX_SPEC §11.2 "해상도 스크린샷 비교" · TEST_PLAN §4.1 W2).
# 해상도마다 실제 앱을 창 모드로 따로 띄워(디버그 개발 인수 `--ui-tour --w2`) 대표 화면 6 × 언어 2를 찍고(presentation/app/debug/ui_tour.gd),
# 기준 그림(기본 tests/baselines/ui/)과 비교한다(tools/development/ui_baseline.gd — 채널 차이 > 16 픽셀이 0.5 % 넘으면 "사람 확인 요청",
# **자동 실패 아님**). 기준 그림이 없으면 이번 그림을 후보로 두고 "사람 확인 대기"(승인 = 사람이 보고 tests/baselines/ui/에 넣는다).
# 사용:
#   tools/development/ui_w2.sh --out <폴더> [--baseline tests/baselines/ui] [--sizes "1280x720 1920x1080 2560x1080 1920x1200"]
#       [--module-root res://tests/fixtures/modules/p3_engine] [--timeout 300] [--screen <W>x<H>]
# 산출물: <out>/<W>x<H>/<화면>_<언어>.png · <out>/<W>x<H>/stdout.log · <out>/w2_report.json · <out>/w2_report.md
# 마지막 줄 = `W2_RESULT: PASS|PASS_WITH_SKIPS|FAIL shots=<n> expected=<m> review=<k> candidates=<c> waiting=<…> missing=<…> skipped=<…>`
#   FAIL = 앱이 끝나지 않음·찍어야 할 화면을 못 찍음(MISSING)·창 크기가 다름. 그림 차이·기준 없음은 PASS + 사람 확인 줄.
# 격리 HOME(첫 실행 상태). 화면이 모니터보다 크면 창이 줄어 그 크기는 "size_mismatch"로 적힌다(그 해상도는 큰 모니터에서).
# (P7-T2 — 사용자 D-158 · Queen D-160) 쓸 수 있는 화면 = `--screen <W>x<H>` 또는 macOS 주 모니터 NSScreen visibleFrame(메뉴 막대 · Dock을 뺀 영역 —
#   Godot screen_get_usable_rect와 같은 값, osascript JXA). ui_baseline.gd에 넘겨, 그 안에 안 들어가 창 관리자가 줄인 해상도는 실패가 아니라
#   "건너뜀(창 조건)" — `W2_SKIP <W>x<H> got=… reason=…` 줄 · 결과 PASS_WITH_SKIPS(통과로 세지 않음). 못 읽으면(macOS 밖) 넘기지 않음 = 예전 그대로.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
OUT=""; BASE="$REPO/tests/baselines/ui"; SIZES="1280x720 1920x1080 2560x1080 1920x1200"
MODROOT="res://tests/fixtures/modules/p3_engine"; TMO=300; SCREEN=""
while [ $# -gt 0 ]; do
  case "$1" in
    --out) OUT="$2"; shift 2 ;;
    --baseline) BASE="$2"; shift 2 ;;
    --sizes) SIZES="$2"; shift 2 ;;
    --module-root) MODROOT="$2"; shift 2 ;;
    --timeout) TMO="$2"; shift 2 ;;
    --screen) SCREEN="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "usage: ui_w2.sh --out DIR [--baseline DIR] [--sizes \"WxH …\"] [--module-root R] [--timeout S] [--screen WxH]" >&2; exit 2 ;;
  esac
done
[ -n "$OUT" ] || { echo "ui_w2.sh: --out is required" >&2; exit 2; }
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
mkdir -p "$OUT"
SCREEN_SRC="option"
if [ -z "$SCREEN" ] && command -v osascript > /dev/null 2>&1; then
  SCREEN="$(osascript -l JavaScript -e 'ObjC.import("AppKit"); var s = $.NSScreen.screens; s.count > 0 ? (function (f) { return Math.round(f.size.width) + "x" + Math.round(f.size.height); })(s.objectAtIndex(0).visibleFrame) : ""' 2>/dev/null)"
  SCREEN_SRC="NSScreen.visibleFrame"
fi
case "$SCREEN" in
  [0-9]*x[0-9]*) case "${SCREEN%%x*}${SCREEN#*x}" in *[!0-9]*) SCREEN="" ;; esac ;;
  *) SCREEN="" ;;
esac
[ -n "$SCREEN" ] || SCREEN_SRC="unknown"
echo "[w2] screen=${SCREEN:-unknown} source=$SCREEN_SRC (쓸 수 있는 영역 — 안 들어가 줄어든 해상도 = 건너뜀(창 조건), D-160)"
for S in $SIZES; do
  D="$OUT/$S"; H="$OUT/.home_$S"
  rm -rf "$D" "$H"; mkdir -p "$D" "$H/Library/Application Support/Godot" "$H/.local/share" "$H/.config"
  ( export HOME="$H" XDG_DATA_HOME="$H/.local/share" XDG_CONFIG_HOME="$H/.config"
    cd "$REPO" && /usr/bin/perl "$REPO/tools/ci/to" "$TMO" "$GODOT_BIN" --path "$REPO" --windowed --resolution "$S" -- \
      --ui-tour --w2 --out="$D" --module-root="$MODROOT" > "$D/stdout.log" 2>&1 < /dev/null )
  echo "exit=$?" >> "$D/stdout.log"
  rm -rf "$H"
  echo "[w2] $S $(grep 'UI_TOUR RESULT' "$D/stdout.log" | tail -n 1)"
done
if [ -n "${BOKO_GODOT_HOME:-}" ]; then G=("$REPO/tools/ci/g"); else G=("$GODOT_BIN"); fi
SCREEN_ARG=(); [ -n "$SCREEN" ] && SCREEN_ARG=("--screen=$SCREEN")
/usr/bin/perl "$REPO/tools/ci/to" 600 "${G[@]}" --headless --path "$REPO" --script res://tools/development/ui_baseline.gd -- \
  --shots="$OUT" --baseline="$BASE" --sizes="$SIZES" ${SCREEN_ARG[@]+"${SCREEN_ARG[@]}"} < /dev/null
