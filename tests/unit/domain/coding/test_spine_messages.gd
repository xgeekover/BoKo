extends GdUnitTestSuite
## P3 척추 — 런타임 메시지 값 객체(DATA_MODEL §10) to_dict/from_dict 왕복 · 정규 직렬화 · 코드 표. 계획 ID 없는 확인 시험(척추 몫).
## 실물만(대역 없음). 왕복 = from_dict(to_dict(x)).to_dict() == to_dict(x), JSON 문자열을 거쳐도(숫자가 float가 돼도) 같은지 함께 본다.


## JSON 텍스트를 한 번 거친 사본 — 파서는 숫자를 모두 float로 준다(DATA_MODEL §0 F-1)
func _via_json(d: Dictionary) -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(JSON.stringify(d))).is_equal(OK)
	return j.data


func _same(a: Dictionary, b: Dictionary) -> void:
	assert_str(MsgCodec.canonical(a)).is_equal(MsgCodec.canonical(b))


func test_command_round_trip_and_rejects_unknown_command() -> void:
	var c := Command.new()
	c.seq = 12
	c.command = &"move"
	c.args = {"direction": "forward"}
	c.node_id = "n5"
	c.unit_index = 1
	c.unit_count = 3
	c.call_stack = PackedStringArray(["main", "f1"])
	c.generation = 4
	var d: Dictionary = c.to_dict()
	assert_dict(d).is_equal({"seq": 12, "command": "move", "args": {"direction": "forward"}, "node_id": "n5",
			"unit_index": 1, "unit_count": 3, "call_stack": ["main", "f1"], "generation": 4})
	var back: Result = Command.from_dict(_via_json(d))
	assert_bool(back.ok).is_true()
	_same((back.value as Command).to_dict(), d)
	assert_bool(Command.from_dict({"command": "fly"}).has_error_code(&"bad_value")).is_true()


func test_sense_result_omits_null_fields() -> void:
	var s := SenseResult.new()
	s.sensor = &"blocked"
	s.value = true
	s.reason = &"void"
	s.tick = 3
	var d: Dictionary = s.to_dict()
	assert_bool(d.has("checked_cell")).is_false()
	assert_bool(d.has("entity_id")).is_false()
	s.checked_cell = Vector2i(2, 1)
	s.entity_id = "cloud_1"
	d = s.to_dict()
	assert_array(d["checked_cell"]).is_equal([2, 1])
	var back: Result = SenseResult.from_dict(_via_json(d))
	assert_bool(back.ok).is_true()
	assert_that((back.value as SenseResult).checked_cell).is_equal(Vector2i(2, 1))
	_same((back.value as SenseResult).to_dict(), d)


func test_simulation_event_flattens_type_fields_and_restores_cells() -> void:
	var e := SimulationEvent.new()
	e.seq = 7
	e.type = SimulationEventTypes.ACTOR_MOVED
	e.command_seq = 2
	e.node_id = "n3"
	e.data = {"from": Vector2i(0, 0), "to": Vector2i(1, 0), "from_h": 0, "to_h": 0, "facing": "E", "direction": "forward"}
	var d: Dictionary = e.to_dict()
	assert_array(d["from"]).is_equal([0, 0])
	assert_array(d["to"]).is_equal([1, 0])
	assert_str(String(d["type"])).is_equal("actor_moved")
	var back: Result = SimulationEvent.from_dict(_via_json(d))
	assert_bool(back.ok).is_true()
	var e2: SimulationEvent = back.value
	assert_that(e2.data["to"]).is_equal(Vector2i(1, 0))
	assert_int(int(e2.data["to_h"])).is_equal(0)
	_same(e2.to_dict(), d)
	# command_seq·node_id가 없으면(null) 넣지 않는다
	var tick_ev := SimulationEvent.new()
	tick_ev.type = SimulationEventTypes.ENTITY_STATE_CHANGED
	assert_bool(tick_ev.to_dict().has("command_seq")).is_false()
	assert_bool(tick_ev.to_dict().has("node_id")).is_false()
	assert_bool(SimulationEvent.from_dict({"type": "teleported"}).ok).is_false()


