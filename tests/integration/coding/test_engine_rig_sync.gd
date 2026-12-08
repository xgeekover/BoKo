extends GdUnitTestSuite
## IT-CE — Coding Engine ↔ Character Controller 연동(TEST_PLAN §3.4, REQ-TEST-008). P3-G 단계 3.
## IT-CE-01·IT-CE-15 = 원형(P4-I2 — PHASE4_PLAN 부록 B-1): 입력 = 실제 W1(res://modules/adventure_island) 12 스테이지(manifest stage_list 순서) ×
##   각 스테이지의 ★3 기준 해답(reference_solutions 중 expect.success ∧ stars 3), StageManager.open_stage 공개 경로 — 앞 스테이지 성공이 평가 사슬로
##   다음 스테이지를 연다(잠금 우회 없음). 나머지 IT-CE-02~14는 원형 그대로(시험 보드).
## 실물: PuzzleStage(puzzle_stage.tscn — BoardPresenter·ActorView·EntityView·BoardPresenterAdapter) + StageSession.bind_presenter가 만든
##   ExecutionController·CommandDispatcher·ExecutionDebugger + BoardSimulation + 리그(기본 = RigFactory가 만든 실제 절차 리그 core.rig.boko,
##   IT-CE-03·11·13만 대역 RecordingRig — tests/support). 프레임은 리그 도우미(puzzle_rig_harness.gd)가 결정적으로 진행한다
##   (FakeClock + Tween.custom_step + tick — 메모 N-G10). 칸 = 1 m(BoardView.CELL_SIZE), 높이 한 단 = 0.5 m(HEIGHT_STEP — C-10).

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const P := preload("res://tests/support/program_builder.gd")
const W1: StringName = &"adventure_island"
const W1_STAGE_COUNT: int = 12
const SENSE_PALETTE: Dictionary = {"blocks": ["move_forward", "turn_left", "turn_right", "jump", "wait", "interact", "repeat_until",
		"repeat_forever", "if", "sense_blocked", "sense_goal", "logic_not"]}

var _h: H = null


class EventTap:
	extends RefCounted
	var commands: Array[Array] = []        # 명령마다 이벤트 to_dict 목록
	var types: Array[Array] = []
	var started: Array[Array] = []         # [generation, seq]
	var completed: Array[Array] = []

	func on_started(events: Array[SimulationEvent], generation: int, command_seq: int) -> void:
		var ds: Array = []
		var ts: Array = []
		for e: SimulationEvent in events:
			ds.append(e.to_dict())
			ts.append(e.type)
		commands.append(ds)
		types.append(ts)
		started.append([generation, command_seq])

	func on_completed(generation: int, command_seq: int) -> void:
		completed.append([generation, command_seq])

	func flat() -> Array:
		var out: Array = []
		for c: Array in commands:
			out.append_array(c)
		return out


## HeadlessRunner 상속 대역(MT-119 — 상속 지점 _make_world): 같은 BoardSimulation을 감싸 명령 결과 이벤트를 기록
class RecordingWorld:
	extends ProgramWorldPort
	var inner: BoardSimulation
	var events: Array = []

	func _init(p_inner: BoardSimulation) -> void:
		inner = p_inner

	func sense(sensor: StringName) -> SenseResult:
		return inner.sense(sensor)

	func apply_command(command: Command) -> CommandOutcome:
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


class TapRunner:
	extends HeadlessRunner
	var world: RecordingWorld = null

	func _make_world(stage: StageDefinition) -> Result:
		var r: Result = super._make_world(stage)
		if not r.ok:
			return r
		world = RecordingWorld.new(r.value)
		return Result.success(world)


func after_test() -> void:
	if _h != null:
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


# ------------------------------------------------------------------------------------------------ 도우미
func _board(rows: Array, program: Dictionary, goals: Array = [], extra: Dictionary = {}, rig: CharacterRig = null) -> H:
	_h = H.new(self)
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(rows), goals, extra)
	assert_object(st).override_failure_message("fixture stage invalid").is_not_null()
	assert_object(_h.session_for(st, program)).override_failure_message("board could not be built").is_not_null()
	_h.mount(rig)
	return _h


