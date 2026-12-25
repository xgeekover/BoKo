extends GdUnitTestSuite
## (P5-WA — 계획 ID 없음) 공장 월드 상징 소품 생성기 LowPolyFactory(GAME_DESIGN §9.8 Core 0.2.0 자산 키 표 "로보 공장섬 상징 소품 9") 단위 시험:
## 자산 키 표 ↔ 생성기 ↔ 분류 ↔ 예산 행 ↔ 모양 수 ↔ 크기 인수(§9.8 표 그대로) · 디자인 목표 삼각형(모든 모양 · 크기 최소/기본/최대) · 결정성(표 밖
## 모양 번호 = 0) · 플랫 셰이딩 · 원점(바닥 가운데 / 회전축) · 앞 = −Z · 상태 쌍이 색만이 아니라 모양으로도 다름(§9.3 5) · 크기 인수 · 날개가 탑에
## 닿지 않고 돈다 · 충돌 모양(실물 배치기 HubProps — §9.8 collide 권장값) · 월드 팔레트 역할색 + 고정 보조색. 검사 상한(PB-T01)은
## test_procedural_mesh_budgets가 모든 생성기를 본다. 실물 생성기 · 실물 자산 키 표 · 실물 budgets.json만(대역 없음).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const BUDGETS_FILE: String = "res://tests/performance/budgets.json"
## GAME_DESIGN §9.8 표 그대로: 키 → [분류, 예산 행, 모양 수, 모양별 collide 권장(하나면 모든 모양), 크기 뜻("" = 크기 인수 없음)]
const SPEC: Dictionary = {
	"core.mesh.factory_windmill": ["landmark", "hub_building", 2, [true, false], ""],
	"core.mesh.factory_hall": ["landmark", "hub_building", 1, [true], ""],
	"core.mesh.factory_lamp": ["prop", "hub_rock", 2, [false], ""],
	"core.mesh.factory_shelf": ["landmark", "hub_building", 2, [true], ""],
	"core.mesh.factory_crate_stack": ["prop", "hub_rock", 3, [true], ""],
	"core.mesh.factory_conveyor": ["landmark", "hub_building", 2, [true], "length"],
	"core.mesh.factory_charger": ["prop", "hub_building", 2, [true], ""],
	"core.mesh.factory_gear": ["landmark", "hub_building", 1, [false], "radius"],
	"core.mesh.factory_bubble_vent": ["landmark", "hub_building", 1, [true], ""],
}
## §9.8 크기 인수 칸(기본 · 최소 · 최대 m)
const SIZE_SPEC: Dictionary = {&"factory_conveyor": [4.0, 2.0, 16.0], &"factory_gear": [1.2, 0.4, 4.0]}
## 디자인 목표(삼각형 — 검사 상한보다 낮게: 로우폴리 실루엣 유지). 크기 인수 생성기는 최대 크기에서도. (D-193) 명소 세공(돌쌓기 · 창틀 · 기와 …)을 더하며 목표를 다시 잡았다 — 검사 상한(budgets.json)은 그대로
const DESIGN_TARGET: Dictionary = {
	&"factory_windmill": 1950, &"factory_hall": 1550, &"factory_lamp": 145, &"factory_shelf": 340, &"factory_crate_stack": 140,
	&"factory_conveyor": 1000, &"factory_charger": 460, &"factory_gear": 330, &"factory_bubble_vent": 580,
}
## 공장 월드 theme.palette(GAME_DESIGN §9.2 W2 행)
const W2_THEME: Dictionary = {"sky_top": "#7FB8E6", "sky_bottom": "#FBE3C4", "tile_top": "#9FB2C4", "tile_side": "#5B6C80",
		"accent": "#FF8C42", "fog": "#F3E6D8"}
## 정점 색은 메시에 채널당 8비트로 저장된다 — 색 비교 허용 오차
const COLOR_TOL: float = 0.012

var _table: AssetKeyTable


func before_test() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	_table = AssetKeyTable.from_dict(j.data).value


