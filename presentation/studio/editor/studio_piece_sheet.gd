class_name StudioPieceSheet
extends SubViewport
## 조각 타일의 그림(ST-2 · ST-3): 게임 속 조각을 판과 같은 카메라로 한 장에 모아 한 번 그리고, 타일마다 제자리를 잘라 쓴다(AtlasTexture).
## 그림 파일로 굽지 않는다 — 조각 모양 · 색이 바뀌면 타일도 저절로 따라간다. 다시 그리는 때 = 크기가 바뀔 때뿐.

const COLUMNS: int = 6
## 칸 사이를 비운다(옆 · 뒤 조각이 잘라 낸 자리에 들어오지 않게)
const PITCH := Vector2i(2, 3)
## 잘라 내는 자리의 가로세로 비(ST-2의 그림 64 × 56)
const PICTURE_RATIO: float = 56.0 / 64.0
## 잘라 내는 자리: 조각 → [폭(m), 위로 옮김(m, 화면 세로)]. 그 밖 = 타일 하나(CROP_TILE). 키 큰 것은 조금 멀리서 위쪽까지, 깃발은 옆으로 나온 천까지.
## 바탕은 비어 있다 — 물건과 그 타일만 오린 그림이라 네모난 하늘색 조각으로 보이지 않는다(D-193 검토)
const CROP_TILE: Array = [1.32, -0.08]
const CROP: Dictionary = {&"start": [1.5, 0.17], &"npc": [1.36, 0.12], &"goal": [1.6, 0.02], &"door": [1.42, 0.12], &"device": [1.34, 0.03], &"gem": [1.42, 0.1], &"bridge": [1.36, 0.09],
		&"wall": [1.36, LowPolyPuzzle.WALL_RISE * StudioProjection.COS * 0.4], &"timed_platform": [1.24, 0.0]}

var _scene: StudioBoardScene = null
var _order: Array[StringName] = []
var _pictures: Dictionary = {}              # 조각 → AtlasTexture
var _projection := StudioProjection.new()


func setup(services: AppServices) -> void:
	name = "PieceSheet"
	own_world_3d = true
	handle_input_locally = false
	gui_disable_input = true
	msaa_3d = Viewport.MSAA_4X
	transparent_bg = true
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	for tab: StringName in StudioPieces.TABS:
		for piece: StringName in StudioPieces.in_tab(tab):
			if StudioPieces.has_model(piece):
				_order.append(piece)
				_pictures[piece] = AtlasTexture.new()
	_scene = StudioBoardScene.new()
	_scene.setup(services, &"none")
	add_child(_scene)
	_scene.clear_background()
	_scene.show_stage(_sheet_stage())
	_projection.board_size = _sheet_size()


## 타일에 놓을 그림(3D가 없는 조각 = null)
func picture(piece: StringName) -> Texture2D:
	return _pictures.get(piece, null)


func sky_color() -> Color:
	return _scene.sky_color()


## 그림 폭이 화면 화소로 width_px가 되게 다시 그린다
func draw_at(width_px: float) -> void:
	var px: float = maxf(16.0, ceilf(width_px))
	if is_equal_approx(px, _projection.px) and render_target_update_mode != SubViewport.UPDATE_DISABLED:
		return
	_projection.place(Vector2.ZERO, _sheet_size(), px)
	size = Vector2i(_projection.board_rect().size.ceil())
	_scene.aim(_projection, Rect2(Vector2.ZERO, Vector2(size)))
	for i: int in range(_order.size()):
		var crop: Array = CROP.get(_order[i], CROP_TILE)
		var area := Vector2(1.0, PICTURE_RATIO) * float(crop[0]) * px
		var center: Vector2 = _projection.point(Vector3(float(_cell_of(i).x), 0.0, float(_cell_of(i).y))) - Vector2(0.0, float(crop[1]) * px)
		var atlas: AtlasTexture = _pictures[_order[i]]
		atlas.atlas = get_texture()
		atlas.region = Rect2(center - area * 0.5, area)
	render_target_update_mode = SubViewport.UPDATE_ONCE


static func _cell_of(index: int) -> Vector2i:
	return Vector2i(index % COLUMNS, index / COLUMNS) * PITCH


func _sheet_size() -> Vector2i:
	var rows: int = ceili(float(_order.size()) / float(COLUMNS))
	return Vector2i((COLUMNS - 1) * PITCH.x + 1, (rows - 1) * PITCH.y + 1)


## 조각마다 한 칸씩 — 다리 · 구름은 물과 빈 곳 위, 나머지는 땅 위
func _sheet_stage() -> Dictionary:
	var rows: Array[String] = []
	var sz: Vector2i = _sheet_size()
	for y: int in range(sz.y):
		rows.append("_".repeat(sz.x))
	var entities: Array[Dictionary] = []
	var start: Array[int] = [0, 0]
	for i: int in range(_order.size()):
		var piece: StringName = _order[i]
		var c: Vector2i = _cell_of(i)
		var tile: String = "."
		if StudioBoard.TILES.has(piece):
			tile = String(StudioStageBuilder.TILE_CHARS[String(piece)])
		elif piece == &"bridge":
			tile = "~"
		elif piece == &"timed_platform":
			tile = "_"
		rows[c.y] = rows[c.y].substr(0, c.x) + tile + rows[c.y].substr(c.x + 1)
		if piece == StudioPieces.START:
			start = [c.x, c.y]
		elif StudioPieces.is_entity(piece):
			entities.append({"id": String(piece), "type": String(piece), "cell": [c.x, c.y], "state": "extended" if piece == &"bridge" else _state(piece),
					"params": {"dir": "E", "orientation": "NS"}})
	return {"board": {"size": [sz.x, sz.y], "tiles": rows}, "entities": entities, "actor": {"start": {"cell": start, "facing": "S"}}}


static func _state(piece: StringName) -> String:
	return String({&"switch": "off", &"door": "closed", &"device": "off", &"conveyor": "on", &"npc": "idle", &"timed_platform": "solid"}.get(piece, "present"))
