class_name StudioStepChip
extends Button
## 걸음 칩(ST-2 위 막대): 번호 그림 + 이름. 지금 걸음 = 파란 칩 · 마친 걸음 = ✓ + 초록 테두리 · 남은 걸음 = 흰 칩. 색만으로 가르지 않는다(번호 ↔ ✓, 테두리).

enum Look { TODO, NOW, DONE }

const ICON_PX: int = 26

var number: int = 1

var _look: Look = Look.TODO
var _styling: bool = false
var _tight: bool = false


func setup(p_number: int, node_name: String, key: String) -> void:
	number = p_number
	name = node_name
	text = key
	theme_type_variation = &"IconButton"
	focus_mode = Control.FOCUS_ALL
	UiBuild.set_icon(self, "studio_step_%d" % number, ICON_PX)


func show_look(look: Look) -> void:
	_look = look
	UiBuild.set_icon(self, "check" if look == Look.DONE else "studio_step_%d" % number, ICON_PX)
	_style()


## 긴 말 · 큰 글자로 위 막대가 넘칠 때: 안쪽 여백을 줄인다
func set_tight(on: bool) -> void:
	if on != _tight:
		_tight = on
		_style()


func get_look() -> Look:
	return _look


func _notification(what: int) -> void:
	if (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE) and not _styling:
		_style()


func _style() -> void:
	if not is_inside_tree():
		return
	_styling = true
	var fill: Color = StudioLook.color(self, &"paper")
	var edge: Color = StudioLook.color(self, &"border")
	var ink: Color = StudioLook.color(self, &"ink_soft")
	if _look == Look.NOW:
		fill = StudioLook.color(self, &"brand_blue")
		edge = fill
		ink = StudioLook.color(self, &"paper")
	elif _look == Look.DONE:
		edge = StudioLook.color(self, &"go_green")
		fill = fill.lerp(edge, 0.2)
		edge = edge.darkened(0.25)
		ink = StudioLook.color(self, &"ink")
	if BlockView.is_high_contrast(self) and _look != Look.NOW:
		edge = StudioLook.color(self, &"ink")
	var px: int = get_theme_constant(&"border_px", UiTokens.PALETTE_TYPE) if has_theme_constant(&"border_px", UiTokens.PALETTE_TYPE) else UiTokens.BORDER
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var b: StyleBoxFlat = StudioLook.box(fill.lightened(0.08) if state == "hover" else fill, edge, px, UiTokens.TARGET_MIN / 2)
		b.content_margin_left = 10.0 if _tight else 18.0
		b.content_margin_right = 12.0 if _tight else 20.0
		add_theme_stylebox_override(state, b)
	# 초점 테두리는 칩에서 조금 떨어뜨린다 — 지금 걸음의 파란 칩(고대비 = 남색)에 붙이면 검은 테두리가 묻힌다
	var ring_px: int = get_theme_constant(&"focus_px", UiTokens.PALETTE_TYPE) if has_theme_constant(&"focus_px", UiTokens.PALETTE_TYPE) else 3
	var ring: StyleBoxFlat = ThemeFactory.focus_ring_box(StudioLook.color(self, &"ink"), ring_px, true)
	ring.set_expand_margin_all(float(ring_px) + 2.0)
	ring.set_corner_radius_all(UiTokens.TARGET_MIN / 2 + ring_px + 2)
	add_theme_stylebox_override("focus", ring)
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		add_theme_color_override(c, ink)
	for c2: String in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_hover_pressed_color"]:
		add_theme_color_override(c2, Color.WHITE if _look == Look.DONE else ink)
	_styling = false
