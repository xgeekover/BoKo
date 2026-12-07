extends GdUnitTestSuite
## CODING_ENGINE §13.3 ProgramValidator — PV-T01~T39(P3-A). PV-T40(오류 프로그램이 VM에 닿지 않음 — 컨트롤러 연동)은 P3-G 몫.
## 실물: 실제 blocks.json 레지스트리 · DATA_MODEL §5.1 예시. 대역: ProgramBuilder(입력 AST 도우미).
## 입력 모델은 ProgramModel.from_raw(검사·복구 없이 원본 그대로 — bad_format·bad_node_seq까지 받으려고, PHASE3_NOTES_A N-A-04).

const P := preload("res://tests/support/program_builder.gd")   # ProgramBuilder — class_name은 상수 식이 아니라 preload
const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const DM_5_1: String = "res://tests/fixtures/programs/dm_5_1_example.json"
const P2: Array[String] = ["duplicate_node_id", "bad_node_id", "unknown_block", "disabled_block", "wrong_context", "bad_slot",
		"type_mismatch", "empty_slot", "bad_param", "param_out_of_range", "missing_param"]
const P3: Array[String] = ["unknown_function", "unknown_variable", "duplicate_function_id", "duplicate_variable_id", "recursive_call"]
const P4: Array[String] = ["too_many_nodes", "too_deep", "too_many_functions", "too_many_variables", "block_not_in_palette",
		"block_limit_exceeded", "max_blocks_exceeded"]

var _reg: BlockRegistry = null


func before() -> void:
	_reg = _make_registry(_catalog())


func after() -> void:
	_reg = null


func _catalog() -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))).is_equal(OK)
	return j.data


func _make_registry(cat: Dictionary) -> BlockRegistry:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var r: Result = reg.register_catalog(cat)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	reg.freeze()
	return reg


func _palette(d: Dictionary) -> PaletteSpec:
	var r: Result = PaletteSpec.from_dict(d)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	return r.value


## 레벨 n까지의 블록 ID
func _level_ids(level: int) -> Array:
	var out: Array = []
	for def: BlockDefinition in _reg.get_up_to_level(level):
		out.append(String(def.block_id))
	return out


func _v(d: Dictionary, palette: Dictionary = {}, reg: BlockRegistry = null) -> Array[ValidationIssue]:
	var ctx := ValidationContext.new()
	ctx.limits = ExecutionLimits.core_defaults()
	ctx.palette = _palette(palette) if not palette.is_empty() else null
	return ProgramValidator.new(reg if reg != null else _reg).validate(ProgramModel.from_raw(d), ctx)


static func _codes(issues: Array[ValidationIssue]) -> Array[String]:
	var out: Array[String] = []
	for i: ValidationIssue in issues:
		out.append(String(i.code))
	return out


static func _with(issues: Array[ValidationIssue], code: String) -> Array[ValidationIssue]:
	var out: Array[ValidationIssue] = []
	for i: ValidationIssue in issues:
		if String(i.code) == code:
			out.append(i)
	return out


static func _errors(issues: Array[ValidationIssue]) -> Array[String]:
	var out: Array[String] = []
	for i: ValidationIssue in issues:
		if i.severity == &"error":
			out.append(String(i.code))
	return out


## 그 코드의 문제가 정확히 하나이고 심각도·node_id가 맞다
func _one(issues: Array[ValidationIssue], code: String, node_id: String, severity: String = "error") -> ValidationIssue:
	var hit: Array[ValidationIssue] = _with(issues, code)
	assert_int(hit.size()).override_failure_message("%s in %s" % [code, str(_codes(issues))]).is_equal(1)
	if hit.is_empty():
		return null
	assert_str(String(hit[0].severity)).is_equal(severity)
	assert_str(hit[0].node_id).override_failure_message(code).is_equal(node_id)
	assert_str(hit[0].message_key).is_equal("core.validate." + code)
	return hit[0]


func _json(path: String) -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(path))).is_equal(OK)
	return j.data


## @test-id PV-T01
func test_valid_spec_example_no_issues() -> void:
	var issues: Array[ValidationIssue] = _v(_json(DM_5_1), {"blocks": _level_ids(2)})
	assert_array(_codes(issues)).is_empty()
	assert_bool(ProgramValidator.has_errors(issues)).is_false()


