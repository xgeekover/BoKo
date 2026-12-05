extends GdUnitTestSuite
## 시험 허브 경계 — 집 꾸밈·울타리(Phase 2 수정 라운드 2 F-4·F-5 회귀, 계획 ID 없음). 정본 GAME_DESIGN §4.1.2 v0.4.1 "충돌" 행(Queen D-053):
##   · 충돌 모양은 보이는 모양을 덮는다 — **집 문·창 장식처럼 벽에서 튀어나온 꾸밈**도(꾸밈을 벽면에 붙이거나 충돌로 덮음). 자동 대리 점검 D-VIS-1:
##     장식이 벽면 밖 0.08 m인데 충돌이 없어 벽을 미는 보코 캡슐이 장식과 약 6 cm 겹쳤다(검출 = 캡슐을 3 cm 줄인 모양 ↔ 장식 삼각형).
##   · **울타리는 넘을 수 없는 경계** — 점프 최고 높이(1.1 m)보다 높게, 보이지 않는 충돌로 울타리 위 2.0 m 이상까지 막는다(13행: 1.0 m 울타리를
##     점프로 넘었다). 울타리 앞 점프는 막히고 보코는 섬 안에 남는다. 보이지 않는 막이 카메라를 당기지는 않는다(카메라 팔 쓸기는 보지 않음).
## **실물**: 시험 허브 씬·PlayerController·CameraController·InputManager·InputMap(W·Shift·Space 실제 키 이벤트 — explore_driver).
## **대역**: FakeRig(플레이어·NPC 리그).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const PROBE_LAYER: int = 20               # 시험이 장식 삼각형을 올려 두는 층(플레이어·카메라 마스크 밖)
const TOL: float = 0.03                    # 자동 점검 vm_house와 같은 여유(캡슐 반지름·높이를 이만큼 줄임)

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)


func after_test() -> void:
	await _d.close()
	_d = null


func _trim() -> MeshInstance3D:
	return _d.hub.get_content().get_node(^"Terrain/Decor/HouseTrim") as MeshInstance3D


# ------------------------------------------------------------------------------------------------ F-4 집 꾸밈
## 지붕 아래(벽 높이 안) 꾸밈 꼭짓점이 집 벽 충돌 상자 밖으로 TRIM_RELIEF 넘게 나오지 않는다
func test_house_trim_stays_on_the_wall_face() -> void:
	var mi: MeshInstance3D = _trim()
	var a: Vector3 = ExploreTestHub.HOUSE_MIN
	var b: Vector3 = ExploreTestHub.HOUSE_MAX
	var worst: float = 0.0
	var n: int = 0
	for v: Vector3 in mi.mesh.get_faces():
		var w: Vector3 = mi.global_transform * v
		if w.y >= b.y - 0.01:
			continue                               # 지붕·굴뚝(벽 위 — 지붕 충돌 껍질이 덮는다)
		n += 1
		var out_x: float = maxf(a.x - w.x, w.x - b.x)
		var out_z: float = maxf(a.z - w.z, w.z - b.z)
		worst = maxf(worst, maxf(out_x, out_z))
	assert_int(n).is_greater(0)
	var relief: float = _relief()
	assert_float(relief).is_less(TOL)
	assert_float(worst).override_failure_message("house trim sticks out %.3f m past the wall collision" % worst) \
			.is_less_equal(relief + 1e-4)


## ExploreTestHub.TRIM_RELIEF(문·창 꾸밈이 벽면 밖으로 나온 두께) — 상수가 없던 판(고치기 전)에서도 이 시험이 실패로 돌도록 상수 표로 읽는다
func _relief() -> float:
	var consts: Dictionary = (load("res://presentation/explore/test_hub/explore_test_hub.gd") as Script).get_script_constant_map()
	return float(consts.get("TRIM_RELIEF", 0.08))


