# Phase 6 메모 — P6-D 단계 3 자동 대리 점검 (작업자 메모, 정본 아님)

> 지시: Queen → P6-D(2026-12-13). 지시문 = `PHASE6_STEP3_BRIEF.md` 1절 · 3절 · 4절(공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절, "P4" → "P6").
> 기준 커밋 `ed7cd3f`(`git merge-base --is-ancestor ed7cd3f HEAD` 참). 가지 `worktree-agent-ae906d4978e99ab80`.
> 읽은 것: `PHASE6_NOTES_I0.md` 3절(대본 `p6_tour` · `p6_menu` · `p6_kbd` · `p6_bells` · CD-P6-01~09) · `tools/development/auto_playcheck/**` ·
> `PHASE5_NOTES_D.md` · `PHASE5_NOTES_I2.md` 6절(tap_blocked · D-105 Q-I2-2) · `PHASE6_NOTES_AX.md`(CR-AX-6 · CR-AX-7 · 고대비) · `PHASE6_NOTES_AR.md` ·
> `docs/quality/defects/BUG-0064.md`.
> 소유 = 브리프 3절 머리(`tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · `presentation/app/debug/ui_tour.gd` ·
> `tests/unit/tools/test_uxh_check.gd` · `tests/integration/ui/test_screen_hit_areas.gd` · 이 메모). 임시 파일 = `build/scratch/p6d/`(git 무시).
> **이 대리 점검은 사람 전체 플레이 MAN-P6-01을 대신하지 않는다** — 도구가 실제 셸·화면을 사람과 같은 입력 길로 밟았을 뿐, 재미 · 읽힘 · 손맛 · 연출 느낌은 사람 몫.

## 0. 진행

| # | 브리프 3절 | 상태 | 커밋 |
|---|---|---|---|
| 1 | 전체 한 바퀴(실제 셸) · 키보드만 | 진행 | `9c315ab` |
| 2 | `ui_tour.gd` 데이터 구동 + 새 화면 | 대기 | — |
| 3 | `tap_blocked` → ④ not_found | 끝(대본) | `9c315ab` |
| 4 | 고대비 × 글자 크기 × ko·en·xx 숫자 | 대기 | — |
| 5 | CR-AX-6 · CR-AX-7 | 대기 | — |
| 6 | BUG-0064 실측 도구 | 대기 | — |
| 7 | 고장 넣기 | 대기 | — |
| 8 | 창 몫 | 화면 잠김(`CGSSessionScreenIsLocked = Yes` — 시작 때) → 창 확인 대기 | — |

## 콘텐츠 미리 합치기(버리는 가지 — 병합·push 안 함)

가지 `p6-d-content-probe`(작업 폴더 `build/scratch/p6d/probe` — git 무시 폴더 안 worktree): `ed7cd3f` + 콘텐츠 가지 `worktree-agent-a068073fe57c76d26`(`476be2d`) 병합 →
임시 커밋(네 모듈 `minimum_core_version` 0.3.0 · `theme.music` = `core.music.*` — 콘텐츠 몫 흉내, I0 CQ-1·CQ-2와 같음) → 내 가지를 차례로 병합.
