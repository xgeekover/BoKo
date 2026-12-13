extends GdUnitTestSuite
## (P4-W — 계획 ID 없음) 허브 명소 생성기(LowPolyLandmarks)·크기 인수·효과 생성기(ProceduralFx) 단위 시험.
## 검사 상한(PB-T01 — budgets.json)은 test_procedural_mesh_budgets가 모든 생성기를 본다. 여기는 **디자인 목표**(로우폴리 — 아래 표),
## 끊긴/고친 다리 나눔, 붙일 자리 상수와 실제 모양, 동상 색, 효과 입자 수(한 화면 ≤ 200 — PERFORMANCE_PLAN §5.5)·스스로 지움. 실물만(대역 없음).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
## (P6-AR 임시 — N-AR01) SN 병합 전 P6-AR 키 줄 표(따라잡기 때 지운다)
const P6_PENDING := preload("res://tests/unit/presentation/procedural/p6_pending_keys.gd")
## 디자인 목표(삼각형 — 검사 상한 hub_building 2,500보다 낮게: 로우폴리 실루엣 유지). 크기 인수 생성기는 최대 크기에서도
const DESIGN_TARGET: Dictionary = {
	&"map_tower": 400, &"tower_map": 150, &"mission_board": 250, &"wind_gate": 500, &"wind_ribbon": 200, &"boko_statue": 800,
	&"bridge_span": 1400, &"fountain": 200, &"stepping_stone": 60, &"pond": 120, &"flag_pole": 80, &"flag_cloth": 60, &"plaza": 150,
	&"ground_cover": 2000,
}
const SCREEN_PARTICLE_LIMIT: int = 200


func test_landmarks_meet_design_targets_even_at_max_size() -> void:
	var lib := ProceduralAssetLibrary.new()
	for gen: StringName in DESIGN_TARGET.keys():
		assert_bool(lib.has_mesh(gen)).override_failure_message(String(gen)).is_true()
		var limit: int = int(DESIGN_TARGET[gen])
		var sizes: Array[float] = [0.0]
		if ProceduralAssetLibrary.is_sized(gen):
			sizes.append(float((ProceduralAssetLibrary.SIZED[gen] as Dictionary)["max"]))
		for s: float in sizes:
			for v: int in range(3):
				var tris: int = LowPolyMeshBuilder.count_triangles(lib.build_mesh_sized(gen, v, s))
				assert_int(tris).override_failure_message("%s v%d size %.1f = %d > %d" % [gen, v, s, tris, limit]).is_less_equal(limit)
				assert_int(tris).is_greater(0)


func test_landmarks_are_flat_shaded() -> void:
	var lib := ProceduralAssetLibrary.new()
	for gen: StringName in DESIGN_TARGET.keys():
		var arrays: Array = lib.build_mesh(gen).surface_get_arrays(0)
		var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var bad: int = 0
		for i: int in range(0, n.size(), 3):
			if not (n[i].is_equal_approx(n[i + 1]) and n[i].is_equal_approx(n[i + 2])):
				bad += 1
		assert_int(bad).override_failure_message("%s has %d smooth triangles" % [gen, bad]).is_equal(0)


func test_broken_bridge_plus_repair_is_the_whole_bridge() -> void:
	var lib := ProceduralAssetLibrary.new()
	for length: float in [6.0, 8.0, 9.0, 12.0]:
		var whole: ArrayMesh = lib.build_mesh_sized(&"bridge_span", 0, length)
		var broken: ArrayMesh = lib.build_mesh_sized(&"bridge_span", 1, length)
		var repair: ArrayMesh = lib.build_mesh_sized(&"bridge_span", 2, length)
		assert_int(LowPolyMeshBuilder.count_triangles(broken) + LowPolyMeshBuilder.count_triangles(repair)) \
				.override_failure_message("length %.0f" % length).is_equal(LowPolyMeshBuilder.count_triangles(whole))
		assert_float(whole.get_aabb().size.z).is_equal_approx(length, 0.01)
		# 걷는 면(판자 윗면 y = 0): 통째 = 끊김 없음, 끊긴 다리 = 가운데가 빈다(길이 × 2 × BRIDGE_BREAK 가까이), 고친 가운데 = 그 빈 곳만
		var brk: float = length * LowPolyLandmarks.BRIDGE_BREAK
		assert_float(_largest_walk_gap(whole, length)).override_failure_message("whole %.0f" % length).is_less(0.1)
		assert_float(_largest_walk_gap(broken, length)).is_greater(2.0 * brk - 0.6)
		var r_span: Vector2 = _walk_span(repair)
		assert_float(r_span.x).is_greater_equal(-brk - 0.25)
		assert_float(r_span.y).is_less_equal(brk + 0.25)


