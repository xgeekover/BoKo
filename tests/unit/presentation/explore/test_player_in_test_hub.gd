extends GdUnitTestSuite
## 시험 허브 안 PlayerController(headless — 실제 물리 프레임). 창 모드 시나리오(`tests/ui/test_explore_scenarios.gd`)의 **매 실행 회귀판**(계획 ID 없음 — 게이트 판정은 창 모드 쪽).
## **실물**: 시험 허브 씬(지형·NPC·물체)·PlayerController·InteractionArea·NpcView·CameraController·InputManager·Input/InputMap.
## **대역**: FakeRig(플레이어·NPC 리그 — 보코 리그는 P2-D). 입력 = explore_driver(액션 세기 + 실제 키 이벤트).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)


func after_test() -> void:
	get_tree().paused = false
	await _d.close()
	_d = null


func test_rig_is_injected_and_can_be_swapped_without_player_changes() -> void:
	var p: PlayerController = _d.player()
	assert_object(p.get_rig()).is_same(_d.rig)
	assert_bool((p.get_node(^"Placeholder") as Node3D).visible).is_false()
	_d.steer(Vector3.FORWARD)
	await _d.seconds(0.6)
	_d.stop_moving()
	assert_int(_d.rig.count(&"set_locomotion")).is_greater(0)
	assert_bool(_d.rig.has_seen(&"walk")).is_true()
	# 다른 리그로 바꿔 끼운다(리그 교체 시험 — PlayerController 코드는 그대로)
	var second := FakeRig.new()
	var first: FakeRig = _d.rig
	p.set_rig(second)
	assert_object(p.get_rig()).is_same(second)
	assert_bool(second.get_parent() == p.get_node(^"RigSocket")).is_true()
	assert_bool(first.is_queued_for_deletion()).is_true()
	_d.steer(Vector3.FORWARD)
	await _d.seconds(0.5)
	_d.stop_moving()
	await _d.tap(&"jump")
	assert_bool(second.has_seen(&"walk")).is_true()
	assert_int(second.played(&"jump")).is_equal(1)
	assert_array(second.unknown_states).is_empty()
	p.set_rig(null)
	assert_bool((p.get_node(^"Placeholder") as Node3D).visible).is_true()


func test_tree_pause_stops_explore_nodes() -> void:
	var p: PlayerController = _d.player()
	assert_int(_d.hub.process_mode).is_equal(Node.PROCESS_MODE_PAUSABLE)
	for n: Node in [p, _d.camera(), _d.hub.get_npc(&"test_guide")]:
		assert_int(n.process_mode).is_equal(Node.PROCESS_MODE_INHERIT)
	_d.steer(Vector3.FORWARD)
	await _d.seconds(0.3)
	get_tree().paused = true
	assert_bool(p.can_process()).is_false()
	var at: Vector3 = p.global_position
	await _d.physics(30)
	assert_vector(p.global_position).is_equal(at)
	get_tree().paused = false
	await _d.physics(20)
	_d.stop_moving()
	assert_float(p.global_position.distance_to(at)).is_greater(0.5)


func test_modal_context_or_disabled_input_stops_the_player() -> void:
	var p: PlayerController = _d.player()
	var token: int = _d.input.push_context(InputManager.Context.UI_MODAL, self)
	var at: Vector3 = p.global_position
	_d.key(&"walk_forward", true)
	await _d.seconds(0.5)
	await _d.tap(&"jump")
	assert_float(p.global_position.distance_to(at)).is_less(0.01)
	assert_int(p.jumps).is_equal(0)
	_d.input.pop_context(token)
	await _d.seconds(0.4)
	assert_float(p.global_position.distance_to(at)).is_greater(0.5)
	p.set_input_enabled(false)
	await _d.physics(15)
	at = p.global_position
	await _d.seconds(0.5)
	await _d.tap(&"jump")
	assert_float(p.global_position.distance_to(at)).is_less(0.01)
	assert_int(p.jumps).is_equal(0)
	_d.key(&"walk_forward", false)


func test_house_wall_is_never_passed() -> void:
	var p: PlayerController = _d.player()
	p.place_at(Vector3(4.5, 0.0, -3.5), Vector3.RIGHT)
	await _d.physics(2)
	var max_x: float = -INF
	for i: int in range(90):
		_d.steer(Vector3.RIGHT, true)
		await _d.physics(1)
		max_x = maxf(max_x, p.global_position.x)
	_d.stop_moving()
	assert_float(max_x).is_less_equal(ExploreTestHub.HOUSE_MIN.x - PlayerTuning.BODY_RADIUS + 0.03)
	assert_float(max_x).is_greater(ExploreTestHub.HOUSE_MIN.x - PlayerTuning.BODY_RADIUS - 0.1)   # 정말 벽까지 갔다
	assert_int(p.get_watchdog().trips).is_equal(0)                                                  # 벽 밀기는 끼임이 아니다


