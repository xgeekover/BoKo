# Phase 6 메모 — P6-PC 단계 1b (보호자 공간 · 쉬어 가기 · 메인 메뉴 👪) (작업자 메모, 정본 아님)

> 지시: Queen → P6-PC(2026-12-13). 지시문 = `PHASE6_STEP1_BRIEF.md` 3.8절 PC 문단 · 5절(5.1 PC 행 · 5.2 I0 몫). 공통 규칙 = 같은 문서 2절 · `PHASE4_STEP2_BRIEF.md` 2·3절.
> 읽은 것: `PHASE6_NOTES_S.md`(3절 로케일 예약 · N-S-06 · N-S-07) · `PHASE6_NOTES_PR.md`(플레이 시계 `stats.play_time_sec` · 읽기 API) · `PHASE6_NOTES_AX.md`(CR-AX-4 · `BokoPalette`) ·
> BRIEF D-110(OD-17 쉬어 가기 넣음) · OD-30 · UI_UX_SPEC v0.4.17 2.1절 "P6 새 화면 4" · 10.2절 · WF-11 2절 · WF-14 3·5절 · WF-02 · TEST_PLAN v0.7.23 ES-T15 ·
> DATA_MODEL 12.1절("진행 처음부터") · 12.4절(`parental.break_reminder_min`) · ARCHITECTURE 2.4절 R-19 · `tools/development/layer_rules.json`.
> 기준 커밋 `7c5b5aa`(처음엔 조상이 아니어서 `git merge --ff-only main` → `7c5b5aa`). 임시 파일 = `build/scratch/PC/`(git 무시).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | ff-only로 `7c5b5aa` · 작업 트리 깨끗 |
| A. 쉬어 가기 카드 · 시계 · ES-T15 | 진행 중 | |
| B. 보호자 공간 화면(입구 · 요약 · 지우기 · 섬 정보 · 저장 위치 · 문제 해결 자리) | 진행 중 | |
| C. 메인 메뉴 👪 · 배경 색 → 색 묶음 | 진행 중 | |
| D. 검증(CI) | 대기 | |
