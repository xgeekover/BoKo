extends GdUnitTestSuite
## "다음에 실행할 블록" 알아보기(P8-E ② — UI_UX_SPEC §6.4, 계획 ID 없음): ProgramInterpreter.peek_next_statement_id ·
## ExecutionController.get_next_statement_id, 그리고 "부른 블록" StepInfo.callers(⑤ — §6.2).
## 규칙: ① 답이 있으면 **실제 다음 보이는 단계의 문장과 언제나 같다**(틀린 안내 0) ② 답이 없는 것은 프로그램 끝 · 명령 결과 대기 · 한도에 걸릴 때뿐
## ③ 읽기만 한다 — 보고 돌린 실행과 안 보고 돌린 실행의 단계 결과·명령열·단계 수·변수·월드 호출이 모두 같다.
## 손으로 쓴 꼴(반복·조건·함수 안 함수·변수) + 무작위 프로그램 400개(씨앗 고정) + 실제 월드 모든 스테이지의 기준 해답 전부(실제 BoardSimulation).
## 대역: ScriptedWorld(감지·명령 결과 대본, 호출 기록). 실제 스테이지 시험은 대역 0(ResModuleSource · HeadlessRunner와 같은 InstantPresenter · VirtualClock).

const P := preload("res://tests/support/program_builder.gd")
const Kit := preload("res://tests/module/module_test_kit.gd")
const MODULE_ROOT: String = "res://modules"
const RANDOM_PROGRAMS: int = 400

var _reg: BlockRegistry = null


func _registry() -> BlockRegistry:
	if _reg == null:
		_reg = Kit.blocks()
	return _reg


func _pm(main: Array, functions: Array = [], variables: Array = []) -> ProgramModel:
	var pm: ProgramModel = P.program(P.main(main, functions, variables))
	assert_object(pm).is_not_null()
	return pm


func _world(rng_seed: int = 0) -> ScriptedWorld:
	var w := ScriptedWorld.new()
	if rng_seed != 0:
		var rng := RandomNumberGenerator.new()
		rng.seed = rng_seed
		for i: int in range(200):
			w.sense_script.append(rng.randi() % 2 == 0)
			var o := CommandOutcome.new()
			o.status = &"blocked" if rng.randi() % 4 == 0 else &"ok"
			w.outcome_script.append(o)
	return w


## 끝까지 돈다. look = 단계 사이마다 다음을 세 번 본다. 돌려주는 값: 단계 결과 서명 · 틀린 답 · 답 수 · 끝 뒤에 남은 답
func _drive(program: ProgramModel, world: ScriptedWorld, look: bool, limits: ExecutionLimits = null) -> Dictionary:
	var vm := ProgramInterpreter.new(_registry())
	var started: Result = vm.start(program, world, limits if limits != null else ExecutionLimits.core_defaults())
	assert_bool(started.ok).override_failure_message(str(started.to_dict())).is_true()
	var trail: Array = []
	var wrong: Array = []
	var marks: int = 0
	var missed: Array = []                       # 답이 없었는데 보이는 단계가 왔다
	var predicted: String = ""
	var waiting_peeks: int = 0
	var guard: int = 0
	if look:
		predicted = vm.peek_next_statement_id()
	while guard < 60000:
		guard += 1
		var r: StepResult = vm.step()
		trail.append([String(r.kind), r.node_id, String(r.phase), r.statement_id, r.value, String(r.branch), r.iteration, r.iteration_total,
				",".join(r.call_stack), String(r.failure.code) if r.failure != null else ""])
		if look and r.visible:
			if predicted.is_empty():
				missed.append([guard, r.statement_id])
			elif predicted != r.statement_id:
				wrong.append([guard, predicted, r.statement_id])
			else:
				marks += 1
		if r.kind == &"finished" or r.kind == &"faulted":
			if look and r.kind == &"finished" and not predicted.is_empty():
				wrong.append([guard, predicted, "(finished)"])
			if look and r.kind == &"faulted" and not predicted.is_empty() and r.failure.node_id != predicted:
				wrong.append([guard, predicted, "fault at " + r.failure.node_id])      # 답이 있었으면 실패도 그 블록에서 난다(무한 반복 · 입력 범위)
			break
		if r.kind == &"command":
			if look and not vm.peek_next_statement_id().is_empty():
				waiting_peeks += 1                     # 명령 결과를 모르는 동안에는 답이 없어야 한다
			vm.resume(world.apply_command(r.command))
		if look:
			for i: int in range(3):
				predicted = vm.peek_next_statement_id()
	var last: Array = trail.back()
	return {"log": trail, "wrong": wrong, "missed": missed, "marks": marks, "waiting": waiting_peeks, "steps": vm.get_steps_executed(),
			"commands": vm.get_commands_executed(), "vars": vm.get_variables(), "last": last, "predicted_at_end": predicted,
			"calls": world.calls.map(func(c: Dictionary) -> String: return String(c["method"])), "after": vm.peek_next_statement_id()}


