class_name BoardView
extends Node3D
## 퍼즐 보드 3D 타일 노드(ARCHITECTURE v0.9.5 §7.2 — 타일 종류별 MultiMeshInstance3D, 절차적 로우폴리, TEST_PLAN PB-T05). P3-C 단계 2.
## 화면의 보드 사각형(SubViewport 크기 계산)은 이것이 아니라 BoardFrame(presentation/editor) — Queen D-056 C-8.
## PERFORMANCE_PLAN MM-2·NODE-1: (타일 모양, 재질) 조합마다 MultiMesh 1개 — 칸마다 노드를 만들지 않는다. 재질은 팔레트 공유 재질 하나(MM-6)라
## 조합 수 = 쓰인 조각(piece) 수다. 조각: 타일 4종(void는 그리지 않음) + 높이 기둥(높이 h 칸 밑에 h개) + 목표 깃발.
## 좌표 규약(C-10): 칸 (x, z)의 윗면 가운데 = (x × CELL_SIZE, h × HEIGHT_STEP, z × CELL_SIZE) — 행 z = 0이 북쪽(−Z, 화면 위).
## 타일은 바뀌지 않는다(BoardSnapshot에 없음 — DATA_MODEL §10.5) → 한 번 만들면 끝. 상태가 바뀌는 것은 EntityView.
## (P5-P) 안개(UI_UX_SPEC §6.16 — BoardPresenter.set_fog_radius가 부른다, 표현 전용): enable_fog = 깃발 밖 조각 MultiMesh에 안개 재질(BoardFog — 같은
##   MultiMesh·같은 draw call, 재질만) + 인스턴스 사용자 값 · set_cell_fog = 그 칸 조각(타일·높이 기둥)의 섞임 0~1 · set_goal_flag_hidden = 그 칸 깃발
##   인스턴스를 크기 0 변환으로(그리지 않음). 칸 → 인스턴스 자리는 만들 때 적어 둔다(_slots). 안개를 켜지 않은 보드는 예전과 같다(재질·버퍼 그대로).
##   그린 값 사본(_fog_amount·_flag_drawn)은 MultiMesh에 쓰는 같은 함수가 함께 적는다 — headless 더미 렌더러는 MultiMesh 값을 돌려주지 않는다.
## (P6-AR — GAME_DESIGN §9.9 · DATA_MODEL Theme.tile_style) 땅 타일 윗면 무늬 = 라이브러리 팔레트의 tile_style(LowPolyPuzzle.tile_style_variant —
##   땅 조각 메시 variant). 같은 무늬가 바둑판처럼 줄 서지 않게 땅 타일 인스턴스를 칸마다 90°씩 돌린다(ground_turns — 결정적, 타일은 정사각형이라
##   모양·칸 경계는 그대로).
## (D-193) 목표 · 벽 · 물 · 기둥도 같은 무늬 variant(그 월드의 재료). 칸마다 **옅은 색 차이**를 인스턴스 색으로 준다(cell_tone — 결정적): 바둑판처럼 번갈아
##   조금 짙게(칸을 세기 쉽게) + 높이 한 단마다 조금 밝게 + 아주 작은 흔들림. 재질 · 메시 · draw call 수는 그대로. 벽도 칸마다 90°씩 돌려 같은 바위가 줄 서지 않게.

## 보드 → 3D 규약(Queen D-056 C-10, ARCHITECTURE §7.2): 칸 한 변(m)
const CELL_SIZE: float = 1.0
## 높이 한 단(m) — 높이 h 칸 위의 y = h × HEIGHT_STEP(TEST_PLAN IT-CE-05)
const HEIGHT_STEP: float = 0.5
## mechanics.json `default_legend`(DATA_MODEL §6.1) — 스테이지 board.legend가 일부를 덮어쓴다(병합)
const DEFAULT_LEGEND: Dictionary = {".": "ground", "#": "wall", "_": "void", "~": "water", "G": "goal"}
## 타일 메커닉 → 조각(절차 생성기). void는 없음(그리지 않음). 모르는 타일 = ground 조각(Core 5종 밖 — 모듈 타일 메커닉은 v1 없음)
const TILE_PIECES: Dictionary = {&"ground": &"tile_ground", &"goal": &"tile_goal", &"wall": &"tile_wall", &"water": &"tile_water"}
const PILLAR_PIECE: StringName = &"tile_pillar"
const GOAL_FLAG_PIECE: StringName = &"piece_goal_flag"
const VOID_TILE: StringName = &"void"
## 자산 키 `core.visual.tile_void`의 source — void는 조각이 없어(그리지 않음) 이 스크립트를 원천으로 적는다(CR-B3, 메모 N-G07)
const SCRIPT_PATH: String = "res://presentation/puzzle/board_view.gd"
## (D-193) 칸 색 차이: 바둑판 짙은 칸 · 흔들림 폭 · 높이 한 단마다 밝아지는 몫
const TONE_CHECK: float = 0.925
const TONE_JITTER: float = 0.02
const TONE_STEP: float = 0.035

