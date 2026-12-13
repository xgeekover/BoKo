class_name StageResult
extends RefCounted
## 평가 결과(DATA_MODEL §10.9 — StageEvaluator·StarRater). P3 = 실제(Queen D-056 C-6, P3-B — 값은 StageEvaluator.evaluate가 채운다).
## stars만 P4(StarRater.rate — 평가 사슬 ST-1이 채운다). 그 전에는 0.
## (P6-PR — DATA_MODEL §10.9 v0.7.10 선택 필드, Queen D-080 Q-A2) gems_collected = final_snapshot에서 수집된 gem 엔티티 id(coins_collected와
## 같은 꼴 — 저장 stages[].gems_collected·stats.gems_collected_total의 근거) · blocks_used_ids = 이번 프로그램에 쓴 블록 종류(중복 없음·정렬 —
## stats.blocks_succeeded_with의 근거). 둘 다 비면 to_dict에 쓰지 않는다(선택 필드 — 옛 꼴 그대로).

var stage_id: StringName = &""
var attempt_id: String = ""
var success: bool = false
var stars: int = 0
var blocks_used: int = 0
var commands_executed: int = 0
var steps_executed: int = 0
var attempt_index: int = 0
var hints_used_max_level: int = 0
var step_mode_used: bool = false
var fixed_after_failure: bool = false
var coins_collected: PackedStringArray = PackedStringArray()
var gems_collected: PackedStringArray = PackedStringArray()
var blocks_used_ids: PackedStringArray = PackedStringArray()
var failure_code: StringName = &""
var goal_status: Array = []


## DATA_MODEL §10.9 — to_dict/from_dict = P3 척추(단계 1). failure_code가 비면 null(뺀다). attempt_id는 메모리 필드(저장하지 않음)
func to_dict() -> Dictionary:
	var d: Dictionary = {"stage_id": String(stage_id), "attempt_id": attempt_id, "success": success, "stars": stars,
			"blocks_used": blocks_used, "commands_executed": commands_executed, "steps_executed": steps_executed,
			"attempt_index": attempt_index, "hints_used_max_level": hints_used_max_level, "step_mode_used": step_mode_used,
			"fixed_after_failure": fixed_after_failure, "coins_collected": MsgCodec.to_json_value(coins_collected),
			"goal_status": MsgCodec.to_json_value(goal_status)}
	if failure_code != &"":
		d["failure_code"] = String(failure_code)
	if not gems_collected.is_empty():
		d["gems_collected"] = MsgCodec.to_json_value(gems_collected)
	if not blocks_used_ids.is_empty():
		d["blocks_used_ids"] = MsgCodec.to_json_value(blocks_used_ids)
	return d


static func from_dict(d: Dictionary) -> Result:
	var sid: String = MsgCodec.get_str(d, "stage_id")
	if sid.is_empty():
		return Result.failure_code(&"bad_value", "StageResult.stage_id is required", "", {"field": "stage_id"})
	var r := StageResult.new()
	r.stage_id = StringName(sid)
	r.attempt_id = MsgCodec.get_str(d, "attempt_id")
	r.success = MsgCodec.get_bool(d, "success")
	r.stars = MsgCodec.get_int(d, "stars")
	r.blocks_used = MsgCodec.get_int(d, "blocks_used")
	r.commands_executed = MsgCodec.get_int(d, "commands_executed")
	r.steps_executed = MsgCodec.get_int(d, "steps_executed")
	r.attempt_index = MsgCodec.get_int(d, "attempt_index")
	r.hints_used_max_level = MsgCodec.get_int(d, "hints_used_max_level")
	r.step_mode_used = MsgCodec.get_bool(d, "step_mode_used")
	r.fixed_after_failure = MsgCodec.get_bool(d, "fixed_after_failure")
	r.coins_collected = MsgCodec.get_str_array(d, "coins_collected")
	r.gems_collected = MsgCodec.get_str_array(d, "gems_collected")
	r.blocks_used_ids = MsgCodec.get_str_array(d, "blocks_used_ids")
	r.failure_code = StringName(MsgCodec.get_str(d, "failure_code"))
	var gs: Variant = d.get("goal_status", [])
	r.goal_status = MsgCodec.from_json_value(gs) if typeof(gs) == TYPE_ARRAY else []
	return Result.success(r)
