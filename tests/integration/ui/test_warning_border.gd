extends GdUnitTestSuite
## (P8-M — BUG-0133 · UI_UX_SPEC §6.9 표 `blocked` 줄 "앞 칸 노란 테두리") 보코가 부딪히면(그리고 칸을 가리키는 모든 경고에서) 보드의 **그 칸**에 노란 테두리가 선다 — 아이가 무엇에 부딪혔는지
## 본다. 고치기 전에는 말풍선뿐이었다.
## ① 실제 실행: 높이 · 바위 · 벽 · 친구 · 잠긴 문 · 닫힌 문 · 빈손 상호작용 — 경고가 가리키는 칸 하나에만. 목표 반짝 · 실패 고리와 따로다
## ② 언제까지: 1.2 s ÷ 배속 · 한 단계 모드 = 다음 단계까지 · 처음 자리로 = 바로 사라짐. 말풍선도 테두리와 같은 때에 뜨고 사라진다
## ③ 끝난 뒤 "⚠ n" 칩 = 그 경고의 칸을 다시 ④ 움직임 줄이기 = 크기 변화 없음 ⑤ 그리는 네 꼭짓점 = 그 타일 윗면(카메라로 따로 잰 값)
## **실물**: 셸 전부 · 실제 모듈 · CodingEditorScreen · BoardOverlay · OverlayMarks · 실행 엔진. **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P := preload("res://tests/support/program_builder.gd")
const S11: StringName = &"adventure_island.s11"
const HILL := Vector2i(1, 3)

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	_p.set_speed(1.0)
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", false)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

func _open(reduce_motion: bool = false) -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", reduce_motion)


## steps = [블록, 칸 수(0 = 인수 없음)]…
static func _program(steps: Array) -> Dictionary:
	var main: Array = []
	for step: Array in steps:
		main.append({"node_id": "n%d" % (main.size() + 1), "block_id": step[0]})
		if int(step[1]) > 0:
			main[-1]["params"] = {"steps": step[1]}
	return P.main(main)


func _enter(stage_id: StringName, steps: Array, speed: float) -> void:
	if _p.flow() != GameState.Flow.MAIN_MENU:
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		await _p.idle()
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id)).is_true()
	assert_bool(ProgramFill.fill(_p.session().get_program(), _program(steps)).ok).is_true()
	await _p.sh.frames(2)
	_p.set_speed(speed)


func _marks() -> OverlayMarks:
	return _p.screen.board_frame.get_overlay().marks


## 지금 노란 테두리가 선 칸(고치기 전 코드에는 이 표시가 없다 = 빈 목록)
func _bordered() -> Array:
	return Array(_marks().call(&"get_warning_cells")) if _marks().has_method(&"get_warning_cells") else []


func _bubble() -> bool:
	return _p.screen.board_frame.get_overlay().warning_bubble.visible


func _ms() -> int:
	return Time.get_ticks_msec()


func _ended() -> bool:
	return P4Shell.END_STATES.has(_p.controller().get_state())


# ------------------------------------------------------------------ ①

## @test-id BUG-0133
func test_the_cell_a_warning_names_gets_a_yellow_border() -> void:
	await _open()
	for row: Array in [
			["height", S11, [["move_forward", 2], ["turn_right", 0], ["move_forward", 1]], HILL],
			["rock", &"adventure_island.s08", [["turn_right", 0], ["move_forward", 2]], Vector2i(2, 5)],
			["wall", &"adventure_island.s12", [["move_forward", 4], ["turn_right", 0], ["move_forward", 1]], Vector2i(1, 1)],
			["friend", &"adventure_island.s09", [["move_forward", 2], ["turn_right", 0], ["move_forward", 2], ["turn_left", 0], ["move_forward", 1]], Vector2i(2, 0)],
			["locked door", &"space_adventure.s11", [["move_forward", 2], ["interact", 0]], Vector2i(3, 1)],
			["closed door", &"space_adventure.s11", [["move_forward", 3]], Vector2i(3, 1)],
			["nothing here", &"adventure_island.s03", [["interact", 0]], Vector2i(3, 2)]]:
		await _enter(row[1], row[2], 2.0)
		var seen: Array = []
		var others: Array = []
		_p.press_run()
		var t0: int = _ms()
		while not _ended() and _ms() - t0 < 15000:
			for c: Vector2i in _bordered():
				if not seen.has(c):
					seen.append(c)
			if not _bordered().is_empty() and _p.controller().get_state() != ExecutionController.State.ENDING:
				others.append_array(_marks().get_goal_cells())
				others.append_array(_marks().get_failure_rings())
			await get_tree().process_frame
		assert_array(seen).override_failure_message("%s (%s): yellow border at %s, the warning is about %s" % [row[0], row[1], seen, row[3]]).is_equal([row[3]])
		assert_array(others).override_failure_message("%s: the goal glint or the failure ring came with the warning" % row[0]).is_empty()


# ------------------------------------------------------------------ ② · ③

