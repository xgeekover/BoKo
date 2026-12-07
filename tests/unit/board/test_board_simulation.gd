extends GdUnitTestSuite
## BoardSimulation 의미 — SIM-T01~T54(CODING_ENGINE §13.6, 기대값의 근거 = §8.2~§8.9·DATA_MODEL §6·§10). P3-B.
## 실제 BoardSimulation + 실제 Core 메커닉 표(core/data/mechanics/mechanics.json — BoardFixtures.core_mechanics()).
## 대역: BoardFixtures(텍스트 보드 → StageDefinition, tests/support — 입력을 만드는 도우미일 뿐 보드 의미는 제품 코드). 명령은 Command를
## 직접 만들어 apply_command에 넘긴다(VM·디스패처 없이 — 보드 의미만 본다).

var _seq: int = 0


# --- 도우미 ----------------------------------------------------------------------------------------------------------

func _sim(rows: Array, goals: Array = [], extra: Dictionary = {}) -> BoardSimulation:
	var r: Result = BoardFixtures.simulation_result(PackedStringArray(rows), goals, extra)
	assert_bool(r.ok).override_failure_message("fixture %s → %s" % [str(rows), str(r.error)]).is_true()
	return r.value if r.ok else null


func _ent(id: String, type: String, cell: Array, params: Dictionary = {}, state: String = "") -> Dictionary:
	var e: Dictionary = {"id": id, "type": type, "cell": cell}
	if not params.is_empty():
		e["params"] = params
	if not state.is_empty():
		e["state"] = state
	return e


func _cmd(command: String, args: Dictionary = {}) -> Command:
	_seq += 1
	var c := Command.new()
	c.seq = _seq
	c.command = StringName(command)
	c.args = args
	c.node_id = "n%d" % _seq
	c.unit_index = 1
	c.unit_count = 1
	c.call_stack = PackedStringArray(["main"])
	return c


func _do(sim: BoardSimulation, what: String) -> CommandOutcome:
	match what:
		"move":
			return sim.apply_command(_cmd("move", {"direction": "forward"}))
		"back":
			return sim.apply_command(_cmd("move", {"direction": "backward"}))
		"left":
			return sim.apply_command(_cmd("turn", {"turn": "left"}))
		"right":
			return sim.apply_command(_cmd("turn", {"turn": "right"}))
	return sim.apply_command(_cmd(what))


func _run(sim: BoardSimulation, whats: Array) -> CommandOutcome:
	var last: CommandOutcome = null
	for w: Variant in whats:
		last = _do(sim, String(w))
	return last


func _types(o: CommandOutcome) -> Array[String]:
	var out: Array[String] = []
	for e: SimulationEvent in o.events:
		out.append(String(e.type))
	return out


## 그 종류의 첫 이벤트(to_dict 꼴 — Cell = [x, z]). 없으면 {}
func _event(o: CommandOutcome, type: String) -> Dictionary:
	for e: SimulationEvent in o.events:
		if String(e.type) == type:
			return e.to_dict()
	return {}


