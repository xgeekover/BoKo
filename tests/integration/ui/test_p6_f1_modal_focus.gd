extends GdUnitTestSuite
## (P6-F1 — Phase 6 단계 6 수정, Core 0.3.1 PATCH · 계획 ID 없음 — 결함 회귀) 모달과 키보드 초점 · 대화 키보드 끝:
##   BUG-0075(R-β RB-01): 모달이 닫히면 아래 화면 초점이 돌아온다 — 메인 메뉴 끝내기 상자 「그만두기」(Enter) · Esc · 설정 「기본값으로」 상자 Esc ·
##     월드맵 · 배움 노트 위 쉬어 가기 「계속하기」(Enter). 키는 실제 입력 길(Viewport.push_input — 아이의 키보드와 같은 GUI · InputManager 순서).
##   BUG-0078(R-β RB-05): NPC 대화 마지막 줄을 Enter로 넘겨 끝내도 SCRIPT ERROR가 없다(GdUnit이 엔진 스크립트 오류를 실패로 센다 — report/godot/script_error)
##     · 대화 뒤 미션 패널이 열린다.
## **실물**: 셸 전부(ShellFixture — main.tscn · App.boot · SceneManager · UIManager · InputManager · 메인 메뉴 · 설정 · 월드맵 · 배움 노트 · 쉬어 가기 시계·카드 ·
##   확인 상자) · W1 모듈 · 허브 · DialogueBox · 미션 패널. **대역**: TestServices(FakeClock — 쉬어 가기 시간을 옮긴다 · InMemory 저장 · MemoryLogSink).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const W1: StringName = &"adventure_island"
const LUMI: StringName = &"adventure_island.npc_lumi"
const MIN_MS: int = 60000

var _p: P4Shell = null


func after_test() -> void:
	if _p != null:
		_p.services().settings.set_value(&"parental", &"break_reminder_min", 0)
		_p.services().settings.set_value(&"accessibility", &"reduce_motion", false)
		_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
		var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


func _open() -> void:
	_p = P4Shell.new()
	await _p.open(self)


func _ui() -> UIManager:
	return _p.sh.ui()


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _focus_name() -> String:
	var f: Control = _focus()
	return str(f.get_path()) if f != null else "<none>"


## 키 하나를 실제 입력 길로(누름 → 뗌)
func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev)
		await _p.sh.frames(1)
	await _p.sh.frames(1)


## 셸에 붙은 쉬어 가기 시계(I0 조립 — UIManager 아래)
func _break_clock() -> BreakReminderClock:
	for c: Node in _ui().get_children():
		if c is BreakReminderClock:
			return c as BreakReminderClock
	return null


## 간격 20분 · 시간을 넘겨 실제 시계가 실제 길(UIManager.open_modal)로 카드를 연다 → 카드
func _raise_break_card() -> Control:
	var clock: BreakReminderClock = _break_clock()
	assert_object(clock).override_failure_message("the shell has no BreakReminderClock").is_not_null()
	assert_bool(_p.services().settings.set_value(&"parental", &"break_reminder_min", 20).ok).is_true()
	clock.restart()
	(_p.services().clock as FakeClock).advance(21 * MIN_MS)
	clock.poll()
	await _p.sh.frames(2)
	assert_str(String(_ui().top_screen_id())).override_failure_message("break card did not open").is_equal("break_reminder")
	return _ui().get_top_screen()


# ================================================================================================ BUG-0075
## @test-id BUG-0075
## 메인 메뉴: 초점이 있는 단추에서 Esc → 끝내기 상자(초점 = 「그만두기」) → Enter = 그만두기 → 초점이 그 단추로 돌아옴 · 다시 Esc → Esc = 닫기도 같음 ·
## 설정 「기본값으로」 → 상자 → Esc → 초점이 「기본값으로」로. 변이: UIManager._remove_from이 _give_focus_back을 부르지 않음 → 초점 <none>으로 실패
func test_closing_a_confirm_dialog_gives_the_focus_back() -> void:
	await _open()
	var menu: Control = _ui().get_top_screen()
	assert_str(String(_ui().top_screen_id())).is_equal("main_menu")
	var start: Control = _focus()
	assert_object(start).override_failure_message("main menu has no first focus").is_not_null()
	assert_bool(menu.is_ancestor_of(start)).is_true()
	await _key(KEY_ESCAPE)
	assert_str(String(_ui().top_screen_id())).is_equal("confirm")
	assert_str(String(_focus().name)).is_equal("Cancel")
	await _key(KEY_ENTER)                                                     # 「그만두기」(기본 초점 — 안전한 쪽)
	assert_str(String(_ui().top_screen_id())).is_equal("main_menu")
	assert_object(_focus()).override_failure_message("focus after Cancel: %s" % _focus_name()).is_same(start)
	await _key(KEY_ESCAPE)
	assert_str(String(_ui().top_screen_id())).is_equal("confirm")
	await _key(KEY_ESCAPE)                                                    # 상자 위 Esc = 닫기
	assert_str(String(_ui().top_screen_id())).is_equal("main_menu")
	assert_object(_focus()).override_failure_message("focus after Esc: %s" % _focus_name()).is_same(start)
	# 설정 「기본값으로」(설정은 push — 그 위 확인 상자)
	_p.game().set_overlay(GameState.Overlay.SETTINGS, true)
	await _p.idle()
	var settings: Control = _ui().get_top_screen()
	assert_str(String(_ui().top_screen_id())).is_equal("settings")
	var defaults: Button = settings.call(&"get_defaults_button") as Button
	assert_bool(defaults.is_visible_in_tree()).is_true()
	defaults.grab_focus()
	await _key(KEY_ENTER)
	assert_str(String(_ui().top_screen_id())).is_equal("confirm")
	await _key(KEY_ESCAPE)
	assert_str(String(_ui().top_screen_id())).is_equal("settings")
	assert_object(_focus()).override_failure_message("focus after the defaults dialog: %s" % _focus_name()).is_same(defaults)


