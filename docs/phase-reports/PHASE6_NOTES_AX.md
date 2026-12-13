# Phase 6 메모 — P6-AX 접근성 (단계 1a) (작업자 메모, 정본 아님)

> 지시: Queen → P6-AX(2026-12-13). 지시문 = `PHASE6_STEP1_BRIEF.md` 3.4절(공통 규칙 = 같은 문서 2절 · `PHASE4_STEP2_BRIEF.md` 2·3절).
> 읽은 것: `PHASE6_NOTES_S.md`(3절 로케일 예약 · 4절 스텁 · N-S-08 · N-S-11 · 8절 요청) · UI_UX_SPEC v0.4.17 7.1절(고대비 토큰) · 7.2절(색 무늬 열) · 8절 · 1.6절-4 ·
> WF-11 1절 · ARCHITECTURE v0.9.17 5.8.1절(SpeechPort SP-1~SP-5) · 2.4절 R-16 · ADR-0025 · TEST_PLAN v0.7.23 IT-LO-09 · BRIEF D-110.
> 기준 커밋 `2103862`(`git merge-base --is-ancestor 2103862 HEAD` 참). 임시 파일 = `build/scratch/AX/`(git 무시).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | 기준 커밋 확인 · `--import` 종료 0 |
| A. 읽어 주기 포트(어댑터 · 가짜 · 계약 시험 · `project.godot`) | 진행 중 | |
| B. 🔊 위젯 · IT-LO-09 | 대기 | |
| C. 고대비 테마(`ui_manager.gd` 적용) | 대기 | |
| D. 색 무늬(그리기 도우미 · 띠 위젯) | 대기 | |
| E. 설정 스위치 | 대기 | |
| F. 검증(CI) | 대기 | |
