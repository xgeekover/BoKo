class_name RecordingPresenter
extends CommandPresenterPort
## [테스트 대역 — tests/support 전용 · P3 단계 0 API 스텁, 구현 = P3 단계 1(척추)] CommandPresenterPort 대역
## (CODING_ENGINE §13.0 "호출 기록·수동 완료·`alive` 토글", ARCHITECTURE §4.5). 제품 InstantPresenter와 다른 이름(R-10 — TEST_PLAN LC-T10).
## 수동 완료 = 테스트가 정한 때 presentation_completed를 낸다 — 그 보조 메서드 이름은 PHASE3_NOTES_S CR-14.

var calls: Array[Dictionary] = []   # {"method": StringName, "args": Array} — FakeRig 관례
var alive: bool = true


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
	return alive
