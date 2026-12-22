extends GdUnitTestSuite
## 실행을 따라가는 표시 여섯(P8-E — UI_UX_SPEC §5.6 · §6.2~§6.4의 "P6로 옮김" 몫, 계획 ID 없음):
## ② 다음 블록(점선 + "다음" · "다음: 확인하기") ③ 고르지 않은 몸통 40 % / 고대비 빗금 ④ 판단 블록을 누르면 까닭 ⑤ "⤵ 함수 실행 중" ⑥ "= 6" ⑦ 직접 넘기면 3초 쉼.
## 틀린 안내 금지가 첫째 — 표시마다 "실제로 다음에 일어난 일"(컨트롤러 · 디버거)과 견준다.
## **실물**: 퍼즐 화면(CodingEditorScreen) · 편집기 · PuzzleStage · StageSession · ExecutionController · 디버거 · BoardSimulation. 누르기 · 휠 · 키 = 실제 GUI 경로
## (Viewport.push_input). **대역**: TestServices(FakeClock) · BoardFixtures 보드 · 프레임 = 퍼즐 리그(puzzle_rig_harness.gd)의 결정적 진행 · 쉬기 시계(now_ms).

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const P := preload("res://tests/support/program_builder.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_left", "turn_right", "jump", "wait", "repeat_times", "repeat_until", "repeat_forever",
		"if", "if_else", "sense_blocked", "sense_goal", "logic_and", "logic_or", "logic_not", "compare_less", "compare_equal", "op_add",
		"variable_set", "variable_change", "value_number", "value_variable", "function_define", "function_call"], "max_variables": 2, "max_functions": 2}
const FRAME_MS: int = 33
const COMPACT := Vector2(1280.0, 720.0)
const V1: Array = [{"variable_id": "v1", "label_key": "core.var.preset_a", "initial": 0}]

var _h: H = null
var _d: D = null                       # 마우스 · 키(입력만 — 편집기는 화면 것)
var _clock_ms: int = 0
var _old_scale: float = 1.0


func before_test() -> void:
	_old_scale = get_tree().root.content_scale_factor
	get_tree().root.content_scale_factor = 1.5            # 논리 1280×720 = Compact(편집기가 뷰포트 크기로 고른다)


func after_test() -> void:
	if _h != null:
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).override_failure_message(str(errs)).is_empty()
	_d = null
	get_tree().root.content_scale_factor = _old_scale


func _mount(program: Dictionary, rows: PackedStringArray = PackedStringArray(["E→ . . . . . . . # G"]), options: ThemeOptions = null,
		locale: String = "ko") -> CodingEditorScreen:
	var holder: Control = auto_free(Control.new())
	holder.size = COMPACT
	holder.theme = ThemeFactory.build(options)
	add_child(holder)
	_h = H.new(holder)
	if locale == "xx":
		_h.services.localization.register_pseudo_locale()
	_h.services.localization.set_locale(locale)
	var st: StageDefinition = BoardFixtures.stage(rows, [{"type": "reach"}], {"palette": PALETTE})
	assert_object(st).is_not_null()
	assert_object(_h.session_for(st, program)).is_not_null()
	var screen: CodingEditorScreen = _h.mount_screen()
	screen.editor.set_reduce_motion(true)
	_clock_ms = 100000
	screen.editor.program_area.now_ms = func() -> int: return _clock_ms
	_d = D.new()
	_d.suite = self
	assert_bool(ProgramValidator.has_errors(_h.session.prepare())).override_failure_message("the test program must be valid").is_false()
	await _tree(3)
	assert_bool(screen.editor.is_compact()).is_true()
	return screen


## 블록 머리의 그림 자리를 누른다(가운데는 조건 알약 · 숫자 칩일 수 있다)
func _click_block(screen: CodingEditorScreen, id: String) -> void:
	await _tree(1)
	screen.editor.program_area.reveal(screen.editor.block_head(id))
	await _tree(2)
	var at: Vector2 = screen.editor.block_head(id).get_global_rect().position + Vector2(34.0, 30.0)
	_d.press(at)
	await _tree(1)
	_d.release(at)
	await _tree(2)


## 휠 한 칸(누름 + 뗌 — 뗌이 없으면 뷰포트가 다음 누름을 휠이 닿은 컨트롤로 보낸다)
func _wheel(at: Vector2, up: bool) -> void:
	for on: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
		ev.pressed = on
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)


## 넘김 칸의 빈 자리(레일 왼쪽) — 휠을 굴릴 곳
func _blank(area: ProgramAreaView) -> Vector2:
	return area.get_scroll().get_global_rect().position + Vector2(5.0, 60.0)


func _tree(n: int = 2) -> void:
	for i: int in range(n):
		await get_tree().process_frame


func _state() -> ExecutionController.State:
	return _h.controller().get_state()


func _ended() -> bool:
	return H.END_STATES.has(_state()) or _state() == ExecutionController.State.ENDING


## 한 단계 누르고 멈출 때까지(끝나면 false)
func _step(screen: CodingEditorScreen) -> bool:
	screen.control_bar.step_pressed.emit()
	for f: int in range(200):
		_h.frame(FRAME_MS)
		if _state() == ExecutionController.State.PAUSED or _ended():
			break
	_h.frame(FRAME_MS)
	return _state() == ExecutionController.State.PAUSED


## 그 표시가 붙은 블록들(프로그램의 모든 블록에서)
func _marked(screen: CodingEditorScreen, what: String) -> Dictionary:
	var out: Dictionary = {}
	for id: Variant in screen.editor._ctx.views.keys():
		var v: Variant = screen.editor.run_aids_of(String(id))[what]
		if (v is String and not (v as String).is_empty()) or (v is bool and bool(v)) or (v is Array and not (v as Array).is_empty()):
			out[String(id)] = v
	return out


# ------------------------------------------------------------------ ② 다음 블록