func _events_of(o: CommandOutcome, type: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: SimulationEvent in o.events:
		if String(e.type) == type:
			out.append(e.to_dict())
	return out


func _actor(sim: BoardSimulation) -> Dictionary:
	return sim.snapshot().to_dict()["actor"]


func _entity(sim: BoardSimulation, id: String) -> Dictionary:
	for e: Variant in sim.snapshot().to_dict()["entities"]:
		if String((e as Dictionary)["id"]) == id:
			return e
	return {}


func _canon(v: Variant) -> String:
	return MsgCodec.canonical(v)


# --- 이동·회전 (§8.4) ------------------------------------------------------------------------------------------------

## @test-id SIM-T01
func test_move_forward_flat() -> void:
	var sim := _sim(["E→ . ."])
	var o: CommandOutcome = _do(sim, "move")
	assert_str(String(o.status)).is_equal("ok")
	assert_array(_types(o)).is_equal(["actor_moved"])
	var ev: Dictionary = _event(o, "actor_moved")
	assert_array(ev["from"]).is_equal([0, 0])
	assert_array(ev["to"]).is_equal([1, 0])
	assert_str(String(ev["facing"])).is_equal("E")
	assert_str(String(ev["direction"])).is_equal("forward")
	assert_array(_actor(sim)["cell"]).is_equal([1, 0])
	assert_str(String(_actor(sim)["facing"])).is_equal("E")


## @test-id SIM-T02
func test_move_backward_keeps_facing() -> void:
	var sim := _sim([". E→ ."])
	var o: CommandOutcome = _do(sim, "back")
	assert_str(String(o.status)).is_equal("ok")
	var ev: Dictionary = _event(o, "actor_moved")
	assert_array(ev["to"]).is_equal([0, 0])
	assert_str(String(ev["direction"])).is_equal("backward")
	assert_str(String(ev["facing"])).is_equal("E")
	assert_array(_actor(sim)["cell"]).is_equal([0, 0])
	assert_str(String(_actor(sim)["facing"])).is_equal("E")


## @test-id SIM-T03
func test_turns() -> void:
	var a := _sim(["N↑"])
	var o: CommandOutcome = _do(a, "left")
	assert_str(String(o.status)).is_equal("ok")
	var ev: Dictionary = _event(o, "actor_turned")
	assert_str(String(ev["from_facing"])).is_equal("N")
	assert_str(String(ev["to_facing"])).is_equal("W")
	assert_str(String(ev["turn"])).is_equal("left")
	assert_str(String(_actor(a)["facing"])).is_equal("W")
	var b := _sim(["N↑"])
	_do(b, "right")
	assert_str(String(_actor(b)["facing"])).is_equal("E")
	var c := _sim(["N↑"])
	_run(c, ["right", "right", "right", "right"])
	assert_str(String(_actor(c)["facing"])).is_equal("N")
	for s: BoardSimulation in [a, b, c]:
		assert_array(_actor(s)["cell"]).is_equal([0, 0])


## @test-id SIM-T04
func test_move_into_wall_blocked() -> void:
	var sim := _sim(["E→ #"])
	var o: CommandOutcome = _do(sim, "move")
	assert_str(String(o.status)).is_equal("blocked")
	assert_array(_types(o)).is_equal(["actor_blocked"])
	var ev: Dictionary = _event(o, "actor_blocked")
	assert_str(String(ev["reason"])).is_equal("wall")
	assert_array(ev["at"]).is_equal([1, 0])
	assert_str(String(ev["by_command"])).is_equal("move")
	assert_object(o.warning).is_not_null()
	assert_str(String(o.warning.code)).is_equal("blocked")
	assert_bool(o.warning.terminal).is_false()
	assert_str(o.warning.message_key).is_equal("core.warn.blocked.wall")
	assert_object(o.failure).is_null()
	assert_array(_actor(sim)["cell"]).is_equal([0, 0])


## @test-id SIM-T05
func test_blocked_reasons_entities() -> void:
	var cases: Array = [["obstacle", "obstacle", ""], ["npc", "npc", ""], ["door", "door_closed", "closed"]]
	for c: Variant in cases:
		var sim := _sim(["E→ ."], [], {"entities": [_ent("x1", String(c[0]), [1, 0], {}, String(c[2]))]})
		var o: CommandOutcome = _do(sim, "move")
		assert_str(String(o.status)).override_failure_message(str(c)).is_equal("blocked")
		var ev: Dictionary = _event(o, "actor_blocked")
		assert_str(String(ev["reason"])).override_failure_message(str(c)).is_equal(String(c[1]))
		assert_str(String(ev["entity_id"])).is_equal("x1")
		assert_str(o.warning.entity_id).is_equal("x1")
		assert_array(_actor(sim)["cell"]).is_equal([0, 0])


## @test-id SIM-T06
func test_move_height_blocked() -> void:
	for h: String in ["01", "10"]:
		var sim := _sim(["E→ ."], [], {"heights": [h]})
		var o: CommandOutcome = _do(sim, "move")
		assert_str(String(o.status)).override_failure_message(h).is_equal("blocked")
		assert_str(String(_event(o, "actor_blocked")["reason"])).is_equal("height")
		assert_str(String(o.warning.code)).is_equal("blocked")
		assert_str(String(o.warning.message_args["reason"])).is_equal("height")
		assert_array(_actor(sim)["cell"]).is_equal([0, 0])


## @test-id SIM-T07
func test_move_off_board_fell_void() -> void:
	var sim := _sim([". E→"])
	var o: CommandOutcome = _do(sim, "move")
	assert_str(String(o.status)).is_equal("failed")
	assert_array(_types(o)).is_equal(["actor_fell"])
	var ev: Dictionary = _event(o, "actor_fell")
	assert_array(ev["into"]).is_equal([2, 0])
	assert_str(String(ev["hazard"])).is_equal("fall")
	assert_str(String(ev["by_command"])).is_equal("move")
	assert_str(String(o.failure.code)).is_equal("fell_void")
	assert_bool(o.failure.terminal).is_true()
	assert_bool(bool(o.failure.message_args.get("edge", false))).is_true()
	assert_that(o.failure.cell).is_equal(Vector2i(2, 0))


## @test-id SIM-T08
func test_move_into_void_and_water_ignores_height() -> void:
	var v := _sim(["E→ _"], [], {"heights": ["10"]})
	var ov: CommandOutcome = _do(v, "move")
	assert_str(String(ov.status)).is_equal("failed")
	assert_str(String(ov.failure.code)).is_equal("fell_void")
	assert_str(String(_event(ov, "actor_fell")["hazard"])).is_equal("fall")
	var w := _sim(["E→ ~"], [], {"heights": ["10"]})
	var ow: CommandOutcome = _do(w, "move")
	assert_str(String(ow.status)).is_equal("failed")
	assert_str(String(ow.failure.code)).is_equal("fell_water")
	assert_str(String(_event(ow, "actor_fell")["hazard"])).is_equal("water")


## @test-id SIM-T09
func test_jump_delta_minus1_0_plus1() -> void:
	var expect: Dictionary = {"01": 1, "10": 0, "00": 0}
	for h: String in expect.keys():
		var sim := _sim(["E→ ."], [], {"heights": [h]})
		var o: CommandOutcome = _do(sim, "jump")
		assert_str(String(o.status)).override_failure_message(h).is_equal("ok")
		var ev: Dictionary = _event(o, "actor_jumped")
		assert_array(ev["to"]).is_equal([1, 0])
		assert_int(int(ev["to_h"])).override_failure_message(h).is_equal(int(expect[h]))
		assert_int(int(ev["from_h"])).is_equal(String(h[0]).to_int())
		assert_int(int(_actor(sim)["h"])).is_equal(int(expect[h]))


## @test-id SIM-T10
func test_jump_too_high() -> void:
	for pair: Array in [["02", 2], ["20", -2]]:
		var sim := _sim(["E→ ."], [], {"heights": [pair[0]]})
		var o: CommandOutcome = _do(sim, "jump")
		assert_str(String(o.status)).is_equal("blocked")
		var ev: Dictionary = _event(o, "actor_blocked")
		assert_str(String(ev["reason"])).is_equal("height")
		assert_str(String(ev["by_command"])).is_equal("jump")
		assert_str(String(o.warning.code)).is_equal("too_high")
		assert_str(o.warning.message_key).is_equal("core.warn.too_high")
		assert_int(int(o.warning.message_args["delta"])).is_equal(int(pair[1]))
		assert_array(_actor(sim)["cell"]).is_equal([0, 0])


## @test-id SIM-T11
func test_jump_into_void_falls() -> void:
	var sim := _sim(["E→ _"])
	var o: CommandOutcome = _do(sim, "jump")
	assert_str(String(o.status)).is_equal("failed")
	assert_str(String(o.failure.code)).is_equal("fell_void")
	assert_str(String(_event(o, "actor_fell")["by_command"])).is_equal("jump")


## @test-id SIM-T12
func test_wait_changes_only_tick() -> void:
	var sim := _sim(["E→ . G"], [], {"entities": [_ent("g1", "gem", [1, 0])]})
	var before: Dictionary = sim.snapshot().to_dict()
	var o: CommandOutcome = _do(sim, "wait")
	assert_str(String(o.status)).is_equal("ok")
	assert_array(_types(o)).is_equal(["actor_waited"])
	assert_int(int(_event(o, "actor_waited")["ticks"])).is_equal(1)
	before["tick"] = int(before["tick"]) + 1
	assert_str(_canon(sim.snapshot().to_dict())).is_equal(_canon(before))


## @test-id SIM-T13
func test_every_command_increments_tick() -> void:
	var sim := _sim(["E→ . .", ". . ."])
	assert_int(sim.snapshot().tick).is_equal(0)
	var seen: Array[int] = []
	for w: String in ["move", "jump", "right", "interact", "wait"]:
		_do(sim, w)
		seen.append(sim.snapshot().tick)
		sim.sense(&"blocked")      # 감지는 틱을 쓰지 않는다
		sim.sense(&"item")
	assert_array(seen).is_equal([1, 2, 3, 4, 5])
	assert_int(sim.snapshot().tick).is_equal(5)
	# 막힌 명령도 1틱
	var wall := _sim(["E→ #"])
	_do(wall, "move")
	assert_int(wall.snapshot().tick).is_equal(1)


# --- 감지 (§8.3) -----------------------------------------------------------------------------------------------------

## @test-id SIM-T14
func test_sense_blocked_table() -> void:
	# [이름, 행, 높이, 엔티티(앞 칸 (1,0)), value, reason, entity_id]
	var rows: Array = [
		["edge", ["E→"], [], [], true, "edge", ""],
		["wall", ["E→ #"], [], [], true, "wall", ""],
		["obstacle", ["E→ ."], [], [_ent("o1", "obstacle", [1, 0])], true, "obstacle", "o1"],
		["npc", ["E→ ."], [], [_ent("p1", "npc", [1, 0])], true, "npc", "p1"],
		["door_closed", ["E→ ."], [], [_ent("d1", "door", [1, 0])], true, "door_closed", "d1"],
		["void", ["E→ _"], [], [], true, "void", ""],
		["water", ["E→ ~"], [], [], true, "water", ""],
		["bridge_retracted_void", ["E→ _"], [], [_ent("b1", "bridge", [1, 0])], true, "void", "b1"],
		["bridge_retracted_water", ["E→ ~"], [], [_ent("b2", "bridge", [1, 0])], true, "water", "b2"],
		["height", ["E→ ."], ["01"], [], true, "height", ""],
		["ground", ["E→ ."], [], [], false, "clear", ""],
		["door_open", ["E→ ."], [], [_ent("d2", "door", [1, 0], {}, "open")], false, "clear", ""],
		["bridge_extended", ["E→ _"], [], [_ent("b3", "bridge", [1, 0], {}, "extended")], false, "clear", ""],
		["gem", ["E→ ."], [], [_ent("g1", "gem", [1, 0])], false, "clear", ""],
		["conveyor", ["E→ ."], [], [_ent("c1", "conveyor", [1, 0])], false, "clear", ""],
	]
	for row: Variant in rows:
		var r: Array = row
		var extra: Dictionary = {"entities": r[3]}
		if not (r[2] as Array).is_empty():
			extra["heights"] = r[2]
		var sim := _sim(r[1], [], extra)
		var s: SenseResult = sim.sense(&"blocked")
		var msg: String = String(r[0])
		assert_bool(s.value).override_failure_message(msg).is_equal(bool(r[4]))
		assert_str(String(s.reason)).override_failure_message(msg).is_equal(String(r[5]))
		assert_str(s.entity_id).override_failure_message(msg).is_equal(String(r[6]))
		assert_that(s.checked_cell).override_failure_message(msg).is_equal(Vector2i(1, 0))
		assert_int(s.tick).override_failure_message(msg).is_equal(1)
		assert_int(sim.snapshot().tick).override_failure_message(msg).is_equal(0)


## @test-id SIM-T15
func test_sense_item() -> void:
	var sim := _sim(["E→ ."], [], {"entities": [_ent("g1", "gem", [0, 0])]})
	var s1: SenseResult = sim.sense(&"item")
	assert_bool(s1.value).is_true()
	assert_str(String(s1.reason)).is_equal("item_here")
	assert_str(s1.entity_id).is_equal("g1")
	_do(sim, "interact")
	var s2: SenseResult = sim.sense(&"item")
	assert_bool(s2.value).is_false()
	assert_str(String(s2.reason)).is_equal("no_item")
	var expect: Dictionary = {"coin": false, "switch": false, "key": true, "package": true, "fuel_cell": true}
	for t: String in expect.keys():
		var other := _sim(["E→ ."], [], {"entities": [_ent("e1", t, [0, 0])]})
		assert_bool(other.sense(&"item").value).override_failure_message(t).is_equal(bool(expect[t]))


## @test-id SIM-T16
func test_sense_goal() -> void:
	var tile := _sim(["E→ G"])
	assert_str(String(tile.sense(&"goal").reason)).is_equal("not_goal")
	assert_bool(tile.sense(&"goal").value).is_false()
	_do(tile, "move")
	assert_bool(tile.sense(&"goal").value).is_true()
	assert_str(String(tile.sense(&"goal").reason)).is_equal("on_goal")
	var reach := _sim(["E→ . ."], [{"type": "reach", "cell": [1, 0]}])
	_do(reach, "move")
	assert_str(String(reach.sense(&"goal").reason)).is_equal("on_goal")
	_do(reach, "move")
	assert_str(String(reach.sense(&"goal").reason)).is_equal("not_goal")
	var gather := _sim(["E→ ."], [{"type": "collect_all", "entity_type": "gem"}], {"entities": [_ent("g1", "gem", [0, 0])]})
	assert_str(String(gather.sense(&"goal").reason)).is_equal("not_goal")
	_do(gather, "interact")
	var s: SenseResult = gather.sense(&"goal")
	assert_bool(s.value).is_true()
	assert_str(String(s.reason)).is_equal("goals_met")


# --- 수집·상호작용 (§8.5) --------------------------------------------------------------------------------------------

## @test-id SIM-T17
func test_collect_gem_key_package() -> void:
	for t: String in ["gem", "key", "package"]:
		var sim := _sim(["E→ ."], [], {"entities": [_ent("i1", t, [0, 0])]})
		var o: CommandOutcome = _do(sim, "interact")
		assert_str(String(o.status)).override_failure_message(t).is_equal("ok")
		assert_array(_types(o)).override_failure_message(t).is_equal(["item_collected"])
		var ev: Dictionary = _event(o, "item_collected")
		assert_str(String(ev["entity_id"])).is_equal("i1")
		assert_str(String(ev["entity_type"])).is_equal(t)
		assert_int(int((ev["inventory"] as Dictionary)[t])).is_equal(1)
		assert_int(int((_actor(sim)["inventory"] as Dictionary)[t])).is_equal(1)
		assert_bool(bool(_entity(sim, "i1")["collected"])).is_true()
		var again: CommandOutcome = _do(sim, "interact")
		assert_array(_types(again)).override_failure_message(t).is_equal(["interacted_nothing"])
		assert_str(String(again.warning.code)).is_equal("interacted_nothing")
		assert_int(int((_actor(sim)["inventory"] as Dictionary)[t])).is_equal(1)


## @test-id SIM-T18
func test_fuel_cell_adds_with_max() -> void:
	var sim := _sim(["E→ ."], [], {"entities": [_ent("f1", "fuel_cell", [0, 0], {"amount": 3})],
			"resources": {"fuel": 2}, "resource_rules": {"fuel": {"cost_per_move": 1, "cost_per_jump": 1, "max": 4}}})
	var o: CommandOutcome = _do(sim, "interact")
	assert_array(_types(o)).is_equal(["item_collected", "resource_changed"])
	var ev: Dictionary = _event(o, "resource_changed")
	assert_str(String(ev["resource"])).is_equal("fuel")
	assert_int(int(ev["from"])).is_equal(2)
	assert_int(int(ev["to"])).is_equal(4)
	assert_int(int(ev["delta"])).is_equal(2)
	assert_int(int((_actor(sim)["resources"] as Dictionary)["fuel"])).is_equal(4)


## @test-id SIM-T19
func test_coin_auto_collect_on_enter() -> void:
	var sim := _sim(["E→ ."], [], {"entities": [_ent("c1", "coin", [1, 0])]})
	var o: CommandOutcome = _do(sim, "move")
	assert_array(_types(o)).is_equal(["actor_moved", "item_collected"])
	assert_str(String(_event(o, "item_collected")["entity_id"])).is_equal("c1")
	assert_int(int((_actor(sim)["inventory"] as Dictionary)["coin"])).is_equal(1)
	assert_bool(bool(_entity(sim, "c1")["collected"])).is_true()


## @test-id SIM-T20
func test_switch_toggle_and_links() -> void:
	# d2 = 처음부터 열린 문(P3-I 단계 6 — R-β B14 "이미 그 상태면 이벤트 없음"의 판별)
	var sim := _sim(["E→ . _ ."], [], {"entities": [_ent("sw", "switch", [0, 0], {"links": ["d1", "b1", "d2"]}),
			_ent("d1", "door", [1, 0]), _ent("b1", "bridge", [2, 0]), _ent("d2", "door", [3, 0], {}, "open")]})
	var o1: CommandOutcome = _do(sim, "interact")
	var ev1: Array[Dictionary] = _events_of(o1, "entity_state_changed")
	assert_int(o1.events.size()).is_equal(3)                                   # d2는 이미 open — 이벤트 없음
	assert_array([ev1[0]["entity_id"], ev1[0]["from_state"], ev1[0]["to_state"], ev1[0]["cause"]]).is_equal(["sw", "off", "on", "interact"])
	assert_array([ev1[1]["entity_id"], ev1[1]["from_state"], ev1[1]["to_state"], ev1[1]["cause"]]).is_equal(["d1", "closed", "open", "link"])
	assert_array([ev1[2]["entity_id"], ev1[2]["from_state"], ev1[2]["to_state"], ev1[2]["cause"]]).is_equal(["b1", "retracted", "extended", "link"])
	assert_str(String(_entity(sim, "d2")["state"])).is_equal("open")
	var o2: CommandOutcome = _do(sim, "interact")
	var ev2: Array[Dictionary] = _events_of(o2, "entity_state_changed")
	assert_int(o2.events.size()).is_equal(4)
	assert_array([ev2[0]["entity_id"], ev2[0]["to_state"]]).is_equal(["sw", "off"])
	assert_array([ev2[1]["entity_id"], ev2[1]["to_state"]]).is_equal(["d1", "closed"])
	assert_array([ev2[2]["entity_id"], ev2[2]["to_state"]]).is_equal(["b1", "retracted"])
	assert_array([ev2[3]["entity_id"], ev2[3]["from_state"], ev2[3]["to_state"]]).is_equal(["d2", "open", "closed"])


## @test-id SIM-T21
func test_door_with_key() -> void:
	var sim := _sim(["E→ ."], [], {"inventory": {"key": 1}, "entities": [_ent("d1", "door", [1, 0])]})
	var o: CommandOutcome = _do(sim, "interact")
	assert_str(String(o.status)).is_equal("ok")
	assert_array(_types(o)).is_equal(["item_used", "entity_state_changed"])
	assert_str(String(_event(o, "item_used")["item"])).is_equal("key")
	assert_str(String(_event(o, "entity_state_changed")["to_state"])).is_equal("open")
	assert_str(String(_entity(sim, "d1")["state"])).is_equal("open")
	assert_int(int((_actor(sim)["inventory"] as Dictionary).get("key", 0))).is_equal(0)
	assert_object(o.warning).is_null()


## @test-id SIM-T22
func test_door_without_key_locked() -> void:
	var sim := _sim(["E→ ."], [], {"entities": [_ent("d1", "door", [1, 0])]})
	var o: CommandOutcome = _do(sim, "interact")
	assert_str(String(o.status)).is_equal("ok")
	assert_str(String(o.warning.code)).is_equal("door_locked")
	assert_str(String(o.warning.message_args["needs"])).is_equal("key")
	assert_str(o.warning.message_key).is_equal("core.warn.door_locked.needs_key")
	assert_str(String(_event(o, "interacted_nothing")["reason"])).is_equal("needs_key")
	assert_str(String(_entity(sim, "d1")["state"])).is_equal("closed")


## @test-id SIM-T23
func test_switch_only_door() -> void:
	var sim := _sim(["E→ ."], [], {"inventory": {"key": 1}, "entities": [_ent("d1", "door", [1, 0], {"requires_item": "none"})]})
	var o: CommandOutcome = _do(sim, "interact")
	assert_str(String(o.warning.code)).is_equal("door_locked")
	assert_str(String(o.warning.message_args["needs"])).is_equal("switch")
	assert_str(String(_event(o, "interacted_nothing")["reason"])).is_equal("needs_switch")
	assert_int(int((_actor(sim)["inventory"] as Dictionary)["key"])).is_equal(1)
	assert_str(String(_entity(sim, "d1")["state"])).is_equal("closed")


## @test-id SIM-T24
func test_npc_deliver() -> void:
	var sim := _sim(["E→ ."], [{"type": "deliver", "item": "package", "to_entity_id": "npc_pip"}],
			{"inventory": {"package": 1}, "entities": [_ent("npc_pip", "npc", [1, 0],
			{"accepts": ["package"], "line_key": "fixture.npc.pip.ask"})]})
	assert_bool(sim.evaluate_goals()[0].satisfied).is_false()
	var o: CommandOutcome = _do(sim, "interact")
	assert_array(_types(o)).is_equal(["item_delivered", "entity_state_changed", "npc_spoke", "goal_progress"])
	var ev: Dictionary = _event(o, "item_delivered")
	assert_str(String(ev["item"])).is_equal("package")
	assert_str(String(ev["to_entity_id"])).is_equal("npc_pip")
	assert_str(String(_event(o, "npc_spoke")["line_key"])).is_equal("core.dialog.npc_thanks")
	assert_str(String(_entity(sim, "npc_pip")["state"])).is_equal("served")
	assert_array(_entity(sim, "npc_pip")["received"]).is_equal(["package"])
	assert_int(int((_actor(sim)["inventory"] as Dictionary).get("package", 0))).is_equal(0)
	assert_bool(sim.evaluate_goals()[0].satisfied).is_true()
	# 이미 받은 NPC는 고맙다고만 한다
	var again: CommandOutcome = _do(sim, "interact")
	assert_array(_types(again)).is_equal(["npc_spoke"])
	assert_str(String(_event(again, "npc_spoke")["line_key"])).is_equal("core.dialog.npc_thanks")


## @test-id SIM-T25
func test_npc_without_item_speaks() -> void:
	var sim := _sim(["E→ ."], [], {"entities": [_ent("npc_pip", "npc", [1, 0],
			{"accepts": ["package"], "line_key": "fixture.npc.pip.ask"})]})
	var o: CommandOutcome = _do(sim, "interact")
	assert_str(String(o.status)).is_equal("ok")
	assert_array(_types(o)).is_equal(["npc_spoke"])
	assert_str(String(_event(o, "npc_spoke")["line_key"])).is_equal("fixture.npc.pip.ask")
	assert_object(o.warning).is_null()
	assert_str(String(_entity(sim, "npc_pip")["state"])).is_equal("idle")


## @test-id SIM-T26
func test_device_on_then_already_on() -> void:
	var sim := _sim(["E→ ."], [], {"entities": [_ent("dv", "device", [0, 0])]})
	var o1: CommandOutcome = _do(sim, "interact")
	assert_array(_types(o1)).is_equal(["entity_state_changed"])
	assert_str(String(_entity(sim, "dv")["state"])).is_equal("on")
	assert_object(o1.warning).is_null()
	var o2: CommandOutcome = _do(sim, "interact")
	assert_str(String(o2.status)).is_equal("ok")
	assert_str(String(o2.warning.code)).is_equal("interacted_nothing")
	assert_str(String(o2.warning.message_args["reason"])).is_equal("already_on")
	assert_str(String(_event(o2, "interacted_nothing")["reason"])).is_equal("already_on")
	assert_str(String(_entity(sim, "dv")["state"])).is_equal("on")


## @test-id SIM-T27
func test_interact_nothing() -> void:
	var sim := _sim(["E→ ."])
	var o: CommandOutcome = _do(sim, "interact")
	assert_str(String(o.status)).is_equal("ok")
	assert_array(_types(o)).is_equal(["interacted_nothing"])
	var ev: Dictionary = _event(o, "interacted_nothing")
	assert_str(String(ev["reason"])).is_equal("nothing_here")
	assert_array(ev["cell_checked"]).is_equal([0, 0])
	assert_str(String(o.warning.code)).is_equal("interacted_nothing")
	assert_str(o.warning.message_key).is_equal("core.warn.interacted_nothing.nothing_here")
	# 장애물 앞 = 쓸 수 없는 것
	var rock := _sim(["E→ ."], [], {"entities": [_ent("o1", "obstacle", [1, 0])]})
	assert_str(String(_event(_do(rock, "interact"), "interacted_nothing")["reason"])).is_equal("not_usable")


## @test-id SIM-T28
func test_interact_fallthrough_to_front() -> void:
	var sim := _sim(["E→ ."], [], {"inventory": {"package": 1}, "entities": [_ent("dv", "device", [0, 0], {}, "on"),
			_ent("npc_pip", "npc", [1, 0], {"accepts": ["package"], "line_key": "fixture.npc.pip.ask"})]})
	var o: CommandOutcome = _do(sim, "interact")
	assert_array(_types(o)).is_equal(["item_delivered", "entity_state_changed", "npc_spoke"])
	assert_str(String(_entity(sim, "npc_pip")["state"])).is_equal("served")
	assert_str(String(_entity(sim, "dv")["state"])).is_equal("on")
	assert_object(o.warning).is_null()


## @test-id SIM-T29
func test_interact_here_priority() -> void:
	var sim := _sim(["E→ ."], [], {"inventory": {"key": 1}, "entities": [_ent("g1", "gem", [0, 0]), _ent("d1", "door", [1, 0])]})
	var o: CommandOutcome = _do(sim, "interact")
	assert_array(_types(o)).is_equal(["item_collected"])
	assert_bool(bool(_entity(sim, "g1")["collected"])).is_true()
	assert_str(String(_entity(sim, "d1")["state"])).is_equal("closed")
	assert_int(int((_actor(sim)["inventory"] as Dictionary)["key"])).is_equal(1)


# --- 컨베이어·다리·연료 (§8.6) ---------------------------------------------------------------------------------------

## @test-id SIM-T30
func test_conveyor_chain() -> void:
	var sim := _sim(["E→ . . . ."], [], {"entities": [_ent("c1", "conveyor", [1, 0], {"dir": "E"}),
			_ent("c2", "conveyor", [2, 0], {"dir": "E"})]})
	var o: CommandOutcome = _do(sim, "move")
	assert_str(String(o.status)).is_equal("ok")
	assert_array(_types(o)).is_equal(["actor_moved", "actor_conveyed", "actor_conveyed"])
	var conv: Array[Dictionary] = _events_of(o, "actor_conveyed")
	assert_array([conv[0]["from"], conv[0]["to"], conv[0]["entity_id"]]).is_equal([[1, 0], [2, 0], "c1"])
	assert_array([conv[1]["from"], conv[1]["to"], conv[1]["entity_id"]]).is_equal([[2, 0], [3, 0], "c2"])
	assert_array(_actor(sim)["cell"]).is_equal([3, 0])
	assert_str(String(_actor(sim)["facing"])).is_equal("E")


## @test-id SIM-T31
func test_conveyor_into_wall_stops() -> void:
	var sim := _sim(["E→ . #"], [], {"entities": [_ent("c1", "conveyor", [1, 0], {"dir": "E"})]})
	var o: CommandOutcome = _do(sim, "move")
	assert_str(String(o.status)).is_equal("ok")
	assert_array(_types(o)).is_equal(["actor_moved"])
	assert_object(o.warning).is_null()
	assert_array(_actor(sim)["cell"]).is_equal([1, 0])


## @test-id SIM-T32
func test_conveyor_into_void_falls() -> void:
	var sim := _sim(["E→ . _"], [], {"entities": [_ent("c1", "conveyor", [1, 0], {"dir": "E"})]})
	var o: CommandOutcome = _do(sim, "move")
	assert_str(String(o.status)).is_equal("failed")
	assert_array(_types(o)).is_equal(["actor_moved", "actor_fell"])
	assert_str(String(_event(o, "actor_fell")["by_command"])).is_equal("convey")
	assert_array(_event(o, "actor_fell")["into"]).is_equal([2, 0])
	assert_str(String(o.failure.code)).is_equal("fell_void")
	assert_str(String(o.failure.message_args["cause"])).is_equal("conveyor")
	assert_str(o.failure.message_key).is_equal("core.fail.fell_void.conveyor")


## @test-id SIM-T33
func test_conveyor_loop() -> void:
	var sim := _sim(["E→ . .", ". . ."], [], {"entities": [_ent("ce", "conveyor", [1, 0], {"dir": "E"}),
			_ent("cs", "conveyor", [2, 0], {"dir": "S"}), _ent("cw", "conveyor", [2, 1], {"dir": "W"}),
			_ent("cn", "conveyor", [1, 1], {"dir": "N"})]})
	var o: CommandOutcome = _do(sim, "move")
	assert_str(String(o.status)).is_equal("failed")
	assert_str(String(o.failure.code)).is_equal("conveyor_loop")
	assert_that(o.failure.cell).is_equal(Vector2i(1, 0))
	assert_array(_types(o)).is_equal(["actor_moved", "actor_conveyed", "actor_conveyed", "actor_conveyed", "actor_conveyed"])


## @test-id SIM-T34
func test_conveyor_off_and_switch_on() -> void:
	var off := _sim(["E→ . ."], [], {"entities": [_ent("c1", "conveyor", [1, 0], {"dir": "E"}, "off")]})
	var o1: CommandOutcome = _do(off, "move")
	assert_array(_types(o1)).is_equal(["actor_moved"])
	assert_array(_actor(off)["cell"]).is_equal([1, 0])
	var sw := _sim(["E→ . ."], [], {"entities": [_ent("sw", "switch", [0, 0], {"links": ["c1"]}),
			_ent("c1", "conveyor", [1, 0], {"dir": "E"}, "off")]})
	var on: CommandOutcome = _do(sw, "interact")
	assert_str(String(_events_of(on, "entity_state_changed")[1]["to_state"])).is_equal("on")
	var o2: CommandOutcome = _do(sw, "move")
	assert_array(_types(o2)).is_equal(["actor_moved", "actor_conveyed"])
	assert_array(_actor(sw)["cell"]).is_equal([2, 0])


## @test-id SIM-T35
func test_bridge_states() -> void:
	var closed := _sim(["E→ _ ."], [], {"entities": [_ent("b1", "bridge", [1, 0])]})
	var s1: SenseResult = closed.sense(&"blocked")
	assert_bool(s1.value).is_true()
	assert_str(String(s1.reason)).is_equal("void")
	assert_str(s1.entity_id).is_equal("b1")
	var o1: CommandOutcome = _do(closed, "move")
	assert_str(String(o1.failure.code)).is_equal("fell_void")
	var open := _sim(["E→ _ ."], [], {"entities": [_ent("sw", "switch", [0, 0], {"links": ["b1"]}), _ent("b1", "bridge", [1, 0])]})
	_do(open, "interact")
	var s2: SenseResult = open.sense(&"blocked")
	assert_bool(s2.value).is_false()
	assert_str(String(s2.reason)).is_equal("clear")
	var o2: CommandOutcome = _do(open, "move")
	assert_str(String(o2.status)).is_equal("ok")
	assert_array(_actor(open)["cell"]).is_equal([1, 0])


## @test-id SIM-T36
func test_fuel_rules() -> void:
	var rules: Dictionary = {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}}
	var sim := _sim(["E→ . . ."], [], {"resources": {"fuel": 1}, "resource_rules": rules})
	var o1: CommandOutcome = _do(sim, "move")
	assert_str(String(o1.status)).is_equal("ok")
	assert_array(_types(o1)).is_equal(["resource_changed", "actor_moved"])
	assert_int(int((_actor(sim)["resources"] as Dictionary)["fuel"])).is_equal(0)
	var o2: CommandOutcome = _do(sim, "move")
	assert_str(String(o2.status)).is_equal("failed")
	assert_str(String(o2.failure.code)).is_equal("out_of_fuel")
	var oof: Dictionary = _event(o2, "out_of_fuel")
	assert_array([oof["needed"], oof["have"]]).is_equal([1, 0])
	assert_array(_actor(sim)["cell"]).is_equal([1, 0])
	var wall := _sim(["E→ #"], [], {"resources": {"fuel": 0}, "resource_rules": rules})
	var o3: CommandOutcome = _do(wall, "move")
	assert_str(String(o3.status)).is_equal("blocked")       # 막힘 판정이 연료 판정보다 먼저(M1 → M3)
	assert_object(o3.failure).is_null()
	var o4: CommandOutcome = _do(wall, "right")
	assert_str(String(o4.status)).is_equal("ok")             # 회전은 연료 없음
	assert_int(int((_actor(wall)["resources"] as Dictionary)["fuel"])).is_equal(0)


