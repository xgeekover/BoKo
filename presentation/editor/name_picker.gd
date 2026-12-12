class_name NamePicker
extends Control
## 함수·변수 이름 고르기(P3-F — UI_UX_SPEC §5.10, CODING_ENGINE BD-4·BD-7): 아이는 이름을 **타이핑하지 않는다**. 그림 이름 격자(각 120×96)에서
## 고른다 — 함수 = `core.func.preset_a~h`, 변수 = `core.var.preset_a~h`(또는 스테이지가 준 이름). 부르기 블록·변수 블록의 "어느 것?"도
## 같은 격자(정의된 함수·선언된 변수만). 자유 이름(`label`)은 v1 편집기에 내지 않는다(BD-4 — 실명 유입 방지, D-011).
## 바깥을 누르거나 Esc로 닫힌다. 고르면 picked(value) 뒤 닫힌다.
## (Core 0.2.2 — Queen Q-F2-3) 키보드: 열리면 지금 값 칸이 고른 칸(흰 테두리) · ←→↑↓ = 칸 옮기기(격자 COLUMNS 열 — 끝에서 멈춤) · Enter·Space = 그 칸 고르기
##   (UI_UX_SPEC §5.10·§5.11 — 전에는 칸이 누름 초점만이라 키보드로 다른 이름을 고를 수 없었다)

signal picked(value: String)
signal closed()
## (Core 0.2.1 — CD-2) Tab(+1)·Shift+Tab(−1) = 같은 문장의 다음·앞 칩으로(BlockEditor가 그 칩을 연다 — 키보드로 칩을 옮겨 다님, UI_UX_SPEC §5.11)
signal chip_step(dir: int)
## (Core 0.2.2 — RB-02) Delete·Backspace = 이 이름 칩이 붙은 알약(변수 알약 등)을 빼 달라(BlockEditor가 정한다 — 문장의 이름 칩이면 아무 일 없음)
signal remove_requested()

const CELL := Vector2(120.0, 96.0)
const COLUMNS: int = 4

var kind: StringName = &""            # function · variable · call · var_ref
var _catcher: Control = null
var _panel: PanelContainer = null
var _title: Label = null
var _grid: GridContainer = null
var _cells: Array[BlockView.Part] = []
var _kbd: int = -1                    # (0.2.2 — Q-F2-3) 키보드로 고른 칸


func _init() -> void:
	name = "NamePicker"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_PASS
	focus_mode = Control.FOCUS_ALL
	_catcher = Control.new()
	_catcher.name = "Catcher"
	_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_catcher.gui_input.connect(_on_catcher_input)
	add_child(_catcher)
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.theme_type_variation = &"ModalPanel"
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", UiTokens.GAP_S)
	_panel.add_child(col)
	_title = Label.new()
	_title.theme_type_variation = &"BodyLabel"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_title)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override(&"h_separation", 12)
	_grid.add_theme_constant_override(&"v_separation", 12)
	col.add_child(_grid)


## options = [{value: String, label_key: String}] — 그림은 label_key의 프리셋 그림. current = 지금 값(밝게)
func open(anchor: Rect2, area: Rect2, p_kind: StringName, title_key: String, options: Array[Dictionary], current: String) -> void:
	kind = p_kind
	_title.text = title_key
	for c: BlockView.Part in _cells:
		c.queue_free()
	_cells.clear()
	for o: Dictionary in options:
		var cell := BlockView.Part.new(&"tool", &"tool")
		cell.name = "Pick_" + String(o["value"]).replace(".", "_")
		cell.fill = UiTokens.BRAND_YELLOW if String(o["value"]) == current else UiTokens.PAPER
		cell.side = UiTokens.DISABLED_BG
		cell.min_size = CELL
		cell.set_pad(8.0, 6.0, 8.0, 12.0)
		cell.payload = String(o["value"])
		cell.handler = _on_cell_input
		cell.add_child(_cell_body(String(o["label_key"])))
		_grid.add_child(cell)
		_cells.append(cell)
	_kbd = 0
	for i: int in range(options.size()):
		if String(options[i]["value"]) == current:
			_kbd = i
	_mark_kbd()
	position = area.position
	size = area.size
	_catcher.size = area.size
	var ps: Vector2 = _panel.get_combined_minimum_size()
	var local_anchor := Rect2(anchor.position - area.position, anchor.size)
	var x: float = clampf(local_anchor.get_center().x - ps.x * 0.5, 0.0, maxf(0.0, area.size.x - ps.x))
	var y: float = local_anchor.end.y + 8.0
	if y + ps.y > area.size.y:
		y = maxf(0.0, local_anchor.position.y - ps.y - 8.0)
	_panel.position = Vector2(x, y)
	_panel.size = ps
	visible = true
	grab_focus()


func _cell_body(label_key: String) -> Control:
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override(&"separation", 2)
	var icon: BlockView.Part = BlockView.icon_stone(BlockView.preset_icon(label_key), 40.0)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(icon)
	var l: Label = BlockView.name_label(label_key, UiTokens.INK, UiTokens.FONT_CAPTION)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return v


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func cells() -> Array[BlockView.Part]:
	return _cells


## 키보드로 고른 칸 번호(시험·진단)
func keyboard_index() -> int:
	return _kbd


func _mark_kbd() -> void:
	for i: int in range(_cells.size()):
		_cells[i].selected = i == _kbd
		_cells[i].queue_redraw()


func _move_kbd(delta: int) -> void:
	if _cells.is_empty():
		return
	var t: int = _kbd + delta
	if t < 0 or t >= _cells.size():
		if absi(delta) > 1:
			return                                       # 위·아래 줄이 없으면 그대로(옆으로 새지 않음)
		t = clampi(t, 0, _cells.size() - 1)
	_kbd = t
	_mark_kbd()


func choose(value: String) -> void:
	visible = false
	picked.emit(value)
	closed.emit()


func _on_cell_input(part: Control, event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT \
			and not (event as InputEventMouseButton).pressed:
		part.accept_event()
		choose(String((part as BlockView.Part).payload))
	elif event.is_action_pressed(&"ui_accept"):
		part.accept_event()
		choose(String((part as BlockView.Part).payload))


func _on_catcher_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_catcher.accept_event()
		close()


func _gui_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		accept_event()
		close()
	elif visible and event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_TAB:
		accept_event()
		chip_step.emit(-1 if (event as InputEventKey).shift_pressed else 1)   # Tab = 다음 칩 · (0.2.2 — D-103 ③) Shift+Tab = 팔레트로
	elif visible and event is InputEventKey and (event as InputEventKey).pressed \
			and ((event as InputEventKey).keycode == KEY_DELETE or (event as InputEventKey).keycode == KEY_BACKSPACE):
		accept_event()
		remove_requested.emit()
	elif visible and event is InputEventKey and (event as InputEventKey).pressed:
		match (event as InputEventKey).keycode:   # (0.2.2 — Q-F2-3) 칸 옮기기 · 고르기
			KEY_LEFT:
				_move_kbd(-1)
			KEY_RIGHT:
				_move_kbd(1)
			KEY_UP:
				_move_kbd(-COLUMNS)
			KEY_DOWN:
				_move_kbd(COLUMNS)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if _kbd >= 0 and _kbd < _cells.size():
					accept_event()
					choose(String(_cells[_kbd].payload))
				return
			_:
				return
		accept_event()
