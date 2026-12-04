extends GdUnitTestSuite
## 경사 한계(Phase 2 수정 라운드 A-06 회귀, 계획 ID 없음 — Queen D-051 E-3). 정본 수치 `PlayerTuning.FLOOR_MAX_ANGLE_DEG` = 46°:
## 그보다 가파른 비탈(50°·55°·58°)은 **오르지 못하고 미끄러져 내려오며**, 그 앞에서 계속 밀어도 끼임 감시가 끼임으로 보지 않는다(벽 밀기와 같다).
## 46°보다 완만한 비탈(40°)과 시험 허브 경사(약 22°)는 그대로 오르고, 서 있으면 미끄러지지 않는다.
## 비탈 = 시험 허브 경사와 같은 방식(회전한 상자, LAYER_WORLD) — 남쪽 빈 땅에 높이 2 m로 하나씩 놓는다.
## **실물**: 시험 허브 씬·PlayerController(몸통 캡슐 + 다리 광선)·StuckWatchdog·InputManager·InputMap. **대역**: FakeRig.

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const RISE: float = 2.0
const BASE_Z: float = 17.0          # 비탈 아래 끝(남쪽) — 위로 갈수록 북쪽(-Z)
const START_Z: float = 18.6
const PUSH_SEC: float = 4.0
const CLIMB_LIMIT: float = PlayerTuning.STEP_HEIGHT + 0.15   # 가파른 비탈에서 이보다 높이 올라가면 "오른 것"

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)


func after_test() -> void:
	await _d.close()
	_d = null


func _slope(deg: float, x: float) -> StaticBody3D:
	var ang: float = deg_to_rad(deg)
	var run: float = RISE / tan(ang)
	var length: float = sqrt(run * run + RISE * RISE) + 0.4
	var thick: float = 0.4
	var body := StaticBody3D.new()
	body.name = "TestSlope%d" % int(deg)
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, thick, length)
	shape.shape = box
	body.add_child(shape)
	var up := Vector3(0.0, cos(ang), sin(ang))
	var along := Vector3(0.0, -sin(ang), cos(ang))
	var top_mid := Vector3(x, RISE * 0.5, BASE_Z - run * 0.5)
	body.position = top_mid - up * thick * 0.5 + along * 0.2       # 아래 끝을 땅속으로 0.2 m 더
	body.rotation = Vector3(ang, 0.0, 0.0)
	_d.hub.add_child(body)
	return body


## 비탈 앞에서 북쪽으로 PUSH_SEC 동안 걸어 민다 → {max_y, floor_on_slope(바닥 판정 프레임 중 y > 0.4), rest_y, rest_floor, trips}
func _push_up(deg: float, x: float) -> Dictionary:
	var p: PlayerController = _d.player()
	_slope(deg, x)
	await _d.physics(3)
	p.place_at(Vector3(x, 0.0, START_Z), Vector3.FORWARD)
	await _d.physics(5)
	var trips0: int = p.get_watchdog().trips
	var max_y: float = 0.0
	var floor_on_slope: int = 0
	_d.watch_stuck = false            # 오르지 못하는 비탈 앞에서 미는 것은 일부러 멈춤(벽 밀기와 같다) — 제품 끼임 감시 trips로 본다
	for i: int in range(int(PUSH_SEC * Engine.physics_ticks_per_second)):
		_d.steer(Vector3.FORWARD)
		await _d.physics(1)
		max_y = maxf(max_y, p.global_position.y)
		if p.is_on_floor() and p.global_position.y > 0.4:
			floor_on_slope += 1
	_d.stop_moving()
	await _d.seconds(1.5)
	_d.watch_stuck = true
	prints("FX1 slope %.0f°: max_y %.2f floor_on_slope %d rest_y %.2f trips %d" % [deg, max_y, floor_on_slope, p.global_position.y,
			p.get_watchdog().trips - trips0])
	return {"max_y": max_y, "floor_on_slope": floor_on_slope, "rest_y": p.global_position.y, "rest_floor": p.is_on_floor(),
			"trips": p.get_watchdog().trips - trips0, "recoveries": p.recoveries}


