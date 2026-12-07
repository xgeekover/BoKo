class_name BoardPresenterAdapter
extends CommandPresenterPort
## CommandPresenterPort 실구현(ARCHITECTURE §5.3 — BoardPresenter(Node3D)를 감싸는 RefCounted 어댑터,
## §4.5 "Node 구현체는 포트를 직접 상속할 수 없다"). 1배속에서 LIM-T6 길이 안에 완료 신호(CODING_ENGINE §7.3 — BoardPresenter.plan).
## 생성자 = ARCHITECTURE v0.9.6 §7.2(Queen D-057 CR-8). P3-C 단계 2.
## 포트 계약: present()/present_outcome() 한 번에 presentation_completed 정확히 1회 — 단 cancel(g)로 취소된 세대 g 이하는 보내지 않는다.
##   · 취소 뒤 늦게 온 present(g ≤ 취소 세대)는 그리지도 완료하지도 않는다(어댑터가 먼저 거름 — 디스패처 세대 필터와 이중 방어)
##   · 감싼 노드가 사라지면(씬 전환·queue_free) is_alive() = false → 디스패처가 기다리지 않고 즉시 완료(CD-3). 그때 부른 표현은 무시
##   · 트리 밖 노드는 Tween이 돌지 않아 완료를 못 보내므로 살아 있지 않은 것으로 본다

var _presenter: BoardPresenter = null
var _cancelled_upto: int = -1
var _speed: float = 1.0


func _init(presenter: BoardPresenter) -> void:
	_presenter = presenter
	if _presenter != null:
		_presenter.presentation_finished.connect(_on_finished)


func present(events: Array[SimulationEvent], generation: int, command_seq: int) -> void:
	if generation <= _cancelled_upto or not is_alive():
		return
	_presenter.play_command(events, generation, command_seq)


func present_outcome(success: bool, failure: FailureInfo, generation: int) -> void:
	if generation <= _cancelled_upto or not is_alive():
		return
	_presenter.play_outcome(success, failure, generation)


func sync_to(snapshot: BoardSnapshot) -> void:
	if _alive_node():
		_presenter.sync_to(snapshot)


func cancel(generation: int) -> void:
	_cancelled_upto = maxi(_cancelled_upto, generation)
	if _alive_node():
		_presenter.cancel_upto(generation)


func set_speed(multiplier: float) -> void:
	_speed = multiplier
	if _alive_node():
		_presenter.set_speed(multiplier)


## 감싼 Node가 아직 유효한가(씬 전환 뒤 false) — 해제됨·해제 예약·트리 밖이면 false
func is_alive() -> bool:
	return _alive_node() and _presenter.is_inside_tree()


func get_presenter() -> BoardPresenter:
	return _presenter if _alive_node() else null


func get_speed() -> float:
	return _speed


func _alive_node() -> bool:
	return is_instance_valid(_presenter) and not _presenter.is_queued_for_deletion()


func _on_finished(generation: int, command_seq: int) -> void:
	if generation <= _cancelled_upto:
		return
	presentation_completed.emit(generation, command_seq)
