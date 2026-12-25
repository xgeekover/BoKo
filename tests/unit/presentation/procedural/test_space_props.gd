extends GdUnitTestSuite
## (P5-WB — 계획 ID 없음) 별항구 상징 소품 생성기 LowPolySpace(GAME_DESIGN §9.8 Core 0.2.0 자산 키 표 "별항구 상징 소품 9") 단위 시험:
## 자산 키 표 ↔ 생성기 ↔ 분류 ↔ 예산 행 ↔ 모양 수 ↔ 크기 인수 · 디자인 목표 삼각형(모든 모양 · 크기 최소/기본/최대) · 결정성(표 밖 = 0, 모양끼리 다름) ·
## 플랫 셰이딩 · 원점(바닥 가운데 — 작은 행성 = 구 가운데, 별자리 = 네 조각 모은 전체의 바닥 가운데) · 상태 쌍(별돛배 · 신호등)이 모양으로도 다름 ·
## 별자리 조각이 차례로 이어짐 · 앞 = −Z · 충돌 모양(실물 배치기 HubProps — 착륙 데크·훈련 고리 = 삼각형 그대로, 그 밖 = 볼록 껍질) · 실제 물리로:
## 데크 위를 걷는다 · 고리 사이로 지나간다 · 월드 팔레트 역할색 + 고정 보조색. 실물만(대역 없음).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const BUDGETS_FILE: String = "res://tests/performance/budgets.json"
## GAME_DESIGN §9.8 표 그대로: 키 → [분류, 예산 행, 모양 수, collide 권장, 충돌 모양("" = 충돌 없음), 크기 뜻]
const SPEC: Dictionary = {
	"core.mesh.space_deck_panel": ["landmark", "hub_building", 1, true, "trimesh", "radius"],
	"core.mesh.space_starship": ["landmark", "hub_building", 2, true, "hull", ""],
	"core.mesh.space_telescope": ["landmark", "hub_building", 1, true, "hull", ""],
	"core.mesh.space_constellation": ["landmark", "hub_building", 4, false, "", ""],
	"core.mesh.space_blackboard": ["landmark", "hub_building", 1, true, "hull", ""],
	"core.mesh.space_signal_light": ["prop", "hub_rock", 2, true, "hull", ""],
	"core.mesh.space_planet_orb": ["prop", "hub_building", 3, false, "", "radius"],
	"core.mesh.space_antenna": ["landmark", "hub_building", 1, true, "hull", ""],
	"core.mesh.space_training_ring": ["landmark", "hub_building", 1, true, "trimesh", "radius"],
}
const SIZE_SPEC: Dictionary = {&"space_deck_panel": [5.0, 1.5, 12.0], &"space_planet_orb": [0.8, 0.3, 3.0],
		&"space_training_ring": [1.5, 1.0, 4.0]}
## 디자인 목표(삼각형 — 검사 상한보다 낮게). (D-193) 명소 세공(돌쌓기 · 창틀 · 기와 …)을 더하며 목표를 다시 잡았다 — 검사 상한(budgets.json)은 그대로
const DESIGN_TARGET: Dictionary = {
	&"space_deck_panel": 460, &"space_starship": 740, &"space_telescope": 390, &"space_constellation": 120, &"space_blackboard": 340,
	&"space_signal_light": 140, &"space_planet_orb": 450, &"space_antenna": 320, &"space_training_ring": 440,
}
## 별항구 theme.palette(GAME_DESIGN §9.2 W4 행)
const W4_THEME: Dictionary = {"sky_top": "#3B3F9E", "sky_bottom": "#8A7BE0", "tile_top": "#D3DCEB", "tile_side": "#7A86A8",
		"accent": "#4DF0FF", "fog": "#5A5FB8"}
const COLOR_TOL: float = 0.012

var _table: AssetKeyTable


func before_test() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	_table = AssetKeyTable.from_dict(j.data).value


