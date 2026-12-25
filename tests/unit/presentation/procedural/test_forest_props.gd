extends GdUnitTestSuite
## (P5-WB — 계획 ID 없음) 숲 월드 상징 소품 생성기 LowPolyForest(GAME_DESIGN §9.8 Core 0.2.0 자산 키 표 "신비의 숲섬 상징 소품 8") 단위 시험:
## 자산 키 표 ↔ 생성기 ↔ 분류 ↔ 예산 행 ↔ 모양 수 ↔ 크기 인수(§9.8 표 그대로) · 디자인 목표 삼각형(모든 모양 · 크기 최소/기본/최대) · 결정성(표 밖 모양
## 번호 = 0, 모양끼리 다름) · 플랫 셰이딩 · 원점(바닥 가운데) · 등불 상태 쌍이 모양으로도 다름(§9.3 5) · 충돌 모양(실물 배치기 HubProps — §9.8 collide
## 칸: 버섯 = 밑동 원기둥, 거북 바위·덩굴 아치 = 삼각형 그대로, 그 밖 = 볼록 껍질) · 실제 물리로: 갓 밑을 걷는다 · 안개는 넘지 못한다 · 거북 바위에
## 올라선다 · 아치를 지나간다 · 월드 팔레트 역할색 + 고정 보조색. 검사 상한(PB-T01)은 test_procedural_mesh_budgets가 본다. 실물만(대역 없음).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const BUDGETS_FILE: String = "res://tests/performance/budgets.json"
## GAME_DESIGN §9.8 표 그대로: 키 → [분류, 예산 행, 모양 수, collide 권장, 충돌 모양("" = 충돌 없음), 크기 뜻("" = 크기 인수 없음)]
const SPEC: Dictionary = {
	"core.mesh.forest_mushroom_giant": ["prop", "hub_tree", 3, true, "cylinder", "height"],
	"core.mesh.forest_mushroom_cluster": ["prop", "hub_rock", 3, false, "", ""],
	"core.mesh.forest_firefly_lantern": ["prop", "hub_rock", 2, false, "", ""],
	"core.mesh.forest_fog_bank": ["landmark", "hub_building", 3, true, "hull", "radius"],
	"core.mesh.forest_turtle_rock": ["landmark", "hub_building", 1, true, "trimesh", ""],
	"core.mesh.forest_vine_arch": ["landmark", "hub_building", 1, true, "trimesh", ""],
	"core.mesh.forest_signpost": ["prop", "hub_rock", 1, true, "hull", ""],
	"core.mesh.forest_log": ["prop", "hub_tree", 1, true, "hull", "length"],
}
## §9.8 크기 인수 칸(기본 · 최소 · 최대 m)
const SIZE_SPEC: Dictionary = {&"forest_mushroom_giant": [2.4, 1.2, 5.0], &"forest_fog_bank": [4.0, 2.0, 12.0],
		&"forest_log": [3.0, 1.5, 8.0]}
## 디자인 목표(삼각형 — 검사 상한보다 낮게). 크기 인수 생성기는 최대 크기에서도. (D-193) 명소 세공(돌쌓기 · 창틀 · 기와 …)을 더하며 목표를 다시 잡았다 — 검사 상한(budgets.json)은 그대로
const DESIGN_TARGET: Dictionary = {
	&"forest_mushroom_giant": 250, &"forest_mushroom_cluster": 150, &"forest_firefly_lantern": 145, &"forest_fog_bank": 1200,
	&"forest_turtle_rock": 380, &"forest_vine_arch": 580, &"forest_signpost": 130, &"forest_log": 240,
}
## 숲 월드 theme.palette(GAME_DESIGN §9.2 W3 행)
const W3_THEME: Dictionary = {"sky_top": "#7B6FD6", "sky_bottom": "#F6C6E0", "tile_top": "#5DB88A", "tile_side": "#7A5C8C",
		"accent": "#FFE66D", "fog": "#DCD3F7"}
const COLOR_TOL: float = 0.012

var _table: AssetKeyTable


func before_test() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	_table = AssetKeyTable.from_dict(j.data).value


