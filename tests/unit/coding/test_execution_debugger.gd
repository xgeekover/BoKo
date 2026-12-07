extends GdUnitTestSuite
## CODING_ENGINE §13.8 ExecutionDebugger — DBG(P3-E 몫 7개: DBG-T01~T06·T09) + 계획 ID 없는 키 확인 1개.
## 대역: ScriptedWorld(감지·명령 결과 대본, 스냅숏 actor) · FakeClock. 제품 대체 구현: InstantPresenter(컨트롤러 경유 시험).
## 실제 보드가 필요한 DBG-T07·T08·T10은 P3-G(부록 A).

const P := preload("res://tests/support/program_builder.gd")
const BLOCKS_PATH := "res://core/data/blocks/blocks.json"

var _reg: BlockRegistry = null
var _msgs: Dictionary = {}


func _registry() -> BlockRegistry:
	if _reg == null:
		var j := JSON.new()
		assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))).is_equal(OK)
		_reg = BlockRegistry.new(CoreInfo.core_version())
		assert_bool(_reg.register_catalog(j.data).ok).is_true()
	return _reg


## 실제 Core 카탈로그(localization/<loc>/*.json 병합 — 부팅과 같은 로더)
func _catalogs() -> Dictionary:
	if _msgs.is_empty():
		var loader := CoreDataLoader.new()
		for loc: String in ["ko", "en"]:
			var merged: Dictionary = {}
			for path: String in loader.list_catalog_files(loc):
				var read := loader.read_catalog(path)
				var r := JsonCatalogLoader.parse(read.text, path, loc, "core")
				assert_bool(r.ok).override_failure_message(path).is_true()
				merged.merge((r.value as Dictionary)["messages"])
			_msgs[loc] = merged
	return _msgs


func _pm(main: Array, functions: Array = [], variables: Array = []) -> ProgramModel:
	return P.program(P.main(main, functions, variables))


## InstantPresenter로 끝까지 돈 컨트롤러 — [ctrl, debugger]
func _run_instant(world: ScriptedWorld, program: ProgramModel) -> Array:
	var debugger := ExecutionDebugger.new()
	var clock := FakeClock.new()
	var ctrl := ExecutionController.new(_registry(), CommandDispatcher.new(InstantPresenter.new()), debugger, clock)
	ctrl.prepare(program, world, null, null)
	ctrl.run()
	var n: int = 0
	while ctrl.get_state() != ExecutionController.State.SUCCEEDED and ctrl.get_state() != ExecutionController.State.FAILED \
			and n < 1000:
		n += 1
		clock.advance(16)
		ctrl.tick(0.016)
	return [ctrl, debugger]


## VM + 디버거를 직접 돈다(컨트롤러 없이) — stop_when(result)가 참이면 그 단계 뒤 멈춤
func _drive(vm: ProgramInterpreter, dbg: ExecutionDebugger, world: ScriptedWorld, stop_when: Callable = Callable()) -> StepResult:
	var guard: int = 0
	var r: StepResult = null
	while guard < 200000:
		guard += 1
		r = vm.step()
		dbg.on_step(r, vm)
		if stop_when.is_valid() and stop_when.call(r):
			return r
		if r.kind == &"command":
			var o: CommandOutcome = world.apply_command(r.command)
			dbg.on_outcome(r.command, o, world)
			vm.resume(o)
		elif r.kind == &"finished" or r.kind == &"faulted":
			return r
	return r


func _kinds(trace: Array) -> Array:
	var out: Array = []
	for e: TraceEntry in trace:
		out.append([String(e.kind), e.node_id, e.visible_index])
	return out


