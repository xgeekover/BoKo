extends GdUnitTestSuite
## BoardPresenter·BoardPresenterAdapter·PuzzleStage·보드 카메라 확인(계획 ID 없음 — IT-CE·ES는 P3-G·H). P3-C 단계 2.
## 실물 표현(BoardPresenter·Tween — advance()로 트리 프레임 없이 결정적으로 앞당김) + 대역 RecordingRig(tests/support — 리그 호출 기록,
## auto_finish 끔). 이벤트는 손으로 만든 SimulationEvent(실제 보드 의미는 P3-B·G — 여기는 "받은 이벤트를 어떻게 보여 주나"만).


class Sink:
	extends RefCounted
	var done: Array = []

	func on_done(g: int, seq: int) -> void:
		done.append([g, seq])


func _stage() -> Dictionary:
	var entities: Array = [
		{"id": "gem_1", "type": "gem", "cell": [2, 0]},
		{"id": "coin_1", "type": "coin", "cell": [3, 1]},
		{"id": "key_1", "type": "key", "cell": [0, 2]},
		{"id": "pkg_1", "type": "package", "cell": [1, 2]},
		{"id": "sw_1", "type": "switch", "cell": [0, 1], "params": {"links": ["br_1"]}},
		{"id": "door_1", "type": "door", "cell": [4, 2], "params": {"requires_item": "key"}},
		{"id": "br_1", "type": "bridge", "cell": [2, 1], "state": "retracted", "params": {"orientation": "EW"}},
		{"id": "npc_1", "type": "npc", "cell": [4, 0], "params": {"npc_id": "x.npc", "accepts": ["package"], "line_key": "x.l"}},
		{"id": "rock_1", "type": "obstacle", "cell": [3, 2], "params": {"variant": "rock"}},
		{"id": "belt_1", "type": "conveyor", "cell": [3, 3], "params": {"dir": "E"}},
		{"id": "dev_1", "type": "device", "cell": [0, 3]},
		{"id": "fuel_1", "type": "fuel_cell", "cell": [1, 3]},
	]
	return BoardFixtures.stage_dict(PackedStringArray([
		"E→ . . . .",
		". . _ . .",
		". . . . .",
		". . c(4,2,1) . G",
	]), [], {"entities": entities, "heights": ["00000", "00000", "00000", "00001"]})


func _presenter(rig: CharacterRig = null) -> BoardPresenter:
	var p: BoardPresenter = auto_free(BoardPresenter.new())
	add_child(p)
	var r: CharacterRig = rig
	if r == null:
		var rr := RecordingRig.new()
		rr.auto_finish = false
		r = rr
	p.build(_stage(), null, r, ProceduralAssetLibrary.new())
	return p


func _ev(type: StringName, data: Dictionary) -> SimulationEvent:
	var e := SimulationEvent.new()
	e.type = type
	e.data = data
	return e


func _evs(list: Array) -> Array[SimulationEvent]:
	var out: Array[SimulationEvent] = []
	for e: Variant in list:
		out.append(e)
	return out


func _moved(from: Vector2i, to: Vector2i) -> SimulationEvent:
	return _ev(SimulationEventTypes.ACTOR_MOVED, {"from": from, "to": to, "from_h": 0, "to_h": 0, "facing": "E", "direction": "forward"})


func test_builds_board_entities_and_actor_from_stage_start() -> void:
	var p: BoardPresenter = _presenter()
	assert_int(p.get_entity_count()).is_equal(13)                                   # 12 + 구름 발판 1(13종 전부)
	assert_vector(p.get_actor_view().position).is_equal(Vector3(0.0, 0.0, 0.0))
	assert_float(p.get_actor_view().get_yaw()).is_equal_approx(-PI * 0.5, 1e-5)   # E = −π/2
	assert_bool(p.get_entity_view("br_1").get_child(0).get_child(0).visible).is_false()   # 접힌 다리
	assert_vector(p.get_entity_view("belt_1").position).is_equal(Vector3(3.0, 0.0, 3.0))
	assert_float(p.get_board_view().cell_top(Vector2i(4, 3)).y).is_equal(0.5)       # 높이 1 칸(목표)
	# 방향 화살표: 깊이 검사 없이 맨 위(보코 몸은 비켜서 — D-193), accent α 0.9, Body와 함께 돈다(GAME_DESIGN D4)
	var arrow: MeshInstance3D = p.get_actor_view().get_arrow()
	var mat: StandardMaterial3D = arrow.material_override
	assert_bool(mat.no_depth_test).is_true()
	assert_int(mat.render_priority).is_greater_equal(ActorView.ARROW_PRIORITY)
	assert_float(mat.albedo_color.a).is_equal_approx(0.9, 1e-4)
	assert_object(arrow.get_parent()).is_same(p.get_actor_view().get_body())
	# 시작 소개 반짝임: 목표 깃발 1 + 수집형 5 + NPC 1 차례로
	assert_int(p.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)).is_equal(7)
	# 다시 만들면 처음부터(화살표·엔티티가 겹쳐 쌓이지 않음)
	p.build(_stage(), null, p.get_actor_view().get_rig(), ProceduralAssetLibrary.new())
	assert_int(p.get_actor_view().get_body().find_children("FacingArrow", "", false, false).size()).is_equal(1)
	assert_int(p.get_node(^"Entities").get_child_count()).is_equal(13)


