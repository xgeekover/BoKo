class_name GoalStatus
extends RefCounted
## [P1 스텁 — 실제 구현 P3] 목표 충족 상태(DATA_MODEL §7.5·§14). ProgramWorldPort.evaluate_goals()의 원소.

var goal_index: int = 0
var type: StringName = &""
var satisfied: bool = false
var current: int = 0
var required: int = 0


func to_dict() -> Dictionary:
	return {}   # P3
