extends GdUnitTestSuite
## (P5-WB — 계획 ID 없음) GAME_DESIGN §9.8 "NPC 액세서리 6 · 월드 모자 3 · 효과 3" 단위 시험: 자산 키 ↔ 생성기 ↔ 분류 ↔ 예산 행 ↔ 붙일 소켓(§9.8
## 칸 그대로) · 검사 상한 삼각형(budgets.json cosmetic_item) · 결정성 · 매끈한 바깥 법선(모든 표면 — 그림 다듬기 D-193: 꾸미기는 플랫 셰이딩이 아니다) · 액세서리가 맞춰 만든 NPC 몸(실물 RigFactory · ProceduralNpcRig — world.json
## appearance 길)의 소켓에 붙고 몸에 얹힌다(뜨지 않고 눈을 가리지 않음) · 셈 머리는 둥글다 · 반디 날개는 앞에서 보인다 · NPC 실루엣이 서로 다르다 ·
## 모자 규칙(§7.6 ① 앞 요소 · ③ 높이 ≤ 0.35 m — 보코 머리 소켓에 얹힘, 얼굴을 가리지 않음) · 우주 헬멧 반투명 구 = 두 번째 표면 + α 0.35 재질 하나 ·
## 효과 3(키 ↔ 효과 · 입자 상한 · 움직임 방향 · 색) — 허브 배치기로 늘 도는 효과. 실물만(대역 없음).

const SmoothCheck = preload("res://tests/support/smooth_mesh_check.gd")
const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const BUDGETS_FILE: String = "res://tests/performance/budgets.json"
## §9.8 표: 키 → 리그 소켓
const ACCESSORIES: Dictionary = {
	"core.mesh.acc_gear_top": "head", "core.mesh.acc_antenna": "head", "core.mesh.acc_leaf_wings": "back",
	"core.mesh.acc_mushroom_cap": "head", "core.mesh.acc_round_helmet": "head", "core.mesh.acc_number_screen": "head",
}
## §9.8 표: 액세서리 → 맞춰 만든 NPC 리그(쓰는 곳 칸)
const ACCESSORY_RIG: Dictionary = {
	"core.mesh.acc_gear_top": "core.rig.npc_cylinder", "core.mesh.acc_antenna": "core.rig.npc_sphere",
	"core.mesh.acc_leaf_wings": "core.rig.npc_sphere", "core.mesh.acc_mushroom_cap": "core.rig.npc_basic",
	"core.mesh.acc_round_helmet": "core.rig.npc_cone", "core.mesh.acc_number_screen": "core.rig.npc_box",
}
const HATS: Array[String] = ["core.mesh.hat_gear", "core.mesh.hat_mushroom", "core.mesh.hat_bubble"]
const FX_KEYS: Dictionary = {"core.fx.fireflies": &"fx_fireflies", "core.fx.bubbles": &"fx_bubbles", "core.fx.stardust": &"fx_stardust"}
const SCREEN_PARTICLE_LIMIT: int = 200
const COLOR_TOL: float = 0.012

var _table: AssetKeyTable
var _factory: RigFactory


func before_test() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	_table = AssetKeyTable.from_dict(j.data).value
	_factory = RigFactory.from_key_table(_table, ProceduralAssetLibrary.raw())