func test_space_keys_follow_the_core_020_table() -> void:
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
		assert_int(int(LowPolySpace.SHAPE_COUNT.get(gen, 0))).override_failure_message("%s shapes" % key).is_equal(int(row[2]))
		var meaning: String = String(row[5])
		assert_bool(ProceduralAssetLibrary.is_sized(gen)).override_failure_message("%s sized" % key).is_equal(meaning != "")
		if meaning != "":
			var spec: Dictionary = ProceduralAssetLibrary.SIZED[gen]
			var want: Array = SIZE_SPEC[gen]
			assert_str(String(spec["meaning"])).is_equal(meaning)
			assert_float(float(spec["default"])).is_equal_approx(float(want[0]), 0.0001)
			assert_float(float(spec["min"])).is_equal_approx(float(want[1]), 0.0001)
			assert_float(float(spec["max"])).is_equal_approx(float(want[2]), 0.0001)
		if String(row[4]) != "":
			assert_str(String(HubProps.collision_mode(gen))).override_failure_message("%s collision mode" % key).is_equal(String(row[4]))
	assert_array(LowPolySpace.SHAPE_COUNT.keys()).contains_exactly_in_any_order(gens)
	assert_object(LowPolySpace.build(&"space_nope", LowPolyPalette.new())).is_null()


func test_space_props_meet_design_targets_at_every_shape_and_size() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		var limit: int = int(DESIGN_TARGET[gen])
		for s: float in _sizes(gen):
			for v: int in range(int(LowPolySpace.SHAPE_COUNT[gen])):
				var tris: int = LowPolyMeshBuilder.count_triangles(lib.build_mesh_sized(gen, v, s))
				assert_int(tris).override_failure_message("%s v%d size %.1f = %d > %d" % [gen, v, s, tris, limit]).is_less_equal(limit)
				assert_int(tris).override_failure_message("%s v%d empty" % [gen, v]).is_greater(0)


func test_space_props_are_deterministic_and_unknown_shapes_draw_shape_0() -> void:
	var lib_a := ProceduralAssetLibrary.raw()
	var lib_b := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		var n: int = int(LowPolySpace.SHAPE_COUNT[gen])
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


func test_space_props_are_flat_shaded_and_stand_on_their_origin() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		for s: float in _sizes(gen):
			for v: int in range(int(LowPolySpace.SHAPE_COUNT[gen])):
				var mesh: ArrayMesh = lib.build_mesh_sized(gen, v, s)
				var arrays: Array = mesh.surface_get_arrays(0)
				var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
				var smooth: int = 0
				for i: int in range(0, nrm.size(), 3):
					if not (nrm[i].is_equal_approx(nrm[i + 1]) and nrm[i].is_equal_approx(nrm[i + 2])):
						smooth += 1
				assert_int(smooth).override_failure_message("%s v%d has %d smooth triangles" % [gen, v, smooth]).is_equal(0)
				if gen == &"space_planet_orb" or gen == &"space_constellation":
					continue      # 원점 규칙이 다르다 — 아래 따로
				var box: AABB = mesh.get_aabb()
				assert_float(box.position.y).override_failure_message("%s v%d s%.1f bottom" % [gen, v, s]).is_equal_approx(0.0, 0.001)
				var foot: AABB = _footprint(arrays[Mesh.ARRAY_VERTEX])
				assert_bool(foot.position.x < 0.0 and foot.end.x > 0.0 and foot.position.z < 0.0 and foot.end.z > 0.0) \
						.override_failure_message("%s v%d footprint %s does not surround the origin" % [gen, v, foot]).is_true()
				var fc: Vector3 = foot.get_center()
				assert_float(absf(fc.x)).override_failure_message("%s v%d footprint centre x" % [gen, v]).is_less_equal(0.1 * foot.size.x)
				assert_float(absf(fc.z)).override_failure_message("%s v%d footprint centre z" % [gen, v]).is_less_equal(0.32 * foot.size.z)
	# 작은 행성 = 구 가운데가 원점(공중 장식 — 마커를 돌리면 제자리에서 돈다), 크기 = 반지름
	for r: float in [0.3, 0.8, 3.0]:
		for v2: int in range(3):
			var planet: ArrayMesh = lib.build_mesh_sized(&"space_planet_orb", v2, r)
			var body: AABB = _colour_box(planet, LowPolySpace.PLANET)
			assert_float(body.get_center().length()).override_failure_message("planet v%d r%.1f centre" % [v2, r]).is_less(0.01 * r + 0.001)
			assert_float(body.size.y).is_equal_approx(2.0 * r, 0.01 * r + 0.001)
	assert_float(_colour_box(lib.build_mesh_sized(&"space_planet_orb", 0, 99.0), LowPolySpace.PLANET).size.y).is_equal_approx(6.0, 0.05)


