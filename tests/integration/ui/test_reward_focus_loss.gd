extends GdUnitTestSuite
## (P5-RF — 창 all_worlds 1/2 실패 원인 조사, 계획 ID 없음) **창 포커스를 잃었다 돌아와도 보상 화면 값은 그대로다** + **실패 모양을 만드는 길**.
## 실패 증거(창 all_worlds · 같은 커밋 다시 돌리면 통과): 걸음 w1_s06_run에서 기대 {screen: reward, visible: Buttons}는 맞았는데 값 확인 8 s 동안
##   reward.stars want=3 got=0 · reward.coins want="no grant" got="" · reward.xp want="no grant" got="" — 제품 로그에는 s06 성공 평가(★3) 뒤
##   `exec: ignored_call pause`·`resume`(state SUCCEEDED) 두 줄만 있고 그 뒤 로그가 없다(경로 요청 없음).
## 이 시험이 보이는 것(실제 셸 + 실제 W1 s06 ★3 기준 해답 + 실제 입력 길 Viewport.push_input, 판정은 **점검 대본의 값 읽기 그대로** — p4_flow.gd
## value_problems·reward_drawn·reward_expected·expectation_met):
##   ① 포커스 잃음·되찾음(엔진이 OS에서 받아 하는 그대로 — SceneTree에 APPLICATION_FOCUS_OUT/IN, 루트 창에 WM_WINDOW_FOCUS_OUT/IN)만으로는
##      보상이 흔들리지 않는다: 성공 직후(보상 지연 1.2 s 안) · 보상이 열리는 동안 내내 잃은 채 · 보상 연출 중 — 어느 때든 맨 위 = 보상,
##      GameManager RESULT · get_last_grant() 있음 · 대본 값 확인 통과. 로그 두 줄(ignored_call pause·resume, state SUCCEEDED)은 실패 실행과 같다.
##   ② 실패 모양 = 보상 모달이 닫히고 dismiss_result(T9 — 로그 없음)가 불린 뒤의 모양이다: 보상이 열린 뒤(기대가 맞은 뒤) 대본이 보내지 않은
##      입력 하나 — Esc(ui_back → RewardScreen.handle_back) 또는 「↺ 다시 하기」 누름 — 이면 대본 값 확인이 실패 실행과 **같은 세 줄**을 낸다
##      (맨 위 = coding_editor, Flow PUZZLE → get_last_grant() = null → "no grant", 그려진 별 0, 카드 글 없음).
## 결론(메모 PHASE5_NOTES_RF): 제품 길에는 포커스만으로 보상을 닫거나 RESULT를 벗어나는 곳이 없다 — 실패 실행의 포커스 이동과 함께 창에 들어온
##   **대본 밖 입력**(사람·다른 창의 클릭·키)이 보상을 닫았다(대본·환경 문제). 대본은 그 입력을 막고 기록한다(p4_flow external_input·focus).
##   ③ 대책 확인: 점검 노드(p4_driver.gd — 대본은 돌리지 않고 붙이기만)가 있으면 표식 없는 Esc·「다시 하기」 클릭은 먹혀 보상이 그대로(값 확인 통과)
##      이고 external_input·focus로 세며, 대본 자기 입력(_push 표식)은 그대로 닿는다.
## **실물**: 셸 전부(App.boot·SceneManager·UIManager·InputManager)·W1 모듈·평가 사슬·GameManager·CodingEditorScreen·PuzzleStage·
##   ExecutionController·RewardScreen · 점검 대본 p4_flow.gd(읽기 함수만). **대역**: TestServices(InMemory 저장·FakeClock 등).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P4Flow = preload("res://tools/development/auto_playcheck/p4_flow.gd")
const P4Driver = preload("res://tools/development/auto_playcheck/p4_driver.gd")
const W1: StringName = &"adventure_island"
const S06: StringName = &"adventure_island.s06"
const BEFORE_S06: PackedStringArray = ["adventure_island.s01", "adventure_island.s02", "adventure_island.s03", "adventure_island.s04",
		"adventure_island.s05"]
## 점검 대본 걸음 w1_s06_run의 기대·값 확인(p4_worlds.gd 그대로)
const RUN_EXPECT: Dictionary = {"screen": "reward", "visible": "Buttons"}
const RUN_CHECK: Dictionary = {"reward": {"stars": 3}}
## 실패 실행(창 all_worlds)의 값 확인 결과 세 줄
const FAILING_PROBLEMS: Array = [
	{"check": "reward.stars", "want": 3, "got": 0},
	{"check": "reward.coins", "want": "no grant", "got": ""},
	{"check": "reward.xp", "want": "no grant", "got": ""},
]

