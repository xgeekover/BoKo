extends GdUnitTestSuite
## 스튜디오 고치기 화면을 키보드만으로(UI_UX_SPEC 8절 · STUDIO.md S-8): Tab으로 모두 닿고, 방향키 · Space · Backspace로 작은 판을 만들어 풀어 보기까지 간다.

const Driver := preload("res://tests/integration/studio/studio_editor_driver.gd")
const UiCheck := preload("res://tools/development/ui_check.gd")

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)


func after_test() -> void:
	await _d.close()
	assert_array(_d.sh.mem_log.unconsumed_errors()).override_failure_message(str(_d.sh.mem_log.unconsumed_errors())).is_empty()


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


## Tab으로 c까지 간다(한 바퀴 안에)
func _tab_to(c: Control) -> void:
	for i: int in range(80):
		if _focus() == c:
			return
		await _d.key(KEY_TAB)
	assert_object(_focus()).override_failure_message("Tab never reaches %s" % c.name).is_same(c)


## 캔버스의 칸 표시를 방향키로 옮긴다
func _go(cell: Vector2i) -> void:
	assert_object(_focus()).is_same(_d.canvas())
	var guard: int = 0
	while _d.canvas().get_cursor() != cell and guard < 20:
		var by: Vector2i = cell - _d.canvas().get_cursor()
		await _d.key(KEY_RIGHT if by.x > 0 else (KEY_LEFT if by.x < 0 else (KEY_DOWN if by.y > 0 else KEY_UP)))
		guard += 1
	assert_vector(_d.canvas().get_cursor()).is_equal(cell)


## 두 쪽 모두: 보이는 누를 것마다 Tab으로 닿는다(꺼진 단추 빼고)
func test_every_control_is_reached_by_tab() -> void:
	_d.board().place_tile(Vector2i(1, 1), &"wall")
	await _d.frames(2)
	_d.ed.undo()
	await _d.frames(2)
	_d.ed.redo()
	await _d.frames(2)
	for page: StudioEditorScreen.Page in [StudioEditorScreen.Page.BOARD, StudioEditorScreen.Page.GOALS]:
		_d.ed.show_page(page)
		await _d.frames(2)
		var seen: Dictionary = {}
		for i: int in range(60):
			await _d.key(KEY_TAB)
			seen[_focus()] = true
		for c: Control in UiCheck.hit_controls(_d.ed):
			if c is BaseButton and (c as BaseButton).disabled:
				continue
			assert_bool(seen.has(c)).override_failure_message("page %d: Tab never reaches %s" % [page, _d.ed.get_path_to(c)]).is_true()


## 도구를 Enter로 고르고 한 번 더 누르면 판으로 간다(도구는 든 채로). 마우스로 한 번 더 누르면 전처럼 내려놓는다. 지우개도 같다
func test_the_same_key_again_goes_to_the_board() -> void:
	var page: StudioBoardPage = _d.ed.board_page
	for tool: StringName in [&"water", StudioPieces.ERASER]:
		var b: Button = _d.ed.eraser_button if tool == StudioPieces.ERASER else page.tools.get_tile(tool)
		for key: Key in [KEY_ENTER, KEY_SPACE]:
			page.set_tool(&"wall")
			await _tab_to(b)
			await _d.key(key)
			assert_str(String(page.get_tool())).is_equal(String(tool))
			assert_object(_focus()).is_same(b)
			if tool != StudioPieces.ERASER:
				assert_str(_d.status()).is_equal("core.studio.line.to_board")
			await _d.key(key)
			assert_object(_focus()).is_same(_d.canvas())
			assert_bool(_d.canvas().has_focus(true)).is_true()
			assert_str(String(page.get_tool())).is_equal(String(tool))
		await _d.press(b)
		assert_str(String(page.get_tool())).override_failure_message("a mouse press did not put %s down" % tool).is_equal("")