var _size: Vector2i = Vector2i.ZERO
var _tiles: Dictionary = {}          # Vector2i → StringName(타일 메커닉 id)
var _heights: Dictionary = {}        # Vector2i → int
var _layers: Dictionary = {}         # 조각(StringName) → MultiMeshInstance3D
var _xforms: Dictionary = {}         # 조각 → Array[Transform3D](인스턴스 변환 사본 — headless 더미 렌더러는 MultiMesh 변환을 돌려주지 않는다)
# (P5-P) 안개
var _slots: Dictionary = {}          # Vector2i → Array[[조각, 인스턴스 번호]](그 칸의 타일 + 높이 기둥 — 깃발 제외)
var _flag_cells: Array[Vector2i] = []   # 깃발 인스턴스 번호 → 칸
var _flag_drawn: Array[Transform3D] = []   # 깃발 인스턴스에 지금 그린 변환(숨김 = 크기 0)
var _fog_material: ShaderMaterial = null
var _fog_amount: Dictionary = {}     # Vector2i → float(0 맑음 ~ 1 안개 — 지금 그린 섞임)
var _ground_variant: int = 0         # (P6-AR) 땅 타일 무늬 variant
var _tones: Dictionary = {}          # (D-193) 조각 → PackedColorArray(인스턴스 색 — 안개가 버퍼를 다시 만들 때도 쓴다)


## board = StageDefinition 원본의 "board"(size·tiles·heights·legend — DATA_MODEL §7.3). 다시 부르면 처음부터 다시 만든다.
func build(board: Dictionary, library: ProceduralAssetLibrary) -> void:
	_clear()
	var legend: Dictionary = DEFAULT_LEGEND.duplicate()
	var over: Variant = board.get("legend", null)
	if over is Dictionary:
		for k: Variant in (over as Dictionary).keys():
			legend[String(k)] = String((over as Dictionary)[k])
	var rows: Array = board.get("tiles", []) if board.get("tiles", null) is Array else []
	var hrows: Array = board.get("heights", []) if board.get("heights", null) is Array else []
	var size_v: Variant = board.get("size", null)
	var w: int = 0
	var d: int = rows.size()
	if size_v is Array and (size_v as Array).size() == 2:
		w = int((size_v as Array)[0])
		d = int((size_v as Array)[1])
	for z: int in range(d):
		var row: String = String(rows[z]) if z < rows.size() else ""
		var hrow: String = String(hrows[z]) if z < hrows.size() else ""
		w = maxi(w, row.length())
		for x: int in range(row.length()):
			var cell := Vector2i(x, z)
			_tiles[cell] = StringName(String(legend.get(row[x], "ground")))
			_heights[cell] = int(hrow[x]) if x < hrow.length() and hrow[x].is_valid_int() else 0
	_size = Vector2i(w, d)
	_ground_variant = LowPolyPuzzle.tile_style_variant(library.palette.tile_style) if library != null and library.palette != null else 0
	# 조각별 변환 모으기
	var xforms: Dictionary = {}       # 조각 → Array[Transform3D]
	for z: int in range(_size.y):
		for x: int in range(_size.x):
			var cell := Vector2i(x, z)
			var tile: StringName = _tiles.get(cell, VOID_TILE)
			if tile == VOID_TILE:
				continue
			var h: int = _heights.get(cell, 0)
			var top: Vector3 = cell_to_local(cell, h)
			var piece: StringName = TILE_PIECES.get(tile, &"tile_ground")
			var at: Vector3 = top
			if piece == &"tile_wall":
				at.y += LowPolyPuzzle.WALL_RISE
			var basis := Basis.IDENTITY
			if piece == &"tile_ground" or piece == &"tile_wall":
				basis = Basis(Vector3.UP, PI * 0.5 * float(ground_turns(cell)))
			var slots: Array = [[piece, _push(xforms, piece, Transform3D(basis, at))]]
			_add_tone(piece, cell_tone(cell, h, piece))
			for k: int in range(h):                       # 높이 기둥: 타일 밑(−0.5)부터 땅 높이까지
				slots.append([PILLAR_PIECE, _push(xforms, PILLAR_PIECE,
						Transform3D(Basis.IDENTITY, top - Vector3(0.0, HEIGHT_STEP * float(k + 1), 0.0)))])
				_add_tone(PILLAR_PIECE, cell_tone(cell, 0, PILLAR_PIECE))
			_slots[cell] = slots
			if tile == &"goal":
				_push(xforms, GOAL_FLAG_PIECE, Transform3D(Basis.IDENTITY, top))
				_add_tone(GOAL_FLAG_PIECE, Color.WHITE)
				_flag_cells.append(cell)
				_flag_drawn.append(Transform3D(Basis.IDENTITY, top))
	_xforms = xforms
	var pieces: Array = xforms.keys()
	pieces.sort()
	for piece: Variant in pieces:
		var list: Array = xforms[piece]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = library.build_mesh(piece, _ground_variant if piece != GOAL_FLAG_PIECE else 0)
		mm.instance_count = list.size()
		_fill(mm, piece, list)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Tiles_%s" % String(piece)
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(mmi)
		_layers[piece] = mmi


