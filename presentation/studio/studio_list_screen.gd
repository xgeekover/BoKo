class_name StudioListScreen
extends Control
## 내 스튜디오 `studio`(STUDIO.md 3.1절 ST-1 · 6.2절 계약) — 만든 스테이지 카드 목록. 0.4.0 단계 3.
## args {studio_id, open}: open == &"editor"면 그 스테이지를 열고 곧바로 고치기 화면을 push(목록은 돌아왔을 때 만든다), 아니면 그 카드를 고른다.
## 구성: 위(← · 제목 · n / 50) · 카드 칸(첫 카드 = 새로 만들기, 고친 때가 새것부터 — 휠 · ▲▼ · 키보드로 넘김) · 아래(주 행동 하나 + 고치기 · 복사 · 지우기 · 고른 이름).
## 고르기 = 초점: 카드에 초점이 오면(누름 · 화살표) 그 카드를 고른다. **이미 고른** 카드를 누르면(두 번 누름 · Enter) 주 행동. 새로 만들기 카드는 한 번에 만든다.
## 지우기는 무엇을 지우는지 이름으로 말한다(확인 상자 · 토스트). 옛 풀이가 이제 안 통하는 스테이지는 어느 길로 열든 까닭을 말하고 고치기로 잇는다.
## 주 행동 = 완성한 것은 「해 보기」, 만드는 중은 「고치기」, 새로 만들기 카드는 「새로 만들기」. 읽을 수 없는 것은 지우기만 된다.
## 키보드: 카드 칸은 Tab 정지점 하나(고른 카드) + 화살표 · PageUp/Down · Home/End. 지운 뒤 되돌리기 = 토스트 단추 또는 Ctrl+Z(토스트가 떠 있는 동안).
## 규칙 · 저장 · 검사는 여기 없다: StudioService · GameManager · UIManager만 부른다. 실패는 아이 말 토스트로(StudioUi.fail_key).

const EDITOR_SCREEN: StringName = &"studio_editor"
const OPEN_EDITOR: StringName = &"editor"
const NOT_PICKED: String = "?"              # 아직 고른 카드가 없음(처음 — 가장 새 스테이지를 고른다)
const TOP_BUTTON := Vector2(160.0, 64.0)
const PRIMARY_SIZE := Vector2(224.0, 80.0)
const SIDE_SIZE := Vector2(144.0, 64.0)
const EDGE: int = 8                          # 카드 칸 안쪽 여백 — 초점 고리가 넘김 칸 끝에서 잘리지 않게
const PICKED_MIN_W: float = 120.0            # 고른 이름 칸이 이보다 좁으면 보이지 않는다
const BAR_ROOM: float = 32.0                 # 넘김 막대 자리(늘 비워 둔다 — 카드가 늘어도 폭이 바뀌지 않게)
## 카드 최소 폭 · 높이(논리 px): 1280×720 = 한 줄 4장 · 두 줄, 1920×1080 = 한 줄 5장
const CARD_COMPACT := Vector2(272.0, 232.0)
const CARD_REGULAR := Vector2(320.0, 284.0)
const DELETED_KEY: String = "core.ui.toast.studio_deleted"
const CHANGED_KEY: String = "core.ui.toast.studio_changed"
const COPIED_KEY: String = "core.ui.toast.studio_copied"
const DELETED_UNREADABLE_KEY: String = "core.ui.toast.studio_deleted_unreadable"
const UNDO_FAILED_KEY: String = "core.ui.toast.studio_undo_failed"
const DELETE_BODY_KEY: String = "core.dialog.studio_delete.body"             # {title} = 지울 스테이지의 이름
const DELETE_UNREADABLE_KEY: String = "core.studio.line.delete_unreadable"
const DELETE_DIALOG: Dictionary = {"title_key": "core.dialog.studio_delete.title",
		"confirm_key": "core.dialog.studio_delete.confirm", "cancel_key": "core.dialog.studio_delete.cancel",
		"confirm_icon": "editor/trash", "cancel_icon": "back"}
const CHANGED_DIALOG: Dictionary = {"title_key": "core.dialog.studio_changed.title", "body_key": "core.dialog.studio_changed.body",
		"confirm_key": "core.dialog.studio_changed.confirm", "cancel_key": "core.dialog.studio_changed.cancel",
		"confirm_icon": "editor/hand", "cancel_icon": "back"}

