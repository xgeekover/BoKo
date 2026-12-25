extends Control
## 배움 노트 `learning_guide`(WF-13 · UI_UX_SPEC §2.1 「P6 새 화면」 — SCREENS · push, P6-LG). args {tab: StringName(blocks|learned|journal|parents|tutorial —
## 기본 blocks), stage_id: StringName(퍼즐에서 열었으면 그 스테이지, 아니면 &"")}. 닫기 = 「← 뒤로」 또는 Esc → UIManager.pop()(handle_back = false —
## UIManager 뒤로 규칙이 push 화면을 닫는다). 들어오는 길: 일시정지 「📖 배움 노트」(PAUSED 위에 push — PAUSED는 그대로) · 퍼즐 📖 · 월드맵
## (그 자리 소유자 몫 — 메모 PHASE6_NOTES_LG 변경 요청).
## 그림: ← 📖 배움 노트 머리줄 · 탭 5개(HFlow — 좁으면 두 줄) · 탭마다 넘기는 쪽(Page_<tab>).
##   🧩 블록 사전 = 본 블록만 범주별 목록(카드 360×88) + 못 본 블록 **개수만** · 상세(실물 블록 1.5배 · desc · help · 정적 예시 프로그램 · 보코 그림 · 개념 · 🔊).
##   🎓 배운 것 = 닿은 섬의 학습 목표 ✔/○(점수·퍼센트 없음) + 만나 본 생각(아이 말).  📒 탐험 일지 = 🎬 이야기 다시 보기(본 이야기만 — 지금 부를 수
##   없으면 비활성 + 안내) + 끝낸 스테이지의 긍정 과정 도장.  👪 어른 설명 = 학습 분류 6개 보호자 설명 + 함께 해 볼 질문.  🔁 튜토리얼 = 조작 안내 +
##   튜토리얼 스테이지 목록(본 것·끝낸 것만 열림) → 오른쪽 카드에서 단계 글을 차례로 다시 본다.
## 내용 계산 = LearningGuideModel(데이터에서 — 목록을 코드에 적지 않는다). **저장에 쓰지 않는다**(튜토리얼 다시 보기가 seen_tips를 지우지 않는다).
## 움직임: 보코 그림(NewBlockArt)만 — 설정 accessibility.reduce_motion이면 멈춘 한 장(바뀌면 바로 따른다). 고대비 = 테마 변형만 쓴다(직접 색 없음 —
##   ○ 고리는 테마 글자색). 키보드: Tab 차례 = ← 뒤로 → 탭 → 쪽 안 단추(목록 카드·보기·이전/다음) · 글만 있는 쪽은 넘기는 영역이 초점을 받아 ↑↓로 넘긴다.
## Compact(1280×720): 바깥 여백·탭·목록 카드를 줄인다(layout_mode_changed).
## (Core 0.3.4 BUG-0099 — P7-F) **쪽은 처음 고를 때 짓는다**(_ensure_page): 여는 틀에는 탭 단추 다섯 + 여는 탭 쪽 하나만. 전에는 다섯 쪽(벤치 저장 = 노드
##   616개 · 글 · 블록 그림)을 한 틀에 지어 그 틀이 100 ms를 넘었다(허브 위 📖). 지은 쪽은 닫을 때까지 그대로 · 블록 고르기 · 다시 보기 공개 메서드도 그 쪽을
##   먼저 짓는다. 씬 · 스크립트 읽기는 SceneManager 미리 읽기(머리 주석 ④)가 맡는다.

const TAB_ICONS: Dictionary = {&"blocks": "list", &"learned": "cap", &"journal": "flag", &"parents": "info", &"tutorial": "restart"}
const TAB_SIZE_REGULAR := Vector2(240.0, 80.0)
const TAB_SIZE_COMPACT := Vector2(200.0, 64.0)
const LIST_WIDTH_REGULAR: float = 360.0          # WF-13 목록 카드 360×88
const LIST_WIDTH_COMPACT: float = 300.0
const CARD_H_REGULAR: float = 88.0
const CARD_H_COMPACT: float = 64.0
const LIST_GAP: int = 12                          # UX-R06 이웃한 히트 영역 사이 ≥ 12(목록 카드 · 두 줄 탭)
const BACK_SIZE := Vector2(160.0, 64.0)
const WATCH_SIZE := Vector2(160.0, 64.0)
const STEP_SIZE := Vector2(200.0, 64.0)
const BLOCK_SCALE: float = 1.5                   # WF-13 실물 블록 1.5배(NewBlockCard와 같다)
const EXAMPLE_SCALE: float = 1.0
const RECORD_COLUMNS: Dictionary = {false: 3, true: 2}     # 일지 스테이지 기록 한 줄 칸 수(Compact = true)
const MARK_PX: float = 40.0
const STAMP_PX: float = 32.0
const ICON_PX: int = 40
const BLOCK_ICON_PX: int = 48
const STAMP_ICONS: Dictionary = {"used_step": "step", "fixed_after_failure": "restart", "used_hint": "hint"}
const STAMP_KEYS: Dictionary = {"used_step": "core.ui.status.stamp_used_step", "fixed_after_failure": "core.ui.status.stamp_fixed_after_failure",
		"used_hint": "core.ui.status.stamp_used_hint"}       # GAME_DESIGN §7.2 ④ 문장(긍정 도장 — LearningGuideModel.STAMPS 값)
