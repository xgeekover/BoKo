class_name PaletteSpec
extends RefCounted
## 스테이지 팔레트(DATA_MODEL §7.6). from_dict/to_dict = P3 척추(단계 1) — 꼴(타입) 검사만. BlockRegistry 대조·`block_limits` 키 ⊆
## `blocks`·`input_limits` 범위 같은 내용 규칙은 모듈 검증기(P4)·ProgramValidator(P3-A)가 본다.
## 기본값(§7.6): max_functions = 함수 블록(function_define)이 있으면 1 아니면 0, max_variables = 변수 블록(variable_set·
## variable_change·value_variable)이 있으면 2 아니면 0.

const FUNCTION_BLOCKS: Array[StringName] = [&"function_define"]
const VARIABLE_BLOCKS: Array[StringName] = [&"variable_set", &"variable_change", &"value_variable"]

var blocks: Array[StringName] = []
var max_blocks: Variant = null             # int 또는 null(제한 없음)
var block_limits: Dictionary = {}          # block_id(String) → int
var max_functions: int = 0
var max_variables: int = 0
var preset_variables: Array[VariableDecl] = []
var input_limits: Dictionary = {}          # "<block_id>.<input>" → {min: int, max: int}


static func from_dict(d: Dictionary) -> Result:
	var bv: Variant = d.get("blocks", null)
	if typeof(bv) != TYPE_ARRAY:
		return Result.failure_code(&"bad_value", "palette.blocks must be an array of block ids", "", {"field": "blocks"})
	var p := PaletteSpec.new()
	for item: Variant in (bv as Array):
		if typeof(item) != TYPE_STRING:
			return Result.failure_code(&"bad_value", "palette.blocks must hold block id strings", "", {"field": "blocks"})
		p.blocks.append(StringName(item))
	var mb: Variant = d.get("max_blocks", null)
	if mb != null:
		if not Ids.is_json_int(mb):
			return Result.failure_code(&"bad_value", "palette.max_blocks must be an integer or null", "", {"field": "max_blocks"})
		p.max_blocks = Ids.to_json_int(mb)
	var bl: Variant = d.get("block_limits", {})
	if typeof(bl) != TYPE_DICTIONARY:
		return Result.failure_code(&"bad_value", "palette.block_limits must be an object", "", {"field": "block_limits"})
	for k: Variant in (bl as Dictionary).keys():
		if not Ids.is_json_int(bl[k]):
			return Result.failure_code(&"bad_value", "palette.block_limits values must be integers", "", {"field": "block_limits"})
		p.block_limits[String(k)] = Ids.to_json_int(bl[k])
	p.max_functions = 1 if _has_any(p.blocks, FUNCTION_BLOCKS) else 0
	p.max_variables = 2 if _has_any(p.blocks, VARIABLE_BLOCKS) else 0
	for key: String in ["max_functions", "max_variables"]:
		var v: Variant = d.get(key, null)
		if v == null:
			continue
		if not Ids.is_json_int(v):
			return Result.failure_code(&"bad_value", "palette.%s must be an integer" % key, "", {"field": key})
		if key == "max_functions":
			p.max_functions = Ids.to_json_int(v)
		else:
			p.max_variables = Ids.to_json_int(v)
	var pv: Variant = d.get("preset_variables", [])
	if typeof(pv) != TYPE_ARRAY:
		return Result.failure_code(&"bad_value", "palette.preset_variables must be an array", "", {"field": "preset_variables"})
	for item: Variant in (pv as Array):
		var vr: Result = VariableDecl.from_dict(item if typeof(item) == TYPE_DICTIONARY else {})
		if not vr.ok:
			return vr
		p.preset_variables.append(vr.value)
	var il: Variant = d.get("input_limits", {})
	if typeof(il) != TYPE_DICTIONARY:
		return Result.failure_code(&"bad_value", "palette.input_limits must be an object", "", {"field": "input_limits"})
	for k: Variant in (il as Dictionary).keys():
		var r: Variant = il[k]
		if typeof(r) != TYPE_DICTIONARY or not Ids.is_json_int((r as Dictionary).get("min", null)) \
				or not Ids.is_json_int((r as Dictionary).get("max", null)):
			return Result.failure_code(&"bad_value", "palette.input_limits values must be {min:int, max:int}", "",
					{"field": "input_limits", "key": String(k)})
		p.input_limits[String(k)] = {"min": Ids.to_json_int(r["min"]), "max": Ids.to_json_int(r["max"])}
	return Result.success(p)


func to_dict() -> Dictionary:
	var pv: Array = []
	for v: VariableDecl in preset_variables:
		pv.append(v.to_dict())
	var d: Dictionary = {"blocks": MsgCodec.to_json_value(blocks), "block_limits": block_limits.duplicate(true),
			"max_functions": max_functions, "max_variables": max_variables, "preset_variables": pv,
			"input_limits": input_limits.duplicate(true)}
	if max_blocks != null:
		d["max_blocks"] = max_blocks
	return d


func has_block(block_id: StringName) -> bool:
	return blocks.has(block_id)


static func _has_any(list: Array[StringName], wanted: Array[StringName]) -> bool:
	for b: StringName in wanted:
		if list.has(b):
			return true
	return false