func test_forest_keys_follow_the_core_020_table() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BUDGETS_FILE))).is_equal(OK)
	var budgets: Dictionary = j.data
	var by_gen: Dictionary = budgets["generators"]
	var lib := ProceduralAssetLibrary.raw()
	var gens: Array[StringName] = []
	for key: String in SPEC.keys():
		var row: Array = SPEC[key]
		assert_bool(_table.has_key(key)).override_failure_message("%s missing in asset_keys.json" % key).is_true()
		assert_str(_table.get_kind(key)).is_equal("mesh")
		var gen: StringName = ProceduralAssetLibrary.generator_of(_table.get_source(key))
		assert_str(String(gen)).override_failure_message(key).is_equal(key.trim_prefix("core.mesh."))
		gens.append(gen)
		assert_bool(lib.has_mesh(gen)).override_failure_message(key).is_true()
		assert_str(String(ProceduralAssetLibrary.category_of(gen))).override_failure_message(key).is_equal(String(row[0]))
		assert_str(String(by_gen.get(String(gen), ""))).override_failure_message("%s budget row" % key).is_equal(String(row[1]))
		assert_bool((budgets["triangles"] as Dictionary).has(String(row[1]))).is_true()
		assert_int(int(LowPolyForest.SHAPE_COUNT.get(gen, 0))).override_failure_message("%s shapes" % key).is_equal(int(row[2]))
		var meaning: String = String(row[5])
		assert_bool(ProceduralAssetLibrary.is_sized(gen)).override_failure_message("%s sized" % key).is_equal(meaning != "")
		if meaning != "":
			var spec: Dictionary = ProceduralAssetLibrary.SIZED[gen]
			var want: Array = SIZE_SPEC[gen]
			assert_str(String(spec["meaning"])).is_equal(meaning)
			assert_float(float(spec["default"])).is_equal_approx(float(want[0]), 0.0001)
			assert_float(float(spec["min"])).is_equal_approx(float(want[1]), 0.0001)
			assert_float(float(spec["max"])).is_equal_approx(float(want[2]), 0.0001)
		# 배치기 충돌 표 = §9.8 충돌 칸(cylinder · trimesh · 그 밖 hull)
		if String(row[4]) != "":
			assert_str(String(HubProps.collision_mode(gen))).override_failure_message("%s collision mode" % key).is_equal(String(row[4]))
	assert_array(LowPolyForest.SHAPE_COUNT.keys()).contains_exactly_in_any_order(gens)
	assert_object(LowPolyForest.build(&"forest_nope", LowPolyPalette.new())).is_null()
	# 충돌 없는 작은 흩뿌림(버섯 무더기)만 품질 밀도 그룹 — 충돌 있는 것은 밀도로 숨기지 않는다
	assert_bool(HubProps.DENSITY_GENERATORS.has(&"forest_mushroom_cluster")).is_true()
	for key2: String in SPEC.keys():
		if bool((SPEC[key2] as Array)[3]):
			assert_bool(HubProps.DENSITY_GENERATORS.has(StringName(key2.trim_prefix("core.mesh.")))).override_failure_message(key2).is_false()


func test_forest_props_meet_design_targets_at_every_shape_and_size() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		var limit: int = int(DESIGN_TARGET[gen])
		for s: float in _sizes(gen):
			for v: int in range(int(LowPolyForest.SHAPE_COUNT[gen])):
				var tris: int = LowPolyMeshBuilder.count_triangles(lib.build_mesh_sized(gen, v, s))
				assert_int(tris).override_failure_message("%s v%d size %.1f = %d > %d" % [gen, v, s, tris, limit]).is_less_equal(limit)
				assert_int(tris).override_failure_message("%s v%d empty" % [gen, v]).is_greater(0)


func test_forest_props_are_deterministic_and_unknown_shapes_draw_shape_0() -> void:
	var lib_a := ProceduralAssetLibrary.raw()
	var lib_b := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		var n: int = int(LowPolyForest.SHAPE_COUNT[gen])
		for s: float in _sizes(gen):
			var shapes: Array[PackedVector3Array] = []
			for v: int in range(n):
				var a: Array = lib_a.build_mesh_sized(gen, v, s).surface_get_arrays(0)
				var b: Array = lib_b.build_mesh_sized(gen, v, s).surface_get_arrays(0)
				assert_bool(a[Mesh.ARRAY_VERTEX] == b[Mesh.ARRAY_VERTEX]).override_failure_message("%s v%d positions" % [gen, v]).is_true()
				assert_bool(a[Mesh.ARRAY_COLOR] == b[Mesh.ARRAY_COLOR]).override_failure_message("%s v%d colours" % [gen, v]).is_true()
				shapes.append(a[Mesh.ARRAY_VERTEX])
			for bad: int in [n, n + 5, -1]:
				var other: PackedVector3Array = lib_b.build_mesh_sized(gen, bad, s).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				assert_bool(other == shapes[0]).override_failure_message("%s shape %d should draw shape 0" % [gen, bad]).is_true()
			for i: int in range(n):
				for k: int in range(i + 1, n):
					assert_bool(shapes[i] == shapes[k]).override_failure_message("%s shapes %d and %d are the same mesh" % [gen, i, k]).is_false()


