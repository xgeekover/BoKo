class_name UpdateScreen
extends Control
## 「새 버전」 `update`(0.6.0 — ADR-0033 · 사용자 요청 2026-12-26) — 메인 메뉴 카드 · 보호자 공간에서 push, args {gate_passed}.
## 어른 확인(2초 꾹 — 보호자 공간과 같은 단추) → 무엇이 새로워졌나 · 받는 크기 · 기록은 그대로 → 「지금 바꾸기」 → 진행 막대 → 게임이 꺼졌다 새 버전으로 켜진다.
## 스스로 바꿀 수 없는 컴퓨터(맥 · 리눅스 · 쓸 수 없는 폴더)에서는 까닭과 할 일을 글로만 알린다 — 링크를 열지 않는다(REQ-SAFE-906 그대로).
## 뒤로 · Esc = 닫기(받는 중이면 그만둔다). 확인 · 풀기 · 다시 켜기 동안에는 닫히지 않는다(몇 초).

const GATE_HOLD_MS: int = 2000
const BUTTON := Vector2(400.0, 88.0)
const BACK_SIZE := Vector2(160.0, 64.0)
const TEXT_W: float = 760.0
const BAR_H: float = 40.0
const BADGE: float = 96.0
const BLOCKS: Dictionary = {&"not_here": "core.ui.update.block.not_here", &"read_only": "core.ui.update.block.read_only", &"no_space": "core.ui.update.block.no_space"}
const ERRORS: Dictionary = {&"download_failed": "core.ui.update.error.download_failed", &"bad_file": "core.ui.update.error.bad_file",
		&"no_space": "core.ui.update.error.no_space", &"start_failed": "core.ui.update.error.start_failed"}

var _services: AppServices = null
var _ui: UIManager = null
var _margin: MarginContainer = null
var _back: Button = null
var _gate: Control = null
var _hold: ParentHoldButton = null
var _content: Control = null
var _start: Button = null
var _stop: Button = null
var _bar: ProgressBar = null
var _state: LocText = null
var _note: Label = null
var _badge: Control = null
var _percent: int = -1


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	_margin = MarginContainer.new()
	_margin.name = "Margin"
	UiBuild.full_rect(_margin)
	add_child(_margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	_margin.add_child(col)
	var header: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	col.add_child(header)
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", BACK_SIZE)
	_back.name = "Back"
	UiBuild.set_icon(_back, "back", 40)
	_back.pressed.connect(_close)
	header.add_child(_back)
	var title: Label = UiBuild.label("core.ui.update.title", &"TitleLabel")
	title.name = "Title"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_gate = _build_gate()
	col.add_child(_gate)
	_content = _build_content()
	col.add_child(_content)
	_show_gate(not bool(args.get("gate_passed", false)))
	services.updates.changed.connect(_refresh)
	_refresh()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3)
		return
	if _gate.visible:
		_hold.grab_focus()
	else:
		_focus_first()


func handle_back() -> bool:
	_close()
	return true


## 관문을 지난 상태로(2초 누른 끝과 같은 함수 — 화면 순회 · 진단. 아이 입력 길은 꾹 누르기뿐)
func pass_gate() -> void:
	_show_gate(false)
	_focus_first()


func _process(_delta: float) -> void:
	if _services != null and _services.updates.stage() == UpdateService.Stage.DOWNLOADING:
		_show_progress()


# ------------------------------------------------------------------------------------------------ 만들기
func _card(node_name: String, icon: String, into: Array[VBoxContainer]) -> Control:
	var center := CenterContainer.new()
	center.name = node_name
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var card := PanelContainer.new()
	card.theme_type_variation = &"CardPanel"
	center.add_child(card)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	box.add_child(RoundBadge.with_icon(load(UiBuild.UI_ICON_DIR + icon + ".svg") as Texture2D, BADGE, &"sunny", &"line_yellow", 0.66))
	into.append(box)
	return center


static func _line(key: String, node_name: String, variation: StringName) -> Label:
	var l: Label = UiBuild.wrap_label(key, variation, TEXT_W)
	l.name = node_name
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _build_gate() -> Control:
	var into: Array[VBoxContainer] = []
	var center: Control = _card("Gate", "face", into)
	into[0].add_child(_line("core.ui.update.gate", "GateBody", &"BodyLabel"))
	_hold = ParentHoldButton.create("core.parent.gate.hold", GATE_HOLD_MS, _services.clock, BUTTON)
	_hold.name = "GateHold"
	_hold.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hold.held.connect(pass_gate)
	into[0].add_child(_hold)
	into[0].add_child(_line("core.parent.gate.tip", "GateTip", &"CaptionLabel"))
	return center


