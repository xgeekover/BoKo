class_name SenseResult
extends RefCounted
## 감지 결과(DATA_MODEL §10.2). ProgramWorldPort.sense()의 반환. to_dict/from_dict = P3 척추(단계 1).

const SENSORS: Array[StringName] = [&"blocked", &"item", &"goal"]

var sensor: StringName = &""              # &"blocked" | &"item" | &"goal"
var value: bool = false
var checked_cell: Variant = null          # Vector2i 또는 null
var reason: StringName = &""
var entity_id: String = ""                # 없으면 ""(to_dict에서 뺀다 — null)
var tick: int = 0                         # 기준 틱(blocked = tick + 1, item·goal = 현재 tick — D-031)


func to_dict() -> Dictionary:
	var d: Dictionary = {"sensor": String(sensor), "value": value, "reason": String(reason), "tick": tick}
	if checked_cell != null:
		d["checked_cell"] = MsgCodec.to_json_value(checked_cell)
	if not entity_id.is_empty():
		d["entity_id"] = entity_id
	return d


static func from_dict(d: Dictionary) -> Result:
	var s_v: String = MsgCodec.get_str(d, "sensor")
	if not SENSORS.has(StringName(s_v)):
		return Result.failure_code(&"bad_value", "SenseResult.sensor must be blocked/item/goal", "", {"field": "sensor", "value": s_v})
	var r := SenseResult.new()
	r.sensor = StringName(s_v)
	r.value = MsgCodec.get_bool(d, "value")
	r.checked_cell = MsgCodec.cell_from_json(d.get("checked_cell", null))
	r.reason = StringName(MsgCodec.get_str(d, "reason"))
	r.entity_id = MsgCodec.get_str(d, "entity_id")
	r.tick = MsgCodec.get_int(d, "tick")
	return Result.success(r)
