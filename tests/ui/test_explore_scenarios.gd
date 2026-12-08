extends GdUnitTestSuite
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창 1920×1080으로 돌린다, XML = build/ci/<run_id>/gdunit_wnd/).
## SCN-01(REQ-PROC-121 캐릭터 이동) · SCN-02(REQ-PROC-122 충돌 및 물리) — TEST_PLAN §3.14.
## **실물**: 실제 창·렌더러·물리, 시험 허브 씬(`presentation/explore/test_hub/test_hub.tscn` — 지형·울타리·집·경사·계단·좁은 틈·열린 가장자리·
##   NPC 2·게시판), PlayerController·InteractionArea·NpcView·WorldHubController·CameraController·InputManager, project.godot InputMap.
## **대역**: FakeRig(플레이어·NPC 리그 — 호출 기록. 보코 리그 연결은 P2-D). 셸(App·GameManager)은 띄우지 않는다 — 허브 단독.
## 입력 흉내(explore_driver): 걷기·달리기·제자리 회전·점프·상호작용 = **실제 키 이벤트**(물리 키 W·Shift·S·Space·E → InputMap),
##   길 따라가기·벽 밀기 = 이동 액션 세기(카메라 기준으로 바꿔서). 창이 포커스를 잃어 엔진이 놓은 키는 매 프레임 다시 누른다(셈 기록).
## 끼임 감시: 이동 입력을 1 s 내내 누르는 동안 1 s 사이 이동 < 5 cm면 실패(TEST_PLAN SCN-02). 화면 이탈 감시: 플레이어 머리가 화면 밖이면 실패
##   (MAN-P2-03 "캐릭터가 화면 밖으로 나가지 않음"의 자동 몫 — 낙하 복귀 대기 중은 제외).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")

var _d: Driver = null
## (P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) 창 그리기 지킴이(tests/support/window_draw_guard.gd): 시험마다 창을 되살린 뒤 몇 프레임 안에
## window_can_draw()가 거짓이면 준비를 건너뛰고 시험 몸통 첫 줄에서 "창 실행 대기"로 바로 실패한다(GdUnit 300 s 한도까지 기다리지 않는다).
var _draw: String = ""


func before_test() -> void:
	_draw = await WindowDrawGuard.restore(get_tree())
	if not _draw.is_empty():
		return
	_d = Driver.new()
	await _d.open(self)


func after_test() -> void:
	if _d != null:
		await _d.close()
	_d = null


func _yaw_between(a: Vector3, b: Vector3) -> float:
	return rad_to_deg(Vector3(a.x, 0.0, a.z).normalized().angle_to(Vector3(b.x, 0.0, b.z).normalized()))


