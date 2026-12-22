extends GdUnitTestSuite
## 실행을 따라가는 표시의 고침 여섯(P8-L — BUG-0120 ~ 0125, R-δ1 코드 반박 검토가 찾은 것). 기대 = UI_UX_SPEC §6.2 · §6.3 · §5.2.
## **실물**: 퍼즐 화면 · 편집기 · PuzzleStage · StageSession · ExecutionController · 디버거. 누르기 · 휠 · 키 = 실제 GUI 경로(Viewport.push_input).
## **대역**: TestServices(FakeClock) · BoardFixtures 보드 · 프레임 = 퍼즐 리그의 결정적 진행 · 쉬기 시계(now_ms) — test_run_follow_aids.gd와 같은 꼴.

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

func _run_to_end(screen: CodingEditorScreen) -> void:
	screen.control_bar.run_button.pressed.emit()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	await _tree(6)


func _offset(screen: CodingEditorScreen) -> int:
	return screen.editor.program_area.get_scroll().scroll_vertical


## "▶ 여기" 띠가 지금 커서 자리(모델)의 바로 앞 블록과 뒤 블록 사이에 그려져 있는가 — 빈 글 = 맞음
func _bar_problem(screen: CodingEditorScreen) -> String:
	var ed: BlockEditor = screen.editor
	var cur: InsertCursor = ed.program_area.cursor
	if not cur.is_bar():
		return "the bar is not shown"
	var at: SlotAddress = ed.get_program().get_cursor()
	var y: float = cur.get_global_rect().get_center().y
	var line: Array[ProgramNode] = ed.get_program().get_main()
	if at.index < line.size() and y > ed.block_head(line[at.index].node_id).get_global_rect().position.y:
		return "the bar (y %s) is below the block it goes in front of (%s)" % [y, ed.block_head(line[at.index].node_id).get_global_rect()]
	if at.index > 0:
		var above: Rect2 = ed.block_view(line[at.index - 1].node_id).get_global_rect()
		if y < above.end.y - 1.0 or y > above.end.y + 14.0:
			return "the bar (y %s) is not right under the block it goes after (%s)" % [y, above]
	return ""


## 까닭 말풍선이 열리고 닫히면 아래 블록이 옮겨 간다 — 띠와 도구 띠도 함께. (전: 77 px 어긋난 자리를 가리켜 새 블록이 엉뚱한 데 들어가는 것처럼 보였다)
## @test-id BUG-0120
func test_the_insert_bar_follows_when_the_reason_opens_and_closes() -> void:
	# n1 if(n2){n3} · n4 if(n5){n6} · n7 move → 목표
	var screen: CodingEditorScreen = await _mount(P.main([P.if_(P.blocked(), [P.right()]), P.if_(P.goal(), [P.left()]), P.move(1), P.wait()]),
			PackedStringArray(["E→ G ."]))
	await _run_to_end(screen)
	var ed: BlockEditor = screen.editor
	for id: String in ["n1", "n4", "n1"]:
		await _click_block(screen, id)
		await _tree(6)
		assert_str(ed.condition_reason_id()).is_equal(id)
		assert_str(_bar_problem(screen)).override_failure_message("%s opened: %s" % [id, _bar_problem(screen)]).is_empty()
		var tools: Rect2 = (ed.selection_tool(&"remove").get_parent() as Control).get_global_rect()
		assert_bool(tools.intersects(ed.block_head(id).get_global_rect().grow(-1.0))).override_failure_message("%s: the tools cover the block" % id).is_false()
	await _d.key(KEY_ESCAPE)
	await _tree(8)
	assert_str(ed.condition_reason_id()).is_empty()
	assert_str(_bar_problem(screen)).override_failure_message("closed: " + _bar_problem(screen)).is_empty()


