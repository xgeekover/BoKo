extends GdUnitTestSuite
## 탐험 이동 입력 × 카메라 자동 정렬(Phase 2 수정 라운드 A-02 회귀, 계획 ID 없음). GAME_DESIGN §4.1.2 "이동 = 카메라 기준 방향" +
## §4.1.3 "이동 중 1.5 s 지연 자동 정렬"을 그대로 합치면 옆·비스듬히 누르고 있을 때 되먹임(카메라가 돌면 "오른쪽"도 돈다)으로 보코가
## 원을 그렸다. 기대: ① `D`(또는 `A`)만 누르고 있으면 곧게 옆으로 간다(카메라는 돌지 않는다) ② `W`+`A`(비스듬히)를 누르고 있으면 곧게
## 그 방향으로 가고, 카메라는 1.5 s 뒤 그 등 뒤로 돌아 멈춘다(원 없음) ③ `W`만이면 그대로 앞으로(카메라 그대로).
## **실물**: 시험 허브 씬·PlayerController·CameraController·InputManager·InputMap(실제 키 이벤트 W·A·D — explore_driver). **대역**: FakeRig.

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const START := Vector3(0.0, 0.0, 15.0)    # 남쪽 빈 땅(북쪽을 본다) — 옆·비스듬히 5 s 걸어도 구조물에 닿지 않는 자리

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)
	_d.player().place_at(START, Vector3.FORWARD)
	await _d.physics(5)


func after_test() -> void:
	await _d.close()
	_d = null


## 1 s마다 위치를 모은다(keys를 누른 채 seconds초)
func _hold_and_sample(keys: Array[StringName], seconds: int) -> Array[Vector3]:
	for k: StringName in keys:
		_d.key(k, true)
	var pts: Array[Vector3] = [_d.player().global_position]
	for s: int in range(seconds):
		await _d.seconds(1.0)
		pts.append(_d.player().global_position)
	for k: StringName in keys:
		_d.key(k, false)
	return pts


## 첫 1 s 구간 방향과 각 1 s 구간 방향 차이의 최댓값(°) — 곧게 가면 0 근처, 원을 그리면 커진다
static func _max_heading_drift(pts: Array[Vector3]) -> float:
	var first := Vector2(pts[1].x - pts[0].x, pts[1].z - pts[0].z)
	var worst: float = 0.0
	for i: int in range(2, pts.size()):
		var seg := Vector2(pts[i].x - pts[i - 1].x, pts[i].z - pts[i - 1].z)
		worst = maxf(worst, absf(rad_to_deg(first.angle_to(seg))))
	return worst


func test_holding_d_only_walks_straight_sideways() -> void:
	var cam_yaw0: float = _d.camera().get_view_yaw()
	var pts: Array[Vector3] = await _hold_and_sample([&"walk_right"], 4)
	var moved: Vector3 = pts[pts.size() - 1] - pts[0]
	var drift: float = _max_heading_drift(pts)
	var turned: float = absf(rad_to_deg(angle_difference(cam_yaw0, _d.camera().get_view_yaw())))
	assert_float(moved.x).override_failure_message("D held 4 s: moved %s, heading drift %.0f°, camera turned %.0f°" % [str(moved), drift,
			turned]).is_greater(10.0)                       # 동쪽(오른쪽)으로 약 12 m
	assert_float(absf(moved.z)).override_failure_message("D held 4 s: moved %s, heading drift %.0f°, camera turned %.0f°" % [str(moved),
			drift, turned]).is_less(1.0)
	assert_float(drift).is_less(5.0)
	assert_float(turned).is_less(3.0)                      # 옆걸음 중에는 자동 정렬 안 함


func test_holding_a_diagonal_walks_straight_and_camera_settles_behind() -> void:
	var pts: Array[Vector3] = await _hold_and_sample([&"walk_forward", &"walk_left"], 5)
	var moved: Vector3 = pts[pts.size() - 1] - pts[0]
	var drift: float = _max_heading_drift(pts)
	var walk_yaw: float = ExploreLocomotion.yaw_of(Vector3(moved.x, 0.0, moved.z))
	var behind_err: float = absf(rad_to_deg(angle_difference(walk_yaw, _d.camera().get_view_yaw())))
	assert_float(drift).override_failure_message("W+A held 5 s: moved %s, heading drift %.0f°, camera %.0f° off the walk direction" % [
			str(moved), drift, behind_err]).is_less(5.0)  # 원을 그리지 않는다
	assert_float(rad_to_deg(Vector2(moved.x, moved.z).angle_to(Vector2(-1.0, -1.0)))).is_between(-8.0, 8.0)   # 북서쪽(처음 누른 방향)
	assert_float(behind_err).is_less(10.0)                 # 카메라는 걷는 방향 뒤로 정렬됐다


func test_holding_w_keeps_camera_and_heading() -> void:
	var cam_yaw0: float = _d.camera().get_view_yaw()
	var pts: Array[Vector3] = await _hold_and_sample([&"walk_forward"], 3)
	assert_float(_max_heading_drift(pts)).is_less(2.0)
	assert_float(absf(rad_to_deg(angle_difference(cam_yaw0, _d.camera().get_view_yaw())))).is_less(1.0)
	assert_float(pts[0].z - pts[pts.size() - 1].z).is_greater(7.5)


## 누른 채 Q로 카메라를 돌리면 "앞"도 따라 돈다(손으로 돌린 카메라는 바로 기준이 된다 — 정렬 고정은 자동 정렬에만)
func test_manual_orbit_while_walking_still_steers_with_the_camera() -> void:
	_d.key(&"walk_forward", true)
	await _d.seconds(0.5)
	_d.key(&"camera_orbit_left", true)
	await _d.seconds(1.0)
	_d.key(&"camera_orbit_left", false)
	await _d.seconds(0.6)
	var facing: Vector3 = _d.player().get_facing()
	var cam_fwd: Vector3 = ExploreLocomotion.facing_of(_d.camera().get_view_yaw())
	_d.key(&"walk_forward", false)
	assert_float(absf(rad_to_deg(Vector2(facing.x, facing.z).angle_to(Vector2(cam_fwd.x, cam_fwd.z))))).is_less(5.0)
	assert_float(absf(rad_to_deg(angle_difference(0.0, _d.camera().get_view_yaw())))).is_greater(45.0)   # 정말 돌렸다
