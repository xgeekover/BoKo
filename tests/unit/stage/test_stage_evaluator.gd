extends GdUnitTestSuite
## Stage Completion — SC-T01~T18(TEST_PLAN §3.1, StageEvaluator — CODING_ENGINE §12.1·DATA_MODEL §7.5·§10.9). P3-B.
## 입력 = RunReport 견본 + StageDefinition + AttemptFacts. 목표가 있는 견본은 **실제 BoardSimulation**(Core 메커닉 표)에 명령을 넣고
## 아래 _report()가 컨트롤러 규칙대로 보고서를 만든다 — EC-G1(on_goals_met = 명령 결과 직후 확인) · EC-G2(프로그램 끝 목표 미달 →
## StageEvaluator.goals_not_met_failure, ended_by finished) · EC-G3(종료 실패 → ended_by failed, 목표 확인 없음). 실제 ExecutionController가
## 아니라 이 파일 안의 작은 대역이다(P3-E 컨트롤러와 무관하게 평가 규칙만 본다). 한도·무한 반복 실패(SC-T14)는 VM·컨트롤러가 만드는
## 코드라 보고서를 직접 적는다.

## 목표 종류별 성공·실패 행(SC-T01~T08이 돌리고 SC-T17이 종류마다 둘 다 있는지 본다) —
## {id, type, rows, goals, extra, cmds, success, (current, required)}
const GOAL_CASES: Array[Dictionary] = [
	{"id": "SC-T01", "type": "reach", "rows": ["E→ G"], "goals": [{"type": "reach"}], "extra": {}, "cmds": ["move"],
			"success": true},
	{"id": "SC-T01", "type": "reach", "rows": ["E→ . G"], "goals": [{"type": "reach"}], "extra": {}, "cmds": ["move"],
			"success": false, "current": 0, "required": 1},
	{"id": "SC-T02", "type": "reach", "rows": ["E→ . . . G", ". . . . .", ". . . . ."], "goals": [{"type": "reach", "cell": [3, 2]}],
			"extra": {}, "cmds": ["move", "move", "move", "right", "move", "move"], "success": true},
	{"id": "SC-T02", "type": "reach", "rows": ["E→ . . . G", ". . . . .", ". . . . ."], "goals": [{"type": "reach", "cell": [3, 2]}],
			"extra": {}, "cmds": ["move", "move", "move", "move"], "success": false},
	{"id": "SC-T03", "type": "collect_all", "rows": ["E→ . ."], "goals": [{"type": "collect_all", "entity_type": "gem"}],
			"extra": {"entities": [{"id": "g1", "type": "gem", "cell": [0, 0]}, {"id": "g2", "type": "gem", "cell": [1, 0]},
			{"id": "g3", "type": "gem", "cell": [2, 0]}]},
			"cmds": ["interact", "move", "interact", "move", "interact"], "success": true},
	{"id": "SC-T03", "type": "collect_all", "rows": ["E→ . ."], "goals": [{"type": "collect_all", "entity_type": "gem"}],
			"extra": {"entities": [{"id": "g1", "type": "gem", "cell": [0, 0]}, {"id": "g2", "type": "gem", "cell": [1, 0]},
			{"id": "g3", "type": "gem", "cell": [2, 0]}]},
			"cmds": ["interact", "move", "interact", "move"], "success": false, "current": 2, "required": 3},
	{"id": "SC-T04", "type": "collect_count", "rows": ["E→ . ."], "goals": [{"type": "collect_count", "entity_type": "gem", "count": 2}],
			"extra": {"entities": [{"id": "g1", "type": "gem", "cell": [0, 0]}, {"id": "g2", "type": "gem", "cell": [1, 0]},
			{"id": "g3", "type": "gem", "cell": [2, 0]}]},
			"cmds": ["interact", "move"], "success": false, "current": 1, "required": 2},
	{"id": "SC-T04", "type": "collect_count", "rows": ["E→ . ."], "goals": [{"type": "collect_count", "entity_type": "gem", "count": 2}],
			"extra": {"entities": [{"id": "g1", "type": "gem", "cell": [0, 0]}, {"id": "g2", "type": "gem", "cell": [1, 0]},
			{"id": "g3", "type": "gem", "cell": [2, 0]}]},
			"cmds": ["interact", "move", "interact"], "success": true, "current": 2, "required": 2},
	{"id": "SC-T04", "type": "collect_count", "rows": ["E→ . ."], "goals": [{"type": "collect_count", "entity_type": "gem", "count": 2}],
			"extra": {"entities": [{"id": "g1", "type": "gem", "cell": [0, 0]}, {"id": "g2", "type": "gem", "cell": [1, 0]},
			{"id": "g3", "type": "gem", "cell": [2, 0]}]},
			"cmds": ["interact", "move", "interact", "move", "interact"], "success": true, "current": 3, "required": 2},
	{"id": "SC-T05", "type": "deliver", "rows": ["E→ ."], "goals": [{"type": "deliver", "item": "package", "to_entity_id": "npc_pip"}],
			"extra": {"inventory": {"package": 1}, "entities": [{"id": "npc_pip", "type": "npc", "cell": [1, 0],
			"params": {"accepts": ["package"]}}]}, "cmds": ["interact"], "success": true},
	{"id": "SC-T05", "type": "deliver", "rows": ["E→ ."], "goals": [{"type": "deliver", "item": "package", "to_entity_id": "npc_pip"}],
			"extra": {"inventory": {"package": 1}, "entities": [{"id": "npc_pip", "type": "npc", "cell": [1, 0],
			"params": {"accepts": ["package"]}}]}, "cmds": ["wait"], "success": false},
	{"id": "SC-T06", "type": "activate_all", "rows": ["E→ ."], "goals": [{"type": "activate_all", "entity_type": "device"}],
			"extra": {"entities": [{"id": "d1", "type": "device", "cell": [0, 0]}, {"id": "d2", "type": "device", "cell": [1, 0]}]},
			"cmds": ["interact", "move", "interact"], "success": true},
	{"id": "SC-T06", "type": "activate_all", "rows": ["E→ ."], "goals": [{"type": "activate_all", "entity_type": "device"}],
			"extra": {"entities": [{"id": "d1", "type": "device", "cell": [0, 0]}, {"id": "d2", "type": "device", "cell": [1, 0]}]},
			"cmds": ["interact", "move"], "success": false, "current": 1, "required": 2},
	{"id": "SC-T07", "type": "entity_state", "rows": ["E→ ."], "goals": [{"type": "entity_state", "entity_id": "door_1", "state": "open"}],
			"extra": {"inventory": {"key": 1}, "entities": [{"id": "door_1", "type": "door", "cell": [1, 0]}]},
			"cmds": ["interact"], "success": true},
	{"id": "SC-T07", "type": "entity_state", "rows": ["E→ ."], "goals": [{"type": "entity_state", "entity_id": "door_1", "state": "open"}],
			"extra": {"entities": [{"id": "door_1", "type": "door", "cell": [1, 0]}]}, "cmds": ["interact"], "success": false},
	{"id": "SC-T08", "type": "resource_at_least", "rows": ["E→ . ."], "goals": [{"type": "resource_at_least", "resource": "fuel", "amount": 3}],
			"extra": {"resources": {"fuel": 3}, "resource_rules": {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}}},
			"cmds": ["move"], "success": false, "current": 2, "required": 3},
	{"id": "SC-T08", "type": "resource_at_least", "rows": ["E→ . ."], "goals": [{"type": "resource_at_least", "resource": "fuel", "amount": 3}],
			"extra": {"resources": {"fuel": 3}, "resource_rules": {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}}},
			"cmds": ["wait"], "success": true, "current": 3, "required": 3},
]

