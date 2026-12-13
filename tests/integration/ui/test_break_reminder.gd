extends GdUnitTestSuite
## (P6-PC) 쉬어 가기 시계·카드(UI_UX_SPEC 2.1절 "P6 새 화면 4" `break_reminder` 행 · WF-14 5절 · SAFE-803 — OD-17 → BRIEF D-110).
## ES-T15(TEST_PLAN — 계획 ID): FakeClock · `parental.break_reminder_min = 20` · 실제 셸 + 실제 W1 s01 퍼즐:
##   ⑤ 메인 메뉴에서 흐른 시간은 세지 않는다 ① 퍼즐 편집 중 20분 → `break_reminder` 한 번(`{minutes: 20}`) · 「계속하기」 = 닫고 0부터 다시(강제 종료 없음)
##   ② 실행 중에 20분이 지나도 실행이 끝날 때까지 안 뜨고, 끝나면 한 번 — 실행 결과·명령 순서는 시간이 안 흐른 실행과 같다
##   ③ 다른 모달(보상)이 떠 있으면 닫힌 뒤 한 번 ④ 간격 0 = 끔(안 뜸).
## 등록(I0 — UIManager.MODALS `break_reminder`) 전에는 시험이 카드 씬을 직접 띄우는 길(opener — open_modal과 같은 호스트 ModalHost)을 시계에 넣는다. 등록 뒤엔 같은 opener가 실제
##   `UIManager.open_modal(&"break_reminder", {minutes})`로 연다(맨 위 화면 = break_reminder까지 단언). 셸에 시계가 이미 붙어 있으면(I0 조립) 그것을 쓴다.
## (P6-F1 BUG-0076 — R-β RB-02·RB-03) "다른 겹창이면 미룸"을 겹창마다 본다: 허브 대화 · 미션 패널 · 컷신(UIManager 모달 — 흐름 HUB라 ④ 규칙으로
##   가려지지 않는다) · 퍼즐 화면 자식 겹창(새 블록 카드 · 코치 말풍선 — UIManager 스택 밖, 화면이 has_blocking_overlay로 알림). 떠 있는 동안 안 뜨고 닫힌 뒤 한 번.
## **실물**: 셸 전부(App.boot·SceneManager·UIManager)·W1 모듈·StageManager·평가 사슬·GameManager·CodingEditorScreen·PuzzleStage·ExecutionController·
##   RewardScreen·BreakReminderClock·break_reminder.tscn. **대역**: TestServices(InMemory 저장·FakeClock — 시험이 시계를 옮긴다).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
const CardScene: PackedScene = preload("res://presentation/ui/overlays/break_reminder.tscn")
const W1: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const LUMI: StringName = &"adventure_island.npc_lumi"
const MIN_MS: int = 60000

var _p: P4Shell = null
var _clock: BreakReminderClock = null
var _opened: Array[int] = []          # opener가 받은 분(열린 순서)
var _cards: Array[Node] = []


func before_test() -> void:
	_opened.clear()
	_cards.clear()
	_p = P4Shell.new()
	await _p.open(self)
	_p.set_speed(3.0)
	_clock = _attach_clock()