var _p: P4Shell = null
var _flow: RefCounted = null          # 점검 대본 몸통(읽기만 — 같은 셸을 본다)
var _guard: Node = null               # ③ 점검 노드(대본 없이 막음·기록만)


func before_test() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	_p.set_speed(3.0)
	_flow = P4Flow.new()
	_flow.set(&"main", _p.sh.main)
	_flow.set(&"tree", get_tree())


func after_test() -> void:
	_focus(false)                       # 시험이 실패해 잃은 채로 끝났어도 다음 시험은 되찾은 상태에서
	_p.set_speed(1.0)
	_flow = null
	if _guard != null and is_instance_valid(_guard):
		_guard.queue_free()
	_guard = null
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

## s01~s05 끝낸 기록 · 섬 첫 진입 · s06 안내 본 아이 → 시험 씬 → T7 s06(★3 기준 해답)
func _enter_s06() -> bool:
	var data: SaveData = _p.services().save.get_data()
	for sid: String in BEFORE_S06:
		data.stages[sid] = {"completed": true, "best_stars": 3, "attempts": 1}
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S06)
	if not _p.game().open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await _p.idle()
	return await _p.enter_stage(S06, _p.reference_program(S06))


## 실행 단추 실제 클릭(대본 걸음 w1_s06_run과 같은 길 — 대본 표식을 단 누름: ③ 점검 노드가 있어도 닿는다) → SUCCEEDED(평가 사슬이 RESULT로 —
## 보상 지연 1.2 s가 막 시작)
func _run_to_success() -> bool:
	await _click_at(_p.screen.control_bar.run_button.get_global_rect().get_center(), true)
	return await _p.wait_state(ExecutionController.State.SUCCEEDED)


## 엔진이 OS 포커스 변화를 받아 하는 그대로: 루트 창 WM_WINDOW_FOCUS_OUT/IN(Window._event_callback의 창 알림) + SceneTree
## APPLICATION_FOCUS_OUT/IN(MainLoop 알림 — SceneTree가 루트부터 모든 노드에 퍼뜨린다. 퍼즐 화면 PuzzleStage._notification이 받는 것)
func _focus(lost: bool) -> void:
	get_tree().root.propagate_notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT if lost else Node.NOTIFICATION_WM_WINDOW_FOCUS_IN)
	get_tree().notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT if lost else MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)