## 인스턴스 변환 + 색을 버퍼에 쓴다
func _fill(mm: MultiMesh, piece: StringName, list: Array) -> void:
	var tones: PackedColorArray = _tones[piece]
	for i: int in range(list.size()):
		mm.set_instance_transform(i, list[i])
		mm.set_instance_color(i, tones[i])


func _add_tone(piece: StringName, tone: Color) -> void:
	if not _tones.has(piece):
		_tones[piece] = PackedColorArray()
	var list: PackedColorArray = _tones[piece]
	list.append(tone)
	_tones[piece] = list


## (D-193) 그 칸 조각에 곱하는 색(결정적 — 같은 칸 = 같은 색). 목표는 언제나 제 색(눈에 띄어야 한다)
static func cell_tone(cell: Vector2i, h: int, piece: StringName) -> Color:
	if piece == &"tile_goal":
		return Color.WHITE
	var wiggle: float = float(posmod(cell.x * 73 + cell.y * 151 + cell.x * cell.y * 31, 17)) / 16.0 * 2.0 - 1.0
	var k: float = 1.0 + wiggle * TONE_JITTER * (2.0 if piece == &"tile_wall" else 1.0)
	if piece == &"tile_ground":
		k *= (1.0 if posmod(cell.x + cell.y, 2) == 0 else TONE_CHECK) * (1.0 + TONE_STEP * float(h))
	return Color(k, k + wiggle * 0.006, k - wiggle * 0.010)


## (P6-AR) 땅 타일 무늬 돌림 횟수(0~3 × 90°) — 칸 좌표로 정해지는 값(같은 보드 = 같은 그림)
static func ground_turns(cell: Vector2i) -> int:
	return posmod(cell.x * 7 + cell.y * 13 + (cell.x * cell.y) % 3, 4)


## 땅 타일 무늬 variant(LowPolyPuzzle.TILE_STYLES 번호 — 시험·진단)
func get_ground_variant() -> int:
	return _ground_variant


## 칸 윗면 가운데(로컬) — h = 그 칸의 높이 단 수
static func cell_to_local(cell: Vector2i, h: int) -> Vector3:
	return Vector3(float(cell.x) * CELL_SIZE, float(h) * HEIGHT_STEP, float(cell.y) * CELL_SIZE)


