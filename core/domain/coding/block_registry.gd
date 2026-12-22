class_name BlockRegistry
extends RefCounted
## 블록 정의 레지스트리(CODING_ENGINE §2 — 공개 API §2.2). 부팅 때 CompositionRoot가 core/data/blocks/blocks.json을 register_catalog → freeze.
## P3 척추(단계 1): register·register_catalog(형식 머리 + BlockDefinition 꼴 + 중복, 전부 아니면 전무)·freeze·조회.
## P3-A(단계 2): 등록 규칙 REG-01~REG-14(§2.3 — register·register_catalog 안. REG-04 아이콘 존재는 조립 루트(CompositionRoot.missing_block_icons — 부팅 오류), REG-15·16은 CI 시험) ·
## 연결 질의 can_place·can_place_in_input(§2.5 CP-1~4) · 팔레트 build_palette(§2.6).
## 레지스트리는 프로그램 상태를 모른다(무상태 질의 — §2.1). 프로그램에 따라 달라지는 제약은 ProgramModel(§3.4)·ProgramValidator(§4).

const FORMAT: String = "boko.blocks"
const CATEGORY_ORDER: Array[StringName] = [&"motion", &"action", &"loop", &"condition",
		&"function", &"variable", &"math", &"logic"]
## DATA_MODEL §4.3 block_type 열거 → 그 유형의 output(REG-06 표)
const TYPE_OUTPUT: Dictionary = {
	&"command": &"none", &"control": &"none", &"function_define": &"none", &"function_call": &"none", &"variable": &"none",
	&"sensor": &"boolean", &"compare": &"boolean", &"logic": &"boolean", &"value": &"number", &"operator": &"number",
}
## 문장 목록 슬롯이 받을 수 있는 유형(REG-11 — output none, 정의 블록 제외)
const STATEMENT_TYPES: Array[StringName] = [&"command", &"control", &"function_call", &"variable"]
## 식 자리가 받을 수 있는 유형(CP-3 — 입력 식 I: number ← value·operator, boolean ← sensor·compare·logic)
const EXPRESSION_TYPES: Dictionary = {
	&"number": [&"value", &"operator"],
	&"boolean": [&"sensor", &"compare", &"logic"],
}
const INPUT_TYPES: Array[StringName] = [&"int", &"bool", &"enum", &"text", &"function_ref", &"variable_ref"]
const SLOT_KINDS: Array[StringName] = [&"statements", &"expression"]
## DATA_MODEL §4.4 SlotDef.name — 문장 목록 슬롯과 식 슬롯(ProgramNode.LIST_SLOTS·EXPR_SLOTS와 같은 이름)
const LIST_SLOT_NAMES: Array[StringName] = [&"body", &"then", &"else"]
const EXPR_SLOT_NAMES: Array[StringName] = [&"condition", &"value", &"left", &"right", &"operand"]
const ROOT_SLOTS: Array[StringName] = [&"main", &"functions"]
## DATA_MODEL §8.5 학습 분류(REG-12)
const CONCEPTS: Array[StringName] = [&"sequencing", &"loops", &"conditionals", &"functions", &"variables", &"problem_solving"]
const UI_SHAPES: Array[StringName] = [&"stack", &"c_block", &"e_block", &"reporter", &"hexagon", &"hat"]
## 입력의 정수 범위(REG-09 — DATA_MODEL §5.2 v1 정수 범위 ±9999)
const INT_MIN: int = -9999
const INT_MAX: int = 9999
## 입력 칸 주소(SlotAddress.slot)의 머리 — `input:<name>`(CODING_ENGINE §3.2)
const INPUT_SLOT_PREFIX: String = "input:"
## 팔레트 비활성 이유 키 머리(§2.6 표 — core.editor.palette.<reason>)
const PALETTE_REASON_PREFIX: String = "core.editor.palette."
const VALIDATE_KEY_PREFIX: String = "core.validate."
## §2.6 3단계 동적 항목
const VARIABLE_BLOCKS: Array[StringName] = [&"variable_set", &"variable_change", &"value_variable"]

var _core_version: SemVer = null
var _frozen: bool = false
var _by_id: Dictionary = {}                     # StringName → BlockDefinition
var _order: Array[BlockDefinition] = []         # 카탈로그(파일) 순서


func _init(core_version: SemVer) -> void:
	_core_version = core_version


