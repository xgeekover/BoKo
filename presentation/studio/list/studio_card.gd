class_name StudioCard
extends Button
## 내 스튜디오의 카드 하나(ST-1): 그림 + 이름 + 상태(별과 「완성」 · 「만드는 중」 · 읽을 수 없음), 또는 첫 칸 「새로 만들기」(점선 테두리 — 꽉 차면 까닭을 말한다).
## 누름 · 고르기 규칙은 목록 화면 몫 — 카드는 보이기만 한다. 크기는 목록이 정하고(set_card_size), 글이 길면 그림이 자리를 내준다.

const NEW_ID: String = ""                   # 「새로 만들기」 카드의 id
const PAD: int = 10
const GAP: int = 4
const STAR_PX: float = 28.0
const PLUS_PX: float = 64.0
const TITLE_LINES: int = 4                  # 가장 긴 번역까지(보통 한 줄, 큰 글자 영어에서 두 줄)
const SMALL_FROM: int = 3                   # 이 줄 수부터는 가장 작은 글자(85 %)로 — 그림이 사라지지 않게
const DASH: float = 9.0
const DASH_GAP: float = 6.0

var studio_id: String = NEW_ID
var entry: StudioEntry = null               # 새로 만들기 카드면 null
var _selected: bool = false
var _full: bool = false
var _alone: bool = false
var _styling: bool = false                  # 상자를 갈아 끼우는 중(그 알림으로 다시 하지 않게)
var _picture: StudioPicture = null
var _title: LocText = null
var _column: VBoxContainer = null


static func make(p_entry: StudioEntry) -> StudioCard:
	var c := StudioCard.new()
	c.entry = p_entry
	c.studio_id = p_entry.studio_id
	c.name = "Card_" + p_entry.studio_id
	c._build_entry()
	return c


## alone = 목록이 비었다 — 이 카드가 그 화면의 하나뿐인 주 행동(초록 단추 — 아래 막대에 같은 단추를 두지 않는다)
static func make_new(full: bool, alone: bool = false) -> StudioCard:
	var c := StudioCard.new()
	c.name = "NewCard"
	c._full = full
	c._alone = alone
	if alone:
		c.theme_type_variation = &"PrimaryButton"
	c._build_new()
	return c


func _init() -> void:
	focus_mode = Control.FOCUS_CLICK
	var pad := MarginContainer.new()
	pad.name = "Pad"
	UiBuild.full_rect(pad)
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		pad.add_theme_constant_override(side, PAD)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pad)
	_column = UiBuild.vbox(GAP)
	_column.name = "Column"
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(_column)


func is_new_card() -> bool:
	return entry == null


func is_readable() -> bool:
	return entry != null and entry.readable


func is_full_card() -> bool:
	return _full


func is_selected() -> bool:
	return _selected


func set_selected(on: bool) -> void:
	if on == _selected:
		return
	_selected = on
	_apply_style()


func set_card_size(s: Vector2) -> void:
	custom_minimum_size = s
	_fit_title()


func set_picture(tex: Texture2D) -> void:
	if _picture != null:
		_picture.set_picture(tex)


func get_picture() -> StudioPicture:
	return _picture


func get_title() -> LocText:
	return _title


## 채운 별 수(그린 것으로 센다). 만드는 중 · 읽을 수 없음 = −1
func get_stars() -> int:
	var row: Node = _column.get_node_or_null(^"State/Stars")
	if row == null:
		return -1
	return row.get_children().filter(func(s: Node) -> bool: return bool(s.get_meta(&"filled"))).size()


## 상태 글 키(완성 · 만드는 중 · 지우기만 할 수 있음)
func get_state_key() -> String:
	var l := _column.get_node_or_null(^"State/Text") as Label
	return l.text if l != null else ""


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_inside_tree() and not _styling:
		_apply_style.call_deferred()
		_fit_title.call_deferred()
	elif what == NOTIFICATION_TRANSLATION_CHANGED and is_inside_tree():
		_fit_title.call_deferred()


func _ready() -> void:
	_apply_style()
	_fit_title()


