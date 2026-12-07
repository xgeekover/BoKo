class_name SimulationEvent
extends RefCounted
## 명령을 보드에 적용한 결과(DATA_MODEL §10.3 — 16종). CommandPresenterPort.present() 인수. to_dict/from_dict = P3 척추(단계 1).
## 종류별 필드는 data에 둔다(Cell 필드 = Vector2i — SimulationEventTypes.CELL_FIELDS). to_dict는 공통 필드와 data를 한 사전으로 편다.

const COMMON_KEYS: Array[String] = ["seq", "type", "command_seq", "node_id", "actor_id"]

var seq: int = 0
var type: StringName = &""
var command_seq: int = -1        # 없으면 -1 (DATA_MODEL: int|null — to_dict에서 뺀다)
var node_id: String = ""         # 없으면 ""(null)
var actor_id: String = "boko"
var data: Dictionary = {}        # 종류별 필드


func to_dict() -> Dictionary:
	var d: Dictionary = MsgCodec.to_json_value(data)
	d["seq"] = seq
	d["type"] = String(type)
	d["actor_id"] = actor_id
	if command_seq >= 0:
		d["command_seq"] = command_seq
	if not node_id.is_empty():
		d["node_id"] = node_id
	return d


static func from_dict(d: Dictionary) -> Result:
	var t: String = MsgCodec.get_str(d, "type")
	if not SimulationEventTypes.is_known(StringName(t)):
		return Result.failure_code(&"bad_value", "unknown simulation event type", "", {"field": "type", "value": t})
	var e := SimulationEvent.new()
	e.seq = MsgCodec.get_int(d, "seq")
	e.type = StringName(t)
	e.command_seq = MsgCodec.get_int(d, "command_seq", -1)
	e.node_id = MsgCodec.get_str(d, "node_id")
	e.actor_id = MsgCodec.get_str(d, "actor_id", "boko")
	for k: Variant in d.keys():
		var key: String = String(k)
		if COMMON_KEYS.has(key):
			continue
		if SimulationEventTypes.CELL_FIELDS.has(key):
			var c: Variant = MsgCodec.cell_from_json(d[k])
			e.data[key] = c if c != null else MsgCodec.from_json_value(d[k])
		else:
			e.data[key] = MsgCodec.from_json_value(d[k])
	return Result.success(e)
