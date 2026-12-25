extends GdUnitTestSuite
## (그림 다듬기 — D-193, 계획 ID 없음) 퍼즐 판 둘레의 약속: 섬 뿌리 · 꾸밈 · 곁섬(BoardIsland) · 하늘(BoardSky) · 층 그늘과 발밑 그늘(BoardShade) · 칸 색 차이(BoardView).
## 꾸밈은 놀이 정보를 가리지 않고(어느 프리셋 · 90° 돌리기에서도), 안개 속 자리를 새게 하지 않고, draw call을 칸 수만큼 늘리지 않는다.
## 실물만: BoardPresenter · BoardView · CameraController · ProceduralAssetLibrary · QualityPresets. 메시의 정점 값으로 본다(headless).

const THEMES: Array = [
	[&"grass", {}],
	[&"metal", {"sky_top": "#7FB8E6", "sky_bottom": "#FBE3C4", "tile_top": "#9FB2C4", "tile_side": "#5B6C80", "accent": "#FF8C42", "fog": "#F3E6D8"}],
	[&"forest", {"sky_top": "#7B6FD6", "sky_bottom": "#F6C6E0", "tile_top": "#5DB88A", "tile_side": "#7A5C8C", "accent": "#FFE66D", "fog": "#DCD3F7"}],
	[&"space", {"sky_top": "#3B3F9E", "sky_bottom": "#8A7BE0", "tile_top": "#D3DCEB", "tile_side": "#7A86A8", "accent": "#4DF0FF", "fog": "#5A5FB8"}],
]
## 길 · 구멍 · 넓은 판 · 한 줄
const BOARDS: Array = [["..G", ".__", ".__"], [".._..", "._~_.", "....."], ["......", ".#..~.", "......", "..##..", "......", ".....G"], ["........G"], ["."]]


func _library(theme: Array) -> ProceduralAssetLibrary:
	var lib := ProceduralAssetLibrary.new(LowPolyPalette.from_theme(theme[1]))
	lib.palette.tile_style = theme[0]
	return lib


func _view(rows: Array, lib: ProceduralAssetLibrary, heights: Array = []) -> BoardView:
	var v: BoardView = auto_free(BoardView.new())
	v.build({"size": [String(rows[0]).length(), rows.size()], "tiles": rows, "heights": heights}, lib)
	return v


static func _verts(mesh: ArrayMesh) -> PackedVector3Array:
	return mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]


## 그 점에서 가장 가까운 타일 칸(사각형)까지의 수평 거리 — 칸 위 = 0
static func _from_tiles(v: BoardView, p: Vector3) -> float:
	var best: float = INF
	for z: int in range(v.get_board_size().y):
		for x: int in range(v.get_board_size().x):
			if v.get_tile(Vector2i(x, z)) != BoardView.VOID_TILE:
				best = minf(best, Vector2(maxf(absf(p.x - float(x)) - 0.5, 0.0), maxf(absf(p.z - float(z)) - 0.5, 0.0)).length())
	return best


# ------------------------------------------------------------------------------------------------ 섬

## 뿌리는 타일이 있는 칸 밑에만 매달린다: 판 윤곽 밖으로 거의 나가지 않고, 빈 칸 한가운데는 뚫려 있다. 같은 판 = 같은 섬
func test_root_follows_the_board_outline_and_leaves_holes_open() -> void:
	for theme: Array in THEMES:
		var lib: ProceduralAssetLibrary = _library(theme)
		for rows: Array in BOARDS:
			var v: BoardView = _view(rows, lib)
			var mesh: ArrayMesh = BoardIsland.build_mesh(v, lib, false, false)
			var pts: PackedVector3Array = _verts(mesh)
			assert_int(mesh.get_surface_count()).is_equal(1)
			assert_object(mesh.surface_get_material(0)).is_same(lib.material())
			var deepest: float = 0.0
			for p: Vector3 in pts:
				assert_float(p.y).is_less(-LowPolyPuzzle.BEVEL)
				assert_float(_from_tiles(v, p)).override_failure_message("%s root sticks out at %s" % [rows, p]).is_less(0.12)
				deepest = minf(deepest, p.y)
			assert_float(deepest).is_less(BoardIsland.BASE_Y - 0.3)
			for z: int in range(rows.size()):
				for x: int in range(String(rows[0]).length()):
					if v.get_tile(Vector2i(x, z)) == BoardView.VOID_TILE:
						assert_bool(_covers(pts, Vector2(float(x), float(z)))).override_failure_message("%s: hole %d,%d is filled" % [rows, x, z]).is_false()
			assert_bool(_verts(BoardIsland.build_mesh(v, lib, false, false)) == pts).is_true()


