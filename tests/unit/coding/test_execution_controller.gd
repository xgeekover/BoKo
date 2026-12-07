extends GdUnitTestSuite
## CODING_ENGINE §13.7 ExecutionController — EC(P3-E 몫 28개: EC-T01·T05~T11·T13~T15·T20~T32·T35~T37·T39).
## 대역: ScriptedWorld(감지·명령 결과 대본) · RecordingPresenter(수동 완료) · FakeClock · MemoryLogSink(tests/support).
## 제품 대체 구현: InstantPresenter(EC-T32·EC-T23 일부). 실제 보드가 필요한 EC-T02~T04·T12·T16~T19·T33·T34·T38은 P3-G(부록 A).

const P := preload("res://tests/support/program_builder.gd")
const BLOCKS_PATH := "res://core/data/blocks/blocks.json"


## 신호 기록
class Recorder:
	extends RefCounted
	var ctrl: ExecutionController = null
	var presenter: RecordingPresenter = null
	var states: Array[String] = []
	var entered: Array = []                   # [node_id, generation]
	var started: Array = []                   # [generation, started_by]
	var concluded: Array[RunReport] = []
	var concluded_at: Array = []              # 확정 순간의 [상태 이름, present_outcome 호출 수]
	var finished: Array[RunReport] = []
	var banners: Array[int] = []

	func on_state(s: ExecutionController.State) -> void:
		states.append(ExecutionController.State.keys()[s])

	func on_entered(node_id: String, generation: int) -> void:
		entered.append([node_id, generation])

	func on_started(generation: int, started_by: StringName) -> void:
		started.append([generation, String(started_by)])

	func on_concluded(report: RunReport) -> void:
		concluded.append(report)
		concluded_at.append([ExecutionController.State.keys()[ctrl.get_state()],
				presenter.count(&"present_outcome") if presenter != null else -1])

	func on_finished(report: RunReport) -> void:
		finished.append(report)

	func on_banner(generation: int) -> void:
		banners.append(generation)


## VM 단계 수를 센다(EC-T06·T14·T21·T35 — 디버거 on_step = vm.step() 1회)
class CountingDebugger:
	extends ExecutionDebugger
	var steps: int = 0

	func on_step(result: StepResult, vm: ProgramInterpreter) -> void:
		steps += 1
		super.on_step(result, vm)


## 디스패치 중첩 깊이(EC-T32) — 완료 처리 안에서 다시 디스패치하면 2가 된다
class NestPresenter:
	extends InstantPresenter
	var depth: int = 0
	var max_depth: int = 0

	func present(events: Array[SimulationEvent], generation: int, command_seq: int) -> void:
		depth += 1
		max_depth = maxi(max_depth, depth)
		super.present(events, generation, command_seq)
		depth -= 1


class H:
	extends RefCounted
	var world: ScriptedWorld = ScriptedWorld.new()
	var clock: FakeClock = FakeClock.new()
	var rp: RecordingPresenter = null
	var presenter: CommandPresenterPort = null
	var dispatcher: CommandDispatcher = null
	var debugger: ExecutionDebugger = null
	var ctrl: ExecutionController = null
	var sink: MemoryLogSink = MemoryLogSink.new()
	var rec: Recorder = Recorder.new()


var _reg: BlockRegistry = null


func _registry() -> BlockRegistry:
	if _reg == null:
		var j := JSON.new()
		assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))).is_equal(OK)
		_reg = BlockRegistry.new(CoreInfo.core_version())
		assert_bool(_reg.register_catalog(j.data).ok).is_true()
	return _reg


func _harness(presenter: CommandPresenterPort = null, debugger: ExecutionDebugger = null) -> H:
	var h := H.new()
	if presenter == null:
		h.rp = RecordingPresenter.new()
		h.presenter = h.rp
	else:
		h.presenter = presenter
		if presenter is RecordingPresenter:
			h.rp = presenter
	h.dispatcher = CommandDispatcher.new(h.presenter)
	h.debugger = debugger if debugger != null else ExecutionDebugger.new()
	h.ctrl = ExecutionController.new(_registry(), h.dispatcher, h.debugger, h.clock)
	var sinks: Array[LogSinkPort] = [h.sink]
	h.ctrl.logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)
	h.rec.ctrl = h.ctrl
	h.rec.presenter = h.rp
	h.ctrl.state_changed.connect(h.rec.on_state)
	h.ctrl.node_entered.connect(h.rec.on_entered)
	h.ctrl.run_started.connect(h.rec.on_started)
	h.ctrl.run_concluded.connect(h.rec.on_concluded)
	h.ctrl.run_finished.connect(h.rec.on_finished)
	h.ctrl.exploration_goals_reached.connect(h.rec.on_banner)
	return h


func _pm(main: Array, functions: Array = [], variables: Array = []) -> ProgramModel:
	return P.program(P.main(main, functions, variables))


func _prepare(h: H, main: Array, variables: Array = [], limits: ExecutionLimits = null,
		options: RunOptions = null) -> Array[ValidationIssue]:
	return h.ctrl.prepare(_pm(main, [], variables), h.world, limits, null, options)


func _st(h: H) -> String:
	return ExecutionController.State.keys()[h.ctrl.get_state()]


func _var(vid: String, initial: int = 0) -> Dictionary:
	return {"variable_id": vid, "initial": initial}


func _outcome(status: StringName, code: StringName = &"") -> CommandOutcome:
	var o := CommandOutcome.new()
	o.status = status
	if status == &"failed":
		o.failure = FailureInfo.make(code if code != &"" else FailureCodes.FELL_VOID, "n1")
	elif status == &"blocked":
		o.warning = FailureInfo.make(FailureCodes.BLOCKED, "n1")
		o.warning.message_key = "core.warn.blocked.wall"
	var e := SimulationEvent.new()
	e.type = SimulationEventTypes.ACTOR_WAITED
	o.events.append(e)
	return o


func _tick(h: H, n: int = 1, advance_ms: int = 16) -> void:
	for i: int in range(n):
		h.clock.advance(advance_ms)
		h.ctrl.tick(0.016)


## 끝 상태까지: tick + (RecordingPresenter면) 대기 완료
func _to_end(h: H, guard: int = 5000) -> void:
	var ends: Array[String] = ["SUCCEEDED", "FAILED", "STOPPED", "EXPLORED", "CLOSED"]
	var n: int = 0
	while not ends.has(_st(h)) and n < guard:
		n += 1
		_tick(h)
		if h.rp != null:
			h.rp.complete_all()


func _logs(h: H, code: String) -> int:
	var n: int = 0
	for e: Dictionary in h.sink.entries:
		if StringName((e["data"] as Dictionary).get("code", &"")) == StringName(code):
			n += 1
	return n


func _cmd_names(world: ScriptedWorld) -> Array:
	var out: Array = []
	for c: Dictionary in world.calls:
		if c["method"] == &"apply_command":
			var cmd: Command = c["args"][0]
			out.append("%s%s@%s" % [cmd.command, str(cmd.args), cmd.node_id])
	return out


func _calls(rp: RecordingPresenter, method: StringName) -> Array:
	var out: Array = []
	for c: Dictionary in rp.calls:
		if c["method"] == method:
			out.append(c["args"])
	return out


# ---------------------------------------------------------------------------------------------
## @test-id EC-T01
func test_prepare_idle_board_initial() -> void:
	var h := _harness()
	var issues: Array[ValidationIssue] = _prepare(h, [P.left(), P.right()])
	assert_array(issues).is_empty()
	assert_str(_st(h)).is_equal("IDLE")
	assert_int(h.rp.count(&"sync_to")).is_equal(1)
	assert_int(h.rp.last_snapshot.tick).is_equal(0)
	assert_int(h.world.count(&"restore")).is_equal(1)
	# 실행으로 보드가 바뀐 뒤 다시 prepare → 처음 상태(이 world로 처음 prepare할 때의 스냅숏)로
	h.ctrl.run()
	_to_end(h)
	assert_str(_st(h)).is_equal("SUCCEEDED")
	assert_int(h.world.commands).is_equal(2)
	_prepare(h, [P.left(), P.right()])
	assert_str(_st(h)).is_equal("IDLE")
	assert_int(h.world.commands).is_equal(0)
	assert_int(h.rp.count(&"sync_to")).is_equal(2)
	assert_int(h.rp.last_snapshot.tick).is_equal(0)


## @test-id EC-T05
func test_run_fall_failed() -> void:
	var h := _harness()
	h.world.outcome_script = [_outcome(&"failed", FailureCodes.FELL_VOID)]
	_prepare(h, [P.move(2), P.left()])
	h.ctrl.run()
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	assert_bool(h.rp.complete_next()).is_true()
	assert_str(_st(h)).is_equal("ENDING")
	var po: Array = _calls(h.rp, &"present_outcome")
	assert_int(po.size()).is_equal(1)
	assert_bool(po[0][0]).is_false()
	assert_str(String((po[0][1] as FailureInfo).code)).is_equal("fell_void")
	assert_bool(h.rp.complete_next()).is_true()
	assert_str(_st(h)).is_equal("FAILED")
	var rep: RunReport = h.ctrl.get_last_report()
	assert_str(String(rep.ended_by)).is_equal("failed")
	assert_str(String(rep.failure.code)).is_equal("fell_void")
	assert_int(h.world.count(&"apply_command")).is_equal(1)
	assert_int(h.rec.concluded.size()).is_equal(1)
	assert_int(h.rec.finished.size()).is_equal(1)


