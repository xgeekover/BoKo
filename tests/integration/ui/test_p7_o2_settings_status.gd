extends GdUnitTestSuite
## (P7-O2 — Phase 7 단계 1, 결함 회귀 · 계획 ID 없음) 설정 · 보코 상태 고침(Core 다음 PATCH)의 **headless** 시험 — 판정은 그리기와 무관한 배치 계산 · 부른 횟수.
## ① BUG-0093 설정 선택 줄: 이름 칸 + 고정 폭 선택 단추를 HBox 한 줄로 놓아(P4-U부터) 큰 글자 · 긴 번역 · 좁은 창에서 줄바꿈하지 않고 쪽을 넓혀,
##   쪽이 카드 안쪽(Pages) 폭 밖 · 화면 오른쪽 밖으로 넘쳤다(「화면」 탭 「1.5」 단추 끝 1298 > 1280 — en · large · 1280×720 · 「게임」 탭 힌트 단추 6개 줄).
##   판정 = BUG-0091 시험(`test_p6_fl_layout_fixes.gd`)과 같은 몸통(창 시험 UX-A03 `clip_problems` — 보이는 글 · 단추가 화면 안 · 단추 겹침 0 · 글 넘침 0 ·
##   넘겨 볼 수 없는 곳에 다 가려진 누를 것 0) + **쪽 폭 ≤ 카드 안쪽 폭**, 설정 **모든 탭**(+ 정보 라이선스 펼침) × 창 7 × UI 배율 3 × 언어 3 × 글자 크기 2.
##   읽어 주기 줄도 재도록 음성 대역(FakeSpeechPort — 세 언어 모두 음성 하나)을 단다.
## ② BUG-0089 모달 열기 첫 틀(대리 판별 — 시간 값이 아니라 "여는 틀에 하는 일"): 설정을 열 때 운영체제 음성 목록을 묻지 않는다(macOS에서 한 번 묻는 데
##   42 ~ 69 ms — 메모 `PHASE7_NOTES_O2.md` 3절, 부하 중 · 참고). 「보기 편하게」 탭을 볼 때 한 번 묻고 그 화면이 열린 동안 같은 언어 · 같은 포트로는 다시 묻지 않는다.
##   보코 상태를 열 때 3D 미리보기(SubViewport · 리그)는 연 틀에 만들지 않고 다음 틀에 만든다 — 자리(카드)는 연 틀부터 같은 크기, 닫으면 해제(ADR-0024 그대로).
##   (P7-I1 — BUG-0089 남은 몫, Queen D-143 리그 미리 데우기) 미리보기 재질의 셰이더 키는 앱 수명 ShaderKeeper에 남아 닫아도 다음 열기에 다시 컴파일하지
##   않고, 월드맵에 들어가는 덮개(제품 길이) 아래에서 같은 미리보기(환경 · 해 · 카메라 · 리그 장착)를 한 번 그려 둔다 — 판정은 키를 쥐었나 · 덮개 아래 그렸나 ·
##   같은 셋업인가(시간 값 아님). 고치기 전 코드에서도 같은 판정이 돌도록 제품의 새 공개 함수를 쓰지 않는다(ShaderKeeper.held() · signature · 노드 이름).
## **실물**: 셸(App.boot · UIManager 배율 · 테마 교체 · 글꼴 · Core 카탈로그 · 의사 로케일 xx) · 실제 W1 모듈 · SettingsScreen · CharacterStatusScreen(실제 리그 · 자산).
## **대역**: TestServices(ShellFixture 기본) · FakeSpeechPort(음성 목록 · 부른 로케일 기록 — 실제 운영체제 음성은 시험이 부르지 않는다).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Layout = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
## 설정 모든 탭 + 정보 탭 라이선스 펼침(창 시험 화면 순회 states_of(&"settings")와 같은 상태)
const SETTINGS_STATES: Array[String] = ["sound", "display", "language", "accessibility", "gameplay", "parent", "info", "info_licenses"]
## 설정 Compact 탭 폭(settings_screen.gd TAB_SIZE_COMPACT.x) — 큰 글자 · xx에서 탭 줄이 이보다 넓어진 것이 결함 조건(쪽 자리가 가장 좁다)
const TAB_COMPACT_W: float = 240.0
## 단추가 두 줄 이상으로 접혀야 하는 선택 줄(xx · large · 1280×720 — 결함 줄: 화면 탭 UI 크기 · 게임 탭 힌트 권하기)
const MUST_WRAP: Array[String] = ["Row_ui_scale", "Row_offer_hints_after_failures"]
const VOICES: Dictionary = {"ko": ["ko.voice.a"], "en": ["en.voice.a"], "xx": ["xx.voice.a"]}
## (P7-I1) 월드맵 덮개 아래 미리 그리기 노드 이름(CharacterStatusScreen.WARMUP_NAME — 제품 상수를 쓰지 않는다, 머리 주석)
const WARMUP_NAME: String = "StatusPreviewWarmup"
const WAIT_MAX_MS: int = 20000

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()