func test_cosmetic_keys_follow_the_core_020_table() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BUDGETS_FILE))).is_equal(OK)
	var by_gen: Dictionary = (j.data as Dictionary)["generators"]
	var cap: int = int(((j.data as Dictionary)["triangles"] as Dictionary)["cosmetic_item"])
	var lib := ProceduralAssetLibrary.raw()
	var keys: Array = ACCESSORIES.keys()
	keys.append_array(HATS)
	for key: String in keys:
		assert_bool(_table.has_key(key)).override_failure_message("%s missing" % key).is_true()
		assert_str(_table.get_kind(key)).is_equal("mesh")
		var gen: StringName = ProceduralAssetLibrary.generator_of(_table.get_source(key))
		assert_str(String(gen)).is_equal(key.trim_prefix("core.mesh."))
		assert_bool(lib.has_mesh(gen)).override_failure_message(key).is_true()
		assert_str(String(ProceduralAssetLibrary.category_of(gen))).override_failure_message(key).is_equal("cosmetic")
		assert_str(String(by_gen.get(String(gen), ""))).override_failure_message(key).is_equal("cosmetic_item")
		assert_bool(ProceduralAssetLibrary.is_sized(gen)).is_false()
		var socket: String = String(ACCESSORIES.get(key, "head"))
		assert_str(String(ProceduralAssetLibrary.default_attach(gen))).override_failure_message("%s socket" % key).is_equal(socket)
		var mesh: ArrayMesh = lib.build_mesh(gen)
		var tris: int = LowPolyMeshBuilder.count_triangles(mesh)
		assert_int(tris).override_failure_message("%s = %d" % [key, tris]).is_between(1, cap)
		# 결정성 · 매끈한 바깥 법선(모든 표면)
		var again: ArrayMesh = ProceduralAssetLibrary.raw().build_mesh(gen)
		assert_int(again.get_surface_count()).is_equal(mesh.get_surface_count())
		for s: int in range(mesh.get_surface_count()):
			var a: Array = mesh.surface_get_arrays(s)
			assert_bool(a[Mesh.ARRAY_VERTEX] == again.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]).override_failure_message(key).is_true()
			assert_int(SmoothCheck.wrong_normals(a)).override_failure_message("%s surface %d has inside-out or broken normals" % [key, s]).is_equal(0)
			assert_float(SmoothCheck.smooth_share(a)).override_failure_message("%s surface %d is faceted" % [key, s]).is_greater(0.5)
	# 액세서리 ↔ 맞춘 몸 표(NpcParts)가 §9.8 쓰는 곳 칸과 같다
	for key2: String in ACCESSORY_RIG.keys():
		var gen2 := StringName(key2.trim_prefix("core.mesh."))
		assert_str("core.rig.npc_" + String(NpcParts.NPC_ACCESSORY_RIGS.get(gen2, ""))).is_equal(String(ACCESSORY_RIG[key2]))


func test_npc_accessories_sit_on_the_npc_they_were_made_for() -> void:
	for key: String in ACCESSORY_RIG.keys():
		var rig_key: String = ACCESSORY_RIG[key]
		var npc_id := StringName("wnine.%s" % key.trim_prefix("core.mesh."))
		_factory.set_npc_looks({String(npc_id): {"rig": rig_key, "appearance": {"body_color": "#9FE8FF", "accessory": key}}})
		var rig := _factory.create_npc(npc_id) as ProceduralNpcRig
		assert_object(rig).override_failure_message(key).is_not_null()
		var node: MeshInstance3D = rig.get_cosmetic_node(&"accessory") as MeshInstance3D
		assert_object(node).override_failure_message("%s not attached" % key).is_not_null()
		if node == null:
			rig.free()
			continue
		var socket: StringName = StringName(String(ACCESSORIES[key]))
		assert_object(node.get_parent()).override_failure_message("%s socket" % key).is_same(rig.get_socket(socket))
		var dm: Dictionary = NpcParts.dims(rig.shape)
		var at: Vector3 = (rig.get_socket(socket) as Node3D).position
		var box: AABB = node.mesh.get_aabb()
		if socket == &"head":
			# 머리 위에 얹힌다(소켓보다 높이 뜨지 않음) · 눈보다 위(얼굴을 가리지 않음)
			assert_float(at.y + box.position.y).override_failure_message("%s floats" % key).is_less_equal(float((dm["head"] as Vector3).y) + 0.001)
			assert_float(at.y + box.position.y).override_failure_message("%s covers the eyes" % key).is_greater(float(dm["eye_y"]) + 0.06)
		rig.free()


func test_npc_looks_have_distinct_silhouettes() -> void:
	# §9.8 NPC 겉모습(몸 + 액세서리) — 앞에서 본 키·폭이 서로 다르다(흑백 실루엣 — §3.6 · REQ-BRAND-011)
	var looks: Array = [["core.rig.npc_cylinder", "core.mesh.acc_gear_top"], ["core.rig.npc_sphere", "core.mesh.acc_antenna"],
			["core.rig.npc_sphere", "core.mesh.acc_leaf_wings"], ["core.rig.npc_basic", "core.mesh.acc_mushroom_cap"],
			["core.rig.npc_cone", "core.mesh.acc_round_helmet"], ["core.rig.npc_box", "core.mesh.acc_number_screen"],
			["core.rig.npc_turtle", null]]
	var sizes: Array[Vector2] = []
	var masks: Array[PackedByteArray] = []
	for k: int in range(looks.size()):
		var id := StringName("wnine.look%d" % k)
		_factory.set_npc_looks({String(id): {"rig": looks[k][0], "appearance": {"body_color": "#9FE8FF", "accessory": looks[k][1]}}})
		var rig := _factory.create_npc(id) as Node3D
		sizes.append(_front_size(rig))
		masks.append(_front_mask(rig))
		rig.free()
	# 앞에서 본 실루엣(5 cm 칸 그림)이 서로 충분히 다르다 — 겹침 비율(IoU) < 0.85
	for i: int in range(masks.size()):
		for k2: int in range(i + 1, masks.size()):
			var iou: float = _iou(masks[i], masks[k2])
			assert_float(iou).override_failure_message("looks %d and %d share a silhouette (IoU %.2f)" % [i, k2, iou]).is_less(0.85)
	# 반디 날개는 앞에서도 몸 옆(팔 끝보다 바깥)으로 보인다 · 도·레·미 안테나는 위로
	assert_float(sizes[2].x * 0.5).is_greater(0.43)
	assert_float(sizes[1].y).is_greater(sizes[2].y + 0.1)
	# 구 몸에는 안테나가 붙어 있지 않다(안테나는 액세서리 — 반디가 꼬마 로봇처럼 보이지 않게)
	_factory.set_npc_looks({"wnine.bare": {"rig": "core.rig.npc_sphere", "appearance": {"body_color": "#9FE8FF", "accessory": null}}})
	var bare := _factory.create_npc(&"wnine.bare") as Node3D
	assert_float(_front_size(bare).y).is_less(float(NpcParts.dims(&"sphere")["body_y"]) + 0.66 + 0.03)
	bare.free()


