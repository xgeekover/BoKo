extends GdUnitTestSuite
## (P6-AR — 계획 ID 없음) Core 0.3.0 꾸미기 7 메시 · 바람방울 · 효과 2(GAME_DESIGN §7.5 · §9.9, PHASE6_STEP1_BRIEF §3.5).
## 키 표: 실제 core/data/assets/asset_keys.json(1b — P6-AR 메시·효과 10줄 들어감, 메모 N-AR01 끝).
## **실물**: ProceduralAssetLibrary · LowPolyCosmetics · LowPolyCollectibles · ProceduralFx · RigFactory/ProceduralBokoRig · HubProps · budgets.json.
## 대역 없음. 왕관 실루엣(독창성)은 사람 확인 대기 — 여기서는 모자 규칙(크기·앞 요소·얼굴)만 본다.

const SmoothCheck = preload("res://tests/support/smooth_mesh_check.gd")
const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const BUDGETS_FILE: String = "res://tests/performance/budgets.json"
## 생성기 → 기본 붙일 자리(GAME_DESIGN §7.5 칸 — 옷 = 몸 띠, 등 액세서리 = back, 랜턴 = 오른손, 왕관 = 머리)
const COSMETICS: Dictionary = {
	&"outfit_bowtie": &"body", &"outfit_star_vest": &"body", &"acc_pinwheel": &"back", &"acc_lantern": &"hand_r",
	&"acc_kite": &"back", &"hat_crown": &"head", &"acc_tangly": &"back",
}
## 주머니(BokoParts.pouch — 0.3 × 0.26 × 0.14, 가운데 POUCH_CENTER)를 등 소켓 기준으로: 뒤에서 본 발자국(|x| < 0.15, y −0.205 ~ 0.055)과 뒷면 z
const POUCH_HALF_X: float = 0.15
const POUCH_Y_LO: float = -0.205
const POUCH_Y_HI: float = 0.055
const POUCH_BACK_Z: float = 0.115
const FACE_PLATE_BOTTOM_Y: float = 0.15

var _table: AssetKeyTable
var _lib: ProceduralAssetLibrary


func before_test() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	_table = AssetKeyTable.from_dict(j.data).value
	_lib = ProceduralAssetLibrary.raw()


func test_p6_cosmetic_meshes_follow_the_core_030_table() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BUDGETS_FILE))).is_equal(OK)
	var by_gen: Dictionary = (j.data as Dictionary)["generators"]
	var cap: int = int(((j.data as Dictionary)["triangles"] as Dictionary)["cosmetic_item"])     # (D-193) 매끈한 꾸미기 — 옛 디자인 목표 300 대신 검사 상한
	for gen: StringName in COSMETICS.keys():
		var key: String = "core.mesh." + String(gen)
		assert_bool(_table.has_key(key)).override_failure_message("%s missing" % key).is_true()
		assert_str(_table.get_kind(key)).is_equal("mesh")
		assert_str(String(ProceduralAssetLibrary.generator_of(_table.get_source(key)))).is_equal(String(gen))
		assert_bool(_lib.has_mesh(gen)).override_failure_message(key).is_true()
		assert_str(String(ProceduralAssetLibrary.category_of(gen))).override_failure_message(key).is_equal("cosmetic")
		assert_str(String(by_gen.get(String(gen), ""))).override_failure_message(key).is_equal("cosmetic_item")
		assert_bool(ProceduralAssetLibrary.is_sized(gen)).is_false()
		assert_str(String(ProceduralAssetLibrary.default_attach(gen))).override_failure_message("%s socket" % key).is_equal(String(COSMETICS[gen]))
		var mesh: ArrayMesh = _lib.build_mesh(gen)
		var tris: int = LowPolyMeshBuilder.count_triangles(mesh)
		assert_int(tris).override_failure_message("%s = %d" % [key, tris]).is_between(1, cap)
		var again: ArrayMesh = ProceduralAssetLibrary.raw().build_mesh(gen)
		assert_int(again.get_surface_count()).is_equal(mesh.get_surface_count())
		assert_object(mesh.surface_get_material(0)).is_same(_lib.material())
		for s: int in range(mesh.get_surface_count()):
			var a: Array = mesh.surface_get_arrays(s)
			assert_bool(a[Mesh.ARRAY_VERTEX] == again.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]).override_failure_message(key).is_true()
			assert_int(SmoothCheck.wrong_normals(a)).override_failure_message("%s surface %d has inside-out or broken normals" % [key, s]).is_equal(0)
	# 바람개비 variant 1 = 도는 날개(회전축 = 원점, x-y 평면 — 반지름 PINWHEEL_RADIUS 안)
	var blades: ArrayMesh = _lib.build_mesh(&"acc_pinwheel", 1)
	assert_int(LowPolyMeshBuilder.count_triangles(blades)).is_between(1, cap)
	for q: Vector3 in blades.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		assert_float(Vector2(q.x, q.y).length()).is_less_equal(LowPolyCosmetics.PINWHEEL_RADIUS + 0.001)
	assert_bool(blades.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] == _lib.build_mesh(&"acc_pinwheel").surface_get_arrays(0)[Mesh.ARRAY_VERTEX]).is_false()