## 같은 프로그램 · 같은 대본으로 보고/안 보고 — 같은 실행인가 + 답이 맞는가
func _check(program: ProgramModel, rng_seed: int, where: String, limits: ExecutionLimits = null) -> Dictionary:
	var plain: Dictionary = _drive(program, _world(rng_seed), false, limits)
	var looked: Dictionary = _drive(program, _world(rng_seed), true, limits)
	for k: String in ["log", "steps", "commands", "vars", "calls"]:
		assert_bool(plain[k] == looked[k]).override_failure_message("%s: %s changed by looking ahead" % [where, k]).is_true()
	assert_array(looked["wrong"]).override_failure_message("%s: wrong next %s" % [where, str(looked["wrong"])]).is_empty()
	assert_array(looked["missed"]).override_failure_message("%s: no answer before a visible step %s" % [where, str(looked["missed"])]).is_empty()
	assert_int(int(looked["waiting"])).override_failure_message("%s: answered while a command was pending" % where).is_equal(0)
	assert_str(String(looked["after"])).override_failure_message("%s: an answer after the end" % where).is_empty()
	return looked


func test_next_is_right_for_loops_branches_functions_and_variables() -> void:
	var cases: Dictionary = {
		"units": [[P.move(3), P.left()], [], []],
		"nested loops": [[P.repeat(2, [P.repeat(2, [P.move(1)]), P.left()]), P.right()], [], []],
		"empty loop body": [[P.repeat(3, []), P.jump()], [], []],
		"if skipped": [[P.if_(P.blocked(), [P.left()]), P.move(1)], [], []],
		"if else": [[P.repeat(4, [P.if_else(P.and_(P.blocked(), P.not_(P.item())), [P.left()], [P.right(), P.wait()])])], [], []],
		"until": [[P.until(P.blocked(), [P.move(1)]), P.jump()], [], []],
		"calls": [[P.call_fn("f1"), P.repeat(2, [P.call_fn("f2")]), P.call_fn("f1")],
				[P.define("f1", [P.move(1), P.left()]), P.define("f2", [P.call_fn("f1"), P.jump(), P.call_fn("f1")])], []],
		"empty function": [[P.call_fn("f1"), P.move(1)], [P.define("f1", [])], []],
		"variable steps": [[P.set_var("v1", 2), P.repeat(P.var_("v1"), [P.move(P.add(P.var_("v1"), 1)), P.change_var("v1", 1)]),
				P.until(P.greater(P.var_("v1"), P.mul(2, 3)), [P.change_var("v1", 1)])], [], ["v1"]],
	}
	for name: String in cases.keys():
		var c: Array = cases[name]
		for s: int in [0, 11, 12, 13]:
			var r: Dictionary = _check(_pm(c[0], c[1], c[2]), s, "%s/%d" % [name, s])
			assert_int(int(r["marks"])).override_failure_message(name).is_greater(0)