## 멈출 때마다 "다음"이 붙은 블록은 하나이고, 다시 한 단계를 누르면 **바로 그 블록**이 강조된다. 판단 블록이면 "확인하기".
## 도는 동안 · 끝난 뒤 · 마지막 단계 뒤에는 어디에도 없다(반복 · 조건 · 함수 안 함수 · 여러 칸 명령)
func test_next_mark_is_the_block_the_next_step_highlights() -> void:
	# n1 move(2) · n2 repeat(2){ n3 if_else(n4 blocked){n5 left}{n6 call f1} } · n7 until(n8 blocked){n9 move} / f1 = n10 { n11 wait, n12 call f2 } / f2 = n13 { n14 jump }
	var screen: CodingEditorScreen = await _mount(P.main([P.move(2), P.repeat(2, [P.if_else(P.blocked(), [P.left()], [P.call_fn("f1")])]),
			P.until(P.blocked(), [P.move(1)])], [P.define("f1", [P.wait(), P.call_fn("f2")]), P.define("f2", [P.jump()])]))
	var judges: Array[String] = ["n3", "n7"]
	assert_dict(_marked(screen, "next")).is_empty()
	var steps: int = 0
	var checks: int = 0
	var blank: int = 0
	var expected: String = ""
	while steps < 80:
		steps += 1
		screen.control_bar.step_pressed.emit()
		for f: int in range(200):
			_h.frame(FRAME_MS)
			if _state() == ExecutionController.State.PAUSED or _ended():
				break
			assert_dict(_marked(screen, "next")).override_failure_message("step %d: marked while %s" % [steps, _h.controller().State.keys()[_state()]]).is_empty()
		if _state() != ExecutionController.State.PAUSED:
			break
		_h.frame(FRAME_MS)
		if not expected.is_empty():
			assert_str(screen.get_highlighted_node()).override_failure_message("step %d: the block marked next was %s" % [steps, expected]).is_equal(expected)
		var marks: Dictionary = _marked(screen, "next")
		assert_int(marks.size()).override_failure_message("step %d: %s" % [steps, str(marks)]).is_less_equal(1)
		expected = String(marks.keys()[0]) if marks.size() == 1 else ""
		if expected.is_empty():
			blank += 1
			continue
		var is_judge: bool = judges.has(expected)
		assert_str(String(marks[expected])).override_failure_message("step %d %s" % [steps, expected]).is_equal("check" if is_judge else "next")
		var head: BlockView.Part = screen.editor.block_view(expected).head
		assert_bool(head.next_mark).is_true()
		assert_str((head.get_node(^"Tag_check" if is_judge else ^"Tag_next") as BlockView.RunTag).shown_text()).is_equal(
				tr("core.ui.step.next_check") if is_judge else tr("core.ui.step.next"))
		checks += 1 if is_judge else 0
	assert_bool(_ended()).is_true()
	assert_int(steps).is_greater(15)
	assert_int(checks).is_greater(3)
	assert_int(blank).override_failure_message("only the pause after the last block has no next").is_equal(1)
	_h.frame(FRAME_MS)
	assert_dict(_marked(screen, "next")).is_empty()


## 「계속」 · 「멈춤」 · 「처음 자리로」면 곧바로 사라진다
func test_next_mark_goes_away_when_not_paused() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.move(1), P.left(), P.move(1), P.move(1)]))
	assert_bool(_step(screen)).is_true()
	assert_dict(_marked(screen, "next")).is_equal({"n2": "next"})
	screen.control_bar.run_button.pressed.emit()
	_h.frame(FRAME_MS)
	assert_dict(_marked(screen, "next")).is_empty()
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_bool(_step(screen)).is_true()
	assert_int(_marked(screen, "next").size()).is_equal(1)
	screen.control_bar.stop_pressed.emit(&"stop")
	_h.frame(FRAME_MS)
	assert_dict(_marked(screen, "next")).is_empty()


## 좁은 화면(Compact): 지금 블록과 다음 블록이 이웃이면 둘 다(꼬리표까지) 넘김 칸 안에 보인다. 멀리 있는 함수로 들어가도 지금 블록은 보인다
func test_current_and_next_blocks_are_both_in_view_on_a_small_screen() -> void:
	var body: Array = [P.if_else(P.blocked(), [P.left()], [P.wait()]), P.repeat(2, [P.if_(P.blocked(), [P.right()]), P.wait()]), P.wait(), P.wait()]
	var screen: CodingEditorScreen = await _mount(P.main([P.wait(), P.repeat(2, [P.wait(), P.wait()]), P.wait(), P.wait(), P.call_fn("f1"), P.wait()],
			[P.define("f1", body)]))
	var ed: BlockEditor = screen.editor
	var both: int = 0
	var paused: int = 0
	while _step(screen):
		await _tree(4)
		paused += 1
		var view: Rect2 = ed.program_area.get_scroll().get_global_rect()
		var hb: HScrollBar = ed.program_area.get_scroll().get_h_scroll_bar()
		view.size.y -= hb.size.y if hb.visible else 0.0
		var now: Rect2 = ed.block_head(screen.get_highlighted_node()).get_global_rect()
		assert_bool(now.position.y >= view.position.y - 0.5 and now.end.y <= view.end.y + 0.5).override_failure_message(
				"pause %d: %s %s outside the view %s" % [paused, screen.get_highlighted_node(), now, view]).is_true()
		var marks: Dictionary = _marked(screen, "next")
		if marks.is_empty():
			continue
		var next: Rect2 = ed.block_head(String(marks.keys()[0])).get_global_rect()
		var gap: float = ed.block_view(screen.get_highlighted_node()).badge_gap
		if maxf(now.end.y + gap, next.end.y) - minf(now.position.y, next.position.y) + 2.0 * ProgramAreaView.STEP_MARGIN > view.size.y:
			continue                                                    # 한 칸에 같이 못 들어가는 먼 블록
		both += 1
		assert_bool(next.position.y - 18.0 >= view.position.y - 0.5 and next.end.y <= view.end.y + 0.5).override_failure_message(
				"pause %d: next %s %s outside the view %s" % [paused, str(marks), next, view]).is_true()
	assert_int(paused).is_greater(20)
	assert_int(both).is_greater(7)


## 움직임이 켜져 있어도(200 ms 미끄러짐) 끝난 자리는 같다 — 함수로 멀리 들어갈 때 하던 자동 넘김과 꼬리표 틈 · 다음 블록 보이기가 서로 어긋나지 않는다
func test_the_view_settles_on_the_current_block_with_motion_on() -> void:
	var body: Array = [P.if_else(P.blocked(), [P.left()], [P.wait()]), P.wait()]
	var screen: CodingEditorScreen = await _mount(P.main([P.repeat(1, [P.wait(), P.wait()]), P.wait(), P.wait(), P.call_fn("f1"), P.wait()],
			[P.define("f1", body)]))
	var ed: BlockEditor = screen.editor
	ed.set_reduce_motion(false)
	var paused: int = 0
	while _step(screen):
		paused += 1
		var t0: int = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 320:
			await _tree(1)
		var view: Rect2 = ed.program_area.get_scroll().get_global_rect()
		var now: Rect2 = ed.block_head(screen.get_highlighted_node()).get_global_rect()
		assert_bool(now.position.y >= view.position.y - 0.5 and now.end.y <= view.end.y + 0.5).override_failure_message(
				"pause %d: %s %s outside the view %s" % [paused, screen.get_highlighted_node(), now, view]).is_true()
	assert_int(paused).is_greater(8)


# ------------------------------------------------------------------ ③ 고르지 않은 몸통

func _list(screen: CodingEditorScreen, id: String, slot: StringName) -> BlockView.RailList:
	for rl: BlockView.RailList in screen.editor.block_view(id).lists:
		if rl.slot == slot:
			return rl
	return null


