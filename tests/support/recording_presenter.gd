class_name RecordingPresenter
extends CommandPresenterPort
## [테스트 대역 — tests/support 전용] CommandPresenterPort 대역(CODING_ENGINE v0.4.1 §13.0 — Queen D-057 CR-14, ARCHITECTURE §4.5).
## 호출 기록(`calls`) · 수동 완료(`pending` + complete_next·complete_all) · `alive` 토글 · `auto_complete`(true면 InstantPresenter처럼
## 같은 호출 안에서 완료). 제품 InstantPresenter와 다른 이름(R-10 — TEST_PLAN LC-T10).
## cancel(g)는 g 이하 세대의 대기를 **완료 신호 없이** 버린다(포트 계약).

var calls: Array[Dictionary] = []          # {"method": StringName, "args": Array} — FakeRig 관례
var alive: bool = true
var auto_complete: bool = false
var pending: Array[Dictionary] = []        # {generation, command_seq} — present_outcome은 seq −1
var speed: float = 1.0
var last_snapshot: BoardSnapshot = null


func present(events: Array[SimulationEvent], generation: int, command_seq: int) -> void:
	calls.append({"method": &"present", "args": [events.duplicate(), generation, command_seq]})
	_enqueue(generation, command_seq)


func present_outcome(success: bool, failure: FailureInfo, generation: int) -> void:
	calls.append({"method": &"present_outcome", "args": [success, failure, generation]})
	_enqueue(generation, -1)


func sync_to(snapshot: BoardSnapshot) -> void:
	calls.append({"method": &"sync_to", "args": [snapshot]})
	last_snapshot = snapshot


func cancel(generation: int) -> void:
	calls.append({"method": &"cancel", "args": [generation]})
	var keep: Array[Dictionary] = []
	for p: Dictionary in pending:
		if int(p["generation"]) > generation:
			keep.append(p)
	pending = keep


func set_speed(multiplier: float) -> void:
	calls.append({"method": &"set_speed", "args": [multiplier]})
	speed = multiplier


func is_alive() -> bool:
	return alive


## 가장 오래된 대기 하나를 완료한다(presentation_completed 1회). 대기가 없으면 false
func complete_next() -> bool:
	if pending.is_empty():
		return false
	var p: Dictionary = pending.pop_front()
	presentation_completed.emit(int(p["generation"]), int(p["command_seq"]))
	return true


## 대기를 모두 차례로 완료한다(완료 처리 중에 새로 생긴 대기까지)
func complete_all() -> void:
	var guard: int = 0
	while complete_next():
		guard += 1
		if guard > 100000:
			break


## 기록에서 한 메서드의 호출 수
func count(method: StringName) -> int:
	var n: int = 0
	for c: Dictionary in calls:
		if c["method"] == method:
			n += 1
	return n


func _enqueue(generation: int, command_seq: int) -> void:
	if auto_complete:
		presentation_completed.emit(generation, command_seq)
		return
	pending.append({"generation": generation, "command_seq": command_seq})
