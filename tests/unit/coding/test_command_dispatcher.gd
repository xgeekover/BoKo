extends GdUnitTestSuite
## CD-T01~T11 — CommandDispatcher(CODING_ENGINE §8.1 CD-1~CD-5 · §6.4 EC-GEN3·4, 시험 표 §13.5). 단계 2 P3-C.
## 대역 통과(TEST_PLAN §1.4 (나)): RecordingPresenter(수동 완료·alive 토글)·ScriptedWorld(명령 결과 대본) — tests/support.
## 로그 = BokoLog + MemoryLogSink(최소 수준 DEBUG — EC-GEN4 디버그 줄까지 본다). 디스패처는 제품 코드 그대로.


## 완료 신호 받이
class Sink:
	extends RefCounted
	var completed: Array = []      # [g, seq, outcome]
	var presented: Array[int] = []

	func on_completed(g: int, seq: int, outcome: CommandOutcome) -> void:
		completed.append([g, seq, outcome])

	func on_presented(g: int) -> void:
		presented.append(g)


## 호출 순서를 **같은 일지 하나**에 적는 세계·표현 대역(CD-T01 — 두 대역의 calls가 따로라 서로의 순서를 못 본다)
class JournalWorld:
	extends ScriptedWorld
	var journal: Array[String]

	func _init(shared: Array[String]) -> void:
		journal = shared

	func apply_command(command: Command) -> CommandOutcome:
		journal.append("apply:%d" % command.seq)
		return super.apply_command(command)


class JournalPresenter:
	extends RecordingPresenter
	var journal: Array[String]

	func _init(shared: Array[String]) -> void:
		journal = shared

	func present(events: Array[SimulationEvent], generation: int, command_seq: int) -> void:
		journal.append("present:%d:%d" % [generation, command_seq])
		super.present(events, generation, command_seq)


var _log_sink: MemoryLogSink
var _log: BokoLog


func before_test() -> void:
	_log_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_log_sink]
	_log = BokoLog.new(sinks, BokoLog.Level.DEBUG)


func _cmd(seq: int, g: int, kind: StringName = &"move") -> Command:
	var c := Command.new()
	c.seq = seq
	c.command = kind
	c.node_id = "n%d" % seq
	c.generation = g
	return c


## 대본 결과 하나(이벤트 1개 — 모든 단위 명령은 이벤트를 1개 이상 만든다, DATA_MODEL §10.3)
func _outcome(event_type: StringName, seq: int) -> CommandOutcome:
	var o := CommandOutcome.new()
	var e := SimulationEvent.new()
	e.seq = seq
	e.type = event_type
	e.command_seq = seq
	o.events.append(e)
	return o


func _wire(presenter: CommandPresenterPort, generation: int = 1) -> Array:
	var d := CommandDispatcher.new(presenter)
	d.logger = _log
	var sink := Sink.new()
	d.command_completed.connect(sink.on_completed)
	d.outcome_presented.connect(sink.on_presented)
	d.set_generation(generation)
	return [d, sink]


func _logs(level: int, code: StringName) -> int:
	return _log_sink.find(level, CommandDispatcher.LOG_CATEGORY, code).size()


## @test-id CD-T01
func test_apply_before_present() -> void:
	var journal: Array[String] = []
	var world := JournalWorld.new(journal)
	var rp := JournalPresenter.new(journal)
	var scripted: CommandOutcome = _outcome(SimulationEventTypes.ACTOR_MOVED, 7)
	var outs: Array[CommandOutcome] = [scripted]
	world.outcome_script = outs
	var w: Array = _wire(rp, 3)
	var d: CommandDispatcher = w[0]
	d.dispatch(_cmd(7, 3), world)
	d.dispatch(_cmd(8, 3, &"turn"), world)
	# 호출 순서: 명령마다 세계 적용(CD-1 ①) → 표현(CD-1 ③, 인수 g·seq)
	assert_array(journal).is_equal(["apply:7", "present:3:7", "apply:8", "present:3:8"])
	# present(events, g, seq)의 events = 세계가 돌려준 결과의 이벤트 그대로
	var args: Array = rp.calls[0]["args"]
	var sent: Array = args[0]
	assert_int(sent.size()).is_equal(1)
	assert_object(sent[0]).is_same(scripted.events[0])
	assert_int(int(args[1])).is_equal(3)
	assert_int(int(args[2])).is_equal(7)


## @test-id CD-T02
func test_outcome_returned_immediately() -> void:
	var world := ScriptedWorld.new()
	var rp := RecordingPresenter.new()
	var scripted: CommandOutcome = _outcome(SimulationEventTypes.ACTOR_MOVED, 1)
	scripted.status = &"blocked"
	var outs: Array[CommandOutcome] = [scripted]
	world.outcome_script = outs
	var w: Array = _wire(rp)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	var got: CommandOutcome = d.dispatch(_cmd(1, 1), world)
	assert_object(got).is_same(scripted)                     # CD-1 ④ 세계 결과를 그대로 바로
	assert_str(String(got.status)).is_equal("blocked")
	assert_int(sink.completed.size()).is_equal(0)            # 완료 신호는 표현이 끝나야
	assert_str(String(d.get_pending_kind())).is_equal("command")
	assert_int(rp.pending.size()).is_equal(1)