const CONTROLS_ID: StringName = &"controls"
const CONTROLS_KEY: String = "core.ui.hub.controls"     # 탐험 조작 안내(허브 카드와 같은 문장 — WF-04)
## (P8-K) 허브 카드의 나머지 두 줄(달리기 · 길 안내) — 첫 방문 카드를 닫은 뒤 다시 볼 곳은 여기뿐이라 차례로 넘겨 본다
const CONTROLS_KEYS: Array[String] = [CONTROLS_KEY, "core.ui.status.controls_run", "core.ui.hub.controls_guide"]


## 넘기는 영역(쪽·목록 공통). ① **높이 맞춤**: 바깥 영역(쪽 더미 Pages) 아래 끝까지의 높이 안에서, 맨 위(넘기기 0)에서 **걸쳐 잘리는 누를 것이 없도록** 아래 끝을 그 단추
##   위쪽까지 줄인다(SHRINK_BEGIN + 최소 높이). 잘린 반쪽 단추는 히트 영역 < 64가 된다(UX-A01 보이는 사각형 규칙 — CR-F4) — 잘린 것은 통째로 넘겨
##   보는 쪽으로 보낸다(clipped_away 규칙: 넘길 수 있는 영역이라 통과). 내용·부모 크기·보이기가 바뀌면 다시 맞춘다.
## ② (keys = true) 글만 있는 쪽: 초점을 받아 ↑↓·PageUp/PageDown으로 넘긴다(끝에 닿으면 넘기지 않고 보통 초점 이동). 누를 것이 아니다(ui_check — ScrollContainer).
##   (P6-F1 BUG-0077) 초점을 받으면 포커스 링을 그린다(draw_focus_border — UX-H13 focus_ring이 초점 받는 넘김 영역도 센다)
class PageScroll:
	extends ScrollContainer
	const STEP: float = 64.0
	var _queued: bool = false

	func _init(keys: bool) -> void:
		focus_mode = Control.FOCUS_ALL if keys else Control.FOCUS_NONE
		draw_focus_border = keys          # (P6-F1 BUG-0077 — R-β RB-04) Tab 정지점이면 포커스 링(테마 ScrollContainer focus — 엔진 기본은 안 그림)
		follow_focus = true
		horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		visibility_changed.connect(queue_fit)

	## 안 내용(첫 자식)을 붙인 뒤 부른다
	func watch() -> void:
		var area: Control = _area()
		if area != null and not area.resized.is_connected(queue_fit):
			area.resized.connect(queue_fit)
		var content: Control = _content()
		if content != null and not content.resized.is_connected(queue_fit):
			content.resized.connect(queue_fit)
		queue_fit()

	func queue_fit() -> void:
		if not _queued:
			_queued = true
			fit.call_deferred()

	## 높이 맞춤(위 ①) — 지금 배치로 바로 잰다(시험·진단)
	func fit() -> void:
		_queued = false
		var area: Control = _area()
		var content: Control = _content()
		if area == null or content == null or not is_visible_in_tree():
			return
		var limit: float = maxf(area.get_global_rect().end.y - get_global_rect().position.y, 0.0)
		if content.size.y > limit + 0.5:
			var top0: float = content.get_global_rect().position.y
			var buttons: Array[Control] = []
			for n: Node in content.find_children("*", "BaseButton", true, false):
				if (n as Control).is_visible_in_tree():
					buttons.append(n as Control)
			var moved: bool = true
			while moved:
				moved = false
				for b: Control in buttons:
					var r: Rect2 = b.get_global_rect()
					var top: float = r.position.y - top0
					if top < limit - 0.5 and top + r.size.y > limit + 0.5:
						limit = maxf(top, 0.0)
						moved = true
		if absf(custom_minimum_size.y - limit) > 0.5:
			custom_minimum_size.y = limit

	## 쓸 수 있는 높이를 정하는 바깥 영역 = 가장 가까운 컨테이너 아닌 조상(쪽 더미 Pages — 크기를 VBox가 정한다). 바로 위 컨테이너(쪽 뿌리 HBox)는
	## 이 영역의 최소 높이로 커지므로 기준으로 쓰지 않는다(맞춘 높이가 다시 기준을 키우는 되먹임)
	func _area() -> Control:
		var n: Node = get_parent()
		while n != null and n is Container:
			n = n.get_parent()
		return n as Control

	func _content() -> Control:
		for c: Node in get_children():
			if c is Control and not (c is ScrollBar):
				return c as Control
		return null

	func _gui_input(event: InputEvent) -> void:
		if not has_focus():
			return                       # 안쪽 단추에서 올라온 키(↑↓ = 그 단추의 초점 이동)는 건드리지 않는다
		var d: float = 0.0
		if event.is_action_pressed(&"ui_down", true):
			d = STEP
		elif event.is_action_pressed(&"ui_up", true):
			d = -STEP
		elif event.is_action_pressed(&"ui_page_down", true):
			d = size.y * 0.8
		elif event.is_action_pressed(&"ui_page_up", true):
			d = -size.y * 0.8
		if d == 0.0:
			return
		var bar: VScrollBar = get_v_scroll_bar()
		var room: float = bar.max_value - bar.page
		var to: float = clampf(float(scroll_vertical) + d, 0.0, maxf(room, 0.0))
		if int(to) != scroll_vertical:
			scroll_vertical = int(to)
			accept_event()


