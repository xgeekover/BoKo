extends Control
## 설정 `settings`(WF-11 §1). **P1 최소(소리·언어)** → **P4 전체(P4-U 단계 3)**: 탭 🔊 소리 · 🖥 화면 · 🌐 언어 · 👀 보기 편하게 · 🎮 게임 · ℹ 정보
## · (P6-I0 CR-PC-4) 👪 보호자(보호자 공간으로 가는 단추 하나 — WF-11 §1 표, `ui.push(&"parent_corner", {})` · 탭은 UIManager에 그 화면이 있을 때만 보임 — D-061). 탭마다 「기본값으로」(확인 대화 상자 — 그 탭에 보이는 값만
## DATA_MODEL §12.4 기본값으로, 언어·정보 탭은 없음). 주 행동 없음(UX-A06 NO_PRIMARY — WF-11).
## - 소리: 슬라이더 4개(0~100 표시, 0.0~1.0 저장). WF-11 §1 "모든 변경은 즉시 반영 + 500 ms 디바운스 저장": 손잡이를 움직이면 **바로**
##   UIManager.preview_audio → AudioManager.preview_volume(미리 듣기 — 저장 전, 수정 라운드 B-03), 저장은 500 ms 디바운스 뒤
##   SettingsService.set_value(&"audio", key, v) → settings_changed(&"audio")로 AudioManager가 같은 값을 다시 건다.
## - 화면: 창/전체 화면 · UI 크기 [자동][보통][크게][아주 크게](D-036 — 실제 = max(자동, 수동). 수동 값이 이 창의 자동 배율보다 작으면
##   "이 창에서는 이미 이 크기예요" 한 줄 — WF-11) · 품질 낮음/보통/높음 · 수직 동기화 · 최대 FPS 30/60/120. 창·동기화·FPS는 고르는 즉시
##   PlatformPort.apply_display(부팅 때 SettingsService.apply_all과 같은 호출), UI 크기는 UIManager가 settings_changed(display)로 다시 잰다.
## - 언어: 카드 2개("한국어" / "English" — 각 언어 자기 이름). 누르면 **즉시** 바뀐다(SettingsService.set_locale — REQ-L10N-005) + **5초 되돌리기
##   토스트**(UIManager.show_action_toast — 새 언어로 "언어를 바꿨어요 · <원래 언어 이름>" + 「↶ 되돌리기」, UI_UX_SPEC §9.2-5·§10.2). 되돌리기 =
##   SettingsService.set_locale(원래 값) — 이 화면이 닫혀도 된다(Callable이 SettingsService를 쥔다).
## - 보기 편하게: 움직임 줄이기 · 글자 크기(보통/크게) · (P6-AX) 고대비 · 색 무늬 · 읽어 주기(**이 기기에 지금 언어의 운영체제 음성이 없으면 줄·설명을
##   숨긴다** — SP-1 · U-UX-14, 언어를 바꾸면 다시 판정. (Core 다음 PATCH BUG-0089) 음성 목록은 이 탭을 볼 때만 묻는다 — 여는 틀에 묻지 않음. 같은 언어로
##   다시 물어도 운영체제에는 가지 않는다 — 음성 어댑터가 기억(BUG-0095)). (Core 0.3.4 BUG-0101) 앱 창이 포커스를 다시 얻으면(운영체제 음성을 깔고 돌아옴) 이 탭을
##   보고 있을 때 줄을 다시 판정한다 — 어댑터가 "음성 없음" 기억을 잊은 뒤(창 신호를 미뤄 받음), 탭을 다시 열지 않아도 줄이 나타난다. 게임: 실행 속도(0.5~3.0) · 실행 번호 보이기 · 힌트 권하기(끔/1~5번 실패 뒤) · 창을 떠나면
##   멈추기. 소리 탭 끝: (P6-AX) 자동 음소거(audio.mute_when_unfocused — 창을 떠나면 소리 끄기). 각 항목 아래 한 줄 설명(core.settings.<item>.desc — 22 px).
##   **아직 쓰는 곳이 없는 설정은 보이지 않는다**(눌러도 아무 일이 없는 스위치를 두지 않는다 — PHASE4_NOTES_U N-U04): 클릭으로 집기(편집기)·
##   지나온 길 보이기(퍼즐)·카메라 돌리기·쉬는 시간 알림(P6 단계 1a 지시 — 계속 숨김).
## - 정보: 제품명 · 버전 · 만든 곳·약속(광고·결제·인터넷 없음) — **글만, 링크 없음**(D-023). (P6-F3 BUG-0084 — WF-11 §1 표 "만든 사람·폰트
##   라이선스(OFL 전문 보기), 서드파티 목록") 「만든 사람들」 = 대장 `assets/THIRD_PARTY.md`의 출처를 아이·보호자 말로(글꼴 · 효과음 · 음악 · 자체 제작 ·
##   엔진 — core.settings.info.credit.*) · 「라이선스 전문」 = 「전문 보기」 단추를 누르면(처음 누를 때 만든다) 글꼴 OFL 원문 두 개를 **빌드 안의 그
##   `.txt` 파일 그대로**(내보내기 include_filter — 자산 검사 LICENSE_NOT_EXPORTED가 지킨다) + 엔진 MIT 원문(Engine.get_license_text — 엔진
##   실행 파일 안) 보인다. 원문은 번역하지 않는다(자동 번역 끔). 쪽 전체가 키보드로 넘어간다: 이 탭의 쪽(InfoScroll)은 Tab 정지점이고
##   ↑↓·PageUp/PageDown으로 넘기며, 안쪽 단추에 초점이 있어도 PageUp/PageDown은 쪽을 넘긴다. 오프라인(파일·엔진 안의 글만).
## - 저장 실패(WF-11 §1 "저장 실패 → 토스트(보호자용)"): set_value·set_locale 결과 경고 `settings_write_failed`(값은 메모리에 적용된 채
##   ok — ARCHITECTURE §5.14 SettingsService)를 버리지 않고 보호자용 토스트 `core.ui.toast.save_failed`(10 s)로 — 이 화면을 연 동안 1번.
## - 닫기(← · Esc) = T15 set_overlay(SETTINGS, false) → UIManager가 이 화면을 뺀다. 닫을 때·화면이 빠질 때(teardown)·앱 종료(T16 —
##   App이 request_quit 전에 UIManager.flush_pending → flush_pending())에 기다리던 값을 바로 저장한다.