func test_attach_points_match_the_shapes() -> void:
	var lib := ProceduralAssetLibrary.new()
	# 탑 지도: 지도 자리는 탑 몸 앞(−Z) 밖, 전망 발판 높이 근처 · 지도는 원점에서 아래로
	# 지도(폭 ±0.67, 윗막대 ~ 1 m 아래)가 걸리는 높이·폭의 탑 꼭짓점은 모두 지도 막대 뒤(+Z)에 있다 — 지도가 탑 속으로 들어가지 않는다
	var anchor: Vector3 = LowPolyLandmarks.MAP_ANCHOR
	var front: float = INF
	for q: Vector3 in lib.build_mesh(&"map_tower").surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if q.y >= anchor.y - 1.0 and q.y <= anchor.y + 0.05 and absf(q.x) <= 0.67:
			front = minf(front, q.z)
	assert_float(front).is_greater_equal(anchor.z + 0.035)
	assert_float(anchor.y).is_between(LowPolyLandmarks.TOWER_DECK_Y, LowPolyLandmarks.TOWER_DECK_Y + 1.0)
	var map_box: AABB = lib.build_mesh(&"tower_map").get_aabb()
	assert_float(map_box.end.y).is_less_equal(0.05)
	assert_float(map_box.position.y).is_less(-0.8)
	# 깃발 자리: 깃대 꼭대기 아래
	var pole: AABB = lib.build_mesh(&"flag_pole").get_aabb()
	assert_float(LowPolyLandmarks.FLAG_TOP.y).is_between(2.5, pole.end.y - 0.2)
	assert_float(lib.build_mesh(&"flag_cloth").get_aabb().position.x).is_greater_equal(-0.001)
	# 걷는 윗면 높이: 정거장 발판 · 광장(섬 윗면 위 — z-싸움 없음) · 다리
	assert_float(_top_y_near(lib.build_mesh(&"wind_gate"), Vector2(0.0, 1.5), 0.6)).is_equal_approx(LowPolyLandmarks.GATE_PLATFORM_TOP, 0.02)
	assert_float(_top_y_near(lib.build_mesh(&"plaza"), Vector2(2.9, 0.0), 0.6)).is_equal_approx(LowPolyLandmarks.PLAZA_TOP, 0.001)
	assert_float(LowPolyLandmarks.PLAZA_TOP).is_greater_equal(0.02)
	assert_float(_top_y_near(lib.build_mesh(&"bridge_span"), Vector2(0.0, 2.16), 0.6)).is_equal_approx(0.0, 0.001)
	# 정거장 아치 사이로 지나갈 수 있다(기둥 안쪽 폭 ≥ 2 m)
	assert_float(2.0 * (LowPolyLandmarks.GATE_HALF_SPAN - 0.28)).is_greater_equal(2.0)


func test_sized_generators_follow_size_and_clamp() -> void:
	var lib := ProceduralAssetLibrary.new()
	assert_float(lib.build_mesh_sized(&"bridge_span", 0, 12.0).get_aabb().size.z).is_equal_approx(12.0, 0.01)
	var max_len: float = float((ProceduralAssetLibrary.SIZED[&"bridge_span"] as Dictionary)["max"])
	assert_float(lib.build_mesh_sized(&"bridge_span", 0, 500.0).get_aabb().size.z).is_equal_approx(max_len, 0.01)
	var rib: AABB = lib.build_mesh_sized(&"wind_ribbon", 0, 20.0).get_aabb()
	assert_float(rib.end.y).is_between(20.0, 21.0)
	var pond3: float = lib.build_mesh_sized(&"pond", 0, 3.0).get_aabb().size.x
	var pond2: float = lib.build_mesh_sized(&"pond", 0, 2.0).get_aabb().size.x
	assert_float(pond3 - pond2).is_between(1.6, 2.4)
	var isl: AABB = lib.build_mesh_sized(&"island_hub", 0, 30.0).get_aabb()
	assert_float(isl.size.x).is_between(54.0, 61.0)
	# 크기를 받지 않는 생성기 = 크기 무시(같은 메시)
	assert_object(lib.build_mesh_sized(&"map_tower", 0, 3.0)).is_same(lib.build_mesh(&"map_tower", 0))
	assert_float(ProceduralAssetLibrary.clamp_size(&"map_tower", 3.0)).is_equal(0.0)
	# 같은 (생성기, 모양, 크기) = 같은 메시(캐시)
	assert_object(lib.build_mesh_sized(&"bridge_span", 1, 9.0)).is_same(lib.build_mesh_sized(&"bridge_span", 1, 9.0))


