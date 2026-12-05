extends GdUnitTestSuite
## 탐험 카메라(CameraController — 실물, 실제 물리 공간의 벽 StaticBody3D). 기대값 = GAME_DESIGN §4.1.3(거리 7 m · 높이각 35° · 이동 중 1.5 s 지연
## 자동 정렬 · 휠 줌 5~10 m · 스프링 암으로 지형에 박히지 않음) · TEST_PLAN §7.2 사용자 카메라 점검 항목(화면 이탈 0 · 벽에 가릴 때 처리 · 급회전 멀미 없음) ·
## UI_UX_SPEC §7.7(카메라 셰이크 없음). 시간은 고정 간격 step(1/60)으로 직접 돌린다(물리 처리 끔 — 결정적). 벽 등록만 실제 물리 프레임을 기다린다.

const DT: float = 1.0 / 60.0

var _root: Node3D = null
var _cam: CameraController = null
var _target: Node3D = null
var _im: InputManager = null


func before_test() -> void:
	_root = auto_free(Node3D.new()) as Node3D
	add_child(_root)
	_target = Node3D.new()
	_root.add_child(_target)
	_im = InputManager.new()
	_root.add_child(_im)
	_im.push_context(InputManager.Context.EXPLORE, _root)
	_cam = CameraController.new()
	_root.add_child(_cam)
	_cam.set_physics_process(false)
	_cam.setup(null, _im)
	_cam.reduce_motion_override = 0


func after_test() -> void:
	for a: StringName in [&"camera_orbit_left", &"camera_orbit_right"]:
		Input.action_release(a)


