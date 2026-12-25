class_name StageSelectScreen
extends Control
## 스테이지 선택 `stage_select`(UI_UX_SPEC §2.1 #3 · WF-05) — P4-U 단계 3. push 화면(월드맵 📋 · 허브 모험 게시판에서).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3). args = {world_id}(없으면 지금 월드 → 첫 월드 카드).
## 데이터 = StageManager.list_stage_cards(world_id)(잠금 = UnlockEvaluator.stage_status — P4-A) + **WorldManager.check_enter(world_id)**
##   (이번 실행 unavailable — Queen D-074 Q-P4-2 · ARCHITECTURE §5.14.10 PS-3: StageManager에 WorldManager 의존을 더하지 않으므로 화면이 함께 본다).
## 구성(WF-05): 위 막대(← 뒤로 · 섬 이름 · 제목 · ⭐ 합/최대) · 미션별 묶음(미션 제목 + 상태 배지(아이콘 + 글) · 스테이지 타일) · 아래 안내 줄.
## 타일(200×224부터, Compact 160×176부터 — 줄을 채우게 넓어진다): 번호 · 제목 · 별 3칸(★/☆ 아이콘) · 표식(🎓 튜토리얼 · 👑 도전 금테 · 🔒 잠김 · 「새로」 처음 하는 열린 타일).
##   열린 타일 누름 = 미션 패널 모달(`mission_panel` {offer = **그 타일 미션의 제안**, mode = &"offer", stage_id}) → 「시작!」은
##   미션 패널(P4-R)이 GameManager.enter_stage로. (P6-F1 BUG-0071 — WF-05 "스테이지 타일" 행 `mission_panel`(그 스테이지 offer)) 미션 NPC의 지금 제안
##   (MissionService.get_offer)이 타일 미션이면 그것, 아니면(끝낸 미션 — NPC는 다음 미션으로 넘어감 · 같은 NPC의 뒤 미션) 타일 미션의 제안을 같은 꼴로
##   (_offer_for — 상태 = MissionService.mission_state: 끝냈으면 completed = 다시 하기, 「시작!」이 다른 미션을 수락하지 않음). 잠긴 타일 누름 = 아무 일 없음 + 🔒 흔들림(움직임 줄이기면 깜빡) + 아래 안내 줄에 남은 조건
##   (꾸중 문구 없음 — WF-05). 섬에 지금 들어갈 수 없으면(world_unavailable) 모든 타일을 잠긴 것처럼 + 쉬는 중 안내.
## 주 행동 없음(WF-05 — 타일마다 같은 무게) → UX-A06 NO_PRIMARY 표에 근거와 함께. 흐름·저장 쓰기를 부르지 않는다(R-19).
## 긴 제목(P4-FH D-090 — 의사 로캘 xx 모듈 문장·큰 글자에서 타일 제목이 3줄이 돼 2줄만 보였다): 제목은 줄 수 제한 없이 다 보인다(말줄임 없음 — 캡션 22 px는
##   더 줄일 수 없다) · 타일 높이 = 기본(200 · Compact 168) 이상, 안 내용(번호·「도전」·제목·별)이 다 들어가는 높이(타일 밖으로 넘쳐 그려지지 않게 — _fit_tile).
##   보통 제목(ko ≤ 12 · en ≤ 28자)은 기본 높이 안 — 길어지는 것은 큰 글자·의사 로캘에서만.
## **지도처럼(그림 다듬기 — D-193)**: 배경 = 그 섬의 하늘과 언덕(WorldBackdrop) · 미션 묶음을 한 줄에 여럿 채워 화면 너비를 다 쓴다(_pack — 묶음 순서 그대로, 한 줄 칸 수는
##   너비로, 모든 줄은 왼쪽에서 시작) · 타일은 칸을 채우고 사이를 다리로 잇는다(깬 곳까지 초록 — BridgeRow) · 번호는 동그란 표(초록 = 깸,
##   노랑 = 지금, 회색 = 잠김 — 표식 · 별 · 「새로」가 함께 있어 색만으로 가르지 않는다).