const TAB_SIZE_REGULAR := Vector2(280.0, 80.0)
const TAB_SIZE_COMPACT := Vector2(240.0, 64.0)
const CARD_SIZE := Vector2(372.0, 128.0)   # (그림 다듬기) 두 언어 카드가 나란히(Compact 카드 안 폭)
const SLIDER_WIDTH: float = 480.0
## 게임 탭 실행 속도 슬라이더(소리 슬라이더의 3/4)
const SPEED_SLIDER_WIDTH: float = SLIDER_WIDTH * 0.75
## (BUG-0093) 카드 안쪽이 좁을 때 슬라이더가 줄어드는 하한(트랙이 쓸 만한 길이 — 손잡이 히트 64의 2.5배)
const SLIDER_MIN_WIDTH: float = 160.0
const LABEL_WIDTH: float = 240.0
const CHOICE_SIZE := Vector2(120.0, 64.0)
const DEFAULTS_SIZE := Vector2(240.0, 64.0)
const SAVE_DEBOUNCE_SEC: float = 0.5
const AUDIO_KEYS: Array[String] = ["master", "music", "sfx", "voice"]
const LOCALES: Array[String] = ["ko", "en"]
const ICON_DIR: String = "res://assets/ui/icons/ui/"
## 탭 순서(WF-11 — 보호자 탭은 P6) · 아이콘
const TABS: Array[StringName] = [&"sound", &"display", &"language", &"accessibility", &"gameplay", &"parent", &"info"]
const TAB_ICONS: Dictionary = {&"sound": "sound", &"display": "display", &"language": "globe", &"accessibility": "eye",
		&"gameplay": "game", &"parent": "face", &"info": "info"}
## (P6-I0 CR-PC-4) 보호자 탭의 목적지(UI_UX_SPEC §2.1 `parent_corner` 입구 둘째)
const PARENT_SCREEN: StringName = &"parent_corner"
const PARENT_BUTTON_SIZE := Vector2(320.0, 72.0)
## 「기본값으로」가 돌리는 값(탭 → [절, 키]) — 그 탭에 보이는 것만
const DEFAULT_KEYS: Dictionary = {
	&"sound": [["audio", "master"], ["audio", "music"], ["audio", "sfx"], ["audio", "voice"], ["audio", "mute_when_unfocused"]],
	&"display": [["display", "window_mode"], ["display", "ui_scale_auto"], ["display", "ui_scale"],
			["display", "quality"], ["display", "quality_auto"],   # 자동을 뒤에 — quality를 쓰면 자동이 꺼진다(SettingsData.ends_auto)
			["display", "vsync"], ["display", "max_fps"]],
	&"accessibility": [["accessibility", "reduce_motion"], ["accessibility", "text_size"], ["accessibility", "high_contrast"],
			["accessibility", "color_patterns"], ["accessibility", "read_aloud"]],   # read_aloud = 보일 때만(_apply_defaults)
	&"gameplay": [["gameplay", "execution_speed"], ["gameplay", "show_step_numbers"], ["gameplay", "offer_hints_after_failures"],
			["gameplay", "auto_pause_on_focus_loss"]],
}
const UI_SCALES: Array[float] = [1.0, 1.25, 1.5]
## (P6-F3 BUG-0084) 정보 탭 「만든 사람들」 줄(차례 — 글 키 core.settings.info.<이것>) · 「라이선스 전문」 원문(id · 보이는 이름 · 빌드 안 파일, 없으면 엔진)
const CREDIT_KEYS: Array[String] = ["fonts.desc", "credit.jua.desc", "credit.pretendard.desc", "credit.sfx.desc", "credit.music.desc",
		"credit.music_loop.desc", "credit.self.desc", "credit.engine.desc"]
const LICENSE_SOURCES: Array[Dictionary] = [
	{"id": "jua", "name": "Jua", "file": "res://assets/fonts/Jua-OFL.txt"},
	{"id": "pretendard", "name": "Pretendard", "file": "res://assets/fonts/Pretendard-LICENSE.txt"},
	{"id": "godot", "name": "Godot Engine", "file": ""},
]
const FPS_CHOICES: Array[int] = [30, 60, 120]