# --- 목표 (§8.7) -----------------------------------------------------------------------------------------------------

func _goal_row(sim: BoardSimulation) -> Array:
	var g: GoalStatus = sim.evaluate_goals()[0]
	return [g.satisfied, g.current, g.required]


## @test-id SIM-T37
func test_goal_status_all_types() -> void:
	# reach(cell null = 아무 goal 타일)
	var reach := _sim(["E→ G"], [{"type": "reach"}])
	assert_array(_goal_row(reach)).is_equal([false, 0, 1])
	_do(reach, "move")
	assert_array(_goal_row(reach)).is_equal([true, 1, 1])
	# collect_all
	var all := _sim(["E→ ."], [{"type": "collect_all", "entity_type": "gem"}],
			{"entities": [_ent("g1", "gem", [0, 0]), _ent("g2", "gem", [1, 0])]})
	_do(all, "interact")
	assert_array(_goal_row(all)).is_equal([false, 1, 2])
	_run(all, ["move", "interact"])
	assert_array(_goal_row(all)).is_equal([true, 2, 2])
	# collect_count
	var count := _sim(["E→ ."], [{"type": "collect_count", "entity_type": "gem", "count": 1}],
			{"entities": [_ent("g1", "gem", [0, 0]), _ent("g2", "gem", [1, 0])]})
	assert_array(_goal_row(count)).is_equal([false, 0, 1])
	_do(count, "interact")
	assert_array(_goal_row(count)).is_equal([true, 1, 1])
	# deliver
	var deliver := _sim(["E→ ."], [{"type": "deliver", "item": "package", "to_entity_id": "npc_pip"}],
			{"inventory": {"package": 1}, "entities": [_ent("npc_pip", "npc", [1, 0], {"accepts": ["package"]})]})
	assert_array(_goal_row(deliver)).is_equal([false, 0, 1])
	_do(deliver, "interact")
	assert_array(_goal_row(deliver)).is_equal([true, 1, 1])
	# activate_all(state 생략 = on)
	var act := _sim(["E→ ."], [{"type": "activate_all", "entity_type": "device"}],
			{"entities": [_ent("d1", "device", [0, 0]), _ent("d2", "device", [1, 0])]})
	_do(act, "interact")
	assert_array(_goal_row(act)).is_equal([false, 1, 2])
	_run(act, ["move", "interact"])
	assert_array(_goal_row(act)).is_equal([true, 2, 2])
	# entity_state
	var es := _sim(["E→ ."], [{"type": "entity_state", "entity_id": "door_1", "state": "open"}],
			{"inventory": {"key": 1}, "entities": [_ent("door_1", "door", [1, 0])]})
	assert_array(_goal_row(es)).is_equal([false, 0, 1])
	_do(es, "interact")
	assert_array(_goal_row(es)).is_equal([true, 1, 1])
	# resource_at_least
	var res := _sim(["E→ ."], [{"type": "resource_at_least", "resource": "fuel", "amount": 3}],
			{"resources": {"fuel": 2}, "resource_rules": {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}},
			"entities": [_ent("f1", "fuel_cell", [0, 0], {"amount": 1})]})
	assert_array(_goal_row(res)).is_equal([false, 2, 3])
	_do(res, "interact")
	assert_array(_goal_row(res)).is_equal([true, 3, 3])
	# 목표 7종을 모두 보았다(StageEvaluator.KNOWN_GOAL_TYPES와 같은 목록)
	assert_int(StageEvaluator.KNOWN_GOAL_TYPES.size()).is_equal(7)


