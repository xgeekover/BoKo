class_name ParentCornerScreen
extends Control
## 보호자 공간 `parent_corner`(UI_UX_SPEC 2.1절 "P6 새 화면 4" · 10.2~10.4절 · WF-11 2절 · REQ-PLAY-006 · PROG-022 · SAFE-803) — SCREENS push, args `{}`.
## 입구: 메인 메뉴 👪(또는 설정 👪) → 이 화면이 먼저 **「어른이 2초 꾹 누르기」 관문**(400×96, 누르는 동안 테두리 원이 채워짐 — 보안이 아니라 아이가 실수로
## 들어오지 않게, 10.2절). 다 누르면 같은 화면 안의 내용이 열린다(다시 push할 때마다 다시 잠김).
## 내용(한 줄 세로 목록 — 넘치면 위아래로 넘긴다):
##   진행 요약(섬 · 스테이지 · 별 · 플레이 시간 — 숫자만, 순위·비교 없음) · 아이가 배운 것(월드 학습 목표 ✔/○ + 끝낸 스테이지 수, PROG-022) · 이 게임의 약속 ·
##   함께 하는 방법 · 설정(쉬어 가기 알림 끔·20·30·45분 — `parental.break_reminder_min`) · 위험 구역(진행 처음부터 = **3초 꾹 → 확인 대화 상자**, 기본 포커스 = 취소) ·
##   놀이 친구(0.6.0 — ADR-0031: 친구가 둘 이상일 때만 — 별명 · 스테이지 · 별, 지금 놀지 않는 친구는 3초 꾹 → 확인 → 빼기. 파일은 profiles/removed_…에 남는다) ·
##   새 버전(0.6.0 — ADR-0033: 배포판에서만 — 켤 때 확인 켜기 · 끄기, 지금 확인하기, 새 버전 보기) ·
##   기록과 섬(저장 위치 글 — 사용자 이름 없이 · 섬 정보 — 오류 코드 없이) · 문제 해결(OD-30 — 자리만).
## 읽기는 질의만(ParentCornerModel). 쓰기 둘: 설정 값(SettingsService.set_value) · 진행 지우기(아래).
## **진행 지우기 실행기**(`reset_executor: Callable` — `func(services: AppServices) -> Result`, 서비스를 붙들지 않게 인수로 받는다): 레이어 규칙 R-19가 SaveManager의 진행 지우기 API 이름을
##   `presentation/menus/guardian/`에서만 허용해(ARCHITECTURE 2.4절) 이 폴더(UI_UX_SPEC이 정한 `presentation/menus/parent/`)에서는 부를 수 없다 —
##   변경 요청 CR-PC-1(PHASE6_NOTES_PC). 그때까지 실행기는 밖에서 넣는다(`default_reset_executor` 정적 값 — 셸 조립 또는 시험). 실행기가 없으면 위험 구역을
##   **숨긴다**(목적지 없음 = 숨김, D-061). 있어도 메인 메뉴 위에서 연 때(Flow MAIN_MENU)만, 저장이 쓸 수 있을 때만 누를 수 있다(그 밖엔 이유 한 줄).
##   지운 뒤: 토스트 → 메인 메뉴로(pop — 메인 메뉴가 「시작하기」로 고친다). 실패: 토스트, 그대로.
## 뒤로·Esc = pop(UI_UX_SPEC 2.1절). 확인 대화 상자가 떠 있으면 Esc는 그 상자의 취소(UIManager 뒤로 규칙).

signal unlocked()
## 진행을 지운 뒤(성공) — 시험·진단
signal progress_erased()