func test_sem_head_is_round_not_a_box() -> void:
	var mesh: ArrayMesh = ProceduralAssetLibrary.raw().build_mesh(&"acc_number_screen")
	var head: AABB = _colour_box(mesh, LowPolyCosmetics.SEM_HEAD)
	var top_band: float = 0.0
	var mid_band: float = 0.0
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i: int in range(v.size()):
		if not _same(c[i], LowPolyCosmetics.SEM_HEAD):
			continue
		var rel: float = (v[i].y - head.position.y) / head.size.y
		if rel > 0.88:
			top_band = maxf(top_band, absf(v[i].x))
		mid_band = maxf(mid_band, absf(v[i].x))
	# 상자(또는 모서리만 깎은 상자)라면 꼭대기 고리 폭 ≈ 가장 넓은 폭 — 둥근 머리는 꼭대기가 좁다
	assert_float(top_band).is_less(0.8 * mid_band)
	# 앞(−Z) 화면 + 점 셋(글자 없음)
	assert_float(_colour_box(mesh, LowPolyCosmetics.SCREEN).position.z).is_less(head.position.z + 0.01)
	assert_int(_count_colour(mesh, LowPolyCosmetics.SCREEN_DOT)).is_equal(3 * 9 * 3)     # 점 셋 × 9각 부채(D-193 — 전에는 6각)


func test_world_hats_follow_the_hat_rules_on_boko() -> void:
	var lib := ProceduralAssetLibrary.raw()
	for key: String in HATS:
		var gen := StringName(key.trim_prefix("core.mesh."))
		var mesh: ArrayMesh = lib.build_mesh(gen)
		var box: AABB = mesh.get_aabb()
		# ③ 높이 ≤ 0.35 m · ① 앞으로 튀어나온 요소(앞 −Z 끝이 뒤 끝보다 멀리)
		assert_float(box.size.y).override_failure_message("%s height %.3f" % [key, box.size.y]).is_less_equal(LowPolyCosmetics.HAT_MAX_HEIGHT)
		assert_float(-box.position.z).override_failure_message("%s front" % key).is_greater(box.end.z + 0.04)
		assert_float(box.position.z).is_less(-0.26)
		# 보코 머리 소켓에 붙고(기본 모자를 대체), 몸 꼭대기에 얹히며, 얼굴판 위
		var boko := _factory.create(&"core.rig.boko", {&"hat": {"kind": "procedural", "key": key}}) as ProceduralRig
		var hat: MeshInstance3D = boko.get_cosmetic_node(&"hat") as MeshInstance3D
		assert_object(hat.get_parent()).is_same(boko.get_socket(&"head"))
		assert_object(hat.mesh).is_same(boko.library.build_mesh(gen))
		var bottom: float = BokoParts.HEAD_SOCKET.y + box.position.y
		assert_float(bottom).override_failure_message("%s floats above the head" % key).is_less_equal(BokoParts.BODY_SIZE.y)
		assert_float(bottom).override_failure_message("%s covers the face" % key).is_greater(BokoParts.FACE_CENTER_Y + 0.15)
		boko.free()
	# 우주 헬멧: 반투명 구 = 두 번째 표면(α 0.35 재질 하나) · 불투명 부분 = 공유 정점 색 재질
	var bubble: ArrayMesh = lib.build_mesh(&"hat_bubble")
	assert_int(bubble.get_surface_count()).override_failure_message("hat_bubble has no glass surface").is_equal(2)
	if bubble.get_surface_count() != 2:
		return
	assert_object(bubble.surface_get_material(0)).is_same(lib.material())
	var glass := bubble.surface_get_material(1) as StandardMaterial3D
	assert_object(glass).is_not_null()
	assert_int(glass.transparency).is_equal(BaseMaterial3D.TRANSPARENCY_ALPHA)
	assert_float(glass.albedo_color.a).is_equal_approx(0.35, 0.001)
	assert_bool(glass.vertex_color_use_as_albedo).is_true()
	assert_object(lib.build_mesh(&"hat_mushroom").surface_get_material(0)).is_same(lib.material())
	for q: Vector3 in bubble.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:
		assert_float(q.distance_to(LowPolyCosmetics.HAT_BUBBLE_CENTER)).is_less_equal(LowPolyCosmetics.HAT_BUBBLE_RADIUS + 0.001)
	assert_int(LowPolyMeshBuilder.count_triangles(bubble)).is_greater(LowPolyMeshBuilder.count_triangles(lib.builder(&"hat_bubble").commit()))
	# 다른 모자에는 반투명 표면이 없다(재질 하나 — MM-6)
	for g: StringName in [&"hat_gear", &"hat_mushroom", &"acc_round_helmet"]:
		assert_int(lib.build_mesh(g).get_surface_count()).is_equal(1)


