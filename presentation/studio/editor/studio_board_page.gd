class_name StudioBoardPage
extends Control
## 1단계 「판」(ST-2 · ST-3): 캔버스 + 도구 칸 + 카드. 누른 칸과 고른 도구를 StudioBoard의 고침 하나로 바꾼다 — 되는지 안 되는지는 StudioBoard가 정하고,
## 여기는 까닭 코드를 말과 흔들림으로 옮긴다(core.studio.no.<코드>).
##   · 땅 종류 · 높이기 · 낮추기 · 지우개 = 누른 채 끌면 이어서 칠한다(되돌리기 한 번) · 물건 · 기계 · 출발 = 한 번에 하나
##   · 놓인 것을 같은 도구로 누르거나(또는 도구 없이 · 오른쪽 누름) = 고르기 → 카드. 스위치 카드는 바로 '잇는 중'이다
##   · 고른 타일을 다시 누르면 도구를 내려놓는다(누르면 놓인 것을 보기만)

signal said(key: String, args: Dictionary, key_args: PackedStringArray)
signal tool_changed(tool: StringName)

const FIRST_TOOL: StringName = &"wall"

## 이번 고침에서 목표가 저절로 꺼져 화면이 그것을 말했다 → 그 말을 보통 안내로 덮지 않는다(누를 때마다 처음으로)
var goal_was_dropped: bool = false
var canvas: StudioCanvas = null
var tools: StudioPalettePanel = null
var card: StudioPieceCard = null

var _services: AppServices = null
var _ui: UIManager = null
var _doc: StudioDoc = null
var _tool: StringName = FIRST_TOOL
var _selected: Variant = null               # Vector2i | null
var _selected_type: StringName = &""
var _linking: bool = false
var _painted: Dictionary = {}               # 이번 끌기에서 이미 지난 칸
var _painting: bool = false
var _refused_in_stroke: bool = false
var _stale: bool = false
var _mode: String = "compact"


func setup(services: AppServices, doc: StudioDoc) -> void:
	name = "BoardPage"
	_services = services
	_doc = doc
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas = StudioCanvas.new()
	canvas.setup(services)
	add_child(canvas)
	card = StudioPieceCard.new()
	card.setup()
	canvas.add_child(card)
	canvas.card = card
	tools = StudioPalettePanel.new()
	tools.setup(services)
	add_child(tools)
	canvas.pressed_at.connect(_on_pressed)
	canvas.dragged_to.connect(_on_dragged)
	canvas.released.connect(_on_released)
	canvas.looked_at.connect(_on_looked)
	canvas.erased_at.connect(_on_erased)
	canvas.missed.connect(_on_missed)
	tools.tool_picked.connect(_on_tool_picked)
	tools.locked_pressed.connect(_on_locked)
	card.act_pressed.connect(_on_act)
	card.link_pressed.connect(_on_link_toggle)
	card.erase_pressed.connect(_on_card_erase)
	card.resize_pressed.connect(_on_resize)
	card.resized.connect(canvas.refresh_card)
	tools.refresh_locks()
	tools.set_tool(_tool)
	refresh()


## 지금 끌어서 칠하는 중인가(화면이 말을 끼워 넣지 않게)
func is_painting() -> bool:
	return _painting


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func arrange(canvas_rect: Rect2, tools_rect: Rect2, mode: String) -> void:
	_mode = mode
	canvas.position = canvas_rect.position
	canvas.size = canvas_rect.size
	tools.position = tools_rect.position
	tools.size = tools_rect.size
	tools.arrange(mode)
	card.arrange(mode)
	canvas.refresh_card()


## 판이 바뀐 뒤 한 프레임에 한 번(화면이 부른다): 3D · 고른 것 · 카드를 지금 판에 맞춘다. 2쪽을 보는 동안에는 미뤘다가 돌아올 때 한다
func refresh() -> void:
	_stale = not visible
	if _stale:
		return
	canvas.show_board(_doc.board, _doc.stage_dict())
	if card.is_size_card():
		card.show_size(_doc.board.get_size())
	elif _selected != null:
		if not _doc.board.has_cell(_selected) or _type_at(_selected) != _selected_type:
			close_card()
		else:
			card.show_piece(_doc.board, _selected, _linking)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and visible and _stale:
		refresh()


func get_tool() -> StringName:
	return _tool


func get_selected() -> Variant:
	return _selected


func is_linking() -> bool:
	return _linking


func has_card() -> bool:
	return card.visible


## 도구를 고른다(&"" = 내려놓기). 카드는 닫는다
func set_tool(tool: StringName) -> void:
	_tool = tool
	close_card()
	tools.set_tool(tool)
	tool_changed.emit(tool)
	say_hint()


