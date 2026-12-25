extends GdUnitTestSuite
## 설정 P4 전체(WF-11 §1) **화면 기능 시험(계획 ID 없음 — PHASE4_PLAN 부록 C E-8)**: 탭 7(소리·화면·언어·보기 편하게·게임·보호자·정보 — (P6-I0 CR-PC-4)
## 👪 보호자 탭 = 보호자 공간이 등록되어 있을 때 — WF-11 §1 표 차례) ·
## 「기본값으로」 = 탭별(그 탭 값만, 확인 대화 상자) · **언어를 바꾸면 5초 되돌리기 토스트**(누르면 원래 언어) · 화면 탭 선택이 즉시 적용
## (PlatformPort.apply_display · UI 크기 자동/수동) · 쓰는 곳이 없는 설정은 보이지 않는다(N-U04 — P6-AX가 고대비·색 무늬·읽어 주기·자동 음소거를 뒤집음).
## **실물**: 제품 설정 화면·UIManager(토스트 큐·확인 대화 상자)·SettingsService·LocalizationManager(실제 Core 카탈로그).
## **대역**: TestServices 기본(test_menu_p4.gd Rig — FakePlatform이 apply_display 호출을 기록, InMemorySaveStorage).

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")

var _rig: Dictionary = {}


func after_test() -> void:
	Rig.close_rig(_rig)
	_rig = {}


func _open() -> Control:
	_rig = Rig.open_rig(self, [])
	Rig.to_main_menu(_rig["services"])
	var ui: UIManager = _rig["ui"]
	ui.replace(&"main_menu", {})
	return ui.push(&"settings", {})


func _value(section: String, key: String) -> Variant:
	return (_rig["services"] as AppServices).settings.get_settings().get_value(section, key)


func test_p4_tabs_and_defaults_button_per_tab() -> void:
	var screen: Control = _open()
	var tabs: Array = screen.call(&"get_tab_ids")
	assert_array(tabs).contains_exactly([&"sound", &"display", &"language", &"accessibility", &"gameplay", &"parent", &"info"])
	var defaults: Button = screen.call(&"get_defaults_button")
	for t: StringName in [&"sound", &"display", &"accessibility", &"gameplay"]:
		screen.call(&"select_tab", t)
		assert_bool(defaults.visible).override_failure_message("defaults hidden on %s" % t).is_true()
	for t: StringName in [&"language", &"parent", &"info"]:
		screen.call(&"select_tab", t)
		assert_bool(defaults.visible).override_failure_message("defaults shown on %s" % t).is_false()


func test_language_change_offers_five_second_undo() -> void:
	var screen: Control = _open()
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	screen.call(&"select_tab", &"language")
	screen.call(&"press_locale", "en")
	assert_str(s.localization.get_locale()).is_equal("en")
	var toast: Control = ui.get_toast_node()
	assert_object(toast).is_not_null()
	assert_str(String(toast.call(&"get_key"))).is_equal("core.ui.toast.language_undo")
	var undo: Button = toast.call(&"get_action_button")
	assert_object(undo).is_not_null()
	assert_float(undo.size.y if undo.is_inside_tree() else undo.custom_minimum_size.y).is_greater_equal(64.0)
	undo.pressed.emit()                                                       # 「↶ 되돌리기」 → 원래 언어
	assert_str(s.localization.get_locale()).is_equal("ko")
	assert_str(String(s.settings.get_settings().locale)).is_equal("ko")


func test_undo_still_works_after_the_settings_screen_closed() -> void:
	var screen: Control = _open()
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	screen.call(&"select_tab", &"language")
	screen.call(&"press_locale", "en")
	var undo: Button = ui.get_toast_node().call(&"get_action_button")
	ui.pop()                                                                  # 설정을 닫아도 토스트의 되돌리기는 SettingsService를 쥔다
	await Rig.frames(self, 1)
	undo.pressed.emit()
	assert_str(s.localization.get_locale()).is_equal("ko")


func test_defaults_reset_only_the_current_tab() -> void:
	var screen: Control = _open()
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	s.settings.set_value(&"gameplay", &"execution_speed", 2.0)
	s.settings.set_value(&"gameplay", &"show_step_numbers", false)
	s.settings.set_value(&"audio", &"master", 0.3)
	screen.call(&"select_tab", &"gameplay")
	(screen.call(&"get_defaults_button") as Button).pressed.emit()
	assert_str(String(ui.top_screen_id())).is_equal("confirm")               # 확인 대화 상자(WF-11)
	assert_float(float(_value("gameplay", "execution_speed"))).is_equal_approx(2.0, 0.001)   # 아직 그대로
	var dialog: Control = ui.get_top_screen()
	dialog.emit_signal(&"confirmed")
	ui.close_modal(&"confirm")
	assert_float(float(_value("gameplay", "execution_speed"))).is_equal_approx(1.0, 0.001)
	assert_bool(bool(_value("gameplay", "show_step_numbers"))).is_true()
	assert_float(float(_value("audio", "master"))).is_equal_approx(0.3, 0.001) # 다른 탭은 그대로
	assert_str(String(screen.call(&"selected_choice", "gameplay", "show_step_numbers"))).is_equal("true")


