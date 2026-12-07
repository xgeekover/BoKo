extends GdUnitTestSuite
## CODING_ENGINE §13.4 ProgramInterpreter — VM(P3-E 몫 38개: VM-T01~T29·T33~T37·T39~T41·T45).
## 대역: ScriptedWorld(tests/support — 감지 값·명령 결과 대본, 스냅숏 = 명령 수, state_key = 명령 수). 블록 = 실제 core/data/blocks/blocks.json.
## 실제 보드가 필요한 VM-T30~T32·T38·T42~T44는 P3-G(PHASE3_PLAN 부록 A).

const P := preload("res://tests/support/program_builder.gd")
const BLOCKS_PATH := "res://core/data/blocks/blocks.json"


## VmFrame 열쇠 분류 검사의 대조 픽스처(VM-T45) — 분류하지 않은 필드를 하나 더한다. CE §13.4는 tests/support에 두라 하지만
## 이 작업자의 소유 밖이라 시험 파일 안 내부 클래스로 둔다(메모 N-E05)
class UnclassifiedFrame:
	extends VmFrame
	var sneaky_counter: int = 0


var _reg: BlockRegistry = null


func _registry() -> BlockRegistry:
	if _reg == null:
		var j := JSON.new()
		assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))).is_equal(OK)
		_reg = BlockRegistry.new(CoreInfo.core_version())
		var r: Result = _reg.register_catalog(j.data)
		assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	return _reg


func _program(main: Array, functions: Array = [], variables: Array = []) -> ProgramModel:
	var pm: ProgramModel = P.program(P.main(main, functions, variables))
	assert_object(pm).is_not_null()
	return pm


func _var(vid: String, initial: int = 0) -> Dictionary:
	return {"variable_id": vid, "initial": initial}


func _outcome(status: StringName, code: StringName = &"") -> CommandOutcome:
	var o := CommandOutcome.new()
	o.status = status
	if status == &"failed":
		o.failure = FailureInfo.make(code if code != &"" else FailureCodes.FELL_VOID)
	elif status == &"blocked":
		o.warning = FailureInfo.make(FailureCodes.BLOCKED)
	return o


func _vm(program: ProgramModel, world: ScriptedWorld, limits: ExecutionLimits = null) -> ProgramInterpreter:
	var vm := ProgramInterpreter.new(_registry())
	var r: Result = vm.start(program, world, limits if limits != null else ExecutionLimits.core_defaults())
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	return vm


## 끝(finished·faulted)까지 또는 max_commands개 명령까지 돌린다. 명령은 world.apply_command 결과로 resume
func _drive(vm: ProgramInterpreter, world: ScriptedWorld, max_commands: int = 100000) -> Dictionary:
	var results: Array[StepResult] = []
	var cmds: Array[Command] = []
	var guard: int = 0
	while guard < 1000000:
		guard += 1
		var r: StepResult = vm.step()
		results.append(r)
		if r.kind == &"command":
			cmds.append(r.command)
			vm.resume(world.apply_command(r.command))
			if cmds.size() >= max_commands:
				break
		elif r.kind == &"finished" or r.kind == &"faulted":
			break
	return {"results": results, "commands": cmds, "last": results.back()}


