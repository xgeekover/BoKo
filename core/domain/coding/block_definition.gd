class_name BlockDefinition
extends RefCounted
## 블록 정의 값 객체(`boko.blocks` 원소, DATA_MODEL §4.3 — 원문 §5.2 속성 10종). from_dict/to_dict = P3 척추(단계 1):
## **꼴(필드 존재·JSON 타입) 검사만** 한다 — 값 규칙(REG-01~REG-16: 열거 값·유형 조합·키 존재·아이콘 존재 …)은 BlockRegistry(P3-A).
## 하위 구조 BlockInputParam·BlockSlotDef(DATA_MODEL §4.4)는 DATA_MODEL §14대로 같은 파일 안 클래스다(밖에서는 `BlockDefinition.BlockInputParam`).
## 필드 이름 = DATA_MODEL 필드 그대로. 점 이름(`placement.contexts` 등)은 `_`로 잇고, 전역 함수와 겹치는 `min`·`max`·`default`는
## `_value`를 붙였다(경고 = 오류 — shadowed_global_identifier). JSON null = Variant null.
## to_dict = 필드에서 다시 만든 정규형(값이 없는 선택 필드는 뺀다) — from_dict(to_dict(x)).to_dict() == to_dict(x).


## DATA_MODEL §4.4 InputParam
class BlockInputParam:
	extends RefCounted
	var name: StringName = &""
	var type: StringName = &""                 # &"int" | &"bool" | &"enum" | &"text" | &"function_ref" | &"variable_ref"
	var default_value: Variant = null          # JSON `default`
	var min_value: Variant = null              # JSON `min` (int 또는 null)
	var max_value: Variant = null              # JSON `max` (int 또는 null)
	var max_length: int = 0                    # `text`일 때 필수(1~32), 그 밖 0
	var values: Array[String] = []             # `enum`일 때
	var accepts_expression: bool = false
	var expression_type: StringName = &""      # &"number" | &"boolean" | &""
	var label_key: String = ""

	func to_dict() -> Dictionary:
		var d: Dictionary = {"name": String(name), "type": String(type), "accepts_expression": accepts_expression}
		if default_value != null:
			d["default"] = MsgCodec.to_json_value(default_value)
		if min_value != null:
			d["min"] = min_value
		if max_value != null:
			d["max"] = max_value
		if max_length > 0:
			d["max_length"] = max_length
		if not values.is_empty():
			d["values"] = values.duplicate()
		if expression_type != &"":
			d["expression_type"] = String(expression_type)
		if not label_key.is_empty():
			d["label_key"] = label_key
		return d


## DATA_MODEL §4.4 SlotDef
class BlockSlotDef:
	extends RefCounted
	var name: StringName = &""                 # body·then·else·condition·value·left·right·operand
	var kind: StringName = &""                 # &"statements" | &"expression"
	var expects: StringName = &""              # &"boolean" | &"number" | &""
	var required: bool = false
	var min_items: int = 0
	var max_items: Variant = null              # int 또는 null
	var accepts_block_types: Array[StringName] = []

	func to_dict() -> Dictionary:
		var d: Dictionary = {"name": String(name), "kind": String(kind), "required": required, "min_items": min_items,
				"accepts_block_types": MsgCodec.to_json_value(accepts_block_types)}
		if expects != &"":
			d["expects"] = String(expects)
		if max_items != null:
			d["max_items"] = max_items
		return d


const REQUIRED_STRINGS: Array[String] = ["block_id", "name_key", "description_key", "icon", "block_type", "category", "output"]

var block_id: StringName = &""
var name_key: String = ""
var description_key: String = ""
var help_key: String = ""                      # 없으면 ""
var icon: String = ""                          # AssetRef(res://)
var block_type: StringName = &""
var category: StringName = &""
var output: StringName = &""                   # &"none" | &"boolean" | &"number"
var inputs: Array[BlockInputParam] = []
var slots: Array[BlockSlotDef] = []
var placement_contexts: Array[StringName] = [] # `placement.contexts`
var execution: Dictionary = {}                 # ExecutionSpec(DATA_MODEL §4.4) 원본 — kind·op·command·sensor·args·repeat_input
var level: int = 0
var concepts: Array[StringName] = []
var availability_enabled: bool = false         # `availability.enabled`
var availability_since_core: SemVer = null     # `availability.since_core`
var availability_experimental: bool = false    # `availability.experimental`
var counts_as_block: bool = true
var ui_shape: StringName = &""                 # `ui.shape`(편집기 모양 힌트, 없으면 유형별 기본)