## 정의 1개 등록. REG-01~REG-14 위반 → Result.failure(code=&"block_def_invalid", args={block_id, rule}),
## 중복 → &"block_duplicate", freeze 뒤 → &"registry_frozen". REG-13(ui.shape)은 경고만(Result.warnings — 등록은 된다).
func register(def: BlockDefinition) -> Result:
	if _frozen:
		return Result.failure_code(&"registry_frozen", "block registry is frozen")
	if def == null or def.block_id == &"":
		return Result.failure_code(&"block_def_invalid", "block definition is missing a block_id", "", {"rule": "shape"})
	if _by_id.has(def.block_id):
		return Result.failure_code(&"block_duplicate", "block %s is already registered" % def.block_id, "",
				{"block_id": String(def.block_id)})
	var checked: Result = check_definition(def, _core_version)
	if not checked.ok:
		return checked
	_by_id[def.block_id] = def
	_order.append(def)
	var out: Result = Result.success(def)
	for w: BokoError in checked.warnings:
		out.add_warning(w)
	return out


## blocks.json 전체(Dictionary). 하나라도 실패하면 아무것도 등록하지 않는다(전부 아니면 전무). value = 등록 수, 경고 = REG-13.
func register_catalog(catalog: Dictionary) -> Result:
	if _frozen:
		return Result.failure_code(&"registry_frozen", "block registry is frozen")
	if catalog.get("format", null) != FORMAT:
		return Result.failure_code(&"catalog_bad_format", "format must be \"boko.blocks\"")
	var sv: Variant = catalog.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure_code(&"catalog_bad_format", "unsupported boko.blocks schema_version")
	var bv: Variant = catalog.get("blocks", null)
	if typeof(bv) != TYPE_ARRAY:
		return Result.failure_code(&"catalog_bad_format", "blocks must be an array")
	var parsed: Array[BlockDefinition] = []
	var seen: Dictionary = {}
	var warnings: Array[BokoError] = []
	for item: Variant in (bv as Array):
		if typeof(item) != TYPE_DICTIONARY:
			return Result.failure_code(&"block_def_invalid", "blocks must hold objects", "", {"rule": "shape"})
		var r: Result = BlockDefinition.from_dict(item)
		if not r.ok:
			return r
		var def: BlockDefinition = r.value
		if seen.has(def.block_id) or _by_id.has(def.block_id):
			return Result.failure_code(&"block_duplicate", "block %s appears twice" % def.block_id, "",
					{"block_id": String(def.block_id)})
		var checked: Result = check_definition(def, _core_version)
		if not checked.ok:
			return checked
		warnings.append_array(checked.warnings)
		seen[def.block_id] = true
		parsed.append(def)
	for def: BlockDefinition in parsed:
		_by_id[def.block_id] = def
		_order.append(def)
	var out: Result = Result.success(parsed.size())
	for w: BokoError in warnings:
		out.add_warning(w)
	return out


func freeze() -> void:
	_frozen = true


func is_frozen() -> bool:
	return _frozen


func has_block(block_id: StringName) -> bool:
	return _by_id.has(block_id)


## 없으면 null
func get_block(block_id: StringName) -> BlockDefinition:
	return _by_id.get(block_id, null)


## 카탈로그(파일) 순서
func get_all() -> Array[BlockDefinition]:
	return _order.duplicate()


func get_by_category(category: StringName) -> Array[BlockDefinition]:
	var out: Array[BlockDefinition] = []
	for def: BlockDefinition in _order:
		if def.category == category:
			out.append(def)
	return out


## 학습 가이드·디버그 샌드박스
func get_up_to_level(level: int) -> Array[BlockDefinition]:
	var out: Array[BlockDefinition] = []
	for def: BlockDefinition in _order:
		if def.level <= level:
			out.append(def)
	return out


## 모르는 블록 = false(DATA_MODEL §5.6 — 모르는 블록은 검증 오류 unknown_block이 따로 잡는다)
func counts_as_block(block_id: StringName) -> bool:
	var def: BlockDefinition = _by_id.get(block_id, null)
	return def != null and def.counts_as_block


## CODING_ENGINE §2.4 처리기 키, 예: &"command.move". 모르는 블록 = &""
func handler_of(block_id: StringName) -> StringName:
	var def: BlockDefinition = _by_id.get(block_id, null)
	return def.handler_key() if def != null else &""