func _names(cmds: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for c: Command in cmds:
		var s: String = String(c.command)
		if c.args.has("direction"):
			s += ":" + String(c.args["direction"])
		elif c.args.has("turn"):
			s += ":" + String(c.args["turn"])
		out.append(s)
	return out


func _of_node(results: Array, node_id: String, phase: StringName = &"") -> Array[StepResult]:
	var out: Array[StepResult] = []
	for r: StepResult in results:
		if r.node_id == node_id and (phase == &"" or r.phase == phase) and r.kind != &"waiting":
			out.append(r)
	return out


func _count_phase(results: Array, phase: StringName) -> int:
	var n: int = 0
	for r: StepResult in results:
		if r.phase == phase and (r.kind == &"advanced" or r.kind == &"command"):
			n += 1
	return n


# ---------------------------------------------------------------------------------------------
## @test-id VM-T01
func test_spec_example_command_sequence() -> void:
	# 원문 §4.1-B: MOVE_FORWARD(2) TURN_RIGHT JUMP REPEAT(3){MOVE_FORWARD(1)}
	var world := ScriptedWorld.new()
	var vm := _vm(_program([P.move(2), P.right(), P.jump(), P.repeat(3, [P.move(1)])]), world)
	var d: Dictionary = _drive(vm, world)
	assert_array(Array(_names(d["commands"]))).is_equal(["move:forward", "move:forward", "turn:right", "jump", "move:forward",
			"move:forward", "move:forward"])
	var c0: Command = d["commands"][0]
	var c1: Command = d["commands"][1]
	assert_str(c0.node_id).is_equal("n1")
	assert_str(c1.node_id).is_equal("n1")
	assert_array([c0.unit_index, c0.unit_count, c1.unit_index, c1.unit_count]).is_equal([1, 2, 2, 2])
	assert_str(String((d["last"] as StepResult).kind)).is_equal("finished")
	assert_int(vm.get_state()).is_equal(ProgramInterpreter.State.FINISHED)
	# Phase 0 시제품 T1과 같은 단계 수(§5.12 — 단계 11·명령 7)
	assert_int(vm.get_steps_executed()).is_equal(11)
	assert_int(vm.get_commands_executed()).is_equal(7)


## @test-id VM-T02
func test_l1_blocks_emit_expected_commands() -> void:
	var world := ScriptedWorld.new()
	var vm := _vm(_program([P.move(1), P.back(1), P.left(), P.right(), P.jump(), P.wait(), P.interact()]), world)
	var d: Dictionary = _drive(vm, world)
	var got: Array = []
	for c: Command in d["commands"]:
		got.append([String(c.command), c.args])
	assert_array(got).is_equal([["move", {"direction": "forward"}], ["move", {"direction": "backward"}],
			["turn", {"turn": "left"}], ["turn", {"turn": "right"}], ["jump", {}], ["wait", {}], ["interact", {}]])


## @test-id VM-T03
func test_move_steps_units() -> void:
	var world := ScriptedWorld.new()
	var vm := _vm(_program([P.move(3)]), world)
	var d: Dictionary = _drive(vm, world)
	var units: Array = []
	for c: Command in d["commands"]:
		units.append([c.node_id, c.unit_index, c.unit_count])
	assert_array(units).is_equal([["n1", 1, 3], ["n1", 2, 3], ["n1", 3, 3]])
	# StepResult 쪽도 같은 k/n(편집기 "2/3")
	var steps: Array[StepResult] = _of_node(d["results"], "n1", &"unit")
	assert_array([steps[1].iteration, steps[1].iteration_total, steps[1].visible]).is_equal([2, 3, true])


## @test-id VM-T04
func test_blocked_skips_remaining_units() -> void:
	var world := ScriptedWorld.new()
	world.outcome_script = [_outcome(&"ok"), _outcome(&"blocked")]
	var vm := _vm(_program([P.move(3), P.left()]), world)
	var d: Dictionary = _drive(vm, world)
	assert_array(Array(_names(d["commands"]))).is_equal(["move:forward", "move:forward", "turn:left"])
	assert_int(vm.get_commands_executed()).is_equal(3)
	assert_str(String((d["last"] as StepResult).kind)).is_equal("finished")


## @test-id VM-T05
func test_failed_outcome_faults() -> void:
	var world := ScriptedWorld.new()
	world.outcome_script = [_outcome(&"failed", FailureCodes.FELL_VOID)]
	var vm := _vm(_program([P.move(2), P.left()]), world)
	var d: Dictionary = _drive(vm, world)
	assert_int(vm.get_state()).is_equal(ProgramInterpreter.State.FAULTED)
	var last: StepResult = vm.step()
	assert_str(String(last.kind)).is_equal("faulted")
	assert_str(String(last.failure.code)).is_equal("fell_void")
	assert_str(last.failure.node_id).is_equal("n1")
	assert_int((d["commands"] as Array).size()).is_equal(1)
	assert_int(world.count(&"apply_command")).is_equal(1)


## @test-id VM-T06
func test_repeat_times_exact() -> void:
	var world := ScriptedWorld.new()
	var vm := _vm(_program([P.repeat(3, [P.right()])]), world)
	var d: Dictionary = _drive(vm, world)
	assert_int((d["commands"] as Array).size()).is_equal(3)
	assert_int(_count_phase(d["results"], &"loop_head")).is_equal(4)
	var heads: Array[StepResult] = _of_node(d["results"], "n1", &"loop_head")
	var marks: Array = []
	for h: StepResult in heads:
		marks.append([h.iteration, h.iteration_total, String(h.branch)])
	assert_array(marks).is_equal([[1, 3, "enter"], [2, 3, "enter"], [3, 3, "enter"], [4, 3, "exit"]])


## @test-id VM-T07
func test_repeat_times_zero() -> void:
	var world := ScriptedWorld.new()
	var vm := _vm(_program([P.repeat(0, [P.move(1)])]), world)
	var d: Dictionary = _drive(vm, world)
	assert_int((d["commands"] as Array).size()).is_equal(0)
	assert_int(_count_phase(d["results"], &"loop_head")).is_equal(1)
	assert_str(String((d["last"] as StepResult).kind)).is_equal("finished")


## @test-id VM-T08
func test_repeat_count_evaluated_once() -> void:
	var world := ScriptedWorld.new()
	var vm := _vm(_program([P.set_var("v1", 2), P.repeat(P.var_("v1"), [P.change_var("v1", 1), P.move(1)])], [], [_var("v1")]),
			world)
	var d: Dictionary = _drive(vm, world)
	assert_int((d["commands"] as Array).size()).is_equal(2)
	assert_int(int(vm.get_variables()["v1"])).is_equal(4)


## @test-id VM-T09
func test_nested_repeat_depth3() -> void:
	var world := ScriptedWorld.new()
	var vm := _vm(_program([P.repeat(2, [P.repeat(2, [P.repeat(2, [P.right()])])])]), world)
	var d: Dictionary = _drive(vm, world)
	assert_array(Array(_names(d["commands"]))).is_equal(["turn:right", "turn:right", "turn:right", "turn:right", "turn:right",
			"turn:right", "turn:right", "turn:right"])


## @test-id VM-T10
func test_repeat_until_pretest_zero() -> void:
	var world := ScriptedWorld.new()
	world.sense_script = [true]
	var vm := _vm(_program([P.until(P.goal(), [P.move(1)])]), world)
	var d: Dictionary = _drive(vm, world)
	assert_int((d["commands"] as Array).size()).is_equal(0)
	assert_int(world.count(&"sense")).is_equal(1)
	assert_str(String((d["last"] as StepResult).kind)).is_equal("finished")


## @test-id VM-T11
func test_repeat_until_stops() -> void:
	var world := ScriptedWorld.new()
	world.sense_script = [false, false, true]
	var vm := _vm(_program([P.until(P.goal(), [P.move(1)])]), world)
	var d: Dictionary = _drive(vm, world)
	assert_array(Array(_names(d["commands"]))).is_equal(["move:forward", "move:forward"])
	assert_str(String((d["last"] as StepResult).kind)).is_equal("finished")
	var heads: Array[StepResult] = _of_node(d["results"], "n1", &"loop_head")
	assert_array([String(heads[0].branch), String(heads[2].branch), heads[2].value]).is_equal(["enter", "exit", true])


## @test-id VM-T12
func test_repeat_forever_never_finishes() -> void:
	var world := ScriptedWorld.new()
	var vm := _vm(_program([P.forever([P.move(1)])]), world)
	var d: Dictionary = _drive(vm, world, 50)
	assert_int((d["commands"] as Array).size()).is_equal(50)
	assert_int(vm.get_state()).is_equal(ProgramInterpreter.State.RUNNING)
	assert_bool(vm.is_inside_forever()).is_true()
	# 다음 단계도 끝이 아니다(머리로 돌아감)
	var nxt: StepResult = vm.step()
	assert_str(String(nxt.kind)).is_equal("advanced")
	assert_str(String(nxt.phase)).is_equal("loop_head")


## @test-id VM-T13
func test_if_then_and_skip() -> void:
	var w1 := ScriptedWorld.new()
	w1.sense_script = [true]
	var d1: Dictionary = _drive(_vm(_program([P.if_(P.blocked(), [P.left()])]), w1), w1)
	assert_array(Array(_names(d1["commands"]))).is_equal(["turn:left"])
	assert_str(String(_of_node(d1["results"], "n1", &"stmt")[0].branch)).is_equal("then")
	var w2 := ScriptedWorld.new()
	w2.sense_script = [false]
	var d2: Dictionary = _drive(_vm(_program([P.if_(P.blocked(), [P.left()])]), w2), w2)
	assert_int((d2["commands"] as Array).size()).is_equal(0)
	var stmt: StepResult = _of_node(d2["results"], "n1", &"stmt")[0]
	assert_array([String(stmt.branch), stmt.value]).is_equal(["none", false])


## @test-id VM-T14
func test_if_else_both_branches() -> void:
	for cond: bool in [true, false]:
		var w := ScriptedWorld.new()
		w.sense_script = [cond]
		var d: Dictionary = _drive(_vm(_program([P.if_else(P.blocked(), [P.left()], [P.right(), P.jump()])]), w), w)
		var expect: Array = ["turn:left"] if cond else ["turn:right", "jump"]
		assert_array(Array(_names(d["commands"]))).override_failure_message("cond=%s" % cond).is_equal(expect)
		assert_str(String(_of_node(d["results"], "n1", &"stmt")[0].branch)).is_equal("then" if cond else "else")


## @test-id VM-T15
func test_logic_truth_tables() -> void:
	var got: Array = []
	var want: Array = []
	for op: String in ["and", "or"]:
		for a: bool in [false, true]:
			for b: bool in [false, true]:
				var w := ScriptedWorld.new()
				w.sense_script = [a, b]
				var cond: Dictionary = P.and_(P.blocked(), P.item()) if op == "and" else P.or_(P.blocked(), P.item())
				var d: Dictionary = _drive(_vm(_program([P.if_(cond, [])]), w), w)
				got.append(_of_node(d["results"], "n2", &"expr")[0].value)        # if = n1, logic = n2
				want.append((a and b) if op == "and" else (a or b))
	for a: bool in [false, true]:
		var w := ScriptedWorld.new()
		w.sense_script = [a]
		var d: Dictionary = _drive(_vm(_program([P.if_(P.not_(P.blocked()), [])]), w), w)
		got.append(_of_node(d["results"], "n2", &"expr")[0].value)
		want.append(not a)
	assert_int(got.size()).is_equal(10)
	assert_array(got).is_equal(want)


## @test-id VM-T16
func test_no_short_circuit() -> void:
	var w := ScriptedWorld.new()
	w.sense_script = [false, true]
	_drive(_vm(_program([P.if_(P.and_(P.blocked(), P.item()), [P.left()])]), w), w)
	var sensed: Array = []
	for c: Dictionary in w.calls:
		if c["method"] == &"sense":
			sensed.append(String(c["args"][0]))
	assert_array(sensed).is_equal(["blocked", "item"])


## @test-id VM-T17
func test_left_before_right() -> void:
	var w := ScriptedWorld.new()
	w.sense_script = [true, false]
	_drive(_vm(_program([P.if_(P.or_(P.goal(), P.item()), [P.left()])]), w), w)
	var sensed: Array = []
	for c: Dictionary in w.calls:
		if c["method"] == &"sense":
			sensed.append(String(c["args"][0]))
	assert_array(sensed).is_equal(["goal", "item"])


## @test-id VM-T18
func test_compare_boundaries() -> void:
	var cases: Array = [[P.less(3, 3), false], [P.equal(3, 3), true], [P.greater(3, 3), false], [P.less(-1, 0), true]]
	for c: Array in cases:
		var w := ScriptedWorld.new()
		var d: Dictionary = _drive(_vm(_program([P.if_(c[0], [])]), w), w)
		var cmp: StepResult = _of_node(d["results"], "n2", &"expr")[0]
		assert_bool(cmp.value).override_failure_message(str(c[0]["block_id"])).is_equal(c[1])
		assert_str(String(_of_node(d["results"], "n1", &"stmt")[0].branch)).is_equal("then" if c[1] else "none")


## @test-id VM-T19
func test_arithmetic_and_variables() -> void:
	var w := ScriptedWorld.new()
	var vm := _vm(_program([P.set_var("v1", P.mul(2, 3)), P.change_var("v1", -1)], [], [_var("v1")]), w)
	var d: Dictionary = _drive(vm, w)
	assert_int(int(vm.get_variables()["v1"])).is_equal(5)
	var vals: Array = []
	for r: StepResult in d["results"]:
		if r.phase == &"stmt":
			vals.append(r.value)
	assert_array(vals).is_equal([6, 5])


## @test-id VM-T20
func test_multiply_out_of_range() -> void:
	var w := ScriptedWorld.new()
	var vm := _vm(_program([P.set_var("v1", P.mul(P.mul(99, 99), 2))], [], [_var("v1")]), w)
	var d: Dictionary = _drive(vm, w)
	var last: StepResult = d["last"]
	assert_str(String(last.kind)).is_equal("faulted")
	assert_str(String(last.failure.code)).is_equal("value_out_of_range")
	assert_str(last.failure.node_id).is_equal("n2")             # 바깥 곱하기(set n1 · 바깥 mul n2 · 안쪽 mul n3)
	assert_dict(last.failure.message_args).is_equal({"value": 19602, "min": -9999, "max": 9999})
	assert_int(int(vm.get_variables()["v1"])).is_equal(0)


## @test-id VM-T21
func test_int_range_boundary() -> void:
	var w := ScriptedWorld.new()
	var vm := _vm(_program([P.change_var("v1", 1), P.change_var("v1", 1)], [], [_var("v1", 9998)]), w)
	var d: Dictionary = _drive(vm, w)
	assert_int(_of_node(d["results"], "n1", &"stmt")[0].value).is_equal(9999)
	var last: StepResult = d["last"]
	assert_str(String(last.failure.code)).is_equal("value_out_of_range")
	assert_str(last.failure.node_id).is_equal("n3")
	assert_int(int(last.failure.message_args["value"])).is_equal(10000)
	assert_int(int(vm.get_variables()["v1"])).is_equal(9999)


## @test-id VM-T22
func test_steps_expression_out_of_range() -> void:
	var w := ScriptedWorld.new()
	var vm := _vm(_program([P.move(P.var_("v1"))], [], [_var("v1", 0)]), w)
	var d: Dictionary = _drive(vm, w)
	var f: FailureInfo = (d["last"] as StepResult).failure
	assert_str(String(f.code)).is_equal("value_out_of_range")
	assert_str(f.node_id).is_equal("n1")
	assert_str(String(f.message_args.get("input", ""))).is_equal("steps")
	assert_str(f.message_key).is_equal("core.fail.value_out_of_range.input")
	assert_array([int(f.message_args["value"]), int(f.message_args["min"]), int(f.message_args["max"])]).is_equal([0, 1, 9])
	assert_int((d["commands"] as Array).size()).is_equal(0)


## @test-id VM-T23
func test_repeat_count_expression_out_of_range() -> void:
	for bad: int in [21, -1]:
		var w := ScriptedWorld.new()
		var vm := _vm(_program([P.repeat(P.var_("v1"), [P.move(1)])], [], [_var("v1", bad)]), w)
		var d: Dictionary = _drive(vm, w)
		var f: FailureInfo = (d["last"] as StepResult).failure
		assert_str(String(f.code)).override_failure_message("v1=%d" % bad).is_equal("value_out_of_range")
		assert_str(String(f.message_args.get("input", ""))).is_equal("count")
		assert_array([int(f.message_args["min"]), int(f.message_args["max"])]).is_equal([0, 20])
		assert_int((d["commands"] as Array).size()).is_equal(0)


## @test-id VM-T24
func test_function_call_and_return() -> void:
	var w := ScriptedWorld.new()
	var d: Dictionary = _drive(_vm(_program([P.call_fn("f1"), P.left()], [P.define("f1", [P.move(1)])]), w), w)
	var got: Array = []
	for c: Command in d["commands"]:
		got.append([_names([c])[0], Array(c.call_stack)])
	assert_array(got).is_equal([["move:forward", ["main", "f1"]], ["turn:left", ["main"]]])


## @test-id VM-T25
func test_function_reuse_twice() -> void:
	var w := ScriptedWorld.new()
	var d: Dictionary = _drive(_vm(_program([P.call_fn("f1"), P.call_fn("f1")], [P.define("f1", [P.move(1), P.right()])]), w), w)
	assert_array(Array(_names(d["commands"]))).is_equal(["move:forward", "turn:right", "move:forward", "turn:right"])


## @test-id VM-T26
func test_function_define_alone_not_executed() -> void:
	var w := ScriptedWorld.new()
	var vm := _vm(_program([], [P.define("f1", [P.move(1)])]), w)
	var d: Dictionary = _drive(vm, w)
	assert_int((d["commands"] as Array).size()).is_equal(0)
	assert_int(vm.get_state()).is_equal(ProgramInterpreter.State.FINISHED)


## @test-id VM-T27
func test_unvalidated_recursion_depth_limit() -> void:
	# main [call f1(n1)] · f1(n2) [turn_left(n3), call f1(n4)] — 검증을 거치지 않은 자기 호출
	var w := ScriptedWorld.new()
	var vm := _vm(_program([P.call_fn("f1")], [P.define("f1", [P.left(), P.call_fn("f1")])]), w)
	var d: Dictionary = _drive(vm, w)
	var last: StepResult = d["last"]
	assert_str(String(last.kind)).is_equal("faulted")
	assert_str(String(last.failure.code)).is_equal("call_depth_limit")
	assert_str(last.failure.node_id).is_equal("n4")
	assert_int((d["commands"] as Array).size()).is_equal(16)
	assert_int(vm.get_call_stack().size()).is_equal(17)          # main + 깊이 16


## @test-id VM-T28
func test_step_limit_command_free_loop() -> void:
	var w := ScriptedWorld.new()
	var vm := _vm(_program([P.forever([P.change_var("v1", 1)])], [], [_var("v1")]), w)
	var d: Dictionary = _drive(vm, w)
	var f: FailureInfo = (d["last"] as StepResult).failure
	assert_str(String(f.code)).is_equal("step_limit")
	assert_str(f.node_id).is_equal("n1")                           # 가장 안쪽 반복
	assert_int(vm.get_steps_executed()).is_equal(10000)
	assert_int(int(vm.get_variables()["v1"])).is_less(9999)


## @test-id VM-T29
func test_command_limit() -> void:
	var w := ScriptedWorld.new()                                   # state_key = 명령 수 — 매번 다름(무한 반복 감지 안 걸림)
	var vm := _vm(_program([P.forever([P.move(1)])]), w)
	var d: Dictionary = _drive(vm, w)
	var f: FailureInfo = (d["last"] as StepResult).failure
	assert_str(String(f.code)).is_equal("command_limit")
	assert_int(vm.get_commands_executed()).is_equal(300)
	assert_int(w.count(&"apply_command")).is_equal(300)
	assert_str(f.message_key).is_equal("core.fail.forever_limit")  # repeat_forever 안의 한도(CE §7.2)


## @test-id VM-T33
func test_each_step_counts_exactly_one() -> void:
	var w := ScriptedWorld.new()
	w.sense_script = [false, true, false]
	var prog := _program([P.set_var("v1", P.add(1, 2)), P.repeat(2, [P.if_else(P.blocked(), [P.left()], [P.move(2)])]),
			P.call_fn("f1")], [P.define("f1", [P.until(P.not_(P.goal()), [P.right()])])], [_var("v1")])
	var vm := _vm(prog, w)
	var deltas: Array = []
	var guard: int = 0
	while guard < 1000:
		guard += 1
		var before: int = vm.get_steps_executed()
		var r: StepResult = vm.step()
		var delta: int = vm.get_steps_executed() - before
		var expect: int = 0 if (r.kind == &"waiting" or r.kind == &"finished" or r.kind == &"faulted") else 1
		if delta != expect:
			deltas.append([String(r.kind), r.node_id, delta])
		if r.kind == &"command":
			var waiting: StepResult = vm.step()                       # 결과를 받기 전 = waiting, 0단계
			assert_str(String(waiting.kind)).is_equal("waiting")
			assert_int(vm.get_steps_executed()).is_equal(before + 1)
			vm.resume(w.apply_command(r.command))
		elif r.kind == &"finished" or r.kind == &"faulted":
			break
	assert_array(deltas).is_empty()
	assert_int(vm.get_state()).is_equal(ProgramInterpreter.State.FINISHED)


## @test-id VM-T34
func test_waiting_until_resume() -> void:
	var w := ScriptedWorld.new()
	var vm := _vm(_program([P.move(1), P.left()]), w)
	var first: StepResult = vm.step()
	assert_str(String(first.kind)).is_equal("command")
	var steps0: int = vm.get_steps_executed()
	for i: int in range(3):
		var r: StepResult = vm.step()
		assert_str(String(r.kind)).override_failure_message("call %d" % i).is_equal("waiting")
		assert_int(vm.get_state()).is_equal(ProgramInterpreter.State.AWAITING_COMMAND)
	assert_int(vm.get_steps_executed()).is_equal(steps0)
	vm.resume(w.apply_command(first.command))
	assert_int(vm.get_state()).is_equal(ProgramInterpreter.State.RUNNING)
	var nxt: StepResult = vm.step()
	assert_str(String(nxt.kind)).is_equal("command")
	assert_str(String(nxt.command.args["turn"])).is_equal("left")


## @test-id VM-T35
func test_terminal_states_idempotent() -> void:
	var w := ScriptedWorld.new()
	var vm := _vm(_program([P.left()]), w)
	var d: Dictionary = _drive(vm, w)
	var fin: StepResult = d["last"]
	assert_str(String(fin.kind)).is_equal("finished")
	var counters: Array = [vm.get_steps_executed(), vm.get_commands_executed()]
	for i: int in range(3):
		assert_object(vm.step()).is_same(fin)
	assert_array([vm.get_steps_executed(), vm.get_commands_executed()]).is_equal(counters)
	var w2 := ScriptedWorld.new()
	var vm2 := _vm(_program([P.set_var("v1", P.mul(P.mul(99, 99), 9))], [], [_var("v1")]), w2)
	var flt: StepResult = (_drive(vm2, w2)["last"]) as StepResult
	assert_str(String(flt.kind)).is_equal("faulted")
	var c2: Array = [vm2.get_steps_executed(), vm2.get_commands_executed()]
	for i: int in range(3):
		assert_object(vm2.step()).is_same(flt)
	assert_array([vm2.get_steps_executed(), vm2.get_commands_executed()]).is_equal(c2)
	vm2.resume(_outcome(&"ok"))                                    # 끝난 뒤 resume = 무시(VM-R4)
	assert_int(vm2.get_state()).is_equal(ProgramInterpreter.State.FAULTED)


## @test-id VM-T36
func test_start_rejects_malformed() -> void:
	var base: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 9, "variables": [], "functions": [],
			"main": []}
	var s1: Dictionary = base.duplicate(true)
	s1["main"] = {}
	var s2: Dictionary = base.duplicate(true)
	s2["main"] = [{"node_id": "n1", "block_id": "no_such_block"}]
	var s3: Dictionary = base.duplicate(true)
	s3["main"] = [{"node_id": "n1", "block_id": "if", "then": []}]
	var s4: Dictionary = base.duplicate(true)
	s4["functions"] = [{"node_id": "n1", "block_id": "function_define", "params": {"function_id": "f1"}, "body": []},
			{"node_id": "n2", "block_id": "function_define", "params": {"function_id": "f1"}, "body": []}]
	var s5: Dictionary = base.duplicate(true)
	s5["variables"] = [{"variable_id": "v1", "initial": 10000}]
	var cases: Array = [[s1, "VM-S1"], [s2, "VM-S2"], [s3, "VM-S3"], [s4, "VM-S4"], [s5, "VM-S5"]]
	for c: Array in cases:
		var pr: Result = ProgramModel.from_dict(c[0])
		assert_bool(pr.ok).override_failure_message("ProgramModel %s" % c[1]).is_true()
		var vm := ProgramInterpreter.new(_registry())
		var r: Result = vm.start(pr.value, ScriptedWorld.new(), ExecutionLimits.core_defaults())
		assert_bool(r.has_error_code(&"vm_bad_program")).override_failure_message(c[1]).is_true()
		assert_str(String(r.error.args.get("rule", ""))).is_equal(c[1])
		assert_int(vm.get_state()).is_equal(ProgramInterpreter.State.READY)
	# 정상 프로그램은 통과(대조)
	var ok_vm := ProgramInterpreter.new(_registry())
	assert_bool(ok_vm.start(ProgramModel.from_dict(base).value, ScriptedWorld.new(), null).ok).is_true()