func test_body_not_taken_is_faded_and_comes_back() -> void:
	# n1 if_else(n2 v1 < 1){n5 change v1}{n7 left} — 두 바퀴: 첫 바퀴 예, 둘째 바퀴 아니요
	var prog: Dictionary = P.main([P.repeat(2, [P.if_else(P.less(P.var_("v1"), 1), [P.change_var("v1", 1)], [P.left()])]),
			P.if_(P.less(5, 1), [P.jump()])], [], V1)
	var screen: CodingEditorScreen = await _mount(prog)
	var judge: String = String(screen.editor.get_program().get_main()[0].body[0].node_id)
	var plain_if: String = String(screen.editor.get_program().get_main()[1].node_id)
	var seen: Array = []
	while _step(screen):
		var s: Array = screen.editor.run_aids_of(judge)["skipped"]
		if seen.is_empty() or seen.back() != s:
			seen.append(s)
		for slot: StringName in [&"then", &"else"]:
			assert_float(_list(screen, judge, slot).modulate.a).is_equal_approx(0.4 if s.has(String(slot)) else 1.0, 0.001)
	assert_array(seen).is_equal([[], ["else"], ["then"]])
	assert_array(screen.editor.run_aids_of(plain_if)["skipped"]).is_equal(["then"])      # 만약(아니요) = 몸통을 건너뜀
	assert_bool(_ended()).is_true()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_array(screen.editor.run_aids_of(judge)["skipped"]).is_equal(["then"])         # 끝난 뒤에도 "어느 쪽으로 갔나"가 남는다
	# 다시 실행 = 처음 모습부터
	screen.control_bar.step_pressed.emit()
	_h.frame(FRAME_MS)
	assert_dict(_marked(screen, "skipped")).is_empty()
	while _step(screen):
		pass
	_h.run_to_end()
	_h.frame(FRAME_MS)
	assert_int(_marked(screen, "skipped").size()).is_equal(2)
	# 처음 자리로
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_dict(_marked(screen, "skipped")).is_empty()
	assert_float(_list(screen, judge, &"then").modulate.a).is_equal_approx(1.0, 0.001)


## 될 때까지 반복: 한 번도 들어가지 않고 끝났을 때만 몸통을 흐리게 — 돌고 나온 몸통은 실행한 몸통이다
func test_repeat_until_body_fades_only_when_never_entered() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.until(P.blocked(), [P.move(1)]), P.until(P.blocked(), [P.jump()])]),
			PackedStringArray(["E→ . # . G"]))
	while _step(screen):
		pass
	_h.run_to_end()
	_h.frame(FRAME_MS)
	assert_array(screen.editor.run_aids_of("n1")["skipped"]).is_empty()
	assert_array(screen.editor.run_aids_of("n4")["skipped"]).is_equal(["body"])


## 고치면 원래대로(흐림 · 값 모두) — 지난 실행의 표시가 고친 프로그램에 남지 않는다
func test_editing_after_the_run_clears_the_aids() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.set_var("v1", 3), P.if_(P.blocked(), [P.left()])], [], V1))
	screen.control_bar.run_button.pressed.emit()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	var judge: String = String(screen.editor.get_program().get_main()[1].node_id)
	assert_int(_marked(screen, "skipped").size()).is_equal(1)
	assert_dict(_marked(screen, "value")).is_equal({"n1": "= 3"})
	assert_bool(screen.editor.get_program().apply(EditOp.set_param("n2", &"value", 5)).ok).is_true()
	await _tree()
	assert_dict(_marked(screen, "skipped")).is_empty()
	assert_dict(_marked(screen, "value")).is_empty()
	await _click_block(screen, judge)
	assert_str(screen.editor.condition_reason_id()).is_empty()             # 고친 뒤에는 지난 까닭도 없다 — 고르기만
	assert_str(screen.editor.selected_node_id()).is_equal(judge)


## 고대비: 흐리게 하지 않는다(글 대비 그대로) — 대신 빗금 + 점선(그린다)
func test_high_contrast_uses_a_hatch_instead_of_fading() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.if_(P.blocked(), [P.left(), P.left()]), P.wait()]), PackedStringArray(["E→ . . G"]),
			ThemeOptions.for_settings("normal", true))
	assert_bool(_step(screen)).is_true()
	var rl: BlockView.RailList = _list(screen, "n1", &"then")
	assert_bool(BlockView.is_high_contrast(rl)).is_true()
	assert_bool(rl.skipped).is_true()
	assert_float(rl.modulate.a).is_equal_approx(1.0, 0.001)
	var draws: Array[int] = [0]
	rl.draw.connect(func() -> void: draws[0] += 1)
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	await _tree()
	assert_bool(rl.skipped).is_false()
	assert_int(draws[0]).override_failure_message("the hatch must be redrawn away").is_greater(0)
	# 테마가 도중에 바뀌어도 규칙이 따라간다
	assert_bool(_step(screen)).is_true()
	(screen.get_parent() as Control).theme = ThemeFactory.build()
	await _tree()
	assert_float(rl.modulate.a).is_equal_approx(0.4, 0.001)


# ------------------------------------------------------------------ ④ 판단 까닭

## 끝난 뒤: 판단 블록을 누르면 고르기(그대로) + 까닭 꼬리표. 다시 누르면 닫히고, 다른 블록 · Esc도 닫는다. 조건 알약을 눌러도 같다
func test_pressing_a_judged_block_after_the_run_shows_why() -> void:
	# n1 until(n2 blocked){n3 move} · n4 if(n5 blocked){n6 right} · n7 wait
	var screen: CodingEditorScreen = await _mount(P.main([P.until(P.blocked(), [P.move(1)]), P.if_(P.blocked(), [P.right()]), P.wait()]),
			PackedStringArray(["E→ . # . G"]))
	var ed: BlockEditor = screen.editor
	# 실행한 적이 없으면 누르기 = 고르기뿐
	await _click_block(screen, "n4")
	assert_str(ed.selected_node_id()).is_equal("n4")
	assert_str(ed.step_badge_key()).is_empty()
	assert_bool(ed.selection_tool(&"remove").is_visible_in_tree()).is_true()
	screen.control_bar.run_button.pressed.emit()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	ed.program_area.get_scroll().scroll_vertical = 0
	await _tree(3)
	ed.program_area.ensure_visible(ed.block_head("n4"), true)
	await _tree(3)
	await _click_block(screen, "n4")
	await _tree(3)
	assert_str(ed.selected_node_id()).is_equal("n4")
	assert_str(ed.condition_reason_id()).is_equal("n4")
	assert_str(ed.step_badge_key()).is_equal("core.debug.sense.blocked.wall")
	assert_bool(ed.step_badge().visible).is_true()
	var badge: Rect2 = ed.step_badge().get_global_rect()
	assert_bool(ed.program_area.get_global_rect().grow(1.0).encloses(badge)).override_failure_message("the reason must stay off the 3D board").is_true()
	var tools: Rect2 = (ed.selection_tool(&"remove").get_parent() as Control).get_global_rect()
	assert_bool(badge.grow(-1.0).intersects(tools)).override_failure_message("reason %s under the tools %s" % [badge, tools]).is_false()
	ed._select("n5")                                                    # 조건 알약
	assert_str(ed.condition_reason_id()).is_equal("n4")
	ed._select("n5")
	assert_str(ed.condition_reason_id()).is_empty()                     # 같은 것을 다시 = 닫기
	assert_str(ed.step_badge_key()).is_empty()
	ed._select("n1")
	assert_str(ed.condition_reason_id()).is_equal("n1")
	ed._select("n3")                                                    # 판단 블록이 아닌 블록
	assert_str(ed.condition_reason_id()).is_empty()


