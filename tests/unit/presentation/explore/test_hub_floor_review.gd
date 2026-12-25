extends GdUnitTestSuite
## (그래픽 점검 0.5.0 — 계획 ID 없음) 섬 바닥의 꾸밈을 메시로 잰다: ① 납작한 꾸밈에 구멍이 없다(별항구 큰 분화구 안으로 흰 땅이 비쳤다) ② 같은 높이로 포개진 면이 없다
## (떨리는 얼룩) ③ 공장섬 남쪽에도 볼 것이 있다 — 큰 바닥 표시 · 화단 · 배선, 낮고(보코 무릎 아래) 충돌 없이 부름 하나로 ④ 다른 섬의 명소를 인 먼 섬은 **그 섬의 땅**이다
## (공장 이야기의 숲섬이 안전띠를 둘렀고, 끝 이야기의 네 섬이 모두 같은 잿빛 바위였다). **실물**: 네 섬의 world.json · hub.tscn · 자산 키 표. 대역 없음.

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const FLAT_KINDS: Dictionary = {&"bigcrater": 0.62, &"crater": 0.50, &"hatch": 0.45, &"cobble": 0.12, &"stud": 0.05}      # 모양 → 꽉 차 있어야 하는 반지름
const GROUND: float = 0.001


func test_flat_decor_lets_no_ground_through() -> void:
	for kind: StringName in FLAT_KINDS:
		for v: int in range(LowPolyDecor.shape_count(kind)):
			var tris: PackedVector3Array = _up_faces(LowPolyDecor.build(kind, LowPolyPalette.new({"tile_top": "#D3DCEB"}), v).commit())
			var holes: int = 0
			for q: Vector2 in _grid(float(FLAT_KINDS[kind]), 0.013):
				holes += int(_heights(tris, q).is_empty())
			assert_int(holes).override_failure_message("%s shows the ground through %d of its spots" % [kind, holes]).is_equal(0)


func test_flat_decor_has_no_two_faces_at_the_same_height() -> void:
	for kind: StringName in FLAT_KINDS:
		for v: int in range(LowPolyDecor.shape_count(kind)):
			var tris: PackedVector3Array = _up_faces(LowPolyDecor.build(kind, LowPolyPalette.new({"tile_top": "#D3DCEB"}), v).commit())
			var fights: int = 0
			for q: Vector2 in _grid(float(FLAT_KINDS[kind]), 0.017):
				var hs: PackedFloat32Array = _heights(tris, q)
				hs.sort()
				if hs.size() >= 2 and hs[hs.size() - 1] - hs[hs.size() - 2] < 0.0008:
					fights += 1
			assert_int(fights).override_failure_message("%s: two faces fight at %d spots" % [kind, fights]).is_equal(0)


## 땅(y = 0)에 놓인 꾸밈의 윗면은 땅보다 높다 — 멀리서 보아도 땅과 싸우지 않게
func test_floor_decor_stays_above_the_ground() -> void:
	for style: StringName in LowPolyDecor.KINDS:
		for spec: Array in LowPolyDecor.kinds(style):
			var least: float = INF
			var tris: PackedVector3Array = _up_faces(LowPolyDecor.build(spec[0], LowPolyPalette.new(), 0).commit())
			for i: int in range(0, tris.size(), 3):
				least = minf(least, maxf(maxf(tris[i].y, tris[i + 1].y), tris[i + 2].y))
			assert_float(least * float(spec[2])).override_failure_message("%s %s lies in the ground" % [style, spec[0]]).is_greater(0.004)