var _services: AppServices = null
var _pages: Dictionary = {}          # tab id → Control(ScrollContainer)
var _tabs: Dictionary = {}           # tab id → Button
var _sliders: Dictionary = {}        # audio key → HSlider
var _values: Dictionary = {}         # audio key → Label
var _cards: Dictionary = {}          # locale → Button
var _choices: Array[Dictionary] = [] # {section, key, buttons: {value 문자열 → Button}, read: Callable}
var _dirty_audio: Dictionary = {}    # audio key → float(0~1)
var _timer: Timer = null
var _back: Button = null
var _defaults: Button = null
var _speed: HSlider = null
var _speed_dragging: bool = false
var _at_least_auto: Label = null
var _ui: UIManager = null
var _write_fail_shown: bool = false
var _tab: StringName = &"sound"
var _read_aloud_parts: Array[Control] = []   # 읽어 주기 줄 + 설명(음성이 없으면 숨김 — SP-1)
var _parent_button: Button = null             # (P6-I0) 👪 보호자 공간으로
var _licenses_button: Button = null           # (P6-F3) 정보 탭 「전문 보기」/「전문 접기」
var _licenses: VBoxContainer = null           # (P6-F3) 라이선스 원문 묶음(처음 펼칠 때 채움)
var _stack: Control = null                    # 쪽 자리(카드 안쪽 — Pages)
var _fit_sliders: Array[Dictionary] = []      # (BUG-0093) {slider, row, tab, max} — 카드 안쪽 폭에 맞춰 줄이는 슬라이더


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
	_set_icon(_back, "back")
	_back.pressed.connect(_on_back)
	header.add_child(_back)
	var title: Label = UiBuild.label("core.ui.settings.title", &"TitleLabel")
	title.name = "Title"
	header.add_child(title)
	var body: HBoxContainer = UiBuild.hbox(UiTokens.GAP_XL)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)
	var tab_col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	tab_col.name = "Tabs"
	body.add_child(tab_col)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"CardPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(panel)
	var panel_col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	panel.add_child(panel_col)
	var stack := Control.new()
	stack.name = "Pages"
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_col.add_child(stack)
	_stack = stack
	_defaults = UiBuild.button("core.settings.defaults", &"SecondaryButton", DEFAULTS_SIZE)
	_defaults.name = "Defaults"
	_set_icon(_defaults, "reset")
	_defaults.size_flags_horizontal = Control.SIZE_SHRINK_END
	_defaults.pressed.connect(_on_defaults)
	panel_col.add_child(_defaults)
	_add_tab(tab_col, stack, &"sound", _build_sound())
	_add_tab(tab_col, stack, &"display", _build_display())
	_add_tab(tab_col, stack, &"language", _build_language())
	_add_tab(tab_col, stack, &"accessibility", _build_accessibility())
	_add_tab(tab_col, stack, &"gameplay", _build_gameplay())
	_add_tab(tab_col, stack, &"parent", _build_parent())
	_add_tab(tab_col, stack, &"info", _build_info(), true)
	stack.resized.connect(_fit_slider_widths)
	for f: Dictionary in _fit_sliders:
		var page: ScrollContainer = _pages[f["tab"]] as ScrollContainer
		if not page.sort_children.is_connected(_fit_slider_widths):
			page.sort_children.connect(_fit_slider_widths)   # 세로 막대가 나타나거나 숨으면 다시(쪽 안 폭이 바뀐다)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = SAVE_DEBOUNCE_SEC
	_timer.timeout.connect(_flush_audio)
	add_child(_timer)
	services.events.settings_changed.connect(_on_settings_changed)
	services.events.locale_changed.connect(_on_locale_changed)   # (P6-AX) 읽어 주기 줄 = 그 언어 음성 유무로 다시 판정
	_select_tab(&"sound")
	_refresh()


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_back.grab_focus()
	var win: Window = get_window()
	if win != null and not win.focus_entered.is_connected(_on_window_focus_entered):
		win.focus_entered.connect(_on_window_focus_entered, CONNECT_DEFERRED)   # (BUG-0101) 어댑터가 먼저 잊은 뒤(미룸)


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())
	_refresh_parent_tab()


## (P6-I0 CR-PC-4) 보호자 탭의 「보호자 공간」 단추(시험·진단 — 탭이 숨으면 null 아님, visible로 본다)
func get_parent_button() -> Button:
	return _parent_button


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


func get_tab() -> StringName:
	return _tab


func get_tab_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for t: StringName in TABS:
		if _tabs.has(t) and (_tabs[t] as Button).visible:
			out.append(t)
	return out


## 테스트·디버그 런처용 — 언어 카드를 누른 것과 같다.
func press_locale(locale: String) -> void:
	_on_locale_pressed(locale)


## 테스트용 — 선택 버튼(절·키·값 문자열)을 누른 것과 같다. 없으면 false
func press_choice(section: String, key: String, value: String) -> bool:
	for row: Dictionary in _choices:
		if String(row["section"]) == section and String(row["key"]) == key:
			var b: Button = (row["buttons"] as Dictionary).get(value, null) as Button
			if b != null:
				b.pressed.emit()
				return true
	return false


## 테스트용 — 지금 고른(SelectedButton) 값 문자열
func selected_choice(section: String, key: String) -> String:
	for row: Dictionary in _choices:
		if String(row["section"]) == section and String(row["key"]) == key:
			var buttons: Dictionary = row["buttons"]
			for v: Variant in buttons.keys():
				if (buttons[v] as Button).theme_type_variation == &"SelectedButton":
					return String(v)
	return ""


## 테스트용 — 「기본값으로」 확인 대화 상자의 「돌리기」를 누른 것과 같다(지금 탭)
func apply_defaults_now() -> void:
	_apply_defaults(_tab)


func get_defaults_button() -> Button:
	return _defaults


func is_at_least_auto_shown() -> bool:
	return _at_least_auto != null and _at_least_auto.visible


## (P6-F3) 정보 탭 「라이선스 전문」을 펼치기/접기(「전문 보기」를 누른 것과 같다 — 시험·진단)
func set_licenses_shown(on: bool) -> void:
	if on and _licenses.get_child_count() == 0:
		_build_licenses()
	_licenses.visible = on
	_licenses_button.text = "core.settings.info.licenses.hide" if on else "core.settings.info.licenses.show"
	_set_icon(_licenses_button, "fold" if on else "list")


func get_licenses_button() -> Button:
	return _licenses_button


## (P6-F3) 라이선스 원문 하나(LICENSE_SOURCES의 id) — 빌드 안 파일 글 그대로(끝 빈 줄만 뺌), 엔진은 Engine.get_license_text(). 없으면 ""
static func license_text(id: String) -> String:
	for src: Dictionary in LICENSE_SOURCES:
		if String(src["id"]) != id:
			continue
		var file: String = String(src["file"])
		if file.is_empty():
			return Engine.get_license_text().strip_edges(false, true)
		return FileAccess.get_file_as_string(file).strip_edges(false, true) if FileAccess.file_exists(file) else ""
	return ""


## (P6-AX) 읽어 주기를 이 기기·지금 언어에서 쓸 수 있는가(SP-1: 포트 있음 · 음성 ≥ 1) — 아니면 설정 줄을 숨긴다.
## (BUG-0095) 운영체제 음성 목록(한 번에 수십 ms — PHASE7_NOTES_O2.md 3절, 참고)은 음성 어댑터가 언어별로 기억한다 — 이 화면은 따로 기억하지 않는다
func is_read_aloud_available() -> bool:
	if _services == null or _services.speech == null or _services.localization == null:
		return false
	return not _services.speech.list_voices(_services.localization.get_locale()).is_empty()