## @test-id SIM-T38
func test_goal_progress_events() -> void:
	var sim := _sim(["E→ ."], [{"type": "collect_all", "entity_type": "gem"}],
			{"entities": [_ent("g1", "gem", [0, 0]), _ent("g2", "gem", [1, 0])]})
	var o: CommandOutcome = _do(sim, "interact")
	var gp: Array[Dictionary] = _events_of(o, "goal_progress")
	assert_int(gp.size()).is_equal(1)
	assert_array([gp[0]["goal_index"], gp[0]["goal_type"], gp[0]["current"], gp[0]["required"], gp[0]["satisfied"]]) \
			.is_equal([0, "collect_all", 1, 2, false])
	assert_str(String(o.events.back().type)).is_equal("goal_progress")     # goal_progress가 맨 뒤(§8.9)
	# 목표 상태가 바뀌지 않은 명령에는 없다
	assert_int(_events_of(_do(sim, "wait"), "goal_progress").size()).is_equal(0)


# --- 스냅숏·결정성 (§8.9·DATA_MODEL §10.5) ---------------------------------------------------------------------------

func _rich_board() -> BoardSimulation:
	return _sim(["E→ . . _ G", ". . . . ."], [{"type": "reach"}, {"type": "collect_all", "entity_type": "gem"}],
			{"inventory": {"key": 1}, "resources": {"fuel": 9}, "resource_rules": {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}},
			"entities": [_ent("sw", "switch", [0, 0], {"links": ["b1"]}), _ent("g1", "gem", [1, 0]),
			_ent("c1", "conveyor", [2, 0], {"dir": "S"}), _ent("b1", "bridge", [3, 0]), _ent("d1", "door", [1, 1])]})