## 꾸밈이 있는 섬: 판에서 d만큼 떨어진 점의 높이 ≤ d × RISE_PER_M, 타일 위로는 아무것도 없다. 보코가 판 밖으로 떨어지는 자리(바깥 변 옆 칸)는 비어 있다
func test_scenery_never_rises_into_the_view_of_a_cell_nor_blocks_a_fall() -> void:
	for theme: Array in THEMES:
		var lib: ProceduralAssetLibrary = _library(theme)
		for rows: Array in BOARDS:
			var v: BoardView = _view(rows, lib)
			var mesh: ArrayMesh = BoardIsland.build_mesh(v, lib, true)
			assert_int(LowPolyMeshBuilder.count_triangles(mesh)).is_less(9000)
			var falls: Array[Vector2] = []
			for z: int in range(rows.size()):
				for x: int in range(String(rows[0]).length()):
					for s: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						if v.get_tile(Vector2i(x, z)) != BoardView.VOID_TILE and v.get_tile(Vector2i(x, z) + s) == BoardView.VOID_TILE:
							falls.append(Vector2(float(x + s.x), float(z + s.y)))
			var bad: int = 0
			var hit: int = 0
			for p: Vector3 in _verts(mesh):
				if p.y > _from_tiles(v, p) * BoardIsland.RISE_PER_M - 0.02:
					bad += 1
				if p.y > -BoardPresenter.FALL_DEPTH:
					for f: Vector2 in falls:
						hit += 1 if f.distance_to(Vector2(p.x, p.z)) < 0.3 else 0
			assert_int(bad).override_failure_message("%s %s: %d points rise above the sight line" % [theme[0], rows, bad]).is_equal(0)
			assert_int(hit).override_failure_message("%s %s: scenery where Boko falls" % [theme[0], rows]).is_equal(0)


## RISE_PER_M이 카메라와 맞는가: 모든 프리셋 · 판 크기 · 화면 비율에서, 카메라 → 칸 윗면 시선이 언제나 그 기울기보다 가파르다(돌려 봐도 같은 각이다)
func test_every_camera_preset_looks_down_steeper_than_the_scenery_rises() -> void:
	var cam: CameraController = auto_free(CameraController.new())
	add_child(cam)
	for aspect: float in [608.0 / 536.0, 1008.0 / 848.0, 480.0 / 260.0, 774.0 / 1016.0]:
		cam.aspect_override = aspect
		for preset: StringName in CameraTuning.BOARD_PRESETS.keys():
			for size: Vector2i in [Vector2i(1, 1), Vector2i(3, 3), Vector2i(12, 3), Vector2i(8, 8), Vector2i(16, 16)]:
				cam.set_board_bounds(AABB(Vector3(-0.5, -0.5, -0.5), Vector3(size.x, 1.2, size.y)))
				cam.frame_board(preset, size)
				var eye: Vector3 = cam.get_board_xform().origin
				for x: float in [-0.5, float(size.x) - 0.5]:
					for z: float in [-0.5, float(size.y) - 0.5]:
						var fall: float = eye.y / Vector2(eye.x - x, eye.z - z).length()
						assert_float(fall).override_failure_message("%s %s aspect %.2f: %.2f" % [preset, size, aspect, fall]).is_greater(BoardIsland.RISE_PER_M)