## @test-id SCN-01
func test_explore_movement_script() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("SCN-01 must run with a real window (W1)").is_true()
	var p: PlayerController = _d.player()
	var rig: FakeRig = _d.rig
	var focus_seen: Array[StringName] = []
	var interacted: Array[StringName] = []
	var hub_npc: Array[StringName] = []
	p.focus_target_changed.connect(func(id: StringName) -> void: focus_seen.append(id))
	p.interacted.connect(func(id: StringName) -> void: interacted.append(id))
	_d.hub.npc_interacted.connect(func(id: StringName) -> void: hub_npc.append(id))
	assert_vector(p.global_position).is_equal_approx(ExploreTestHub.SPAWN, Vector3.ONE * 0.05)   # 생성 지점
	# --- ① 걷기 3 s (W 키) — 앞(북쪽 -Z)으로 약 3 m/s
	_d.reset_watch("walk")
	var start: Vector3 = p.global_position
	var max_walk_speed: float = 0.0
	_d.key(&"walk_forward", true)
	for i: int in range(180):
		await _d.physics(1)
		max_walk_speed = maxf(max_walk_speed, p.get_horizontal_speed())
	assert_str(String(rig.current_state)).is_equal("walk")
	var walked: Vector3 = p.global_position - start
	assert_float(-walked.z).is_between(7.5, 9.1)                # 3.0 m/s × 3 s(가속 0.13 s 뺌)
	assert_float(absf(walked.x)).is_less(0.2)
	assert_float(max_walk_speed).is_less_equal(PlayerTuning.WALK_SPEED + 0.05)
	assert_bool(rig.has_seen(&"run")).is_false()
	# --- ② 달리기 3 s (Shift + W)
	_d.reset_watch("run")
	start = p.global_position
	_d.key(&"run", true)
	await _d.seconds(3.0)
	assert_str(String(rig.current_state)).is_equal("run")
	assert_float(rig.locomotion).is_greater(1.9)
	var ran: Vector3 = p.global_position - start
	assert_float(-ran.z).is_between(14.5, 16.6)                 # 5.5 m/s × 3 s
	_d.key(&"run", false)
	_d.key(&"walk_forward", false)
	assert_bool(await _d.until(func() -> bool: return p.get_horizontal_speed() < 0.01, 0.5)).is_true()   # 손 떼면 곧 멈춤
	await _d.physics(2)
	assert_str(String(rig.current_state)).is_equal("idle")
	# --- ③ 제자리 회전 (멈춘 채 S 키를 톡) — 위치 그대로, 몸이 뒤로, rig turn
	var facing_before: Vector3 = p.get_facing()
	start = p.global_position
	await _d.tap(&"walk_back", 4)
	await _d.seconds(0.4)
	assert_int(rig.played(&"turn")).is_equal(1)
	assert_str(String(rig.last_params(&"turn").get("direction", &""))).is_not_empty()
	assert_float(_yaw_between(facing_before, p.get_facing())).is_greater(170.0)
	assert_float(p.global_position.distance_to(start)).is_less(0.15)
	# --- ④ 점프 (Space) — 1 m 넘게 떠올랐다가 바닥으로, rig jump
	start = p.global_position
	var peak: float = start.y
	_d.key(&"jump", true)
	for i: int in range(6):
		await _d.physics(1)
		peak = maxf(peak, p.global_position.y)
	_d.key(&"jump", false)
	for i: int in range(60):
		await _d.physics(1)
		peak = maxf(peak, p.global_position.y)
	assert_float(peak - start.y).is_greater(1.0)
	assert_bool(p.is_on_floor()).is_true()
	assert_float(absf(p.global_position.y - start.y)).is_less(0.05)
	assert_int(p.jumps).is_equal(1)
	assert_int(rig.played(&"jump")).is_equal(1)
	# --- ⑤ NPC 상호작용 — 루미 자리(test_guide)로 걸어가 E
	_d.reset_watch("to_npc")
	var npc: NpcView = _d.hub.get_npc(&"test_guide")
	var npc_rig: FakeRig = _d.npc_rigs[&"test_guide"]
	var stand: Vector3 = npc.global_position + Vector3(-1.3, 0.0, 0.0)
	assert_bool(await _d.go_to(stand, false, 8.0, 0.25)).is_true()
	await _d.go_to(stand + Vector3(0.2, 0.0, 0.0), false, 1.0, 0.1)   # NPC 쪽으로 조금 — 몸이 NPC를 보게
	await _d.physics(5)
	assert_str(String(p.get_focus_target_id())).is_equal("test_guide")
	assert_bool(focus_seen.has(&"test_guide")).is_true()
	assert_bool(npc.is_focused()).is_true()
	await _d.tap(&"interact")
	await _d.seconds(0.6)
	assert_array(interacted).is_equal([&"test_guide"])
	assert_array(hub_npc).is_equal([&"test_guide"])
	assert_int(rig.played(&"interact")).is_equal(1)
	assert_int(npc_rig.played(&"interact")).is_equal(1)
	var npc_to_player: Vector3 = p.global_position - npc.global_position
	assert_float(_yaw_between(ExploreLocomotion.facing_of(npc.rotation.y), npc_to_player)).is_less(15.0)   # NPC가 돌아봤다
	# --- 전체: 리그 상태 흐름 walk → run → (turn) → jump → interact, 계약 밖 상태 0, 끼임·화면 이탈 0
	for s: StringName in [&"walk", &"run", &"turn", &"jump", &"interact"]:
		assert_bool(rig.has_seen(s)).override_failure_message("rig never entered %s: %s" % [s, rig.state_history]).is_true()
	assert_int(rig.state_history.find(&"walk")).is_less(rig.state_history.find(&"run"))
	assert_int(rig.state_history.find(&"run")).is_less(rig.state_history.find(&"jump"))
	assert_int(rig.state_history.find(&"jump")).is_less(rig.state_history.find(&"interact"))
	assert_array(rig.unknown_states).is_empty()
	assert_array(_d.stuck_windows).is_empty()
	assert_array(_d.offscreen_frames).is_empty()
	assert_int(p.recoveries).is_equal(0)