var _services: AppServices = null
var _ui: UIManager = null
var _open_first: bool = false                # 열자마자 고치기 화면으로
var _selected: String = NOT_PICKED
var _cards: Array[StudioCard] = []           # 화면 차례(첫 칸 = 새로 만들기)
var _refresh_queued: bool = false
var _picked_now: bool = false                # 이번 누름의 초점이 막 고름을 바꿨다(그 틀 끝에 지움)
var _down_was_selected: bool = true          # 누름이 시작될 때 이미 고른 카드였나(pressed만 오면 참)
var _undo_id: String = ""

var _margin: MarginContainer = null
var _scroll: ScrollContainer = null
var _grid: GridContainer = null
var _empty: Label = null
var _count: Label = null
var _back: Button = null
var _new: Button = null
var _play: Button = null
var _edit: Button = null
var _copy: Button = null
var _delete: Button = null
var _picked_box: VBoxContainer = null
var _picked_title: LocText = null
var _up: Button = null
var _down: Button = null
var _thumbs: StudioThumbnails = null


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	var want: String = String(args.get("studio_id", ""))
	_selected = want if not want.is_empty() else NOT_PICKED
	_open_first = StringName(String(args.get("open", ""))) == OPEN_EDITOR
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	_margin = MarginContainer.new()
	UiBuild.full_rect(_margin)
	add_child(_margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	col.name = "Column"
	_margin.add_child(col)
	col.add_child(_build_top())
	col.add_child(_build_scroll())
	col.add_child(_build_bottom())
	_thumbs = StudioThumbnails.new()
	_thumbs.setup(services)
	_thumbs.picture_ready.connect(_on_picture_ready)
	add_child(_thumbs)


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):
		return
	resized.connect(_apply_layout)
	visibility_changed.connect(_on_visibility_changed)
	_services.studio.list_changed.connect(_queue_refresh)
	_apply_layout()
	if _open_first:
		_open_editor.call_deferred(_selected)
		return
	_reload()


func _notification(what: int) -> void:
	if (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED) and not _cards.is_empty() and is_inside_tree():
		_paint_selection.call_deferred()
		if not get_tree().process_frame.is_connected(_paint_selection):          # 이 틀에는 단추 글 폭이 아직 옛 언어 값일 수 있다 → 다음 틀에 한 번 더
			get_tree().process_frame.connect(_paint_selection, CONNECT_ONE_SHOT)


## ← · Esc: 스튜디오 흐름이면 월드맵으로(T5), 다른 화면 위에 push됐으면 UIManager가 닫는다
func handle_back() -> bool:
	if _services.game.get_state() != GameState.Flow.STUDIO:
		return false
	_services.game.open_world_map()
	return true


# ------------------------------------------------------------------------------------------------ 시험 · 진단(공개 읽기)

func get_selected_id() -> String:
	return _selected


## 화면 차례의 스튜디오 id(새로 만들기 카드 제외)
func get_card_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for c: StudioCard in _cards:
		if not c.is_new_card():
			out.append(c.studio_id)
	return out


func get_card(studio_id: String) -> StudioCard:
	for c: StudioCard in _cards:
		if c.studio_id == studio_id:
			return c
	return null


func get_columns() -> int:
	return _grid.columns


func get_thumbnails() -> StudioThumbnails:
	return _thumbs


# ------------------------------------------------------------------------------------------------ 만들기

func _build_top() -> Control:
	var bar: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	bar.name = "TopBar"
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", TOP_BUTTON)
	_back.name = "Back"
	UiBuild.set_icon(_back, "back")
	_back.pressed.connect(_on_back)
	bar.add_child(_back)
	var title: Label = UiBuild.label("core.ui.studio.title", &"TitleLabel")
	title.name = "Title"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(title)
	var chip := PanelContainer.new()
	chip.name = "Count"
	chip.theme_type_variation = &"ChipPanel"
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_count = Label.new()
	_count.theme_type_variation = &"HeadingLabel"
	_count.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	chip.add_child(_count)
	bar.add_child(chip)
	return bar


