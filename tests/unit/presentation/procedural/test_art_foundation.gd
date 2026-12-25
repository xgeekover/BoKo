extends GdUnitTestSuite
## 그림 다듬기 바탕(D-193): 구운 빛 · 매끈한 법선 · 하늘 돔 · 섬 자동 꾸밈(길 · 풀 · 접지 그림자)의 약속.

const W1: Dictionary = {}
const W4: Dictionary = {"sky_top": "#3B3F9E", "sky_bottom": "#8A7BE0", "tile_top": "#D3DCEB", "tile_side": "#7A86A8", "accent": "#4DF0FF", "fog": "#5A5FB8"}


func test_bake_light_shades_undersides_and_the_foot_but_keeps_alpha_and_shape() -> void:
	var b := LowPolyMeshBuilder.new()
	b.color = Color(0.5, 0.5, 0.5, 0.4)
	b.add_box(Vector3.ONE, Vector3(0.0, 0.5, 0.0))
	var before: Array = b.commit().surface_get_arrays(0)
	var after: Array = b.bake_light(0.5).commit().surface_get_arrays(0)
	assert_bool(before[Mesh.ARRAY_VERTEX] == after[Mesh.ARRAY_VERTEX]).is_true()
	var pos: PackedVector3Array = after[Mesh.ARRAY_VERTEX]
	var nor: PackedVector3Array = after[Mesh.ARRAY_NORMAL]
	var col: PackedColorArray = after[Mesh.ARRAY_COLOR]
	var top := Color.BLACK
	var under := Color.WHITE
	var foot: float = 1.0
	var high: float = 0.0
	for i: int in range(pos.size()):
		assert_float(col[i].a).is_equal_approx(0.4, 0.01)
		if nor[i].y > 0.9:
			top = col[i]
		elif nor[i].y < -0.9:
			under = col[i]
		elif pos[i].y < 0.01:
			foot = minf(foot, col[i].get_luminance())
		else:
			high = maxf(high, col[i].get_luminance())
	assert_float(under.get_luminance()).is_less(top.get_luminance() * 0.85)
	assert_float(under.b - under.r).is_greater(top.b - top.r + 0.05)      # 그늘은 회색이 아니라 푸르게
	assert_float(foot).is_less(high * 0.85)