## (BUG-0089) 읽어 주기 줄 · 설명을 다시 판정 — 그 줄이 있는 「보기 편하게」 탭을 볼 때만(다른 탭에서는 그 쪽이 숨어 있다). 전에는 화면을 열 때(소리 탭)와
## 값이 바뀔 때마다 음성 목록을 물어 여는 틀이 그만큼 길었다. 판정 전 줄은 숨김
func _refresh_read_aloud() -> void:
	if _read_aloud_parts.is_empty() or _tab != &"accessibility":
		return
	var speech_ok: bool = is_read_aloud_available()
	for c: Control in _read_aloud_parts:
		c.visible = speech_ok


# ------------------------------------------------------------------------------------------------ 탭·쪽
## keys = 쪽이 Tab 정지점이고 키로 넘어간다(InfoScroll — 글이 긴 정보 탭)
func _add_tab(tab_col: VBoxContainer, stack: Control, tab: StringName, page: Control, keys: bool = false) -> void:
	var b: Button = UiBuild.button("core.settings.tab." + String(tab), &"SecondaryButton", TAB_SIZE_REGULAR)
	b.name = "Tab_" + String(tab)
	_set_icon(b, String(TAB_ICONS.get(tab, "")))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(_select_tab.bind(tab))
	tab_col.add_child(b)
	_tabs[tab] = b
	var scroll: ScrollContainer = null
	if keys:
		scroll = InfoScroll.new()
	else:
		scroll = ScrollContainer.new()
	scroll.name = "Page_" + String(tab)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	UiBuild.full_rect(scroll)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	scroll.visible = false
	stack.add_child(scroll)
	_pages[tab] = scroll


func _select_tab(tab: StringName) -> void:
	if not _pages.has(tab):
		return
	_tab = tab
	for t: Variant in _pages.keys():
		(_pages[t] as Control).visible = t == tab
		(_tabs[t] as Button).theme_type_variation = &"SelectedButton" if t == tab else &"SecondaryButton"
	_defaults.visible = DEFAULT_KEYS.has(tab)
	_refresh_read_aloud()


## (Core 다음 PATCH BUG-0093) 슬라이더 폭 = min(정한 폭, 카드 안쪽 폭 − 세로 막대 − 그 줄의 다른 칸) · 하한 SLIDER_MIN_WIDTH. 큰 글자 · 긴 번역으로 탭 줄이
## 넓어져 카드 안쪽이 좁아지면(xx · large 1280×720 — 704) 고정 폭 슬라이더 줄(소리 · 실행 속도)이 쪽을 카드 밖으로 밀었다. 넓을 때는 정한 폭 그대로
## (WF-11 트랙 480). 다시 재는 때 = 카드 안쪽 크기 · 그 쪽 다시 놓기(세로 막대) — 슬라이더 폭은 줄 높이를 바꾸지 않아 되먹임이 없다(같은 값이면 그대로)
func _fit_slider_widths() -> void:
	if _stack == null:
		return
	for f: Dictionary in _fit_sliders:
		var s: HSlider = f["slider"]
		var row: Control = f["row"]
		var page: ScrollContainer = _pages.get(f["tab"]) as ScrollContainer
		var bar: VScrollBar = page.get_v_scroll_bar() if page != null else null
		var room: float = _stack.size.x - (bar.get_combined_minimum_size().x if bar != null and bar.visible else 0.0)
		var others: float = row.get_combined_minimum_size().x - s.get_combined_minimum_size().x
		var w: float = clampf(room - others, SLIDER_MIN_WIDTH, float(f["max"]))
		if not is_equal_approx(s.custom_minimum_size.x, w):
			s.custom_minimum_size = Vector2(w, s.custom_minimum_size.y)


func _build_sound() -> Control:
	# (P6-AX) 줄 간격 GAP_M — 자동 음소거 줄까지 5줄이 Compact 1280×720(큰 글자 포함)에서 넘기지 않고 다 보이게(UX-H13 히트 영역 — 접힌 자리에 걸린 단추 0)
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	for k: String in AUDIO_KEYS:
		var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
		var name_label: Label = UiBuild.label("core.settings.audio." + k, &"BodyLabel")
		name_label.custom_minimum_size = Vector2(200.0, 64.0)
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # (P4-I2 uxfix 6) 긴 이름(xx·큰 글자)은 200 칸에서 줄바꿈 — 줄이 화면 밖으로 밀리지 않게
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
		_fit_sliders.append({"slider": s, "row": row, "tab": &"sound", "max": SLIDER_WIDTH})
		var val := Label.new()
		val.theme_type_variation = &"BodyLabel"
		val.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		val.custom_minimum_size = Vector2(64.0, 64.0)
		val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(val)
		_sliders[k] = s
		_values[k] = val
		v.add_child(row)
	# (P6-AX) 창을 떠나면 소리 끄기(WF-11 §1 — 소리 탭). 끄고 켜는 것은 AudioManager 몫(settings_changed(audio))
	_choice_row(v, "audio", "mute_when_unfocused", "core.settings.mute_unfocused", _on_off())
	_desc(v, "core.settings.mute_unfocused.desc")
	return v


