class_name CommandDispatcher
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] 표현 포트(CommandPresenterPort)의 유일한 사용자(§5.11).
signal command_completed(generation: int, command_seq: int, outcome: CommandOutcome)
signal outcome_presented(generation: int)                     # present_outcome 완료(command_seq = -1)

var _presenter: CommandPresenterPort


func _init(presenter: CommandPresenterPort) -> void:
	_presenter = presenter


func dispatch(_command: Command, _world: ProgramWorldPort) -> CommandOutcome:
	return null


func set_generation(_generation: int) -> void:
	pass


func present_outcome(_success: bool, _failure: FailureInfo, _generation: int) -> void:
	pass


func cancel(_generation: int) -> void:
	pass


func sync_to(_snapshot: BoardSnapshot) -> void:
	pass


func set_speed(_multiplier: float) -> void:
	pass