const BUMP_THEN_TURNS: Array = [["move_forward", 2], ["turn_right", 0], ["move_forward", 1], ["turn_left", 0], ["turn_left", 0], ["turn_left", 0],
		["turn_left", 0], ["turn_left", 0], ["turn_left", 0], ["turn_left", 0], ["turn_left", 0]]


func test_the_border_follows_the_speed_and_comes_back_with_the_chip() -> void:
	await _open()
	for speed: float in [1.0, 2.0]:
		await _enter(S11, BUMP_THEN_TURNS, speed)
		_p.press_run()
		assert_bool(await _p.wait_until(func() -> bool: return _bordered() == [HILL])).is_true()
		var t0: int = _ms()
		await _p.wait_until(func() -> bool: return _bordered().is_empty(), 4000)
		var want: float = 1000.0 * UiTokens.WARNING_SEC / speed
		assert_bool(_ended()).override_failure_message("the run ended too early to see it").is_false()
		assert_float(float(_ms() - t0)).override_failure_message("speed %.0f: %d ms" % [speed, _ms() - t0]).is_between(want - 60.0, want + 260.0)
		assert_bool(await _p.wait_until(func() -> bool: return not _bubble(), 400)).override_failure_message("the words stay in an automatic run").is_true()
	assert_bool(await _p.wait_end()).is_true()
	assert_array(_bordered()).is_empty()
	_p.screen.control_bar.warnings_pressed.emit()                                         # ③ "⚠ 1"
	await _p.sh.frames(2)
	assert_array(_bordered()).is_equal([HILL])
	assert_bool(_p.screen.board_frame.get_overlay().warning_bubble.visible).is_true()
	assert_bool(await _p.wait_until(func() -> bool: return _bordered().is_empty(), 3000)).is_true()


func test_in_step_mode_the_border_waits_for_the_next_step() -> void:
	await _open()
	await _enter(S11, BUMP_THEN_TURNS, 3.0)
	for i: int in range(8):
		_p.press_step()
		assert_bool(await _p.wait_state(ExecutionController.State.PAUSED)).is_true()
		await _p.sh.frames(2)
		if not _bordered().is_empty():
			break
	assert_array(_bordered()).is_equal([HILL])
	assert_bool(_bubble()).is_true()
	var t0: int = _ms()
	await _p.wait_until(func() -> bool: return _ms() - t0 > 1600)
	assert_array(_bordered()).override_failure_message("the border left while the child was still on this step").is_equal([HILL])
	assert_bool(_bubble()).override_failure_message("the words left while the child was still on this step").is_true()
	assert_float(_p.screen.board_frame.get_overlay().warning_bubble.modulate.a).is_equal(1.0)
	_p.press_step()
	await _p.sh.frames(2)
	assert_bool(_bubble()).override_failure_message("the words of the last step are still there").is_false()
	assert_array(_bordered()).override_failure_message("the border of the last step is still there").is_empty()


func test_reset_takes_the_border_away() -> void:
	await _open()
	await _enter(S11, BUMP_THEN_TURNS, 1.0)
	_p.press_run()
	assert_bool(await _p.wait_until(func() -> bool: return not _bordered().is_empty())).is_true()
	_p.screen.control_bar.reset_pressed.emit()
	await _p.sh.frames(2)
	assert_array(_bordered()).is_empty()


# ------------------------------------------------------------------ ④ · ⑤

func test_the_border_is_the_tile_and_stands_still_without_motion() -> void:
	for reduce: bool in [false, true]:
		await _open(reduce)
		await _enter(S11, BUMP_THEN_TURNS, 1.0)
		_p.press_run()
		assert_bool(await _p.wait_until(func() -> bool: return not _bordered().is_empty())).is_true()
		var sizes: Dictionary = {}
		var t0: int = _ms()
		while _ms() - t0 < 500:
			sizes[snappedf(_marks().warning_border_scale(), 0.01)] = true
			await get_tree().process_frame
		if reduce:
			assert_array(sizes.keys()).is_equal([1.0])
		else:
			assert_int(sizes.size()).override_failure_message("the border does not catch the eye: %s" % str(sizes)).is_greater(3)
		assert_float(_marks().warning_border_scale()).is_equal(1.0)
		var quad: PackedVector2Array = _marks().warning_quad(HILL)
		assert_int(quad.size()).is_equal(4)
		var cam: Camera3D = _p.stage().get_camera_rig().get_camera()
		var view: BoardView = _p.presenter().get_board_view()
		var frame: Vector2 = Vector2(_p.screen.board_frame.get_board_viewport().size)
		for corner: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
			var at: Vector2 = cam.unproject_position(view.to_global(view.cell_top(HILL) + Vector3(corner.x, 0.0, corner.y))) / frame * _marks().size
			assert_bool(Array(quad).any(func(q: Vector2) -> bool: return q.distance_to(at) < 5.0)).override_failure_message("no corner of %s near %s" % [quad, at]).is_true()
		await after_test()
