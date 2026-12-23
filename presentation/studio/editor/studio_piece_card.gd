class_name StudioPieceCard
extends PanelContainer
## 고른 것의 작은 카드(ST-3): 이름 · 한 줄 · 단추 둘(바꾸기 · 지우기) · 지금 모습. 같은 자리에 판 크기 카드도 뜬다(show_size).
## 무엇을 바꿀 수 있는지는 StudioBoard.options가 정한다. 카드는 누름만 알린다. 단추는 만들어 둔 것을 계속 쓴다(키보드 초점이 끊기지 않게).

signal act_pressed(action: StringName)
signal link_pressed()
signal erase_pressed()
signal resize_pressed(change: Vector2i)

const WIDTH: Dictionary = {"compact": 292.0, "regular": 360.0}
const WIDTH_LARGE_TEXT: float = 276.0        # 작은 화면 + 큰 글자: 단추가 어차피 위아래로 놓이므로 판에 자리를 더 준다
const BUTTON_ICON: int = 32
const GAP: int = 12
const LINK_OPTION: StringName = StudioBoard.ACT_LINK
const ICONS: Dictionary = {StudioBoard.ACT_TURN: "rotate_right", StudioBoard.ACT_LINK: "studio_link"}

var act_button: Button = null
var erase_button: Button = null

var _title: Label = null
var _line: Label = null
var _sub: LocText = null
var _buttons: GridContainer = null
var _picked: Panel = null
var _sizes: VBoxContainer = null
var _size_numbers: Array[Label] = []
var _size_buttons: Dictionary = {}          # Vector2i(변화) → Button
var _action: StringName = &""
var _mode: String = "compact"


func setup() -> void:
	name = "Card"
	theme_type_variation = &"BubblePanel"
	visible = false
	var col: VBoxContainer = UiBuild.vbox(GAP - 4)
	add_child(col)
	_title = UiBuild.label("", &"MessageLabel")
	_title.name = "Title"
	col.add_child(_title)
	_line = UiBuild.wrap_label("", &"BodyLabel")
	_line.name = "Line"
	col.add_child(_line)
	_buttons = GridContainer.new()
	_buttons.name = "Buttons"
	_buttons.add_theme_constant_override("h_separation", GAP)
	_buttons.add_theme_constant_override("v_separation", GAP)
	col.add_child(_buttons)
	act_button = _button("Act", "studio_change")
	act_button.pressed.connect(_on_act)
	_picked = StudioLook.overlay_panel("Picked")
	act_button.add_child(_picked)
	erase_button = _button("Erase", "editor/trash")
	erase_button.text = "core.studio.btn.erase"
	erase_button.pressed.connect(erase_pressed.emit)
	_sizes = UiBuild.vbox(GAP)
	_sizes.name = "Sizes"
	col.add_child(_sizes)
	_size_row("Width", "core.studio.head.width", Vector2i.RIGHT)
	_size_row("Height", "core.studio.head.height", Vector2i.DOWN)
	_sub = UiBuild.loc_text("", {}, &"CaptionLabel")
	_sub.name = "Sub"
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_sub)


## 그 칸의 것(물건 · 기계 · 출발)을 보인다. linking = 스위치가 잇는 중
func show_piece(board: StudioBoard, cell: Vector2i, linking: bool) -> void:
	var e: Dictionary = board.entity_at(cell)
	var type: StringName = StudioPieces.START if e.is_empty() else StringName(String(e["type"]))
	var options: Array[StringName] = board.options(cell)
	_action = options[0] if not options.is_empty() else &""
	_title.text = StudioPieces.name_key(type)
	var line_key: String = "core.studio.line.card_%s" % type
	_line.text = line_key
	_sizes.visible = false
	_buttons.visible = true
	act_button.visible = _action != &""
	erase_button.visible = type != StudioPieces.START
	_picked.visible = _action == LINK_OPTION and linking
	if _action != &"":
		act_button.text = _act_text(e, linking)
		UiBuild.set_icon(act_button, String(ICONS.get(_action, "studio_change")), BUTTON_ICON)
	_show_sub(board, cell, e)
	_open()


func show_size(board_size: Vector2i) -> void:
	_action = &""
	_title.text = "core.studio.head.size"
	_line.text = "core.studio.line.card_size"
	_buttons.visible = false
	_sizes.visible = true
	_size_numbers[0].text = str(board_size.x)
	_size_numbers[1].text = str(board_size.y)
	_sub.visible = false
	_open()


func close() -> void:
	visible = false


func is_size_card() -> bool:
	return visible and _sizes.visible


func get_size_button(change: Vector2i) -> Button:
	return _size_buttons.get(change, null)


func get_sub() -> LocText:
	return _sub


func get_title_key() -> String:
	return _title.text


