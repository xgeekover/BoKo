extends GdUnitTestSuite
## (그림 다듬기 — D-193, 계획 ID 없음) 월드맵 섬 모형 IslandDiorama — 월드 데이터만으로 섬마다 다른 모습을 만드는가 · 예산 안인가 · 모르는 월드도 꾸며지는가.
## **실물**: 출시 월드 데이터(modules/*/world.json · 허브 씬 마커) · 생성기. 그림(예쁜가)은 여기서 보지 못한다.

const Shipped = preload("res://tests/support/shipped_worlds.gd")
const MODULES: String = "res://modules/"
const PLUGGED: String = "res://tests/fixtures/modules/rehearsal/"      # 끼워 넣는 다섯째 섬의 견본(sky_garden)
const KEYS: String = "res://core/data/assets/asset_keys.json"
const BUDGET: int = 8000                       # tests/performance/budgets.json world_map_island

var _keys: Dictionary = {}


func _resolve(key: String) -> String:
	if _keys.is_empty():
		_read_keys(JSON.parse_string(FileAccess.get_file_as_string(KEYS)))
	return String(_keys.get(key, ""))


## 자산 키 표에서 {key, source}를 모은다(표의 묶음 꼴에 기대지 않는다)
func _read_keys(v: Variant) -> void:
	if v is Array:
		for e: Variant in v:
			_read_keys(e)
	elif v is Dictionary:
		if (v as Dictionary).has("key") and (v as Dictionary).has("source"):
			_keys[String(v["key"])] = String(v["source"])
		for e: Variant in (v as Dictionary).values():
			_read_keys(e)


func _worlds() -> PackedStringArray:
	return DirAccess.get_directories_at(MODULES)


## 출시 섬만 — 명소 수 · 목록이 서로 다름 · 마커 수처럼 실제 콘텐츠를 세는 시험(끼운 섬은 명소가 없어도 된다)
func _shipped() -> Array[String]:
	var out: Array[String] = []
	for id: StringName in Shipped.IDS:
		out.append(String(id))
	return out


func _world(id: String, root: String = MODULES) -> WorldDefinition:
	var issues: Array[SchemaIssue] = []
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(root + id + "/world.json"))
	return WorldDefinition.parse(d, issues, id)


func _hub_scene(id: String, root: String = MODULES) -> String:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(root + id + "/manifest.json"))
	return root + id + "/" + String(d["entry_scene"])


func _palette(w: WorldDefinition) -> LowPolyPalette:
	var p: LowPolyPalette = LowPolyPalette.from_theme(w.theme.get("palette", {}))
	p.tile_style = StringName(String(w.theme.get("tile_style", "grass")))
	return p


func _build(p: LowPolyPalette, items: Array[Dictionary], haze: Color = Color(0, 0, 0, 0)) -> ArrayMesh:
	return IslandDiorama.build(p, items, 7, LowPolyPalette.make_vertex_material(Color.WHITE), haze)


## 출시 월드마다: 고를 명소가 있고 · 그 목록이 서로 다르고 · 메시 하나 · 예산 안 · 섬 자리(반지름)와 이름표 위 높이를 크게 넘지 않는다
func test_every_shipped_world_gets_its_own_model_within_the_budget() -> void:
	var picks: Dictionary = {}
	var problems: Array[String] = []
	for id: String in _shipped():
		var w: WorldDefinition = _world(id)
		var items: Array[Dictionary] = IslandDiorama.plan(w, _resolve, _hub_scene(id))
		var own := PackedStringArray()
		for it: Dictionary in items:
			if not own.has(String(it["gen"])):
				own.append(String(it["gen"]))
		if own.size() < 4:
			problems.append("%s: only %s to choose from" % [id, own])
		own.sort()
		picks["|".join(own)] = id
		var mesh: ArrayMesh = _build(_palette(w), items)
		var tris: int = LowPolyMeshBuilder.count_triangles(mesh)
		var box: AABB = mesh.get_aabb()
		if mesh.get_surface_count() != 1 or tris > BUDGET or tris < 1500:
			problems.append("%s: %d surfaces, %d triangles" % [id, mesh.get_surface_count(), tris])
		if box.end.y < 1.4 or box.end.y > 3.4 or maxf(-box.position.x, box.end.x) > IslandDiorama.RADIUS * 1.35:
			problems.append("%s: model box %s" % [id, box])
	assert_int(picks.size()).override_failure_message("worlds share one landmark list: %s" % str(picks)).is_equal(_shipped().size())
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