## 판 하나에 둘레 노드 셋(섬 · 층 그늘 · 발밑 그늘)뿐이고, 판이 그대로면 섬을 다시 만들지 않는다. 카메라 맞춤 상자는 타일만 본다
func test_presenter_adds_three_nodes_and_keeps_the_island_when_only_things_change() -> void:
	var lib := ProceduralAssetLibrary.new()
	var p: BoardPresenter = auto_free(BoardPresenter.new())
	add_child(p)
	var stage: Dictionary = {"board": {"size": [3, 1], "tiles": ["..."]}, "entities": [{"id": "c", "type": "coin", "cell": [0, 0]}],
			"actor": {"start": {"cell": [0, 0], "facing": "E"}}}
	p.build(stage, null, null, lib)
	assert_int(p.get_children().filter(func(n: Node) -> bool: return n is GeometryInstance3D).size()).is_equal(3)
	var island: Mesh = p.get_island().mesh
	assert_object(island).is_not_null()
	assert_float(p.get_board_view().get_board_aabb().size.x).is_equal(3.0)
	stage["entities"].append({"id": "d", "type": "device", "cell": [2, 0], "state": "off"})
	p.build(stage, null, null, lib)
	assert_object(p.get_island().mesh).is_same(island)
	assert_int(p.get_blobs().multimesh.instance_count).is_equal(2)
	stage["board"]["tiles"] = [".._"]
	p.build(stage, null, null, lib)
	assert_object(p.get_island().mesh).is_not_same(island)
	stage["board"]["tiles"] = [".~."]                                                  # 물 → 벽으로만 바뀌어도 다시 만든다(층 그늘이 생긴다)
	p.build(stage, null, null, lib)
	var flat: Mesh = p.get_shade().mesh
	stage["board"]["tiles"] = [".#."]
	p.build(stage, null, null, lib)
	assert_object(p.get_shade().mesh).is_not_same(flat)
	assert_float(p.get_shade().mesh.get_aabb().position.y).is_greater(0.0)
	p.scenery = &"none"
	p.build(stage, null, null, lib)
	assert_object(p.get_island().mesh).is_null()


# ------------------------------------------------------------------------------------------------ 그늘

## 층 그늘 = 옆 칸이 더 높은 변에만(평평한 판 = 없음), 실시간 그림자를 켜는 품질에서는 숨는다. 발밑 그늘은 안개 · 주운 물건에 없다
func test_shade_marks_height_steps_and_hides_with_real_shadows_and_fog() -> void:
	var lib := ProceduralAssetLibrary.new()
	assert_object(BoardShade.static_mesh(_view(["...", "..."], lib), lib.palette)).is_null()
	var step: BoardView = _view([".."], lib, ["01"])
	var pts: PackedVector3Array = _verts(BoardShade.static_mesh(step, lib.palette))
	assert_int(pts.size()).is_equal(6)
	for p: Vector3 in pts:
		assert_float(p.x).is_between(0.2, 0.5)                                         # 낮은 왼쪽 칸의 오른쪽 변
		assert_float(p.y).is_between(0.0, 0.03)
	var wall: ArrayMesh = BoardShade.static_mesh(_view(["#."], lib), lib.palette)
	assert_float(wall.get_aabb().size.x).is_greater(0.3)                              # 해 쪽(왼쪽)의 벽 = 넓은 그림자
	var pr: BoardPresenter = auto_free(BoardPresenter.new())
	add_child(pr)
	pr.build({"board": {"size": [4, 1], "tiles": ["..#G"]}, "entities": [{"id": "c", "type": "coin", "cell": [1, 0]}, {"id": "g", "type": "gem", "cell": [0, 0]}],
			"actor": {"start": {"cell": [0, 0], "facing": "E"}}}, null, null, lib)
	QualityPresets.apply(&"medium", pr)
	assert_bool(pr.get_shade().visible or pr.get_blobs().visible).is_false()
	QualityPresets.apply(&"low", pr)
	assert_bool(pr.get_shade().visible and pr.get_blobs().visible).is_true()
	var coin: EntityView = pr.get_entity_view("c")
	var gem: EntityView = pr.get_entity_view("g")
	assert_float(coin.blob_radius()).is_greater(0.1)
	coin.apply_state(&"present", true)
	assert_float(coin.blob_radius()).is_equal(0.0)
	gem.apply_state(&"present", true)
	assert_float(gem.blob_radius()).is_greater(0.1)                                    # 둥지는 남는다
	gem.set_fog_hidden(true)
	assert_float(gem.blob_radius()).is_equal(0.0)


