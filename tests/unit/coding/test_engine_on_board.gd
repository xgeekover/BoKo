extends GdUnitTestSuite
## 실제 보드가 필요한 엔진 교차 케이스 25개(PHASE3_PLAN 부록 A — P3-G): REG-T10 · PV-T40 · VM-T30~T32·T38·T42~T44 ·
## EC-T02~T04·T12·T16~T19·T33·T34·T38 · DBG-T07·T08·T10 · INST-T01·T02. 이름·기대 = CODING_ENGINE §13 표.
## INST-T02 = 원형(P4-I2 — PHASE4_PLAN 부록 B-1): 입력 = 실제 평가 사슬(TestServices = 제품 CompositionRoot — StageManager → StageOutcomeService →
##   ProgressionService · MissionService · SaveManager, 실제 rewards.json·xp_levels.json) + 실제 W1 s01(res://modules)에서 ★3 기준 해답을 즉시 실행(둘러보기)으로
##   돌려 목표에 닿음 → StageResult·보상(stage_evaluated·reward_granted·RewardGrant)·진행(저장 stages·지갑·XP·미션·통계)이 생기지 않음 + EXPLORED·배너.
##   대조로 같은 세션에서 같은 해답을 Run하면 평가·보상·진행이 생긴다(사슬이 이어져 있음). 대역: InMemorySaveStorage·FakeClock·MemoryLogSink.
## 실물: BoardSimulation(BoardFixtures 텍스트 보드 → from_stage, 실제 Core 메커닉 표) · 실제 blocks.json(REG-T10은 픽스처
##   blocks_plus_turn_around.json) · ProgramInterpreter · ExecutionController · CommandDispatcher · ExecutionDebugger · StageSession(DBG-T07) ·
##   HeadlessRunner(EC-T38) · 제품 대체 구현 InstantPresenter·VirtualClock. 대역: FakeClock · RecordingPresenter(EC-T34 결과 연출 세기) ·
##   MemoryLogSink(tests/support), 시험 파일 안 기록용 하위 클래스(내부 클래스 — class_name 없음).

const P := preload("res://tests/support/program_builder.gd")
const BLOCKS_PATH := "res://core/data/blocks/blocks.json"
const EXT_BLOCKS_PATH := "res://tests/fixtures/blocks/blocks_plus_turn_around.json"
const ALL_PALETTE: Array[String] = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact",
		"repeat_times", "repeat_until", "repeat_forever", "if", "if_else", "sense_blocked", "sense_item", "sense_goal",
		"logic_not", "logic_and", "logic_or", "variable_set", "variable_change", "value_variable", "value_number"]
const END_STATES: Array[ExecutionController.State] = [ExecutionController.State.SUCCEEDED, ExecutionController.State.FAILED,
		ExecutionController.State.STOPPED, ExecutionController.State.EXPLORED]
## INST-T02 원형 입력: 실제 W1 모듈 루트 · s01(3×3 — 시작 (1,2) 북쪽, 깃발 (1,0))
const W1_ROOT: String = "res://modules"
const W1_S01: StringName = &"adventure_island.s01"
const W1_S01_GOAL: Vector2i = Vector2i(1, 0)


## 명령 결과 이벤트를 기록하는 보드(실제 BoardSimulation을 감쌈 — 동작은 그대로)
class TapWorld:
	extends ProgramWorldPort
	var inner: BoardSimulation
	var events: Array = []
	var applied: int = 0

	func _init(p_inner: BoardSimulation) -> void:
		inner = p_inner

	func sense(sensor: StringName) -> SenseResult:
		return inner.sense(sensor)

	func apply_command(command: Command) -> CommandOutcome:
		applied += 1
		var o: CommandOutcome = inner.apply_command(command)
		for e: SimulationEvent in o.events:
			events.append(e.to_dict())
		return o

	func evaluate_goals() -> Array[GoalStatus]:
		return inner.evaluate_goals()

	func snapshot() -> BoardSnapshot:
		return inner.snapshot()

	func restore(snapshot: BoardSnapshot) -> void:
		inner.restore(snapshot)

	func state_key() -> String:
		return inner.state_key()


## VM 시작(begin_run) 수를 센다
class CountingDebugger:
	extends ExecutionDebugger
	var runs: int = 0
	var steps: int = 0

	func begin_run(generation: int, program: ProgramModel, registry: BlockRegistry, exploration: bool = false) -> void:
		runs += 1
		super.begin_run(generation, program, registry, exploration)

	func on_step(result: StepResult, vm: ProgramInterpreter) -> void:
		steps += 1
		super.on_step(result, vm)


class CountingPresenter:
	extends InstantPresenter
	var presents: int = 0
	var outcomes: Array = []

	func present(events: Array[SimulationEvent], generation: int, command_seq: int) -> void:
		presents += 1
		super.present(events, generation, command_seq)

	func present_outcome(success: bool, failure: FailureInfo, generation: int) -> void:
		outcomes.append([success, failure])
		super.present_outcome(success, failure, generation)