func _tap(h: H) -> EventTap:
	var t := EventTap.new()
	h.presenter().command_started.connect(t.on_started)
	h.stage_node.get_adapter().presentation_completed.connect(t.on_completed)
	return t


func _snap_actor(h: H) -> Dictionary:
	return h.session.get_world().snapshot().actor


func _quiet_rig() -> RecordingRig:
	var r := RecordingRig.new()
	r.auto_finish = false
	return r


static func _rig_states(rig: RecordingRig) -> Array:
	var out: Array = []
	for c: Dictionary in rig.calls:
		if c["method"] == &"play_state" and (c["args"] as Array)[0] != &"idle":
			out.append([(c["args"] as Array)[0], (c["args"] as Array)[1]])
	return out


## W1 스테이지 목록(매니페스트 stage_list 순서) — 공개 질의 StageManager.list_stage_cards
func _w1_stage_ids(h: H) -> Array[StringName]:
	var out: Array[StringName] = []
	for c: StageCard in h.services.stage_manager.list_stage_cards(W1):
		out.append(c.stage_id)
	return out


## 그 스테이지의 ★3 기준 해답(expect.success ∧ stars 3 — 없으면 {})
static func _reference_program(session: StageSession) -> Dictionary:
	for sol: Dictionary in session.stage.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(e.get("success", false)) and int(e.get("stars", 0)) == 3:
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	return {}


# ------------------------------------------------------------------------------------------------ IT-CE
## @test-id IT-CE-01
## 원형 입력 = 실제 W1 12 스테이지 × ★3 기준 해답(stage_list 순서 — 앞 스테이지 성공이 다음을 연다)
func test_final_transform_matches_simulation() -> void:
	_h = H.new(self, true, H.W1_ROOT)
	var ids: Array[StringName] = _w1_stage_ids(_h)
	assert_int(ids.size()).is_equal(W1_STAGE_COUNT)
	for sid: StringName in ids:
		var opened: StageSession = _h.open_fixture_stage(sid)
		assert_object(opened).override_failure_message("open %s" % sid).is_not_null()
		var ref: Dictionary = _reference_program(opened)
		assert_bool(ref.is_empty()).override_failure_message("%s has no 3-star reference solution" % sid).is_false()
		var prog: Result = ProgramModel.from_dict(ref)
		assert_bool(prog.ok).is_true()
		assert_object(_h.open_fixture_stage(sid, ref)).override_failure_message("reopen %s" % sid).is_not_null()   # 다시 열어(앞 세션은
		# close_stage(&"next")) 편집 원본에 기준 해답을 편집 연산으로 넣는다
		assert_int(_h.session.get_program().node_count()).is_equal((prog.value as ProgramModel).node_count())
		_h.mount()
		assert_bool(_h.start(3.0)).override_failure_message("%s did not start" % sid).is_true()
		assert_int(_h.run_to_end()).override_failure_message("%s did not end" % sid).is_greater_equal(0)
		var c: ExecutionController = _h.controller()
		assert_int(c.get_state()).override_failure_message("%s state %s failure %s" % [sid, c.get_state(),
				c.get_last_report().failure.to_dict() if c.get_last_report().failure != null else {}]) \
				.is_equal(ExecutionController.State.SUCCEEDED)
		var fin: Dictionary = c.get_last_report().final_snapshot.actor
		assert_vector(_h.actor_cell()).override_failure_message("%s cell" % sid).is_equal(fin["cell"])
		assert_str(_h.actor_facing()).override_failure_message("%s facing" % sid).is_equal(String(fin["facing"]))
		_h.unmount()