func test_constellation_pieces_join_into_one_map() -> void:
	var lib := ProceduralAssetLibrary.raw()
	var union := AABB()
	var seen_stars: Dictionary = {}
	var all_faces: Dictionary = {}
	for k: int in range(4):
		var mesh: ArrayMesh = lib.build_mesh(&"space_constellation", k)
		var box: AABB = mesh.get_aabb()
		union = box if k == 0 else union.merge(box)
		var piece: Array = LowPolySpace.CONSTELLATION_PIECES[k]
		# 조각 k의 별: 그 자리에 별빛 꼭짓점이 있다 · 앞 조각의 별은 다시 그리지 않는다
		for si: int in (piece[0] as Array):
			assert_bool(seen_stars.has(si)).override_failure_message("star %d drawn twice" % si).is_false()
			seen_stars[si] = true
			var c: Vector3 = LowPolySpace.constellation_star(si)
			assert_int(_count_where_colour(mesh, LowPolySpace.STAR, func(q: Vector3) -> bool: return q.distance_to(c) < 0.2)) \
					.override_failure_message("piece %d star %d" % [k, si]).is_greater(20)
		# 조각 k의 막대: 한쪽 끝은 이 조각 또는 앞 조각의 별 · 첫 조각 밖에서는 첫 막대가 앞 조각의 별에서 시작한다(이어짐)
		var rods: Array = piece[1]
		for pair: Array in rods:
			assert_bool(seen_stars.has(int(pair[0])) and seen_stars.has(int(pair[1]))).override_failure_message("piece %d rod %s" % [k, pair]).is_true()
		if k > 0:
			assert_bool((piece[0] as Array).has(int((rods[0] as Array)[0]))).override_failure_message("piece %d first rod" % k).is_false()
		# 조각끼리 같은 삼각형 없음(겹쳐 그리지 않는다)
		var v: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for i: int in range(0, v.size(), 3):
			var key: Vector3 = ((v[i] + v[i + 1] + v[i + 2]) / 3.0).snapped(Vector3.ONE * 0.001)
			assert_bool(all_faces.has(key) and int(all_faces[key]) != k).override_failure_message("piece %d repeats a triangle" % k).is_false()
			all_faces[key] = k
	assert_int(seen_stars.size()).is_equal(LowPolySpace.CONSTELLATION_STARS.size())
	# 네 조각을 모은 별자리 = 바닥 가운데가 원점(x-y 평면 — 앞 −Z를 본다)
	assert_float(union.position.y).is_equal_approx(0.0, 0.002)
	assert_float(absf(union.get_center().x)).is_less(0.02)
	assert_float(union.size.z).is_less(0.2)


func test_state_pairs_differ_in_shape_not_only_colour() -> void:
	var p := LowPolyPalette.from_theme(W4_THEME)
	var lib := ProceduralAssetLibrary.raw(p)
	var sail: Color = LowPolyPalette.WHITE_SOFT.lerp(LowPolySpace.STAR, 0.4)
	# 별돛배: 고친 배 = 반듯한 돛대(꼭대기 별이 배 가운데 위) + 높이 펼친 돛 · 고장 = 기운 돛대 + 활대에 말린 돛(낮다)
	var broken: ArrayMesh = lib.build_mesh(&"space_starship", 0)
	var fixed: ArrayMesh = lib.build_mesh(&"space_starship", 1)
	var deck: float = LowPolySpace.SHIP_DECK_Y
	assert_float(_colour_box(fixed, sail).end.y).is_greater(deck + 2.5)
	assert_float(_colour_box(broken, sail).end.y).is_less(deck + 1.2)
	assert_float(absf(_colour_box(fixed, LowPolySpace.STAR).get_center().x)).is_less(0.05)
	assert_float(_colour_box(broken, LowPolySpace.STAR).get_center().x).is_greater(0.5)
	# 둥근 배(로켓 아님): 몸이 길이(Z) 방향으로 길고 높이보다 넓다 · 뱃머리 = −Z(뱃머리 막대가 앞으로)
	var hull: AABB = _colour_box(fixed, LowPolySpace.PLANET)
	assert_float(hull.size.z).is_greater(hull.size.y * 2.0)
	assert_float(fixed.get_aabb().position.z).is_less(-LowPolySpace.SHIP_HULL.z - 0.3)
	# 신호등: 켜짐 = 빛 구(accent)가 솟아 키가 크다 · 꺼짐 = 빛 없음
	var off: ArrayMesh = lib.build_mesh(&"space_signal_light", 0)
	var on: ArrayMesh = lib.build_mesh(&"space_signal_light", 1)
	assert_int(_count_colour(off, p.accent)).is_equal(0)
	assert_int(_count_colour(on, p.accent)).is_greater(30)
	assert_float(on.get_aabb().end.y).is_greater(off.get_aabb().end.y + 0.15)