## 연결 질의(§2.5) — 편집기(드롭 대상 계산)와 검증기(wrong_context/type_mismatch/bad_slot)가 함께 쓴다.
## parent_block_id = &"" 이면 루트 목록(slot = &"main" | &"functions"). slot = `input:<name>`이면 can_place_in_input과 같다.
## 판정 순서: CP-1(슬롯 있음) → CP-2(문맥) → CP-4(식 출력 = expects) → CP-3(유형 ∈ accepts_block_types). 식 자리에서 CP-4를 CP-3보다
## 먼저 보는 것은 §2.5 예(`value_number` → `if.condition` = type_mismatch)·REG-T11 기대를 따른 것이다(PHASE3_NOTES_A N-A-01).
func can_place(block_id: StringName, parent_block_id: StringName, slot: StringName) -> PlacementCheck:
	var s: String = String(slot)
	if s.begins_with(INPUT_SLOT_PREFIX):
		return can_place_in_input(block_id, parent_block_id, StringName(s.substr(INPUT_SLOT_PREFIX.length())))
	var child: BlockDefinition = _by_id.get(block_id, null)
	if parent_block_id == &"":
		if not ROOT_SLOTS.has(slot):
			return _placement(&"bad_slot")
		if child == null:
			return _placement(&"wrong_context")
		var ctx: StringName = &"top_level" if slot == &"functions" else &"statement"
		return _placement(&"" if child.placement_contexts.has(ctx) else &"wrong_context")
	var parent: BlockDefinition = _by_id.get(parent_block_id, null)
	var sd: BlockDefinition.BlockSlotDef = find_slot(parent, slot)
	if sd == null:
		return _placement(&"bad_slot")                                     # CP-1
	if child == null:
		return _placement(&"wrong_context")
	if sd.kind == &"statements":
		if not child.placement_contexts.has(&"statement"):
			return _placement(&"wrong_context")                            # CP-2
		return _placement(&"" if sd.accepts_block_types.has(child.block_type) else &"wrong_context")   # CP-3
	if not child.placement_contexts.has(&"expression"):
		return _placement(&"wrong_context")                                # CP-2
	if child.output != sd.expects:
		return _placement(&"type_mismatch")                                # CP-4
	return _placement(&"" if sd.accepts_block_types.has(child.block_type) else &"wrong_context")       # CP-3


## 입력 식(I) — I가 부모 inputs에 있고 accepts_expression(CP-1) · 자식 문맥 ∋ expression(CP-2) · 출력 = expression_type(CP-4) ·
## 유형 ∈ (number ← value·operator, boolean ← sensor·compare·logic)(CP-3)
func can_place_in_input(block_id: StringName, parent_block_id: StringName, input_name: StringName) -> PlacementCheck:
	var parent: BlockDefinition = _by_id.get(parent_block_id, null)
	var ip: BlockDefinition.BlockInputParam = find_input(parent, input_name)
	if ip == null or not ip.accepts_expression:
		return _placement(&"bad_slot")
	var child: BlockDefinition = _by_id.get(block_id, null)
	if child == null or not child.placement_contexts.has(&"expression"):
		return _placement(&"wrong_context")
	if child.output != ip.expression_type:
		return _placement(&"type_mismatch")
	var allowed: Array = EXPRESSION_TYPES.get(ip.expression_type, [])
	return _placement(&"" if allowed.has(child.block_type) else &"wrong_context")


