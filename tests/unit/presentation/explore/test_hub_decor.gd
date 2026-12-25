extends GdUnitTestSuite
## 섬 자동 꾸밈의 약속(그림 다듬기 — D-193)을 **실물 네 섬**(world.json + hub.tscn + 자산 키 표)으로 본다: 길이 연못 · 건물 · 소품을 가로지르지 않고 NPC 앞까지
## 닿는다 · 길과 디딤돌은 길 안내 점보다 낮다 · 허리 위로 올라오는 꾸밈은 닿을 수 없는 곁섬에만 있다 · 꾸밈에는 충돌이 없다 · 움직임 줄이기면 모두 멈추고
## 제자리로 돌아온다. 대역 없음.

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const WORLDS: Array[String] = ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]
const HUB_SURFACES_MAX: int = 70
const GUIDE_DOT_BOTTOM: float = 0.025        # WorldHubController.show_guide: 땅 + 0.04 m, 두께 0.03 m


func test_paths_reach_the_npcs_and_cross_no_pond_building_or_prop() -> void:
	for w: String in WORLDS:
		var hub: Dictionary = _open(w)
		var line: PackedVector3Array = _vertices(hub["decor"], "Paths")
		assert_int(line.size()).override_failure_message(w).is_greater(300)
		var top: float = 0.0
		for v: Vector3 in line:
			top = maxf(top, v.y)
		assert_float(top).override_failure_message("%s path top %.3f hides the guide dots" % [w, top]).is_less(GUIDE_DOT_BOTTOM + 0.001)
		for npc: Vector3 in hub["npcs"]:
			var near: float = INF
			for v: Vector3 in line:
				near = minf(near, Vector2(v.x - npc.x, v.z - npc.z).length())
			assert_float(near).override_failure_message("%s: no path within 1.6 m of the NPC at %s (%.2f)" % [w, npc, near]).is_less(1.6)
		var bad: Array[String] = []
		for it: Dictionary in hub["placed"]:
			var gen: StringName = it["generator"]
			if HubDecor.PASSABLE.has(gen) or not (bool(it["collide"]) or gen == &"pond") or bool(it.get("later", false)):
				continue
			if [&"island_hub", &"island_chunk", &"hill", &"space_deck_panel", &"forest_fog_bank", &"bridge_span", &"stepping_stone"].has(gen):
				continue
			var foot: float = HubDecor._footprint(it["mesh"], 0.6)
			for xf: Transform3D in it["spots"]:
				var r: float = minf(foot * xf.basis.x.length(), 0.75 * foot) if foot > 1.0 else foot * 0.5      # 모서리가 살짝 닿는 것은 괜찮다
				var inside: int = 0
				for v: Vector3 in line:
					inside += int(Vector2(v.x - xf.origin.x, v.z - xf.origin.z).length() < r * 0.6)
				var goal: bool = false                       # 길이 닿을 자리에 선 것(게시판 · 표지)은 둥근 터 위에 있다
				for s: Vector3 in hub["stops"]:
					goal = goal or Vector2(s.x - xf.origin.x, s.z - xf.origin.z).length() < 0.6
				if inside > 0 and not goal and not _on_floor(Vector2(xf.origin.x, xf.origin.z), hub["placed"]):
					bad.append("%s at (%.1f, %.1f): %d" % [gen, xf.origin.x, xf.origin.z, inside])
		assert_array(bad).override_failure_message("%s paths cross %s" % [w, str(bad)]).is_empty()


func test_decor_is_low_where_boko_walks_and_has_no_collision() -> void:
	for w: String in WORLDS:
		var hub: Dictionary = _open(w)
		var decor: Node3D = hub["decor"]
		assert_int(decor.find_children("*", "CollisionShape3D", true, false).size()).is_equal(0)
		assert_int(decor.get_node(^"Scatter").get_child_count()).override_failure_message(w).is_greater(5)
		assert_object(decor.get_node_or_null(^"Islets/Isles")).override_failure_message(w).is_not_null()
	# 흩뿌리는 모양 × 가장 큰 배율(밑동 두르기 1.3) — 보코 어깨(0.8 m) 아래
	for style: StringName in LowPolyDecor.KINDS:
		for spec: Array in LowPolyDecor.kinds(style):
			for v: int in range(LowPolyDecor.shape_count(spec[0])):
				var tall: float = LowPolyDecor.build(spec[0], LowPolyPalette.new(), v).commit().get_aabb().end.y
				assert_float(tall * maxf(float(spec[3]), 1.3)).override_failure_message("%s %s" % [style, spec[0]]).is_less(0.8)
	# 곁섬: 섬 둘레에서 3 m 넘게 떨어지고(섬 반지름까지 뺀 틈) 3 m 넘게 아래 — 뛰어도 닿지 않는다. 섬 밖에 놓인 것과 겹치지 않는다
	for radius: float in [21.0, 24.0]:
		var away: Array[Vector2] = [Vector2(-31.8, -4.0)]
		var spots: Array[Transform3D] = HubDecor.islet_spots(radius, away)
		assert_int(spots.size()).is_between(5, 9)
		for xf: Transform3D in spots:
			var at := Vector2(xf.origin.x, xf.origin.z)
			assert_float(at.length() - 2.35 * xf.basis.x.length()).is_greater(radius + 3.0)
			assert_float(xf.origin.y).is_less(-3.0)
			assert_float(at.distance_to(away[0])).is_greater(8.5)