var _seq: int = 0


# --- 도우미 ----------------------------------------------------------------------------------------------------------

func _stage(rows: Array, goals: Array, extra: Dictionary = {}) -> StageDefinition:
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(rows), goals, extra)
	assert_object(st).override_failure_message("fixture " + str(rows)).is_not_null()
	return st


func _cmd(what: String) -> Command:
	_seq += 1
	var c := Command.new()
	c.seq = _seq
	c.node_id = "n%d" % _seq
	match what:
		"move":
			c.command = &"move"
			c.args = {"direction": "forward"}
		"left", "right":
			c.command = &"turn"
			c.args = {"turn": what}
		_:
			c.command = StringName(what)
	return c


## 작은 컨트롤러 대역(머리 주석): 명령을 차례로 넣고 RunReport를 만든다
func _report(stage: StageDefinition, cmds: Array, mode: StringName = &"run") -> RunReport:
	var sim: BoardSimulation = BoardSimulation.from_stage(stage, BoardFixtures.core_mechanics()).value
	var rep := RunReport.new()
	rep.generation = 1
	rep.mode = mode
	rep.started_by = &"run"
	rep.blocks_used = cmds.size()
	var on_goals_met: bool = stage.goal_evaluate() == &"on_goals_met"
	for w: Variant in cmds:
		var o: CommandOutcome = sim.apply_command(_cmd(String(w)))
		rep.commands_executed += 1
		rep.steps_executed += 2
		if o.warning != null:
			rep.warnings.append(o.warning)
		if o.status == &"failed":                                       # EC-G3
			rep.failure = o.failure
			rep.ended_by = &"failed"
			break
		if on_goals_met and _all_met(sim.evaluate_goals()):            # EC-G1
			rep.ended_by = &"goals_met"
			break
	var status: Array[GoalStatus] = sim.evaluate_goals()
	if rep.ended_by == &"":
		rep.ended_by = &"finished"
		if not _all_met(status):                                       # EC-G2
			rep.failure = StageEvaluator.goals_not_met_failure(status, sim.snapshot())
	for g: GoalStatus in status:
		rep.goal_status.append(g.to_dict())
	rep.final_snapshot = sim.snapshot()
	return rep