## 스테이지 팔레트 → 화면에 보일 항목(CODING_ENGINE §2.6). 순서 = CATEGORY_ORDER → 카탈로그 순서(스테이지 목록 순서 아님).
## 동적 항목: function_call = 정의된 함수마다 1개(function_id 번호 오름차순, 없으면 비활성 need_function 1개) ·
## variable_set·variable_change·value_variable = 1개씩(preset = 첫 선언 변수, 없으면 비활성 need_variable) ·
## function_define = "함수 만들기" 버튼 상태(정의 수 = max_functions면 function_limit — N-A-02).
## 개수: block_limits → remaining·block_limit, max_blocks 도달 → 세는 블록 전부 max_blocks(안 세는 value_number는 그대로).
## 이유가 겹치면 need_* → function_limit → block_limit → max_blocks 순으로 하나만.
func build_palette(palette: PaletteSpec, program: ProgramModel, flags: PaletteFlags) -> Array[PaletteItem]:
	var out: Array[PaletteItem] = []
	if palette == null:
		return out
	var debug: bool = flags != null and flags.debug_build
	var used: int = program.count_blocks(self) if program != null else 0
	var max_reached: bool = palette.max_blocks != null and used >= int(palette.max_blocks)
	var function_ids: Array[String] = _defined_function_ids(program)
	var first_var: String = ""
	if program != null and not program.get_variables().is_empty():
		first_var = program.get_variables()[0].variable_id
	for cat: StringName in CATEGORY_ORDER:
		for def: BlockDefinition in _order:
			if def.category != cat or not palette.has_block(def.block_id):
				continue
			if not def.availability_enabled or (def.availability_experimental and not debug):
				continue
			var items: Array[PaletteItem] = []
			if def.block_id == &"function_call":
				if function_ids.is_empty():
					items.append(_palette_item(def, {}, &"need_function"))
				for fid: String in function_ids:
					var it: PaletteItem = _palette_item(def, {"function_id": fid}, &"")
					it.is_dynamic = true
					items.append(it)
			elif VARIABLE_BLOCKS.has(def.block_id):
				if first_var.is_empty():
					items.append(_palette_item(def, {}, &"need_variable"))
				else:
					items.append(_palette_item(def, {"variable_id": first_var}, &""))
			elif def.block_id == &"function_define":
				var fn_max: int = mini(palette.max_functions, ExecutionLimits.MAX_FUNCTIONS)
				items.append(_palette_item(def, {}, &"function_limit" if function_ids.size() >= fn_max else &""))
			else:
				items.append(_palette_item(def, {}, &""))
			for it: PaletteItem in items:
				_apply_counts(it, def, palette, program, max_reached)
				out.append(it)
	return out


## REG-01~REG-14 검사(§2.3) — register·register_catalog가 부른다. 실패 = block_def_invalid{block_id, rule}, REG-13 = 경고만.
## 모듈 검증기·시험이 등록 없이 정의 하나를 판정할 때도 쓴다(정적).
static func check_definition(def: BlockDefinition, core_version: SemVer) -> Result:
	var bid: String = String(def.block_id)
	if not Ids.is_core_id(bid):
		return _invalid(bid, "REG-01", "block_id must be a CoreId")
	for key: String in [def.name_key, def.description_key]:
		if not LocKey.is_valid(key):
			return _invalid(bid, "REG-03", "name_key/description_key must be LocKeys")
	if not def.help_key.is_empty() and not LocKey.is_valid(def.help_key):
		return _invalid(bid, "REG-03", "help_key must be a LocKey")
	for p: BlockDefinition.BlockInputParam in def.inputs:
		if not p.label_key.is_empty() and not LocKey.is_valid(p.label_key):
			return _invalid(bid, "REG-03", "inputs[%s].label_key must be a LocKey" % p.name)
	if not TYPE_OUTPUT.has(def.block_type) or not CATEGORY_ORDER.has(def.category):
		return _invalid(bid, "REG-05", "block_type/category outside DATA_MODEL §4.3 enums")
	if def.output != TYPE_OUTPUT[def.block_type]:
		return _invalid(bid, "REG-06", "output %s does not match block_type %s" % [def.output, def.block_type])
	var rule07: String = _check_placement(def)
	if not rule07.is_empty():
		return _invalid(bid, "REG-07", rule07)
	var rule08: String = _check_execution(def)
	if not rule08.is_empty():
		return _invalid(bid, "REG-08", rule08)
	var rule09: String = _check_inputs(def)
	if not rule09.is_empty():
		return _invalid(bid, "REG-09", rule09)
	var rule10: String = _check_slots(def)
	if not rule10.is_empty():
		return _invalid(bid, rule10.substr(0, 6), rule10.substr(7))
	if def.level < 1 or def.level > 5:
		return _invalid(bid, "REG-12", "level must be 1~5")
	for c: StringName in def.concepts:
		if not CONCEPTS.has(c):
			return _invalid(bid, "REG-12", "unknown concept %s" % c)
	if def.availability_since_core == null or (core_version != null and def.availability_since_core.compare(core_version) > 0):
		return _invalid(bid, "REG-14", "availability.since_core must be a SemVer <= core version")
	var ok: Result = Result.success(def)
	if def.ui_shape != &"" and not UI_SHAPES.has(def.ui_shape):
		ok.add_warning(BokoError.make(&"block_def_warning", "block %s: unknown ui.shape %s (default shape used)" % [bid, def.ui_shape],
				"", {"block_id": bid, "rule": "REG-13"}))
	return ok