func test_command_completes_once_within_nominal_time_and_moves_actor() -> void:
	var p: BoardPresenter = _presenter()
	var a := BoardPresenterAdapter.new(p)
	var sink := Sink.new()
	a.presentation_completed.connect(sink.on_done)
	assert_bool(a.is_alive()).is_true()
	a.present(_evs([_moved(Vector2i(0, 0), Vector2i(1, 0))]), 1, 1)
	p.advance(0.3)
	assert_array(sink.done).is_empty()                                              # 걸음 0.45 s 전
	var budget: float = float(InstantPresenter.present_nominal_ms(_evs([_moved(Vector2i.ZERO, Vector2i(1, 0))])) \
			- InstantPresenter.NOMINAL_FRAME_MS) / 1000.0
	p.advance(budget - 0.3)
	assert_array(sink.done).is_equal([[1, 1]])                                      # LIM-T6 ①~③ 안에 정확히 1회
	assert_vector(p.get_actor_view().position).is_equal_approx(Vector3(1.0, 0.0, 0.0), Vector3.ONE * 1e-4)
	p.advance(2.0)
	assert_array(sink.done).is_equal([[1, 1]])                                      # 더 오지 않음
	assert_int(p.get_active_count()).is_equal(0)


func test_plan_fits_lim_t6_for_every_command_shape() -> void:
	var tick := _ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "cloud_1", "from_state": "solid", "to_state": "gone", "cause": "tick"})
	var cases: Dictionary = {
		"move": [_moved(Vector2i.ZERO, Vector2i(1, 0))],
		"tick+move": [tick, _moved(Vector2i.ZERO, Vector2i(1, 0))],
		"move+coin": [_moved(Vector2i(2, 1), Vector2i(3, 1)), _ev(SimulationEventTypes.ITEM_COLLECTED, {"entity_id": "coin_1", "entity_type": "coin"})],
		"jump": [_ev(SimulationEventTypes.ACTOR_JUMPED, {"from": Vector2i(2, 3), "to": Vector2i(3, 3), "from_h": 0, "to_h": 1, "facing": "E"})],
		"turn": [_ev(SimulationEventTypes.ACTOR_TURNED, {"from_facing": "E", "to_facing": "S", "turn": "right"})],
		"bump": [_ev(SimulationEventTypes.ACTOR_BLOCKED, {"at": Vector2i(1, 0), "reason": "wall"})],
		"wait": [_ev(SimulationEventTypes.ACTOR_WAITED, {"ticks": 1})],
		"interact door": [_ev(SimulationEventTypes.ITEM_USED, {"item": "key"}),
				_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "door_1", "from_state": "closed", "to_state": "open", "cause": "interact"})],
		"switch+link": [_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "sw_1", "from_state": "off", "to_state": "on", "cause": "interact"}),
				_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "br_1", "from_state": "retracted", "to_state": "extended", "cause": "link"})],
		"pick gem": [_ev(SimulationEventTypes.ITEM_COLLECTED, {"entity_id": "gem_1", "entity_type": "gem"}),
				_ev(SimulationEventTypes.GOAL_PROGRESS, {"goal_index": 0})],
		"nothing": [_ev(SimulationEventTypes.INTERACTED_NOTHING, {"reason": "nothing_here"})],
		"fall": [_ev(SimulationEventTypes.ACTOR_FELL, {"into": Vector2i(2, 1), "hazard": "fall", "by_command": "move"})],
		"conveyed x2 + fall": [_moved(Vector2i(2, 3), Vector2i(3, 3)),
				_ev(SimulationEventTypes.ACTOR_CONVEYED, {"from": Vector2i(3, 3), "to": Vector2i(4, 3)}),
				_ev(SimulationEventTypes.ACTOR_CONVEYED, {"from": Vector2i(4, 3), "to": Vector2i(4, 2)}),
				_ev(SimulationEventTypes.ACTOR_FELL, {"into": Vector2i(4, 1), "hazard": "water", "by_command": "convey"})],
		"fuel": [_ev(SimulationEventTypes.OUT_OF_FUEL, {"needed": 1, "have": 0})],
	}
	for name: String in cases.keys():
		var events: Array[SimulationEvent] = _evs(cases[name])
		var plan: Dictionary = BoardPresenter.plan(events)
		var budget: float = float(InstantPresenter.present_nominal_ms(events) - InstantPresenter.NOMINAL_FRAME_MS) / 1000.0
		assert_float(float(plan["budget"])).is_equal_approx(budget, 1e-6)
		assert_float(float(plan["total"])).override_failure_message("%s total %.3f > %.3f" % [name, plan["total"], budget]) \
				.is_less_equal(budget + 1e-6)
		for s: Dictionary in plan["steps"]:
			assert_float(float(s["t"]) + float(s["d"])).override_failure_message("%s step past total" % name) \
					.is_less_equal(float(plan["total"]) + 1e-6)
		# 실제 표현도 그 시간 안에 완료
		var p: BoardPresenter = _presenter()
		var a := BoardPresenterAdapter.new(p)
		var sink := Sink.new()
		a.presentation_completed.connect(sink.on_done)
		a.present(events, 4, 9)
		p.advance(budget + 0.001)
		assert_array(sink.done).override_failure_message("%s did not complete within %.3f s" % [name, budget]).is_equal([[4, 9]])


