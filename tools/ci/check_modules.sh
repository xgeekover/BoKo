#!/bin/bash
# C5 모듈 검증 CLI 감싸기 (MODULE_SYSTEM §9.5 M1~M7, TEST_PLAN §4.1 C5).
# 외부 시간 제한(기본 300 s, --no-solve면 120 s) 안에서 tools/module_validator/validate_modules.gd를 돌린다.
# 표식 줄(마지막 줄) `MODULE_VALIDATOR RESULT: PASS|FAIL …` 또는 `… ERROR reason=<code>`를 그대로 내보내고 판정은 judge_ci.py(M1~M7)가 한다.
# CLI가 아직 없으면(모듈 검증 CLI 완성 = Phase 4~5, ARCHITECTURE §13) 엔진을 띄우지 않고 정본 표식 꼴의 오류 줄
#   `MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=<루트의 모듈 폴더 수>`를 내고 종료 코드 3(내부 오류)으로 끝난다.
#   judge_ci.py는 이 경우를 "모듈 0개 ∧ --phase < 4"일 때만 해당 없음(not_applicable)으로, 그 밖에는 FAIL로 본다(PHASE1_NOTES N-15).
# 사용: tools/ci/check_modules.sh --all --profile full --out <파일> [--root res://modules] [--timeout <s>] [--no-solve]
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
TIMEOUT=""
PASS_ARGS=()
ROOT_DIR="modules"
NO_SOLVE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --timeout) TIMEOUT="$2"; shift 2 ;;
    --root) PASS_ARGS+=(--root "$2"); ROOT_DIR="${2#res://}"; shift 2 ;;
    --no-solve) PASS_ARGS+=(--no-solve); NO_SOLVE=1; shift ;;
    --path) REPO="$2"; shift 2 ;;
    *) PASS_ARGS+=("$1"); shift ;;
  esac
done
if [ -z "$TIMEOUT" ]; then if [ "$NO_SOLVE" -eq 1 ]; then TIMEOUT=120; else TIMEOUT=300; fi; fi
COUNT=0
if [ -d "$REPO/$ROOT_DIR" ]; then
  COUNT="$(find "$REPO/$ROOT_DIR" -mindepth 1 -maxdepth 1 -type d ! -name '.*' | wc -l | tr -d ' ')"
fi
CLI="$REPO/tools/module_validator/validate_modules.gd"
if [ ! -f "$CLI" ]; then
  echo "check_modules: $CLI not found (module validator CLI is a Phase 4~5 deliverable — ARCHITECTURE §13)"
  echo "MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=$COUNT"
  exit 3
fi
if [ -n "${BOKO_GODOT_HOME:-}" ]; then GODOT=("$HERE/g"); else GODOT=("${GODOT_BIN:-godot}"); fi
exec "$HERE/to" "$TIMEOUT" "${GODOT[@]}" --headless --path "$REPO" --script res://tools/module_validator/validate_modules.gd -- \
  ${PASS_ARGS[@]+"${PASS_ARGS[@]}"} < /dev/null