## @test-id EC-T06
func test_waiting_presentation_halts_vm() -> void:
	var dbg := CountingDebugger.new()
	var h := _harness(null, dbg)
	_prepare(h, [P.move(1), P.left()])
	h.ctrl.run()
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	var s0: int = dbg.steps
	_tick(h, 10)
	assert_int(dbg.steps).is_equal(s0)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	assert_int(h.world.count(&"apply_command")).is_equal(1)
	h.rp.complete_next()
	assert_str(_st(h)).is_equal("RUNNING")
	_tick(h)
	assert_int(dbg.steps).is_greater(s0)
	assert_int(h.world.count(&"apply_command")).is_equal(2)


## @test-id EC-T07
func test_stop_during_presentation() -> void:
	var h := _harness()
	_prepare(h, [P.move(3)])
	h.ctrl.run()
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	var g0: int = h.ctrl.get_generation()
	var seq: int = int(h.rp.pending[0]["command_seq"])
	var syncs: int = h.rp.count(&"sync_to")
	h.ctrl.stop()
	assert_str(_st(h)).is_equal("STOPPED")
	assert_int(h.ctrl.get_generation()).is_equal(g0 + 1)
	assert_array(_calls(h.rp, &"cancel")).contains([[g0]])
	assert_int(h.rp.count(&"sync_to")).is_equal(syncs + 1)
	assert_int(h.rp.last_snapshot.tick).is_equal(h.world.commands)   # 지금(시뮬레이션) 자리
	assert_int(h.rec.finished.size()).is_equal(1)
	assert_str(String(h.rec.finished[0].ended_by)).is_equal("stopped")
	assert_object(h.rec.finished[0].failure).is_null()
	assert_int(h.rec.finished[0].generation).is_equal(g0)
	assert_int(h.rec.concluded.size()).is_equal(0)
	# 늦은 완료는 무시, 이후 tick 100번에 디스패치 0
	h.rp.presentation_completed.emit(g0, seq)
	assert_bool(h.rp.complete_next()).is_false()                     # cancel이 대기를 버렸다
	_tick(h, 100)
	assert_str(_st(h)).is_equal("STOPPED")
	assert_int(h.world.count(&"apply_command")).is_equal(1)
	assert_int(h.rp.count(&"present")).is_equal(1)


## @test-id EC-T08
func test_reset_restores_initial() -> void:
	var h := _harness()
	_prepare(h, [P.left(), P.right()])
	h.ctrl.run()
	_to_end(h)
	assert_int(h.world.commands).is_equal(2)
	assert_array(h.debugger.get_trace()).is_not_empty()
	var finished: int = h.rec.finished.size()
	h.ctrl.reset()
	assert_str(_st(h)).is_equal("IDLE")
	assert_int(h.world.commands).is_equal(0)
	assert_int(h.rp.last_snapshot.tick).is_equal(0)
	assert_array(h.debugger.get_trace()).is_empty()
	assert_dict(h.debugger.get_block_run_counts()).is_empty()
	assert_int(h.rec.finished.size()).is_equal(finished)
	assert_int(h.rec.concluded.size()).is_equal(1)


## @test-id EC-T09
func test_restart_equals_reset_run() -> void:
	var h := _harness()
	_prepare(h, [P.left(), P.move(P.var_("v1"))], [_var("v1", 0)])   # turn 뒤 칸 수 0 → value_out_of_range
	h.ctrl.run()
	_to_end(h)
	assert_str(_st(h)).is_equal("FAILED")
	var first: Array = _cmd_names(h.world)
	assert_int(first.size()).is_equal(1)
	var g1: int = h.ctrl.get_generation()
	h.world.calls.clear()
	h.ctrl.restart()
	assert_int(h.ctrl.get_generation()).is_equal(g1 + 2)
	assert_array(h.rec.started.back()).is_equal([g1 + 2, "restart"])
	_to_end(h)
	assert_str(_st(h)).is_equal("FAILED")
	assert_str(String(h.ctrl.get_last_report().started_by)).is_equal("restart")
	assert_array(_cmd_names(h.world)).is_equal(first)
	assert_str(String(h.ctrl.get_last_report().failure.code)).is_equal("value_out_of_range")


## @test-id EC-T10
func test_program_unchanged_by_controls() -> void:
	var h := _harness()
	var pm: ProgramModel = _pm([P.move(2), P.repeat(2, [P.left()])], [], [])
	var before: String = JSON.stringify(pm.to_dict(), "", true)
	h.ctrl.prepare(pm, h.world, null, null)
	h.ctrl.run()
	_tick(h)
	h.ctrl.stop()
	h.ctrl.reset()
	h.ctrl.restart()
	_to_end(h)
	h.ctrl.reset()
	assert_str(JSON.stringify(pm.to_dict(), "", true)).is_equal(before)


## @test-id EC-T11
func test_step_visible_boundaries() -> void:
	# 앞순서 ID: move=n1, if=n2, sense_blocked=n3, turn=n4
	var h := _harness()
	h.world.sense_script = [false]
	_prepare(h, [P.move(2), P.if_(P.blocked(), [P.left()])])
	var g: int
	# 1번째 Step: move 단위 1 — 표현이 끝나야 PAUSED
	h.ctrl.step()
	g = h.ctrl.get_generation()
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	h.rp.complete_next()
	assert_str(_st(h)).is_equal("PAUSED")
	assert_array(h.rec.entered).is_equal([["n1", g]])
	# 2번째 Step: move 단위 2
	h.ctrl.step()
	_tick(h)
	h.rp.complete_next()
	assert_str(_st(h)).is_equal("PAUSED")
	# 3번째 Step: if(감지 포함 — 식은 따로 멈추지 않는다)
	h.ctrl.step()
	_tick(h)
	assert_str(_st(h)).is_equal("PAUSED")
	assert_array(h.rec.entered).is_equal([["n1", g], ["n1", g], ["n2", g]])
	assert_int(h.world.count(&"apply_command")).is_equal(2)
	assert_int(h.world.count(&"sense")).is_equal(1)


## @test-id EC-T13
func test_mode_switch_mixed() -> void:
	var h := _harness()
	_prepare(h, [P.left(), P.right(), P.jump(), P.wait()])
	h.ctrl.run()
	assert_str(_st(h)).is_equal("RUNNING")
	_tick(h)
	h.rp.complete_next()
	assert_str(_st(h)).is_equal("RUNNING")
	h.ctrl.step()
	assert_str(_st(h)).is_equal("STEPPING")
	_tick(h)
	h.rp.complete_next()
	assert_str(_st(h)).is_equal("PAUSED")
	h.ctrl.run()
	assert_str(_st(h)).is_equal("RUNNING")
	_to_end(h)
	assert_str(_st(h)).is_equal("SUCCEEDED")
	assert_str(String(h.ctrl.get_last_report().mode)).is_equal("mixed")
	assert_str(String(h.ctrl.get_last_report().started_by)).is_equal("run")
	# (P3-I 단계 6 — R-β B13) 표현을 기다리는 중(WAITING)의 Step도 한 단계 사용으로 센다 → mixed
	var h2 := _harness()
	_prepare(h2, [P.left(), P.right(), P.jump()])
	h2.ctrl.run()
	_tick(h2)
	assert_str(_st(h2)).is_equal("WAITING_PRESENTATION")
	h2.ctrl.step()
	h2.rp.complete_next()
	assert_str(_st(h2)).is_equal("PAUSED")
	h2.ctrl.run()
	_to_end(h2)
	assert_str(_st(h2)).is_equal("SUCCEEDED")
	assert_str(String(h2.ctrl.get_last_report().mode)).is_equal("mixed")


## @test-id EC-T14
func test_pause_waits_for_presentation() -> void:
	var dbg := CountingDebugger.new()
	var h := _harness(null, dbg)
	_prepare(h, [P.left(), P.right()])
	h.ctrl.run()
	_tick(h)
	h.ctrl.pause()
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	var s0: int = dbg.steps
	_tick(h, 5)
	assert_int(dbg.steps).is_equal(s0)
	h.rp.complete_next()
	assert_str(_st(h)).is_equal("PAUSED")
	_tick(h, 5)
	assert_str(_st(h)).is_equal("PAUSED")
	assert_int(dbg.steps).is_equal(s0)
	assert_int(h.world.count(&"apply_command")).is_equal(1)


## @test-id EC-T15
func test_pause_reasons() -> void:
	var h := _harness()
	_prepare(h, [P.left(), P.right()])
	h.ctrl.run()
	h.ctrl.pause(&"menu")
	h.ctrl.pause(&"focus")
	assert_str(_st(h)).is_equal("PAUSED")
	h.ctrl.resume(&"menu")
	assert_str(_st(h)).is_equal("PAUSED")
	h.ctrl.resume(&"focus")
	assert_str(_st(h)).is_equal("RUNNING")
	assert_array(h.rec.states).is_equal(["RUNNING", "PAUSED", "RUNNING"])


