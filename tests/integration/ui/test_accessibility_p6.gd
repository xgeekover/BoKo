extends GdUnitTestSuite
## (P6-AX — 화면 기능 시험, 계획 ID 없음) 접근성 설정이 실제 셸에 닿는가:
## ① 고대비(UI_UX_SPEC §7.1 · Q-PB-11): 설정 accessibility.high_contrast → UIManager가 새 테마를 세 2D 호스트에 건다(theme_changed 1회) · 화면의
##   글자색이 검정 · 하늘 = 흰색 · 모달 딤 = 검정 α 0.75 · 끄면 원래대로 · 3D 쪽(SceneManager 내용 뿌리)에는 테마가 닿지 않는다.
## ② 설정 화면 새 줄(WF-11 §1)이 **화면 안에 들어간다**: 소리·보기 편하게 탭 × ko·en·xx × 글자 크기 보통·크게 × 고대비 끔·켬 × UI 배율 자동·1.5 —
##   보이는 글·단추가 화면 밖·겹침·글자 넘침 없음(판정 몸통 = 창 모드 UX-A03 clip_problems — tests/ui/test_puzzle_layout_windowed.gd) ·
##   읽어 주기 줄은 음성 대역이 있는 언어에서만 보인다 · 새 선택 단추는 키보드 포커스를 받는다(Tab 순서 — FOCUS_ALL).
## **실물**: 셸(App.boot·UIManager·테마·Core 카탈로그 ko·en + 의사 로케일 xx)·설정 화면·SettingsService. **대역**: TestServices 기본 · FakeSpeechPort.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const Uxh = preload("res://tools/development/uxh_check.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const LANGS: Array[String] = ["ko", "en", "xx"]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const UI_SCALES: Array[float] = [0.0, 1.5]

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)


func after_test() -> void:
	var s: AppServices = _sh.services
	s.settings.set_value(&"accessibility", &"high_contrast", false)
	s.settings.set_value(&"accessibility", &"text_size", "normal")
	s.settings.set_value(&"display", &"ui_scale_auto", true)
	s.localization.set_locale("ko")
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func test_high_contrast_setting_switches_the_2d_theme() -> void:
	var s: AppServices = _sh.services
	var ui: UIManager = _sh.ui()
	var themes: Array[Theme] = []
	ui.theme_changed.connect(func(t: Theme) -> void: themes.append(t))
	var before: Theme = ui.get_theme()
	assert_bool(ui.is_high_contrast()).is_false()
	var screen: Control = ui.push(&"settings", {})
	await _sh.frames(2)
	var title: Label = screen.find_child("Title", true, false) as Label
	assert_object(title.get_theme_color(&"font_color")).is_equal(UiTokens.INK)
	var sky: UiBuild.ThemedSky = _first_sky(screen)
	assert_object(sky).is_not_null()
	assert_array(sky.colors()).is_equal([UiTokens.SKY_TOP, UiTokens.SKY_BOTTOM])
	s.settings.set_value(&"accessibility", &"high_contrast", true)
	await _sh.frames(2)
	assert_bool(ui.is_high_contrast()).is_true()
	assert_int(themes.size()).is_equal(1)
	assert_object(ui.get_theme()).is_not_same(before)
	assert_object(title.get_theme_color(&"font_color")).is_equal(UiTokens.HC_INK)
	assert_array(sky.colors()).is_equal([UiTokens.HC_SKY_TOP, UiTokens.HC_SKY_BOTTOM])
	assert_int(screen.get_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE)).is_equal(1)
	assert_bool(ui.get_theme_options().high_contrast).is_true()
	# 모달 딤(확인 대화 상자 — 「기본값으로」)
	screen.call(&"select_tab", &"accessibility")
	(screen.call(&"get_defaults_button") as Button).pressed.emit()
	await _sh.frames(2)
	var dialog: Control = ui.get_top_screen()
	var dim: ColorRect = _first_dim(dialog)
	assert_object(dim).override_failure_message("confirm has no dim").is_not_null()
	assert_object(dim.color).is_equal(UiTokens.HC_DIM)
	ui.close_modal(&"confirm")
	# 3D 쪽(장면 내용 뿌리)에는 테마가 없다 — UIManager는 2D 호스트에만 건다(안개·3D 장면 불변)
	var content: Node3D = _sh.content_root()
	if content != null:
		for n: Node in content.find_children("*", "Control", true, false):
			assert_object((n as Control).theme).is_not_same(ui.get_theme())
	# 같은 값을 다시 = 테마를 다시 굽지 않음 · 끄면 원래 색
	s.settings.set_value(&"accessibility", &"high_contrast", true)
	await _sh.frames(1)
	assert_int(themes.size()).is_equal(1)
	s.settings.set_value(&"accessibility", &"high_contrast", false)
	await _sh.frames(2)
	assert_int(themes.size()).is_equal(2)
	assert_object(title.get_theme_color(&"font_color")).is_equal(UiTokens.INK)
	assert_array(sky.colors()).is_equal([UiTokens.SKY_TOP, UiTokens.SKY_BOTTOM])
	# 글자 크기와 겹쳐도(큰 글자 + 고대비) 두 값이 함께 산다
	s.settings.set_value(&"accessibility", &"text_size", "large")
	s.settings.set_value(&"accessibility", &"high_contrast", true)
	await _sh.frames(2)
	assert_str(ui.get_text_size()).is_equal("large")
	assert_bool(ui.is_high_contrast()).is_true()
	assert_int(title.get_theme_font_size(&"font_size")).is_equal(ThemeOptions.for_text_size("large").font_size(UiTokens.FONT_H1))


