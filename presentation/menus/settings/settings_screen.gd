extends Control
## 설정 `settings`(WF-11 §1 — **P1 최소: 소리·언어**). 화면·보기 편하게·게임·보호자·정보 탭과 「기본값으로」는 P4·P6(N-E11).
## - 언어: 카드 2개("한국어" / "English" — 각 언어 자기 이름). 누르면 **즉시** 바뀐다(SettingsService.set_locale → LocalizationManager →
##   자동 번역, REQ-L10N-005) + 토스트 "언어를 바꿨어요". 되돌리기 버튼이 붙은 5초 토스트는 P4(N-E11).
## - 소리: 슬라이더 4개(0~100 표시, 0.0~1.0 저장). WF-11 §1 "모든 변경은 즉시 반영 + 500 ms 디바운스 저장":
##   손잡이를 움직이면 **바로** UIManager.preview_audio → AudioManager.preview_volume(미리 듣기 — 저장 전, 수정 라운드 B-03),
##   저장은 500 ms 디바운스 뒤 SettingsService.set_value(&"audio", key, v) → settings_changed(&"audio")로 AudioManager가 같은 값을 다시 건다.
## - 저장 실패(WF-11 §1 "저장 실패 → 토스트(보호자용)"): set_value·set_locale 결과 경고 `settings_write_failed`(값은 메모리에 적용된 채
##   ok — ARCHITECTURE §5.14 SettingsService)를 버리지 않고 보호자용 토스트 `core.ui.toast.save_failed`(10 s)로 — 이 화면을 연 동안 1번.
## - 닫기(← · Esc) = T15 set_overlay(SETTINGS, false) → UIManager가 이 화면을 뺀다. 닫을 때·화면이 빠질 때(teardown)·앱 종료(T16 —
##   App이 request_quit 전에 UIManager.flush_pending → flush_pending())에 기다리던 값을 바로 저장한다.

const TAB_SIZE := Vector2(280.0, 80.0)
const CARD_SIZE := Vector2(400.0, 160.0)
const SLIDER_WIDTH: float = 480.0
const SAVE_DEBOUNCE_SEC: float = 0.5
const AUDIO_KEYS: Array[String] = ["master", "music", "sfx", "voice"]
const LOCALES: Array[String] = ["ko", "en"]

var _services: AppServices = null
var _pages: Dictionary = {}          # tab id → Control
var _tabs: Dictionary = {}           # tab id → Button
var _sliders: Dictionary = {}        # audio key → HSlider
var _values: Dictionary = {}         # audio key → Label
var _cards: Dictionary = {}          # locale → Button
var _dirty_audio: Dictionary = {}    # audio key → float(0~1)
var _timer: Timer = null
var _back: Button = null
var _ui: UIManager = null
var _write_fail_shown: bool = false


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	var margin := MarginContainer.new()
	UiBuild.full_rect(margin)
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		margin.add_theme_constant_override(side, UiTokens.GAP_XL)
	add_child(margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	margin.add_child(col)
	var header: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	col.add_child(header)
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", Vector2(160.0, 64.0))
	_back.name = "Back"
	_back.pressed.connect(_on_back)
	header.add_child(_back)
	var title: Label = UiBuild.label("core.ui.settings.title", &"TitleLabel")
	title.name = "Title"
	header.add_child(title)
	var body: HBoxContainer = UiBuild.hbox(UiTokens.GAP_XL)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)
	var tab_col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	body.add_child(tab_col)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"CardPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(panel)
	var stack := Control.new()
	panel.add_child(stack)
	_add_tab(tab_col, stack, &"sound", "core.settings.tab.sound", _build_sound())
	_add_tab(tab_col, stack, &"language", "core.settings.tab.language", _build_language())
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = SAVE_DEBOUNCE_SEC
	_timer.timeout.connect(_flush_audio)
	add_child(_timer)
	services.events.settings_changed.connect(_on_settings_changed)
	_select_tab(&"sound")
	_refresh()


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_back.grab_focus()


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func handle_back() -> bool:
	_on_back()
	return true


func teardown() -> void:
	_flush_audio()


## T16 직전(App → UIManager.flush_pending) — 디바운스로 기다리던 음량을 지금 저장한다.
func flush_pending() -> void:
	_flush_audio()


func select_tab(tab: StringName) -> void:
	_select_tab(tab)


## 테스트·디버그 런처용 — 언어 카드를 누른 것과 같다.
func press_locale(locale: String) -> void:
	_on_locale_pressed(locale)


