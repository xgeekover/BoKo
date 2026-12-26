extends GdUnitTestSuite
## 새 버전 알리기의 화면(0.6.0 — ADR-0033): 메인 메뉴 카드 · 「새 버전」 화면 · 보호자 공간 상자.
## **실물**: 셸 전부(ShellFixture — App.boot · UIManager · 화면) + UpdateService. **대역**: TestServices + FakeUpdatePort(인터넷 · 파일 · 프로세스 0).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const NEW: String = "99.0.0"
const ButtonIcons = preload("res://tests/integration/ui/test_button_icons.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")

var _sh: ShellFixture = null
var _port: FakeUpdatePort = null
var _platform: FakePlatform = null


func after_test() -> void:
	await _close()


func _close() -> void:
	if _sh == null:
		return
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	_sh = null
	assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


func _open(window: Vector2i = Vector2i.ZERO, last: StringName = &"") -> void:
	_port = FakeUpdatePort.new()
	_port.last = last
	_platform = FakePlatform.new()
	_platform.os_family = &"windows"
	_platform.debug_build = false                                                # 배포판 메뉴(시험 단추 없음)
	_sh = ShellFixture.new()
	var o: Dictionary = {"update_port": _port, "platform": _platform}
	if window != Vector2i.ZERO:
		o["window_size"] = window
	await _sh.open(self, o)
	await _sh.frames(3)


func _menu() -> Control:
	return _sh.ui().get_top_screen()


func _card() -> UpdateCard:
	return _menu().find_child("UpdateCard", true, false) as UpdateCard


func _top() -> String:
	return String(_sh.ui().top_screen_id())


func _screen() -> UpdateScreen:
	return _sh.ui().get_top_screen() as UpdateScreen


func _part(node_name: String) -> Control:
	return _screen().find_child(node_name, true, false) as Control


func _press(b: Control) -> void:
	assert_object(b).is_not_null()
	assert_bool(b.is_visible_in_tree()).is_true()
	var at: Vector2 = b.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.pressed = pressed
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev)
		await _sh.frames(1)
	await _sh.frames(2)


func test_nothing_is_shown_until_a_new_version_is_found() -> void:
	await _open()
	assert_array(_port.calls).contains_exactly(["clean_up", "fetch:list"])
	assert_object(_card()).is_null()
	_port.text_ready.emit("list", false, "")
	await _sh.frames(2)
	assert_object(_card()).is_null()


func test_the_card_does_not_take_the_focus_and_later_hides_it() -> void:
	await _open()
	var before: Control = get_viewport().gui_get_focus_owner()
	_port.answer_new(NEW)
	await _sh.frames(2)
	assert_object(_card()).is_not_null()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(before)
	await _press(_card().find_child("Later", true, false) as Control)
	assert_object(_card()).is_null()
	assert_object(get_viewport().gui_get_focus_owner()).is_not_null()
	assert_str(_top()).is_equal("main_menu")


## 카드 → 어른 확인 → 받기 → 확인 → 저장하고 꺼짐
func test_the_whole_way() -> void:
	await _open()
	_port.answer_new(NEW)
	await _sh.frames(2)
	await _press(_card().find_child("Now", true, false) as Control)
	assert_str(_top()).is_equal("update")
	assert_bool(_part("Gate").visible).is_true()
	assert_bool(_part("StartUpdate").is_visible_in_tree()).override_failure_message("a grown-up first").is_false()
	(_part("GateHold") as ParentHoldButton).held.emit()
	await _sh.frames(2)
	await _press(_part("StartUpdate"))
	assert_int(_sh.services.updates.stage()).is_equal(UpdateService.Stage.DOWNLOADING)
	_port.bytes = 27500000
	await _sh.frames(2)
	assert_str((_part("State") as Label).text).contains("50")
	assert_float((_part("Bar") as ProgressBar).value).is_equal_approx(0.5, 0.01)
	_port.download_ended.emit(&"")
	await _sh.frames(2)
	assert_bool((_part("Back") as Button).disabled).is_true()
	_screen().handle_back()
	assert_str(_top()).is_equal("update")
	assert_int(_platform.quit_calls.size()).is_equal(0)
	_port.unpack_ended.emit(&"")
	await _sh.frames(20)
	assert_array(_port.calls).contains(["swap:" + CoreInfo.CORE_VERSION])
	assert_int(_platform.quit_calls.size()).override_failure_message("saves, then quits").is_equal(1)
	assert_int(_platform.release_calls).is_equal(1)