## @test-id EC-T20
func test_time_limit_normalized() -> void:
	var lim := ExecutionLimits.new()
	lim.max_run_ms = 10000
	lim.frame_step_budget = 10
	lim.max_steps = 20000
	# ① 0.5배속, 프레임당 100 ms → 실시간 20 s(1배속 환산 10000)를 "넘으면" time_limit
	var h := _harness()
	_prepare(h, [P.forever([P.change_var("v1", 1)])], [_var("v1")], lim)
	h.ctrl.set_speed(0.5)
	h.ctrl.run()
	_tick(h, 200, 100)
	assert_str(_st(h)).is_equal("RUNNING")
	assert_float(h.ctrl.get_normalized_run_ms()).is_equal(10000.0)
	_tick(h, 1, 100)
	assert_str(_st(h)).is_equal("ENDING")
	var f: FailureInfo = h.ctrl.get_last_report().failure
	assert_str(String(f.code)).is_equal("time_limit")
	assert_str(f.node_id).is_equal("n1")
	assert_int(h.ctrl.get_last_report().duration_ms).is_equal(20100)
	# ② 일시정지 5 s는 세지 않는다
	var h2 := _harness()
	_prepare(h2, [P.forever([P.change_var("v1", 1)])], [_var("v1")], lim)
	h2.ctrl.set_speed(0.5)
	h2.ctrl.run()
	_tick(h2, 50, 100)
	var n0: float = h2.ctrl.get_normalized_run_ms()
	assert_float(n0).is_equal(2500.0)
	h2.ctrl.pause()
	_tick(h2, 50, 100)
	h2.ctrl.resume()
	assert_float(h2.ctrl.get_normalized_run_ms()).is_equal(n0)
	_tick(h2, 1, 100)
	assert_float(h2.ctrl.get_normalized_run_ms()).is_equal(n0 + 50.0)
	# ③ 한 번에 2 s 점프 → 250 ms만(× 0.5)
	h2.clock.advance(2000)
	h2.ctrl.tick(0.016)
	assert_float(h2.ctrl.get_normalized_run_ms()).is_equal(n0 + 50.0 + 125.0)


## @test-id EC-T21
func test_frame_step_budget() -> void:
	var dbg := CountingDebugger.new()
	var h := _harness(null, dbg)
	_prepare(h, [P.forever([P.change_var("v1", 1)])], [_var("v1")])
	h.ctrl.run()
	for i: int in range(5):
		var s0: int = dbg.steps
		_tick(h)
		assert_int(dbg.steps - s0).override_failure_message("tick %d" % i).is_equal(200)
	assert_str(_st(h)).is_equal("RUNNING")


## @test-id EC-T22
func test_limit_failure_points_to_loop() -> void:
	var lim := ExecutionLimits.new()
	lim.max_steps = 100
	var h := _harness()
	_prepare(h, [P.left(), P.until(P.blocked(), [P.change_var("v1", 1)])], [_var("v1")], lim)
	h.ctrl.run()
	_to_end(h)
	var f: FailureInfo = h.ctrl.get_last_report().failure
	assert_str(String(f.code)).is_equal("step_limit")
	assert_str(f.node_id).is_equal("n2")                     # left = n1, repeat_until = n2
	assert_str(f.message_key).is_equal("core.fail.step_limit")


## @test-id EC-T23
func test_forever_limit_message_key() -> void:
	var rp := RecordingPresenter.new()
	rp.auto_complete = true
	var h := _harness(rp)
	_prepare(h, [P.forever([P.move(1)])])
	h.ctrl.run()
	_to_end(h)
	assert_str(_st(h)).is_equal("FAILED")
	var f: FailureInfo = h.ctrl.get_last_report().failure
	assert_str(String(f.code)).is_equal("command_limit")
	assert_str(f.message_key).is_equal("core.fail.forever_limit")
	assert_int(h.ctrl.get_last_report().commands_executed).is_equal(300)


## 상태 S로 만든다(EC-T24·T25 표 구동)
func _enter(h: H, state: String) -> void:
	var prog: Array = [P.left(), P.right()]
	match state:
		"IDLE":
			_prepare(h, prog)
		"RUNNING":
			_prepare(h, prog)
			h.ctrl.run()
		"STEPPING":
			_prepare(h, prog)
			h.ctrl.step()
		"WAITING_PRESENTATION":
			_prepare(h, prog)
			h.ctrl.run()
			_tick(h)
		"PAUSED":
			_prepare(h, prog)
			h.ctrl.run()
			h.ctrl.pause()
		"ENDING", "SUCCEEDED":
			_prepare(h, [P.left()])
			h.ctrl.run()
			_tick(h)
			h.rp.complete_next()
			_tick(h)
			if state == "SUCCEEDED":
				h.rp.complete_next()
		"ENDING_FAILED", "FAILED":
			h.world.outcome_script = [_outcome(&"failed")]
			_prepare(h, [P.left()])
			h.ctrl.run()
			_tick(h)
			h.rp.complete_next()
			if state == "FAILED":
				h.rp.complete_next()
		"STOPPED":
			_prepare(h, prog)
			h.ctrl.run()
			h.ctrl.stop()
		"EXPLORED":
			_prepare(h, prog)
			h.ctrl.instant_run(_pm([P.left()]))
			_tick(h)
			h.rp.complete_next()
			_tick(h)
		"CLOSED":
			_prepare(h, prog)
			h.ctrl.close()
	var want: String = "ENDING" if state == "ENDING_FAILED" else state
	assert_str(_st(h)).override_failure_message("setup %s" % state).is_equal(want)


func _invoke(h: H, call_name: String) -> void:
	match call_name:
		"prepare":
			_prepare(h, [P.wait()])
		"run":
			h.ctrl.run()
		"step":
			h.ctrl.step()
		"pause":
			h.ctrl.pause(&"menu")
		"resume":
			h.ctrl.resume(&"menu")
		"stop":
			h.ctrl.stop()
		"reset":
			h.ctrl.reset()
		"restart":
			h.ctrl.restart()
		"close":
			h.ctrl.close()
		"instant_run":
			h.ctrl.instant_run(_pm([P.wait()]))


## @test-id EC-T24
func test_invalid_transitions_ignored() -> void:
	var all_calls: Array[String] = ["prepare", "run", "step", "pause", "resume", "stop", "reset", "restart", "close", "instant_run"]
	var table: Dictionary = {
		"IDLE": ["pause", "resume", "stop"],
		"RUNNING": ["prepare", "run", "resume", "instant_run"],
		"STEPPING": ["prepare", "step", "resume", "instant_run"],
		"WAITING_PRESENTATION": ["prepare", "instant_run"],
		"PAUSED": ["prepare", "instant_run"],
		"ENDING": ["prepare", "run", "step", "pause", "resume", "instant_run"],
		"SUCCEEDED": ["run", "step", "pause", "resume", "stop"],
		"FAILED": ["run", "step", "pause", "resume", "stop"],
		"STOPPED": ["run", "step", "pause", "resume", "stop"],
		"EXPLORED": ["run", "step", "pause", "resume", "stop"],
		"CLOSED": all_calls,
	}
	var checked: int = 0
	for state: String in table.keys():
		for call_name: String in table[state]:
			var h := _harness()
			_enter(h, state)
			var g0: int = h.ctrl.get_generation()
			var logs0: int = _logs(h, "ignored_call")
			var applied0: int = h.world.count(&"apply_command")
			_invoke(h, call_name)
			var label: String = "%s.%s" % [state, call_name]
			assert_str(_st(h)).override_failure_message(label + " state").is_equal(state)
			assert_int(h.ctrl.get_generation()).override_failure_message(label + " generation").is_equal(g0)
			assert_int(_logs(h, "ignored_call") - logs0).override_failure_message(label + " log").is_equal(1)
			assert_int(h.world.count(&"apply_command")).override_failure_message(label + " apply").is_equal(applied0)
			checked += 1
	assert_int(checked).is_equal(51)