func test_events_drive_rig_states_and_entity_states() -> void:
	var rig := RecordingRig.new()
	rig.auto_finish = false
	var p: BoardPresenter = _presenter(rig)
	var a := BoardPresenterAdapter.new(p)
	a.present(_evs([_ev(SimulationEventTypes.ACTOR_TURNED, {"from_facing": "E", "to_facing": "N", "turn": "left"})]), 1, 1)
	p.advance(0.05)
	assert_bool(p.get_actor_view().get_turn_arc().visible).is_true()               # 회전 궤적(D5)
	assert_float(p.get_actor_view().get_turn_arc().scale.x).is_equal(-1.0)          # 왼쪽 = 반시계
	p.advance(1.0)
	assert_bool(p.get_actor_view().get_turn_arc().visible).is_false()
	assert_float(wrapf(p.get_actor_view().get_yaw(), -PI, PI)).is_equal_approx(0.0, 1e-4)   # N
	assert_str(String(rig.last_params(&"turn").get("direction", ""))).is_equal("left")
	a.present(_evs([_ev(SimulationEventTypes.ACTOR_JUMPED, {"from": Vector2i(0, 0), "to": Vector2i(0, -1), "from_h": 0, "to_h": 1, "facing": "N"})]), 1, 2)
	p.advance(1.0)
	assert_int(int(rig.last_params(&"jump").get("height_delta", 0))).is_equal(1)
	a.present(_evs([_ev(SimulationEventTypes.ACTOR_BLOCKED, {"at": Vector2i(0, -2), "reason": "wall"})]), 1, 3)
	p.advance(1.0)
	assert_bool(bool(rig.last_params(&"walk").get("bump", false))).is_true()
	assert_vector(p.get_actor_view().position).is_equal_approx(Vector3(0.0, 0.5, -1.0), Vector3.ONE * 1e-4)  # 부딪히고 제자리
	a.present(_evs([_ev(SimulationEventTypes.INTERACTED_NOTHING, {"reason": "nothing_here"})]), 1, 4)
	p.advance(1.0)
	assert_str(String(rig.last_params(&"interact").get("kind", ""))).is_equal("nothing")
	# 스위치 → 다리(link) · 문 열림 · 보석 수집
	a.present(_evs([
		_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "sw_1", "from_state": "off", "to_state": "on", "cause": "interact"}),
		_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "br_1", "from_state": "retracted", "to_state": "extended", "cause": "link"}),
		_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "door_1", "from_state": "closed", "to_state": "open", "cause": "link"}),
		_ev(SimulationEventTypes.ITEM_COLLECTED, {"entity_id": "gem_1", "entity_type": "gem"}),
	]), 1, 5)
	p.advance(1.0)
	assert_float(rad_to_deg(p.get_entity_view("sw_1").get_child(0).get_child(1).rotation.z)).is_equal_approx(EntityView.LEVER_ON_DEG, 0.01)
	assert_bool(p.get_entity_view("br_1").get_child(0).get_child(0).visible).is_true()
	assert_float(rad_to_deg(p.get_entity_view("door_1").get_child(0).get_child(1).rotation.y)).is_equal_approx(EntityView.DOOR_OPEN_DEG, 0.01)
	_assert_gem_collected(p.get_entity_view("gem_1"))
	# 낙하 → 결과 연출(실패)
	a.present(_evs([_ev(SimulationEventTypes.ACTOR_FELL, {"into": Vector2i(1, -1), "hazard": "fall", "by_command": "move"})]), 1, 6)
	p.advance(2.0)
	assert_str(String(rig.last_params(&"fail").get("kind", ""))).is_equal("fall")
	assert_float(p.get_actor_view().position.y).is_less(-1.0)
	var sink := Sink.new()
	a.presentation_completed.connect(sink.on_done)
	a.present_outcome(false, FailureInfo.make(FailureCodes.GOALS_NOT_MET), 1)
	p.advance(rig.get_state_duration(&"fail") - 0.05)
	assert_array(sink.done).is_empty()
	p.advance(0.1)
	assert_array(sink.done).is_equal([[1, -1]])
	assert_str(String(rig.last_params(&"fail").get("kind", ""))).is_equal("other")
	assert_array(rig.unknown_states).is_empty()