func test_going_back_stops_the_download() -> void:
	await _open()
	_port.answer_new(NEW)
	await _sh.frames(2)
	_sh.ui().push(&"update", {"gate_passed": true})
	await _sh.frames(2)
	await _press(_part("StartUpdate"))
	_screen().handle_back()
	await _sh.frames(2)
	assert_array(_port.calls).contains(["cancel"])
	assert_str(_top()).is_equal("main_menu")
	assert_int(_sh.services.updates.stage()).is_equal(UpdateService.Stage.OFFER)


func test_a_failure_is_told_and_can_be_tried_again() -> void:
	await _open()
	_port.answer_new(NEW)
	_sh.ui().push(&"update", {"gate_passed": true})
	await _sh.frames(2)
	for code: String in ["download_failed", "no_space"]:
		await _press(_part("StartUpdate"))
		_port.download_ended.emit(StringName(code))
		await _sh.frames(2)
		assert_str((_part("Note") as Label).text).is_equal("core.ui.update.error." + code)
		assert_bool(_part("Note").is_visible_in_tree()).is_true()
		assert_bool(_part("StartUpdate").is_visible_in_tree()).is_true()


func test_a_computer_that_cannot_update_gets_words_instead_of_a_button() -> void:
	await _open()
	_port.block = &"not_here"
	_port.answer_new(NEW)
	_sh.ui().push(&"update", {"gate_passed": true})
	await _sh.frames(2)
	assert_bool(_part("StartUpdate").is_visible_in_tree()).is_false()
	assert_str((_part("Note") as Label).text).is_equal("core.ui.update.block.not_here")


## 모든 상태의 글이 두 언어에 있다(코드로 만드는 키라 정적 검사가 못 본다)
func test_every_state_has_words() -> void:
	for locale: String in ["ko", "en"]:
		var words: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://localization/%s/update.json" % locale)) as Dictionary)["messages"]
		for k: String in ["error.download_failed", "error.bad_file", "error.no_space", "error.start_failed", "block.not_here", "block.read_only", "block.no_space"]:
			assert_bool(words.has("core.ui.update." + k)).override_failure_message(locale + " " + k).is_true()


func test_the_result_of_the_last_update_is_told() -> void:
	await _open(Vector2i.ZERO, &"updated")
	assert_str(str(_sh.ui().get("_toasts")) + str(_sh.ui().get("_toast_item"))).contains("core.ui.toast.updated")


## 카드가 이름 단추 · 메뉴 단추를 덮지 않고 창 안에 있다
func test_the_card_fits() -> void:
	for window: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1366, 768), Vector2i(2560, 1080)]:
		for locale: String in ["ko", "en"]:
			await _open(window)
			_sh.services.settings.set_locale(locale)
			_port.answer_new(NEW)
			await _sh.frames(3)
			var at: String = "%s %s: " % [window, locale]
			var card: Rect2 = _card().get_global_rect()
			assert_bool(_menu().get_global_rect().encloses(card)).override_failure_message(at + "%s outside %s" % [card, _menu().get_global_rect()]).is_true()
			for n: String in ["Profile", "Continue", "Start", "WorldMap", "Settings", "Parent", "Quit"]:
				var b: Control = _menu().find_child(n, true, false) as Control
				if b != null and b.is_visible_in_tree():
					assert_bool(b.get_global_rect().intersects(card)).override_failure_message(at + "%s %s covers %s" % [n, b.get_global_rect(), card]).is_false()
			await _close()


## 화면 공통 규칙(UX-A01 크기 · UX-A02 간격 · UX-A06 주 행동 · 모든 단추에 그림)을 화면 순회가 열지 않는 상태에서도 지킨다 —
## 순회의 앱에는 인터넷 포트가 없어 카드도, 관문 뒤도 열리지 않는다
func test_every_state_keeps_the_screen_rules() -> void:
	for window: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		await _open(window)
		_port.answer_new(NEW)
		await _sh.frames(3)
		_check_rules("%s card" % window, 1)
		_sh.ui().push(&"update", {})
		await _sh.frames(3)
		_check_rules("%s gate" % window, 0)
		_screen().pass_gate()
		await _sh.frames(3)
		_check_rules("%s offer" % window, 1)
		(_part("StartUpdate") as Button).pressed.emit()                          # 창 크기를 바꿔 끼운 시험 — 마우스 자리는 창마다 다르다
		await _sh.frames(3)
		_check_rules("%s downloading" % window, 0)
		_port.download_ended.emit(&"download_failed")
		await _sh.frames(3)
		_check_rules("%s failed" % window, 1)
		_port.block = &"read_only"
		_sh.services.updates.changed.emit()
		await _sh.frames(3)
		_check_rules("%s blocked" % window, 0)
		await _close()