static func _bad(block: String, field: String, why: String) -> Result:
	return Result.failure_code(&"block_def_invalid", "block %s: %s %s" % [block, field, why], "",
			{"block_id": block, "field": field})


static func from_dict(d: Dictionary) -> Result:
	var bid: String = MsgCodec.get_str(d, "block_id")
	for key: String in REQUIRED_STRINGS:
		if typeof(d.get(key, null)) != TYPE_STRING:
			return _bad(bid, key, "must be a string")
	var b := BlockDefinition.new()
	b.block_id = StringName(bid)
	b.name_key = d["name_key"]
	b.description_key = d["description_key"]
	b.icon = d["icon"]
	b.block_type = StringName(d["block_type"])
	b.category = StringName(d["category"])
	b.output = StringName(d["output"])
	var hk: Variant = d.get("help_key", null)
	if hk != null:
		if typeof(hk) != TYPE_STRING:
			return _bad(bid, "help_key", "must be a string or null")
		b.help_key = hk
	# inputs
	var iv: Variant = d.get("inputs", [])
	if typeof(iv) != TYPE_ARRAY:
		return _bad(bid, "inputs", "must be an array")
	for item: Variant in (iv as Array):
		if typeof(item) != TYPE_DICTIONARY:
			return _bad(bid, "inputs", "must hold objects")
		var ip: Dictionary = item
		if typeof(ip.get("name", null)) != TYPE_STRING or typeof(ip.get("type", null)) != TYPE_STRING:
			return _bad(bid, "inputs[].name/type", "must be strings")
		var p := BlockInputParam.new()
		p.name = StringName(ip["name"])
		p.type = StringName(ip["type"])
		p.default_value = MsgCodec.from_json_value(ip.get("default", null))
		for pair: Array in [["min", "min_value"], ["max", "max_value"]]:
			var nv: Variant = ip.get(pair[0], null)
			if nv != null and not Ids.is_json_int(nv):
				return _bad(bid, "inputs[].%s" % pair[0], "must be an integer or null")
			if nv != null:
				if pair[0] == "min":
					p.min_value = Ids.to_json_int(nv)
				else:
					p.max_value = Ids.to_json_int(nv)
		p.max_length = MsgCodec.get_int(ip, "max_length")
		var vals: Variant = ip.get("values", [])
		if typeof(vals) == TYPE_ARRAY:
			for s: Variant in (vals as Array):
				if typeof(s) == TYPE_STRING:
					p.values.append(s)
		p.accepts_expression = MsgCodec.get_bool(ip, "accepts_expression")
		p.expression_type = StringName(MsgCodec.get_str(ip, "expression_type"))
		p.label_key = MsgCodec.get_str(ip, "label_key")
		b.inputs.append(p)
	# slots
	var sv: Variant = d.get("slots", [])
	if typeof(sv) != TYPE_ARRAY:
		return _bad(bid, "slots", "must be an array")
	for item: Variant in (sv as Array):
		if typeof(item) != TYPE_DICTIONARY:
			return _bad(bid, "slots", "must hold objects")
		var sd: Dictionary = item
		if typeof(sd.get("name", null)) != TYPE_STRING or typeof(sd.get("kind", null)) != TYPE_STRING:
			return _bad(bid, "slots[].name/kind", "must be strings")
		var s := BlockSlotDef.new()
		s.name = StringName(sd["name"])
		s.kind = StringName(sd["kind"])
		s.expects = StringName(MsgCodec.get_str(sd, "expects"))
		s.required = MsgCodec.get_bool(sd, "required", s.kind == &"expression")
		s.min_items = MsgCodec.get_int(sd, "min_items")
		var mi: Variant = sd.get("max_items", null)
		s.max_items = Ids.to_json_int(mi) if Ids.is_json_int(mi) else null
		for t: String in MsgCodec.get_str_array(sd, "accepts_block_types"):
			s.accepts_block_types.append(StringName(t))
		b.slots.append(s)
	# placement · execution · level · concepts
	var pl: Variant = d.get("placement", null)
	if typeof(pl) != TYPE_DICTIONARY or typeof((pl as Dictionary).get("contexts", null)) != TYPE_ARRAY:
		return _bad(bid, "placement.contexts", "must be an array")
	for c: String in MsgCodec.get_str_array(pl, "contexts"):
		b.placement_contexts.append(StringName(c))
	var ex: Variant = d.get("execution", null)
	if typeof(ex) != TYPE_DICTIONARY or typeof((ex as Dictionary).get("kind", null)) != TYPE_STRING:
		return _bad(bid, "execution.kind", "must be a string")
	b.execution = MsgCodec.from_json_value(ex)
	if not Ids.is_json_int(d.get("level", null)):
		return _bad(bid, "level", "must be an integer")
	b.level = Ids.to_json_int(d["level"])
	for c: String in MsgCodec.get_str_array(d, "concepts"):
		b.concepts.append(StringName(c))
	# availability
	var av: Variant = d.get("availability", null)
	if typeof(av) != TYPE_DICTIONARY or typeof((av as Dictionary).get("enabled", null)) != TYPE_BOOL \
			or typeof((av as Dictionary).get("since_core", null)) != TYPE_STRING:
		return _bad(bid, "availability.enabled/since_core", "must be bool/string")
	b.availability_enabled = av["enabled"]
	b.availability_since_core = SemVer.parse(av["since_core"])
	if b.availability_since_core == null:
		return _bad(bid, "availability.since_core", "must be a SemVer")
	b.availability_experimental = MsgCodec.get_bool(av, "experimental")
	b.counts_as_block = MsgCodec.get_bool(d, "counts_as_block", true)
	var ui: Variant = d.get("ui", null)
	if typeof(ui) == TYPE_DICTIONARY:
		b.ui_shape = StringName(MsgCodec.get_str(ui, "shape"))
	return Result.success(b)