## @test-id EC-T25
func test_all_valid_transitions() -> void:
	# [시작 상태, 호출, 기대 상태, 세대 변화, (WAITING 표시면) 완료 뒤 상태]
	var rows: Array = [
		["IDLE", "prepare", "IDLE", 0], ["IDLE", "run", "RUNNING", 1], ["IDLE", "step", "STEPPING", 1],
		["IDLE", "reset", "IDLE", 1], ["IDLE", "restart", "RUNNING", 2], ["IDLE", "close", "CLOSED", 1],
		["IDLE", "instant_run", "RUNNING", 1],
		["RUNNING", "step", "STEPPING", 0], ["RUNNING", "pause", "PAUSED", 0], ["RUNNING", "stop", "STOPPED", 1],
		["RUNNING", "reset", "IDLE", 1], ["RUNNING", "restart", "RUNNING", 2], ["RUNNING", "close", "CLOSED", 1],
		["STEPPING", "run", "RUNNING", 0], ["STEPPING", "pause", "PAUSED", 0], ["STEPPING", "stop", "STOPPED", 1],
		["STEPPING", "reset", "IDLE", 1], ["STEPPING", "restart", "RUNNING", 2], ["STEPPING", "close", "CLOSED", 1],
		["WAITING_PRESENTATION", "run", "WAITING_PRESENTATION", 0, "RUNNING"],
		["WAITING_PRESENTATION", "step", "WAITING_PRESENTATION", 0, "PAUSED"],
		["WAITING_PRESENTATION", "pause", "WAITING_PRESENTATION", 0, "PAUSED"],
		["WAITING_PRESENTATION", "stop", "STOPPED", 1], ["WAITING_PRESENTATION", "reset", "IDLE", 1],
		["WAITING_PRESENTATION", "restart", "RUNNING", 2], ["WAITING_PRESENTATION", "close", "CLOSED", 1],
		["PAUSED", "run", "RUNNING", 0], ["PAUSED", "step", "STEPPING", 0], ["PAUSED", "pause", "PAUSED", 0],
		["PAUSED", "stop", "STOPPED", 1], ["PAUSED", "reset", "IDLE", 1], ["PAUSED", "restart", "RUNNING", 2],
		["PAUSED", "close", "CLOSED", 1],
		["ENDING", "stop", "SUCCEEDED", 0], ["ENDING_FAILED", "stop", "FAILED", 0], ["ENDING", "reset", "IDLE", 1],
		["ENDING", "restart", "RUNNING", 2], ["ENDING", "close", "CLOSED", 1],
		["SUCCEEDED", "prepare", "IDLE", 0], ["SUCCEEDED", "reset", "IDLE", 1], ["SUCCEEDED", "restart", "RUNNING", 2],
		["SUCCEEDED", "close", "CLOSED", 1], ["SUCCEEDED", "instant_run", "RUNNING", 2],
		["FAILED", "prepare", "IDLE", 0], ["FAILED", "reset", "IDLE", 1], ["FAILED", "restart", "RUNNING", 2],
		["FAILED", "close", "CLOSED", 1], ["FAILED", "instant_run", "RUNNING", 2],
		["STOPPED", "prepare", "IDLE", 0], ["STOPPED", "reset", "IDLE", 1], ["STOPPED", "restart", "RUNNING", 2],
		["STOPPED", "close", "CLOSED", 1], ["STOPPED", "instant_run", "RUNNING", 1],
		["EXPLORED", "prepare", "IDLE", 0], ["EXPLORED", "reset", "IDLE", 1], ["EXPLORED", "restart", "RUNNING", 2],
		["EXPLORED", "close", "CLOSED", 1], ["EXPLORED", "instant_run", "RUNNING", 1],
	]
	for row: Array in rows:
		var h := _harness()
		_enter(h, row[0])
		var g0: int = h.ctrl.get_generation()
		var label: String = "%s.%s" % [row[0], row[1]]
		_invoke(h, row[1])
		assert_str(_st(h)).override_failure_message(label).is_equal(row[2])
		assert_int(h.ctrl.get_generation() - g0).override_failure_message(label + " generation").is_equal(row[3])
		assert_int(_logs(h, "ignored_call")).override_failure_message(label + " not ignored").is_equal(0)
		if row.size() > 4:
			h.rp.complete_next()
			assert_str(_st(h)).override_failure_message(label + " after completion").is_equal(row[4])
	# PAUSED.resume(이유가 모두 지워짐) → 멈추기 전 모드 · WAITING.resume(표시된 이유 제거) → 완료 뒤 원래 모드
	var hp := _harness()
	_enter(hp, "PAUSED")
	hp.ctrl.resume(&"user")
	assert_str(_st(hp)).is_equal("RUNNING")
	var hw := _harness()
	_enter(hw, "WAITING_PRESENTATION")
	hw.ctrl.pause(&"menu")
	hw.ctrl.resume(&"menu")
	assert_str(_st(hw)).is_equal("WAITING_PRESENTATION")
	hw.rp.complete_next()
	assert_str(_st(hw)).is_equal("RUNNING")


## @test-id EC-T26
func test_close_during_run() -> void:
	var h := _harness()
	_prepare(h, [P.move(3)])
	h.ctrl.run()
	_tick(h)
	var g0: int = h.ctrl.get_generation()
	var seq: int = int(h.rp.pending[0]["command_seq"])
	h.ctrl.close()
	assert_str(_st(h)).is_equal("CLOSED")
	assert_int(h.rec.finished.size()).is_equal(1)
	assert_str(String(h.rec.finished[0].ended_by)).is_equal("stopped")
	assert_int(h.rec.concluded.size()).is_equal(0)
	var logs0: int = _logs(h, "ignored_call")
	for call_name: String in ["prepare", "run", "step", "pause", "resume", "stop", "reset", "restart", "close", "instant_run"]:
		_invoke(h, call_name)
		assert_str(_st(h)).override_failure_message(call_name).is_equal("CLOSED")
	assert_int(_logs(h, "ignored_call") - logs0).is_equal(10)
	h.rp.presentation_completed.emit(g0, seq)
	_tick(h, 10)
	assert_str(_st(h)).is_equal("CLOSED")
	assert_int(h.world.count(&"apply_command")).is_equal(1)
	assert_int(h.rec.finished.size()).is_equal(1)


## @test-id EC-T27
func test_presentation_watchdog() -> void:
	var h := _harness()
	_prepare(h, [P.left(), P.right()])
	h.ctrl.run()
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	var syncs: int = h.rp.count(&"sync_to")
	_tick(h, 80, 100)                                         # 감시 8000 ms — "넘으면"이라 아직
	assert_int(_logs(h, "presentation_timeout")).is_equal(0)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	_tick(h, 1, 100)                                          # 8100 ms
	assert_int(_logs(h, "presentation_timeout")).is_equal(1)
	assert_int(h.sink.count(BokoLog.Level.WARN, &"exec")).is_equal(1)
	assert_int(h.rp.count(&"sync_to")).is_equal(syncs + 1)
	assert_int(h.rp.last_snapshot.tick).is_equal(h.world.commands)
	assert_str(_st(h)).is_equal("RUNNING")
	_tick(h)                                                  # 실행 계속 — 다음 명령
	assert_int(h.world.count(&"apply_command")).is_equal(2)


## @test-id EC-T28
func test_stop_during_ending_keeps_result() -> void:
	var h := _harness()
	_enter(h, "ENDING")
	var g: int = h.ctrl.get_generation()
	h.ctrl.stop()
	assert_str(_st(h)).is_equal("SUCCEEDED")
	assert_int(h.rec.concluded.size()).is_equal(1)
	assert_int(h.rec.finished.size()).is_equal(1)
	assert_object(h.rec.finished[0]).is_same(h.rec.concluded[0])
	assert_str(String(h.rec.finished[0].ended_by)).is_equal("finished")
	assert_object(h.rec.finished[0].failure).is_null()
	assert_array(_calls(h.rp, &"cancel")).contains([[g]])
	assert_bool(h.rp.complete_next()).is_false()
	h.rp.presentation_completed.emit(g, -1)                   # 늦은 연출 완료
	assert_str(_st(h)).is_equal("SUCCEEDED")
	assert_int(h.rec.finished.size()).is_equal(1)


## @test-id EC-T29
func test_run_report_fields() -> void:
	var h := _harness()
	h.world.outcome_script = [_outcome(&"ok"), _outcome(&"blocked")]
	_prepare(h, [P.move(3)])
	h.ctrl.run()
	_tick(h, 1, 100)                       # 실제 100 — 단위 1 발행
	h.clock.advance(100)
	h.rp.complete_next()                   # 완료 지점 100(자르지 않음) → 200
	h.ctrl.pause()
	_tick(h, 1, 5000)                      # 일시정지 — 세지 않음
	h.ctrl.resume()
	_tick(h, 1, 100)                       # 300 — 단위 2(막힘)
	h.clock.advance(50)
	h.rp.complete_next()                   # 350 — 남은 단위 3 버림
	_tick(h, 1, 100)                       # 450 — 끝
	h.rp.complete_next()
	assert_str(_st(h)).is_equal("SUCCEEDED")
	var rep: RunReport = h.ctrl.get_last_report()
	assert_int(rep.blocks_used).is_equal(1)
	assert_int(rep.commands_executed).is_equal(2)
	assert_int(rep.steps_executed).is_equal(2)
	assert_int(rep.warnings.size()).is_equal(1)
	assert_str(String(rep.warnings[0].code)).is_equal("blocked")
	assert_int(rep.duration_ms).is_equal(450)
	assert_str(String(rep.mode)).is_equal("run")
	assert_str(String(rep.started_by)).is_equal("run")
	assert_str(String(rep.ended_by)).is_equal("finished")
	assert_int(rep.generation).is_equal(h.ctrl.get_generation())
	assert_bool(rep.exploration).is_false()
	assert_int(rep.final_snapshot.tick).is_equal(2)
	assert_int(rep.trace.size()).is_equal(2)