const TILE_REGULAR := Vector2(200.0, 224.0)
const TILE_COMPACT := Vector2(160.0, 176.0)
const GROUP_ROW_MAX: int = 6                   # 미션 묶음 한 줄의 타일 수 상한(1280 폭에 들어가는 수)
const TILE_WANT: Dictionary = {false: 290.0, true: 232.0}     # 한 칸에 바라는 너비(Compact = true) — 한 줄 칸 수 = 화면 너비 ÷ 이것
const TILE_PAD: float = 12.0                                  # 타일 안쪽 위아래 여백
const TILE_SIDE: float = 10.0                                 # 타일 안쪽 양옆 여백 — 긴 이름이 테두리에 닿지 않고 다음 줄로 간다
const ROW_TILES_MIN: int = 4
const ROW_TILES_MAX: int = 9
const STAR_PX: Dictionary = {false: 48.0, true: 36.0}
const MARK_ICON_SIZE := Vector2(36.0, 36.0)
const STATE_ICON_SIZE := Vector2(28.0, 28.0)
const WORLD_ICON_PX: float = 56.0
const BADGE_PX: Dictionary = {false: 72.0, true: 52.0}
const ICON_DIR: String = "res://assets/ui/icons/ui/"
const TOP_BUTTON_SIZE := Vector2(160.0, 64.0)

var _services: AppServices = null
var _ui: UIManager = null
var _world_id: StringName = &""
var _world_open: bool = false
var _cards: Array[StageCard] = []
var _tiles: Dictionary = {}               # stage_id → Button
var _groups: VBoxContainer = null
var _hint: LocText = null
var _hint_card: PanelContainer = null
var _scroll: ScrollContainer = null
var _back: Button = null
var _compact: bool = false
var _panels: Array[PanelContainer] = []   # 미션 묶음(순서대로) — 줄에 담는 것은 _pack
var _fit_pending: bool = false            # 다음 틀 위 막대 맞춤이 걸려 있음
var _packed_for: int = 0                  # 지금 담은 한 줄 칸 수


## 타일 줄 — 타일 사이를 다리로 잇는다(앞 타일을 깼으면 초록, 아니면 옅은 줄)
class BridgeRow:
	extends HBoxContainer
	var crossed: Array[bool] = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _notification(what: int) -> void:
		if what == NOTIFICATION_SORT_CHILDREN or what == NOTIFICATION_THEME_CHANGED:
			queue_redraw()

	func _draw() -> void:
		for i: int in range(1, get_child_count()):
			var a: Rect2 = (get_child(i - 1) as Control).get_rect()
			var b: Rect2 = (get_child(i) as Control).get_rect()
			var done: bool = i - 1 < crossed.size() and crossed[i - 1]
			var y: float = roundf(a.get_center().y)
			var edge: Color = get_theme_color(&"line_green" if done else &"line", UiTokens.PALETTE_TYPE)
			var face: Color = get_theme_color(&"go_green" if done else &"disabled_bg", UiTokens.PALETTE_TYPE)
			draw_rect(Rect2(a.end.x - 2.0, y - 9.0, b.position.x - a.end.x + 4.0, 18.0), edge)
			draw_rect(Rect2(a.end.x - 2.0, y - 6.0, b.position.x - a.end.x + 4.0, 12.0), face)


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_world_id = StringName(String(args.get("world_id", "")))
	if _world_id == &"" and services.game != null:
		_world_id = services.game.get_current_world_id()
	if _world_id == &"" and services.world_manager != null:
		var all: Array[WorldCard] = services.world_manager.list_world_cards()
		if not all.is_empty():
			_world_id = all[0].world_id
	UiBuild.full_rect(self)
	add_child(WorldBackdrop.create(services.worlds.get_world(_world_id) if services.worlds != null else null))
	var margin := MarginContainer.new()
	UiBuild.full_rect(margin)
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		margin.add_theme_constant_override(side, UiTokens.GAP_XL if side != "margin_bottom" else UiTokens.GAP_M)   # 목록은 화면 아래 끝까지
	add_child(margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	margin.add_child(col)
	col.add_child(_build_top_bar())
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	col.add_child(scroll)
	_scroll = scroll
	_groups = UiBuild.vbox(UiTokens.GAP_M)
	_groups.name = "Groups"
	_groups.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_groups)
	_hint_card = PanelContainer.new()
	_hint_card.name = "HintCard"
	_hint_card.theme_type_variation = &"BubblePanel"
	_hint_card.visible = false                    # 할 말이 있을 때만(목록 아래쪽만 줄어든다 — 타일은 움직이지 않는다)
	_hint = UiBuild.loc_text("", {}, &"BodyLabel")
	_hint.name = "Hint"
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_card.add_child(_hint)
	col.add_child(_hint_card)
	refresh()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())