## @test-id VM-T37
func test_deep_nesting_no_recursion() -> void:
	var expr: Variant = 1
	for i: int in range(12):
		expr = P.add(1, expr)                                       # 식 12겹(덧셈 12개 → 13)
	var stmt: Dictionary = P.repeat(1, [P.set_var("v1", expr), P.left()])
	for i: int in range(11):
		stmt = P.repeat(1, [stmt])                                  # 문장 12겹
	var w := ScriptedWorld.new()
	var vm := _vm(_program([stmt], [], [_var("v1")]), w)
	var d: Dictionary = _drive(vm, w)
	assert_str(String((d["last"] as StepResult).kind)).is_equal("finished")
	assert_int(int(vm.get_variables()["v1"])).is_equal(13)
	assert_array(Array(_names(d["commands"]))).is_equal(["turn:left"])


## @test-id VM-T39
func test_variables_reset_each_start() -> void:
	var prog := _program([P.change_var("v1", 5)], [], [_var("v1", 1)])
	var w := ScriptedWorld.new()
	var vm := _vm(prog, w)
	_drive(vm, w)
	assert_int(int(vm.get_variables()["v1"])).is_equal(6)
	assert_bool(vm.start(prog, w, ExecutionLimits.core_defaults()).ok).is_true()
	assert_int(int(vm.get_variables()["v1"])).is_equal(1)
	assert_array([vm.get_steps_executed(), vm.get_commands_executed()]).is_equal([0, 0])
	_drive(vm, w)
	assert_int(int(vm.get_variables()["v1"])).is_equal(6)