func _build_content() -> Control:
	var into: Array[VBoxContainer] = []
	var center: Control = _card("Content", "package", into)
	var box: VBoxContainer = into[0]
	_badge = box.get_child(0) as Control
	var offer: UpdateOffer = _services.updates.offer()
	var versions: LocText = UiBuild.loc_text("core.ui.update.versions", {"from": _services.updates.current_version(), "to": offer.version if offer != null else ""}, &"HeadingLabel")
	versions.name = "Versions"
	versions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(versions)
	if offer != null:
		for line: String in offer.notes_for(_services.localization.get_locale()):
			var l: Label = _line("", "News", &"BodyLabel")
			l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED        # 인터넷에서 온 글 — 번역 키로 읽지 않는다
			l.text = "· " + line
			l.autowrap_mode = TextServer.AUTOWRAP_OFF                       # 세 줄까지 · 한 줄씩 — 긴 소식이 단추를 화면 밖으로 밀지 않는다
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			box.add_child(l)
	box.add_child(_line("core.ui.update.keep", "Keep", &"CaptionLabel"))
	_bar = ProgressBar.new()
	_bar.name = "Bar"
	_bar.custom_minimum_size = Vector2(TEXT_W, BAR_H)
	_bar.max_value = 1.0
	_bar.show_percentage = false
	box.add_child(_bar)
	_state = UiBuild.loc_text("core.ui.update.size", {"mb": offer.size_mb() if offer != null else 0}, &"BodyLabel")
	_state.name = "State"
	_state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_state)
	_note = _line("", "Note", &"BodyLabel")
	box.add_child(_note)
	_start = UiBuild.button("core.ui.update.start", &"PrimaryButton", BUTTON)
	_start.name = "StartUpdate"
	UiBuild.set_icon(_start, "download", 48)
	_start.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_start.pressed.connect(_on_start)
	box.add_child(_start)
	_stop = UiBuild.button("core.ui.update.stop", &"SecondaryButton", BUTTON)
	_stop.name = "StopUpdate"
	UiBuild.set_icon(_stop, "stop", 48)
	_stop.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_stop.pressed.connect(_on_stop)
	box.add_child(_stop)
	return center


# ------------------------------------------------------------------------------------------------ 동작
func _show_gate(on: bool) -> void:
	_gate.visible = on
	_content.visible = not on


func _on_start() -> void:
	if _services.updates.start():
		_focus_first()


func _on_stop() -> void:
	_services.updates.cancel()
	_focus_first()


func _close() -> void:
	var at: UpdateService.Stage = _services.updates.stage()
	if at == UpdateService.Stage.UNPACKING or at == UpdateService.Stage.RESTARTING:
		return
	_services.updates.cancel()
	if _ui != null:
		_ui.pop()


func _refresh() -> void:
	var at: UpdateService.Stage = _services.updates.stage()
	var block: StringName = _services.updates.block_reason() if at == UpdateService.Stage.OFFER else &""
	var error: StringName = _services.updates.last_error()
	var had: bool = is_inside_tree() and get_viewport().gui_get_focus_owner() == null
	_bar.visible = at == UpdateService.Stage.DOWNLOADING or at == UpdateService.Stage.UNPACKING or at == UpdateService.Stage.RESTARTING
	_start.visible = at == UpdateService.Stage.OFFER and block == &""
	_stop.visible = at == UpdateService.Stage.DOWNLOADING
	_state.visible = block == &""
	_badge.visible = at == UpdateService.Stage.OFFER and block == &"" and error == &""   # 까닭 · 진행 막대를 적을 자리
	_note.visible = at == UpdateService.Stage.OFFER and (block != &"" or error != &"")
	if _note.visible:
		_note.text = String(BLOCKS.get(block, BLOCKS[&"not_here"])) if block != &"" else String(ERRORS.get(error, ERRORS[&"start_failed"]))
	_back.disabled = at == UpdateService.Stage.UNPACKING or at == UpdateService.Stage.RESTARTING
	_percent = -1
	match at:
		UpdateService.Stage.DOWNLOADING:
			_show_progress()
		UpdateService.Stage.UNPACKING:
			_bar.value = 1.0
			_state.set_key("core.ui.update.unpacking")
		UpdateService.Stage.RESTARTING:
			_bar.value = 1.0
			_state.set_key("core.ui.update.restarting")
		_:
			var offer: UpdateOffer = _services.updates.offer()
			_state.set_key("core.ui.update.size", {"mb": offer.size_mb() if offer != null else 0})
	if had and _content.visible:
		_focus_first()


func _show_progress() -> void:
	var ratio: float = _services.updates.progress()
	_bar.value = ratio
	var percent: int = floori(ratio * 100.0)
	if percent != _percent:
		_percent = percent
		_state.set_key("core.ui.update.downloading", {"percent": percent})


func _focus_first() -> void:
	for b: Button in [_start, _stop, _back]:
		if b.is_visible_in_tree() and not b.disabled:
			b.grab_focus()
			return


func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		_margin.add_theme_constant_override(side, UiTokens.GAP_XL if mode == UIManager.LayoutMode.REGULAR else UiTokens.GAP_L)