func to_dict() -> Dictionary:
	var ins: Array = []
	for p: BlockInputParam in inputs:
		ins.append(p.to_dict())
	var sls: Array = []
	for s: BlockSlotDef in slots:
		sls.append(s.to_dict())
	var d: Dictionary = {"block_id": String(block_id), "name_key": name_key, "description_key": description_key, "icon": icon,
			"block_type": String(block_type), "category": String(category), "output": String(output), "inputs": ins,
			"slots": sls, "placement": {"contexts": MsgCodec.to_json_value(placement_contexts)},
			"execution": MsgCodec.to_json_value(execution), "level": level, "concepts": MsgCodec.to_json_value(concepts),
			"availability": {"enabled": availability_enabled,
				"since_core": availability_since_core.to_string() if availability_since_core != null else "",
				"experimental": availability_experimental},
			"counts_as_block": counts_as_block}
	if not help_key.is_empty():
		d["help_key"] = help_key
	if ui_shape != &"":
		d["ui"] = {"shape": String(ui_shape)}
	return d


## 처리기 키(CODING_ENGINE §2.4 "처리기 키" 열): command.<command> · control.<op>(if·if_else = control.if) · sensor.<sensor> ·
## function.<op> · variable.<op> · expression.<op>. 모르는 kind면 &""
func handler_key() -> StringName:
	var kind: String = MsgCodec.get_str(execution, "kind")
	var leaf: String = ""
	match kind:
		"command":
			leaf = MsgCodec.get_str(execution, "command")
		"sensor":
			leaf = MsgCodec.get_str(execution, "sensor")
		"control":
			leaf = MsgCodec.get_str(execution, "op")
			if leaf == "if_else":
				leaf = "if"
		"function", "variable", "expression":
			leaf = MsgCodec.get_str(execution, "op")
		_:
			return &""
	return StringName(kind + "." + leaf) if not leaf.is_empty() else &""