# ------------------------------------------------------------------------------------------------ 타일

## 안개 속에서 목표 자리가 새지 않게: 땅과 목표의 몸통은 정점 · 법선까지 같고, 남은 무늬는 모두 위를 보는 납작한 판이다. 모든 무늬 · 조각이 예산 안
func test_goal_tile_has_the_same_body_as_ground_and_every_style_fits_the_budget() -> void:
	for theme: Array in THEMES:
		var lib: ProceduralAssetLibrary = _library(theme)
		var variant: int = LowPolyPuzzle.tile_style_variant(theme[0])
		var body: int = LowPolyPuzzle.tile_body(LowPolyPuzzle.tile_colors(lib.palette, theme[0])).vertex_count()
		var ground: Array = lib.build_mesh(&"tile_ground", variant).surface_get_arrays(0)
		var goal: Array = lib.build_mesh(&"tile_goal", variant).surface_get_arrays(0)
		for part: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL]:
			assert_bool((ground[part] as PackedVector3Array).slice(0, body) == (goal[part] as PackedVector3Array).slice(0, body)).is_true()
		for n: Vector3 in (goal[Mesh.ARRAY_NORMAL] as PackedVector3Array).slice(body):
			assert_float(n.y).is_greater(0.999)
		for piece: StringName in [&"tile_ground", &"tile_goal", &"tile_wall", &"tile_water", &"tile_pillar"]:
			assert_int(lib.builder(piece, variant).triangle_count()).override_failure_message("%s %s" % [piece, theme[0]]).is_less_equal(60)
		# 벽은 칸 밖으로 나가지 않고(옆 칸을 덮지 않게) 윗면이 약속한 높이 근처다
		var wall: AABB = lib.build_mesh(&"tile_wall", variant).get_aabb()
		assert_float(maxf(maxf(-wall.position.x, wall.end.x), maxf(-wall.position.z, wall.end.z))).is_less_equal(0.5)
		assert_float(wall.end.y).is_between(-0.02, 0.05)


## 칸 색 차이: 결정적 · 옆 칸과 다르고 · 목표는 제 색 · 원래 색에서 12 % 넘게 벗어나지 않는다(무늬 · 월드 색이 그대로 읽힌다)
func test_cell_tones_alternate_softly_and_leave_the_goal_alone() -> void:
	for z: int in range(6):
		for x: int in range(6):
			var c := Vector2i(x, z)
			var t: Color = BoardView.cell_tone(c, 0, &"tile_ground")
			assert_bool(t == BoardView.cell_tone(c, 0, &"tile_ground")).is_true()
			assert_float(absf(t.g - BoardView.cell_tone(c + Vector2i.RIGHT, 0, &"tile_ground").g)).is_greater(0.02)
			assert_float(t.g).is_between(0.88, 1.12)
			assert_float(BoardView.cell_tone(c, 2, &"tile_ground").g).is_greater(t.g + 0.03)       # 높은 칸 = 조금 밝게
			assert_bool(BoardView.cell_tone(c, 1, &"tile_goal") == Color.WHITE).is_true()


# ------------------------------------------------------------------------------------------------ 하늘