func test_crown_follows_the_hat_rules_on_boko() -> void:
	var box: AABB = _lib.build_mesh(&"hat_crown").get_aabb()
	assert_float(box.size.y).is_less_equal(LowPolyCosmetics.HAT_MAX_HEIGHT)
	assert_float(-box.position.z).override_failure_message("crown has no front element").is_greater(box.end.z + 0.04)
	assert_float(box.position.z).is_less(-0.26)
	var boko: ProceduralRig = _boko({&"hat": _visual("hat_crown")})
	var hat: MeshInstance3D = boko.get_cosmetic_node(&"hat") as MeshInstance3D
	assert_object(hat.get_parent()).is_same(boko.get_socket(&"head"))
	assert_object(hat.mesh).is_same(boko.library.build_mesh(&"hat_crown"))
	var bottom: float = BokoParts.HEAD_SOCKET.y + box.position.y
	assert_float(bottom).override_failure_message("crown floats above the head").is_less_equal(BokoParts.BODY_SIZE.y)
	assert_float(bottom).override_failure_message("crown covers the face").is_greater(BokoParts.FACE_CENTER_Y + 0.15)
	# 블록 5개 = 코딩 블록 색(BlockStyles) — 다섯 색이 모두 메시에 있다
	var cols: PackedColorArray = _lib.build_mesh(&"hat_crown").surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	for cat: StringName in LowPolyCosmetics.CROWN_BLOCKS:
		var want: Color = BlockStyles.fill_of(cat)
		var found: bool = false
		for c: Color in cols:
			if absf(c.r - want.r) < 0.01 and absf(c.g - want.g) < 0.01 and absf(c.b - want.b) < 0.01:
				found = true
				break
		assert_bool(found).override_failure_message("crown block colour %s" % cat).is_true()
	boko.free()


func test_back_accessories_leave_the_pouch_and_flag_clear() -> void:
	var back: Array[StringName] = [&"acc_pinwheel", &"acc_kite", &"acc_tangly"]
	for gen: StringName in back:
		var pts: PackedVector3Array = _lib.build_mesh(gen).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		if gen == &"acc_pinwheel":
			for q: Vector3 in _lib.build_mesh(gen, 1).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				pts.append(q + LowPolyCosmetics.PINWHEEL_HUB)
		for q: Vector3 in pts:
			var behind_pouch: bool = absf(q.x) < POUCH_HALF_X - 0.001 and q.y > POUCH_Y_LO and q.y < POUCH_Y_HI - 0.001 and q.z > POUCH_BACK_Z
			assert_bool(behind_pouch).override_failure_message("%s covers the pouch at %s" % [gen, q]).is_false()
	# 등 깃대(FlagPole — 방향 단서) 둘레: 실제 보코에 달아 전역 좌표로 겹침 확인
	for gen2: StringName in back:
		var boko: ProceduralRig = _boko({&"accessory": _visual(String(gen2))})
		add_child(boko)
		var flag: AABB = _world_aabb(boko.find_child("FlagPole", true, false) as Node3D).grow(0.004)
		var acc: Node3D = boko.get_cosmetic_node(&"accessory")
		assert_object(acc).is_not_null()
		var hits: int = 0
		for mi: MeshInstance3D in _meshes(acc):
			for q2: Vector3 in mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if flag.has_point(mi.global_transform * q2):
					hits += 1
		assert_int(hits).override_failure_message("%s pierces the back flag (%d vertices)" % [gen2, hits]).is_equal(0)
		remove_child(boko)
		boko.free()