func test_front_is_minus_z() -> void:
	var p := LowPolyPalette.from_theme(W4_THEME)
	var lib := ProceduralAssetLibrary.raw(p)
	# 망원경: 렌즈(accent)가 앞(−Z) 위 · 접안경 쪽은 뒤
	var scope: ArrayMesh = lib.build_mesh(&"space_telescope")
	var lens: AABB = _colour_box(scope, p.accent)
	assert_float(lens.get_center().z).is_less(-0.4)
	assert_float(lens.get_center().y).is_greater(1.6)
	# 칠판: 블록 무늬(코딩 블록 범주 색)가 판 앞면(−Z) · 글자 없이 블록 넷 + 점 셋
	var board: ArrayMesh = lib.build_mesh(&"space_blackboard")
	for cat: StringName in ProceduralFx.BLOCK_CATEGORIES:
		var blk: AABB = _colour_box(board, BlockStyles.CATEGORY_FILL[cat])
		assert_float(blk.size.x).override_failure_message(String(cat)).is_greater(0.3)
		assert_float(blk.get_center().z).override_failure_message(String(cat)).is_less(0.0)
	# 안테나 접시: 끝 빛 구(accent)가 앞(−Z) 위
	assert_float(_colour_box(lib.build_mesh(&"space_antenna"), p.accent).get_center().z).is_less(-0.3)
	# 훈련 고리: 신호 점(accent)이 고리 앞면(−Z)
	assert_float(_colour_box(lib.build_mesh(&"space_training_ring"), p.accent).end.z).is_less(0.0)


func test_deck_is_walkable_floor_and_ring_can_be_passed_through() -> void:
	# 착륙 데크(삼각형 그대로): 위에서 쏜 광선이 어디서나 평평한 윗면(계단 높이 아래)에 닿고, 그 위에 보코가 선다
	for r: float in [1.5, 5.0, 12.0]:
		var scene: Node3D = _scene_with("core.mesh.space_deck_panel", "0/%s" % r, true)
		add_child(scene)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var shape: Shape3D = (scene.get_node(^"Spot/HubProp0_space_deck_panel/Body").get_child(0) as CollisionShape3D).shape
		assert_object(shape).is_instanceof(ConcavePolygonShape3D)
		var space: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
		for k: int in range(12):
			var a: float = TAU * float(k) / 12.0 + 0.13
			for f: float in [0.1, 0.5, 0.9]:
				var hit: Dictionary = _ray_down(space, Vector3(cos(a), 0.0, sin(a)) * r * f)
				assert_bool(hit.is_empty()).override_failure_message("deck r%.1f no floor at %.1f" % [r, f]).is_false()
				if hit.is_empty():
					continue
				assert_float((hit["position"] as Vector3).y).is_between(LowPolySpace.DECK_TOP - 0.001, LowPolySpace.DECK_TOP + 0.021)
				assert_float((hit["normal"] as Vector3).y).is_greater(0.99)
		assert_float(LowPolySpace.DECK_TOP + 0.02).is_less_equal(PlayerTuning.STEP_HEIGHT)
		assert_int(_blockers(space, Vector3(r * 0.3, LowPolySpace.DECK_TOP + 0.02, 0.0))).is_equal(0)
		scene.queue_free()
	# 훈련 고리(삼각형 그대로): 고리 안쪽 아래 끝 ≤ 계단 높이, 그 위로 선 보코가 고리 가운데를 지나간다 · 고리 옆(관 자리)은 막힌다
	for r2: float in [1.0, 1.5, 4.0]:
		var m: float = LowPolySpace.ring_tube(r2)
		assert_float(2.0 * m).is_less_equal(PlayerTuning.STEP_HEIGHT)
		assert_float(2.0 * (r2 - m)).is_greater(PlayerTuning.BODY_HEIGHT + 0.3)
		var scene2: Node3D = _scene_with("core.mesh.space_training_ring", "0/%s" % r2, true)
		add_child(scene2)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var shape2: Shape3D = (scene2.get_node(^"Spot/HubProp0_space_training_ring/Body").get_child(0) as CollisionShape3D).shape
		assert_object(shape2).is_instanceof(ConcavePolygonShape3D)
		var space2: PhysicsDirectSpaceState3D = scene2.get_world_3d().direct_space_state
		for z: float in [-0.5, 0.0, 0.5]:
			assert_int(_blockers(space2, Vector3(0.0, 2.0 * m, z))).override_failure_message("ring r%.1f blocks at z %.1f" % [r2, z]).is_equal(0)
		assert_int(_blockers(space2, Vector3(r2, r2 + m - 0.6, 0.0))).override_failure_message("ring r%.1f side open" % r2).is_greater(0)
		# 고리 바깥 아래 끝 = 땅
		assert_float(ProceduralAssetLibrary.raw().build_mesh_sized(&"space_training_ring", 0, r2).get_aabb().position.y).is_equal_approx(0.0, 0.001)
		scene2.queue_free()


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
			var body: StaticBody3D = scene.get_node(NodePath("Spot/HubProp0_%s" % gen)).get_node_or_null(^"Body") as StaticBody3D
			if not bool(row[3]):
				assert_object(body).override_failure_message("%s should have no collision" % key).is_null()
				continue
			assert_object(body).override_failure_message("%s v%d has no collision body" % [key, v]).is_not_null()
			if body == null:
				continue
			assert_int(body.collision_layer).is_equal(PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
			assert_int(body.get_child_count()).is_equal(1)
			var shape: Shape3D = (body.get_child(0) as CollisionShape3D).shape
			var want: String = String(row[4])
			var got: String = "cylinder" if shape is CylinderShape3D else ("trimesh" if shape is ConcavePolygonShape3D else "hull")
			assert_str(got).override_failure_message("%s collision shape" % key).is_equal(want)
			if got != want:
				continue
			var pts: PackedVector3Array = (shape as ConcavePolygonShape3D).get_faces() if want == "trimesh" else (shape as ConvexPolygonShape3D).points
			var shape_box := AABB(pts[0], Vector3.ZERO)
			for q: Vector3 in pts:
				shape_box = shape_box.expand(q)
			var mesh_box: AABB = lib.build_mesh(gen, v).get_aabb()
			assert_bool(shape_box.position.is_equal_approx(mesh_box.position) and shape_box.end.is_equal_approx(mesh_box.end)) \
					.override_failure_message("%s v%d shape %s != mesh %s" % [key, v, shape_box, mesh_box]).is_true()
	# 착륙 데크 = 납작한 바닥 판(그림자 없음)
	var scene3: Node3D = _marker_scene()
	HubProps.from_key_table(_table, lib).apply([{"marker": "Spot", "asset": "core.mesh.space_deck_panel", "variant": "0", "collide": true}], scene3)
	assert_int((scene3.get_node(^"Spot/HubProp0_space_deck_panel/Mesh") as GeometryInstance3D).cast_shadow) \
			.is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)