## 이 보드에서 칸의 윗면 가운데(높이 표 반영 — void는 높이 표 값, 없으면 0)
func cell_top(cell: Vector2i) -> Vector3:
	return cell_to_local(cell, get_height(cell))


func get_board_size() -> Vector2i:
	return _size


func get_tile(cell: Vector2i) -> StringName:
	return _tiles.get(cell, VOID_TILE)


func get_height(cell: Vector2i) -> int:
	return _heights.get(cell, 0)


func get_max_height() -> int:
	var m: int = 0
	for h: Variant in _heights.values():
		m = maxi(m, int(h))
	return m


## 조각 → MultiMeshInstance3D(시험·진단)
func get_layers() -> Dictionary:
	return _layers.duplicate()


## 조각의 인스턴스 변환(만들 때 넣은 값 — 시험·진단)
func get_instance_transforms(piece: StringName) -> Array:
	return (_xforms.get(piece, []) as Array).duplicate()


func get_instance_count(piece: StringName) -> int:
	var mmi: MultiMeshInstance3D = _layers.get(piece, null)
	return mmi.multimesh.instance_count if mmi != null and mmi.multimesh != null else 0


## 보드가 차지하는 로컬 상자(타일 윗면·바닥 + 벽 높이 — 카메라 맞춤 UI_UX_SPEC §4.7의 바탕)
func get_board_aabb() -> AABB:
	if _size == Vector2i.ZERO:
		return AABB()
	var half: float = CELL_SIZE * 0.5
	var top_y: float = float(get_max_height()) * HEIGHT_STEP + LowPolyPuzzle.WALL_RISE
	var lo := Vector3(-half, -HEIGHT_STEP, -half)
	var hi := Vector3(float(_size.x - 1) * CELL_SIZE + half, top_y, float(_size.y - 1) * CELL_SIZE + half)
	return AABB(lo, hi - lo)


## 조각 목록에 변환 하나를 넣고 그 인스턴스 번호를 돌려준다
func _push(xforms: Dictionary, piece: StringName, xf: Transform3D) -> int:
	if not xforms.has(piece):
		xforms[piece] = []
	var list: Array = xforms[piece]
	list.append(xf)
	return list.size() - 1


# ------------------------------------------------------------------ (P5-P) 안개 — UI_UX_SPEC §6.16(표현 전용)

## 안개를 켠다: 깃발 밖 조각 MultiMesh에 안개 재질(BoardFog — 맑은 칸은 공유 정점 색 재질과 같은 빛) + 인스턴스 사용자 값(처음 0 = 맑음).
## 이미 켜져 있으면 안개 색만 바꾼다. 노드·MultiMesh 수는 그대로(재질만 — PB-T05 조합 수 불변)
func enable_fog(fog_color: Color) -> void:
	if _fog_material != null:
		_fog_material.set_shader_parameter(&"fog_color", fog_color)
		return
	var base: StandardMaterial3D = null
	for piece: Variant in _layers.keys():
		if piece == GOAL_FLAG_PIECE:
			continue
		var mm: MultiMesh = (_layers[piece] as MultiMeshInstance3D).multimesh
		if base == null and mm.mesh != null and mm.mesh.get_surface_count() > 0:
			base = mm.mesh.surface_get_material(0) as StandardMaterial3D
		# 사용자 값은 인스턴스 수가 0일 때만 켤 수 있다 — 비웠다가 같은 변환 · 같은 칸 색으로 다시. 인스턴스 색은 늘 켜 둔다:
		# Compatibility(4.7.2 창 실측)에서 사용자 값만 켜면 셰이더의 COLOR가 0이 되어 맑은 칸이 검게 그려졌다
		if not mm.use_custom_data:
			var list: Array = _xforms.get(piece, [])
			mm.instance_count = 0
			mm.use_colors = true
			mm.use_custom_data = true
			mm.instance_count = list.size()
			_fill(mm, piece, list)
			for i: int in range(list.size()):
				mm.set_instance_custom_data(i, Color(0.0, 0.0, 0.0, 0.0))
	_fog_material = BoardFog.make_material(fog_color, base)
	for piece2: Variant in _layers.keys():
		if piece2 != GOAL_FLAG_PIECE:
			(_layers[piece2] as MultiMeshInstance3D).material_override = _fog_material
	for cell: Variant in _slots.keys():
		_fog_amount[cell] = 0.0


