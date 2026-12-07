extends GdUnitTestSuite
## CODING_ENGINE §13.1 BlockRegistry — REG-T01~T09·T11~T14(P3-A). REG-T10(확장 블록 실행)은 P3-G 몫(PHASE3_PLAN 부록 A).
## 실물만: 실제 core/data/blocks/blocks.json · BRIEF §4 표 · 픽스처 tests/fixtures/blocks/blocks_plus_turn_around.json(§2.7).
## 대역: ProgramBuilder(tests/support — 팔레트 시험의 프로그램 입력을 만드는 도우미).

const P := preload("res://tests/support/program_builder.gd")   # ProgramBuilder — class_name은 상수 식이 아니라 preload
const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const PLUS_PATH: String = "res://tests/fixtures/blocks/blocks_plus_turn_around.json"
const BRIEF_PATH: String = "res://docs/_shared/BRIEF.md"


func _json(path: String) -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(path))).override_failure_message(path).is_equal(OK)
	return j.data


func _block(id: String) -> Dictionary:
	for b: Variant in (_json(BLOCKS_PATH)["blocks"] as Array):
		if String((b as Dictionary)["block_id"]) == id:
			return (b as Dictionary).duplicate(true)
	return {}


func _registry(path: String = BLOCKS_PATH) -> BlockRegistry:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var r: Result = reg.register_catalog(_json(path))
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	reg.freeze()
	return reg


func _def(d: Dictionary) -> BlockDefinition:
	var r: Result = BlockDefinition.from_dict(d)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	return r.value


func _palette(d: Dictionary) -> PaletteSpec:
	var r: Result = PaletteSpec.from_dict(d)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	return r.value


## BRIEF §4 "블록 ID 기준 목록" 표 → {block_id: level}(백틱 안 ID 전부, 레벨 열 L1~L5)
func _brief_levels() -> Dictionary:
	var text: String = FileAccess.get_file_as_string(BRIEF_PATH)
	var start: int = text.find("## 4. 블록 ID 기준 목록")
	var stop: int = text.find("\n## ", start + 4)
	assert_int(start).override_failure_message("BRIEF §4 heading").is_greater(-1)
	var out: Dictionary = {}
	for line: String in text.substr(start, stop - start).split("\n"):
		var cols: PackedStringArray = line.split("|")
		if cols.size() < 4 or not cols[1].strip_edges().begins_with("L"):
			continue
		var level: int = cols[1].strip_edges().substr(1).to_int()
		var parts: PackedStringArray = cols[2].split("`")
		for k: int in range(1, parts.size(), 2):
			out[parts[k]] = level
	return out


func _ids(items: Array[PaletteItem]) -> Array[String]:
	var out: Array[String] = []
	for it: PaletteItem in items:
		out.append(String(it.block_id))
	return out


func _item(items: Array[PaletteItem], id: String) -> PaletteItem:
	for it: PaletteItem in items:
		if String(it.block_id) == id:
			return it
	return null


## @test-id REG-T01
func test_core_catalog_loads_and_freezes() -> void:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var r: Result = reg.register_catalog(_json(BLOCKS_PATH))
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	assert_int(int(r.value)).is_equal(30)
	assert_array(r.warnings).is_empty()                # REG-13 경고도 0
	assert_bool(reg.is_frozen()).is_false()
	reg.freeze()
	assert_bool(reg.is_frozen()).is_true()
	assert_int(reg.get_all().size()).is_equal(30)
	# 등록 규칙이 실제로 돌았다: 같은 정의를 값만 망가뜨리면 거부된다
	var bad: Dictionary = _block("jump")
	bad["level"] = 6
	var fresh := BlockRegistry.new(CoreInfo.core_version())
	assert_bool(fresh.register(_def(bad)).has_error_code(&"block_def_invalid")).is_true()