## @test-id VM-T40
func test_statement_id_for_expression_steps() -> void:
	var w := ScriptedWorld.new()
	w.sense_script = [true, true]
	var d: Dictionary = _drive(_vm(_program([P.if_(P.and_(P.blocked(), P.item()), [P.left()])]), w), w)
	var exprs: Array = []
	for r: StepResult in d["results"]:
		if r.phase == &"expr":
			exprs.append([r.node_id, r.visible, r.statement_id])
	assert_array(exprs).is_equal([["n3", false, "n1"], ["n4", false, "n1"], ["n2", false, "n1"]])
	var stmt: StepResult = _of_node(d["results"], "n1", &"stmt")[0]
	assert_array([stmt.visible, stmt.statement_id]).is_equal([true, "n1"])


## @test-id VM-T41
func test_sense_result_attached() -> void:
	var w := ScriptedWorld.new()
	w.sense_script = [true]
	w.reason_script = [&"wall"]
	w.checked_cell_script = [Vector2i(2, 1)]
	var d: Dictionary = _drive(_vm(_program([P.if_(P.blocked(), [P.left()])]), w), w)
	var sensed: StepResult = _of_node(d["results"], "n2", &"expr")[0]
	assert_object(sensed.sense).is_not_null()
	assert_str(String(sensed.sense.sensor)).is_equal("blocked")
	assert_str(String(sensed.sense.reason)).is_equal("wall")
	assert_that(sensed.sense.checked_cell).is_equal(Vector2i(2, 1))
	assert_bool(sensed.value).is_true()