## @test-id EC-T30
func test_generation_rules() -> void:
	var h := _harness()
	_prepare(h, [P.left(), P.right()])
	var deltas: Array = []
	var g: int = h.ctrl.get_generation()
	for call_name: String in ["run", "stop", "reset", "restart", "close"]:
		_invoke(h, call_name)
		deltas.append(h.ctrl.get_generation() - g)
		g = h.ctrl.get_generation()
		assert_int(h.dispatcher.get_generation()).override_failure_message(call_name).is_equal(g)
		assert_array(_calls(h.rp, &"cancel")).override_failure_message(call_name).contains([[g - 1]])
	assert_array(deltas).is_equal([1, 1, 1, 2, 1])


## @test-id EC-T31
func test_set_speed_clamped() -> void:
	var h := _harness()
	h.ctrl.set_speed(0.1)
	assert_float(h.rp.speed).is_equal(0.5)
	h.ctrl.set_speed(5.0)
	assert_float(h.rp.speed).is_equal(3.0)
	h.ctrl.set_speed(1.5)
	assert_float(h.rp.speed).is_equal(1.5)


## @test-id EC-T32
func test_instant_presenter_no_recursion() -> void:
	var np := NestPresenter.new()
	var h := _harness(np)
	_prepare(h, [P.repeat(15, [P.repeat(20, [P.wait()])])])          # 명령 300개
	h.ctrl.run()
	var ticks: int = 0
	while _st(h) != "SUCCEEDED" and ticks < 100:
		ticks += 1
		_tick(h)
	assert_str(_st(h)).is_equal("SUCCEEDED")
	assert_int(h.world.count(&"apply_command")).is_equal(300)
	assert_int(np.max_depth).is_equal(1)
	assert_int(ticks).is_greater(1)                                 # 한 tick이 아니라 프레임 예산 루프로


## @test-id EC-T35
func test_controller_checks_pending_seq() -> void:
	var dbg := CountingDebugger.new()
	var h := _harness(null, dbg)
	_prepare(h, [P.left(), P.right()])
	h.ctrl.run()
	_tick(h)
	var g: int = h.ctrl.get_generation()
	var seq: int = int(h.rp.pending[0]["command_seq"])
	var s0: int = dbg.steps
	# ① 다른 seq — 디스패처 거름을 건너뛰고 컨트롤러에 직접
	h.dispatcher.command_completed.emit(g, seq + 7, _outcome(&"ok"))
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	assert_int(_logs(h, "completion_seq_mismatch")).is_equal(1)
	_tick(h)
	assert_int(dbg.steps).is_equal(s0)
	# ② 맞는 seq → 진행
	h.dispatcher.command_completed.emit(g, seq, _outcome(&"ok"))
	assert_str(_st(h)).is_equal("RUNNING")
	# ③ 같은 seq 한 번 더 → 버림
	h.dispatcher.command_completed.emit(g, seq, _outcome(&"ok"))
	assert_int(_logs(h, "completion_seq_mismatch")).is_equal(2)
	assert_str(_st(h)).is_equal("RUNNING")
	_tick(h)
	assert_int(h.world.count(&"apply_command")).is_equal(2)


## @test-id EC-T36
func test_watchdog_and_time_paused_with_reasons() -> void:
	# A: 표현 중 pause(menu) → 20 s(tick은 계속) → resume(menu) → 7 s → 완료
	var h := _harness()
	_prepare(h, [P.left(), P.right()])
	h.ctrl.run()
	_tick(h)
	var n0: float = h.ctrl.get_normalized_run_ms()
	var syncs: int = h.rp.count(&"sync_to")
	h.ctrl.pause(&"menu")
	_tick(h, 200, 100)
	assert_float(h.ctrl.get_normalized_run_ms()).is_equal(n0)
	h.ctrl.resume(&"menu")
	_tick(h, 70, 100)
	h.rp.complete_next()
	assert_int(_logs(h, "presentation_timeout")).is_equal(0)
	assert_int(h.rp.count(&"sync_to")).is_equal(syncs)
	assert_str(_st(h)).is_equal("RUNNING")
	# B: 같은 흐름에서 resume 뒤 완료 없이 9 s → 8 s(넘은 첫 tick)에 시간 초과 1회
	var h2 := _harness()
	_prepare(h2, [P.left(), P.right()])
	h2.ctrl.run()
	_tick(h2)
	h2.ctrl.pause(&"menu")
	_tick(h2, 200, 100)
	h2.ctrl.resume(&"menu")
	_tick(h2, 80, 100)
	assert_int(_logs(h2, "presentation_timeout")).is_equal(0)
	_tick(h2, 10, 100)
	assert_int(_logs(h2, "presentation_timeout")).is_equal(1)


## @test-id EC-T37
func test_result_confirmed_at_ending_entry() -> void:
	for outcome_kind: String in ["success", "failure"]:
		for path: String in ["stop", "reset", "restart", "close", "presented"]:
			var h := _harness()
			_enter(h, "ENDING" if outcome_kind == "success" else "ENDING_FAILED")
			var g: int = h.ctrl.get_generation()
			var label: String = "%s/%s" % [outcome_kind, path]
			# 확정이 연출보다 먼저: run_concluded 순간 상태 = ENDING, present_outcome 0회
			assert_array(h.rec.concluded_at).override_failure_message(label).is_equal([["ENDING", 0]])
			assert_int(h.rp.count(&"present_outcome")).is_equal(1)
			var concluded: RunReport = h.rec.concluded[0]
			var ended_by: String = str(concluded.ended_by)
			var code: String = str(concluded.failure.code) if concluded.failure != null else ""
			match path:
				"stop":
					h.ctrl.stop()
				"reset":
					h.ctrl.reset()
				"restart":
					h.ctrl.restart()
				"close":
					h.ctrl.close()
				"presented":
					h.rp.complete_next()
			var n_conc: int = 0
			var n_fin: int = 0
			for r: RunReport in h.rec.concluded:
				n_conc += 1 if r.generation == g else 0
			for r: RunReport in h.rec.finished:
				if r.generation == g:
					n_fin += 1
					assert_object(r).override_failure_message(label).is_same(concluded)
			assert_int(n_conc).override_failure_message(label + " concluded").is_equal(1)
			assert_int(n_fin).override_failure_message(label + " finished").is_equal(1)
			assert_str(str(concluded.ended_by)).is_equal(ended_by)
			assert_str(str(concluded.failure.code) if concluded.failure != null else "").is_equal(code)
			assert_str(code).is_equal("" if outcome_kind == "success" else "fell_void")
			var want: String = {"stop": "SUCCEEDED" if outcome_kind == "success" else "FAILED", "reset": "IDLE",
					"restart": "RUNNING", "close": "CLOSED",
					"presented": "SUCCEEDED" if outcome_kind == "success" else "FAILED"}[path]
			assert_str(_st(h)).override_failure_message(label + " state").is_equal(want)
	# 대조: Stop으로 끝난 실행은 run_concluded 0회 · run_finished 1회
	var hs := _harness()
	_enter(hs, "STOPPED")
	assert_int(hs.rec.concluded.size()).is_equal(0)
	assert_int(hs.rec.finished.size()).is_equal(1)


## @test-id EC-T39
func test_single_time_source() -> void:
	# ① 시계 16 ms씩, tick(5.0) — 인수는 무시하고 시계 경과 × 속도(2.0)
	var h := _harness()
	_prepare(h, [P.forever([P.change_var("v1", 1)])], [_var("v1")])
	h.ctrl.set_speed(2.0)
	h.ctrl.run()
	for i: int in range(5):
		h.clock.advance(16)
		h.ctrl.tick(5.0)
	assert_float(h.ctrl.get_normalized_run_ms()).is_equal(160.0)
	# ② tick(0.0)에 시계 300 ms 점프 → 250 ms만
	h.clock.advance(300)
	h.ctrl.tick(0.0)
	assert_float(h.ctrl.get_normalized_run_ms()).is_equal(160.0 + 500.0)
	# ③ 완료 지점: 표현이 시계를 600 ms 앞당긴 뒤 완료 → 600 그대로 누적·판정(LIM-T7 ②)
	var lim := ExecutionLimits.new()
	lim.max_run_ms = 1000
	var h3 := _harness()
	_prepare(h3, [P.left(), P.right(), P.jump()], [], lim)
	h3.ctrl.run()
	h3.ctrl.tick(0.0)
	assert_float(h3.ctrl.get_normalized_run_ms()).is_equal(0.0)
	h3.clock.advance(600)
	h3.rp.complete_next()
	assert_float(h3.ctrl.get_normalized_run_ms()).is_equal(600.0)
	assert_str(_st(h3)).is_equal("RUNNING")
	h3.ctrl.tick(0.0)
	h3.clock.advance(600)
	h3.rp.complete_next()                                          # 1200 > 1000 → 완료 지점에서 판정
	assert_str(_st(h3)).is_equal("ENDING")
	assert_str(String(h3.ctrl.get_last_report().failure.code)).is_equal("time_limit")
	assert_int(h3.world.count(&"apply_command")).is_equal(2)


