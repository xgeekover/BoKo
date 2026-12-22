extends GdUnitTestSuite
## (P4-FP 단계 6 — 화면 기능 시험, 계획 ID 없음) **보상 화면 실제 흐름**(UI_UX_SPEC §6.11·§6.12 · WF-09): 실제 셸 + 실제 W1 s01 ★3 실행(평가 사슬 →
## GameManager RESULT → 퍼즐 화면이 보상 모달을 연다) 뒤 **실제 입력**(Viewport.push_input 키·마우스)으로 단추·키를 누르고 **실제 목적지·보드 상태**를 본다:
##   R08 Esc = 모달만 닫고 퍼즐로(dismiss_result) — 실행이 끝난 자리 그대로(컨트롤러 SUCCEEDED · 그려진 보코 칸 = 끝 칸). 대조: 「다시 하기」 = 처음 자리(IDLE · 시작 칸).
##   R09 「다음으로 ▶」(core.ui.reward.next) = 같은 미션 다음 스테이지 퍼즐(s02 PUZZLE) · 「🏝 섬으로」 = 허브(HUB W1).
##   RB-10 Enter·Space 0.5 s 지킴이: 열리자마자의 Enter·Space는 아무것도 안 함 · 0.5 s 뒤 연출 중 Enter = 연출 끝내기(마우스 규칙과 같음) · (BUG-0127) 손을 멈춘 뒤의
##   Enter = 주 행동(0.5 s 안에 이어 누른 Enter는 먹는다 — 마구 누르기는 test_reward_click_guard.gd).
## **실물**: 셸 전부(App.boot·SceneManager PUZZLE·HUB·UIManager·InputManager)·W1 모듈·StageManager·평가 사슬·GameManager·CodingEditorScreen·
##   PuzzleStage(절차 리그)·ExecutionController·RewardScreen. **대역**: TestServices(InMemory 저장·FakeClock 등).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W1: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const S02: StringName = &"adventure_island.s02"
const OUTSIDE := Vector2(24.0, 24.0)          # 모달 카드 밖(바탕 어둠) — 1280×720·1920×1080 모두

var _p: P4Shell = null
var _start: Vector2i = Vector2i(-99, -99)


func before_test() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	_p.set_speed(3.0)


