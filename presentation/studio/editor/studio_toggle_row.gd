class_name StudioToggleRow
extends Button
## 목표 · 블록 묶음 한 줄(ST-4): 그림 · 이름 · 보조 글 · (블록 그림들) · 켬/끔 스위치. 고를 수 없으면 흐린 바탕 + 자물쇠(누를 수는 있다 — 까닭을 말한다).

## 켬/끔 스위치 그림(ST-4): 켬 = 초록 + 손잡이 오른쪽 · 끔 = 회색 + 손잡이 왼쪽(색을 못 봐도 자리로 안다)
class Switch:
	extends Control

	var on: bool = false

	func _init() -> void:
		name = "Switch"
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var hc: bool = BlockView.is_high_contrast(self)
		var track: Color = StudioLook.color(self, &"go_green") if on else StudioLook.color(self, &"disabled_bg").darkened(0.16)
		var ink: Color = StudioLook.color(self, &"ink")
		draw_style_box(StudioLook.box(track, ink, UiTokens.HC_BORDER if hc else 0, int(size.y * 0.5)), Rect2(Vector2.ZERO, size))
		var r: float = size.y * 0.5 - 4.0
		var at := Vector2(size.x - r - 4.0 if on else r + 4.0, size.y * 0.5)
		if hc:
			draw_circle(at, r, ink, true, -1.0, true)
			r -= 3.0
		draw_circle(at, r, StudioLook.color(self, &"paper"), true, -1.0, true)


const PAD: float = 14.0
const SWITCH := Vector2(76.0, 40.0)
const LOCK_PX: float = 36.0

var item: StringName = &""

var _icon: TextureRect = null
var _title: Label = null
var _sub: LocText = null
var _blocks: GridContainer = null
var _switch: Switch = null
var _lock: TextureRect = null
var _on: bool = false
var _blocked: bool = false
var _styling: bool = false
var _compact: bool = true


func setup(p_item: StringName, node_name: String, title_key: String, icon_name: String) -> void:
	item = p_item
	name = node_name
	theme_type_variation = &"ChipButton"
	focus_mode = Control.FOCUS_ALL
	_icon = StudioLook.icon(icon_name, 40.0)
	_icon.name = "Icon"
	add_child(_icon)
	_title = UiBuild.label(title_key, &"MessageLabel")
	_title.name = "Title"
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	_sub = UiBuild.loc_text("", {}, &"CaptionLabel")
	_sub.name = "Sub"
	_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_sub)
	_blocks = GridContainer.new()
	_blocks.name = "Blocks"
	_blocks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blocks.add_theme_constant_override("h_separation", 2)
	_blocks.add_theme_constant_override("v_separation", 2)
	add_child(_blocks)
	_switch = Switch.new()
	add_child(_switch)
	_lock = StudioLook.icon("lock", LOCK_PX)
	_lock.name = "Lock"
	add_child(_lock)
	resized.connect(arrange)


## 켬/끔과 고를 수 있는지. sub = 보조 글(빈 값이면 이름만 가운데)
func show_state(on: bool, blocked: bool, sub: String, args: Dictionary = {}, key_args: PackedStringArray = PackedStringArray()) -> void:
	_on = on
	_blocked = blocked
	_switch.on = on
	_switch.queue_redraw()
	_switch.visible = not blocked
	_lock.visible = blocked
	_icon.modulate.a = 0.45 if blocked else 1.0
	_sub.set_key(sub, args, key_args)
	_style()
	arrange()


## 묶음에 든 블록 그림(used = 지금 팔레트에 들어가는 것 — 나머지는 흐리게)
func show_blocks(icons: PackedStringArray, used: Array[bool]) -> void:
	while _blocks.get_child_count() < icons.size():
		_blocks.add_child(StudioLook.icon("studio", _block_px()))
	for i: int in range(_blocks.get_child_count()):
		var r := _blocks.get_child(i) as TextureRect
		r.visible = i < icons.size()
		if r.visible:
			r.texture = load(icons[i]) as Texture2D
			r.modulate.a = 1.0 if used[i] else StudioLook.DIM
	_blocks.visible = not icons.is_empty()
	arrange()


