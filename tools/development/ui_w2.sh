#!/bin/bash
# W2 화면 순회 · 기준 그림 비교(P4-D — PLAN 부록 C E-7 · UI_UX_SPEC §11.2 "해상도 스크린샷 비교" · TEST_PLAN §4.1 W2).
# 해상도마다 실제 앱을 창 모드로 따로 띄워(디버그 개발 인수 `--ui-tour --w2`) 대표 화면 6 × 언어 2를 찍고(presentation/app/debug/ui_tour.gd),
# 기준 그림(기본 tests/baselines/ui/)과 비교한다(tools/development/ui_baseline.gd — 채널 차이 > 16 픽셀이 0.5 % 넘으면 "사람 확인 요청",
# **자동 실패 아님**). 기준 그림이 없으면 이번 그림을 후보로 두고 "사람 확인 대기"(승인 = 사람이 보고 tests/baselines/ui/에 넣는다).
# 사용:
#   tools/development/ui_w2.sh --out <폴더> [--baseline tests/baselines/ui] [--sizes "1280x720 1920x1080 2560x1080 1920x1200"]
#       [--module-root res://tests/fixtures/modules/p3_engine] [--timeout 300]
# 산출물: <out>/<W>x<H>/<화면>_<언어>.png · <out>/<W>x<H>/stdout.log · <out>/w2_report.json · <out>/w2_report.md
# 마지막 줄 = `W2_RESULT: PASS|FAIL shots=<n> expected=<m> review=<k> candidates=<c> waiting=<…> missing=<…>`
#   FAIL = 앱이 끝나지 않음·찍어야 할 화면을 못 찍음(MISSING)·창 크기가 다름. 그림 차이·기준 없음은 PASS + 사람 확인 줄.
# 격리 HOME(첫 실행 상태). 화면이 모니터보다 크면 창이 줄어 그 크기는 "size_mismatch"로 적힌다(그 해상도는 큰 모니터에서).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
OUT=""; BASE="$REPO/tests/baselines/ui"; SIZES="1280x720 1920x1080 2560x1080 1920x1200"
MODROOT="res://tests/fixtures/modules/p3_engine"; TMO=300
while [ $# -gt 0 ]; do
  case "$1" in
    --out) OUT="$2"; shift 2 ;;
    --baseline) BASE="$2"; shift 2 ;;
    --sizes) SIZES="$2"; shift 2 ;;
    --module-root) MODROOT="$2"; shift 2 ;;
    --timeout) TMO="$2"; shift 2 ;;
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "usage: ui_w2.sh --out DIR [--baseline DIR] [--sizes \"WxH …\"] [--module-root R] [--timeout S]" >&2; exit 2 ;;
  esac
done
[ -n "$OUT" ] || { echo "ui_w2.sh: --out is required" >&2; exit 2; }
GODOT_BIN="${GODOT_BIN:-$(command -v godot || echo /opt/homebrew/bin/godot)}"
mkdir -p "$OUT"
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
/usr/bin/perl "$REPO/tools/ci/to" 600 "${G[@]}" --headless --path "$REPO" --script res://tools/development/ui_baseline.gd -- \
  --shots="$OUT" --baseline="$BASE" --sizes="$SIZES" < /dev/null
