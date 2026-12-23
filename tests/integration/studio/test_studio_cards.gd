extends GdUnitTestSuite
## 이름 카드 `studio_name` · 별 카드 `studio_result`(STUDIO.md 3.5절 · 3.6절 · 6.2절) — 실제 퍼즐 화면에서 풀어 뜬 카드로 본다:
## 풀어 보기 → 이름 → 완성 → 목록 · 다시 풀기 · 고치기 · 해 보기 → 별 → 다시 하기 · 스튜디오로 · 더 짧은 풀이로 바꾸기 · 누름 지킴이 · 키보드 · 움직임 줄이기 · 언어.

const Rig := preload("res://tests/integration/studio/test_studio_list_rig.gd")
const A: Array = [&"winding", &"treasure_path"]
const SLOPPY: Array = [["move_forward", 2], ["move_forward", 3], ["turn_left"], ["move_forward", 1], ["move_forward", 1], ["move_forward", 2]]

var _r: Rig = null


func before_test() -> void:
	_r = Rig.new()


func after_test() -> void:
	await _r.close()


## 새 판을 만들어 풀어 보기 → 성공 → 이름 카드
func _prove() -> StudioNameCard:
	await _r.to_studio()
	await _r.press("New")
	var st: StudioService = _r.studio()
	var id: String = st.current.studio_id
	assert_bool(_r.services().game.play_studio_stage(st.playable_stage(StudioService.PROVE), st.current.title_args(), {"studio_id": id, "open": &"editor"}).ok).is_true()
	await _r.sh.idle()
	await _r.solve()
	assert_str(_r.top()).is_equal("studio_name")
	return _r.ui().get_top_screen() as StudioNameCard


## 완성한 스테이지를 목록에서 해 보고 푼다 → 별 카드. maker = 만든 풀이, steps = 이번에 넣은 블록
func _play(steps: Array = [], maker: Array = []) -> StudioResultCard:
	_r.add_stage(A, 3, maker)
	await _r.to_studio()
	await _r.press("Play")
	await _r.sh.idle()
	await _r.solve(steps)
	assert_str(_r.top()).is_equal("studio_result")
	return _r.ui().get_top_screen() as StudioResultCard


func _wait_guard() -> void:
	await get_tree().create_timer(RewardScreen.SKIP_AFTER_SEC + 0.1).timeout


func _preview() -> String:
	return (_r.node("Preview").get_node(^"Title") as Label).text


# ------------------------------------------------------------------------------------------------ 이름 카드

## 풀어 보기 성공 → 낱말 고르기 → 완성 → 목록에 그 이름과 별 셋이 보인다
func test_name_and_finish_shows_up_in_the_list() -> void:
	await _r.open(self)
	var card: StudioNameCard = await _prove()
	var words: Array[StringName] = card.get_words()
	assert_bool(StudioWords.is_title(words[0], words[1])).is_true()                # 이름이 없던 판 = 아무 짝이나 골라져 있다
	assert_str((_r.node("Par").get_node(^"Text") as Label).text).is_equal("블록 3개 · 걸음 10번까지면 별 3개")
	await _wait_guard()
	await _r.click(card.get_word_button(&"rainbow"))
	await _r.click(card.get_word_button(&"cave"))
	assert_array(card.get_words()).is_equal([&"rainbow", &"cave"] as Array[StringName])
	assert_str(_preview()).is_equal("무지개 동굴")
	var id: String = _r.studio().current.studio_id
	await _r.click(_r.node("Finish"))
	await _r.sh.idle(3)
	assert_str(_r.flow()).is_equal("studio")
	assert_array(Array(_r.ui().get_stack_ids())).is_equal(["studio"])               # 고치기 화면이 아니라 목록으로
	assert_str(_r.list().get_selected_id()).is_equal(id)
	assert_str(_r.list().get_card(id).get_title().text).is_equal("무지개 동굴")
	assert_int(_r.list().get_card(id).get_stars()).is_equal(3)


## 이름이 있던 스테이지를 다시 풀면 그 이름이 골라져 있다. 한 번에 하나만 골라진다(✓ · 테두리 — 색만이 아님)
func test_current_name_is_preselected_and_choice_is_single() -> void:
	await _r.open(self)
	_r.add_stage([&"sleepy", &"bridge"])
	await _r.to_studio()
	var st: StudioService = _r.studio()
	_r.services().game.play_studio_stage(st.playable_stage(StudioService.PROVE), st.current.title_args(), {})
	await _r.sh.idle()
	await _r.solve()
	var card := _r.ui().get_top_screen() as StudioNameCard
	assert_array(card.get_words()).is_equal([&"sleepy", &"bridge"] as Array[StringName])
	card.get_word_button(&"big").pressed.emit()
	for w: StringName in StudioWords.LOOKS:
		assert_bool(card.is_word_marked(w)).override_failure_message(String(w)).is_equal(w == &"big")
	assert_bool(card.is_word_marked(&"bridge")).is_true()