## @test-id SIM-T39
func test_snapshot_restore_roundtrip() -> void:
	var sim := _rich_board()
	var first: BoardSnapshot = sim.snapshot()
	var first_d: String = _canon(first.to_dict())
	_run(sim, ["interact", "move", "interact", "move", "left", "jump", "wait", "right", "back", "interact"])
	assert_int(sim.snapshot().tick).is_equal(10)
	assert_str(_canon(sim.snapshot().to_dict())).is_not_equal(first_d)
	sim.restore(first)
	assert_str(_canon(sim.snapshot().to_dict())).is_equal(first_d)
	assert_int(sim.snapshot().tick).is_equal(0)
	# 사진은 사본이다 — 돌려받은 스냅숏을 바꿔도 보드는 그대로
	var snap: BoardSnapshot = sim.snapshot()
	(snap.actor["inventory"] as Dictionary)["gem"] = 99
	assert_str(_canon(sim.snapshot().to_dict())).is_equal(first_d)


func _event_dicts(o: CommandOutcome) -> Array:
	var out: Array = []
	for e: SimulationEvent in o.events:
		out.append(e.to_dict())
	return out


## @test-id SIM-T40
func test_determinism_events() -> void:
	var steps: Array = ["interact", "move", "interact", "move", "right", "jump", "wait", "interact", "left", "move", "back"]
	var reference: String = ""
	for run: int in range(100):
		_seq = 0
		var sim := _rich_board()
		var trail: Array = []
		for w: Variant in steps:
			trail.append(_event_dicts(_do(sim, String(w))))
		var text: String = _canon(trail)
		if run == 0:
			reference = text
		else:
			assert_str(text).override_failure_message("run %d differs" % run).is_equal(reference)
	assert_str(reference).contains("actor_conveyed")


## @test-id SIM-T41
func test_events_reference_command() -> void:
	var sim := _sim(["E→ . . G"], [{"type": "reach"}], {"entities": [_ent("c1", "conveyor", [1, 0], {"dir": "E"}),
			_ent("c2", "conveyor", [2, 0], {"dir": "E"})]})
	var c := Command.new()
	c.seq = 7
	c.command = &"move"
	c.args = {"direction": "forward"}
	c.node_id = "n42"
	var o: CommandOutcome = sim.apply_command(c)
	assert_array(_types(o)).is_equal(["actor_moved", "actor_conveyed", "actor_conveyed", "goal_progress"])
	for e: SimulationEvent in o.events:
		assert_int(e.command_seq).override_failure_message(String(e.type)).is_equal(7)
		assert_str(e.node_id).override_failure_message(String(e.type)).is_equal("n42")
		assert_str(e.actor_id).is_equal("boko")
	# 틱 넘김 이벤트도 원인 명령을 가리킨다
	var cloud := _sim(["E→ c(2,1,0)"])
	var w := Command.new()
	w.seq = 3
	w.command = &"wait"
	w.node_id = "n9"
	var ow: CommandOutcome = cloud.apply_command(w)
	assert_str(String(ow.events[0].type)).is_equal("entity_state_changed")
	assert_int(ow.events[0].command_seq).is_equal(3)
	assert_str(ow.events[0].node_id).is_equal("n9")