## @test-id REG-T02
func test_catalog_ids_match_brief() -> void:
	var brief: Dictionary = _brief_levels()
	assert_int(brief.size()).is_equal(30)
	var want: Array[String] = []
	for k: Variant in brief.keys():
		want.append(String(k))
	want.sort()
	var got: Array[String] = []
	for def: BlockDefinition in _registry().get_all():
		got.append(String(def.block_id))
	got.sort()
	assert_array(got).is_equal(want)                   # REG-15: 등록 ID 집합 == BRIEF §4


## @test-id REG-T03
func test_catalog_levels_match_brief() -> void:
	var brief: Dictionary = _brief_levels()
	var reg: BlockRegistry = _registry()
	for id: Variant in brief.keys():
		var def: BlockDefinition = reg.get_block(StringName(String(id)))
		assert_object(def).override_failure_message(String(id)).is_not_null()
		assert_int(def.level).override_failure_message(String(id)).is_equal(int(brief[id]))   # REG-16
	assert_int(reg.get_up_to_level(1).size()).is_equal(7)
	assert_int(reg.get_up_to_level(5).size()).is_equal(30)


## @test-id REG-T04
func test_duplicate_block_id_rejected() -> void:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	assert_bool(reg.register(_def(_block("move_forward"))).ok).is_true()
	var again: Result = reg.register(_def(_block("move_forward")))
	assert_bool(again.has_error_code(&"block_duplicate")).is_true()
	assert_str(String(again.error.args["block_id"])).is_equal("move_forward")
	assert_int(reg.get_all().size()).is_equal(1)


## @test-id REG-T05
func test_output_type_mismatch_rejected() -> void:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var d: Dictionary = _block("sense_blocked")
	assert_bool(reg.register(_def(d.duplicate(true))).ok).is_true()      # 원본(sensor·boolean)은 통과
	d["block_id"] = "sense_blocked_number"
	d["output"] = "number"                                               # sensor인데 number
	var r: Result = reg.register(_def(d))
	assert_bool(r.has_error_code(&"block_def_invalid")).is_true()
	assert_str(String(r.error.args["rule"])).is_equal("REG-06")
	assert_bool(reg.has_block(&"sense_blocked_number")).is_false()


## @test-id REG-T06
func test_unknown_handler_rejected() -> void:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var d: Dictionary = _block("move_forward")
	d["execution"] = {"kind": "command", "command": "fly"}
	var r: Result = reg.register(_def(d))
	assert_bool(r.has_error_code(&"block_def_invalid")).is_true()
	assert_str(String(r.error.args["rule"])).is_equal("REG-08")
	var d2: Dictionary = _block("move_forward")
	d2["execution"] = {"kind": "teleport", "op": "move"}                # 모르는 kind도
	assert_str(String(reg.register(_def(d2)).error.args["rule"])).is_equal("REG-08")
	assert_int(reg.get_all().size()).is_equal(0)


## @test-id REG-T07
func test_input_default_out_of_range_rejected() -> void:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var d: Dictionary = _block("move_forward")
	(d["inputs"][0] as Dictionary)["default"] = 0                       # min 1
	var r: Result = reg.register(_def(d))
	assert_bool(r.has_error_code(&"block_def_invalid")).is_true()
	assert_str(String(r.error.args["rule"])).is_equal("REG-09")
	var ok: Dictionary = _block("move_forward")
	(ok["inputs"][0] as Dictionary)["default"] = 1                      # 경계 = 통과
	assert_bool(reg.register(_def(ok)).ok).is_true()


## @test-id REG-T08
func test_register_catalog_all_or_nothing() -> void:
	var broken: Dictionary = _block("sense_item")
	broken["output"] = "number"
	var cat: Dictionary = {"format": "boko.blocks", "schema_version": 1,
			"blocks": [_block("move_forward"), _block("turn_left"), broken]}
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var r: Result = reg.register_catalog(cat)
	assert_bool(r.ok).is_false()
	assert_bool(r.has_error_code(&"block_def_invalid")).is_true()
	assert_int(reg.get_all().size()).is_equal(0)
	assert_bool(reg.has_block(&"move_forward")).is_false()
	(cat["blocks"] as Array).pop_back()                                  # 잘못된 것을 빼면 둘 다 들어간다
	assert_int(int(reg.register_catalog(cat).value)).is_equal(2)