func test_world_effects_resolve_and_stay_within_particle_budgets() -> void:
	var w3 := LowPolyPalette.from_theme({"sky_top": "#7B6FD6", "accent": "#FFE66D"})
	var w1 := LowPolyPalette.new()
	var once_total: int = 0
	for key: String in FX_KEYS.keys():
		assert_bool(_table.has_key(key)).override_failure_message(key).is_true()
		assert_str(_table.get_kind(key)).is_equal("fx")
		var gen: StringName = ProceduralAssetLibrary.generator_of(_table.get_source(key))
		assert_str(String(gen)).is_equal(String(FX_KEYS[key]))
		assert_bool(ProceduralFx.has_effect(gen)).is_true()
		for loop: bool in [false, true]:
			var node: Node3D = ProceduralFx.build(gen, w3, loop)
			var total: int = ProceduralFx.particle_total(node)
			assert_int(total).is_between(1, ProceduralFx.MAX_PARTICLES_PER_EFFECT)
			if not loop:
				once_total += total
			node.free()
	# 효과 7종이 한꺼번에 터져도 한 화면 입자 합계 ≤ 200(PERFORMANCE_PLAN §5.5)
	for fx: StringName in [&"fx_sparkle", &"fx_smoke", &"fx_wind", &"fx_block_scatter"]:
		var n: Node3D = ProceduralFx.build(fx)
		once_total += ProceduralFx.particle_total(n)
		n.free()
	assert_int(once_total).is_less_equal(SCREEN_PARTICLE_LIMIT)
	# 움직임: 반딧불 = 거의 무중력으로 떠돈다 · 비눗방울 = 위로(+X로 밀리며) · 별가루 = 아래로 내려앉는다
	var ff: ParticleProcessMaterial = _pm(&"fx_fireflies", w3)
	var bb: ParticleProcessMaterial = _pm(&"fx_bubbles", w3)
	var sd: ParticleProcessMaterial = _pm(&"fx_stardust", w3)
	assert_float(absf(ff.gravity.y)).is_less(0.1)
	assert_float(ff.spread).is_greater_equal(90.0)
	assert_float(bb.direction.y).is_greater(0.8)
	assert_float(bb.direction.x).is_greater(0.0)
	assert_float(sd.direction.y).is_less(-0.8)
	# 색: 반딧불 · 별가루 = 월드 파일 보조색(팔레트와 무관) · 비눗방울 = 흰빛을 하늘 위 색 쪽으로(월드를 따른다)
	assert_bool(ff.color.is_equal_approx(ProceduralFx.FIREFLY)).is_true()
	assert_bool(_pm(&"fx_fireflies", w1).color.is_equal_approx(ProceduralFx.FIREFLY)).is_true()
	assert_bool(sd.color.is_equal_approx(ProceduralFx.STARDUST)).is_true()
	assert_bool(bb.color.is_equal_approx(_pm(&"fx_bubbles", w1).color)).is_false()
	# 허브 배치기: 효과 키 = 늘 도는 효과 노드(충돌 없음)
	var scene := Node3D.new()
	var m := Marker3D.new()
	m.name = "Vent"
	scene.add_child(m)
	var r: Dictionary = HubProps.from_key_table(_table, ProceduralAssetLibrary.raw()).apply(
			[{"marker": "Vent", "asset": "core.fx.bubbles", "variant": null, "collide": false}], scene)
	assert_array(r["warnings"] as PackedStringArray).is_empty()
	var fx_node: Node = scene.get_node(^"Vent/HubProp0_fx_bubbles/Fx0")
	assert_str(String(fx_node.get_meta(ProceduralFx.META_EFFECT))).is_equal("fx_bubbles")
	assert_object(fx_node.get_node_or_null(^"Expire")).is_null()
	assert_int(int(r["particles"])).is_equal(int((ProceduralFx.SPEC[&"fx_bubbles"] as Dictionary)["amount"][1]))
	scene.free()


