class_name SystemClock
extends ClockPort
## ClockPort 실구현(ARCHITECTURE §5.6) — 게임용. 테스트는 tests/support FakeClock(`advance(ms)`), headless 실행은 VirtualClock.
## 기다리기(delay_msec)도 여기 둔다: `OS.*`는 core/infrastructure/platform/** 밖에서 쓸 수 없다(R-16, ADR-0025) —
## FileSaveStorage의 재시도 간격(50 ms, ADR-0007)·InstanceLock의 100 ms 재확인(LK-3)이 이 함수를 Callable로 받는다.


func now_msec() -> int:
	return Time.get_ticks_msec()


func unix_now() -> int:
	return int(Time.get_unix_time_from_system())


## 현재 스레드를 ms만큼 재운다(짧은 재시도 간격 전용 — 프레임 안에서 길게 쓰지 않는다).
static func delay_msec(ms: int) -> void:
	if ms > 0:
		OS.delay_msec(ms)