func _all_met(status: Array[GoalStatus]) -> bool:
	for g: GoalStatus in status:
		if not g.satisfied:
			return false
	return true


func _facts(index: int = 1, hints: int = 0, step: bool = false, failures: int = 0) -> AttemptFacts:
	var f := AttemptFacts.new()
	f.attempt_index = index
	f.hints_used_max_level = hints
	f.step_mode_used = step
	f.failures_before_success = failures
	f.attempt_id = "1:1"
	return f


func _run_case(row: Dictionary) -> StageResult:
	var st: StageDefinition = _stage(row["rows"], row["goals"], row["extra"])
	var rep: RunReport = _report(st, row["cmds"])
	return StageEvaluator.evaluate(st, rep, _facts())


## 표의 그 ID 행을 모두 돌려 기대와 대조한다. 돌린 행 수
func _check_rows(id: String) -> int:
	var n: int = 0
	for row: Dictionary in GOAL_CASES:
		if String(row["id"]) != id:
			continue
		var res: StageResult = _run_case(row)
		var label: String = "%s %s %s" % [id, str(row["cmds"]), str(row["success"])]
		assert_object(res).override_failure_message(label).is_not_null()
		assert_bool(res.success).override_failure_message(label).is_equal(bool(row["success"]))
		if bool(row["success"]):
			assert_str(String(res.failure_code)).override_failure_message(label).is_empty()
		else:
			assert_str(String(res.failure_code)).override_failure_message(label).is_equal("goals_not_met")
			assert_int(res.stars).is_equal(0)
		if row.has("current"):
			var g: Dictionary = res.goal_status[0]
			assert_array([g["current"], g["required"]]).override_failure_message(label).is_equal([row["current"], row["required"]])
		n += 1
	return n


