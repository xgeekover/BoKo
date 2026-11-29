#!/bin/bash
# CI 판정기 실제 실행 자기 검증 감싸기 (TEST_PLAN §3.12·§4.5). Phase 게이트마다 돌려 결과 표를 Phase 보고서에 붙인다.
# 사용: tools/ci/selftest_live.sh --work <저장소 밖 임시 폴더> [--record tests/fixtures/ci_selftest] [--only self_NN]
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
exec python3 -I "$HERE/selftest_live.py" "$@"