## 블록 그림의 지금 투명도(시험 · 진단)
func block_alphas() -> Array:
	return _blocks.get_children().filter(func(n: Node) -> bool: return (n as Control).visible).map(func(n: Node) -> float: return (n as Control).modulate.a)


func is_on() -> bool:
	return _on


func is_blocked() -> bool:
	return _blocked


func get_sub() -> LocText:
	return _sub


## 보이는 블록 그림 수(시험 · 진단)
func block_count() -> int:
	return _blocks.get_children().filter(func(n: Node) -> bool: return (n as Control).visible).size() if _blocks.visible else 0


func set_compact(on: bool) -> void:
	_compact = on


func arrange() -> void:
	if _title == null or not is_inside_tree() or size.x < 200.0:
		return
	var mid: float = size.y * 0.5
	var icon_px: float = 40.0 if _compact else 48.0
	_icon.position = Vector2(PAD + 6.0, mid - icon_px * 0.5)
	_icon.size = Vector2(icon_px, icon_px)
	_switch.position = Vector2(size.x - PAD - SWITCH.x, mid - SWITCH.y * 0.5)
	_switch.size = SWITCH
	_lock.position = Vector2(size.x - PAD - (SWITCH.x + LOCK_PX) * 0.5, mid - LOCK_PX * 0.5)
	_lock.size = Vector2(LOCK_PX, LOCK_PX)
	var left: float = _icon.position.x + icon_px + 18.0
	var right: float = (_lock.position.x if _blocked else _switch.position.x) - 12.0
	var n: int = block_count()
	if n > 0:
		var px: float = _block_px()
		_blocks.columns = n if n <= 3 else ceili(float(n) * 0.5)
		for c: Node in _blocks.get_children():
			(c as Control).custom_minimum_size = Vector2(px, px)
		_blocks.reset_size()
		var s: Vector2 = _blocks.get_combined_minimum_size()
		_blocks.position = Vector2(right - s.x, mid - s.y * 0.5)
		right = _blocks.position.x - 12.0
	var room: float = right - left
	AutoFit.fit_label(_title, room)
	_sub.visible = AutoFit.fit_label(_sub, room) or n == 0      # 아주 긴 말이면 보조 글을 뺀다 — 옆의 블록 그림이 같은 뜻을 보인다(ko · en은 언제나 들어간다)
	var title_h: float = AutoFit.label_height(_title, 1)
	var sub_h: float = AutoFit.label_height(_sub, 1) if _sub.visible and not _sub.text.is_empty() else 0.0
	_title.position = Vector2(left, mid - (title_h + sub_h) * 0.5)
	_title.size = Vector2(room, title_h)
	_sub.position = Vector2(left, _title.position.y + title_h)
	_sub.size = Vector2(room, sub_h)


func _block_px() -> float:
	return 28.0 if _compact else 36.0


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_THEME_CHANGED, NOTIFICATION_ENTER_TREE:
			if _title != null and not _styling:
				_style()
				arrange()
		NOTIFICATION_TRANSLATION_CHANGED:
			if _title != null:
				arrange.call_deferred()


func _style() -> void:
	if not is_inside_tree():
		return
	_styling = true
	_title.add_theme_color_override("font_color", StudioLook.color(self, &"ink_soft" if _blocked else &"ink"))
	var fill: Color = StudioLook.color(self, &"program_bg")
	if _blocked:
		fill = StudioLook.color(self, &"paper").lerp(StudioLook.color(self, &"disabled_bg"), 0.6)
	var edge: int = UiTokens.HC_BORDER if BlockView.is_high_contrast(self) else 0
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var tone: Color = fill.darkened(0.03) if state == "hover" else (fill.darkened(0.08) if state != "normal" else fill)
		add_theme_stylebox_override(state, StudioLook.box(tone, StudioLook.color(self, &"ink"), edge, UiTokens.RADIUS_M))
	_styling = false