func test_boko_statue_is_gold_on_a_stone_pedestal() -> void:
	var b: LowPolyMeshBuilder = LowPolyLandmarks.boko_statue(LowPolyPalette.new())
	var mesh: ArrayMesh = b.commit()
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var gold_h: float = LowPolyLandmarks.GOLD.h
	var figure: int = 0
	var off_hue: int = 0
	for i: int in range(v.size()):
		if v[i].y > LowPolyLandmarks.STATUE_PEDESTAL_TOP + 0.02:
			figure += 1
			if absf(c[i].h - gold_h) > 0.05 or c[i].s < 0.5:
				off_hue += 1
	assert_int(figure).is_greater(600)
	assert_int(off_hue).override_failure_message("%d statue vertices are not gold" % off_hue).is_equal(0)
	# 보코 실루엣을 그대로(STATUE_SCALE배): 키 ≈ 받침 + 보코 몸·모자
	assert_float(mesh.get_aabb().end.y).is_between(LowPolyLandmarks.STATUE_PEDESTAL_TOP + 0.75 * LowPolyLandmarks.STATUE_SCALE,
			LowPolyLandmarks.STATUE_PEDESTAL_TOP + 1.0 * LowPolyLandmarks.STATUE_SCALE)


func test_fx_keys_resolve_to_effects_both_ways() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	var table: AssetKeyTable = AssetKeyTable.from_dict(j.data).value
	var seen: Dictionary = {}
	for key: String in table.keys():
		if table.get_kind(key) != "fx":
			continue
		var gen: StringName = ProceduralAssetLibrary.generator_of(table.get_source(key))
		assert_bool(ProceduralFx.has_effect(gen)).override_failure_message(key).is_true()
		seen[gen] = true
	for fx: StringName in ProceduralFx.effects():
		if P6_PENDING.is_pending(fx, table):   # (P6-AR 임시 — N-AR01) SN 병합 뒤 넣을 키가 아직 없는 효과만
			continue
		assert_bool(seen.has(fx)).override_failure_message("effect %s has no core.fx key" % fx).is_true()
	# 최소 4종(반짝임 · 연기 · 바람 · 흩어지는 블록)
	for k: String in ["core.fx.sparkle", "core.fx.smoke", "core.fx.wind", "core.fx.block_scatter"]:
		assert_bool(table.has_key(k)).override_failure_message(k).is_true()