func test_settings_new_rows_fit_and_take_focus() -> void:
	var s: AppServices = _sh.services
	var ui: UIManager = _sh.ui()
	assert_bool(s.localization.register_pseudo_locale().ok).is_true()
	s.speech = FakeSpeechPort.with_voices({"ko": ["ko.voice.a"], "en": ["en.voice.a"], "xx": ["xx.voice.a"]})
	var screen: Control = ui.push(&"settings", {})
	await _sh.frames(2)
	var problems: Array = []
	var combos: int = 0
	for manual: float in UI_SCALES:
		s.settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
		if manual > 0.0:
			s.settings.set_value(&"display", &"ui_scale", manual)
		for text_size: String in TEXT_SIZES:
			s.settings.set_value(&"accessibility", &"text_size", text_size)
			for hc: bool in [false, true]:
				s.settings.set_value(&"accessibility", &"high_contrast", hc)
				for lang: String in LANGS:
					assert_bool(s.localization.set_locale(lang).ok).is_true()
					for tab: StringName in [&"sound", &"accessibility"]:
						screen.call(&"select_tab", tab)
						await _sh.frames(3)
						var view: Rect2 = ui.get_viewport().get_visible_rect()
						var shown: int = 0
						for c: Node in screen.find_children("Choice_*", "Button", true, false):
							if (c as Control).is_visible_in_tree():
								shown += 1
						assert_int(shown).override_failure_message("no choice buttons shown on %s" % tab).is_greater_equal(2)
						var where: String = "settings/%s:%s/%s/%s/%s" % [tab, "auto" if manual == 0.0 else str(manual), lang, text_size,
								"hc" if hc else "normal"]
						problems.append_array(Array(Windowed.clip_problems(screen, view, where)))
						if tab == &"sound":
							problems.append_array(Array(Uxh.usable_problems(screen, view, where)))   # 소리 탭 = 넘기지 않고 다 보임(screen_tour H13과 같은 판정)
						problems.append_array(await _scrolled_hit_problems(screen, tab, where))
						combos += 1
					var read_row: Control = screen.find_child("Row_read_aloud", true, false) as Control
					assert_bool(read_row.visible).override_failure_message("read_aloud hidden in %s with a voice" % lang).is_true()
	assert_int(combos).is_equal(48)
	print("AX settings fit: %d combos, view %s" % [combos, str(ui.get_viewport().get_visible_rect())])
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]) \
			.is_empty()
	# 키보드: 새 선택 단추가 포커스를 받는다. (P7-O2 CR-O2-3) 단추는 줄 바로 아래가 아니라 줄의 단추 묶음(`Row_*/Choices` — BUG-0093 줄바꿈) 아래라
	# 자손까지 찾고, 끔 · 켬 두 단추가 모두 있고 숨지 않았는지도 본다(전에는 바로 아래 자식만 봐서 줄바꿈 뒤 아무것도 단언하지 않고 지나갔다)
	for key: String in ["mute_when_unfocused", "high_contrast", "color_patterns", "read_aloud"]:
		var row: Control = screen.find_child("Row_" + key, true, false) as Control
		assert_object(row).is_not_null()
		var buttons: Array[Node] = row.find_children("Choice_*", "Button", true, false)
		assert_int(buttons.size()).override_failure_message("%s: %d choice buttons (want off + on)" % [key, buttons.size()]).is_equal(2)
		for c: Node in buttons:
			assert_bool((c as Button).visible).override_failure_message("%s: %s hidden" % [key, c.name]).is_true()
			assert_int((c as Button).focus_mode).override_failure_message("%s: %s" % [key, c.name]).is_equal(Control.FOCUS_ALL)
	# 음성이 없는 언어로 바꾸면 읽어 주기 줄이 숨는다(SP-1) · 「기본값으로」가 숨은 값을 건드리지 않는다
	s.localization.set_locale("ko")
	s.speech = FakeSpeechPort.with_voices({"en": ["en.voice.a"]})
	s.settings.set_value(&"accessibility", &"read_aloud", true)
	await _sh.frames(1)
	assert_bool((screen.find_child("Row_read_aloud", true, false) as Control).visible).is_false()
	screen.call(&"select_tab", &"accessibility")
	screen.call(&"apply_defaults_now")
	assert_bool(bool(s.settings.get_settings().get_value("accessibility", "read_aloud"))).is_true()
	assert_bool(bool(s.settings.get_settings().get_value("accessibility", "high_contrast"))).is_false()
	s.localization.set_locale("en")
	await _sh.frames(1)
	assert_bool((screen.find_child("Row_read_aloud", true, false) as Control).visible).is_true()
	screen.call(&"apply_defaults_now")
	assert_bool(bool(s.settings.get_settings().get_value("accessibility", "read_aloud"))).is_false()
	s.speech = null


