extends GdUnitTestSuite
## 어디가 문제였나 — 실패한 블록(P8-L BUG-0116 — UI_UX_SPEC §6.8-2 · CODING_ENGINE §10.3 "블록 표시" 열)과 경고가 난 블록(BUG-0118 — §6.9 표 "블록" 열).
## 아이가 글을 읽지 않아도 **어느 블록 때문인지** 안다: 눈에 띄는 블록은 언제나 하나이고, 그것이 엔진이 말한 원인 블록이며, 보이는 칸 안에 있다.
## 기대 블록은 시험이 손으로 적는다(엔진 값과도 견준다).
## **실물**: 퍼즐 화면 · 편집기 · PuzzleStage · StageSession · ExecutionController · 디버거 · BoardSimulation. **대역**: TestServices(FakeClock) · BoardFixtures 보드 ·
## 프레임 = 퍼즐 리그의 결정적 진행(puzzle_rig_harness.gd). 누르기 = 실제 GUI 경로(Viewport.push_input).

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const P := preload("res://tests/support/program_builder.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_left", "turn_right", "jump", "wait", "interact", "repeat_times", "repeat_until", "repeat_forever",
		"if", "if_else", "sense_blocked", "sense_goal", "logic_not", "compare_less", "op_add", "op_multiply",
		"variable_set", "variable_change", "value_number", "value_variable", "function_define", "function_call"], "max_variables": 2, "max_functions": 2}
const FRAME_MS: int = 33
const COMPACT := Vector2(1280.0, 720.0)
const V1: Array = [{"variable_id": "v1", "label_key": "core.var.preset_a", "initial": 0}]
const PLAIN: Array = ["E→ . . . G"]

var _h: H = null
var _d: D = null
var _old_scale: float = 1.0


func before_test() -> void:
	_old_scale = get_tree().root.content_scale_factor
	get_tree().root.content_scale_factor = 1.5            # 논리 1280×720 = Compact


func after_test() -> void:
	_close()
	_d = null
	get_tree().root.content_scale_factor = _old_scale


func _close() -> void:
	if _h == null:
		return
	var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
	_h.dispose()
	_h = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _mount(program: Dictionary, rows: Array = PLAIN, extra: Dictionary = {}, options: ThemeOptions = null, locale: String = "ko") -> CodingEditorScreen:
	_close()
	var holder: Control = auto_free(Control.new())
	holder.size = COMPACT
	holder.theme = ThemeFactory.build(options)
	add_child(holder)
	_h = H.new(holder)
	if locale == "xx":
		_h.services.localization.register_pseudo_locale()
	_h.services.localization.set_locale(locale)
	var ex: Dictionary = extra.duplicate()
	ex["palette"] = PALETTE
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(rows), [{"type": "reach"}], ex)
	assert_object(st).is_not_null()
	assert_object(_h.session_for(st, program)).is_not_null()
	var screen: CodingEditorScreen = _h.mount_screen()
	screen.editor.set_reduce_motion(true)
	_d = D.new()
	_d.suite = self
	assert_bool(ProgramValidator.has_errors(_h.session.prepare())).override_failure_message("the test program must be valid").is_false()
	await _tree(3)
	return screen


func _tree(n: int = 2) -> void:
	for i: int in range(n):
		await get_tree().process_frame


func _real_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame


## 실행 단추 → 결과 확정(ENDING — 실패가 뜨는 바로 그때)까지
func _run_to_result(screen: CodingEditorScreen) -> void:
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(20000):
		if _h.controller().get_state() == ExecutionController.State.ENDING or H.END_STATES.has(_h.controller().get_state()):
			return
		_h.frame(FRAME_MS)


func _finish() -> void:
	_h.run_to_end()
	_h.frame(FRAME_MS)
	await _tree(4)


## 그 표시가 **보이는** 블록들. 표시 = 머리의 테두리(fail_mark) + 배지 노드(이름 Mark_fail · Mark_warn)
func _marked(screen: CodingEditorScreen, kind: String) -> Array[String]:
	var out: Array[String] = []
	for id: Variant in screen.editor._ctx.views.keys():
		var head: BlockView.Part = (screen.editor._ctx.views[id] as BlockView).head
		var badge: Control = head.get_node_or_null(NodePath("Mark_" + kind)) as Control
		if badge != null and badge.is_visible_in_tree() and (kind == "warn" or head.get(&"fail_mark") == true):
			out.append(String(id))
	out.sort()
	return out