## @test-id IT-CE-02
func test_vm_waits_for_each_presentation() -> void:
	var prog: Dictionary = P.main([P.move(1), P.move(1), P.right(), P.move(1), P.left()])
	var h: H = _board(["E→ . . .", ". . . .", ". . . ."], prog)
	var tap: EventTap = _tap(h)
	var entered: Array[int] = [0]
	h.controller().node_entered.connect(func(_id: String, _g: int) -> void: entered[0] += 1)
	assert_bool(h.start(3.0)).is_true()
	var waiting_frames: int = 0
	for i: int in range(2000):
		var c: ExecutionController = h.controller()
		if H.END_STATES.has(c.get_state()):
			break
		h.clock.advance(33)
		h.presenter().advance(0.033)
		var waiting: bool = c.get_state() == ExecutionController.State.WAITING_PRESENTATION
		var before: int = entered[0]
		var trace_before: int = h.session.get_debugger().get_trace().size()
		c.tick(0.033)
		if waiting:
			waiting_frames += 1
			assert_int(entered[0]).is_equal(before)                                   # 표현 중 VM 단계 증가 0
			assert_int(h.session.get_debugger().get_trace().size()).is_equal(trace_before)
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_int(waiting_frames).is_greater(5)
	assert_int(tap.started.size()).is_equal(5)
	assert_array(tap.completed.filter(func(x: Array) -> bool: return int(x[1]) >= 0)).is_equal(tap.started)   # present()마다 정확히 1회


## @test-id IT-CE-03
func test_event_to_rig_state_mapping() -> void:
	var rig: RecordingRig = _quiet_rig()
	var prog: Dictionary = P.main([P.move(1), P.interact(), P.left(), P.right(), P.jump()])
	var h: H = _board(["E→ . ."], prog, [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [2, 0]}],
			{"heights": ["001"], "entities": [{"id": "gem_1", "type": "gem", "cell": [1, 0]}]}, rig)
	assert_bool(h.start(3.0)).is_true()
	assert_int(h.run_to_end()).is_greater_equal(0)
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_array(_rig_states(rig)).is_equal([[&"walk", {}], [&"interact", {}], [&"turn", {"direction": &"left"}],
			[&"turn", {"direction": &"right"}], [&"jump", {"height_delta": 1}], [&"success", {}]])
	h.unmount()
	# 떨어짐: 같은 대응표의 fail(낙하 이벤트) → 결과 연출 fail
	var rig2: RecordingRig = _quiet_rig()
	h.session_for(BoardFixtures.stage(PackedStringArray(["E→ _"])), P.main([P.move(1)]))
	h.mount(rig2)
	assert_bool(h.start(3.0)).is_true()
	assert_int(h.run_to_end()).is_greater_equal(0)
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.FAILED)
	assert_array(_rig_states(rig2)).is_equal([[&"fail", {"kind": &"fall"}], [&"fail", {"kind": &"fall"}]])


## @test-id IT-CE-04
func test_bump_returns_to_cell() -> void:
	var rig: RecordingRig = _quiet_rig()
	var h: H = _board(["E→ #"], P.main([P.move(1)]), [], {}, rig)
	var start_pos: Vector3 = h.presenter().get_actor_view().position
	assert_bool(h.start(3.0)).is_true()
	var max_dx: float = 0.0
	for i: int in range(400):
		if H.END_STATES.has(h.controller().get_state()):
			break
		h.frame(10)
		max_dx = maxf(max_dx, h.presenter().get_actor_view().position.x - start_pos.x)
	assert_array(_rig_states(rig)).contains([[&"walk", {"bump": true}]])
	assert_float(max_dx).is_greater(0.1)                                          # 앞 칸 쪽으로 갔다가
	assert_float(h.presenter().get_actor_view().position.distance_to(start_pos)).is_less_equal(0.001)   # 원래 칸 가운데로
	assert_vector(Vector2i(_snap_actor(h)["cell"])).is_equal(Vector2i(0, 0))


## @test-id IT-CE-05
func test_jump_heights() -> void:
	var h: H = _board([". . ."], P.main([P.jump(), P.jump()]), [], {"heights": ["010"], "start": {"cell": [0, 0], "facing": "E"}})
	var tap: EventTap = _tap(h)
	var ys: Array[float] = []
	h.stage_node.get_adapter().presentation_completed.connect(func(_g: int, seq: int) -> void:
		if seq >= 0:
			ys.append(h.presenter().get_actor_view().position.y))
	assert_bool(h.start(3.0)).is_true()
	assert_int(h.run_to_end()).is_greater_equal(0)
	assert_int(tap.started.size()).is_equal(2)
	# 끝 y = h × 칸 높이 단위(BoardView.HEIGHT_STEP 0.5 m — C-10): 첫 점프 뒤 h1, 둘째 뒤 h0
	assert_array(ys).is_equal([1.0 * BoardView.HEIGHT_STEP, 0.0])
	assert_float(h.presenter().get_actor_view().position.y).is_equal_approx(float(int(_snap_actor(h)["h"])) * BoardView.HEIGHT_STEP, 1e-4)