# ---------------------------------------------------------------------------------------------
## @test-id DBG-T01
func test_trace_kinds_and_order() -> void:
	# if = n1, sense_blocked = n2, turn_left = n3
	var w := ScriptedWorld.new()
	w.sense_script = [true]
	var parts: Array = _run_instant(w, _pm([P.if_(P.blocked(), [P.left()])]))
	var dbg: ExecutionDebugger = parts[1]
	var trace: Array[TraceEntry] = dbg.get_trace()
	assert_array(_kinds(trace)).is_equal([["sense", "n2", 1], ["enter", "n1", 1], ["command", "n3", 2]])
	assert_bool(trace[0].sense_value).is_true()
	assert_str(trace[0].statement_id).is_equal("n1")
	assert_str(String(trace[1].branch)).is_equal("then")
	assert_str(String(trace[2].outcome)).is_equal("ok")
	assert_array([trace[0].seq, trace[1].seq, trace[2].seq]).is_equal([1, 2, 3])
	# 보고서에도 같은 기록(RunReport.trace — CE §6.11)
	var rep: RunReport = (parts[0] as ExecutionController).get_last_report()
	assert_array(_kinds(rep.trace)).is_equal(_kinds(trace))


## @test-id DBG-T02
func test_trace_cap() -> void:
	# 명령 1500(wait) + 감지 1500(sense_item) — 그 밖 문장·머리 기록도 쌓여 2000을 넘는다
	var w := ScriptedWorld.new()
	var prog := _pm([P.repeat(15, [P.repeat(10, [P.repeat(10, [P.if_(P.item(), []), P.wait()])])])])
	var lim := ExecutionLimits.new()
	lim.max_commands = 2000
	lim.max_steps = 20000
	var vm := ProgramInterpreter.new(_registry())
	assert_bool(vm.start(prog, w, lim).ok).is_true()
	var dbg := ExecutionDebugger.new()
	dbg.begin_run(1, prog, _registry())
	dbg.bind_world(w)
	var last: StepResult = _drive(vm, dbg, w)
	assert_str(String(last.kind)).is_equal("finished")
	assert_int(w.count(&"apply_command")).is_equal(1500)
	assert_int(w.count(&"sense")).is_equal(1500)
	var trace: Array[TraceEntry] = dbg.get_trace()
	assert_int(trace.size()).is_equal(2000)
	assert_bool(dbg.is_trace_truncated()).is_true()
	assert_int(trace[0].seq).is_greater(1)                        # 앞에서부터 버렸다
	assert_int(trace[1999].seq - trace[0].seq).is_equal(1999)
	# 블록별 횟수는 상한과 무관하게 전부(if = n4, sense = n5, wait = n6)
	var counts: Dictionary = dbg.get_block_run_counts()
	assert_int(int(counts["n6"]["count"])).is_equal(1500)
	assert_int(int(counts["n4"]["count"])).is_equal(1500)


## @test-id DBG-T03
func test_block_run_counts() -> void:
	# repeat = n1, move = n2. 보이는 단계: 머리1(1) move(2) 머리2(3) move(4) 머리3(5) move(6) 머리4·끝(7)
	var parts: Array = _run_instant(ScriptedWorld.new(), _pm([P.repeat(3, [P.move(1)])]))
	var counts: Dictionary = (parts[1] as ExecutionDebugger).get_block_run_counts()
	assert_dict(counts["n2"]).is_equal({"count": 3, "last_visible_index": 6})
	assert_dict(counts["n1"]).is_equal({"count": 1, "last_visible_index": 7})