## 새로 생긴 값은 이름으로 읽는다 — 고치기 전 코드에서도 이 파일이 돌아 "표시가 없다"로 떨어지게
func _num(o: Object, what: StringName) -> float:
	var v: Variant = o.get(what)
	return float(v) if typeof(v) == TYPE_FLOAT else 0.0


func _note(screen: CodingEditorScreen) -> String:
	return String(screen.editor.call(&"failure_note_key")) if screen.editor.has_method(&"failure_note_key") else ""


func _lit(screen: CodingEditorScreen) -> Array[String]:
	var out: Array[String] = []
	for id: Variant in screen.editor._ctx.views.keys():
		if (screen.editor._ctx.views[id] as BlockView).head.highlight:
			out.append(String(id))
	return out


func _view_rect(screen: CodingEditorScreen) -> Rect2:
	return screen.editor.program_area.get_scroll().get_global_rect()


# ------------------------------------------------------------------------------------------------ BUG-0116 실패한 블록

## 실패 종류마다 [이름, 실패 코드, 원인 블록, 말풍선 키, 프로그램, 보드, 보드 덧붙임]. 원인 블록 = CODING_ENGINE §10.3 "블록 표시" 열을 손으로 옮긴 것
func _failures() -> Array:
	var far: Array = [P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.move(1), P.wait(), P.wait(), P.wait(), P.wait()]
	return [
		["그 명령 블록(구멍)", "fell_void", "n2", "", P.main([P.wait(), P.move(2), P.left()]), ["E→ . _ . G"], {}],
		["그 명령 블록(물)", "fell_water", "n1", "", P.main([P.move(1), P.wait()]), ["E→ ~ . G"], {}],
		["화면 밖의 블록", "fell_void", "n10", "", P.main(far), ["E→ _ . G"], {}],
		["반복 안의 블록", "fell_void", "n4", "", P.main([P.wait(), P.repeat(3, [P.wait(), P.move(1)]), P.left()]), ["E→ . _ . G"], {}],
		["함수 안의 블록", "fell_void", "n8", "", P.main([P.wait(), P.call_fn("f1"), P.wait(), P.wait(), P.wait()], [P.define("f1", [P.wait(), P.move(2)])]), ["E→ . _ . G"], {}],
		["연료", "out_of_fuel", "n2", "", P.main([P.wait(), P.move(1)]), PLAIN, {"resources": {"fuel": 0}, "resource_rules": {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}}}],
		["마지막 블록", "goals_not_met", "n2", "core.editor.fail.ended", P.main([P.move(1), P.left()]), PLAIN, {}],
		["마지막이 반복", "goals_not_met", "n1", "core.editor.fail.ended", P.main([P.repeat(2, [P.move(1)])]), PLAIN, {}],
		["끝없는 되풀이 = 그 반복", "endless_loop", "n2", "", P.main([P.wait(), P.until(P.goal(), [P.left(), P.right()])]), PLAIN, {}],
		["단계 한도 = 가장 안쪽 반복", "step_limit", "n2", "", P.main([P.repeat(9, [P.repeat(9, [P.left()])])]), PLAIN, {"execution_limits": {"max_steps": 12}}],
		["명령 한도 = 가장 안쪽 반복", "command_limit", "n2", "", P.main([P.repeat(9, [P.repeat(9, [P.left()])])]), PLAIN, {"execution_limits": {"max_commands": 5}}],
		["값 = 그 계산 알약", "value_out_of_range", "", "core.editor.fail.value", P.main([P.set_var("v1", 9), P.repeat(9, [P.set_var("v1", P.mul(P.var_("v1"), P.num(9)))])], [], V1), PLAIN, {}],
	]