class Rig:
	extends RefCounted
	var stage: StageDefinition = null
	var world: TapWorld = null
	var clock: FakeClock = FakeClock.new()
	var presenter: CountingPresenter = CountingPresenter.new()
	var dispatcher: CommandDispatcher = null
	var debugger: CountingDebugger = CountingDebugger.new()
	var ctrl: ExecutionController = null
	var palette: PaletteSpec = null
	var limits: ExecutionLimits = ExecutionLimits.core_defaults()
	var concluded: Array[RunReport] = []
	var finished: Array[RunReport] = []
	var banners: Array[int] = []

	func on_concluded(r: RunReport) -> void:
		concluded.append(r)

	func on_finished(r: RunReport) -> void:
		finished.append(r)

	func on_banner(g: int) -> void:
		banners.append(g)

	func program_of(d: Dictionary) -> ProgramModel:
		var r: Result = ProgramModel.from_dict(d)
		return r.value if r.ok else null

	func prepare(program: Dictionary) -> Array[ValidationIssue]:
		var opts := RunOptions.new()
		opts.goal_evaluate = stage.goal_evaluate()
		return ctrl.prepare(program_of(program), world, limits, palette, opts)

	## tick 루프로 끝 상태까지(InstantPresenter — 같은 호출 안 완료)
	func run_to_end(guard: int = 100000) -> RunReport:
		for i: int in range(guard):
			if END_STATES.has(ctrl.get_state()):
				break
			clock.advance(16)
			ctrl.tick(0.016)
		return ctrl.get_last_report()

	func run(program: Dictionary) -> RunReport:
		var issues: Array[ValidationIssue] = prepare(program)
		if ProgramValidator.has_errors(issues):
			return null
		ctrl.run()
		return run_to_end()


var _reg: BlockRegistry = null


func _registry(path: String = BLOCKS_PATH) -> BlockRegistry:
	if path == BLOCKS_PATH and _reg != null:
		return _reg
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(path))).is_equal(OK)
	var reg := BlockRegistry.new(CoreInfo.core_version())
	assert_bool(reg.register_catalog(j.data).ok).is_true()
	reg.freeze()
	if path == BLOCKS_PATH:
		_reg = reg
	return reg


func _palette(blocks: Array = ALL_PALETTE) -> Dictionary:
	return {"blocks": blocks.duplicate(), "max_variables": 2}


## 시험 보드 + 실제 BoardSimulation + 실제 컨트롤러 조립(StageSession.bind_presenter와 같은 부품)
func _rig(rows: Array, goals: Array = [], extra: Dictionary = {}, registry: BlockRegistry = null) -> Rig:
	var e: Dictionary = extra.duplicate(true)
	if not e.has("palette"):
		e["palette"] = _palette()
	var r := Rig.new()
	r.stage = BoardFixtures.stage(PackedStringArray(rows), goals, e)
	assert_object(r.stage).override_failure_message("fixture stage invalid").is_not_null()
	var sim: Result = BoardSimulation.from_stage(r.stage, BoardFixtures.core_mechanics())
	assert_bool(sim.ok).override_failure_message(str(sim.error.message if not sim.ok else "")).is_true()
	r.world = TapWorld.new(sim.value)
	r.dispatcher = CommandDispatcher.new(r.presenter)
	r.ctrl = ExecutionController.new(registry if registry != null else _registry(), r.dispatcher, r.debugger, r.clock)
	var pr: Result = PaletteSpec.from_dict(r.stage.palette)
	r.palette = pr.value
	r.ctrl.run_concluded.connect(r.on_concluded)
	r.ctrl.run_finished.connect(r.on_finished)
	r.ctrl.exploration_goals_reached.connect(r.on_banner)
	return r


static func _types(events: Array) -> Array:
	var out: Array = []
	for e: Variant in events:
		out.append(String((e as Dictionary)["type"]))
	return out


static func _code(report: RunReport) -> String:
	return String(report.failure.code) if report != null and report.failure != null else ""


# ================================================================================================ REG · PV
## @test-id REG-T10
func test_extension_block_data_only() -> void:
	var reg: BlockRegistry = _registry(EXT_BLOCKS_PATH)
	assert_object(reg.get_block(&"turn_around")).is_not_null()
	# 팔레트(디버그 플래그)에 나타남
	var flags := PaletteFlags.new()
	flags.debug_build = true
	var pal_spec: PaletteSpec = PaletteSpec.from_dict({"blocks": ["move_forward", "turn_around"]}).value
	var items: Array[PaletteItem] = reg.build_palette(pal_spec, ProgramModel.new(), flags)
	var ids: Array = items.map(func(i: PaletteItem) -> String: return String(i.block_id))
	assert_array(ids).contains(["turn_around"])
	# [turn_around] 검증 통과(디버그 — 실험 블록 허용)
	var r: Rig = _rig(["E→ . ."], [], {"palette": {"blocks": ["move_forward", "turn_around"]}}, reg)
	r.ctrl.allow_experimental = true
	var prog: Dictionary = P.main([{"block_id": "turn_around", "params": {"times": 2}}])
	assert_array(r.prepare(prog).filter(func(i: ValidationIssue) -> bool: return i.severity == &"error")).is_empty()
	# 실행 시 turn{right} 단위 2개
	r.ctrl.run()
	var rep: RunReport = r.run_to_end()
	assert_str(String(rep.ended_by)).is_equal("finished")
	assert_int(rep.commands_executed).is_equal(2)
	assert_array(_types(r.world.events)).is_equal(["actor_turned", "actor_turned"])
	for e: Variant in r.world.events:
		assert_str(String((e as Dictionary)["turn"])).is_equal("right")
	assert_str(String(rep.final_snapshot.actor["facing"])).is_equal("W")             # E → S → W
	# 엔진 코드 변경 없음: 실행 엔진 소스 어디에도 이 블록 ID가 없다(데이터만으로 추가 — CE §2.7 A)
	for dir_path: String in ["res://core/domain/coding/", "res://core/application/coding/", "res://core/domain/board/"]:
		for f: String in DirAccess.get_files_at(dir_path):
			if f.ends_with(".gd"):
				assert_bool(FileAccess.get_file_as_string(dir_path + f).contains("turn_around")) \
						.override_failure_message(dir_path + f).is_false()


