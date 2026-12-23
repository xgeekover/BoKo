class_name StudioPicture
extends Control
## 카드 그림 칸: 판의 3D 그림(StudioThumbnails)이 오면 그것을, 그 전에는(그리고 그림을 못 만드는 실행에서는) 스테이지 사전으로 그린 작은 지도를 보인다.
## 둥근 모서리는 그림을 둥근 다각형에 입혀 만든다(카드 50장에 자르는 층을 두지 않는다). 지도는 표현일 뿐 — 판 규칙을 읽거나 만들지 않는다.

const RADIUS: float = 16.0
const CORNER_STEPS: int = 6
const MAP_PAD: float = 10.0
## 땅 글자(boko.stage board.tiles) → 색을 고르는 이름
const GROUND: String = "."
const WALL: String = "#"
const WATER: String = "~"
const GOAL: String = "G"
## 물건 → 그림(assets/ui/icons). 표에 없는 것 = 작은 네모
const MARKS: Dictionary = {"gem": "ui/gem", "coin": "ui/coin", "key": "ui/key", "package": "ui/package", "npc": "ui/face", "timed_platform": "ui/cloud"}

var _picture: Texture2D = null
var _stage: Dictionary = {}
var _readable: bool = true
var _palette: LowPolyPalette = null
var _marks: Dictionary = {}                 # 그린 그림을 쥐고 있는다(놓으면 흰 네모가 된다)


func _init() -> void:
	name = "Picture"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## 지도 재료(StudioEntry.stage). readable = false → 빈 칸에 물음표
func set_stage(stage: Dictionary, readable: bool) -> void:
	_stage = stage
	_readable = readable
	_palette = LowPolyPalette.from_theme({})
	queue_redraw()


func set_picture(tex: Texture2D) -> void:
	_picture = tex
	queue_redraw()


func has_picture() -> bool:
	return _picture != null


func _draw() -> void:
	if size.x < 8.0 or size.y < 8.0:
		return
	var pts: PackedVector2Array = _rounded(Rect2(Vector2.ZERO, size))
	if _picture != null:
		draw_colored_polygon(pts, Color.WHITE, _picture_uvs(pts), _picture)
	elif not _readable:
		draw_colored_polygon(pts, StudioUi.color(self, &"disabled_bg"))
		var px: float = minf(size.y * 0.6, 72.0)
		_draw_mark("ui/marker_question", Rect2((size - Vector2(px, px)) * 0.5, Vector2(px, px)))
	else:
		draw_colored_polygon(pts, _palette.sky_top.lerp(_palette.sky_bottom, 0.5))
		_draw_map()


## 그림 높이를 칸 높이에 맞춘다(판이 위아래로 잘리지 않게). 칸이 더 넓으면 그림 끝 하늘색이 이어진다(좌표가 0~1 밖 = 가장자리 색), 좁으면 좌우 하늘을 자른다
func _picture_uvs(pts: PackedVector2Array) -> PackedVector2Array:
	var tex: Vector2 = _picture.get_size()
	var shown := Vector2(size.x / (tex.x * size.y / tex.y), 1.0)
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(Vector2(0.5, 0.5) + (p / size - Vector2(0.5, 0.5)) * shown)
	return out


static func _rounded(r: Rect2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var rad: float = minf(RADIUS, minf(r.size.x, r.size.y) * 0.5)
	var centres: Array[Vector2] = [r.position + Vector2(rad, rad), Vector2(r.end.x - rad, r.position.y + rad), r.end - Vector2(rad, rad),
			Vector2(r.position.x + rad, r.end.y - rad)]
	for i: int in range(4):
		for s: int in range(CORNER_STEPS + 1):
			out.append(centres[i] + Vector2.from_angle(PI + PI * 0.5 * (float(i) + float(s) / float(CORNER_STEPS))) * rad)
	return out


func _draw_map() -> void:
	var board: Dictionary = _stage.get("board", {})
	var rows: Array = board.get("tiles", [])
	if rows.is_empty():
		return
	var cols: int = String(rows[0]).length()
	var cell: float = floorf(minf((size.x - 2.0 * MAP_PAD) / float(cols), (size.y - 2.0 * MAP_PAD) / float(rows.size())))
	var at: Vector2 = ((size - Vector2(cell * float(cols), cell * float(rows.size()))) * 0.5).floor()
	for y: int in range(rows.size()):
		for x: int in range(cols):
			var r := Rect2(at + Vector2(float(x), float(y)) * cell, Vector2(cell - 1.0, cell - 1.0))
			match String(rows[y])[x]:
				GROUND:
					draw_rect(r, _palette.tile_top)
				WALL:
					draw_rect(r, _palette.rock())
				WATER:
					draw_rect(r, _palette.sky_top.darkened(0.15))
				GOAL:
					draw_rect(r, _palette.accent)
					_draw_mark("ui/flag", r.grow(-cell * 0.1))
	for e: Variant in (_stage.get("entities", []) as Array):
		var d: Dictionary = e
		var r2 := Rect2(at + _cell(d.get("cell", [0, 0])) * cell, Vector2(cell - 1.0, cell - 1.0))
		if MARKS.has(String(d.get("type", ""))):
			_draw_mark(String(MARKS[String(d["type"])]), r2.grow(-cell * 0.1))
		else:
			draw_rect(r2.grow(-cell * 0.2), _palette.trunk())
	var start: Dictionary = (_stage.get("actor", {}) as Dictionary).get("start", {})
	draw_circle(at + (_cell(start.get("cell", [0, 0])) + Vector2(0.5, 0.5)) * cell, cell * 0.34, LowPolyPalette.BOKO_BODY)


func _draw_mark(icon_name: String, r: Rect2) -> void:
	if not _marks.has(icon_name):
		_marks[icon_name] = StudioUi.texture(icon_name)
	draw_texture_rect(_marks[icon_name] as Texture2D, r, false)


static func _cell(v: Variant) -> Vector2:
	return Vector2(float((v as Array)[0]), float((v as Array)[1])) if v is Array and (v as Array).size() == 2 else Vector2.ZERO