func _notification(what: int) -> void:
	if _groups == null:
		return
	if what == NOTIFICATION_RESIZED:
		_pack()
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_READY:
		_queue_fit_top()


## 언어 · 글자 크기가 바뀐 틀에는 글 폭이 아직 옛 값일 수 있다(ExploreHud._queue_fit과 같은 까닭) — 다음 틀에 한 번
func _queue_fit_top() -> void:
	if _fit_pending or not is_inside_tree():
		return
	_fit_pending = true
	await get_tree().process_frame
	_fit_pending = false
	_fit_top_bar()


## 위 막대가 화면보다 넓으면(긴 번역 + 큰 글자) 섬 그림 → 「스테이지」 글 차례로 빼고, 그래도 넘치면 섬 이름 끝을 줄임표로 — 막대가 목록까지 화면 밖으로 밀지 않게
func _fit_top_bar() -> void:
	if not is_inside_tree() or size.x <= 0.0:
		return
	var bar: Control = find_child("TopBar", true, false) as Control
	var world_name: Label = bar.find_child("WorldName", false, false) as Label
	var extras: Array[Control] = []
	for extra: String in ["WorldIcon", "Title"]:
		var c: Control = bar.find_child(extra, false, false) as Control
		if c != null:
			c.visible = true
			extras.append(c)
	world_name.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	world_name.custom_minimum_size.x = 0.0
	var room: float = size.x - 2.0 * UiTokens.GAP_XL
	for c2: Control in extras:
		if bar.get_combined_minimum_size().x <= room:
			return
		c2.visible = false
	var over: float = bar.get_combined_minimum_size().x - room
	if over > 0.0:
		var w: float = world_name.get_combined_minimum_size().x
		world_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		world_name.custom_minimum_size.x = maxf(float(UiTokens.TARGET_MIN), w - ceilf(over))


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3)
		return
	for c: StageCard in _cards:
		if c.unlocked and _world_open and not c.completed:
			(_tiles[c.stage_id] as Button).grab_focus()
			_show_line_of.call_deferred(_tiles[c.stage_id] as Button)
			return
	_back.grab_focus()


## 처음 열 때: 지금 할 타일이 든 줄을 머리(미션 이름)부터 보이게 넘긴다(초점 따라 넘기기는 타일만 보이면 멈춰 이름이 잘렸다)
func _show_line_of(tile: Button) -> void:
	for i: int in range(2):
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if not is_inside_tree() or not is_instance_valid(tile):
		return
	for line: Node in _groups.get_children():
		if line.is_ancestor_of(tile):
			_scroll.scroll_vertical = int((line as Control).position.y)


## ← · Esc: push 화면이라 UIManager가 pop(false를 돌려 맡긴다)
func handle_back() -> bool:
	return false


## 카드를 다시 읽어 다시 그린다(보상·진행이 바뀐 뒤 — 시험도 부른다)
func refresh() -> void:
	_cards = []
	_world_open = false
	if _services.stage_manager != null and _world_id != &"":
		_cards = _services.stage_manager.list_stage_cards(_world_id)
	if _services.world_manager != null and _world_id != &"":
		_world_open = _services.world_manager.check_enter(_world_id).ok
	_rebuild()


# ------------------------------------------------------------------------------------------------ 시험·진단(공개 읽기)
func get_world_id() -> StringName:
	return _world_id


func get_tile(stage_id: StringName) -> Button:
	return _tiles.get(stage_id, null) as Button


func get_tile_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for c: StageCard in _cards:
		out.append(c.stage_id)
	return out