## 「다시 풀기」 · Esc = 모달만 닫고 처음 자리로(블록은 그대로) — 다시 풀면 카드가 또 뜬다
func test_solve_again_by_button_and_escape() -> void:
	await _r.open(self)
	await _prove()
	await _wait_guard()
	await _r.press("Again")
	assert_str(_r.top()).is_equal("coding_editor")
	assert_str(_r.flow()).is_equal("puzzle")
	var session: StageSession = _r.services().stage_manager.get_session()
	assert_int(int(session.get_controller().get_state())).is_equal(ExecutionController.State.IDLE)
	assert_int((session.get_program().to_dict()["main"] as Array).size()).is_equal(3)
	await _r.run_again()
	assert_str(_r.top()).is_equal("studio_name")
	await _wait_guard()
	await _r.key(KEY_ESCAPE)
	assert_str(_r.top()).is_equal("coding_editor")
	assert_str(_r.flow()).is_equal("puzzle")
	assert_bool(_r.studio().current.is_ready()).is_false()


func test_fix_returns_to_the_editor() -> void:
	await _r.open(self)
	await _prove()
	await _wait_guard()
	await _r.press("Fix")
	await _r.sh.idle(3)
	assert_array(Array(_r.ui().get_stack_ids())).is_equal(["studio", "studio_editor"])
	assert_bool(_r.studio().current.is_ready()).is_false()
	assert_bool(_r.studio().current.solution.is_empty()).is_false()                 # 풀이는 남는다


## 키보드: 화살표로 칸을 옮기고 Enter로 고르고 Tab으로 단추까지 — 아래 화면으로 새지 않는다
func test_name_card_by_keyboard() -> void:
	await _r.open(self)
	var card: StudioNameCard = await _prove()
	await _wait_guard()
	card.get_word_button(card.get_words()[0]).grab_focus()
	await _r.key(KEY_UP, 2)
	await _r.key(KEY_LEFT, 5)
	assert_str(_r.focus_name()).is_equal("Look_sparkly")
	await _r.key(KEY_DOWN)
	await _r.key(KEY_RIGHT, 2)
	await _r.key(KEY_ENTER)
	assert_str(String(card.get_words()[0])).is_equal("big")
	await _r.key(KEY_DOWN, 2)
	await _r.key(KEY_RIGHT, 5)
	assert_str(_r.focus_name()).is_equal("Place_cave")
	await _r.key(KEY_ENTER)
	assert_array(card.get_words()).is_equal([&"big", &"cave"] as Array[StringName])
	var stops := PackedStringArray()
	for i: int in range(6):
		await _r.key(KEY_TAB)
		stops.append(_r.focus_name())
	assert_array(Array(stops)).is_equal(["Again", "Fix", "Finish", "Look_big", "Place_cave", "Again"])
	await _r.key(KEY_DOWN)
	_r.node("Finish").grab_focus()
	await _r.key(KEY_ENTER)
	await _r.sh.idle(3)
	assert_str(_r.list().get_card(_r.list().get_selected_id()).get_title().text).is_equal("커다란 동굴")


## 성공 말풍선을 잇달아 누르던 손: 뜬 지 0.5 s 안의 누름 · 그 자리 이어 누름은 완성을 누르지 않는다(이름도 못 고른 채 끝나지 않게)
func test_mashing_does_not_finish_by_accident() -> void:
	await _r.open(self)
	await _prove()
	for i: int in range(4):
		await _r.click(_r.node("Finish"))
	await _r.key(KEY_ESCAPE)
	assert_str(_r.top()).is_equal("studio_name")
	assert_bool(_r.studio().current.is_ready()).is_false()
	await _wait_guard()
	await _r.click(_r.node("Finish"))
	await _r.sh.idle(3)
	assert_str(_r.flow()).is_equal("studio")


func test_save_failure_keeps_the_card_open() -> void:
	await _r.open(self)
	await _prove()
	(_r.services().save_storage as InMemorySaveStorage).fail_next_write()
	await _r.press("Finish")
	assert_str(_r.top()).is_equal("studio_name")
	assert_array(Array(_r.ui().get_toast_keys())).is_equal(["core.ui.toast.studio_write_failed"])
	await _r.press("Finish")
	await _r.sh.idle(3)
	assert_str(_r.flow()).is_equal("studio")


func test_name_card_follows_the_language() -> void:
	await _r.open(self)
	var card: StudioNameCard = await _prove()
	card.get_word_button(&"quiet").pressed.emit()
	card.get_word_button(&"seaside").pressed.emit()
	assert_str(_preview()).is_equal("조용한 바닷가")
	_r.services().localization.set_locale("en")
	await _r.sh.frames(3)
	assert_str(_preview()).is_equal("Quiet Seaside")
	for t: Dictionary in Rig.ShellFixture.visible_texts(card):
		assert_str(String(t["shown"])).override_failure_message(str(t)).not_contains("core.").not_contains("{")