## 게시판 · 정거장 · 바닥 · 구름과, 처음부터 있다가 사라지는 것(hidden_when만 — 고장 난 것), 섬 밖의 것은 고르지 않는다
func test_plan_leaves_out_common_and_leaving_props() -> void:
	for id: String in _worlds():
		var w: WorldDefinition = _world(id)
		var leaving: Dictionary = {}
		for s: Variant in w.state_props:
			if (s as Dictionary).has("hidden_when") and not (s as Dictionary).has("visible_when"):
				leaving[(s as Dictionary)["node"]] = true
		var kept: int = 0
		var spots: Dictionary = IslandDiorama.marker_spots(_hub_scene(id))
		for raw: Variant in w.hub_props:
			var gen: StringName = ProceduralAssetLibrary.generator_of(_resolve(String((raw as Dictionary)["asset"])))
			var marker: String = String((raw as Dictionary)["marker"])
			kept += int(gen != &"" and ProceduralAssetLibrary.MESH_GENERATORS.has(gen) and not IslandDiorama.SKIP.has(gen) and not leaving.has(marker)
					and marker != w.hub_stage_board_anchor and not IslandDiorama._off_shore(spots.get(marker, []) as Array, 24.0 if id != "space_adventure" else 21.0))
		assert_int(IslandDiorama.plan(w, _resolve, _hub_scene(id)).size()).override_failure_message(id).is_equal(kept)


## 허브 씬 마커를 읽어 높은 자리의 부속을 제 건물에 붙인다(바람개비 날개 → 탑) — 붙일 곳이 있는 월드가 적어도 하나
## (D-193 검토) 이야기가 끝난 허브에 나타나는 것(멀리 모인 네 섬의 탑 · 바람개비, 새 섬의 언덕)은 섬 밖이라 월드맵 모형에 오르지 않는다 — 별항구의 명소는 그대로 고친 별돛배
func test_things_beyond_the_shore_never_reach_the_model() -> void:
	for id: String in _worlds():
		var w: WorldDefinition = _world(id)
		var spots: Dictionary = IslandDiorama.marker_spots(_hub_scene(id))
		for item: Dictionary in IslandDiorama.plan(w, _resolve, _hub_scene(id)):
			var near: bool = false
			for xf: Transform3D in (item["spots"] as Array):
				near = near or Vector2(xf.origin.x, xf.origin.z).length() <= 24.0
			assert_bool(near or (item["spots"] as Array).is_empty()).override_failure_message("%s: %s stands off the island" % [id, item["gen"]]).is_true()
		if Shipped.has(StringName(id)):
			assert_int(spots.size()).is_greater(10)
	var ships: Array = IslandDiorama.plan(_world("space_adventure"), _resolve, _hub_scene("space_adventure")).filter(
			func(i: Dictionary) -> bool: return i["gen"] == &"space_starship" and int(i["shape"]) == 1)
	assert_int(ships.size()).is_greater_equal(1)
	assert_array(IslandDiorama.plan(_world("space_adventure"), _resolve, _hub_scene("space_adventure")).map(
			func(i: Dictionary) -> StringName: return i["gen"])).not_contains([&"map_tower", &"factory_windmill", &"forest_mushroom_giant"])


func test_hanging_parts_join_their_building() -> void:
	var joined: int = 0
	for id: String in _worlds():
		var w: WorldDefinition = _world(id)
		var with_scene: ArrayMesh = _build(_palette(w), IslandDiorama.plan(w, _resolve, _hub_scene(id)))
		var without: ArrayMesh = _build(_palette(w), IslandDiorama.plan(w, _resolve, ""))
		joined += int(LowPolyMeshBuilder.count_triangles(with_scene) != LowPolyMeshBuilder.count_triangles(without))
	assert_int(joined).is_greater(0)
	assert_dict(IslandDiorama.marker_spots("res://no/such/scene.tscn")).is_empty()