## @test-id IT-CE-06
func test_conveyor_chain_presented_in_order() -> void:
	var belts: Array = [{"id": "belt_1", "type": "conveyor", "cell": [1, 0], "params": {"dir": "E"}},
			{"id": "belt_2", "type": "conveyor", "cell": [2, 0], "params": {"dir": "E"}}]
	var h: H = _board(["E→ . . ."], P.main([P.move(1)]), [], {"entities": belts})
	var tap: EventTap = _tap(h)
	var cells: Array[Vector2i] = []
	assert_bool(h.start(1.0)).is_true()
	for i: int in range(2000):
		if H.END_STATES.has(h.controller().get_state()):
			break
		h.frame(10)
		var c: Vector2i = h.actor_cell()
		if cells.is_empty() or cells[-1] != c:
			cells.append(c)
	assert_int(tap.types.size()).is_equal(1)
	assert_array(tap.types[0]).is_equal([SimulationEventTypes.ACTOR_MOVED, SimulationEventTypes.ACTOR_CONVEYED,
			SimulationEventTypes.ACTOR_CONVEYED])
	assert_array(cells).is_equal([Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)])   # 표현도 같은 순서
	assert_vector(h.actor_cell()).is_equal(Vector2i(_snap_actor(h)["cell"]))
	assert_vector(h.actor_cell()).is_equal(Vector2i(3, 0))


## @test-id IT-CE-07
func test_stop_mid_tween_syncs() -> void:
	var h: H = _board(["E→ . . . ."], P.main([P.move(3)]))
	var tap: EventTap = _tap(h)
	assert_bool(h.start(1.0)).is_true()
	for i: int in range(10):
		h.frame(20)                                   # 첫 걸음(0.45 s) 도중
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.WAITING_PRESENTATION)
	var mid: Vector3 = h.presenter().get_actor_view().position
	assert_float(mid.x).is_between(0.05, 0.95)
	var old_g: int = h.controller().get_generation()
	h.controller().stop()
	var sim_cell: Vector2i = Vector2i(_snap_actor(h)["cell"])
	assert_vector(h.actor_cell()).is_equal(sim_cell)                                  # 즉시 맞춤(sync_to)
	assert_vector(h.presenter().get_actor_view().position).is_equal(BoardView.cell_to_local(sim_cell, 0))
	var done_before: int = tap.completed.size()
	for i: int in range(200):
		h.frame(33)
	assert_int(tap.completed.size()).is_equal(done_before)                            # 이후 트윈 콜백 0
	assert_int(tap.completed.filter(func(x: Array) -> bool: return int(x[0]) == old_g).size()).is_equal(0)
	assert_int(h.presenter().get_active_count()).is_equal(0)
	assert_vector(h.actor_cell()).is_equal(sim_cell)
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.STOPPED)


## @test-id IT-CE-08
func test_reset_restores_initial_transform() -> void:
	var h: H = _board(["S↓ . .", ". . .", ". . ."], P.main([P.move(2), P.left(), P.move(2)]))
	var pos0: Vector3 = h.presenter().get_actor_view().position
	var yaw0: float = h.presenter().get_actor_view().get_yaw()
	assert_bool(h.start(3.0)).is_true()
	assert_int(h.run_to_end()).is_greater_equal(0)
	assert_vector(h.actor_cell()).is_equal(Vector2i(2, 2))
	h.controller().reset()
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.IDLE)
	assert_vector(h.presenter().get_actor_view().position).is_equal(pos0)
	assert_float(h.presenter().get_actor_view().get_yaw()).is_equal_approx(yaw0, 1e-5)
	assert_str(h.actor_facing()).is_equal("S")


