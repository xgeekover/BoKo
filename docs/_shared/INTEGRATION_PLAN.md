# Phase 0 통합 반영 계획 (Queen)

Stage B 작성자들은 소유하지 않은 정본(DATA_MODEL·ARCHITECTURE·PRD)을 고치지 않고 "변경 제안"으로 남겼다. Stage C 반증 검토 전에 이 제안을 한 번에 반영한다(이미 아는 불일치를 검토자가 다시 찾지 않도록).

## 제안 출처
| 문서 | 절 | 대상 | 제안 ID |
|---|---|---|---|
| `docs/coding-system/CODING_ENGINE.md` | §14 | DATA_MODEL / ARCHITECTURE / BRIEF | DMP-1~10 · AMP-1~9 · BP-CE-* |
| `docs/module-system/MODULE_SYSTEM.md` | §14 (끝부분) | DATA_MODEL / ARCHITECTURE / BRIEF / PRD | DMP-* 13건 · AMP-* 9건 · BP-MS-1~5 · PRD 정합 메모(REQ-MOD-012·901) |
| `docs/game-design/UI_UX_SPEC.md` | §12 | DATA_MODEL / ARCHITECTURE / BRIEF | DM-UX-01~13 · BP-UX-1~6 |
| `docs/game-design/GAME_DESIGN.md` | §12 | DATA_MODEL / BRIEF | (B3 완료 후 확인) |
| `docs/quality/TEST_PLAN.md`·`PERFORMANCE_PLAN.md` | 끝 절 | BRIEF / PRD | (B5 완료 후 확인) |
| `docs/_shared/BRIEF.md` | D-026~D-037 | PRD | Queen 결정 중 PRD에 REQ-9xx가 아직 없는 것 |

## Queen 수용 원칙
1. BRIEF 결정(D-번호)과 모순되지 않고 다른 제안과 충돌하지 않으면 **수용**.
2. 원문 요구를 줄이는 제안은 **기각**(원문 §18) — 사유 기록.
3. 두 제안이 충돌하면 BRIEF·실측 근거가 있는 쪽을 택하고, 판단이 어려우면 **보류**로 Queen에게 올린다.
4. 각 제안의 처리(수용/기각/보류 + 사유 + 바뀐 절)를 대상 문서의 변경 이력과 아래 기록에 남긴다.
5. 제안을 낸 문서 쪽 문구도 "반영됨(DATA_MODEL vX §Y)"으로 맞출 필요가 있으면 목록으로 Queen에게 돌려준다(작성자 문서는 통합 작업자가 고치지 않는다).

## 처리 기록
(통합 작업자가 채운다)