## 데이터가 없거나 모르는 무늬여도 섬이 꾸며진다(빈 소품 = 무늬별 기본 소품) · 같은 입력 = 같은 모형 · 흐림은 모양을 바꾸지 않는다
func test_unknown_world_still_looks_furnished_and_is_deterministic() -> void:
	var bare: int = LowPolyMeshBuilder.count_triangles(IslandDiorama.build_bare(LowPolyPalette.new(), 7, LowPolyPalette.make_vertex_material(Color.WHITE)))
	for style: StringName in [&"grass", &"forest", &"metal", &"space", &"candy"]:
		var p := LowPolyPalette.new({"tile_top": "#F7B6D2", "tile_side": "#8C5A7A", "accent": "#7CE0D3"})
		p.tile_style = style
		var none: Array[Dictionary] = []
		var a: ArrayMesh = _build(p, none)
		var tris: int = LowPolyMeshBuilder.count_triangles(a)
		assert_int(tris).override_failure_message("%s: %d triangles, bare island %d" % [style, tris, bare]).is_greater(bare + 400).is_less_equal(BUDGET)
		var b: ArrayMesh = _build(p, none)
		assert_array(b.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]).is_equal(a.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
		var hazed: ArrayMesh = _build(p, none, Color(0.8, 0.9, 1.0, 0.4))
		assert_array(hazed.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]).is_equal(a.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
		assert_array(hazed.surface_get_arrays(0)[Mesh.ARRAY_COLOR]).is_not_equal(a.surface_get_arrays(0)[Mesh.ARRAY_COLOR])


## 끼워 넣은 섬(허브 소품이 없는 견본 sky_garden)도 월드맵에서 빈 땅이 아니다: 무늬별 기본 소품으로 꾸며지고 · 예산 안 · 출시 섬의 모형과 같은 크기
func test_a_plugged_in_world_is_furnished_on_the_map() -> void:
	var w: WorldDefinition = _world("sky_garden", PLUGGED)
	var items: Array[Dictionary] = IslandDiorama.plan(w, _resolve, _hub_scene("sky_garden", PLUGGED))
	assert_array(items).is_empty()                      # 견본에는 명소가 없다 — 기본 소품 길을 본다
	var p: LowPolyPalette = _palette(w)
	var mesh: ArrayMesh = _build(p, items)
	var bare: int = LowPolyMeshBuilder.count_triangles(IslandDiorama.build_bare(p, 7, LowPolyPalette.make_vertex_material(Color.WHITE)))
	assert_int(LowPolyMeshBuilder.count_triangles(mesh)).is_greater(bare + 400).is_less_equal(BUDGET)
	var box: AABB = mesh.get_aabb()
	assert_float(box.end.y).is_between(1.0, 3.4)
	assert_float(maxf(-box.position.x, box.end.x)).is_less_equal(IslandDiorama.RADIUS * 1.35)


## 보코가 서는 앞 왼쪽 자리에는 무릎보다 높은 것이 없다(보코가 소품에 박히지 않게)
func test_the_boko_spot_stays_clear() -> void:
	for id: String in _worlds():
		var w: WorldDefinition = _world(id)
		var pos: PackedVector3Array = _build(_palette(w), IslandDiorama.plan(w, _resolve, _hub_scene(id))).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var spot := Vector2(IslandDiorama.BOKO_SPOT.x, IslandDiorama.BOKO_SPOT.y)
		var inside: int = 0
		for v: Vector3 in pos:
			inside += int(v.y > 0.35 and Vector2(v.x, v.z).distance_to(spot) < 0.5)
		assert_int(inside).override_failure_message("%s: %d vertices stand in Boko's spot" % [id, inside]).is_equal(0)


## 월드맵 · 첫 화면이 이름으로 부르는 잔 꾸밈이 모두 실제로 있다(없는 이름 = 빈 메시 = 조용히 빠짐)
func test_every_small_decor_named_by_the_menus_exists() -> void:
	var kinds: Array[StringName] = []
	for style: StringName in IslandDiorama.SCATTER:
		for spec: Array in IslandDiorama.SCATTER[style]:
			kinds.append(spec[0])
	for it: Array in MenuIsland.PLANTS:
		kinds.append(it[0])
	for kind: StringName in kinds:
		assert_int(LowPolyDecor.build(kind, LowPolyPalette.new()).triangle_count()).override_failure_message(String(kind)).is_greater(0)