# ---------------------------------------------------------------------------------------------
# 계획 ID 없는 확인(P3-E) — 실제 보드 대신 ScriptedWorld. 보드 의미가 필요한 같은 성질은 P3-G의 계획 ID가 실제 BoardSimulation으로 본다.

## HeadlessRunner 상속 대역(MT-119 방식) — 월드만 ScriptedWorld로 바꾼다
class ScriptedRunner:
	extends HeadlessRunner
	var world: ScriptedWorld = ScriptedWorld.new()

	func _init(blocks: BlockRegistry, mechanics: MechanicRegistry) -> void:
		super(blocks, mechanics)

	func _make_world(_stage: StageDefinition) -> Result:
		return Result.success(world)


func _goal(satisfied: bool) -> GoalStatus:
	var g := GoalStatus.new()
	g.type = &"reach"
	g.satisfied = satisfied
	g.required = 1
	g.current = 1 if satisfied else 0
	return g


func test_headless_runner_drives_controller_with_virtual_clock() -> void:
	var runner := ScriptedRunner.new(_registry(), MechanicRegistry.new())
	var rep: RunReport = runner.run(null, _pm([P.move(2), P.left()]), null)
	assert_str(String(rep.ended_by)).is_equal("finished")
	assert_object(rep.failure).is_null()
	assert_int(rep.commands_executed).is_equal(3)
	assert_str(String(rep.started_by)).is_equal("run")
	# 시간: 루프 1번(advance 100) + 명령마다 명목 표현 시간 600 + 100(LIM-T6 ①·④) = 2200
	assert_int(rep.duration_ms).is_equal(2200)
	# 경계 "넘으면"(LIM-T7): 한도 2199 → time_limit, 2200 → 성공
	var lim := ExecutionLimits.new()
	lim.max_run_ms = 2199
	var r2: RunReport = ScriptedRunner.new(_registry(), MechanicRegistry.new()).run(null, _pm([P.move(2), P.left()]), lim)
	assert_str(String(r2.failure.code if r2.failure != null else &"")).is_equal("time_limit")
	lim.max_run_ms = 2200
	var r3: RunReport = ScriptedRunner.new(_registry(), MechanicRegistry.new()).run(null, _pm([P.move(2), P.left()]), lim)
	assert_object(r3.failure).is_null()
	# 기본 월드 만들기(BoardSimulation.from_stage)는 스테이지가 없으면 실행하지 않고 internal_error 보고서
	var r4: RunReport = HeadlessRunner.new(_registry(), MechanicRegistry.new()).run(null, _pm([P.left()]), null)
	assert_str(String(r4.ended_by)).is_equal("failed")
	assert_str(String(r4.failure.code)).is_equal("internal_error")
	assert_str(r4.failure.details).contains("world_unavailable")
	var r5: RunReport = ScriptedRunner.new(_registry(), MechanicRegistry.new()).run(null, null, null)
	assert_str(r5.failure.details).is_equal("program_missing")


func test_instant_run_explores_from_current_board() -> void:
	var rp := RecordingPresenter.new()
	rp.auto_complete = true
	var h := _harness(rp)
	h.world.goal_script = [[_goal(true)]]
	_prepare(h, [P.left()])
	h.ctrl.instant_run(_pm([P.move(1)]))
	assert_str(_st(h)).is_equal("RUNNING")
	_tick(h)
	assert_str(_st(h)).is_equal("EXPLORED")
	assert_int(h.rec.concluded.size()).is_equal(0)                  # 결과 확정·연출 없음(IX-4)
	assert_int(h.rp.count(&"present_outcome")).is_equal(0)
	assert_int(h.rec.finished.size()).is_equal(1)
	assert_array(h.rec.banners).is_equal([h.ctrl.get_generation()])
	assert_array(h.rec.started).is_empty()                           # runs_total에 세지 않는다
	var rep: RunReport = h.rec.finished[0]
	assert_bool(rep.exploration).is_true()
	assert_str(String(rep.started_by)).is_equal("instant")
	assert_object(rep.failure).is_null()
	# 이어서 한 번 더 — 보드·틱을 되돌리지 않는다(IX-3)
	h.ctrl.instant_run(_pm([P.right()]))
	_tick(h)
	assert_int(h.world.commands).is_equal(2)
	# Run 준비(prepare)는 처음 상태(틱 0)로(IX-R4)
	_prepare(h, [P.left()])
	assert_int(h.world.commands).is_equal(0)
	assert_str(_st(h)).is_equal("IDLE")
	# 종료 실패는 보통 실패 길 — run_concluded(exploration = true) 뒤 FAILED(IX-R6)
	h.world.outcome_script = [_outcome(&"failed")]
	h.ctrl.instant_run(_pm([P.move(1)]))
	_tick(h)
	assert_str(_st(h)).is_equal("FAILED")
	assert_int(h.rec.concluded.size()).is_equal(1)
	assert_bool(h.rec.concluded[0].exploration).is_true()
	# FAILED에서 즉시 실행 = 자동 reset 뒤(떨어진 보코에서 이어 가지 않는다 — IX-R1)
	var g: int = h.ctrl.get_generation()
	h.ctrl.instant_run(_pm([P.wait()]))
	assert_int(h.ctrl.get_generation()).is_equal(g + 2)
	_tick(h)
	assert_int(h.world.commands).is_equal(1)


func test_goal_checks_with_scripted_goals() -> void:
	# on_goals_met: 명령 결과마다 목표 확인 — 3번째에서 충족 → goals_met(4번째 단위 없음)
	var rp := RecordingPresenter.new()
	rp.auto_complete = true
	var h := _harness(rp)
	# 대본은 evaluate_goals 호출마다 한 칸: prepare(디버거 목표 진행 — C6-1) 1 + 명령마다 [디버거(표현 완료) 1 + 컨트롤러 확인 1]
	# → 3번째 명령의 확인 = 7번째 호출(P3-I 단계 6 — 디버거가 표현 기준 목표 진행을 읽게 되어 호출 수가 늘었다)
	var script: Array = []
	for i: int in range(6):
		script.append([_goal(false)])
	script.append([_goal(true)])
	h.world.goal_script = script
	var opt := RunOptions.new()
	opt.goal_evaluate = &"on_goals_met"
	_prepare(h, [P.move(5)], [], null, opt)
	h.ctrl.run()
	_to_end(h)
	assert_str(_st(h)).is_equal("SUCCEEDED")
	assert_str(String(h.ctrl.get_last_report().ended_by)).is_equal("goals_met")
	assert_int(h.world.count(&"apply_command")).is_equal(3)
	# 기본(on_program_end): 중간 확인 없음 — 끝에서 미달이면 goals_not_met(ended_by = finished)
	var h2 := _harness()
	h2.world.goal_script = [[_goal(false)]]
	_prepare(h2, [P.move(2)])
	h2.ctrl.run()
	_to_end(h2)
	assert_str(_st(h2)).is_equal("FAILED")
	var rep: RunReport = h2.ctrl.get_last_report()
	assert_str(String(rep.ended_by)).is_equal("finished")
	assert_str(String(rep.failure.code)).is_equal("goals_not_met")
	assert_str(rep.failure.message_key).starts_with("core.fail.goals_not_met")
	assert_int(h2.world.count(&"apply_command")).is_equal(2)
	# repeat_forever 머리에서도 확인 — 들어가자마자 충족이면 명령 0개
	var h3 := _harness()
	h3.world.goal_script = [[_goal(true)]]
	_prepare(h3, [P.forever([P.wait()])])
	h3.ctrl.run()
	_to_end(h3)
	assert_str(String(h3.ctrl.get_last_report().ended_by)).is_equal("goals_met")
	assert_int(h3.world.count(&"apply_command")).is_equal(0)
	# 목표가 없는 대본(C-12)은 중간 확인으로 끝나지 않는다 — forever{wait}는 한도까지
	var h4 := _harness()
	_prepare(h4, [P.forever([P.wait()])])
	h4.ctrl.run()
	_to_end(h4)
	assert_str(String(h4.ctrl.get_last_report().failure.code)).is_equal("command_limit")


# ---------------------------------------------------------------------------------------------
# 계획 ID 없는 보조(P3-I 단계 6) — C6-4 · R-α A1·A2·A7·A8 · C6-1 · C6-3 · R-β B12

## tick 안에서도 흐르는 시계(C6-4): now_msec()를 부를 때마다 step_ms씩 앞으로(VM 단계가 시간을 쓰는 것을 흉내)
class TickingClock:
	extends FakeClock
	var step_ms: int = 0

	func now_msec() -> int:
		var t: int = super()
		advance(step_ms)
		return t


## [H, ExecutionLimits] — 시계만 TickingClock(step_ms), 한도의 frame_time_cap_ms = cap_ms
func _ticking_harness(step_ms: int, cap_ms: float) -> Array:
	var h := _harness(null, CountingDebugger.new())
	var clock := TickingClock.new()
	clock.step_ms = step_ms
	h.clock = clock
	h.ctrl = ExecutionController.new(_registry(), h.dispatcher, h.debugger, clock)
	var lim := ExecutionLimits.new()
	lim.frame_time_cap_ms = cap_ms
	return [h, lim]


