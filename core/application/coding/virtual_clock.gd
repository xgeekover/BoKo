class_name VirtualClock
extends ClockPort
## [P3 단계 0 스텁 — 구현 = P3 단계 1(척추)] OS 시간 없는 ClockPort 구현(ARCHITECTURE §3.2, CODING_ENGINE §6.12·LIM-T0).
## **제품 코드**(테스트 대역 아님 — CLI 검증기·StageSolutionChecker가 tests/support를 쓸 수 없다, QD-1). advance(ms)로만 흐른다.


func now_msec() -> int:
	return 0


func unix_now() -> int:
	return 0


## HeadlessRunner가 tick 루프마다 advance(100), InstantPresenter가 present()마다 명목 1배속 표현 시간(LIM-T6)만큼
func advance(_ms: int) -> void:
	pass