## 모든 종료 실패에서: 원인 블록 하나만 표시되고, 실행 중 강조는 꺼지고, 그 블록이 보이는 칸 안에 있다 — 실패가 뜨는 바로 그때(결과 연출이 끝나기 전)
## @test-id BUG-0116
func test_every_failure_marks_the_block_that_caused_it() -> void:
	for f: Array in _failures():
		var screen: CodingEditorScreen = await _mount(f[4], f[5], f[6])
		_run_to_result(screen)
		var what: String = "%s (%s)" % [f[0], f[1]]
		var report: RunReport = _h.controller().get_last_report()
		assert_str(String(report.failure.code) if report != null and report.failure != null else "none").override_failure_message(what).is_equal(String(f[1]))
		var want: String = String(f[2]) if not String(f[2]).is_empty() else report.failure.node_id
		assert_str(report.failure.node_id).override_failure_message("%s: engine names %s" % [what, report.failure.node_id]).is_equal(want)
		assert_array(_marked(screen, "fail")).override_failure_message("%s: marked blocks %s, cause %s" % [what, _marked(screen, "fail"), want]).is_equal([want])
		assert_array(_lit(screen)).override_failure_message("%s: the running highlight still competes with the mark" % what).is_empty()
		assert_str(_note(screen)).override_failure_message(what).is_equal(String(f[3]))
		await _tree(5)
		var head: Rect2 = screen.editor.block_head(want).get_global_rect()
		var seen: Rect2 = _view_rect(screen)
		assert_bool(head.position.y >= seen.position.y and head.end.y <= seen.end.y and head.position.x >= seen.position.x - 1.0 and head.position.x < seen.end.x - 60.0) \
				.override_failure_message("%s: the marked block %s is not in view %s" % [what, head, seen]).is_true()
		await _finish()                                                      # 연출이 끝난 뒤에도 그대로 — 늦은 강조가 데려가지 않는다
		assert_array(_marked(screen, "fail")).override_failure_message(what).is_equal([want])
		assert_array(_lit(screen)).override_failure_message(what).is_empty()
		assert_bool(seen.intersects(screen.editor.block_head(want).get_global_rect())).override_failure_message("%s: scrolled away after the end" % what).is_true()


## 다음 실행 · 한 단계 · 처음 자리로에서 사라진다(그 밖에는 남는다)
func test_the_mark_stays_until_the_next_run_or_reset() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.move(1), P.left()]))
	for how: String in ["run", "step", "reset"]:
		_run_to_result(screen)
		await _finish()
		assert_array(_marked(screen, "fail")).is_equal(["n2"])
		assert_str(_note(screen)).is_equal("core.editor.fail.ended")
		await _real_ms(120)
		assert_array(_marked(screen, "fail")).is_equal(["n2"])
		match how:
			"run":
				screen.control_bar.run_button.pressed.emit()
			"step":
				screen.control_bar.step_pressed.emit()
			"reset":
				screen.control_bar.reset_pressed.emit()
		assert_array(_marked(screen, "fail")).override_failure_message(how).is_empty()
		assert_str(_note(screen)).override_failure_message(how).is_empty()
		screen.control_bar.reset_pressed.emit()
		await _tree(3)


## 끝난 뒤 고치기(CODING_ENGINE §3.5): 다른 블록을 고치면 남고, 그 블록을 고치거나 빼거나 옮기면 그 표시만 사라진다. 되돌리면 같은 블록이니 다시 보인다
func test_editing_the_marked_block_takes_the_mark_away() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.move(1), P.right(), P.move(2), P.wait()]), ["E→ # . . G", "_ . . . ."])   # n1 벽에 콩 → n3 구멍
	_run_to_result(screen)
	await _finish()
	var ed: BlockEditor = screen.editor
	var pm: ProgramModel = ed.get_program()
	assert_array(_marked(screen, "fail")).is_equal(["n3"])
	assert_array(_marked(screen, "warn")).is_equal(["n1"])
	assert_bool(pm.apply(EditOp.remove_node("n4")).ok).is_true()              # 다른 블록을 뺌
	await _tree(3)
	assert_array(_marked(screen, "fail")).is_equal(["n3"])
	assert_array(_marked(screen, "warn")).is_equal(["n1"])
	assert_bool(pm.apply(EditOp.duplicate_node("n2")).ok).is_true()           # 바로 앞에 블록이 늘었다
	await _tree(3)
	assert_array(_marked(screen, "fail")).is_equal(["n3"])
	assert_bool(pm.apply(EditOp.set_param("n3", &"steps", 1)).ok).is_true()    # 그 블록을 고침
	await _tree(3)
	assert_array(_marked(screen, "fail")).override_failure_message("the child has fixed this block").is_empty()
	assert_array(_marked(screen, "warn")).is_equal(["n1"])
	assert_bool(pm.undo()).is_true()
	await _tree(3)
	assert_array(_marked(screen, "fail")).is_equal(["n3"])
	var first := SlotAddress.new()
	first.parent_id = ""
	first.slot = &"main"
	first.index = 0
	assert_bool(pm.apply(EditOp.move_node("n3", first)).ok).is_true()          # 옮김
	await _tree(3)
	assert_array(_marked(screen, "fail")).is_empty()
	assert_bool(pm.undo()).is_true()
	assert_bool(pm.apply(EditOp.remove_node("n3")).ok).is_true()               # 뺌
	await _tree(3)
	assert_array(_marked(screen, "fail")).is_empty()
	assert_bool(pm.apply(EditOp.remove_node("n1")).ok).is_true()
	await _tree(3)
	assert_array(_marked(screen, "warn")).is_empty()