## 글 · 테마 · 배치가 바뀐 뒤 폭과 단추 줄을 다시 맞춘다: 두 단추가 한 줄에 들어가면 나란히, 아니면 위아래
func arrange(mode: String) -> void:
	_mode = mode
	if not is_inside_tree():
		return
	var box: StyleBox = get_theme_stylebox(&"panel")
	var width: float = WIDTH[mode]
	if mode == "compact" and AutoFit.base_size(_line) > UiTokens.FONT_BODY:
		width = WIDTH_LARGE_TEXT
	var inner: float = width - box.get_margin(SIDE_LEFT) - box.get_margin(SIDE_RIGHT)
	var shown: Array[Button] = []
	for b: Button in [act_button, erase_button]:
		if b.visible:
			shown.append(b)
	var half: float = (inner - GAP) * 0.5
	var pair: bool = shown.size() == 2 and shown.all(func(b2: Button) -> bool: return AutoFit.min_width(b2) <= half)
	_buttons.columns = 2 if pair else 1
	for b3: Button in shown:
		b3.custom_minimum_size = Vector2(half if pair else inner, UiTokens.TARGET_MIN)
		StudioLook.fit_button(b3, b3.custom_minimum_size)
	for l: Label in [_line, _sub]:                           # 줄바꿈 글의 높이는 지금 폭으로 정해진다 — 처음 열 때도 맞게 폭부터 준다
		l.custom_minimum_size.x = inner
		l.size.x = inner
	custom_minimum_size.x = width
	reset_size()


func _open() -> void:
	visible = true
	arrange(_mode)


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and _picked != null:
		_picked.add_theme_stylebox_override("panel", StudioLook.picked_box(self, true))


func _button(node_name: String, icon: String) -> Button:
	var b: Button = UiBuild.button("", &"IconButton")
	b.name = node_name
	UiBuild.set_icon(b, icon, BUTTON_ICON)
	_buttons.add_child(b)
	return b


func _size_row(node_name: String, key: String, axis: Vector2i) -> void:
	var row: HBoxContainer = UiBuild.hbox(GAP)
	row.name = node_name
	_sizes.add_child(row)
	var l: Label = UiBuild.label(key, &"BodyLabel")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var number := Label.new()
	number.name = "Number"
	number.theme_type_variation = &"NumberLabel"
	number.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.custom_minimum_size.x = 28.0
	for sign_: int in [-1, 1]:
		var b: Button = UiBuild.button("", &"IconButton")
		b.name = "Smaller" if sign_ < 0 else "Bigger"
		b.tooltip_text = "core.studio.btn.smaller" if sign_ < 0 else "core.studio.btn.bigger"
		UiBuild.set_icon(b, "editor/minus" if sign_ < 0 else "editor/plus")
		b.pressed.connect(func() -> void: resize_pressed.emit(axis * sign_))
		row.add_child(b)
		_size_buttons[axis * sign_] = b
		if sign_ < 0:
			row.add_child(number)
	_size_numbers.append(number)


## 단추 글 = 누르면 될 일(다리 「펴 두기」 …)
static func _act_text_of(action: StringName, e: Dictionary, linking: bool) -> String:
	match action:
		StudioBoard.ACT_LINK:
			return "core.studio.btn.link_on" if linking else "core.studio.btn.link_off"
		StudioBoard.ACT_OPEN:
			return "core.studio.btn.bridge_out" if String(e["state"]) == "retracted" else "core.studio.btn.bridge_in"
		StudioBoard.ACT_LOCK:
			return "core.studio.btn.door_switch" if String((e["params"] as Dictionary)["requires_item"]) == "key" else "core.studio.btn.door_key"
		StudioBoard.ACT_RHYTHM:
			return "core.studio.btn.rhythm"
		StudioBoard.ACT_WANT:
			return "core.studio.btn.want"
		StudioBoard.ACT_LOOK:
			return "core.studio.btn.look"
	return "core.studio.btn.turn"


func _act_text(e: Dictionary, linking: bool) -> String:
	return _act_text_of(_action, e, linking)


## 지금 모습 한 줄(없으면 숨김)
func _show_sub(board: StudioBoard, cell: Vector2i, e: Dictionary) -> void:
	_sub.visible = true
	match _action:
		StudioBoard.ACT_LINK:
			_sub.set_key("core.studio.sub.links", {"n": board.links_of(cell).size()})
		StudioBoard.ACT_OPEN:
			_sub.set_key("core.studio.sub.bridge_in" if String(e["state"]) == "retracted" else "core.studio.sub.bridge_out")
		StudioBoard.ACT_LOCK:
			_sub.set_key("core.studio.sub.door_key" if String((e["params"] as Dictionary)["requires_item"]) == "key" else "core.studio.sub.door_switch")
		StudioBoard.ACT_RHYTHM:
			_sub.set_key("core.studio.sub.rhythm_%d" % board.rhythm_at(cell))
		StudioBoard.ACT_WANT:
			var item: String = String(((e["params"] as Dictionary)["accepts"] as Array)[0])
			_sub.set_key("core.studio.sub.want", {"item": StudioPieces.name_key(StringName(item))}, PackedStringArray(["item"]))
		_:
			_sub.visible = false


func _on_act() -> void:
	if _action == LINK_OPTION:
		link_pressed.emit()
	elif _action != &"":
		act_pressed.emit(_action)