func _run_ticks(h: H, guard: int = 5000) -> int:
	var n: int = 0
	while not ["SUCCEEDED", "FAILED", "STOPPED"].has(_st(h)) and n < guard:
		n += 1
		h.ctrl.tick(0.016)
		h.rp.complete_all()
	return n


## C6-4 frame_time_cap_ms: 루프 시작부터 ClockPort로 잰 경과가 상한 **이상**이면 그 tick을 끝낸다(CE §6.7 — 1 ms 해상도) · 0 = 끔 ·
## 결과·단계 순서는 상한과 상관없이 같다(DET-4) · 기본 2.0은 Core 값만(스테이지가 못 바꿈) · HeadlessRunner는 끈다
func test_frame_time_cap_ends_tick_without_changing_result() -> void:
	assert_float(ExecutionLimits.core_defaults().frame_time_cap_ms).is_equal(2.0)
	var prog: Array = [P.repeat(20, [P.change_var("v1", 1)]), P.left(), P.repeat(10, [P.change_var("v1", -1)])]
	# ① 시계가 읽을 때마다 1 ms(FakeClock 상속), 상한 5.0: 루프 앞 t0 읽기 뒤 단계 앞 읽기가 1·2·3·4 ms면 진행, 5 ms(= 상한)에서 끊긴다
	#    → 한 tick = 4단계(경계: "넘으면"(>)이었다면 5단계)
	var on: Array = _ticking_harness(1, 5.0)
	var h: H = on[0]
	_prepare(h, prog, [_var("v1")], on[1])
	h.ctrl.run()
	var dbg: CountingDebugger = h.debugger
	h.ctrl.tick(0.016)
	assert_int(dbg.steps).is_equal(4)
	h.ctrl.tick(0.016)
	assert_int(dbg.steps).is_equal(8)
	var ticks_on: int = 2 + _run_ticks(h)
	# ② 상한 0 = 끔 — 같은 시계에서도 예산(200)까지
	var off: Array = _ticking_harness(1, 0.0)
	var h2: H = off[0]
	_prepare(h2, prog, [_var("v1")], off[1])
	h2.ctrl.run()
	h2.ctrl.tick(0.016)
	assert_int((h2.debugger as CountingDebugger).steps).is_greater(4)
	var ticks_off: int = 1 + _run_ticks(h2)
	assert_int(ticks_on).is_greater(ticks_off * 5)
	# 결과·단계 순서 불변(DET-4)
	assert_str(_st(h)).is_equal("SUCCEEDED")
	assert_str(_st(h2)).is_equal("SUCCEEDED")
	var a: RunReport = h.ctrl.get_last_report()
	var b: RunReport = h2.ctrl.get_last_report()
	assert_int(a.steps_executed).is_equal(b.steps_executed)
	assert_int(a.commands_executed).is_equal(b.commands_executed)
	var seq_a: Array = []
	var seq_b: Array = []
	for e: TraceEntry in a.trace:
		seq_a.append([e.node_id, e.phase, e.iteration])
	for e: TraceEntry in b.trace:
		seq_b.append([e.node_id, e.phase, e.iteration])
	assert_array(seq_a).is_equal(seq_b)
	assert_array(_cmd_names(h.world)).is_equal(_cmd_names(h2.world))
	# ③ FakeClock(tick 안에서 안 흐름)이면 기본 상한이 있어도 예산까지 — EC-T21 그대로
	var h3 := _harness(null, CountingDebugger.new())
	_prepare(h3, [P.forever([P.change_var("v1", 1)])], [_var("v1")])
	h3.ctrl.run()
	_tick(h3)
	assert_int((h3.debugger as CountingDebugger).steps).is_equal(200)
	# ④ 스테이지 한도는 상한을 못 바꾼다(FIELDS 밖) · merge는 바탕 값을 옮긴다
	assert_bool(ExecutionLimits.merge(ExecutionLimits.core_defaults(), {"frame_time_cap_ms": 0}).ok).is_false()
	var base := ExecutionLimits.new()
	base.frame_time_cap_ms = 0.0
	var merged: ExecutionLimits = ExecutionLimits.merge(base, {"max_steps": 50}).value
	assert_float(merged.frame_time_cap_ms).is_equal(0.0)
	assert_int(merged.max_steps).is_equal(50)
	var merged2: ExecutionLimits = ExecutionLimits.merge(ExecutionLimits.core_defaults(), {}).value
	assert_float(merged2.frame_time_cap_ms).is_equal(2.0)
	# ⑤ HeadlessRunner(VirtualClock이 tick 안에서 흐름)는 상한을 끄고, 넘긴 한도 객체는 건드리지 않는다
	var lim := ExecutionLimits.core_defaults()
	var runner := ScriptedRunner.new(_registry(), MechanicRegistry.new())
	var rep: RunReport = runner.run(null, _pm([P.move(2), P.left()]), lim)
	assert_int(rep.duration_ms).is_equal(2200)                          # 루프 1번 + 명령 3 × 700 — 상한이 켜졌다면 루프가 늘어 더 길다
	assert_float(lim.frame_time_cap_ms).is_equal(2.0)


## R-α A1: 한 단계(STEPPING) 표현 중 창 포커스를 잃어(pause focus) 표현이 끝나면 — 다른 이유가 있어도 user를 넣는다.
## 포커스가 돌아와도(resume focus) 누르지 않은 한 단계를 더 가지 않는다(고치기 전: STEPPING으로 돌아가 명령 하나를 더 실행)
func test_step_completion_adds_user_reason_with_other_reasons() -> void:
	var h := _harness()
	_prepare(h, [P.left(), P.right(), P.jump()])
	h.ctrl.step()
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	h.ctrl.pause(&"focus")
	h.rp.complete_next()
	assert_str(_st(h)).is_equal("PAUSED")
	h.ctrl.resume(&"focus")
	assert_str(_st(h)).is_equal("PAUSED")                              # user가 남아 있다
	_tick(h, 5)
	h.rp.complete_all()
	assert_str(_st(h)).is_equal("PAUSED")
	assert_int(h.world.count(&"apply_command")).is_equal(1)
	h.ctrl.step()                                                      # 다음 한 단계는 누를 때만
	_tick(h)
	h.rp.complete_next()
	assert_int(h.world.count(&"apply_command")).is_equal(2)
	assert_str(_st(h)).is_equal("PAUSED")


## R-α A2: prepare가 디버거도 지운다(IDLE 불변식 — reset과 같다). FAILED 뒤 검증 오류가 있는 프로그램으로 prepare해도 지난 실행의
## 실행 기록·블록별 번호·발자국·한 단계 정보가 남지 않고, 목표 진행은 처음 보드 값(C6-1)
func test_prepare_clears_debugger() -> void:
	var h := _harness()
	var moved := _outcome(&"ok")
	moved.events[0].type = SimulationEventTypes.ACTOR_MOVED
	moved.events[0].data = {"from": Vector2i(0, 0), "to": Vector2i(1, 0)}
	h.world.outcome_script = [moved, _outcome(&"failed")]
	_prepare(h, [P.move(1), P.left()])
	h.ctrl.run()
	_to_end(h)
	assert_str(_st(h)).is_equal("FAILED")
	assert_array(h.debugger.get_trace()).is_not_empty()
	assert_array(h.debugger.get_path_cells()).is_not_empty()
	var issues: Array[ValidationIssue] = _prepare(h, [P.change_var("nope", 1)])     # 선언 안 한 변수 — 검증 오류
	assert_bool(ExecutionController._has_errors(issues)).is_true()
	assert_str(_st(h)).is_equal("IDLE")
	assert_array(h.debugger.get_trace()).is_empty()
	assert_dict(h.debugger.get_block_run_counts()).is_empty()
	assert_array(h.debugger.get_path_cells()).is_empty()
	var info: StepInfo = h.debugger.get_step_info()
	assert_array([info.statement_id, info.visible_index, info.tick]).is_equal(["", 0, 0])
	h.ctrl.run()                                                       # 오류 — 실행하지 않는다(그래도 지난 기록이 다시 나오지 않음)
	_tick(h, 3)
	assert_array(h.debugger.get_trace()).is_empty()