# --- 목표 종류별 (SC-T01~T08) ----------------------------------------------------------------------------------------

## @test-id SC-T01
func test_reach_success_and_fail() -> void:
	assert_int(_check_rows("SC-T01")).is_equal(2)
	# 실패 FailureInfo = goals_not_met.reach(EC-G2 — StageEvaluator.goals_not_met_failure)
	var rep: RunReport = _report(_stage(["E→ . G"], [{"type": "reach"}]), ["move"])
	assert_str(String(rep.failure.code)).is_equal("goals_not_met")
	assert_str(rep.failure.message_key).is_equal("core.fail.goals_not_met.reach")
	assert_that(rep.failure.cell).is_equal(Vector2i(1, 0))


## @test-id SC-T02
func test_reach_specific_cell() -> void:
	assert_int(_check_rows("SC-T02")).is_equal(2)


## @test-id SC-T03
func test_collect_all() -> void:
	assert_int(_check_rows("SC-T03")).is_equal(2)


## @test-id SC-T04
func test_collect_count_boundary() -> void:
	assert_int(_check_rows("SC-T04")).is_equal(3)


## @test-id SC-T05
func test_deliver() -> void:
	assert_int(_check_rows("SC-T05")).is_equal(2)


## @test-id SC-T06
func test_activate_all_default_state_on() -> void:
	assert_int(_check_rows("SC-T06")).is_equal(2)


## @test-id SC-T07
func test_entity_state() -> void:
	assert_int(_check_rows("SC-T07")).is_equal(2)


## @test-id SC-T08
func test_resource_at_least_boundary() -> void:
	assert_int(_check_rows("SC-T08")).is_equal(2)
	var rep: RunReport = _report(_stage(["E→ . ."], [{"type": "resource_at_least", "resource": "fuel", "amount": 3}],
			{"resources": {"fuel": 3}, "resource_rules": {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}}}), ["move"])
	assert_array([rep.failure.message_args["need"], rep.failure.message_args["have"]]).is_equal([3, 2])


# --- 여러 목표·실패 우선·끝 방식 (SC-T09~T14) -------------------------------------------------------------------------

## @test-id SC-T09
func test_multiple_goals_all_and_order() -> void:
	var st: StageDefinition = _stage(["E→ . G"], [{"type": "reach"}, {"type": "collect_all", "entity_type": "gem"}],
			{"entities": [{"id": "g1", "type": "gem", "cell": [1, 0]}]})
	var rep: RunReport = _report(st, ["move", "move"])               # 목표 칸 도착, 보석은 안 주움
	var res: StageResult = StageEvaluator.evaluate(st, rep, _facts())
	assert_bool(res.success).is_false()
	assert_str(String(res.failure_code)).is_equal("goals_not_met")
	assert_int(res.goal_status.size()).is_equal(2)
	assert_array([res.goal_status[0]["goal_index"], res.goal_status[0]["type"], res.goal_status[0]["satisfied"]]) \
			.is_equal([0, "reach", true])
	assert_array([res.goal_status[1]["goal_index"], res.goal_status[1]["type"], res.goal_status[1]["satisfied"]]) \
			.is_equal([1, "collect_all", false])
	assert_int(int(rep.failure.message_args["goal_index"])).is_equal(1)       # 첫 미충족 목표
	assert_str(String(rep.failure.message_args["goal_type"])).is_equal("collect_all")
	# 둘 다 못 이루면 FailureInfo는 **첫** 미충족 목표(정의 순서 0)
	var none: RunReport = _report(st, ["wait"])
	assert_int(int(none.failure.message_args["goal_index"])).is_equal(0)
	assert_str(none.failure.message_key).is_equal("core.fail.goals_not_met.reach")
	assert_array([none.goal_status[0]["satisfied"], none.goal_status[1]["satisfied"]]).is_equal([false, false])
	# 둘 다 이루면 성공
	var both: RunReport = _report(st, ["move", "interact", "move"])
	assert_bool(StageEvaluator.evaluate(st, both, _facts()).success).is_true()