## 도는 동안: 누르기 + 키보드(↑↓ 고르기 = 까닭 · Esc = 닫기). 새 판단이 오면 문장이 따라 바뀐다. 숫자 칩은 예전처럼 "멈추고 고쳐 볼까?"
func test_reason_during_the_run_by_mouse_and_keyboard() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.until(P.blocked(), [P.move(1)]), P.wait(), P.repeat(3, [P.wait()])]),
			PackedStringArray(["E→ . . # . G"]))
	var ed: BlockEditor = screen.editor
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(20):
		_h.frame(FRAME_MS)
	assert_bool(ed.is_locked()).is_true()
	ed.program_area.get_scroll().scroll_vertical = 0
	await _tree(3)
	await _click_block(screen, "n1")
	assert_str(ed.step_badge_key()).is_equal("core.debug.sense.blocked.clear")
	ed.program_area.grab_focus()
	await _d.key(KEY_ESCAPE)
	assert_str(ed.condition_reason_id()).is_empty()
	assert_str(ed.step_badge_key()).is_empty()
	await _d.key(KEY_DOWN)                                              # 키보드 — 첫 블록(n1)
	assert_str(ed.selected_node_id()).is_equal("n1")
	assert_str(ed.condition_reason_id()).is_equal("n1")
	var keys: Array[String] = []
	for f: int in range(400):
		if _ended():
			break
		_h.frame(FRAME_MS)
		if keys.is_empty() or keys.back() != ed.step_badge_key():
			keys.append(ed.step_badge_key())
	assert_array(keys).is_equal(["core.debug.sense.blocked.clear", "core.debug.sense.blocked.wall"])
	_h.run_to_end()
	screen.control_bar.run_button.pressed.emit()                        # 다시 실행 = 닫힘
	_h.frame(FRAME_MS)
	assert_str(ed.condition_reason_id()).is_empty()
	ed._open_for_part(ed._chip_part("n5", &"count"))
	assert_str(ed.last_notice_key()).is_equal("core.editor.drop.edit_locked")


## 까닭 = 그 판단이 그렇게 나온 쪽: 또는(예) = 예인 쪽 · 그리고(아니요) = 아니요인 쪽
## @test-id BUG-0108
func test_reason_names_the_side_that_decided() -> void:
	var node := func(id: String, value: Variant) -> Dictionary:
		return {"node_id": id, "block_id": StringName(id), "value": value, "reason_key": "k." + id + "." + str(value), "args": {}}
	var ce := ConditionExplanation.new()
	var cases: Array = [
		[["logic_or", true], ["sense_blocked", false], ["compare_less", true], ["value_variable", 2], ["value_number", 3], "k.compare_less.true"],
		[["logic_or", true], ["compare_less", false], ["value_variable", 9], ["value_number", 3], ["sense_blocked", true], "k.sense_blocked.true"],
		[["logic_and", false], ["compare_less", false], ["op_add", 5], ["value_variable", 4], ["value_number", 1], ["value_number", 3], ["sense_blocked", true],
				"k.compare_less.false"],
		[["logic_and", true], ["compare_less", true], ["value_variable", 1], ["value_number", 3], ["sense_blocked", true], "k.sense_blocked.true"],
		[["logic_or", false], ["logic_not", false], ["sense_goal", true], ["compare_equal", false], ["value_number", 1], ["value_number", 3], "k.sense_goal.true"],
		[["compare_less", true], ["value_number", 1], ["value_number", 3], "k.compare_less.true"],
	]
	for c: Array in cases:
		ce.nodes = [] as Array[Dictionary]
		for i: int in range(c.size() - 1):
			ce.nodes.append(node.call(String((c[i] as Array)[0]), (c[i] as Array)[1]))
		var content: Array = BlockEditor.condition_content(ce)
		assert_str(String(content[0])).override_failure_message(str(c)).is_equal(String(c[c.size() - 1]))
		assert_str(String(content[2])).ends_with("check.svg" if String(content[0]).ends_with("true") else "close.svg")


# ------------------------------------------------------------------ ⑤ 함수 실행 중

## 함수 안의 함수 · 반복 안의 부르기: 꼬리표 = 디버거의 부른 블록들. 함수가 끝나면 그 자리에서, 실행이 끝나면 모두 사라진다. 자동 실행에서도
func test_calling_tag_stays_on_the_calling_blocks() -> void:
	# n1 repeat(2){n2 call f2} · n3 call f1 / f1 = n4 {n5 left} / f2 = n6 {n7 call f1, n8 right}
	var screen: CodingEditorScreen = await _mount(P.main([P.repeat(2, [P.call_fn("f2")]), P.call_fn("f1")],
			[P.define("f1", [P.left()]), P.define("f2", [P.call_fn("f1"), P.right()])]))
	var trail: Array = []
	while _step(screen):
		var m: Array = _marked(screen, "calling").keys()
		m.sort()
		trail.append([screen.get_highlighted_node(), m])
	var once: Array = [["n1", []], ["n2", ["n2"]], ["n7", ["n2", "n7"]], ["n5", ["n2", "n7"]], ["n8", ["n2"]]]
	assert_array(trail).is_equal(once + once + [["n1", []], ["n3", ["n3"]], ["n5", ["n3"]]])
	assert_dict(_marked(screen, "calling")).override_failure_message("the run is over — nothing is running").is_empty()
	_h.run_to_end()
	_h.frame(FRAME_MS)
	assert_dict(_marked(screen, "calling")).is_empty()
	# 자동 실행: 표현하는 동안 언제나 디버거의 부른 블록과 같다
	screen.control_bar.run_button.pressed.emit()
	var seen: Dictionary = {}
	for f: int in range(600):
		if _ended():
			break
		_h.frame(FRAME_MS)
		if _state() == ExecutionController.State.WAITING_PRESENTATION:
			var want: Array = Array(_h.session.get_debugger().get_step_info().callers)
			want.sort()
			var got: Array = _marked(screen, "calling").keys()
			got.sort()
			assert_array(got).is_equal(want)
			seen[str(got)] = true
	assert_int(seen.size()).is_greater(2)
	# 멈춤 = 사라짐
	_h.run_to_end()
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(12):
		_h.frame(FRAME_MS)
	assert_int(_marked(screen, "calling").size()).is_greater(0)
	screen.control_bar.stop_pressed.emit(&"stop")
	_h.frame(FRAME_MS)
	assert_dict(_marked(screen, "calling")).is_empty()


# ------------------------------------------------------------------ ⑥ 값