func test_forest_props_are_flat_shaded_and_stand_on_their_origin() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		for s: float in _sizes(gen):
			for v: int in range(int(LowPolyForest.SHAPE_COUNT[gen])):
				var mesh: ArrayMesh = lib.build_mesh_sized(gen, v, s)
				var arrays: Array = mesh.surface_get_arrays(0)
				var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
				var smooth: int = 0
				for i: int in range(0, nrm.size(), 3):
					if not (nrm[i].is_equal_approx(nrm[i + 1]) and nrm[i].is_equal_approx(nrm[i + 2])):
						smooth += 1
				assert_int(smooth).override_failure_message("%s v%d has %d smooth triangles" % [gen, v, smooth]).is_equal(0)
				var box: AABB = mesh.get_aabb()
				assert_float(box.position.y).override_failure_message("%s v%d s%.1f bottom" % [gen, v, s]).is_equal_approx(0.0, 0.001)
				var foot: AABB = _footprint(pos)
				assert_bool(foot.position.x < 0.0 and foot.end.x > 0.0 and foot.position.z < 0.0 and foot.end.z > 0.0) \
						.override_failure_message("%s v%d footprint %s does not surround the origin" % [gen, v, foot]).is_true()
				var fc: Vector3 = foot.get_center()
				assert_float(absf(fc.x)).override_failure_message("%s v%d footprint centre x %.2f" % [gen, v, fc.x]).is_less_equal(0.1 * foot.size.x)
				assert_float(absf(fc.z)).override_failure_message("%s v%d footprint centre z %.2f" % [gen, v, fc.z]).is_less_equal(0.32 * foot.size.z)


func test_firefly_lantern_states_differ_in_shape_not_only_colour() -> void:
	var p := LowPolyPalette.from_theme(W3_THEME)
	var lib := ProceduralAssetLibrary.raw(p)
	var off: ArrayMesh = lib.build_mesh(&"forest_firefly_lantern", 0)
	var on: ArrayMesh = lib.build_mesh(&"forest_firefly_lantern", 1)
	var jar_top: float = LowPolyForest.LANTERN_JAR_BOTTOM + LowPolyForest.LANTERN_JAR_HEIGHT
	var lid: Color = p.tile_top.darkened(0.12)
	# 꺼짐: 빛 구 없음 · 뚜껑이 병 위(병 축 자리)에 닫혀 있다
	assert_int(_count_colour(off, p.accent, -INF)).is_equal(0)
	assert_int(_count_colour(off, LowPolyForest.FIREFLY, -INF)).is_equal(0)
	var off_lid: AABB = _colour_box(off, lid)
	assert_float(off_lid.position.y).is_greater_equal(jar_top - 0.01)
	assert_float(absf(off_lid.get_center().z - LowPolyForest.LANTERN_HOOK_Z)).is_less(0.03)
	# 켜짐: 병 위로 빛 구(accent)와 반딧불 둘이 떠오르고, 뚜껑은 뒤(+Z)로 젖혀졌다
	assert_float(_max_y_of(on, p.accent)).is_greater(jar_top + 0.1)
	assert_int(_count_colour(on, LowPolyForest.FIREFLY, jar_top)).is_greater(10)
	var on_lid: AABB = _colour_box(on, lid)
	assert_float(on_lid.get_center().z).is_greater(LowPolyForest.LANTERN_HOOK_Z + 0.08)
	# 등불은 기둥 앞(−Z)에 매달린다
	assert_float(LowPolyForest.LANTERN_HOOK_Z).is_less(-0.15)


