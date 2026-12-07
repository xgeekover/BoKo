class_name InstantPresenter
extends CommandPresenterPort
## [P3 단계 0 스텁 — 구현 = P3 단계 1(척추)] present() 안에서 바로 완료 신호를 보내는 CommandPresenterPort 구현
## (ARCHITECTURE §3.2·§5.3, CODING_ENGINE §6.12). **제품 코드**(테스트 대역 아님 — QD-1). 완료 신호 직전에 VirtualClock을
## 명목 1배속 표현 시간(LIM-T6)만큼 앞당긴다. 생성자·present_nominal_ms = ARCHITECTURE v0.9.6 §5.11(Queen D-057 CR-6).

var _clock: VirtualClock = null


## clock == null이면 시계를 앞당기지 않는다(단위 시험)
func _init(clock: VirtualClock = null) -> void:
	_clock = clock


## LIM-T6 명목 1배속 표현 시간(ms)
static func present_nominal_ms(_events: Array[SimulationEvent]) -> int:
	return 0


func present(_events: Array[SimulationEvent], _generation: int, _command_seq: int) -> void:
	pass


func present_outcome(_success: bool, _failure: FailureInfo, _generation: int) -> void:
	pass


func sync_to(_snapshot: BoardSnapshot) -> void:
	pass


func cancel(_generation: int) -> void:
	pass


func set_speed(_multiplier: float) -> void:
	pass


func is_alive() -> bool:
	return true
