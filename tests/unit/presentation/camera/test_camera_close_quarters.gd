extends GdUnitTestSuite
## 시험 허브 안 탐험 카메라 — **좁은 곳에서 정본 ①②④**(Phase 2 수정 라운드 2 F-1·F-2·F-3 회귀, 계획 ID 없음). 자동 대리 점검(P2-AUTO)이
## 찾은 결함을 그 자리·그 동작으로 다시 돈다: D-CAM-1(벽·좁은 틈·나무 옆에서 카메라가 보코 가슴에 0.19~0.9 m) · D-CAM-2(당겨진 카메라 쪽으로
## 걷거나 점프하면 발이 화면 아래로) · D-CAM-3(높이각을 감쇠 없이 올려 한 틱 6~54°). 기대 = GAME_DESIGN §4.1.3 v0.4.1(Queen D-053):
##   ② 카메라 ↔ 보코 가슴(발 + 0.6 m) ≥ 1.0 m · ① 발 0.1·가슴 0.6·머리 1.2 m가 화면 안, 여백 화면 높이 2 % · ④ 카메라 방향 한 틱 ≤ 6° ·
##   그리고 최우선 — 카메라는 충돌 지형 안 0. 낙하 복귀 중(카메라 hold)과 자리 옮김(place_at → 카메라 snap) 직후 틱은 판정에서 뺀다(정본 그대로).
## 매 물리 프레임 모두 잰다. 같은 판정은 자동 대리 점검(`tools/development/auto_playcheck`)이 창 모드 10분 봇으로 다시 확인한다.
## **실물**: 시험 허브 씬·PlayerController·CameraController·InputManager·InputMap(W·Space·Q·R 실제 키 이벤트 / 방향 = 액션 세기 — explore_driver).
## **대역**: FakeRig(플레이어·NPC 리그). headless 물리(뷰포트 크기는 headless 창 — 화면 판정은 투영 비율이라 창 크기와 무관).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const CHEST: float = 0.6
const BODY_POINTS: Array[float] = [0.1, 0.6, 1.2]
const MIN_CHEST_DISTANCE: float = 1.0      # 정본 ②
const SCREEN_MARGIN: float = 0.02          # 정본 ① 화면 높이 비율
const MAX_STEP_DEG: float = 6.0            # 정본 ④
const NEAR_CLEARANCE: float = 0.1          # 카메라 near 평면(자동 점검 cn과 같은 구)
const SNAP_SKIP_FRAMES: int = 2            # place_at(카메라 snap) 뒤 판정에서 빼는 틱

var _d: Driver = null
var _close: Array[String] = []
var _off: Array[String] = []
var _snaps: Array[String] = []
var _inside: Array[String] = []
var _prev_fwd: Vector3 = Vector3.ZERO
var _prev_where: String = ""
var _skip: int = 0
var _frames: int = 0
var _min_dist: float = INF
var _max_step: float = 0.0
var _rng := RandomNumberGenerator.new()


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)
	_close.clear()
	_off.clear()
	_snaps.clear()
	_inside.clear()
	_frames = 0
	_min_dist = INF
	_max_step = 0.0


func after_test() -> void:
	await _d.close()
	_d = null


# ------------------------------------------------------------------------------------------------ 판정
func _place(at: Vector3, face: Vector3) -> void:
	_d.release_all()
	_d.player().place_at(_free_spot(at), face)
	_skip = SNAP_SKIP_FRAMES
	_prev_fwd = Vector3.ZERO


## at에서 가장 가까운, 보코 캡슐이 아무 충돌체와도 겹치지 않는 자리(자동 점검 봇은 걸어서 가니 겹친 자리에 서지 않는다 — 시험도 같게)
func _free_spot(at: Vector3) -> Vector3:
	var space: PhysicsDirectSpaceState3D = _d.hub.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = PlayerTuning.BODY_RADIUS + 0.05
	cap.height = PlayerTuning.BODY_HEIGHT - PlayerTuning.STEP_HEIGHT + 0.1
	q.shape = cap
	q.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD) | PlayerTuning.bit(PlayerTuning.LAYER_NPC)
	q.exclude = [_d.player().get_rid()]
	for r: float in [0.0, 0.25, 0.5, 0.75, 1.0, 1.25, 1.5]:
		for k: int in range(12 if r > 0.0 else 1):
			var p: Vector3 = at + Vector3(cos(TAU * k / 12.0), 0.0, sin(TAU * k / 12.0)) * r
			q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * (PlayerTuning.STEP_HEIGHT + cap.height * 0.5))
			if space.intersect_shape(q, 1).is_empty():
				return p
	return at