func _check_rules(where: String, primary: int) -> void:
	var root: Node = _sh.ui().get_top_screen()
	var controls: Array[Control] = UiCheck.hit_controls(root)
	assert_int(controls.size()).override_failure_message(where + ": nothing to press").is_greater(0)
	var problems: Array = Array(UiCheck.min_size_problems(controls, root, where)) + Array(UiCheck.spacing_problems(controls, root, where))
	for b: Control in ButtonIcons.buttons_of(root):
		if not b is ParentHoldButton and not ButtonIcons.has_picture(b):
			problems.append("%s: %s has no icon" % [where, b.name])
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
	assert_int(UiCheck.primary_count(root)).override_failure_message(where + ": primary actions").is_equal(primary)


## 「새 버전」 화면: 가장 긴 소식 · 큰 글자 · 모든 까닭에서 카드와 단추가 1280×720 창 안에 있다(내려받을 길이 없어지지 않게)
func test_the_screen_fits_with_the_longest_news() -> void:
	for locale: String in ["ko", "en"]:
		await _longest_news(locale)
		await _close()


func _longest_news(locale: String) -> void:
	await _open(Vector2i(1280, 720))
	_sh.services.settings.set_locale(locale)
	_sh.services.settings.set_value(&"accessibility", &"text_size", "large")
	var news: Array[String] = []
	for i: int in range(6):
		news.append("아주 긴 소식 ".repeat(30) if locale == "ko" else "a very long line ".repeat(20))
	_port.text_ready.emit(FakeUpdatePort.LIST_URL, true, FakeUpdatePort.list_of(NEW))
	_port.text_ready.emit(_port.file_url(NEW, UpdateDocs.manifest_name(NEW)), true, FakeUpdatePort.manifest_of(NEW, &"windows", 55000000, {"ko": news, "en": news}))
	_sh.ui().push(&"update", {"gate_passed": true})
	await _sh.frames(3)
	var window := Rect2(Vector2.ZERO, Vector2(1280.0, 720.0))
	var updates: UpdateService = _sh.services.updates
	for code: StringName in [&"", &"download_failed", &"bad_file", &"no_space", &"start_failed"]:
		if code != &"":
			assert_bool(updates.start()).is_true()
			await _sh.frames(3)
			var running: Rect2 = (_part("StopUpdate").get_parent().get_parent() as Control).get_global_rect()
			assert_bool(window.encloses(running)).override_failure_message("downloading %s" % running).is_true()
			_port.download_ended.emit(code)
			await _sh.frames(3)
		var card: Rect2 = (_part("StartUpdate").get_parent().get_parent() as Control).get_global_rect()
		assert_bool(window.encloses(card)).override_failure_message("%s %s" % [code, card]).is_true()
		assert_bool(_part("StartUpdate").is_visible_in_tree()).is_true()
	for block: StringName in [&"not_here", &"read_only", &"no_space"]:
		_port.block = block
		updates.changed.emit()
		await _sh.frames(3)
		assert_bool(window.encloses((_part("StartUpdate").get_parent().get_parent() as Control).get_global_rect())).override_failure_message(String(block)).is_true()


func test_the_grown_ups_corner_turns_it_off_and_checks_now() -> void:
	await _open()
	_port.text_ready.emit("list", false, "")
	var parent: ParentCornerScreen = _sh.ui().push(&"parent_corner", {}) as ParentCornerScreen
	parent.pass_gate()
	await _sh.frames(3)
	(parent.find_child("UpdateOff", true, false) as Button).pressed.emit()
	assert_bool(_sh.services.updates.is_enabled()).is_false()
	var go: Button = parent.find_child("UpdateGo", true, false) as Button
	go.pressed.emit()
	assert_int(_port.calls.count("fetch:list")).is_equal(2)
	assert_bool(go.disabled).is_true()
	_port.answer_new(NEW)
	await _sh.frames(2)
	assert_str(go.text).is_equal("core.parent.update.open")
	go.pressed.emit()
	await _sh.frames(2)
	assert_str(_top()).is_equal("update")
	assert_bool(_part("Gate").visible).is_false()


## 디버그 · 시험 조립에는 인터넷 포트가 없다 — 상자도 카드도 없다
func test_without_the_port_nothing_is_there() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {})
	await _sh.frames(3)
	assert_object(_card()).is_null()
	var parent: ParentCornerScreen = _sh.ui().push(&"parent_corner", {}) as ParentCornerScreen
	parent.pass_gate()
	await _sh.frames(2)
	assert_object(parent.find_child("Updates", true, false)).is_null()