## 조건 블록이 다음이면 그 문장까지만 답한다 — 어느 쪽 몸통인지는 판단한 뒤에야 안다(감지를 부르지 않는다)
func test_next_stops_at_the_condition_and_does_not_sense() -> void:
	var w := ScriptedWorld.new()
	w.sense_script = [true, false]
	var vm := ProgramInterpreter.new(_registry())
	# move = n1, if_else = n2, blocked = n3, then left = n4, else right = n5, until = n6
	assert_bool(vm.start(_pm([P.move(1), P.if_else(P.blocked(), [P.left()], [P.right()]), P.until(P.blocked(), [P.move(1)])]), w,
			ExecutionLimits.core_defaults()).ok).is_true()
	assert_str(vm.peek_next_statement_id()).is_equal("n1")
	vm.resume(w.apply_command(vm.step().command))
	assert_str(vm.peek_next_statement_id()).is_equal("n2")
	assert_int(w.count(&"sense")).is_equal(0)
	assert_str(String(vm.step().phase)).is_equal("expr")          # 감지만 계산 — 아직 어느 쪽인지 고르기 전
	assert_str(vm.peek_next_statement_id()).is_equal("n2")
	vm.step()
	assert_str(vm.peek_next_statement_id()).is_equal("n4")
	assert_int(w.count(&"sense")).is_equal(1)
	assert_int(w.count(&"state_key")).is_equal(0)


## 막힌 명령은 남은 칸 수를 버린다 — 결과가 온 뒤에만 답하고, 그 답은 다음 문장이다
func test_blocked_command_moves_next_to_the_following_block() -> void:
	var w := ScriptedWorld.new()
	var blocked := CommandOutcome.new()
	blocked.status = &"blocked"
	w.outcome_script = [CommandOutcome.new(), blocked]
	w.outcome_script[0].status = &"ok"
	var vm := ProgramInterpreter.new(_registry())
	assert_bool(vm.start(_pm([P.move(5), P.left()]), w, ExecutionLimits.core_defaults()).ok).is_true()
	var c: Command = vm.step().command
	assert_str(vm.peek_next_statement_id()).is_empty()
	vm.resume(w.apply_command(c))
	assert_str(vm.peek_next_statement_id()).is_equal("n1")        # 같은 블록의 다음 칸
	c = vm.step().command
	assert_str(vm.peek_next_statement_id()).is_empty()
	vm.resume(w.apply_command(c))
	assert_str(vm.peek_next_statement_id()).is_equal("n2")


## 한도에 걸릴 다음은 답하지 않는다: 답이 "" ⇔ 그다음이 한도 실패(또는 끝)
func test_no_answer_when_a_limit_stops_the_run_first() -> void:
	var prog: ProgramModel = _pm([P.set_var("v1", P.add(1, 2)), P.if_(P.less(P.var_("v1"), 5), [P.move(3)]), P.left()], [], ["v1"])
	var full: Dictionary = _drive(prog, _world(), true)
	var total: int = int(full["steps"])
	var hits: int = 0
	for max_steps: int in range(1, total + 1):
		for max_commands: int in [1, 2, 100]:
			var lim := ExecutionLimits.new()
			lim.max_steps = max_steps
			lim.max_commands = max_commands
			var r: Dictionary = _drive(prog, _world(), true, lim)
			assert_array(r["wrong"]).override_failure_message("steps %d commands %d: %s" % [max_steps, max_commands, str(r["wrong"])]).is_empty()
			assert_array(r["missed"]).override_failure_message("steps %d commands %d: %s" % [max_steps, max_commands, str(r["missed"])]).is_empty()
			if String((r["last"] as Array)[0]) == "faulted":
				hits += 1
				assert_str(String(r["predicted_at_end"])).override_failure_message("steps %d commands %d" % [max_steps, max_commands]).is_empty()
	assert_int(hits).is_greater(20)


