extends GdUnitTestSuite
## 섬에서 마우스로 단추를 쓴 뒤에도 키는 보코의 것(BUG-0152 — 2026-12-26 사용자가 0.5.0을 하다 찾음): ≡을 마우스로 눌러 설정에 다녀온 뒤
## Space(점프)를 누를 때마다 「잠깐 쉬기」가 다시 열렸다. 단추가 초점을 갖고 있었고, Space · Enter는 초점 단추도 누르기 때문이다(`ui_accept`).
## 마우스와 키는 실제 입력 길(Viewport.push_input — GUI → InputManager → UIManager · 허브).
## **실물**: 셸 전부(main.tscn · App.boot · UIManager · InputManager · 일시정지 · 설정 · 보코 화면) · W1 모듈 · 허브 · 탐험 HUD.
## **대역**: TestServices(FakeClock · InMemory 저장 · MemoryLogSink).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const W1: StringName = &"adventure_island"
const HUD: String = "explore_hud"

var _p: P4Shell = null
var _actions: Array[StringName] = []


func after_test() -> void:
	if _p != null:
		_p.game().set_overlay(GameState.Overlay.PAUSED, false)
		_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
		var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev)
		await _p.sh.frames(1)
	await _p.sh.frames(2)


func _click(c: Control) -> void:
	assert_object(c).override_failure_message("nothing to click on %s" % _top()).is_not_null()
	var at: Vector2 = c.get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	get_viewport().push_input(move)
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.pressed = pressed
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev)
		await _p.sh.frames(1)
	await _p.sh.frames(6)


func _click_named(node_name: String) -> void:
	await _click(_p.sh.ui().get_top_screen().find_child(node_name, true, false) as Control)


func _top() -> String:
	return String(_p.sh.ui().top_screen_id())


## 첫 방문 허브(오프닝 이야기는 Esc로 넘김) — 조작 안내 카드가 떠 있다
func _enter() -> ExploreHud:
	_p = P4Shell.new()
	await _p.open(self)
	assert_bool(await _p.enter_world(W1)).override_failure_message(str(_p.transitions)).is_true()
	await _p.sh.frames(3)
	var guard: int = 0
	while _top() != HUD and guard < 10:
		await _key(KEY_ESCAPE)
		guard += 1
	assert_str(_top()).is_equal(HUD)
	_actions.clear()
	_p.sh.input().action_triggered.connect(func(a: StringName) -> void: _actions.append(a))
	return _p.sh.ui().get_top_screen() as ExploreHud


## 키 하나가 보코에게만 갔는가: 화면 그대로 · 초점 없음 · 길 안내 그대로 · (want가 있으면) 그 행동 한 번
func _only_boko(code: Key, want: StringName, after: String) -> void:
	var guide: bool = _p.hub().is_guide_visible()
	_actions.clear()
	await _key(code)
	var name_of: String = OS.get_keycode_string(code)
	assert_str(_top()).override_failure_message("%s after %s opened %s" % [name_of, after, _top()]).is_equal(HUD)
	assert_bool(_p.hub().is_guide_visible()).override_failure_message("%s after %s switched the guide" % [name_of, after]).is_equal(guide)
	assert_object(get_viewport().gui_get_focus_owner()).override_failure_message("%s after %s: a button has the focus" % [name_of, after]).is_null()
	if want != &"":
		assert_array(_actions).override_failure_message("%s after %s gave %s" % [name_of, after, str(_actions)]).is_equal([want])


func _all_keys(after: String) -> void:
	for i: int in 3:
		await _only_boko(KEY_SPACE, &"jump", after)
	for arrow: Key in [KEY_DOWN, KEY_LEFT, KEY_UP, KEY_RIGHT]:
		await _only_boko(arrow, &"", after)
	await _only_boko(KEY_ENTER, &"interact", after)


## @test-id BUG-0152
## 사용자가 알려 준 차례 그대로: 마우스로 ≡ → 설정 → 뒤로 → 계속하기 → Space 세 번 = 점프 세 번, 메뉴는 열리지 않는다. 화살표 · Enter도 같다.
## 변이: 단추가 초점을 받게 되돌림 → 첫 Space에서 pause
func test_space_only_jumps_after_the_menu_was_used_with_the_mouse() -> void:
	var hud: ExploreHud = await _enter()
	await _only_boko(KEY_SPACE, &"jump", "nothing")
	await _click(hud.get_pause_button())
	assert_str(_top()).is_equal("pause")
	await _click_named("Settings")
	assert_str(_top()).is_equal("settings")
	await _click_named("Back")
	assert_str(_top()).is_equal("pause")
	await _click_named("Resume")
	assert_str(_top()).is_equal(HUD)
	await _all_keys("pause, settings, back and resume by mouse")
	await _click(hud.get_pause_button())                                   # 마우스로는 그대로 다시 열린다
	assert_str(_top()).is_equal("pause")
	await _key(KEY_ESCAPE)
	assert_str(_top()).is_equal(HUD)
	await _all_keys("pause by mouse and Esc")


## @test-id BUG-0152
## 같은 까닭의 다른 단추: 할 일 카드(길 안내가 Space마다 켜졌다 꺼짐) · 👕(보코 화면이 다시 열림) · 조작 안내 ✕
func test_the_other_hub_buttons_leave_the_keys_alone_too() -> void:
	var hud: ExploreHud = await _enter()
	assert_bool(hud.is_controls_card_visible()).is_true()
	await _click(hud.find_child("Close", true, false) as Control)
	assert_bool(hud.is_controls_card_visible()).is_false()
	await _all_keys("closing the controls card")
	var guide: bool = _p.hub().is_guide_visible()
	await _click(hud.get_tracker_button())
	assert_bool(_p.hub().is_guide_visible()).override_failure_message("the card no longer works with the mouse").is_equal(not guide)
	await _all_keys("the tracker card")
	await _click(hud.get_boko_button())
	assert_str(_top()).is_equal("character_status")
	await _click_named("Back")
	assert_str(_top()).is_equal(HUD)
	await _all_keys("the Boko screen")


## @test-id BUG-0152
## 뒤에 단추가 더 생겨도: 이 화면에는 초점을 받는 것이 하나도 없다(글의 화면 읽기 전용 초점은 괜찮다)
func test_nothing_on_the_hub_screen_can_take_the_focus() -> void:
	var hud: ExploreHud = await _enter()
	var bad: PackedStringArray = PackedStringArray()
	var buttons: int = 0
	for n: Node in hud.find_children("*", "Control", true, false):
		var c: Control = n as Control
		buttons += int(c is BaseButton)
		if c.focus_mode == Control.FOCUS_ALL or c.focus_mode == Control.FOCUS_CLICK:
			bad.append(String(hud.get_path_to(c)))
	assert_int(buttons).is_greater_equal(5)                                # ≡ · 월드맵 · 보코 · 할 일 카드 · ✕
	assert_array(Array(bad)).override_failure_message("these take the focus: %s" % str(bad)).is_empty()