## @test-id PV-T02
func test_bad_format() -> void:
	var d: Dictionary = _json(DM_5_1)
	d["format"] = "x"
	(d["main"] as Array).append({"node_id": "x9", "block_id": "fly"})      # 형식이 틀리면 다른 검사는 하지 않는다
	assert_array(_codes(_v(d))).is_equal(["bad_format"])
	var no_main: Dictionary = _json(DM_5_1)
	no_main.erase("main")
	assert_array(_codes(_v(no_main))).is_equal(["bad_format"])
	assert_array(_codes(ProgramValidator.new(_reg).validate(ProgramModel.new(), null))).is_equal(["bad_format"])


## @test-id PV-T03
func test_duplicate_node_id() -> void:
	var d: Dictionary = P.main([{"node_id": "n3", "block_id": "move_forward"}, {"node_id": "n3", "block_id": "jump"}])
	var it: ValidationIssue = _one(_v(d), "duplicate_node_id", "n3")
	assert_str(it.block_id).is_equal("jump")                                  # 두 번째 노드


## @test-id PV-T04
func test_bad_node_id() -> void:
	var d: Dictionary = P.main([{"node_id": "x7", "block_id": "jump"}])
	d["next_node_seq"] = 1
	_one(_v(d), "bad_node_id", "x7")


## @test-id PV-T05
func test_bad_node_seq() -> void:
	var d: Dictionary = P.main([{"node_id": "n5", "block_id": "jump"}, {"node_id": "n6", "block_id": "fly"}])
	d["next_node_seq"] = 3
	assert_array(_codes(_v(d))).is_equal(["bad_node_seq"])                   # 여기서 끝(fly 검사 없음)
	d["next_node_seq"] = 6
	assert_array(_codes(_v(d))).is_equal(["bad_node_seq"])                   # 같을 때도(≤)
	d["next_node_seq"] = 7
	assert_array(_codes(_v(d))).is_equal(["unknown_block"])


## @test-id PV-T06
func test_unknown_block() -> void:
	var it: ValidationIssue = _one(_v(P.main([P.move(1), {"block_id": "fly"}])), "unknown_block", "n2")
	assert_str(it.block_id).is_equal("fly")


## @test-id PV-T07
func test_disabled_block() -> void:
	var cat: Dictionary = _catalog()
	for b: Variant in (cat["blocks"] as Array):
		if String((b as Dictionary)["block_id"]) == "jump":
			(b as Dictionary)["availability"]["enabled"] = false
	var off: BlockRegistry = _make_registry(cat)
	_one(_v(P.main([P.move(1), P.jump()]), {}, off), "disabled_block", "n2")
	assert_array(_with(_v(P.main([P.move(1), P.jump()])), "disabled_block")).is_empty()


## @test-id PV-T08
func test_block_not_in_palette() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([P.repeat(2, [P.move(1)])]), {"blocks": _level_ids(1)})
	var it: ValidationIssue = _one(issues, "block_not_in_palette", "n1")
	assert_str(String(it.message_args["block"])).is_equal("repeat_times")
	assert_array(_errors(issues)).is_equal(["block_not_in_palette"])          # 팔레트 안의 move는 문제 없음


## @test-id PV-T09
func test_locked_outside_palette_allowed() -> void:
	var d: Dictionary = P.main([P.until(P.goal(), [P.move(1)])])
	d["main"][0]["condition"]["locked"] = true                               # 팔레트 밖 sense_goal(L3)이 잠긴 시작 블록
	assert_array(_codes(_v(d, {"blocks": _level_ids(2)}))).is_empty()
	d["main"][0]["condition"]["locked"] = false
	_one(_v(d, {"blocks": _level_ids(2)}), "block_not_in_palette", "n2")


## @test-id PV-T10
func test_block_limit_exceeded() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([P.jump(), P.move(1), P.jump()]),
			{"blocks": _level_ids(1), "block_limits": {"jump": 1}})
	var it: ValidationIssue = _one(issues, "block_limit_exceeded", "n3")
	assert_int(int(it.message_args["max"])).is_equal(1)
	assert_array(_errors(issues)).is_equal(["block_limit_exceeded"])