func _add_tab(tab_col: VBoxContainer, stack: Control, tab: StringName, key: String, page: Control) -> void:
	var b: Button = UiBuild.button(key, &"SecondaryButton", TAB_SIZE)
	b.name = "Tab_" + String(tab)
	b.pressed.connect(_select_tab.bind(tab))
	tab_col.add_child(b)
	_tabs[tab] = b
	page.name = "Page_" + String(tab)
	page.visible = false
	stack.add_child(page)
	_pages[tab] = page


func _build_sound() -> Control:
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	for k: String in AUDIO_KEYS:
		var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
		var name_label: Label = UiBuild.label("core.settings.audio." + k, &"BodyLabel")
		name_label.custom_minimum_size = Vector2(200.0, 64.0)
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(name_label)
		var s := HSlider.new()
		s.name = "Slider_" + k
		s.min_value = 0.0
		s.max_value = 100.0
		s.step = 1.0
		s.custom_minimum_size = Vector2(SLIDER_WIDTH, 64.0)
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s.value_changed.connect(_on_slider.bind(k))
		row.add_child(s)
		var val := Label.new()
		val.theme_type_variation = &"BodyLabel"
		val.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		val.custom_minimum_size = Vector2(64.0, 64.0)
		val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(val)
		_sliders[k] = s
		_values[k] = val
		v.add_child(row)
	return v


func _build_language() -> Control:
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	for loc: String in LOCALES:
		var card: Button = UiBuild.button("core.settings.language." + loc, &"SecondaryButton", CARD_SIZE)
		card.name = "Locale_" + loc
		card.pressed.connect(_on_locale_pressed.bind(loc))
		row.add_child(card)
		_cards[loc] = card
	v.add_child(row)
	var desc: Label = UiBuild.wrap_label("core.settings.language.desc", &"CaptionLabel", 2.0 * CARD_SIZE.x)
	v.add_child(desc)
	return v


func _select_tab(tab: StringName) -> void:
	for t: Variant in _pages.keys():
		(_pages[t] as Control).visible = t == tab
		(_tabs[t] as Button).theme_type_variation = &"SelectedButton" if t == tab else &"SecondaryButton"


func _refresh() -> void:
	var s: SettingsData = _services.settings.get_settings()
	for k: String in AUDIO_KEYS:
		var v: float = float(_dirty_audio.get(k, s.get_value("audio", k)))
		var slider: HSlider = _sliders[k]
		slider.set_value_no_signal(roundf(v * 100.0))
		(_values[k] as Label).text = str(int(roundf(v * 100.0)))
	var current: String = _services.localization.get_locale()
	for loc: String in LOCALES:
		(_cards[loc] as Button).theme_type_variation = &"SelectedButton" if loc == current else &"SecondaryButton"


func _on_slider(value: float, key: String) -> void:
	var v: float = clampf(value / 100.0, 0.0, 1.0)
	_dirty_audio[key] = v
	(_values[key] as Label).text = str(int(value))
	if _ui != null:
		_ui.preview_audio(StringName(key), v)   # 즉시 반영(미리 듣기) — 저장은 디바운스
	_timer.start()


func _flush_audio() -> void:
	if _dirty_audio.is_empty() or _services == null:
		return
	if _timer != null:
		_timer.stop()
	var pending: Dictionary = _dirty_audio.duplicate()
	_dirty_audio.clear()
	for k: Variant in pending.keys():
		_report_write_failure(_services.settings.set_value(&"audio", StringName(k), float(pending[k])))


func _on_locale_pressed(locale: String) -> void:
	if _services.localization.get_locale() == locale:
		return
	var r: Result = _services.settings.set_locale(locale)
	if r.ok:
		_services.events.toast_requested.emit("core.ui.toast.language_changed", {})
	_report_write_failure(r)
	_refresh()


## 결과 경고 settings_write_failed → 보호자용 토스트(이 화면을 연 동안 1번 — 손잡이를 끄는 동안 쌓이지 않게)
func _report_write_failure(r: Result) -> void:
	if r == null or _write_fail_shown:
		return
	for w: BokoError in r.warnings:
		if w != null and w.code == &"settings_write_failed":
			_write_fail_shown = true
			if _ui != null:
				_ui.show_toast("core.ui.toast.save_failed", {}, UiTokens.TOAST_LONG_SEC)
			else:
				_services.events.toast_requested.emit("core.ui.toast.save_failed", {})
			return


func _on_settings_changed(_section: StringName) -> void:
	_refresh()


func _on_back() -> void:
	_flush_audio()
	_services.game.set_overlay(GameState.Overlay.SETTINGS, false)