func test_fx_build_particles_within_screen_budget() -> void:
	var all_at_once: int = 0
	for fx: StringName in ProceduralFx.effects():
		for loop: bool in [false, true]:
			var node: Node3D = ProceduralFx.build(fx, null, loop, 0.5)
			assert_object(node).is_not_null()
			assert_str(String(node.get_meta(ProceduralFx.META_EFFECT))).is_equal(String(fx))
			var total: int = ProceduralFx.particle_total(node)
			assert_int(total).override_failure_message("%s loop=%s %d" % [fx, loop, total]).is_between(1, ProceduralFx.MAX_PARTICLES_PER_EFFECT)
			if not loop:
				all_at_once += total
			var emitters: int = 0
			for c: Node in node.get_children():
				if c is GPUParticles3D:
					emitters += 1
					var e := c as GPUParticles3D
					assert_bool(e.one_shot).is_equal(not loop)
					assert_bool(e.use_fixed_seed).is_true()
					assert_float(e.amount_ratio).is_equal_approx(0.5, 0.001)
					assert_int(e.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
					var pm := e.process_material as ParticleProcessMaterial
					assert_object(pm).is_not_null()
					assert_int(pm.collision_mode).is_equal(ParticleProcessMaterial.COLLISION_DISABLED)   # §5.5 충돌 금지
					var piece: Mesh = e.draw_pass_1
					assert_int(LowPolyMeshBuilder.count_triangles(piece)).is_between(1, ProceduralFx.PIECE_TRIANGLE_LIMIT)
					var mat := piece.surface_get_material(0) as StandardMaterial3D
					assert_bool(mat.vertex_color_use_as_albedo).is_true()   # 입자 색이 보이려면(ParticleProcessMaterial.color 문서)
			assert_int(emitters).is_greater(0)
			var timer: Timer = node.get_node_or_null(^"Expire") as Timer
			if loop:
				assert_object(timer).is_null()
			else:
				assert_object(timer).is_not_null()
				assert_float(timer.wait_time).is_equal_approx(ProceduralFx.duration_sec(fx), 0.001)
			node.free()
	assert_int(all_at_once).override_failure_message("4 effects at once = %d particles" % all_at_once).is_less_equal(SCREEN_PARTICLE_LIMIT)
	assert_object(ProceduralFx.build(&"fx_nope")).is_null()


func test_one_shot_fx_frees_itself_after_its_duration() -> void:
	var holder := Node3D.new()
	add_child(holder)
	var node: Node3D = ProceduralFx.build(&"fx_sparkle")
	holder.add_child(node)
	assert_int(holder.get_child_count()).is_equal(1)
	await get_tree().create_timer(ProceduralFx.duration_sec(&"fx_sparkle") + 0.4).timeout
	await get_tree().process_frame
	assert_int(holder.get_child_count()).is_equal(0)
	holder.queue_free()


func test_block_scatter_uses_coding_block_category_colors() -> void:
	var node: Node3D = ProceduralFx.build(&"fx_block_scatter")
	var colors: Array[Color] = []
	for c: Node in node.get_children():
		if c is GPUParticles3D:
			colors.append(((c as GPUParticles3D).process_material as ParticleProcessMaterial).color)
	assert_int(colors.size()).is_equal(ProceduralFx.BLOCK_CATEGORIES.size())
	for k: int in range(colors.size()):
		assert_bool(colors[k].is_equal_approx(BlockStyles.CATEGORY_FILL[ProceduralFx.BLOCK_CATEGORIES[k]])).is_true()
	node.free()


# ------------------------------------------------------------------------------------------------
## 위를 보는 면(y ≈ 0 근처의 판자 윗면) z 구간들 → 가장 큰 빈틈(길이 안)
static func _largest_walk_gap(mesh: Mesh, length: float) -> float:
	var spans: Array[Vector2] = _walk_spans(mesh)
	spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var gap: float = 0.0
	var reach: float = -length * 0.5 + 0.25
	for s: Vector2 in spans:
		if s.x > reach:
			gap = maxf(gap, s.x - reach)
		reach = maxf(reach, s.y)
	gap = maxf(gap, (length * 0.5 - 0.25) - reach)
	return gap


static func _walk_span(mesh: Mesh) -> Vector2:
	var lo: float = INF
	var hi: float = -INF
	for s: Vector2 in _walk_spans(mesh):
		lo = minf(lo, s.x)
		hi = maxf(hi, s.y)
	return Vector2(lo, hi)


static func _walk_spans(mesh: Mesh) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i: int in range(0, v.size(), 3):
		if n[i].y > 0.99 and absf(v[i].y) < 0.001 and absf(v[i + 1].y) < 0.001:
			out.append(Vector2(minf(v[i].z, minf(v[i + 1].z, v[i + 2].z)), maxf(v[i].z, maxf(v[i + 1].z, v[i + 2].z))))
	return out


## (x, z)에서 radius 안(면 무게중심) 위를 보는 면 중 가장 높은 y
static func _top_y_near(mesh: Mesh, xz: Vector2, radius: float) -> float:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var best: float = -INF
	for i: int in range(0, v.size(), 3):
		if n[i].y < 0.99:
			continue
		var c: Vector3 = (v[i] + v[i + 1] + v[i + 2]) / 3.0
		if Vector2(c.x, c.z).distance_to(xz) < radius:
			best = maxf(best, c.y)
	return best