## @test-id PV-T11
func test_max_blocks_exceeded() -> void:
	# move · left · repeat(count = 숫자 칸 2){move} = 세는 블록 4(value_number 제외)
	var d: Dictionary = P.main([P.move(1), P.left(), P.repeat(P.num(2), [P.move(1)])])
	var issues: Array[ValidationIssue] = _v(d, {"blocks": ["move_forward", "turn_left", "repeat_times", "value_number"],
			"max_blocks": 3})
	var it: ValidationIssue = _one(issues, "max_blocks_exceeded", "")
	assert_int(int(it.message_args["count"])).is_equal(4)
	assert_int(int(it.message_args["max"])).is_equal(3)
	assert_array(_with(_v(d, {"blocks": ["move_forward", "turn_left", "repeat_times", "value_number"], "max_blocks": 4}),
			"max_blocks_exceeded")).is_empty()


## @test-id PV-T12
func test_bad_slot() -> void:
	var d: Dictionary = P.main([P.move(1)])
	d["main"][0]["body"] = []
	var it: ValidationIssue = _one(_v(d), "bad_slot", "n1")
	assert_str(it.slot).is_equal("body")


## @test-id PV-T13
func test_wrong_context_function_define_in_main() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([P.define("f1", [P.jump()])]))
	_one(issues, "wrong_context", "n1")


## @test-id PV-T14
func test_wrong_context_statement_in_expression() -> void:
	var d: Dictionary = P.main([{"block_id": "if", "condition": {"block_id": "move_forward", "params": {"steps": 1}}, "then": [P.jump()]}])
	_one(_v(d), "wrong_context", "n2")


## @test-id PV-T15
func test_type_mismatch_number_in_condition() -> void:
	var it: ValidationIssue = _one(_v(P.main([P.if_(P.num(3), [P.jump()])])), "type_mismatch", "n2")
	assert_str(String(it.message_args["expects"])).is_equal("boolean")
	assert_array(_with(_v(P.main([P.if_(P.blocked(), [P.jump()])])), "type_mismatch")).is_empty()


## @test-id PV-T16
func test_type_mismatch_boolean_in_steps() -> void:
	var it: ValidationIssue = _one(_v(P.main([P.move(P.item())])), "type_mismatch", "n2")
	assert_str(String(it.message_args["expects"])).is_equal("number")


## @test-id PV-T17
func test_empty_slot_condition() -> void:
	var it: ValidationIssue = _one(_v(P.main([{"block_id": "if", "then": [P.jump()]}])), "empty_slot", "n1")
	assert_str(it.slot).is_equal("condition")


## @test-id PV-T18
func test_empty_slot_operand() -> void:
	var it: ValidationIssue = _one(_v(P.main([P.if_({"block_id": "logic_not"}, [P.jump()])])), "empty_slot", "n2")
	assert_str(it.slot).is_equal("operand")


## @test-id PV-T19
func test_bad_param_type() -> void:
	_one(_v(P.main([{"block_id": "move_forward", "params": {"steps": "two"}}])), "bad_param", "n1")
	assert_array(_codes(_v(P.main([P.move(2)])))).is_empty()


## @test-id PV-T20
func test_bad_param_expression_on_literal_input() -> void:
	var d: Dictionary = P.main([{"block_id": "turn_left", "params": {"x": {"block_id": "value_number", "params": {"value": 1}}}}])
	var it: ValidationIssue = _one(_v(d), "bad_param", "n1")
	assert_str(String(it.message_args["param"])).is_equal("x")


## @test-id PV-T21
func test_param_out_of_range_literal() -> void:
	var d: Dictionary = P.main([P.move(10), P.repeat(21, [P.move(1)]), P.set_var("v1", P.num(100))], [], ["v1"])
	var hits: Array[ValidationIssue] = _with(_v(d), "param_out_of_range")
	assert_int(hits.size()).is_equal(3)
	var nodes: Array[String] = []
	for it: ValidationIssue in hits:
		nodes.append(it.node_id)
	assert_array(nodes).is_equal(["n1", "n2", "n5"])
	assert_int(int(hits[0].message_args["min"])).is_equal(1)
	assert_int(int(hits[0].message_args["max"])).is_equal(9)
	# 스테이지 input_limits가 범위를 좁힌다(§3.8 ②)
	var narrowed: Array[ValidationIssue] = _v(P.main([P.move(3)]), {"blocks": ["move_forward"],
			"input_limits": {"move_forward.steps": {"min": 1, "max": 2}}})
	assert_int(int(_one(narrowed, "param_out_of_range", "n1").message_args["max"])).is_equal(2)


