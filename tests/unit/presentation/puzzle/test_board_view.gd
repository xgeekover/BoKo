extends GdUnitTestSuite
## PB-T05 — 퍼즐 보드 타일 = MultiMesh(PERFORMANCE_PLAN MM-2·NODE-1, TEST_PLAN §3.13) + BoardView 좌표 규약(C-10) 확인. P3-C 단계 2.
## 실물만(대역 없음): BoardView + ProceduralAssetLibrary(절차 생성기 — 기본 W1 팔레트).

const TILE_KINDS_DRAWN: Array[String] = ["ground", "goal", "wall", "water"]   # void는 그리지 않는다


## 16×16(스키마 한도 최악) 견본: 타일 5종 섞기 + 높이 0~4
func _board_16() -> Dictionary:
	var tiles: Array = []
	var heights: Array = []
	var chars: Array[String] = [".", ".", "#", "_", "~", ".", "G", "."]
	for z: int in range(16):
		var row: String = ""
		var hrow: String = ""
		for x: int in range(16):
			row += chars[(x * 3 + z * 5) % chars.size()]
			hrow += str((x + 2 * z) % 5)
		tiles.append(row)
		heights.append(hrow)
	return {"size": [16, 16], "tiles": tiles, "heights": heights}


func _count(node: Node, cls: String) -> int:
	var n: int = 1 if node.is_class(cls) else 0
	for c: Node in node.get_children():
		n += _count(c, cls)
	return n


func _collect(node: Node, cls: String, out: Array[Node]) -> void:
	if node.is_class(cls):
		out.append(node)
	for c: Node in node.get_children():
		_collect(c, cls, out)


## @test-id PB-T05
func test_board_uses_multimesh() -> void:
	var board: Dictionary = _board_16()
	var view: BoardView = auto_free(BoardView.new())
	view.build(board, ProceduralAssetLibrary.new())
	# 기대 조합(타일 모양 × 재질): 쓰인 타일 종류 + 높이 기둥(높이 > 0 칸이 있으면) + 목표 깃발(목표가 있으면). 재질은 팔레트 공유 재질 하나
	var per_kind: Dictionary = {}
	var pillars: int = 0
	var goals: int = 0
	var legend: Dictionary = BoardView.DEFAULT_LEGEND
	for z: int in range(16):
		for x: int in range(16):
			var kind: String = String(legend[String(board["tiles"][z])[x]])
			if kind == "void":
				continue
			per_kind[kind] = int(per_kind.get(kind, 0)) + 1
			pillars += int(String(board["heights"][z])[x])
			if kind == "goal":
				goals += 1
	var combos: int = per_kind.size() + (1 if pillars > 0 else 0) + (1 if goals > 0 else 0)
	assert_int(per_kind.size()).is_equal(TILE_KINDS_DRAWN.size())                  # 견본이 네 종류를 다 쓴다
	# ① 타일 노드(MeshInstance3D) 0 — 칸마다 노드를 만들지 않는다
	assert_int(_count(view, "MeshInstance3D")).override_failure_message("tile MeshInstance3D nodes found").is_equal(0)
	# ② MultiMeshInstance3D 수 ≤ (모양 × 재질) 조합 수, 같은 (메시, 재질) 짝이 두 MultiMesh로 나뉘지 않음
	var mmis: Array[Node] = []
	_collect(view, "MultiMeshInstance3D", mmis)
	assert_int(mmis.size()).override_failure_message("%d MultiMeshInstance3D > %d combinations" % [mmis.size(), combos]) \
			.is_less_equal(combos)
	var seen: Dictionary = {}
	var materials: Dictionary = {}
	var drawn: int = 0
	for n: Node in mmis:
		var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
		assert_object(mm).is_not_null()
		assert_object(mm.mesh).is_not_null()
		var mat: Material = mm.mesh.surface_get_material(0)
		var key: String = "%d/%d" % [mm.mesh.get_instance_id(), mat.get_instance_id() if mat != null else 0]
		assert_bool(seen.has(key)).override_failure_message("same (mesh, material) split into two MultiMeshes").is_false()
		seen[key] = true
		materials[mat] = true
		drawn += mm.instance_count
	assert_int(materials.size()).is_equal(1)                                         # MM-6 공유 재질
	# ③ 칸마다 정확히 한 번(타일 + 기둥 + 깃발) — 빠진 칸·겹친 칸 없음
	var cells: int = 0
	for k: Variant in per_kind.keys():
		cells += int(per_kind[k])
		var piece: StringName = BoardView.TILE_PIECES[StringName(String(k))]
		assert_int(view.get_instance_count(piece)).override_failure_message("%s instances" % k).is_equal(int(per_kind[k]))
	assert_int(view.get_instance_count(BoardView.PILLAR_PIECE)).is_equal(pillars)
	assert_int(view.get_instance_count(BoardView.GOAL_FLAG_PIECE)).is_equal(goals)
	assert_int(drawn).is_equal(cells + pillars + goals)


func test_cell_to_3d_convention_uses_cell_size_and_height_step() -> void:
	# C-10: 칸 (x, z) 높이 h의 윗면 = (x × 1.0, h × 0.5, z × 1.0), 행 z = 0이 북쪽(−Z)
	assert_float(BoardView.CELL_SIZE).is_equal(1.0)
	assert_float(BoardView.HEIGHT_STEP).is_equal(0.5)
	assert_vector(BoardView.cell_to_local(Vector2i(3, 2), 2)).is_equal(Vector3(3.0, 1.0, 2.0))
	var view: BoardView = auto_free(BoardView.new())
	view.build({"size": [3, 2], "tiles": ["._G", "#~."], "heights": ["012", "000"]}, ProceduralAssetLibrary.new())
	assert_vector(view.cell_top(Vector2i(2, 0))).is_equal(Vector3(2.0, 1.0, 0.0))
	assert_str(String(view.get_tile(Vector2i(1, 0)))).is_equal("void")
	assert_str(String(view.get_tile(Vector2i(0, 1)))).is_equal("wall")
	assert_int(view.get_instance_count(&"tile_ground")).is_equal(2)
	assert_int(view.get_instance_count(BoardView.PILLAR_PIECE)).is_equal(2)      # (2,0) 높이 2 → 기둥 2(구멍 (1,0)은 높이 1이어도 그리지 않음)
	# 기둥은 그 칸 타일 바로 밑부터 한 단씩
	var ys: Array[float] = []
	for xf: Variant in view.get_instance_transforms(BoardView.PILLAR_PIECE):
		ys.append((xf as Transform3D).origin.y)
	ys.sort()
	assert_array(ys).is_equal([0.0, 0.5])
	# 다시 만들면 이전 층은 사라진다
	view.build({"size": [1, 1], "tiles": ["."]}, ProceduralAssetLibrary.new())
	assert_int(view.get_child_count()).is_equal(1)
	assert_vector(view.get_board_size()).is_equal(Vector2i(1, 1))


func test_stage_legend_overrides_merge_with_default() -> void:
	var view: BoardView = auto_free(BoardView.new())
	view.build({"size": [3, 1], "tiles": ["*.G"], "legend": {"*": "water"}}, ProceduralAssetLibrary.new())
	assert_str(String(view.get_tile(Vector2i(0, 0)))).is_equal("water")
	assert_str(String(view.get_tile(Vector2i(1, 0)))).is_equal("ground")
	assert_str(String(view.get_tile(Vector2i(2, 0)))).is_equal("goal")
	var box: AABB = view.get_board_aabb()
	assert_float(box.position.x).is_equal(-0.5)
	assert_float(box.end.x).is_equal(2.5)