func after_test() -> void:
	var ui: UIManager = _sh.ui()
	ui.window_size_override = Vector2i.ZERO
	_sh.services.settings.set_value(&"display", &"ui_scale_auto", true)
	_sh.services.settings.set_value(&"accessibility", &"text_size", "normal")
	_sh.services.settings.set_value(&"audio", &"mute_when_unfocused", true)
	_sh.services.settings.set_value(&"accessibility", &"color_patterns", false)
	ui.apply_text_size("normal")
	ui.recompute_scale()
	_sh.services.localization.set_locale("ko")
	_sh.services.speech = null
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## 조합 하나를 제품 길로(test_p6_fl_layout_fixes.gd와 같은 꼴): 창(UIManager.window_size_override → 배율 · 레이아웃 모드) · UI 배율 설정(0 = 자동) ·
## 글자 크기 설정(테마 교체) · 언어
func _set_combo(win: Vector2i, manual: float, text_size: String, lang: String) -> void:
	var ui: UIManager = _sh.ui()
	var settings: SettingsService = _sh.services.settings
	ui.window_size_override = win
	settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
	if manual > 0.0:
		settings.set_value(&"display", &"ui_scale", manual)
	ui.recompute_scale()
	settings.set_value(&"accessibility", &"text_size", text_size)
	ui.apply_text_size(text_size)
	_sh.services.localization.set_locale(lang)


static func _tag(win: Vector2i, manual: float, lang: String, text_size: String) -> String:
	return "%dx%d@%s/%s/%s" % [win.x, win.y, "auto" if manual == 0.0 else str(manual), lang, text_size]


## 선택 줄의 보이는 단추가 몇 줄에 놓였나(단추 윗변 y가 다른 수)
static func _button_lines(row: Node) -> int:
	var ys: Dictionary = {}
	for n: Node in row.find_children("*", "Button", true, false):
		var b: Button = n as Button
		if b.is_visible_in_tree():
			ys[roundi(b.get_global_rect().position.y)] = true
	return ys.size()


