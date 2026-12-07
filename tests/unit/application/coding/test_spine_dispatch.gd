extends GdUnitTestSuite
## P3 척추 — CommandDispatcher(CD-1~CD-5) · InstantPresenter·VirtualClock(제품 대체 구현 — LIM-T6) · 대역 RecordingPresenter·
## ScriptedWorld·RecordingRig 동작. 계획 ID 없는 확인 시험(디스패처 계획 ID CD-T01~T11은 단계 2 P3-C 몫).
## 대역: RecordingPresenter·ScriptedWorld(tests/support). 제품 경로: InstantPresenter·VirtualClock.


class Sink:
	extends RefCounted
	var completed: Array = []      # [g, seq, outcome]
	var presented: Array[int] = []

	func on_completed(g: int, seq: int, outcome: CommandOutcome) -> void:
		completed.append([g, seq, outcome])

	func on_presented(g: int) -> void:
		presented.append(g)


func _cmd(seq: int, g: int) -> Command:
	var c := Command.new()
	c.seq = seq
	c.command = &"wait"
	c.node_id = "n%d" % seq
	c.generation = g
	return c


func _evs(list: Array) -> Array[SimulationEvent]:
	var out: Array[SimulationEvent] = []
	for e: Variant in list:
		out.append(e)
	return out


func _wire(presenter: CommandPresenterPort) -> Array:
	var d := CommandDispatcher.new(presenter)
	var sink := Sink.new()
	d.command_completed.connect(sink.on_completed)
	d.outcome_presented.connect(sink.on_presented)
	d.set_generation(1)
	return [d, sink]


func test_dispatch_applies_first_then_completes_on_presenter_signal() -> void:
	var rp := RecordingPresenter.new()
	var world := ScriptedWorld.new()
	var w: Array = _wire(rp)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	var outcome: CommandOutcome = d.dispatch(_cmd(1, 1), world)
	assert_object(outcome).is_not_null()                         # CD-1 ④ 바로 돌려줌
	assert_int(world.count(&"apply_command")).is_equal(1)       # CD-1 ① 먼저 적용
	assert_int(rp.count(&"present")).is_equal(1)                 # CD-1 ③
	assert_int(sink.completed.size()).is_equal(0)
	assert_bool(rp.complete_next()).is_true()
	assert_int(sink.completed.size()).is_equal(1)
	assert_object(sink.completed[0][2]).is_same(outcome)
	# 같은 완료가 한 번 더 와도 버림(CD-2 — 대기를 먼저 비운다)
	rp.presentation_completed.emit(1, 1)
	assert_int(sink.completed.size()).is_equal(1)
	assert_int(d.discarded).is_equal(1)


func test_completion_filters_generation_and_sequence() -> void:
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	d.dispatch(_cmd(5, 1), ScriptedWorld.new())
	rp.presentation_completed.emit(0, 5)          # 옛 세대
	rp.presentation_completed.emit(1, 4)          # 다른 seq
	rp.presentation_completed.emit(1, -1)         # 명령 대기 중의 −1(CD-5)
	assert_int(sink.completed.size()).is_equal(0)
	assert_int(sink.presented.size()).is_equal(0)
	assert_int(d.discarded).is_equal(3)
	rp.presentation_completed.emit(1, 5)
	assert_int(sink.completed.size()).is_equal(1)


func test_dead_presenter_completes_in_the_same_call() -> void:
	var rp := RecordingPresenter.new()
	rp.alive = false
	var w: Array = _wire(rp)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	d.dispatch(_cmd(1, 1), ScriptedWorld.new())
	assert_int(rp.count(&"present")).is_equal(0)                 # CD-3 present를 부르지 않음
	assert_int(sink.completed.size()).is_equal(1)
	d.present_outcome(true, null, 1)
	assert_array(sink.presented).is_equal([1])