## @test-id CD-T03
func test_completion_emits_once() -> void:
	var world := ScriptedWorld.new()
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp, 4)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	var outcome: CommandOutcome = d.dispatch(_cmd(2, 4), world)
	assert_bool(rp.complete_next()).is_true()                # presenter 완료(4, 2)
	assert_int(sink.completed.size()).is_equal(1)
	assert_int(int(sink.completed[0][0])).is_equal(4)
	assert_int(int(sink.completed[0][1])).is_equal(2)
	assert_object(sink.completed[0][2]).is_same(outcome)     # 같은 outcome
	assert_str(String(d.get_pending_kind())).is_equal("")    # 대기 비움
	assert_int(d.discarded).is_equal(0)


## @test-id CD-T04
func test_old_generation_completion_dropped() -> void:
	var world := ScriptedWorld.new()
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp, 1)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	d.dispatch(_cmd(5, 1), world)
	d.set_generation(2)
	rp.presentation_completed.emit(1, 5)                     # 옛 세대(1)의 늦은 완료
	assert_int(sink.completed.size()).is_equal(0)
	assert_array(sink.presented).is_empty()
	assert_int(_logs(BokoLog.Level.DEBUG, CommandDispatcher.LATE_CALLBACK)).is_equal(1)   # EC-GEN4 디버그 1줄
	assert_int(_log_sink.count(BokoLog.Level.WARN)).is_equal(0)                            # 오류·경고가 아니다
	assert_int(_log_sink.count(BokoLog.Level.ERROR)).is_equal(0)
	var line: Dictionary = _log_sink.find(BokoLog.Level.DEBUG, CommandDispatcher.LOG_CATEGORY, CommandDispatcher.LATE_CALLBACK)[0]
	assert_str(String(line["message"])).contains("g=1").contains("seq=5")
	assert_int(d.discarded).is_equal(1)


## @test-id CD-T05
func test_mismatched_seq_dropped() -> void:
	var world := ScriptedWorld.new()
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp, 1)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	d.dispatch(_cmd(3, 1), world)
	rp.presentation_completed.emit(1, 9)                     # 같은 세대, 다른 seq
	assert_int(sink.completed.size()).is_equal(0)
	assert_int(_logs(BokoLog.Level.WARN, CommandDispatcher.SEQ_MISMATCH)).is_equal(1)
	assert_int(_logs(BokoLog.Level.DEBUG, CommandDispatcher.LATE_CALLBACK)).is_equal(0)
	assert_str(String(d.get_pending_kind())).is_equal("command")   # 진짜 대기는 그대로
	assert_bool(rp.complete_next()).is_true()                # 맞는 완료(1, 3)는 받는다
	assert_int(sink.completed.size()).is_equal(1)
	assert_int(int(sink.completed[0][1])).is_equal(3)


## @test-id CD-T06
func test_dead_presenter_completes_synchronously() -> void:
	var world := ScriptedWorld.new()
	var rp := RecordingPresenter.new()
	rp.alive = false
	var w: Array = _wire(rp, 2)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	var outcome: CommandOutcome = d.dispatch(_cmd(1, 2), world)
	# dispatch가 돌아온 시점에 이미 완료(같은 호출 안 — 사이에 다른 코드가 돌지 않았다)
	assert_int(rp.count(&"present")).is_equal(0)
	assert_int(sink.completed.size()).is_equal(1)
	assert_object(sink.completed[0][2]).is_same(outcome)
	assert_int(int(sink.completed[0][0])).is_equal(2)
	assert_str(String(d.get_pending_kind())).is_equal("")
	assert_int(world.count(&"apply_command")).is_equal(1)    # 세계 적용은 그대로 한다(결과는 정해짐)


## @test-id CD-T07
func test_all_command_kinds_same_path() -> void:
	var world := ScriptedWorld.new()
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp, 1)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	var kinds: Array[StringName] = [&"move", &"turn", &"jump", &"interact", &"wait"]
	assert_array(kinds).contains_exactly_in_any_order(Command.COMMANDS)      # 5종 전부
	var seq: int = 0
	for kind: StringName in kinds:
		seq += 1
		var applies_before: int = world.count(&"apply_command")
		var presents_before: int = rp.count(&"present")
		var done_before: int = sink.completed.size()
		d.dispatch(_cmd(seq, 1, kind), world)
		assert_int(world.count(&"apply_command") - applies_before).override_failure_message("%s apply" % kind).is_equal(1)
		assert_int(rp.count(&"present") - presents_before).override_failure_message("%s present" % kind).is_equal(1)
		var args: Array = rp.calls[rp.calls.size() - 1]["args"]
		assert_int(int(args[2])).override_failure_message("%s seq" % kind).is_equal(seq)
		assert_bool(rp.complete_next()).is_true()
		assert_int(sink.completed.size() - done_before).override_failure_message("%s completion" % kind).is_equal(1)
		assert_int(int(sink.completed[sink.completed.size() - 1][1])).is_equal(seq)
	assert_int(d.discarded).is_equal(0)