func _build_display() -> Control:
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	_choice_row(v, "display", "window_mode", "core.settings.window", [
			{"value": "windowed", "key": "core.settings.window.windowed", "icon": "window"},
			{"value": "fullscreen", "key": "core.settings.window.fullscreen", "icon": "fullscreen"}], Callable(), _apply_display)
	var scale_opts: Array = [{"value": "auto", "key": "core.settings.ui_scale.auto", "icon": "auto"}]
	var scale_keys: Array[String] = ["core.settings.ui_scale.normal", "core.settings.ui_scale.large", "core.settings.ui_scale.larger"]
	for i: int in range(UI_SCALES.size()):
		scale_opts.append({"value": str(UI_SCALES[i]), "key": scale_keys[i], "icon": "size_%d" % (i + 1)})
	_choice_row(v, "display", "ui_scale", "core.settings.ui_scale", scale_opts, _read_ui_scale, Callable(), _write_ui_scale)
	_at_least_auto = UiBuild.wrap_label("core.settings.at_least_auto.desc", &"CaptionLabel")
	_at_least_auto.name = "AtLeastAuto"
	v.add_child(_at_least_auto)
	_choice_row(v, "display", "quality", "core.settings.quality", [
			{"value": "auto", "key": "core.settings.quality.auto", "icon": "auto"},
			{"value": "low", "key": "core.settings.quality.low", "icon": "level_1"},
			{"value": "medium", "key": "core.settings.quality.medium", "icon": "level_2"},
			{"value": "high", "key": "core.settings.quality.high", "icon": "level_3"}], _read_quality, Callable(), _write_quality)
	_choice_row(v, "display", "vsync", "core.settings.vsync", _on_off(), Callable(), _apply_display)
	var fps: Array = []
	for f: int in FPS_CHOICES:
		fps.append({"value": str(f), "key": str(f), "int": true})
	_choice_row(v, "display", "max_fps", "core.settings.max_fps", fps, Callable(), _apply_display)
	return v


func _build_language() -> Control:
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	# (P4-I2 uxfix 6) 카드 줄은 넘치면 다음 줄로(HFlow — 좁은 Compact·긴 탭 이름에서 오른쪽으로 넘치지 않게), 설명은 쪽 폭에서 줄바꿈
	var row := HFlowContainer.new()
	row.add_theme_constant_override(&"h_separation", UiTokens.GAP_L)
	row.add_theme_constant_override(&"v_separation", UiTokens.GAP_L)
	for loc: String in LOCALES:
		var card: Button = UiBuild.button("core.settings.language." + loc, &"SecondaryButton", CARD_SIZE)
		card.name = "Locale_" + loc
		card.pressed.connect(_on_locale_pressed.bind(loc))
		row.add_child(card)
		_cards[loc] = card
	v.add_child(row)
	var desc: Label = UiBuild.wrap_label("core.settings.language.desc", &"CaptionLabel")
	v.add_child(desc)
	return v


func _build_accessibility() -> Control:
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	_choice_row(v, "accessibility", "reduce_motion", "core.settings.reduce_motion", _on_off())
	_desc(v, "core.settings.reduce_motion.desc")
	_choice_row(v, "accessibility", "text_size", "core.settings.text_size", [
			{"value": "normal", "key": "core.settings.text_size.normal", "icon": "size_1"},
			{"value": "large", "key": "core.settings.text_size.large", "icon": "size_2"}])
	_desc(v, "core.settings.text_size.desc")
	# (P6-AX) 고대비(2D 테마 — UIManager) · 색 무늬(블록 왼쪽 띠·칩) · 읽어 주기(음성이 있을 때만 보임)
	_choice_row(v, "accessibility", "high_contrast", "core.settings.high_contrast", _on_off())
	_desc(v, "core.settings.high_contrast.desc")
	_choice_row(v, "accessibility", "color_patterns", "core.settings.color_patterns", _on_off())
	_desc(v, "core.settings.color_patterns.desc")
	_choice_row(v, "accessibility", "read_aloud", "core.settings.read_aloud", _on_off())
	_read_aloud_parts.append(v.get_child(v.get_child_count() - 1) as Control)
	_desc(v, "core.settings.read_aloud.desc")
	_read_aloud_parts.append(v.get_child(v.get_child_count() - 1) as Control)
	for c: Control in _read_aloud_parts:
		c.visible = false   # (BUG-0089) 판정 전 = 숨김 — 이 탭을 볼 때 음성 목록을 물어 정한다(_refresh_read_aloud)
	return v


func _build_gameplay() -> Control:
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	var name_label: Label = UiBuild.label("core.settings.speed", &"BodyLabel")
	name_label.custom_minimum_size = Vector2(LABEL_WIDTH, 64.0)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # (BUG-0093) 선택 줄 이름과 같게 — 긴 이름은 240 칸에서 줄바꿈
	row.add_child(name_label)
	row.add_child(_icon("speed_slow"))
	_speed = HSlider.new()
	_speed.name = "Slider_execution_speed"
	_speed.min_value = 0.5
	_speed.max_value = 3.0
	_speed.step = 0.25
	_speed.custom_minimum_size = Vector2(SPEED_SLIDER_WIDTH, 64.0)
	_speed.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_speed.drag_started.connect(func() -> void: _speed_dragging = true)
	_speed.drag_ended.connect(_on_speed_drag_ended)
	_speed.value_changed.connect(_on_speed_changed)
	row.add_child(_speed)
	row.add_child(_icon("speed_fast"))
	v.add_child(row)
	_fit_sliders.append({"slider": _speed, "row": row, "tab": &"gameplay", "max": SPEED_SLIDER_WIDTH})
	_choice_row(v, "gameplay", "show_step_numbers", "core.settings.step_numbers", _on_off())
	_desc(v, "core.settings.step_numbers.desc")
	var hints: Array = [{"value": "0", "key": "core.settings.off", "int": true, "icon": "toggle_off"}]
	for n: int in range(1, 6):
		hints.append({"value": str(n), "key": str(n), "int": true})
	_choice_row(v, "gameplay", "offer_hints_after_failures", "core.settings.offer_hints", hints, Callable(), Callable(), Callable(),
			Vector2(UiTokens.TARGET_MIN, UiTokens.TARGET_MIN))
	_desc(v, "core.settings.offer_hints.desc")
	_choice_row(v, "gameplay", "auto_pause_on_focus_loss", "core.settings.auto_pause", _on_off())
	_desc(v, "core.settings.auto_pause.desc")
	return v