## 표시가 없어야 하는 끝: 튜토리얼이 실패를 숨기는 실행(Q-P4-16) · 성공 · 멈춤 · 해 보기한 팔레트 블록(프로그램에 없는 블록 — 나중에 같은 번호를 받는 새 블록에도 안 붙는다)
func test_no_mark_when_there_is_nothing_to_point_at() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.move(1), P.left()]))
	var steps: Array[Dictionary] = [{"step_id": "t1", "text_key": "core.editor.coach.next", "highlight": {}, "advance_on": "run_finished"}]
	assert_bool(screen.tutorial.start(steps, screen.coach, screen.coach_target, Callable())).is_true()
	assert_bool(screen.tutorial.suppresses_failure()).is_true()
	_run_to_result(screen)
	assert_array(_marked(screen, "fail")).override_failure_message("the tutorial hides this failure").is_empty()
	assert_str(_note(screen)).is_empty()
	await _finish()
	assert_array(_marked(screen, "fail")).is_empty()
	_run_to_result(screen)                                                    # 튜토리얼이 끝난 뒤의 같은 실패(대조)
	assert_array(_marked(screen, "fail")).is_equal(["n2"])
	screen = await _mount(P.main([P.move(4)]))
	_run_to_result(screen)
	await _finish()
	assert_array(_marked(screen, "fail")).is_empty()
	screen = await _mount(P.main([P.wait()]), ["E→ _ . G"])
	var ed: BlockEditor = screen.editor
	var item: PaletteItem = null
	for it: PaletteItem in ed._items:
		if it.block_id == &"move_forward":
			item = it
	var tried: ProgramModel = ed.instant_program_for_item(item)
	ed.instant_requested.emit(tried)
	for f: int in range(400):
		_h.frame(FRAME_MS)
	await _tree(2)
	assert_str(String(_h.controller().get_last_report().failure.code)).is_equal("fell_void")
	assert_array(_marked(screen, "fail")).is_empty()
	assert_str(ed._tap_add(item, ed.palette_tile(&"move_forward"))).is_equal(tried.get_main()[0].node_id)
	await _tree(3)
	assert_array(_marked(screen, "fail")).override_failure_message("a new block must not inherit the mark of the block that was only tried").is_empty()


## 움직임(§6.8-2 · §7.7): 흔들기 = 3회 × 6 px, 300 ms · 칸과 누르는 자리는 그대로 · 끝나면 제자리. 움직임 줄이기 = 흔들지 않고 테두리(깜빡 두 번 뒤 그대로)
func test_the_shake_moves_only_the_picture() -> void:
	var screen: CodingEditorScreen = await _mount(P.main([P.wait(), P.move(2), P.left()]), ["E→ . _ . G"])
	for reduce: bool in [false, true]:
		screen.editor.set_reduce_motion(reduce)
		_run_to_result(screen)
		var head: BlockView.Part = screen.editor.block_head("n2") as BlockView.Part
		await get_tree().process_frame                                        # 숫자 칩이 "2/2"로 바뀐 폭이 정해진 뒤부터
		var at: Rect2 = Rect2(head.position, head.size)
		var far: float = 0.0
		var turns: int = 0
		var side: float = 0.0
		var faint: float = 1.0
		var t0: int = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 450:
			await get_tree().process_frame
			far = maxf(far, absf(_num(head, &"shift")))
			faint = minf(faint, _num(head, &"fail_ring"))
			if absf(_num(head, &"shift")) > 1.0 and signf(_num(head, &"shift")) != side:
				side = signf(_num(head, &"shift"))
				turns += 1
			assert_bool(Rect2(head.position, head.size) == at).override_failure_message("the block itself moved").is_true()
		if reduce:
			assert_float(far).is_equal(0.0)
			assert_float(faint).override_failure_message("reduced motion: the outline blinks instead").is_less(0.6)
		else:
			assert_float(far).is_between(3.0, UiTokens.SHAKE_PX)
			assert_int(turns).override_failure_message("three times left and right").is_greater_equal(4)
			assert_float(faint).is_equal(1.0)
		assert_float(_num(head, &"shift")).is_equal(0.0)
		assert_float(_num(head, &"fail_ring")).is_equal(1.0)
		assert_bool(head.get(&"fail_mark") == true).is_true()
		await _finish()
		screen.control_bar.reset_pressed.emit()
		await _tree(2)


