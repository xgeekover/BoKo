#!/bin/bash
# C6 GdUnit4 실행 감싸기 (ADR-0002 §2 개정·ADR-0021 결정 2, TEST_PLAN §4.1 C6).
# 언제나 `-c`(continue) — 기본 fail-fast는 실패한 suite의 나머지 테스트를 조용히 건너뛰고 XML은 skipped="0"으로 남는다(B5-T1).
# 외부 시간 제한(기본 21000 s — D-182: 실측 최대 4,021.2 s × 5 = 20,106. 이전 17000 s — P8-T · Queen: 실측 최대 3,063.9 s × 5 = 15,320 s + Core 0.3.5(D-170)가 더하는 시험 몫, 실측 × 5 규칙 — ci_pipeline.py TIMEOUTS["C6"]와 같다. 이전 15000 s = D-122 P6-M 2,995.8 s × 5, 9900 s = D-106 P5-M 1,974.7 s × 5, 5000 s = D-086 P4-I2 981.4 s × 5, 2400 s = D-064 Q-M2) 안에서 돌고, 표준 출력·오류를 그대로 내보낸다(판정은 엔진 밖 judge_ci.py V2·V4~V9·V11).
# 사용: tools/ci/run_tests.sh --report-dir res://build/ci/<run_id>/gdunit [--timeout <s>] [--add <res://dir>]… [--ignore <suite>]…
#   --add를 주지 않으면 TEST_PLAN §4.1의 네 폴더(unit·integration·module·scenario). 창 모드 전용 suite는 --ignore로 뺀다.
#   --windowed: 창 모드 작업 W1(TEST_PLAN §4.1 W1 행) — `--headless`·`--ignoreHeadlessMode`를 빼고 `--windowed --resolution 1920x1080`로
#   실제 창에서 돈다(--add를 주지 않으면 res://tests/ui). 그 밖은 같다(언제나 -c, 외부 시간 제한).
# 환경: BOKO_GODOT_HOME(격리 HOME — tools/ci/g), GODOT_BIN, BOKO_CI_PHASE(PS-T11·T13 단계 기준)
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
TIMEOUT=21000
REPORT=""
ADDS=()
IGNORES=()
WINDOWED=0
while [ $# -gt 0 ]; do
  case "$1" in
    --report-dir) REPORT="$2"; shift 2 ;;
    --timeout) TIMEOUT="$2"; shift 2 ;;
    --add) ADDS+=(-a "$2"); shift 2 ;;
    --ignore) IGNORES+=(-i "$2"); shift 2 ;;
    --path) REPO="$2"; shift 2 ;;
    --windowed) WINDOWED=1; shift ;;
    *) echo "[run_tests] usage error: $1" >&2; exit 2 ;;
  esac
done
if [ -z "$REPORT" ]; then echo "[run_tests] --report-dir is required" >&2; exit 2; fi
if [ ${#ADDS[@]} -eq 0 ]; then
  if [ "$WINDOWED" = "1" ]; then ADDS=(-a res://tests/ui); else
  ADDS=(-a res://tests/unit -a res://tests/integration -a res://tests/module -a res://tests/scenario -a res://tests/performance); fi
fi
if [ -n "${BOKO_GODOT_HOME:-}" ]; then GODOT=("$HERE/g"); else GODOT=("${GODOT_BIN:-godot}"); fi
if [ "$WINDOWED" = "1" ]; then
  exec "$HERE/to" "$TIMEOUT" "${GODOT[@]}" --windowed --resolution 1920x1080 --path "$REPO" -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd \
    -c "${ADDS[@]}" ${IGNORES[@]+"${IGNORES[@]}"} -rd "$REPORT" < /dev/null
fi
exec "$HERE/to" "$TIMEOUT" "${GODOT[@]}" --headless --path "$REPO" -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd \
  --ignoreHeadlessMode -c "${ADDS[@]}" ${IGNORES[@]+"${IGNORES[@]}"} -rd "$REPORT" < /dev/null