func _build_scroll() -> Control:
	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.get_v_scroll_bar().theme_type_variation = &"ProgramVScrollBar"
	_scroll.get_v_scroll_bar().changed.connect(_refresh_pagers)
	_scroll.get_v_scroll_bar().value_changed.connect(_on_scrolled)
	var pad := MarginContainer.new()
	pad.name = "Pad"
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		pad.add_theme_constant_override(side, EDGE)
	_scroll.add_child(pad)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	pad.add_child(col)
	_grid = GridContainer.new()
	_grid.name = "Cards"
	_grid.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	_grid.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	col.add_child(_grid)
	_empty = UiBuild.label("core.studio.line.empty", &"MessageLabel")
	_empty.name = "Empty"
	_empty.visible = false
	col.add_child(_empty)
	return _scroll


func _build_bottom() -> Control:
	var bar: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	bar.name = "BottomBar"
	bar.custom_minimum_size.y = PRIMARY_SIZE.y
	_new = _action_button(bar, "New", "core.studio.btn.new", "editor/plus", _create)
	_play = _action_button(bar, "Play", "core.studio.btn.play", "play", _on_play)
	_edit = _action_button(bar, "Edit", "core.studio.btn.edit", "editor/hand", _on_edit)
	_copy = _action_button(bar, "Copy", "core.studio.btn.copy", "editor/copy", _on_copy)
	_delete = _action_button(bar, "Delete", "core.studio.btn.delete", "editor/trash", _on_delete)
	_picked_box = UiBuild.vbox(0)
	_picked_box.name = "Picked"
	_picked_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_picked_box.alignment = BoxContainer.ALIGNMENT_CENTER
	var head: Label = UiBuild.label("core.studio.head.selected", &"CaptionLabel")
	head.name = "Head"
	_picked_box.add_child(head)
	_picked_title = LocText.new()
	_picked_title.name = "Title"
	_picked_title.theme_type_variation = &"BodyLabel"
	_picked_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_picked_box.add_child(_picked_title)
	bar.add_child(_picked_box)
	_up = _pager("PageUp", "core.studio.btn.page_up", "editor/up", -1)
	_down = _pager("PageDown", "core.studio.btn.page_down", "editor/down", 1)
	bar.add_child(_up)
	bar.add_child(_down)
	return bar


func _action_button(bar: Control, node_name: String, key: String, icon_name: String, action: Callable) -> Button:
	var b: Button = UiBuild.button(key, &"SecondaryButton", SIDE_SIZE)
	b.name = node_name
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiBuild.set_icon(b, icon_name)
	b.pressed.connect(action)
	bar.add_child(b)
	return b


func _pager(node_name: String, key: String, icon_name: String, way: int) -> Button:
	var b := Button.new()
	b.name = node_name
	b.theme_type_variation = &"IconButton"
	b.custom_minimum_size = Vector2(UiTokens.TARGET_MIN, UiTokens.TARGET_MIN)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = key
	b.visible = false
	UiBuild.set_icon(b, icon_name)
	b.pressed.connect(_page.bind(way))
	return b


# ------------------------------------------------------------------------------------------------ 목록

## 다음 틀 앞에 한 번(신호가 여러 번 와도). 가려져 있으면 다시 보일 때
func _queue_refresh() -> void:
	if _refresh_queued or not is_inside_tree() or not is_visible_in_tree():
		return
	_refresh_queued = true
	_refresh_now.call_deferred()


func _refresh_now() -> void:
	if not _refresh_queued:                      # 그 사이 _reload가 다시 만들었다
		return
	_refresh_queued = false
	if is_inside_tree() and is_visible_in_tree():
		var owner_c: Control = get_viewport().gui_get_focus_owner()
		_rebuild()
		if owner_c == null or not is_instance_valid(owner_c) or owner_c.is_queued_for_deletion() or not owner_c.is_visible_in_tree():
			_focus_selected()


## 지금 다시 만들고 고른 카드에 초점
func _reload() -> void:
	_rebuild()
	_focus_selected()


