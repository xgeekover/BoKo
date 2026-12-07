class_name FailureInfo
extends RefCounted
## 실패·경고 설명 "어디서·왜"(DATA_MODEL §10.6). CommandPresenterPort 시그니처에 나온다. to_dict/from_dict = P3 척추(단계 1).
## 코드·키 규칙 = FailureCodes.

var code: StringName = &""
var terminal: bool = true
var node_id: String = ""                  # 없으면 ""(null)
var command_seq: int = -1                 # 없으면 -1(null)
var cell: Variant = null                  # Vector2i 또는 null
var h: int = 0
var facing: StringName = &""              # "N"|"E"|"S"|"W" 또는 &""(없음)
var entity_id: String = ""                # 없으면 ""(null)
var message_key: String = ""
var message_args: Dictionary = {}
var hint_key: String = ""                 # 없으면 ""(null)
var details: String = ""


## 코드에서 기본 키·terminal을 채운 FailureInfo(변형 키는 만든 뒤 바꾼다)
static func make(p_code: StringName, p_node_id: String = "") -> FailureInfo:
	var f := FailureInfo.new()
	f.code = p_code
	f.terminal = FailureCodes.is_terminal(p_code)
	f.node_id = p_node_id
	f.message_key = FailureCodes.message_key(p_code)
	if f.terminal:
		f.hint_key = FailureCodes.hint_key(p_code)
	return f


func to_dict() -> Dictionary:
	var d: Dictionary = {"code": String(code), "terminal": terminal, "h": h, "message_key": message_key,
			"message_args": MsgCodec.to_json_value(message_args), "details": details}
	if not node_id.is_empty():
		d["node_id"] = node_id
	if command_seq >= 0:
		d["command_seq"] = command_seq
	if cell != null:
		d["cell"] = MsgCodec.to_json_value(cell)
	if facing != &"":
		d["facing"] = String(facing)
	if not entity_id.is_empty():
		d["entity_id"] = entity_id
	if not hint_key.is_empty():
		d["hint_key"] = hint_key
	return d


static func from_dict(d: Dictionary) -> Result:
	var c: String = MsgCodec.get_str(d, "code")
	if c.is_empty():
		return Result.failure_code(&"bad_value", "FailureInfo.code is required", "", {"field": "code"})
	var f := FailureInfo.new()
	f.code = StringName(c)
	f.terminal = MsgCodec.get_bool(d, "terminal", true)
	f.node_id = MsgCodec.get_str(d, "node_id")
	f.command_seq = MsgCodec.get_int(d, "command_seq", -1)
	f.cell = MsgCodec.cell_from_json(d.get("cell", null))
	f.h = MsgCodec.get_int(d, "h")
	f.facing = StringName(MsgCodec.get_str(d, "facing"))
	f.entity_id = MsgCodec.get_str(d, "entity_id")
	f.message_key = MsgCodec.get_str(d, "message_key")
	f.message_args = MsgCodec.from_json_value(MsgCodec.get_dict(d, "message_args"))
	f.hint_key = MsgCodec.get_str(d, "hint_key")
	f.details = MsgCodec.get_str(d, "details")
	return Result.success(f)