## @test-id IT-CE-09
func test_speed_change_same_result() -> void:
	var rows: Array = ["E→ . . #", ". . . .", ". . . G"]
	var prog: Dictionary = P.main([P.move(3), P.right(), P.move(2), P.left(), P.move(1)])
	var results: Array[Dictionary] = []
	for mode: int in range(3):
		var h: H = _board(rows, prog, [{"type": "reach"}])
		var tap: EventTap = _tap(h)
		assert_bool(h.start(1.0 if mode == 0 else (3.0 if mode == 1 else 0.5))).is_true()
		var switched: bool = false
		for i: int in range(20000):
			if H.END_STATES.has(h.controller().get_state()):
				break
			if mode == 2 and not switched and tap.started.size() >= 2:
				h.controller().set_speed(2.0)                                       # 실행 중 0.5 → 2.0
				switched = true
			h.frame(33)
		results.append({"events": tap.flat(), "cell": h.actor_cell(), "facing": h.actor_facing(),
				"snap": h.controller().get_last_report().final_snapshot.to_dict(), "state": h.controller().get_state()})
		h.dispose()
		_h = null
	assert_int(results[0]["state"]).is_equal(ExecutionController.State.SUCCEEDED)
	for k: int in [1, 2]:
		assert_array(results[k]["events"]).is_equal(results[0]["events"])
		assert_vector(results[k]["cell"]).is_equal(results[0]["cell"])
		assert_str(results[k]["facing"]).is_equal(results[0]["facing"])
		assert_dict(results[k]["snap"]).is_equal(results[0]["snap"])
		assert_int(results[k]["state"]).is_equal(results[0]["state"])


## @test-id IT-CE-10
func test_scene_freed_mid_run_clean() -> void:
	var h: H = _board(["E→ . . . ."], P.main([P.move(4)]))
	assert_bool(h.start(1.0)).is_true()
	for i: int in range(5):
		h.frame(33)
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.WAITING_PRESENTATION)
	var adapter: BoardPresenterAdapter = h.stage_node.get_adapter()
	var reports: Array[RunReport] = []
	h.session.run_finished.connect(func(r: RunReport) -> void: reports.append(r))
	h.stage_node.queue_free()                                                         # 실행 중 씬 해제
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(adapter.is_alive()).is_false()
	h.clock.advance(1000)
	h.controller().tick(0.016)                                                        # 해제 뒤에도 안전(늦은 콜백 없음)
	h.services.stage_manager.get_session()
	# 세션 닫기 = 화면을 떠나는 모든 길의 정리(GM-4)와 같은 호출 — 여기서는 세션을 직접 만든 리그이므로 컨트롤러 close
	h.controller().close()
	assert_int(h.controller().get_state()).is_equal(ExecutionController.State.CLOSED)
	assert_int(reports.size()).is_equal(1)
	assert_str(String(reports[0].ended_by)).is_equal("stopped")
	assert_int(h.log_sink.count(BokoLog.Level.ERROR)).is_equal(0)


## @test-id IT-CE-11
func test_rig_swap_same_transforms() -> void:
	var rows: Array = ["E→ . .", ". . .", ". . G"]
	var prog: Dictionary = P.main([P.move(2), P.right(), P.move(2)])
	var out: Array[Array] = []
	for use_test_rig: bool in [false, true]:
		var h: H = _board(rows, prog, [{"type": "reach"}], {}, _quiet_rig() if use_test_rig else null)
		if not use_test_rig:
			assert_object(h.presenter().get_actor_view().get_rig()).is_not_null()            # 실제 절차 리그(RigFactory core.rig.boko)
			assert_bool(h.presenter().get_actor_view().get_rig() is RecordingRig).is_false()
		assert_bool(h.start(3.0)).is_true()
		assert_int(h.run_to_end()).is_greater_equal(0)
		var av: ActorView = h.presenter().get_actor_view()
		out.append([av.position, av.get_yaw(), h.controller().get_state()])
		h.dispose()
		_h = null
	assert_vector(out[1][0]).is_equal_approx(out[0][0], Vector3(1e-4, 1e-4, 1e-4))
	assert_float(out[1][1]).is_equal_approx(out[0][1], 1e-5)
	assert_int(out[1][2]).is_equal(out[0][2])