## 내려다보는 카메라의 하늘: 화면 위(−38°) = 지평선 빛 쪽, 아래(−72°) = 깊은 하늘. 같은 팔레트 = 메시 하나를 함께 쓴다. 밤하늘은 발아래에도 별
func test_sky_spreads_colour_below_the_horizon_and_is_shared() -> void:
	for theme: Array in THEMES:
		var p := LowPolyPalette.from_theme(theme[1])
		var up: Color = BoardSky.color_at(p, -38.0)
		var down: Color = BoardSky.color_at(p, -72.0)
		assert_float(up.get_luminance() - down.get_luminance()).override_failure_message(String(theme[0])).is_greater(0.06)
		var mesh: ArrayMesh = BoardSky.mesh_for(p)
		assert_object(BoardSky.mesh_for(LowPolyPalette.from_theme(theme[1]))).is_same(mesh)
		assert_int(LowPolyMeshBuilder.count_triangles(mesh)).is_less(4500)
		assert_int((mesh.surface_get_material(0) as StandardMaterial3D).shading_mode).is_equal(BaseMaterial3D.SHADING_MODE_UNSHADED)
	var box := AABB(Vector3(-0.5, -0.5, -0.5), Vector3(6.0, 1.2, 4.0))
	var sky: MeshInstance3D = auto_free(BoardSky.make(LowPolyPalette.new(), box))
	assert_vector(sky.position).is_equal(Vector3(2.5, 0.0, 1.5))
	assert_int(sky.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	# 구름은 판보다 훨씬 아래(놀이의 구름 발판과 헷갈리지 않게) — 돔 안쪽 정점 가운데 가장 높은 것
	var top: float = -INF
	for q: Vector3 in _verts(sky.mesh as ArrayMesh):
		if q.length() < BoardSky.DOME * 0.9:
			top = maxf(top, q.y * sky.scale.y)
	assert_float(top).is_less(-BoardPresenter.FALL_DEPTH)


static func _covers(pts: PackedVector3Array, at: Vector2) -> bool:
	for t: int in range(0, pts.size(), 3):
		if Geometry2D.point_is_inside_triangle(at, Vector2(pts[t].x, pts[t].z), Vector2(pts[t + 1].x, pts[t + 1].z), Vector2(pts[t + 2].x, pts[t + 2].z)):
			return true
	return false


## (D-193) 앞 방향 화살표: 다음 칸 경계에 있고(보코가 등을 보여도 모자 위로), 보코 몸 자리는 비켜 그린다 — 표시는 보코의 재질에만(타일과 함께 쓰는 재질에
## 표시하면 화살표가 아예 사라진다)
func test_facing_arrow_points_past_the_body_and_only_boko_is_marked() -> void:
	var lib := ProceduralAssetLibrary.new()
	var actor: ActorView = auto_free(ActorView.new())
	add_child(actor)
	actor.build_markers(lib, Color.YELLOW)
	var rig: CharacterRig = RigFactory.new(func(_key: String) -> String: return "procedural:boko", lib).create(&"core.rig.boko")
	actor.set_rig(rig)
	var box: AABB = actor.get_arrow().mesh.get_aabb()
	assert_float(box.position.z).is_between(-1.0, -0.8)
	assert_float(box.end.z).is_less(-0.45)
	var arrow: BaseMaterial3D = actor.get_arrow().material_override
	assert_int(arrow.stencil_compare).is_equal(BaseMaterial3D.STENCIL_COMPARE_NOT_EQUAL)
	assert_int(lib.material().stencil_mode).override_failure_message("the shared tile material is marked too").is_equal(BaseMaterial3D.STENCIL_MODE_DISABLED)
	var marked: int = 0
	for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
		var m: BaseMaterial3D = (n as MeshInstance3D).get_active_material(0) as BaseMaterial3D
		if m != null and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			assert_int(m.stencil_reference).override_failure_message(String(n.name)).is_equal(ActorView.BODY_STENCIL)
			marked += 1
	assert_int(marked).is_greater(8)