func test_giant_mushroom_shapes_size_and_walk_under_the_cap() -> void:
	var lib := ProceduralAssetLibrary.raw()
	# 크기 = 키(범위로 자름)
	for h: float in [1.2, 2.4, 3.6, 5.0]:
		for v: int in range(3):
			var box: AABB = lib.build_mesh_sized(&"forest_mushroom_giant", v, h).get_aabb()
			assert_float(box.size.y).override_failure_message("mushroom v%d h%.1f = %.2f" % [v, h, box.size.y]).is_between(h * 0.95, h * 1.06)
	assert_float(lib.build_mesh_sized(&"forest_mushroom_giant", 0, 99.0).get_aabb().size.y).is_between(5.0 * 0.95, 5.0 * 1.06)
	assert_float(lib.build_mesh_sized(&"forest_mushroom_giant", 0, 0.1).get_aabb().size.y).is_between(1.2 * 0.95, 1.2 * 1.06)
	# 모양: 납작한 갓 = 더 넓다 · 기운 갓 = 옆(+X)으로 치우친다
	var round_box: AABB = lib.build_mesh(&"forest_mushroom_giant", 0).get_aabb()
	var flat_box: AABB = lib.build_mesh(&"forest_mushroom_giant", 1).get_aabb()
	var tilt_mesh: ArrayMesh = lib.build_mesh(&"forest_mushroom_giant", 2)
	assert_float(flat_box.size.x).is_greater(round_box.size.x * 1.12)
	# 갓 아랫면(주름): 둥근 갓 = 수평 · 기운 갓 = +X 쪽이 내려가고 −X 쪽이 올라간다
	var gills_round: AABB = _colour_box(lib.build_mesh(&"forest_mushroom_giant", 0), LowPolyForest.MUSHROOM.lightened(0.35))
	assert_float(gills_round.size.y).is_less(0.001)
	var tilt_gill: Color = LowPolyForest.MUSHROOM.darkened(0.06).lightened(0.35)
	var low: Vector3 = _top_of(tilt_mesh, tilt_gill, true)
	var high: Vector3 = _top_of(tilt_mesh, tilt_gill)
	assert_float(low.x).is_greater(0.5)
	assert_float(high.x).is_less(-0.5)
	assert_float(high.y - low.y).is_greater(0.3)
	# 기본 키 이상: 밑동 밖(이끼 깃 바깥)에 있는 모든 꼭짓점은 보코 키 위 — 갓 밑으로 걸어 들어가도 머리가 갓에 박히지 않는다
	for v2: int in range(3):
		for h2: float in [2.4, 5.0]:
			var collar: float = h2 * LowPolyForest.MUSHROOM_STEM_RADIUS * 1.75
			for q: Vector3 in lib.build_mesh_sized(&"forest_mushroom_giant", v2, h2).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if Vector2(q.x, q.z).length() > collar + 0.02:
					assert_float(q.y).override_failure_message("mushroom v%d h%.1f vertex %s under the cap" % [v2, h2, q]) \
							.is_greater(PlayerTuning.BODY_HEIGHT + 0.1)
	# 충돌(실물 배치기): 기본 키 = 밑동만(갓 밑을 걷는다) · 가장 작은 키(갓이 보코보다 낮음) = 갓까지 막는다
	var default_cyl: CylinderShape3D = _place_shape("core.mesh.forest_mushroom_giant", "0") as CylinderShape3D
	assert_object(default_cyl).is_not_null()
	assert_float(default_cyl.radius).is_less_equal(2.4 * LowPolyForest.MUSHROOM_STEM_RADIUS * 1.75 + 0.01)
	assert_float(default_cyl.height).is_equal_approx(HubProps.TREE_COLLIDE_HEIGHT, 0.001)
	var small_cyl: CylinderShape3D = _place_shape("core.mesh.forest_mushroom_giant", "0/1.2") as CylinderShape3D
	assert_float(small_cyl.radius).is_greater_equal(1.2 * 0.42 * 0.98)