func test_failure_info_make_keys_and_round_trip() -> void:
	var f: FailureInfo = FailureInfo.make(FailureCodes.FELL_VOID, "n4")
	assert_bool(f.terminal).is_true()
	assert_str(f.message_key).is_equal("core.fail.fell_void")
	assert_str(f.hint_key).is_equal("core.fail.fell_void.hint")
	var w: FailureInfo = FailureInfo.make(FailureCodes.BLOCKED)
	assert_bool(w.terminal).is_false()
	assert_str(w.message_key).is_equal("core.warn.blocked")
	assert_bool(w.to_dict().has("hint_key")).is_false()
	f.command_seq = 7
	f.cell = Vector2i(1, 1)
	f.facing = &"S"
	f.message_args = {"x": 1, "z": 1}
	var d: Dictionary = f.to_dict()
	assert_array(d["cell"]).is_equal([1, 1])
	assert_bool(d.has("entity_id")).is_false()
	var back: Result = FailureInfo.from_dict(_via_json(d))
	assert_bool(back.ok).is_true()
	_same((back.value as FailureInfo).to_dict(), d)


func test_command_outcome_round_trip_with_warning() -> void:
	var o := CommandOutcome.new()
	o.status = &"blocked"
	var e := SimulationEvent.new()
	e.seq = 1
	e.type = SimulationEventTypes.ACTOR_BLOCKED
	e.command_seq = 1
	e.data = {"at": Vector2i(2, 0), "reason": "wall", "by_command": "move"}
	o.events.append(e)
	o.warning = FailureInfo.make(FailureCodes.BLOCKED, "n1")
	var d: Dictionary = o.to_dict()
	assert_bool(d.has("failure")).is_false()
	var back: Result = CommandOutcome.from_dict(_via_json(d))
	assert_bool(back.ok).is_true()
	var o2: CommandOutcome = back.value
	assert_int(o2.events.size()).is_equal(1)
	assert_object(o2.warning).is_not_null()
	_same(o2.to_dict(), d)
	assert_bool(CommandOutcome.from_dict({"status": "maybe"}).ok).is_false()


func test_validation_issue_and_goal_status_round_trip() -> void:
	var v: ValidationIssue = ValidationIssue.make(&"empty_slot", "n2", {"slot": "condition"})
	assert_str(String(v.severity)).is_equal("error")
	assert_str(v.message_key).is_equal("core.validate.empty_slot")
	assert_str(String(ValidationIssue.make(&"empty_program").severity)).is_equal("warning")
	v.slot = "condition"
	var back: Result = ValidationIssue.from_dict(_via_json(v.to_dict()))
	assert_bool(back.ok).is_true()
	_same((back.value as ValidationIssue).to_dict(), v.to_dict())
	var g := GoalStatus.new()
	g.goal_index = 1
	g.type = &"collect_all"
	g.current = 2
	g.required = 3
	var gb: Result = GoalStatus.from_dict(_via_json(g.to_dict()))
	assert_bool(gb.ok).is_true()
	_same((gb.value as GoalStatus).to_dict(), g.to_dict())


func test_trace_entry_keeps_only_present_optional_fields() -> void:
	var t := TraceEntry.new()
	t.seq = 8
	t.node_id = "n13"
	t.kind = &"enter"
	var d: Dictionary = t.to_dict()
	assert_array(d.keys()).contains_exactly_in_any_order(["seq", "node_id", "kind"])
	t.visible_index = 4
	t.phase = &"stmt"
	t.value = false
	t.branch = &"else"
	t.iteration = 2
	t.iteration_total = -1
	t.call_stack = PackedStringArray(["main"])
	d = t.to_dict()
	assert_int(int(d["iteration_total"])).is_equal(-1)
	var back: Result = TraceEntry.from_dict(_via_json(d))
	assert_bool(back.ok).is_true()
	_same((back.value as TraceEntry).to_dict(), d)
	assert_bool(TraceEntry.from_dict({"kind": "jump"}).ok).is_false()