## @test-id PV-T40
func test_errors_never_reach_interpreter() -> void:
	var r: Rig = _rig(["E→ . . G"], [{"type": "reach"}], {"palette": _palette(["move_forward", "turn_left"])})
	var bad: Dictionary = P.main([P.move(1), P.jump()])                               # jump는 팔레트 밖 = 오류
	var issues: Array[ValidationIssue] = r.prepare(bad)
	assert_bool(ProgramValidator.has_errors(issues)).is_true()                        # prepare가 오류 반환
	r.ctrl.run()
	r.ctrl.step()
	for i: int in range(20):
		r.clock.advance(16)
		r.ctrl.tick(0.016)
	assert_int(r.debugger.runs).is_equal(0)                                           # VM 시작 0
	assert_int(r.debugger.steps).is_equal(0)
	assert_int(r.presenter.presents).is_equal(0)                                      # 디스패치 0
	assert_int(r.world.applied).is_equal(0)
	assert_int(r.ctrl.get_state()).is_equal(ExecutionController.State.IDLE)


# ================================================================================================ VM (보드)
## @test-id VM-T30
func test_endless_loop_turn_cycle() -> void:
	var r: Rig = _rig(["E→ . ."])
	var rep: RunReport = r.run(P.main([P.forever([P.right()])]))
	assert_str(_code(rep)).is_equal("endless_loop")
	assert_int(rep.commands_executed).is_equal(4)                                     # 시제품 T2와 같음


## @test-id VM-T31
func test_endless_loop_no_false_positive() -> void:
	var r: Rig = _rig(["E→ . ."])
	var prog: Dictionary = P.main([P.forever([P.change_var("v1", 1), P.right()])], [],
			[{"variable_id": "v1", "label": "칸", "initial": 0}])
	var rep: RunReport = r.run(prog)
	assert_str(_code(rep)).is_equal("command_limit")                                  # 변수가 바뀌므로 무한 반복 아님
	assert_int(rep.commands_executed).is_equal(r.limits.max_commands)


## @test-id VM-T32
func test_endless_loop_repeat_until() -> void:
	var r: Rig = _rig(["E→ # .", ". . G"], [{"type": "reach"}])
	var prog: Dictionary = P.main([P.until(P.goal(), [P.left()])])
	var rep: RunReport = r.run(prog)
	assert_str(_code(rep)).is_equal("endless_loop")
	assert_str(rep.failure.node_id).is_equal("n1")                                    # node = 그 반복


## @test-id VM-T38
func test_determinism_100_runs() -> void:
	var rows: Array = ["E→ . . #", "# # . #", "G . . #"]
	var prog: Dictionary = P.main([P.until(P.goal(), [P.if_else(P.blocked(), [P.right()], [P.move(1)])])])
	var first: Dictionary = {}
	for k: int in range(100):
		var r: Rig = _rig(rows, [{"type": "reach"}])
		var rep: RunReport = r.run(prog)
		var trace: Array = []
		for t: TraceEntry in rep.trace:
			trace.append(t.to_dict())
		var got: Dictionary = {"events": r.world.events, "trace": trace, "steps": rep.steps_executed,
				"commands": rep.commands_executed, "snap": rep.final_snapshot.to_dict(), "ended": String(rep.ended_by)}
		if k == 0:
			first = got
			assert_str(String(rep.ended_by)).is_equal("finished")
			assert_object(rep.failure).is_null()
			assert_int(rep.commands_executed).is_equal(8)
		else:
			assert_dict(got).override_failure_message("run %d differs" % k).is_equal(first)


## @test-id VM-T42
func test_tick_counts_unit_commands_only() -> void:
	# ① move_forward(3) → tick 3
	var a: RunReport = _rig(["E→ . . . ."]).run(P.main([P.move(3)]))
	assert_int(a.final_snapshot.tick).is_equal(3)
	# ② wait → tick 1
	var b: RunReport = _rig(["E→ . ."]).run(P.main([P.wait()]))
	assert_int(b.final_snapshot.tick).is_equal(1)
	# ③ 감지·if·반복 머리는 0틱 — tick = 명령 수(목표 1칸 앞)
	var r3: Rig = _rig(["E→ G"], [{"type": "reach"}])
	var c: RunReport = r3.run(P.main([P.if_(P.blocked(), [P.left()]), P.until(P.goal(), [P.move(1)])]))
	assert_int(c.commands_executed).is_equal(1)
	assert_int(c.final_snapshot.tick).is_equal(c.commands_executed)
	# ④ move_forward(3), 2칸 앞 벽 → tick 2(이동 1 + 막힘 1, 건너뛴 3번째 단위 0)
	var d: RunReport = _rig(["E→ . # ."]).run(P.main([P.move(3)]))
	assert_int(d.final_snapshot.tick).is_equal(2)
	assert_int(d.commands_executed).is_equal(2)


