class_name FakeClock
extends ClockPort
## [테스트 대역 — tests/support 전용] ClockPort 대역(ARCHITECTURE §4.5, TEST_PLAN DT-2). 실제로 기다리지 않는다 — advance(ms)로만 흐른다.
## now_msec(단조)와 unix_now(벽시계 초)가 함께 흐른다. set_unix(t)는 벽시계만 옮긴다(시계 되돌림 흉내 — LK-3).
## sleep_ms(ms)는 advance(ms)와 같다 — InstanceLock·FileSaveStorage의 기다리기 Callable로 넘기면 결정적으로 시간이 흐른다.

var _msec: int
var _unix_ms: int
var sleeps: Array[int] = []   # sleep_ms로 요청된 기다리기 기록(재시도 간격 확인 — SD-T27)


func _init(start_unix: int = 1795833600, start_msec: int = 1000) -> void:
	_msec = start_msec
	_unix_ms = start_unix * 1000


func now_msec() -> int:
	return _msec


func unix_now() -> int:
	return floori(_unix_ms / 1000.0)


func advance(ms: int) -> void:
	_msec += ms
	_unix_ms += ms


func advance_sec(sec: int) -> void:
	advance(sec * 1000)


func set_unix(t: int) -> void:
	_unix_ms = t * 1000


func sleep_ms(ms: int) -> void:
	sleeps.append(ms)
	advance(ms)