## 타일에 들어갈 수 있는가 = StageManager 잠금(카드 unlocked) ∧ WorldManager.check_enter(이번 실행 진입 가능)
func is_enterable(stage_id: StringName) -> bool:
	var c: StageCard = _card(stage_id)
	return c != null and c.unlocked and _world_open


## 타일 별 칸 중 채운 별 수(그린 아이콘으로 센다 — 화면이 보이는 값)
func get_tile_stars(stage_id: StringName) -> int:
	var t: Button = get_tile(stage_id)
	if t == null:
		return -1
	var n: int = 0
	for s: Node in t.find_children("Star*", "TextureRect", true, false):
		if bool((s as TextureRect).get_meta(&"filled", false)):
			n += 1
	return n


## 타일 표식 이름들(lock · cap · crown · new)
func get_tile_marks(stage_id: StringName) -> PackedStringArray:
	var t: Button = get_tile(stage_id)
	var out := PackedStringArray()
	if t == null:
		return out
	for m: Node in t.find_children("Mark_*", "", true, false):
		out.append(String(m.name).trim_prefix("Mark_"))
	out.sort()
	return out


func get_hint_key() -> String:
	return _hint.get_key()


func press_tile(stage_id: StringName) -> void:
	_on_tile_pressed(stage_id)


# ------------------------------------------------------------------------------------------------ 만들기
func _build_top_bar() -> HBoxContainer:
	var bar: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	bar.name = "TopBar"
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", TOP_BUTTON_SIZE)
	_back.name = "Back"
	UiBuild.set_icon(_back, "back")
	_back.pressed.connect(_on_back)
	bar.add_child(_back)
	var w: RegisteredWorld = _services.worlds.get_world(_world_id) if _services.worlds != null else null
	var picture: Texture2D = UiBuild.world_icon(_services, _world_id, WORLD_ICON_PX)
	if picture != null:
		var badge: RoundBadge = RoundBadge.with_icon(picture, WORLD_ICON_PX, &"paper", &"line", 0.86)
		badge.name = "WorldIcon"
		bar.add_child(badge)
	var world_name: Label = UiBuild.label(w.manifest.display_name if w != null else "", &"TitleLabel")
	world_name.name = "WorldName"
	world_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(world_name)
	var title: Label = UiBuild.label("core.ui.stage.title", &"HeadingLabel")
	title.name = "Title"
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(spacer)
	var chip := PanelContainer.new()
	chip.name = "StarChip"
	chip.theme_type_variation = &"ChipPanel"
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.custom_minimum_size.y = TOP_BUTTON_SIZE.y
	var stars: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	chip.add_child(stars)
	stars.add_child(_icon("star", MARK_ICON_SIZE))
	var total := Label.new()
	total.name = "StarTotal"
	total.theme_type_variation = &"HeadingLabel"
	total.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	total.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stars.add_child(total)
	bar.add_child(chip)
	return bar


func _rebuild() -> void:
	for c: Node in _groups.get_children():
		_groups.remove_child(c)
		c.queue_free()
	_tiles.clear()
	_panels.clear()
	_packed_for = 0
	var total: Label = find_child("StarTotal", true, false) as Label
	var earned: int = 0
	for c: StageCard in _cards:
		earned += c.best_stars
	if total != null:
		total.text = "%d/%d" % [earned, 3 * _cards.size()]
	_say("")
	if _cards.is_empty():
		_groups.add_child(UiBuild.wrap_label("core.ui.notice.no_world", &"BodyLabel"))
		return
	if not _world_open:
		_say("core.module.resting.title")
	var w: RegisteredWorld = _services.worlds.get_world(_world_id) if _services.worlds != null else null
	var order: Array[StringName] = []
	var by_mission: Dictionary = {}
	for c: StageCard in _cards:
		if not by_mission.has(c.mission_id):
			by_mission[c.mission_id] = []
			order.append(c.mission_id)
		(by_mission[c.mission_id] as Array).append(c)
	for mid: StringName in order:
		_panels.append(_mission_group(mid, by_mission[mid] as Array, w))
	_pack()


