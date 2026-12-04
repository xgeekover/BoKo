extends GdUnitTestSuite
## 시험 허브 안 탐험 카메라 — **벽 가까이**(Phase 2 수정 라운드 A-01·A-03 회귀, 계획 ID 없음). 사용자 점검표 MAN-P2-03 #4가 시키는 세 경우
## 그대로를 실제 허브·실제 입력으로 돈다: ① 집 뒤(북쪽)에서 카메라와 보코 사이에 집이 오게 벽 0.3 m 앞에 서기 ② 집 벽을 따라 한 바퀴
## (걷기·달리기) ③ 문(집 서쪽 면)에 등을 대고 Q/R로 카메라 돌리기(+ 전망대 벽). 기대(Queen D-051 E-1): 카메라는 **어떤 경우에도 충돌
## 지형 안에 들어가지 않는다** — 매 물리 프레임 카메라 점이 LAYER_WORLD 충돌 모양 안이 아니고, 가까운 면(near 0.1 m)이 벽을 자르지 않게
## 카메라 둘레 NEAR_CLEARANCE 구가 아무 충돌 모양과도 겹치지 않는다. A-03: 벽 앞에서 점프해도 보코 머리(발 + 1.2 m)가 화면 안.
## **실물**: 시험 허브 씬·PlayerController·CameraController·InputManager·InputMap(Q/R·W·Space = 실제 키 이벤트 — explore_driver).
## **대역**: FakeRig(플레이어·NPC 리그). headless 물리(카메라 변환·구 쓸기는 창과 무관 — 창 모드 확인은 build/evidence/P2/fix 스크린샷).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const NEAR_CLEARANCE: float = 0.15       # m — near 0.1 m 평면의 모서리(16:9, fov 60°)까지 약 0.12 m + 여유
const HOUSE_GAP: float = 0.3             # MAN-P2-03 #4 "벽 0.3 m 앞"

var _d: Driver = null
var _probe: PhysicsShapeQueryParameters3D = null
var _bad: Array[String] = []
var _off: Array[String] = []


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)
	_bad.clear()
	_off.clear()
	var sphere := SphereShape3D.new()
	sphere.radius = NEAR_CLEARANCE
	_probe = PhysicsShapeQueryParameters3D.new()
	_probe.shape = sphere
	_probe.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)


func after_test() -> void:
	await _d.close()
	_d = null


## 카메라가 충돌 지형 안이거나 near 평면이 벽을 자를 만큼 붙어 있으면 기록(라벨·위치·팔 길이)
func _check_camera(label: String) -> void:
	var cam: Vector3 = _d.camera().get_camera().global_position
	var space: PhysicsDirectSpaceState3D = _d.hub.get_world_3d().direct_space_state
	var pq := PhysicsPointQueryParameters3D.new()
	pq.position = cam
	pq.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	var inside: bool = not space.intersect_point(pq, 1).is_empty()
	_probe.transform = Transform3D(Basis.IDENTITY, cam)
	var touching: bool = not space.intersect_shape(_probe, 1).is_empty()
	if inside or touching:
		_bad.append("%s cam=%s inside=%s arm=%.2f player=%s" % [label, str(cam), str(inside), _d.camera().get_distance(),
				str(_d.player().global_position)])
	var head: Vector3 = _d.player().global_position + Vector3.UP * PlayerTuning.BODY_HEIGHT
	if not _d.camera().is_target_on_screen(head):
		_off.append("%s cam=%s pitch=%.0f arm=%.2f player=%s" % [label, str(cam), rad_to_deg(_d.camera().get_pitch()),
				_d.camera().get_distance(), str(_d.player().global_position)])


func _assert_clear() -> void:
	assert_array(_bad).override_failure_message("camera in or touching collision terrain in %d frames, first: %s" % [_bad.size(),
			str(_bad.slice(0, 3))]).is_empty()


## 드라이버의 화면 이탈 감시(매 물리 프레임) + 이 suite의 기록(카메라 자리·높이각 포함)
func _assert_head_on_screen() -> void:
	assert_array(_off).override_failure_message("head off screen in %d checked frames, first: %s" % [_off.size(),
			str(_off.slice(0, 3))]).is_empty()
	assert_array(_d.offscreen_frames).override_failure_message("head off screen in %d frames, first: %s" % [_d.offscreen_frames.size(),
			str(_d.offscreen_frames.slice(0, 3))]).is_empty()


func _watch(frames: int, label: String) -> void:
	for i: int in range(frames):
		await _d.physics(1)
		_check_camera(label)