## 빛(한도 · 끝없는 되풀이): 두 번 밝아졌다 꺼진다 — 1초 3번 넘지 않음(UX-R19). 움직임 줄이기면 빛 없이 테두리만
func test_the_loop_glows_twice() -> void:
	for reduce: bool in [false, true]:
		var screen: CodingEditorScreen = await _mount(P.main([P.until(P.goal(), [P.left(), P.right()])]))
		screen.editor.set_reduce_motion(reduce)
		_run_to_result(screen)
		var head: BlockView.Part = screen.editor.block_head("n1") as BlockView.Part
		var peaks: int = 0
		var up: bool = false
		var t0: int = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 1500:
			await get_tree().process_frame
			if _num(head, &"fail_glow") > 0.8 and not up:
				up = true
				peaks += 1
			elif _num(head, &"fail_glow") < 0.2:
				up = false
		assert_int(peaks).is_equal(0 if reduce else 2)
		assert_float(_num(head, &"fail_glow")).is_equal(0.0)
		assert_bool(head.get(&"fail_mark") == true).is_true()


## 배지 · 말풍선은 아무것도 가리지 않는다: 아이콘 · 글 · 숫자 칩 · 조건 칸(배지), 다른 블록의 머리 · 시작 · 끝(말풍선). 말풍선은 프로그램 영역 안.
## ko · en · 긴 말 · 큰 글자 · 고대비
func test_marks_cover_nothing_and_fit() -> void:
	var large := ThemeOptions.new()
	large.text_scale = UiTokens.TEXT_LARGE_SCALE
	var hc := ThemeOptions.new()
	hc.high_contrast = true
	var ended: Dictionary = P.main([P.move(1), P.repeat(2, [P.wait(), P.if_(P.blocked(), [P.left()])])])
	var value: Dictionary = P.main([P.set_var("v1", 9), P.repeat(9, [P.set_var("v1", P.mul(P.var_("v1"), P.num(9)))])], [], V1)
	for c: Array in [[ended, "ko", null], [ended, "en", large], [ended, "xx", null], [ended, "ko", hc], [value, "ko", null], [value, "en", large]]:
		var what: String = "%s %s" % [c[1], c[2]]
		var screen: CodingEditorScreen = await _mount(c[0], PLAIN, {}, c[2] as ThemeOptions, c[1])
		_run_to_result(screen)
		await _finish()
		var ed: BlockEditor = screen.editor
		var id: String = _marked(screen, "fail")[0]
		var head: BlockView.Part = ed.block_head(id) as BlockView.Part
		var badge: Control = head.get_node(^"Mark_fail") as Control
		var c0: Vector2 = badge.get_global_rect().get_center()
		var r: float = badge.size.x * 0.5
		var words: Array[Node] = head.find_children("*", "Label", true, false) + head.find_children("*", "TextureRect", true, false)
		assert_int(words.size()).is_greater(0)
		for w: Node in words:
			var box: Rect2 = (w as Control).get_global_rect()
			assert_float(c0.distance_to(c0.clamp(box.position, box.end))).override_failure_message("%s: the badge covers %s" % [what, w]).is_greater_equal(r - 1.0)
		var note: Rect2 = ed.step_badge().get_global_rect()
		assert_bool(ed.step_badge().is_visible_in_tree()).override_failure_message(what).is_true()
		assert_bool(_view_rect(screen).grow(1.0).encloses(note)).override_failure_message("%s: note %s outside %s" % [what, note, _view_rect(screen)]).is_true()
		for other: Variant in ed._ctx.views.keys():
			assert_bool(note.grow(-1.0).intersects(ed.block_head(String(other)).get_global_rect())).override_failure_message("%s: the note covers %s" % [what, other]).is_false()
		assert_bool(note.grow(-1.0).intersects(ed.program_area.end_tile.get_global_rect())).override_failure_message(what).is_false()