## 미션 묶음을 줄에 담는다(순서 그대로): 한 줄 칸 수 = 화면 너비 ÷ 바라는 타일 너비. 남는 칸은 언제나 오른쪽에 비운다(모든 줄이 왼쪽에서 시작 — 잇는 선 없이 엇갈리면 어긋나 보인다)
func _pack() -> void:
	var width: float = size.x if size.x > 0.0 else 1280.0
	var room: int = clampi(int((width - 2.0 * UiTokens.GAP_XL) / float(TILE_WANT[_compact])), ROW_TILES_MIN, ROW_TILES_MAX)
	if _panels.is_empty() or room == _packed_for:
		return
	_packed_for = room
	var owner_c: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if owner_c != null and not _groups.is_ancestor_of(owner_c):
		owner_c = null
	for p: PanelContainer in _panels:
		if p.get_parent() != null:
			p.get_parent().remove_child(p)
	for old: Node in _groups.get_children():
		_groups.remove_child(old)
		old.queue_free()
	var line: Array[PanelContainer] = []
	var used: int = 0
	for p2: PanelContainer in _panels:
		var n: int = int(p2.get_meta(&"tiles", 1))
		if not line.is_empty() and used + n > room:
			_add_line(line, room - used)
			line = []
			used = 0
		line.append(p2)
		used += n
	_add_line(line, room - used)
	if owner_c != null:
		owner_c.grab_focus()


func _add_line(line: Array[PanelContainer], left: int) -> void:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = "Line%d" % _groups.get_child_count()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for p: PanelContainer in line:
		row.add_child(p)
	if left > 1:
		var gap := Control.new()
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gap.size_flags_stretch_ratio = float(left)
		row.add_child(gap)
	_groups.add_child(row)


## 미션 묶음: 머리(미션 제목 · 상태 배지 아이콘 + 글) + 타일 흐름
func _mission_group(mission_id: StringName, cards: Array, w: RegisteredWorld) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "Mission_" + (String(mission_id).replace(".", "_") if mission_id != &"" else "none")
	panel.theme_type_variation = &"SlimPanel"
	panel.set_meta(&"tiles", mini(cards.size(), GROUP_ROW_MAX))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = float(mini(cards.size(), GROUP_ROW_MAX))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S + 4)
	panel.add_child(col)
	if mission_id != &"":
		var head := BoxContainer.new()
		head.add_theme_constant_override("separation", UiTokens.GAP_S if cards.size() > 1 else 0)
		head.vertical = cards.size() == 1            # 타일 하나짜리 좁은 묶음 = 이름 아래에 상태(낱말이 쪼개지지 않게)
		head.name = "Head"
		var m: MissionDefinition = w.world.find_mission(mission_id) if w != null and w.world != null else null
		var title: Label = UiBuild.wrap_label(m.title_key if m != null else String(mission_id), &"MessageLabel")
		title.name = "MissionTitle"
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		head.add_child(title)
		var state: StringName = _services.missions.mission_state(mission_id) if _services.missions != null else &"locked"
		if state != &"none":
			var badge_icon: String = {&"locked": "lock", &"completed": "check", &"accepted": "play"}.get(state, "mission") as String
			var status: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
			head.add_child(status)
			status.add_child(_icon(badge_icon, STATE_ICON_SIZE))
			var badge: Label = UiBuild.label("core.ui.mission.state." + String(state), &"CaptionLabel")
			badge.name = "MissionState"
			badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			status.add_child(badge)
		col.add_child(head)
	# 스테이지가 많은 미션(모듈 규칙에 상한이 없다)은 여러 줄로 — 가로 넘기기가 없으므로 한 줄이 길면 화면 밖으로 나간다
	var flow: BridgeRow = null
	for c: Variant in cards:
		if flow == null or flow.get_child_count() >= GROUP_ROW_MAX:
			flow = BridgeRow.new()
			flow.name = "Tiles" if col.find_child("Tiles", false, false) == null else "Tiles%d" % col.get_child_count()
			flow.add_theme_constant_override("separation", UiTokens.GAP_L)
			flow.size_flags_vertical = Control.SIZE_EXPAND_FILL
			col.add_child(flow)
		var card: StageCard = c as StageCard
		var tile: Button = _make_tile(card)
		flow.add_child(tile)
		flow.crossed.append(card.completed)
		_tiles[card.stage_id] = tile
	return panel


