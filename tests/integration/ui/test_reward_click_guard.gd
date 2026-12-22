extends GdUnitTestSuite
## (P8-M — BUG-0127 · UI_UX_SPEC §6.11-3 · §6.12 "입력") **성공 하나 = 보상 화면 하나**: 아이가 성공 말풍선을 두 번 · 여러 번 눌러도 별 · 코인을 보지 못한 채
## 보상 화면이 사라지지 않는다. 보상 화면의 단추 줄은 말풍선이 있던 자리에 온다(1280×720 — 말풍선 가운데에 「다시 하기」 · 「섬으로」가 겹친다).
## ① 말풍선을 두 번 누름(진짜 마우스): 둘째 누름이 어느 단추 위에 떨어져도 보상은 그대로 — 고치기 전 = 바로 「다시 하기」 · 「섬으로」 · 「다음으로」
## ② 0.5 s가 넘게 같은 자리를 마구 눌러도 보상은 그대로이고 값이 다 보인다. 손을 멈춘 뒤의 누름 · 다른 자리의 누름은 바로 듣는다
## ③ 움직임 줄이기(연출 없음)에서도 같다 ④ Enter 마구 누르기 · 열리자마자의 Esc도 같다
## **실물**: 셸 전부 · 실제 W1 모듈 · 평가 사슬 · GameManager · CodingEditorScreen · BoardOverlay · RewardScreen. **대역**: TestServices(InMemory 저장 · FakeClock).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W1: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const WINDOW := Vector2i(1280, 720)

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	_p.sh.ui().window_size_override = Vector2i.ZERO
	_p.set_speed(1.0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 처음 하는 아이가 s01을 깨고 성공 말풍선을 누른다(첫 누름) → 보상이 바로 열린다
func _click_the_bubble(reduce_motion: bool = false) -> RewardScreen:
	_p = P4Shell.new()
	await _p.open(self, {"window_size": WINDOW})
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", reduce_motion)
	_p.services().progression.mark_world_entered(W1)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(S01)
	assert_bool(await _p.enter_stage(S01, _p.reference_program(S01))).is_true()
	_p.set_speed(3.0)
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).override_failure_message(_p.state_name()).is_true()
	await _click(_bubble_center())
	assert_str(String(_top())).override_failure_message("the first click did not open the reward").is_equal("reward")
	return _p.sh.ui().get_top_screen() as RewardScreen


func _bubble_center() -> Vector2:
	return _p.screen.board_frame.get_overlay().success_bubble.get_global_rect().get_center()


func _click(at: Vector2, double: bool = false) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.double_click = double and pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
	await _p.sh.frames(1)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
	await _p.sh.frames(1)


func _top() -> StringName:
	return _p.sh.ui().top_screen_id()


func _wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame


func _buttons(reward: RewardScreen) -> Array[Button]:
	var out: Array[Button] = []
	for b: Node in reward.find_child("Buttons", true, false).get_children():
		out.append(b as Button)
	return out


## 그려진 값이 다 보이는가: 별 = 받은 별, 코인 글 = 받은 코인
func _assert_all_shown(reward: RewardScreen, tag: String) -> void:
	var filled: int = 0
	for i: int in range(3):
		filled += 1 if bool(reward.find_child("Star%d" % (i + 1), true, false).get_node(^"Icon").get_meta(&"filled", false)) else 0
	assert_int(filled).override_failure_message("%s: %d stars drawn" % [tag, filled]).is_equal(_p.game().get_last_result().stars)
	var coins: Label = reward.find_child("Coins", true, false).find_child("Value", true, false) as Label
	assert_str(coins.text).override_failure_message(tag).is_equal(tr("core.ui.reward.coins").format({"n": _p.game().get_last_grant().coins}))


## @test-id BUG-0127
## ①
func test_the_second_click_never_reaches_a_reward_button() -> void:
	var reward: RewardScreen = await _click_the_bubble()
	var names: PackedStringArray = PackedStringArray()
	for b: Button in _buttons(reward):
		var which: String = b.name
		names.append(which)
		assert_float(reward.opened_for_sec()).override_failure_message("the test came too late").is_less(RewardScreen.SKIP_AFTER_SEC)
		await _click(b.get_global_rect().get_center(), true)
		assert_str(String(_top())).override_failure_message("a double click pressed %s and the reward is gone (flow %s)" % [which, GameState.flow_name(_p.flow())]) \
				.is_equal("reward")
		assert_int(_p.flow()).is_equal(GameState.Flow.RESULT)
		if _top() != &"reward":
			return
	assert_array(Array(names)).is_equal(["Retry", "ToIsland", "Next"])
	assert_bool(reward.is_animating()).override_failure_message("an early click must not end the show either").is_true()