## @test-id SIM-T42
func test_every_command_emits_event() -> void:
	var rules: Dictionary = {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}}
	# [이름, 행, extra, 명령 열(마지막 결과를 본다)]
	var cases: Array = [
		["vanish", ["c(4,2,1) ."], {"start": {"cell": [0, 0], "facing": "E"}}, ["wait"]],
		["move_flat", ["E→ ."], {}, ["move"]],
		["move_cloud_solid", ["E→ c(4,2,3) ."], {}, ["move"]],
		["move_wall", ["E→ #"], {}, ["move"]],
		["move_height", ["E→ ."], {"heights": ["01"]}, ["move"]],
		["move_fall", ["E→ _"], {}, ["move"]],
		["move_fuel", ["E→ ."], {"resources": {"fuel": 0}, "resource_rules": rules}, ["move"]],
		["jump_ok", ["E→ ."], {"heights": ["01"]}, ["jump"]],
		["jump_too_high", ["E→ ."], {"heights": ["02"]}, ["jump"]],
		["jump_wall", ["E→ #"], {}, ["jump"]],
		["jump_fall", ["E→ _"], {}, ["jump"]],
		["jump_fuel", ["E→ ."], {"resources": {"fuel": 0}, "resource_rules": rules}, ["jump"]],
		["convey_fall", ["E→ . _"], {"entities": [_ent("c1", "conveyor", [1, 0])]}, ["move"]],
		["convey_loop", ["E→ . .", ". . ."], {"entities": [_ent("ce", "conveyor", [1, 0], {"dir": "E"}),
				_ent("cs", "conveyor", [2, 0], {"dir": "S"}), _ent("cw", "conveyor", [2, 1], {"dir": "W"}),
				_ent("cn", "conveyor", [1, 1], {"dir": "N"})]}, ["move"]],
		["turn", ["E→"], {}, ["left"]],
		["wait", ["E→"], {}, ["wait"]],
		["interact_collect", ["E→"], {"entities": [_ent("g1", "gem", [0, 0])]}, ["interact"]],
		["interact_switch", ["E→ ."], {"entities": [_ent("sw", "switch", [0, 0])]}, ["interact"]],
		["interact_device_on", ["E→"], {"entities": [_ent("dv", "device", [0, 0])]}, ["interact", "interact"]],
		["interact_door_key", ["E→ ."], {"inventory": {"key": 1}, "entities": [_ent("d1", "door", [1, 0])]}, ["interact"]],
		["interact_door_locked", ["E→ ."], {"entities": [_ent("d1", "door", [1, 0])]}, ["interact"]],
		["interact_door_open", ["E→ ."], {"entities": [_ent("d1", "door", [1, 0], {}, "open")]}, ["interact"]],
		["interact_npc", ["E→ ."], {"entities": [_ent("p1", "npc", [1, 0])]}, ["interact"]],
		["interact_obstacle", ["E→ ."], {"entities": [_ent("o1", "obstacle", [1, 0])]}, ["interact"]],
		["interact_nothing", ["E→"], {}, ["interact"]],
	]
	for c: Variant in cases:
		var row: Array = c
		var sim := _sim(row[1], [], row[2])
		var o: CommandOutcome = _run(sim, row[3])
		assert_int(o.events.size()).override_failure_message(String(row[0])).is_greater_equal(1)


# --- 전역 틱·구름 발판 (D-031, §8.2 SIM-TK·§8.6) -----------------------------------------------------------------

## @test-id SIM-T43
func test_timed_platform_rule_boundaries() -> void:
	for spec: Array in [[2, 1, 0], [4, 2, 1], [8, 7, 7], [5, 1, 4]]:
		var period: int = spec[0]
		var on: int = spec[1]
		var phase: int = spec[2]
		var params: Dictionary = {"period": period, "solid_ticks": on, "phase": phase}
		for t: int in range(2 * period + 1):
			var expect: bool = ((t + phase) % period) < on
			var msg: String = "%s t=%d" % [str(spec), t]
			assert_bool(TimedPlatformRule.is_solid(params, t)).override_failure_message(msg).is_equal(expect)
			assert_str(String(TimedPlatformRule.state_at(params, t))).override_failure_message(msg) \
					.is_equal("solid" if expect else "gone")
			var m: int = (t + phase) % period
			if m == on - 1:
				assert_bool(TimedPlatformRule.is_solid(params, t)).override_failure_message("edge on " + msg).is_true()
			elif m == on:
				assert_bool(TimedPlatformRule.is_solid(params, t)).override_failure_message("edge off " + msg).is_false()


func _tick_changes(o: CommandOutcome) -> Array:
	var out: Array = []
	for e: SimulationEvent in o.events:
		if e.type == &"entity_state_changed" and String(e.data.get("cause", "")) == "tick":
			out.append([String(e.data["entity_id"]), String(e.data["from_state"]), String(e.data["to_state"])])
	return out


## @test-id SIM-T44
func test_tick_state_change_events_first() -> void:
	var sim := _sim(["# W← c(2,1,0) c(4,2,1)"])
	var o1: CommandOutcome = _do(sim, "wait")
	assert_array(_types(o1)).is_equal(["entity_state_changed", "entity_state_changed", "actor_waited"])
	assert_array(_tick_changes(o1)).is_equal([["cloud_1", "solid", "gone"], ["cloud_2", "solid", "gone"]])
	var ev: Dictionary = _event(o1, "entity_state_changed")
	assert_str(String(ev["entity_type"])).is_equal("timed_platform")
	assert_str(String(ev["cause"])).is_equal("tick")
	var o2: CommandOutcome = _do(sim, "wait")
	assert_array(_types(o2)).is_equal(["entity_state_changed", "actor_waited"])
	assert_array(_tick_changes(o2)).is_equal([["cloud_1", "gone", "solid"]])
	var o3: CommandOutcome = _do(sim, "wait")
	assert_array(_tick_changes(o3)).is_equal([["cloud_1", "solid", "gone"], ["cloud_2", "gone", "solid"]])
	assert_str(String(o3.events.back().type)).is_equal("actor_waited")
	# 막힌 명령도 1틱 — 틱 넘김 이벤트가 actor_blocked 앞
	var o4: CommandOutcome = _do(sim, "move")
	assert_str(String(o4.status)).is_equal("blocked")
	assert_array(_types(o4)).is_equal(["entity_state_changed", "actor_blocked"])
	assert_array(_tick_changes(o4)).is_equal([["cloud_1", "gone", "solid"]])


## @test-id SIM-T45
func test_move_onto_cloud_uses_new_tick() -> void:
	# s10 구름(4,2,1): 틱 0 있음 · 1 없음 · 2 없음 · 3 있음
	var a := _sim(["E→ c(4,2,1) ."])
	var oa: CommandOutcome = _do(a, "move")                         # 틱 0 → 1(없음)
	assert_str(String(oa.status)).is_equal("failed")
	assert_str(String(_event(oa, "actor_fell")["by_command"])).is_equal("move")
	assert_str(String(oa.failure.code)).is_equal("fell_void")
	assert_bool(oa.failure.message_args.has("cause")).is_false()
	assert_str(oa.failure.message_key).is_equal("core.fail.fell_void")
	var b := _sim(["E→ c(4,2,1) ."])
	_run(b, ["wait", "wait"])                                         # 틱 2(없음)
	var ob: CommandOutcome = _do(b, "move")                          # → 틱 3(있음)
	assert_str(String(ob.status)).is_equal("ok")
	assert_array(_event(ob, "actor_moved")["to"]).is_equal([1, 0])
	assert_array(_actor(b)["cell"]).is_equal([1, 0])


## @test-id SIM-T46
func test_cloud_vanish_under_actor() -> void:
	for what: String in ["wait", "left", "interact"]:
		var sim := _sim(["c(4,2,1) ."], [], {"start": {"cell": [0, 0], "facing": "E"}})
		var o: CommandOutcome = _do(sim, what)
		assert_str(String(o.status)).override_failure_message(what).is_equal("failed")
		assert_array(_types(o)).override_failure_message(what).is_equal(["entity_state_changed", "actor_fell"])
		assert_str(String(_event(o, "entity_state_changed")["to_state"])).is_equal("gone")
		var fell: Dictionary = _event(o, "actor_fell")
		assert_array([fell["into"], fell["hazard"], fell["by_command"]]).is_equal([[0, 0], "fall", "vanish"])
		assert_str(String(o.failure.code)).is_equal("fell_void")
		assert_str(o.failure.message_key).is_equal("core.fail.fell_void.vanish")
		assert_str(String(o.failure.message_args["cause"])).is_equal("vanish")
		assert_str(o.failure.entity_id).is_equal("cloud_1")
		assert_str(String(_actor(sim)["facing"])).override_failure_message(what).is_equal("E")


## @test-id SIM-T47
func test_sense_blocked_uses_next_tick() -> void:
	var sim := _sim(["E→ c(4,2,1)"], [{"type": "reach", "cell": [0, 0]}], {"entities": [_ent("g1", "gem", [0, 0])]})
	var s0: SenseResult = sim.sense(&"blocked")                     # 지금(0) 있음 · 다음(1) 없음
	assert_bool(s0.value).is_true()
	assert_str(String(s0.reason)).is_equal("void")
	assert_str(s0.entity_id).is_equal("cloud_1")
	assert_int(s0.tick).is_equal(1)
	assert_int(sim.sense(&"item").tick).is_equal(0)
	assert_int(sim.sense(&"goal").tick).is_equal(0)
	assert_int(sim.snapshot().tick).is_equal(0)
	_run(sim, ["wait", "wait"])                                       # 지금(2) 없음 · 다음(3) 있음
	var s2: SenseResult = sim.sense(&"blocked")
	assert_bool(s2.value).is_false()
	assert_str(String(s2.reason)).is_equal("clear")
	assert_int(s2.tick).is_equal(3)
	assert_int(sim.sense(&"item").tick).is_equal(2)
	assert_int(sim.sense(&"goal").tick).is_equal(2)
	assert_int(sim.snapshot().tick).is_equal(2)