func test_fog_bank_is_opaque_fog_that_blocks_its_area() -> void:
	var p := LowPolyPalette.from_theme(W3_THEME)
	var lib := ProceduralAssetLibrary.raw(p)
	for v: int in range(3):
		for r: float in [2.0, 4.0, 12.0]:
			var mesh: ArrayMesh = lib.build_mesh_sized(&"forest_fog_bank", v, r)
			var box: AABB = mesh.get_aabb()
			# 점프한 보코보다 높다 · 발자국이 반지름 원 안
			assert_float(box.end.y).is_greater_equal(PlayerTuning.BODY_HEIGHT + PlayerTuning.JUMP_HEIGHT + 0.2)
			assert_float(box.end.y).is_equal_approx(LowPolyForest.fog_height(r), 0.05 * r)
			var arrays: Array = mesh.surface_get_arrays(0)
			var reach: float = 0.0
			for q: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
				reach = maxf(reach, Vector2(q.x, q.z).length())
			assert_float(reach).override_failure_message("fog v%d r%.1f reach %.2f" % [v, r, reach]).is_between(0.85 * r, 1.0 * r + 0.01)
			# 불투명 안개 색만: fog → 흰빛 사이(반투명·다른 색 없음)
			for c: Color in arrays[Mesh.ARRAY_COLOR]:
				assert_bool(_on_fog_segment(c, p.fog)).override_failure_message("fog v%d colour %s" % [v, c.to_html(false)]).is_true()
	# 실제 물리(볼록 껍질): 점프로 닿는 높이(≤ 점프 높이 + 여유)에 설 수 있는 면이 없다 — 바깥에서 올라서지 못한다
	for v2: int in range(3):
		for r2: float in [2.0, 4.0, 12.0]:
			var scene: Node3D = _scene_with("core.mesh.forest_fog_bank", "%d/%s" % [v2, r2], true)
			add_child(scene)
			await get_tree().physics_frame
			await get_tree().physics_frame
			var space: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
			var step: float = r2 / 10.0
			var reachable_floor: int = 0
			var hits: int = 0
			for ix: int in range(-11, 12):
				for iz: int in range(-11, 12):
					var hit: Dictionary = _ray_down(space, Vector3(float(ix) * step, 0.0, float(iz) * step))
					if hit.is_empty():
						continue
					hits += 1
					var y: float = (hit["position"] as Vector3).y
					if y <= PlayerTuning.JUMP_HEIGHT + 0.05 and (hit["normal"] as Vector3).y >= _floor_ny():
						reachable_floor += 1
			assert_int(hits).is_greater(50)          # 광선이 안개를 실제로 맞혔다(긴 둑 모양은 칸이 적다)
			assert_int(reachable_floor).override_failure_message("fog v%d r%.1f has %d standable spots within jump reach" % [v2, r2, reachable_floor]) \
					.is_equal(0)
			scene.queue_free()


func test_turtle_rock_can_be_climbed_and_stood_on() -> void:
	var scene: Node3D = _scene_with("core.mesh.forest_turtle_rock", "0", true)
	add_child(scene)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var body: StaticBody3D = scene.get_node(^"Spot/HubProp0_forest_turtle_rock/Body") as StaticBody3D
	assert_object((body.get_child(0) as CollisionShape3D).shape).is_instanceof(ConcavePolygonShape3D)
	var space: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
	var top_spots: Array[Vector3] = []
	var highest: float = 0.0
	for ix: int in range(-6, 7):
		for iz: int in range(-8, 9):
			var hit: Dictionary = _ray_down(space, Vector3(float(ix) * 0.3, 0.0, float(iz) * 0.3))
			if hit.is_empty():
				continue
			var at: Vector3 = hit["position"]
			highest = maxf(highest, at.y)
			if at.y >= 0.85 and (hit["normal"] as Vector3).y >= _floor_ny():
				top_spots.append(at)
	# 넓고 낮은 바위: 꼭대기는 점프로 닿는 높이 안, 설 수 있는 윗면이 1 m² 이상(0.3 m 격자 11칸)
	assert_float(highest).is_less_equal(PlayerTuning.JUMP_HEIGHT + 0.05)
	assert_int(top_spots.size()).override_failure_message("standable top spots %d" % top_spots.size()).is_greater_equal(11)
	# 꼭대기 한가운데에 보코가 선다(캡슐이 아무것과도 겹치지 않는다)
	var best: Vector3 = top_spots[0]
	for s: Vector3 in top_spots:
		if Vector2(s.x, s.z - LowPolyForest.TURTLE_SHELL_Z).length() < Vector2(best.x, best.z - LowPolyForest.TURTLE_SHELL_Z).length():
			best = s
	assert_int(_blockers(space, best)).is_equal(0)
	# 앞 머리 돌 = 디딤돌(땅에서 점프로 닿고, 그 위에 설 수 있다)
	var head: Dictionary = _ray_down(space, Vector3(0.0, 0.0, LowPolyForest.TURTLE_HEAD.z - 0.1))
	assert_bool(head.is_empty()).is_false()
	assert_float((head["position"] as Vector3).y).is_between(0.5, PlayerTuning.JUMP_HEIGHT - 0.1)
	assert_float((head["normal"] as Vector3).y).is_greater_equal(_floor_ny())
	scene.queue_free()