## ② 말풍선 자리 · 단추 자리마다 90 ms마다 열두 번(약 1.1 s)
func test_mashing_one_spot_never_loses_the_reward() -> void:
	var at: Vector2 = Vector2.ZERO
	for where: String in ["Retry", "bubble", "Next"]:
		var reward: RewardScreen = await _click_the_bubble()
		at = _bubble_center() if where == "bubble" else (reward.find_child("Buttons", true, false).get_node(where) as Button).get_global_rect().get_center()
		for i: int in range(12):
			if reward.opened_for_sec() > 1.6:                                # 바쁜 컴퓨터 — 이어 누름을 먹는 1.5 s(MASH_MAX_SEC) 안에서만 잰다
				break
			await _click(at, i % 2 == 1)
			await _wait_ms(90)
			assert_str(String(_top())).override_failure_message("%s: click %d closed the reward" % [where, i + 1]).is_equal("reward")
			if _top() != &"reward":
				return
		assert_float(reward.opened_for_sec()).is_greater(1.0)
		_assert_all_shown(reward, where)
		if where == "Retry":
			await _wait_ms(550)                                             # 손을 멈췄다가 다시 — 단추가 듣는다
			await _click(at)
			assert_str(String(_top())).override_failure_message("the button is dead after a pause").is_equal("coding_editor")
		elif where == "Next":
			await _click((reward.find_child("Buttons", true, false).get_node(^"ToIsland") as Button).get_global_rect().get_center())
			await _p.idle()                                                 # 다른 자리 = 기다리지 않는다
			assert_int(_p.flow()).override_failure_message("another button must work at once").is_equal(GameState.Flow.HUB)
		await after_test()


## ⑤ (BUG-0136) 서두르는 아이: 별이 차는 동안 「다음으로」를 누르고 쉬지 않고 계속 누른다 — 누름마다 지킴이가 다시 시작되면 단추가 끝내 죽는다(고치기 전: 6 s 넘게)
## @test-id BUG-0136
func test_an_impatient_child_gets_through() -> void:
	for gap: int in [250, 450]:
		var reward: RewardScreen = await _click_the_bubble()
		var next: Button = reward.find_child("Buttons", true, false).get_node(^"Next") as Button
		await _wait_ms(600)
		assert_bool(reward.is_animating()).override_failure_message("the first click must fall into the star show").is_true()
		var t0: int = Time.get_ticks_msec()
		var clicks: int = 0
		while _top() == &"reward" and clicks < 14:
			await _click(next.get_global_rect().get_center())
			clicks += 1
			if clicks == 2:
				assert_str(String(_top())).override_failure_message("the second quick click must not throw the stars away").is_equal("reward")
				_assert_all_shown(reward, "after the show was skipped")
			if _top() == &"reward":
				await _wait_ms(gap)
		var took: int = Time.get_ticks_msec() - t0
		assert_int(clicks).override_failure_message("every %d ms: %d clicks and Next is still dead" % [gap, clicks]).is_less(14)
		assert_int(took).override_failure_message("every %d ms: it took %d ms" % [gap, took]).is_between(1000, 3500)
		await after_test()


## ③
func test_the_same_without_motion() -> void:
	var reward: RewardScreen = await _click_the_bubble(true)
	assert_bool(reward.is_animating()).is_false()
	_assert_all_shown(reward, "reduced motion")
	var at: Vector2 = (reward.find_child("Buttons", true, false).get_node(^"Retry") as Button).get_global_rect().get_center()
	for i: int in range(9):
		await _click(at)
		await _wait_ms(90)
		assert_str(String(_top())).override_failure_message("click %d closed the reward" % (i + 1)).is_equal("reward")
		if _top() != &"reward":
			return


## ④
func test_mashing_enter_or_escape_keeps_the_reward() -> void:
	var reward: RewardScreen = await _click_the_bubble()
	await _key(KEY_ESCAPE)
	assert_str(String(_top())).override_failure_message("Esc right after the reward opened threw it away").is_equal("reward")
	for i: int in range(12):
		await _key(KEY_ENTER)
		await _wait_ms(90)
		assert_str(String(_top())).override_failure_message("Enter %d closed the reward" % (i + 1)).is_equal("reward")
		assert_int(_p.flow()).is_equal(GameState.Flow.RESULT)
		if _top() != &"reward":
			return
	_assert_all_shown(reward, "enter")
	await _wait_ms(550)
	await _key(KEY_ESCAPE)
	assert_str(String(_top())).is_equal("coding_editor")