## (P6-I0 CR-PC-4 · WF-11 §1 「👪 보호자」 탭) 한 줄 설명 + 보호자 공간으로 가는 단추 하나(→ parent_corner — 2초 꾹 관문은 그 화면 몫)
func _build_parent() -> Control:
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	_desc(v, "core.settings.parent.desc")
	_parent_button = UiBuild.button("core.ui.menu.parent", &"SecondaryButton", PARENT_BUTTON_SIZE)
	_parent_button.name = "OpenParentCorner"
	_set_icon(_parent_button, "face")
	_parent_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_parent_button.pressed.connect(_on_parent_pressed)
	v.add_child(_parent_button)
	return v


## 목적지가 없으면(화면 표에 parent_corner 없음) 탭을 숨긴다(D-061 — 누르면 아무 일 없는 단추를 두지 않는다)
func _refresh_parent_tab() -> void:
	var ok: bool = _ui != null and _ui.has_screen(PARENT_SCREEN)
	if _tabs.has(&"parent"):
		(_tabs[&"parent"] as Button).visible = ok
	if not ok and _tab == &"parent":
		_select_tab(&"sound")


func _on_parent_pressed() -> void:
	if _ui != null and _ui.has_screen(PARENT_SCREEN):
		_flush_audio()
		_ui.push(PARENT_SCREEN, {})


func _build_info() -> Control:
	var v: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	var product: Label = UiBuild.label("core.brand.product_name", &"HeadingLabel")
	product.name = "Product"
	product.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # (Core 0.3.2 BUG-0091) 쪽보다 길면(긴 번역 · 큰 글자) 줄바꿈 — 쪽을 카드 밖으로 넓히지 않게
	v.add_child(product)
	var version: LocText = UiBuild.loc_text("core.ui.menu.version", {"version": CoreInfo.CORE_VERSION}, &"BodyLabel")
	version.name = "Version"
	v.add_child(version)
	for k: String in ["core.settings.info.made.desc", "core.settings.info.promise.desc"]:
		_desc(v, k)
	# (P6-F3 BUG-0084) 만든 사람들 — 대장(assets/THIRD_PARTY.md)의 출처를 아이·보호자 말로
	var credits: Label = UiBuild.label("core.settings.info.credits", &"HeadingLabel")
	credits.name = "Credits"
	v.add_child(credits)
	for k: String in CREDIT_KEYS:
		_desc(v, "core.settings.info." + k)
		v.get_child(v.get_child_count() - 1).name = "Credit_" + k.trim_suffix(".desc").replace(".", "_")
	# 라이선스 전문 — 단추를 누르면 원문(영어)을 펼친다
	var heading: Label = UiBuild.label("core.settings.info.licenses", &"HeadingLabel")
	heading.name = "LicensesHeading"
	v.add_child(heading)
	_desc(v, "core.settings.info.licenses.desc")
	_licenses_button = UiBuild.button("core.settings.info.licenses.show", &"SecondaryButton", DEFAULTS_SIZE)
	_licenses_button.name = "ShowLicenses"
	_set_icon(_licenses_button, "list")
	_licenses_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_licenses_button.pressed.connect(_on_licenses_pressed)
	v.add_child(_licenses_button)
	_licenses = UiBuild.vbox(UiTokens.GAP_M)
	_licenses.name = "Licenses"
	_licenses.visible = false
	v.add_child(_licenses)
	return v


func _on_licenses_pressed() -> void:
	set_licenses_shown(not _licenses.visible)


## 원문마다 제목("<이름> 라이선스") + 글(번역 끔 — 원문 그대로, 줄 바꿈은 화면 너비에 맞춰)
func _build_licenses() -> void:
	for src: Dictionary in LICENSE_SOURCES:
		var id: String = String(src["id"])
		var title: LocText = UiBuild.loc_text("core.settings.info.license.title", {"name": String(src["name"])}, &"BodyLabel")
		title.name = "LicenseTitle_" + id
		_licenses.add_child(title)
		var body := Label.new()
		body.name = "LicenseText_" + id
		body.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		body.theme_type_variation = &"CaptionLabel"
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # (Core 0.3.2 BUG-0091) 쪽 폭에서 줄바꿈 — 최소 폭 800을 걸지 않는다(_desc와 같음)
		body.text = license_text(id)
		body.set_meta(&"license_original", true)   # (P6-I1 · Queen D-120 Q-F3-2) 원문 안 웹 주소 = UX-H10 예외 표지(uxh_check LICENSE_ORIGINAL_META와 같은 이름)
		_licenses.add_child(body)


## 선택 줄: 이름 + 버튼 묶음(SegmentedButtons — 고른 것 = SelectedButton — 색만이 아니라 바탕 모양이 바뀐다).
## opts = [{value(문자열), key(글 키 또는 숫자), int(값을 정수로), icon((BUG-0113) 그림 이름 — 숫자 값은 없음: 숫자가 그림)}]. read = 지금 값 → 값 문자열(없으면 설정 값 str), write = 값 문자열 → 저장
## (없으면 set_value), after = 저장 뒤 부를 것(화면 적용 등)
## (Core 다음 PATCH BUG-0093) 줄 = [이름 칸 240(넘치면 줄바꿈) | 단추 묶음 HFlow(남은 폭 — 넘치면 다음 줄로)]. 전에는 이름 + 단추를 HBox 한 줄로 놓아
## 큰 글자 · 긴 번역 · 좁은 창에서 줄이 줄바꿈 없이 넓어져 쪽이 카드 안쪽 폭 밖 · 화면 오른쪽 밖으로 밀렸다(en · large 1280×720 「1.5」 끝 1298 > 1280).
## 넓을 때는 예전과 같은 한 줄이다. 단추 차례(트리 차례 = Tab 차례) · 이름 · 크기는 그대로
func _choice_row(parent: VBoxContainer, section: String, key: String, label_key: String, opts: Array, read: Callable = Callable(),
		after: Callable = Callable(), write: Callable = Callable(), button_size: Vector2 = CHOICE_SIZE) -> void:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = "Row_" + key
	var name_label: Label = UiBuild.label(label_key, &"BodyLabel")
	name_label.custom_minimum_size = Vector2(LABEL_WIDTH, 64.0)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # (BUG-0093) 긴 이름은 240 칸에서 줄바꿈(소리 줄 이름과 같은 꼴 — P4-I2 uxfix 6)
	row.add_child(name_label)
	var flow := HFlowContainer.new()
	flow.name = "Choices"
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	flow.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	row.add_child(flow)
	var buttons: Dictionary = {}
	for o: Variant in opts:
		var od: Dictionary = o
		var b: Button = UiBuild.button(String(od["key"]), &"SecondaryButton", button_size)
		b.name = "Choice_%s_%s" % [key, String(od["value"]).replace(".", "_")]
		_set_icon(b, String(od.get("icon", "")))
		b.pressed.connect(_on_choice.bind(section, key, String(od["value"]), bool(od.get("int", false)), write, after))
		flow.add_child(b)
		buttons[String(od["value"])] = b
	parent.add_child(row)
	_choices.append({"section": section, "key": key, "buttons": buttons, "read": read})