func test_the_factory_floor_has_yards_and_no_large_bare_ground() -> void:
	var hub: Dictionary = _open("robo_factory")
	var yards: MeshInstance3D = (hub["decor"] as Node3D).get_node_or_null(^"Yards") as MeshInstance3D
	assert_object(yards).is_not_null()
	assert_int(yards.mesh.get_surface_count()).is_equal(1)
	assert_int(LowPolyMeshBuilder.count_triangles(yards.mesh)).is_less(6000)
	var box: AABB = yards.mesh.get_aabb()
	assert_float(box.end.y).override_failure_message("yards must stay below Boko's chest").is_less(0.5)
	assert_float(box.position.y).is_greater_equal(-0.001)
	# 남쪽 절반에서 가장 넓은 빈터: 큰 것(마당 · 소품 · 광장 · 언덕) 어느 것에서도 멀리 떨어진 자리가 없다
	var things: Array[Vector3] = [Vector3(0.0, 5.0, 5.0)]
	for it: Dictionary in hub["placed"]:
		if it["generator"] == &"island_hub" or it["generator"] == &"cloud" or it["generator"] == &"ground_cover" or it["mesh"] == null:
			continue
		var foot: float = HubDecor._footprint(it["mesh"], 0.6)
		for xf: Transform3D in it["spots"]:
			if foot > 0.4:
				things.append(Vector3(xf.origin.x, xf.origin.z, foot * xf.basis.x.length()))
	var ground: PackedVector3Array = yards.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var widest: float = 0.0
	var at := Vector2.ZERO
	for q: Vector2 in _grid(float(hub["radius"]) * 0.80, 1.1):
		if q.y < 2.0:
			continue
		var room: float = float(hub["radius"]) * 0.9 - q.length()
		for t: Vector3 in things:
			room = minf(room, Vector2(t.x, t.y).distance_to(q) - t.z)
		if room <= widest:
			continue
		for v: Vector3 in ground:
			room = minf(room, Vector2(v.x, v.z).distance_to(q))
			if room <= widest:
				break
		if room > widest:
			widest = room
			at = q
	assert_float(widest).override_failure_message("%.1f m of bare floor around (%.0f, %.0f)" % [widest, at.x, at.y]).is_less(3.6)


## 디딜 수 있는 땅(본섬 · 전망섬)에서 카메라가 나갈 수 있는 거리 안으로 구름이 들어오지 않는다 — 오가는 폭의 두 끝에서도
func test_clouds_never_enter_the_cameras_room() -> void:
	for w: String in ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]:
		var hub: Dictionary = _open(w)
		var grounds: Array[Vector3] = []                       # (x, z, 반지름)
		for it: Dictionary in hub["placed"]:
			if it["generator"] == &"island_hub" or (it["generator"] == &"island_chunk" and bool(it["collide"])):
				for xf: Transform3D in it["spots"]:
					var b: AABB = (it["mesh"] as Mesh).get_aabb()
					grounds.append(Vector3(xf.origin.x, xf.origin.z, minf(b.size.x, b.size.z) * 0.5 * xf.basis.x.length()))
		assert_int(grounds.size()).is_greater(0)
		var seen: int = 0
		for it: Dictionary in hub["placed"]:
			if it["generator"] != &"cloud" or (it["spots"] as Array).size() < 2:
				continue                                             # 하나만 놓은 구름 = 이야기 소품(탱글이 둥지)
			for xf: Transform3D in it["spots"]:
				for sway: float in [-1.0, 0.0, 1.0]:
					var box: AABB = Transform3D(Basis(Vector3.UP, sway * HubDecor.CLOUD_DRIFT), Vector3.ZERO) * xf * (it["mesh"] as Mesh).get_aabb()
					if box.end.y < -3.0 or box.position.y > 12.0:
						continue                                       # 발아래 · 머리 위 하늘
					seen += 1
					for g: Vector3 in grounds:
						var gap: float = Vector2(box.get_center().x, box.get_center().z).distance_to(Vector2(g.x, g.y)) - g.z - maxf(box.size.x, box.size.z) * 0.5
						assert_float(gap).override_failure_message("%s: a cloud comes within %.1f m of the ground at (%.0f, %.0f)" % [w, gap, g.x, g.y]) \
								.is_greater(CameraTuning.ZOOM_MAX * cos(deg_to_rad(CameraTuning.PITCH_DEG)))
		if w != "mystery_forest":                                  # 숲섬 구름은 모두 높다
			assert_int(seen).override_failure_message(w).is_greater(0)


