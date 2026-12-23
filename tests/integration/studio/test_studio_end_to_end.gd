extends GdUnitTestSuite
## 스튜디오 처음부터 끝까지(완료 기준 S-1 · S-5) — 실제 셸 · 실제 화면 셋(목록 · 고치기 · 카드)과 퍼즐 화면을 **마우스 누름만으로**: 월드맵 「스튜디오」 → 새로 만들기 →
## 벽과 보석 놓기 → 다음 → 풀어 보기 → (멈춤 메뉴 「스튜디오로」 → 고치기로 돌아옴 → 다시 풀어 보기) → 풀기 → 이름 고르기 → 완성 → 게임을 껐다 켬 → 해 보기 →
## 결과 → 목록(이름 카드에서 고치기로 나갔다가 「4 이름」으로 돌아오는 길도). 앞뒤 섬 진행 저장이 같다. 대역 = 메모리 저장소(껐다 켜도 같은 저장소) · 전환 연출 길이 0. 블록은 편집 연산으로 넣는다(블록 끌기는 다른 시험 몫).

const Rig := preload("res://tests/integration/studio/test_studio_list_rig.gd")
const Driver := preload("res://tests/integration/studio/studio_editor_driver.gd")
const WAY: Array = [["move_forward", 3], ["interact"], ["move_forward", 2], ["turn_left"], ["move_forward", 4]]

var _rig: Rig = null
var _storage: InMemorySaveStorage = null
var _shelf: InMemoryStudioShelf = null
var _clock: FakeClock = null


func before_test() -> void:
	_clock = FakeClock.new()
	_storage = InMemorySaveStorage.new(_clock)
	_shelf = InMemoryStudioShelf.new(_storage)


func after_test() -> void:
	if _rig != null:
		await _rig.close()
	_rig = null


func _start() -> void:
	_rig = Rig.new()
	await _rig.open(self, true, Vector2i(1280, 720), {"save_storage": _storage, "studio_shelf": _shelf, "clock": _clock})


func _progress() -> Dictionary:
	var d: Dictionary = _rig.services().save.get_data().to_dict().duplicate(true)
	(d["stats"] as Dictionary).erase("play_time_sec")
	d.erase("updated_at")
	return d


## 카드가 막 떴을 때의 누름은 카드가 먹는다(실행 단추를 두드리던 손이 카드를 넘기지 않게) — 그 시간을 보낸다
func _wait_guard() -> void:
	var modal := _rig.ui().get_top_screen() as StudioModal
	assert_object(modal).is_not_null()
	if modal == null:
		return
	await _rig.until(func() -> bool: return modal.opened_for_sec() > RewardScreen.SKIP_AFTER_SEC + 0.1 and not modal.is_animating())


func _editor() -> Driver:
	var d := Driver.new()
	d.suite = self
	d.sh = _rig.sh
	d.s = _rig.services()
	d.ed = _rig.ui().get_top_screen() as StudioEditorScreen
	return d


func test_from_the_map_to_a_named_stage_and_back_after_a_restart() -> void:
	await _start()
	var before: Dictionary = _progress()
	# --- 월드맵 → 스튜디오 → 새로 만들기
	await _rig.click((_rig.ui().get_top_screen() as Control).find_child("Studio", true, false) as Control)
	await _rig.sh.idle()
	assert_str(_rig.top()).is_equal("studio")
	await _rig.click(_rig.list().get_card(""))
	assert_str(_rig.top()).is_equal("studio_editor")
	# --- 판: 벽 하나, 길 위에 보석 하나
	var d: Driver = _editor()
	await d.pick_tool(&"wall")
	await d.click_cell(Vector2i(2, 2))
	await d.pick_tool(&"gem")
	await d.click_cell(Vector2i(3, 4))
	assert_str(String(d.board().tile_at(Vector2i(2, 2)))).is_equal("wall")
	assert_str(String(d.board().entity_at(Vector2i(3, 4)).get("type", ""))).is_equal("gem")
	var id: String = _rig.studio().current.studio_id
	# --- 다음 → 목표 · 블록 → 풀어 보기
	await d.press(d.ed.primary_button)
	assert_bool(d.board().is_goal_on(&"gem") and d.board().is_goal_on(&"flag")).is_true()
	await d.press(d.ed.primary_button)
	await _rig.sh.idle()
	assert_str(_rig.flow()).is_equal("puzzle")
	# --- 멈춤 메뉴로 나오면 고치던 판으로
	_rig.services().game.set_overlay(GameState.Overlay.PAUSED, true)
	await _rig.sh.frames(3)
	await _rig.click(_rig.node("ToStudio"))
	await _rig.sh.idle()
	await _rig.sh.frames(3)
	assert_str(_rig.top()).is_equal("studio_editor")
	assert_str(_rig.studio().current.studio_id).is_equal(id)
	assert_str(String(_editor().board().entity_at(Vector2i(3, 4)).get("type", ""))).is_equal("gem")
	assert_array(_rig.studio().problems()).is_empty()
	d = _editor()
	if d.ed.get_page() == StudioEditorScreen.Page.BOARD:
		await d.press(d.ed.primary_button)
	await d.press(d.ed.primary_button)
	await _rig.sh.idle()
	# --- 풀기 → 이름 → 완성
	await _rig.solve(WAY)
	await _rig.until(func() -> bool: return _rig.top() == "studio_name")
	await _wait_guard()
	# 이름 카드에서 「고치기」로 나가도 풀이는 남는다 → 판을 보고 「4 이름」으로 다시(다시 풀지 않는다)
	await _rig.click(_rig.node("Fix"))
	await _rig.sh.idle()
	await _rig.sh.frames(3)
	assert_str(_rig.top()).is_equal("studio_editor")
	d = _editor()
	await _rig.until(func() -> bool: return not d.ed.is_resting())
	await _rig.click(d.ed.chips[3])
	await _rig.until(func() -> bool: return _rig.top() == "studio_name")
	await _wait_guard()
	var card := _rig.ui().get_screen(&"studio_name") as StudioNameCard
	await _rig.click(card.get_word_button(&"rainbow"))
	await _rig.click(card.get_word_button(&"treasure_path"))
	await _rig.click(_rig.node("Finish"))
	await _rig.sh.idle()
	assert_str(_rig.top()).is_equal("studio")
	assert_str(_rig.list().get_selected_id()).is_equal(id)
	assert_dict(_progress()).is_equal(before)
	# --- 껐다 켜기
	_rig.services().studio.flush()
	_rig.services().save.flush()
	await _rig.close()
	await _start()
	await _rig.to_studio()
	var e: StudioEntry = _rig.studio().list_entries()[0]
	assert_bool(e.ready).is_true()
	assert_int(e.best_stars).is_equal(3)
	assert_str((_rig.list().get_card(id).find_child("Title", true, false) as Label).text).is_equal("무지개 보물길")
	# --- 해 보기 → 결과 → 목록
	await _rig.click(_rig.node("Play"))
	await _rig.sh.idle()
	assert_str(_rig.flow()).is_equal("puzzle")
	await _rig.solve(WAY)
	await _rig.until(func() -> bool: return _rig.top() == "studio_result")
	await _wait_guard()
	await _rig.click(_rig.node("ToStudio"))
	await _rig.sh.idle()
	assert_str(_rig.top()).is_equal("studio")
	assert_dict(_progress()).is_equal(before)