# ------------------------------------------------------------------------------------------------ 고치기 화면의 4단계에서

## 목록 → 고치기 화면 → 이름 카드(퍼즐 없이 — 이미 푼 스테이지)
func _from_editor(words: Array) -> StudioNameCard:
	_r.add_stage()
	_r.add_stage(words)
	var id: String = _r.studio().current.studio_id
	_r.add_stage()
	await _r.to_studio({"studio_id": id, "open": &"list"})
	await _r.press("Edit")
	assert_str(_r.top()).is_equal("studio_editor")
	_r.ui().open_modal(&"studio_name", {"from": &"editor"})
	await _r.sh.frames(3)
	return _r.ui().get_top_screen() as StudioNameCard


## 다시 풀기는 없고, 고치기 · Esc는 카드만 닫는다. 이름은 바뀌지 않는다
func test_from_the_editor_fix_and_escape_only_close_the_card() -> void:
	await _r.open(self)
	var card: StudioNameCard = await _from_editor(A)
	assert_array(card.get_words()).is_equal([&"winding", &"treasure_path"] as Array[StringName])
	assert_bool(_r.node("Again").is_visible_in_tree()).is_false()
	assert_bool(_r.node("Par").is_visible_in_tree()).is_true()
	await _wait_guard()
	card.get_word_button(&"big").pressed.emit()
	card.get_word_button(&"treasure_path").grab_focus()
	var stops := PackedStringArray()
	for i: int in range(4):
		await _r.key(KEY_TAB)
		stops.append(_r.focus_name())
	assert_array(Array(stops)).is_equal(["Fix", "Finish", "Look_big", "Place_treasure_path"])
	await _r.press("Fix")
	assert_array(Array(_r.ui().get_stack_ids())).is_equal(["studio", "studio_editor"])
	assert_str(_r.flow()).is_equal("studio")
	_r.ui().open_modal(&"studio_name", {"from": &"editor"})
	await _wait_guard()
	_r.sh.mem_log.clear()
	await _r.key(KEY_ESCAPE)
	assert_array(Array(_r.ui().get_stack_ids())).is_equal(["studio", "studio_editor"])
	assert_str(String(_r.studio().current.look)).is_equal("winding")
	assert_int(_r.sh.mem_log.count(BokoLog.Level.WARN)).is_equal(0)      # 퍼즐의 길(결과 닫기)을 부르지 않는다


## 완성 = 카드와 고치기 화면이 닫히고 이 스테이지가 골라진 목록. 별 기록은 그대로, 이름만 새것
func test_from_the_editor_finish_renames_and_lands_on_the_list() -> void:
	await _r.open(self)
	var card: StudioNameCard = await _from_editor(A)
	var id: String = _r.studio().current.studio_id
	card.get_word_button(&"rainbow").pressed.emit()
	await _wait_guard()
	await _r.click(_r.node("Finish"))
	await _r.sh.frames(3)
	assert_array(Array(_r.ui().get_stack_ids())).is_equal(["studio"])
	assert_str(_r.list().get_selected_id()).is_equal(id)
	assert_object(_r.focus()).is_same(_r.list().get_card(id))
	assert_str(_r.list().get_card(id).get_title().text).is_equal("무지개 보물길")
	assert_int(_r.list().get_card(id).get_stars()).is_equal(3)


## 실패는 여기서도 아이 말로, 카드는 그대로: 저장 실패 · (그 사이 판이 바뀌어) 아직 안 푼 것
func test_from_the_editor_failures_are_told() -> void:
	await _r.open(self)
	await _from_editor(A)
	(_r.services().save_storage as InMemorySaveStorage).fail_next_write()
	await _r.press("Finish")
	assert_str(_r.top()).is_equal("studio_name")
	assert_array(Array(_r.ui().get_toast_keys())).is_equal(["core.ui.toast.save_failed"])        # 고치기 화면이 이미 말했다 — 같은 소식을 두 번 하지 않는다
	_r.studio().current.solution = {}
	await _r.press("Finish")
	assert_str(_r.top()).is_equal("studio_name")
	assert_array(Array(_r.ui().get_toast_keys())).contains(["core.ui.toast.studio_not_solved"])


# ------------------------------------------------------------------------------------------------ 별 카드