func after_test() -> void:
	_p.set_speed(1.0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

## 이 섬에 들어온(허브 첫 진입 기록) · s01 안내를 본 아이 → 시험 씬 → T7 s01(★3 기준 해답) → 실행 단추 실제 클릭 → 성공 → RESULT → 보상 모달이 맨 위
func _to_reward(stage_id: StringName) -> RewardScreen:
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(stage_id)
	if not _p.game().open_test_scene(ShellFixture.TEST_SCENE).ok:
		return null
	await _p.idle()
	if not await _p.enter_stage(stage_id, _p.reference_program(stage_id)):
		return null
	_start = _actor_cell()
	await _click(_p.screen.control_bar.run_button)
	if not await _p.wait_state(ExecutionController.State.SUCCEEDED):
		return null
	if not await _p.wait_until(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward"):
		return null
	return _p.sh.ui().get_top_screen() as RewardScreen



## 그려진 보코 칸(ActorView 자리 ÷ 칸 크기)
func _actor_cell() -> Vector2i:
	var pos: Vector3 = _p.presenter().get_actor_view().position
	return Vector2i(roundi(pos.x / BoardView.CELL_SIZE), roundi(pos.z / BoardView.CELL_SIZE))


## 시뮬레이션 보코 칸(세션 월드 스냅숏)
func _world_cell() -> Vector2i:
	var a: Dictionary = _p.session().get_world().snapshot().actor
	return Vector2i(a["cell"])


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await _p.sh.frames(1)
	await _p.sh.frames(2)


func _click(c: Control) -> void:
	await _click_at(c.get_global_rect().get_center())


func _click_at(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _p.sh.frames(1)
	await _p.sh.frames(3)


func _button(reward: RewardScreen, node_name: String) -> Button:
	return reward.find_child("Buttons", true, false).find_child(node_name, false, false) as Button


## 열린 지 0.5 s가 지날 때까지(그 앞의 누름은 화면이 먹는다)
func _past_the_guard(reward: RewardScreen) -> void:
	await _p.wait_until(func() -> bool: return reward.opened_for_sec() >= RewardScreen.SKIP_AFTER_SEC + 0.05)


## 연출이 끝날 때까지(지킴이 0.5 s 뒤 바깥 어둠 누름 — 마우스 규칙 "아무 곳 클릭")
func _finish(reward: RewardScreen) -> void:
	await _past_the_guard(reward)
	if reward.is_animating():
		await _click_at(OUTSIDE)
	await _p.wait_until(func() -> bool: return not reward.is_animating())


# ------------------------------------------------------------------ R08 · 다시 하기 대조

## Esc(실제 키) = 보상 모달만 닫고 퍼즐로 — 실행이 끝난 자리 그대로(잃는 것 없음): 컨트롤러 SUCCEEDED · 그려진 보코 = 시뮬레이션 보코 = 끝 칸(시작 칸 아님)
func test_r08_esc_keeps_the_board_where_the_run_ended() -> void:
	var reward: RewardScreen = await _to_reward(S01)
	assert_object(reward).override_failure_message("reward did not open (flow %s)" % GameState.flow_name(_p.flow())).is_not_null()
	var end_cell: Vector2i = _world_cell()
	assert_vector(end_cell).override_failure_message("the run did not move Boko").is_not_equal(_start)
	assert_vector(_actor_cell()).is_equal(end_cell)
	var blocks: int = _p.screen.editor.block_count()
	await _past_the_guard(reward)                                  # (BUG-0127) 열리자마자의 Esc는 먹는다
	await _key(KEY_ESCAPE)
	assert_str(String(_p.sh.ui().top_screen_id())).override_failure_message("Esc left %s on top" % _p.sh.ui().top_screen_id()).is_equal("coding_editor")
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)
	assert_int(_p.controller().get_state()).override_failure_message("Esc reset the board (state %s)" % _p.state_name()) \
			.is_equal(ExecutionController.State.SUCCEEDED)
	await _p.sh.frames(3)
	assert_vector(_world_cell()).is_equal(end_cell)
	assert_vector(_actor_cell()).override_failure_message("Esc moved Boko back to the start").is_equal(end_cell)
	assert_int(_p.screen.editor.block_count()).is_equal(blocks)


## 「↺ 다시 하기」(실제 클릭) = 모달 닫기 + 처음 자리(IDLE · 보코 시작 칸) · 프로그램 그대로(Restart와 다름 — 실행하지 않음)
func test_retry_resets_to_the_start_and_keeps_the_program() -> void:
	var reward: RewardScreen = await _to_reward(S01)
	assert_object(reward).is_not_null()
	var blocks: int = _p.screen.editor.block_count()
	await _finish(reward)
	await _click(_button(reward, "Retry"))
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("coding_editor")
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)
	assert_int(_p.controller().get_state()).is_equal(ExecutionController.State.IDLE)
	await _p.sh.frames(3)
	assert_vector(_world_cell()).is_equal(_start)
	assert_vector(_actor_cell()).is_equal(_start)
	assert_int(_p.screen.editor.block_count()).is_equal(blocks)


# ------------------------------------------------------------------ R09 목적지

## 「다음으로 ▶」(주 행동 · 실제 클릭) = 같은 미션(m01)의 다음 스테이지 s02 퍼즐 — 섬(허브)이 아니다
func test_r09_next_opens_the_next_stage_of_the_mission() -> void:
	var reward: RewardScreen = await _to_reward(S01)
	assert_object(reward).is_not_null()
	assert_str(String(reward.get_shown()["primary"])).is_equal("next")
	await _finish(reward)
	await _click(_button(reward, "Next"))
	await _p.idle()
	assert_int(_p.flow()).override_failure_message("next went to %s" % GameState.flow_name(_p.flow())).is_equal(GameState.Flow.PUZZLE)
	assert_str(String(_p.session().stage.stage_id)).is_equal(String(S02))
	assert_object(_p.sh.ui().get_top_screen() as CodingEditorScreen).is_not_null()


## 「🏝 섬으로」(실제 클릭) = 그 섬 허브(HUB W1)
func test_r09_to_island_goes_to_the_hub() -> void:
	var reward: RewardScreen = await _to_reward(S01)
	assert_object(reward).is_not_null()
	await _finish(reward)
	await _click(_button(reward, "ToIsland"))
	await _p.idle()
	assert_int(_p.flow()).override_failure_message("to_island went to %s" % GameState.flow_name(_p.flow())).is_equal(GameState.Flow.HUB)
	assert_object(_p.hub()).is_not_null()


# ------------------------------------------------------------------ RB-10 Enter·Space 지킴이

## 열리자마자(0.5 s 안) Enter·Space(실제 키 — 실행 단추를 누르던 손) = 아무것도 안 함 · 0.5 s 뒤 연출 중 Enter = 연출 끝내기 · 그다음 Enter = 주 행동(s02)
func test_rb10_enter_and_space_are_guarded_for_half_a_second() -> void:
	var reward: RewardScreen = await _to_reward(S01)
	assert_object(reward).is_not_null()
	assert_bool(reward.is_animating()).is_true()
	assert_float(reward.opened_for_sec()).override_failure_message("the test came too late to see the guard").is_less(RewardScreen.SKIP_AFTER_SEC)
	await _key(KEY_ENTER)
	await _key(KEY_SPACE)
	assert_float(reward.opened_for_sec()).is_less(RewardScreen.SKIP_AFTER_SEC)
	assert_str(String(_p.sh.ui().top_screen_id())).override_failure_message("an early Enter acted (top %s)" % _p.sh.ui().top_screen_id()).is_equal("reward")
	assert_int(_p.flow()).is_equal(GameState.Flow.RESULT)
	assert_bool(reward.is_animating()).override_failure_message("an early Enter ended the animation").is_true()
	await _p.wait_until(func() -> bool: return reward.opened_for_sec() >= RewardScreen.SKIP_AFTER_SEC + 0.05)
	assert_bool(reward.is_animating()).is_true()
	await _key(KEY_ENTER)
	assert_bool(reward.is_animating()).override_failure_message("Enter during the animation did not finish it").is_false()
	assert_str(String(_p.sh.ui().top_screen_id())).override_failure_message("Enter during the animation pressed the primary action").is_equal("reward")
	assert_int(_p.flow()).is_equal(GameState.Flow.RESULT)
	await get_tree().create_timer(RewardScreen.SKIP_AFTER_SEC + 0.05).timeout     # (BUG-0127) 이어 누르는 손이 아니게
	await _key(KEY_ENTER)
	await _p.idle()
	assert_int(_p.flow()).override_failure_message("Enter after the animation did not press the primary action").is_equal(GameState.Flow.PUZZLE)
	assert_str(String(_p.session().stage.stage_id)).is_equal(String(S02))


## 마우스 "아무 곳 클릭"(WF-09): 0.5 s 안의 바깥 누름 = 아무것도 안 함 · 0.5 s 뒤 바깥 어둠 누름 = 남은 연출 끝(모달은 그대로)
func test_mouse_click_outside_after_half_second_finishes_the_animation() -> void:
	var reward: RewardScreen = await _to_reward(S01)
	assert_object(reward).is_not_null()
	assert_bool(reward.is_animating()).is_true()
	await _click_at(OUTSIDE)
	if reward.opened_for_sec() < RewardScreen.SKIP_AFTER_SEC:
		assert_bool(reward.is_animating()).override_failure_message("an early click ended the animation").is_true()
	await _p.wait_until(func() -> bool: return reward.opened_for_sec() >= RewardScreen.SKIP_AFTER_SEC + 0.05)
	assert_bool(reward.is_animating()).is_true()
	await _click_at(OUTSIDE)
	assert_bool(reward.is_animating()).override_failure_message("clicking outside the card did not finish the animation").is_false()
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("reward")
	var coins: Label = reward.find_child("Coins", true, false).find_child("Value", true, false) as Label
	assert_str(coins.text).is_equal(tr("core.ui.reward.coins").format({"n": _p.game().get_last_grant().coins}))


# ------------------------------------------------------------------ CR-I1-1 보상 지연 = 화면 수명(Queen D-087)

## 성공(SUCCEEDED — 배너 1.2 s 보상 지연이 막 시작) 직후 퍼즐을 떠나 메인 메뉴로(T11). 떠난 뒤 가라앉힌 object_count(A) = 지연이 끝났을 시각 뒤
## (성공 + 1.6 s) object_count(B) — 예전 SceneTree 타이머는 화면이 해제돼도 트리에 남아 1.2 s에 풀리며 정확히 1 줄었다(LK-T02 흔들림 — P4-I1 §4).
## 그 사이 보상 모달 0 · ERROR 0
func test_cr_i1_1_leaving_before_the_reward_leaves_no_timer_behind() -> void:
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S01)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	assert_bool(await _p.enter_stage(S01, _p.reference_program(S01))).is_true()
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	var t0: int = Time.get_ticks_msec()
	var left: bool = _p.game().leave_stage(Route.Kind.MAIN_MENU).ok
	await _p.idle(3)
	# A·B는 같은 길(_sample)로 잰다 · 그 사이에 단언을 부르지 않는다 — GdUnit 단언 객체·코루틴 상태가 object_count를 늘린다(LK-T02와 같은 까닭 — N-G10)
	var a: int = await _sample()
	var a_ms: int = Time.get_ticks_msec() - t0
	while Time.get_ticks_msec() - t0 < int(UiTokens.BANNER_SEC * 1000.0) + 400:
		await get_tree().process_frame
	var b: int = await _sample()
	print("CR_I1_1 objects A=%d (at %d ms) B=%d" % [a, a_ms, b])
	assert_bool(left).is_true()
	assert_int(a_ms).override_failure_message("measured A too late (%d ms) — cannot see the 1.2 s timer" % a_ms).is_less(int(UiTokens.BANNER_SEC * 1000.0))
	assert_int(b).override_failure_message("object_count changed after leaving the puzzle: %d -> %d (a timer outlived the screen)" % [a, b]).is_equal(a)
	assert_str(String(_p.sh.ui().top_screen_id())).is_not_equal("reward")
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)