## @test-id VM-T43
func test_endless_loop_cloud_wait_no_false_positive() -> void:
	var rows: Array = ["E→ c(4,2,1) ."]                                                # s10 구름: 틱 0·3·4·7 있음, 1·2·5·6 없음
	var r: Rig = _rig(rows)
	var prog: Dictionary = P.main([P.until(P.not_(P.blocked()), [P.wait()]), P.move(1)])
	var rep: RunReport = r.run(prog)
	assert_str(_code(rep)).is_equal("")                                               # endless_loop 아님
	assert_str(String(rep.ended_by)).is_equal("finished")
	assert_int(rep.commands_executed).is_equal(3)                                     # wait 2 + move 1
	assert_array(_types(r.world.events).filter(func(t: String) -> bool: return t == "actor_moved")).has_size(1)
	assert_vector(Vector2i(rep.final_snapshot.actor["cell"])).is_equal(Vector2i(1, 0)) # 구름 위
	# 대조(회귀 방지): 열쇠에서 tick mod L을 빼면(옛 열쇠 — 스냅숏에서 tick만 뺀 정규 직렬화) 같은 입력이 머리 3에서 같은 열쇠가 된다
	var sim: BoardSimulation = BoardFixtures.simulation(PackedStringArray(rows))
	var old_keys: Array[String] = []
	var new_keys: Array[String] = []
	for head: int in range(3):
		var d: Dictionary = sim.snapshot().to_dict()
		d.erase("tick")
		old_keys.append(JSON.stringify(d, "", true))
		new_keys.append(sim.state_key())
		var cmd := Command.new()
		cmd.command = &"wait"
		cmd.seq = head + 1
		sim.apply_command(cmd)
	assert_str(old_keys[2]).is_equal(old_keys[1])                                     # 옛 열쇠 = 머리 3에서 endless_loop
	assert_str(new_keys[2]).is_not_equal(new_keys[1])                                 # tick mod L이 들어가 다르다


## @test-id VM-T44
func test_endless_loop_detected_with_cloud_cycle() -> void:
	# 구름 하나(period 4 → L = 4): 명령 4개 뒤 endless_loop(머리 5 = 틱 4 ≡ 0)
	var r: Rig = _rig(["E→ c(4,2,1) #"])
	var rep: RunReport = r.run(P.main([P.forever([P.wait()])]))
	assert_str(_code(rep)).is_equal("endless_loop")
	assert_int(rep.commands_executed).is_equal(4)
	# 구름 둘(period 4·6 → L = 12): 명령 12개 뒤 endless_loop
	var r2: Rig = _rig(["E→ c(4,2,1) c(6,3,0)"])
	var rep2: RunReport = r2.run(P.main([P.forever([P.wait()])]))
	assert_str(_code(rep2)).is_equal("endless_loop")
	assert_int(rep2.commands_executed).is_equal(12)


# ================================================================================================ EC (보드)
## @test-id EC-T02
func test_prepare_errors_block_run() -> void:
	var r: Rig = _rig(["E→ . . G"], [{"type": "reach"}])
	var bad: Dictionary = P.main([P.move(1), P.move(12)])                             # steps 범위(1~9) 밖 = 오류
	var issues: Array[ValidationIssue] = r.prepare(bad)
	assert_bool(ProgramValidator.has_errors(issues)).override_failure_message(str(issues.map(
			func(i: ValidationIssue) -> String: return String(i.code)))).is_true()   # 오류 반환
	r.ctrl.run()
	r.clock.advance(16)
	r.ctrl.tick(0.016)
	assert_int(r.ctrl.get_state()).is_equal(ExecutionController.State.IDLE)          # IDLE 유지
	assert_int(r.debugger.runs).is_equal(0)                                           # VM 시작 0
	assert_object(r.ctrl.get_last_report()).is_null()