func _build_entry() -> void:
	_picture = StudioPicture.new()
	_picture.set_stage(entry.stage, entry.readable)
	_picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_column.add_child(_picture)
	_title = LocText.new()
	_title.name = "Title"
	_title.theme_type_variation = &"MessageLabel"
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if entry.readable:
		StudioUi.set_title(_title, entry.title_key, entry.title_args)
	else:
		_title.set_key("core.studio.head.unreadable")
	_column.add_child(_title)
	var state: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	state.name = "State"
	state.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_child(state)
	var key: String = "core.studio.sub.unreadable"
	if entry.ready:
		key = "core.studio.sub.ready"
		var stars: HBoxContainer = UiBuild.hbox(GAP)
		stars.name = "Stars"
		stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for i: int in range(3):
			var filled: bool = i < entry.best_stars
			var s: TextureRect = StudioUi.icon("ui/star" if filled else "ui/star_outline", STAR_PX)
			s.set_meta(&"filled", filled)
			stars.add_child(s)
		state.add_child(stars)
	elif entry.readable:
		key = "core.studio.sub.draft"
		state.add_child(StudioUi.icon("editor/hand", STAR_PX))
	else:
		state.add_child(StudioUi.icon("editor/trash", STAR_PX))
	var l: Label = UiBuild.label(key, &"CaptionLabel")
	l.name = "Text"
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	state.add_child(l)


func _build_new() -> void:
	_column.alignment = BoxContainer.ALIGNMENT_CENTER
	var pic: TextureRect = StudioUi.icon("editor/plus" if not _full else "editor/blocks", PLUS_PX)
	pic.name = "Icon"
	_column.add_child(pic)
	_title = LocText.new()
	_title.name = "Title"
	_title.theme_type_variation = &"MessageLabel"
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.set_key("core.studio.head.full" if _full else "core.studio.btn.new")
	_column.add_child(_title)
	var parts: Array[Label] = [_title]
	if _full:
		var sub: Label = UiBuild.wrap_label("core.studio.sub.full", &"CaptionLabel")
		sub.name = "Text"
		_column.add_child(sub)
		parts.append(sub)
	for l: Label in parts:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE


## 한 줄에 맞으면 한 줄, 85 %까지 줄여도 안 되면 두 줄 …(그림이 그만큼 낮아진다)
func _fit_title() -> void:
	if not is_inside_tree() or custom_minimum_size.x <= 0.0:
		return
	var w: float = custom_minimum_size.x - 2.0 * float(PAD)
	for lines: int in range(1, TITLE_LINES + 1):
		if AutoFit.fit_wrapped_label(_title, w, lines):
			if lines >= SMALL_FROM:
				_title.add_theme_font_size_override(&"font_size", AutoFit.min_size(AutoFit.base_size(_title)))
			break
	if is_new_card():
		return
	var state: Control = _column.get_node(^"State") as Control
	var text_: Label = state.get_node(^"Text") as Label
	AutoFit.fit_label(text_, w - (state.get_combined_minimum_size().x - text_.get_combined_minimum_size().x))


func _apply_style() -> void:
	if not is_inside_tree():
		return
	_styling = true
	for state: String in ["normal", "hover", "pressed", "hover_pressed"] if not _alone else []:      # 주 행동이면 테마의 초록 단추 그대로
		var lift: float = 0.0 if state == "normal" else (0.05 if state == "hover" else 0.1)
		var box: StyleBoxFlat = StudioUi.card_box(self, _selected, lift)
		if is_new_card() and not _selected:              # 테두리는 점선으로 직접 그린다
			box.set_border_width_all(0)
		add_theme_stylebox_override(state, box)
	add_theme_stylebox_override(&"focus", StudioUi.focus_box(self, UiTokens.RADIUS_L))
	_styling = false
	queue_redraw()


func _draw() -> void:
	if not is_new_card() or _selected or _alone:
		return
	var px: float = float(StudioUi.select_px(self))
	var line: PackedVector2Array = _outline(Rect2(Vector2.ZERO, size).grow(-px * 0.5), float(UiTokens.RADIUS_L))
	var col: Color = StudioUi.color(self, &"brand_blue")
	var left: float = DASH
	var on: bool = true
	for i: int in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		while a.distance_to(b) > 0.01:
			var step: float = minf(left, a.distance_to(b))
			var to: Vector2 = a.move_toward(b, step)
			if on:
				draw_line(a, to, col, px, true)
			a = to
			left -= step
			if left <= 0.001:
				on = not on
				left = DASH if on else DASH_GAP


static func _outline(r: Rect2, rad: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var centres: Array[Vector2] = [r.position + Vector2(rad, rad), Vector2(r.end.x - rad, r.position.y + rad), r.end - Vector2(rad, rad),
			Vector2(r.position.x + rad, r.end.y - rad)]
	for i: int in range(4):
		for s: int in range(9):
			out.append(centres[i] + Vector2.from_angle(PI + PI * 0.5 * (float(i) + float(s) / 8.0)) * rad)
	out.append(out[0])
	return out
