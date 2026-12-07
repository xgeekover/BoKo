class_name VirtualClock
extends ClockPort
## OS 시간 없는 ClockPort 구현(ARCHITECTURE §3.2·v0.9.6 §5.11, CODING_ENGINE §6.12·LIM-T0) — P3 척추(단계 1).
## **제품 코드**(테스트 대역 아님 — CLI 검증기·StageSolutionChecker가 tests/support를 쓸 수 없다, QD-1). advance(ms)로만 흐른다.
## 벽시계(unix_now)는 0초에서 시작해 같은 양만큼 흐른다 — headless 실행은 날짜를 쓰지 않는다(결정성).

var _msec: int = 0


func now_msec() -> int:
	return _msec


func unix_now() -> int:
	return _msec / 1000


## HeadlessRunner가 tick 루프마다 advance(100), InstantPresenter가 present()마다 명목 1배속 표현 시간(LIM-T6)만큼. 음수는 무시
func advance(ms: int) -> void:
	if ms > 0:
		_msec += ms