func test_outcome_presentation_and_cancel() -> void:
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	d.present_outcome(false, FailureInfo.make(FailureCodes.FELL_VOID), 1)
	assert_int(rp.count(&"present_outcome")).is_equal(1)
	assert_bool(rp.complete_next()).is_true()
	assert_array(sink.presented).is_equal([1])
	rp.presentation_completed.emit(1, -1)                         # 두 번째 −1 = 버림
	assert_array(sink.presented).is_equal([1])
	# cancel: 대기를 완료 신호 없이 버리고 presenter에 전한다
	d.dispatch(_cmd(2, 1), ScriptedWorld.new())
	d.cancel(1)
	assert_str(String(d.get_pending_kind())).is_equal("")
	assert_bool(rp.complete_next()).is_false()                    # RecordingPresenter도 g ≤ 1 대기를 버렸다
	assert_int(sink.completed.size()).is_equal(0)
	d.sync_to(BoardSnapshot.new())
	d.set_speed(2.0)
	assert_object(rp.last_snapshot).is_not_null()
	assert_float(rp.speed).is_equal(2.0)


func test_instant_presenter_completes_synchronously_and_advances_virtual_clock() -> void:
	var clock := VirtualClock.new()
	var ip := InstantPresenter.new(clock)
	var w: Array = _wire(ip)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	d.dispatch(_cmd(1, 1), ScriptedWorld.new())                  # 기본 대본 = actor_waited 1개
	assert_int(sink.completed.size()).is_equal(1)
	assert_int(clock.now_msec()).is_equal(700)                    # LIM-T6 ① 600 + ④ 100
	d.present_outcome(true, null, 1)
	assert_array(sink.presented).is_equal([1])
	assert_int(clock.now_msec()).is_equal(700)                    # 결과 연출은 시간을 더하지 않는다
	ip.cancel(1)
	d.dispatch(_cmd(2, 1), ScriptedWorld.new())
	assert_int(sink.completed.size()).is_equal(1)                 # 취소된 세대 이하 = 완료 신호 없음
	assert_bool(ip.is_alive()).is_true()


func test_nominal_presentation_time_table() -> void:
	var fell := SimulationEvent.new()
	fell.type = SimulationEventTypes.ACTOR_FELL
	var conv := SimulationEvent.new()
	conv.type = SimulationEventTypes.ACTOR_CONVEYED
	var moved := SimulationEvent.new()
	moved.type = SimulationEventTypes.ACTOR_MOVED
	assert_int(InstantPresenter.present_nominal_ms(_evs([moved]))).is_equal(700)
	assert_int(InstantPresenter.present_nominal_ms(_evs([moved, fell]))).is_equal(1600)
	assert_int(InstantPresenter.present_nominal_ms(_evs([moved, conv, conv]))).is_equal(1700)
	var none: Array[SimulationEvent] = []
	assert_int(InstantPresenter.present_nominal_ms(none)).is_equal(700)
	var clock := VirtualClock.new()
	clock.advance(2500)
	clock.advance(-5)
	assert_int(clock.now_msec()).is_equal(2500)
	assert_int(clock.unix_now()).is_equal(2)


func test_scripted_world_scripts_and_records() -> void:
	var world := ScriptedWorld.new()
	var sense_values: Array[bool] = [true, false]
	world.sense_script = sense_values
	assert_bool(world.sense(&"blocked").value).is_true()
	assert_bool(world.sense(&"item").value).is_false()
	assert_bool(world.sense(&"goal").value).is_false()            # 대본이 비면 false
	assert_array(world.evaluate_goals()).is_empty()               # 목표 대본 없음 → [] (C-12)
	var g := GoalStatus.new()
	g.satisfied = true
	world.goal_script = [[g]]
	assert_int(world.evaluate_goals().size()).is_equal(1)
	assert_int(world.evaluate_goals().size()).is_equal(1)         # 마지막 칸 반복
	world.apply_command(_cmd(1, 1))
	world.apply_command(_cmd(2, 1))
	assert_str(world.state_key()).is_equal("2")
	var snap: BoardSnapshot = world.snapshot()
	world.apply_command(_cmd(3, 1))
	world.restore(snap)
	assert_str(world.state_key()).is_equal("2")
	assert_int(world.count(&"apply_command")).is_equal(3)


func test_recording_rig_is_the_recording_fake_rig() -> void:
	var rig := RecordingRig.new()
	assert_bool(rig is FakeRig).is_true()
	assert_bool(rig is CharacterRig).is_true()
	rig.auto_finish = false
	rig.play_state(&"walk")
	assert_int(rig.calls.size()).is_equal(1)
	rig.free()