## 변수 블록 · 알약마다 변수 띠와 같은 글 — 프레임마다 견준다(함수 안에서 바뀐 값도). 처음 자리로 = 숨김
func test_value_tags_always_equal_the_variable_band() -> void:
	# main: set v1=1 · repeat 2 { call f1, move(v1) } / f1 { v1 += 1, v2 = v1 + 1 }
	var prog: Dictionary = P.main([P.set_var("v1", 1), P.repeat(2, [P.call_fn("f1"), P.move(P.var_("v1"))])],
			[P.define("f1", [P.change_var("v1", 1), P.set_var("v2", P.add(P.var_("v1"), 1))])],
			V1 + [{"variable_id": "v2", "label_key": "core.var.preset_b", "initial": 7}])
	var screen: CodingEditorScreen = await _mount(prog, PackedStringArray(["E→ . . . . . . G"]))
	var ed: BlockEditor = screen.editor
	var by_var: Dictionary = {}
	for id: Variant in ed._ctx.views.keys():
		var vid: String = ed.block_view(String(id)).variable_id()
		if not vid.is_empty():
			by_var[String(id)] = vid
	assert_int(by_var.size()).is_equal(5)                              # 정하기 · 바꾸기 · 정하기(v2) · 알약 둘
	assert_dict(_marked(screen, "value")).is_empty()
	screen.control_bar.run_button.pressed.emit()
	var seen: Dictionary = {}
	var frames: int = 0
	for f: int in range(900):
		if _ended():
			break
		_h.frame(FRAME_MS)
		var band: Dictionary = ed.program_area.variable_value_texts()
		var tags: Dictionary = _marked(screen, "value")
		if tags.is_empty():
			continue
		frames += 1
		assert_int(tags.size()).is_equal(5)
		for id: Variant in tags.keys():
			assert_str(String(tags[id])).override_failure_message("frame %d %s" % [f, id]).is_equal(String(band[by_var[id]]))
			seen[String(by_var[id]) + String(tags[id])] = true
	assert_int(frames).is_greater(30)
	assert_array(seen.keys()).contains(["v1= 2", "v1= 3", "v2= 3", "v2= 4"])
	_h.run_to_end()
	_h.frame(FRAME_MS)
	assert_int(_marked(screen, "value").size()).is_equal(5)             # 끝난 뒤에도 띠와 함께 남는다
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_dict(_marked(screen, "value")).is_empty()
	assert_dict(ed.program_area.variable_value_texts()).is_equal({"v1": "= 0", "v2": "= 7"})


## Compact · 큰 글자 · 긴 말(xx) · 고대비: 꼬리표들은 가로로 넘기지 않아도 보이는 폭 안이고, 다른 블록 머리의 글(칩 · 이름)을 가리지 않는다
func test_tags_fit_the_small_screen_with_large_and_long_text() -> void:
	for combo: Array in [["ko", "normal", false], ["ko", "large", true], ["en", "large", false], ["xx", "large", false], ["xx", "normal", true]]:
		var prog: Dictionary = P.main([P.set_var("v1", P.add(-99, -99)), P.repeat(2, [P.if_(P.less(P.var_("v1"), 3), [P.call_fn("f1")])])],
				[P.define("f1", [P.set_var("v1", 2), P.if_(P.less(P.var_("v1"), 3), [P.move(P.var_("v1"))])])], V1)
		var screen: CodingEditorScreen = await _mount(prog, PackedStringArray(["E→ . . . . . . G"]), ThemeOptions.for_settings(combo[1], combo[2]), combo[0])
		var ed: BlockEditor = screen.editor
		var checked: int = 0
		while _step(screen):
			await _tree(3)
			var sc: ScrollContainer = ed.program_area.get_scroll()
			var right: float = minf(sc.get_global_rect().end.x, ed.program_area.get_global_rect().end.x - 12.0) \
					- (sc.get_v_scroll_bar().size.x if sc.get_v_scroll_bar().visible else 0.0)
			assert_int(sc.scroll_horizontal).is_equal(0)
			var texts: Array[Control] = []
			for id: Variant in ed._ctx.views.keys():
				for l: Node in ed.block_view(String(id)).head.find_children("*", "Label", true, false):
					if (l as Control).is_visible_in_tree():
						texts.append(l as Control)
			for t: Node in ed.program_area.content().find_children("Tag_*", "", true, false):
				var tag: BlockView.RunTag = t as BlockView.RunTag
				if tag == null or not tag.is_visible_in_tree():
					continue
				checked += 1
				var r: Rect2 = tag.get_global_rect()
				assert_bool(r.end.x <= right + 0.5 and r.position.x >= sc.get_global_rect().position.x - 0.5).override_failure_message(
						"%s: %s '%s' %s outside [%.0f, %.0f]" % [str(combo), tag.name, tag.shown_text(), r, sc.get_global_rect().position.x, right]).is_true()
				for l: Control in texts:
					var g: Rect2 = l.get_global_rect()
					var ink := Rect2(g.position.x, g.get_center().y - 11.0, g.size.x, 20.0)       # 글자가 실제로 놓이는 띠(22~26 px 글)
					assert_bool(r.grow(-2.0).intersects(ink)).override_failure_message("%s: %s '%s' %s covers the text '%s' %s" % [
							str(combo), tag.name, tag.shown_text(), r, (l as Label).text, ink]).is_false()
		assert_int(checked).override_failure_message(str(combo)).is_greater(20)
		_h.dispose()
		_h = null


# ------------------------------------------------------------------ ⑦ 직접 넘기면 쉼

func _long_program() -> Dictionary:
	var body: Array = []
	for i: int in range(6):
		body.append(P.wait())
	return P.main([P.repeat(3, body)] + body)


func _offset(screen: CodingEditorScreen) -> int:
	return screen.editor.program_area.get_scroll().scroll_vertical


## 도는 동안 휠 · 막대 · 키보드로 넘기면 3초 동안 자동 넘김이 없고, 3초 뒤 다음 블록부터 다시 따라간다
func test_auto_scroll_rests_three_seconds_after_the_child_scrolls() -> void:
	var screen: CodingEditorScreen = await _mount(_long_program(), PackedStringArray(["E→ . G"]))
	var area: ProgramAreaView = screen.editor.program_area
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(60):
		_h.frame(FRAME_MS)
		await _tree(1)
	assert_int(_offset(screen)).override_failure_message("the program area must follow the run by itself").is_greater(0)
	assert_bool(area.is_follow_resting()).override_failure_message("its own scrolling is not the child's").is_false()
	var on_block: Control = screen.editor.block_head(screen.get_highlighted_node())
	_wheel(on_block.get_global_rect().position + Vector2(34.0, 30.0), true)            # 블록 위에서 굴려도
	await _tree(1)
	assert_bool(area.is_follow_resting()).is_true()
	area.get_scroll().scroll_vertical = 900
	await _tree(2)
	var kept: int = _offset(screen)
	for f: int in range(90):
		_clock_ms += FRAME_MS
		_h.frame(FRAME_MS)
		await _tree(1)
		assert_int(_offset(screen)).override_failure_message("frame %d: auto-scroll moved during the rest" % f).is_equal(kept)
	assert_int(_clock_ms).is_less(100000 + 3000)
	_clock_ms = 100000 + 3000
	assert_bool(area.is_follow_resting()).is_false()
	for f: int in range(40):
		_h.frame(FRAME_MS)
		await _tree(1)
	assert_int(_offset(screen)).override_failure_message("after three seconds it follows again").is_not_equal(kept)
	var hl: Rect2 = screen.editor.block_head(screen.get_highlighted_node()).get_global_rect()
	assert_bool(area.get_scroll().get_global_rect().intersects(hl)).is_true()