func _make_tile(c: StageCard) -> Button:
	var enterable: bool = c.unlocked and _world_open
	var b := Button.new()
	b.name = "Tile_" + String(c.stage_id).get_slice(".", 1)
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = TILE_COMPACT if _compact else TILE_REGULAR
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_FILL
	var fresh: bool = enterable and not c.completed
	b.theme_type_variation = &"LockedButton" if not enterable else &"NextButton" if fresh or c.kind == &"challenge" else &"SecondaryButton"   # 도전 = 금테
	b.pressed.connect(_on_tile_pressed.bind(c.stage_id))
	b.focus_entered.connect(_on_tile_focused.bind(c.stage_id))
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.name = "Content"
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	UiBuild.full_rect(col)
	col.offset_top = TILE_PAD
	col.offset_bottom = -TILE_PAD
	col.offset_left = TILE_SIDE
	col.offset_right = -TILE_SIDE
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	col.minimum_size_changed.connect(_fit_tile.bind(b))
	# (D-090) 번호 줄 = 흐름 칸 — 「도전」 글이 타일 폭보다 길면(en "Challenge" · xx) 다음 줄로(타일 밖으로 넘치지 않게, 높이는 _fit_tile)
	var top := HFlowContainer.new()
	top.name = "Top"
	top.alignment = FlowContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override(&"h_separation", UiTokens.GAP_S)
	top.add_theme_constant_override(&"v_separation", 0)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	if not enterable:
		top.add_child(_mark("lock"))
	elif c.kind == &"tutorial":
		top.add_child(_mark("cap"))
	elif c.kind == &"challenge":
		top.add_child(_mark("crown"))
	var badge: RoundBadge = RoundBadge.with_number(c.number, float(BADGE_PX[_compact]), &"disabled_bg" if not enterable else &"go_green" if c.completed else &"brand_yellow",
			&"line" if not enterable else &"line_green" if c.completed else &"line_yellow", &"HeadingLabel" if _compact else &"TitleLabel")
	badge.name = "NumberBadge"
	top.add_child(badge)
	if c.kind == &"challenge":
		# (D-090) 「도전」 = 번호 아래 제 줄(줄바꿈 — 한 낱말이 타일 폭보다 길어도 타일 밖으로 넘치지 않게)
		var ch: Label = UiBuild.wrap_label("core.ui.stage.challenge", &"CaptionLabel")
		ch.name = "Challenge"
		ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(ch)
	var title: Label = UiBuild.wrap_label(c.title_key, &"MessageLabel" if not _compact else &"BodyLabel" if enterable else &"CaptionLabel")
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.max_lines_visible = -1                 # (D-090) 다 보인다 — 타일이 높이를 맞춘다
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(title)
	var stars: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	stars.name = "StarRow"
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if enterable and not c.completed:
		var nw: Label = UiBuild.label("core.ui.stage.new", &"ChipLabel")
		nw.name = "Mark_new"
		nw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stars.add_child(nw)
	else:
		for i: int in range(3):
			var filled: bool = i < c.best_stars
			var s: TextureRect = _icon("star" if filled else "star_outline", Vector2.ONE * float(STAR_PX[_compact]))
			s.name = "Star%d" % i
			s.set_meta(&"filled", filled)
			stars.add_child(s)
	col.add_child(stars)
	return b


## (D-090) 타일 높이 = 기본 크기 이상 + 안 내용(Content)의 최소 높이 — 언어·글자 크기·배치가 바뀌면 내용 최소 크기가 바뀌며 다시 불린다
func _fit_tile(b: Button) -> void:
	if b == null or not is_instance_valid(b):
		return
	var base: Vector2 = TILE_COMPACT if _compact else TILE_REGULAR
	var col: Control = b.get_node_or_null(^"Content") as Control
	var need: float = col.get_combined_minimum_size().y if col != null else 0.0
	var want := Vector2(base.x, maxf(base.y, ceilf(need + 2.0 * TILE_PAD)))
	if not b.custom_minimum_size.is_equal_approx(want):
		b.custom_minimum_size = want