## ① MAN-P2-03 #4: 집 뒤(북쪽)에서 북쪽을 보고 선다 → 카메라 = 남쪽(집 쪽). 벽에서 0.3·0.6·1.0 m
func test_standing_behind_the_house_keeps_the_camera_out_of_the_wall() -> void:
	var p: PlayerController = _d.player()
	for gap: float in [HOUSE_GAP, 0.6, 1.0]:
		p.place_at(Vector3(9.0, 0.0, ExploreTestHub.HOUSE_MIN.z - PlayerTuning.BODY_RADIUS - gap), Vector3.FORWARD)
		await _watch(40, "behind_house_gap_%.1f" % gap)
		assert_bool(_d.camera().is_target_on_screen(p.global_position + Vector3.UP * PlayerTuning.BODY_HEIGHT)).is_true()
	_assert_clear()
	_assert_head_on_screen()


## ② 집 벽을 0.15 m 떨어져 따라 한 바퀴 — 걷기·달리기(카메라 입력 없음: 자동 따라가기·정렬만)
func test_walking_round_the_house_walls_keeps_the_camera_out_of_the_house() -> void:
	var p: PlayerController = _d.player()
	var off: float = PlayerTuning.BODY_RADIUS + 0.15
	var a: Vector3 = ExploreTestHub.HOUSE_MIN
	var b: Vector3 = ExploreTestHub.HOUSE_MAX
	var corners: Array[Vector3] = [Vector3(b.x + off, 0.0, b.z + off), Vector3(b.x + off, 0.0, a.z - off), Vector3(a.x - off, 0.0, a.z - off),
			Vector3(a.x - off, 0.0, b.z + off)]
	for run: bool in [false, true]:
		p.place_at(Vector3(a.x - 2.0, 0.0, b.z + off), Vector3.RIGHT)
		await _d.physics(5)
		for c: Vector3 in corners:
			for i: int in range(500):
				var d := Vector3(c.x - p.global_position.x, 0.0, c.z - p.global_position.z)
				if d.length() < 0.3:
					break
				_d.steer(d, run)
				await _d.physics(1)
				_check_camera("round_house_run_%s" % str(run))
		_d.stop_moving()
	_assert_clear()


## ③ 문(집 서쪽 면)에 등을 대고 서기 → R로 한 바퀴 남짓 → Q로 되돌기. 전망대 남쪽 벽에 등을 대고도 같은 것
func test_orbiting_with_back_to_a_wall_keeps_the_camera_out_of_it() -> void:
	var p: PlayerController = _d.player()
	var spots: Array[Dictionary] = [
		{"label": "door", "at": Vector3(ExploreTestHub.HOUSE_MIN.x - PlayerTuning.BODY_RADIUS - 0.02, 0.0, -3.5), "face": Vector3.LEFT},
		{"label": "deck", "at": Vector3(-8.0, 0.0, ExploreTestHub.DECK_MAX.z + PlayerTuning.BODY_RADIUS + 0.02), "face": Vector3.BACK},
	]
	for s: Dictionary in spots:
		p.place_at(s["at"], s["face"])        # 등 뒤 = 벽 → 카메라가 벽 쪽에서 시작
		await _watch(20, "%s_snap" % s["label"])
		_d.key(&"camera_orbit_right", true)
		await _watch(240, "%s_R" % s["label"])
		_d.key(&"camera_orbit_right", false)
		_d.key(&"camera_orbit_left", true)
		await _watch(240, "%s_Q" % s["label"])
		_d.key(&"camera_orbit_left", false)
		await _watch(30, "%s_settle" % s["label"])
		assert_float(p.global_position.distance_to(s["at"])).is_less(0.1)    # 돌리는 동안 보코는 그대로
	_assert_clear()
	_assert_head_on_screen()


## A-03: 벽에 등을 댄 채(카메라가 당겨진 상태) 점프 — 머리가 화면 위로 나가지 않는다(집·전망대·좁은 틈)
func test_jumping_with_a_pulled_in_camera_keeps_the_head_on_screen() -> void:
	var p: PlayerController = _d.player()
	var spots: Array[Dictionary] = [
		{"at": Vector3(ExploreTestHub.HOUSE_MIN.x - PlayerTuning.BODY_RADIUS - 0.02, 0.0, -3.5), "face": Vector3.LEFT},
		{"at": Vector3(9.0, 0.0, ExploreTestHub.HOUSE_MIN.z - PlayerTuning.BODY_RADIUS - HOUSE_GAP), "face": Vector3.FORWARD},
		{"at": Vector3(-8.0, 0.0, ExploreTestHub.DECK_MAX.z + PlayerTuning.BODY_RADIUS + 0.02), "face": Vector3.BACK},
		{"at": Vector3((ExploreTestHub.GAP_X.x + ExploreTestHub.GAP_X.y) * 0.5, 0.0, ExploreTestHub.GAP_Z.y - 0.4), "face": Vector3.BACK},
	]
	for s: Dictionary in spots:
		p.place_at(s["at"], s["face"])
		await _d.physics(20)
		for k: int in range(2):
			_d.reset_watch("jump_%s_%d" % [str(s["at"]), k])
			await _d.tap(&"jump")
			await _watch(50, "jump")
	assert_int(p.jumps).is_equal(spots.size() * 2)
	_assert_head_on_screen()
	_assert_clear()