## @test-id DBG-T04
func test_condition_explanation_tree() -> void:
	# if = n1, logic_and = n2, sense_blocked = n3, sense_item = n4
	var w := ScriptedWorld.new()
	w.sense_script = [false, true]
	w.reason_script = [&"clear", &"item_here"]
	var parts: Array = _run_instant(w, _pm([P.if_(P.and_(P.blocked(), P.item()), [P.left()])]))
	var ce: ConditionExplanation = (parts[1] as ExecutionDebugger).get_condition_explanation("n1")
	assert_object(ce).is_not_null()
	assert_str(ce.statement_id).is_equal("n1")
	assert_bool(ce.value).is_false()
	assert_str(String(ce.branch)).is_equal("none")
	assert_int(ce.nodes.size()).is_equal(3)
	var root: Dictionary = ce.nodes[0]
	assert_array([root["node_id"], String(root["block_id"]), root["value"], root["reason_key"]]).is_equal(
			["n2", "logic_and", false, "core.debug.logic.and"])
	assert_dict(root["args"]).is_equal({"l": false, "r": true})
	assert_array([ce.nodes[1]["node_id"], ce.nodes[1]["value"], ce.nodes[1]["reason_key"]]).is_equal(
			["n3", false, "core.debug.sense.blocked.clear"])
	assert_array([ce.nodes[2]["node_id"], ce.nodes[2]["value"], ce.nodes[2]["reason_key"]]).is_equal(
			["n4", true, "core.debug.sense.item.item_here"])
	assert_int(int((ce.nodes[1]["args"] as Dictionary)["tick"])).is_equal(0)
	assert_int((parts[0] as ExecutionController).get_last_report().commands_executed).is_equal(0)


## @test-id DBG-T05
func test_step_info_contents() -> void:
	# main: set_var(n1, 숫자 n2) · call f1(n3) / f1: define(n4) [repeat(3)(n5) [move(n6)]] — 함수 안 반복 2번째, v1 = 3
	var w := ScriptedWorld.new()
	w.actor = {"cell": Vector2i(2, 1), "h": 0, "facing": "E", "inventory": {"gem": 1}, "resources": {"fuel": 3}}
	var prog := _pm([P.set_var("v1", 3), P.call_fn("f1")], [P.define("f1", [P.repeat(3, [P.move(1)])])],
			[{"variable_id": "v1", "initial": 0}])
	var vm := ProgramInterpreter.new(_registry())
	assert_bool(vm.start(prog, w, ExecutionLimits.core_defaults()).ok).is_true()
	var dbg := ExecutionDebugger.new()
	dbg.begin_run(4, prog, _registry())
	dbg.bind_world(w)
	var infos: Array[StepInfo] = []
	dbg.step_info_changed.connect(func(i: StepInfo) -> void: infos.append(i))
	var head2: Callable = func(r: StepResult) -> bool: return r.phase == &"loop_head" and r.iteration == 2
	var at: StepResult = _drive(vm, dbg, w, head2)
	assert_str(at.node_id).is_equal("n5")
	var info: StepInfo = dbg.get_step_info()
	assert_str(info.statement_id).is_equal("n5")
	assert_str(String(info.block_id)).is_equal("repeat_times")
	assert_array([info.iteration, info.iteration_total]).is_equal([2, 3])           # "3번 중 2번째"
	assert_array(Array(info.call_stack)).is_equal(["main", "f1"])
	assert_dict(info.variables).is_equal({"v1": 3})
	assert_that(info.actor.get("cell")).is_equal(Vector2i(2, 1))
	assert_dict(info.actor["resources"]).is_equal({"fuel": 3})
	assert_int(info.tick).is_equal(1)                                              # 명령 1개(move)가 지난 뒤
	assert_int(info.visible_index).is_equal(5)                                     # set·call·머리1·move·머리2
	assert_int(info.last_events.size()).is_equal(1)                                # 방금 일어난 일 = move의 이벤트
	assert_object(info.last_warning).is_null()
	assert_int(infos.size()).is_greater(0)
	assert_str(infos.back().statement_id).is_equal("n5")
	# 명령 단계면 단위 k/n과 감싼 반복의 진행이 함께
	var is_command: Callable = func(r: StepResult) -> bool: return r.kind == &"command"
	_drive(vm, dbg, w, is_command)
	var cmd_info: StepInfo = dbg.get_step_info()
	assert_array([cmd_info.statement_id, cmd_info.unit_index, cmd_info.unit_count, cmd_info.iteration]).is_equal(["n6", 1, 1, 2])