func after_test() -> void:
	_p.set_speed(1.0)
	_p.services().settings.set_value(&"parental", &"break_reminder_min", 0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	if _clock != null and is_instance_valid(_clock) and _clock.get_meta(&"test_owned", false):
		_clock.queue_free()
	await _p.sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

## 셸에 붙은 시계(I0 조립)가 있으면 그것, 없으면 UIManager 아래 새로 붙인다. 어느 쪽이든 카드 여는 길 = _open_card, 0부터
func _attach_clock() -> BreakReminderClock:
	var ui: UIManager = _p.sh.ui()
	var found: BreakReminderClock = null
	for n: Node in _p.sh.main.find_children("*", "Node", true, false):
		if n is BreakReminderClock:
			found = n as BreakReminderClock
			break
	if found == null:
		found = BreakReminderClock.attach(ui, _p.services(), _open_card)
		found.set_meta(&"test_owned", true)
	else:
		found.set_opener(_open_card)
	found.restart()
	return found


func _open_card(minutes: int) -> Node:
	_opened.append(minutes)
	var ui: UIManager = _p.sh.ui()
	var card: Node = null
	if ui.has_screen(BreakReminderClock.ID):
		card = ui.open_modal(BreakReminderClock.ID, {"minutes": minutes})
	else:
		var c: Control = CardScene.instantiate() as Control
		c.call(&"setup", _p.services(), {"minutes": minutes})
		c.call(&"bind_ui", ui)
		_modal_host().add_child(c)
		card = c
	_cards.append(card)
	return card


## 모달이 붙는 곳(OverlayRoot/ModalHost — open_modal과 같은 호스트, 같은 테마)
func _modal_host() -> Control:
	return (_p.sh.main.call(&"overlay_root") as Node).get_node(^"ModalHost") as Control


func _fake() -> FakeClock:
	return _p.services().clock as FakeClock


## 시계를 ms만큼 옮기고 한 번 잰다(프레임 없이 — 실행 중이면 컨트롤러는 다음 프레임에 한 프레임 몫(≤ 250 ms)만 본다)
func _advance(ms: int) -> void:
	_fake().advance(ms)
	_clock.poll()


func _set_interval(minutes: int) -> void:
	assert_bool(_p.services().settings.set_value(&"parental", &"break_reminder_min", minutes).ok).is_true()
	assert_int(_clock.interval_minutes()).is_equal(minutes)


## 마지막 카드의 「계속하기」를 누른다 → 닫힘(트리에서 빠짐)까지
func _press_continue() -> void:
	var card: Node = _cards[_cards.size() - 1]
	var b: Button = card.find_child("Continue", true, false) as Button
	assert_object(b).is_not_null()
	b.pressed.emit()
	await _p.sh.frames(2)
	assert_bool(is_instance_valid(card) and card.is_inside_tree()).override_failure_message("card still open after Continue").is_false()


func _fail_short_program() -> Dictionary:
	var st: StageDefinition = _p.services().worlds.get_stage(S01)
	for sol: Dictionary in st.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if not bool(e.get("success", true)):
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	return {}


## 실행 보고서에서 시간과 무관한 것(끝난 까닭 · 실패 코드 · 명령·걸음 수 · 실행 순서 · 끝 칸)
static func _run_digest(r: RunReport) -> Dictionary:
	var order: PackedStringArray = PackedStringArray()
	for t: TraceEntry in r.trace:
		order.append("%s:%s" % [t.node_id, t.kind])
	return {"ended_by": String(r.ended_by), "failure": String(r.failure.code) if r.failure != null else "",
		"commands": r.commands_executed, "steps": r.steps_executed, "order": order,
		"cell": str(r.final_snapshot.actor.get("cell")) if r.final_snapshot != null else ""}


func _run_to_end() -> RunReport:
	_p.press_run()
	assert_bool(await _p.wait_end()).override_failure_message("run did not end (state %s)" % _p.state_name()).is_true()
	return _p.controller().get_last_report()


# ------------------------------------------------------------------ ES-T15

## @test-id ES-T15
func test_break_reminder_deferred_during_run() -> void:
	var ui: UIManager = _p.sh.ui()
	_set_interval(20)
	# ⑤ 메인 메뉴 시간은 세지 않는다
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)
	_advance(30 * MIN_MS)
	await _p.sh.frames(2)
	assert_int(_opened.size()).override_failure_message("card shown from main-menu time").is_equal(0)
	assert_int(_clock.elapsed_msec()).is_equal(0)
	# 퍼즐로(편집 중 — 안내는 본 아이)
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S01)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	assert_bool(await _p.enter_stage(S01, _fail_short_program())).override_failure_message("could not enter s01").is_true()
	assert_str(String(ui.top_screen_id())).is_equal("coding_editor")
	# ① 편집 중 20분 → 한 번, {minutes: 20}
	_advance(20 * MIN_MS - 1000)
	assert_int(_opened.size()).override_failure_message("card before 20 min (menu time counted?)").is_equal(0)
	_advance(1000)
	await _p.sh.frames(2)
	assert_array(_opened).is_equal([20])
	assert_int(int(_cards[0].call(&"get_minutes"))).is_equal(20)
	if ui.has_screen(BreakReminderClock.ID):
		assert_str(String(ui.top_screen_id())).is_equal(String(BreakReminderClock.ID))
	_advance(60 * MIN_MS)                       # 떠 있는 동안 더 쌓지 않고 두 장째 없음
	await _p.sh.frames(2)
	assert_int(_opened.size()).is_equal(1)
	await _press_continue()                     # 「계속하기」 = 닫기만(흐름 그대로) · 0부터 다시
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)
	assert_int(_clock.elapsed_msec()).is_equal(0)
	_advance(19 * MIN_MS)
	assert_int(_opened.size()).override_failure_message("clock did not restart after Continue").is_equal(1)
	_advance(MIN_MS)
	await _p.sh.frames(1)
	assert_int(_opened.size()).is_equal(2)
	await _press_continue()
	# ② 실행 중엔 미룸 — 대조: 시간이 흐르지 않은 같은 실행
	var baseline: Dictionary = _run_digest(await _run_to_end())
	assert_str(String(baseline["failure"])).is_equal("goals_not_met")
	var before: int = _opened.size()
	_p.press_run()
	await _p.sh.frames(1)
	assert_bool(_p.controller().is_editing_locked()).override_failure_message("run not in progress (state %s)" % _p.state_name()).is_true()
	_advance(25 * MIN_MS)                       # 간격을 넘김 — 실행 중이라 안 뜬다
	assert_int(_opened.size()).override_failure_message("card shown during a run").is_equal(before)
	while _p.controller().is_editing_locked():
		assert_int(_opened.size()).override_failure_message("card shown during a run (state %s)" % _p.state_name()).is_equal(before)
		await _p.sh.frames(1)
	assert_bool(await _p.wait_end()).is_true()
	var deferred: Dictionary = _run_digest(_p.controller().get_last_report())
	assert_dict(deferred).override_failure_message("run changed: %s vs %s" % [deferred, baseline]).is_equal(baseline)
	await _p.sh.frames(2)
	assert_int(_opened.size()).override_failure_message("card did not show once after the run").is_equal(before + 1)
	await _p.sh.frames(3)
	assert_int(_opened.size()).is_equal(before + 1)
	await _press_continue()
	# ③ 다른 모달(보상)이 떠 있으면 닫힌 뒤 한 번
	Puzzle.set_program(_p.session(), _p.reference_program(S01))
	await _p.sh.frames(2)
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	assert_bool(await _p.wait_until(func() -> bool: return ui.top_screen_id() == &"reward")).override_failure_message("reward did not open").is_true()
	before = _opened.size()
	_advance(25 * MIN_MS)
	await _p.sh.frames(3)
	assert_int(_opened.size()).override_failure_message("card shown over the reward modal").is_equal(before)
	assert_bool(ui.back()).is_true()            # Esc = 보상만 닫기(dismiss_result — 퍼즐로)
	await _p.idle()
	assert_bool(await _p.wait_until(func() -> bool: return _opened.size() > before)).override_failure_message(
			"card did not show after the reward closed (top %s)" % ui.top_screen_id()).is_true()
	await _p.sh.frames(3)
	assert_int(_opened.size()).is_equal(before + 1)
	await _press_continue()
	# ④ 간격 0 = 끔
	_set_interval(0)
	for i: int in range(6):
		_advance(30 * MIN_MS)
		await _p.sh.frames(1)
	assert_int(_opened.size()).override_failure_message("card shown with the reminder off").is_equal(before + 1)
	assert_array(_opened.filter(func(m: int) -> bool: return m != 20)).is_empty()