## 넘기는 쪽: 누를 것마다 그 쪽 스크롤로 보이게 한 뒤 보이는 히트 영역 ≥ 64×64(넘겨서 끝까지 쓸 수 있음)
func _scrolled_hit_problems(screen: Control, tab: StringName, where: String) -> Array:
	var out: Array = []
	var scroll: ScrollContainer = screen.find_child("Page_" + String(tab), true, false) as ScrollContainer
	assert_object(scroll).is_not_null()
	var controls: Array[Control] = []
	for c: Node in scroll.find_children("*", "BaseButton", true, false):
		if (c as Control).is_visible_in_tree():
			controls.append(c as Control)
	assert_int(controls.size()).is_greater_equal(2)
	for c2: Control in controls:
		scroll.ensure_control_visible(c2)
		await _sh.frames(1)
		var one: Array[Control] = [c2]
		out.append_array(Array(UiCheck.min_size_problems(one, screen, where + "(scrolled)")))
	scroll.scroll_vertical = 0
	return out


func _first_sky(root: Node) -> UiBuild.ThemedSky:
	for n: Node in root.find_children("*", "TextureRect", true, false):
		if n is UiBuild.ThemedSky:
			return n as UiBuild.ThemedSky
	return null


func _first_dim(root: Node) -> ColorRect:
	if root is UiBuild.ThemedDim:
		return root as ColorRect
	for n: Node in root.find_children("*", "ColorRect", true, false):
		if n is UiBuild.ThemedDim:
			return n as ColorRect
	return null