## @test-id DBG-T06
func test_every_code_has_messages() -> void:
	var msgs: Dictionary = _catalogs()
	var dbg := ExecutionDebugger.new()
	var missing: Array = []
	var explanations: Array[FailureExplanation] = []
	for code: StringName in FailureCodes.ALL:
		explanations.append(dbg.explain(FailureInfo.make(code)))
	# 변형 키(DATA_MODEL §10.6 메시지 키 규칙)
	var variants: Array = [["fell_void", "core.fail.fell_void.conveyor"], ["fell_void", "core.fail.fell_void.vanish"],
			["value_out_of_range", "core.fail.value_out_of_range.input"], ["step_limit", "core.fail.forever_limit"],
			["command_limit", "core.fail.forever_limit"], ["time_limit", "core.fail.forever_limit"]]
	for gt: StringName in StageEvaluator.KNOWN_GOAL_TYPES:
		variants.append(["goals_not_met", "core.fail.goals_not_met." + String(gt)])
	for reason: String in ["wall", "obstacle", "npc", "door_closed", "height"]:
		variants.append(["blocked", "core.warn.blocked." + reason])
	for reason: String in ["nothing_here", "already_on", "already_open", "not_usable", "needs_key", "needs_switch"]:
		variants.append(["interacted_nothing", "core.warn.interacted_nothing." + reason])
	for needs: String in ["needs_key", "needs_switch"]:
		variants.append(["door_locked", "core.warn.door_locked." + needs])
	for v: Array in variants:
		var f: FailureInfo = FailureInfo.make(StringName(v[0]))
		f.message_key = v[1]
		explanations.append(dbg.explain(f))
	for code: StringName in ValidationCodes.all():
		explanations.append(dbg.explain_validation(ValidationIssue.make(code)))
	var checked: int = 0
	for e: FailureExplanation in explanations:
		var keys: Array[String] = [e.message_key]
		if e.terminal or not e.cheer_key.is_empty():
			keys.append(e.cheer_key)
		if FailureCodes.is_terminal(e.code):
			keys.append(e.tip_key)                                   # 종료 실패는 tip이 반드시 있다
		elif not e.tip_key.is_empty():
			keys.append(e.tip_key)
		for k: String in keys:
			for loc: String in ["ko", "en"]:
				checked += 1
				if k.is_empty() or not (msgs[loc] as Dictionary).has(k):
					missing.append("%s %s(%s)" % [loc, k, e.code])
	assert_int(explanations.size()).is_equal(16 + 26 + 34)
	assert_array(missing).override_failure_message("누락: %s" % ", ".join(PackedStringArray(missing))).is_empty()
	assert_int(checked).is_greater(300)


## @test-id DBG-T09
func test_clear_on_new_generation() -> void:
	var w := ScriptedWorld.new()
	var moved := CommandOutcome.new()
	var ev := SimulationEvent.new()
	ev.type = SimulationEventTypes.ACTOR_MOVED
	ev.data = {"from": Vector2i(0, 0), "to": Vector2i(1, 0)}
	moved.events.append(ev)
	w.outcome_script = [moved]
	var debugger := ExecutionDebugger.new()
	var clock := FakeClock.new()
	var ctrl := ExecutionController.new(_registry(), CommandDispatcher.new(InstantPresenter.new()), debugger, clock)
	ctrl.prepare(_pm([P.move(1), P.left()]), w, null, null)
	ctrl.run()
	clock.advance(16)
	ctrl.tick(0.016)
	assert_str(ExecutionController.State.keys()[ctrl.get_state()]).is_equal("SUCCEEDED")
	assert_int(debugger.get_trace().size()).is_equal(2)
	assert_dict(debugger.get_block_run_counts()).is_not_empty()
	assert_array(debugger.get_path_cells()).is_equal([Vector2i(1, 0)])
	ctrl.reset()
	assert_array(debugger.get_trace()).is_empty()
	assert_bool(debugger.is_trace_truncated()).is_false()
	assert_dict(debugger.get_block_run_counts()).is_empty()
	assert_array(debugger.get_path_cells()).is_empty()
	assert_object(debugger.get_condition_explanation("n1")).is_null()
	assert_str(debugger.get_step_info().statement_id).is_equal("")
	# 새 실행(begin_run)도 이전 기록을 이어 쓰지 않는다 — 번호가 1부터
	ctrl.run()
	clock.advance(16)
	ctrl.tick(0.016)
	var trace: Array[TraceEntry] = debugger.get_trace()
	assert_int(trace.size()).is_equal(2)
	assert_array([trace[0].seq, trace[0].visible_index]).is_equal([1, 1])
	assert_int(int(debugger.get_block_run_counts()["n1"]["count"])).is_equal(1)