## @test-id SC-T10
func test_terminal_failure_overrides_goals() -> void:
	var st: StageDefinition = _stage(["E→ _"], [{"type": "collect_all", "entity_type": "gem"}],
			{"entities": [{"id": "g1", "type": "gem", "cell": [0, 0]}]})
	var rep: RunReport = _report(st, ["interact", "move"])           # 보석 다 모은 뒤 구멍으로
	assert_bool(bool(rep.goal_status[0]["satisfied"])).is_true()
	assert_str(String(rep.ended_by)).is_equal("failed")
	var res: StageResult = StageEvaluator.evaluate(st, rep, _facts())
	assert_bool(res.success).is_false()
	assert_str(String(res.failure_code)).is_equal("fell_void")
	assert_int(res.stars).is_equal(0)
	# §12.1 성공 = 세 조건 모두 — 목표가 충족된 같은 견본에서 조건 하나씩만 어긋나게(ended_by만 믿지 않는다)
	var met: Array = [{"goal_index": 0, "type": "collect_all", "satisfied": true, "current": 1, "required": 1}]
	for row: Array in [[&"finished", true, false], [&"goals_met", true, false], [&"failed", false, false], [&"finished", false, true],
			[&"goals_met", false, true]]:
		var r := RunReport.new()
		r.ended_by = row[0]
		r.failure = FailureInfo.make(FailureCodes.FELL_VOID, "n2") if bool(row[1]) else null
		r.goal_status = met.duplicate(true)
		var out: StageResult = StageEvaluator.evaluate(st, r, _facts())
		assert_bool(out.success).override_failure_message(str(row)).is_equal(bool(row[2]))
		if bool(row[1]):
			assert_str(String(out.failure_code)).override_failure_message(str(row)).is_equal("fell_void")


## @test-id SC-T11
func test_stopped_report_yields_no_result() -> void:
	var st: StageDefinition = _stage(["E→ G"], [{"type": "reach"}])
	var rep: RunReport = _report(st, ["move"])
	rep.failure = null
	rep.ended_by = &"stopped"
	assert_object(StageEvaluator.evaluate(st, rep, _facts())).is_null()
	assert_object(StageEvaluator.evaluate(st, null, _facts())).is_null()
	# 같은 보고서가 finished면 결과가 있다(거름은 ended_by 때문)
	rep.ended_by = &"finished"
	assert_object(StageEvaluator.evaluate(st, rep, _facts())).is_not_null()
	# 즉시 실행 보고서(exploration)도 평가하지 않는다(CODING_ENGINE §12.3 — N-B05)
	rep.exploration = true
	rep.started_by = &"instant"
	assert_object(StageEvaluator.evaluate(st, rep, _facts())).is_null()


## @test-id SC-T12
func test_goals_met_early_end_is_success() -> void:
	var st: StageDefinition = _stage(["E→ G . ."], [{"type": "reach"}], {"evaluate": "on_goals_met"})
	var rep: RunReport = _report(st, ["move", "move", "move"])
	assert_str(String(rep.ended_by)).is_equal("goals_met")
	assert_int(rep.commands_executed).is_equal(1)
	var res: StageResult = StageEvaluator.evaluate(st, rep, _facts())
	assert_bool(res.success).is_true()
	assert_str(String(res.failure_code)).is_empty()
	assert_int(res.commands_executed).is_equal(1)
	# forever 안에서의 goals_met 보고서(컨트롤러가 ended_by = goals_met으로 끝냄 — EC-G1)
	var forever := RunReport.new()
	forever.ended_by = &"goals_met"
	forever.goal_status = [{"goal_index": 0, "type": "reach", "satisfied": true, "current": 1, "required": 1}]
	assert_bool(StageEvaluator.evaluate(st, forever, _facts()).success).is_true()