func test_cancel_sync_speed_and_alive_follow_the_port_contract() -> void:
	var rig := RecordingRig.new()
	rig.auto_finish = false
	var p: BoardPresenter = _presenter(rig)
	var a := BoardPresenterAdapter.new(p)
	var sink := Sink.new()
	a.presentation_completed.connect(sink.on_done)
	# cancel(g): 진행 중 g 이하 표현은 완료를 보내지 않고, 그 뒤 온 g 이하 요청도 무시
	a.present(_evs([_moved(Vector2i.ZERO, Vector2i(1, 0))]), 2, 1)
	p.advance(0.2)
	a.cancel(2)
	p.advance(5.0)
	a.present(_evs([_moved(Vector2i.ZERO, Vector2i(1, 0))]), 2, 2)
	a.present_outcome(true, null, 2)
	p.advance(5.0)
	assert_array(sink.done).is_empty()
	assert_int(p.get_active_count()).is_equal(0)
	# 다음 세대는 그대로
	a.present(_evs([_moved(Vector2i.ZERO, Vector2i(1, 0))]), 3, 1)
	p.advance(1.0)
	assert_array(sink.done).is_equal([[3, 1]])
	# sync_to: 진행 중 표현을 멈추고(완료 없음) 스냅숏 자리로 즉시
	a.present(_evs([_moved(Vector2i(1, 0), Vector2i(2, 0))]), 3, 2)
	p.advance(0.1)
	var snap := BoardSnapshot.new()
	snap.actor = {"cell": Vector2i(4, 3), "h": 1, "facing": "W", "inventory": {}, "resources": {}}
	snap.entities = [{"id": "gem_1", "type": "gem", "cell": Vector2i(2, 0), "collected": true},
			{"id": "br_1", "type": "bridge", "cell": Vector2i(2, 1), "state": "extended"}]
	a.sync_to(snap)
	p.advance(5.0)
	assert_array(sink.done).is_equal([[3, 1]])
	assert_vector(p.get_actor_view().position).is_equal(Vector3(4.0, 0.5, 3.0))
	assert_float(p.get_actor_view().get_yaw()).is_equal_approx(ActorView.facing_yaw("W"), 1e-5)
	_assert_gem_collected(p.get_entity_view("gem_1"))
	assert_bool(p.get_entity_view("br_1").get_child(0).get_child(0).visible).is_true()
	# 속도 2배 = 같은 명령이 절반 시간에(리그 재생 속도도)
	a.set_speed(2.0)
	assert_float(rig.playback_speed).is_equal(2.0)
	a.present(_evs([_moved(Vector2i(4, 3), Vector2i(4, 2))]), 3, 3)
	p.advance(BoardPresenter.WALK_SEC / 2.0 + 0.01)
	assert_array(sink.done).is_equal([[3, 1], [3, 3]])
	# 트리 밖·해제 = 살아 있지 않음(디스패처가 기다리지 않게 — CD-3)
	remove_child(p)
	assert_bool(a.is_alive()).is_false()
	add_child(p)
	assert_bool(a.is_alive()).is_true()
	p.queue_free()
	assert_bool(a.is_alive()).is_false()
	a.present(_evs([_moved(Vector2i.ZERO, Vector2i(1, 0))]), 4, 1)               # 해제 예약 뒤 표현 = 무시(오류 없음)


