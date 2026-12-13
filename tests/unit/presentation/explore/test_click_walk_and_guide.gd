extends GdUnitTestSuite
## (P6-EX — 보조 시험, 계획 ID 없음) 클릭 이동(OD-11 — PlayerController.walk_to) · 길 안내 곡선(RB-12 — GuidePath)을 시험 허브의 실제 물리로 본다.
##   · walk_to: 키 입력 없이 그 자리까지 걷고 arrived · 키 이동이 이긴다(cancelled) · 입력이 꺼지면 cancelled · 집 벽에 막히면 blocked(벽을
##     넘지 않음 · 끼임 감시 걸림 0 — 벽 밀기는 끼임이 아니다) · 땅 클릭(WorldHubController.click_at)이 걷기를 시작한다
##   · GuidePath: 꺾임 차례(처음 양쪽 → 한쪽) · 막힌 직선을 돌아감(가짜 probe) · Chaikin 양 끝 고정 · 같은 간격 다시 찍기 · 시험 허브 집을 물리 probe로 돌아감
## **실물**: 시험 허브 씬·PlayerController·StuckWatchdog·CameraController·InputManager·물리. **대역**: FakeRig(explore_driver).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")

var _d: Driver = null
var _reasons: Array[StringName] = []


func before_test() -> void:
	_reasons.clear()
	_d = Driver.new()
	await _d.open(self)
	_d.player().walk_finished.connect(func(r: StringName) -> void: _reasons.append(r))


func after_test() -> void:
	get_tree().paused = false
	await _d.close()
	_d = null


func _wait_reason(max_frames: int) -> void:
	for i: int in range(max_frames):
		if not _reasons.is_empty():
			return
		await _d.physics(1)


# ------------------------------------------------------------------------------------------------ walk_to
func test_walk_to_arrives_without_keys() -> void:
	var p: PlayerController = _d.player()
	var goal: Vector3 = ExploreTestHub.SPAWN + Vector3(-2.0, 0.0, -5.0)
	assert_bool(p.walk_to(goal)).is_true()
	assert_bool(p.is_walking()).is_true()
	await _wait_reason(300)
	assert_array(_reasons).is_equal([&"arrived"])
	assert_bool(p.is_walking()).is_false()
	assert_float(Vector2(goal.x - p.global_position.x, goal.z - p.global_position.z).length()) \
			.is_less_equal(PlayerController.WALK_ARRIVE_RADIUS + 0.15)
	assert_int(p.get_watchdog().trips).is_equal(0)


func test_keyboard_wins_over_click_walk() -> void:
	var p: PlayerController = _d.player()
	assert_bool(p.walk_to(ExploreTestHub.SPAWN + Vector3(0.0, 0.0, -12.0))).is_true()
	await _d.physics(20)
	assert_array(_reasons).is_empty()
	_d.key(&"walk_right", true)
	await _d.physics(3)
	_d.key(&"walk_right", false)
	assert_array(_reasons).is_equal([&"cancelled"])
	assert_bool(p.is_walking()).is_false()


func test_disabled_input_refuses_and_cancels_click_walk() -> void:
	var p: PlayerController = _d.player()
	p.set_input_enabled(false)
	assert_bool(p.walk_to(ExploreTestHub.SPAWN + Vector3(0.0, 0.0, -4.0))).is_false()
	p.set_input_enabled(true)
	assert_bool(p.walk_to(ExploreTestHub.SPAWN + Vector3(0.0, 0.0, -4.0))).is_true()
	await _d.physics(5)
	p.set_input_enabled(false)                     # 대화·컷신이 시작되면 그만
	assert_array(_reasons).is_equal([&"cancelled"])
	p.set_input_enabled(true)