## VmFrame 스크립트 변수 중 열쇠 분류(VmFrame.KEY_FIELDS·KEY_EXCLUDED)에 없는 이름 — VM-E2c 검사 함수
static func _unclassified_fields(script: Script) -> PackedStringArray:
	var out := PackedStringArray()
	for p: Dictionary in script.get_script_property_list():
		if int(p.get("usage", 0)) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
			continue
		var n: String = String(p["name"])
		if not VmFrame.KEY_FIELDS.has(n) and not VmFrame.KEY_EXCLUDED.has(n):
			out.append(n)
	return out


## @test-id VM-T45
func test_loop_key_fields_classified() -> void:
	var frame_script: Script = VmFrame.new().get_script()
	var missing: PackedStringArray = _unclassified_fields(frame_script)
	assert_array(Array(missing)).override_failure_message("VmFrame 필드가 열쇠 분류에 없음: %s" % ", ".join(missing)).is_empty()
	# 분류 목록의 이름은 실제 변수여야 한다(낡은 이름 0)
	var names: Array = []
	for p: Dictionary in frame_script.get_script_property_list():
		if int(p.get("usage", 0)) & PROPERTY_USAGE_SCRIPT_VARIABLE != 0:
			names.append(String(p["name"]))
	for k: Variant in VmFrame.KEY_FIELDS.keys() + VmFrame.KEY_EXCLUDED.keys():
		assert_bool(names.has(String(k))).override_failure_message("분류 목록에만 있는 이름 %s" % k).is_true()
	# 같은 검사 함수가 분류 안 된 필드를 하나 더한 픽스처에서는 실패를 보고한다(검사 자체 검증)
	var bad: PackedStringArray = _unclassified_fields(UnclassifiedFrame.new().get_script())
	assert_array(Array(bad)).contains(["sneaky_counter"])