## 무엇이 "직접"인가: 휠 · 두 손가락 · 막대 누름/끌기 · ◀ ▶ · 키보드 ↑↓ = 예 / 자동 넘김 · 꼬리표 틈 · 칩 보이기 · 막대 위로 지나가기 = 아니요
func test_only_the_childs_own_scrolling_counts() -> void:
	var screen: CodingEditorScreen = await _mount(_long_program(), PackedStringArray(["E→ . G"]))
	var ed: BlockEditor = screen.editor
	var area: ProgramAreaView = ed.program_area
	var bar: VScrollBar = area.get_scroll().get_v_scroll_bar()
	var last: String = String(ed.get_program().get_main().back().node_id)
	ed.highlight(last)
	await _tree(3)
	area.reveal(ed.block_head("n1"))
	area.scroll_by(40.0)
	area.follow_later(ed.block_head(last), 60.0, null, true)
	await _tree(4)
	assert_int(_offset(screen)).is_greater(0)
	_d.move(bar.get_global_rect().get_center(), false)
	await _tree(1)
	assert_bool(area.is_follow_resting()).override_failure_message("the program's own scrolling counted as the child's").is_false()
	var pan := InputEventPanGesture.new()
	pan.position = _blank(area)
	pan.delta = Vector2(0.0, 1.0)
	var acts: Dictionary = {
		"wheel": func() -> void: _wheel(_blank(area), false),
		"pan": func() -> void: get_viewport().push_input(pan, true),
		"bar": func() -> void:
			_d.press(bar.get_global_rect().get_center())
			_d.release(bar.get_global_rect().get_center()),
		"arrows": func() -> void: area._on_tool_input(area.scroll_right, _release_event()),
		"keyboard": func() -> void:
			area.grab_focus()
			ed._handle_key(_key_event(KEY_DOWN)),
	}
	for name: String in acts.keys():
		area.end_follow_rest()
		(acts[name] as Callable).call()
		await _tree(1)
		assert_bool(area.is_follow_resting()).override_failure_message("%s must count as the child's own scrolling" % name).is_true()


func _release_event() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = false
	e.position = Vector2(8.0, 8.0)
	return e


func _key_event(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	return e


## 한 단계 · 계속 · 실행을 누르면 쉬기가 끝난다("이번 블록을 보여 줘") · 넘기는 도중의 자동 넘김(200 ms)은 아이가 넘기는 순간 멈춘다
func test_pressing_step_ends_the_rest_and_the_child_interrupts_the_glide() -> void:
	var screen: CodingEditorScreen = await _mount(_long_program(), PackedStringArray(["E→ . G"]))
	var ed: BlockEditor = screen.editor
	var area: ProgramAreaView = ed.program_area
	assert_bool(_step(screen)).is_true()
	area.note_user_scroll()
	area.get_scroll().scroll_vertical = 900
	await _tree(2)
	assert_bool(_step(screen)).is_true()
	await _tree(4)
	assert_bool(area.is_follow_resting()).is_false()
	var hl: Rect2 = ed.block_head(screen.get_highlighted_node()).get_global_rect()
	assert_bool(area.get_scroll().get_global_rect().encloses(hl)).override_failure_message("a pressed step must show its block").is_true()
	ed.set_reduce_motion(false)
	area.end_follow_rest()
	area.get_scroll().scroll_vertical = 0
	await _tree(2)
	ed.highlight(String(ed.get_program().get_main().back().node_id))    # 멀리 — 200 ms 움직임 시작
	await _tree(2)
	_wheel(_blank(area), true)
	await _tree(2)
	var at: int = _offset(screen)
	await get_tree().create_timer(0.3).timeout
	assert_int(_offset(screen)).override_failure_message("the glide kept going under the child's hand").is_equal(at)


# ------------------------------------------------------------------ 그리기 값 · 한 단계 꼬리표 바로잡음

## 바뀔 때만 그린다: 도는 동안 값 · 다음 · 부른 블록이 그대로면 꼬리표와 블록 머리를 다시 그리지 않는다
func test_nothing_is_redrawn_while_nothing_changes() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.set_var("v1", 4), P.call_fn("f1")], [P.define("f1", [P.if_(P.blocked(), [P.left()]),
			P.move(P.var_("v1"))])], V1))
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(40):
		_h.frame(FRAME_MS)
	await _tree(3)
	assert_int(_state()).is_equal(ExecutionController.State.WAITING_PRESENTATION)
	assert_int(_marked(screen, "calling").size()).is_equal(1)
	var draws: Dictionary = {}
	for n: Node in screen.editor.program_area.content().find_children("*", "Control", true, false):
		(n as CanvasItem).draw.connect(func() -> void: draws[String(n.name)] = int(draws.get(String(n.name), 0)) + 1)
	for i: int in range(5):
		screen._run_view_dirty = true
		screen.step_run_view(0.0)
		await _tree(1)
	assert_dict(draws).override_failure_message("redrawn without a change: %s" % str(draws)).is_empty()
	# 한 단계에서 멈춰 있는 동안도 — "다음" 점선 · 꼬리표
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_bool(_step(screen)).is_true()
	assert_int(_marked(screen, "next").size()).is_equal(1)
	await _tree(5)
	draws.clear()
	for i: int in range(5):
		screen._run_view_dirty = true
		screen.step_run_view(0.0)
		await _tree(1)
	assert_dict(draws).override_failure_message("redrawn while paused: %s" % str(draws)).is_empty()


## 한 단계 꼬리표가 틀리게 나오던 넷: "예"에 ✔가 아니라 시계 그림 · 다 돈 반복에서 "2번 중 3번째" · 「계속」 뒤에도 남음 · 낱말 가운데 줄바꿈
## @test-id BUG-0109
func test_step_tags_are_true_and_readable() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.repeat(2, [P.move(1)]), P.until(P.blocked(), [P.wait()]), P.repeat(2, [P.wait()]), P.wait()]),
			PackedStringArray(["E→ . . # . G"]))
	var ed: BlockEditor = screen.editor
	var label: Label = ed.step_badge().find_child("StepText", true, false) as Label
	var icon: TextureRect = ed.step_badge().find_children("*", "TextureRect", true, false)[0] as TextureRect
	var texts: Array[String] = []
	for i: int in range(5):
		assert_bool(_step(screen)).is_true()
		texts.append(label.text.replace("\n", " "))
	var line := func(i: int) -> String: return tr("core.debug.loop.times").format({"n": 2, "i": i})
	assert_array(texts).is_equal([line.call(1), line.call(1), line.call(2), line.call(2), line.call(2)])
	assert_bool(_step(screen)).is_true()                                # 될 때까지 — 앞이 막혔다 = 예
	assert_str(ed.step_badge_key()).is_equal("core.debug.sense.blocked.wall")
	assert_str(icon.texture.resource_path).is_equal("res://assets/ui/icons/ui/check.svg")
	assert_str(((ed.block_view("n3").head.get_node(^"BranchResult")) as TextureRect).texture.resource_path).is_equal("res://assets/ui/icons/ui/check.svg")
	assert_bool(_step(screen)).is_true()
	assert_str(ed.step_badge_key()).is_equal("core.debug.loop.times")
	screen.control_bar.run_button.pressed.emit()
	_h.frame(FRAME_MS)
	_h.frame(FRAME_MS)
	assert_str(ed.step_badge_key()).override_failure_message("a stale step tag during the automatic run").is_empty()
	# 두 줄이 되면 띄어쓰기에서만 나뉜다 — 보이는 줄 하나하나가 낱말로 끝난다(엔진 줄바꿈이 끼어들지 않는다)
	var full: String = tr("core.debug.sense.blocked.clear")
	ed._step_badge_text.set_key("core.debug.sense.blocked.clear")
	ed._size_step_badge(260.0)
	await _tree(2)
	assert_int(label.get_line_count()).is_greater(1)
	assert_int(label.autowrap_mode).is_equal(TextServer.AUTOWRAP_OFF)
	var words: Array = Array(full.split(" "))
	for shown: String in label.text.split("\n"):
		for w: String in shown.split(" "):
			assert_bool(words.has(w)).override_failure_message("'%s' is a broken piece of '%s'" % [w, full]).is_true()