## @test-id REG-T09
func test_register_after_freeze_rejected() -> void:
	var reg: BlockRegistry = _registry()
	var d: Dictionary = _block("jump")
	d["block_id"] = "jump_twice"
	var r: Result = reg.register(_def(d))
	assert_bool(r.has_error_code(&"registry_frozen")).is_true()
	assert_bool(reg.register_catalog({"format": "boko.blocks", "schema_version": 1, "blocks": []})
			.has_error_code(&"registry_frozen")).is_true()
	assert_int(reg.get_all().size()).is_equal(30)


## @test-id REG-T11
func test_can_place_rules_table() -> void:
	var reg: BlockRegistry = _registry()
	# [자식, 부모(""=루트), 슬롯(input:<이름> = 입력 식), 기대 code(""=ok)] — CODING_ENGINE §13.1 표 순서 그대로
	var table: Array = [
		["sense_goal", "repeat_until", "condition", ""],
		["value_number", "if", "condition", "type_mismatch"],
		["function_define", "repeat_times", "body", "wrong_context"],
		["op_add", "move_forward", "input:steps", ""],
		["sense_item", "move_forward", "input:steps", "type_mismatch"],
		["move_forward", "", "main", ""],
		["function_define", "", "functions", ""],
		["move_forward", "", "functions", "wrong_context"],
	]
	for row: Array in table:
		var c: PlacementCheck = reg.can_place(StringName(row[0]), StringName(row[1]), StringName(row[2]))
		var what: String = "%s → %s.%s" % [row[0], row[1], row[2]]
		assert_str(String(c.code)).override_failure_message(what).is_equal(row[3])
		assert_bool(c.ok).override_failure_message(what).is_equal(String(row[3]).is_empty())
		assert_str(c.message_key).override_failure_message(what).is_equal(
				"" if String(row[3]).is_empty() else "core.validate." + String(row[3]))
	# 입력 식 질의는 같은 규칙(can_place의 input:<이름> = can_place_in_input)
	assert_str(String(reg.can_place_in_input(&"sense_item", &"move_forward", &"steps").code)).is_equal("type_mismatch")
	assert_bool(reg.can_place_in_input(&"op_add", &"move_forward", &"steps").ok).is_true()
	# CP-1: 정의하지 않은 슬롯·식을 받지 않는 입력
	assert_str(String(reg.can_place(&"jump", &"move_forward", &"body").code)).is_equal("bad_slot")
	assert_str(String(reg.can_place_in_input(&"value_number", &"function_call", &"function_id").code)).is_equal("bad_slot")


## @test-id REG-T12
func test_palette_order_and_dynamic_items() -> void:
	var reg: BlockRegistry = _registry()
	var palette: PaletteSpec = _palette({"blocks": ["interact", "move_forward", "function_call", "turn_left"]})
	var program: ProgramModel = P.program(P.main([], [P.define("f2", [P.jump()]), P.define("f1", [P.wait()])]))
	var items: Array[PaletteItem] = reg.build_palette(palette, program, PaletteFlags.new())
	assert_array(_ids(items)).is_equal(["move_forward", "turn_left", "interact", "function_call", "function_call"])
	assert_str(String(items[3].preset_params["function_id"])).is_equal("f1")
	assert_str(String(items[4].preset_params["function_id"])).is_equal("f2")
	assert_bool(items[3].is_dynamic and items[4].is_dynamic).is_true()
	assert_bool(items[0].is_dynamic).is_false()
	assert_str(String(items[0].category)).is_equal("motion")
	assert_str(String(items[2].category)).is_equal("action")
	for it: PaletteItem in items:
		assert_bool(it.enabled).override_failure_message(String(it.block_id)).is_true()
		assert_int(it.remaining).is_equal(-1)
	# 함수가 없으면 "먼저 함수를 만들어 봐" 비활성 항목 하나
	var none: Array[PaletteItem] = reg.build_palette(palette, ProgramModel.empty(), PaletteFlags.new())
	var call: PaletteItem = _item(none, "function_call")
	assert_bool(call.enabled).is_false()
	assert_str(call.disabled_reason_key).is_equal("core.editor.palette.need_function")