func _frame(label: String) -> void:
	await _d.physics(1)
	_check(label)


func _check(label: String) -> void:
	var p: PlayerController = _d.player()
	var cc: CameraController = _d.camera()
	var cam: Camera3D = cc.get_camera()
	var fwd: Vector3 = -cam.global_basis.z
	if p.is_recovering() or cc.is_holding() or _skip > 0:
		_skip = maxi(_skip - 1, 0)
		_prev_fwd = Vector3.ZERO
		return
	_frames += 1
	var feet: Vector3 = p.global_position
	var c: Vector3 = cam.global_position
	var where: String = "%s feet=(%.2f,%.2f,%.2f) pitch=%.0f yaw=%.0f arm=%.2f forced=%s" % [label, feet.x, feet.y, feet.z,
			rad_to_deg(cc.get_pitch()), rad_to_deg(cc.get_view_yaw()), cc.get_distance(), str(cc.get(&"forced_pitch_count"))]
	var dist: float = c.distance_to(feet + Vector3.UP * CHEST)
	_min_dist = minf(_min_dist, dist)
	if dist < MIN_CHEST_DISTANCE:
		_close.append("%s chest=%.2f" % [where, dist])
	var size: Vector2 = cam.get_viewport().get_visible_rect().size
	var worst: float = INF
	for h: float in BODY_POINTS:
		var pt: Vector3 = feet + Vector3.UP * h
		if cam.is_position_behind(pt):
			worst = -1.0
			break
		var s: Vector2 = cam.unproject_position(pt)
		worst = minf(worst, minf(minf(s.x, size.x - s.x), minf(s.y, size.y - s.y)) / maxf(size.y, 1.0))
	if worst < SCREEN_MARGIN:
		_off.append("%s edge=%.3f" % [where, worst])
	if _prev_fwd != Vector3.ZERO:
		var step: float = rad_to_deg(_prev_fwd.angle_to(fwd))
		_max_step = maxf(_max_step, step)
		if step > MAX_STEP_DEG:
			_snaps.append("%s step=%.1f (prev: %s)" % [where, step, _prev_where])
	_prev_fwd = fwd
	_prev_where = where
	var space: PhysicsDirectSpaceState3D = _d.hub.get_world_3d().direct_space_state
	var mask: int = PlayerTuning.bit(PlayerTuning.LAYER_WORLD) | PlayerTuning.bit(PlayerTuning.LAYER_NPC)
	var pq := PhysicsPointQueryParameters3D.new()
	pq.position = c
	pq.collision_mask = mask
	var sq := PhysicsShapeQueryParameters3D.new()
	var sph := SphereShape3D.new()
	sph.radius = NEAR_CLEARANCE
	sq.shape = sph
	sq.transform = Transform3D(Basis.IDENTITY, c)
	sq.collision_mask = mask
	sq.exclude = [p.get_rid()]
	if not space.intersect_point(pq, 1).is_empty() or not space.intersect_shape(sq, 1).is_empty():
		_inside.append(where)


func _assert_canon() -> void:
	# forced_pitch_count = 진단 값(없던 판 — 고치기 전 코드 — 에서도 이 시험이 실패로 돌도록 이름으로 읽는다)
	var summary: String = "frames=%d min_chest=%.2f max_step=%.1f forced_raises=%s" % [_frames, _min_dist, _max_step,
			str(_d.camera().get(&"forced_pitch_count"))]
	assert_int(_frames).is_greater(0)
	assert_array(_inside).override_failure_message("camera in collision terrain in %d frames (%s), first: %s" % [_inside.size(), summary,
			str(_inside.slice(0, 3))]).is_empty()
	assert_array(_close).override_failure_message("camera closer than %.1f m to the chest in %d frames (%s), first: %s" % [MIN_CHEST_DISTANCE,
			_close.size(), summary, str(_close.slice(0, 3))]).is_empty()
	assert_array(_off).override_failure_message("body point off screen / inside the %.0f %% margin in %d frames (%s), first: %s" % [
			SCREEN_MARGIN * 100.0, _off.size(), summary, str(_off.slice(0, 3))]).is_empty()
	assert_array(_snaps).override_failure_message("camera turned more than %.0f deg in one tick in %d frames (%s), first: %s" % [MAX_STEP_DEG,
			_snaps.size(), summary, str(_snaps.slice(0, 3))]).is_empty()


# ------------------------------------------------------------------------------------------------ 동작
func _hold_dir(dir: Vector3, frames: int, run: bool, label: String) -> void:
	for i: int in range(frames):
		_d.steer(dir, run)
		await _frame(label)
	_d.stop_moving()


