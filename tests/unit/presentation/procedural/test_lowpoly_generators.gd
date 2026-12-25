extends GdUnitTestSuite
## 절차 로우폴리 생성기 단위 테스트(ADR-0010 결정 1·2, PERFORMANCE_PLAN §5.6): 플랫 셰이딩·결정성·팔레트·캐시·MultiMesh 흩뿌리기·자산 키 표 연결.
## 실물 생성기만(대역 없음).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"


func test_every_triangle_is_flat_shaded_and_faces_outward_for_closed_shapes() -> void:
	var b := LowPolyMeshBuilder.new()
	b.add_box(Vector3(1, 2, 3), Vector3.ZERO, 0.0)
	b.add_box(Vector3(1, 1, 1), Vector3(5, 0, 0), 0.2)
	b.add_sphere(Vector3(0.5, 0.5, 0.5), 8, 4, Vector3(0, 5, 0))
	b.add_rounded_box(Vector3(0.6, 0.6, 0.6), Vector3(0, -5, 0), 3.2, 12, 6)
	var mesh: ArrayMesh = b.commit()
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var centers: Array[Vector3] = [Vector3.ZERO, Vector3(5, 0, 0), Vector3(0, 5, 0), Vector3(0, -5, 0)]
	var bad_flat: int = 0
	var bad_out: int = 0
	for i: int in range(0, v.size(), 3):
		if not (n[i].is_equal_approx(n[i + 1]) and n[i].is_equal_approx(n[i + 2])):
			bad_flat += 1
		var c: Vector3 = (v[i] + v[i + 1] + v[i + 2]) / 3.0
		var nearest: Vector3 = centers[0]
		for cc: Vector3 in centers:
			if cc.distance_to(c) < nearest.distance_to(c):
				nearest = cc
		if n[i].dot(c - nearest) <= 0.0:
			bad_out += 1
		# Godot 앞면 = 시계 방향: (v1-v0)×(v2-v0)는 법선과 반대
		var geo: Vector3 = (v[i + 1] - v[i]).cross(v[i + 2] - v[i])
		if geo.dot(n[i]) >= 0.0:
			bad_out += 1
	assert_int(bad_flat).is_equal(0)
	assert_int(bad_out).is_equal(0)
	assert_int(LowPolyMeshBuilder.count_triangles(mesh)).is_equal(12 + 44 + (8 * 2 + 8 * 2 * 2) + (12 * 2 + 12 * 2 * 4))


func test_generators_are_deterministic_per_variant() -> void:
	var lib_a := ProceduralAssetLibrary.new()
	var lib_b := ProceduralAssetLibrary.new()
	for gen: StringName in lib_a.mesh_generators():
		var a: PackedVector3Array = lib_a.build_mesh(gen, 1).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var b: PackedVector3Array = lib_b.build_mesh(gen, 1).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert_bool(a == b).override_failure_message("%s not deterministic" % gen).is_true()


func test_palette_from_theme_reads_hex_and_falls_back_to_w1_defaults() -> void:
	var p := LowPolyPalette.from_theme({"tile_top": "#9FB2C4", "accent": Color("#FF8C42"), "fog": "not-a-color"})
	assert_str(p.tile_top.to_html(false)).is_equal("9fb2c4")
	assert_str(p.accent.to_html(false)).is_equal("ff8c42")
	assert_str(p.fog.to_html(false)).is_equal(String(LowPolyPalette.DEFAULT_THEME["fog"]).trim_prefix("#").to_lower())
	assert_str(p.sky_top.to_html(false)).is_equal(String(LowPolyPalette.DEFAULT_THEME["sky_top"]).trim_prefix("#").to_lower())
	# 소품 색은 팔레트에서 계산된다 — 월드가 바뀌면 같은 생성기가 다른 색
	var w1 := LowPolyPalette.new()
	assert_bool(p.foliage().is_equal_approx(w1.foliage())).is_false()