func test_outfits_sit_on_the_belly_band_below_the_face_plate() -> void:
	for gen: StringName in [&"outfit_bowtie", &"outfit_star_vest", &"outfit_scarf"]:
		var boko: ProceduralRig = _boko({&"outfit": _visual(String(gen))})
		var mi: MeshInstance3D = boko.get_cosmetic_node(&"outfit") as MeshInstance3D
		assert_object(mi).is_not_null()
		assert_vector(mi.get_parent().position).is_equal_approx(BokoParts.OUTFIT_ANCHOR, Vector3.ONE * 0.0001)
		var box: AABB = mi.mesh.get_aabb()
		# 얼굴판 앞(판 너비 안 · 판 아래 끝 위 · 몸 앞쪽)에는 옷이 없다 — 조끼 옆판은 몸 옆으로만 올라간다(D-193)
		var on_face: int = 0
		for q: Vector3 in mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if BokoParts.OUTFIT_ANCHOR.y + q.y > FACE_PLATE_BOTTOM_Y and absf(q.x) < BokoParts.FACE_HALF.x and q.z < 0.0:
				on_face += 1
		assert_int(on_face).override_failure_message("%s covers the face plate" % gen).is_equal(0)
		# 앞(−Z)으로 몸 앞면(반 깊이 0.29) 밖에 보인다
		assert_float(-box.position.z).override_failure_message("%s hidden inside the body" % gen).is_greater(BokoParts.BODY_SIZE.z * 0.5)
		boko.free()


## (D-193 검토) 목도리 · 나비넥타이는 허리띠가 아니라 목둘레: 앞은 얼굴판 바로 밑(2 cm 안)에 닿고, 옆(귀 쪽)과 뒤는 어깨 · 주머니 위로 올라간다
func test_scarf_and_bow_tie_go_round_the_neck_not_the_hips() -> void:
	for gen: StringName in [&"outfit_scarf", &"outfit_bowtie"]:
		var front_top: float = -INF
		var side_low: float = INF
		var back_low: float = INF
		for q: Vector3 in _lib.build_mesh(gen).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var y: float = q.y + BokoParts.OUTFIT_ANCHOR.y
			if q.z < 0.0 and absf(q.x) < 0.12:
				front_top = maxf(front_top, y)
			elif absf(q.z) < 0.06 and absf(q.x) > 0.2:
				side_low = minf(side_low, y)
			elif q.z > 0.2:
				back_low = minf(back_low, y)
		assert_float(front_top).override_failure_message(String(gen)).is_between(FACE_PLATE_BOTTOM_Y - 0.02, FACE_PLATE_BOTTOM_Y)
		assert_float(side_low).override_failure_message("%s hangs at the hips" % gen).is_greater(BokoParts.BODY_WIDEST * BokoParts.BODY_SIZE.y)
		assert_float(back_low).override_failure_message("%s covers the pouch" % gen).is_greater(BokoParts.LID_HINGE.y - 0.03)


func test_lantern_glow_is_an_unshaded_second_surface_kept_on_tint() -> void:
	var mesh: ArrayMesh = _lib.build_mesh(&"acc_lantern")
	assert_int(mesh.get_surface_count()).is_equal(2)
	if mesh.get_surface_count() != 2:
		return
	assert_object(mesh.surface_get_material(0)).is_same(_lib.material())
	var glow := mesh.surface_get_material(1) as StandardMaterial3D
	assert_object(glow).is_same(_lib.glow_material())
	assert_int(glow.shading_mode).is_equal(BaseMaterial3D.SHADING_MODE_UNSHADED)
	assert_bool(glow.vertex_color_use_as_albedo).is_true()
	assert_int(glow.transparency).is_equal(BaseMaterial3D.TRANSPARENCY_DISABLED)
	for q: Vector3 in mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:
		assert_float(q.distance_to(LowPolyCosmetics.LANTERN_HANG)).is_less(0.2)
	# 다른 새 꾸미기에는 두 번째 표면이 없다(재질 하나 — MM-6)
	for gen: StringName in COSMETICS.keys():
		if gen != &"acc_lantern":
			assert_int(_lib.build_mesh(gen).get_surface_count()).override_failure_message(String(gen)).is_equal(1)
	# 꾸미기 색(visual.color)은 불투명 표면만 — 빛 구는 제 재질 그대로
	# (D-193 검토 — 옛 기대는 "랜턴에 준 색이 표면 0에") 여러 색을 스스로 지닌 랜턴은 곱하지 않는다. 물들이기 자체는 빛 구를 비켜 간다
	var v: Dictionary = _visual("acc_lantern")
	v["color"] = "#3366CC"
	var boko: ProceduralRig = _boko({&"accessory": v})
	var mi: MeshInstance3D = boko.get_cosmetic_node(&"accessory") as MeshInstance3D
	assert_object(mi.get_parent()).is_same(boko.get_socket(&"hand_r"))
	assert_object(mi.get_surface_override_material(0)).is_null()
	ProceduralRig._tint_opaque_surfaces(mi, LowPolyPalette.make_vertex_material(Color("#3366CC")))
	assert_object(mi.get_surface_override_material(0)).is_not_null()
	assert_object(mi.get_surface_override_material(1)).is_null()
	boko.free()