## (BUG-0075 회귀 둘째 — 결함 태그는 위 시험 하나: R2 "한 ID = 한 함수")
## 쉬어 가기 카드가 월드맵 · 배움 노트 위에 떴다가 「계속하기」(Enter)로 닫히면 초점이 그 화면의 그 컨트롤로 돌아온다
func test_break_card_continue_gives_the_focus_back() -> void:
	await _open()
	assert_bool(await _p.to_world_map()).is_true()
	var map: WorldMapScreen = _ui().get_top_screen() as WorldMapScreen
	var on_map: Control = _focus()
	assert_object(on_map).override_failure_message("world map has no first focus").is_not_null()
	assert_bool(map.is_ancestor_of(on_map)).is_true()
	var card: Control = await _raise_break_card()
	assert_str(String(_focus().name)).is_equal("Continue")
	await _key(KEY_ENTER)
	assert_bool(is_instance_valid(card) and card.is_inside_tree()).is_false()
	assert_object(_focus()).override_failure_message("focus after Continue on the world map: %s" % _focus_name()).is_same(on_map)
	# 배움 노트(📖 — push) 위
	map.get_guide_button().grab_focus()
	await _key(KEY_ENTER)
	await _p.idle()
	assert_str(String(_ui().top_screen_id())).is_equal("learning_guide")
	var guide: Control = _ui().get_top_screen()
	var in_guide: Control = _focus()
	assert_object(in_guide).is_not_null()
	assert_bool(guide.is_ancestor_of(in_guide)).is_true()
	await _raise_break_card()
	await _key(KEY_ENTER)
	assert_str(String(_ui().top_screen_id())).is_equal("learning_guide")
	assert_object(_focus()).override_failure_message("focus after Continue on the learning guide: %s" % _focus_name()).is_same(in_guide)
	await _key(KEY_ESCAPE)                                                    # 배움 노트 닫기 → 📖로(CD-P6-02 그대로)
	await _p.idle()
	assert_object(_focus()).is_same(map.get_guide_button())


# ================================================================================================ BUG-0078
## @test-id BUG-0078
## 허브에서 루미와 대화(실제 셸 — UIManager 모달) → 줄마다 Enter → 마지막 줄 Enter로 끝 = SCRIPT ERROR 없음(고치기 전: dialogue_box.gd
## `_unhandled_key_input`이 닫힌 뒤 get_viewport() = null) · 미션 패널이 열림. 변이: 뷰포트를 advance() 뒤에 잡음 → 엔진 스크립트 오류로 실패
func test_finishing_a_dialogue_with_enter_has_no_script_error() -> void:
	await _open()
	assert_bool(_p.services().progression.mark_world_entered(W1)).is_true()
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", true)   # 줄이 한 번에 다 보임 — Enter 한 번 = 다음 줄
	assert_bool(await _p.enter_world(W1)).override_failure_message(str(_p.transitions)).is_true()
	await _p.sh.frames(3)
	var box: DialogueBox = _p.hub().talk_to(LUMI)
	assert_object(box).is_not_null()
	await _p.sh.frames(2)
	assert_str(String(_ui().top_screen_id())).is_equal("dialogue")
	get_viewport().gui_release_focus()                                        # 대화의 「다음」은 Tab 정지점이 아니다 — Enter는 대화 상자 몫
	var lines: int = box.get_line_keys().size()
	assert_int(lines).is_greater(0)
	var guard: int = 0
	while is_instance_valid(box) and box.is_inside_tree() and guard < lines + 4:
		await _key(KEY_ENTER)
		guard += 1
	assert_bool(is_instance_valid(box) and box.is_inside_tree()).override_failure_message("dialogue still open after %d Enter" % guard).is_false()
	await _p.sh.frames(2)
	assert_str(String(_ui().top_screen_id())).is_equal("mission_panel")
