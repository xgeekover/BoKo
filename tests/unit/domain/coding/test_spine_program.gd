extends GdUnitTestSuite
## P3 척추 — ProgramModel 읽기 API · ProgramNode·VariableDecl·PaletteSpec·ExecutionLimits·ValidationContext · TimedPlatformRule ·
## 대역 ProgramBuilder·BoardFixtures. 계획 ID 없는 확인 시험(편집 연산·검증 규칙·보드 의미는 단계 2 작업자의 계획 ID가 맡는다).
## 대역: ProgramBuilder·BoardFixtures(tests/support — 시험 입력을 만드는 도우미). 레지스트리는 실제 blocks.json.

const P := preload("res://tests/support/program_builder.gd")   # ProgramBuilder — class_name은 상수 식이 아니라 preload


func _registry() -> BlockRegistry:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string("res://core/data/blocks/blocks.json"))).is_equal(OK)
	var reg := BlockRegistry.new(CoreInfo.core_version())
	assert_bool(reg.register_catalog(j.data).ok).is_true()
	return reg


func _sample() -> Dictionary:
	# main: n1 move(2) · n2 repeat(n3 = count 식 add(n4 num 1, n5 num 2)) { n6 if (n7 blocked) { n8 left } } · n9 call f1
	# functions: n10 define f1 { n11 jump }
	return P.main([P.move(2), P.repeat(P.add(1, 2), [P.if_(P.blocked(), [P.left()])]), P.call_fn("f1")],
			[P.define("f1", [P.jump()])])


func test_builder_assigns_preorder_ids_and_next_seq() -> void:
	var d: Dictionary = _sample()
	assert_str(String(d["format"])).is_equal("boko.program")
	assert_int(int(d["next_node_seq"])).is_equal(12)
	var main: Array = d["main"]
	assert_str(String(main[0]["node_id"])).is_equal("n1")
	assert_str(String(main[1]["node_id"])).is_equal("n2")
	assert_str(String(main[1]["params"]["count"]["node_id"])).is_equal("n3")
	assert_str(String(main[1]["params"]["count"]["left"]["node_id"])).is_equal("n4")
	assert_str(String(main[1]["body"][0]["node_id"])).is_equal("n6")
	assert_str(String(main[1]["body"][0]["condition"]["node_id"])).is_equal("n7")
	assert_str(String(main[2]["node_id"])).is_equal("n9")
	assert_str(String(d["functions"][0]["params"]["label_key"])).is_equal("core.func.preset_a")
	# 이미 있는 node_id는 두고 next_node_seq만 그보다 크게
	var pre: Dictionary = P.main([{"node_id": "n40", "block_id": "jump"}])
	assert_int(int(pre["next_node_seq"])).is_equal(41)


func test_program_model_read_api() -> void:
	var m: ProgramModel = P.program(_sample())
	assert_object(m).is_not_null()
	assert_int(m.node_count()).is_equal(11)
	assert_int(m.count_blocks(_registry())).is_equal(9)          # value_number 2개는 세지 않는다(DATA_MODEL §5.6)
	assert_int(m.count_block(&"value_number")).is_equal(2)
	assert_int(m.max_depth()).is_equal(3)                         # repeat(1) > if(2) > left(3) · repeat(1) > count 식 add(2) > num(3)
	assert_str(String(m.find_node("n8").block_id)).is_equal("turn_left")
	assert_object(m.find_node("n99")).is_null()
	var a: SlotAddress = m.address_of("n8")
	assert_str(a.parent_id).is_equal("n6")
	assert_str(String(a.slot)).is_equal("then")
	assert_int(a.index).is_equal(0)
	var cond: SlotAddress = m.address_of("n7")
	assert_str(String(cond.slot)).is_equal("condition")
	assert_int(cond.index).is_equal(-1)
	assert_str(String(m.address_of("n3").slot)).is_equal("input:count")
	var root: SlotAddress = m.address_of("n10")
	assert_str(root.parent_id).is_equal("")
	assert_str(String(root.slot)).is_equal("functions")
	assert_int(root.index).is_equal(0)
	assert_object(m.address_of("missing")).is_null()


func test_program_model_keeps_raw_draft_and_copies_deeply() -> void:
	var d: Dictionary = _sample()
	var m: ProgramModel = P.program(d)
	assert_str(JSON.stringify(m.to_dict(), "", true)).is_equal(JSON.stringify(d, "", true))
	var copy: ProgramModel = m.duplicate_deep()
	assert_object(copy.find_node("n1")).is_not_same(m.find_node("n1"))
	assert_str(JSON.stringify(copy.to_dict(), "", true)).is_equal(JSON.stringify(m.to_dict(), "", true))
	# 너그러운 읽기: 객체가 아닌 자식은 건너뛰고 원본은 그대로 남긴다(구조 오류는 검증기 몫)
	var odd: Dictionary = {"format": "boko.program", "schema_version": 1, "main": [3, {"node_id": "n1", "block_id": "wait"}]}
	var om: ProgramModel = P.program(odd)
	assert_int(om.node_count()).is_equal(1)
	assert_int((om.to_dict()["main"] as Array).size()).is_equal(2)