## 문(서쪽 면)·창(남쪽 면) 쪽 벽을 걷기·달리기로 밀고 점프 — 매 물리 프레임 3 cm 줄인 캡슐이 꾸밈 삼각형과 겹치지 않는다(자동 점검 vm_house와 같은 판정)
func test_pushing_the_door_and_windows_never_overlaps_the_trim() -> void:
	var mi: MeshInstance3D = _trim()
	var body := StaticBody3D.new()
	body.collision_layer = 1 << (PROBE_LAYER - 1)
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	var faces := PackedVector3Array()
	for v: Vector3 in mi.mesh.get_faces():
		faces.append(mi.global_transform * v)
	shape.set_faces(faces)
	cs.shape = shape
	body.add_child(cs)
	_d.hub.add_child(body)
	await _d.physics(2)
	var p: PlayerController = _d.player()
	var cap_node := p.get_node(^"Body") as CollisionShape3D
	var cap := cap_node.shape as CapsuleShape3D
	var small := CapsuleShape3D.new()
	small.radius = cap.radius - TOL
	small.height = maxf(cap.height - 2.0 * TOL, 2.0 * small.radius)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = small
	q.collision_mask = 1 << (PROBE_LAYER - 1)
	var space: PhysicsDirectSpaceState3D = _d.hub.get_world_3d().direct_space_state
	var a: Vector3 = ExploreTestHub.HOUSE_MIN
	var b: Vector3 = ExploreTestHub.HOUSE_MAX
	var cz: float = (a.z + b.z) * 0.5
	var w: float = b.x - a.x
	var pushes: Array[Dictionary] = [
		{"at": Vector3(a.x - 1.5, 0.0, cz), "dir": Vector3.RIGHT},                     # 문
		{"at": Vector3(a.x - 1.5, 0.0, cz + 0.4), "dir": Vector3.RIGHT},
		{"at": Vector3(a.x + w * 0.28, 0.0, b.z + 1.5), "dir": Vector3.FORWARD},       # 창 1
		{"at": Vector3(b.x - w * 0.28, 0.0, b.z + 1.5), "dir": Vector3.FORWARD},       # 창 2
	]
	var hits: Array[String] = []
	var frames: int = 0
	for s: Dictionary in pushes:
		for run: bool in [false, true]:
			p.place_at(s["at"], s["dir"])
			await _d.physics(3)
			for i: int in range(150):
				_d.steer(s["dir"], run)
				if i == 60 or i == 110:
					_d.key(&"jump", true)
				elif i == 64 or i == 114:
					_d.key(&"jump", false)
				await _d.physics(1)
				frames += 1
				q.transform = cap_node.global_transform
				if not space.intersect_shape(q, 1).is_empty():
					hits.append("%s run=%s @%s" % [str(s["at"]), str(run), str(p.global_position)])
			_d.stop_moving()
	assert_int(frames).is_equal(pushes.size() * 2 * 150)
	assert_array(hits).override_failure_message("shrunk capsule overlapped the house trim in %d frames, first: %s" % [hits.size(),
			str(hits.slice(0, 3))]).is_empty()


# ------------------------------------------------------------------------------------------------ F-5 울타리
## 보이지 않는 막: 울타리 줄마다 하나, 울타리 길이를 덮고(끝 너머까지), 땅에서 울타리 위 2.0 m 넘게. 보코는 막히고 카메라 팔 쓸기·시선 검사는 보지 않는 층
func test_invisible_fence_blocker_covers_the_fence_two_metres_above() -> void:
	var terrain: Node = _d.hub.get_content().get_node(^"Terrain")
	var p: PlayerController = _d.player()
	for side: String in ["North", "East"]:
		var blocker := terrain.get_node_or_null(NodePath("FenceBlocker" + side)) as StaticBody3D
		assert_object(blocker).override_failure_message("FenceBlocker%s missing" % side).is_not_null()
		if blocker == null:
			continue
		var box := (blocker.get_child(0) as CollisionShape3D).shape as BoxShape3D
		var top: float = blocker.global_position.y + box.size.y * 0.5
		var bottom: float = blocker.global_position.y - box.size.y * 0.5
		assert_float(top).is_greater_equal(ExploreTestHub.FENCE_HEIGHT + 2.0)
		assert_float(bottom).is_less_equal(0.0)
		var length: float = box.size.x if side == "North" else box.size.z
		assert_float(length).is_greater_equal(ExploreTestHub.ISLAND_HALF * 2.0)
		assert_int(blocker.collision_layer & p.collision_mask).is_not_equal(0)          # 보코는 막힌다
		assert_int(blocker.collision_layer & PlayerTuning.bit(PlayerTuning.LAYER_WORLD)).is_equal(0)   # 카메라 팔(LAYER_WORLD)은 보지 않는다
		assert_int(blocker.get_child_count()).is_equal(1)                                # 보이는 메시 없음