## @test-id SC-T13
func test_warnings_do_not_fail() -> void:
	var st: StageDefinition = _stage(["E→ . .", ". . G"], [{"type": "reach"}], {"heights": ["020", "000"]})
	var rep: RunReport = _report(st, ["jump", "move", "move", "right", "move", "left", "move", "move"])
	var codes: Array[String] = []
	for w: FailureInfo in rep.warnings:
		codes.append(String(w.code))
	assert_array(codes).is_equal(["too_high", "blocked", "blocked"])
	var res: StageResult = StageEvaluator.evaluate(st, rep, _facts())
	assert_bool(res.success).is_true()
	assert_str(String(res.failure_code)).is_empty()
	assert_int(rep.warnings.size()).is_equal(3)                     # 경고는 보고서에 그대로(평가가 지우지 않는다)
	assert_int(res.commands_executed).is_equal(8)                   # 부딪힌 명령도 센다(EV-2)


## @test-id SC-T14
func test_limit_failures_are_failures() -> void:
	var st: StageDefinition = _stage(["E→ G"], [{"type": "reach"}])
	for code: StringName in [FailureCodes.STEP_LIMIT, FailureCodes.COMMAND_LIMIT, FailureCodes.TIME_LIMIT,
			FailureCodes.CALL_DEPTH_LIMIT, FailureCodes.ENDLESS_LOOP]:
		var rep := RunReport.new()
		rep.ended_by = &"failed"
		rep.failure = FailureInfo.make(code, "n3")
		rep.goal_status = [{"goal_index": 0, "type": "reach", "satisfied": true, "current": 1, "required": 1}]
		var res: StageResult = StageEvaluator.evaluate(st, rep, _facts())
		assert_bool(res.success).override_failure_message(String(code)).is_false()
		assert_str(String(res.failure_code)).is_equal(String(code))
		assert_int(res.stars).is_equal(0)


# --- 필드·순수성·완전성 (SC-T15~T18) ---------------------------------------------------------------------------------

## @test-id SC-T15
func test_failure_zero_stars_and_fields_copied() -> void:
	var st: StageDefinition = _stage(["E→ _"], [{"type": "reach"}])
	var rep: RunReport = _report(st, ["wait", "wait", "move"], &"step")
	rep.blocks_used = 6
	rep.steps_executed = 17
	var facts: AttemptFacts = _facts(4 + 1, 2, false)                # 저장 attempts 4 → AttemptInfo.attempt_index 5
	var res: StageResult = StageEvaluator.evaluate(st, rep, facts)
	assert_bool(res.success).is_false()
	assert_int(res.stars).is_equal(0)
	assert_str(String(res.stage_id)).is_equal("fixture.board")
	assert_array([res.blocks_used, res.commands_executed, res.steps_executed]).is_equal([6, 3, 17])
	assert_int(res.attempt_index).is_equal(5)
	assert_int(res.hints_used_max_level).is_equal(2)
	assert_bool(res.step_mode_used).is_true()                      # mode ≠ run(§12.1)
	assert_str(res.attempt_id).is_equal("1:1")
	assert_str(String(res.failure_code)).is_equal("fell_void")
	assert_bool(res.fixed_after_failure).is_false()
	# 성공 + 이 세션의 앞선 실패 → fixed_after_failure, 끝 스냅숏의 주운 코인
	var ok_st: StageDefinition = _stage(["E→ G"], [{"type": "reach"}], {"entities": [{"id": "coin_1", "type": "coin", "cell": [1, 0]}]})
	var ok: StageResult = StageEvaluator.evaluate(ok_st, _report(ok_st, ["move"]), _facts(2, 0, false, 1))
	assert_bool(ok.success).is_true()
	assert_bool(ok.fixed_after_failure).is_true()
	assert_array(Array(ok.coins_collected)).is_equal(["coin_1"])
	assert_bool(ok.step_mode_used).is_false()


