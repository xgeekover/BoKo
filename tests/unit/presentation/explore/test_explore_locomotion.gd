extends GdUnitTestSuite
## 탐험 이동 계산(ExploreLocomotion — 순수 함수, 실물만). 기대값 = GAME_DESIGN §4.1.2(걷기 3.0 · 달리기 5.5 m/s · 점프 1.1 m) ·
## CharacterRig 혼합 값 규약(ARCHITECTURE §9.1: 0 = idle, 0~1 = walk, 1~2 = run) · 좌표 규약(D-025 N = -Z, 시계 방향 = right).

const EPS: float = 0.001


func test_forward_input_moves_along_camera_view() -> void:
	var fwd := Vector2(0.0, -1.0)    # Input.get_vector 규약: 앞 = -y
	assert_vector(ExploreLocomotion.world_direction(fwd, 0.0)).is_equal_approx(Vector3(0.0, 0.0, -1.0), Vector3.ONE * EPS)
	# 카메라가 -X(서쪽)를 보면 앞 = 서쪽
	assert_vector(ExploreLocomotion.world_direction(fwd, PI * 0.5)).is_equal_approx(Vector3(-1.0, 0.0, 0.0), Vector3.ONE * EPS)
	# 오른쪽 = 카메라 오른쪽
	assert_vector(ExploreLocomotion.world_direction(Vector2(1.0, 0.0), 0.0)).is_equal_approx(Vector3(1.0, 0.0, 0.0), Vector3.ONE * EPS)
	assert_vector(ExploreLocomotion.world_direction(Vector2(0.0, 1.0), PI)).is_equal_approx(Vector3(0.0, 0.0, -1.0), Vector3.ONE * EPS)


func test_input_strength_is_kept_and_capped() -> void:
	assert_float(ExploreLocomotion.world_direction(Vector2(0.0, -0.5), 0.0).length()).is_equal_approx(0.5, EPS)
	assert_float(ExploreLocomotion.world_direction(Vector2(1.0, -1.0), 0.0).length()).is_equal_approx(1.0, EPS)
	# 데드존 밑 떨림은 0
	assert_vector(ExploreLocomotion.world_direction(Vector2(0.05, 0.05), 0.0)).is_equal(Vector3.ZERO)


func test_target_speed_walk_run_and_strength() -> void:
	assert_float(ExploreLocomotion.target_speed(1.0, false)).is_equal_approx(PlayerTuning.WALK_SPEED, EPS)
	assert_float(ExploreLocomotion.target_speed(0.5, false)).is_equal_approx(PlayerTuning.WALK_SPEED * 0.5, EPS)
	assert_float(ExploreLocomotion.target_speed(1.0, true)).is_equal_approx(PlayerTuning.RUN_SPEED, EPS)
	# 달리기 키를 눌러도 세기가 약하면 걷기(세기 그대로)
	assert_float(ExploreLocomotion.target_speed(0.3, true)).is_equal_approx(PlayerTuning.WALK_SPEED * 0.3, EPS)
	assert_float(ExploreLocomotion.target_speed(0.0, true)).is_equal(0.0)
	# 정본 값 그대로(GAME_DESIGN §4.1.2)
	assert_float(PlayerTuning.WALK_SPEED).is_equal(3.0)
	assert_float(PlayerTuning.RUN_SPEED).is_equal(5.5)


func test_speed_ratio_maps_idle_walk_run() -> void:
	assert_float(ExploreLocomotion.speed_ratio(0.0)).is_equal(0.0)
	assert_float(ExploreLocomotion.speed_ratio(0.01)).is_equal(0.0)
	assert_float(ExploreLocomotion.speed_ratio(1.5)).is_equal_approx(0.5, EPS)
	assert_float(ExploreLocomotion.speed_ratio(3.0)).is_equal_approx(1.0, EPS)
	assert_float(ExploreLocomotion.speed_ratio(4.25)).is_equal_approx(1.5, EPS)
	assert_float(ExploreLocomotion.speed_ratio(5.5)).is_equal_approx(2.0, EPS)
	assert_float(ExploreLocomotion.speed_ratio(9.0)).is_equal_approx(2.0, EPS)
	assert_str(String(FakeRig.locomotion_state(ExploreLocomotion.speed_ratio(3.0)))).is_equal("walk")
	assert_str(String(FakeRig.locomotion_state(ExploreLocomotion.speed_ratio(5.5)))).is_equal("run")