## 실행을 눈으로 따라갈 수 있다: 움직임 줄이기에서 함수처럼 먼 블록으로 가도 지금 블록이 보이고, 실행 중 잠긴 숫자 칩 위에서 굴려도 넘어간다
## @test-id BUG-0110
func test_the_run_stays_in_view_and_the_wheel_works_over_locked_chips() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.wait(), P.repeat(2, [P.wait(), P.wait()]), P.wait(), P.wait(), P.call_fn("f1"), P.wait()],
			[P.define("f1", [P.if_else(P.blocked(), [P.left()], [P.wait()]), P.wait(), P.wait()])]))
	var area: ProgramAreaView = screen.editor.program_area
	var paused: int = 0
	while _step(screen):
		await _tree(4)
		paused += 1
		var view: Rect2 = area.get_scroll().get_global_rect()
		var now: Rect2 = screen.editor.block_head(screen.get_highlighted_node()).get_global_rect()
		assert_bool(now.position.y >= view.position.y - 0.5 and now.end.y <= view.end.y + 0.5).override_failure_message(
				"pause %d: %s %s outside the view %s" % [paused, screen.get_highlighted_node(), now, view]).is_true()
	assert_int(paused).is_greater(12)
	_h.run_to_end()
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(4):
		_h.frame(FRAME_MS)
	assert_bool(screen.editor.is_locked()).is_true()
	area.get_scroll().scroll_vertical = 0
	await _tree(2)
	var chip: Control = screen.editor._chip_part("n2", &"count")
	area.reveal(chip)
	await _tree(2)
	var before: int = _offset(screen)
	_wheel(chip.get_global_rect().get_center(), false)
	await _tree(2)
	assert_int(_offset(screen)).is_greater(before)
	assert_bool(area.is_follow_resting()).is_true()
	assert_int(int(screen.editor.get_program().find_node("n2").params["count"])).is_equal(2)


# ------------------------------------------------------------------ 지금 블록 1.04배 · 별 맥박 · 바뀐 값 반짝(§6.2 · §5.6)

func _real_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await _tree(1)


func _scales(screen: CodingEditorScreen) -> Dictionary:
	var out: Dictionary = {}
	for id: Variant in screen.editor._ctx.views.keys():
		var v: BlockView = screen.editor.block_view(String(id))
		if not is_equal_approx(v.head.grow, 1.0):
			out[String(id)] = snappedf(v.head.grow, 0.001)
		assert_vector(v.head.scale).is_equal(Vector2.ONE)              # 누르는 자리(Control.scale)는 건드리지 않는다
	return out


## 커진 그림의 사각형(머리 칸 가운데 기준) + 흰 · 잉크 테두리 3 px
func _grown_ring(head: BlockView.Part) -> Rect2:
	var slot: Rect2 = head.get_global_rect()
	return Rect2(slot.get_center() - slot.size * head.grow * 0.5, slot.size * head.grow).grow(3.0 * head.grow)


## 지금 블록 머리만 1.04배(80 ms) — 그림만: 배치 0번 · 모든 블록의 누르는 자리 그대로(UX-R06 간격 12) · 다시 그리기 0번 · "다음" 점선과 꼬리표에 닿지 않음 ·
## 다시 배치해도 유지 · 끝나면 원래 크기
func test_the_running_block_grows_without_moving_anything() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.move(1), P.left(), P.repeat(2, [P.wait(), P.right()]), P.wait(), P.left(), P.wait()]))
	var ed: BlockEditor = screen.editor
	ed.set_reduce_motion(false)
	assert_dict(_scales(screen)).is_empty()
	assert_bool(_step(screen)).is_true()
	await _real_ms(130)
	assert_dict(_scales(screen)).is_equal({"n1": 1.04})
	var places: Dictionary = {}
	var sorts: Array[int] = [0]
	for c: Node in ed.program_area.content().find_children("*", "Container", true, false) + [ed.program_area.content()]:
		(c as Container).sort_children.connect(func() -> void: sorts[0] += 1)
	for id: Variant in ed._ctx.views.keys():
		places[id] = ed.block_head(String(id)).get_global_rect()
	ed.highlight("n2")                                                   # 꼬리표 틈이 열리지 않는 옮김 — 커지고 줄어드는 것만
	assert_float((ed.block_head("n2") as BlockView.Part).grow).override_failure_message("it grows over time, not at once").is_less(1.035)
	await _real_ms(130)
	assert_dict(_scales(screen)).is_equal({"n2": 1.04})
	assert_int(sorts[0]).override_failure_message("growing must not cause a layout pass").is_equal(0)
	for id: Variant in places.keys():
		assert_object(ed.block_head(String(id)).get_global_rect()).is_equal(places[id])
	ed.block_view("n2").queue_sort()
	ed.block_head("n2").queue_redraw()                                   # 다시 배치 · 다시 그려도 유지
	await _tree(2)
	assert_dict(_scales(screen)).is_equal({"n2": 1.04})
	ed.highlight("n1")
	# 끝까지 — 멈출 때마다 커진 테두리가 "다음" 점선 · 문장 꼬리표 · 다른 머리와 떨어져 있고 보이는 폭 안이다
	var near: int = 0
	var paused: int = 0
	while _step(screen):
		await _real_ms(110)
		await _tree(3)
		paused += 1
		var id: String = screen.get_highlighted_node()
		assert_dict(_scales(screen)).is_equal({id: 1.04})
		var ring: Rect2 = _grown_ring(ed.block_head(id) as BlockView.Part)
		if ed.step_badge().visible:
			assert_bool(ring.intersects(ed.step_badge().get_global_rect())).override_failure_message("pause %d: the tag touches the grown block" % paused).is_false()
		var marks: Dictionary = _marked(screen, "next")
		if marks.size() == 1 and not marks.has(id):
			var dashes: Rect2 = ed.block_head(String(marks.keys()[0])).get_global_rect().grow(BlockView.NEXT_GROW + BlockView.NEXT_WIDTH * 0.5)
			assert_bool(ring.intersects(dashes)).override_failure_message("pause %d: %s touches the dashes %s" % [paused, ring, dashes]).is_false()
			near += 1 if absf(dashes.position.y - ring.end.y) < 6.0 else 0
		for other: Variant in ed._ctx.views.keys():
			if String(other) != id:
				assert_bool(ring.intersects(ed.block_head(String(other)).get_global_rect())).override_failure_message("pause %d: covers %s" % [paused, other]).is_false()
		var seen: Rect2 = ed.program_area.get_scroll().get_global_rect()
		assert_bool(ring.position.x >= seen.position.x and ring.end.x <= seen.end.x - 24.0).override_failure_message("pause %d: clipped %s" % [paused, ring]).is_true()
	assert_int(paused).is_greater(7)
	assert_int(near).override_failure_message("no neighbour pair was compared").is_greater(1)
	_h.run_to_end()
	_h.frame(FRAME_MS)
	await _real_ms(130)
	assert_dict(_scales(screen)).override_failure_message("a finished run leaves nothing grown").is_empty()