func test_display_choices_apply_at_once() -> void:
	var screen: Control = _open()
	var s: AppServices = _rig["services"]
	var platform: FakePlatform = s.platform as FakePlatform
	screen.call(&"select_tab", &"display")
	var before: int = platform.apply_display_calls.size()
	assert_bool(bool(screen.call(&"press_choice", "display", "window_mode", "fullscreen"))).is_true()
	assert_str(String(_value("display", "window_mode"))).is_equal("fullscreen")
	assert_int(platform.apply_display_calls.size()).is_equal(before + 1)
	assert_str(String(platform.apply_display_calls[-1]["window_mode"])).is_equal("fullscreen")
	screen.call(&"press_choice", "display", "max_fps", "120")
	assert_int(int(_value("display", "max_fps"))).is_equal(120)
	assert_int(int(platform.apply_display_calls[-1]["max_fps"])).is_equal(120)
	# UI 크기: 수동 1.25 → 자동 끔 + 값 / 자동 → 자동 켬
	screen.call(&"press_choice", "display", "ui_scale", "1.25")
	assert_bool(bool(_value("display", "ui_scale_auto"))).is_false()
	assert_float(float(_value("display", "ui_scale"))).is_equal_approx(1.25, 0.001)
	assert_str(String(screen.call(&"selected_choice", "display", "ui_scale"))).is_equal("1.25")
	screen.call(&"press_choice", "display", "ui_scale", "auto")
	assert_bool(bool(_value("display", "ui_scale_auto"))).is_true()
	assert_str(String(screen.call(&"selected_choice", "display", "ui_scale"))).is_equal("auto")
	screen.call(&"press_choice", "display", "quality", "high")
	assert_str(String(_value("display", "quality"))).is_equal("high")
	# (D-194) 화질: 고르면 자동이 꺼지고, 「자동」·「기본값으로」면 다시 자동(기본값을 쓰는 차례가 바뀌면 낮음으로 굳는다)
	assert_bool(bool(_value("display", "quality_auto"))).is_false()
	assert_str(String(screen.call(&"selected_choice", "display", "quality"))).is_equal("high")
	screen.call(&"apply_defaults_now")
	assert_bool(bool(_value("display", "quality_auto"))).is_true()
	assert_str(String(screen.call(&"selected_choice", "display", "quality"))).is_equal("auto")
	screen.call(&"press_choice", "display", "quality", "low")
	screen.call(&"press_choice", "display", "quality", "auto")
	assert_bool(bool(_value("display", "quality_auto"))).is_true()


func test_accessibility_and_gameplay_choices_store_values() -> void:
	var screen: Control = _open()
	screen.call(&"press_choice", "accessibility", "reduce_motion", "true")
	assert_bool(bool(_value("accessibility", "reduce_motion"))).is_true()
	screen.call(&"press_choice", "accessibility", "text_size", "large")
	assert_str(String(_value("accessibility", "text_size"))).is_equal("large")
	assert_str((_rig["ui"] as UIManager).get_text_size()).is_equal("large")    # 테마 교체(UIManager가 settings_changed로)
	screen.call(&"press_choice", "gameplay", "offer_hints_after_failures", "0")
	assert_int(int(_value("gameplay", "offer_hints_after_failures"))).is_equal(0)
	screen.call(&"press_choice", "gameplay", "auto_pause_on_focus_loss", "false")
	assert_bool(bool(_value("gameplay", "auto_pause_on_focus_loss"))).is_false()


## (P6-AX — 조사 C-3 "없음 단언" 뒤집기) 고대비·색 무늬·읽어 주기·자동 음소거는 P6 단계 1a에 쓰는 곳이 생겨 보인다(→ 아래 test_p6_…).
## 클릭으로 집기·지나온 길·카메라 돌리기·쉬는 시간 알림은 그대로 숨김(지시 §3.4).
func test_settings_without_a_consumer_are_not_shown() -> void:
	var screen: Control = _open()
	for key: String in ["sticky_drag", "show_trail", "allow_camera_rotate", "break_reminder_min"]:
		assert_object(screen.find_child("Row_" + key, true, false)).override_failure_message("%s row shown" % key).is_null()


## (P6-AX) 새 스위치 4개: 소리 탭 자동 음소거 · 보기 편하게 탭 고대비·색 무늬 = 보임, 읽어 주기 = 음성 포트가 없으면(TestServices 기본 —
## AppServices.speech = null) 줄·설명 모두 숨김(SP-1). 누르면 값이 저장되고 고대비는 테마가 바뀐다(UIManager).
func test_p6_accessibility_switches_are_shown() -> void:
	var screen: Control = _open()
	for key: String in ["high_contrast", "color_patterns", "mute_when_unfocused"]:
		var row: Control = screen.find_child("Row_" + key, true, false) as Control
		assert_object(row).override_failure_message("%s row missing" % key).is_not_null()
	var read_row: Control = screen.find_child("Row_read_aloud", true, false) as Control
	assert_object(read_row).is_not_null()
	assert_bool(read_row.visible).override_failure_message("read_aloud shown without a speech port").is_false()
	assert_bool(bool(screen.call(&"is_read_aloud_available"))).is_false()
	screen.call(&"press_choice", "audio", "mute_when_unfocused", "false")
	assert_bool(bool(_value("audio", "mute_when_unfocused"))).is_false()
	screen.call(&"press_choice", "accessibility", "color_patterns", "true")
	assert_bool(bool(_value("accessibility", "color_patterns"))).is_true()
	screen.call(&"press_choice", "accessibility", "high_contrast", "true")
	assert_bool(bool(_value("accessibility", "high_contrast"))).is_true()
	assert_bool((_rig["ui"] as UIManager).is_high_contrast()).is_true()