## 창이 뒤에 있거나 일시정지 중인 시간은 세지 않는다 · 간격을 바꾸면 0부터(ES-T15 보충 — 계획 ID 없음)
func test_break_clock_ignores_unfocused_and_paused_time() -> void:
	_set_interval(20)
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S01)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	assert_bool(await _p.enter_stage(S01, _fail_short_program())).is_true()
	_advance(10 * MIN_MS)
	assert_int(_clock.elapsed_msec()).is_equal(10 * MIN_MS)
	_clock.set_focused(false)
	_advance(60 * MIN_MS)
	assert_int(_clock.elapsed_msec()).override_failure_message("unfocused time counted").is_equal(10 * MIN_MS)
	_clock.set_focused(true)
	assert_bool(_p.game().set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	_advance(60 * MIN_MS)
	assert_int(_clock.elapsed_msec()).override_failure_message("paused time counted").is_equal(10 * MIN_MS)
	assert_int(_opened.size()).is_equal(0)
	assert_bool(_p.game().set_overlay(GameState.Overlay.PAUSED, false).ok).is_true()
	await _p.sh.frames(2)
	_set_interval(30)                           # 간격 바꿈 = 0부터
	assert_int(_clock.elapsed_msec()).is_equal(0)
	_advance(29 * MIN_MS)
	assert_int(_opened.size()).is_equal(0)
	_advance(MIN_MS)
	await _p.sh.frames(1)
	assert_array(_opened).is_equal([30])
	await _press_continue()


## 카드 자체(WF-14 5절): 800×480 · 「계속하기」 하나 · 기본 포커스 = 계속하기 · 뒤로(Esc) = 닫기 · args {} 기본값 · 움직임 줄이기 = 페이드(크기 그대로)
func test_break_card_layout_focus_and_back() -> void:
	var s: AppServices = _p.services()
	s.settings.set_value(&"accessibility", &"reduce_motion", true)
	var card: Control = CardScene.instantiate() as Control
	card.call(&"setup", s, {})
	card.call(&"bind_ui", _p.sh.ui())
	_modal_host().add_child(card)
	await _p.sh.frames(2)
	var panel: Control = card.find_child("Card", true, false) as Control
	assert_vector(panel.size).is_greater_equal(Vector2(800.0, 480.0))
	assert_object(panel.scale).is_equal(Vector2.ONE)      # 움직임 줄이기 — 튀어 오름 없음
	var buttons: Array[Node] = card.find_children("*", "Button", true, false)
	assert_int(buttons.size()).is_equal(1)
	var cont: Button = card.find_child("Continue", true, false) as Button
	assert_bool(cont.has_focus()).is_true()
	assert_int(int(card.call(&"get_minutes"))).is_equal(0)
	assert_str((card.find_child("Title", true, false) as Label).text).is_equal("core.dialog.break_reminder.title")
	assert_bool(bool(card.call(&"handle_back"))).is_true()
	await _p.sh.frames(2)
	assert_bool(is_instance_valid(card)).is_false()
	s.settings.set_value(&"accessibility", &"reduce_motion", false)


## 겹창을 열기 전: 0부터 간격 바로 앞까지(19분 30초) — 아직 안 뜸
func _almost_due(count: int) -> void:
	_clock.restart()
	_advance(20 * MIN_MS - 30000)
	await _p.sh.frames(2)
	assert_int(_opened.size()).override_failure_message("break card before the interval").is_equal(count)


## 겹창이 떠 있는 동안 간격을 넘김(+ 45 s · + 10 s — 훅 시간 한도 60 s 안: 컷신 훅이 시간 초과로 끝나지 않게) — 카드 수가 그대로인지
func _assert_deferred(count: int, what: String) -> void:
	_advance(45000)
	await _p.sh.frames(3)
	_advance(10000)
	await _p.sh.frames(2)
	assert_int(_opened.size()).override_failure_message("break card shown over the %s (top %s)" % [what, _p.sh.ui().top_screen_id()]).is_equal(count)


## 겹창이 닫힌 뒤 곧바로 한 번
func _assert_shown_after(count: int, what: String) -> void:
	assert_bool(await _p.wait_until(func() -> bool: return _opened.size() > count)).override_failure_message(
			"break card did not show after the %s closed (top %s)" % [what, _p.sh.ui().top_screen_id()]).is_true()
	await _p.sh.frames(2)
	assert_int(_opened.size()).is_equal(count + 1)
	await _press_continue()


## @test-id BUG-0076
## 쉬어 가기 카드는 다른 겹창이 떠 있으면 기다린다(UI_UX_SPEC 2.1절 `break_reminder` 행) — 허브 대화 · 미션 패널 · 컷신(흐름 HUB = 시간을 셈) ·
## 퍼즐 화면의 새 블록 카드 · 코치 말풍선(UIManager 스택 밖). 각 겹창이 떠 있는 동안 안 뜨고, 닫힌 뒤 한 번.
## 변이: 시계 _modal_open이 늘 false → 대화 단계에서 실패 · CodingEditorScreen.has_blocking_overlay가 늘 false → 새 블록 카드 단계에서 실패
func test_break_card_waits_for_every_overlay() -> void:
	var ui: UIManager = _p.sh.ui()
	_set_interval(20)
	_p.services().progression.mark_world_entered(W1)
	assert_bool(await _p.enter_world(W1)).override_failure_message(str(_p.transitions)).is_true()
	await _p.sh.frames(3)
	var hub: WorldHubController = _p.hub()
	# ① 허브 대화(루미 — 첫 미션 소개) → ② 미션 패널
	await _almost_due(0)
	var box: DialogueBox = hub.talk_to(LUMI)
	assert_object(box).is_not_null()
	await _p.sh.frames(2)
	assert_str(String(ui.top_screen_id())).is_equal("dialogue")
	await _assert_deferred(0, "hub dialogue")
	var guard: int = 0
	while is_instance_valid(box) and box.is_inside_tree() and guard < 20:
		box.get_next_button().pressed.emit()
		await _p.sh.frames(2)
		guard += 1
	assert_str(String(ui.top_screen_id())).override_failure_message("no mission panel after the intro").is_equal("mission_panel")
	_advance(MIN_MS)                                                      # 대화가 닫힌 틈(대화 → 패널은 같은 틀)에도 안 뜸
	await _p.sh.frames(2)
	await _assert_deferred(0, "mission panel")
	assert_bool(ui.back()).is_true()                                      # Esc = 패널 닫기(수락 없음)
	await _assert_shown_after(0, "mission panel")
	# ③ 컷신(허브가 연 오프닝 다시 보기)
	await _almost_due(1)
	assert_bool(hub.play_cutscene(&"opening", &"world_intro")).is_true()
	await _p.sh.frames(2)
	assert_str(String(hub.get_busy())).is_equal("cutscene")
	await _assert_deferred(1, "cutscene")
	assert_bool(ui.back()).is_true()                                      # Esc = 건너뛰기
	await _assert_shown_after(1, "cutscene")
	# ④ 퍼즐: 새 블록 카드(스택 밖 — 퍼즐 화면 자식) → ⑤ 튜토리얼 코치 말풍선(스택 밖)
	assert_bool(await _p.enter_stage(S01)).override_failure_message("could not enter s01").is_true()
	var screen: CodingEditorScreen = ui.get_top_screen() as CodingEditorScreen
	assert_bool(await _p.wait_until(func() -> bool: return is_instance_valid(screen.new_block_card))).override_failure_message(
			"no new block card in s01").is_true()
	assert_bool(ui.is_overlay_open()).is_true()
	await _almost_due(2)
	await _assert_deferred(2, "new block card")
	screen.new_block_card.ok_button().pressed.emit()
	await _p.sh.frames(3)
	assert_bool(screen.tutorial.is_active() and screen.coach.is_showing()).override_failure_message("s01 tutorial did not start").is_true()
	assert_bool(ui.is_overlay_open()).is_true()
	await _assert_deferred(2, "coach bubble")
	screen.tutorial.skip()
	await _assert_shown_after(2, "coach bubble")
	assert_bool(ui.is_overlay_open()).is_false()