## 별 점 맥박: 도는 동안 별의 크기만 1.00 ~ 1.04를 오간다 — 점은 다시 그리지 않는다. 끝나면 없다
func test_the_star_point_beats_while_running() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.move(1), P.left(), P.wait()]))
	var ed: BlockEditor = screen.editor
	ed.set_reduce_motion(false)
	var list: BlockView.RailList = ed.program_area.main_list
	assert_object(list.pulse_star()).is_null()
	assert_bool(_step(screen)).is_true()
	await _real_ms(120)
	var star: Node2D = list.pulse_star()
	assert_object(star).is_not_null()
	assert_vector(star.position).is_equal(list.dot_marks()[0]["center"])
	var draws: Array[int] = [0, 0]
	(list.get_node(^"Dots") as Control).draw.connect(func() -> void: draws[0] += 1)
	star.draw.connect(func() -> void: draws[1] += 1)
	var lo: float = 9.0
	var hi: float = 0.0
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1300:
		lo = minf(lo, star.scale.x)
		hi = maxf(hi, star.scale.x)
		await _tree(1)
	assert_float(lo).is_between(0.999, 1.006)
	assert_float(hi).is_between(1.034, 1.0401)
	assert_array(draws).override_failure_message("the beat must not redraw the rail").is_equal([0, 0])
	assert_bool(_step(screen)).is_true()
	await _tree(2)
	assert_object(list.pulse_star()).is_same(star)                        # 같은 목록 — 자리만 옮긴다
	assert_vector(star.position).is_equal(list.dot_marks()[1]["center"])
	screen.control_bar.stop_pressed.emit(&"stop")
	_h.frame(FRAME_MS)
	await _tree(2)
	assert_object(list.pulse_star()).is_null()


## 움직임 줄이기: 커짐 · 맥박 없음. 도중에 켜면 바로 멈춘다
func test_reduced_motion_keeps_the_running_block_still() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.move(1), P.left(), P.wait()]))
	var ed: BlockEditor = screen.editor
	assert_bool(_step(screen)).is_true()
	await _real_ms(120)
	assert_dict(_scales(screen)).is_empty()
	assert_object(ed.program_area.main_list.pulse_star()).is_null()
	ed.set_reduce_motion(false)
	await _real_ms(120)
	assert_dict(_scales(screen)).is_equal({"n1": 1.04})
	ed.set_reduce_motion(true)
	await _real_ms(120)
	assert_dict(_scales(screen)).is_empty()
	assert_object(ed.program_area.main_list.pulse_star()).is_null()


## 바뀐 값 반짝: 값이 **바뀐** 변수의 칩만 노랗게 반짝이고 0.7초 뒤 돌아온다 · 같은 값 · 처음 자리로 · 띠 다시 만들기는 반짝이지 않는다 ·
## 빠르게 거듭 바뀌면 깜빡이지 않고 노란 채로 머문다(UX-R19)
func test_a_changed_value_flashes_in_the_band() -> void:
	var vars: Array = V1 + [{"variable_id": "v2", "label_key": "core.var.preset_b", "initial": 7}]
	var screen: CodingEditorScreen = await _mount(P.main([P.set_var("v1", 4), P.set_var("v1", 4), P.set_var("v2", 1), P.wait()], [], vars))
	var ed: BlockEditor = screen.editor
	ed.set_reduce_motion(false)
	var v1: BlockView.Part = ed.program_area.variable_chip("v1")
	var v2: BlockView.Part = ed.program_area.variable_chip("v2")
	assert_float(v1.flash).is_equal(0.0)
	assert_bool(_step(screen)).is_true()                                  # v1: 0 → 4
	assert_float(v1.flash).is_equal(1.0)
	assert_float(v2.flash).is_equal(0.0)
	await _real_ms(500)
	assert_float(v1.flash).override_failure_message("it fades").is_between(0.05, 0.95)
	await _real_ms(350)
	assert_float(v1.flash).is_equal(0.0)
	assert_bool(_step(screen)).is_true()                                  # v1: 4 → 4 — 바뀌지 않음
	assert_float(v1.flash).is_equal(0.0)
	assert_bool(_step(screen)).is_true()                                  # v2: 7 → 1
	assert_float(v2.flash).is_equal(1.0)
	assert_float(v1.flash).is_equal(0.0)
	ed._rebuild()                                                         # 창 크기가 바뀌면 띠를 다시 만든다 — 값은 채우고 반짝이지 않음
	await _tree(2)
	assert_str(ed.program_area.variable_value_texts()["v1"]).is_equal("= 4")
	assert_float(ed.program_area.variable_chip("v1").flash).is_equal(0.0)
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_str(ed.program_area.variable_value_texts()["v1"]).is_equal("= 0")
	assert_float(ed.program_area.variable_chip("v1").flash).is_equal(0.0)
	var chip: BlockView.Part = ed.program_area.variable_chip("v1")
	var lowest: float = 1.0
	for i: int in range(6):                                               # 0.2초마다 바뀜(빠르게 3배속)
		ed.program_area.show_variable_values({"v1": 10 + i, "v2": 7})
		var t0: int = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 200:
			lowest = minf(lowest, chip.flash)
			await _tree(1)
	assert_float(lowest).override_failure_message("fast changes must not flicker").is_equal(1.0)


## 움직임 줄이기: 바탕은 그대로, 둘레 고리만 같은 시간
func test_a_changed_value_gets_only_a_border_with_reduced_motion() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.set_var("v1", 4), P.wait()], [], V1))
	var chip: BlockView.Part = screen.editor.program_area.variable_chip("v1")
	assert_bool(chip.flash_ring).is_false()
	assert_bool(_step(screen)).is_true()
	assert_bool(chip.flash_ring).is_true()
	assert_float(chip.flash).is_equal(0.0)
	await _real_ms(500)
	assert_bool(chip.flash_ring).is_true()
	assert_float(chip.flash).is_equal(0.0)
	await _real_ms(350)
	assert_bool(chip.flash_ring).is_false()