func test_far_islands_look_like_the_world_whose_landmark_they_carry() -> void:
	# 마커 → 그 자리 명소의 무늬
	var expected: Dictionary = {
		"robo_factory": [["ForestChunk", &"forest"]],
		"space_adventure": [["GatherChunks", &"grass"], ["GatherChunks", &"metal"], ["GatherChunks", &"forest"], ["GatherChunks", &"space"]],
	}
	for w: String in expected:
		var hub: Dictionary = _open(w)
		var looks: Dictionary = {}
		for it: Dictionary in hub["placed"]:
			if it["generator"] == &"island_chunk" and not bool(it["collide"]):
				var marker: String = String((it["holder"] as Node).get_parent().name)
				for s: StringName in (it["looks"] as Array[StringName]):
					looks["%s/%s" % [marker, s]] = true
		for want: Array in expected[w]:
			assert_bool(looks.has("%s/%s" % want)).override_failure_message("%s: no %s island at %s (%s)" % [w, want[1], want[0], looks.keys()]).is_true()
	# 땅 색: 숲을 인 섬은 초록, 공장섬 둘레의 안전띠(주황)가 없다
	var root: Node3D = _open("robo_factory")["root"]
	var chunk: MeshInstance3D = root.find_child("ForestChunk", true, false).find_child("Mesh", true, false) as MeshInstance3D
	var green: int = 0
	var up: int = 0
	var orange: int = 0
	var arrays: Array = chunk.mesh.surface_get_arrays(0)
	for i: int in range((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()):
		var c: Color = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray)[i]
		if (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i].y > 0.9 and absf((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)[i].y) < 0.01:
			up += 1
			green += int(c.g > c.r and c.g > c.b)
		orange += int(c.r > 0.75 and c.g < c.r * 0.72 and c.b < c.r * 0.5)
	assert_float(float(green) / float(up)).override_failure_message("the forest island is not green").is_greater(0.8)
	assert_int(orange).override_failure_message("the forest island wears factory hazard stripes").is_equal(0)


# ------------------------------------------------------------------------------------------------
## 위를 보는 삼각형만
static func _up_faces(mesh: ArrayMesh) -> PackedVector3Array:
	var out := PackedVector3Array()
	var v: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
	for i: int in range(0, v.size(), 3):
		if n[i].y > 0.2:
			out.append_array([v[i], v[i + 1], v[i + 2]])
	return out


static func _heights(tris: PackedVector3Array, q: Vector2) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i: int in range(0, tris.size(), 3):
		var a := Vector2(tris[i].x, tris[i].z)
		var b := Vector2(tris[i + 1].x, tris[i + 1].z)
		var c := Vector2(tris[i + 2].x, tris[i + 2].z)
		var d: float = (b - a).cross(c - a)
		if absf(d) < 1e-9:
			continue
		var u: float = (q - a).cross(c - a) / d
		var w: float = (b - a).cross(q - a) / d
		if u > 0.0 and w > 0.0 and u + w < 1.0:
			out.append(tris[i].y + (tris[i + 1].y - tris[i].y) * u + (tris[i + 2].y - tris[i].y) * w)
	return out


static func _grid(radius: float, step: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n: int = int(radius / step)
	for x: int in range(-n, n + 1):
		for y: int in range(-n, n + 1):
			var q := Vector2(float(x) + 0.317, float(y) + 0.171) * step
			if q.length() < radius:
				out.append(q)
	return out


func _open(world_id: String) -> Dictionary:
	var world: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/world.json" % world_id))
	var look := LowPolyPalette.from_theme(world["theme"]["palette"])
	look.tile_style = StringName(String(world["theme"]["tile_style"]))
	var root: Node3D = auto_free((load("res://modules/%s/scenes/hub.tscn" % world_id) as PackedScene).instantiate())
	var keys: AssetKeyTable = AssetKeyTable.from_dict(JSON.parse_string(FileAccess.get_file_as_string(KEYS_FILE)) as Dictionary).value
	var placer := HubProps.from_key_table(keys, ProceduralAssetLibrary.new(look))
	placer.apply(world["hub"]["props"], root)
	var stops: Array[Dictionary] = []
	for npc: Dictionary in world["npcs"]:
		stops.append({"at": (root.find_child(String(npc["hub_anchor"]), true, false) as Node3D).position, "radius": 0.3})
	for marker: String in [String(world["hub"]["stage_board_anchor"]), WorldHubController.GATE_MARKER]:
		stops.append({"at": (root.find_child(marker, true, false) as Node3D).position, "radius": 0.3})
	var decor: Node3D = HubDecor.build(placer.library(), look.tile_style, placer.get_placed(), stops)
	root.add_child(decor)
	var radius: float = HubDecor.DEFAULT_ISLAND_RADIUS
	for it: Dictionary in placer.get_placed():
		if it["generator"] == &"island_hub" and float(it["size"]) > 0.0:
			radius = float(it["size"])
	return {"root": root, "decor": decor, "placed": placer.get_placed(), "radius": radius}