## 아래 안내 줄(빈 글이면 칸까지 숨긴다)
func _say(key: String, args: Dictionary = {}, key_args: PackedStringArray = PackedStringArray()) -> void:
	_hint.set_key(key, args, key_args)
	_hint_card.visible = not key.is_empty()


func _mark(icon: String) -> TextureRect:
	var r: TextureRect = _icon(icon, MARK_ICON_SIZE)
	r.name = "Mark_" + icon
	return r


func _card(stage_id: StringName) -> StageCard:
	for c: StageCard in _cards:
		if c.stage_id == stage_id:
			return c
	return null


# ------------------------------------------------------------------------------------------------ 입력
func _on_tile_pressed(stage_id: StringName) -> void:
	var c: StageCard = _card(stage_id)
	if c == null:
		return
	if not (c.unlocked and _world_open):
		_show_lock_hint(c)
		UiMotion.shake(get_tile(stage_id), _reduce_motion())
		return
	if _ui == null:
		return
	var offer: MissionOffer = null
	if c.mission_id != &"" and _services.missions != null:
		offer = _offer_for(stage_id)
	_ui.open_modal(&"mission_panel", {"offer": offer, "mode": &"offer", "stage_id": stage_id})


## (P6-F1 BUG-0071) 타일 미션의 제안(머리 주석). NPC의 지금 제안이 같은 미션이면 그대로, 아니면 MissionService.get_offer와 같은 필드로
## (npc_id · mission · state = mission_state · next_stage_id = 이 타일 · locked면 unlock 없이 — 패널은 「시작!」을 끈다). 미션 없음 = null
func _offer_for(stage_id: StringName) -> MissionOffer:
	var ms: MissionService = _services.missions
	var m: MissionDefinition = ms.mission_for_stage(stage_id)
	if m == null:
		return null
	var npc_offer: MissionOffer = ms.get_offer(m.npc_id)
	if npc_offer.mission != null and npc_offer.mission.mission_id == m.mission_id:
		return npc_offer
	var o := MissionOffer.new()
	o.npc_id = m.npc_id
	o.mission = m
	o.state = ms.mission_state(m.mission_id)
	o.next_stage_id = stage_id
	return o


func _on_tile_focused(stage_id: StringName) -> void:
	var c: StageCard = _card(stage_id)
	if c != null and not (c.unlocked and _world_open):
		_show_lock_hint(c)
	elif _world_open:
		_say("")


## 잠긴 타일의 남은 조건 한 줄(섬이 쉬는 중이면 그 안내)
func _show_lock_hint(c: StageCard) -> void:
	if not _world_open:
		_say("core.module.resting.title")
		return
	if c.unlock != null and not c.unlock.unmet.is_empty():
		var ul: Dictionary = WorldMapModel.unlock_line(c.unlock.unmet[0], _services.worlds)
		_say(String(ul["key"]), ul["args"] as Dictionary, ul["key_args"] as PackedStringArray)
	else:
		_say("core.ui.map.state.locked")


func _on_back() -> void:
	if _ui != null:
		_ui.pop()


func _reduce_motion() -> bool:
	return _services != null and _services.settings != null \
			and bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	var compact: bool = mode == UIManager.LayoutMode.COMPACT
	if compact == _compact:
		return
	_compact = compact
	# 타일 글 · 별 · 번호 크기가 배치마다 다르다 — 다시 만들고, 초점이 타일에 있었으면 같은 스테이지의 새 타일로
	var focused: StringName = &""
	for k: Variant in _tiles.keys():
		if (_tiles[k] as Button).has_focus():
			focused = StringName(k)
	_rebuild()
	if focused != &"" and _tiles.has(focused):
		(_tiles[focused] as Button).grab_focus()


func _icon(icon: String, sz: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = _tex(icon)
	r.custom_minimum_size = sz
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func _tex(icon: String) -> Texture2D:
	var path: String = ICON_DIR + icon + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
