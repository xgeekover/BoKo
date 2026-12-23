extends GdUnitTestSuite
## 스튜디오 고치기 화면 2쪽 「목표 · 블록」과 흐름(STUDIO.md 2.3절 · 2.4절 · 3.4절 · 6.2절) — 켜고 끄기 · 잠금 · 문제 말 · 풀어 보기 → 돌아오기 · 뒤로.

const Driver := preload("res://tests/integration/studio/studio_editor_driver.gd")
const Kit := preload("res://tests/support/studio_kit.gd")

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()


func after_test() -> void:
	await _d.close()
	assert_array(_d.sh.mem_log.unconsumed_errors()).override_failure_message(str(_d.sh.mem_log.unconsumed_errors())).is_empty()


func _to_goals() -> void:
	await _d.press(_d.ed.primary_button)
	assert_int(_d.ed.get_page()).is_equal(StudioEditorScreen.Page.GOALS)


## 목표 넷: 판에 그것이 놓여야 고를 수 있고(자물쇠 + 무엇이 있어야 하는지), 누르면 켜고 꺼진다
func test_goals_follow_the_board() -> void:
	await _d.open(self)
	var b: StudioBoard = _d.board()
	await _to_goals()
	var page: StudioGoalsPage = _d.ed.goals_page
	assert_bool(page.goal_row(&"flag").is_on()).is_true()
	for goal: StringName in [&"gem", &"device", &"friend"]:
		assert_bool(page.goal_row(goal).is_blocked()).is_true()
		assert_str(page.goal_row(goal).get_sub().get_key()).is_equal("core.studio.sub.need_%s" % goal)
		await _d.press(page.goal_row(goal))
		assert_str(_d.status()).is_equal("core.studio.no.goal_needs_piece")
		assert_bool(b.is_goal_on(goal)).is_false()
	await _d.press(_d.ed.to_board_button)
	for put: Array in [[&"gem", Vector2i(1, 1)], [&"device", Vector2i(2, 1)], [&"npc", Vector2i(3, 1)]]:
		await _d.pick_tool(put[0])
		await _d.click_cell(put[1])
	await _to_goals()
	assert_bool(page.goal_row(&"gem").is_on()).is_true()                  # 처음 놓으면 저절로 켜진다
	assert_dict(page.goal_row(&"gem").get_sub().get_args()).contains_key_value("n", 1)
	assert_bool(page.goal_row(&"friend").is_blocked()).is_true()          # 줄 소포가 아직 없다
	assert_str(page.goal_row(&"friend").get_sub().text).contains(tr("core.mechanic.package.name"))
	b.place_entity(Vector2i(4, 1), &"package")
	await _d.frames(2)
	assert_bool(page.goal_row(&"friend").is_on()).is_true()
	for goal2: StringName in StudioBoard.GOALS:
		await _d.press(page.goal_row(goal2))
		assert_bool(b.is_goal_on(goal2) or page.goal_row(goal2).is_on()).override_failure_message("%s did not turn off" % goal2).is_false()
	await _d.press(_d.ed.primary_button)                                  # 하나도 켜지 않으면 넘어가지 않는다
	assert_str(_d.status()).is_equal("core.studio.problem.no_goal")
	assert_str(String(GameState.flow_name(_d.s.game.get_state()))).is_equal("studio")
	await _d.press(page.goal_row(&"device"))
	assert_bool(b.is_goal_on(&"device")).is_true()


## 블록 묶음 다섯: 만나 본 것만 켤 수 있고, 묶음에 든 블록 그림이 보인다. 움직이기는 끌 수 없다
func test_block_packs() -> void:
	await _d.open(self, ["move_forward", "turn_left", "turn_right", "repeat_times", "repeat_until"] as Array[String])
	await _to_goals()
	var page: StudioGoalsPage = _d.ed.goals_page
	assert_int(page.pack_row(&"base").block_count()).is_equal(3)
	assert_int(page.pack_row(&"loop").block_count()).is_equal(2)
	await _d.press(page.pack_row(&"base"))
	assert_str(_d.status()).is_equal("core.studio.no.pack_always_on")
	assert_bool(page.pack_row(&"base").is_on()).is_true()
	await _d.press(page.pack_row(&"loop"))
	assert_bool(page.pack_row(&"loop").is_on()).is_true()
	assert_array(_d.s.studio.current.palette).contains(["repeat_times"]).not_contains(["repeat_until"])
	for pack: StringName in [&"condition", &"function", &"variable"]:
		var row: StudioToggleRow = page.pack_row(pack)
		assert_bool(row.is_blocked()).is_true()
		assert_str(row.get_sub().text).contains(tr(_d.s.studio.meet_world_key(pack)))
		await _d.press(row)
		assert_str(_d.status()).is_equal("core.studio.line.meet")
		assert_bool(_d.board().is_pack_on(pack)).is_false()


## 묶음을 꺼서 옛 풀이가 막히면 "블록이 바뀌었어"
func test_switching_a_pack_off_says_the_blocks_changed() -> void:
	await _d.open(self)
	var b: StudioBoard = _d.board()
	b.set_pack(&"loop", true)
	await _d.frames(2)
	var p: Dictionary = Kit.fresh_solution()
	p["main"] = [{"node_id": "n9", "block_id": "repeat_times", "params": {"count": 1}, "body": p["main"]}]
	p["next_node_seq"] = 10
	_d.s.studio.current.solution = {"program": p, "blocks": 4, "commands": 11}
	assert_str(String(_d.s.studio.touch())).override_failure_message("the looped solution should solve the fresh board").is_equal("kept")
	await _to_goals()
	assert_str(_d.status()).is_equal("core.studio.line.solved")
	await _d.press(_d.ed.goals_page.pack_row(&"loop"))
	assert_dict(_d.s.studio.current.solution).is_empty()
	assert_str(_d.status()).is_equal("core.studio.line.blocks_changed")