func toggle_eraser() -> void:
	set_tool(StudioPieces.LOOK if _tool == StudioPieces.ERASER else StudioPieces.ERASER)


func toggle_size_card() -> void:
	if card.is_size_card():
		close_card()
		return
	close_card()
	card.show_size(_doc.board.get_size())
	canvas.refresh_card()
	say_hint()


## 카드를 닫는다(초점이 카드 안에 있었으면 캔버스로)
func close_card() -> void:
	if not card.visible:
		return
	var f: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if f != null and card.is_ancestor_of(f):
		canvas.grab_focus(not f.has_focus(true))
	_selected = null
	_selected_type = &""
	_linking = false
	card.close()
	canvas.set_selection(null, false)
	canvas.refresh_card()


## 놓인 것(또는 출발)을 골라 카드를 연다. 고를 것이 없으면 false
func select(cell: Vector2i) -> bool:
	var type: StringName = _type_at(cell)
	if type == &"":
		return false
	_selected = cell
	_selected_type = type
	_linking = _doc.board.options(cell).has(StudioBoard.ACT_LINK)
	card.show_piece(_doc.board, cell, _linking)
	canvas.set_selection(cell, _linking)
	canvas.refresh_card()
	if _linking:
		_say("core.studio.line.link")
	else:
		say_hint()                                           # 카드가 이미 그것을 설명한다 — 말 칩은 다음에 할 수 있는 일
	return true


## 지금 도구가 하는 일 한 줄
func say_hint() -> void:
	match _tool:
		StudioPieces.LOOK:
			_say("core.studio.line.look")
		StudioPieces.START, StudioPieces.RAISE, StudioPieces.LOWER:
			_say("core.studio.line.%s" % _tool)
		StudioPieces.ERASER:
			_say("core.studio.line.erase")
		_:
			said.emit("core.studio.line.paint" if StudioPieces.paints(_tool) else "core.studio.line.place", {"piece": StudioPieces.name_key(_tool)},
					PackedStringArray(["piece"]))


## 끌던 것을 마친다(화면을 떠나거나 쪽을 넘길 때)
func end_stroke() -> void:
	_on_released()


# ------------------------------------------------------------------------------------------------ 캔버스

func _on_pressed(cell: Vector2i) -> void:
	goal_was_dropped = false
	if _linking:
		_link(cell)
		return
	if StudioPieces.paints(_tool):
		close_card()
		_painting = true
		_painted = {cell: true}
		_refused_in_stroke = false
		_doc.board.begin_stroke()
		_paint(cell)
		return
	if _tool == StudioPieces.LOOK or _type_at(cell) == _tool:
		if _tool == StudioPieces.START and _selected == cell:
			_on_act(StudioBoard.ACT_TURN)
		elif not select(cell):
			close_card()
			_say("core.studio.line.look")
		return
	close_card()
	var why: StringName = _doc.board.set_start(cell) if _tool == StudioPieces.START else _doc.board.place_entity(cell, _tool)
	if why != &"":
		_refuse(cell, why)
		return
	_sound(&"core.sfx.block_snap")
	if goal_was_dropped:
		return
	var options: Array[StringName] = _doc.board.options(cell)
	if options.is_empty():
		say_hint()
	else:
		_say("core.studio.line.again_link" if options.has(StudioBoard.ACT_LINK) else "core.studio.line.again")


func _on_dragged(cell: Vector2i) -> void:
	if _painting and not _painted.has(cell):
		_painted[cell] = true
		_paint(cell)


func _on_released() -> void:
	if _painting:
		_painting = false
		_doc.board.end_stroke()


func _paint(cell: Vector2i) -> void:
	var why: StringName = &""
	match _tool:
		StudioPieces.RAISE:
			why = _doc.board.change_height(cell, 1)
		StudioPieces.LOWER:
			why = _doc.board.change_height(cell, -1)
		StudioPieces.ERASER:
			why = _doc.board.erase(cell)
		_:
			why = _doc.board.place_tile(cell, _tool)
	if why == &"":
		if _painted.size() == 1:
			_sound(&"core.sfx.block_delete" if _tool == StudioPieces.ERASER else &"core.sfx.block_snap")
			if not goal_was_dropped:
				say_hint()
	elif not _refused_in_stroke:                         # 끄는 동안 까닭은 한 번만
		_refused_in_stroke = true
		_refuse(cell, why)


func _on_looked(cell: Vector2i) -> void:
	if not select(cell):
		close_card()
		_say("core.studio.line.look")


func _on_erased(cell: Vector2i) -> void:
	goal_was_dropped = false
	if _selected == cell:
		close_card()
	var why: StringName = _doc.board.erase(cell)
	if why != &"":
		_refuse(cell, why)
	else:
		_sound(&"core.sfx.block_delete")


