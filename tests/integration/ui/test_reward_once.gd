extends GdUnitTestSuite
## **성공 하나 = 보상 화면 하나**(P8-L BUG-0128 · BUG-0129 — UI_UX_SPEC §6.11 · §6.12): 성공한 뒤 보상이 뜨기 전 1.2 s 안에 아이가 무엇을 눌러도 별 · 코인을 보지 못한 채
## 지나가지 않고, 두 번 뜨지도 않고, 일시정지 메뉴 위에 뜨지도 않는다. 결과가 살아 있는지는 보상 화면의 단추가 듣는지로 본다.
## **실물**: 셸(App.boot · UIManager · GameManager · SceneManager) · 실제 W1 s01과 기준 해답 · 퍼즐 화면 · 일시정지 메뉴 · 보상 화면 · 누르기 = Viewport.push_input.
## **대역**: TestServices(저장 · 시계). 시간은 실제로 흐른다(보상 지연 Timer).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const S01: StringName = &"adventure_island.s01"
const Puzzle := preload("res://tests/integration/coding/puzzle_screen_support.gd")

var _p: P4Shell = null
var _rewards: int = 0


func after_test() -> void:
	await _close()


func _close() -> void:
	if _p == null:
		return
	_p.set_speed(1.0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## s01을 성공시켜 "연출이 막 끝나 보상을 기다리는" 때(또는 연출 중 — until = ENDING)에 세운다
func _succeed(until: ExecutionController.State = ExecutionController.State.SUCCEEDED, stars: int = 3) -> void:
	await _close()
	_rewards = 0
	_p = P4Shell.new()
	await _p.open(self)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(S01)
	assert_bool(await _p.enter_stage(S01, _p.reference_program(S01, stars))).is_true()
	_p.set_speed(3.0)
	_p.screen.overlay_requested.connect(func(id: StringName, _a: Dictionary) -> void: _rewards += 1 if id == &"reward" else 0)
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_state(until)).override_failure_message(_p.state_name()).is_true()
	assert_int(_p.flow()).is_equal(GameState.Flow.RESULT)
	assert_int(_rewards).is_equal(0)


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _p.sh.frames(1)


func _wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame


func _stack() -> Array:
	return Array(_p.sh.ui().get_stack_ids())


func _on_reward() -> bool:
	return _p.sh.ui().top_screen_id() == &"reward"


## 보상이 하나 떴고, 그 뒤 3초가 지나도 더 뜨지 않고, 보드는 돌고 있지 않으며, 별은 그 성공의 것이고, 「다시 하기」가 듣는다
func _expect_one_live_reward(what: String, stars: int = 3) -> void:
	assert_bool(await _p.wait_until(_on_reward, 1500)).override_failure_message("%s: no reward - stack %s" % [what, _stack()]).is_true()
	assert_array(_stack()).override_failure_message(what).is_equal(["coding_editor", "reward"])
	await _wait_ms(1700)
	assert_int(_rewards).override_failure_message("%s: rewards asked for" % what).is_equal(1)
	assert_array(_stack()).override_failure_message(what).is_equal(["coding_editor", "reward"])
	assert_bool(_p.controller().is_editing_locked()).override_failure_message("%s: a run goes on under the reward (%s)" % [what, _p.state_name()]).is_false()
	var top: RewardScreen = _p.sh.ui().get_top_screen() as RewardScreen
	assert_int(int(top.get_shown().get("stars", -1))).override_failure_message(what).is_equal(stars)
	top.finish_animation()
	await _click(top.find_child("Retry", true, false) as Control)
	await _p.idle()
	assert_array(_stack()).override_failure_message("%s: the reward does not listen" % what).is_equal(["coding_editor"])
	assert_int(_p.flow()).override_failure_message("%s: the old result is still there" % what).is_equal(GameState.Flow.PUZZLE)