func test_wind_bell_hangs_from_its_ring_within_the_rock_budget() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BUDGETS_FILE))).is_equal(OK)
	var by_gen: Dictionary = (j.data as Dictionary)["generators"]
	var rows: Dictionary = (j.data as Dictionary)["triangles"]
	assert_bool(_table.has_key("core.mesh.wind_bell")).is_true()
	assert_str(_table.get_kind("core.mesh.wind_bell")).is_equal("mesh")
	assert_str(String(ProceduralAssetLibrary.generator_of(_table.get_source("core.mesh.wind_bell")))).is_equal("wind_bell")
	assert_str(String(ProceduralAssetLibrary.category_of(&"wind_bell"))).is_equal("prop")
	assert_str(String(by_gen.get("wind_bell", ""))).is_equal("hub_rock")
	var mesh: ArrayMesh = _lib.build_mesh(&"wind_bell")
	var tris: int = LowPolyMeshBuilder.count_triangles(mesh)
	assert_int(tris).is_between(1, 150)
	assert_int(tris).is_less_equal(int(rows["hub_rock"]))
	assert_int(mesh.get_surface_count()).is_equal(1)
	assert_bool(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] == ProceduralAssetLibrary.raw().build_mesh(&"wind_bell").surface_get_arrays(0)[Mesh.ARRAY_VERTEX]).is_true()
	# 원점 = 고리(마커 자리에서 아래로 매달림): 꼭대기 = 고리 위 · 바닥 = 리본 끝 HANG_DEPTH · 옆 폭 ≤ 0.13
	var box: AABB = mesh.get_aabb()
	assert_float(box.end.y).is_between(0.03, 0.07)
	assert_float(box.position.y).is_equal_approx(-LowPolyCollectibles.HANG_DEPTH, 0.01)
	assert_float(maxf(absf(box.position.x), absf(box.end.x))).is_less_equal(0.13)
	assert_float(maxf(absf(box.position.z), absf(box.end.z))).is_less_equal(0.13)
	assert_float(LowPolyCollectibles.BELL_CENTER.y).is_between(box.position.y, 0.0)
	# 허브 배치기: 마커 자리에 메시 하나(경고 없음)
	var scene := Node3D.new()
	var m := Marker3D.new()
	m.name = "Bell1"
	scene.add_child(m)
	var r: Dictionary = HubProps.from_key_table(_table, _lib).apply(
			[{"marker": "Bell1", "asset": "core.mesh.wind_bell", "variant": null, "collide": false}], scene)
	assert_array(r["warnings"] as PackedStringArray).is_empty()
	var found: int = 0
	for mi: MeshInstance3D in _meshes(m):
		if mi.mesh == mesh:
			found += 1
	assert_int(found).is_equal(1)
	scene.free()