## C6-1: 목표 진행·한 단계 박자·보코 = **표현까지 끝난 상태**(실제 보드). 명령을 적용했지만 표현 중이면 그 앞 값 · prepare = 처음 값 ·
## 해 보기는 목표 진행을 갱신하지 않는다(박자·보코는 보이는 대로) · 표현 중 stop = sync_to로 맞춘 지금 보드
func test_goal_status_and_step_info_follow_presentation() -> void:
	var sim: BoardSimulation = BoardFixtures.simulation(PackedStringArray(["E→ G ."]), [{"type": "reach"}])
	var h := _harness()
	var dbg: ExecutionDebugger = h.debugger
	h.ctrl.prepare(_pm([P.move(1), P.left()]), sim, null, null)
	var g0: Array[GoalStatus] = dbg.get_goal_status()
	assert_int(g0.size()).is_equal(1)
	assert_bool(g0[0].satisfied).is_false()
	h.ctrl.run()
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	assert_bool(sim.evaluate_goals()[0].satisfied).is_true()          # 시뮬레이션은 이미 목표 위
	assert_bool(dbg.get_goal_status()[0].satisfied).is_false()        # 표현 전 — 칩은 아직
	assert_int(dbg.get_step_info().tick).is_equal(0)
	assert_that(dbg.get_step_info().actor.get("cell")).is_equal(Vector2i(0, 0))
	assert_int(dbg.get_step_info().last_events.size()).is_greater(0)  # 결과(방금 일어난 일·경고)는 연출과 함께 — 디스패치 때(presented = false)
	assert_str(String(dbg.get_trace()[0].outcome)).is_equal("ok")
	h.rp.complete_next()
	assert_bool(dbg.get_goal_status()[0].satisfied).is_true()
	assert_int(dbg.get_step_info().tick).is_equal(1)
	assert_that(dbg.get_step_info().actor.get("cell")).is_equal(Vector2i(1, 0))
	dbg.get_goal_status()[0].satisfied = false                         # 사본 — 고쳐도 디버거 값은 그대로
	assert_bool(dbg.get_goal_status()[0].satisfied).is_true()
	_to_end(h)
	assert_str(_st(h)).is_equal("SUCCEEDED")
	# prepare = 처음 보드 값 · 해 보기는 목표 진행을 갱신하지 않는다
	h.ctrl.prepare(_pm([P.move(1), P.left()]), sim, null, null)
	assert_bool(dbg.get_goal_status()[0].satisfied).is_false()
	assert_int(dbg.get_step_info().tick).is_equal(0)
	h.ctrl.instant_run(_pm([P.move(1)]))
	_tick(h)
	h.rp.complete_next()
	_tick(h)
	assert_str(_st(h)).is_equal("EXPLORED")
	assert_array(h.rec.banners).is_not_empty()                         # 해 보기로 목표에 닿았지만
	assert_bool(dbg.get_goal_status()[0].satisfied).is_false()         # 칩은 실행 전 값
	assert_int(dbg.get_step_info().tick).is_equal(1)                   # 박자·보코는 보이는 자리
	# 표현 중 stop = 보드를 지금 자리로 맞춘다 → 그 자리 값
	h.ctrl.prepare(_pm([P.move(1), P.left()]), sim, null, null)
	h.ctrl.run()
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	h.ctrl.stop()
	assert_str(_st(h)).is_equal("STOPPED")
	assert_bool(dbg.get_goal_status()[0].satisfied).is_true()
	assert_int(dbg.get_step_info().tick).is_equal(1)
	assert_str(String(h.debugger.get_trace()[0].outcome)).is_equal("ok")   # 표현 중이던 명령의 결과도 기록
	# 구름 "다음 박자"도 표현 기준 박자 + 1 — period 4·solid 2·phase 0: 박자 1 = 있음, 박자 2 = 없음
	var cloud: BoardSimulation = BoardFixtures.simulation(PackedStringArray(["E→ c(4,2,0) ."]))
	var hc := _harness()
	hc.debugger.set_cloud_params({"c1": {"period": 4, "solid_ticks": 2, "phase": 0}})
	hc.ctrl.prepare(_pm([P.wait(), P.wait()]), cloud, null, null)
	hc.ctrl.run()
	_tick(hc)
	assert_int(cloud.get_tick()).is_equal(1)                           # 시뮬레이션은 박자 1
	assert_bool(bool(hc.debugger.get_step_info().next_tick_cloud["c1"])).is_true()     # 표현 전: 박자 0의 다음(1) = 있음
	hc.rp.complete_next()
	assert_bool(bool(hc.debugger.get_step_info().next_tick_cloud["c1"])).is_false()    # 표현 뒤: 박자 1의 다음(2) = 없음


## R-α A7(PLAUSIBLE → 재현 시험 먼저): 명령 표현을 기다리는 중 시간 한도 — 결과 연출(present_outcome) **전에** 진행 중 표현을
## 멈추고 보드를 시뮬레이션 자리로 맞춘다(sync_to). 재현: 한도 1 s · 완료를 보내지 않는 표현기 · 시계 +250/tick
func test_time_limit_while_waiting_settles_presentation_first() -> void:
	var lim := ExecutionLimits.new()
	lim.max_run_ms = 1000
	var h := _harness()
	_prepare(h, [P.move(3)], [], lim)
	h.ctrl.run()
	_tick(h, 1, 250)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	var calls0: int = h.rp.calls.size()
	_tick(h, 3, 250)                                                   # 1000 — "넘으면"이라 아직
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	_tick(h, 1, 250)                                                   # 1250 > 1000
	assert_str(_st(h)).is_equal("ENDING")
	assert_str(String(h.ctrl.get_last_report().failure.code)).is_equal("time_limit")
	var order: Array = []
	for i: int in range(calls0, h.rp.calls.size()):
		order.append(String(h.rp.calls[i]["method"]))
	assert_array(order).contains(["sync_to", "present_outcome"])
	assert_int(order.find("sync_to")).is_less(order.find("present_outcome"))
	assert_int(h.rp.last_snapshot.tick).is_equal(h.world.commands)     # 시뮬레이션 자리(명령 1개 적용)
	assert_str(String(h.debugger.get_trace()[0].outcome)).is_equal("ok")
	assert_int(h.debugger.get_step_info().tick).is_equal(1)


## R-α A8: 없는 이유로 resume · 다른 이유가 남은 PAUSED의 run·step = 무시 + 로그(REQ-EXEC-004 — debug ignored_call 1줄씩)
func test_ignored_resume_run_step_are_logged() -> void:
	var h := _harness()
	_prepare(h, [P.left(), P.right()])
	h.ctrl.run()
	h.ctrl.pause(&"menu")
	var l0: int = _logs(h, "ignored_call")
	h.ctrl.resume(&"focus")
	assert_int(_logs(h, "ignored_call")).is_equal(l0 + 1)
	h.ctrl.run()
	assert_int(_logs(h, "ignored_call")).is_equal(l0 + 2)
	h.ctrl.step()
	assert_int(_logs(h, "ignored_call")).is_equal(l0 + 3)
	assert_str(_st(h)).is_equal("PAUSED")
	h.ctrl.resume(&"menu")                                             # 있는 이유 — 로그 없음, 마지막 요청 모드(STEPPING)로
	assert_int(_logs(h, "ignored_call")).is_equal(l0 + 3)
	assert_str(_st(h)).is_equal("STEPPING")
	# WAITING 중 없는 이유 resume도 같다
	_tick(h)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")
	h.ctrl.resume(&"menu")
	assert_int(_logs(h, "ignored_call")).is_equal(l0 + 4)
	assert_str(_st(h)).is_equal("WAITING_PRESENTATION")


## R-β B12(PLAUSIBLE "멈춤" → 재현 시험 먼저) · C6-3: 결과 연출 완료 신호가 오지 않으면(죽은 표현기) ENDING에 머물지 않는다 —
## EC-W1과 같은 감시 시간(잘린 dt 누적, max(8000, 8000/속도))을 넘으면 경고 outcome_presentation_timeout → outcome_presented와 같은 처리
func test_ending_watchdog_finishes_without_outcome_signal() -> void:
	for speed: float in [1.0, 0.5]:
		var h := _harness()
		h.ctrl.set_speed(speed)
		_enter(h, "ENDING")
		var threshold_ticks: int = roundi(max(8000.0, 8000.0 / speed) / 100.0)
		var n0: float = h.ctrl.get_normalized_run_ms()
		_tick(h, threshold_ticks, 100)                                 # 감시 = 문턱 — "넘으면"이라 아직
		assert_str(_st(h)).override_failure_message("speed %s" % speed).is_equal("ENDING")
		assert_int(_logs(h, "outcome_presentation_timeout")).is_equal(0)
		assert_float(h.ctrl.get_normalized_run_ms()).is_equal(n0)      # ENDING은 시간 한도를 세지 않는다(LIM-T3)
		_tick(h, 1, 100)
		assert_int(_logs(h, "outcome_presentation_timeout")).is_equal(1)
		assert_str(_st(h)).is_equal("SUCCEEDED")
		assert_int(h.rec.finished.size()).is_equal(1)
		assert_object(h.rec.finished[0]).is_same(h.rec.concluded[0])
		h.rp.complete_all()                                            # 늦게 온 연출 완료 — 버림
		assert_int(h.rec.finished.size()).is_equal(1)
		assert_str(_st(h)).is_equal("SUCCEEDED")
	# 한 번에 2 s 점프는 250 ms로 자른다(EC-W2와 같은 누적)
	var h2 := _harness()
	_enter(h2, "ENDING")
	_tick(h2, 32, 2000)                                                # 32 × 250 = 8000
	assert_str(_st(h2)).is_equal("ENDING")
	_tick(h2, 1, 2000)
	assert_str(_st(h2)).is_equal("SUCCEEDED")