func test_dispatcher_with_board_adapter_completes_each_command() -> void:
	# 제품 디스패처 + 실제 어댑터(+ ScriptedWorld 대역 결과): 명령마다 완료 1회, 세대를 올리면 옛 표현은 완료 없음
	var p: BoardPresenter = _presenter()
	var a := BoardPresenterAdapter.new(p)
	var d := CommandDispatcher.new(a)
	var got: Array = []
	d.command_completed.connect(func(g: int, seq: int, _o: CommandOutcome) -> void: got.append([g, seq]))
	d.set_generation(1)
	var world := ScriptedWorld.new()
	var outs: Array[CommandOutcome] = []
	for i: int in range(2):
		var o := CommandOutcome.new()
		o.events.append(_moved(Vector2i(i, 0), Vector2i(i + 1, 0)))
		outs.append(o)
	world.outcome_script = outs
	for seq: int in [1, 2]:
		var c := Command.new()
		c.seq = seq
		c.command = &"move"
		c.generation = 1
		d.dispatch(c, world)
		p.advance(0.6)
	assert_array(got).is_equal([[1, 1], [1, 2]])
	var c3 := Command.new()
	c3.seq = 3
	c3.command = &"wait"
	c3.generation = 1
	d.dispatch(c3, world)
	d.set_generation(2)
	d.cancel(1)
	p.advance(2.0)
	assert_array(got).is_equal([[1, 1], [1, 2]])


func test_puzzle_stage_assembles_tree_adapter_and_board_camera() -> void:
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . . G", ". # _ ."]), [],
			{"heights": ["0011", "0000"]})
	assert_object(st).is_not_null()
	var session := StageSession.new(st, &"fixture", ProgramModel.empty(), ScriptedWorld.new(), null, 1)
	var rig := RecordingRig.new()
	rig.auto_finish = false
	var stage: PuzzleStage = auto_free(PuzzleStage.new())
	stage.setup(null, {"session": session, "rig": rig})
	assert_object(stage.get_adapter()).is_not_null()
	assert_object(stage.get_camera_rig()).is_not_null()
	assert_object(stage.get_presenter().get_actor_view().get_rig()).is_same(rig)      # 주입한 리그(구현 이름 모름)
	assert_object(stage.get_node_or_null(^"BoardPresenter/BoardView")).is_not_null()
	assert_object(stage.get_node_or_null(^"BoardPresenter/Entities")).is_not_null()
	assert_object(stage.get_node_or_null(^"BoardPresenter/ActorView")).is_not_null()
	assert_object(stage.get_node_or_null(^"CameraRig")).is_not_null()
	assert_object(stage.get_node_or_null(^"Environment")).is_not_null()
	assert_bool(stage.get_sun().is_in_group(QualityPresets.SUN_GROUP)).is_true()
	assert_bool(stage.get_sun().shadow_enabled).is_false()                            # 생성 기본 = low 정책(SH-1)
	add_child(stage)
	assert_bool(stage.get_adapter().is_alive()).is_true()
	assert_int(stage.get_camera_rig().get_mode()).is_equal(CameraController.Mode.BOARD)
	stage.get_camera_rig().skip_intro()
	# 품질: medium = 주 방향광 그림자 1개, 퍼즐 거리 20 m / low = 0
	stage.apply_quality(&"medium")
	assert_int(QualityPresets.shadow_casters(stage).size()).is_equal(1)
	# 그림자 거리 ≥ 퍼즐 20 m, 그리고 카메라에서 보드 맞춤 상자의 가장 먼 꼭짓점까지 닿는다(스파이크 — 20 m면 보드가 밖)
	var eye: Vector3 = stage.get_camera_rig().get_board_xform().origin
	var far: float = 0.0
	for c: Vector3 in stage.get_camera_rig().board_fit_corners():
		far = maxf(far, eye.distance_to(c))
	assert_float(stage.get_sun().directional_shadow_max_distance).is_greater_equal(PuzzleStage.PUZZLE_SHADOW_DISTANCE)
	assert_float(stage.get_sun().directional_shadow_max_distance).is_greater_equal(far)
	stage.apply_quality(&"high")
	assert_bool(stage.get_world_environment().environment.glow_enabled).is_false()   # 퍼즐 SubViewport glow 끔(N-C16)
	assert_float(stage.get_sun().directional_shadow_max_distance).is_greater_equal(50.0)
	stage.apply_quality(&"low")
	assert_int(QualityPresets.shadow_casters(stage).size()).is_equal(0)
	# (P3-J — R-β B23) 카메라 맞춤이 바뀌면(보드 상자·위에서 보기·창 크기·돌리기) 그림자 거리를 다시 잰다 — _ready 한 번이 아니라
	stage.apply_quality(&"medium")
	var d0: float = stage.get_sun().directional_shadow_max_distance
	stage.get_camera_rig().set_board_bounds(AABB(Vector3(-30.0, 0.0, -30.0), Vector3(64.0, 4.0, 64.0)))
	var eye2: Vector3 = stage.get_camera_rig().get_board_xform().origin
	var far2: float = 0.0
	for c: Vector3 in stage.get_camera_rig().board_fit_corners():
		far2 = maxf(far2, eye2.distance_to(c))
	assert_float(far2).override_failure_message("the bigger box must push the camera back (%.1f vs %.1f)" % [far2, d0]).is_greater(d0)
	assert_float(stage.get_sun().directional_shadow_max_distance).override_failure_message(
			"shadow distance %.1f not refitted to %.1f" % [stage.get_sun().directional_shadow_max_distance, far2]).is_greater_equal(far2)