# ---------------------------------------------------------------------------------------------
# 계획 ID 없는 보조(P3-I 단계 6)

## R-α A12(PLAUSIBLE → 재현 시험 먼저): 검증을 거치지 않은 초안이면 VM이 수 리터럴의 범위도 본다(VM-V7 "식 결과·리터럴").
## 2^62 × 4는 int64에서 0으로 넘쳐 곱셈 결과 검사(VM-V4)를 그대로 통과한다 — 리터럴을 보지 않으면 v1 = 0으로 끝난다
func test_unvalidated_literal_out_of_range_faults() -> void:
	var w := ScriptedWorld.new()
	var big: int = 1 << 62
	var vm := _vm(_program([P.set_var("v1", P.mul(P.num(big), 4)), P.left()], [], [_var("v1", 7)]), w)
	var d: Dictionary = _drive(vm, w)
	var last: StepResult = d["last"]
	assert_str(String(last.kind)).is_equal("faulted")
	assert_str(String(last.failure.code)).is_equal("value_out_of_range")
	assert_str(last.failure.node_id).is_equal("n3")                     # set n1 · mul n2 · 리터럴 2^62 n3 · 리터럴 4 n4
	assert_dict(last.failure.message_args).is_equal({"value": big, "min": -9999, "max": 9999})
	assert_int(int(vm.get_variables()["v1"])).is_equal(7)
	assert_int((d["commands"] as Array).size()).is_equal(0)
	# 범위 안 리터럴(경계)은 그대로
	var w2 := ScriptedWorld.new()
	var vm2 := _vm(_program([P.set_var("v1", P.add(P.num(-9999), P.num(9999)))], [], [_var("v1", 7)]), w2)
	assert_str(String((_drive(vm2, w2)["last"] as StepResult).kind)).is_equal("finished")
	assert_int(int(vm2.get_variables()["v1"])).is_equal(0)