func test_factory_keys_follow_the_core_020_table() -> void:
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
		assert_int(int(LowPolyFactory.SHAPE_COUNT.get(gen, 0))).override_failure_message("%s shapes" % key).is_equal(int(row[2]))
		var meaning: String = String(row[4])
		assert_bool(ProceduralAssetLibrary.is_sized(gen)).override_failure_message("%s sized" % key).is_equal(meaning != "")
		if meaning != "":
			var spec: Dictionary = ProceduralAssetLibrary.SIZED[gen]
			var want: Array = SIZE_SPEC[gen]
			assert_str(String(spec["meaning"])).is_equal(meaning)
			assert_float(float(spec["default"])).is_equal_approx(float(want[0]), 0.0001)
			assert_float(float(spec["min"])).is_equal_approx(float(want[1]), 0.0001)
			assert_float(float(spec["max"])).is_equal_approx(float(want[2]), 0.0001)
	# 공장 생성기 파일이 아는 생성기 = 표의 9개 그대로(남거나 빠짐 0)
	assert_array(LowPolyFactory.SHAPE_COUNT.keys()).contains_exactly_in_any_order(gens)
	assert_object(LowPolyFactory.build(&"factory_nope", LowPolyPalette.new())).is_null()


func test_factory_props_meet_design_targets_at_every_shape_and_size() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		var limit: int = int(DESIGN_TARGET[gen])
		for s: float in _sizes(gen):
			for v: int in range(int(LowPolyFactory.SHAPE_COUNT[gen])):
				var tris: int = LowPolyMeshBuilder.count_triangles(lib.build_mesh_sized(gen, v, s))
				assert_int(tris).override_failure_message("%s v%d size %.1f = %d > %d" % [gen, v, s, tris, limit]).is_less_equal(limit)
				assert_int(tris).override_failure_message("%s v%d empty" % [gen, v]).is_greater(0)


func test_factory_props_are_deterministic_and_unknown_shapes_draw_shape_0() -> void:
	var lib_a := ProceduralAssetLibrary.raw()
	var lib_b := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		var n: int = int(LowPolyFactory.SHAPE_COUNT[gen])
		for s: float in _sizes(gen):
			for v: int in range(n):
				var a: Array = lib_a.build_mesh_sized(gen, v, s).surface_get_arrays(0)
				var b: Array = lib_b.build_mesh_sized(gen, v, s).surface_get_arrays(0)
				assert_bool(a[Mesh.ARRAY_VERTEX] == b[Mesh.ARRAY_VERTEX]).override_failure_message("%s v%d positions" % [gen, v]).is_true()
				assert_bool(a[Mesh.ARRAY_COLOR] == b[Mesh.ARRAY_COLOR]).override_failure_message("%s v%d colours" % [gen, v]).is_true()
			# 표에 없는 모양 번호(n, n + 5, 음수) = 모양 0
			var zero: PackedVector3Array = lib_a.build_mesh_sized(gen, 0, s).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for bad: int in [n, n + 5, -1]:
				var other: PackedVector3Array = lib_b.build_mesh_sized(gen, bad, s).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				assert_bool(other == zero).override_failure_message("%s shape %d should draw shape 0" % [gen, bad]).is_true()
			if n > 1:
				var one: PackedVector3Array = lib_a.build_mesh_sized(gen, 1, s).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				assert_bool(one == zero).override_failure_message("%s shapes 0 and 1 are the same mesh" % gen).is_false()


