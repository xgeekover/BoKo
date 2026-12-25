extends GdUnitTestSuite
## (P6-AR — 계획 ID 없음) 퍼즐 보드 다듬기(GAME_DESIGN §9.9 · §4.2.3 CR-FH-5, PHASE6_STEP1_BRIEF §3.5):
## ① tile_style 무늬 4종(grass · metal · forest · space) = 땅 타일 생성기 variant(새 키 아님) — 윗면 위 납작한 무늬, board_tile 예산 60 안,
##    월드 theme.tile_style → 스테이지 theme_override.tile_style 순서(PuzzleStage.tile_style_of) → BoardView가 그 variant로 그린다.
## ② 코인 = 바닥에 붙은 납작한 원판(손 말풍선 없음) — EntityView "Spin" 노드가 돈다, 움직임 줄이기 = 멈춤.
## **실물**: LowPolyPuzzle · ProceduralAssetLibrary · BoardView · BoardPresenter · EntityView · PuzzleStage(정적) · StageDefinition. **대역**: BoardFixtures 견본 보드.

const BUDGETS_FILE: String = "res://tests/performance/budgets.json"
const ROWS: PackedStringArray = ["E→ . . G"]


func _board_tile_budget() -> int:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BUDGETS_FILE))).is_equal(OK)
	return int(((j.data as Dictionary)["triangles"] as Dictionary)["board_tile"])


func test_four_tile_styles_are_distinct_flat_top_patterns_within_the_tile_budget() -> void:
	var lib := ProceduralAssetLibrary.new()
	var budget: int = _board_tile_budget()
	# (D-193) 무늬를 뺀 몸통 = LowPolyPuzzle.tile_body(전에는 허브 타일 LowPolyTerrain.tile — 몸통 모양이 둥근 귀로 바뀌었다)
	var base: int = LowPolyPuzzle.tile_body(LowPolyPuzzle.tile_colors(lib.palette, &"grass")).triangle_count()
	var seen: Array[PackedVector3Array] = []
	assert_int(LowPolyPuzzle.TILE_STYLES.size()).is_equal(4)
	for v: int in range(4):
		var mesh: ArrayMesh = lib.build_mesh(&"tile_ground", v)
		var tris: int = LowPolyMeshBuilder.count_triangles(mesh)
		assert_int(tris).override_failure_message("style %d = %d" % [v, tris]).is_less_equal(budget)
		assert_int(tris).override_failure_message("style %d has no pattern" % v).is_greater(base)
		var a: Array = mesh.surface_get_arrays(0)
		var pts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var nrm: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		# 무늬 삼각형 = 윗면 위 PATTERN_LIFT 평면, 위를 본다, 테두리 빗면 안쪽
		var pattern: int = 0
		for i: int in range(0, pts.size(), 3):
			if absf(pts[i].y - LowPolyPuzzle.PATTERN_LIFT) < 0.0001 and absf(pts[i + 1].y - LowPolyPuzzle.PATTERN_LIFT) < 0.0001:
				pattern += 1
				assert_float(nrm[i].dot(Vector3.UP)).is_greater(0.999)
				for k: int in range(3):
					assert_float(maxf(absf(pts[i + k].x), absf(pts[i + k].z))).is_less_equal(LowPolyPuzzle.PATTERN_HALF + 0.0001)
		assert_int(pattern).is_equal(tris - base)
		assert_float(mesh.get_aabb().end.y).is_less_equal(LowPolyPuzzle.PATTERN_LIFT + 0.0001)
		for other: PackedVector3Array in seen:
			assert_bool(other == pts).override_failure_message("style %d repeats another style" % v).is_false()
		seen.append(pts)
	# 이름 ↔ 번호(모르는 이름 = grass)
	assert_int(LowPolyPuzzle.tile_style_variant(&"grass")).is_equal(0)
	assert_int(LowPolyPuzzle.tile_style_variant(&"metal")).is_equal(1)
	assert_int(LowPolyPuzzle.tile_style_variant(&"forest")).is_equal(2)
	assert_int(LowPolyPuzzle.tile_style_variant(&"space")).is_equal(3)
	assert_int(LowPolyPuzzle.tile_style_variant(&"lava")).is_equal(0)
	# 무늬 색은 월드 팔레트(타일 윗면 색)를 따른다
	var w4 := LowPolyPalette.from_theme({"tile_top": "#D3DCEB"})
	var c_w1: PackedColorArray = LowPolyPuzzle.tile_ground(LowPolyPalette.new(), 1).commit().surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var c_w4: PackedColorArray = LowPolyPuzzle.tile_ground(w4, 1).commit().surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_bool(c_w1 == c_w4).is_false()