func test_vine_arch_is_a_passable_doorway() -> void:
	var scene: Node3D = _scene_with("core.mesh.forest_vine_arch", "0", true)
	add_child(scene)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var body: StaticBody3D = scene.get_node(^"Spot/HubProp0_forest_vine_arch/Body") as StaticBody3D
	assert_object((body.get_child(0) as CollisionShape3D).shape).is_instanceof(ConcavePolygonShape3D)
	var space: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
	# 통로(Z 방향): 앞 · 가운데 · 뒤에 선 보코, 아치 가운데에서 점프한 보코(발 = 점프 높이)가 아무것과도 겹치지 않는다
	for z: float in [-0.6, 0.0, 0.6]:
		assert_int(_blockers(space, Vector3(0.0, 0.0, z))).override_failure_message("arch blocks at z %.1f" % z).is_equal(0)
	assert_int(_blockers(space, Vector3(0.0, PlayerTuning.JUMP_HEIGHT, 0.0))).is_equal(0)
	# 기둥 자리는 막힌다(보이는 기둥 = 충돌)
	for sx: float in [-1.0, 1.0]:
		assert_int(_blockers(space, Vector3(sx * LowPolyForest.ARCH_PILLAR_X, 0.0, 0.0))).is_greater(0)
	# 통로 빈 공간(메시): 기둥 사이 · 아치 아래에 꼭짓점 없음
	var clear: Vector2 = LowPolyForest.arch_clearance()
	assert_float(clear.x).is_greater(PlayerTuning.BODY_RADIUS * 2.0)
	assert_float(clear.y).is_greater(PlayerTuning.BODY_HEIGHT + PlayerTuning.JUMP_HEIGHT + 0.1)
	var inside: int = _count_where(ProceduralAssetLibrary.raw().build_mesh(&"forest_vine_arch"),
			func(q: Vector3) -> bool: return absf(q.x) < 0.6 and q.y < 2.2 and absf(q.z) < 0.5)
	assert_int(inside).is_equal(0)
	scene.queue_free()