## 안개를 끈다(r = 0): 재질을 공유 정점 색 재질로 되돌리고 깃발을 모두 다시 그린다(사용자 값은 공유 재질이 읽지 않는다)
func disable_fog() -> void:
	for piece: Variant in _layers.keys():
		(_layers[piece] as MultiMeshInstance3D).material_override = null
	_fog_material = null
	_fog_amount.clear()
	for cell: Vector2i in _flag_cells:
		set_goal_flag_hidden(cell, false)


func is_fog_enabled() -> bool:
	return _fog_material != null


## 안개 타일 재질(켜지 않았으면 null — 시험·진단)
func get_fog_material() -> ShaderMaterial:
	return _fog_material


## 그 칸 조각(타일 + 높이 기둥)의 안개 섞임(0 맑음 ~ 1 안개). 안개를 켜지 않았거나 타일이 없는 칸(void)은 무시
func set_cell_fog(cell: Vector2i, amount: float) -> void:
	if _fog_material == null or not _slots.has(cell):
		return
	var a: float = clampf(amount, 0.0, 1.0)
	_fog_amount[cell] = a
	for slot: Array in (_slots[cell] as Array):
		var mmi: MultiMeshInstance3D = _layers.get(slot[0], null)
		if mmi != null:
			mmi.multimesh.set_instance_custom_data(int(slot[1]), Color(a, 0.0, 0.0, 0.0))


## 그 칸에 지금 그린 안개 섞임(안개를 켜지 않았거나 타일 없는 칸 = 0)
func get_cell_fog(cell: Vector2i) -> float:
	return float(_fog_amount.get(cell, 0.0))


## 그 칸 조각들의 [조각, 인스턴스 번호] 목록 — 타일 + 높이 기둥(시험·진단)
func get_cell_slots(cell: Vector2i) -> Array:
	return (_slots.get(cell, []) as Array).duplicate(true)


## 목표 깃발을 숨기거나(크기 0 변환 — 그리지 않음) 다시 그린다. 그 칸에 깃발이 없으면 무시
func set_goal_flag_hidden(cell: Vector2i, hidden: bool) -> void:
	var i: int = _flag_cells.find(cell)
	if i < 0:
		return
	var base: Transform3D = (_xforms[GOAL_FLAG_PIECE] as Array)[i]
	var xf: Transform3D = Transform3D(Basis.from_scale(Vector3.ZERO), base.origin) if hidden else base
	_flag_drawn[i] = xf
	var mmi: MultiMeshInstance3D = _layers.get(GOAL_FLAG_PIECE, null)
	if mmi != null:
		mmi.multimesh.set_instance_transform(i, xf)


## 그 칸 깃발이 숨겨져 있는가(지금 그린 변환이 크기 0)
func is_goal_flag_hidden(cell: Vector2i) -> bool:
	return is_flag_index_hidden(_flag_cells.find(cell))


## 깃발 인스턴스 i가 숨겨져 있는가(소개 반짝임이 숨긴 깃발을 다시 그리지 않게)
func is_flag_index_hidden(i: int) -> bool:
	return i >= 0 and i < _flag_drawn.size() and _flag_drawn[i].basis.get_scale().is_zero_approx()


## 깃발 인스턴스 i에 지금 그린 변환(시험·진단)
func get_flag_drawn_transform(i: int) -> Transform3D:
	return _flag_drawn[i] if i >= 0 and i < _flag_drawn.size() else Transform3D()


## 목표 깃발이 선 칸(인스턴스 번호 순서)
func get_goal_cells() -> Array[Vector2i]:
	return _flag_cells.duplicate()


func _clear() -> void:
	for mmi: Variant in _layers.values():
		var n: Node = mmi as Node
		if is_instance_valid(n):
			remove_child(n)
			n.free()
	_layers.clear()
	_xforms = {}
	_tones.clear()
	_slots.clear()
	_flag_cells.clear()
	_flag_drawn.clear()
	_fog_material = null
	_fog_amount.clear()
	_tiles.clear()
	_heights.clear()
	_size = Vector2i.ZERO