## @test-id SIM-T48
func test_sense_blocked_agrees_with_next_move() -> void:
	var seen_yes: int = 0
	var seen_no: int = 0
	for spec: Array in [[4, 2, 1], [2, 1, 0], [8, 3, 5]]:
		var period: int = spec[0]
		for k: int in range(period):
			var sim := _sim(["E→ c(%d,%d,%d) ." % [spec[0], spec[1], spec[2]]])
			for _i: int in range(k):
				_do(sim, "wait")
			var s: SenseResult = sim.sense(&"blocked")
			var o: CommandOutcome = _do(sim, "move")
			var msg: String = "%s start=%d" % [str(spec), k]
			if s.value:
				seen_yes += 1
				assert_str(String(o.status)).override_failure_message(msg).is_equal("failed")
				assert_str(String(o.failure.code)).override_failure_message(msg).is_equal("fell_void")
				assert_str(String(_event(o, "actor_fell")["by_command"])).is_equal("move")
			else:
				seen_no += 1
				assert_str(String(o.status)).override_failure_message(msg).is_equal("ok")
				assert_array(_event(o, "actor_moved")["to"]).override_failure_message(msg).is_equal([1, 0])
	assert_int(seen_yes).is_greater(0)
	assert_int(seen_no).is_greater(0)


## @test-id SIM-T49
func test_jump_and_conveyor_onto_cloud() -> void:
	var a := _sim(["E→ c(4,2,1)"], [], {"heights": ["01"]})
	_run(a, ["wait", "wait"])
	var oa: CommandOutcome = _do(a, "jump")                          # 틱 3(있음)
	assert_str(String(oa.status)).is_equal("ok")
	assert_int(int(_event(oa, "actor_jumped")["to_h"])).is_equal(1)
	var b := _sim(["E→ c(4,2,1)"], [], {"heights": ["01"]})
	var ob: CommandOutcome = _do(b, "jump")                          # 틱 1(없음)
	assert_str(String(ob.failure.code)).is_equal("fell_void")
	assert_str(String(_event(ob, "actor_fell")["by_command"])).is_equal("jump")
	var c := _sim(["E→ . . c(4,2,1)"], [], {"entities": [_ent("k1", "conveyor", [1, 0], {"dir": "E"}),
			_ent("k2", "conveyor", [2, 0], {"dir": "E"})]})
	var oc: CommandOutcome = _do(c, "move")                          # 틱 1 — 구름 없음
	assert_array(_types(oc)).is_equal(["entity_state_changed", "actor_moved", "actor_conveyed", "actor_fell"])
	assert_str(String(_event(oc, "actor_fell")["by_command"])).is_equal("convey")
	assert_str(String(oc.failure.message_args["cause"])).is_equal("conveyor")
	assert_str(oc.failure.entity_id).is_equal("cloud_1")


## @test-id SIM-T50
func test_snapshot_restore_recomputes_cloud_state() -> void:
	var sim := _sim(["E→ c(4,2,1) ."])
	var s0: BoardSnapshot = sim.snapshot()
	_run(sim, ["wait", "wait", "wait", "wait", "wait"])
	var s5: BoardSnapshot = sim.snapshot()
	assert_int(s5.tick).is_equal(5)
	assert_str(String((s5.entities[0] as Dictionary)["state"])).is_equal("gone")     # (5 + 1) mod 4 = 2 ≥ 2
	sim.restore(s0)
	assert_int(sim.snapshot().tick).is_equal(0)
	assert_str(String(_entity(sim, "cloud_1")["state"])).is_equal("solid")
	# 저장된 state는 믿지 않는다 — 틱에서 다시 계산
	var lie: BoardSnapshot = BoardSnapshot.from_dict(s5.to_dict()).value
	(lie.entities[0] as Dictionary)["state"] = "solid"
	sim.restore(lie)
	assert_int(sim.snapshot().tick).is_equal(5)
	assert_str(String(_entity(sim, "cloud_1")["state"])).is_equal("gone")
	assert_str(_canon(sim.snapshot().to_dict())).is_equal(_canon(s5.to_dict()))
	# 되돌린 뒤 다음 틱 판정도 다시 계산한 상태로(틱 6 = 없음 → 7 = 있음)
	assert_bool(sim.sense(&"blocked").value).is_true()


# --- 무한 반복 열쇠 (TP-7·VM-E2) -------------------------------------------------------------------------------------

## @test-id SIM-T51
func test_state_key_uses_tick_mod_lcm() -> void:
	var none := _sim(["E→ . ."])
	assert_int(none.get_cycle_lcm()).is_equal(1)
	var k0: String = none.state_key()
	_do(none, "wait")
	assert_str(none.state_key()).is_equal(k0)
	var four := _sim(["E→ . c(4,2,0)"])
	assert_int(four.get_cycle_lcm()).is_equal(4)
	var keys4: Dictionary = {}
	for t: int in range(1, 6):
		_do(four, "wait")
		keys4[t] = four.state_key()
	assert_str(String(keys4[1])).is_equal(String(keys4[5]))
	assert_str(String(keys4[1])).is_not_equal(String(keys4[2]))
	var twelve := _sim(["E→ c(4,2,0) c(6,3,0)"])
	assert_int(twelve.get_cycle_lcm()).is_equal(12)
	var keys12: Dictionary = {}
	for t: int in range(1, 14):
		_do(twelve, "wait")
		keys12[t] = twelve.state_key()
	assert_str(String(keys12[1])).is_equal(String(keys12[13]))
	assert_str(String(keys12[1])).is_not_equal(String(keys12[5]))
	assert_str(String(keys12[13])).contains("\"tick\":1")
	assert_str(String(keys12[13])).not_contains("\"tick\":13")


func _key_boards() -> Array:
	return [
		[_sim(["E→ . . G"]), ["move", "right", "wait"]],
		[_sim(["E→ . c(4,2,1) ."]), ["wait", "move", "wait"]],
		[_rich_board(), ["interact", "move", "interact", "move", "wait"]],
	]


## 잎 경로 목록(사전 키·배열 칸). 빈 사전·빈 배열도 잎으로 센다(무언가 넣을 수 있는 자리)
func _leaves(v: Variant, path: Array, out: Array) -> void:
	if typeof(v) == TYPE_DICTIONARY and not (v as Dictionary).is_empty():
		for k: Variant in (v as Dictionary).keys():
			_leaves((v as Dictionary)[k], path + [k], out)
	elif typeof(v) == TYPE_ARRAY and not (v as Array).is_empty() and not _is_cell(v):
		for i: int in range((v as Array).size()):
			_leaves((v as Array)[i], path + [i], out)
	else:
		out.append(path)


func _is_cell(v: Variant) -> bool:
	return typeof(v) == TYPE_ARRAY and (v as Array).size() == 2 and typeof((v as Array)[0]) == TYPE_INT \
			and typeof((v as Array)[1]) == TYPE_INT


func _mutate(root: Dictionary, path: Array) -> Dictionary:
	var d: Dictionary = root.duplicate(true)
	var parent: Variant = d
	for i: int in range(path.size() - 1):
		parent = parent[path[i]]
	var last: Variant = path.back()
	var old: Variant = parent[last]
	var changed: Variant
	match typeof(old):
		TYPE_INT:
			changed = int(old) + 1
		TYPE_BOOL:
			changed = not bool(old)
		TYPE_STRING:
			changed = "N" if String(old) == "E" else ("E" if Dir.is_code(String(old)) else String(old) + "_x")
		TYPE_DICTIONARY:
			changed = {"gem": 1}
		TYPE_ARRAY:
			changed = [int((old as Array)[0]) + 1, (old as Array)[1]] if _is_cell(old) else ["gem"]
		_:
			changed = old
	parent[last] = changed
	return d


## @test-id SIM-T52
func test_state_key_is_canonical_snapshot() -> void:
	for pair: Variant in _key_boards():
		var sim: BoardSimulation = (pair as Array)[0]
		_run(sim, (pair as Array)[1])
		var lcm: int = sim.get_cycle_lcm()
		var d: Dictionary = sim.snapshot().to_dict()
		d["tick"] = int(d["tick"]) % lcm
		assert_str(sim.state_key()).is_equal(JSON.stringify(d, "", true))         # VM-E2a — 정규 직렬화 그대로
		var base_snap: BoardSnapshot = sim.snapshot()
		var base_key: String = sim.state_key()
		var base_d: Dictionary = base_snap.to_dict()
		var leaves: Array = []
		_leaves(base_d, [], leaves)
		var checked: int = 0
		for path: Variant in leaves:
			var p: Array = path
			var label: String = str(p)
			# 구름 발판 state는 저장 값이 아니라 틱에서 계산하는 파생 값(TP-2) — restore가 다시 계산하므로 열쇠가 그대로인 것이 맞다
			if p.size() == 3 and p[0] == "entities" and p[2] == "state" \
					and String(((base_d["entities"] as Array)[p[1]] as Dictionary)["type"]) == "timed_platform":
				continue
			sim.restore(BoardSnapshot.from_dict(_mutate(base_d, p)).value)
			if p == ["tick"] and lcm == 1:
				assert_str(sim.state_key()).override_failure_message(label).is_equal(base_key)       # L = 1이면 틱은 열쇠 밖
			else:
				assert_str(sim.state_key()).override_failure_message("leaf %s did not change the key" % label) \
						.is_not_equal(base_key)
			checked += 1
		sim.restore(base_snap)
		assert_str(sim.state_key()).is_equal(base_key)
		assert_int(checked).is_greater(5)