const ID: StringName = &"parent_corner"
const GATE_HOLD_MS: int = 2000
const ERASE_HOLD_MS: int = 3000
const GATE_SIZE := Vector2(400.0, 96.0)
const ERASE_SIZE := Vector2(400.0, 96.0)
const BACK_SIZE := Vector2(160.0, 64.0)
const FRIEND_PX: float = 88.0
const REMOVE_SIZE := Vector2(300.0, 72.0)
const CHOICE_SIZE := Vector2(120.0, 64.0)
const MARK_SIZE: float = 40.0
const GATE_TEXT_W: float = 720.0
const COLUMN_MAX: float = 1120.0          # 상자 열의 최대 너비 — 넓은 화면에서 글줄이 끝없이 길어지지 않게(가운데)
const BOX_ICONS: Dictionary = {"Summary": "star", "Learned": "cap", "Promise": "check", "Howto": "tip", "Settings": "gear", "Friends": "boko", "Updates": "package", "Danger": "warn", "Records": "package",
		"Help": "info"}
const BREAK_CHOICES: Array[int] = [0, 20, 30, 45]
const BREAK_KEYS: Dictionary = {0: "core.parent.break.off", 20: "core.parent.break.min20", 30: "core.parent.break.min30",
		45: "core.parent.break.min45"}

## 셸이 넣는 진행 지우기 실행기(모든 보호자 공간 화면이 같이 쓴다 — `func(services: AppServices) -> Result`). 비면 위험 구역 숨김
static var default_reset_executor: Callable = Callable()

## 이 화면의 진행 지우기 실행기(setup 때 default_reset_executor를 받는다 — 시험은 setup 뒤 set_reset_executor로 바꿔도 된다)
var reset_executor: Callable = Callable()