func test_p6_effects_stay_under_caps_flash_slowly_and_have_a_still_form() -> void:
	var fx: Dictionary = {"core.fx.bell_glint": [&"fx_bell_glint", 12, true], "core.fx.equip_twinkle": [&"fx_equip_twinkle", 24, false]}
	for key: String in fx.keys():
		var gen: StringName = (fx[key] as Array)[0]
		var cap: int = (fx[key] as Array)[1]
		var loops: bool = (fx[key] as Array)[2]
		assert_bool(_table.has_key(key)).override_failure_message(key).is_true()
		assert_str(_table.get_kind(key)).is_equal("fx")
		assert_str(String(ProceduralAssetLibrary.generator_of(_table.get_source(key)))).is_equal(String(gen))
		assert_bool(ProceduralFx.has_effect(gen)).is_true()
		assert_int(ProceduralFx.particle_cap(gen)).is_equal(cap)
		for loop: bool in [false, true]:
			var node: Node3D = ProceduralFx.build(gen, null, loop)
			assert_int(ProceduralFx.particle_total(node)).override_failure_message("%s loop=%s" % [gen, loop]).is_between(1, cap)
			for e: Node in node.get_children():
				if not e is GPUParticles3D:
					continue
				var p := e as GPUParticles3D
				var pm := p.process_material as ParticleProcessMaterial
				# 입자 하나 = 봉우리 하나(크기 곡선이 0에서 올라 한 번만 내려온다 — 깜빡이지 않는다)
				assert_int(_peaks((pm.scale_curve as CurveTexture).curve)).override_failure_message("%s scale curve peaks" % gen).is_equal(1)
				# 번쩍임 ≤ 3회/초: 늘 도는 쪽 = 입자 수 ÷ 수명, 한 번 = 한 번 터짐(수명 ≥ 1 s)
				if loop:
					assert_float(float(p.amount) / p.lifetime).override_failure_message("%s flashes/s" % gen).is_less_equal(3.0)
				else:
					assert_float(p.lifetime).is_greater_equal(1.0)
					assert_bool(p.one_shot).is_true()
			assert_bool(node.get_node_or_null(^"Expire") == null).is_equal(loop)
			node.free()
		# 쓰는 꼴: 바람방울 = 늘 돈다 · 입기 = 한 번
		var used: Node3D = ProceduralFx.build_for(gen, null, loops, 1.0, false)
		assert_bool(used.get_node_or_null(^"Expire") == null).is_equal(loops)
		used.free()
		# 움직임 줄이기 = 입자 없는 멈춘 반짝 하나(같은 루트 이름·메타), 한 번 효과는 같은 시간 뒤 지워진다
		for loop2: bool in [false, true]:
			var still: Node3D = ProceduralFx.build_for(gen, null, loop2, 1.0, true)
			assert_str(String(still.get_meta(ProceduralFx.META_EFFECT))).is_equal(String(gen))
			assert_int(still.find_children("*", "GPUParticles3D", true, false).size()).is_equal(0)
			var s: MeshInstance3D = still.get_node_or_null(^"Still") as MeshInstance3D
			assert_object(s).is_not_null()
			assert_int(LowPolyMeshBuilder.count_triangles(s.mesh)).is_between(1, ProceduralFx.PIECE_TRIANGLE_LIMIT)
			assert_bool(still.get_node_or_null(^"Expire") == null).is_equal(loop2)
			if not loop2:
				assert_float((still.get_node(^"Expire") as Timer).wait_time).is_equal_approx(ProceduralFx.duration_sec(gen), 0.001)
			still.free()


# ------------------------------------------------------------------------------------------------
func _visual(gen: String) -> Dictionary:
	return {"kind": "procedural", "key": "core.mesh." + gen}


func _boko(loadout: Dictionary) -> ProceduralRig:
	return RigFactory.from_key_table(_table, _lib).create(&"core.rig.boko", loadout) as ProceduralRig


static func _meshes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D and (root as MeshInstance3D).mesh != null:
		out.append(root as MeshInstance3D)
	for c: Node in root.get_children():
		out.append_array(_meshes(c))
	return out


static func _world_aabb(root: Node3D) -> AABB:
	var box := AABB()
	var first: bool = true
	for mi: MeshInstance3D in _meshes(root):
		for q: Vector3 in mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var w: Vector3 = mi.global_transform * q
			if first:
				box = AABB(w, Vector3.ZERO)
				first = false
			else:
				box = box.expand(w)
	return box


## 곡선 봉우리 수(64칸 표본 — 올랐다 내려오는 꼭짓점)
static func _peaks(c: Curve) -> int:
	if c == null:
		return 0
	var n: int = 0
	var prev: float = c.sample(0.0)
	var rising: bool = false
	for i: int in range(1, 65):
		var v: float = c.sample(float(i) / 64.0)
		if v > prev + 0.0001:
			rising = true
		elif v < prev - 0.0001 and rising:
			n += 1
			rising = false
		prev = v
	return n