## (그림 다듬기 — D-193) 블록 상세 열: 위에서 아래로 쌓되, 자리가 넓으면 보코 그림(side)을 오른쪽 위에 세우고 글은 그 왼쪽부터 채운다(전에는 작은 그림이 맨 아래 혼자
## 있고 오른쪽이 비었다). 좁으면(큰 글자 · 작은 화면) 전처럼 차례대로. 줄바꿈 글의 높이는 폭을 받은 뒤 정해져 엔진이 다시 부른다(VBoxContainer와 같은 길)
class DetailColumn:
	extends Container
	const TEXT_MIN: float = 380.0
	var side: Control = null

	func _notification(what: int) -> void:
		if what == NOTIFICATION_SORT_CHILDREN:
			_arrange(size.x, true)
		elif what == NOTIFICATION_RESIZED:
			update_minimum_size()

	func _get_minimum_size() -> Vector2:
		var w: float = 0.0
		for c: Node in get_children():
			var k := c as Control
			if k != null and k.visible:
				w = maxf(w, k.get_combined_minimum_size().x)
		return Vector2(w, _arrange(maxf(size.x, w), false))

	## 자리를 정하고(place) 전체 높이를 돌려준다
	func _arrange(w: float, place: bool) -> float:
		var art: Vector2 = side.get_combined_minimum_size() if side != null and side.visible else Vector2.ZERO
		var beside: bool = art.x > 0.0 and w - art.x - float(UiTokens.GAP_L) >= TEXT_MIN
		var y: float = 0.0
		for c: Node in get_children():
			var k := c as Control
			if k == null or not k.visible or (beside and k == side):
				continue
			var need: Vector2 = k.get_combined_minimum_size()
			var room: float = w
			if beside and y < art.y + float(UiTokens.GAP_M):
				if need.x > w - art.x - float(UiTokens.GAP_L):
					y = art.y + float(UiTokens.GAP_M)              # 그림 옆에 안 들어가는 넓은 블록 = 그림 아래부터
				else:
					room = w - art.x - float(UiTokens.GAP_L)
			if place:
				var fill: bool = k.size_flags_horizontal & Control.SIZE_FILL != 0
				fit_child_in_rect(k, Rect2(0.0, y, room if fill else need.x, need.y))
			y += need.y + float(UiTokens.GAP_M)
		y -= float(UiTokens.GAP_M)
		if beside:
			if place:
				fit_child_in_rect(side, Rect2(w - art.x, 0.0, art.x, art.y))
			y = maxf(y, art.y)
		return maxf(0.0, y)


## ○(아직) — 테마 글자색 고리(고대비에서도 테마 색을 따른다)
class Ring:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED:
			queue_redraw()

	func _draw() -> void:
		var r: float = minf(size.x, size.y) * 0.5 - 4.0
		draw_arc(size * 0.5, maxf(r, 1.0), 0.0, TAU, 40, get_theme_color(&"font_color", &"Label"), 4.0, true)


var _services: AppServices = null
var _ui: UIManager = null
var _tab: StringName = LearningGuideModel.DEFAULT_TAB
var _stage_id: StringName = &""
var _margin: MarginContainer = null
var _back: Button = null
var _tab_row: HFlowContainer = null
var _tabs: Dictionary = {}               # tab → Button
var _pages: Dictionary = {}              # tab → Control(Page_<tab>) — (BUG-0099) 처음 고를 때 짓는다(지은 쪽만 있다)
var _stack: Control = null               # 쪽 더미(Pages)
var _layout: UIManager.LayoutMode = UIManager.LayoutMode.REGULAR   # 마지막으로 맞춘 배치(나중에 지은 쪽에도 같은 크기)
var _lists: Array[ScrollContainer] = []  # 목록 열(블록·튜토리얼) — Compact 폭
var _cards: Array[Button] = []           # 목록 카드(블록·튜토리얼) — Compact 높이
var _block_buttons: Dictionary = {}      # block_id → Button
var _selected_block: StringName = &""
var _detail: DetailColumn = null
var _records: Array[GridContainer] = []  # 일지의 스테이지 기록 칸(배치마다 열 수)
var _art: NewBlockArt = null
var _story_buttons: Array[Button] = []
var _tutorial_buttons: Dictionary = {}   # CONTROLS_ID 또는 stage_id → Button
var _tutorials: Dictionary = {}          # stage_id → LearningGuideModel.tutorial_stages() 원소
var _replay_id: StringName = &""
var _replay_steps: PackedStringArray = PackedStringArray()
var _replay_index: int = 0
var _replay_title: Label = null
var _replay_text: Label = null
var _replay_count: Label = null
var _prev: Button = null
var _next: Button = null


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_tab = LearningGuideModel.normalize_tab(args.get("tab", LearningGuideModel.DEFAULT_TAB))
	_stage_id = StringName(String(args.get("stage_id", "")))
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	_margin = MarginContainer.new()
	_margin.name = "Margin"
	UiBuild.full_rect(_margin)
	add_child(_margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	col.name = "Column"
	_margin.add_child(col)
	var header: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	header.name = "Header"
	col.add_child(header)
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", BACK_SIZE)
	_back.name = "Back"
	UiBuild.set_icon(_back, "back", ICON_PX)
	_back.pressed.connect(_on_back)
	header.add_child(_back)
	header.add_child(RoundBadge.with_icon(_texture("guide"), 56.0, &"sunny", &"line_yellow", 0.66))
	var title: Label = UiBuild.label("core.ui.guide.title", &"TitleLabel")
	title.name = "Title"
	header.add_child(title)
	_tab_row = HFlowContainer.new()
	_tab_row.name = "Tabs"
	_tab_row.add_theme_constant_override("h_separation", UiTokens.GAP_M)
	_tab_row.add_theme_constant_override("v_separation", LIST_GAP)
	col.add_child(_tab_row)
	_stack = Control.new()
	_stack.name = "Pages"
	_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_stack)
	for t: StringName in LearningGuideModel.TABS:
		_add_tab(t)                                  # (BUG-0099) 탭 단추만 — 쪽은 처음 고를 때 짓는다(_ensure_page)
	if services != null and services.events != null:
		services.events.settings_changed.connect(_on_settings_changed)
	_apply_layout(UIManager.LayoutMode.REGULAR)
	_select_tab(_tab)


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	(_tabs[_tab] as Button).grab_focus()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	if ui != null:
		ui.layout_mode_changed.connect(_apply_layout)
		_apply_layout(ui.get_layout_mode())


