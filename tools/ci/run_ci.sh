#!/bin/bash
# BoKo CI 진입점 (TEST_PLAN §4, ADR-0021 결정 1) — 명령 한 줄로 headless 파이프라인 C0~C10.
#   tools/ci/run_ci.sh                 # 매 작업 단위·커밋 전 (--phase 0: "있어야 할 테스트" 요구 집합 없음, 아직 없는 도구는 도입 Phase 전 해당 없음)
#   tools/ci/run_ci.sh --phase 1       # Phase 1 게이트 기준(R1 요구 ID·도구 전부 — TEST_PLAN §5.3·§6.2 REQ-PROC-115)
#                                      #   게이트 실행은 커밋된 깨끗한 트리에서만 PASS(판정 G1 — C-5). 증거 고정: tools/ci/save_gate_evidence.py <run_dir>
#   tools/ci/run_ci.sh --windowed      # + 창 모드 작업 W1(tests/ui를 실제 창에서 — 창 모드 ID는 이 XML로 R3, 판정 W1). macOS 개발 머신
# 산출물: build/ci/<run_id>/ (run.json · logs/ · gdunit/ · planned_tests.json · required_tests.json · solvability.json · verdict.json · summary.md)
# 마지막 줄: CI_VERDICT RESULT: PASS|FAIL failed_checks=<n>   (판정 = tools/ci/judge_ci.py)
# 단계 진행은 tools/ci/ci_pipeline.py(파이썬 표준 라이브러리만, python3 -I). Windows용 run_ci.ps1은 P8(실기기와 함께).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
exec python3 -I "$HERE/ci_pipeline.py" "$@"
