class_name VariableDecl
extends RefCounted
## 변수 선언(DATA_MODEL §5.2 VariableDecl). from_dict/to_dict = P3 척추(단계 1).

var variable_id: String = ""
var label: String = ""          # 아이가 붙인 이름(표시 전용, 1~12자). 없으면 ""
var label_key: String = ""      # 프리셋 이름 키(예: core.var.fuel). 없으면 ""
var initial: int = 0            # 실행 시작 시 값(−9999~9999 — 범위 검사는 검증기)


static func make(p_variable_id: String, p_label_key: String = "", p_initial: int = 0) -> VariableDecl:
	var v := VariableDecl.new()
	v.variable_id = p_variable_id
	v.label_key = p_label_key
	v.initial = p_initial
	return v


static func from_dict(d: Dictionary) -> Result:
	var vid: String = MsgCodec.get_str(d, "variable_id")
	if vid.is_empty():
		return Result.failure_code(&"bad_value", "VariableDecl.variable_id is required", "", {"field": "variable_id"})
	var iv: Variant = d.get("initial", 0)
	if not Ids.is_json_int(iv):
		return Result.failure_code(&"bad_value", "VariableDecl.initial must be an integer", "", {"field": "initial"})
	var v := VariableDecl.new()
	v.variable_id = vid
	v.label = MsgCodec.get_str(d, "label")
	v.label_key = MsgCodec.get_str(d, "label_key")
	v.initial = Ids.to_json_int(iv)
	return Result.success(v)


func to_dict() -> Dictionary:
	var d: Dictionary = {"variable_id": variable_id, "initial": initial}
	if not label.is_empty():
		d["label"] = label
	if not label_key.is_empty():
		d["label_key"] = label_key
	return d