## Esc(UIManager 뒤로 규칙) — 이 화면은 따로 처리하지 않는다 → UIManager가 pop(push 화면 닫기)
func handle_back() -> bool:
	return false


# ------------------------------------------------------------------------------------------------ 공개(시험·순회)
func select_tab(tab: StringName) -> void:
	_select_tab(LearningGuideModel.normalize_tab(tab))


func get_tab() -> StringName:
	return _tab


func get_tab_ids() -> Array[StringName]:
	return LearningGuideModel.TABS.duplicate()


func get_stage_id() -> StringName:
	return _stage_id


func select_block(block_id: StringName) -> void:
	_ensure_page(&"blocks")
	_select_block(block_id)


func get_selected_block() -> StringName:
	return _selected_block


func open_replay(id: StringName) -> void:
	_ensure_page(&"tutorial")
	_open_replay(id)


func get_replay() -> Dictionary:
	return {"id": _replay_id, "steps": _replay_steps.duplicate(), "index": _replay_index}


func replay_step(delta: int) -> void:
	_ensure_page(&"tutorial")
	_step_replay(delta)


## 노드 이름(점·콜론 등 이름에 못 쓰는 글자는 _로 — 스테이지·목표 id에 점이 있다)
static func node_name_for(prefix: String, id: String) -> String:
	return (prefix + id).validate_node_name()


# ------------------------------------------------------------------------------------------------ 탭
func _add_tab(tab: StringName) -> void:
	var b: Button = UiBuild.button("core.ui.guide.tab." + String(tab), &"SecondaryButton", TAB_SIZE_REGULAR)
	b.name = "Tab_" + String(tab)
	UiBuild.set_icon(b, String(TAB_ICONS.get(tab, "")), ICON_PX)
	b.pressed.connect(_select_tab.bind(tab))
	_tab_row.add_child(b)
	_tabs[tab] = b


## (BUG-0099) 그 탭의 쪽(Page_<tab>)을 처음 쓸 때 짓는다 — 연 틀에는 여는 탭 하나만(예전: 다섯 쪽 · 노드 616개를 한 틀에). 지은 쪽은 화면을 닫을
## 때까지 그대로(다시 고르면 그 쪽을 보인다). 공개 메서드(블록 고르기 · 다시 보기)도 그 쪽을 먼저 짓는다
func _ensure_page(tab: StringName) -> Control:
	if _pages.has(tab):
		return _pages[tab] as Control
	var page: Control = null
	match tab:
		&"blocks":
			page = _build_blocks()
		&"learned":
			page = _build_learned()
		&"journal":
			page = _build_journal()
		&"parents":
			page = _build_parents()
		&"tutorial":
			page = _build_tutorial()
	if page == null:
		return null
	page.name = "Page_" + String(tab)
	UiBuild.full_rect(page)
	page.visible = false
	_stack.add_child(page)
	_pages[tab] = page
	for sc: Node in page.find_children("*", "ScrollContainer", true, false):
		if sc is PageScroll:
			(sc as PageScroll).watch()
	_apply_layout(_layout)                       # 새 목록 열 · 카드에도 지금 배치 크기
	return page


func _select_tab(tab: StringName) -> void:
	if not _tabs.has(tab) or _ensure_page(tab) == null:
		return
	_tab = tab
	for t: Variant in _pages.keys():
		(_pages[t] as Control).visible = t == tab
	for b: Variant in _tabs.keys():
		(_tabs[b] as Button).theme_type_variation = &"SelectedButton" if b == tab else &"SecondaryButton"


func _apply_layout(mode: UIManager.LayoutMode) -> void:
	_layout = mode
	var compact: bool = mode == UIManager.LayoutMode.COMPACT
	var m: int = UiTokens.GAP_L if compact else UiTokens.GAP_XL
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		_margin.add_theme_constant_override(side, m)
	for t: Variant in _tabs.keys():
		(_tabs[t] as Button).custom_minimum_size = TAB_SIZE_COMPACT if compact else TAB_SIZE_REGULAR
	var w: float = LIST_WIDTH_COMPACT if compact else LIST_WIDTH_REGULAR
	for s: ScrollContainer in _lists:
		s.custom_minimum_size.x = w + float(UiTokens.GAP_M)      # 세로 막대 자리
	for c: Button in _cards:
		c.custom_minimum_size = Vector2(w, CARD_H_COMPACT if compact else CARD_H_REGULAR)
	for g: GridContainer in _records:
		g.columns = RECORD_COLUMNS[compact]