func test_factory_props_are_flat_shaded_and_stand_on_their_origin() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for gen: StringName in DESIGN_TARGET.keys():
		for v: int in range(int(LowPolyFactory.SHAPE_COUNT[gen])):
			var mesh: ArrayMesh = lib.build_mesh(gen, v)
			var arrays: Array = mesh.surface_get_arrays(0)
			var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var smooth: int = 0
			for i: int in range(0, nrm.size(), 3):
				if not (nrm[i].is_equal_approx(nrm[i + 1]) and nrm[i].is_equal_approx(nrm[i + 2])):
					smooth += 1
			assert_int(smooth).override_failure_message("%s v%d has %d smooth triangles" % [gen, v, smooth]).is_equal(0)
			var box: AABB = mesh.get_aabb()
			if _rotating(gen, v):
				# 돌아가는 부품: 원점 = 회전축(x-y 가운데, 얇은 z)
				var c: Vector3 = box.get_center()
				assert_float(absf(c.x)).override_failure_message("%s v%d centre x" % [gen, v]).is_less(0.02 * box.size.x)
				assert_float(absf(c.y)).override_failure_message("%s v%d centre y" % [gen, v]).is_less(0.02 * box.size.y)
				assert_float(box.size.z).is_less(0.25 * box.size.x)
				continue
			# 원점 = 바닥 가운데: 맨 아래 y = 0, 땅에 닿는 꼭짓점(y < 0.03)의 발자국이 원점을 둘러싼다
			assert_float(box.position.y).override_failure_message("%s v%d bottom" % [gen, v]).is_equal_approx(0.0, 0.001)
			var foot := AABB()
			var first: bool = true
			for q: Vector3 in pos:
				if q.y < 0.03:
					if first:
						foot = AABB(q, Vector3.ZERO)
						first = false
					else:
						foot = foot.expand(q)
			assert_bool(not first and foot.position.x < 0.0 and foot.end.x > 0.0 and foot.position.z < 0.0 and foot.end.z > 0.0) \
					.override_failure_message("%s v%d footprint %s does not surround the origin" % [gen, v, foot]).is_true()
			# 가운데: 좌우는 거의 대칭(≤ 10 %), 앞뒤는 앞으로 나온 것(디딤판·흩어진 상자·날개 축)만큼 ≤ 32 %
			var fc: Vector3 = foot.get_center()
			assert_float(absf(fc.x)).override_failure_message("%s v%d footprint centre x %.2f" % [gen, v, fc.x]).is_less_equal(0.1 * foot.size.x)
			assert_float(absf(fc.z)).override_failure_message("%s v%d footprint centre z %.2f" % [gen, v, fc.z]).is_less_equal(0.32 * foot.size.z)


func test_state_pairs_differ_in_shape_not_only_colour() -> void:
	var p := LowPolyPalette.from_theme(W2_THEME)
	var lib := ProceduralAssetLibrary.raw(p)
	# 램프: 꺼짐 = 닫힌 갓(꺼진 장치 색 아랫면 뚜껑 — 빛 구 없음) · 켜짐 = 빛 구(accent)가 기둥 위에 드러남
	var lamp_off: ArrayMesh = lib.build_mesh(&"factory_lamp", 0)
	var lamp_on: ArrayMesh = lib.build_mesh(&"factory_lamp", 1)
	assert_int(_count_colour(lamp_off, p.accent, 1.5)).is_equal(0)
	assert_int(_count_colour(lamp_on, p.accent, 1.5)).is_greater(20)
	assert_int(_count_facing(lamp_off, LowPolyFactory.DEVICE_OFF, Vector3.DOWN)).is_greater(0)
	assert_int(_count_colour(lamp_on, LowPolyFactory.DEVICE_OFF, 0.0)).is_equal(0)
	# 선반: 정리됨 = 상자가 모두 선반 안(앞 −Z로 나오지 않음) · 어지러움 = 앞 바닥에 흩어진 상자
	assert_int(_count_where(lib.build_mesh(&"factory_shelf", 0), func(q: Vector3) -> bool: return q.z < -0.36)).is_equal(0)
	assert_int(_count_where(lib.build_mesh(&"factory_shelf", 1), func(q: Vector3) -> bool: return q.z < -0.6 and q.y < 0.5)).is_greater(20)
	# 컨베이어: 멈춤 = 가는 화살표 · 돎 = 넓은 화살표(accent) + 가장자리 청록 불빛
	var stopped: ArrayMesh = lib.build_mesh(&"factory_conveyor", 0)
	var running: ArrayMesh = lib.build_mesh(&"factory_conveyor", 1)
	var arrow_y: float = LowPolyFactory.CONVEYOR_TOP + 0.004
	var still_w: float = _x_span(stopped, func(q: Vector3) -> bool: return absf(q.y - arrow_y) < 0.001)
	var run_w: float = _x_span(running, func(q: Vector3) -> bool: return absf(q.y - arrow_y) < 0.001)
	assert_float(run_w).is_greater(still_w * 1.3)
	assert_int(_count_colour(stopped, p.accent, 0.0)).is_equal(0)
	assert_int(_count_colour(running, p.accent, 0.0)).is_greater(0)
	assert_int(_count_colour(stopped, LowPolyFactory.TEAL, 0.0)).is_equal(0)
	assert_int(_count_colour(running, LowPolyFactory.TEAL, 0.0)).is_greater(0)
	# 충전기: 꺼짐 = 플러그(accent)가 발판 앞에 내려감 · 켜짐 = 플러그가 소켓 높이 + 팔 밑 빛 띠(켜진 장치 색)
	var ch_off: ArrayMesh = lib.build_mesh(&"factory_charger", 0)
	var ch_on: ArrayMesh = lib.build_mesh(&"factory_charger", 1)
	assert_float(_max_y_of(ch_off, p.accent)).is_less(0.3)
	assert_float(_max_y_of(ch_on, p.accent)).is_greater(0.8)
	assert_int(_count_colour(ch_off, LowPolyFactory.DEVICE_ON, 0.0)).is_equal(0)
	assert_float(_max_y_of(ch_on, LowPolyFactory.DEVICE_ON)).is_greater(1.2)