func test_collision_follows_the_recommended_shape_via_hub_props() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for key: String in SPEC.keys():
		var row: Array = SPEC[key]
		var gen: StringName = StringName(key.trim_prefix("core.mesh."))
		for v: int in range(int(row[2])):
			var scene: Node3D = _marker_scene()
			var r: Dictionary = HubProps.from_key_table(_table, lib).apply(
					[{"marker": "Spot", "asset": key, "variant": str(v), "collide": bool(row[3])}], scene)
			assert_array(r["warnings"] as PackedStringArray).override_failure_message(key).is_empty()
			var holder: Node3D = scene.get_node(NodePath("Spot/HubProp0_%s" % gen)) as Node3D
			var body: StaticBody3D = holder.get_node_or_null(^"Body") as StaticBody3D
			if not bool(row[3]):
				assert_object(body).override_failure_message("%s should have no collision" % key).is_null()
				continue
			assert_object(body).override_failure_message("%s v%d has no collision body" % [key, v]).is_not_null()
			assert_int(body.collision_layer).is_equal(PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
			assert_int(body.get_child_count()).is_equal(1)
			var shape: Shape3D = (body.get_child(0) as CollisionShape3D).shape
			var mesh_box: AABB = lib.build_mesh(gen, v).get_aabb()
			var want: String = String(row[4])
			var got: String = "cylinder" if shape is CylinderShape3D else ("trimesh" if shape is ConcavePolygonShape3D else "hull")
			assert_str(got).override_failure_message("%s collision shape" % key).is_equal(want)
			if got == want and want != "cylinder":
				var pts: PackedVector3Array = (shape as ConcavePolygonShape3D).get_faces() if want == "trimesh" \
						else (shape as ConvexPolygonShape3D).points
				if not pts.is_empty():
					var shape_box := AABB(pts[0], Vector3.ZERO)
					for q: Vector3 in pts:
						shape_box = shape_box.expand(q)
					# 충돌이 보이는 모양을 덮는다(꼭짓점 그대로 — 바깥 상자가 같다)
					assert_bool(shape_box.position.is_equal_approx(mesh_box.position) and shape_box.end.is_equal_approx(mesh_box.end)) \
							.override_failure_message("%s v%d shape %s != mesh %s" % [key, v, shape_box, mesh_box]).is_true()
	# 버섯 무더기(충돌 없음) = 품질 밀도 그룹 · 등불은 밀도로 숨기지 않는다(허브 변화 소품)
	var scene2: Node3D = _marker_scene()
	HubProps.from_key_table(_table, lib).apply([
		{"marker": "Spot", "asset": "core.mesh.forest_mushroom_cluster", "variant": "1", "collide": false},
		{"marker": "Spot", "asset": "core.mesh.forest_firefly_lantern", "variant": "1", "collide": false},
	], scene2)
	assert_bool((scene2.get_node(^"Spot/HubProp0_forest_mushroom_cluster/Mesh") as Node).is_in_group(QualityPresets.PROP_GROUP)).is_true()
	assert_bool((scene2.get_node(^"Spot/HubProp1_forest_firefly_lantern/Mesh") as Node).is_in_group(QualityPresets.PROP_GROUP)).is_false()


func test_world_palette_roles_and_fixed_helper_colours() -> void:
	var w3 := LowPolyPalette.from_theme(W3_THEME)
	var w1 := LowPolyPalette.new()
	for pal: LowPolyPalette in [w3, w1]:
		var lib := ProceduralAssetLibrary.raw(pal)
		# 이끼 = tile_top(버섯 깃 · 거북 등 무늬 · 통나무 이끼) · 등불 빛 = accent · 안개 = fog · 흙·나무 = tile_side 계산색
		assert_int(_count_colour(lib.build_mesh(&"forest_mushroom_giant"), pal.tile_top, -INF)).is_greater(10)
		assert_int(_count_colour(lib.build_mesh(&"forest_turtle_rock"), pal.tile_top, -INF)).is_greater(30)
		assert_int(_count_colour(lib.build_mesh(&"forest_turtle_rock"), pal.rock(), -INF)).is_greater(60)
		assert_int(_count_colour(lib.build_mesh(&"forest_firefly_lantern", 1), pal.accent, -INF)).is_greater(20)
		assert_int(_count_colour(lib.build_mesh(&"forest_fog_bank"), pal.fog, -INF)).is_greater(60)
		assert_int(_count_colour(lib.build_mesh(&"forest_log"), pal.wood(), -INF)).is_greater(20)
		assert_int(_count_colour(lib.build_mesh(&"forest_vine_arch"), pal.foliage(), -INF)).is_greater(40)
		# 보조색(버섯 분홍 · 반딧불)은 팔레트와 무관하게 그대로
		assert_int(_count_colour(lib.build_mesh(&"forest_mushroom_giant"), LowPolyForest.MUSHROOM, -INF)).is_greater(30)
		assert_int(_count_colour(lib.build_mesh(&"forest_signpost"), LowPolyForest.MUSHROOM, -INF)).is_greater(10)
	assert_int(_count_colour(ProceduralAssetLibrary.raw(w1).build_mesh(&"forest_turtle_rock"), w3.tile_top, -INF)).is_equal(0)
	# 갈림길 표지: 화살표 둘이 서로 반대(−X · +X)를 가리킨다(글자 없이 방향만)
	var post: ArrayMesh = ProceduralAssetLibrary.raw(w3).build_mesh(&"forest_signpost")
	assert_float(_colour_box(post, w3.accent).position.x).is_less(-0.45)
	assert_float(_colour_box(post, LowPolyForest.MUSHROOM.lightened(0.15)).end.x).is_greater(0.45)


# ------------------------------------------------------------------------------------------------
## 설 수 있는 면의 법선 y 하한(PlayerTuning.FLOOR_MAX_ANGLE_DEG보다 완만한 면)
static func _floor_ny() -> float:
	return cos(deg_to_rad(PlayerTuning.FLOOR_MAX_ANGLE_DEG))


static func _sizes(gen: StringName) -> Array[float]:
	var out: Array[float] = [0.0]
	if ProceduralAssetLibrary.is_sized(gen):
		var spec: Dictionary = ProceduralAssetLibrary.SIZED[gen]
		out.append(float(spec["min"]))
		out.append(float(spec["max"]))
	return out


static func _footprint(pos: PackedVector3Array) -> AABB:
	var foot := AABB()
	var first: bool = true
	for q: Vector3 in pos:
		if q.y < 0.03:
			if first:
				foot = AABB(q, Vector3.ZERO)
				first = false
			else:
				foot = foot.expand(q)
	return foot


func _marker_scene() -> Node3D:
	var root := Node3D.new()
	root.name = "Hub"
	var m := Marker3D.new()
	m.name = "Spot"
	root.add_child(m)
	return auto_free(root)


## 실물 배치기로 놓은 마커 씬(트리 밖) — 물리 시험은 add_child 뒤 물리 프레임을 기다린다
func _scene_with(key: String, variant: String, collide: bool) -> Node3D:
	var root := Node3D.new()
	root.name = "Hub"
	var m := Marker3D.new()
	m.name = "Spot"
	root.add_child(m)
	var r: Dictionary = HubProps.from_key_table(_table, ProceduralAssetLibrary.raw()).apply(
			[{"marker": "Spot", "asset": key, "variant": variant, "collide": collide}], root)
	assert_array(r["warnings"] as PackedStringArray).is_empty()
	return root


## 실물 배치기가 만든 충돌 모양 하나(트리 밖)
func _place_shape(key: String, variant: String) -> Shape3D:
	var scene: Node3D = _marker_scene()
	HubProps.from_key_table(_table, ProceduralAssetLibrary.raw()).apply([{"marker": "Spot", "asset": key, "variant": variant, "collide": true}],
			scene)
	var holder: Node = scene.get_node(^"Spot").get_child(0)
	var body := holder.get_node_or_null(^"Body") as StaticBody3D
	return (body.get_child(0) as CollisionShape3D).shape if body != null else null


## 위에서 아래로 광선(LAYER_WORLD) — 처음 닿은 {position, normal}, 없으면 빈 사전
static func _ray_down(space: PhysicsDirectSpaceState3D, p: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 20.0, p.z), Vector3(p.x, -1.0, p.z), PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
	return space.intersect_ray(q)


## 서 있는 보코 캡슐(반지름 0.3 + 여유 0.05, 키 1.2 — 발에서 5 cm 띄움)과 겹치는 LAYER_WORLD 모양 수
static func _blockers(space: PhysicsDirectSpaceState3D, foot: Vector3) -> int:
	var cap := CapsuleShape3D.new()
	cap.radius = PlayerTuning.BODY_RADIUS + 0.05
	cap.height = PlayerTuning.BODY_HEIGHT
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(Basis(), foot + Vector3(0.0, cap.height * 0.5 + 0.05, 0.0))
	q.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	return space.intersect_shape(q, 8).size()


static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) <= COLOR_TOL and absf(a.g - b.g) <= COLOR_TOL and absf(a.b - b.b) <= COLOR_TOL