# ------------------------------------------------------------------------------------------------ BUG-0118 경고가 난 블록

## 부딪힌 블록에 노란 "!"가 **그때** 붙어 끝난 뒤에도 남고, 「⚠ 살펴볼 것」을 누르면 그 블록과 칸이 차례로 반짝이며 보이는 곳으로 온다. 새 실행에서 사라진다
## @test-id BUG-0118
func test_a_warned_block_keeps_a_small_yellow_mark() -> void:
	# n1 벽에 콩 · n2 n3 기다리기 · n4 빈손 · … · 목표 미달
	var body: Array = [P.move(1), P.wait(), P.wait(), P.interact(), P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.wait(), P.left()]
	var screen: CodingEditorScreen = await _mount(P.main(body), ["E→ # . G"])
	screen.control_bar.run_button.pressed.emit()
	var seen_at: String = ""
	for f: int in range(4000):
		if _h.controller().get_state() == ExecutionController.State.ENDING:
			break
		_h.frame(FRAME_MS)
		if seen_at.is_empty() and not _marked(screen, "warn").is_empty():
			seen_at = screen.get_highlighted_node()
	assert_str(seen_at).override_failure_message("the mark must come while Boko bumps, not at the end").is_equal("n1")
	await _finish()
	assert_array(_marked(screen, "warn")).is_equal(["n1", "n4"])
	assert_array(_marked(screen, "fail")).is_equal(["n11"])
	assert_int(screen.control_bar.get_warning_count()).is_equal(2)
	var ed: BlockEditor = screen.editor
	for id: String in ["n1", "n4", "n1"]:
		ed.program_area.get_scroll().scroll_vertical = 100000
		await _tree(2)
		screen.control_bar.warnings_pressed.emit()
		await _tree(4)
		var head: BlockView.Part = ed.block_head(id) as BlockView.Part
		assert_float(_num(head, &"warn_ring")).override_failure_message("%s does not flash" % id).is_greater(0.0)
		assert_bool(_view_rect(screen).encloses(head.get_global_rect())).override_failure_message("%s is out of view" % id).is_true()
		var overlay: BoardOverlay = screen.board_frame.get_overlay()
		assert_bool(overlay.warning_bubble.visible).is_true()
		assert_bool(overlay.failure_panel.visible).override_failure_message("the failure panel covers the warning bubble").is_false()
	assert_array(screen.board_frame.get_overlay().marks.get_warning_cells()).override_failure_message("the bumped cell flashes with the block").is_equal([Vector2i(1, 0)])
	await _real_ms(1400)
	assert_float(_num(ed.block_head("n1") as BlockView.Part, &"warn_ring")).is_equal(0.0)
	assert_array(_marked(screen, "warn")).is_equal(["n1", "n4"])
	screen.control_bar.run_button.pressed.emit()
	assert_array(_marked(screen, "warn")).is_empty()


## 한 블록이 부딪히고 떨어지기까지 했으면 실패가 위(노란 것은 숨는다) · 두 배지는 모양 · 크기 · 색이 모두 다르다
func test_failure_wins_over_a_warning_on_the_same_block() -> void:
	# 오른쪽으로 돌아(남쪽) 벽에 콩 → 왼쪽으로 돌고 → 같은 앞으로 가기에서 구멍
	var screen: CodingEditorScreen = await _mount(P.main([P.repeat(3, [P.move(1), P.left()])]), ["E→ # . G"], {"heights": ["0000"]})
	_run_to_result(screen)
	await _finish()
	assert_str(String(_h.controller().get_last_report().failure.code)).is_equal("fell_void")
	assert_array(_marked(screen, "fail")).is_equal(["n2"])
	assert_array(_marked(screen, "warn")).override_failure_message("two marks on one block").is_empty()
	var head: Control = screen.editor.block_head("n2")
	assert_float((head.get_node(^"Mark_fail") as Control).size.x).is_greater((head.get_node(^"Mark_warn") as Control).size.x + 6.0)