func test_windmill_blades_turn_about_the_tower_axis_without_touching_it() -> void:
	var lib := ProceduralAssetLibrary.raw()
	var tower: ArrayMesh = lib.build_mesh(&"factory_windmill", 0)
	var blades: ArrayMesh = lib.build_mesh(&"factory_windmill", 1)
	var bb: AABB = blades.get_aabb()
	var r: float = LowPolyFactory.WINDMILL_BLADE_RADIUS
	assert_float(bb.size.x).is_equal_approx(2.0 * r, 0.02)
	assert_float(bb.size.y).is_equal_approx(2.0 * r, 0.02)
	# 날개 4장이 90°마다 같은 모양 — 마커를 돌려도 실루엣이 같은 원 안
	var max_reach: float = 0.0
	for q: Vector3 in blades.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		max_reach = maxf(max_reach, Vector2(q.x, q.y).length())
	assert_float(max_reach).is_less_equal(r + 0.01)
	var axis: Vector3 = LowPolyFactory.WINDMILL_AXIS
	# 날개 끝이 가장 낮을 때도 점프한 보코 머리 위
	assert_float(axis.y - max_reach).is_greater_equal(PlayerTuning.BODY_HEIGHT + PlayerTuning.JUMP_HEIGHT)
	# 탑에서 날개가 도는 원판(축에서 0.3 m ~ 반지름) 안에 드는 꼭짓점은 모두 날개 뒤(+Z) — 돌아도 닿지 않는다
	var blade_back: float = axis.z + bb.end.z
	var shaft_hits: int = 0
	for q2: Vector3 in tower.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var d: float = Vector2(q2.x, q2.y - axis.y).length()
		if d > 0.3 and d < max_reach + 0.05:
			assert_float(q2.z).override_failure_message("tower vertex %s inside the blade disc" % q2).is_greater(blade_back + 0.03)
		if d < 0.15 and q2.z < axis.z:
			shaft_hits += 1
	# 회전축 꼭지가 날개 자리를 지나 앞으로 나와 있다(날개가 축에 꽂혀 보인다)
	assert_int(shaft_hits).is_greater(0)
	assert_float(axis.z).is_less(LowPolyFactory.WINDMILL_HEAD_FRONT_Z)


func test_size_argument_sets_gear_radius_and_conveyor_length() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for radius: float in [0.4, 1.2, 2.5, 4.0]:
		var g: AABB = lib.build_mesh_sized(&"factory_gear", 0, radius).get_aabb()
		assert_float(g.size.x).override_failure_message("gear %.1f" % radius).is_equal_approx(2.0 * radius, 0.02 * radius)
	assert_float(lib.build_mesh(&"factory_gear").get_aabb().size.x).is_equal_approx(2.0 * LowPolyFactory.GEAR_DEFAULT_RADIUS, 0.03)
	assert_float(lib.build_mesh_sized(&"factory_gear", 0, 30.0).get_aabb().size.x).is_equal_approx(8.0, 0.1)
	assert_float(lib.build_mesh_sized(&"factory_gear", 0, 0.1).get_aabb().size.x).is_equal_approx(0.8, 0.02)
	for length: float in [2.0, 4.0, 7.5, 16.0]:
		for v: int in range(2):
			var mesh: ArrayMesh = lib.build_mesh_sized(&"factory_conveyor", v, length)
			var c: AABB = mesh.get_aabb()
			assert_float(c.size.z).override_failure_message("conveyor %.1f" % length).is_equal_approx(length, 0.01)
			# 낮은 띠: 맨 위 ≤ 계단 자동 오름 — 옆 어디서나 걸어 올라선다
			assert_float(c.end.y).is_less_equal(PlayerTuning.STEP_HEIGHT)
			# 띠 윗면(CONVEYOR_TOP)이 길이 내내 끊기지 않는다
			assert_float(_largest_top_gap(mesh, LowPolyFactory.CONVEYOR_TOP, length)).override_failure_message("belt gap %.1f" % length) \
					.is_less(0.05)
	assert_float(lib.build_mesh(&"factory_conveyor").get_aabb().size.z).is_equal_approx(LowPolyFactory.CONVEYOR_DEFAULT_LENGTH, 0.01)
	assert_float(lib.build_mesh_sized(&"factory_conveyor", 1, 99.0).get_aabb().size.z).is_equal_approx(16.0, 0.01)
	# 크기를 받지 않는 공장 키 = 크기 무시(같은 메시)
	assert_object(lib.build_mesh_sized(&"factory_hall", 0, 3.0)).is_same(lib.build_mesh(&"factory_hall", 0))