var _services: AppServices = null
var _ui: UIManager = null
var _margin: MarginContainer = null
var _back: Button = null
var _gate: Control = null
var _gate_hold: ParentHoldButton = null
var _content: ScrollContainer = null
var _danger_box: Control = null
var _friends_box: PanelContainer = null
var _friends: VBoxContainer = null
var _removing: StringName = &""
var _update_on: Button = null
var _update_off: Button = null
var _update_state: LocText = null
var _update_go: Button = null
var _erase_hold: ParentHoldButton = null
var _erase_note: Label = null
var _break_buttons: Dictionary = {}     # 분(int) → Button
var _summary: LocText = null
var _play_time: LocText = null
var _save_path: LocText = null
var _islands: LocText = null
var _unlocked: bool = false
var _erasing: bool = false


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	reset_executor = default_reset_executor
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	_margin = MarginContainer.new()
	_margin.name = "Margin"
	UiBuild.full_rect(_margin)
	_set_margin(UiTokens.GAP_XL)
	add_child(_margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	_margin.add_child(col)
	var header: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	header.name = "Header"
	col.add_child(header)
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", BACK_SIZE)
	_back.name = "Back"
	UiBuild.set_icon(_back, "back", 40)
	_back.pressed.connect(_on_back)
	header.add_child(_back)
	var title: Label = UiBuild.label("core.parent.title", &"TitleLabel")
	title.name = "Title"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(title)
	_gate = _build_gate()
	col.add_child(_gate)
	_content = _build_content()
	_content.visible = false
	col.add_child(_content)
	services.events.settings_changed.connect(_on_settings_changed)


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(ARCHITECTURE 4.3절-3)
		return
	_gate_hold.grab_focus()   # 첫 포커스 = 관문 단추(키보드: Space·Enter 2초 누르기)


func handle_back() -> bool:
	_on_back()
	return true


## 진행 지우기 실행기를 바꾼다(`func(services: AppServices) -> Result` — 빈 Callable = 위험 구역 숨김)
func set_reset_executor(executor: Callable) -> void:
	reset_executor = executor
	_refresh_danger()


func is_unlocked() -> bool:
	return _unlocked


## 지금 보이는 저장 위치 글(사용자 이름 없이 — 시험·진단)
func get_save_path_text() -> String:
	return _save_path.text if _save_path != null else ""


## 이 화면에서 지금 진행을 지울 수 있나(실행기 ∧ 메인 메뉴 위 ∧ 쓸 수 있는 저장)
func can_erase() -> bool:
	return reset_executor.is_valid() and _erase_block_reason() == ""


# ------------------------------------------------------------------------------------------------ 만들기
func _build_gate() -> Control:
	var center := CenterContainer.new()
	center.name = "Gate"
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card := PanelContainer.new()
	card.theme_type_variation = &"CardPanel"
	center.add_child(card)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	box.add_child(RoundBadge.with_icon(load(UiBuild.UI_ICON_DIR + "face.svg") as Texture2D, 96.0, &"sunny", &"line_yellow", 0.7))
	var body: Label = UiBuild.wrap_label("core.parent.gate.body", &"BodyLabel", GATE_TEXT_W)
	body.name = "GateBody"
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(body)
	_gate_hold = ParentHoldButton.create("core.parent.gate.hold", GATE_HOLD_MS, _services.clock, GATE_SIZE)
	_gate_hold.name = "GateHold"
	_gate_hold.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_gate_hold.held.connect(_unlock)
	box.add_child(_gate_hold)
	var tip: Label = UiBuild.wrap_label("core.parent.gate.tip", &"CaptionLabel", GATE_TEXT_W)
	tip.name = "GateTip"
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(tip)
	return center


func _build_content() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "Content"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var list: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	list.name = "Boxes"
	list.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
	scroll.resized.connect(func() -> void: list.custom_minimum_size.x = minf(COLUMN_MAX, scroll.size.x - float(UiTokens.GAP_L)))
	scroll.add_child(list)
	list.add_child(_build_summary())
	list.add_child(_build_learned())
	list.add_child(_build_promise())
	list.add_child(_build_howto())
	list.add_child(_build_settings())
	_friends_box = _build_friends()
	list.add_child(_friends_box)
	if services_can_update():
		list.add_child(_build_updates())
	_danger_box = _build_danger()
	list.add_child(_danger_box)
	list.add_child(_build_records())
	list.add_child(_build_help())
	return scroll


## 제목 줄이 있는 상자(CardPanel) — 돌려준 VBox에 내용을 넣는다
func _box(node_name: String, title_key: String, into: Array[VBoxContainer]) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	panel.theme_type_variation = &"SlimPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	panel.add_child(v)
	var head: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	v.add_child(head)
	head.add_child(RoundBadge.with_icon(load(UiBuild.UI_ICON_DIR + String(BOX_ICONS.get(node_name, "info")) + ".svg") as Texture2D, 52.0, &"sunny", &"line_yellow", 0.62))
	var heading: Label = UiBuild.label(title_key, &"HeadingLabel")
	heading.name = "Heading"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(heading)
	into.append(v)
	return panel


static func _wrap(key: String, variation: StringName = &"BodyLabel") -> Label:
	var l: Label = UiBuild.label(key, variation)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func _wrap_loc(key: String, args: Dictionary, variation: StringName = &"BodyLabel") -> LocText:
	var l: LocText = UiBuild.loc_text(key, args, variation)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _build_summary() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Summary", "core.parent.summary.title", into)
	var s: Dictionary = ParentCornerModel.summary(_services)
	_summary = _wrap_loc("core.parent.summary.line", s)
	_summary.name = "SummaryLine"
	into[0].add_child(_summary)
	_play_time = _wrap_loc("core.parent.summary.play_time", ParentCornerModel.play_time_parts(int(s["play_time_sec"])))
	_play_time.name = "PlayTime"
	into[0].add_child(_play_time)
	return panel


func _build_learned() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Learned", "core.parent.learned.title", into)
	var worlds: Array[Dictionary] = ParentCornerModel.learned(_services)
	if worlds.is_empty():
		var none: Label = _wrap("core.parent.learned.none", &"CaptionLabel")
		none.name = "LearnedNone"
		into[0].add_child(none)
		return panel
	for w: Dictionary in worlds:
		var world_label: Label = _wrap(String(w["name_key"]), &"BodyLabel")
		world_label.name = "World_" + String(w["world_id"]).replace(".", "_")
		into[0].add_child(world_label)
		for o: Variant in w["objectives"] as Array:
			into[0].add_child(_objective_row(o as Dictionary))
	return panel


func _objective_row(o: Dictionary) -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = "Objective_" + String(o["objective_id"]).replace(".", "_")
	var mark := ObjectiveMark.new()
	mark.name = "Mark"
	mark.done = bool(o["done"])
	mark.custom_minimum_size = Vector2(MARK_SIZE, MARK_SIZE)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(mark)
	var title: Label = _wrap(String(o["title_key"]), &"BodyLabel")
	title.name = "ObjectiveTitle"
	row.add_child(title)
	var count: LocText = UiBuild.loc_text("core.parent.learned.count", {"completed": int(o["completed"]), "total": int(o["total"])},
			&"CaptionLabel")
	count.name = "Count"
	count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(count)
	return row


func _build_promise() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Promise", "core.parent.promise.title", into)
	for k: String in ["no_ads", "no_payment", "offline", "no_personal_data"]:
		var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
		row.name = "Promise_" + k
		var mark := ObjectiveMark.new()
		mark.done = true
		mark.custom_minimum_size = Vector2(MARK_SIZE, MARK_SIZE)
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(mark)
		row.add_child(_wrap("core.parent.promise." + k))
		into[0].add_child(row)
	return panel


func _build_howto() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Howto", "core.parent.howto.title", into)
	for k: String in ["hint", "ask", "together"]:
		var l: Label = _wrap("core.parent.howto." + k)
		l.name = "Howto_" + k
		into[0].add_child(l)
	return panel


func _build_settings() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Settings", "core.parent.settings.title", into)
	var label: Label = _wrap("core.parent.break.label")
	label.name = "BreakLabel"
	into[0].add_child(label)
	var flow := HFlowContainer.new()
	flow.name = "BreakChoices"
	flow.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	flow.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	into[0].add_child(flow)
	for m: int in BREAK_CHOICES:
		var b: Button = UiBuild.button(String(BREAK_KEYS[m]), &"SecondaryButton", CHOICE_SIZE)
		b.name = "Break_%d" % m
		if m == 0:
			UiBuild.set_icon(b, "toggle_off", 40)   # (BUG-0113) 「끔」 = 설정 「끄기」와 같은 그림. 20 · 30 · 45분은 숫자가 그림
		b.pressed.connect(_on_break_choice.bind(m))
		flow.add_child(b)
		_break_buttons[m] = b
	var desc: Label = _wrap("core.parent.break.desc", &"CaptionLabel")
	desc.name = "BreakDesc"
	into[0].add_child(desc)
	_refresh_break()
	return panel


func _build_friends() -> PanelContainer:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Friends", "core.parent.friends.title", into)
	into[0].add_child(_wrap("core.parent.friends.desc", &"CaptionLabel"))
	_friends = UiBuild.vbox(UiTokens.GAP_M)
	_friends.name = "List"
	into[0].add_child(_friends)
	panel.visible = false
	_fill_friends(panel)
	return panel


## 친구 한 줄씩: 보코 · 이름 · 스테이지와 별 · (지금 놀지 않는 친구만) 빼기
func _fill_friends(panel: PanelContainer) -> void:
	for c: Node in _friends.get_children():
		_friends.remove_child(c)
		c.queue_free()
	var cards: Array[ProfileCard] = []
	if _services.profiles != null:
		_services.profiles.settle()
		cards = _services.profiles.list_cards()
	panel.visible = cards.size() > 1
	if not panel.visible:
		return
	for card: ProfileCard in cards:
		var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
		row.name = "Friend_" + String(card.profile)
		row.add_child(PortraitView.create_boko_wearing(_services, _services.progression.loadout_of(card.loadout), FRIEND_PX))
		var words: VBoxContainer = UiBuild.vbox(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		var who: Label = ProfileSelectScreen.name_label(card, &"BodyLabel")
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		words.add_child(who)
		words.add_child(_wrap_loc("core.parent.friends.row", {"stages": card.stages_done, "stars": card.stars}, &"CaptionLabel"))
		row.add_child(words)
		if card.is_current:
			var now: Label = UiBuild.label("core.parent.friends.now", &"CaptionLabel")
			now.name = "Now"
			now.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(now)
		else:
			var hold: ParentHoldButton = ParentHoldButton.create("core.parent.friends.remove", ERASE_HOLD_MS, _services.clock, REMOVE_SIZE, true)
			hold.name = "Remove"
			hold.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			hold.held.connect(_on_remove_held.bind(card.profile))
			row.add_child(hold)
		_friends.add_child(row)


func _on_remove_held(profile: StringName) -> void:
	if _ui == null or _removing != &"":
		return
	var dialog: Control = _ui.open_modal(&"confirm", {"title_key": "core.dialog.remove_friend.title", "body_key": "core.parent.friends.remove_body",
			"confirm_key": "core.dialog.remove_friend.confirm", "cancel_key": "core.dialog.remove_friend.cancel"})
	if dialog == null:
		return
	_removing = profile
	dialog.connect(&"confirmed", _on_remove_confirmed)
	dialog.connect(&"cancelled", _on_remove_cancelled)


func _on_remove_cancelled() -> void:
	var row: Node = _friends.get_node_or_null(NodePath("Friend_" + String(_removing)))
	_removing = &""
	if row != null:
		(row.get_node(^"Remove") as Control).grab_focus()


func _on_remove_confirmed() -> void:
	var r: Result = _services.profiles.remove(_removing)
	_removing = &""
	_ui.show_toast("core.ui.toast.friend_removed" if r.ok else "core.ui.toast.friend_remove_failed")
	_fill_friends(_friends_box)
	_back.grab_focus()


## 배포판에서만 참 — 디버그 · 시험 조립은 인터넷 포트가 없다
func services_can_update() -> bool:
	return _services.updates != null and _services.updates.is_supported()


func _build_updates() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Updates", "core.parent.update.title", into)
	into[0].add_child(_wrap("core.parent.update.desc", &"CaptionLabel"))
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	flow.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	into[0].add_child(flow)
	_update_on = UiBuild.button("core.parent.update.on", &"SecondaryButton", CHOICE_SIZE)
	_update_on.name = "UpdateOn"
	UiBuild.set_icon(_update_on, "toggle", 40)
	_update_on.pressed.connect(_on_update_choice.bind(true))
	flow.add_child(_update_on)
	_update_off = UiBuild.button("core.parent.update.off", &"SecondaryButton", CHOICE_SIZE)
	_update_off.name = "UpdateOff"
	UiBuild.set_icon(_update_off, "toggle_off", 40)
	_update_off.pressed.connect(_on_update_choice.bind(false))
	flow.add_child(_update_off)
	_update_state = _wrap_loc("core.parent.update.current", {"version": _services.updates.current_version()})
	_update_state.name = "UpdateState"
	into[0].add_child(_update_state)
	_update_go = UiBuild.button("core.parent.update.check", &"SecondaryButton", REMOVE_SIZE)
	_update_go.name = "UpdateGo"
	UiBuild.set_icon(_update_go, "download", 40)
	_update_go.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_update_go.pressed.connect(_on_update_go)
	into[0].add_child(_update_go)
	_services.updates.changed.connect(_refresh_updates)
	_refresh_updates()
	return panel


func _on_update_choice(on: bool) -> void:
	_services.settings.set_value(&"parental", &"check_updates", on)
	_refresh_updates()


## 새 버전을 찾아 두었으면 그 화면으로(어른 확인은 이미 지났다), 아니면 지금 확인
func _on_update_go() -> void:
	if _services.updates.offer() == null:
		_services.updates.check()
	elif _ui != null:
		_ui.push(&"update", {"gate_passed": true})


func _refresh_updates() -> void:
	var u: UpdateService = _services.updates
	_update_on.theme_type_variation = &"SelectedButton" if u.is_enabled() else &"SecondaryButton"
	_update_off.theme_type_variation = &"SecondaryButton" if u.is_enabled() else &"SelectedButton"
	_update_go.text = "core.parent.update.check" if u.offer() == null else "core.parent.update.open"
	_update_go.disabled = u.stage() == UpdateService.Stage.CHECKING
	if u.offer() != null:
		_update_state.set_key("core.parent.update.found", {"version": u.offer().version})
	elif u.stage() == UpdateService.Stage.CHECKING:
		_update_state.set_key("core.parent.update.checking")
	elif u.stage() == UpdateService.Stage.NONE and u.last_error() == &"":
		_update_state.set_key("core.parent.update.newest", {"version": u.current_version()})
	elif u.stage() == UpdateService.Stage.NONE:
		_update_state.set_key("core.parent.update.failed")
	else:
		_update_state.set_key("core.parent.update.current", {"version": u.current_version()})


func _build_danger() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Danger", "core.parent.danger.title", into)
	var body: Label = _wrap("core.parent.erase.desc")
	body.name = "EraseDesc"
	into[0].add_child(body)
	_erase_hold = ParentHoldButton.create("core.parent.erase.hold", ERASE_HOLD_MS, _services.clock, ERASE_SIZE, true)
	_erase_hold.name = "EraseHold"
	_erase_hold.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_erase_hold.held.connect(_on_erase_held)
	into[0].add_child(_erase_hold)
	_erase_note = _wrap("", &"CaptionLabel")
	_erase_note.name = "EraseNote"
	_erase_note.visible = false
	into[0].add_child(_erase_note)
	_refresh_danger_now(panel)
	return panel


func _build_records() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Records", "core.parent.records.title", into)
	var where: String = ""
	if _services.platform != null:
		where = ParentCornerModel.save_dir_display(_services.platform.get_user_data_dir_display())
	_save_path = _wrap_loc("core.parent.save.path", {"path": where})
	_save_path.name = "SavePath"
	_save_path.visible = not where.is_empty()
	into[0].add_child(_save_path)
	var keep: Label = _wrap("core.parent.save.copies", &"CaptionLabel")
	keep.name = "SaveCopies"
	into[0].add_child(keep)
	var info: Dictionary = ParentCornerModel.island_info(_services.modules.get_report() if _services.modules != null else null)
	_islands = _wrap_loc(String(info["key"]), info["args"] as Dictionary)
	_islands.name = "Islands"
	into[0].add_child(_islands)
	return panel


func _build_help() -> Control:
	var into: Array[VBoxContainer] = []
	var panel: PanelContainer = _box("Help", "core.parent.help.title", into)
	var l: Label = _wrap("core.parent.help.body", &"CaptionLabel")
	l.name = "HelpBody"
	into[0].add_child(l)
	return panel


## 관문을 지난 상태로 — 관문 단추를 2초 누른 끝(GateHold.held)과 같은 함수(화면 순회의 내용 상태 · 진단. 아이 입력 길은 꾹 누르기뿐)
func pass_gate() -> void:
	_unlock()


# ------------------------------------------------------------------------------------------------ 동작
func _unlock() -> void:
	if _unlocked:
		return
	_unlocked = true
	_gate.visible = false
	_content.visible = true
	_refresh_danger()
	_back.grab_focus()
	unlocked.emit()


func _on_back() -> void:
	if _ui != null:
		_ui.pop()


func _on_break_choice(minutes: int) -> void:
	if _services.settings == null:
		return
	_services.settings.set_value(&"parental", &"break_reminder_min", minutes)
	_refresh_break()


func _on_settings_changed(section: StringName) -> void:
	if section == &"parental":
		_refresh_break()
		if _update_on != null:
			_refresh_updates()


func _refresh_break() -> void:
	var current: int = 0
	if _services != null and _services.settings != null:
		current = int(_services.settings.get_settings().get_value("parental", "break_reminder_min"))
	for m: Variant in _break_buttons.keys():
		(_break_buttons[m] as Button).theme_type_variation = &"SelectedButton" if int(m) == current else &"SecondaryButton"


## 3초 꾹 → 확인 대화 상자(지워지는 것 + 보관 안내, 기본 포커스 = 취소)
func _on_erase_held() -> void:
	if _ui == null or not can_erase() or _erasing:
		return
	var dialog: Control = _ui.open_modal(&"confirm", {"title_key": "core.dialog.erase.title", "body_key": "core.parent.erase.body",
			"confirm_key": "core.dialog.erase.confirm", "cancel_key": "core.dialog.erase.cancel"})
	if dialog == null:
		return
	dialog.connect(&"confirmed", _on_erase_confirmed)
	dialog.connect(&"cancelled", _on_erase_cancelled)


func _on_erase_cancelled() -> void:
	if is_instance_valid(_erase_hold) and _erase_hold.is_visible_in_tree():
		_erase_hold.grab_focus()


func _on_erase_confirmed() -> void:
	if _erasing or not can_erase():
		return
	_erasing = true
	var r: Variant = reset_executor.call(_services)
	_erasing = false
	var ok: bool = r is Result and (r as Result).ok
	if not ok:
		if _ui != null:
			_ui.show_toast("core.ui.toast.erase_failed")
		_on_erase_cancelled()
		return
	if _ui != null:
		_ui.show_toast("core.ui.toast.erase_done")
	progress_erased.emit()
	_on_back()


## 지울 수 없는 까닭 키(없으면 "") — 메인 메뉴 위가 아님 · 저장을 쓸 수 없음
func _erase_block_reason() -> String:
	if _services == null or _services.save == null or _services.game == null:
		return "core.parent.erase.not_now"
	if not _services.save.is_loaded() or _services.save.is_read_only() or _services.save.is_save_unavailable():
		return "core.parent.erase.read_only"
	if _services.game.get_state() != GameState.Flow.MAIN_MENU:
		return "core.parent.erase.from_menu"
	return ""


func _refresh_danger() -> void:
	if _danger_box != null:
		_refresh_danger_now(_danger_box)


func _refresh_danger_now(panel: Control) -> void:
	if _erase_hold == null:
		return
	panel.visible = reset_executor.is_valid()
	var reason: String = _erase_block_reason()
	_erase_hold.disabled = reason != ""
	_erase_hold.focus_mode = Control.FOCUS_NONE if reason != "" else Control.FOCUS_ALL
	_erase_note.text = reason
	_erase_note.visible = reason != ""


func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	_set_margin(UiTokens.GAP_XL if mode == UIManager.LayoutMode.REGULAR else UiTokens.GAP_L)


func _set_margin(m: int) -> void:
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		_margin.add_theme_constant_override(side, m)


## ✔(채운 원 + 체크) / ○(빈 원) — 색 = 색 묶음(고대비를 따라감). 글로도 같은 뜻(끝낸 수)이 옆에 있다
class ObjectiveMark:
	extends Control

	var done: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED:
			queue_redraw()

	func _color(token: StringName, fallback: Color) -> Color:
		return get_theme_color(token, UiTokens.PALETTE_TYPE) if has_theme_color(token, UiTokens.PALETTE_TYPE) else fallback

	func _draw() -> void:
		var c := size * 0.5
		var r: float = minf(size.x, size.y) * 0.5 - 3.0
		if done:
			draw_circle(c, r, _color(&"go_green", UiTokens.GO_GREEN))
			var ink: Color = _color(&"ink", UiTokens.INK)
			draw_arc(c, r, 0.0, TAU, 32, ink, 2.0, true)
			var pts := PackedVector2Array([c + Vector2(-r * 0.45, 0.0), c + Vector2(-r * 0.1, r * 0.38), c + Vector2(r * 0.5, -r * 0.35)])
			draw_polyline(pts, ink, 4.0, true)
		else:
			draw_arc(c, r, 0.0, TAU, 32, _color(&"ink_soft", UiTokens.INK_SOFT), 3.0, true)