## 한 줄 설명(CaptionLabel) — 쪽 폭에서 줄바꿈(언어 탭 설명과 같은 꼴 — P4-I2 uxfix 6). (Core 0.3.2 BUG-0091) 전에는 최소 폭 800(카드 둘)을
## 걸어, 큰 글자 · 긴 번역으로 탭 줄이 넓어지면 쪽이 그 폭으로 밀려 카드와 화면 오른쪽 밖으로 넘쳤다(정보 탭 1280×720 — 483 + 800 > 1280)
func _desc(parent: VBoxContainer, key: String) -> void:
	parent.add_child(UiBuild.wrap_label(key, &"CaptionLabel"))


static func _on_off() -> Array:
	return [{"value": "true", "key": "core.settings.on", "icon": "toggle"}, {"value": "false", "key": "core.settings.off", "icon": "toggle_off"}]


# ------------------------------------------------------------------------------------------------ 값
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
	for row: Dictionary in _choices:
		var read: Callable = row["read"]
		var value: String = String(read.call()) if read.is_valid() else _value_str(s.get_value(String(row["section"]), String(row["key"])))
		var buttons: Dictionary = row["buttons"]
		for v: Variant in buttons.keys():
			(buttons[v] as Button).theme_type_variation = &"SelectedButton" if String(v) == value else &"SecondaryButton"
	if _speed != null:
		_speed.set_value_no_signal(float(s.get_value("gameplay", "execution_speed")))
	if _at_least_auto != null:
		_at_least_auto.visible = _manual_below_auto(s)
	_refresh_read_aloud()


static func _value_str(v: Variant) -> String:
	if typeof(v) == TYPE_BOOL:
		return "true" if bool(v) else "false"
	if typeof(v) == TYPE_FLOAT and is_equal_approx(float(v), roundf(float(v))):
		return str(int(v))
	return str(v)


func _read_ui_scale() -> String:
	var s: SettingsData = _services.settings.get_settings()
	if bool(s.get_value("display", "ui_scale_auto")):
		return "auto"
	var v: float = float(s.get_value("display", "ui_scale"))
	for f: float in UI_SCALES:
		if is_equal_approx(f, v):
			return str(f)
	return str(UI_SCALES[0])


## (D-194) 화질: 자동 · 낮음 · 보통 · 높음
func _read_quality() -> String:
	var s: SettingsData = _services.settings.get_settings()
	return "auto" if bool(s.get_value("display", "quality_auto")) else String(s.get_value("display", "quality"))


func _write_quality(value: String) -> void:
	if value == "auto":
		_report_write_failure(_services.settings.set_value(&"display", &"quality_auto", true))
	else:
		_report_write_failure(_services.settings.set_value(&"display", &"quality", value))      # 고르면 자동이 꺼진다(SettingsData.ends_auto)


## 수동 값이 이 창의 자동 배율보다 작아 실제로는 자동 크기인가(WF-11 "이 창에서는 이미 이 크기예요")
func _manual_below_auto(s: SettingsData) -> bool:
	if bool(s.get_value("display", "ui_scale_auto")):
		return false
	var win: Window = get_window() if is_inside_tree() else null
	if win == null:
		return false
	var size_v: Vector2 = Vector2(_ui.window_size_override) if _ui != null and _ui.window_size_override != Vector2i.ZERO else Vector2(win.size)
	return float(s.get_value("display", "ui_scale")) + 0.001 < UIManager.auto_scale_for(size_v)


func _on_choice(section: String, key: String, value: String, as_int: bool, write: Callable, after: Callable) -> void:
	if write.is_valid():
		write.call(value)
	else:
		var v: Variant = value
		if value == "true" or value == "false":
			v = value == "true"
		elif as_int:
			v = int(value)
		_report_write_failure(_services.settings.set_value(StringName(section), StringName(key), v))
	if after.is_valid():
		after.call()
	_refresh()


func _write_ui_scale(value: String) -> void:
	if value == "auto":
		_report_write_failure(_services.settings.set_value(&"display", &"ui_scale_auto", true))
		return
	_report_write_failure(_services.settings.set_value(&"display", &"ui_scale", float(value)))
	_report_write_failure(_services.settings.set_value(&"display", &"ui_scale_auto", false))


## 창·수직 동기화·최대 FPS를 지금 적용(부팅 SettingsService.apply_all과 같은 포트 호출)
func _apply_display() -> void:
	if _services.platform == null:
		return
	var s: SettingsData = _services.settings.get_settings()
	_services.platform.apply_display(StringName(String(s.get_value("display", "window_mode"))), bool(s.get_value("display", "vsync")),
			int(s.get_value("display", "max_fps")))


## 실행 속도: 끄는 동안은 저장하지 않고(놓을 때 한 번), 키보드·클릭으로 바뀌면 바로 저장
func _on_speed_changed(_value: float) -> void:
	if not _speed_dragging:
		_commit_speed()


func _on_speed_drag_ended(_changed: bool) -> void:
	_speed_dragging = false
	_commit_speed()


func _commit_speed() -> void:
	_report_write_failure(_services.settings.set_value(&"gameplay", &"execution_speed", _speed.value))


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