## @test-id BUG-0093
## 설정 **모든 탭**(소리 · 화면 · 언어 · 보기 편하게 · 게임 · 보호자 · 정보 · 정보 라이선스 펼침)이 어느 창 · UI 배율 · 언어 · 글자 크기에서도 화면 안이고
## (UX-A03 판정 몸통) 쪽이 카드 안쪽(Pages) 폭을 넘지 않는다. 조건이 실제로 섰다: xx · 큰 글자 1280×720에서 탭 줄이 Compact 탭 폭(240)보다 넓고
## 결함 줄(화면 탭 UI 크기 · 게임 탭 힌트 권하기)의 단추가 두 줄 이상으로 접힌다.
## 변이(메모 PHASE7_NOTES_O2.md 7절): 선택 단추를 HBox 한 줄로 되돌리면 화면 · 게임 탭 줄(화면 밖 · 카드 밖)로, 슬라이더 폭 맞춤을 끄면 소리 · 게임 탭 카드 밖으로 실패한다.
func test_settings_every_tab_stays_inside_the_screen_and_the_card() -> void:
	var ui: UIManager = _sh.ui()
	_sh.services.speech = FakeSpeechPort.with_voices(VOICES)
	var screen: Control = ui.push(&"settings", {})
	assert_object(screen).override_failure_message("settings did not open").is_not_null()
	await _sh.frames(3)
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	var tabs: Control = screen.find_child("Tabs", true, false) as Control
	var pages: Control = screen.find_child("Pages", true, false) as Control
	var problems: Array = []
	var judged: int = 0
	var wrapped: Dictionary = {}
	var stress_tabs: bool = false
	for win: Vector2i in Layout.WINDOWS:
		for manual: float in Layout.UI_SCALES:
			for text_size: String in Layout.TEXT_SIZES:
				for lang: String in Layout.LANGS:
					_set_combo(win, manual, text_size, lang)
					var logical: Vector2 = Layout.logical_size(win, manual)
					screen.position = Vector2.ZERO
					screen.size = logical
					for st: String in SETTINGS_STATES:
						var tab := StringName("info" if st == "info_licenses" else st)
						screen.call(&"select_tab", tab)
						screen.call(&"set_licenses_shown", st == "info_licenses")
						await _sh.frames(3)
						var where: String = "%s/settings:%s" % [_tag(win, manual, lang, text_size), st]
						problems.append_array(Array(Windowed.clip_problems(screen, Rect2(Vector2.ZERO, logical), where)))
						var page: Control = screen.find_child("Page_" + String(tab), true, false) as Control
						if page.get_global_rect().end.x > pages.get_global_rect().end.x + Windowed.EPS:
							problems.append("%s: page %s is wider than the card area %s" % [where, page.get_global_rect(), pages.get_global_rect()])
						if win == Vector2i(1280, 720) and manual == 0.0 and lang == "xx" and text_size == "large":
							stress_tabs = stress_tabs or tabs.size.x > TAB_COMPACT_W
							for row: Node in page.find_children("Row_*", "Control", true, false):
								if _button_lines(row) > 1:
									wrapped[String(row.name)] = true
						judged += 1
	ui.pop()
	await _sh.frames(2)
	assert_int(judged).is_equal(Layout.WINDOWS.size() * Layout.UI_SCALES.size() * Layout.LANGS.size() * Layout.TEXT_SIZES.size() * SETTINGS_STATES.size())
	assert_bool(stress_tabs).override_failure_message("xx · large 1280×720 did not widen the tab column — the test lost its case").is_true()
	for row_name: String in MUST_WRAP:
		assert_bool(wrapped.has(row_name)).override_failure_message("xx · large 1280×720: %s did not wrap its buttons (wrapped rows: %s)" % [
				row_name, str(wrapped.keys())]).is_true()
	Layout.report_problems(problems)
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()


