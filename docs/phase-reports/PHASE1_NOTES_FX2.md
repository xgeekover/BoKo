# Phase 1 수정 라운드 메모 — FX-2 모듈·월드·스테이지·흐름·리소스 (작업자 메모, 정본 아님)

> 지시: `PHASE1_FIX_ROUND_BRIEF.md`(§1 공통 규칙·§2 C-6·§3 소유) + `PHASE1_WAVE1_BRIEF.md` §2~§5. 입력: `review/P1_REVIEW_A.md` A-05·A-07~A-13, `PHASE1_FIX_LIST.md` F-03·F-04·F-06, `review/P1_REVIEW_B.md` B-09(자기 suite).
> 정본(ARCHITECTURE·DATA_MODEL·MODULE_SYSTEM·TEST_PLAN·ADR)은 고치지 않았다 — 바꿀 문장은 아래 "정본 변경 요청" 절.
> 형식: `N-FX2-xx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree가 이미 `eab15b7`(수정 라운드 지시 커밋). 기준선 `tools/ci/run_ci.sh` = `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261129T104245Z-eab15b7-rpkk`, C6 364 testcase) |

## 지적별 표

| 지적 | 회귀 테스트 파일:함수 | 고치기 전 실패 출력 | 고친 뒤 | 고친 파일 |
|---|---|---|---|---|
| A-05 | `tests/unit/infrastructure/resource/test_resource_manager.gd:test_load_now_joins_pending_load_after_its_scope_was_released` | `test_load_now_joins_pending_load_after_its_scope_was_released FAILED` — `core holds the path but get_loaded() is null`(+ `Cannot call method 'get_instance_id' on a null value`) | 7/7 PASS | `core/infrastructure/resource/resource_manager.gd`(`load_now`의 대기 중 분기: 부른 범위를 기다리는 범위에 먼저 넣고 `_finish_pending`이 캐시에 넣어 쥐게 — 따로 `_hold` 하지 않음) |
| B-09(리소스 suite — LK-T08·T09) | 같은 파일 `after_test`(MemoryLogSink `unconsumed_errors()` 단언, 자체 `CollectSink` 삭제) | 변형 확인: 캐시 적중 분기에 `_logger.error(…)`를 넣으면 고치기 전 suite는 `6 test cases, 0 failures`(검토 B 재현 — 고치기 전에는 못 잡음) | 같은 변형으로 `test_resource_manager_cache_hit FAILED`(LK-T08) — 변형은 되돌림 | `tests/unit/infrastructure/resource/test_resource_manager.gd` |

## 정본과 다르게 한 곳 · 보충

## 정본 변경 요청

## 실행 기록

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 수정 전) | `CI_VERDICT RESULT: PASS failed_checks=0` — run `20261129T104245Z-eab15b7-rpkk` |