## 카드를 다시 만든다. 고른 것이 사라졌으면 그 자리에 온 카드(다음 것, 없으면 앞 것)를 고른다
func _rebuild() -> void:
	_refresh_queued = false
	var was_at: int = _index_of(_selected)
	for c: StudioCard in _cards:
		_grid.remove_child(c)
		c.queue_free()
	_cards = []
	var entries: Array[StudioEntry] = _services.studio.list_entries()
	_add_card(StudioCard.make_new(_services.studio.is_full(), entries.is_empty()))
	for e: StudioEntry in entries:
		_add_card(StudioCard.make(e))
		_cards[-1].set_picture(_thumbs.picture_of(e))
	if _index_of(_selected) < 0:                 # 처음이거나 지워졌다
		_selected = _cards[mini(maxi(was_at, 1), _cards.size() - 1)].studio_id
	_count.text = "%d / %d" % [entries.size(), StudioService.MAX_DOCS]
	_empty.visible = entries.is_empty()
	_apply_layout()
	_show_selected()
	_thumbs.request(entries)


func _add_card(c: StudioCard) -> void:
	_cards.append(c)
	c.focus_entered.connect(_on_card_focused.bind(c))
	c.button_down.connect(_on_card_down.bind(c))
	c.pressed.connect(_on_card_pressed.bind(c))
	c.gui_input.connect(_on_card_input.bind(c))
	_grid.add_child(c)


func _on_picture_ready(studio_id: String, tex: Texture2D) -> void:
	var c: StudioCard = get_card(studio_id)
	if c != null:
		c.set_picture(tex)


func _index_of(studio_id: String) -> int:
	for i: int in range(_cards.size()):
		if _cards[i].studio_id == studio_id:
			return i
	return -1


func _selected_card() -> StudioCard:
	return _cards[maxi(0, _index_of(_selected))]


func _select(studio_id: String) -> void:
	_selected = studio_id
	_paint_selection()


func _focus_selected() -> void:
	_selected_card().grab_focus()


## 고른 카드 · Tab 정지점 · 아래 단추(주 행동 하나)
func _paint_selection() -> void:
	if _cards.is_empty() or not is_inside_tree():
		return
	var sel: StudioCard = _selected_card()
	for c: StudioCard in _cards:
		c.set_selected(c == sel)
		c.focus_mode = Control.FOCUS_ALL if c == sel else Control.FOCUS_CLICK
	var on_new: bool = sel.is_new_card()
	var readable: bool = sel.is_readable()
	var ready_: bool = readable and sel.entry.ready
	_new.visible = on_new and _cards.size() > 1            # 목록이 비었으면 큰 카드가 곧 그 단추다 — 같은 말을 두 번 보이지 않는다(D-193 검토)
	_play.visible = not on_new and (ready_ or not readable)
	_edit.visible = not on_new
	_copy.visible = not on_new
	_delete.visible = not on_new
	_play.disabled = not readable
	_edit.disabled = not on_new and not readable
	_copy.disabled = _edit.disabled
	var primary: Button = _new if on_new else (_edit if readable and not ready_ else _play)
	for b: Button in [_new, _play, _edit]:
		b.theme_type_variation = &"PrimaryButton" if b == primary else &"SecondaryButton"
		b.custom_minimum_size = PRIMARY_SIZE if b == primary else SIDE_SIZE
	_back.focus_neighbor_bottom = _back.get_path_to(sel)
	for b2: Button in [_new, _play, _edit, _copy, _delete, _up, _down]:
		b2.focus_neighbor_top = b2.get_path_to(sel)
	if readable:
		StudioUi.set_title(_picked_title, sel.entry.title_key, sel.entry.title_args)
	else:
		_picked_title.set_key("core.studio.head.unreadable")
	_copy.custom_minimum_size = SIDE_SIZE
	_delete.custom_minimum_size = SIDE_SIZE
	_fit_bottom()


# ------------------------------------------------------------------------------------------------ 배치 · 넘김

func _on_layout_mode_changed(_mode: UIManager.LayoutMode) -> void:
	_apply_layout()