func _assert_not_climbable(deg: float, x: float) -> void:
	var r: Dictionary = await _push_up(deg, x)
	var msg: String = "slope %.0f°: %s" % [deg, str(r)]
	assert_float(float(r["max_y"])).override_failure_message(msg).is_less(CLIMB_LIMIT)
	assert_float(float(r["rest_y"])).override_failure_message(msg).is_less(0.1)      # 미끄러져 내려와 아래 땅에 섰다
	assert_bool(bool(r["rest_floor"])).override_failure_message(msg).is_true()
	assert_int(int(r["trips"])).override_failure_message(msg).is_equal(0)            # 끼임으로 보지 않는다
	assert_int(int(r["recoveries"])).override_failure_message(msg).is_equal(0)


func test_50_degree_slope_cannot_be_climbed() -> void:
	await _assert_not_climbable(50.0, -6.0)


func test_55_degree_slope_cannot_be_climbed() -> void:
	await _assert_not_climbable(55.0, 0.0)


func test_58_degree_slope_cannot_be_climbed() -> void:
	await _assert_not_climbable(58.0, 6.0)


## 가파른 비탈 위에 놓이면(점프로 올라앉음 등) 서 있지 못하고 미끄러져 내려온다 — 점프로 다시 오를 수도 없다(끼임 0)
func test_standing_on_a_55_degree_slope_slides_down() -> void:
	var p: PlayerController = _d.player()
	var deg: float = 55.0
	_slope(deg, 0.0)
	await _d.physics(3)
	var run: float = RISE / tan(deg_to_rad(deg))
	p.place_at(Vector3(0.0, RISE * 0.5 + 0.02, BASE_Z - run * 0.5), Vector3.FORWARD)    # 비탈 가운데(높이 1 m)
	await _d.physics(2)
	var trips0: int = p.get_watchdog().trips
	var start_y: float = p.global_position.y
	await _d.tap(&"jump")                   # 비탈 위 점프는 받지 않는다
	await _d.seconds(1.5)
	prints("FX1 slope 55° placed mid-slope: start y %.2f -> rest y %.2f z %.2f jumps %d" % [start_y, p.global_position.y,
			p.global_position.z, p.jumps])
	assert_float(start_y).is_greater(0.8)
	assert_float(p.global_position.y).is_less(0.1)
	assert_float(p.global_position.z).is_greater(BASE_Z - 0.1)           # 아래 끝(남쪽)으로 내려왔다
	assert_bool(p.is_on_floor()).is_true()
	assert_int(p.jumps).is_equal(0)
	assert_int(p.get_watchdog().trips - trips0).is_equal(0)
	assert_int(p.recoveries).is_equal(0)


## 대조: 46°보다 완만한 40°는 끝까지 오른다(끼임 0)
func test_40_degree_slope_is_climbed() -> void:
	var r: Dictionary = await _push_up(40.0, -12.0)
	var msg: String = "slope 40°: %s" % str(r)
	assert_float(float(r["max_y"])).override_failure_message(msg).is_greater(RISE - 0.15)
	assert_int(int(r["trips"])).override_failure_message(msg).is_equal(0)


## 대조: 시험 허브 경사(약 22°) 중간에 서 있으면 미끄러지지 않는다(정본 "경사에서 미끄러지지 않음")
func test_standing_on_the_hub_ramp_does_not_slide() -> void:
	var p: PlayerController = _d.player()
	p.place_at(Vector3(-12.5, 0.0, -7.0), Vector3.BACK)        # 전망대 위(경사 위 끝 북쪽)
	await _d.physics(5)
	assert_bool(await _d.go_to(Vector3(-12.5, 0.0, -4.2), false, 3.0, 0.1)).is_true()
	await _d.physics(20)
	var at: Vector3 = p.global_position
	assert_float(at.y).is_between(0.4, 1.1)                   # 정말 경사 중간
	await _d.seconds(2.0)
	assert_float(p.global_position.distance_to(at)).is_less(0.02)
	assert_bool(p.is_on_floor()).is_true()