# ------------------------------------------------------------------------------------------------
static func _pm(gen: StringName, p: LowPolyPalette) -> ParticleProcessMaterial:
	var node: Node3D = ProceduralFx.build(gen, p, true)
	var e: GPUParticles3D = node.get_child(0) as GPUParticles3D
	var pm: ParticleProcessMaterial = e.process_material as ParticleProcessMaterial
	node.free()
	return pm


## 리그를 앞(−Z)에서 본 크기(폭 x · 키 y) — 보이는 메시(숨긴 효과 · 발밑 그림자 제외)를 리그 공간으로 모은 바깥 상자
static func _front_size(rig: Node3D) -> Vector2:
	var box := AABB()
	var first: bool = true
	for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.is_in_group(QualityPresets.BLOB_SHADOW_GROUP) or String(mi.name) == "BlobShadow":
			continue
		var xf := Transform3D.IDENTITY
		var shown: bool = true
		var cur: Node = mi
		while cur != null and cur != rig:
			var n3 := cur as Node3D
			if n3 != null:
				shown = shown and n3.visible
				xf = n3.transform * xf
			cur = cur.get_parent()
		if not shown:
			continue
		var b: AABB = xf * mi.mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return Vector2(box.size.x, box.end.y)


## 리그를 앞(−Z)에서 본 실루엣 — 보이는 삼각형을 x-y로 비춰 5 cm 칸(x −1~1 · y 0~2 m, 40 × 40)에 칠한 그림
static func _front_mask(rig: Node3D) -> PackedByteArray:
	var n_cells: int = 40
	var cell: float = 0.05
	var mask := PackedByteArray()
	mask.resize(n_cells * n_cells)
	for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or String(mi.name) == "BlobShadow":
			continue
		var xf := Transform3D.IDENTITY
		var shown: bool = true
		var cur: Node = mi
		while cur != null and cur != rig:
			var n3 := cur as Node3D
			if n3 != null:
				shown = shown and n3.visible
				xf = n3.transform * xf
			cur = cur.get_parent()
		if not shown:
			continue
		for s: int in range(mi.mesh.get_surface_count()):
			var v: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for t: int in range(0, v.size(), 3):
				var a := Vector2((xf * v[t]).x, (xf * v[t]).y)
				var b := Vector2((xf * v[t + 1]).x, (xf * v[t + 1]).y)
				var c := Vector2((xf * v[t + 2]).x, (xf * v[t + 2]).y)
				var lo := Vector2(minf(a.x, minf(b.x, c.x)), minf(a.y, minf(b.y, c.y)))
				var hi := Vector2(maxf(a.x, maxf(b.x, c.x)), maxf(a.y, maxf(b.y, c.y)))
				for ix: int in range(maxi(int(floor((lo.x + 1.0) / cell)), 0), mini(int(ceil((hi.x + 1.0) / cell)), n_cells)):
					for iy: int in range(maxi(int(floor(lo.y / cell)), 0), mini(int(ceil(hi.y / cell)), n_cells)):
						var pc := Vector2(-1.0 + (float(ix) + 0.5) * cell, (float(iy) + 0.5) * cell)
						if Geometry2D.point_is_inside_triangle(pc, a, b, c):
							mask[iy * n_cells + ix] = 1
	return mask


static func _iou(a: PackedByteArray, b: PackedByteArray) -> float:
	var inter: int = 0
	var union: int = 0
	for i: int in range(a.size()):
		if a[i] == 1 and b[i] == 1:
			inter += 1
		if a[i] == 1 or b[i] == 1:
			union += 1
	return float(inter) / float(union) if union > 0 else 1.0


static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) <= COLOR_TOL and absf(a.g - b.g) <= COLOR_TOL and absf(a.b - b.b) <= COLOR_TOL


static func _count_colour(mesh: Mesh, colour: Color) -> int:
	var c: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var n: int = 0
	for k: Color in c:
		if _same(k, colour):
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