## (BUG-0093 짝 — 태그 없음: 결함 ID는 함수 하나에만) 접힌 선택 줄에서도 키보드 길이 그대로다: xx · 큰 글자 1280×720 「화면」 탭(UI 크기 단추가 두 줄)에서
## 첫 선택 단추부터 실제 Tab 키(Viewport.push_input)로 가면 쪽 안 선택 단추를 트리 차례(= 고치기 전 HBox 한 줄일 때의 차례 — 이름 칸 다음 단추들)
## 그대로 하나씩 지난다 · 선택 단추는 모두 초점을 받는다(FOCUS_ALL) · Enter로 고르면 값이 바뀐다.
func test_wrapped_choice_rows_keep_the_keyboard_order() -> void:
	var ui: UIManager = _sh.ui()
	var screen: Control = ui.push(&"settings", {})
	await _sh.frames(2)
	_set_combo(Vector2i(1280, 720), 0.0, "large", "xx")
	screen.call(&"select_tab", &"display")
	await _sh.frames(4)
	var page: Control = screen.find_child("Page_display", true, false) as Control
	assert_int(_button_lines(page.find_child("Row_ui_scale", true, false))).override_failure_message("ui scale row did not wrap — the test lost its case") \
			.is_greater(1)
	var order: Array[Button] = []
	for n: Node in page.find_children("Choice_*", "Button", true, false):
		var b: Button = n as Button
		assert_int(b.focus_mode).override_failure_message("%s does not take focus" % b.name).is_equal(Control.FOCUS_ALL)
		order.append(b)
	assert_int(order.size()).is_equal(15)                                    # 창 2 · UI 크기 4 · 품질 4(자동 — D-194) · 수직 동기화 2 · 최대 FPS 3
	order[0].grab_focus()
	await _sh.frames(1)
	var seen: Array[String] = [String(order[0].name)]
	for i: int in range(1, order.size()):
		await _key(KEY_TAB)
		var f: Control = get_viewport().gui_get_focus_owner()
		seen.append(String(f.name) if f != null else "<none>")
	var want: Array[String] = []
	for b2: Button in order:
		want.append(String(b2.name))
	assert_array(seen).is_equal(want)
	var large: Button = page.find_child("Choice_ui_scale_1_25", true, false) as Button
	large.grab_focus()
	await _key(KEY_ENTER)
	assert_bool(bool(_sh.services.settings.get_settings().get_value("display", "ui_scale_auto"))).is_false()
	assert_float(float(_sh.services.settings.get_settings().get_value("display", "ui_scale"))).is_equal_approx(1.25, 0.001)
	# 모든 탭의 선택 줄: 단추는 이제 줄의 단추 묶음(Choices) 아래 — 그래도 줄마다 단추 ≥ 2 · 모두 초점을 받는다(test_accessibility_p6.gd 줄 검사와 같은 뜻)
	for row: Node in screen.find_children("Row_*", "HBoxContainer", true, false):
		var buttons: Array[Node] = row.find_children("Choice_*", "Button", true, false)
		assert_int(buttons.size()).override_failure_message("%s has fewer than two choices" % row.name).is_greater_equal(2)
		for b3: Node in buttons:
			assert_int((b3 as Button).focus_mode).override_failure_message("%s does not take focus" % b3.name).is_equal(Control.FOCUS_ALL)
	for key: String in ["mute_when_unfocused", "high_contrast", "color_patterns", "read_aloud"]:
		assert_object(screen.find_child("Row_" + key, true, false)).override_failure_message("Row_%s missing" % key).is_not_null()
	ui.pop()
	await _sh.frames(2)


## 실제 키 한 번(누름 + 뗌 — test_asset_check.gd _key와 같은 꼴)
func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		get_viewport().push_input(ev)
		await get_tree().process_frame
	await get_tree().process_frame