## @test-id IT-CE-12
func test_timed_platform_visual_matches_tick() -> void:
	var h: H = _board(["E→ c(4,2,1) G"], P.main([P.wait(), P.wait(), P.wait(), P.wait(), P.wait()]))
	var tap: EventTap = _tap(h)
	var ev: EntityView = h.presenter().get_entity_view("cloud_1")
	var changes: Array[int] = [0]
	var last_state: Array[StringName] = [ev.state]
	var mismatches: Array[String] = []
	h.stage_node.get_adapter().presentation_completed.connect(func(_g: int, seq: int) -> void:
		if seq < 0:
			return
		var want: String = ""
		for e: Variant in h.session.get_world().snapshot().entities:
			if String((e as Dictionary)["id"]) == "cloud_1":
				want = String((e as Dictionary)["state"])
		if String(ev.state) != want:
			mismatches.append("seq %d view %s sim %s" % [seq, ev.state, want])
		if ev.state != last_state[0]:
			changes[0] += 1
			last_state[0] = ev.state)
	assert_bool(h.start(3.0)).is_true()
	assert_int(h.run_to_end()).is_greater_equal(0)
	var tick_changes: int = 0
	for ts: Array in tap.commands:
		for e: Variant in ts:
			var d: Dictionary = e
			if String(d["type"]) == String(SimulationEventTypes.ENTITY_STATE_CHANGED) and String(d.get("cause", "")) == "tick":
				tick_changes += 1
	assert_array(mismatches).is_empty()
	assert_int(tick_changes).is_greater(0)
	assert_int(changes[0]).is_equal(tick_changes)                                     # 상태 변화 이벤트마다 EntityView 1회 갱신
	var final_state: String = ""
	for e3: Variant in h.controller().get_last_report().final_snapshot.entities:
		if String((e3 as Dictionary)["id"]) == "cloud_1":
			final_state = String((e3 as Dictionary)["state"])
	assert_str(String(ev.state)).is_equal(final_state)
	assert_bool(ev.get_child(0).visible).is_equal(final_state != "gone")


## @test-id IT-CE-13
func test_cloud_sense_next_tick_matches_move() -> void:
	# ① 구름 앞에서 "막혔나? 아니요"까지 기다렸다가 한 걸음 — 감지(tick + 1)와 다음 이동이 언제나 일치. 발판 phase 0~period−1 전부
	for phase: int in range(4):
		var prog: Dictionary = P.main([P.until(P.not_(P.blocked()), [P.wait()]), P.move(1)])
		var h: H = _board(["E→ c(4,2,%d) G" % phase], prog, [], {"palette": SENSE_PALETTE})
		var tap: EventTap = _tap(h)
		assert_bool(h.start(3.0)).is_true()
		assert_int(h.run_to_end()).is_greater_equal(0)
		var last: Array = tap.types[-1]
		var moved_at: int = last.find(SimulationEventTypes.ACTOR_MOVED)
		assert_int(moved_at).override_failure_message("phase %d last command %s" % [phase, str(last)]).is_greater_equal(0)
		assert_bool(last.has(SimulationEventTypes.ACTOR_FELL)).override_failure_message("phase %d" % phase).is_false()
		for i: int in range(moved_at):
			assert_str(String(last[i])).is_equal(String(SimulationEventTypes.ENTITY_STATE_CHANGED))   # ③ 틱 변화가 먼저, 그다음 이동
		assert_int(h.controller().get_state()).override_failure_message("phase %d" % phase).is_equal(ExecutionController.State.SUCCEEDED)
		assert_vector(h.actor_cell()).is_equal(Vector2i(1, 0))
		h.dispose()
		_h = null
	# ② 선 채로 발판이 gone → actor_fell{vanish} → 리그 fail · fell_void 종료
	var rig: RecordingRig = _quiet_rig()
	var h2: H = _board(["G c(4,2,1) ."], P.main([P.wait()]), [], {"start": {"cell": [1, 0], "facing": "E"}}, rig)
	var tap2: EventTap = _tap(h2)
	assert_bool(h2.start(3.0)).is_true()
	assert_int(h2.run_to_end()).is_greater_equal(0)
	assert_int(h2.controller().get_state()).is_equal(ExecutionController.State.FAILED)
	assert_str(String(h2.controller().get_last_report().failure.code)).is_equal("fell_void")
	assert_array(tap2.types[0]).is_equal([SimulationEventTypes.ENTITY_STATE_CHANGED, SimulationEventTypes.ACTOR_FELL])
	assert_str(String((tap2.commands[0][1] as Dictionary)["by_command"])).is_equal("vanish")
	assert_array(_rig_states(rig)).is_equal([[&"fail", {"kind": &"vanish"}], [&"fail", {"kind": &"vanish"}]])


