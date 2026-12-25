class_name StudioTile
extends Button
## 조각 타일 하나(ST-2): 위 = 그림, 아래 = 이름. 고른 타일 = 파란 테두리 + 옅은 파란 바탕(고대비에서는 테두리가 모두 진하므로 ✓도), 아직 못 만난 조각 = 흐린 그림 + 자물쇠(누를 수는 있다 — 어디서 만나는지 말한다).

const EDGE: float = 6.0
const LOCK_PX: float = 36.0
const CHECK_PX: float = 30.0

var piece: StringName = &""
var picture: TextureRect = null
var caption: Label = null

var _frame: Panel = null
var _lock: TextureRect = null
var _check: TextureRect = null
var _locked: bool = false
var _picked: bool = false
var _dashed: bool = false                  # 빈 곳 — 하늘 위 점선 칸
var _sky := Color.WHITE
var _styling: bool = false


func setup(p_piece: StringName) -> void:
	piece = p_piece
	name = "Piece_%s" % piece
	theme_type_variation = &"SecondaryButton"
	focus_mode = Control.FOCUS_ALL
	picture = StudioLook.icon(StudioPieces.stand_in(piece), 48.0)
	picture.name = "Picture"
	add_child(picture)
	caption = UiBuild.label(StudioPieces.name_key(piece), &"MessageLabel")
	caption.name = "Caption"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caption)
	_lock = StudioLook.icon("lock", LOCK_PX)
	_lock.name = "Lock"
	_lock.visible = false
	add_child(_lock)
	_frame = StudioLook.overlay_panel("Frame")
	add_child(_frame)
	_check = StudioLook.icon("check", CHECK_PX)
	_check.name = "Check"
	_check.visible = false
	add_child(_check)
	StudioLook.track_keys(self)
	resized.connect(arrange)


## 3D 그림으로 바꾼다(없으면 처음 그림 그대로). dashed = 빈 곳(하늘 바탕 + 점선)
func set_picture(tex: Texture2D, sky: Color, dashed: bool) -> void:
	if tex != null:
		picture.texture = tex
	_sky = sky
	_dashed = dashed
	picture.visible = not dashed
	queue_redraw()


func set_picked(on: bool) -> void:
	_picked = on
	_style()


func is_picked() -> bool:
	return _picked


func set_locked(on: bool) -> void:
	_locked = on
	_lock.visible = on
	picture.modulate.a = 0.4 if on else 1.0
	_style()


func is_locked() -> bool:
	return _locked


## 이름 글자 크기(판의 모든 타일이 같은 크기 — StudioPalettePanel이 정한다)
func set_caption_size(px: int) -> void:
	caption.add_theme_font_size_override(&"font_size", px)
	arrange()


## 그림이 놓이는 사각형(타일 안)
func picture_rect() -> Rect2:
	var text_h: float = AutoFit.label_height(caption, 1)
	var room := Rect2(EDGE + 2.0, EDGE + 2.0, size.x - 2.0 * (EDGE + 2.0), size.y - UiTokens.LIP - text_h - EDGE - 4.0)
	var h: float = minf(room.size.y, room.size.x * StudioPieceSheet.PICTURE_RATIO)
	var s := Vector2(h / StudioPieceSheet.PICTURE_RATIO, h)
	return Rect2(room.position + Vector2((room.size.x - s.x) * 0.5, (room.size.y - h) * 0.5), s)


func arrange() -> void:
	if caption == null or not is_inside_tree():
		return
	var r: Rect2 = picture_rect()
	picture.position = r.position
	picture.size = r.size
	var text_h: float = AutoFit.label_height(caption, 1)
	caption.position = Vector2(2.0, size.y - UiTokens.LIP - text_h - 2.0)
	caption.size = Vector2(size.x - 4.0, text_h)
	_lock.position = r.get_center() - Vector2(LOCK_PX, LOCK_PX) * 0.5
	_lock.size = Vector2(LOCK_PX, LOCK_PX)
	_check.position = Vector2(size.x - CHECK_PX - EDGE, EDGE)
	_check.size = Vector2(CHECK_PX, CHECK_PX)
	queue_redraw()


func _notification(what: int) -> void:
	if (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE) and _frame != null and not _styling:
		_style()


func _style() -> void:
	if not is_inside_tree():
		return
	_styling = true
	_frame.add_theme_stylebox_override("panel", StudioLook.picked_box(self, false) if _picked else StudioLook.edge_box(self))
	_check.visible = _picked and BlockView.is_high_contrast(self)
	caption.add_theme_color_override("font_color", StudioLook.color(self, &"ink_soft" if _locked else &"ink"))      # 회색 바탕 위에서도 4.5 : 1(UX-R11)
	for state: String in ["normal", "hover", "pressed"]:
		if _locked:
			add_theme_stylebox_override(state, get_theme_stylebox("disabled", "SecondaryButton"))
		elif _picked:
			var b := get_theme_stylebox(state, "SecondaryButton").duplicate() as StyleBoxFlat
			b.bg_color = StudioLook.color(self, &"paper").lerp(StudioLook.color(self, &"brand_blue"), 0.14)
			add_theme_stylebox_override(state, b)
		else:
			remove_theme_stylebox_override(state)
	_styling = false


func _draw() -> void:
	if not _dashed:
		return
	var r: Rect2 = picture_rect().grow(-3.0)
	var round_: float = float(UiTokens.RADIUS_M)
	draw_style_box(StudioLook.box(_sky, _sky, 0, UiTokens.RADIUS_M), r)
	var c: Color = StudioLook.color(self, &"ink_soft")
	for i: int in range(4):                                           # 둥근 모서리의 점선 칸(네모나게 잘린 조각으로 보이지 않게)
		var corner: Vector2 = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)][i]
		var next: Vector2 = [Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position][i]
		var way: Vector2 = (next - corner).normalized()
		draw_dashed_line(corner + way * round_, next - way * round_, c, 2.0, 7.0)
		draw_arc(corner + (way + way.rotated(PI * 0.5)) * round_, round_, way.angle() + PI, way.angle() + PI * 1.5, 6, c, 2.0, true)