## @test-id BUG-0089
## 모달 열기 첫 틀에서 무거운 일을 뺐다(대리 판별 — 시간이 아니라 그 틀에 하는 일): ① 설정을 열고(소리 탭) 값을 바꿔도 음성 포트에 목록을 묻지 않는다 →
## 「보기 편하게」 탭을 볼 때 그 언어로 묻는다(읽어 주기 줄 = 음성이 있으면 보임) → 다른 탭에서 값을 바꾸면 묻지 않음 → 언어를 바꾸면 그 언어로 묻고(음성이
## 없는 언어면 줄을 숨김) · 음성 포트가 바뀌면 새 포트에 묻는다. 같은 언어로 다시 물어도 운영체제에 가지 않는 것은 음성 어댑터의 기억(BUG-0095 —
## test_p7_o2_voice_list_cache.gd)이 지킨다 — 여기 대역 포트는 받은 질의를 모두 센다. ② 보코 상태: 연 틀에는 미리보기 SubViewport · 리그가 없고(자리 카드는 있음)
## 다음 틀에 생긴다 — 카드 크기는 그대로 · 리그는 장착을 입은 채 트리 안 · 닫으면 해제(ADR-0024) · (P7-I1) 닫아도 그 재질의 셰이더 키는 ShaderKeeper에 남는다.
## ③ (P7-I1 — Q-O2-2 리그 미리 데우기) 메인 메뉴 → 월드맵(덮개 제품 길이): 다 덮인 덮개 아래에 미리보기와 같은 셋업의 미리 그리기가 있었고 그때 이미 그 키를
## 쥐었다 → 월드맵 위에서 연 미리보기 = 같은 셋업(크기만 다름) · 재질 키 모두 쥔 것 → 닫은 뒤 미리 그리기 · 미리보기 노드는 남지 않는다.
## 변이(메모 4절): 설정 `_refresh`가 음성 줄을 탭과 상관없이 다시 판정하게 되돌리면 ①의 첫 단언(0회)에서, 미리보기를 setup에서 만들게 되돌리면 ②의 연 틀 단언에서 실패한다.
## (P7-I1 — 메모 PHASE7_NOTES_I1.md 5절) 고치기 전 코드(3ba4a955)에서는 ②의 키 단언과 ③의 미리 그리기 단언에서 실패한다.
func test_opening_settings_and_status_keeps_slow_work_out_of_the_first_frame() -> void:
	var s: AppServices = _sh.services
	var ui: UIManager = _sh.ui()
	var speech: FakeSpeechPort = FakeSpeechPort.with_voices({"ko": ["ko.voice.a"], "en": ["en.voice.a"]})
	s.speech = speech
	# ① 설정
	var settings: Control = ui.push(&"settings", {})
	assert_object(settings).override_failure_message("settings did not open").is_not_null()
	assert_array(Array(speech.list_calls)).override_failure_message("settings asked the OS voice list while opening: %s" % str(speech.list_calls)).is_empty()
	await _sh.frames(2)
	assert_bool(bool(settings.call(&"press_choice", "audio", "mute_when_unfocused", "false"))).is_true()   # settings_changed → 다시 그림
	await _sh.frames(1)
	assert_array(Array(speech.list_calls)).override_failure_message("asked the voice list on the sound tab: %s" % str(speech.list_calls)).is_empty()
	var read_row: Control = settings.find_child("Row_read_aloud", true, false) as Control
	assert_object(read_row).is_not_null()
	settings.call(&"select_tab", &"accessibility")
	assert_array(Array(speech.list_calls)).is_equal(["ko"])
	assert_bool(read_row.is_visible_in_tree()).override_failure_message("read_aloud hidden although ko has a voice").is_true()
	settings.call(&"select_tab", &"sound")                                    # 다른 탭에서 값을 바꿈 → 묻지 않음
	assert_bool(bool(settings.call(&"press_choice", "audio", "mute_when_unfocused", "true"))).is_true()
	await _sh.frames(1)
	assert_array(Array(speech.list_calls)).override_failure_message("asked the voice list off the accessibility tab: %s" % str(speech.list_calls)) \
			.is_equal(["ko"])
	settings.call(&"select_tab", &"accessibility")
	assert_bool(s.localization.set_locale("xx").ok).is_true()                 # 음성이 없는 언어 → 그 언어로 묻고 줄을 숨김
	await _sh.frames(1)
	assert_str(speech.list_calls[speech.list_calls.size() - 1]).is_equal("xx")
	assert_bool(read_row.visible).override_failure_message("read_aloud shown in xx without a voice").is_false()
	assert_bool(s.localization.set_locale("ko").ok).is_true()
	await _sh.frames(1)
	assert_str(speech.list_calls[speech.list_calls.size() - 1]).is_equal("ko")
	assert_bool(read_row.visible).is_true()
	var other: FakeSpeechPort = FakeSpeechPort.with_voices({"en": ["en.voice.a"]})
	s.speech = other                                                          # 포트가 바뀜 → 새 포트에 묻는다(ko 음성 없음 → 숨김)
	settings.call(&"select_tab", &"accessibility")
	assert_bool(read_row.visible).override_failure_message("read_aloud shown although the new port has no ko voice").is_false()
	assert_array(Array(other.list_calls)).is_equal(["ko"])
	ui.pop()
	await _sh.frames(2)
	s.speech = null
	# ② 보코 상태
	var cs: CharacterStatusScreen = ui.push(&"character_status", {"tab": &"wardrobe"}) as CharacterStatusScreen
	assert_object(cs).override_failure_message("character_status did not open").is_not_null()
	var panel: Control = cs.find_child("Preview", true, false) as Control
	assert_object(panel).override_failure_message("the preview card is missing in the opening frame").is_not_null()
	assert_int(cs.find_children("*", "SubViewport", true, false).size()).override_failure_message("preview built in setup").is_equal(0)
	await _sh.frames(1)                                                       # 연 틀이 끝났다(그 틀의 _process까지)
	assert_int(cs.find_children("*", "SubViewport", true, false).size()).override_failure_message(
			"the preview was built in the frame that opened the screen").is_equal(0)
	var panel_rect: Rect2 = panel.get_global_rect()
	await _sh.frames(3)
	var vps: Array[Node] = cs.find_children("*", "SubViewport", true, false)
	assert_int(vps.size()).override_failure_message("the preview was not built after the opening frame").is_equal(1)
	var vp: SubViewport = vps[0] as SubViewport
	assert_object(cs.get_preview_viewport()).is_same(vp)
	assert_bool(vp.own_world_3d).is_true()
	assert_bool(vp.get_camera_3d() != null).is_true()
	var rig: CharacterRig = cs.get_preview_rig()
	assert_object(rig).is_not_null()
	assert_bool(rig.is_inside_tree()).is_true()
	var ref: CharacterRig = RigFactory.from_assets(s.assets, null, s.logger).create(&"core.rig.boko", LoadoutResolver.visuals(s.progression))
	var want: Dictionary = LoadoutResolver.describe(ref)
	ref.free()
	assert_dict(LoadoutResolver.describe(rig)).is_equal(want)
	assert_bool(panel.get_global_rect().is_equal_approx(panel_rect)).override_failure_message("the preview card moved or resized when the preview arrived: %s → %s" % [
			str(panel_rect), str(panel.get_global_rect())]).is_true()
	var vp_id: int = vp.get_instance_id()
	var rig_id: int = rig.get_instance_id()
	var sigs: PackedStringArray = _signatures(vp)
	vps.clear()
	vp = null
	rig = null
	cs.get_back_button().pressed.emit()
	await _sh.frames(3)
	assert_bool(is_instance_id_valid(vp_id)).override_failure_message("preview viewport not released").is_false()
	assert_bool(is_instance_id_valid(rig_id)).override_failure_message("preview rig not released").is_false()
	var keeper: ShaderKeeper = _sh.scenes().get_shader_keeper()
	assert_bool(sigs.is_empty()).override_failure_message("the preview had no 3D materials").is_false()
	for sig: String in sigs:                                                  # (P7-I1) 닫아 재질이 모두 풀려도 그 셰이더 키는 남는다
		assert_bool(_held(keeper, sig)).override_failure_message(
				"the preview material key was not kept after closing (recompiles on the next open - BUG-0089): %s" % sig).is_true()
	# ③ (P7-I1) 월드맵에 들어가는 덮개 아래 미리 그리기 → 월드맵 위에서 열기
	var sm: SceneManager = _sh.scenes()
	sm.transition_time_scale = 1.0
	assert_bool(s.game.open_world_map().ok).is_true()
	var warm: Dictionary = {}
	var t0: int = Time.get_ticks_msec()
	while sm.is_transitioning() and Time.get_ticks_msec() - t0 < WAIT_MAX_MS:
		await get_tree().process_frame
		var w: SubViewport = _sh.main.find_child(WARMUP_NAME, true, false) as SubViewport
		if w != null and warm.is_empty():
			var wsigs: PackedStringArray = _signatures(w)
			var all_held: bool = not wsigs.is_empty()
			for ws: String in wsigs:
				all_held = all_held and _held(keeper, ws)
			warm = {"setup": _preview_setup(w), "held": all_held, "covered": sm.is_transitioning() and _cover_full()}
	sm.transition_time_scale = 0.0
	assert_bool(sm.is_transitioning()).is_false()
	assert_bool(warm.is_empty()).override_failure_message(
			"the status preview was not drawn under the world map cover (first open on the map compiles the rig shaders - BUG-0089)").is_false()
	if warm.is_empty():
		return
	assert_bool(bool(warm["covered"])).override_failure_message("the warm-up existed while the cover was not full").is_true()
	assert_bool(bool(warm["held"])).override_failure_message("the warm-up keys were not kept by the ShaderKeeper").is_true()
	var cs2: CharacterStatusScreen = ui.push(&"character_status", {"tab": &"wardrobe"}) as CharacterStatusScreen
	assert_object(cs2).is_not_null()
	await _sh.frames(4)
	var vp2: SubViewport = cs2.get_preview_viewport()
	assert_object(vp2).is_not_null()
	assert_dict(_preview_setup(vp2)).override_failure_message("the warm-up is not the same setup as the preview (environment · light · camera · rig)") \
			.is_equal(warm["setup"] as Dictionary)
	for sig2: String in _signatures(vp2):
		assert_bool(_held(keeper, sig2)).override_failure_message("a preview key on the map was not warmed: %s" % sig2).is_true()
	var vp2_id: int = vp2.get_instance_id()
	vp2 = null
	cs2.get_back_button().pressed.emit()
	await _sh.frames(3)
	assert_bool(is_instance_id_valid(vp2_id)).override_failure_message("preview viewport on the map not released").is_false()
	assert_object(_sh.main.find_child(WARMUP_NAME, true, false)).override_failure_message("the warm-up stayed in the tree").is_null()


