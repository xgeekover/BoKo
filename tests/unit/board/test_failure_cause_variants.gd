extends GdUnitTestSuite
## (P5-I0 — Queen D-098 CR-C3-6 · CR-C4-8 · Q-C3-2 ③ · Q-C4-3 ③) 실패 설명이 **원인**을 말하는 변형 키(CODING_ENGINE §10.3 표 · DATA_MODEL §10.6 "변형 키는
## 만드는 곳이 정한다"). 계획 ID 없음. 실물: BoardSimulation(실제 Core 메커닉 표) · StageEvaluator.goals_not_met_failure · ExecutionDebugger.explain.
##   ① 이번 실행에서 스위치가 **접은** 다리 칸(시작 = 펼침 → 지금 접힘)에 빠짐 = core.fail.fell_water.bridge_folded / fell_void.bridge_folded
##      (처음부터 접힌 다리 = 예전 그대로 core.fail.fell_water — "다리를 펼 방법이 있을까?"가 맞는 경우)
##   ② entity_state 목표의 상태 = 그 엔티티의 시작 상태("그대로 둬" — W4 s11 쉬는 신호등)인데 못 이룸 = 바꿔 버림 →
##      core.fail.goals_not_met.entity_state.keep(옛 문장 "아직 그대로인 장치가 있어"는 반대 뜻). 바꿔야 하는 목표는 예전 키 그대로

var _seq: int = 0


func _sim(rows: Array, goals: Array, entities: Array) -> BoardSimulation:
	var r: Result = BoardFixtures.simulation_result(PackedStringArray(rows), goals, {"entities": entities})
	assert_bool(r.ok).override_failure_message("fixture %s → %s" % [str(rows), str(r.error)]).is_true()
	return r.value if r.ok else null


func _cmd(command: String, args: Dictionary = {}) -> Command:
	_seq += 1
	var c := Command.new()
	c.seq = _seq
	c.command = StringName(command)
	c.args = args
	c.node_id = "n%d" % _seq
	c.unit_index = 1
	c.unit_count = 1
	return c


func _steps(sim: BoardSimulation, whats: Array) -> CommandOutcome:
	var last: CommandOutcome = null
	for w: Variant in whats:
		match String(w):
			"move":
				last = sim.apply_command(_cmd("move", {"direction": "forward"}))
			"hand":
				last = sim.apply_command(_cmd("interact"))
		if last != null and last.status == &"failed":
			return last
	return last


## 스위치(켜짐) → 2칸 뒤 물·구멍 위 다리(펼침) — 신비의 숲섬 덫 꼴(C3 N-C319)
func _trap(hazard: String, bridge_state: String, switch_state: String) -> BoardSimulation:
	return _sim(["E→ . . %s G" % hazard], [{"type": "reach"}], [
			{"id": "switch_1", "type": "switch", "cell": [1, 0], "state": switch_state, "params": {"links": ["bridge_1"]}},
			{"id": "bridge_1", "type": "bridge", "cell": [3, 0], "state": bridge_state}])


func test_fall_through_a_bridge_this_run_folded_names_the_cause() -> void:
	var dbg := ExecutionDebugger.new()
	for hazard: String in ["~", "_"]:
		var code: String = "fell_water" if hazard == "~" else "fell_void"
		# 덫: 스위치를 누르면 펼친 다리가 접힘 → 걸어 들어가 빠짐
		var o: CommandOutcome = _steps(_trap(hazard, "extended", "on"), ["move", "hand", "move", "move"])
		assert_str(String(o.status)).is_equal("failed")
		assert_str(String(o.failure.code)).is_equal(code)
		assert_str(o.failure.message_key).is_equal("core.fail.%s.bridge_folded" % code)
		assert_str(String(o.failure.message_args.get("cause", ""))).is_equal("bridge_folded")
		assert_str(o.failure.entity_id).is_equal("bridge_1")
		var e: FailureExplanation = dbg.explain(o.failure)
		assert_str(e.message_key).is_equal("core.fail.%s.bridge_folded" % code)
		assert_str(e.tip_key).is_equal("core.fail.%s.bridge_folded.hint" % code)
		# 누르지 않으면 건너간다(덫이 원인임을 대조)
		var ok: CommandOutcome = _steps(_trap(hazard, "extended", "on"), ["move", "move", "move", "move"])
		assert_str(String(ok.status)).override_failure_message("unpressed trap must stay crossable").is_not_equal("failed")
		# 처음부터 접힌 다리(모험섬 꼴 — 펴야 함) = 예전 문장(변형 없음 · 기본 힌트 "다리를 펼 방법이 있을까?")
		var plain: CommandOutcome = _steps(_trap(hazard, "retracted", "off"), ["move", "move", "move"])
		assert_str(String(plain.failure.code)).is_equal(code)
		assert_bool(plain.failure.message_key.ends_with(".bridge_folded")).is_false()
		assert_str(dbg.explain(plain.failure).tip_key).is_equal("core.fail.%s.hint" % code)
		# 두 번 눌러 다시 펼침 → 빠지지 않음 · 펴 놓고(처음 접힘) 다시 접음 = 시작과 같은 상태라 원인 문장 아님
		var twice: CommandOutcome = _steps(_trap(hazard, "extended", "on"), ["move", "hand", "hand", "move", "move", "move"])
		assert_str(String(twice.status)).is_not_equal("failed")
		var refold: CommandOutcome = _steps(_trap(hazard, "retracted", "off"), ["move", "hand", "hand", "move", "move"])
		assert_str(String(refold.failure.code)).is_equal(code)
		assert_bool(refold.failure.message_key.ends_with(".bridge_folded")).is_false()


func test_keep_goal_failure_says_it_was_changed() -> void:
	# 장치(시작 off) — 목표 "off로 둬"(시작 상태와 같음) · 다른 장치는 켜야 함
	var goals: Array = [{"type": "entity_state", "entity_id": "dev_keep", "state": "off"}]
	var ents: Array = [{"id": "dev_keep", "type": "device", "cell": [1, 0]}]
	var sim: BoardSimulation = _sim(["E→ . . G"], goals, ents)
	_steps(sim, ["move", "hand", "move"])                                     # 쉬는 장치를 켜 버림
	var f: FailureInfo = StageEvaluator.goals_not_met_failure(sim.evaluate_goals(), sim.snapshot())
	assert_object(f).is_not_null()
	assert_str(f.message_key).is_equal("core.fail.goals_not_met.entity_state.keep")
	var e: FailureExplanation = ExecutionDebugger.new().explain(f)
	assert_str(e.tip_key).is_equal("core.fail.goals_not_met.entity_state.keep.hint")
	# 건드리지 않으면 목표 충족(실패 없음)
	var calm: BoardSimulation = _sim(["E→ . . G"], goals, ents)
	_steps(calm, ["move", "move"])
	assert_object(StageEvaluator.goals_not_met_failure(calm.evaluate_goals(), calm.snapshot())).is_null()
	# 켜야 하는 목표(시작 off → on)를 못 이룸 = 예전 문장 그대로("아직 그대로인 장치가 있어")
	var change: BoardSimulation = _sim(["E→ . . G"], [{"type": "entity_state", "entity_id": "dev_keep", "state": "on"}], ents)
	_steps(change, ["move", "move"])
	var f2: FailureInfo = StageEvaluator.goals_not_met_failure(change.evaluate_goals(), change.snapshot())
	assert_str(f2.message_key).is_equal("core.fail.goals_not_met.entity_state")