## 판 밖: 카드가 열려 있으면 닫기만 하고, 아니면 거기에는 놓을 수 없다고 말한다
func _on_missed() -> void:
	if has_card():
		close_card()
		say_hint()
	else:
		_say("core.studio.no.outside")


func _link(cell: Vector2i) -> void:
	if cell == _selected:                                # 스위치를 다시 누르면 다 이었다는 뜻
		close_card()
		say_hint()
		return
	var before: int = _doc.board.links_of(_selected).size()
	var why: StringName = _doc.board.toggle_link(_selected, cell)
	if why != &"":
		_refuse(cell, why)
		return
	_sound(&"core.sfx.block_snap")
	_say("core.studio.line.linked" if _doc.board.links_of(_selected).size() > before else "core.studio.line.unlinked")


# ------------------------------------------------------------------------------------------------ 카드 · 도구 칸

func _on_act(action: StringName) -> void:
	if _selected == null:
		return
	goal_was_dropped = false
	var why: StringName = _doc.board.act(_selected, action)
	if why != &"":
		_refuse(_selected, why)
		return
	_sound(&"core.sfx.param_change")
	if goal_was_dropped:
		return
	var gift: StringName = _doc.board.missing_gift() if action == StudioBoard.ACT_WANT else &""
	if gift != &"":                                      # 아까 한 말("줄 것이 없어서 껐어")은 이제 맞지 않다 — 지금 모자란 것을 말한다
		said.emit("core.studio.sub.need_gift", {"item": StudioPieces.name_key(gift)}, PackedStringArray(["item"]))
	else:
		say_hint()


func _on_link_toggle() -> void:
	_linking = not _linking
	card.show_piece(_doc.board, _selected, _linking)
	canvas.set_selection(_selected, _linking)
	_say("core.studio.line.link" if _linking else "core.studio.line.again_link")


func _on_card_erase() -> void:
	if _selected != null:
		_on_erased(_selected)
		if not goal_was_dropped:
			say_hint()


func _on_resize(change: Vector2i) -> void:
	goal_was_dropped = false
	var why: StringName = _doc.board.resize(_doc.board.get_size() + change)
	if why != &"":
		_say("core.studio.no.%s" % why)
		UiMotion.shake(card.get_size_button(change), _reduce_motion())
		_sound(&"core.sfx.block_reject")
	else:
		if not goal_was_dropped:
			say_hint()
		_sound(&"core.sfx.param_change")


## 고른 것을 다시 누르면: 마우스 = 도구를 내려놓기, 키보드 = 판으로 가기(타일에서 판까지 Tab을 여러 번 누르지 않게)
func _on_tool_picked(piece: StringName, by_key: bool) -> void:
	if by_key and piece == _tool:
		go_to_board()
		return
	set_tool(StudioPieces.LOOK if piece == _tool else piece)
	if by_key:
		_say("core.studio.line.to_board")


func go_to_board() -> void:
	canvas.grab_focus()
	say_hint()


## 아직 못 만난 조각: 어디서 만나는지 말한다(꾸중 없이)
func _on_locked(piece: StringName) -> void:
	say_where_to_meet(_services, StudioPieces.lock_of(piece), "core.studio.line.meet_piece", said)
	UiMotion.shake(tools.get_tile(piece), _reduce_motion())
	_sound(&"core.sfx.block_reject")


## key = 블록 묶음은 "먼저 만나", 조각은 "놀면 열려"(열쇠 · 문이 그 섬에 있는 것이 아니라 그것을 쓰는 블록이 그 섬에 있다)
static func say_where_to_meet(services: AppServices, what: StringName, key: String, to: Signal) -> void:
	var world: String = services.studio.meet_world_key(what)
	if world.is_empty():
		to.emit("core.studio.line.meet_later", {}, PackedStringArray())
	else:
		to.emit(key, {"world": world}, PackedStringArray(["world"]))


# ------------------------------------------------------------------------------------------------ 안쪽

func _refuse(cell: Vector2i, why: StringName) -> void:
	canvas.shake_cell(cell)
	_say("core.studio.no.%s" % why)
	_sound(&"core.sfx.block_reject")
	if why == &"needs_gap" or why == &"needs_void":
		tools.hint_tab(&"land", _reduce_motion())


func _type_at(cell: Vector2i) -> StringName:
	var e: Dictionary = _doc.board.entity_at(cell)
	if not e.is_empty():
		return StringName(String(e["type"]))
	return StudioPieces.START if cell == _doc.board.get_start() else &""


func _say(key: String) -> void:
	said.emit(key, {}, PackedStringArray())


func _sound(key: StringName) -> void:
	if _ui != null:
		_ui.request_sfx(key)


func _reduce_motion() -> bool:
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))