## @test-id PV-T22
func test_param_boundaries_ok() -> void:
	var d: Dictionary = P.main([P.move(1), P.move(9), P.repeat(0, [P.move(1)]), P.repeat(20, [P.move(1)]),
			P.set_var("v1", P.num(-99)), P.set_var("v1", P.num(99))], [], ["v1"])
	var issues: Array[ValidationIssue] = _v(d)
	assert_array(_errors(issues)).is_empty()
	assert_bool(ProgramValidator.has_errors(issues)).is_false()
	assert_array(_codes(issues)).is_equal(["repeat_zero_times"])            # count 0은 경고만


## @test-id PV-T23
func test_variable_initial_out_of_range() -> void:
	var d: Dictionary = P.main([P.set_var("v1", 1)], [], [{"variable_id": "v1", "initial": 10000}])
	var it: ValidationIssue = _one(_v(d), "param_out_of_range", "")
	assert_str(String(it.message_args["variable_id"])).is_equal("v1")
	d["variables"][0]["initial"] = 9999
	assert_array(_codes(_v(d))).is_empty()
	# (P3-I 단계 6 — R-β B15) 하한도: −10000 = 오류, −9999 = 통과
	d["variables"][0]["initial"] = -10000
	assert_str(String(_one(_v(d), "param_out_of_range", "").message_args["variable_id"])).is_equal("v1")
	d["variables"][0]["initial"] = -9999
	assert_array(_codes(_v(d))).is_empty()


## @test-id PV-T24
func test_missing_param_function_id() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([{"block_id": "function_call"}]))
	var it: ValidationIssue = _one(issues, "missing_param", "n1")
	assert_str(String(it.message_args["param"])).is_equal("function_id")
	assert_array(_with(issues, "unknown_function")).is_empty()


## @test-id PV-T25
func test_unknown_function() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([P.call_fn("f3"), P.call_fn("f1")], [P.define("f1", [P.jump()])]))
	var it: ValidationIssue = _one(issues, "unknown_function", "n1")
	assert_str(String(it.message_args["function_id"])).is_equal("f3")


## @test-id PV-T26
func test_unknown_variable() -> void:
	var it: ValidationIssue = _one(_v(P.main([P.move(P.var_("v5"))])), "unknown_variable", "n2")
	assert_str(String(it.message_args["variable_id"])).is_equal("v5")
	assert_array(_with(_v(P.main([P.move(P.var_("v5"))], [], ["v5"])), "unknown_variable")).is_empty()


## @test-id PV-T27
func test_duplicate_function_and_variable_ids() -> void:
	# main: n1 call f1 · n2 set v1(n3 num) · functions: n4 define f1{n5 jump} · n6 define f1{n7 wait}
	var d: Dictionary = P.main([P.call_fn("f1"), P.set_var("v1", 1)], [P.define("f1", [P.jump()]), P.define("f1", [P.wait()])],
			["v1", "v1"])
	var issues: Array[ValidationIssue] = _v(d)
	_one(issues, "duplicate_function_id", "n6")
	var dv: ValidationIssue = _one(issues, "duplicate_variable_id", "")
	assert_str(String(dv.message_args["variable_id"])).is_equal("v1")


## @test-id PV-T28
func test_recursive_call_direct_and_indirect() -> void:
	# 직접: main n1 call f1 · n2 define f1{n3 call f1}
	var direct: Array[ValidationIssue] = _v(P.main([P.call_fn("f1")], [P.define("f1", [P.call_fn("f1")])]))
	_one(direct, "recursive_call", "n3")
	# 간접: main n1 call f1 · n2 define f1{n3 call f2} · n4 define f2{n5 call f1} — 고리를 닫는 호출 = n5
	var indirect: Array[ValidationIssue] = _v(P.main([P.call_fn("f1")],
			[P.define("f1", [P.call_fn("f2")]), P.define("f2", [P.call_fn("f1")])]))
	_one(indirect, "recursive_call", "n5")
	# 고리가 없으면 없음(f1 → f2, f2 → 없음)
	assert_array(_with(_v(P.main([P.call_fn("f1")], [P.define("f1", [P.call_fn("f2")]), P.define("f2", [P.jump()])])),
			"recursive_call")).is_empty()