## 기준과 같게 풀면 별 셋 · 내 수와 만든 풀이의 수. 코인 · XP · 다음 단추는 없다. 「스튜디오로」 = 그 카드가 골라진 목록
func test_result_shows_stars_and_numbers_then_returns() -> void:
	await _r.open(self)
	var card: StudioResultCard = await _play()
	card.finish_animation()
	assert_int(card.get_stars()).is_equal(3)
	assert_str((_r.node("Blocks").get_node(^"Text") as Label).text).is_equal("블록 3개 (만들 때는 3개)")
	assert_str((_r.node("Steps").get_node(^"Text") as Label).text).is_equal("걸음 10번 (만들 때는 10번)")
	assert_str((_r.node("StageTitle") as Label).text).is_equal("꼬불꼬불 보물길")
	assert_object(card.get_better_panel()).is_null()
	for t: Dictionary in Rig.ShellFixture.visible_texts(card):
		assert_bool(String(t["key"]).contains("coins") or String(t["key"]).contains(".xp") or String(t["key"]).contains("next")).override_failure_message(str(t)).is_false()
	assert_str(_r.focus_name()).is_equal("ToStudio")
	var id: String = _r.studio().current.studio_id
	await _wait_guard()
	await _r.key(KEY_ENTER)
	await _r.sh.idle(3)
	assert_array(Array(_r.ui().get_stack_ids())).is_equal(["studio"])
	assert_str(_r.list().get_selected_id()).is_equal(id)


## 기준보다 길게 풀면 별이 줄고 기준 자랑(✓)도 없다. 「다시 하기」 = 처음 자리로
func test_fewer_stars_then_play_again() -> void:
	await _r.open(self)
	var card: StudioResultCard = await _play(SLOPPY)
	card.finish_animation()
	assert_int(card.get_stars()).is_equal(_r.studio().last_result.stars)
	assert_int(card.get_stars()).is_less(3)
	assert_int(_r.node("Blocks").get_child_count()).is_equal(1)                     # 글만 — ✓ 없음
	assert_int(_r.node("Steps").get_child_count()).is_equal(2)                      # 걸음은 기준과 같음 → ✓
	await _wait_guard()
	await _r.press("Again")
	assert_str(_r.top()).is_equal("coding_editor")
	assert_int(int(_r.services().stage_manager.get_session().get_controller().get_state())).is_equal(ExecutionController.State.IDLE)


func _captions(card: StudioResultCard) -> Array:
	return card.find_children("Criterion", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text)


## 만든 풀이보다 짧으면 별 기준을 바꿀지 묻고, 바꾸면 저장된다. 별 아래 글도 새 기준으로 바뀐다
func test_better_solution_can_become_the_goal() -> void:
	await _r.open(self)
	var card: StudioResultCard = await _play([], Rig.LONG_PROGRAM)
	assert_object(card.get_better_panel()).is_not_null()
	assert_int(int(_r.studio().current.solution["blocks"])).is_equal(4)
	assert_str((card.get_better_panel().find_child("Text", true, false) as LocText).get_key()).is_equal("core.studio.line.better")
	assert_array(_captions(card)).is_equal(["목표 달성!", "블록 6개까지", "블록 4개·걸음 10번까지"])
	await _r.press("Adopt")
	assert_array(_captions(card)).is_equal(["목표 달성!", "블록 5개까지", "블록 3개·걸음 10번까지"])
	assert_int(int(_r.studio().current.solution["blocks"])).is_equal(3)
	assert_dict(_r.studio().better_solution).is_empty()
	assert_str((card.get_better_panel().find_child("Text", true, false) as LocText).get_key()).is_equal("core.studio.line.adopted")
	assert_bool(_r.node("Adopt").visible).is_false()
	assert_str(_r.focus_name()).is_equal("ToStudio")
	var text: String = (_r.services().save_storage as InMemorySaveStorage).get_text(StringName(_r.studio().current.studio_id))
	assert_int(int(((JSON.parse_string(text) as Dictionary)["stage"] as Dictionary)["par"]["blocks"])).is_equal(3)


## 별은 차례로 채워지고, 누르면 바로 다 보인다. 움직임 줄이기면 처음부터 다 보인다
func test_star_animation_and_reduce_motion() -> void:
	await _r.open(self)
	var card: StudioResultCard = await _play()
	assert_bool(card.is_animating()).is_true()
	assert_int(card.get_stars()).is_less(3)
	await _wait_guard()
	await _r.click(_r.node("ToStudio"))                                             # 첫 누름 = 연출 끝내기(단추까지 가지 않는다)
	assert_str(_r.top()).is_equal("studio_result")
	assert_bool(card.is_animating()).is_false()
	assert_int(card.get_stars()).is_equal(3)
	_r.services().settings.set_value(&"accessibility", &"reduce_motion", true)
	card.retry()
	await _r.sh.frames(2)
	await _r.run_again()
	var again := _r.ui().get_top_screen() as StudioResultCard
	assert_bool(again.is_animating()).is_false()
	assert_int(again.get_stars()).is_equal(3)