## @test-id REG-T13
func test_palette_disabled_by_limits() -> void:
	var reg: BlockRegistry = _registry()
	var limited: PaletteSpec = _palette({"blocks": ["move_forward", "jump", "value_number"], "block_limits": {"jump": 1}})
	var items: Array[PaletteItem] = reg.build_palette(limited, P.program(P.main([P.jump()])), PaletteFlags.new())
	var jump: PaletteItem = _item(items, "jump")
	assert_bool(jump.enabled).is_false()
	assert_int(jump.remaining).is_equal(0)
	assert_str(jump.disabled_reason_key).is_equal("core.editor.palette.block_limit")
	assert_bool(_item(items, "move_forward").enabled).is_true()
	assert_int(_item(items, "move_forward").remaining).is_equal(-1)
	var free_jump: PaletteItem = _item(reg.build_palette(limited, ProgramModel.empty(), PaletteFlags.new()), "jump")
	assert_bool(free_jump.enabled).is_true()
	assert_int(free_jump.remaining).is_equal(1)
	# max_blocks 도달 → 세는 블록 전부 비활성, 안 세는 value_number는 그대로
	var capped: PaletteSpec = _palette({"blocks": ["move_forward", "jump", "value_number"], "max_blocks": 2})
	var full: Array[PaletteItem] = reg.build_palette(capped, P.program(P.main([P.move(1), P.jump()])), PaletteFlags.new())
	for id: String in ["move_forward", "jump"]:
		assert_bool(_item(full, id).enabled).override_failure_message(id).is_false()
		assert_str(_item(full, id).disabled_reason_key).is_equal("core.editor.palette.max_blocks")
	assert_bool(_item(full, "value_number").enabled).is_true()
	assert_bool(_item(reg.build_palette(capped, P.program(P.main([P.move(1)])), PaletteFlags.new()), "jump").enabled).is_true()


## @test-id REG-T14
func test_experimental_hidden_in_release() -> void:
	var reg: BlockRegistry = _registry(PLUS_PATH)
	assert_bool(reg.get_block(&"turn_around").availability_experimental).is_true()
	var palette: PaletteSpec = _palette({"blocks": ["move_forward", "turn_around"]})
	var release := PaletteFlags.new()
	assert_array(_ids(reg.build_palette(palette, ProgramModel.empty(), release))).is_equal(["move_forward"])
	var debug := PaletteFlags.new()
	debug.debug_build = true
	assert_array(_ids(reg.build_palette(palette, ProgramModel.empty(), debug))).is_equal(["move_forward", "turn_around"])
	# 검증: 릴리스 문맥 = disabled_block, 디버그 문맥 = 통과
	var program: ProgramModel = P.program(P.main([{"block_id": "turn_around", "params": {"times": 2}}]))
	var v := ProgramValidator.new(reg)
	var ctx := ValidationContext.new()
	ctx.palette = palette
	var issues: Array[ValidationIssue] = v.validate(program, ctx)
	assert_int(issues.size()).is_equal(1)
	assert_str(String(issues[0].code)).is_equal("disabled_block")
	assert_str(issues[0].node_id).is_equal("n1")
	ctx.allow_experimental = true
	assert_array(v.validate(program, ctx)).is_empty()