func test_empty_program_and_node_round_trip() -> void:
	var e: ProgramModel = ProgramModel.empty([VariableDecl.make("v1", "core.var.fuel", 3)])
	var d: Dictionary = e.to_dict()
	assert_int(int(d["next_node_seq"])).is_equal(1)
	assert_int((d["main"] as Array).size()).is_equal(0)
	assert_int(e.get_variables().size()).is_equal(1)
	assert_int(e.get_variables()[0].initial).is_equal(3)
	var node_d: Dictionary = _sample()["main"][1]
	var n: ProgramNode = ProgramNode.from_dict(node_d).value
	assert_bool(n.params["count"] is ProgramNode).is_true()
	assert_str(JSON.stringify(n.to_dict(), "", true)).is_equal(JSON.stringify(node_d, "", true))


func test_palette_spec_defaults_and_round_trip() -> void:
	var p: PaletteSpec = PaletteSpec.from_dict({"blocks": ["move_forward", "function_define", "function_call"]}).value
	assert_int(p.max_functions).is_equal(1)
	assert_int(p.max_variables).is_equal(0)
	assert_object(p.max_blocks).is_null()
	var full: Dictionary = {"blocks": ["move_forward", "variable_set"], "max_blocks": 12, "block_limits": {"move_forward": 2},
			"max_functions": 0, "max_variables": 3, "preset_variables": [{"variable_id": "v1", "label_key": "core.var.fuel", "initial": 5}],
			"input_limits": {"move_forward.steps": {"min": 1, "max": 1}}}
	var q: PaletteSpec = PaletteSpec.from_dict(full).value
	assert_int(q.max_variables).is_equal(3)
	assert_str(JSON.stringify(PaletteSpec.from_dict(q.to_dict()).value.to_dict(), "", true)).is_equal(JSON.stringify(q.to_dict(), "", true))
	assert_bool(PaletteSpec.from_dict({"blocks": "move_forward"}).ok).is_false()
	assert_bool(PaletteSpec.from_dict({"blocks": [], "input_limits": {"x": 1}}).ok).is_false()


func test_execution_limits_defaults_merge_and_ranges() -> void:
	var core: ExecutionLimits = ExecutionLimits.core_defaults()
	assert_dict(core.to_dict()).is_equal({"max_steps": 10000, "max_commands": 300, "max_call_depth": 16, "max_run_ms": 240000,
			"frame_step_budget": 200})
	var merged: Result = ExecutionLimits.merge(core, {"max_steps": 2000.0})
	assert_bool(merged.ok).is_true()
	assert_int((merged.value as ExecutionLimits).max_steps).is_equal(2000)
	assert_int((merged.value as ExecutionLimits).max_commands).is_equal(300)
	assert_int(core.max_steps).is_equal(10000)                     # 입력을 바꾸지 않는다
	assert_bool(ExecutionLimits.merge(core, {"max_run_ms": 999}).has_error_code(&"STAGE_LIMITS_INVALID")).is_true()
	assert_bool(ExecutionLimits.merge(core, {"frame_step_budget": 9}).has_error_code(&"STAGE_LIMITS_INVALID")).is_true()
	assert_bool(ExecutionLimits.merge(core, {"speed": 2}).has_error_code(&"STAGE_LIMITS_INVALID")).is_true()
	var back: Result = ExecutionLimits.from_dict(core.to_dict())
	assert_bool(back.ok).is_true()
	assert_bool(ExecutionLimits.from_dict({}).has_error_code(&"limits_invalid")).is_true()


func test_timed_platform_rule_matches_the_s10_cloud() -> void:
	# CODING_ENGINE §13.0 "s10 구름" = period 4 · solid_ticks 2 · phase 1 → 틱 0·3·4·7 있음, 1·2·5·6 없음
	var params: Dictionary = {"period": 4, "solid_ticks": 2, "phase": 1}
	var solid: Array[int] = []
	for t: int in range(8):
		if TimedPlatformRule.is_solid(params, t):
			solid.append(t)
	assert_array(solid).is_equal([0, 3, 4, 7])
	assert_str(String(TimedPlatformRule.state_at(params, 1))).is_equal("gone")
	assert_str(String(TimedPlatformRule.state_at({}, 0))).is_equal("solid")        # 기본 4·2·0
	var two: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ c(4,2,0) c(6,3,1) G"]))
	assert_object(two).is_not_null()
	assert_int(TimedPlatformRule.cycle_lcm(two)).is_equal(12)
	var none: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . G"]))
	assert_int(TimedPlatformRule.cycle_lcm(none)).is_equal(1)


func test_board_fixture_builds_a_valid_stage_and_context() -> void:
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray([". # G", "N↑ _ ~"]),
			[{"type": "reach"}], {"heights": ["010", "000"]})
	assert_object(st).is_not_null()
	var d: Dictionary = st.to_dict()
	assert_array(d["board"]["tiles"]).is_equal([".#G", "._~"])
	assert_array(d["actor"]["start"]["cell"]).is_equal([0, 1])
	assert_str(String(d["actor"]["start"]["facing"])).is_equal("N")
	assert_array(d["board"]["heights"]).is_equal(["010", "000"])
	assert_object(BoardFixtures.stage(PackedStringArray([". . G"]))).is_null()           # 보코 없음
	assert_object(BoardFixtures.stage(PackedStringArray(["E→ ?"]))).is_null()            # 모르는 표기
	var ctx: ValidationContext = ValidationContext.for_stage(st, null)
	assert_object(ctx.palette).is_not_null()
	assert_bool(ctx.palette.has_block(&"move_forward")).is_true()
	assert_int(ctx.limits.max_steps).is_equal(10000)