func test_smooth_normals_round_a_ball_and_keep_hard_corners() -> void:
	var ball := LowPolyMeshBuilder.new()
	ball.add_sphere(Vector3.ONE, 12, 8)
	ball.smooth_normals(0)
	var a: Array = ball.commit().surface_get_arrays(0)
	for i: int in range((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()):
		assert_float((a[Mesh.ARRAY_NORMAL][i] as Vector3).dot((a[Mesh.ARRAY_VERTEX][i] as Vector3).normalized())).is_greater(0.97)
	var box := LowPolyMeshBuilder.new()
	box.add_box(Vector3.ONE)
	box.smooth_normals(0, 60.0)
	for n: Vector3 in (box.commit().surface_get_arrays(0)[Mesh.ARRAY_NORMAL] as PackedVector3Array):
		assert_float(maxf(absf(n.x), maxf(absf(n.y), absf(n.z)))).is_equal_approx(1.0, 0.001)      # 90도 모서리는 그대로


func test_sky_dome_follows_the_palette_and_only_night_worlds_have_stars() -> void:
	var day := LowPolyPalette.from_theme(W1)
	var night := LowPolyPalette.from_theme(W4)
	assert_bool(SceneLook.is_night(day)).is_false()
	assert_bool(SceneLook.is_night(night)).is_true()
	var d: MeshInstance3D = auto_free(SceneLook.make_dome(day))
	var n: MeshInstance3D = auto_free(SceneLook.make_dome(night))
	assert_int(LowPolyMeshBuilder.count_triangles(n.mesh) - LowPolyMeshBuilder.count_triangles(d.mesh)).is_equal(SceneLook.STARS * 4)
	assert_int(LowPolyMeshBuilder.count_triangles(d.mesh)).is_less(600)
	var pos: PackedVector3Array = d.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var col: PackedColorArray = d.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	for i: int in range(pos.size()):
		if absf(pos[i].y) < 0.01:
			assert_str(col[i].to_html(false)).is_equal(day.sky_bottom.to_html(false))     # 지평선 = sky_bottom


func test_island_top_stays_flat_and_walkable() -> void:
	for r: float in [3.0, 24.0]:
		var mesh: ArrayMesh = LowPolyTerrain.island(LowPolyPalette.new(), r, 40 if r > 8.0 else 12, r * 0.46, 0).commit()
		var pos: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var area: float = 0.0
		for t: int in range(0, pos.size(), 3):
			if maxf(absf(pos[t].y), maxf(absf(pos[t + 1].y), absf(pos[t + 2].y))) < 0.0001:
				area += (pos[t + 1] - pos[t]).cross(pos[t + 2] - pos[t]).length() * 0.5
		assert_float(area).is_greater(PI * r * r * 0.80)      # 빈 구멍 없이 덮는다
		assert_float(mesh.get_aabb().end.y).is_equal_approx(0.0, 0.0001)


func test_hub_decor_is_deterministic_clear_of_paths_and_has_no_collision() -> void:
	var lib := ProceduralAssetLibrary.new()
	var stops: Array[Dictionary] = [{"at": Vector3(12.0, 0.0, -6.0), "radius": 0.3}, {"at": Vector3(-14.0, 0.0, 3.0), "radius": 0.3}]
	var placed: Array[Dictionary] = _placed(lib)
	var one: Node3D = auto_free(HubDecor.build(lib, &"grass", placed, stops))
	var two: Node3D = auto_free(HubDecor.build(lib, &"grass", _placed(lib), stops))
	var paths: Mesh = (one.get_node(^"Paths") as MeshInstance3D).mesh
	assert_int(LowPolyMeshBuilder.count_triangles(paths)).is_greater(60)
	assert_bool(paths.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] == (two.get_node(^"Paths") as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]).is_true()
	assert_int(one.find_children("*", "CollisionShape3D", true, false).size()).is_equal(0)
	assert_int(one.get_node(^"Scatter").get_child_count()).is_greater(5)
	for c: Node in one.get_node(^"Scatter").get_children():
		assert_bool(c.is_in_group(QualityPresets.PROP_GROUP)).is_true()
	# 접지 그림자 — 낮음 품질에서만 보이는 그룹. 늘 있는 소품의 것은 섬에 메시 하나로, 보였다 숨었다 하는 소품(changes)의 것은 그 소품과 함께
	var shadows: MeshInstance3D = one.get_node_or_null(^"ContactShadows") as MeshInstance3D
	assert_object(shadows).is_not_null()
	assert_bool(shadows.is_in_group(QualityPresets.BLOB_SHADOW_GROUP)).is_true()
	assert_object((placed[0]["holder"] as Node).get_node_or_null(^"ContactShadow")).is_null()
	var again: Array[Dictionary] = _placed(lib)
	again[0]["changes"] = true
	var three: Node3D = auto_free(HubDecor.build(lib, &"grass", again, stops))
	var own: Node = (again[0]["holder"] as Node).get_node_or_null(^"ContactShadow")
	assert_object(own).is_not_null()
	assert_bool(own.is_in_group(QualityPresets.BLOB_SHADOW_GROUP)).is_true()
	assert_int(LowPolyMeshBuilder.count_triangles((three.get_node(^"ContactShadows") as MeshInstance3D).mesh) if three.has_node(^"ContactShadows") else 0) \
			.is_less(LowPolyMeshBuilder.count_triangles(shadows.mesh))


func test_decor_kinds_of_every_style_build_small_meshes() -> void:
	for style: StringName in LowPolyDecor.KINDS:
		for spec: Array in LowPolyDecor.kinds(style):
			for v: int in range(LowPolyDecor.shape_count(spec[0])):
				var b: LowPolyMeshBuilder = LowPolyDecor.build(spec[0], LowPolyPalette.new(), v)
				assert_int(b.triangle_count()).override_failure_message("%s %d" % [spec[0], v]).is_between(2, 150)
				var box: AABB = b.commit().get_aabb()
				assert_float(box.end.y).override_failure_message(String(spec[0])).is_less(0.5)      # 보코 허리 아래(지나가도 가리지 않는다)
				assert_float(box.position.y).is_greater(-0.15)


func _placed(lib: ProceduralAssetLibrary) -> Array[Dictionary]:
	var spots: Array[Transform3D] = [Transform3D(Basis.IDENTITY, Vector3(6.0, 0.0, 9.0)), Transform3D(Basis.IDENTITY, Vector3(-7.0, 0.0, -9.0))]
	var holder: Node3D = auto_free(Node3D.new())
	return [{"generator": &"tree_round", "variant": 0, "size": 0.0, "collide": true, "mesh": lib.build_mesh(&"tree_round"), "holder": holder,
			"spots": spots, "to_holder": Transform3D.IDENTITY}]