func _jump(label: String, after: int = 40) -> void:
	_d.key(&"jump", true)
	for i: int in range(4):
		await _frame(label)
	_d.key(&"jump", false)
	for i: int in range(after):
		await _frame(label)


func _orbit(action: StringName, frames: int, label: String) -> void:
	_d.key(action, true)
	for i: int in range(frames):
		await _frame(label)
	_d.key(action, false)
	for i: int in range(20):
		await _frame(label)


## 자동 점검 봇의 "비비기"를 줄인 것(씨앗 고정): 대상 쪽으로 밀기(±60°·가끔 달리기) · 점프 · 옆·뒤로 · Q/R · 멈춤
func _rub(center: Vector3, push_to: Vector3, seconds: float, label: String) -> void:
	var end_frame: int = _d.frames_run + roundi(seconds * 60.0)
	while _d.frames_run < end_frame:
		var a: float = _rng.randf()
		var n: int = _rng.randi_range(12, 60)
		var to_push: Vector3 = push_to - _d.player().global_position
		if a < 0.45:
			await _hold_dir(Vector3(to_push.x, 0.0, to_push.z).rotated(Vector3.UP, deg_to_rad(_rng.randf_range(-60.0, 60.0))), n,
					_rng.randf() < 0.3, label)
		elif a < 0.6:
			var ang: float = _rng.randf_range(-PI, PI)
			await _hold_dir(Vector3(sin(ang), 0.0, cos(ang)), n, _rng.randf() < 0.3, label)
		elif a < 0.75:
			_d.steer(Vector3(to_push.x, 0.0, to_push.z), false)
			await _jump(label, n)
			_d.stop_moving()
		elif a < 0.88:
			await _orbit(&"camera_orbit_left" if _rng.randf() < 0.5 else &"camera_orbit_right", n, label)
		else:
			for i: int in range(n):
				await _frame(label)
		var back: Vector3 = center - _d.player().global_position
		if Vector2(back.x, back.z).length() > 3.0:          # 너무 멀어지면 자리로 걸어 돌아온다
			for i: int in range(120):
				var b: Vector3 = center - _d.player().global_position
				if Vector2(b.x, b.z).length() < 0.6:
					break
				_d.steer(b, false)
				await _frame(label)
			_d.stop_moving()


# ------------------------------------------------------------------------------------------------ 결함 그 자리
## D-CAM-1 ①(씨앗 33 틱 7488): 좁은 틈 안에서 카메라가 틈과 어긋난 채 남쪽 출구로 걸어 나가기 · 틈 안에서 Q/R · 점프
func test_narrow_gap_exit_keeps_the_camera_off_the_chest() -> void:
	var gx: float = (ExploreTestHub.GAP_X.x + ExploreTestHub.GAP_X.y) * 0.5
	for k: int in range(2):
		_place(Vector3(gx, 0.0, ExploreTestHub.GAP_Z.x - 1.2), Vector3.BACK)
		await _hold_dir(Vector3.BACK, 30, false, "gap_enter_%d" % k)
		await _orbit(&"camera_orbit_left" if k == 0 else &"camera_orbit_right", 18, "gap_orbit_%d" % k)
		await _hold_dir(Vector3.BACK, 60, k == 1, "gap_exit_%d" % k)
		await _hold_dir(Vector3.FORWARD, 50, false, "gap_back_%d" % k)
		await _jump("gap_jump_%d" % k)
		await _orbit(&"camera_orbit_right", 40, "gap_turn_%d" % k)
		await _hold_dir(Vector3(0.3, 0.0, 1.0), 70, false, "gap_diag_%d" % k)
	assert_float(absf(_d.player().global_position.x - gx)).is_less(3.0)
	_assert_canon()


## D-CAM-1 ③ · D-CAM-2(씨앗 22 틱 5893~5920): 집 북쪽 벽에 등을 대고(카메라 = 벽 쪽) 점프 — 처마 밑 · 벽 쪽으로 걸으며 점프
func test_back_to_the_house_wall_jumping_keeps_body_on_screen_and_chest_clear() -> void:
	var z: float = ExploreTestHub.HOUSE_MIN.z - PlayerTuning.BODY_RADIUS - 0.03
	for x: float in [8.2, 6.4, 11.6]:
		_place(Vector3(x, 0.0, z), Vector3.FORWARD)          # 북쪽을 본다 → 카메라는 남쪽(집 쪽)
		for i: int in range(30):
			await _frame("wall_settle_%.1f" % x)
		await _jump("wall_jump_%.1f" % x)
		await _jump("wall_jump2_%.1f" % x)
		await _hold_dir(Vector3.FORWARD, 40, false, "wall_away_%.1f" % x)
		_d.steer(Vector3.BACK, false)
		await _jump("wall_toward_jump_%.1f" % x, 50)          # 카메라(벽) 쪽으로 걸으며 점프
		_d.stop_moving()
		await _hold_dir(Vector3.RIGHT, 45, true, "wall_along_%.1f" % x)
	_assert_canon()