func test_acceleration_and_braking_are_quick_and_bounded() -> void:
	var dt: float = 1.0 / 60.0
	var v := Vector3.ZERO
	var target := Vector3(0.0, 0.0, -PlayerTuning.WALK_SPEED)
	var frames_to_walk: int = 0
	while v.distance_to(target) > EPS and frames_to_walk < 120:
		var nv: Vector3 = ExploreLocomotion.approach_velocity(v, target, true, dt)
		assert_float((nv - v).length()).is_less_equal(PlayerTuning.GROUND_ACCEL * dt + EPS)   # 한 프레임 가속 상한
		v = nv
		frames_to_walk += 1
	assert_int(frames_to_walk).is_less_equal(12)          # 0.2 s 안에 걷기 속도
	var frames_to_stop: int = 0
	while v.length() > EPS and frames_to_stop < 120:
		v = ExploreLocomotion.approach_velocity(v, Vector3.ZERO, true, dt)
		frames_to_stop += 1
	assert_int(frames_to_stop).is_less_equal(9)           # 손을 떼면 0.15 s 안에 멈춤
	# 공중에서는 덜 바뀐다
	var air: Vector3 = ExploreLocomotion.approach_velocity(Vector3.ZERO, target, false, dt)
	var ground: Vector3 = ExploreLocomotion.approach_velocity(Vector3.ZERO, target, true, dt)
	assert_float(air.length()).is_less(ground.length())
	# 수직 성분은 건드리지 않는다(0으로 돌려준다 — 수직은 중력·점프가)
	assert_float(ExploreLocomotion.approach_velocity(Vector3(0.0, 5.0, 0.0), target, true, dt).y).is_equal(0.0)


func test_yaw_and_facing_round_trip() -> void:
	for deg: float in [0.0, 45.0, 90.0, 135.0, 179.0, -90.0, -150.0]:
		var yaw: float = deg_to_rad(deg)
		var f: Vector3 = ExploreLocomotion.facing_of(yaw)
		assert_float(f.length()).is_equal_approx(1.0, EPS)
		assert_float(angle_difference(ExploreLocomotion.yaw_of(f), yaw)).is_equal_approx(0.0, EPS)
	assert_vector(ExploreLocomotion.facing_of(0.0)).is_equal_approx(Vector3(0.0, 0.0, -1.0), Vector3.ONE * EPS)


func test_turn_toward_takes_shortest_way_and_converges() -> void:
	var dt: float = 1.0 / 60.0
	# 170° → -170°: 짧은 쪽(+20°)으로 — 340° 돌아가지 않는다
	var yaw: float = deg_to_rad(170.0)
	var target: float = deg_to_rad(-170.0)
	var first: float = ExploreLocomotion.turn_toward(yaw, target, PlayerTuning.TURN_RATE, dt)
	assert_float(absf(angle_difference(yaw, first))).is_less(deg_to_rad(20.0))
	assert_float(angle_difference(yaw, first)).is_greater(0.0)
	for i: int in range(60):
		yaw = ExploreLocomotion.turn_toward(yaw, target, PlayerTuning.TURN_RATE, dt)
	assert_float(absf(angle_difference(yaw, target))).is_less(deg_to_rad(1.0))


func test_turn_in_place_only_when_standing_and_turning_far() -> void:
	assert_bool(ExploreLocomotion.needs_turn_in_place(0.0, PI, 0.0)).is_true()
	assert_bool(ExploreLocomotion.needs_turn_in_place(0.0, deg_to_rad(120.0), 0.0)).is_true()
	assert_bool(ExploreLocomotion.needs_turn_in_place(0.0, deg_to_rad(60.0), 0.0)).is_false()
	assert_bool(ExploreLocomotion.needs_turn_in_place(0.0, PI, 2.0)).is_false()        # 걷는 중이면 돌면서 간다
	# 위에서 볼 때 시계 방향 = right(D-025 turn_right), 반시계 = left
	assert_str(String(ExploreLocomotion.turn_direction_name(0.0, deg_to_rad(-120.0)))).is_equal("right")
	assert_str(String(ExploreLocomotion.turn_direction_name(0.0, deg_to_rad(120.0)))).is_equal("left")


func test_jump_reaches_design_height() -> void:
	var v: float = PlayerTuning.jump_velocity()
	var apex: float = v * v / (2.0 * PlayerTuning.GRAVITY)
	assert_float(apex).is_equal_approx(PlayerTuning.JUMP_HEIGHT, EPS)
	assert_float(PlayerTuning.JUMP_HEIGHT).is_equal(1.1)
	# 프레임 단위 적분으로도 1.0 m 턱을 넘는다(GAME_DESIGN "높이 1 m 턱까지")
	var dt: float = 1.0 / 60.0
	var y: float = 0.0
	var vy: float = v
	var peak: float = 0.0
	for i: int in range(120):
		vy = ExploreLocomotion.apply_gravity(vy, dt)
		y += vy * dt
		peak = maxf(peak, y)
	assert_float(peak).is_greater(1.0)
	assert_float(ExploreLocomotion.apply_gravity(-PlayerTuning.MAX_FALL_SPEED, dt)).is_equal(-PlayerTuning.MAX_FALL_SPEED)