## 분류 안 된 인스턴스 변수(VM-E2b): 스냅숏 필드(`_` + to_dict 키) ∪ 불변 ∪ 파생 캐시 ∪ 단조 계수 밖의 변수 이름
func _unclassified(obj: Object) -> PackedStringArray:
	var snap_keys: Array = BoardSnapshot.new().to_dict().keys()
	var out := PackedStringArray()
	for prop: Dictionary in (obj.get_script() as Script).get_script_property_list():
		if (int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var n: String = String(prop["name"])
		if snap_keys.has(n.trim_prefix("_")) or BoardSimulation.IMMUTABLE_FIELDS.has(n) \
				or BoardSimulation.DERIVED_CACHE_FIELDS.has(n) or BoardSimulation.MONOTONIC_FIELDS.has(n):
			continue
		out.append(n)
	return out


## 분류 안 된 변수를 하나 더한 하위 클래스(SIM-T53 대조 — 검사가 실제로 잡는지)
class LeakySim:
	extends BoardSimulation
	var _hidden_steps: int = 0


## @test-id SIM-T53
func test_board_fields_classified() -> void:
	var sim := _rich_board()
	var names := PackedStringArray()
	for prop: Dictionary in (sim.get_script() as Script).get_script_property_list():
		if (int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
			names.append(String(prop["name"]))
	assert_array(Array(_unclassified(sim))).override_failure_message("unclassified: " + str(_unclassified(sim))).is_empty()
	# 스냅숏 필드가 실제로 있다(to_dict 키 = actor·entities·tick)
	for k: String in ["_actor", "_entities", "_tick"]:
		assert_bool(names.has(k)).override_failure_message(k).is_true()
	# 분류 목록에 없는 변수 이름이 남아 있지 않다(오래된 항목 금지) · 사유가 비어 있지 않다
	for table: Dictionary in [BoardSimulation.IMMUTABLE_FIELDS, BoardSimulation.DERIVED_CACHE_FIELDS, BoardSimulation.MONOTONIC_FIELDS]:
		for k: Variant in table.keys():
			assert_bool(names.has(String(k))).override_failure_message("stale entry " + String(k)).is_true()
			assert_str(String(table[k])).is_not_empty()
	# 대조: 분류 안 된 변수를 더하면 검사가 그 이름을 보고한다
	var leaky := LeakySim.new()
	assert_array(Array(_unclassified(leaky))).is_equal(["_hidden_steps"])


## 고정 시드 무작위 명령열 — [이름, 인수]
func _random_script(rng: RandomNumberGenerator, n: int) -> Array:
	var kinds: Array = [["move", {"direction": "forward"}], ["move", {"direction": "forward"}], ["move", {"direction": "backward"}],
			["turn", {"turn": "left"}], ["turn", {"turn": "right"}], ["jump", {}], ["wait", {}], ["interact", {}], ["interact", {}]]
	var out: Array = []
	for _i: int in range(n):
		out.append(kinds[rng.randi_range(0, kinds.size() - 1)])
	return out


func _apply_script_step(sim: BoardSimulation, step: Array, seq: int) -> Array:
	var c := Command.new()
	c.seq = seq
	c.command = StringName(String(step[0]))
	c.args = (step[1] as Dictionary).duplicate()
	c.node_id = "n%d" % seq
	var out: Array = []
	for e: SimulationEvent in sim.apply_command(c).events:
		var d: Dictionary = e.to_dict()
		d.erase("seq")                          # ④ 단조 계수(MONOTONIC_FIELDS) — 새 보드는 0부터 센다
		out.append(d)
	return out


## @test-id SIM-T54
func test_restore_mid_run_equals_uninterrupted() -> void:
	var rules: Dictionary = {"fuel": {"cost_per_move": 1, "cost_per_jump": 1, "max": 6}}
	var boards: Array = [
		BoardFixtures.stage(PackedStringArray(["E→ c(4,2,1) c(2,1,0) .", ". . c(8,3,5) G", ". # . ."]),
				[{"type": "reach"}]),
		BoardFixtures.stage(PackedStringArray(["E→ . . .", ". . . #", ". . . ."]), [{"type": "reach", "cell": [3, 2]}],
				{"entities": [_ent("k1", "conveyor", [1, 0], {"dir": "E"}), _ent("k2", "conveyor", [2, 0], {"dir": "S"}),
				_ent("k3", "conveyor", [2, 1], {"dir": "W"}), _ent("k4", "conveyor", [1, 2], {"dir": "N"}, "off"),
				_ent("sw", "switch", [0, 2], {"links": ["k4"]})]}),
		BoardFixtures.stage(PackedStringArray(["E→ . . .", ". _ . .", ". . . ."]),
				[{"type": "entity_state", "entity_id": "d1", "state": "open"}, {"type": "collect_all", "entity_type": "key"}],
				{"entities": [_ent("key1", "key", [1, 0]), _ent("d1", "door", [2, 0]), _ent("sw", "switch", [0, 1], {"links": ["b1", "d2"]}),
				_ent("b1", "bridge", [1, 1]), _ent("d2", "door", [3, 1], {"requires_item": "none"}), _ent("g1", "gem", [2, 2])]}),
		BoardFixtures.stage(PackedStringArray(["E→ . . .", ". . . .", ". . . ."]),
				[{"type": "deliver", "item": "package", "to_entity_id": "npc_pip"}, {"type": "resource_at_least", "resource": "fuel", "amount": 2}],
				{"resources": {"fuel": 4}, "resource_rules": rules, "heights": ["0011", "0012", "0000"],
				"entities": [_ent("f1", "fuel_cell", [1, 0], {"amount": 3}), _ent("f2", "fuel_cell", [0, 2], {"amount": 2}),
				_ent("p1", "package", [1, 1]), _ent("npc_pip", "npc", [2, 1], {"accepts": ["package"], "line_key": "fixture.npc.ask"}),
				_ent("c1", "coin", [3, 2])]}),
	]
	var mech: MechanicRegistry = BoardFixtures.core_mechanics()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261128
	var compared: int = 0
	for bi: int in range(boards.size()):
		var stage: StageDefinition = boards[bi]
		assert_object(stage).override_failure_message("board %d" % bi).is_not_null()
		for run: int in range(200):
			var steps: Array = _random_script(rng, 24)
			var k: int = rng.randi_range(1, steps.size() - 1)
			var a: BoardSimulation = BoardSimulation.from_stage(stage, mech).value
			var a_events: Array = []
			var a_keys: Array = []
			var mid: BoardSnapshot = null
			for i: int in range(steps.size()):
				if i == k:
					mid = a.snapshot()
				a_events.append(_apply_script_step(a, steps[i], i + 1))
				a_keys.append(a.state_key())
			var b: BoardSimulation = BoardSimulation.from_stage(stage, mech).value
			b.restore(mid)
			for i: int in range(k, steps.size()):
				var label: String = "board %d run %d k %d step %d" % [bi, run, k, i]
				assert_str(_canon(_apply_script_step(b, steps[i], i + 1))).override_failure_message(label) \
						.is_equal(_canon(a_events[i]))
				assert_str(b.state_key()).override_failure_message(label).is_equal(String(a_keys[i]))
				compared += 1
			assert_str(_canon(b.snapshot().to_dict())).is_equal(_canon(a.snapshot().to_dict()))
	assert_int(compared).is_greater(1000)


# --- 계획 ID 없는 보조(P3-I 단계 6 — REVIEW M1 · C6-5) ------------------------------------------------------------------

## snapshot() 호출 수를 센다(열쇠 직렬화 = snapshot().state_key(L) — 캐시가 다시 쓰이면 늘지 않는다)
class CountingSim:
	extends BoardSimulation
	var snapshots: int = 0

	func snapshot() -> BoardSnapshot:
		snapshots += 1
		return super()


## C6-5 상태 세대 캐시: 같은 세대·같은 L이면 지난 직렬화를 다시 쓰고(스냅숏 0번), 상태를 바꾸는 길(명령·restore)마다 새로 만든다.
## 캐시 값 = 새 직렬화와 같은 문자열(열쇠 정의 그대로 — SIM-T52가 정의를 본다)
func test_state_key_reuses_serialization_within_state_generation() -> void:
	var stage: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . c(4,2,1) ."]))
	var sim := CountingSim.new()
	assert_bool(sim._load(stage.to_dict(), BoardFixtures.core_mechanics(), TimedPlatformRule.cycle_lcm(stage)).ok).is_true()
	var k0: String = sim.state_key()
	assert_int(sim.snapshots).is_equal(1)
	for i: int in range(5):
		assert_str(sim.state_key()).is_equal(k0)
	sim.sense(&"blocked")
	sim.sense(&"goal")
	sim.evaluate_goals()
	assert_str(sim.state_key()).is_equal(k0)
	assert_int(sim.snapshots).override_failure_message("읽기만 한 동안 다시 직렬화했다").is_equal(1)
	var snap0: BoardSnapshot = sim.snapshot()                          # 2
	_do(sim, "wait")                                                   # 명령 = 새 세대
	var k1: String = sim.state_key()                                   # 3
	assert_str(k1).is_not_equal(k0)                                    # L = 4 — 틱 1
	assert_str(sim.state_key()).is_equal(k1)
	assert_int(sim.snapshots).is_equal(3)
	var lcm: int = sim.get_cycle_lcm()
	assert_str(k1).is_equal(sim.snapshot().state_key(lcm))             # 4 — 캐시 = 같은 직렬화
	sim.restore(snap0)                                                 # restore = 새 세대
	assert_str(sim.state_key()).is_equal(k0)                           # 5
	assert_int(sim.snapshots).is_equal(5)
	# 명령 4번이면 L = 4 주기로 같은 열쇠(값은 같아도 새 세대마다 다시 만든다)
	for i: int in range(4):
		_do(sim, "wait")
	assert_str(sim.state_key()).is_equal(k0)
	assert_int(sim.snapshots).is_equal(6)