## IT-CE-14 경우(이벤트 종류마다 명령 1개): [이름, 보드, 프로그램, 보드 덧붙임]
func _nominal_cases() -> Array:
	return [
		["move", ["E→ . ."], P.main([P.move(1)]), {}],
		["jump", ["E→ . ."], P.main([P.jump()]), {"heights": ["010"]}],
		["turn", ["E→ ."], P.main([P.right()]), {}],
		["wait", ["E→ ."], P.main([P.wait()]), {}],
		["collect", ["E→ ."], P.main([P.interact()]), {"entities": [{"id": "gem_1", "type": "gem", "cell": [0, 0]}]}],
		["switch", ["E→ . _"], P.main([P.interact()]), {"entities": [
			{"id": "sw_1", "type": "switch", "cell": [0, 0], "params": {"links": ["br_1"]}},
			{"id": "br_1", "type": "bridge", "cell": [2, 0], "params": {"orientation": "EW"}}]}],
		["npc", ["E→ ."], P.main([P.interact()]), {"inventory": {"package": 1}, "entities": [
			{"id": "npc_1", "type": "npc", "cell": [1, 0], "params": {"npc_id": "fixture.npc", "accepts": ["package"]}}]}],
		["nothing", ["E→ ."], P.main([P.interact()]), {}],
		["bump", ["E→ #"], P.main([P.move(1)]), {}],
		["height_bump", ["E→ ."], P.main([P.move(1)]), {"heights": ["02"]}],
		["conveyor_1", ["E→ . . . . ."], P.main([P.move(1)]), {"entities": [
			{"id": "b1", "type": "conveyor", "cell": [1, 0], "params": {"dir": "E"}}]}],
		["conveyor_2", ["E→ . . . . ."], P.main([P.move(1)]), {"entities": [
			{"id": "b1", "type": "conveyor", "cell": [1, 0], "params": {"dir": "E"}},
			{"id": "b2", "type": "conveyor", "cell": [2, 0], "params": {"dir": "E"}}]}],
		["conveyor_3", ["E→ . . . . ."], P.main([P.move(1)]), {"entities": [
			{"id": "b1", "type": "conveyor", "cell": [1, 0], "params": {"dir": "E"}},
			{"id": "b2", "type": "conveyor", "cell": [2, 0], "params": {"dir": "E"}},
			{"id": "b3", "type": "conveyor", "cell": [3, 0], "params": {"dir": "E"}}]}],
		["fall", ["E→ _"], P.main([P.move(1)]), {}],
		["out_of_fuel", ["E→ ."], P.main([P.move(1)]), {"resources": {"fuel": 0},
			"resource_rules": {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}}}],
	]


## @test-id IT-CE-14
func test_presentation_completes_within_nominal() -> void:
	for case: Array in _nominal_cases():
		_one_nominal_case(String(case[0]), case[1] as Array, case[2] as Dictionary, case[3] as Dictionary)
		_h.dispose()
		_h = null