func test_stairs_up_and_ramp_down() -> void:
	var p: PlayerController = _d.player()
	p.place_at(Vector3(-2.8, 0.0, -10.0), Vector3.LEFT)
	await _d.physics(2)
	_d.reset_watch("stairs")
	assert_bool(await _d.go_to(Vector3(-6.8, 0.0, -10.0), false, 5.0)).is_true()
	assert_float(p.global_position.y).is_greater(ExploreTestHub.DECK_MAX.y - 0.1)
	assert_bool(await _d.go_to(Vector3(-7.0, 0.0, -7.2), false, 4.0)).is_true()
	assert_bool(await _d.go_to(Vector3(-12.5, 0.0, -7.0), false, 4.0)).is_true()
	_d.reset_watch("ramp")
	assert_bool(await _d.go_to(Vector3(-12.5, 0.0, -1.0), false, 5.0)).is_true()
	await _d.physics(10)
	assert_float(p.global_position.y).is_less(0.05)
	assert_array(_d.stuck_windows).is_empty()
	assert_int(p.recoveries).is_equal(0)


func test_fall_returns_to_nearest_designated_point() -> void:
	var p: PlayerController = _d.player()
	p.place_at(Vector3(-17.5, 0.0, 0.0), Vector3.LEFT)
	await _d.physics(20)
	_d.steer(Vector3.LEFT)
	var ok: bool = await _d.until(func() -> bool: return p.recoveries > 0, 5.0)
	_d.stop_moving()
	assert_bool(ok).is_true()
	await _d.physics(5)
	var at: Vector3 = p.global_position
	assert_float(Vector2(at.x, at.z).distance_to(Vector2(ExploreTestHub.RECOVERY_WEST.x, ExploreTestHub.RECOVERY_WEST.z))).is_less(0.05)
	assert_bool(p.is_on_floor()).is_true()


func test_board_object_interaction() -> void:
	var p: PlayerController = _d.player()
	var got: Array[StringName] = []
	_d.hub.object_interacted.connect(func(id: StringName) -> void: got.append(id))
	p.place_at(ExploreTestHub.BOARD_POS + Vector3(0.0, 0.0, 1.3), Vector3.FORWARD)
	await _d.physics(3)
	assert_str(String(p.get_focus_target_id())).is_equal("test_board")
	await _d.tap(&"interact")
	assert_array(got).is_equal([&"test_board"])
	assert_int(_d.rig.played(&"interact")).is_equal(1)
	# 등을 돌리면(정면 ±60° 밖) 대상이 없다
	p.place_at(ExploreTestHub.BOARD_POS + Vector3(0.0, 0.0, 1.3), Vector3.BACK)
	await _d.physics(3)
	assert_str(String(p.get_focus_target_id())).is_equal("")
	await _d.tap(&"interact")
	assert_array(got).is_equal([&"test_board"])


func test_rig_returns_to_idle_after_one_shot_states() -> void:
	# 제자리 점프: 혼합 값은 그대로 0이지만 jump가 끝나면 리그가 다시 idle을 받아야 한다(한 번 재생 상태에 머물지 않음)
	var p: PlayerController = _d.player()
	await _d.tap(&"jump")
	assert_str(String(_d.rig.current_state)).is_equal("jump")       # FakeRig는 jump 길이(0.5 s) 동안 그 상태
	await _d.until(func() -> bool: return p.is_on_floor() and p.velocity.y <= 0.0, 2.0)
	await _d.physics(5)
	assert_str(String(_d.rig.current_state)).is_equal("idle")
	# NPC도: 상호작용(interact)이 끝나면 idle로
	var npc: NpcView = _d.hub.get_npc(&"test_guide")
	var npc_rig: FakeRig = _d.npc_rigs[&"test_guide"]
	p.place_at(npc.global_position + Vector3(-1.2, 0.0, 0.0), Vector3.RIGHT)
	await _d.physics(3)
	await _d.tap(&"interact")
	assert_int(npc_rig.played(&"interact")).is_equal(1)
	assert_str(String(npc_rig.current_state)).is_equal("interact")
	await _d.seconds(FakeRig.DURATIONS[&"interact"] + 0.1)
	assert_str(String(npc_rig.current_state)).is_equal("idle")
	assert_str(String(_d.rig.current_state)).is_equal("idle")
