# Phase 5 메모 — P5-S 단계 0 (계약 고정: Core 0.2.0 자산 키 이름 · 새 선택 필드 · 엔딩·힌트·함께 풀기 계약 · G-1′·동결 · 정본 정정) (작업자 메모, 정본 아님)

> 지시: Queen → P5-S(2026-12-11). 읽은 것: `PHASE5_PLAN.md` 전부(특히 "단계 0 — 계약 목록" 1~9 · 부록 C), `docs/_shared/BRIEF.md` D-092~D-095,
> `PHASE5_SURVEY_STRUCTURE.md`(B절 · C.3 · C.5) · `PHASE5_SURVEY_TESTS.md`(A·C·D·E절) · `PHASE4_NOTES_S.md`(형식) · `PHASE4_STEP2_BRIEF.md` §2·§3,
> 고친 정본의 해당 절(MODULE_SYSTEM 3·5.5·8.3·9·10·12.3·13 · DATA_MODEL 1.6·7.2·7.8·7.12·8.2·8.2.2·8.3·11.1 · ARCHITECTURE 5.12·5.14.2·7.2·13 · UI_UX_SPEC 2·6.8~6.12·WF-03·WF-09 ·
> GAME_DESIGN 3.6·4.2.1·7.1·7.6·9 · TEST_PLAN 2.2·2.4·3.0·3.15·5.7·6.2) · 월드 파일 셋(자산 키 이름을 정할 때).
> 기준 커밋 `d16639f`(`git merge-base --is-ancestor d16639f HEAD` 참). **단계 0만 하고 멈춘다** — 단계 1은 Queen이 diff를 본 뒤.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `d16639f`, 작업 트리 깨끗, 기준선 추출 `total=656 r4=pass` · R1·R2 종료 0 |
| A. 정본 계약(목록 1~9) | 진행 중 | 아래 §2 |
| B. 코드 스텁(목록 2·3) | 대기 | 아래 §3 |
| 검증 | 대기 | 아래 §6 |
