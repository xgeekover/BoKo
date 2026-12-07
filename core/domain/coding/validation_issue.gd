class_name ValidationIssue
extends RefCounted
## 프로그램 검증 결과(DATA_MODEL §10.7). ExecutionController.prepare() 시그니처에 나온다. to_dict/from_dict = P3 척추(단계 1).
## 코드·심각도·키 = ValidationCodes.

var severity: StringName = &"error"       # &"error" | &"warning"
var code: StringName = &""
var node_id: String = ""                  # 없으면 ""(null)
var slot: String = ""                     # 없으면 ""(null)
var block_id: String = ""                 # 없으면 ""(null)
var message_key: String = ""
var message_args: Dictionary = {}


## 코드에서 심각도·기본 키를 채운 문제 하나
static func make(p_code: StringName, p_node_id: String = "", p_args: Dictionary = {}) -> ValidationIssue:
	var v := ValidationIssue.new()
	v.code = p_code
	v.severity = ValidationCodes.severity(p_code)
	v.node_id = p_node_id
	v.message_key = ValidationCodes.message_key(p_code)
	v.message_args = p_args.duplicate(true)
	return v


func to_dict() -> Dictionary:
	var d: Dictionary = {"severity": String(severity), "code": String(code), "message_key": message_key,
			"message_args": MsgCodec.to_json_value(message_args)}
	if not node_id.is_empty():
		d["node_id"] = node_id
	if not slot.is_empty():
		d["slot"] = slot
	if not block_id.is_empty():
		d["block_id"] = block_id
	return d


static func from_dict(d: Dictionary) -> Result:
	var sev: String = MsgCodec.get_str(d, "severity", "error")
	var c: String = MsgCodec.get_str(d, "code")
	if c.is_empty() or (sev != "error" and sev != "warning"):
		return Result.failure_code(&"bad_value", "ValidationIssue needs code and severity error|warning", "", {"field": "code|severity"})
	var v := ValidationIssue.new()
	v.severity = StringName(sev)
	v.code = StringName(c)
	v.node_id = MsgCodec.get_str(d, "node_id")
	v.slot = MsgCodec.get_str(d, "slot")
	v.block_id = MsgCodec.get_str(d, "block_id")
	v.message_key = MsgCodec.get_str(d, "message_key")
	v.message_args = MsgCodec.from_json_value(MsgCodec.get_dict(d, "message_args"))
	return Result.success(v)