func _apply_layout() -> void:
	if not is_inside_tree() or size.x <= 0.0 or _cards.is_empty():
		return
	var compact: bool = _ui != null and _ui.get_layout_mode() == UIManager.LayoutMode.COMPACT
	var m: int = UiTokens.GAP_L if compact else UiTokens.GAP_XL
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		_margin.add_theme_constant_override(side, m)
	var base: Vector2 = CARD_COMPACT if compact else CARD_REGULAR
	var room: float = size.x - 2.0 * float(m + EDGE) - BAR_ROOM
	var gap: float = float(UiTokens.GAP_M)
	_grid.columns = maxi(1, floori((room + gap) / (base.x + gap)))
	var w: float = floorf((room + gap) / float(_grid.columns) - gap)
	for c: StudioCard in _cards:
		c.set_card_size(Vector2(w, base.y))
	_paint_selection()
	if not get_tree().process_frame.is_connected(_show_selected):                # 칸 수가 바뀌면 고른 카드의 줄도 바뀐다 — 다시 놓인 뒤(다음 틀)에 넘긴다
		get_tree().process_frame.connect(_show_selected, CONNECT_ONE_SHOT)


## 고른 이름은 남는 자리에 두 줄까지(모자라면 숨김). 그래도 막대가 화면보다 넓으면(큰 글자 · 긴 번역) 보조 단추의 글을 툴팁으로 옮긴다. 주 행동과 ▲▼는 그대로
func _fit_bottom() -> void:
	if _cards.is_empty() or not is_inside_tree():
		return
	var bar: Control = _new.get_parent_control()
	var room: float = size.x - 2.0 * float(_margin.get_theme_constant(&"margin_left"))
	var side: Dictionary = {_edit: "core.studio.btn.edit", _copy: "core.studio.btn.copy", _delete: "core.studio.btn.delete"}
	_picked_box.visible = false
	for b: Variant in side.keys():
		(b as Button).text = String(side[b])
		(b as Button).tooltip_text = ""
	var left: float = room - bar.get_combined_minimum_size().x - float(UiTokens.GAP_M)
	if left >= PICKED_MIN_W and not _selected_card().is_new_card():
		var lines: int = AutoFit.wrapped_lines(_picked_title, _picked_title.text, _picked_title.get_theme_font_size(&"font_size"), left)
		(_picked_box.get_node(^"Head") as Control).visible = lines <= 1          # 이름이 두 줄이면 머리말 자리를 쓴다(막대가 높아져 카드 줄을 자르지 않게)
		_picked_box.visible = lines <= 2
	for b2: Variant in side.keys():
		if bar.get_combined_minimum_size().x > room and (b2 as Button).theme_type_variation != &"PrimaryButton":
			(b2 as Button).tooltip_text = String(side[b2])
			(b2 as Button).text = ""
			(b2 as Button).custom_minimum_size.x = float(UiTokens.TARGET_MIN)
	_margin.set_anchor(SIDE_RIGHT, 1.0, true)              # 줄이는 동안 넓어졌던 크기를 앵커로 다시 잰다


## 고른 카드의 줄이 다 보이게(줄 자리는 셈으로 — 배치를 기다리지 않는다). 첫 줄이면 맨 위까지
func _show_selected() -> void:
	if _cards.is_empty() or not is_inside_tree():
		return
	var top: float = float(maxi(0, _index_of(_selected)) / _grid.columns) * _row_height()
	var bottom: float = top + _row_height() + float(2 * EDGE - UiTokens.GAP_M)
	if top < float(_scroll.scroll_vertical):
		_scroll.scroll_vertical = floori(top)
	elif bottom > float(_scroll.scroll_vertical) + _scroll.size.y:
		_scroll.scroll_vertical = ceili(bottom - _scroll.size.y)


func _on_scrolled(_value: float) -> void:
	_refresh_pagers()


func _refresh_pagers() -> void:
	var bar: VScrollBar = _scroll.get_v_scroll_bar()
	var over: bool = bar.max_value > bar.page + 0.5
	if over != _up.visible:
		_up.visible = over
		_down.visible = over
		_fit_bottom.call_deferred()
	_up.disabled = bar.value <= bar.min_value + 0.5
	_down.disabled = bar.value >= bar.max_value - bar.page - 0.5


func _row_height() -> float:
	return _cards[0].custom_minimum_size.y + float(UiTokens.GAP_M)


func _rows_in_view() -> int:
	return maxi(1, floori((_scroll.size.y + float(UiTokens.GAP_M)) / _row_height()))