## @test-id PV-T29
func test_too_many_nodes() -> void:
	var waits: Array = []
	for k: int in range(301):
		waits.append(P.wait())
	var it: ValidationIssue = _one(_v(P.main(waits)), "too_many_nodes", "")
	assert_int(int(it.message_args["count"])).is_equal(301)
	waits.pop_back()
	assert_array(_with(_v(P.main(waits)), "too_many_nodes")).is_empty()      # 300 = 한도 안


## @test-id PV-T30
func test_too_deep() -> void:
	_one(_v(P.main([_nest(12)])), "too_deep", "n13")                        # 반복 12겹 + move = 13겹
	var ok: Array[ValidationIssue] = _v(P.main([_nest(11)]))                 # 12겹
	assert_array(_with(ok, "too_deep")).is_empty()
	assert_bool(ProgramValidator.has_errors(ok)).is_false()


## 반복 n겹 안에 move 하나(앞순서 id: 반복 n1…nn, move n(n+1))
func _nest(n: int) -> Dictionary:
	var node: Dictionary = P.move(1)
	for k: int in range(n):
		node = P.repeat(2, [node])
	return node


## @test-id PV-T31
func test_too_many_functions_and_variables() -> void:
	# main: n1 call f1 · n2 call f2 · n3 set v1 · n4 set v2 · n5 set v3(숫자 칸 n6~n8은 set 안) — functions f1, f2
	var d: Dictionary = P.main([P.call_fn("f1"), P.call_fn("f2"), P.set_var("v1", 1), P.set_var("v2", 1), P.set_var("v3", 1)],
			[P.define("f1", [P.jump()]), P.define("f2", [P.jump()])], ["v1", "v2", "v3"])
	var palette: Dictionary = {"blocks": ["jump", "function_define", "function_call", "variable_set", "value_number"],
			"max_functions": 1, "max_variables": 2}
	var issues: Array[ValidationIssue] = _v(d, palette)
	var second_def: String = String(d["functions"][1]["node_id"])
	assert_int(int(_one(issues, "too_many_functions", second_def).message_args["max"])).is_equal(1)
	var tv: ValidationIssue = _one(issues, "too_many_variables", "")
	assert_int(int(tv.message_args["count"])).is_equal(3)
	palette["max_functions"] = 2
	palette["max_variables"] = 3
	assert_array(_errors(_v(d, palette))).is_empty()


## @test-id PV-T32
func test_loop_body_required() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([P.until(P.goal(), []), P.forever([])]))
	var hits: Array[ValidationIssue] = _with(issues, "loop_body_required")
	assert_int(hits.size()).is_equal(2)
	assert_str(hits[0].node_id).is_equal("n1")
	assert_str(hits[1].node_id).is_equal("n3")
	assert_str(String(hits[0].severity)).is_equal("error")
	assert_bool(ProgramValidator.has_errors(issues)).is_true()


## @test-id PV-T33
func test_empty_loop_body_warning() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([P.repeat(2, [])]))
	_one(issues, "empty_loop_body", "n1", "warning")
	assert_bool(ProgramValidator.has_errors(issues)).is_false()


## @test-id PV-T34
func test_repeat_zero_times_warning() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([P.repeat(0, [P.move(1)])]))
	_one(issues, "repeat_zero_times", "n1", "warning")
	assert_bool(ProgramValidator.has_errors(issues)).is_false()
	assert_array(_with(_v(P.main([P.repeat(P.num(0), [P.move(1)])])), "repeat_zero_times")).is_empty()   # 식은 실행해 봐야 안다


## @test-id PV-T35
func test_empty_branch_and_function_body() -> void:
	# main: n1 if(n2 blocked){} · n3 call f1 · functions: n4 define f1{}
	var issues: Array[ValidationIssue] = _v(P.main([P.if_(P.blocked(), []), P.call_fn("f1")], [P.define("f1", [])]))
	assert_str(_one(issues, "empty_branch", "n1", "warning").slot).is_equal("then")
	_one(issues, "empty_function_body", "n4", "warning")
	assert_bool(ProgramValidator.has_errors(issues)).is_false()
	# if_else: 둘 다 비면 경고, 하나라도 있으면 없음
	_one(_v(P.main([P.if_else(P.blocked(), [], [])])), "empty_branch", "n1", "warning")
	assert_array(_with(_v(P.main([P.if_else(P.blocked(), [], [P.jump()])])), "empty_branch")).is_empty()