## 실행하는 동안 화면이 넘어갔어도 끝나면 "▶ 여기" 띠가 다시 보인다
## @test-id BUG-0121
func test_the_insert_bar_comes_back_after_a_scrolled_run() -> void:
	var line: Array = []
	for i: int in range(14):
		line.append(P.wait())
	line.append(P.move(1))
	var screen: CodingEditorScreen = await _mount(P.main(line), PackedStringArray(["E→ G"]))
	assert_str(_bar_problem(screen)).is_empty()
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(900):                                                # 실제처럼 틀마다 그리며 — 띠는 실행 도중의 넘김에서 숨는다
		_h.frame(FRAME_MS)
		await _tree(1)
		if H.END_STATES.has(_state()):
			break
	await _tree(6)
	assert_int(_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_int(_offset(screen)).override_failure_message("the run must scroll for this test").is_greater(100)
	assert_str(_bar_problem(screen)).override_failure_message(_bar_problem(screen)).is_empty()


## 까닭 말풍선을 열어 두고 아이가 넘기면 3초 동안 그 자리에 있는다(§6.2) — 판단이 새로 나올 때마다 되돌아가지 않는다. 쉬기가 끝나면 지금 도는 블록만 따라간다
## @test-id BUG-0122
func test_an_open_reason_does_not_pull_the_view_back() -> void:
	var body: Array = [P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.move(1)]
	var screen: CodingEditorScreen = await _mount(P.main([P.until(P.blocked(), body)]), PackedStringArray(["E→ . . . . . . # . G"]))
	var ed: BlockEditor = screen.editor
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(20):
		_h.frame(FRAME_MS)
		_clock_ms += FRAME_MS
		await _tree(1)
	await _click_block(screen, "n1")
	assert_str(ed.condition_reason_id()).is_equal("n1")
	_clock_ms += 4000                                                     # 여는 때의 3초는 지났다
	var pulled: Array[String] = []
	for f: int in range(240):
		if _ended():
			break
		if f % 30 == 0:                                                      # 1초마다 휠 한 칸 — 아이가 아래 블록을 보고 있다
			_wheel(_blank(ed.program_area), false)
			await _tree(2)
		var before: int = _offset(screen)
		_h.frame(FRAME_MS)
		_clock_ms += FRAME_MS
		await _tree(3)
		if _offset(screen) != before:
			pulled.append("%d: %d -> %d" % [f, before, _offset(screen)])
	assert_array(pulled).override_failure_message("the view moved by itself while the child was scrolling: %s" % [pulled]).is_empty()
	assert_str(ed.condition_reason_id()).is_equal("n1")
	_clock_ms += 4000                                                     # 손을 뗀 지 3초 — 까닭은 열린 채
	var lost: int = 0
	var seen: int = 0
	var resting_on: String = screen.get_highlighted_node()               # 자동 넘김은 다음 블록으로 넘어갈 때 다시 시작한다 — 그때까지의 블록은 세지 않는다(몇 프레임인지는 컴퓨터 빠르기에 달렸다)
	for f: int in range(200):
		if _ended():
			break
		_h.frame(FRAME_MS)
		_clock_ms += FRAME_MS
		await _tree(4)
		var glide: Tween = ed.program_area.get(&"_follow_tween")              # 넘기는 200 ms는 실제 시간이다 — 바쁜 컴퓨터에서 넘기는 도중을 재지 않게 끝나기를 기다린다
		while glide != null and glide.is_running():
			await get_tree().process_frame
		var now: Control = ed.block_head(screen.get_highlighted_node()) if not screen.get_highlighted_node().is_empty() else null
		if screen.get_highlighted_node() != resting_on:
			resting_on = ""
		if now != null and resting_on.is_empty():
			seen += 1
			lost += 0 if ed.program_area.get_scroll().get_global_rect().grow(1.0).encloses(Rect2(now.get_global_rect().position, Vector2(40.0, 64.0))) else 1
	assert_int(seen).is_greater(50)
	assert_int(lost).override_failure_message("the running block was off the screen in %d of %d frames" % [lost, seen]).is_equal(0)


## 고르지 않은 몸통 안의 고르지 않은 몸통도 40 %다(곱해져 16 %가 되지 않는다) — 바깥이 다시 골라지면 안쪽이 제 흐림을 되찾는다
## @test-id BUG-0123
func test_a_skipped_body_inside_a_skipped_body_is_not_faded_twice() -> void:
	# n1 repeat 4 { n2 if(n3 blocked){ n4 if(n5 goal){n6 left} · n7 right } · n8 move } — 벽 앞에서 안쪽 판단(아니요) → 돌고 나면 바깥이 "아니요"
	var screen: CodingEditorScreen = await _mount(P.main([P.repeat(4, [P.if_(P.blocked(), [P.if_(P.goal(), [P.left()]), P.right()]), P.move(1)])]),
			PackedStringArray(["E→ # .", ". . .", ". . .", "# . ."]))
	var both: int = 0
	var back: int = 0
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(3000):
		if _ended():
			break
		_h.frame(FRAME_MS)
		var outer: BlockView.RailList = screen.editor.block_view("n2").lists[0]
		var inner: BlockView.RailList = screen.editor.block_view("n4").lists[0]
		if outer.skipped and inner.skipped:
			both += 1
			assert_float(outer.modulate.a * inner.modulate.a).override_failure_message("faded twice: %s" % (outer.modulate.a * inner.modulate.a)).is_equal_approx(BlockView.SKIP_ALPHA, 0.001)
		elif inner.skipped and both > 0:
			back += 1
			assert_float(inner.modulate.a).is_equal_approx(BlockView.SKIP_ALPHA, 0.001)
			assert_float(outer.modulate.a).is_equal(1.0)
		if both > 0 and back > 0:
			break
	assert_int(both).override_failure_message("the case never happened").is_greater(0)
	assert_int(back).override_failure_message("the outer body never came back").is_greater(0)


## 한 단계로 끝까지 간 뒤 마지막 판단의 까닭은 열린 말풍선이다: 그 블록을 다시 · 다른 블록 · Esc로 닫힌다. 다시 누르면 또 열린다
## @test-id BUG-0124
func test_the_last_reason_of_a_stepped_run_can_be_closed() -> void:
	for how: String in ["same", "other", "escape"]:
		var screen: CodingEditorScreen = await _mount(P.main([P.wait(), P.until(P.blocked(), [P.move(1)])]), PackedStringArray(["E→ . G #"]))
		var ed: BlockEditor = screen.editor
		while _step(screen):
			pass
		_h.run_to_end()
		_h.frame(FRAME_MS)
		await _tree(4)
		assert_int(_state()).is_equal(ExecutionController.State.SUCCEEDED)
		assert_str(ed.step_badge_key()).is_equal("core.debug.sense.blocked.wall")
		match how:
			"same":
				await _click_block(screen, "n2")
			"other":
				await _click_block(screen, "n1")
			"escape":
				ed._select("n1")                                                  # (누르기로 고르면 도구 띠가 n2를 덮는다)
				ed._select("n2")
				await _tree(3)
				assert_str(ed.condition_reason_id()).is_equal("n2")
				ed.program_area.grab_focus()
				await _d.key(KEY_ESCAPE)
		await _tree(3)
		assert_str(ed.step_badge_key()).override_failure_message("%s: the bubble cannot be closed" % how).is_empty()
		assert_bool(ed.step_badge().visible).is_false()
		if how == "same":
			await _click_block(screen, "n2")
			assert_str(ed.condition_reason_id()).is_equal("n2")
			await _click_block(screen, "n2")
			assert_str(ed.step_badge_key()).is_empty()
		_h.dispose()
		_h = null


## 방금 넘겼어도(3초 안) 새로 시작하면 지금 도는 블록을 따라간다: 해 보기 · 일시정지 메뉴의 다시 실행(화면을 거치지 않고 컨트롤러를 부른다)
## @test-id BUG-0125
func test_a_new_run_follows_at_once_after_the_child_scrolled() -> void:
	var body: Array = [P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.wait()]
	for how: String in ["try", "restart"]:
		var screen: CodingEditorScreen = await _mount(P.main([P.call_fn("f1"), P.wait(), P.wait(), P.wait(), P.wait()], [P.define("f1", body)]))
		var ed: BlockEditor = screen.editor
		_wheel(_blank(ed.program_area), true)
		await _tree(2)
		assert_bool(ed.program_area.is_follow_resting()).is_true()
		if how == "try":
			ed.instant_requested.emit(ed.instant_program_for_node("n1"))
		else:
			assert_bool(ProgramValidator.has_errors(_h.session.prepare())).is_false()
			_h.controller().restart()
		var out: int = 0
		var total: int = 0
		for f: int in range(70):
			_h.frame(FRAME_MS)
			_clock_ms += FRAME_MS
			await _tree(3)
			if _ended() or screen.get_highlighted_node().is_empty():
				continue
			total += 1
			out += 0 if ed.program_area.get_scroll().get_global_rect().intersects(ed.block_head(screen.get_highlighted_node()).get_global_rect()) else 1
		assert_int(total).is_greater(30)
		assert_int(out).override_failure_message("%s: the running block was off the screen in %d of %d frames" % [how, out, total]).is_equal(0)
		_h.dispose()
		_h = null