func test_hub_life_moves_and_stops_with_reduce_motion() -> void:
	var hub: Dictionary = _open("adventure_island")
	var life: HubLife = (hub["decor"] as Node3D).get_node(NodePath(HubDecor.LIFE_NAME)) as HubLife
	assert_int(life.count()).is_between(6, 40)
	var rest: Array[Transform3D] = []
	for n: Node3D in life._nodes:
		rest.append(n.transform)
	add_child(hub["root"])
	for i: int in range(5):
		await get_tree().process_frame
	var moved: int = 0
	for i: int in range(rest.size()):
		moved += int(life._nodes[i].is_visible_in_tree() and not life._nodes[i].transform.is_equal_approx(rest[i]))
	assert_int(moved).is_greater(3)
	life.set_reduce_motion(true)
	assert_bool(life.is_processing()).is_false()
	for i: int in range(3):
		await get_tree().process_frame
	for i: int in range(rest.size()):
		assert_bool(life._nodes[i].transform.is_equal_approx(rest[i])).override_failure_message(String(life._nodes[i].name)).is_true()
	remove_child(hub["root"])


func test_light_pool_only_under_lit_lamps_and_hidden_with_them() -> void:
	var hub: Dictionary = _open("robo_factory")
	var root: Node3D = hub["root"]
	assert_object(root.find_child("HallLampsOn", true, false).find_child("LightPool", true, false)).is_not_null()
	assert_object(root.find_child("HallLampsOff", true, false).find_child("LightPool", true, false)).is_null()


# ------------------------------------------------------------------------------------------------
## 실물 섬 하나: {root, decor, placed, npcs(자리), stops(길이 닿을 자리), radius}
func _open(world_id: String) -> Dictionary:
	var keys := JSON.new()
	assert_int(keys.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	var w := JSON.new()
	assert_int(w.parse(FileAccess.get_file_as_string("res://modules/%s/world.json" % world_id))).is_equal(OK)
	var world: Dictionary = w.data
	var look := LowPolyPalette.from_theme(world["theme"]["palette"])
	look.tile_style = StringName(String(world["theme"]["tile_style"]))
	var root: Node3D = auto_free((load("res://modules/%s/scenes/hub.tscn" % world_id) as PackedScene).instantiate())
	var placer := HubProps.from_key_table(AssetKeyTable.from_dict(keys.data).value, ProceduralAssetLibrary.new(look))
	placer.apply(world["hub"]["props"], root)
	var npcs: Array[Vector3] = []
	var stops: Array[Dictionary] = []
	for npc: Dictionary in world["npcs"]:
		var at: Vector3 = (root.find_child(String(npc["hub_anchor"]), true, false) as Node3D).position
		if at.y < 0.5:
			npcs.append(at)
		stops.append({"at": at, "radius": 0.3})
	for name_in_scene: String in [String(world["hub"]["stage_board_anchor"]), WorldHubController.GATE_MARKER]:
		stops.append({"at": (root.find_child(name_in_scene, true, false) as Node3D).position, "radius": 0.3})
	var decor: Node3D = HubDecor.build(placer.library(), look.tile_style, placer.get_placed(), stops)
	root.add_child(decor)
	var radius: float = 24.0
	for it: Dictionary in placer.get_placed():
		if it["generator"] == &"island_hub" and float(it["size"]) > 0.0:
			radius = float(it["size"])
	var goals: Array[Vector3] = []
	for s: Dictionary in stops:
		goals.append(s["at"])
	return {"root": root, "decor": decor, "placed": placer.get_placed(), "npcs": npcs, "stops": goals, "radius": radius}


static func _vertices(decor: Node3D, node_name: String) -> PackedVector3Array:
	return (decor.get_node(NodePath(node_name)) as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]


## 광장 · 데크 위에 선 것(길이 그 밑으로 들어간다)
static func _on_floor(at: Vector2, placed: Array[Dictionary]) -> bool:
	for it: Dictionary in placed:
		if it["generator"] == &"plaza" or it["generator"] == &"space_deck_panel":
			for xf: Transform3D in it["spots"]:
				if Vector2(xf.origin.x, xf.origin.z).distance_to(at) < HubDecor._footprint(it["mesh"], 0.6):
					return true
	return false


## 섬 하나를 그리는 부름(PERFORMANCE_PLAN §5.1 — 허브 화질 낮음 150: 친구 · 보코 · 화면 글 몫을 빼고 섬과 꾸밈에 쓸 수 있는 수). 화면 밖을 빼지 않은 전체 표면 수라 실제 부름보다 크다
func test_the_island_and_its_decor_stay_within_the_draw_budget() -> void:
	for w: String in WORLDS:
		var root: Node3D = _open(w)["root"]
		var count: int = 0
		for n: Node in root.find_children("*", "GeometryInstance3D", true, false):
			var gi: GeometryInstance3D = n as GeometryInstance3D
			var mesh: Mesh = (gi as MeshInstance3D).mesh if gi is MeshInstance3D else (gi as MultiMeshInstance3D).multimesh.mesh if gi is MultiMeshInstance3D else null
			count += mesh.get_surface_count() if mesh != null else 1
		assert_int(count).override_failure_message("%s draws %d surfaces" % [w, count]).is_less_equal(HUB_SURFACES_MAX)
		assert_int(root.find_child("Islets", true, false).get_child_count()).is_equal(1)