## ▲▼ — 보이는 줄 수만큼(고른 것과 초점은 그대로)
func _page(way: int) -> void:
	_scroll.scroll_vertical += way * roundi(_row_height() * float(_rows_in_view()))


# ------------------------------------------------------------------------------------------------ 카드 입력

func _on_card_focused(c: StudioCard) -> void:
	if c.studio_id != _selected:
		_picked_now = true
		_clear_picked.call_deferred()
		_select(c.studio_id)
	_show_selected()


func _clear_picked() -> void:
	_picked_now = false


func _on_card_down(c: StudioCard) -> void:
	_down_was_selected = c.studio_id == _selected and not _picked_now


## 막 고른 카드의 첫 누름은 고르기로 끝난다(아래 단추를 볼 틈) — 새로 만들기 카드는 바로 만든다
func _on_card_pressed(c: StudioCard) -> void:
	var again: bool = _down_was_selected
	_down_was_selected = true
	if c.is_new_card():
		_create()
	elif c.studio_id != _selected:
		_select(c.studio_id)
	elif again:
		_do_primary(c)


func _do_primary(c: StudioCard) -> void:
	if not c.is_readable():
		StudioUi.tell(_ui, String(StudioUi.FAIL_KEYS[&"studio_unreadable"]))
	elif c.entry.ready:
		_on_play()
	else:
		_on_edit()


func _on_card_input(event: InputEvent, c: StudioCard) -> void:
	var i: int = _cards.find(c)
	var cols: int = _grid.columns
	var to: int = i
	if event.is_action_pressed(&"ui_left", true):
		to = i - 1
	elif event.is_action_pressed(&"ui_right", true):
		to = i + 1
	elif event.is_action_pressed(&"ui_up", true):
		to = i - cols
	elif event.is_action_pressed(&"ui_down", true):
		to = i + cols
		if to >= _cards.size() and i / cols < (_cards.size() - 1) / cols:
			to = _cards.size() - 1                      # 아랫줄이 짧으면 그 줄 끝으로
	elif event.is_action_pressed(&"ui_page_up", true):
		to = maxi(i % cols, i - cols * _rows_in_view())
	elif event.is_action_pressed(&"ui_page_down", true):
		to = mini(_cards.size() - 1, i + cols * _rows_in_view())
	elif event.is_action_pressed(&"ui_home", true):
		to = 0
	elif event.is_action_pressed(&"ui_end", true):
		to = _cards.size() - 1
	else:
		return
	c.accept_event()
	if to >= 0 and to < _cards.size():
		_cards[to].grab_focus()
	elif event.is_action(&"ui_up"):
		_back.grab_focus()
	elif event.is_action(&"ui_down"):
		_primary_button().grab_focus()


func _primary_button() -> Button:
	for b: Button in [_new, _play, _edit]:
		if b.visible and b.theme_type_variation == &"PrimaryButton" and not b.disabled:
			return b
	return _delete


## 지운 뒤 되돌리기를 키보드로도(토스트는 다른 층이라 Tab이 닿지 않는다)
func _unhandled_key_input(event: InputEvent) -> void:
	if _undo_id.is_empty() or not is_visible_in_tree() or not event.is_action_pressed(&"edit_undo", false, true):
		return
	if _ui == null or not (_ui.get_toast_keys().has(DELETED_KEY) or _ui.get_toast_keys().has(DELETED_UNREADABLE_KEY)):
		return
	get_viewport().set_input_as_handled()
	var button := _ui.get_toast_node().find_child("Action", true, false) as Button if _ui.get_toast_node() != null else null
	if button != null:
		button.pressed.emit()                              # 토스트 단추와 같은 길(토스트도 닫힌다)


# ------------------------------------------------------------------------------------------------ 하는 일

func _busy() -> bool:
	return _services.game.is_transitioning() or (_ui != null and _ui.get_top_screen() != self)


func _create() -> void:
	if _busy():
		return
	var r: Result = _services.studio.create()
	if not r.ok:
		_tell(r)
		return
	_selected = _services.studio.current.studio_id
	_push_editor()


func _on_edit() -> void:
	if not _busy():
		_open_editor(_selected)


