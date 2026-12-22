extends GdUnitTestSuite
## (Queen — D-180, 검토 R-δ3) 실행이 끝난 **뒤** 아이가 고치는 동안 화면이 방해하지 않는가. 단계 6에서 새로 생긴 버그 둘의 회귀 시험(1280×720 · 실제 셸 · 실제 W1).
## ① BUG-0134 실패한 블록은 결과가 정해질 때 **한 번만** 보인다(UI_UX_SPEC 6.8절 2번) — 그 뒤 위쪽 블록을 고치면 아이가 보던 자리 그대로다. 고치기 전: 더하기 ·
##    되돌리기 · 숫자 바꾸기 · 까닭 말풍선 닫기마다 화면이 끝의 실패한 블록으로 넘어가, 방금 넣은 블록이 화면 밖으로 나갔다
## ② BUG-0135 한 단계 모드에서 경고가 떠 있을 때 멈추면 말풍선과 칸 테두리도 사라진다(6.9절 "다음 단계까지" — 멈춘 뒤에는 다음 단계가 없다)
## **실물**: 셸 · 화면 · 실행 엔진 · W1 기준 해답(일부러 실패하는 것). **대역**: TestServices(InMemory 저장 · FakeClock). 입력 = 뷰포트에 넣는 진짜 마우스 사건.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const SEED = preload("res://tools/development/auto_playcheck/p4_main.gd")

var _p: P4Shell = null


func after_test() -> void:
	if _p != null:
		_p.sh.ui().window_size_override = Vector2i.ZERO
		_p.set_speed(1.0)
		await _p.close()
		_p = null