## fog → WHITE_SOFT 선분 위(t 0~0.5)인 색인가
static func _on_fog_segment(c: Color, fog: Color) -> bool:
	for k: int in range(51):
		if _same(c, fog.lerp(LowPolyPalette.WHITE_SOFT, float(k) / 100.0)):
			return true
	return false


static func _count_colour(mesh: Mesh, colour: Color, above: float) -> int:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var n: int = 0
	for i: int in range(v.size()):
		if _same(c[i], colour) and v[i].y > above:
			n += 1
	return n


static func _count_where(mesh: Mesh, keep: Callable) -> int:
	var n: int = 0
	for q: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if bool(keep.call(q)):
			n += 1
	return n


## colour 꼭짓점 중 가장 높은 것(lowest = true면 가장 낮은 것)
static func _top_of(mesh: Mesh, colour: Color, lowest: bool = false) -> Vector3:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var best := Vector3(0.0, INF if lowest else -INF, 0.0)
	for i: int in range(v.size()):
		if _same(c[i], colour) and ((v[i].y < best.y) if lowest else (v[i].y > best.y)):
			best = v[i]
	return best


static func _max_y_of(mesh: Mesh, colour: Color) -> float:
	return _colour_box(mesh, colour).end.y


## colour 꼭짓점의 바깥 상자(없으면 크기 0 상자 — 원점)
static func _colour_box(mesh: Mesh, colour: Color) -> AABB:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var box := AABB()
	var first: bool = true
	for i: int in range(v.size()):
		if _same(c[i], colour):
			if first:
				box = AABB(v[i], Vector3.ZERO)
				first = false
			else:
				box = box.expand(v[i])
	return box