# ------------------------------------------------------------------ 무작위 프로그램

func _random_bool_expr(rng: RandomNumberGenerator, depth: int) -> Dictionary:
	match rng.randi() % (6 if depth > 0 else 3):
		0:
			return P.blocked()
		1:
			return P.item()
		2:
			return P.less(P.var_("v1"), rng.randi_range(-2, 6))
		3:
			return P.not_(_random_bool_expr(rng, depth - 1))
		4:
			return P.and_(_random_bool_expr(rng, depth - 1), _random_bool_expr(rng, depth - 1))
	return P.greater(P.add(P.var_("v1"), 1), rng.randi_range(0, 5))


func _random_list(rng: RandomNumberGenerator, depth: int, functions: Array) -> Array:
	var out: Array = []
	for i: int in range(rng.randi_range(0 if depth < 3 else 1, 4)):
		var pick: int = rng.randi() % (11 if depth > 0 else 6)
		match pick:
			0, 1:
				out.append(P.move(rng.randi_range(1, 3)))
			2:
				out.append(P.left())
			3:
				out.append(P.change_var("v1", rng.randi_range(-1, 2)))
			4:
				out.append(P.set_var("v1", P.add(P.var_("v1"), 1)))
			5:
				if functions.is_empty():
					out.append(P.jump())
				else:
					out.append(P.call_fn(String(functions[rng.randi() % functions.size()])))
			6:
				out.append(P.repeat(rng.randi_range(1, 3), _random_list(rng, depth - 1, functions)))
			7:
				out.append(P.if_(_random_bool_expr(rng, 2), _random_list(rng, depth - 1, functions)))
			8:
				out.append(P.if_else(_random_bool_expr(rng, 2), _random_list(rng, depth - 1, functions), _random_list(rng, depth - 1, functions)))
			9:
				out.append(P.until(_random_bool_expr(rng, 1), _random_list(rng, depth - 1, functions)))
			10:
				out.append(P.repeat(P.add(1, 1), _random_list(rng, depth - 1, functions)))
	return out


func test_random_programs_look_ahead_is_right_and_free_of_side_effects() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261222
	var marks: int = 0
	var kinds: Dictionary = {}
	for i: int in range(RANDOM_PROGRAMS):
		var fns: Array = [P.define("f1", _random_list(rng, 1, [])), P.define("f2", _random_list(rng, 1, ["f1"])),
				P.define("f3", _random_list(rng, 1, ["f1", "f2"]))]
		var prog: ProgramModel = _pm(_random_list(rng, 3, ["f1", "f2", "f3"]), fns, ["v1"])
		var lim := ExecutionLimits.new()
		lim.max_steps = 400
		lim.max_commands = 120
		var r: Dictionary = _check(prog, i + 1, "random %d" % i, lim)
		marks += int(r["marks"])
		var last: Array = r["last"]
		var kind: String = String(last[0]) + (":" + String(last[9]) if not String(last[9]).is_empty() else "")
		kinds[kind] = int(kinds.get(kind, 0)) + 1
	print("NEXT_STEP_RANDOM programs=%d answers=%d wrong=0 ends=%s" % [RANDOM_PROGRAMS, marks, str(kinds)])
	assert_int(marks).is_greater(5000)
	assert_int(int(kinds.get("finished", 0))).is_greater(50)
	assert_int(kinds.size()).override_failure_message(str(kinds)).is_greater(2)          # 끝 · 한도 · 무한 반복이 다 나왔다


# ------------------------------------------------------------------ 실제 월드 — 모든 스테이지의 기준 해답(실제 보드)

