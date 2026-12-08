class_name UnlockCondition
extends RefCounted
## 잠금 해제 조건 하나(DATA_MODEL §8.4). UnlockSpec.requires·UnlockStatus.unmet·assumed의 원소.
## P4 단계 1(P4-S 척추) = from_dict·to_dict 실제 — 꼴 규칙은 모듈 검증(SchemaReader.check_unlock_spec)과 **같은 표**(SchemaReader.UNLOCK_CONDITIONS)를
## 쓴다. 평가(충족·간주)는 UnlockEvaluator(P4-A).

## DATA_MODEL §8.4 조건 종류 9개(파라미터): always(—) · stage_completed(stage_id) · stage_stars_at_least(stage_id, stars) ·
## mission_completed(mission_id) · world_completed(world_id) · world_stars_at_least(world_id, stars) ·
## stages_completed_in_world(world_id, count) · stars_total_at_least(stars) · xp_at_least(xp)
const TYPES: Array[StringName] = [&"always", &"stage_completed", &"stage_stars_at_least", &"mission_completed",
		&"world_completed", &"world_stars_at_least", &"stages_completed_in_world", &"stars_total_at_least", &"xp_at_least"]

var type: StringName = &""       # DATA_MODEL §8.4 조건 종류(TYPES)
var params: Dictionary = {}      # 종류별 파라미터만(stage_id·mission_id·world_id = String, stars·count·xp = int ≥ 0)


## d = {type, <파라미터>…}. 모르는 키는 무시한다(모듈 검증이 이미 경고). 실패 code: &"unlock_condition_invalid"(args.type·args.param)
static func from_dict(d: Dictionary) -> Result:
	var t_v: Variant = d.get("type", null)
	if typeof(t_v) != TYPE_STRING or not SchemaReader.UNLOCK_CONDITIONS.has(t_v):
		return Result.failure(BokoError.make(&"unlock_condition_invalid", "unknown unlock condition type", "", {"type": str(t_v)}))
	var c := UnlockCondition.new()
	c.type = StringName(t_v)
	var spec: Dictionary = SchemaReader.UNLOCK_CONDITIONS[t_v]
	for pk: String in spec.keys():
		var kind: String = spec[pk]
		var v: Variant = d.get(pk, null)
		if kind == "count":
			if not Ids.is_json_int(v) or Ids.to_json_int(v) < 0:
				return _bad(c.type, pk, "must be an integer >= 0")
			c.params[pk] = Ids.to_json_int(v)
		else:
			var good: bool = typeof(v) == TYPE_STRING and (Ids.is_ns_id(v) if kind == "ns_id" else Ids.is_module_id(v))
			if not good:
				return _bad(c.type, pk, "must be a " + kind)
			c.params[pk] = String(v)
	return Result.success(c)


func to_dict() -> Dictionary:
	var d: Dictionary = {"type": String(type)}
	var keys: Array = params.keys()
	keys.sort()
	for k: Variant in keys:
		d[k] = params[k]
	return d


static func _bad(t: StringName, param: String, message: String) -> Result:
	return Result.failure(BokoError.make(&"unlock_condition_invalid", "%s.%s %s" % [String(t), param, message], "",
			{"type": String(t), "param": param}))