func test_library_caches_one_mesh_per_generator_variant_and_shares_material() -> void:
	var lib := ProceduralAssetLibrary.new()
	var m1: ArrayMesh = lib.build_mesh(&"tree_round", 0)
	var m2: ArrayMesh = lib.build_mesh(&"tree_round", 0)
	var m3: ArrayMesh = lib.build_mesh(&"tree_round", 1)
	assert_object(m1).is_same(m2)
	assert_object(m1).is_not_same(m3)
	assert_object(m1.surface_get_material(0)).is_same(lib.build_mesh(&"rock_small").surface_get_material(0))
	assert_object(lib.build_mesh(&"no_such_generator")).is_null()
	lib.set_palette(LowPolyPalette.from_theme({"tile_top": "#5DB88A"}))
	assert_int(lib.cached_count()).is_equal(0)
	assert_object(lib.build_mesh(&"tree_round", 0)).is_not_same(m1)


func test_generator_of_source_strings() -> void:
	assert_str(String(ProceduralAssetLibrary.generator_of("procedural:tree_pine"))).is_equal("tree_pine")
	assert_str(String(ProceduralAssetLibrary.generator_of("res://assets/x.ogg"))).is_equal("")
	assert_str(String(ProceduralAssetLibrary.generator_of("procedural:"))).is_equal("")


func test_prop_scatter_groups_by_generator_and_16m_chunk_into_multimeshes() -> void:
	var lib := ProceduralAssetLibrary.new()
	var placements: Array[Dictionary] = []
	for i: int in range(10):
		placements.append({"generator": &"tree_round", "transform": Transform3D(Basis(), Vector3(float(i), 0, 1))})
	for i: int in range(6):
		placements.append({"generator": &"tree_round", "transform": Transform3D(Basis(), Vector3(20.0 + float(i), 0, 1)),
				"color": "#FFE27A"})
	placements.append({"generator": &"rock_small", "variant": 2, "transform": Transform3D(Basis(), Vector3(1, 0, -3))})
	placements.append({"generator": &"unknown_thing", "transform": Transform3D()})
	var root: Node3D = PropScatter.build(lib, placements, 16.0, 60.0)
	var mmis: Array[MultiMeshInstance3D] = []
	var meshes: int = 0
	for c: Node in root.get_children():
		if c is MultiMeshInstance3D:
			mmis.append(c as MultiMeshInstance3D)
		if c is MeshInstance3D:
			meshes += 1
	# tree 덩어리 (0,0)·(1,0) + rock (0,-1) = 3, 모르는 생성기는 건너뜀, 칸마다 MeshInstance3D 없음(NODE-1)
	assert_int(mmis.size()).is_equal(3)
	assert_int(meshes).is_equal(0)
	var total: int = 0
	var colored: int = 0
	for m: MultiMeshInstance3D in mmis:
		total += m.multimesh.instance_count
		if m.multimesh.use_colors:
			colored += 1
		assert_float(m.visibility_range_end).is_equal(60.0)
		assert_object(m.multimesh.mesh).is_same(lib.build_mesh(StringName(String(m.name).split("_v")[0].trim_prefix("MM_")),
				int(String(m.name).split("_v")[1].split("_")[0])))
	assert_int(total).is_equal(17)
	assert_int(colored).is_equal(1)
	assert_int(PropScatter.count_triangles(root)).is_equal(
			LowPolyMeshBuilder.count_triangles(lib.build_mesh(&"tree_round")) * 16 + LowPolyMeshBuilder.count_triangles(lib.build_mesh(&"rock_small", 2)))
	root.free()


