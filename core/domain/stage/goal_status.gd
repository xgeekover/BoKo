class_name GoalStatus
extends RefCounted
## 목표 충족 상태(DATA_MODEL §7.5·§10.8 goal_status 원소). ProgramWorldPort.evaluate_goals()의 원소. to_dict/from_dict = P3 척추.

var goal_index: int = 0
var type: StringName = &""
var satisfied: bool = false
var current: int = 0
var required: int = 0


func to_dict() -> Dictionary:
	return {"goal_index": goal_index, "type": String(type), "satisfied": satisfied, "current": current, "required": required}


static func from_dict(d: Dictionary) -> Result:
	var t: String = MsgCodec.get_str(d, "type")
	if t.is_empty():
		return Result.failure_code(&"bad_value", "GoalStatus.type is required", "", {"field": "type"})
	var g := GoalStatus.new()
	g.goal_index = MsgCodec.get_int(d, "goal_index")
	g.type = StringName(t)
	g.satisfied = MsgCodec.get_bool(d, "satisfied")
	g.current = MsgCodec.get_int(d, "current")
	g.required = MsgCodec.get_int(d, "required")
	return Result.success(g)