## 보상 지연 Timer는 퍼즐 화면 자식(RewardDelay) — 성공하면 돌고, 화면을 떠나면 화면과 함께 해제된다 · 떠난 뒤 1.5 s 동안 그 Timer 울림 0
func test_cr_i1_1_reward_delay_timer_is_a_screen_child() -> void:
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S01)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	assert_bool(await _p.enter_stage(S01, _p.reference_program(S01))).is_true()
	var screen: CodingEditorScreen = _p.screen
	assert_bool(screen.has_method(&"reward_delay_timer")).override_failure_message("the reward delay is not owned by the screen").is_true()
	var t: Timer = screen.call(&"reward_delay_timer") as Timer
	assert_object(t).is_not_null()
	assert_object(t.get_parent()).is_same(screen)
	assert_bool(t.is_stopped()).is_true()
	var fired: Array[int] = [0]
	t.timeout.connect(func() -> void: fired[0] += 1)
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	assert_bool(t.is_stopped()).override_failure_message("the reward delay did not start on success").is_false()
	var ref: WeakRef = weakref(t)
	t = null
	screen = null
	assert_bool(_p.game().leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
	await _p.idle(3)
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1500:
		await get_tree().process_frame
	assert_object(ref.get_ref()).override_failure_message("the reward delay timer outlived the screen").is_null()
	assert_int(fired[0]).override_failure_message("the reward delay fired after the screen left").is_equal(0)
	assert_str(String(_p.sh.ui().top_screen_id())).is_not_equal("reward")


func _objects() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_COUNT))


## 프레임 셋을 흘린 뒤 object_count(A·B를 같은 길로)
func _sample() -> int:
	for i: int in range(3):
		await get_tree().process_frame
	return _objects()