## 정의의 슬롯(이름) — 없으면 null
static func find_slot(def: BlockDefinition, slot: StringName) -> BlockDefinition.BlockSlotDef:
	if def == null:
		return null
	for sd: BlockDefinition.BlockSlotDef in def.slots:
		if sd.name == slot:
			return sd
	return null


## 정의의 입력(이름) — 없으면 null
static func find_input(def: BlockDefinition, input_name: StringName) -> BlockDefinition.BlockInputParam:
	if def == null:
		return null
	for ip: BlockDefinition.BlockInputParam in def.inputs:
		if ip.name == input_name:
			return ip
	return null


# --- 내부 ---

static func _invalid(bid: String, rule: String, why: String) -> Result:
	return Result.failure_code(&"block_def_invalid", "block %s: %s %s" % [bid, rule, why], "", {"block_id": bid, "rule": rule})


static func _placement(code: StringName) -> PlacementCheck:
	var c := PlacementCheck.new()
	c.ok = code == &""
	c.code = code
	c.message_key = "" if c.ok else VALIDATE_KEY_PREFIX + String(code)
	return c


## REG-07: output none → statement(정의 블록 function_define만 top_level), 그 밖 → expression. 비어 있으면 안 된다.
static func _check_placement(def: BlockDefinition) -> String:
	if def.placement_contexts.is_empty():
		return "placement.contexts must not be empty"
	var want: StringName = &"expression"
	if def.output == &"none":
		want = &"top_level" if def.block_type == &"function_define" else &"statement"
	for c: StringName in def.placement_contexts:
		if c != want:
			return "placement.contexts must be [%s]" % want
	return ""


## REG-08: kind + command/sensor/op가 BlockHandlers.KNOWN에 있음. repeat_input은 int 입력 이름.
static func _check_execution(def: BlockDefinition) -> String:
	var kind: StringName = StringName(MsgCodec.get_str(def.execution, "kind"))
	if not BlockHandlers.KNOWN.has(kind):
		return "unknown execution.kind %s" % kind
	var field: String = "op"
	if kind == &"command":
		field = "command"
	elif kind == &"sensor":
		field = "sensor"
	var leaf: StringName = StringName(MsgCodec.get_str(def.execution, field))
	if not (BlockHandlers.KNOWN[kind] as Array).has(leaf):
		return "execution.%s %s is not in the Core handler table" % [field, leaf]
	var args: Variant = def.execution.get("args", {})
	if args != null and typeof(args) != TYPE_DICTIONARY:
		return "execution.args must be an object"
	var ri: Variant = def.execution.get("repeat_input", null)
	if ri != null:
		var ip: BlockDefinition.BlockInputParam = find_input(def, StringName(String(ri))) if typeof(ri) == TYPE_STRING else null
		if ip == null or ip.type != &"int":
			return "execution.repeat_input must name an int input"
	return ""


## REG-09: 이름 유일·형식, 타입 열거, int·bool·enum은 default 필수, min ≤ default ≤ max, 범위 ±9999, enum values 비지 않음·default ∈ values,
## accepts_expression이면 expression_type, text는 max_length 1~32·식 없음
static func _check_inputs(def: BlockDefinition) -> String:
	var names: Dictionary = {}
	for p: BlockDefinition.BlockInputParam in def.inputs:
		if not Ids.is_core_id(String(p.name)) or names.has(p.name):
			return "input name %s must be unique [a-z][a-z0-9_]*" % p.name
		names[p.name] = true
		if not INPUT_TYPES.has(p.type):
			return "input %s: unknown type %s" % [p.name, p.type]
		for bound: Variant in [p.min_value, p.max_value]:
			if bound != null and (int(bound) < INT_MIN or int(bound) > INT_MAX):
				return "input %s: min/max outside ±9999" % p.name
		if p.min_value != null and p.max_value != null and int(p.min_value) > int(p.max_value):
			return "input %s: min > max" % p.name
		match p.type:
			&"int":
				if typeof(p.default_value) != TYPE_INT:
					return "input %s: int default is required" % p.name
				var dv: int = p.default_value
				if dv < INT_MIN or dv > INT_MAX:
					return "input %s: default outside ±9999" % p.name
				if (p.min_value != null and dv < int(p.min_value)) or (p.max_value != null and dv > int(p.max_value)):
					return "input %s: default outside min~max" % p.name
			&"bool":
				if typeof(p.default_value) != TYPE_BOOL:
					return "input %s: bool default is required" % p.name
			&"enum":
				if p.values.is_empty():
					return "input %s: enum values must not be empty" % p.name
				if typeof(p.default_value) != TYPE_STRING or not p.values.has(String(p.default_value)):
					return "input %s: enum default must be one of values" % p.name
			&"text":
				if p.max_length < 1 or p.max_length > 32 or p.accepts_expression:
					return "input %s: text needs max_length 1~32 and no expression" % p.name
		if p.accepts_expression and not EXPRESSION_TYPES.has(p.expression_type):
			return "input %s: accepts_expression needs expression_type number|boolean" % p.name
	return ""