func test_tile_style_comes_from_world_then_stage_override_and_reaches_the_board() -> void:
	var world := RegisteredWorld.new()
	world.world = WorldDefinition.new()
	world.world.theme = {"palette": {}, "tile_style": "metal"}
	assert_str(String(PuzzleStage.tile_style_of(world, _stage(null)))).is_equal("metal")
	assert_str(String(PuzzleStage.tile_style_of(world, _stage({"theme_override": {"tile_style": "space"}})))).is_equal("space")
	assert_str(String(PuzzleStage.tile_style_of(world, _stage({"theme_override": {"palette": {"tile_top": "#112233"}}})))).is_equal("metal")
	assert_str(String(PuzzleStage.tile_style_of(null, null))).is_equal("grass")
	world.world.theme = {"tile_style": "lava"}
	assert_str(String(PuzzleStage.tile_style_of(world, null))).is_equal("grass")
	# 보드: 라이브러리 팔레트의 무늬 = 땅 타일 MultiMesh 메시 variant
	for style: StringName in LowPolyPuzzle.TILE_STYLES:
		var lib := ProceduralAssetLibrary.new()
		lib.palette.tile_style = style
		var p: BoardPresenter = auto_free(BoardPresenter.new())
		add_child(p)
		var rr := RecordingRig.new()
		p.build(BoardFixtures.stage_dict(ROWS, [{"type": "reach"}]), null, rr, lib)
		var view: BoardView = p.get_board_view()
		assert_int(view.get_ground_variant()).is_equal(LowPolyPuzzle.tile_style_variant(style))
		var want: Mesh = lib.build_mesh(&"tile_ground", LowPolyPuzzle.tile_style_variant(style))
		var found: int = 0
		for mmi: Node in view.find_children("*", "MultiMeshInstance3D", true, false):
			if (mmi as MultiMeshInstance3D).multimesh.mesh == want:
				found += 1
		assert_int(found).override_failure_message("ground tiles not drawn with style %s" % style).is_equal(1)
	# 칸마다 돌림(0~3) = 결정적
	assert_int(BoardView.ground_turns(Vector2i(2, 3))).is_equal(BoardView.ground_turns(Vector2i(2, 3)))
	var turns: Dictionary = {}
	for x: int in range(4):
		for z: int in range(4):
			turns[BoardView.ground_turns(Vector2i(x, z))] = true
	assert_int(turns.size()).is_greater(1)


func test_coin_is_a_flat_floor_disc_without_hand_cue_that_spins() -> void:
	var lib := ProceduralAssetLibrary.new()
	var mesh: ArrayMesh = lib.build_mesh(&"piece_coin")
	var box: AABB = mesh.get_aabb()
	assert_float(box.position.y).is_between(0.0, 0.02)
	assert_float(box.size.y).is_less_equal(0.08)
	assert_float(box.size.x).is_between(0.3, 0.45)
	assert_float(box.size.z).is_between(0.3, 0.45)
	assert_int(LowPolyMeshBuilder.count_triangles(mesh)).is_less_equal(_entity_budget())
	for c: Color in mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
		for cue: Color in [LowPolyPuzzle.HAND_CUE_EDGE, LowPolyPuzzle.HAND_CUE_BUBBLE, LowPolyPuzzle.HAND_CUE_HAND]:
			assert_bool(c.is_equal_approx(cue)).override_failure_message("coin carries a hand cue colour").is_false()
	# EntityView: 원판이 Spin 아래 — 돈다, 움직임 줄이기 = 0°에 멈춤
	var ev: EntityView = auto_free(EntityView.new())
	ev.setup({"id": "coin_1", "type": "coin", "cell": [1, 0]}, lib)
	add_child(ev)
	var spin: Node3D = ev.get_spin_node()
	assert_object(spin).is_not_null()
	assert_str(String(spin.name)).is_equal(EntityView.COIN_SPIN_NODE)
	assert_object((spin.get_child(0) as MeshInstance3D).mesh).is_same(mesh)
	ev._process(0.25)
	assert_float(spin.rotation.y).is_equal_approx(0.25 * EntityView.COIN_SPIN_RAD_S, 0.0001)
	ev.reduce_motion = true
	assert_float(spin.rotation.y).is_equal(0.0)
	assert_bool(ev.is_processing()).is_false()
	ev._process(0.5)
	assert_float(spin.rotation.y).is_equal(0.0)
	ev.reduce_motion = false
	assert_bool(ev.is_processing()).is_true()
	# 다른 수집형에는 돌림 노드가 없다
	var gem: EntityView = auto_free(EntityView.new())
	gem.setup({"id": "key_1", "type": "key", "cell": [0, 0]}, lib)
	assert_object(gem.get_spin_node()).is_null()


# ------------------------------------------------------------------------------------------------
func _entity_budget() -> int:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BUDGETS_FILE))).is_equal(OK)
	return int(((j.data as Dictionary)["triangles"] as Dictionary)["puzzle_entity"])


func _stage(presentation: Variant) -> StageDefinition:
	var d: Dictionary = BoardFixtures.stage_dict(ROWS, [{"type": "reach"}], {"stage_id": "stylew.s01"})
	if presentation != null:
		var pres: Dictionary = {"camera_preset": "iso_default"}
		pres.merge(presentation as Dictionary, true)
		d["presentation"] = pres
	var r: Result = StageDefinition.from_dict(d)
	assert_bool(r.ok).override_failure_message(str(r.error)).is_true()
	return r.value