func test_board_camera_fits_every_corner_with_margin_and_north_up() -> void:
	var cam: CameraController = auto_free(CameraController.new())
	add_child(cam)
	for aspect: float in [1008.0 / 848.0, 608.0 / 536.0, 1456.0 / 848.0, 774.0 / 1016.0]:
		cam.aspect_override = aspect
		for preset: StringName in CameraTuning.BOARD_PRESETS.keys():
			for size: Vector2i in [Vector2i(3, 3), Vector2i(8, 8), Vector2i(12, 12), Vector2i(16, 16)]:
				var half: float = 0.5
				cam.set_board_bounds(AABB(Vector3(-half, -0.5, -half), Vector3(size.x, 2.2, size.y)))
				cam.frame_board(preset, size)
				var xf: Transform3D = cam.get_board_xform()
				var lim: float = 1.0 - 2.0 * CameraTuning.BOARD_MIN_MARGIN
				var worst: float = 0.0
				for c: Vector3 in cam.board_fit_corners():
					var ndc: Vector3 = cam.board_ndc(c, xf)
					assert_float(ndc.z).is_greater(0.0)
					worst = maxf(worst, maxf(absf(ndc.x), absf(ndc.y)))
				assert_float(worst).override_failure_message("%s %s aspect %.2f: corner outside margin (%.3f)" % [preset, size, aspect, worst]) \
						.is_less_equal(lim + 1e-4)
				assert_float(worst).override_failure_message("%s %s: not tight (%.3f)" % [preset, size, worst]).is_greater(lim - 0.02)
				# 남쪽에서 북쪽을 본다: 북쪽 칸(z 작음)이 화면 위(y 큼)
				var north: Vector3 = cam.board_ndc(Vector3(float(size.x) * 0.5, 0.0, -0.5), xf)
				var south: Vector3 = cam.board_ndc(Vector3(float(size.x) * 0.5, 0.0, float(size.y) - 0.5), xf)
				assert_float(north.y).is_greater(south.y)
	# 소개: 움직임 줄이기면 바로 전체 시점, 아니면 1.2 s 뒤 전체 시점
	cam.reduce_motion_override = 0
	cam.play_board_intro(Vector3(1.0, 0.0, 1.0))
	assert_bool(cam.is_intro_playing()).is_true()
	cam.step(CameraTuning.BOARD_INTRO_SEC * 0.5)
	assert_bool(cam.get_camera().global_transform.origin.is_equal_approx(cam.get_board_xform().origin)).is_false()
	cam.step(CameraTuning.BOARD_INTRO_SEC)
	assert_bool(cam.is_intro_playing()).is_false()
	assert_vector(cam.get_camera().global_transform.origin).is_equal_approx(cam.get_board_xform().origin, Vector3.ONE * 1e-3)
	cam.reduce_motion_override = 1
	cam.play_board_intro(Vector3(1.0, 0.0, 1.0))
	assert_bool(cam.is_intro_playing()).is_false()