## REG-10(이름 열거·유일, expression이면 expects) · REG-11(accepts_block_types가 슬롯 종류와 맞음). 결과 "REG-1x <이유>" 또는 ""
static func _check_slots(def: BlockDefinition) -> String:
	var names: Dictionary = {}
	for sd: BlockDefinition.BlockSlotDef in def.slots:
		if names.has(sd.name) or not SLOT_KINDS.has(sd.kind):
			return "REG-10 slot %s must be unique with kind statements|expression" % sd.name
		names[sd.name] = true
		if sd.kind == &"statements" and not LIST_SLOT_NAMES.has(sd.name):
			return "REG-10 statements slot %s must be body|then|else" % sd.name
		if sd.kind == &"expression":
			if not EXPR_SLOT_NAMES.has(sd.name):
				return "REG-10 expression slot %s must be condition|value|left|right|operand" % sd.name
			if not EXPRESSION_TYPES.has(sd.expects):
				return "REG-10 expression slot %s needs expects boolean|number" % sd.name
		if sd.accepts_block_types.is_empty():
			return "REG-11 slot %s: accepts_block_types must not be empty" % sd.name
		for t: StringName in sd.accepts_block_types:
			var fits: bool = STATEMENT_TYPES.has(t) if sd.kind == &"statements" \
					else (TYPE_OUTPUT.has(t) and TYPE_OUTPUT[t] == sd.expects)
			if not fits:
				return "REG-11 slot %s cannot accept block_type %s" % [sd.name, t]
	return ""


## 프로그램에 정의된 function_id(functions 목록의 function_define, 형식이 맞는 것) — 번호 오름차순, 중복 없음
static func _defined_function_ids(program: ProgramModel) -> Array[String]:
	var out: Array[String] = []
	if program == null:
		return out
	var nums: Array[int] = []
	for n: ProgramNode in program.get_functions():
		if n.block_id != &"function_define":
			continue
		var fid: Variant = n.params.get("function_id", null)
		if typeof(fid) == TYPE_STRING and Ids.is_function_id(fid):
			var k: int = String(fid).substr(1).to_int()
			if not nums.has(k):
				nums.append(k)
	nums.sort()
	for k: int in nums:
		out.append("f%d" % k)
	return out


static func _palette_item(def: BlockDefinition, preset: Dictionary, reason: StringName) -> PaletteItem:
	var it := PaletteItem.new()
	it.block_id = def.block_id
	it.category = def.category
	it.preset_params = preset.duplicate(true)
	it.enabled = reason == &""
	it.disabled_reason_key = "" if it.enabled else PALETTE_REASON_PREFIX + String(reason)
	it.remaining = -1
	return it


## §2.6 4단계 — block_limits(남은 개수, 0이면 block_limit) · max_blocks 도달(세는 블록만 max_blocks)
func _apply_counts(it: PaletteItem, def: BlockDefinition, palette: PaletteSpec, program: ProgramModel, max_reached: bool) -> void:
	var key: String = String(def.block_id)
	if palette.block_limits.has(key):
		var used: int = program.count_block(def.block_id) if program != null else 0
		it.remaining = maxi(0, int(palette.block_limits[key]) - used)
		if it.remaining == 0 and it.enabled:
			_disable(it, &"block_limit")
	if max_reached and def.counts_as_block and it.enabled:
		_disable(it, &"max_blocks")


static func _disable(it: PaletteItem, reason: StringName) -> void:
	it.enabled = false
	it.disabled_reason_key = PALETTE_REASON_PREFIX + String(reason)