func _open_editor(studio_id: String) -> void:
	var card: StudioCard = get_card(studio_id)
	var r: Result = _services.studio.open(studio_id)
	if r.ok:
		if card != null and card.is_readable() and card.entry.ready and not _services.studio.current.is_ready():
			StudioUi.tell(_ui, CHANGED_KEY)
		_push_editor()
		return
	_tell(r)
	_reload()


func _push_editor() -> void:
	if _ui != null:
		_ui.push(EDITOR_SCREEN, {})


## 해 보기: 열 때 옛 풀이를 다시 돌려 본다(StudioService.open) — 이제 안 풀리면 '만드는 중'이 되므로 까닭을 말하고 고치기를 권한다
func _on_play() -> void:
	if _busy():
		return
	var st: StudioService = _services.studio
	var r: Result = st.open(_selected)
	if not r.ok:
		_tell(r)
		_reload()
		return
	var stage: StageDefinition = st.playable_stage(StudioService.PLAY)
	if stage == null:
		_reload()
		_ask(CHANGED_DIALOG, _on_edit)
		return
	var g: Result = _services.game.play_studio_stage(stage, st.current.title_args(), {"studio_id": st.current.studio_id, "open": &"list"})
	if not g.ok:
		_tell(g)


func _on_copy() -> void:
	if _busy():
		return
	var r: Result = _services.studio.duplicate_doc(_selected)
	if not r.ok:
		_tell(r)
		return
	_selected = String(r.value)
	_reload()
	StudioUi.tell(_ui, COPIED_KEY)                                              # 이름도 그림도 똑같다 — 방금 생긴 것이 어느 것인지 말과 움직임으로
	UiMotion.pop_in(_selected_card(), StudioUi.reduce_motion(_services))
	_selected_card().pivot_offset = _selected_card().custom_minimum_size * 0.5


func _on_delete() -> void:
	if _busy():
		return
	var e: StudioEntry = _selected_card().entry
	var dialog: Dictionary = DELETE_DIALOG.duplicate()
	dialog["body_key"] = StudioUi.titled(self, DELETE_BODY_KEY, e.title_key, e.title_args) if e.readable else DELETE_UNREADABLE_KEY
	_ask(dialog, _remove.bind(_selected))


func _ask(dialog: Dictionary, yes: Callable) -> void:
	var box: Control = _ui.open_modal(&"confirm", dialog) if _ui != null else null
	if box != null:
		box.connect(&"confirmed", yes)


func _remove(studio_id: String) -> void:
	var card: StudioCard = get_card(studio_id)
	var e: StudioEntry = card.entry if card != null else null
	var readable: bool = e != null and e.readable
	var args: Dictionary = {"title": StudioUi.title_text(self, e.title_key, e.title_args)} if readable else {}
	if _services.studio.remove(studio_id) != OK:
		StudioUi.tell(_ui, StudioUi.FAIL_DEFAULT)
		return
	_undo_id = studio_id
	_reload()
	_ui.show_action_toast(DELETED_KEY if readable else DELETED_UNREADABLE_KEY, args, "core.ui.undo", _undo.bind(_services, _ui, studio_id, weakref(self)))


## 되돌리기 — 토스트는 화면을 떠나도 떠 있으므로 화면 없이도 되살린다
static func _undo(services: AppServices, ui: UIManager, studio_id: String, screen_ref: WeakRef) -> void:
	if services.studio.undo_remove(studio_id) != OK:
		StudioUi.tell(ui, UNDO_FAILED_KEY)
		return
	var screen := screen_ref.get_ref() as StudioListScreen
	if screen != null and screen.is_inside_tree():
		screen._undo_id = ""
		screen._selected = studio_id
		screen._reload()


func _on_back() -> void:
	if not handle_back() and _ui != null:
		_ui.pop()


## 고치기 화면이 닫혀 다시 보인다: 고치던 카드를 고르고 새로 읽는다
func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		return
	if _services.studio.current != null:
		_selected = _services.studio.current.studio_id
	_reload()
	if _services.studio.has_save_failed():
		StudioUi.tell(_ui, String(StudioUi.FAIL_KEYS[&"studio_write_failed"]))


func _tell(r: Result) -> void:
	StudioUi.tell(_ui, StudioUi.fail_key(r))
