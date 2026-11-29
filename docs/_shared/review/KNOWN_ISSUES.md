# 반증 검토 전 알려진 문제 (Queen, 2026-11-28)

검토자는 아래 문제를 **다시 보고하지 않는다**(이미 Stage D 수정 목록에 있음). 다만 아래 범주에 속하지 않는 새 문제를 찾으면 보고한다.

1. **역방향 정합 미처리**: 제안을 낸 문서(CODING_ENGINE·MODULE_SYSTEM·UI_UX_SPEC·GAME_DESIGN·TEST_PLAN·PERFORMANCE_PLAN)의 "변경 제안" 절이 아직 "반영됨/보류" 표시 없이 제안 상태로 남아 있고, DATA_MODEL·ARCHITECTURE v0.3과 다른 옛 문구가 있다. 목록: `docs/_shared/INTEGRATION_LOG_DM_AR.md` §5.
2. **CODING_ENGINE이 D-031·D-035 미반영**: 전역 tick·`timed_platform`(감지 `tick+1`, 사라지면 `fell_void{vanish}`, 무한 반복 열쇠 `tick mod L`), "v1 시간 메커닉 없음"(U-CE-11·SIM-G1) 문구, 실패 문구 카탈로그가 해요체(D-035는 피드백 반말).
3. **UI_UX_SPEC §6.15 "감지 = 현재 틱"** → `tick+1`(BRIEF D-031 갱신).
4. **보류 3건**(DATA_MODEL): 즉시 실행 기록 필드, 허브 수집품 "바람방울", 보드 변형 — 사용자 결정 OD와 연동, v1 선택 필드.
5. ADR 상태가 모두 `Proposed`인 것은 의도(Phase 0 승인 시 Accepted).
6. 테스트 216/560개 등은 **계획**이며 구현·실행 전인 것은 의도(Phase 1 이후).