## 집 안 자리를 고르면 곧게 걷다 벽에서 멈춘다(blocked — 길 찾기 없음, N-EX-05) · 벽을 넘지 않음 · 끼임 감시 걸림 0
func test_click_walk_into_a_wall_stops_blocked() -> void:
	var p: PlayerController = _d.player()
	p.place_at(Vector3(4.5, 0.0, -3.5), Vector3.RIGHT)
	await _d.physics(2)
	assert_bool(p.walk_to(Vector3(9.0, 0.0, -3.5))).is_true()
	var max_x: float = -INF
	for i: int in range(240):
		if not _reasons.is_empty():
			break
		await _d.physics(1)
		max_x = maxf(max_x, p.global_position.x)
	assert_array(_reasons).is_equal([&"blocked"])
	assert_float(max_x).is_less_equal(ExploreTestHub.HOUSE_MIN.x - PlayerTuning.BODY_RADIUS + 0.03)
	assert_int(p.get_watchdog().trips).is_equal(0)


## 땅 클릭(허브 click_at — 실제 카메라 시선 · 물리 광선) = GROUND_TARGET · 걷기 시작 · 자리 표시. 하늘(땅 없음) = &""
func test_ground_click_starts_a_walk_and_sky_click_does_nothing() -> void:
	var hub: WorldHubController = _d.hub
	var cam: Camera3D = get_viewport().get_camera_3d()
	var ground: Vector3 = _d.player().global_position + _d.player().get_facing() * 4.0
	assert_bool(cam.is_position_in_frustum(ground)).is_true()
	assert_str(String(hub.click_at(cam.unproject_position(ground)))).is_equal(String(WorldHubController.GROUND_TARGET))
	assert_bool(_d.player().is_walking()).is_true()
	assert_object(hub.get_click_mark()).is_not_null()
	assert_float(Vector2(hub.get_click_mark().global_position.x - ground.x, hub.get_click_mark().global_position.z - ground.z).length()) \
			.is_less(0.3)
	_d.player().cancel_walk()
	assert_object(hub.get_click_mark()).is_null()
	assert_str(String(hub.click_at(Vector2(get_viewport().get_visible_rect().size.x * 0.5, 2.0)))).is_equal("")


# ------------------------------------------------------------------------------------------------ GuidePath
## 막혔을 때 꺾임 차례: 처음 = 양쪽 번갈아 · 벽을 따라 도는 중 = 그 한쪽만(제자리걸음 방지)
func test_sweep_angles_alternate_then_keep_one_side() -> void:
	var both: PackedFloat32Array = GuidePath.sweep_angles(0.0)
	assert_array(Array(both.slice(0, 4))).is_equal([25.0, -25.0, 50.0, -50.0])
	assert_int(both.size()).is_equal(GuidePath.SWEEP_STEPS * 2)
	var left: PackedFloat32Array = GuidePath.sweep_angles(-1.0)
	assert_int(left.size()).is_equal(GuidePath.SWEEP_STEPS)
	for a: float in left:
		assert_float(a).is_less(0.0)
	assert_float(GuidePath.sweep_angles(1.0)[GuidePath.SWEEP_STEPS - 1]).is_equal(175.0)


func test_plan_goes_straight_when_nothing_blocks() -> void:
	var probe: Callable = func(_a: Vector3, _b: Vector3) -> Dictionary: return {"ok": true, "y": 0.0}
	var line: PackedVector3Array = GuidePath.plan(Vector3.ZERO, Vector3(0.0, 0.0, -10.0), 1.0, 1.0, 96, probe)
	assert_int(line.size()).is_equal(10)                    # 0 → −9 (목표 1 m 안에서 멈춤)
	for p: Vector3 in line:
		assert_float(absf(p.x)).is_less(1e-4)
	var dots: PackedVector3Array = GuidePath.resample(GuidePath.smooth(line), 1.0, 48)
	assert_int(dots.size()).is_equal(8)
	for i: int in range(dots.size()):
		assert_float(dots[i].z).is_equal_approx(-float(i + 1), 1e-3)