func _wall(center: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = center
	_root.add_child(body)
	return body


func _steps(n: int) -> void:
	for i: int in range(n):
		_cam.step(DT)


func _pivot() -> Vector3:
	return _target.global_position + Vector3.UP * CameraTuning.PIVOT_HEIGHT


func _line_of_sight_clear() -> bool:
	var q := PhysicsRayQueryParameters3D.create(_cam.get_camera().global_position, _pivot(), PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
	return _root.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func test_follows_at_design_distance_and_pitch() -> void:
	_cam.follow(_target)
	_steps(2)
	var cam3d: Camera3D = _cam.get_camera()
	var to_pivot: Vector3 = _pivot() - cam3d.global_position
	assert_float(to_pivot.length()).is_equal_approx(CameraTuning.FOLLOW_DISTANCE, 0.01)
	var pitch: float = rad_to_deg(asin(-to_pivot.normalized().y))
	assert_float(pitch).is_equal_approx(CameraTuning.PITCH_DEG, 0.5)
	assert_float((-cam3d.global_basis.z).dot(to_pivot.normalized())).is_greater(0.999)   # 대상을 바라본다
	assert_bool(_cam.is_target_on_screen(_target.global_position + Vector3.UP * 1.2)).is_true()
	assert_bool(_cam.is_target_on_screen(_target.global_position)).is_true()


func test_wall_behind_target_pulls_camera_in_with_clear_view() -> void:
	_cam.follow(_target)
	_wall(Vector3(0.0, 2.0, 3.0), Vector3(12.0, 8.0, 0.4))    # 대상 뒤 3 m(카메라가 있어야 할 쪽)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_steps(1)
	assert_bool(_cam.is_occluded()).is_true()
	# 벽 앞면 z = 2.8 — 팔은 35°로 기울어 있으니 팔 길이 ≈ (2.8 − 구 반지름) / cos35° − 여유 ≈ 3.03 m
	assert_float(_cam.get_camera().global_position.z).is_less(2.8 - CameraTuning.COLLISION_RADIUS + 0.01)
	assert_float(_cam.get_distance()).is_less(3.2)
	assert_float(_cam.get_distance()).is_greater_equal(CameraTuning.MIN_DISTANCE)
	assert_bool(_line_of_sight_clear()).is_true()                # 카메라 ↔ 대상 사이에 벽 없음
	assert_bool(_cam.is_target_on_screen(_target.global_position + Vector3.UP * 1.2)).is_true()


func test_camera_returns_gradually_when_wall_is_gone() -> void:
	_cam.follow(_target)
	var wall: StaticBody3D = _wall(Vector3(0.0, 2.0, 3.0), Vector3(12.0, 8.0, 0.4))
	await get_tree().physics_frame
	await get_tree().physics_frame
	_steps(2)
	var pulled: float = _cam.get_distance()
	assert_float(pulled).is_less(3.2)
	wall.free()
	await get_tree().physics_frame
	await get_tree().physics_frame
	_steps(1)
	assert_bool(_cam.is_occluded()).is_false()
	assert_float(_cam.get_distance()).is_greater(pulled)
	assert_float(_cam.get_distance()).is_less(pulled + 0.5)       # 한 프레임에 확 튀어 나가지 않는다
	_steps(240)
	assert_float(_cam.get_distance()).is_equal_approx(CameraTuning.FOLLOW_DISTANCE, 0.05)


func test_manual_orbit_is_damped_and_speed_limited() -> void:
	_cam.follow(_target)
	_steps(1)
	var yaw0: float = _cam.get_view_yaw()
	Input.action_press(&"camera_orbit_right")
	var prev: float = yaw0
	var first_delta: float = 0.0
	for i: int in range(60):
		_cam.step(DT)
		var d: float = angle_difference(prev, _cam.get_view_yaw())
		if i == 0:
			first_delta = d
		assert_float(absf(d)).is_less_equal(CameraTuning.MAX_YAW_SPEED * DT + 1e-5)
		prev = _cam.get_view_yaw()
	assert_float(absf(first_delta)).is_less(CameraTuning.ORBIT_SPEED * DT * 0.5)   # 첫 프레임부터 최고 속도가 아니다
	var turned: float = angle_difference(yaw0, _cam.get_view_yaw())
	assert_float(turned).is_less(-deg_to_rad(60.0))               # R = 시계 방향(yaw 감소), 1 s에 60° 넘게
	assert_float(turned).is_greater(-CameraTuning.ORBIT_SPEED * 1.0 - 0.01)
	Input.action_release(&"camera_orbit_right")
	_cam.step(DT)
	var after_release: float = absf(angle_difference(prev, _cam.get_view_yaw()))
	assert_float(after_release).is_greater(0.0)                   # 뚝 멈추지 않고 감속
	_steps(30)
	var settled: float = _cam.get_view_yaw()
	_steps(10)
	assert_float(absf(angle_difference(settled, _cam.get_view_yaw()))).is_less(0.001)


## 카메라 앞쪽 ±60°(ALIGN_FORWARD_DEG) 안으로 걷는 대상(수정 라운드 A-02 전에는 -90° = 옆걸음으로 시험했다 — 옆걸음은 이제 정렬하지 않는다)
func test_auto_align_waits_then_turns_behind_moving_target() -> void:
	_cam.follow(_target)
	_steps(1)
	_target.rotation.y = deg_to_rad(-50.0)     # 북동쪽(앞 오른쪽)을 보고 걷는다
	var step: Vector3 = ExploreLocomotion.facing_of(_target.rotation.y) * 3.0 * DT
	var yaw0: float = _cam.get_view_yaw()
	for i: int in range(80):                    # 1.33 s — 아직 지연 시간 안
		_target.position += step
		_cam.step(DT)
	assert_float(absf(angle_difference(yaw0, _cam.get_view_yaw()))).is_less(0.01)
	var prev: float = _cam.get_view_yaw()
	for i: int in range(240):
		_target.position += step
		_cam.step(DT)
		assert_float(absf(angle_difference(prev, _cam.get_view_yaw()))).is_less_equal(CameraTuning.ALIGN_MAX_SPEED * DT + 1e-5)
		prev = _cam.get_view_yaw()
	assert_float(absf(rad_to_deg(angle_difference(_cam.get_view_yaw(), deg_to_rad(-50.0))))).is_less(5.0)
	assert_bool(_cam.is_target_on_screen(_target.global_position + Vector3.UP * 1.2)).is_true()


## 옆걸음(카메라 기준 90° — D·A만 누름)은 정렬하지 않는다(A-02 — 이동이 카메라 기준이라 정렬하면 원을 그린다)
func test_sideways_walking_target_does_not_turn_the_camera() -> void:
	_cam.follow(_target)
	_steps(1)
	_target.rotation.y = deg_to_rad(-90.0)     # 동쪽(+X) — 카메라는 북쪽을 본다
	var yaw0: float = _cam.get_view_yaw()
	for i: int in range(300):
		_target.position.x += 3.0 * DT
		_cam.step(DT)
	assert_float(absf(angle_difference(yaw0, _cam.get_view_yaw()))).is_less(0.01)
	assert_bool(_cam.is_target_on_screen(_target.global_position + Vector3.UP * 1.2)).is_true()


func test_walking_toward_camera_does_not_swing_it_around() -> void:
	_cam.follow(_target)
	_steps(1)
	_target.rotation.y = PI                    # 카메라 쪽(+Z)을 보고 걷는다
	var yaw0: float = _cam.get_view_yaw()
	for i: int in range(240):
		_target.position.z += 3.0 * DT
		_cam.step(DT)
	assert_float(absf(angle_difference(yaw0, _cam.get_view_yaw()))).is_less(0.01)
	assert_bool(_cam.is_target_on_screen(_target.global_position + Vector3.UP * 1.2)).is_true()


func test_running_target_stays_on_screen_with_bounded_lag() -> void:
	_cam.follow(_target)
	_steps(1)
	for i: int in range(180):
		_target.position.z -= PlayerTuning.RUN_SPEED * DT
		_cam.step(DT)
		assert_bool(_cam.is_target_on_screen(_target.global_position + Vector3.UP * 1.2)).is_true()
		var cam_flat: Vector3 = _cam.get_camera().global_position * Vector3(1, 0, 1)
		var lag: float = cam_flat.distance_to(_target.global_position * Vector3(1, 0, 1))
		assert_float(lag).is_less(CameraTuning.FOLLOW_DISTANCE + CameraTuning.MAX_LAG)


func test_hold_freezes_position_while_target_falls() -> void:
	_cam.follow(_target)
	_steps(2)
	var held_at: Vector3 = _cam.get_camera().global_position
	_cam.hold(true)
	for i: int in range(60):
		_target.position.y -= 10.0 * DT
		_cam.step(DT)
	assert_vector(_cam.get_camera().global_position).is_equal_approx(held_at, Vector3.ONE * 0.001)
	assert_bool(_cam.get_camera().is_position_behind(_target.global_position)).is_false()   # 떨어지는 쪽을 바라본다
	_cam.hold(false)
	_target.position = Vector3(5.0, 0.0, 5.0)
	_cam.snap(true)
	assert_float((_pivot() - _cam.get_camera().global_position).length()).is_equal_approx(CameraTuning.FOLLOW_DISTANCE, 0.05)


func test_wheel_zoom_is_clamped() -> void:
	_cam.follow(_target)
	var wheel := InputEventMouseButton.new()
	wheel.pressed = true
	wheel.factor = 1.0
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	for i: int in range(30):
		_im.process_event(wheel)
		_cam.step(DT)
	assert_float(_cam.get_zoom()).is_equal(CameraTuning.ZOOM_MAX)
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	for i: int in range(30):
		_im.process_event(wheel)
		_cam.step(DT)
	assert_float(_cam.get_zoom()).is_equal(CameraTuning.ZOOM_MIN)


func test_two_shot_shows_both_and_follow_resumes() -> void:
	var npc := Node3D.new()
	_root.add_child(npc)
	npc.position = Vector3(1.5, 0.0, -1.0)
	_cam.follow(_target)
	_steps(1)
	_cam.frame_two_shot(_target, npc, 0.0)
	_steps(1)
	assert_int(_cam.get_mode()).is_equal(CameraController.Mode.DIALOGUE)
	assert_bool(_cam.is_target_on_screen(_target.global_position + Vector3.UP * 1.0)).is_true()
	assert_bool(_cam.is_target_on_screen(npc.global_position + Vector3.UP * 1.0)).is_true()
	_cam.set_mode(CameraController.Mode.EXPLORE_FOLLOW, 0.0)
	_steps(2)
	assert_float((_pivot() - _cam.get_camera().global_position).length()).is_equal_approx(CameraTuning.FOLLOW_DISTANCE, 0.3)


## A-03(수정 라운드) → 수정 라운드 2 F-2: 벽 때문에 팔이 짧은 채(뒤 1.5 m 벽) 대상이 1.1 m 점프 — 바라보는 점은 수직으로 느리게 따라가므로
## (FOLLOW_RATE_Y) 몸이 화면 위·아래로 나가던 경우. 정본 GAME_DESIGN §4.1.3 v0.4.1: 발·가슴·머리가 화면 안(여백 화면 높이 2 %) · 카메라 ↔ 가슴
## ≥ 1.0 m · 한 틱 방향 변화 ≤ 6°. (예전 판은 "높이각 35° 그대로"도 단언했다 — v0.4.1 ②·④를 함께 지키려고 가슴까지 COMFORT_DISTANCE가
## 안 닿으면 높이각을 미리 감쇠로 올리므로 그 단언은 뺐다. 머리 점만 보던 화면 판정은 몸 세 점으로)
func test_jump_with_a_short_arm_keeps_the_head_on_screen() -> void:
	_cam.follow(_target)
	_wall(Vector3(0.0, 2.0, 1.5), Vector3(12.0, 8.0, 0.4))    # 대상 뒤 1.5 m 벽 → 팔이 짧다
	await get_tree().physics_frame
	await get_tree().physics_frame
	_steps(2)
	assert_float(_cam.get_distance()).is_less(2.0)
	var v: float = PlayerTuning.jump_velocity()
	var bad: Array[String] = []
	var prev: Vector3 = -_cam.get_camera().global_basis.z
	for i: int in range(90):                                     # 1.5 s — 오르고 내려와 선다
		_target.position.y = maxf(_target.position.y + v * DT, 0.0)
		v -= PlayerTuning.GRAVITY * DT
		_cam.step(DT)
		var cam3d: Camera3D = _cam.get_camera()
		var chest: float = cam3d.global_position.distance_to(_target.global_position + Vector3.UP * 0.6)
		if chest < CameraTuning.MIN_DISTANCE:
			bad.append("f%d chest %.2f" % [i, chest])
		for h: float in [0.1, 0.6, 1.2]:
			var e: float = _edge(_target.global_position + Vector3.UP * h)
			if e < 0.02:
				bad.append("f%d point %.1f edge %.3f" % [i, h, e])
		var fwd: Vector3 = -cam3d.global_basis.z
		if rad_to_deg(prev.angle_to(fwd)) > 6.0:
			bad.append("f%d step %.1f" % [i, rad_to_deg(prev.angle_to(fwd))])
		prev = fwd
	assert_array(bad).override_failure_message("during the jump: %s" % str(bad.slice(0, 5))).is_empty()


## 점의 화면 가장자리까지 최소 거리(화면 높이 비율, 카메라 뒤 = −1) — 자동 대리 점검 pc_probe `os`와 같은 식
func _edge(point: Vector3) -> float:
	var cam3d: Camera3D = _cam.get_camera()
	if cam3d.is_position_behind(point):
		return -1.0
	var size: Vector2 = cam3d.get_viewport().get_visible_rect().size
	var s: Vector2 = cam3d.unproject_position(point)
	return minf(minf(s.x, size.x - s.x), minf(s.y, size.y - s.y)) / maxf(size.y, 1.0)


## 수정 라운드 2 F-2(정본 ① 몸 전체): 화면 안 기울이기가 머리 점만이 아니라 **발·가슴·머리 세 점**을 여백(화면 높이 2 %) 안에 둔다 — 머리는 화면 안인데
## 발이 화면 아래로 나가는 구도(가까이 당겨진 낮은 카메라가 가슴 위를 바라봄 — 자동 점검 D-CAM-2)와 머리가 위로 나가는 구도(점프)를 직접 넣는다
func test_view_correction_keeps_feet_chest_and_head_inside_the_margin() -> void:
	_cam.follow(_target)
	_steps(1)
	var feet := Vector3.ZERO
	var cases: Dictionary = {
		"feet_below": Transform3D(Basis.looking_at(Vector3(0.0, -0.32, -0.885), Vector3.UP), Vector3(0.0, 1.22, 0.885)),   # 가슴과 1.08 m·35°, 가슴 위를 봄
		"head_above": Transform3D(Basis.looking_at(Vector3(0.0, -0.4, -1.3), Vector3.UP), Vector3(0.0, 0.4, 1.3)),         # 낮은 카메라·발을 봄 — 머리가 위로
	}
	for k: String in cases.keys():
		var pose: Transform3D = cases[k]
		var before: float = _edge_of(pose, feet)
		assert_float(before).override_failure_message("%s: the test pose must start outside the margin (%.3f)" % [k, before]).is_less(0.02)
		var fixed: Transform3D = _cam._keep_in_view(pose, feet)
		assert_vector(fixed.origin).is_equal(pose.origin)                       # 자리는 그대로(벽 밖 보장)
		var after: float = _edge_of(fixed, feet)
		assert_float(after).override_failure_message("%s: after correction %.3f" % [k, after]).is_greater_equal(0.02)


## 몸 세 점(발 0.1·가슴 0.6·머리 1.2 m)의 화면 가장자리까지 최소 거리(화면 높이 비율) — 주어진 카메라 변환에서
func _edge_of(xform: Transform3D, feet: Vector3) -> float:
	var cam3d: Camera3D = _cam.get_camera()
	var keep: Transform3D = cam3d.global_transform
	cam3d.global_transform = xform
	var worst: float = INF
	for h: float in [0.1, 0.6, 1.2]:
		worst = minf(worst, _edge(feet + Vector3.UP * h))
	cam3d.global_transform = keep
	return worst
