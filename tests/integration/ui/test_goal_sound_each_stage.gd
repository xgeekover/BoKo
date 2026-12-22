extends GdUnitTestSuite
## (P8-M — BUG-0130 · UI_UX_SPEC §6.14 "목표 진행" 줄) 목표를 이루는 순간의 팡파르(core.sfx.goal)는 **스테이지마다** 난다. 스테이지마다 한 번에 푸는 아이는
## 실행 번호가 언제나 1이라, 고치기 전에는 첫 스테이지 뒤로 목표 소리가 나지 않았다. 소리 = 셸 AudioManager의 재생 기록(sfx_played).
## **실물**: 셸 전부(App.boot · SceneManager PUZZLE · UIManager · AudioManager) · 실제 W1 모듈 · 평가 사슬 · 보상 화면 「다음으로」. **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const STAGES: Array[StringName] = [&"adventure_island.s01", &"adventure_island.s02"]          # 첫 미션의 두 스테이지(「다음으로」로 이어진다)

var _p: P4Shell = null
var _heard: Array[StringName] = []


func before_test() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	_p.services().progression.mark_world_entered(&"adventure_island")
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	(_p.sh.main.call(&"audio_manager") as AudioManager).sfx_played.connect(func(ref: StringName) -> void: _heard.append(ref))


func after_test() -> void:
	_p.set_speed(1.0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _click(c: Control) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = c.get_global_rect().get_center()
		ev.global_position = ev.position
		get_viewport().push_input(ev, true)
	await _p.sh.frames(2)


## @test-id BUG-0130
func test_every_stage_solved_at_the_first_try_plays_the_goal_sound() -> void:
	for sid: StringName in STAGES:
		_p.mark_stage_guides_seen(sid)
	assert_bool(await _p.enter_stage(STAGES[0], _p.reference_program(STAGES[0]))).is_true()
	for sid: StringName in STAGES:
		assert_str(String(_p.session().stage.stage_id)).is_equal(String(sid))
		_p.set_speed(3.0)
		_heard.clear()
		await _click(_p.screen.control_bar.run_button)
		assert_bool(await _p.wait_until(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward")).override_failure_message("%s: %s" % [sid, _p.state_name()]).is_true()
		assert_int(_p.controller().get_generation()).override_failure_message("this test needs the first run of each stage").is_equal(1)
		assert_int(_heard.count(&"core.sfx.goal")).override_failure_message("%s: goal sound %d times — heard %s" % [sid, _heard.count(&"core.sfx.goal"), str(_heard)]).is_equal(1)
		if sid == STAGES[-1]:
			return
		var reward: RewardScreen = _p.sh.ui().get_top_screen() as RewardScreen
		assert_bool(await _p.wait_until(func() -> bool: return not reward.is_animating() and reward.opened_for_sec() > RewardScreen.SKIP_AFTER_SEC)).is_true()
		await _click(reward.find_child("Buttons", true, false).get_node(^"Next") as Button)
		await _p.idle()
		_p.screen = _p.sh.ui().get_top_screen() as CodingEditorScreen
		_p.stage().get_camera_rig().skip_intro()
		P4Shell.Puzzle.set_program(_p.session(), _p.reference_program(_p.session().stage.stage_id))
		await _p.sh.frames(2)