## 성공 뒤 1.2 s 안에 일시정지: 메뉴가 떠 있는 동안 보상은 기다리고, 닫으면 뜬다. 다음 성공은 자기 별을 보인다
## @test-id BUG-0128
func test_the_reward_waits_for_the_pause_menu() -> void:
	await _succeed(ExecutionController.State.SUCCEEDED, 2)
	assert_object(await _p.open_pause()).is_not_null()
	await _wait_ms(1700)
	assert_array(_stack()).override_failure_message("a reward opened over the pause menu").is_equal(["coding_editor", "pause"])
	assert_int(_rewards).is_equal(0)
	assert_bool(_p.sh.ui().back()).is_true()                                  # 계속하기
	await _expect_one_live_reward("pause, resume", 2)
	Puzzle.set_program(_p.session(), _p.reference_program(S01, 3))
	await _p.sh.frames(2)
	_rewards = 0
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	await _expect_one_live_reward("the next success", 3)


## 연출 중에 일시정지해도 같다 · 미션 패널(겹창 — 트리는 멈추지 않는다)과 배움 노트가 덮은 동안에도 기다린다
func test_the_reward_waits_under_anything_that_covers_the_puzzle() -> void:
	await _succeed(ExecutionController.State.ENDING)
	assert_object(await _p.open_pause()).is_not_null()
	await _wait_ms(500)
	assert_bool(_p.sh.ui().back()).is_true()
	assert_bool(await _p.wait_until(_on_reward, 6000)).is_true()
	await _expect_one_live_reward("pause while Boko cheers")
	await _succeed()
	await _click(_p.screen.top_bar.mission_button)
	await _p.sh.frames(2)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("mission_panel")
	await _wait_ms(1700)
	assert_array(_stack()).override_failure_message("a reward opened over the mission panel").is_equal(["coding_editor", "mission_panel"])
	assert_bool(_p.sh.ui().back()).is_true()
	await _expect_one_live_reward("mission panel, back")
	await _succeed()
	await _click(_p.screen.top_bar.guide_button)
	await _p.sh.frames(2)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("learning_guide")
	await _wait_ms(1700)
	assert_str(String(_p.sh.ui().top_screen_id())).override_failure_message("a reward opened over the learning guide").is_equal("learning_guide")
	assert_int(_rewards).is_equal(0)
	assert_bool(_p.sh.ui().back()).is_true()
	await _expect_one_live_reward("learning guide, back")


## 보상을 기다리는 동안 실행 · 한 단계 · 해 보기 · 처음 자리로를 누르면 그때 보상이 보인다 — 새 실행이 밑에서 돌아 보상이 두 겹이 되지 않는다
## @test-id BUG-0129
func test_pressing_run_before_the_reward_shows_the_reward_once() -> void:
	for how: String in ["run", "step", "try", "reset"]:
		await _succeed()
		var t0: int = Time.get_ticks_msec()
		var bar: ControlBar = _p.screen.control_bar
		match how:
			"run":
				await _click(bar.run_button)
			"step":
				await _click(bar.step_button)
			"reset":
				await _click(bar.reset_button)
			"try":
				_p.screen.editor.instant_requested.emit(_p.screen.editor.instant_program_for_node(_p.session().get_program().get_main()[0].node_id))
		await _p.sh.frames(2)
		assert_bool(_on_reward() and Time.get_ticks_msec() - t0 < 900).override_failure_message("%s: the reward must come first - stack %s" % [how, _stack()]).is_true()
		await _expect_one_live_reward(how)


## 일시정지 메뉴의 「다시 실행」 · 「처음 자리로」(연출 중 · 연출 뒤)도 보상을 잃지 않는다
func test_restart_and_reset_in_the_pause_menu_keep_the_reward() -> void:
	for when: ExecutionController.State in [ExecutionController.State.SUCCEEDED, ExecutionController.State.ENDING]:
		for button: String in ["Restart", "Reset"]:
			await _succeed(when)
			var menu: Control = await _p.open_pause()
			assert_object(menu).is_not_null()
			await _click(menu.find_child(button, true, false) as Control)
			await _expect_one_live_reward("%s from the pause menu in %s" % [button, ExecutionController.State.keys()[when]])