func _one_nominal_case(case_name: String, rows: Array, program: Dictionary, extra: Dictionary) -> void:
	var h: H = _board(rows, program, [], extra)
	var tap: EventTap = _tap(h)
	assert_bool(h.start(1.0)).override_failure_message(case_name).is_true()
	var t_ms: int = 0
	var started_at: int = -1
	var done_at: int = -1
	for i: int in range(1000):
		if tap.started.size() > 0 and started_at < 0:
			started_at = t_ms
		if tap.completed.filter(func(x: Array) -> bool: return int(x[1]) >= 0).size() > 0:
			done_at = t_ms
			break
		h.frame(10)
		t_ms += 10
	assert_int(tap.started.size()).override_failure_message(case_name).is_equal(1)
	assert_int(done_at).override_failure_message("%s never completed" % case_name).is_greater_equal(0)
	var evs: Array[SimulationEvent] = []
	for d: Variant in tap.commands[0]:
		var r: Result = SimulationEvent.from_dict(d)
		evs.append(r.value)
	# LIM-T6 ①~③(④ 프레임 여유 100 ms 빼고): 단위 명령 600 · 종료 실패 명령 1500 · actor_conveyed마다 +500
	var budget: int = InstantPresenter.present_nominal_ms(evs) - InstantPresenter.NOMINAL_FRAME_MS
	assert_int(done_at - started_at).override_failure_message("%s took %d ms > %d (events %s)" % [case_name,
			done_at - started_at, budget, str(tap.types[0])]).is_less_equal(budget)


## @test-id IT-CE-15
## 원형 입력 = 실제 W1 12 스테이지 × ★3 기준 해답 × 속도 1.0·3.0, 프레임 33 ms(30 FPS)
func test_headless_time_bounds_screen_time() -> void:
	_h = H.new(self, true, H.W1_ROOT)
	var ids: Array[StringName] = _w1_stage_ids(_h)
	assert_int(ids.size()).is_equal(W1_STAGE_COUNT)
	for sid: StringName in ids:
		var probe: StageSession = _h.open_fixture_stage(sid)
		assert_object(probe).override_failure_message("open %s" % sid).is_not_null()
		var ref: Dictionary = _reference_program(probe)
		assert_bool(ref.is_empty()).override_failure_message("%s has no 3-star reference solution" % sid).is_false()
		for speed: float in [1.0, 3.0]:
			assert_object(_h.open_fixture_stage(sid, ref)).override_failure_message("reopen %s" % sid).is_not_null()
			_h.mount()
			var tap: EventTap = _tap(_h)
			assert_bool(_h.start(speed)).is_true()
			assert_int(_h.run_to_end(33)).is_greater_equal(0)
			var c: ExecutionController = _h.controller()
			var screen_ms: float = c.get_normalized_run_ms()
			# 같은 해답(화면이 돌린 편집 원본 그대로)의 HeadlessRunner(제품 — InstantPresenter + VirtualClock) 누적:
			# headless는 속도 1.0이라 duration_ms = 1배속 환산 누적
			var runner := TapRunner.new(_h.services.blocks, _h.services.mechanics)
			var head: RunReport = runner.run(_h.session.stage, _h.session.get_program().duplicate_deep(), _h.session.get_limits())
			assert_str(String(head.ended_by)).override_failure_message("%s headless %s" % [sid,
					head.failure.to_dict() if head.failure != null else {}]).is_not_equal("failed")
			assert_float(screen_ms).override_failure_message("%s ×%.1f screen %.0f ms > headless %d ms" % [sid, speed, screen_ms,
					head.duration_ms]).is_less_equal(float(head.duration_ms))                          # CE LIM-T8
			var a_ev: Array = tap.flat()
			var first_diff: String = ""
			for k: int in range(maxi(a_ev.size(), runner.world.events.size())):
				var x: Variant = a_ev[k] if k < a_ev.size() else null
				var y: Variant = runner.world.events[k] if k < runner.world.events.size() else null
				if str(x) != str(y):
					first_diff = "#%d screen %s headless %s" % [k, str(x), str(y)]
					break
			assert_str(first_diff).override_failure_message("%s ×%.1f events differ: %s" % [sid, speed, first_diff]).is_empty()
			assert_int(a_ev.size()).is_greater(0)
			assert_dict(c.get_last_report().final_snapshot.to_dict()).is_equal(head.final_snapshot.to_dict())
			assert_str(String(c.get_last_report().ended_by)).is_equal(String(head.ended_by))
			_h.unmount()