func test_world_palette_roles_and_fixed_helper_colours() -> void:
	var w4 := LowPolyPalette.from_theme(W4_THEME)
	var w1 := LowPolyPalette.new()
	for pal: LowPolyPalette in [w4, w1]:
		var lib := ProceduralAssetLibrary.raw(pal)
		# 달빛 패널 = tile_top · 옆·받침 = tile_side · 신호 = accent
		assert_int(_count_colour(lib.build_mesh(&"space_deck_panel"), pal.tile_top)).is_greater(40)
		assert_int(_count_colour(lib.build_mesh(&"space_deck_panel"), pal.tile_side)).is_greater(40)
		assert_int(_count_colour(lib.build_mesh(&"space_deck_panel"), pal.accent)).is_greater(100)
		assert_int(_count_colour(lib.build_mesh(&"space_training_ring"), pal.tile_top)).is_greater(100)
		assert_int(_count_colour(lib.build_mesh(&"space_signal_light", 1), pal.accent)).is_greater(30)
		# 보조색(행성 분홍 · 별빛)은 팔레트와 무관하게 그대로
		assert_int(_count_colour(lib.build_mesh(&"space_planet_orb"), LowPolySpace.PLANET)).is_greater(200)
		assert_int(_count_colour(lib.build_mesh(&"space_starship", 1), LowPolySpace.PLANET)).is_greater(40)
		assert_int(_count_colour(lib.build_mesh(&"space_constellation", 0), LowPolySpace.STAR)).is_greater(60)
	assert_int(_count_colour(ProceduralAssetLibrary.raw(w1).build_mesh(&"space_deck_panel"), w4.tile_top)).is_equal(0)


# ------------------------------------------------------------------------------------------------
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


static func _count_colour(mesh: Mesh, colour: Color) -> int:
	return _count_where_colour(mesh, colour, func(_q: Vector3) -> bool: return true)


static func _count_where_colour(mesh: Mesh, colour: Color, keep: Callable) -> int:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var n: int = 0
	for i: int in range(v.size()):
		if _same(c[i], colour) and bool(keep.call(v[i])):
			n += 1
	return n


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