## 키보드만으로 4×3 판: 크기 줄이기 · 벽 · 보석 · 스위치 · 다리 잇기 · 지우기 → 목표 끄기 → 풀어 보기
func test_a_small_board_is_made_without_a_mouse() -> void:
	var b: StudioBoard = _d.board()
	var page: StudioBoardPage = _d.ed.board_page
	assert_object(_focus()).is_same(_d.canvas())                          # 처음부터 캔버스
	await _d.key(KEY_RIGHT)
	assert_vector(_d.canvas().get_cursor()).is_equal(Vector2i(1, 0))
	assert_bool(_d.canvas().has_focus(true)).is_true()                    # 초점 테두리가 보인다
	await _tab_to(_d.ed.size_button)
	await _d.key(KEY_ENTER)
	for step: Array in [[Vector2i.LEFT, 2], [Vector2i.UP, 2]]:
		await _tab_to(page.card.get_size_button(step[0]))
		for i: int in range(int(step[1])):
			await _d.key(KEY_SPACE)
	assert_vector(b.get_size()).is_equal(Vector2i(4, 3))
	await _d.key(KEY_ESCAPE)
	assert_bool(page.has_card()).is_false()
	assert_object(_focus()).is_same(_d.canvas())                          # 카드 안에 있던 초점은 캔버스로
	# 판을 줄이며 깃발이 사라졌다 → 깃발 · 물 · 다리 · 스위치 · 보석
	for put: Array in [[&"goal", Vector2i(3, 0)], [&"water", Vector2i(2, 0)], [&"wall", Vector2i(2, 1)], [&"bridge", Vector2i(2, 0)], [&"switch", Vector2i(1, 1)],
			[&"gem", Vector2i(0, 1)]]:
		var tab: StringName = StudioPieces.tab_of(put[0])
		if page.tools.get_tab() != tab:
			await _tab_to(page.tools.get_tab_button(tab))
			await _d.key(KEY_ENTER)
		if page.get_tool() != put[0]:
			await _tab_to(page.tools.get_tile(put[0]))
			await _d.key(KEY_SPACE)
		await _tab_to(_d.canvas())
		await _go(put[1])
		await _d.key(KEY_SPACE)
	assert_str(String(b.entity_at(Vector2i(0, 1)).get("type", ""))).is_equal("gem")
	# 잇기: 스위치 도구로 스위치를 다시 누르면 잇는 중 → 다리로 가서 Space
	await _tab_to(page.tools.get_tab_button(&"machines"))
	await _d.key(KEY_ENTER)
	await _tab_to(page.tools.get_tile(&"switch"))
	await _d.key(KEY_ENTER)
	await _tab_to(_d.canvas())
	await _go(Vector2i(1, 1))
	await _d.key(KEY_SPACE)
	assert_bool(page.is_linking()).is_true()
	await _go(Vector2i(2, 0))
	await _d.key(KEY_ENTER)
	assert_array(b.links_of(Vector2i(1, 1))).is_equal([Vector2i(2, 0)])
	await _d.key(KEY_ESCAPE)
	# Backspace = 지우기(화면을 떠나지 않는다)
	await _go(Vector2i(2, 1))
	await _d.key(KEY_BACKSPACE)
	assert_str(String(b.tile_at(Vector2i(2, 1)))).is_equal("ground")
	assert_str(String(_d.sh.ui().top_screen_id())).is_equal("studio_editor")
	# 판 끝에서 방향키를 눌러도 캔버스에 머문다
	await _go(Vector2i(3, 1))
	await _d.key(KEY_RIGHT)
	assert_object(_focus()).is_same(_d.canvas())
	# 2쪽: 보석 목표 끄기 → 풀어 보기
	await _tab_to(_d.ed.primary_button)
	await _d.key(KEY_ENTER)
	assert_int(_d.ed.get_page()).is_equal(StudioEditorScreen.Page.GOALS)
	await _tab_to(_d.ed.goals_page.goal_row(&"gem"))
	await _d.key(KEY_SPACE)
	assert_bool(b.is_goal_on(&"gem")).is_false()
	await _tab_to(_d.ed.primary_button)
	await _d.key(KEY_ENTER)
	await _d.sh.idle()
	assert_str(String(GameState.flow_name(_d.s.game.get_state()))).is_equal("puzzle")
