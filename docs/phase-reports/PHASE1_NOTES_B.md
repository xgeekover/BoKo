# Phase 1 작업 메모 — P1-B 저장·설정·플랫폼 (작업자 메모, 정본 아님)

> 이 파일은 P1-B가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는 작업 메모다. 정본(ARCHITECTURE·DATA_MODEL·TEST_PLAN·ADR·BRIEF)은 고치지 않았다.
> 형식: `N-Bxx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree가 `bf6a8c9`(브리프 직전)이라 `git merge --ff-only bf42b2c`로 브리프 커밋까지 빨리 감기(문서 1개만 추가) |
| 0. 정본 읽기 | 완료 | WAVE1_BRIEF, PHASE1_PLAN, PHASE1_NOTES(P1-A), BRIEF §8·D-041~043, ARCHITECTURE §2·§4.2·§4.5·§5.4·§5.6·§5.8·§5.14.0·§5.14.7·§5.14.8·§6.1, DATA_MODEL §1.1~§1.5·§5·§11.2·§12·§14, TEST_PLAN §1.3·§1.4·§3.3·§3.7, ADR-0007, UI_UX_SPEC §10.3, WF-14 §4 |
| 0. 기준선 CI | 완료 | `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261129T051907Z-bf42b2c-2dne`) |
| 1. 테스트 대역 | 진행 중 | |

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh` (기준선, 작업 전) | `CI_VERDICT RESULT: PASS failed_checks=0` |
| 엔진 실측 스크래치(`build/scratch/P1-B/probe.gd`, 격리 HOME) | Dictionary `==`는 int 1 ≠ float 1.0(→ `to_dict()`는 정수 필드를 int로 내야 왕복 비교가 맞다) · `JSON.new().parse()`는 실패해도 오류를 찍지 않음 · `make_dir_absolute` 이미 있음 = 32(`ERR_ALREADY_EXISTS`), 부모 없음 = 20 · `JSON.stringify` 기본 키 정렬 · 정적 메서드를 Callable로 넘길 수 있음 · 깨진 UTF-8 해석은 "Unicode parsing error" 줄을 찍는다(테스트 손상 견본은 ASCII로) |

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

(작성 중)

## Queen 결정 요청

(작성 중)