func _sec(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _press(at: Vector2, which: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	for down: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = which
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
	await _p.sh.frames(1)


func _press_control(c: Control) -> void:
	await _press(c.get_global_rect().get_center())


func _open(sid: StringName, solution: String) -> void:
	_p = P4Shell.new()
	await _p.open(self, {"window_size": Vector2i(1280, 720)}, ["res://modules"], JSON.stringify(SEED.worlds_done_data(1700000000, 4).to_dict()))
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(sid)
	assert_bool(await _p.enter_stage(sid)).is_true()
	var filled: bool = false
	for sol: Dictionary in _p.services().worlds.get_stage(sid).reference_solutions():
		if String(sol["solution_id"]) == solution:
			filled = ProgramFill.fill(_p.session().get_program(), sol["program"]).ok
	assert_bool(filled).override_failure_message("no such solution: %s" % solution).is_true()
	await _p.sh.frames(3)
	_p.set_speed(3.0)


## @test-id BUG-0134
func test_the_view_stays_where_the_child_repairs() -> void:
	await _open(&"adventure_island.s03", "fail_forgot_pickup")
	var ed: BlockEditor = _p.screen.editor
	var sc: ScrollContainer = ed.program_area.get_scroll()
	await _press_control(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_state(ExecutionController.State.FAILED)).is_true()
	await _sec(0.7)
	var failed: Control = ed.block_head(ed.failed_node_id())
	assert_bool(sc.get_global_rect().encloses(failed.get_global_rect())).override_failure_message("the failed block must be shown once when the run ends").is_true()
	assert_int(sc.scroll_vertical).override_failure_message("the program must be longer than the view for this test").is_greater(60)
	for i: int in range(30):
		await _press(sc.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_UP)
	await _sec(3.3)                                                          # 직접 넘긴 뒤의 3초 쉬기보다 길게
	assert_int(sc.scroll_vertical).is_equal(0)
	var before: int = _p.session().get_program().get_main().size()
	await _press_control(ed.block_head(_p.session().get_program().get_main()[0].node_id))
	await _press_control(ed.palette_tile(&"interact"))
	await _sec(0.7)
	var added: Control = ed.block_head(_p.session().get_program().get_main()[1].node_id)
	assert_int(sc.scroll_vertical).override_failure_message("adding a block pulled the view to %d" % sc.scroll_vertical).is_less(20)
	assert_bool(sc.get_global_rect().encloses(added.get_global_rect())).override_failure_message("the block just added is off the screen").is_true()
	await _press_control(ed.program_area.undo_button)
	assert_int(_p.session().get_program().get_main().size()).override_failure_message("undo did nothing").is_equal(before)
	await _sec(0.7)
	assert_int(sc.scroll_vertical).override_failure_message("undo pulled the view to %d" % sc.scroll_vertical).is_less(20)


## @test-id BUG-0135
func test_stop_takes_the_step_mode_warning_away() -> void:
	await _open(&"adventure_island.s06", "fail_walk_into_hill")
	var overlay: BoardOverlay = _p.screen.board_frame.get_overlay()
	for i: int in range(12):
		if overlay.warning_bubble.visible:
			break
		await _press_control(_p.screen.control_bar.step_button)
		await _sec(1.2)
	assert_bool(overlay.warning_bubble.visible).override_failure_message("the step run never bumped").is_true()
	await _sec(1.5)
	assert_bool(overlay.warning_bubble.visible).override_failure_message("in step mode it stays until the next step").is_true()
	await _press_control(_p.screen.control_bar.stop_button)
	await _sec(1.0)
	assert_bool(overlay.warning_bubble.visible).override_failure_message("the warning stayed after Stop").is_false()
	assert_array(overlay.marks.get_warning_cells()).override_failure_message("the yellow border stayed after Stop").is_empty()


## BUG-0135의 NPC 몫: 한 단계 모드에서 친구의 말도 다음 단계까지 남고, 멈추면 사라진다
func test_stop_takes_the_npc_words_away() -> void:
	await _open(&"adventure_island.s09", "fail_empty_hands")
	var program: ProgramModel = _p.session().get_program()                       # 부탁하는 말로 끝나면 실패다 — 뒤에 블록 하나를 더해 멈출 단계를 남긴다
	var main: Array = program.get_main()
	await _press_control(_p.screen.editor.block_head(main[main.size() - 1].node_id))
	await _press_control(_p.screen.editor.palette_tile(&"turn_left"))
	assert_int(program.get_main().size()).is_equal(main.size() + 1)
	var overlay: BoardOverlay = _p.screen.board_frame.get_overlay()
	for i: int in range(14):
		if overlay.npc_bubble.visible:
			break
		await _press_control(_p.screen.control_bar.step_button)
		await _sec(1.2)
	assert_bool(overlay.npc_bubble.visible).override_failure_message("the friend never spoke").is_true()
	await _sec(1.5)
	assert_int(_p.controller().get_state()).is_equal(ExecutionController.State.PAUSED)
	assert_bool(overlay.npc_bubble.visible).override_failure_message("in step mode it stays until the next step").is_true()
	await _press_control(_p.screen.control_bar.stop_button)
	await _sec(0.5)
	assert_bool(overlay.npc_bubble.visible).override_failure_message("the friend's words stayed after Stop").is_false()


## 보통 실행에서 부딪히자마자 멈춘 아이: 까닭을 읽을 시간(1.2 s ÷ 배속)은 그대로 있고, 그 뒤에는 사라진다
func test_stop_right_after_a_bump_leaves_time_to_read() -> void:
	await _open(&"adventure_island.s06", "fail_walk_into_hill")
	_p.set_speed(1.0)
	var overlay: BoardOverlay = _p.screen.board_frame.get_overlay()
	await _press_control(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_until(func() -> bool: return overlay.warning_bubble.visible, 15000)).override_failure_message("the run never bumped").is_true()
	await _press_control(_p.screen.control_bar.stop_button)
	assert_int(_p.controller().get_state()).is_equal(ExecutionController.State.STOPPED)
	await _sec(0.6)
	assert_bool(overlay.warning_bubble.visible).override_failure_message("Stop took the reason away before it could be read").is_true()
	assert_array(overlay.marks.get_warning_cells()).is_not_empty()
	await _sec(1.4)
	assert_bool(overlay.warning_bubble.visible).override_failure_message("the warning stayed after Stop").is_false()
	assert_array(overlay.marks.get_warning_cells()).is_empty()