## (P7-I1) 덮개가 다 덮였나(SceneManager 덮개 — 셸 오버레이 루트의 LoadingOverlay 스크립트 노드)
func _cover_full() -> bool:
	for n: Node in _sh.main.find_children("*", "Control", true, false):
		var sc: Script = n.get_script() as Script
		if sc != null and sc.resource_path == SceneManager.LOADING_OVERLAY_SCRIPT:
			return bool(n.call(&"is_covered"))
	return false


## (P7-I1) root 아래 3D 재질(BaseMaterial3D — 표면 · 덮어쓰기 · 다음 패스)의 ShaderKeeper 서명 — 시험 쪽 독립 훑기(제품 ShaderKeeper의 훑기를 쓰지 않는다)
static func _signatures(root: Node) -> PackedStringArray:
	var found: Dictionary = {}
	for n: Node in [root] + root.find_children("*", "GeometryInstance3D", true, false):
		var mats: Array[Material] = []
		if n is GeometryInstance3D:
			mats.append((n as GeometryInstance3D).material_override)
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			for i: int in range(mi.get_surface_override_material_count()):
				mats.append(mi.get_surface_override_material(i))
			if mi.mesh != null:
				for j: int in range(mi.mesh.get_surface_count()):
					mats.append(mi.mesh.surface_get_material(j))
		for m: Material in mats:
			while m != null:
				if m is BaseMaterial3D:
					found[ShaderKeeper.signature(m)] = m
				m = m.next_pass
	return PackedStringArray(found.keys())