## @test-id SCN-02
func test_collision_and_fall_recovery() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("SCN-02 must run with a real window (W1)").is_true()
	var p: PlayerController = _d.player()
	# --- ① 집 벽을 5 s 밀기(달리기) — 통과 0, 벽을 타고 오르지 않음, 끼임 판정 0(벽 밀기 동안은 시험 쪽 끼임 감시를 끈다 — 일부러 멈춤)
	_d.watch_stuck = false
	p.place_at(Vector3(4.5, 0.0, -3.5), Vector3.RIGHT)
	await _d.physics(3)
	var wall_limit: float = ExploreTestHub.HOUSE_MIN.x - PlayerTuning.BODY_RADIUS + 0.03
	var max_x: float = -INF
	var max_y: float = -INF
	for i: int in range(300):
		_d.steer(Vector3.RIGHT, true)
		await _d.physics(1)
		max_x = maxf(max_x, p.global_position.x)
		max_y = maxf(max_y, p.global_position.y)
	_d.stop_moving()
	assert_float(max_x).is_less_equal(wall_limit)
	assert_float(max_x).is_greater(wall_limit - 0.15)              # 정말 벽에 붙어 밀었다
	assert_float(max_y).is_less(0.1)
	# --- ② 북동쪽 울타리 모서리로 5 s 비스듬히 밀기 — 울타리 이음매를 따라 미끄러지다 모서리에서 멈춤, 넘지 않음
	p.place_at(Vector3(10.0, 0.0, -16.0), Vector3(1.0, 0.0, -1.0))
	await _d.physics(3)
	var fence_inner: float = ExploreTestHub.ISLAND_HALF - ExploreTestHub.FENCE_THICKNESS - PlayerTuning.BODY_RADIUS + 0.03
	var min_z: float = INF
	max_x = -INF
	max_y = -INF
	for i: int in range(300):
		_d.steer(Vector3(1.0, 0.0, -1.0), true)
		await _d.physics(1)
		min_z = minf(min_z, p.global_position.z)
		max_x = maxf(max_x, p.global_position.x)
		max_y = maxf(max_y, p.global_position.y)
	_d.stop_moving()
	assert_float(min_z).is_greater_equal(-fence_inner)
	assert_float(max_x).is_less_equal(fence_inner)
	assert_float(max_x).is_greater(fence_inner - 0.2)              # 모서리까지 미끄러져 갔다
	assert_float(max_y).is_less(0.1)
	assert_int(p.get_watchdog().trips).is_equal(0)                  # 벽·울타리 밀기는 끼임이 아니다
	assert_int(p.recoveries).is_equal(0)
	_d.watch_stuck = true
	# --- ③ 남쪽 가장자리에서 떨어짐 → 1.0 s 뒤 정해진 복귀 지점(남쪽)
	var recovered: Array[int] = []
	p.fell_and_recovered.connect(func() -> void: recovered.append(_d.frames_run))
	p.place_at(Vector3(0.0, 0.0, 17.5), Vector3.BACK)
	await _d.physics(3)
	_d.key(&"walk_forward", true)
	var below_at: int = -1
	var min_y: float = INF
	var cam_min_y: float = INF
	for i: int in range(300):
		await _d.physics(1)
		min_y = minf(min_y, p.global_position.y)
		cam_min_y = minf(cam_min_y, _d.camera().get_camera().global_position.y)
		if below_at < 0 and p.global_position.y < ExploreTestHub.FALL_LIMIT_Y:
			below_at = _d.frames_run
		if not recovered.is_empty():
			break
	_d.key(&"walk_forward", false)
	assert_int(recovered.size()).is_equal(1)
	assert_float(min_y).is_less(ExploreTestHub.FALL_LIMIT_Y)       # 정말 섬 밖으로 떨어졌다
	var delay_s: float = float(recovered[0] - below_at) / Engine.physics_ticks_per_second
	assert_float(delay_s).is_between(0.9, 1.3)                       # 1.0 s 뒤(GAME_DESIGN §4.1.2)
	var at: Vector3 = p.global_position
	assert_float(Vector2(at.x, at.z).distance_to(Vector2(ExploreTestHub.RECOVERY_SOUTH.x, ExploreTestHub.RECOVERY_SOUTH.z))).is_less(0.05)
	assert_float(absf(at.y - ExploreTestHub.RECOVERY_SOUTH.y)).is_less(0.1)
	assert_float(cam_min_y).is_greater(0.0)                          # 카메라는 따라 떨어지지 않았다
	await _d.physics(10)
	assert_bool(p.is_on_floor()).is_true()
	assert_bool(_d.camera().is_target_on_screen(p.global_position + Vector3.UP * PlayerTuning.BODY_HEIGHT)).is_true()
	# --- ④ 서쪽 가장자리 → 서쪽 복귀 지점(마지막 안전 지점에 가장 가까운 정해진 지점)
	p.place_at(Vector3(-17.5, 0.0, 1.0), Vector3.LEFT)
	await _d.physics(20)
	_d.key(&"walk_forward", true)
	assert_bool(await _d.until(func() -> bool: return recovered.size() >= 2, 5.0)).is_true()
	_d.key(&"walk_forward", false)
	at = p.global_position
	assert_float(Vector2(at.x, at.z).distance_to(Vector2(ExploreTestHub.RECOVERY_WEST.x, ExploreTestHub.RECOVERY_WEST.z))).is_less(0.05)
	# --- ⑤ 끼임 감시 길: 경사 오르기 → 전망대 → 계단 내려가기 → 계단 오르기 → 경사 내려가기 → 좁은 틈(0.8 m) 지나기
	var route: Array[Dictionary] = [
		{"label": "ramp_up", "to": Vector3(-12.5, 0.0, -7.0), "run": false, "s": 6.0, "min_y": ExploreTestHub.DECK_MAX.y - 0.1},
		{"label": "deck", "to": Vector3(-7.0, 0.0, -7.5), "run": false, "s": 4.0, "min_y": ExploreTestHub.DECK_MAX.y - 0.1},
		{"label": "stairs_top", "to": Vector3(-6.6, 0.0, -10.0), "run": false, "s": 3.0, "min_y": ExploreTestHub.DECK_MAX.y - 0.1},
		{"label": "stairs_down", "to": Vector3(-2.8, 0.0, -10.0), "run": false, "s": 4.0, "min_y": -0.05},
		{"label": "stairs_up", "to": Vector3(-6.8, 0.0, -10.0), "run": false, "s": 4.0, "min_y": ExploreTestHub.DECK_MAX.y - 0.1},
		{"label": "deck_back", "to": Vector3(-7.0, 0.0, -7.5), "run": false, "s": 3.0, "min_y": ExploreTestHub.DECK_MAX.y - 0.1},
		{"label": "ramp_top", "to": Vector3(-12.5, 0.0, -7.0), "run": false, "s": 4.0, "min_y": ExploreTestHub.DECK_MAX.y - 0.1},
		{"label": "ramp_down", "to": Vector3(-12.5, 0.0, -1.0), "run": true, "s": 4.0, "min_y": -0.05},
		{"label": "to_gap", "to": Vector3(10.4, 0.0, 8.5), "run": true, "s": 8.0, "min_y": -0.05, "r": 0.08},
		{"label": "gap", "to": Vector3(10.4, 0.0, 13.0), "run": false, "s": 4.0, "min_y": -0.05},
	]
	p.place_at(Vector3(-12.5, 0.0, 1.0), Vector3.FORWARD)
	await _d.physics(5)
	for leg: Dictionary in route:
		_d.reset_watch(String(leg["label"]))
		var arrived: bool = await _d.go_to(leg["to"], bool(leg["run"]), float(leg["s"]), float(leg.get("r", 0.35)))
		assert_bool(arrived).override_failure_message("did not reach %s (at %s)" % [leg["label"], p.global_position]).is_true()
		assert_float(p.global_position.y).override_failure_message("wrong height at %s" % leg["label"]).is_greater(float(leg["min_y"]))
	# 틈을 정말 지나갔다(틈 남쪽 끝 너머)
	assert_float(p.global_position.z).is_greater(ExploreTestHub.GAP_Z.y)
	assert_array(_d.stuck_windows).is_empty()
	assert_int(p.get_watchdog().trips).is_equal(0)
	assert_int(recovered.size()).is_equal(2)                         # 길 위에서는 떨어지지 않았다
	assert_array(_d.offscreen_frames).is_empty()