## 출발하자마자 성공인 판: 1쪽 「다음」이 까닭을 말하고 넘어가지 않는다
func test_a_board_already_won_is_explained() -> void:
	await _d.open(self)
	await _d.pick_tool(StudioPieces.START)
	await _d.click_cell(Vector2i(5, 0))
	await _d.press(_d.ed.primary_button)
	assert_str(_d.status()).is_equal("core.studio.problem.already_done")
	assert_int(_d.ed.get_page()).is_equal(StudioEditorScreen.Page.BOARD)
	await _d.press(_d.ed.chips[2])
	assert_str(_d.status()).is_equal("core.studio.problem.already_done")
	assert_str(String(GameState.flow_name(_d.s.game.get_state()))).is_equal("studio")


## 「풀어 보기」 → 실제 퍼즐 화면(만든 판 그대로) → 떠나면 고치기로 돌아올 자리(args)와 판이 그대로. 저장은 떠나기 전에 끝난다
func test_try_it_and_come_back() -> void:
	await _d.open(self)
	await _d.pick_tool(&"wall")
	await _d.click_cell(Vector2i(2, 2))
	var id: String = _d.s.studio.current.studio_id
	await _to_goals()
	await _d.press(_d.ed.primary_button)
	await _d.sh.idle()
	assert_str(String(GameState.flow_name(_d.s.game.get_state()))).is_equal("puzzle")
	var session: StageSession = _d.s.stage_manager.get_session()
	assert_bool(session.is_studio).is_true()
	assert_str(String((session.stage.to_dict()["board"]["tiles"] as Array)[2])).is_equal("..#...")
	assert_str(String(_d.s.studio.play_mode)).is_equal("prove")
	assert_bool(_d.s.game.leave_stage(Route.Kind.WORLD_MAP).ok).is_true()
	await _d.sh.idle()
	assert_dict(_d.sh.scenes().get_current_route().args).is_equal({"studio_id": id, "open": &"editor"})
	assert_bool(_d.s.studio.open(id).ok).is_true()                       # 목록 화면이 할 일(6.2절 `studio` 행)
	await _d.open_editor()
	assert_str(String(_d.board().tile_at(Vector2i(2, 2)))).is_equal("wall")
	assert_int(_d.ed.get_page()).is_equal(StudioEditorScreen.Page.BOARD)


## 뒤로: 2쪽 → 1쪽 → 목록으로(pop). Backspace는 화면을 떠나지 않는다. 누르자마자 나가도 고친 것은 저장된다(서비스의 1초 자동 저장)
func test_back_goes_page_by_page_and_saves() -> void:
	await _d.open(self)
	var ui: UIManager = _d.sh.ui()
	var id: String = _d.s.studio.current.studio_id
	await _to_goals()
	await _d.press(_d.ed.back_button)
	assert_int(_d.ed.get_page()).is_equal(StudioEditorScreen.Page.BOARD)
	await _to_goals()
	await _d.press(_d.ed.chips[0])
	assert_int(_d.ed.get_page()).is_equal(StudioEditorScreen.Page.BOARD)
	await _d.press(_d.ed.board_page.tools.get_tile(&"water"))
	await _d.key(KEY_BACKSPACE)
	assert_str(String(ui.top_screen_id())).is_equal("studio_editor")
	var at: Vector2 = _d.at_cell(Vector2i(3, 3))
	_d.mouse(at, true)                                                    # 누르고 떼자마자 — 화면이 고침을 알리기 전(같은 프레임)에 나간다
	_d.mouse(at, false)
	_d.ed.back_button.pressed.emit()
	assert_str(String(ui.top_screen_id())).is_equal("studio")
	(_d.s.clock as FakeClock).advance(StudioService.SAVE_DEBOUNCE_MS + 1)
	await _d.frames(3)
	var rr: StorageReadResult = _d.s.save_storage.read_text(StringName(id), SaveStoragePort.Copy.PRIMARY)
	assert_str(rr.text).contains("~")


## 걸음 칩: 지금 · 마침 · 남음이 쪽과 풀이를 따라간다. 4번은 풀어 본 뒤라고 말한다
func test_step_chips() -> void:
	await _d.open(self)
	var looks := func() -> Array: return _d.ed.chips.map(func(c: StudioStepChip) -> int: return c.get_look())
	assert_array(looks.call()).is_equal([StudioStepChip.Look.NOW, StudioStepChip.Look.TODO, StudioStepChip.Look.TODO, StudioStepChip.Look.TODO])
	await _d.press(_d.ed.chips[3])
	assert_str(_d.status()).is_equal("core.studio.line.name_later")
	await _d.press(_d.ed.chips[1])
	_d.s.studio.current.solution = {"program": Kit.fresh_solution(), "blocks": 3, "commands": 11}
	_d.s.studio.current_changed.emit()
	assert_array(looks.call()).is_equal([StudioStepChip.Look.DONE, StudioStepChip.Look.NOW, StudioStepChip.Look.DONE, StudioStepChip.Look.TODO])