## 북쪽·동쪽 울타리 앞에서 걷기·달리기로 다가가 0.6·0.9 m 앞에서 점프(자동 점검 13행과 같은 동작) — 넘지 못하고 섬 안에 남는다
func test_jumping_at_the_fence_never_crosses_it() -> void:
	var p: PlayerController = _d.player()
	var half: float = ExploreTestHub.ISLAND_HALF
	var face: float = half - ExploreTestHub.FENCE_THICKNESS
	var crossed: Array[String] = []
	var top_y: float = 0.0
	for north: bool in [true, false]:
		for along: float in [-6.0, 3.0, 12.0]:
			for run: bool in [false, true]:
				var back: float = 5.0 if run else 3.0
				var dir: Vector3 = Vector3.FORWARD if north else Vector3.RIGHT
				var start: Vector3 = Vector3(along, 0.0, -(face - back)) if north else Vector3(face - back, 0.0, along)
				p.place_at(start, dir)
				await _d.physics(3)
				var lead: float = 0.9 if run else 0.6
				var jumped: bool = false
				var rec0: int = p.recoveries
				for i: int in range(150):
					_d.steer(dir, run)
					var into: float = -p.global_position.z if north else p.global_position.x
					if not jumped and into >= face - PlayerTuning.BODY_RADIUS - lead:
						_d.key(&"jump", true)
						jumped = true
					elif jumped and i % 8 == 0:
						_d.key(&"jump", false)
					await _d.physics(1)
					top_y = maxf(top_y, p.global_position.y)
					var beyond: bool = (p.global_position.z < -half) if north else (p.global_position.x > half)
					if beyond or p.recoveries > rec0 or p.is_recovering():
						crossed.append("%s along=%.0f run=%s @%s" % ["north" if north else "east", along, str(run), str(p.global_position)])
						break
				_d.key(&"jump", false)
				_d.stop_moving()
				assert_bool(jumped).is_true()
	assert_float(top_y).is_greater(0.9)                 # 정말 뛰었다(발 높이 — 점프 최고 1.1 m)
	assert_array(crossed).override_failure_message("jumped over the fence: %s" % str(crossed)).is_empty()


## 울타리에 등을 대고 서면(카메라 = 울타리 너머) 보이지 않는 막이 카메라 팔을 막지 않는다 — 1.0 m 울타리만 보고 그대로 7 m · 35°
func test_fence_blocker_does_not_pull_the_camera() -> void:
	var p: PlayerController = _d.player()
	var face: float = ExploreTestHub.ISLAND_HALF - ExploreTestHub.FENCE_THICKNESS
	p.place_at(Vector3(-2.0, 0.0, -(face - 1.2)), Vector3.BACK)   # 울타리 1.2 m 앞에서 남쪽을 본다 → 카메라는 북쪽(울타리 너머 — 1.0 m 울타리 위로 열림)
	await _d.physics(30)
	assert_float(_d.camera().get_distance()).is_equal_approx(CameraTuning.FOLLOW_DISTANCE, 0.05)
	assert_float(rad_to_deg(_d.camera().get_pitch())).is_equal_approx(CameraTuning.PITCH_DEG, 0.5)