## D-CAM-1 ②(대본 틱 43522): 나무5 북동쪽에서 나무를 밀며 점프 · 나무 둘레 비비기
func test_pushing_a_tree_and_jumping_keeps_the_camera_off_the_chest() -> void:
	var t: Array = ExploreTestHub.TREES[4]
	var tp := Vector3(float(t[2]), 0.0, float(t[3]))
	_rng.seed = 5
	for k: int in range(3):
		var dir: Vector3 = Vector3(1.0, 0.0, -1.0).normalized().rotated(Vector3.UP, deg_to_rad(40.0 * k))
		_place(tp + dir * 1.6, -dir)
		_d.steer(-dir, false)
		for i: int in range(30):
			await _frame("tree5_push_%d" % k)
		await _jump("tree5_jump_%d" % k)
		await _jump("tree5_jump2_%d" % k)
		_d.stop_moving()
	await _rub(tp + Vector3(1.4, 0.0, -0.6), tp, 8.0, "tree5_rub")
	_assert_canon()


## D-CAM-2(대본 02-1 FenceNorth1): 울타리 쪽으로 달리다 비스듬히 · 울타리 앞에서 뒤돌아 걷기(카메라 쪽)
func test_running_at_the_fence_and_turning_back_keeps_feet_on_screen() -> void:
	var face: float = ExploreTestHub.ISLAND_HALF - ExploreTestHub.FENCE_THICKNESS
	for x: float in [-14.0, -8.0, 2.0]:
		_place(Vector3(x, 0.0, -(face - 1.6)), Vector3.FORWARD)
		await _hold_dir(Vector3.FORWARD, 60, true, "fence_run_%.0f" % x)
		await _hold_dir(Vector3(-1.0, 0.0, -1.0), 60, false, "fence_oblique_%.0f" % x)
		await _hold_dir(Vector3.BACK, 50, false, "fence_back_%.0f" % x)
		await _jump("fence_jump_%.0f" % x)
	_assert_canon()


## 자동 점검 봇이 문제를 낸 자리 — 집 모서리 4 · 좁은 틈 두 입구 · 나무 쌍 · 섬 북서·남동 구석에서 비비기(씨앗 고정)
func test_rubbing_tight_spots_keeps_the_canon_camera_rules() -> void:
	var a: Vector3 = ExploreTestHub.HOUSE_MIN
	var b: Vector3 = ExploreTestHub.HOUSE_MAX
	var gx: float = (ExploreTestHub.GAP_X.x + ExploreTestHub.GAP_X.y) * 0.5
	var gz: float = (ExploreTestHub.GAP_Z.x + ExploreTestHub.GAP_Z.y) * 0.5
	var spots: Array[Array] = [
		[Vector3(a.x - 0.9, 0.0, a.z - 0.9), Vector3(a.x, 0.0, a.z)], [Vector3(b.x + 0.9, 0.0, a.z - 0.9), Vector3(b.x, 0.0, a.z)],
		[Vector3(a.x - 0.9, 0.0, b.z + 0.9), Vector3(a.x, 0.0, b.z)], [Vector3(b.x + 0.9, 0.0, b.z + 0.9), Vector3(b.x, 0.0, b.z)],
		[Vector3(gx, 0.0, ExploreTestHub.GAP_Z.x - 1.4), Vector3(gx, 0.0, gz)], [Vector3(gx, 0.0, ExploreTestHub.GAP_Z.y + 1.4), Vector3(gx, 0.0, gz)],
		[Vector3(-16.5, 0.0, -17.5), Vector3(-17.5, 0.0, -17.0)], [Vector3(-17.5, 0.0, -6.75), Vector3(-17.8, 0.0, -8.5)],
		[Vector3(17.1, 0.0, -6.0), Vector3(16.8, 0.0, -8.0)], [Vector3(-18.2, 0.0, -18.6), Vector3(-21.0, 0.0, -21.0)],
		[Vector3(18.6, 0.0, 18.2), Vector3(21.0, 0.0, 21.0)],
	]
	for i: int in range(spots.size()):
		_rng.seed = 100 + i
		var s: Array = spots[i]
		_place(s[0], (s[1] as Vector3) - (s[0] as Vector3))
		await _rub(s[0], s[1], 5.0, "rub_%d" % i)
	_assert_canon()