## 계획 ID 없음 — 디버거가 만들 수 있는 조건 설명 키(core.debug.*)와 편집기 거절·팔레트 이유 키(CE §3.4·§2.6)가 ko·en에 있다
func test_debug_and_editor_keys_exist_in_catalogs() -> void:
	var msgs: Dictionary = _catalogs()
	var keys: Array[String] = []
	for r: String in ["edge", "wall", "void", "water", "obstacle", "npc", "door_closed", "height", "other", "clear",
			"void.cloud", "clear.cloud"]:
		keys.append("core.debug.sense.blocked." + r)
	for k: String in ["sense.item.item_here", "sense.item.no_item", "sense.goal.on_goal", "sense.goal.goals_met",
			"sense.goal.not_goal", "compare.less", "compare.equal", "compare.greater", "op.add", "op.subtract", "op.multiply",
			"logic.and", "logic.or", "logic.not", "value.variable", "value.number", "loop.times", "loop.until.continue",
			"loop.until.exit", "loop.forever"]:
		keys.append("core.debug." + k)
	# DT-1~8 이유 10개 + P3-A CR-A4(DropTarget.reason_code에 function_limit·bad_slot도 나온다)
	for code: String in ["wrong_context", "type_mismatch", "too_deep", "too_many_nodes", "block_limit", "max_blocks",
			"into_itself", "recursive_call", "locked", "edit_locked", "function_limit", "bad_slot"]:
		keys.append("core.editor.drop." + code)
	for reason: String in ["block_limit", "max_blocks", "need_function", "need_variable", "function_limit", "variable_limit",
			"locked_tutorial"]:
		keys.append("core.editor.palette." + reason)
	var missing: Array = []
	for k: String in keys:
		for loc: String in ["ko", "en"]:
			if not (msgs[loc] as Dictionary).has(k):
				missing.append(loc + " " + k)
	assert_array(missing).is_empty()
	# 조건 설명 노드가 실제로 만드는 키도 같은 목록 안(전체 키 형식 — core.debug. 접두)
	var w := ScriptedWorld.new()
	w.sense_script = [true, false, true]
	w.reason_script = [&"height", &"no_item", &"goals_met"]
	var parts: Array = _run_instant(w, _pm([P.if_(P.or_(P.blocked(), P.not_(P.item())), []),
			P.if_(P.less(P.add(1, 2), 5), []), P.if_(P.goal(), [])]))
	var dbg: ExecutionDebugger = parts[1]
	var made: Array = []
	for sid: String in ["n1", "n6", "n12"]:
		var ce: ConditionExplanation = dbg.get_condition_explanation(sid)
		assert_object(ce).override_failure_message(sid).is_not_null()
		for node: Dictionary in ce.nodes:
			made.append(node["reason_key"])
	assert_array(made).contains(["core.debug.sense.blocked.height", "core.debug.logic.not", "core.debug.sense.item.no_item",
			"core.debug.compare.less", "core.debug.op.add", "core.debug.value.number", "core.debug.sense.goal.goals_met"])
	for k: Variant in made:
		assert_bool(keys.has(String(k))).override_failure_message(str(k)).is_true()