## 언어 카드: 즉시 바꾸고 5초 되돌리기 토스트(새 언어로 · 원래 언어 이름 병기 — §9.2-5). 되돌리기는 SettingsService를 쥔 Callable
func _on_locale_pressed(locale: String) -> void:
	var old: String = _services.localization.get_locale()
	if old == locale:
		return
	var r: Result = _services.settings.set_locale(locale)
	if r.ok:
		var name_key: String = "core.settings.language." + old
		var from_name: String = tr(name_key)   # 언어 자기 이름 — 두 카탈로그에서 같은 글(WF-01·WF-11)
		if _ui != null:
			_ui.show_action_toast("core.ui.toast.language_undo", {"from": from_name}, "core.ui.undo",
					Callable(_services.settings, &"set_locale").bind(old))
		else:
			_services.events.toast_requested.emit("core.ui.toast.language_changed", {})
	_report_write_failure(r)
	_refresh()


## 「기본값으로」(탭별 — 확인 대화 상자, WF-11 §1)
func _on_defaults() -> void:
	if not DEFAULT_KEYS.has(_tab):
		return
	if _ui == null:
		_apply_defaults(_tab)
		return
	var dialog: Control = _ui.open_modal(&"confirm", {"title_key": "core.dialog.defaults.title", "body_key": "core.dialog.defaults.body",
			"confirm_key": "core.dialog.defaults.confirm", "cancel_key": "core.dialog.defaults.cancel"})
	if dialog != null:
		dialog.connect(&"confirmed", _apply_defaults.bind(_tab))


func _apply_defaults(tab: StringName) -> void:
	var pairs: Array = DEFAULT_KEYS.get(tab, [])
	for p: Variant in pairs:
		var section: String = String((p as Array)[0])
		var key: String = String((p as Array)[1])
		if section == "accessibility" and key == "read_aloud" and not is_read_aloud_available():
			continue   # 보이지 않는 값은 돌리지 않는다(WF-11 "그 탭에 보이는 값만")
		var rule: Dictionary = (SettingsData.SCHEMA[section] as Dictionary)[key]
		if section == "audio":
			_dirty_audio.erase(key)
		_report_write_failure(_services.settings.set_value(StringName(section), StringName(key), rule["default"]))
	if tab == &"display":
		_apply_display()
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


func _on_locale_changed(_locale: String) -> void:
	_refresh()


## (BUG-0101) 앱 창이 포커스를 다시 얻음 — 「보기 편하게」 탭을 보고 있으면 읽어 주기 줄을 다시 판정(음성 목록은 어댑터 기억 — 음성이 있던 목록이면 운영체제에 묻지 않음)
func _on_window_focus_entered() -> void:
	if is_inside_tree():
		_refresh_read_aloud()


func _on_back() -> void:
	_flush_audio()
	_services.game.set_overlay(GameState.Overlay.SETTINGS, false)


func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	var sz: Vector2 = TAB_SIZE_COMPACT if mode == UIManager.LayoutMode.COMPACT else TAB_SIZE_REGULAR
	for t: Variant in _tabs.keys():
		(_tabs[t] as Button).custom_minimum_size = sz
	(_tabs.values()[0] as Button).get_parent().add_theme_constant_override("separation",
			12 if mode == UIManager.LayoutMode.COMPACT else UiTokens.GAP_M)


func _icon(icon: String) -> TextureRect:
	var r := TextureRect.new()
	r.texture = _tex(icon)
	r.custom_minimum_size = Vector2(48.0, 48.0)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func _set_icon(b: Button, icon: String) -> void:
	UiBuild.set_icon(b, icon, 40)


static func _tex(icon: String) -> Texture2D:
	if icon.is_empty():
		return null
	var path: String = ICON_DIR + icon + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


## (P6-F3 BUG-0084) 정보 탭 쪽 — Tab 정지점(테마 ScrollContainer focus 테두리 — draw_focus_border)이고 키로 넘어간다:
## 쪽에 초점이 있으면 ↑↓(64 px) · PageUp/PageDown(보이는 높이의 0.8). 끝에 닿으면 넘기지 않고 키를 놓아 준다(보통 초점 이동 — 배움 노트
## PageScroll ②와 같은 꼴). 안쪽 단추(「전문 보기」)에 초점이 있을 때 PageUp/PageDown = 쪽을 넘긴다 — 키 입력은 초점 컨트롤에만 가고 부모로
## 올라가지 않으므로(엔진 GUI) 아무도 받지 않은 키(_unhandled_key_input)로 받는다. ↑↓는 그 단추의 초점 이동이라 건드리지 않는다.
class InfoScroll:
	extends ScrollContainer
	const STEP: float = 64.0

	func _init() -> void:
		focus_mode = Control.FOCUS_ALL
		draw_focus_border = true

	func _gui_input(event: InputEvent) -> void:
		var d: float = _page_step(event)
		if d == 0.0:
			if event.is_action_pressed(&"ui_down", true):
				d = STEP
			elif event.is_action_pressed(&"ui_up", true):
				d = -STEP
		if d != 0.0 and scroll_by(d):
			accept_event()

	func _unhandled_key_input(event: InputEvent) -> void:
		if not is_visible_in_tree():
			return
		var f: Control = get_viewport().gui_get_focus_owner()
		if f == null or f == self or not is_ancestor_of(f):
			return
		var d: float = _page_step(event)
		if d != 0.0 and scroll_by(d):
			get_viewport().set_input_as_handled()

	## 넘김(픽셀, +아래) → 실제로 움직였는가(끝이면 false)
	func scroll_by(d: float) -> bool:
		var bar: VScrollBar = get_v_scroll_bar()
		var room: float = maxf(bar.max_value - bar.page, 0.0)
		var to: int = int(clampf(float(scroll_vertical) + d, 0.0, room))
		if to == scroll_vertical:
			return false
		scroll_vertical = to
		return true

	func _page_step(event: InputEvent) -> float:
		if event.is_action_pressed(&"ui_page_down", true):
			return size.y * 0.8
		if event.is_action_pressed(&"ui_page_up", true):
			return -size.y * 0.8
		return 0.0