## (P7-I1) ShaderKeeper가 그 서명을 쥐었나(고치기 전에도 있는 held() · signature로 — 서명이 같은 재질이 쥐어져 있나)
static func _held(keeper: ShaderKeeper, sig: String) -> bool:
	for m: Resource in keeper.held():
		if m is Material and ShaderKeeper.signature(m as Material) == sig:
			return true
	return false


## (P7-I1) 미리보기 셋업(크기 뺌): 세계 · 바탕 · 환경 · 해 · 카메라 · 리그 장착 · 재질 서명 — 덮개 아래 미리 그리기가 같은 셰이더 변형을 그리는지 보는 비교 값
static func _preview_setup(vp: SubViewport) -> Dictionary:
	var d: Dictionary = {"own_world": vp.own_world_3d, "transparent": vp.transparent_bg}
	var we: WorldEnvironment = vp.find_children("*", "WorldEnvironment", true, false).front() as WorldEnvironment \
			if not vp.find_children("*", "WorldEnvironment", true, false).is_empty() else null
	if we != null and we.environment != null:
		var e: Environment = we.environment
		d["env"] = [e.background_mode, e.ambient_light_source, e.ambient_light_color, e.ambient_light_energy, e.tonemap_mode]
	var sun: DirectionalLight3D = vp.find_child("Sun", true, false) as DirectionalLight3D
	if sun != null:
		d["sun"] = [sun.shadow_enabled, sun.rotation_degrees.snapped(Vector3.ONE * 0.01), sun.light_energy]
	var cam: Camera3D = vp.get_camera_3d()
	if cam != null:
		d["cam"] = [cam.fov, cam.transform]
	var rig: CharacterRig = vp.find_child("Boko", true, false) as CharacterRig
	if rig != null:
		d["rig"] = LoadoutResolver.describe(rig)
	var sigs: PackedStringArray = _signatures(vp)
	sigs.sort()
	d["sigs"] = sigs
	return d