## 한 단계 모드로 끝까지. look = 멈출 때마다 다음을 세 번 본다 → [report 사전, 답 수, 틀린 것]
func _step_through(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits, look: bool) -> Array:
	var world: ProgramWorldPort = BoardSimulation.from_stage(stage, Kit.mechanics()).value
	var clock := VirtualClock.new()
	var ctrl := ExecutionController.new(_registry(), CommandDispatcher.new(InstantPresenter.new(clock)), ExecutionDebugger.new(), clock)
	var options := RunOptions.new()
	var ev: Variant = stage.goals.get("evaluate", null)
	if typeof(ev) == TYPE_STRING and not (ev as String).is_empty():
		options.goal_evaluate = StringName(ev)
	var palette: PaletteSpec = PaletteSpec.from_dict(stage.palette).value
	assert_bool(ProgramValidator.has_errors(ctrl.prepare(program, world, limits, palette, options))).is_false()
	var entered: Array[String] = []
	ctrl.node_entered.connect(func(id: String, _g: int) -> void: entered.append(id))
	var wrong: Array = []
	var answers: int = 0
	var guard: int = 0
	assert_str(ctrl.get_next_statement_id()).is_empty()              # 시작 전 = 답 없음
	while guard < 20000:
		guard += 1
		var predicted: String = ""
		if look:
			for i: int in range(3):
				predicted = ctrl.get_next_statement_id()
		var paused: bool = ctrl.get_state() == ExecutionController.State.PAUSED
		var before: int = entered.size()
		ctrl.step()
		var inner: int = 0
		while [ExecutionController.State.STEPPING, ExecutionController.State.WAITING_PRESENTATION].has(ctrl.get_state()) and inner < 1000:
			inner += 1
			clock.advance(100)
			ctrl.tick(0.016)
		if look and paused:
			var got: String = entered[before] if entered.size() > before else ""
			if got.is_empty() and ctrl.get_last_report() != null and ctrl.get_last_report().failure != null \
					and ctrl.get_last_report().failure.code == FailureCodes.ENDLESS_LOOP:
				got = ctrl.get_last_report().failure.node_id           # 그 반복 머리에서 "끝없이 되풀이"로 끝남 — 다음 블록은 맞았다
			if predicted != got:
				wrong.append([before, predicted, got])
			elif not got.is_empty():
				answers += 1
		if ctrl.get_state() != ExecutionController.State.PAUSED:
			break
	if look:
		assert_str(ctrl.get_next_statement_id()).is_empty()          # 끝난 뒤 = 답 없음
	return [ctrl.get_last_report().to_dict(), answers, wrong]


func test_every_stage_solution_steps_the_same_with_and_without_looking() -> void:
	var b: BlockRegistry = _registry()
	var m: MechanicRegistry = Kit.mechanics()
	var worlds := WorldRegistry.new()
	var validator := ModuleValidator.new(b, m, Kit.asset_keys(), Kit.catalogs(), Kit.script_rules(), null, null, null)
	var sources: Array[ModuleSourcePort] = [ResModuleSource.new(MODULE_ROOT)]
	ModuleService.new(sources, validator, worlds, null, null, null, null, ModuleServiceOptions.new()).discover_all()
	var stages: int = 0
	var solutions: int = 0
	var answers: int = 0
	var steps: int = 0
	for w: RegisteredWorld in worlds.list_worlds():
		for st: StageDefinition in worlds.list_stages(w.module_id):
			stages += 1
			for sol: Dictionary in st.reference_solutions():
				var raw: Variant = sol.get("program", null)
				assert_int(typeof(raw)).override_failure_message("%s: no program" % st.stage_id).is_equal(TYPE_DICTIONARY)
				var program: ProgramModel = ProgramModel.from_dict(raw).value
				var lim: ExecutionLimits = ExecutionLimits.merge(ExecutionLimits.core_defaults(), st.execution_limits).value
				lim.frame_time_cap_ms = 0.0
				var plain: Array = _step_through(st, program, lim, false)
				var looked: Array = _step_through(st, program, lim, true)
				solutions += 1
				answers += int(looked[1])
				steps += int((looked[0] as Dictionary)["steps_executed"])
				assert_array(looked[2]).override_failure_message("%s: wrong next %s" % [st.stage_id, str(looked[2])]).is_empty()
				assert_bool(JSON.stringify(plain[0], "", true, true) == JSON.stringify(looked[0], "", true, true)) \
						.override_failure_message("%s: the report changed by looking ahead" % st.stage_id).is_true()
	print("NEXT_STEP_STAGES stages=%d solutions=%d vm_steps=%d answers=%d wrong=0 reports_equal=%d" % [stages, solutions, steps, answers, solutions])
	assert_int(stages).is_greater(40)
	assert_int(solutions).is_greater_equal(stages)
	assert_int(answers).is_greater(300)