## (P3-J — R-β B6·⑥ · UI_UX_SPEC §6.15·§7.7) 움직임 줄이기: 구름 발판은 박자 시작에 즉시 바뀌고(부풂·1.15배 튐 없음), 상태 튐·반응 튐 없음,
## 수집은 떠오르지 않고 사라짐. 소개 반짝임은 크기 튐 대신 같은 박자 동안 고정 테두리(발밑 고리) — 깃발·물건 크기는 그대로
func test_reduce_motion_board_has_no_bounces_and_intro_uses_fixed_outline() -> void:
	var p: BoardPresenter = _presenter()
	p.set_reduce_motion(true)
	var a := BoardPresenterAdapter.new(p)
	var cloud: EntityView = p.get_entity_view("cloud_1")
	var body: Node3D = cloud.get_child(0) as Node3D
	a.present(_evs([_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "cloud_1", "from_state": "solid", "to_state": "gone", "cause": "tick"}),
			_moved(Vector2i(0, 0), Vector2i(1, 0))]), 1, 1)
	p.advance(0.01)
	assert_bool(body.visible).override_failure_message("cloud must vanish at once with reduce motion").is_false()
	a.present(_evs([_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "cloud_1", "from_state": "gone", "to_state": "solid", "cause": "tick"})]), 1, 2)
	for i: int in range(10):
		p.advance(0.03)
		assert_float(body.scale.x).override_failure_message("cloud scale %.2f at %d" % [body.scale.x, i]).is_less_equal(1.0 + 1e-4)
	assert_bool(body.visible).is_true()
	# 소개 반짝임: 물건 크기 그대로 + 깃발·물건 발밑 고리가 켜졌다 꺼진다(headless 렌더 서버는 MultiMesh 변환을 보관하지 않아 깃발은 고리로 본다)
	var gem: EntityView = p.get_entity_view("coin_1")
	assert_int(p.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)).is_equal(7)
	var lit: Dictionary = {}
	for i: int in range(80):
		p.advance_sparkle(0.02)
		assert_float((gem.get_child(0) as Node3D).scale.x).is_equal_approx(1.0, 1e-4)
		for r: MeshInstance3D in p.get_flag_rings():
			if r.visible:
				lit["flag"] = true
		if gem.highlight_ring().visible:
			lit["gem"] = true
	assert_dict(lit).override_failure_message("no fixed outline during the intro: %s" % str(lit)).is_equal({"flag": true, "gem": true})
	assert_bool(p.is_sparkle_playing()).is_false()
	assert_bool(gem.highlight_ring().visible).is_false()
	# 끄면 예전처럼 튄다(물건이 커졌다 돌아옴) — 고리는 켜지지 않는다
	p.set_reduce_motion(false)
	p.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)
	var peak: float = 1.0
	for i: int in range(80):
		p.advance_sparkle(0.02)
		peak = maxf(peak, (gem.get_child(0) as Node3D).scale.x)
		for r: MeshInstance3D in p.get_flag_rings():
			assert_bool(r.visible).is_false()
	assert_float(peak).override_failure_message("no bounce without reduce motion (peak %.2f)" % peak).is_greater(1.05)


## (P4-FP CR-FH-1 — Queen D-088) 주운 보석: 결정·손 말풍선(GemLift)은 안 보이고 둥지(덤불·받침대)는 칸에 남는다
func _assert_gem_collected(ev: EntityView) -> void:
	assert_bool(ev.collected).is_true()
	assert_bool(ev.visible).override_failure_message("the nest vanished with the gem").is_true()
	var lift: Node3D = ev.find_child("GemLift", true, false) as Node3D
	assert_object(lift).is_not_null()
	assert_bool(lift.visible).override_failure_message("the crystal is still shown").is_false()