func _reward_on_top() -> bool:
	return await _p.wait_until(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward")


## (BUG-0127) 보상이 누름을 받기 시작할 때까지: 열린 지 0.5 s가 지나고 연출이 끝남(그 앞의 누름 · Esc는 화면이 먹는다 — test_reward_click_guard.gd)
func _reward_ready() -> void:
	var reward: RewardScreen = _p.sh.ui().get_top_screen() as RewardScreen
	await _p.wait_until(func() -> bool: return not reward.is_animating() and reward.opened_for_sec() >= RewardScreen.SKIP_AFTER_SEC + 0.05)


## 대본 expect(RUN_EXPECT)가 맞을 때까지(전환 없음 ∧ 맨 위 reward ∧ Buttons 보임)
func _expect_met() -> bool:
	return await _p.wait_until(func() -> bool:
		return not bool(_flow.call(&"transitioning")) and bool(_flow.call(&"expectation_met", RUN_EXPECT)))


## 대본 check_values와 같은 판정: 상한(CHECK_TIMEOUT_S) 안에 value_problems가 비면 [] · 아니면 마지막 관찰의 다른 점
func _check_like_the_script() -> Array:
	var t0: int = Time.get_ticks_msec()
	var bad: Array = []
	while true:
		bad = _flow.call(&"value_problems", RUN_CHECK) as Array
		if bad.is_empty() or Time.get_ticks_msec() - t0 > int(P4Flow.CHECK_TIMEOUT_S * 1000.0):
			break
		await get_tree().process_frame
	return bad


## 로그(MemoryLogSink — debug 포함)의 exec ignored_call 중 call·state만
func _ignored_calls() -> Array:
	var out: Array = []
	for e: Dictionary in _p.sh.mem_log.find(BokoLog.Level.DEBUG, &"exec", &"ignored_call"):
		var d: Dictionary = e["data"]
		out.append([String(d.get("call", "")), String(d.get("state", ""))])
	return out


## 마우스 누름·뗌(Viewport.push_input). script = 대본 표식(p4_flow._push와 같은 메타) — 아니면 표식 없는 입력(창에 들어온 사람 손과 같다)
func _click_at(at: Vector2, script: bool = false) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		if script:
			ev.set_meta(P4Flow.OWN_INPUT_META, true)
		get_viewport().push_input(ev, true)
		await _p.sh.frames(1)
	await _p.sh.frames(3)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await _p.sh.frames(1)
	await _p.sh.frames(2)


func _state() -> String:
	return "top=%s flow=%s grant=%s controller=%s" % [_p.sh.ui().top_screen_id(), GameState.flow_name(_p.flow()),
			"yes" if _p.game().get_last_grant() != null else "null", _p.state_name()]


## 보상이 그대로인가(대본 값 확인 통과 · 맨 위 reward · RESULT · 보상 기록 있음)
func _assert_reward_intact(when: String) -> void:
	var bad: Array = await _check_like_the_script()
	assert_array(bad).override_failure_message("focus loss %s broke the reward: %s (%s)" % [when, str(bad), _state()]).is_empty()
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("reward")
	assert_int(_p.flow()).is_equal(GameState.Flow.RESULT)
	assert_object(_p.game().get_last_grant()).is_not_null()


# ------------------------------------------------------------------ ① 포커스만으로는 보상이 흔들리지 않는다

## 성공 직후(보상 지연 1.2 s 안 — 실패 로그 순서: 평가 → pause → resume) 잃었다 되찾음 → 보상이 열리고 값 확인 통과 ·
## 로그 = 실패 실행과 같은 두 줄(pause·resume 모두 SUCCEEDED에서 무시)
func test_focus_out_and_in_right_after_success_keeps_the_reward() -> void:
	assert_bool(await _enter_s06()).override_failure_message(str(_p.transitions)).is_true()
	assert_bool(await _run_to_success()).override_failure_message(_state()).is_true()
	var before: int = _ignored_calls().size()
	_focus(true)
	await _p.sh.frames(3)
	_focus(false)
	assert_array(_ignored_calls().slice(before)).is_equal([["pause", "SUCCEEDED"], ["resume", "SUCCEEDED"]])
	assert_bool(await _reward_on_top()).override_failure_message(_state()).is_true()
	assert_bool(await _expect_met()).is_true()
	await _assert_reward_intact("right after success")


## 성공 직후 잃고 보상이 열린 뒤에야 되찾음(보상이 잃은 채로 열린다) → 값 확인 통과
func test_focus_lost_while_the_reward_opens_keeps_the_reward() -> void:
	assert_bool(await _enter_s06()).is_true()
	assert_bool(await _run_to_success()).override_failure_message(_state()).is_true()
	_focus(true)
	assert_bool(await _reward_on_top()).override_failure_message("reward did not open while unfocused (%s)" % _state()).is_true()
	await _p.sh.frames(3)
	_focus(false)
	assert_bool(await _expect_met()).is_true()
	await _assert_reward_intact("across the reward opening")


## 보상이 열리고 대본 기대가 맞은 뒤(별 채우는 연출 중) 잃었다 되찾음 → 값 확인 통과
func test_focus_out_and_in_during_the_reward_animation_keeps_the_reward() -> void:
	assert_bool(await _enter_s06()).is_true()
	assert_bool(await _run_to_success()).override_failure_message(_state()).is_true()
	assert_bool(await _reward_on_top()).override_failure_message(_state()).is_true()
	assert_bool(await _expect_met()).is_true()
	var reward: RewardScreen = _p.sh.ui().get_top_screen() as RewardScreen
	assert_bool(reward.is_animating()).override_failure_message("the test came after the animation").is_true()
	_focus(true)
	await _p.sh.frames(3)
	_focus(false)
	await _assert_reward_intact("during the reward animation")


# ------------------------------------------------------------------ ② 실패 모양 = 대본 밖 입력이 보상을 닫은 뒤

## 대본 기대가 맞은 뒤 Esc 하나(대본은 보내지 않는다 — 사람 키) → 대본 값 확인 = 실패 실행과 같은 세 줄. 그 뒤 포커스 잃음·되찾음 로그도
## 실패 실행과 같다(Esc는 실행을 되돌리지 않아 컨트롤러가 SUCCEEDED 그대로 — R08)
func test_back_key_after_the_reward_opened_gives_the_failing_signature() -> void:
	assert_bool(await _enter_s06()).is_true()
	assert_bool(await _run_to_success()).override_failure_message(_state()).is_true()
	assert_bool(await _expect_met()).override_failure_message(_state()).is_true()
	await _reward_ready()
	await _key(KEY_ESCAPE)
	var bad: Array = await _check_like_the_script()
	assert_array(bad).override_failure_message("%s (%s)" % [str(bad), _state()]).is_equal(FAILING_PROBLEMS)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("coding_editor")
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)
	assert_object(_p.game().get_last_grant()).is_null()
	var before: int = _ignored_calls().size()
	_focus(true)
	await _p.sh.frames(3)
	_focus(false)
	assert_array(_ignored_calls().slice(before)).is_equal([["pause", "SUCCEEDED"], ["resume", "SUCCEEDED"]])


