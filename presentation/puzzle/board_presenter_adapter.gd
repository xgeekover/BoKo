class_name BoardPresenterAdapter
extends CommandPresenterPort
## [P3 단계 0 스텁 — 구현 P3-C] CommandPresenterPort 실구현(ARCHITECTURE §5.3 — BoardPresenter(Node3D)를 감싸는 RefCounted 어댑터,
## §4.5 "Node 구현체는 포트를 직접 상속할 수 없다"). 1배속에서 LIM-T6 길이 안에 완료 신호(CODING_ENGINE §7.3).
## 생성자 = ARCHITECTURE v0.9.6 §7.2(Queen D-057 CR-8).

var _presenter: BoardPresenter = null


func _init(presenter: BoardPresenter) -> void:
	_presenter = presenter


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


## 감싼 Node가 아직 유효한가(씬 전환 뒤 false)
func is_alive() -> bool:
	return false