## 굳히기: 모양이 여럿이어도 재질마다 표면 하나 · 삼각형은 그대로 · 자리와 법선이 옮겨진다. 나누지 않는 흩뿌림 = 모양마다 MultiMesh 하나
func test_fuse_makes_one_mesh_and_keeps_every_triangle() -> void:
	var lib := ProceduralAssetLibrary.new()
	var turned := Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * 2.0), Vector3(30.0, 0.0, 0.0))
	var placements: Array[Dictionary] = [{"generator": &"tree_round", "transform": Transform3D(Basis(), Vector3(-30.0, 0.0, -30.0))},
			{"generator": &"rock_small", "variant": 2, "transform": turned}, {"generator": &"unknown_thing", "transform": Transform3D()}]
	var spots: Array[Transform3D] = [Transform3D(Basis(), Vector3(0.0, -5.0, 0.0)), Transform3D(Basis(), Vector3(0.0, -9.0, 0.0))]
	var node: MeshInstance3D = auto_free(PropScatter.fuse(lib, placements, [{"mesh": lib.build_mesh(&"rock_large"), "spots": spots}]))
	assert_int(node.mesh.get_surface_count()).is_equal(1)
	assert_int(LowPolyMeshBuilder.count_triangles(node.mesh)).is_equal(LowPolyMeshBuilder.count_triangles(lib.build_mesh(&"tree_round"))
			+ LowPolyMeshBuilder.count_triangles(lib.build_mesh(&"rock_small", 2)) + 2 * LowPolyMeshBuilder.count_triangles(lib.build_mesh(&"rock_large")))
	var box: AABB = node.mesh.get_aabb()
	assert_float(box.position.x).is_less(-29.0)
	assert_float(box.end.x).is_greater(30.0)
	assert_float(box.position.y).is_less(-8.9)
	for n: Vector3 in (node.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL] as PackedVector3Array):
		assert_float(n.length()).is_equal_approx(1.0, 0.01)
	var far: Array[Dictionary] = [{"generator": &"tree_round", "transform": Transform3D(Basis(), Vector3(-30.0, 0.0, -30.0))},
			{"generator": &"tree_round", "transform": Transform3D(Basis(), Vector3(30.0, 0.0, 30.0))}]
	var whole: Node3D = auto_free(PropScatter.build(lib, far, PropScatter.ONE_CHUNK))
	assert_int(whole.get_child_count()).is_equal(1)


func test_scatter_disc_is_deterministic_and_keeps_clear_areas_empty() -> void:
	var clear: Array[Vector3] = [Vector3(0, 0, 6), Vector3(10, -4, 3)]
	var a: Array[Dictionary] = PropScatter.scatter_disc({&"tree_round": 30, &"flower": 40}, 20.0, 99, clear)
	var b: Array[Dictionary] = PropScatter.scatter_disc({&"tree_round": 30, &"flower": 40}, 20.0, 99, clear)
	assert_int(a.size()).is_equal(70)
	for i: int in range(a.size()):
		var xa: Transform3D = a[i]["transform"]
		var xb: Transform3D = b[i]["transform"]
		assert_bool(xa.is_equal_approx(xb)).is_true()
		var o: Vector3 = xa.origin
		assert_float(Vector2(o.x, o.z).length()).is_less_equal(20.0)
		for c: Vector3 in clear:
			assert_float(Vector2(o.x - c.x, o.z - c.y).length()).is_greater_equal(c.z)


func test_island_top_is_flat_walkable_plane_at_y0() -> void:
	var lib := ProceduralAssetLibrary.new()
	for gen: StringName in [&"island_hub", &"island_chunk"]:
		var arrays: Array = lib.build_mesh(gen).surface_get_arrays(0)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var top_faces: int = 0
		var max_y: float = -INF
		for i: int in range(0, v.size(), 3):
			max_y = maxf(max_y, maxf(v[i].y, maxf(v[i + 1].y, v[i + 2].y)))
			if n[i].dot(Vector3.UP) > 0.999:   # 법선은 엔진이 압축 저장(8면체 16비트) — 근사 비교
				top_faces += 1
				assert_float(v[i].y).is_equal_approx(0.0, 0.0001)
		assert_float(max_y).is_equal_approx(0.0, 0.0001)
		assert_int(top_faces).is_greater(10)


func test_asset_keys_file_is_valid_and_every_procedural_source_has_a_generator() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	var parsed: Result = AssetKeyTable.from_dict(j.data)
	assert_bool(parsed.ok).override_failure_message(str(parsed.error.message if not parsed.ok else "")).is_true()
	var table: AssetKeyTable = parsed.value
	var lib := ProceduralAssetLibrary.new()
	var mesh_gens: Dictionary = {}
	for key: String in table.keys():
		var source: String = table.get_source(key)
		var kind: String = table.get_kind(key)
		if not source.begins_with("procedural:"):
			assert_bool(ResourceLoader.exists(source)).override_failure_message("%s → %s missing" % [key, source]).is_true()
			continue
		var gen: StringName = ProceduralAssetLibrary.generator_of(source)
		if kind == "rig":
			assert_bool(ProceduralAssetLibrary.RIG_SOURCES.has(gen)).override_failure_message(key).is_true()
		elif kind == "fx":
			# (P4-W) 효과 키 = 입자 효과 생성기(ProceduralFx — 메시 아님)
			assert_bool(ProceduralFx.has_effect(gen)).override_failure_message(key).is_true()
		else:
			assert_bool(lib.has_mesh(gen)).override_failure_message(key).is_true()
			mesh_gens[gen] = true
	# 반대 방향: 생성기마다 자산 키가 있다(키 없이 쓰이는 생성기 없음)
	for gen2: StringName in lib.mesh_generators():
		assert_bool(mesh_gens.has(gen2)).override_failure_message("generator %s has no core.mesh key" % gen2).is_true()
	var rig_sources: Dictionary = {}
	for key2: String in table.keys():
		if table.get_kind(key2) == "rig":
			rig_sources[table.get_source(key2)] = true
	for src: StringName in ProceduralAssetLibrary.RIG_SOURCES:
		assert_bool(rig_sources.has("procedural:" + String(src))).override_failure_message(String(src)).is_true()