## 가로 벽(z = −5, |x| ≤ 2)이 직선을 막으면 꺾어 돌아간다: 어느 걸음도 벽을 가로지르지 않고 목표 가까이 닿는다
func test_plan_bends_around_a_wall() -> void:
	var crosses: Callable = func(a: Vector3, b: Vector3) -> bool:
		if (a.z + 5.0) * (b.z + 5.0) > 0.0:
			return false
		var t: float = (-5.0 - a.z) / (b.z - a.z) if absf(b.z - a.z) > 1e-6 else 0.0
		return absf(lerpf(a.x, b.x, t)) <= 2.0
	var probe: Callable = func(a: Vector3, b: Vector3) -> Dictionary: return {"ok": not bool(crosses.call(a, b)), "y": 0.0}
	var to := Vector3(0.0, 0.0, -10.0)
	var line: PackedVector3Array = GuidePath.plan(Vector3.ZERO, to, 1.0, 1.0, 96, probe)
	var last: Vector3 = line[line.size() - 1]
	assert_float(Vector2(to.x - last.x, to.z - last.z).length()).is_less_equal(1.0 + 1e-3)
	var widest: float = 0.0
	for i: int in range(line.size() - 1):
		assert_bool(bool(crosses.call(line[i], line[i + 1]))).override_failure_message("step %d crosses the wall" % i).is_false()
		widest = maxf(widest, absf(line[i].x))
	assert_float(widest).is_greater(2.0)                    # 정말 벽 끝을 돌았다
	var dots: PackedVector3Array = GuidePath.resample(GuidePath.smooth(line), 1.0, 48)
	assert_int(dots.size()).is_greater(8)                   # 돌아가는 길은 직선보다 길다
	for i: int in range(dots.size() - 1):
		var gap: float = Vector2(dots[i + 1].x - dots[i].x, dots[i + 1].z - dots[i].z).length()
		assert_float(gap).is_less_equal(1.0 + 1e-3)


func test_plan_stops_when_every_way_is_blocked_and_resample_caps() -> void:
	var never: Callable = func(_a: Vector3, _b: Vector3) -> Dictionary: return {"ok": false}
	assert_int(GuidePath.plan(Vector3.ZERO, Vector3(0.0, 0.0, -10.0), 1.0, 1.0, 96, never).size()).is_equal(1)
	var long := PackedVector3Array([Vector3.ZERO, Vector3(0.0, 0.0, -100.0)])
	assert_int(GuidePath.resample(long, 1.0, 48).size()).is_equal(48)
	var smoothed: PackedVector3Array = GuidePath.smooth(PackedVector3Array([Vector3.ZERO, Vector3(4.0, 0.0, 0.0), Vector3(4.0, 0.0, 4.0)]))
	assert_vector(smoothed[0]).is_equal(Vector3.ZERO)
	assert_vector(smoothed[smoothed.size() - 1]).is_equal(Vector3(4.0, 0.0, 4.0))
	assert_int(smoothed.size()).is_greater(3)


## 실제 물리 probe: 시험 허브 집(x 6~12, z −6~−1)을 가로지르는 길을 물으면 집을 돌아간다(어느 점도 집 안이 아니다)
func test_physics_probe_path_goes_around_the_test_hub_house() -> void:
	var space: PhysicsDirectSpaceState3D = _d.hub.get_world_3d().direct_space_state
	var probe: Callable = func(a: Vector3, b: Vector3) -> Dictionary: return GuidePath.physics_probe(space, a, b)
	var from := Vector3(4.0, 0.0, -3.5)
	var to := Vector3(14.0, 0.0, -3.5)
	var straight: Dictionary = GuidePath.physics_probe(space, Vector3(5.5, 0.0, -3.5), Vector3(6.5, 0.0, -3.5))
	assert_bool(bool(straight.get("ok", true))).override_failure_message("the house wall must block the knee ray").is_false()
	var line: PackedVector3Array = GuidePath.plan(from, to, 1.0, 1.0, 96, probe)
	var last: Vector3 = line[line.size() - 1]
	assert_float(Vector2(to.x - last.x, to.z - last.z).length()).override_failure_message(str(line)).is_less_equal(1.5)
	var pad: float = 0.05
	for p: Vector3 in GuidePath.resample(GuidePath.smooth(line), 1.0, 48):
		var inside: bool = p.x > ExploreTestHub.HOUSE_MIN.x + pad and p.x < ExploreTestHub.HOUSE_MAX.x - pad \
				and p.z > ExploreTestHub.HOUSE_MIN.z + pad and p.z < ExploreTestHub.HOUSE_MAX.z - pad
		assert_bool(inside).override_failure_message("guide dot %s is inside the house" % str(p)).is_false()