# ------------------------------------------------------------------------------------------------ 🧩 블록 사전
func _build_blocks() -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	var list_scroll: ScrollContainer = _list_scroll("BlockList")
	row.add_child(list_scroll)
	var list: VBoxContainer = list_scroll.get_child(0) as VBoxContainer
	var groups: Array[Dictionary] = LearningGuideModel.seen_block_groups(_services)
	var first: StringName = &""
	for g: Dictionary in groups:
		var cat: StringName = g["category"]
		var head: Label = UiBuild.label("core.editor.category." + String(cat), &"CaptionLabel")
		head.name = "Cat_" + String(cat)
		list.add_child(head)
		for def: BlockDefinition in (g["blocks"] as Array[BlockDefinition]):
			var b: Button = _card_button(node_name_for("Block_", String(def.block_id)), def.name_key)
			_set_texture_icon(b, def.icon, BLOCK_ICON_PX)
			b.pressed.connect(_select_block.bind(def.block_id))
			list.add_child(b)
			_block_buttons[def.block_id] = b
			if first == &"":
				first = def.block_id
	if groups.is_empty():
		var none: Label = UiBuild.wrap_label("core.ui.status.guide_no_blocks", &"BodyLabel")
		none.name = "NoBlocks"
		list.add_child(none)
	var unseen: int = LearningGuideModel.unseen_count(_services)
	if unseen > 0:
		var more: LocText = UiBuild.loc_text("core.ui.status.guide_unseen", {"n": unseen}, &"CaptionLabel")
		more.name = "Unseen"
		more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list.add_child(more)
	var detail_scroll := PageScroll.new(true)
	detail_scroll.name = "BlockDetail"
	detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(detail_scroll)
	var detail_card := PanelContainer.new()
	detail_card.theme_type_variation = &"SlimPanel"
	detail_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.add_child(detail_card)
	_detail = DetailColumn.new()
	_detail.name = "Detail"
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_card.add_child(_detail)
	if first != &"":
		_select_block(first)
	return row


func _select_block(block_id: StringName) -> void:
	if not _block_buttons.has(block_id) or _services == null or _services.blocks == null:
		return
	_selected_block = block_id
	for id: Variant in _block_buttons.keys():
		(_block_buttons[id] as Button).theme_type_variation = &"SelectedButton" if id == block_id else &"SecondaryButton"
	for c: Node in _detail.get_children():
		_detail.remove_child(c)
		c.queue_free()
	_art = null
	_detail.side = null
	var def: BlockDefinition = _services.blocks.get_block(block_id)
	if def == null:
		return
	_detail.add_child(_block_picture("Preview", LearningGuideModel.leaf_node(def), BLOCK_SCALE))
	var name_label: Label = UiBuild.label(def.name_key, &"HeadingLabel")
	name_label.name = "BlockName"
	_detail.add_child(name_label)
	var desc: Label = UiBuild.wrap_label(def.description_key, &"BodyLabel")
	desc.name = "BlockDesc"
	_detail.add_child(desc)
	var speak_sources: Array[Control] = [name_label, desc]
	if not def.help_key.is_empty() and tr(def.help_key) != tr(def.description_key):   # (BUG-0068) 설명과 같은 문장이면 「더 알아보기」를 두지 않는다(두 번 보이고 🔊가 두 번 읽음)
		_detail.add_child(_section_title("MoreTitle", "core.ui.guide.more.title"))
		var help: Label = UiBuild.wrap_label(def.help_key, &"BodyLabel")
		help.name = "BlockHelp"
		_detail.add_child(help)
		speak_sources.append(help)
	var example: ProgramNode = LearningGuideModel.example_program(_services, def)
	if example != null:
		_detail.add_child(_section_title("ExampleTitle", "core.ui.guide.example.title"))
		_detail.add_child(_block_picture("Example", example, EXAMPLE_SCALE))
	_art = NewBlockArt.new()
	_art.name = "Art"
	_art.set_reduce_motion(_reduce_motion())
	_art.setup(def.block_id, def.category)
	_art.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_detail.side = _art
	_detail.add_child(_art)
	var known: PackedStringArray = LearningGuideModel.categories(_services)
	var ideas := HFlowContainer.new()
	ideas.name = "Concepts"
	ideas.add_theme_constant_override("h_separation", UiTokens.GAP_M)
	ideas.add_child(UiBuild.label("core.ui.guide.concept.title", &"CaptionLabel"))
	var shown: int = 0
	for c: StringName in def.concepts:
		if not known.has(String(c)):
			continue
		var tag: Label = UiBuild.label("core.learn.%s.title" % String(c), &"BodyLabel")
		tag.name = "Concept_" + String(c)
		ideas.add_child(tag)
		shown += 1
	if shown > 0:
		_detail.add_child(ideas)
	else:
		ideas.free()
	var speak: SpeakButton = SpeakButton.create(_services, speak_sources)
	speak.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_detail.add_child(speak)


## 실물 블록 그림(BlockView — 입력 없음, NewBlockCard와 같은 길). 그림 안 조각은 누를 수 없게(초점·마우스 끔)
func _block_picture(node_name: String, node: ProgramNode, scale_k: float) -> Control:
	var ctx := BlockView.Ctx.new()
	ctx.registry = _services.blocks
	ctx.m = BlockView.Metrics.of(false)
	ctx.interactive = false
	var v: BlockView = BlockView.create(node, ctx)
	v.scale = Vector2(scale_k, scale_k)
	_mute(v)
	var holder := Control.new()                  # 확대한 그림의 자리(컨테이너는 scale을 모른다)
	holder.name = node_name
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(v)
	var fit := func() -> void: holder.custom_minimum_size = v.get_combined_minimum_size() * scale_k   # 글꼴 · 언어가 닿으면 블록이 넓어진다
	fit.call()
	v.minimum_size_changed.connect(fit)
	holder.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return holder