## (P4-FH RB-14 — GAME_DESIGN §4.2.3·§7.5 R2-013) 보석 = 덤불(짝수)·받침대(홀수) **속에 박힌** 결정 + 위 **손 아이콘 말풍선**(앞뒤·좌우 네 쪽에서 보임),
## 동전 = 손 표시 없음. 그려진 삼각형(정점 색·높이·법선)으로 본다 — 떠 있는 결정만 있던 모양(R-β RB-14)으로 되돌리면 실패
func test_gem_sits_in_a_bush_or_pedestal_under_a_hand_cue() -> void:
	var p := LowPolyPalette.new()
	for variant: int in [0, 1]:
		var tris: Array[Dictionary] = _triangles(LowPolyPuzzle.piece_gem(p, variant).commit())
		var nest: Array[Color] = [p.foliage(), p.foliage_light()]
		if variant == 1:
			nest = [p.rock(), p.rock_dark()]
		var nest_lo: float = INF
		var nest_hi: float = -INF
		var hand_normals: Array[Vector3] = []
		var hand_lo: float = INF
		for t: Dictionary in tris:
			var c: Color = t["color"]
			if _color_in(c, nest):
				nest_lo = minf(nest_lo, float(t["lo"]))
				nest_hi = maxf(nest_hi, float(t["hi"]))
			if _near(c, LowPolyPuzzle.HAND_CUE_HAND):
				hand_lo = minf(hand_lo, float(t["lo"]))
				var n: Vector3 = t["normal"]
				if not hand_normals.any(func(m: Vector3) -> bool: return m.dot(n) > 0.99):
					hand_normals.append(n)
		var what: String = "gem#%d" % variant
		assert_float(nest_lo).override_failure_message("%s nest does not sit on the tile (lowest %f)" % [what, nest_lo]).is_less_equal(0.02)
		assert_float(nest_hi).override_failure_message("%s nest does not wrap the crystal (top %f)" % [what, nest_hi]) \
				.is_greater_equal(LowPolyPuzzle.NEST_TOP - 0.02)
		assert_float(hand_lo).override_failure_message("%s hand cue is not above the crystal" % what).is_greater(0.6)
		for want: Vector3 in [Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]:
			assert_bool(hand_normals.any(func(m: Vector3) -> bool: return m.dot(want) > 0.99)) \
					.override_failure_message("%s hand cue not visible from %s" % [what, str(want)]).is_true()
	# 동전에는 손 표시가 없다(밟으면 모이는 것)
	for t2: Dictionary in _triangles(LowPolyPuzzle.piece_coin(p, 0).commit()):
		assert_bool(_near(t2["color"] as Color, LowPolyPuzzle.HAND_CUE_HAND)).is_false()


static func _color_in(c: Color, list: Array[Color]) -> bool:
	for x: Color in list:
		if _near(c, x):
			return true
	return false


## 정점 색은 메시 안에서 8비트로 줄 수 있다 — 2/255 안이면 같은 색
static func _near(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) <= 0.008 and absf(a.g - b.g) <= 0.008 and absf(a.b - b.b) <= 0.008


## 메시 삼각형 목록 {color, normal, lo, hi}(정점 색은 삼각형마다 같다 — 플랫)
static func _triangles(mesh: ArrayMesh) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var col: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i: int in range(0, v.size(), 3):
		out.append({"color": col[i], "normal": n[i], "lo": minf(v[i].y, minf(v[i + 1].y, v[i + 2].y)),
				"hi": maxf(v[i].y, maxf(v[i + 1].y, v[i + 2].y))})
	return out