func test_front_is_minus_z_and_stacks_grow_by_tier() -> void:
	var p := LowPolyPalette.from_theme(W2_THEME)
	var lib := ProceduralAssetLibrary.raw(p)
	# 홀: 청록 창(앞면 큰 창 · 박공 햇살 창)이 앞 벽(−Z) 앞에 있다 — 뒤 벽에는 없다
	var hall: ArrayMesh = lib.build_mesh(&"factory_hall")
	var front_z: float = -LowPolyFactory.HALL_DEPTH * 0.5
	assert_int(_count_colour_where(hall, LowPolyFactory.TEAL, func(q: Vector3) -> bool: return q.z < front_z + 0.01)).is_greater(20)
	assert_int(_count_colour_where(hall, LowPolyFactory.TEAL, func(q: Vector3) -> bool: return q.z > -front_z - 0.01)).is_equal(0)
	# 선반: 뒤판이 +Z(앞 −Z가 열린 쪽) · 충전기: 기둥이 뒤(+Z), 발판이 앞
	assert_float(_max_y_of(lib.build_mesh(&"factory_charger", 0), p.tile_top)).is_greater(1.3)
	var col_z: float = _mean_z_of(lib.build_mesh(&"factory_charger", 0), p.tile_top)
	assert_float(col_z).is_greater(0.2)
	# 컨베이어 화살표 V: 꼭짓점이 양 팔보다 앞(−Z). 기본 길이 4 m = 화살표 4개(가운데 z −1.2 · −0.4 · 0.4 · 1.2) — z 0.4의 하나만 본다
	var arrow_y: float = LowPolyFactory.CONVEYOR_TOP + 0.004
	var mesh: ArrayMesh = lib.build_mesh(&"factory_conveyor", 1)
	var tip_z: float = INF
	var arm_z: float = -INF
	for q: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(q.y - arrow_y) < 0.001 and q.z > 0.1 and q.z < 0.85:
			if absf(q.x) < 0.01:
				tip_z = minf(tip_z, q.z)
			elif absf(q.x) > 0.3:
				arm_z = maxf(arm_z, q.z)
	assert_float(tip_z).is_less(arm_z)
	# 상자 더미: 1·2·3단 — 높이가 단마다 는다(표 밖 번호 = 1단)
	var h: Array[float] = []
	for v: int in range(4):
		h.append(lib.build_mesh(&"factory_crate_stack", v).get_aabb().size.y)
	assert_float(h[1]).is_greater(h[0] + 0.5)
	assert_float(h[2]).is_greater(h[1] + 0.5)
	assert_float(h[3]).is_equal_approx(h[0], 0.0001)