static func _mute(n: Node) -> void:
	if n is Control:
		(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		(n as Control).focus_mode = Control.FOCUS_NONE
	for c: Node in n.get_children():
		_mute(c)


# ------------------------------------------------------------------------------------------------ 🎓 배운 것
func _build_learned() -> Control:
	var row: HBoxContainer = UiBuild.hbox(0)
	var v: VBoxContainer = _page_column(row, "Learned")
	var worlds: Array[Dictionary] = LearningGuideModel.learned_worlds(_services)
	if worlds.is_empty():
		v.add_child(_line("LearnedNone", "core.ui.status.guide_learned_none"))
	for w: Dictionary in worlds:
		var box: VBoxContainer = _box_in(v)
		var head: Label = UiBuild.label(String(w["name_key"]), &"HeadingLabel")
		head.name = node_name_for("World_", String(w["world_id"]))
		box.add_child(head)
		for o: Dictionary in (w["objectives"] as Array[Dictionary]):
			box.add_child(_objective_row(o))
	if LearningGuideModel.unreached_world_count(_services) > 0:
		v.add_child(_line("MoreIslands", "core.ui.status.guide_more_islands"))
	var met: PackedStringArray = LearningGuideModel.met_categories(_services)
	if not met.is_empty():
		v.add_child(_section_title("IdeasTitle", "core.ui.guide.concepts.title", &"HeadingLabel"))
		for c: String in met:
			var card := PanelContainer.new()
			card.name = "Idea_" + c
			card.theme_type_variation = &"SlimPanel"
			var cv: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
			card.add_child(cv)
			cv.add_child(UiBuild.label("core.learn.%s.title" % c, &"HeadingLabel"))
			var kid: Label = UiBuild.wrap_label("core.learn.%s.kid" % c, &"BodyLabel")
			kid.name = "Kid"
			cv.add_child(kid)
			v.add_child(card)
	return row


func _objective_row(o: Dictionary) -> Control:
	var done: bool = bool(o["done"])
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = node_name_for("Obj_", String(o["objective_id"]))
	var mark: Control = null
	if done:
		mark = _icon("check", MARK_PX)
	else:
		mark = Ring.new()
	mark.name = "Mark"
	mark.custom_minimum_size = Vector2(MARK_PX, MARK_PX)
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(mark)
	var word: Label = UiBuild.label("core.ui.guide.done" if done else "core.ui.guide.not_yet", &"CaptionLabel")
	word.name = "State"
	word.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(word)
	var text: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var t: Label = UiBuild.wrap_label(String(o["title_key"]), &"BodyLabel")
	t.name = "ObjTitle"
	text.add_child(t)
	if not String(o["description_key"]).is_empty():
		var d: Label = UiBuild.wrap_label(String(o["description_key"]), &"CaptionLabel")
		d.name = "ObjDesc"
		text.add_child(d)
	return row


# ------------------------------------------------------------------------------------------------ 📒 탐험 일지
func _build_journal() -> Control:
	var row: HBoxContainer = UiBuild.hbox(0)
	var page: VBoxContainer = _page_column(row, "Journal")
	var v: VBoxContainer = _box_in(page)
	var head: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	head.name = "StoriesHead"
	head.add_child(_icon("story", MARK_PX))
	head.add_child(UiBuild.label("core.ui.guide.stories.title", &"HeadingLabel"))
	v.add_child(head)
	var stories: Array[Dictionary] = LearningGuideModel.story_entries(_services)
	if stories.is_empty():
		v.add_child(_line("NoStory", "core.ui.status.guide_no_story"))
	var hint: String = ""
	for e: Dictionary in stories:
		var line: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
		line.name = node_name_for("Story_%s_" % String(e["world_id"]), String(e["kind"]))
		var w: Label = UiBuild.wrap_label(String(e["name_key"]), &"BodyLabel")
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(w)
		var kind: Label = UiBuild.label(String(e["label_key"]), &"CaptionLabel")
		kind.name = "Kind"
		line.add_child(kind)
		var b: Button = UiBuild.button("core.ui.guide.watch", &"SecondaryButton", WATCH_SIZE)
		b.name = "Watch"
		UiBuild.set_icon(b, "play", ICON_PX)
		var method: String = String(e["method"])
		if not LearningGuideModel.story_available(_services, method, _stage_id != &""):
			b.disabled = true
			b.tooltip_text = LearningGuideModel.story_hint_key(method)
			hint = b.tooltip_text
		b.pressed.connect(_on_watch.bind(method, StringName(e["world_id"])))
		line.add_child(b)
		_story_buttons.append(b)
		v.add_child(line)
	if not hint.is_empty():
		v.add_child(_line("StoryHint", hint))
	v = _box_in(page)
	v.add_child(_section_title("RecordsTitle", "core.ui.guide.records.title", &"HeadingLabel"))
	var worlds: Array[Dictionary] = LearningGuideModel.journal_worlds(_services)
	if worlds.is_empty():
		v.add_child(_line("NoJournal", "core.ui.status.guide_no_journal"))
	for jw: Dictionary in worlds:
		var wl: Label = UiBuild.label(String(jw["name_key"]), &"BodyLabel")
		wl.name = node_name_for("JournalWorld_", String(jw["world_id"]))
		v.add_child(wl)
		var grid := GridContainer.new()
		grid.name = node_name_for("Records_", String(jw["world_id"]))
		grid.add_theme_constant_override("h_separation", UiTokens.GAP_M)
		grid.add_theme_constant_override("v_separation", UiTokens.GAP_M)
		grid.columns = RECORD_COLUMNS[_layout == UIManager.LayoutMode.COMPACT]
		v.add_child(grid)
		_records.append(grid)
		for st: Dictionary in (jw["stages"] as Array[Dictionary]):
			grid.add_child(_stage_record(st))
	return row


func _stage_record(st: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.name = node_name_for("Stage_", String(st["stage_id"]))
	card.theme_type_variation = &"InsetPanel"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cv: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	card.add_child(cv)
	var t: Label = UiBuild.wrap_label(String(st["title_key"]), &"ChipLabel")
	t.name = "StageTitle"
	cv.add_child(t)
	var stamps: PackedStringArray = st["stamps"]
	var flow: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	flow.name = "Stamps"
	cv.add_child(flow)
	for s: String in stamps:
		var one: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
		one.name = "Stamp_" + s
		one.add_child(_icon(String(STAMP_ICONS.get(s, "star")), STAMP_PX))
		var word: Label = UiBuild.wrap_label(String(STAMP_KEYS.get(s, "")), &"CaptionLabel")
		word.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		one.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		one.add_child(word)
		flow.add_child(one)
	if stamps.is_empty():
		var done: Label = UiBuild.label("core.ui.status.guide_stage_done", &"CaptionLabel")
		done.name = "Done"
		flow.add_child(done)
	return card


## 🎬 보기 — WF-03과 같은 요청(그 섬 허브로 가서 재생 · 진행 변화 없음 — GameManager 몫). 거부되면(전환 중 등) 단추 상태만 다시 판정
func _on_watch(method: String, world_id: StringName) -> void:
	if _services == null or _services.game == null or not _services.game.has_method(method):
		return
	var r: Variant = _services.game.call(method, world_id)
	if r is Result and not (r as Result).ok:
		_refresh_story_buttons()


func _refresh_story_buttons() -> void:
	var stories: Array[Dictionary] = LearningGuideModel.story_entries(_services)
	for i: int in range(mini(stories.size(), _story_buttons.size())):
		var method: String = String(stories[i]["method"])
		_story_buttons[i].disabled = not LearningGuideModel.story_available(_services, method, _stage_id != &"")


# ------------------------------------------------------------------------------------------------ 👪 어른 설명
func _build_parents() -> Control:
	var row: HBoxContainer = UiBuild.hbox(0)
	var v: VBoxContainer = _page_column(row, "Parents")
	var intro: Label = UiBuild.wrap_label("core.parent.guide.intro", &"BodyLabel")
	intro.name = "Intro"
	v.add_child(intro)
	var met: PackedStringArray = LearningGuideModel.met_categories(_services)
	for c: String in LearningGuideModel.categories(_services):
		var card := PanelContainer.new()
		card.name = "Concept_" + c
		card.theme_type_variation = &"SlimPanel"
		var cv: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
		card.add_child(cv)
		cv.add_child(UiBuild.label("core.learn.%s.title" % c, &"HeadingLabel"))
		var state: Label = UiBuild.wrap_label("core.parent.guide.met" if met.has(c) else "core.parent.guide.not_met", &"CaptionLabel")
		state.name = "State"
		cv.add_child(state)
		var p: Label = UiBuild.wrap_label("core.learn.%s.parent" % c, &"BodyLabel")
		p.name = "Parent"
		cv.add_child(p)
		var q := LocText.new()
		q.name = "Question"
		q.theme_type_variation = &"BodyLabel"
		q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		q.set_key("core.parent.guide.ask", {"question": "core.learn.%s.question" % c}, PackedStringArray(["question"]))
		cv.add_child(q)
		v.add_child(card)
	return row


# ------------------------------------------------------------------------------------------------ 🔁 튜토리얼
func _build_tutorial() -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	var list_scroll: ScrollContainer = _list_scroll("TutorialList")
	row.add_child(list_scroll)
	var list: VBoxContainer = list_scroll.get_child(0) as VBoxContainer
	list.add_child(_section_title("TutorialsTitle", "core.ui.guide.tutorials.title"))
	var controls: Button = _card_button("Tut_controls", "core.ui.guide.controls")
	UiBuild.set_icon(controls, "game", ICON_PX)
	controls.pressed.connect(_open_replay.bind(CONTROLS_ID))
	list.add_child(controls)
	_tutorial_buttons[CONTROLS_ID] = controls
	var locked: int = 0
	for t: Dictionary in LearningGuideModel.tutorial_stages(_services):
		var sid: StringName = t["stage_id"]
		var b: Button = _card_button(node_name_for("Tut_", String(sid)), String(t["title_key"]))
		if bool(t["open"]):
			UiBuild.set_icon(b, "tip", ICON_PX)
			b.pressed.connect(_open_replay.bind(sid))
		else:
			UiBuild.set_icon(b, "lock", ICON_PX)
			b.disabled = true
			locked += 1
		list.add_child(b)
		_tutorial_buttons[sid] = b
		_tutorials[sid] = t
	if locked > 0:
		list.add_child(_line("TutorialLocked", "core.ui.status.guide_tutorial_locked"))
	var card := PanelContainer.new()
	card.name = "Replay"
	card.theme_type_variation = &"SlimPanel"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(card)
	var beside: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	card.add_child(beside)
	var face: RoundBadge = RoundBadge.with_icon(_texture("tip"), 96.0, &"sunny", &"line_yellow", 0.62)
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	beside.add_child(face)
	var cv: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	beside.add_child(cv)
	_replay_title = UiBuild.label("", &"HeadingLabel")
	_replay_title.name = "ReplayTitle"
	cv.add_child(_replay_title)
	_replay_text = UiBuild.wrap_label("core.ui.status.guide_pick_tutorial", &"BodyLabel")
	_replay_text.name = "ReplayText"
	cv.add_child(_replay_text)
	_replay_count = UiBuild.label("", &"CaptionLabel")
	_replay_count.name = "ReplayCount"
	_replay_count.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	cv.add_child(_replay_count)
	var nav: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	nav.name = "ReplayNav"
	cv.add_child(nav)
	_prev = UiBuild.button("core.ui.guide.prev", &"SecondaryButton", STEP_SIZE)
	_prev.name = "Prev"
	UiBuild.set_icon(_prev, "prev", ICON_PX)
	_prev.pressed.connect(_step_replay.bind(-1))
	nav.add_child(_prev)
	_next = UiBuild.button("core.ui.next", &"SecondaryButton", STEP_SIZE)
	_next.name = "Next"
	UiBuild.set_icon(_next, "next", ICON_PX)
	_next.pressed.connect(_step_replay.bind(1))
	nav.add_child(_next)
	_show_replay()
	return row


## 다시 보기(WF-13 「코치 마크 다시 보기」 — REQ-PROG-021): 단계 글을 오른쪽 카드에서 차례로. 저장(seen_tips)은 건드리지 않는다
func _open_replay(id: StringName) -> void:
	if id == CONTROLS_ID:
		_replay_steps = PackedStringArray(CONTROLS_KEYS)
		_replay_title.text = "core.ui.guide.controls"
	elif _tutorials.has(id) and bool((_tutorials[id] as Dictionary)["open"]):
		_replay_steps = ((_tutorials[id] as Dictionary)["steps"] as PackedStringArray).duplicate()
		_replay_title.text = String((_tutorials[id] as Dictionary)["title_key"])
	else:
		return
	_replay_id = id
	_replay_index = 0
	for k: Variant in _tutorial_buttons.keys():
		var b: Button = _tutorial_buttons[k]
		if not b.disabled:
			b.theme_type_variation = &"SelectedButton" if k == id else &"SecondaryButton"
	_show_replay()


func _step_replay(delta: int) -> void:
	if _replay_steps.is_empty():
		return
	_replay_index = clampi(_replay_index + delta, 0, _replay_steps.size() - 1)
	_show_replay()


func _show_replay() -> void:
	var open: bool = not _replay_steps.is_empty()
	_replay_title.visible = open
	_replay_text.text = _replay_steps[_replay_index] if open else "core.ui.status.guide_pick_tutorial"
	_replay_count.visible = open and _replay_steps.size() > 1
	_replay_count.text = "%d / %d" % [_replay_index + 1, _replay_steps.size()]
	_prev.visible = open and _replay_steps.size() > 1
	_next.visible = _prev.visible
	_prev.disabled = _replay_index <= 0
	_next.disabled = _replay_index >= _replay_steps.size() - 1


# ------------------------------------------------------------------------------------------------ 공통 조각
## 목록 열(블록·튜토리얼) — 초점은 안의 카드가 받는다(follow_focus로 넘어간다)
func _list_scroll(node_name: String) -> ScrollContainer:
	var s := PageScroll.new(false)
	s.name = node_name
	var v: VBoxContainer = UiBuild.vbox(LIST_GAP)
	v.name = "List"
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(v)
	_lists.append(s)
	return s


## 목록 카드(WF-13 360×88 — Compact 300×64). 긴 이름(의사 로케일 등)은 카드 안에서 줄을 바꾼다
func _card_button(node_name: String, key: String) -> Button:
	var b: Button = UiBuild.button(key, &"SecondaryButton", Vector2(LIST_WIDTH_REGULAR, CARD_H_REGULAR))
	b.name = node_name
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cards.append(b)
	return b


## 글 쪽 한 칸: 쪽 뿌리(HBox) → 넘기는 영역 `<이름>Scroll`(초점 + ↑↓) → 세로 열 `<이름>`
func _page_column(row: HBoxContainer, node_name: String) -> VBoxContainer:
	var scroll := PageScroll.new(true)
	scroll.name = node_name + "Scroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(scroll)
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	v.name = node_name
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	return v


## 쪽 안의 카드 하나(묶음 — 하늘 바탕 위에 글을 그대로 두지 않는다)
func _box_in(page: VBoxContainer) -> VBoxContainer:
	var card := PanelContainer.new()
	card.theme_type_variation = &"SlimPanel"
	page.add_child(card)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	card.add_child(box)
	return box


func _section_title(node_name: String, key: String, variation: StringName = &"CaptionLabel") -> Label:
	var l: Label = UiBuild.label(key, variation)
	l.name = node_name
	return l


func _line(node_name: String, key: String) -> Label:
	var l: Label = UiBuild.wrap_label(key, &"BodyLabel")
	l.name = node_name
	return l


static func _texture(icon_name: String) -> Texture2D:
	var path: String = UiBuild.UI_ICON_DIR + icon_name + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _icon(icon_name: String, px: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = _texture(icon_name)
	r.custom_minimum_size = Vector2(px, px)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## 블록 아이콘(블록 정의 icon — res:// SVG). 없으면 아이콘 없이
static func _set_texture_icon(b: Button, path: String, max_width: int) -> void:
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	b.icon = load(path) as Texture2D
	b.add_theme_constant_override("icon_max_width", max_width)


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility" and _art != null and is_instance_valid(_art):
		_art.set_reduce_motion(_reduce_motion())


func _on_back() -> void:
	if _ui != null:
		_ui.pop()


## 연 화면 = 보코 그림 하나(움직임 줄이기 시험 — 상세가 바뀌면 새 그림)
func get_art() -> NewBlockArt:
	return _art if _art != null and is_instance_valid(_art) else null
