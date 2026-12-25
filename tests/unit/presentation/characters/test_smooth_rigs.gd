extends GdUnitTestSuite
## (그림 다듬기 — D-193, 계획 ID 없음) 매끈해진 캐릭터: 법선이 섞이고 바깥을 본다(뒤집힌 그늘 없음) · 몸 색은 여전히 body_color로 바뀐다 · **걸리는 폭은 예전 그대로**
## (NPC 충돌 반지름 = 보이는 메시에서 잰다 — NpcView._fit_body) · 같은 몸을 쓰는 친구도 성격(눈 · 소품)이 다르다 · 표정 8종(DialogueBox.EMOTES)이 얼굴을 바꾸고 neutral로
## 돌아온다 · 눈 · 입은 몸 앞 곡면에 붙어 있다 · 모자는 앞이 뒤보다 길다(방향 단서 D2).
## **실물**: RigFactory · ProceduralBokoRig/ProceduralNpcRig · 네 월드의 world.json 겉모습 · asset_keys.json · budgets.json. 대역 없음.

const SmoothCheck = preload("res://tests/support/smooth_mesh_check.gd")
const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const BUDGETS_FILE: String = "res://tests/performance/budgets.json"
const WORLDS: Array[String] = ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]
## 다듬기 전(Core 0.4.0) 몸이 차지하던 반지름(m) — 걷는 길과 막힌 자리가 바뀌면 안 된다(ART_POLISH 4절)
const FOOTPRINT: Dictionary = {
	"npc_lumi": 0.464, "npc_bau": 0.387, "npc_sol": 0.387, "npc_otto": 0.317, "npc_do": 0.407, "npc_re": 0.407, "npc_mi": 0.407,
	"npc_bandi": 0.700, "npc_pori": 0.400, "npc_sori": 0.400, "npc_moss": 0.737, "npc_nova": 0.440, "npc_sem": 0.487, "npc_tangly": 0.367,
}
const FOOTPRINT_TOL: float = 0.006

var _factory: RigFactory


func before_test() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	_factory = RigFactory.from_key_table(AssetKeyTable.from_dict(j.data).value, ProceduralAssetLibrary.new())


## 출시 네 월드의 NPC 겉모습 전부: npc id 끝 이름 → 리그
func _friends() -> Dictionary:
	var out: Dictionary = {}
	for w: String in WORLDS:
		var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/world.json" % w))
		for n: Dictionary in doc["npcs"]:
			out[String(n["npc_id"]).get_slice(".", 1)] = _factory.create(StringName(String(n["rig"])), RigFactory.loadout_from_appearance(n["appearance"]))
	return out


static func _meshes(rig: Node, skip_cosmetics: bool = true) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.mesh.get_surface_count() == 0 or String(mi.name) == "BlobShadow" or (skip_cosmetics and String(mi.name).begins_with("Cosmetic_")):
			continue
		out.append(mi)
	return out


func test_every_character_is_smooth_with_outward_normals_and_within_budget() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BUDGETS_FILE))).is_equal(OK)
	var rows: Dictionary = (j.data as Dictionary)["triangles"]
	var all: Dictionary = _friends()
	assert_int(all.size()).is_equal(FOOTPRINT.size())
	all["boko"] = _factory.create(&"core.rig.boko", {})
	for who: String in all.keys():
		var rig: ProceduralRig = all[who] as ProceduralRig
		for emote: StringName in DialogueBox.EMOTES:                          # 표정마다 눈 · 입 메시가 다르다
			rig.set_emote(emote)
			var total: int = 0
			for mi: MeshInstance3D in _meshes(rig):
				var a: Array = mi.mesh.surface_get_arrays(0)
				total += LowPolyMeshBuilder.count_triangles(mi.mesh)
				assert_int(SmoothCheck.wrong_normals(a)).override_failure_message("%s %s %s" % [who, emote, mi.name]).is_equal(0)
			if emote == &"neutral":
				var cap: int = int(rows["boko" if who == "boko" else "npc"])
				assert_int(total).override_failure_message("%s = %d triangles > %d" % [who, total, cap]).is_less_equal(cap)
		var body: MeshInstance3D = rig.find_child("BodyMesh", true, false) as MeshInstance3D
		assert_float(SmoothCheck.smooth_share(body.mesh.surface_get_arrays(0))).override_failure_message(who).is_greater(0.95)
		rig.free()


func test_body_keeps_its_data_colour() -> void:
	var boko: ProceduralRig = _factory.create(&"core.rig.boko", {&"body_color": {"kind": "color", "color": "#0096D6"}}) as ProceduralRig
	var body: MeshInstance3D = boko.find_child("BodyMesh", true, false) as MeshInstance3D
	assert_str((body.material_override as StandardMaterial3D).albedo_color.to_html(false)).is_equal("0096d6")
	# 정점 색은 옅은 그늘만 — 재질 색이 그대로 보인다
	for c: Color in body.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray:
		assert_float(c.get_luminance()).is_greater(0.8)
	boko.free()


func test_friends_keep_their_footprint() -> void:
	var all: Dictionary = _friends()
	for who: String in all.keys():
		var rig: Node3D = all[who]
		var frame := Node3D.new()
		frame.add_child(rig)
		var r: float = PropCollision.meshes_footprint_radius(rig, frame, 0.0, NpcView.BODY_HEIGHT, QualityPresets.BLOB_SHADOW_GROUP)
		assert_float(r).override_failure_message("%s now takes %.3f m (was %.3f m)" % [who, r, FOOTPRINT[who]]) \
				.is_between(float(FOOTPRINT[who]) - FOOTPRINT_TOL, float(FOOTPRINT[who]) + FOOTPRINT_TOL)
		frame.free()