## @test-id EC-T03
func test_run_success_finished() -> void:
	var r: Rig = _rig(["E→ . . G"], [{"type": "reach"}])
	var rep: RunReport = r.run(P.main([P.move(3)]))
	assert_int(r.ctrl.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_str(String(rep.ended_by)).is_equal("finished")
	assert_object(rep.failure).is_null()
	assert_int(r.finished.size()).is_equal(1)


## @test-id EC-T04
func test_run_goals_not_met() -> void:
	var r: Rig = _rig(["E→ . . . G"], [{"type": "reach"}])
	var rep: RunReport = r.run(P.main([P.right(), P.left(), P.move(2)]))             # 2칸 모자람
	assert_int(r.ctrl.get_state()).is_equal(ExecutionController.State.FAILED)
	assert_str(_code(rep)).is_equal("goals_not_met")
	assert_str(String(rep.failure.message_args["goal_type"])).is_equal("reach")
	assert_str(rep.failure.message_key).is_equal("core.fail.goals_not_met.reach")
	# P3-G 단계 3: StageEvaluator가 비워 둔 "어디서" — 마지막 블록(move = n3)·마지막 명령 seq를 컨트롤러가 채운다(CE §10.3·EC-G2)
	assert_str(rep.failure.node_id).is_equal("n3")
	assert_int(rep.failure.command_seq).is_equal(4)
	assert_vector(rep.failure.cell).is_equal(Vector2i(2, 0))


## @test-id EC-T12
func test_step_only_equals_run() -> void:
	var rows: Array = ["E→ . . #", "# # . #", "G . . #"]
	var prog: Dictionary = P.main([P.until(P.goal(), [P.if_else(P.blocked(), [P.right()], [P.move(1)])])])
	var run_r: Rig = _rig(rows, [{"type": "reach"}])
	var run_rep: RunReport = run_r.run(prog)
	var step_r: Rig = _rig(rows, [{"type": "reach"}])
	assert_bool(ProgramValidator.has_errors(step_r.prepare(prog))).is_false()
	var steps: int = 0
	for i: int in range(5000):
		var s: ExecutionController.State = step_r.ctrl.get_state()
		if END_STATES.has(s):
			break
		if s == ExecutionController.State.IDLE or s == ExecutionController.State.PAUSED:
			step_r.ctrl.step()
			steps += 1
		step_r.clock.advance(16)
		step_r.ctrl.tick(0.016)
	var step_rep: RunReport = step_r.ctrl.get_last_report()
	assert_int(steps).is_greater(10)
	assert_str(String(step_rep.mode)).is_equal("step")
	assert_dict(step_rep.final_snapshot.to_dict()).is_equal(run_rep.final_snapshot.to_dict())
	assert_array(step_r.world.events).is_equal(run_r.world.events)                   # 명령열·결과 동일
	assert_int(step_rep.commands_executed).is_equal(run_rep.commands_executed)
	assert_int(step_r.ctrl.get_state()).is_equal(run_r.ctrl.get_state())


## @test-id EC-T16
func test_forever_goal_check_per_command() -> void:
	var r: Rig = _rig(["E→ . . G . ."], [{"type": "reach"}])
	var rep: RunReport = r.run(P.main([P.forever([P.move(1)])]))
	assert_str(String(rep.ended_by)).is_equal("goals_met")
	assert_int(rep.commands_executed).is_equal(3)                                     # 3번째 명령 뒤, 4번째 없음
	assert_int(r.ctrl.get_state()).is_equal(ExecutionController.State.SUCCEEDED)


## @test-id EC-T17
func test_forever_goal_check_at_head() -> void:
	var r: Rig = _rig(["E→ . . G"], [{"type": "reach"}])
	var rep: RunReport = r.run(P.main([P.move(3), P.forever([P.right()])]))
	assert_str(String(rep.ended_by)).is_equal("goals_met")
	assert_array(_types(r.world.events).filter(func(t: String) -> bool: return t == "actor_turned")).is_empty()   # turn 0개
	assert_int(rep.commands_executed).is_equal(3)


## @test-id EC-T18
func test_on_goals_met_mode() -> void:
	var r: Rig = _rig(["E→ . . G . . ."], [{"type": "reach"}], {"evaluate": "on_goals_met"})
	var rep: RunReport = r.run(P.main([P.move(5)]))
	assert_str(String(rep.ended_by)).is_equal("goals_met")
	assert_int(rep.commands_executed).is_equal(3)                                     # 3번째 단위 뒤
	assert_vector(Vector2i(rep.final_snapshot.actor["cell"])).is_equal(Vector2i(3, 0))


## @test-id EC-T19
func test_on_program_end_mode() -> void:
	var r: Rig = _rig(["E→ . . G . . ."], [{"type": "reach"}])
	var rep: RunReport = r.run(P.main([P.move(5)]))
	assert_str(_code(rep)).is_equal("goals_not_met")                                  # 지나쳐서 목표 미달
	assert_int(rep.commands_executed).is_equal(5)
	assert_vector(Vector2i(rep.final_snapshot.actor["cell"])).is_equal(Vector2i(5, 0))


## @test-id EC-T33
func test_no_tick_after_program_end() -> void:
	# 보코 앞 구름(c(4,2,0): 틱 0·1 있음, 2 없음 — 다음 틱 solid, 그다음 gone) = reach 목표 칸, on_program_end
	var r: Rig = _rig(["E→ c(4,2,0) ."], [{"type": "reach", "cell": [1, 0]}])
	var rec: Array[int] = []
	r.ctrl.state_changed.connect(func(s: ExecutionController.State) -> void:
		if s == ExecutionController.State.ENDING:
			rec.append(r.world.events.size()))
	var rep: RunReport = r.run(P.main([P.move(1)]))
	assert_int(r.ctrl.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_int(rep.final_snapshot.tick).is_equal(1)                                   # 끝난 뒤 틱이 넘어가지 않음
	assert_array(_types(r.world.events).filter(func(t: String) -> bool: return t == "actor_fell")).is_empty()
	assert_int(rec.size()).is_equal(1)
	assert_int(r.world.events.size()).is_equal(rec[0])                                # ENDING 동안 이벤트 0
	assert_int(r.world.inner.get_tick()).is_equal(1)


## @test-id EC-T34
func test_cloud_vanish_failure_report() -> void:
	var r: Rig = _rig(["G c(4,2,1) ."], [], {"start": {"cell": [1, 0], "facing": "E"}})   # 보코가 s10 구름 위(틱 1에 사라짐)
	var rep: RunReport = r.run(P.main([P.wait()]))
	assert_int(r.ctrl.get_state()).is_equal(ExecutionController.State.FAILED)
	assert_str(String(rep.ended_by)).is_equal("failed")
	assert_str(_code(rep)).is_equal("fell_void")
	assert_str(rep.failure.message_key).is_equal("core.fail.fell_void.vanish")
	assert_str(rep.failure.node_id).is_equal("n1")                                    # wait 블록
	assert_vector(rep.failure.cell).is_equal(Vector2i(1, 0))                          # 선 칸
	assert_int(rep.commands_executed).is_equal(1)
	assert_int(r.presenter.outcomes.size()).is_equal(1)                               # present_outcome(false, …) 1회
	assert_bool(r.presenter.outcomes[0][0]).is_false()


## @test-id EC-T38
func test_headless_nominal_time_bounds() -> void:
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . . . . . . . . . G"]), [{"type": "reach"}],
			{"palette": _palette()})
	var prog: ProgramModel = P.program(P.main([P.move(1), P.move(1), P.move(1), P.move(1), P.move(1), P.move(1), P.move(1),
			P.move(1), P.move(1), P.move(1)]))
	var runner := HeadlessRunner.new(_registry(), BoardFixtures.core_mechanics())
	var ample: RunReport = runner.run(st, prog, ExecutionLimits.core_defaults())
	assert_str(String(ample.ended_by)).is_equal("finished")
	assert_int(ample.commands_executed).is_equal(10)
	var t: int = ample.duration_ms
	assert_int(t % 100).is_equal(0)
	assert_int(t).is_greater_equal(10 * 700)                                          # 10 × (600 + 100) + 100 × 루프 수
	var lim_low: ExecutionLimits = ExecutionLimits.merge(ExecutionLimits.core_defaults(), {"max_run_ms": t - 1}).value
	var low: RunReport = runner.run(st, prog, lim_low)
	assert_str(_code(low)).is_equal("time_limit")                                     # T − 1: 넘음
	var lim_eq: ExecutionLimits = ExecutionLimits.merge(ExecutionLimits.core_defaults(), {"max_run_ms": t}).value
	var eq: RunReport = runner.run(st, prog, lim_eq)
	assert_str(String(eq.ended_by)).is_equal("finished")                              # T: 경계는 "넘으면"
	assert_object(eq.failure).is_null()
	# 명령마다 VirtualClock 증가: 컨베이어 2칸에 실려 가는 명령 600 + 2 × 500 + 100 · 떨어지는 명령 1500 + 100(LIM-T6)
	var belts: Array = [{"id": "b1", "type": "conveyor", "cell": [1, 0], "params": {"dir": "E"}},
			{"id": "b2", "type": "conveyor", "cell": [2, 0], "params": {"dir": "E"}}]
	assert_int(_nominal_of(["E→ . . . ."], {"entities": belts})).is_equal(600 + 2 * 500 + 100)
	assert_int(_nominal_of(["E→ _"], {})).is_equal(1500 + 100)


## 명령 1개(move_forward)를 제품 InstantPresenter(+ VirtualClock)로 표현할 때 시계가 앞당겨진 양
func _nominal_of(rows: Array, extra: Dictionary) -> int:
	var sim: BoardSimulation = BoardFixtures.simulation(PackedStringArray(rows), [], extra)
	var clock := VirtualClock.new()
	var ip := InstantPresenter.new(clock)
	var cmd := Command.new()
	cmd.command = &"move"
	cmd.args = {"direction": "forward"}
	cmd.seq = 1
	var out: CommandOutcome = sim.apply_command(cmd)
	var before: int = clock.now_msec()
	ip.present(out.events, 1, 1)
	return clock.now_msec() - before


# ================================================================================================ DBG (보드)
## @test-id DBG-T07
func test_explanation_never_reveals_solution() -> void:
	var solution: Dictionary = P.main([P.move(1), P.jump(), P.jump(), P.move(1)])
	var extra: Dictionary = {"palette": _palette(), "heights": ["00100"]}
	var sd: Dictionary = BoardFixtures.stage_dict(PackedStringArray(["E→ . . . G"]), [{"type": "reach"}], extra)
	sd["hints"] = [{"level": 1, "text_key": "fixture.stage.board.hint.1"}, {"level": 2, "text_key": "fixture.stage.board.hint.2"},
			{"level": 3, "text_key": "fixture.stage.board.hint.3", "reveal_solution_prefix": 1}]
	sd["reference_solutions"] = [{"solution_id": "best", "program": solution, "expect": {"success": true}}]
	var st: StageDefinition = StageDefinition.from_dict(sd).value
	var world: BoardSimulation = BoardSimulation.from_stage(st, BoardFixtures.core_mechanics()).value
	var child: Dictionary = P.main([P.move(2)])                                       # 아이 프로그램: 벽처럼 높은 칸에 부딪혀 목표 미달
	var session := StageSession.new(st, &"fixture", P.program(child), world, AttemptInfo.new(), 1)
	session.attach_engine(_registry(), BoardFixtures.core_mechanics(), FakeClock.new(), null)
	var ctrl: ExecutionController = session.bind_presenter(InstantPresenter.new())
	assert_bool(ProgramValidator.has_errors(session.prepare())).is_false()
	ctrl.run()
	for i: int in range(1000):
		if END_STATES.has(ctrl.get_state()):
			break
		ctrl.tick(0.016)
	var rep: RunReport = ctrl.get_last_report()
	assert_object(rep.failure).is_not_null()
	var e: FailureExplanation = session.get_debugger().explain(rep.failure)
	assert_int(int(e.suggest["hint_level"])).is_equal(1)                              # 다음 미개봉 단계 = 1
	_assert_no_solution(e, child, solution)
	assert_bool(session.request_hint().ok).is_true()                                  # 1단계를 열면
	assert_int(int(session.get_debugger().explain(rep.failure).suggest["hint_level"])).is_equal(2)
	session.request_hint()
	session.request_hint()
	var after_all: FailureExplanation = session.get_debugger().explain(rep.failure)
	assert_int(int(after_all.suggest["hint_level"])).is_equal(0)                      # 모두 열었으면 제안 없음
	_assert_no_solution(after_all, child, solution)
	ctrl.close()


## 설명(화면 모델)이 기준 해답을 싣지 않는다: 가리키는 블록은 아이 프로그램의 것, 해답만의 블록 종류·해답 키 없음
func _assert_no_solution(e: FailureExplanation, child: Dictionary, solution: Dictionary) -> void:
	assert_array(e.suggest.keys()).contains_exactly_in_any_order(["try_step", "hint_level"])
	if not e.node_id.is_empty():
		assert_object(P.program(child).find_node(e.node_id)).is_not_null()
	var text: String = JSON.stringify({"m": e.message_args, "k": [e.message_key, e.tip_key, e.cheer_key],
			"b": [String(e.board_marker), String(e.block_marker)]})
	assert_bool(text.contains("jump")).is_false()                                     # 해답에만 있는 블록
	assert_bool(text.contains("solution")).is_false()
	assert_bool(text.contains(JSON.stringify(solution["main"]))).is_false()


## @test-id DBG-T08
func test_path_cells() -> void:
	var belts: Array = [{"id": "b1", "type": "conveyor", "cell": [1, 0], "params": {"dir": "E"}}]
	var r: Rig = _rig(["E→ . . . . ."], [], {"heights": ["000100"], "entities": belts})
	var rep: RunReport = r.run(P.main([P.move(1), P.jump(), P.jump()]))
	assert_str(String(rep.ended_by)).override_failure_message(str(_types(r.world.events))).is_equal("finished")
	var expect: Array[Vector2i] = []
	var kinds: Dictionary = {}
	for e: Variant in r.world.events:
		var d: Dictionary = e
		if ["actor_moved", "actor_jumped", "actor_conveyed"].has(String(d["type"])):
			expect.append(MsgCodec.cell_from_json(d["to"]))
			kinds[String(d["type"])] = true
	assert_array(kinds.keys()).contains_exactly_in_any_order(["actor_moved", "actor_jumped", "actor_conveyed"])
	assert_array(r.debugger.get_path_cells()).is_equal(expect)                        # 칸 순서 = 이벤트 순서


## @test-id DBG-T10
func test_cloud_sense_explanation() -> void:
	# 다음 틱 gone(c(4,2,1): 틱 0 있음, 1 없음) → 막힘(void.cloud) / 다음 틱 solid(c(4,2,0): 틱 1 있음) → 열림(clear.cloud)
	for case: Array in [["E→ c(4,2,1) .", "core.debug.sense.blocked.void.cloud", true],
			["E→ c(4,2,0) .", "core.debug.sense.blocked.clear.cloud", false]]:
		var r: Rig = _rig([String(case[0])])
		var rep: RunReport = r.run(P.main([P.if_(P.blocked(), [P.wait()])]))
		assert_str(String(rep.ended_by)).is_equal("finished")
		var ce: ConditionExplanation = r.debugger.get_condition_explanation("n1")
		assert_object(ce).is_not_null()
		assert_bool(ce.value).is_equal(bool(case[2]))
		var node: Dictionary = ce.nodes.filter(func(n: Dictionary) -> bool: return String(n["block_id"]) == "sense_blocked")[0]
		assert_str(String(node["reason_key"])).is_equal(String(case[1]))
		assert_int(int((node["args"] as Dictionary)["tick"])).is_equal(1)                # 현재(0) + 1
		assert_str(String((node["args"] as Dictionary)["entity_id"])).is_equal("cloud_1")  # 구름 엔티티 반짝 대상


# ================================================================================================ INST
## @test-id INST-T01
func test_instant_equals_single_block_run() -> void:
	for block: Dictionary in [P.move(1), P.back(1), P.left(), P.right(), P.jump(), P.wait(), P.interact()]:   # L1 7종
		_instant_vs_run(block)


func _instant_vs_run(block: Dictionary) -> void:
	var rows: Array = [". . .", ". E@ .", ". . ."]
	var extra: Dictionary = {"heights": ["000", "001", "000"], "entities": [{"id": "gem_1", "type": "gem", "cell": [1, 1]}]}
	# 즉시 실행(처음 상태에서 블록 X)
	var a: Rig = _rig(rows, [], extra)
	a.prepare(P.main([]))                                                             # 보드·처음 상태를 잡는다(빈 프로그램)
	var x: Dictionary = P.main([block])
	var issues: Array[ValidationIssue] = a.ctrl.instant_run(P.program(x))
	assert_bool(ProgramValidator.has_errors(issues)).is_false()
	a.run_to_end()
	var instant_rep: RunReport = a.ctrl.get_last_report()
	# main = [X] Run
	var b: Rig = _rig(rows, [], extra)
	var run_rep: RunReport = b.run(x)
	assert_array(a.world.events).override_failure_message(str(block)).is_equal(b.world.events)
	assert_dict(instant_rep.final_snapshot.to_dict()).is_equal(run_rep.final_snapshot.to_dict())
	assert_str(String(instant_rep.started_by)).is_equal("instant")
	assert_bool(instant_rep.exploration).is_true()
	assert_int(a.world.events.size()).is_greater(0)


## @test-id INST-T02
## 즉시 실행으로 목표 충족 → StageResult 없음, 상태 EXPLORED, 배너 신호(CODING_ENGINE §13). 실제 평가 사슬에 연결된 세션(StageManager.open_stage —
## run_concluded → StageManager → StageOutcomeService)에서 돌리고, 평가·보상·진행·저장 어느 것도 생기지 않음을 사슬 출구마다 본다(ST-2)
func test_instant_never_succeeds() -> void:
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	var log_sink := MemoryLogSink.new()
	var s: AppServices = TestServices.build({"clock": clock, "save_storage": storage, "real_catalogs": true, "log": log_sink,
			"module_sources": [ResModuleSource.new(W1_ROOT)]})
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.modules.discover_all()
	assert_str(String(s.save.load_or_create().status)).is_equal("created_new")
	var opened: Result = s.stage_manager.open_stage(W1_S01)                           # 평가 사슬이 붙은 세션(공개 경로)
	assert_bool(opened.ok).override_failure_message(str(s.modules.get_report().to_dict())).is_true()
	var session: StageSession = opened.value
	var mission: StringName = session.stage.mission_id
	var concluded: Array[RunReport] = []
	session.run_concluded.connect(func(rep: RunReport) -> void: concluded.append(rep))
	var evaluated: Array[StageResult] = []
	s.stage_manager.stage_evaluated.connect(func(res: StageResult, _g: RewardGrant) -> void: evaluated.append(res))
	var grants: Array[RewardGrant] = []
	s.events.reward_granted.connect(func(g: RewardGrant) -> void: grants.append(g))
	var changes: Array[ProgressChange] = []
	s.events.progress_changed.connect(func(ch: ProgressChange) -> void: changes.append(ch))
	var ctrl: ExecutionController = session.bind_presenter(InstantPresenter.new())  # 제품 headless 표현(즉시 완료)
	var banners: Array[int] = []
	ctrl.exploration_goals_reached.connect(func(g: int) -> void: banners.append(g))
	session.prepare()                                    # 보드·처음 상태를 잡는다(편집 원본 = 빈 프로그램 — Run은 막혀도 즉시 실행은 된다, INST-T01과 같음)
	assert_int(ctrl.get_state()).is_equal(ExecutionController.State.IDLE)
	var reference: Dictionary = {}
	for sol: Dictionary in session.stage.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(e.get("success", false)) and int(e.get("stars", 0)) == 3:
			reference = sol.get("program", {}) as Dictionary
			break
	assert_bool(reference.is_empty()).is_false()
	var doc_before: Dictionary = s.save.get_data().to_dict()
	var writes_before: int = storage.write_ops_for(SaveManager.DOC)
	# 즉시 실행으로 목표 충족(★3 기준 해답 — Run이었다면 성공·별 3)
	assert_bool(ProgramValidator.has_errors(ctrl.instant_run(P.program(reference)))).is_false()
	for i: int in range(1000):
		if END_STATES.has(ctrl.get_state()):
			break
		clock.advance(16)
		ctrl.tick(0.016)
	assert_int(ctrl.get_state()).is_equal(ExecutionController.State.EXPLORED)        # 상태 EXPLORED
	assert_array(banners).has_size(1)                                                 # 배너 신호
	var rep: RunReport = ctrl.get_last_report()
	assert_bool(rep.exploration).is_true()
	assert_object(rep.failure).is_null()
	assert_str(String(rep.started_by)).is_equal("instant")
	assert_vector(Vector2i(rep.final_snapshot.actor["cell"])).is_equal(W1_S01_GOAL)  # 목표(깃발)에 닿았다
	# StageResult 없음 — 사슬 입구(run_concluded)·출구(stage_evaluated)·보상(reward_granted)·진행 알림(progress_changed) 모두 0
	assert_array(concluded).is_empty()
	assert_array(evaluated).is_empty()
	assert_array(grants).is_empty()
	assert_array(changes).is_empty()
	# 진행 그대로: 스테이지 기록·attempts·지갑·XP·미션·통계(runs_total) — 저장 문서 전체가 같고 저장 쓰기 0
	var view: ProgressView = s.save.get_progress_view()
	assert_bool(view.has_stage_record(W1_S01)).is_false()
	assert_bool(view.is_stage_completed(W1_S01)).is_false()
	assert_int(view.get_stage_attempts(W1_S01)).is_equal(0)
	assert_int(view.get_coins()).is_equal(0)
	assert_int(view.get_xp_total()).is_equal(0)
	assert_dict(view.get_mission_record(mission)).is_equal((doc_before["progress"]["missions"] as Dictionary).get(String(mission), {}))
	assert_int(view.get_stat(&"runs_total")).is_equal(0)
	assert_dict(s.save.get_data().to_dict()).is_equal(doc_before)
	assert_int(storage.write_ops_for(SaveManager.DOC)).is_equal(writes_before)
	assert_bool(s.stage_manager.get_stage_card(&"adventure_island.s02").unlocked).is_false()   # 다음 스테이지도 열리지 않음
	# 평가 함수 자체도 즉시 실행 보고서를 거른다(ST-2)
	assert_object(StageEvaluator.evaluate(session.stage, rep, session.get_attempt_info().to_facts())).is_null()
	# 대조(사슬이 실제로 이어져 있음 — "없음"이 사슬 부재로 자명하지 않게): 같은 세션에서 같은 해답을 Run → 평가 1 · 보상 1 · 진행 반영
	var pm: ProgramModel = session.get_program()
	var src: ProgramModel = P.program(reference)
	var at := SlotAddress.new()
	at.slot = &"main"
	for k: int in range(src.get_main().size()):
		at.index = k
		assert_bool(pm.apply(EditOp.insert_node(src.get_main()[k].to_dict(), at)).ok).is_true()   # 편집 연산(편집기와 같은 길)
	assert_bool(ProgramValidator.has_errors(session.prepare())).is_false()
	ctrl.run()
	for i: int in range(1000):
		if END_STATES.has(ctrl.get_state()):
			break
		clock.advance(16)
		ctrl.tick(0.016)
	assert_int(ctrl.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_array(concluded).has_size(1)
	assert_array(evaluated).has_size(1)
	assert_bool(evaluated[0].success).is_true()
	assert_int(evaluated[0].stars).is_equal(3)
	assert_array(grants).has_size(1)
	assert_int(grants[0].coins).is_greater(0)                                         # 실제 보상 표(rewards.json)
	assert_bool(s.save.get_progress_view().is_stage_completed(W1_S01)).is_true()
	assert_array(banners).has_size(1)                                                 # 배너는 즉시 실행 때 1번뿐
	s.stage_manager.close_stage(&"leave")
	s.dispose()
	if s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()                           # DT-6
	TranslationServer.set_locale("ko")
	assert_array(log_sink.unconsumed_errors()).override_failure_message(str(log_sink.unconsumed_errors())).is_empty()