# ------------------------------------------------------------------ ⑤ 부른 블록(StepInfo.callers)

## 보이는 단계마다 [문장, callers] — 컨트롤러 없이 VM + 디버거
func _caller_log(program: ProgramModel) -> Array:
	var w := ScriptedWorld.new()
	var vm := ProgramInterpreter.new(_registry())
	assert_bool(vm.start(program, w, ExecutionLimits.core_defaults()).ok).is_true()
	var dbg := ExecutionDebugger.new()
	dbg.begin_run(1, program, _registry())
	dbg.bind_world(w)
	var out: Array = []
	for i: int in range(2000):
		var r: StepResult = vm.step()
		dbg.on_step(r, vm)
		if r.visible:
			var info: StepInfo = dbg.get_step_info()
			assert_int(info.callers.size()).is_equal(info.call_stack.size() - 1)
			out.append([r.statement_id, Array(info.callers)])
		if r.kind == &"command":
			vm.resume(w.apply_command(r.command))
		elif r.kind != &"advanced":
			break
	return out


func test_callers_name_the_calling_blocks_in_nested_and_repeated_calls() -> void:
	# main: repeat(2) n1 [call f2 = n2] · call f1 = n3 · call f1 = n4 / f1: define n5 [left n6] / f2: define n7 [call f1 = n8, right n9]
	var trail: Array = _caller_log(_pm([P.repeat(2, [P.call_fn("f2")]), P.call_fn("f1"), P.call_fn("f1")],
			[P.define("f1", [P.left()]), P.define("f2", [P.call_fn("f1"), P.right()])]))
	var once: Array = [["n1", []], ["n2", ["n2"]], ["n8", ["n2", "n8"]], ["n6", ["n2", "n8"]], ["n9", ["n2"]]]
	assert_array(trail).is_equal(once + once + [["n1", []], ["n3", ["n3"]], ["n6", ["n3"]], ["n4", ["n4"]], ["n6", ["n4"]]])


## 함수에서 나온 뒤 첫 단계가 조건 계산(식)이어도 남지 않는다 · 앞서 내준 StepInfo의 값은 바뀌지 않는다
func test_callers_end_when_the_function_ends() -> void:
	var w := ScriptedWorld.new()
	var prog: ProgramModel = _pm([P.call_fn("f1"), P.if_(P.blocked(), [])], [P.define("f1", [P.left()])])
	var vm := ProgramInterpreter.new(_registry())
	assert_bool(vm.start(prog, w, ExecutionLimits.core_defaults()).ok).is_true()
	var dbg := ExecutionDebugger.new()
	dbg.begin_run(1, prog, _registry())
	dbg.on_step(vm.step(), vm)
	var held: StepInfo = dbg.get_step_info()
	assert_array(Array(held.callers)).is_equal(["n1"])
	var cmd: StepResult = vm.step()
	dbg.on_step(cmd, vm)
	vm.resume(w.apply_command(cmd.command))
	assert_array(Array(dbg.get_step_info().callers)).is_equal(["n1"])
	dbg.on_step(vm.step(), vm)                                      # 감지(식)
	assert_array(Array(dbg.get_step_info().callers)).is_empty()
	assert_array(Array(held.callers)).is_equal(["n1"])
	dbg.clear()
	assert_array(Array(dbg.get_step_info().callers)).is_empty()
