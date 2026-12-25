class_name RoundBadge
extends Control
## (그림 다듬기 — D-193) 동그란 표: 색 원 + 테두리 안에 번호나 그림 하나(스테이지 번호 · 목록 줄의 그림 · 보상 칸). 색은 테마 색 묶음 이름으로만 —
## 고대비면 저절로 고대비 색과 3 px 검정 테두리. 누를 수 없음(입력 통과).

var fill: StringName = &"paper"
var line: StringName = &"line"
var _label: Label = null
var _icon: TextureRect = null


static func with_number(n: int, px: float, fill_token: StringName, line_token: StringName, variation: StringName = &"HeadingLabel") -> RoundBadge:
	var b: RoundBadge = _make(px, fill_token, line_token)
	var l := Label.new()
	l.name = "Number"
	l.theme_type_variation = variation
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.text = str(n)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiBuild.full_rect(l)
	b._label = l
	b.add_child(l)
	return b


static func with_icon(tex: Texture2D, px: float, fill_token: StringName, line_token: StringName, icon_ratio: float = 0.62) -> RoundBadge:
	var t := TextureRect.new()
	t.name = "Icon"
	t.texture = tex
	return with_node(t, px, fill_token, line_token, icon_ratio)


## 이미 만든 그림 칸(TextureRect — 색을 스스로 바꾸는 것 등)을 원 안에 넣는다
static func with_node(t: TextureRect, px: float, fill_token: StringName, line_token: StringName, icon_ratio: float = 0.62) -> RoundBadge:
	var b: RoundBadge = _make(px, fill_token, line_token)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.custom_minimum_size = Vector2.ZERO
	UiBuild.full_rect(t)
	var pad: float = px * (1.0 - icon_ratio) * 0.5
	t.offset_left = pad
	t.offset_top = pad
	t.offset_right = -pad
	t.offset_bottom = -pad
	b._icon = t
	b.add_child(t)
	return b


static func _make(px: float, fill_token: StringName, line_token: StringName) -> RoundBadge:
	var b := RoundBadge.new()
	b.fill = fill_token
	b.line = line_token
	b.custom_minimum_size = Vector2(px, px)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func get_icon() -> TextureRect:
	return _icon


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()


func _draw() -> void:
	var hc: bool = has_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) and get_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) == 1
	var r: float = minf(size.x, size.y) * 0.5
	var px: float = float(UiTokens.HC_BORDER) if hc else 3.0
	draw_circle(size * 0.5, r, _tone(line), true, -1.0, true)
	draw_circle(size * 0.5, r - px, _tone(fill), true, -1.0, true)


func _tone(token: StringName) -> Color:
	if has_theme_color(token, UiTokens.PALETTE_TYPE):
		return get_theme_color(token, UiTokens.PALETTE_TYPE)
	return UiTokens.palette(false).get(token, UiTokens.PAPER) as Color
