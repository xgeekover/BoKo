#!/bin/bash
# C3 계층 검사 감싸기 (ARCHITECTURE §2.4, TEST_PLAN §4.1 C3). 외부 시간 제한(기본 120 s) 안에서 layer_check.gd를 돌리고
# 표준 출력의 마지막 표식 줄 `LAYER_CHECK RESULT: PASS|FAIL violations=<n> files=<m>`로 판정한다.
# 표식이 없으면(시간 초과·실행 중 오류 — G-7) FAIL. 종료 코드는 보조 신호. 검사기 출력은 그대로 표준 출력에,
# 이 스크립트의 판단은 실패할 때만 표준 오류 한 줄로 남긴다(성공 때 로그의 마지막 줄 = 검사기 표식 — judge_ci.py L1).
# 사용: tools/ci/check_layers.sh [--timeout <s>] [--root <res://…>] [--rules <res://…>] [--script <res://…>(LC-T14 자기 검증용)]
# 환경: BOKO_GODOT_HOME(격리 HOME — 있으면 tools/ci/g로 실행), GODOT_BIN
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
TIMEOUT=120
SCRIPT="res://tools/development/layer_check.gd"
RULES="res://tools/development/layer_rules.json"
EXTRA=()
while [ $# -gt 0 ]; do
  case "$1" in
    --timeout) TIMEOUT="$2"; shift 2 ;;
    --script) SCRIPT="$2"; shift 2 ;;
    --rules) RULES="$2"; shift 2 ;;
    --root) EXTRA+=(--root "$2"); shift 2 ;;
    --path) REPO="$2"; shift 2 ;;
    *) echo "[check_layers] FAIL reason=usage arg=$1" >&2; exit 2 ;;
  esac
done
if [ -n "${BOKO_GODOT_HOME:-}" ]; then GODOT=("$HERE/g"); else GODOT=("${GODOT_BIN:-godot}"); fi
OUT="$("$HERE/to" "$TIMEOUT" "${GODOT[@]}" --headless --path "$REPO" --script "$SCRIPT" -- --rules "$RULES" ${EXTRA[@]+"${EXTRA[@]}"} < /dev/null 2>&1)"
CODE=$?
printf '%s\n' "$OUT"
if [ "$CODE" -eq 124 ] || [ "$CODE" -eq 137 ]; then
  echo "[check_layers] FAIL reason=timeout seconds=$TIMEOUT" >&2; exit 1
fi
MARKERS="$(printf '%s\n' "$OUT" | grep -c '^LAYER_CHECK RESULT: ')"
LAST="$(printf '%s\n' "$OUT" | sed '/^[[:space:]]*$/d' | tail -n 1)"
if [ "$MARKERS" -ne 1 ] || [[ "$LAST" != "LAYER_CHECK RESULT: "* ]]; then
  echo "[check_layers] FAIL reason=no_marker markers=$MARKERS exit=$CODE" >&2; exit 1
fi
if [[ "$LAST" == "LAYER_CHECK RESULT: PASS violations=0 "* ]]; then exit 0; fi
echo "[check_layers] FAIL reason=violations exit=$CODE" >&2
exit 1