## 대본 기대가 맞은 뒤 「↺ 다시 하기」 누름 하나(대본 밖 클릭 — 포커스를 되찾는 창 클릭이 그 자리에 떨어진 꼴) → 같은 세 줄
func test_retry_click_after_the_reward_opened_gives_the_failing_signature() -> void:
	assert_bool(await _enter_s06()).is_true()
	assert_bool(await _run_to_success()).override_failure_message(_state()).is_true()
	assert_bool(await _expect_met()).override_failure_message(_state()).is_true()
	var retry: Button = _flow.call(&"find_target", "Buttons/Retry") as Button
	assert_object(retry).is_not_null()
	await _reward_ready()
	await _click_at(retry.get_global_rect().get_center())
	var bad: Array = await _check_like_the_script()
	assert_array(bad).override_failure_message("%s (%s)" % [str(bad), _state()]).is_equal(FAILING_PROBLEMS)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("coding_editor")
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)


# ------------------------------------------------------------------ ③ 대책 — 점검 노드가 대본 밖 입력을 막는다

## 점검 노드(p4_driver.gd)를 대본 없이 붙인다: flow.main이 없을 때 트리에 넣어 _ready가 대본을 돌리지 않게 하고, 그 뒤 flow를 이 셸에 잇는다
## (_input 막음 · _notification 포커스 기록만 산다). 시험 스위트 마지막 자식 = 셸 Main보다 뒤 — 실제 점검(루트 마지막 자식)과 같은 차례
func _attach_guard() -> RefCounted:
	_guard = P4Driver.new()
	_guard.name = "AutoP4FlowGuard"
	add_child(_guard)
	var f: RefCounted = _guard.get(&"flow") as RefCounted
	f.set(&"main", _p.sh.main)
	f.set(&"tree", get_tree())
	return f


## 보상이 열린 뒤(대본 기대가 맞은 뒤) 포커스 잃음 → 표식 없는 Esc · 「다시 하기」 클릭(창에 들어온 사람 손) → 포커스 되찾음:
## 점검 노드가 둘 다 먹어 보상이 그대로(값 확인 통과 · RESULT) · external_input 4(키 누름·뗌 + 단추 누름·뗌) · focus 4(앱·창 × 잃음·되찾음).
## 대본 자기 Esc(_push — 표식)는 그대로 닿아 보상을 닫는다(막음이 대본 입력을 삼키지 않는다)
func test_the_playcheck_guard_blocks_outside_input_on_the_reward() -> void:
	assert_bool(await _enter_s06()).is_true()
	var guarded: RefCounted = _attach_guard()
	assert_bool(await _run_to_success()).override_failure_message(_state()).is_true()
	assert_bool(await _expect_met()).override_failure_message(_state()).is_true()
	var retry: Button = _flow.call(&"find_target", "Buttons/Retry") as Button
	assert_object(retry).is_not_null()
	var retry_at: Vector2 = retry.get_global_rect().get_center()     # 먼저 잰다 — 막음이 없으면 Esc가 보상(과 단추)을 없앤다
	_focus(true)
	await _key(KEY_ESCAPE)
	await _click_at(retry_at)
	_focus(false)
	await _assert_reward_intact("with the playcheck guard and outside Esc + Retry click")
	assert_int(int(guarded.get(&"external_inputs"))).override_failure_message("outside inputs were not counted").is_equal(4)
	assert_int(int(guarded.get(&"focus_changes"))).is_equal(4)
	await guarded.call(&"key", "ESCAPE")
	await _p.sh.frames(3)
	assert_str(String(_p.sh.ui().top_screen_id())).override_failure_message("the script's own Esc was blocked (%s)" % _state()).is_equal("coding_editor")
	assert_int(int(guarded.get(&"external_inputs"))).is_equal(4)