func test_collision_follows_the_recommended_shape_via_hub_props() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for key: String in SPEC.keys():
		var row: Array = SPEC[key]
		var gen: StringName = StringName(key.trim_prefix("core.mesh."))
		var collides: Array = row[3]
		for v: int in range(int(row[2])):
			if not bool(collides[mini(v, collides.size() - 1)]):
				continue
			var scene: Node3D = _marker_scene()
			var placer := HubProps.from_key_table(_table, lib)
			var r: Dictionary = placer.apply([{"marker": "Spot", "asset": key, "variant": str(v), "collide": true}], scene)
			assert_array(r["warnings"] as PackedStringArray).override_failure_message(key).is_empty()
			var body: StaticBody3D = scene.get_node_or_null(NodePath("Spot/HubProp0_%s/Body" % gen)) as StaticBody3D
			assert_object(body).override_failure_message("%s v%d has no collision body" % [key, v]).is_not_null()
			if body == null:
				continue
			assert_int(body.collision_layer).is_equal(PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
			assert_int(body.get_child_count()).is_equal(1)
			var shape: Shape3D = (body.get_child(0) as CollisionShape3D).shape
			var mesh_box: AABB = lib.build_mesh(gen, v).get_aabb()
			var pts: PackedVector3Array = PackedVector3Array()
			if shape is ConvexPolygonShape3D:
				pts = (shape as ConvexPolygonShape3D).points
			elif shape is ConcavePolygonShape3D:
				pts = (shape as ConcavePolygonShape3D).get_faces()
			assert_int(pts.size()).override_failure_message("%s v%d shape %s" % [key, v, shape]).is_greater(3)
			var shape_box := AABB(pts[0], Vector3.ZERO)
			for q: Vector3 in pts:
				shape_box = shape_box.expand(q)
			# 충돌이 보이는 모양을 덮는다(꼭짓점 그대로 — 바깥 상자가 같다)
			assert_bool(shape_box.position.is_equal_approx(mesh_box.position) and shape_box.end.is_equal_approx(mesh_box.end)) \
					.override_failure_message("%s v%d shape %s != mesh %s" % [key, v, shape_box, mesh_box]).is_true()
			if gen == &"factory_conveyor":
				# §9.8 = trimesh(낮은 띠 — 위를 걷는다, 띠 사이 홈까지). CR-WA1을 P5-WB가 배치기 표에 넣어 조였다 — 볼록 껍질이면 실패. 위는 계단 높이 아래
				assert_bool(shape is ConcavePolygonShape3D).override_failure_message("conveyor should be a trimesh").is_true()
				assert_float(shape_box.end.y).is_less_equal(PlayerTuning.STEP_HEIGHT)
			else:
				assert_bool(shape is ConvexPolygonShape3D).override_failure_message("%s should be a hull" % key).is_true()
	# 크기 인수가 배치기를 거쳐 생성기에 닿는다 · 크기를 받지 않는 공장 키에 크기 = 경고 후 무시
	var scene2: Node3D = _marker_scene()
	var r2: Dictionary = HubProps.from_key_table(_table, lib).apply([
		{"marker": "Spot", "asset": "core.mesh.factory_conveyor", "variant": "1/8", "collide": false},
		{"marker": "Spot", "asset": "core.mesh.factory_lamp", "variant": "1/3", "collide": false},
	], scene2)
	var conv := scene2.get_node(^"Spot/HubProp0_factory_conveyor/Mesh") as MeshInstance3D
	assert_float(conv.mesh.get_aabb().size.z).is_equal_approx(8.0, 0.01)
	assert_int((r2["warnings"] as PackedStringArray).size()).is_equal(1)
	assert_str((r2["warnings"] as PackedStringArray)[0]).contains("takes no size")


func test_world_palette_roles_and_fixed_helper_colours() -> void:
	var w2 := LowPolyPalette.from_theme(W2_THEME)
	var w1 := LowPolyPalette.new()
	var lib2 := ProceduralAssetLibrary.raw(w2)
	var lib1 := ProceduralAssetLibrary.raw(w1)
	# 역할색: 홀 몸 = tile_top · 받침 = tile_side · 지붕 = accent · 통풍구 방울 = fog 쪽 흰빛 — 월드가 바뀌면 함께 바뀐다
	for pair: Array in [[lib2, w2], [lib1, w1]]:
		var lib: ProceduralAssetLibrary = pair[0]
		var pal: LowPolyPalette = pair[1]
		var hall: ArrayMesh = lib.build_mesh(&"factory_hall")
		assert_int(_count_colour(hall, pal.tile_top, 0.0)).is_greater(30)
		assert_int(_count_colour(hall, pal.tile_side, 0.0)).is_greater(10)
		assert_int(_count_colour(hall, pal.accent, 0.0)).is_greater(10)
		assert_int(_count_colour(lib.build_mesh(&"factory_bubble_vent"), LowPolyPalette.WHITE_SOFT.lerp(pal.fog, 0.4), 1.8)).is_greater(40)
		# 보조색(놋쇠 · 청록)은 팔레트와 무관하게 그대로
		assert_int(_count_colour(hall, LowPolyFactory.BRASS, 0.0)).is_greater(30)
		assert_int(_count_colour(lib.build_mesh(&"factory_gear"), LowPolyFactory.BRASS, -INF)).is_greater(100)
	assert_int(_count_colour(lib1.build_mesh(&"factory_hall"), w2.tile_top, 0.0)).is_equal(0)


# ------------------------------------------------------------------------------------------------
static func _sizes(gen: StringName) -> Array[float]:
	var out: Array[float] = [0.0]
	if ProceduralAssetLibrary.is_sized(gen):
		var spec: Dictionary = ProceduralAssetLibrary.SIZED[gen]
		out.append(float(spec["min"]))
		out.append(float(spec["max"]))
	return out


static func _rotating(gen: StringName, v: int) -> bool:
	return gen == &"factory_gear" or (gen == &"factory_windmill" and v == 1)


func _marker_scene() -> Node3D:
	var root := Node3D.new()
	root.name = "Hub"
	var m := Marker3D.new()
	m.name = "Spot"
	root.add_child(m)
	return auto_free(root)


static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) <= COLOR_TOL and absf(a.g - b.g) <= COLOR_TOL and absf(a.b - b.b) <= COLOR_TOL