## @test-id PV-T36
func test_unreachable_after_forever() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([P.forever([P.move(1)]), P.left(), P.jump()]))   # n1 forever{n2} · n3 · n4
	_one(issues, "unreachable_after_forever", "n3", "warning")
	assert_bool(ProgramValidator.has_errors(issues)).is_false()
	assert_array(_with(_v(P.main([P.left(), P.forever([P.move(1)])])), "unreachable_after_forever")).is_empty()


## @test-id PV-T37
func test_unused_function_and_variable() -> void:
	var d: Dictionary = P.main([P.move(1)], [P.define("f1", [P.jump()])], ["v1"])   # n1 move · n2 define f1{n3}
	var issues: Array[ValidationIssue] = _v(d)
	_one(issues, "unused_function", "n2", "warning")
	var uv: ValidationIssue = _one(issues, "unused_variable", "", "warning")
	assert_str(String(uv.message_args["variable_id"])).is_equal("v1")
	assert_int(issues.size()).is_equal(2)
	# 스테이지 프리셋 변수는 미사용 경고에서 뺀다
	var with_preset: Array[ValidationIssue] = _v(d, {"blocks": ["move_forward", "jump", "function_define", "function_call"],
			"preset_variables": [{"variable_id": "v1", "label_key": "core.var.fuel", "initial": 3}]})
	assert_array(_with(with_preset, "unused_variable")).is_empty()


## @test-id PV-T38
func test_empty_program_warning() -> void:
	var issues: Array[ValidationIssue] = _v(P.main([]))
	assert_array(_codes(issues)).is_equal(["empty_program"])
	assert_str(String(issues[0].severity)).is_equal("warning")
	assert_bool(ProgramValidator.has_errors(issues)).is_false()


## @test-id PV-T39
func test_issue_order_deterministic() -> void:
	# main: n1 fly(P2 unknown_block) · n2 if(n3 num — P2 type_mismatch){n4 move} · n5 call f9(P3 unknown_function) ·
	#       n6 forever{}(P5 loop_body_required) · functions: n7 define f1{n8 call f1}(P3 recursive_call) — 팔레트 max_blocks 2(P4)
	var d: Dictionary = P.main([{"block_id": "fly"}, P.if_(P.num(1), [P.move(1)]), P.call_fn("f9"), P.forever([])],
			[P.define("f1", [P.call_fn("f1")])])
	var palette: Dictionary = {"blocks": ["move_forward", "if", "value_number", "function_call", "function_define", "repeat_forever"],
			"max_blocks": 2}
	var first: Array[ValidationIssue] = _v(d, palette)
	var second: Array[ValidationIssue] = _v(d, palette)
	var a: Array = []
	var b: Array = []
	for it: ValidationIssue in first:
		a.append(it.to_dict())
	for it: ValidationIssue in second:
		b.append(it.to_dict())
	assert_str(JSON.stringify(a, "", true)).is_equal(JSON.stringify(b, "", true))
	var errs: Array[String] = _errors(first)
	for code: String in ["unknown_block", "type_mismatch", "unknown_function", "recursive_call", "max_blocks_exceeded",
			"loop_body_required"]:
		assert_array(errs).override_failure_message(code).contains([code])
	# 단계(P2 → P3 → P4 → P5)는 줄지 않는다
	var last_phase: int = 0
	for code: String in _codes(first):
		var phase: int = 5
		if P2.has(code):
			phase = 2
		elif P3.has(code):
			phase = 3
		elif P4.has(code):
			phase = 4
		assert_int(phase).override_failure_message("%s out of order in %s" % [code, str(_codes(first))]).is_greater_equal(last_phase)
		last_phase = phase
	assert_array(_codes(first)).is_equal(["unknown_block", "type_mismatch", "unknown_function", "recursive_call",
			"max_blocks_exceeded", "loop_body_required"])