## 루미 · 바우 · 솔 · 포리는 같은 몸(npc_basic) — 액세서리가 정하는 성격으로 얼굴과 소품이 서로 다르다. 액세서리를 바꿔 입히면 성격도 따라 바뀐다
func test_friends_sharing_a_body_have_their_own_face() -> void:
	var all: Dictionary = _friends()
	var seen: Dictionary = {}
	for who: String in ["npc_lumi", "npc_bau", "npc_sol", "npc_pori"]:
		var rig: ProceduralNpcRig = all[who]
		assert_str(String(rig.shape)).is_equal("basic")
		var f: Mesh = (rig.find_child("Features", true, false) as MeshInstance3D).mesh
		var key: String = "%d %s" % [LowPolyMeshBuilder.count_triangles(f), f.get_aabb()]
		assert_bool(seen.has(key)).override_failure_message("%s looks like %s" % [who, seen.get(key, "")]).is_false()
		seen[key] = who
	var lumi: ProceduralNpcRig = all["npc_lumi"]
	var before: Mesh = (lumi.find_child("Features", true, false) as MeshInstance3D).mesh
	lumi.apply_cosmetics(RigFactory.loadout_from_appearance({"body_color": "#7FA7FF", "accessory": "core.mesh.acc_hardhat"}))
	assert_bool((lumi.find_child("Features", true, false) as MeshInstance3D).mesh.get_aabb().is_equal_approx(before.get_aabb())).is_false()
	for who: String in all.keys():
		(all[who] as Node).free()


func test_every_dialogue_emote_changes_the_face_and_neutral_restores_it() -> void:
	for e: StringName in DialogueBox.EMOTES:
		assert_bool(ProceduralRig.EMOTE_FACES.has(e)).override_failure_message(String(e)).is_true()
	for key: StringName in [&"core.rig.boko", &"core.rig.npc_basic", &"core.rig.npc_turtle", &"core.rig.tangly"]:
		var rig: ProceduralRig = _factory.create(key, {}) as ProceduralRig
		var calm: Array = _face(rig)
		for e: StringName in DialogueBox.EMOTES:
			rig.set_emote(e)
			if e != &"neutral":
				assert_bool(_face(rig) == calm).override_failure_message("%s %s = neutral face" % [key, e]).is_false()
		rig.set_emote(&"no_such_emote")                                       # 모르는 이름 = neutral
		assert_bool(_face(rig) == calm).override_failure_message(String(key)).is_true()
		rig.free()


## 얼굴 상태: 눈 메시 · 크기 · 자리 · 입 메시
static func _face(rig: Node) -> Array:
	var out: Array = []
	for n: String in ["EyeL", "EyeR", "Mouth"]:
		var mi: MeshInstance3D = rig.find_child(n, true, false) as MeshInstance3D
		out.append_array([mi.mesh, mi.scale.snapped(Vector3.ONE * 0.001), mi.position.snapped(Vector3.ONE * 0.001)])
	return out


## 눈 · 입 자리 = 몸 앞 곡면 바로 앞(뜨거나 파묻히지 않는다)
func test_eyes_and_mouth_sit_on_the_body_surface() -> void:
	var boko: ProceduralRig = _factory.create(&"core.rig.boko", {}) as ProceduralRig
	for n: String in ["EyeL", "EyeR", "Mouth"]:
		var at: Vector3 = (boko.find_child(n, true, false) as Node3D).position
		assert_float(BokoParts.plate_front_z(at.x, at.y) - at.z).override_failure_message("boko %s" % n).is_between(-0.004, 0.012)
	boko.free()
	for shape: StringName in NpcParts.SHAPES:
		var rig := ProceduralNpcRig.new(shape)
		rig.configure(_factory.library())
		for n: String in ["EyeL", "EyeR", "Mouth"]:
			var at: Vector3 = (rig.find_child(n, true, false) as Node3D).position
			assert_float(NpcParts.face_z(shape, at.x, at.y) - at.z).override_failure_message("%s %s" % [shape, n]).is_between(-0.004, 0.012)
		rig.free()


## 모든 모자 = 앞(−Z)이 뒤보다 뚜렷이 길고(§3.2 D2 — 위에서 봐도 앞이 보인다), 안쪽 끝이 몸 꼭대기 속까지 내려와 틈이 없다
func test_every_hat_points_forward_and_wraps_the_head() -> void:
	var lib: ProceduralAssetLibrary = _factory.library()
	for gen: StringName in lib.mesh_generators():
		if not String(gen).begins_with("hat_"):
			continue
		var box: AABB = lib.build_mesh(gen).get_aabb()
		assert_float(-box.position.z).override_failure_message("%s front" % gen).is_greater(box.end.z + 0.04)
		assert_float(box.size.y).override_failure_message("%s height" % gen).is_less_equal(LowPolyCosmetics.HAT_MAX_HEIGHT)
		assert_float(BokoParts.HEAD_SOCKET.y + box.position.y).override_failure_message("%s floats" % gen).is_less(BokoParts.BODY_SIZE.y - 0.04)