## @test-id SC-T16
func test_evaluate_deterministic_and_pure() -> void:
	var st: StageDefinition = _stage(["E→ . G"], [{"type": "reach"}, {"type": "collect_all", "entity_type": "gem"}],
			{"entities": [{"id": "g1", "type": "gem", "cell": [1, 0]}]})
	var rep: RunReport = _report(st, ["move", "interact", "move", "wait"])
	var facts: AttemptFacts = _facts(3, 1, true, 2)
	var rep_before: String = MsgCodec.canonical(rep.to_dict())
	var st_before: String = MsgCodec.canonical(st.to_dict())
	var facts_before: Array = [facts.attempt_index, facts.hints_used_max_level, facts.step_mode_used,
			facts.failures_before_success, facts.attempt_id]
	var a: StageResult = StageEvaluator.evaluate(st, rep, facts)
	var b: StageResult = StageEvaluator.evaluate(st, rep, facts)
	assert_str(MsgCodec.canonical(a.to_dict())).is_equal(MsgCodec.canonical(b.to_dict()))
	assert_str(MsgCodec.canonical(rep.to_dict())).is_equal(rep_before)
	assert_str(MsgCodec.canonical(st.to_dict())).is_equal(st_before)
	assert_array([facts.attempt_index, facts.hints_used_max_level, facts.step_mode_used, facts.failures_before_success,
			facts.attempt_id]).is_equal(facts_before)
	# 결과를 바꿔도 보고서는 그대로(goal_status는 사본)
	(a.goal_status[0] as Dictionary)["satisfied"] = false
	assert_str(MsgCodec.canonical(rep.to_dict())).is_equal(rep_before)


## @test-id SC-T17
func test_every_goal_type_has_success_and_fail_row() -> void:
	var ok_rows: Dictionary = {}
	var fail_rows: Dictionary = {}
	for row: Dictionary in GOAL_CASES:
		var t: String = String(row["type"])
		assert_bool(StageEvaluator.KNOWN_GOAL_TYPES.has(StringName(t))).override_failure_message("unknown type " + t).is_true()
		assert_str(String((row["goals"] as Array)[0]["type"])).is_equal(t)
		var res: StageResult = _run_case(row)
		assert_bool(res.success).override_failure_message("%s %s" % [row["id"], t]).is_equal(bool(row["success"]))
		if res.success:
			ok_rows[t] = true
		else:
			fail_rows[t] = true
	for t: StringName in StageEvaluator.KNOWN_GOAL_TYPES:
		assert_bool(ok_rows.has(String(t))).override_failure_message("no success row for " + String(t)).is_true()
		assert_bool(fail_rows.has(String(t))).override_failure_message("no fail row for " + String(t)).is_true()


## @test-id SC-T18
func test_overshoot_program_end_vs_goals_met() -> void:
	var moves: Array = ["move", "move", "move", "move", "move"]          # move_forward(5)의 단위 명령 5개
	var end_st: StageDefinition = _stage(["E→ G . . . ."], [{"type": "reach"}], {"evaluate": "on_program_end"})
	var end_rep: RunReport = _report(end_st, moves)
	var end_res: StageResult = StageEvaluator.evaluate(end_st, end_rep, _facts())
	assert_str(String(end_rep.ended_by)).is_equal("finished")
	assert_bool(end_res.success).is_false()
	assert_str(String(end_res.failure_code)).is_equal("goals_not_met")
	var met_st: StageDefinition = _stage(["E→ G . . . ."], [{"type": "reach"}], {"evaluate": "on_goals_met"})
	var met_rep: RunReport = _report(met_st, moves)
	var met_res: StageResult = StageEvaluator.evaluate(met_st, met_rep, _facts())
	assert_str(String(met_rep.ended_by)).is_equal("goals_met")
	assert_bool(met_res.success).is_true()
	assert_int(met_res.commands_executed).is_equal(1)