func test_run_report_round_trip_with_nested_values() -> void:
	var r := RunReport.new()
	r.generation = 3
	r.ended_by = &"failed"
	r.failure = FailureInfo.make(FailureCodes.STEP_LIMIT, "n2")
	r.warnings.append(FailureInfo.make(FailureCodes.TOO_HIGH, "n1"))
	r.blocks_used = 4
	r.commands_executed = 9
	r.steps_executed = 40
	var t := TraceEntry.new()
	t.seq = 1
	t.node_id = "n1"
	t.kind = &"command"
	r.trace.append(t)
	r.goal_status = [{"goal_index": 0, "type": "reach", "satisfied": false, "current": 0, "required": 1}]
	var snap := BoardSnapshot.new()
	snap.actor = {"cell": Vector2i(1, 2), "h": 0, "facing": "E", "inventory": {}, "resources": {}}
	snap.tick = 9
	r.final_snapshot = snap
	r.mode = &"mixed"
	r.started_by = &"instant"
	r.exploration = true
	var d: Dictionary = r.to_dict()
	assert_str(String(d["started_by"])).is_equal("instant")
	assert_bool(bool(d["exploration"])).is_true()
	var back: Result = RunReport.from_dict(_via_json(d))
	assert_bool(back.ok).is_true()
	var r2: RunReport = back.value
	assert_that(r2.final_snapshot.actor["cell"]).is_equal(Vector2i(1, 2))
	_same(r2.to_dict(), d)
	assert_bool(RunReport.from_dict({"ended_by": "paused"}).ok).is_false()


func test_stage_result_round_trip_omits_empty_failure_code() -> void:
	var s := StageResult.new()
	s.stage_id = &"fixture.board"
	s.attempt_id = "1:3"
	s.success = true
	s.stars = 2
	s.coins_collected = PackedStringArray(["coin_1"])
	var d: Dictionary = s.to_dict()
	assert_bool(d.has("failure_code")).is_false()
	var back: Result = StageResult.from_dict(_via_json(d))
	assert_bool(back.ok).is_true()
	_same((back.value as StageResult).to_dict(), d)


func test_board_snapshot_canonical_and_state_key() -> void:
	var s := BoardSnapshot.new()
	s.actor = {"cell": Vector2i(3, 1), "h": 1, "facing": "N", "inventory": {"gem": 1}, "resources": {"fuel": 4}}
	s.entities = [{"id": "cloud_1", "type": "timed_platform", "cell": Vector2i(2, 1), "state": "solid", "collected": false,
			"received": []}]
	s.tick = 5
	var back: Result = BoardSnapshot.from_dict(_via_json(s.to_dict()))
	assert_bool(back.ok).is_true()
	var s2: BoardSnapshot = back.value
	assert_that(s2.entities[0]["cell"]).is_equal(Vector2i(2, 1))
	assert_str(s2.canonical_string()).is_equal(s.canonical_string())
	# 정규 직렬화 = 키 정렬·정수 그대로 — JSON.stringify(sort_keys)와 같은 순서·꼴
	assert_str(s.canonical_string()).is_equal(JSON.stringify(s.to_dict(), "", true))
	# 열쇠 = tick만 tick mod L(TP-7): L = 4면 틱 5와 9가 같고, 5와 6은 다르다
	var later := BoardSnapshot.from_dict(s.to_dict()).value as BoardSnapshot
	later.tick = 9
	assert_str(later.state_key(4)).is_equal(s.state_key(4))
	later.tick = 6
	assert_str(later.state_key(4)).is_not_equal(s.state_key(4))
	assert_str(s.state_key(1)).is_equal(s.state_key(0))   # L ≤ 1 → 틱 0으로 접힘
	assert_bool(BoardSnapshot.from_dict({"actor": {}}).ok).is_false()


func test_code_tables_have_canonical_sizes() -> void:
	assert_int(FailureCodes.ALL.size()).is_equal(16)
	assert_int(FailureCodes.TERMINAL.size()).is_equal(12)
	assert_int(FailureCodes.WARNINGS.size()).is_equal(4)
	for c: StringName in FailureCodes.WARNINGS:
		assert_bool(FailureCodes.TERMINAL.has(c)).is_false()
	assert_int(ValidationCodes.all().size()).is_equal(34)
	assert_int(ValidationCodes.STRUCTURAL.size()).is_equal(22)
	assert_int(ValidationCodes.SEMANTIC.size()).is_equal(12)
	assert_int(ValidationCodes.WARNINGS.size()).is_equal(8)
	var seen: Dictionary = {}
	for c: StringName in ValidationCodes.all():
		assert_bool(seen.has(c)).is_false()
		seen[c] = true
	for c: StringName in ValidationCodes.WARNINGS:
		assert_bool(ValidationCodes.is_known(c)).is_true()
	assert_int(SimulationEventTypes.ALL.size()).is_equal(16)