## @test-id CD-T08
func test_present_outcome_signal() -> void:
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp, 6)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	d.present_outcome(true, null, 6)
	assert_int(rp.count(&"present_outcome")).is_equal(1)
	var args: Array = rp.calls[0]["args"]
	assert_bool(bool(args[0])).is_true()
	assert_object(args[1]).is_null()
	assert_int(int(args[2])).is_equal(6)
	assert_array(sink.presented).is_empty()                  # 연출이 끝나기 전에는 없음
	rp.presentation_completed.emit(6, -1)                    # 완료(g, −1)
	assert_array(sink.presented).is_equal([6])               # outcome_presented(g) 1회
	assert_int(sink.completed.size()).is_equal(0)            # 명령 완료 신호와 섞이지 않는다


## @test-id CD-T09
func test_cancel_and_sync_passthrough() -> void:
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp, 3)
	var d: CommandDispatcher = w[0]
	var snap := BoardSnapshot.new()
	snap.tick = 11
	d.cancel(3)
	d.sync_to(snap)
	assert_int(rp.count(&"cancel")).is_equal(1)
	assert_int(rp.count(&"sync_to")).is_equal(1)
	var cancel_args: Array = rp.calls[0]["args"]
	assert_str(String(rp.calls[0]["method"])).is_equal("cancel")
	assert_int(int(cancel_args[0])).is_equal(3)
	var sync_args: Array = rp.calls[1]["args"]
	assert_str(String(rp.calls[1]["method"])).is_equal("sync_to")
	assert_object(sync_args[0]).is_same(snap)                # 같은 스냅숏 그대로


## @test-id CD-T10
func test_speed_passthrough() -> void:
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp)
	var d: CommandDispatcher = w[0]
	d.set_speed(2.0)
	assert_int(rp.count(&"set_speed")).is_equal(1)
	assert_float(float((rp.calls[0]["args"] as Array)[0])).is_equal(2.0)
	assert_float(rp.speed).is_equal(2.0)


## @test-id CD-T11
func test_duplicate_and_stale_completion_dropped() -> void:
	var world := ScriptedWorld.new()
	var rp := RecordingPresenter.new()
	var w: Array = _wire(rp, 1)
	var d: CommandDispatcher = w[0]
	var sink: Sink = w[1]
	# ① 같은 (g, seq) 완료 2번 → command_completed 1회만(대기를 먼저 비운다)
	d.dispatch(_cmd(1, 1), world)
	rp.presentation_completed.emit(1, 1)
	rp.presentation_completed.emit(1, 1)
	assert_int(sink.completed.size()).is_equal(1)
	var warns_after_dup: int = _logs(BokoLog.Level.WARN, CommandDispatcher.SEQ_MISMATCH)
	assert_int(warns_after_dup).is_equal(1)                  # 두 번째 = 대기 없음 → 버림 + 경고
	# ② 명령 k(=1) 완료 뒤 명령 k+1(=2) 대기 중에 명령 k의 늦은 완료(같은 g) → 신호 0, 경고 1줄, k+1은 계속 기다림
	d.dispatch(_cmd(2, 1), world)
	rp.presentation_completed.emit(1, 1)
	assert_int(sink.completed.size()).is_equal(1)
	assert_int(_logs(BokoLog.Level.WARN, CommandDispatcher.SEQ_MISMATCH) - warns_after_dup).is_equal(1)
	assert_str(String(d.get_pending_kind())).is_equal("command")
	# ③ 명령 대기 중 (g, −1) → 신호 0, 경고 1줄, 명령은 계속 기다림
	rp.presentation_completed.emit(1, -1)
	assert_array(sink.presented).is_empty()
	assert_int(sink.completed.size()).is_equal(1)
	assert_int(_logs(BokoLog.Level.WARN, CommandDispatcher.SEQ_MISMATCH) - warns_after_dup).is_equal(2)
	assert_str(String(d.get_pending_kind())).is_equal("command")
	rp.presentation_completed.emit(1, 2)                     # k+1의 진짜 완료는 받는다
	assert_int(sink.completed.size()).is_equal(2)
	assert_int(int(sink.completed[1][1])).is_equal(2)
	# ④ 결과 연출 완료 (g, −1) 2번 → outcome_presented 1회만
	d.present_outcome(false, FailureInfo.make(FailureCodes.FELL_VOID), 1)
	rp.presentation_completed.emit(1, -1)
	rp.presentation_completed.emit(1, -1)
	assert_array(sink.presented).is_equal([1])
	assert_int(_logs(BokoLog.Level.WARN, CommandDispatcher.SEQ_MISMATCH) - warns_after_dup).is_equal(3)
	assert_int(_logs(BokoLog.Level.DEBUG, CommandDispatcher.LATE_CALLBACK)).is_equal(0)   # 모두 같은 세대
	assert_int(_log_sink.count(BokoLog.Level.ERROR)).is_equal(0)