## colour 정점 중 y > above인 것의 수
static func _count_colour(mesh: Mesh, colour: Color, above: float) -> int:
	return _count_colour_where(mesh, colour, func(q: Vector3) -> bool: return q.y > above)


static func _count_colour_where(mesh: Mesh, colour: Color, keep: Callable) -> int:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var n: int = 0
	for i: int in range(v.size()):
		if _same(c[i], colour) and bool(keep.call(v[i])):
			n += 1
	return n


## colour 삼각형 중 법선이 dir 쪽(내적 > 0.9)인 것의 수
static func _count_facing(mesh: Mesh, colour: Color, dir: Vector3) -> int:
	var arrays: Array = mesh.surface_get_arrays(0)
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var n: int = 0
	for i: int in range(0, nrm.size(), 3):
		if _same(c[i], colour) and nrm[i].dot(dir) > 0.9:
			n += 1
	return n


static func _count_where(mesh: Mesh, keep: Callable) -> int:
	var n: int = 0
	for q: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if bool(keep.call(q)):
			n += 1
	return n


static func _x_span(mesh: Mesh, keep: Callable) -> float:
	var lo: float = INF
	var hi: float = -INF
	for q: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if bool(keep.call(q)):
			lo = minf(lo, q.x)
			hi = maxf(hi, q.x)
	return hi - lo if hi >= lo else 0.0


static func _max_y_of(mesh: Mesh, colour: Color) -> float:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var best: float = -INF
	for i: int in range(v.size()):
		if _same(c[i], colour):
			best = maxf(best, v[i].y)
	return best


static func _mean_z_of(mesh: Mesh, colour: Color) -> float:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var total: float = 0.0
	var n: int = 0
	for i: int in range(v.size()):
		if _same(c[i], colour):
			total += v[i].z
			n += 1
	return total / float(n) if n > 0 else 0.0


## 높이 top에서 위를 보는 면들의 z 구간 → 길이 안 가장 큰 빈틈
static func _largest_top_gap(mesh: Mesh, top: float, length: float) -> float:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var spans: Array[Vector2] = []
	for i: int in range(0, v.size(), 3):
		if nrm[i].y > 0.99 and absf(v[i].y - top) < 0.001 and absf(v[i + 1].y - top) < 0.001:
			spans.append(Vector2(minf(v[i].z, minf(v[i + 1].z, v[i + 2].z)), maxf(v[i].z, maxf(v[i + 1].z, v[i + 2].z))))
	if spans.is_empty():
		return length
	spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var reach: float = -length * 0.5 + 0.05
	var gap: float = 0.0
	for s: Vector2 in spans:
		if s.x > reach:
			gap = maxf(gap, s.x - reach)
		reach = maxf(reach, s.y)
	return maxf(gap, (length * 0.5 - 0.05) - reach)
