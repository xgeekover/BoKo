extends GdUnitTestSuite
## 퍼즐 화면 실행 시각화(P3-J 단계 6 — 계획 ID 없음, Queen D-065 이번 범위 · R-β B2·B3·B8·B10·B20·B22 · R-α A2·A4·A5 · R-β R08·R09·R15b·R21 판별력).
## ① 강조 = VM 현재 문장(REQ-EXEC-014 수용 기준의 화면 몫) + 명령 없는 단계도 최소 250 ms ÷ 배속(§6.2 — 표시 전용) ② 레일 번호(§6.3 — 설정이 끄면
## 채운 점) ③ 변수 띠 = 실행 중·끝난 뒤 지금 값(C6-6 — REQ-BLOCK-020) ④ 단위 진행 "k/n"·반복 꼬리 "i/n"·"i번째"·고른 분기 ✔/✘(§6.3)
## ⑤ 한 단계 꼬리표가 다른 블록 머리·시작·제목을 가리지 않음(B3) ⑥ IDLE = 지난 실행 표시 없음(A2 — 세 길) ⑦ 해 보기 시작 = 표시 초기화(A4)
## ⑧ 해 보기 실패는 연속 실패에 세지 않음 · 진짜 실패 2회 = 힌트 빛남(A5·R21) ⑨ 소개 중 BoardFrame 매 프레임(B22).
## **실물**: 화면(CodingEditorScreen)·편집기·오버레이·BoardFrame·PuzzleStage(실제 보코 리그)·StageSession·ExecutionController·디버거·BoardSimulation.
## **대역**: TestServices(FakeClock·MemoryLogSink)·견본 모듈 engine_lab·BoardFixtures 보드 — 프레임은 퍼즐 리그(puzzle_rig_harness.gd)의 결정적 진행
## (시계·트윈·tick·화면 표시 시계가 같은 ms만큼).

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const S := preload("res://tests/integration/coding/puzzle_screen_support.gd")
const P := preload("res://tests/support/program_builder.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_left", "turn_right", "jump", "wait", "repeat_times", "repeat_until",
		"repeat_forever", "if", "if_else", "sense_blocked", "sense_goal", "variable_set", "variable_change", "value_number", "value_variable",
		"function_define", "function_call"],
		"max_variables": 2}
const FRAME_MS: int = 33

var _h: H = null


## 성능 표본기 대역(CR-M1 — 계측 호출만 센다): 구간 이름 → 부른 수, 프레임마다 실행 기록 수
class RecSampler:
	extends PerfSampler
	var segs: Dictionary = {}
	var steps: Array[int] = []

	func _init() -> void:
		super(FakePerfSource.new())

	func add_script_usec(segment: StringName, _usec: int) -> void:
		segs[segment] = int(segs.get(segment, 0)) + 1

	func set_vm_steps_this_frame(n: int) -> void:
		steps.append(n)


func after_test() -> void:
	if _h != null:
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).override_failure_message(str(errs)).is_empty()


func _mount(rows: PackedStringArray, program: Dictionary, goals: Array = [{"type": "reach"}], extra: Dictionary = {}) -> CodingEditorScreen:
	_h = H.new(self)
	var ex: Dictionary = extra.duplicate(true)
	ex["palette"] = PALETTE
	var st: StageDefinition = BoardFixtures.stage(rows, goals, ex)
	assert_object(st).is_not_null()
	assert_object(_h.session_for(st, program)).is_not_null()
	return _h.mount_screen()


## 실행 버튼(화면 길 — prepare → run). speed = 제어 바 배속(화면 강조 최소 시간도 이 값)
func _run(screen: CodingEditorScreen, speed: float = 1.0) -> void:
	screen.control_bar.set_speed(speed)
	_h.controller().set_speed(speed)
	screen.control_bar.run_button.pressed.emit()


func _ended() -> bool:
	return [ExecutionController.State.SUCCEEDED, ExecutionController.State.FAILED, ExecutionController.State.STOPPED,
			ExecutionController.State.EXPLORED].has(_h.controller().get_state())


# ① REQ-EXEC-014 화면 몫(R-β B10 · R08) + §6.2 최소 표시(B8): 강조된 블록은 언제나 VM이 들어간 문장 중 하나(순서대로)이고, 명령을 표현하는 동안
#    최소 시간이 지나면 강조 == VM 현재 문장(디버거 StepInfo.statement_id). 명령 없는 판단(if 머리)도 250 ms(1배속) 이상 보인다
func test_highlight_follows_vm_statement_and_holds_decisions() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . . # G"]),
			P.main([P.move(1), P.if_(P.blocked(), [P.right()]), P.move(1), P.if_(P.blocked(), [P.jump()])]))
	var vm_seq: Array[String] = []
	var c: ExecutionController = _h.controller()
	c.node_entered.connect(func(id: String, g: int) -> void:
		if g == c.get_generation():
			vm_seq.append(id))
	_run(screen, 1.0)
	var shown: Array[String] = []                 # 프레임마다 강조
	var held_ms: Dictionary = {}                  # node_id → 강조된 표시 시간 합
	var since_enter: Dictionary = {}
	var matched: int = 0
	for f: int in range(400):
		if _ended():
			break
		_h.frame(FRAME_MS)
		var hl: String = screen.get_highlighted_node()
		shown.append(hl)
		held_ms[hl] = int(held_ms.get(hl, 0)) + FRAME_MS
		# 편집기 그림이 같은 블록 하나만(머리 테두리·레일 별)
		for id: String in ["n1", "n2", "n4", "n5"]:
			var v: BlockView = screen.editor.block_view(id)
			assert_bool(v.head.highlight).override_failure_message("frame %d: head %s highlight vs shown %s" % [f, id, hl]).is_equal(id == hl)
		var cur: String = _h.session.get_debugger().get_step_info().statement_id
		if c.get_state() == ExecutionController.State.WAITING_PRESENTATION:
			since_enter[cur] = int(since_enter.get(cur, 0)) + FRAME_MS
			if int(since_enter[cur]) > int(CodingEditorScreen.HIGHLIGHT_MIN_MS) + FRAME_MS:
				assert_str(hl).override_failure_message("frame %d: highlight %s but VM is presenting %s (shown %s)" % [f, hl, cur, str(shown)]) \
						.is_equal(cur)
				matched += 1
	assert_bool(_ended()).is_true()
	assert_int(matched).override_failure_message("never compared highlight with the presenting statement").is_greater(10)
	# 강조 순서 ⊆ VM 순서(없는 블록을 강조하지 않음, 순서 그대로)
	var k: int = 0
	for hl: String in shown:
		if hl.is_empty() or (k > 0 and vm_seq[k - 1] == hl):
			continue
		while k < vm_seq.size() and vm_seq[k] != hl:
			k += 1
		assert_int(k).override_failure_message("highlight %s not in VM order %s (shown %s)" % [hl, str(vm_seq), str(shown)]).is_less(vm_seq.size())
		k += 1
	# 명령 없는 판단 머리(n2 — if, 같은 프레임에 다음 명령으로 넘어감)도 최소 250 ms 보였다(움직임 없이 지나가지 않게)
	assert_int(int(held_ms.get("n2", 0))).override_failure_message("if head shown only %d ms (%s)" % [int(held_ms.get("n2", 0)), str(shown)]) \
			.is_greater_equal(int(CodingEditorScreen.HIGHLIGHT_MIN_MS) - FRAME_MS)
	# 레일 별(§6.2 ③)은 강조와 같은 블록
	var marks: Array[Dictionary] = screen.editor.program_area.main_list.dot_marks()
	for m: Dictionary in marks:
		assert_bool(StringName(m["kind"]) == &"current").is_equal(String(m["node_id"]) == screen.get_highlighted_node())


# ② 레일 실행 번호(§6.3 — R-β R09·B20): 끝난 뒤 실행한 블록마다 마지막 번호 + 두 번 이상이면 "×n". 설정 gameplay.show_step_numbers가 끄면 숫자 대신 채운 점
func test_rail_numbers_and_show_step_numbers_setting() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . . . G"]), P.main([P.repeat(2, [P.move(1)]), P.move(2)]))
	_run(screen, 3.0)
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	var counts: Dictionary = _h.session.get_debugger().get_block_run_counts()
	var by_id: Dictionary = {}
	for m: Dictionary in screen.editor.program_area.main_list.dot_marks():
		by_id[String(m["node_id"])] = m
	var inner: BlockView.RailList = screen.editor.block_view("n1").lists[0]
	for m: Dictionary in inner.dot_marks():
		by_id[String(m["node_id"])] = m
	var last: String = screen.get_highlighted_node()                                  # 끝난 뒤에도 마지막 블록 = 별(번호 대신)
	assert_str(last).is_equal("n3")
	for id: String in ["n1", "n2", "n3"]:
		var m: Dictionary = by_id[id]
		if id == last:
			assert_str(String(m["kind"])).is_equal("current")
			continue
		assert_str(String(m["kind"])).override_failure_message("%s %s" % [id, str(m)]).is_equal("done")
		assert_str(String(m["number"])).override_failure_message("%s %s" % [id, str(m)]) \
				.is_equal(str(int((counts[id] as Dictionary)["last_visible_index"])))
	assert_str(String((by_id["n2"] as Dictionary)["badge"])).is_equal("×2")
	_h.services.settings.set_value(&"gameplay", &"show_step_numbers", false)
	screen.editor.bind_services(_h.services)
	for m: Dictionary in screen.editor.program_area.main_list.dot_marks() + inner.dot_marks():
		assert_str(String(m["number"])).is_empty()
		assert_bool(String(m["kind"]) == "done" or String(m["node_id"]) == last).is_true()


# ③ C6-6 변수 띠(REQ-BLOCK-020 · R-β B2): 자동 실행 중에도 지금 값, 끝난 뒤에도 남고, 처음 자리로(IDLE) = 처음 값
func test_variable_band_shows_values_while_running_and_after() -> void:
	var prog: Dictionary = P.main([P.set_var("v1", 1), P.repeat(3, [P.change_var("v1", 2), P.move(1)])], [],
			[{"variable_id": "v1", "label": "칸", "initial": 0}])
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . . . G"]), prog)
	var band := func() -> String: return String(screen.editor.program_area.variable_value_texts().get("v1", ""))
	assert_str(band.call()).is_equal("= 0")
	_run(screen, 1.0)
	var seen: Array[String] = []
	for f: int in range(600):
		if _ended():
			break
		_h.frame(FRAME_MS)
		if _h.controller().get_state() == ExecutionController.State.WAITING_PRESENTATION and not seen.has(band.call()):
			seen.append(band.call())
	assert_bool(_ended()).is_true()
	assert_array(seen).override_failure_message("values while running: %s" % str(seen)).contains(["= 3", "= 5"])
	_h.frame(FRAME_MS)
	assert_str(band.call()).is_equal("= 7")                                         # 끝난 뒤에도 남는다
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_str(band.call()).is_equal("= 0")                                         # IDLE = 처음 값


# ④ §6.3 단위 진행·반복 꼬리·고른 분기(B8): move(2)(n5) 칩 "1/2"→"2/2", repeat_times 꼬리 "1/3"…"3/3"(끝난 뒤 남음), if 머리 ✔/✘,
#    repeat_until 꼬리 "n번째" — 처음 자리로 = 모두 처음 모습
func test_unit_loop_and_branch_progress() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray([". . . . . . . .", "E→ . . . . . . G"]),
			P.main([P.repeat(3, [P.if_(P.blocked(), [P.left()]), P.move(2)]), P.until(P.blocked(), [P.move(1)])]))
	var ed: BlockEditor = screen.editor
	_run(screen, 2.0)
	var units: Array[String] = []
	var loops: Array[String] = []
	var untils: Array[String] = []
	var branches: Array = []
	for f: int in range(900):
		if _ended():
			break
		_h.frame(FRAME_MS)
		var u: String = String(ed.run_marks_of("n5").get("unit", ""))
		if not u.is_empty() and not units.has(u):
			units.append(u)
		var l: String = String(ed.run_marks_of("n1").get("loop", ""))
		if not l.is_empty() and not loops.has(l):
			loops.append(l)
		var ul: String = String(ed.run_marks_of("n6").get("loop", ""))
		if not ul.is_empty() and not untils.has(ul):
			untils.append(ul)
		var b: Variant = ed.run_marks_of("n2").get("branch", null)
		if b != null and not branches.has(b):
			branches.append(b)
	assert_bool(_ended()).is_true()
	assert_array(units).override_failure_message(str(units)).contains(["1/2", "2/2"])
	assert_array(loops).override_failure_message(str(loops)).contains(["1/3", "2/3", "3/3"])
	assert_array(untils).override_failure_message(str(untils)).contains([tr("core.editor.loop.nth").format({"n": 1})])
	assert_array(branches).override_failure_message(str(branches)).contains([false])
	_h.frame(FRAME_MS)
	assert_str(String(ed.run_marks_of("n1")["loop"])).is_equal("3/3")              # 끝난 뒤에도 남음(실패·멈춤 뒤 "어디까지 갔나")
	assert_str(String(ed.run_marks_of("n5")["unit"])).is_empty()                     # 다른 문장으로 넘어가면 칩은 원래 값
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_dict(ed.run_marks_of("n1")).is_equal({"unit": "", "loop": "", "branch": null})
	assert_dict(ed.run_marks_of("n2")).is_equal({"unit": "", "loop": "", "branch": null})


# ⑤ R-β B3: 한 단계 꼬리표(오른쪽 자리가 없는 Compact 프로그램 영역)는 다른 블록 머리·「시작」·「끝」·제목 줄을 가리지 않는다(h_04 14단계)
func test_step_badge_never_covers_other_heads() -> void:
	var prog: Dictionary = P.main([P.repeat(2, [P.change_var("v1", 1), P.if_(P.blocked(), [P.right()]), P.move(1)]), P.until(P.blocked(), [P.move(1)])],
			[], [{"variable_id": "v1", "label": "칸", "initial": 0}])
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . # . . G"]), prog)
	var ed: BlockEditor = screen.editor
	ed.set_reduce_motion(true)                                 # 강조 블록 자동 스크롤을 바로(트윈 0.2 s 없이) — 재는 자리가 흔들리지 않게
	var bar: ControlBar = screen.control_bar
	var placed: int = 0
	for i: int in range(14):
		bar.step_pressed.emit()
		for f: int in range(60):
			_h.frame(FRAME_MS)
			if _h.controller().get_state() != ExecutionController.State.WAITING_PRESENTATION \
					and _h.controller().get_state() != ExecutionController.State.STEPPING:
				break
		await get_tree().process_frame                       # 틈을 연 블록 배치(컨테이너 정렬) → 꼬리표 다시 놓기
		await get_tree().process_frame
		if _ended() or _h.controller().get_state() == ExecutionController.State.ENDING:
			break
		if ed.step_badge_key().is_empty() or not ed.step_badge().visible:
			continue
		placed += 1
		var badge: Rect2 = ed.step_badge().get_global_rect()
		var cur: String = _h.session.get_debugger().get_step_info().statement_id
		var others: Array[Control] = [ed.program_area.start_tile, ed.program_area.end_tile, ed.program_area.title_label()]
		for id: Variant in ["n1", "n2", "n3", "n4", "n6", "n7", "n9", "n10"]:
			var v: BlockView = ed.block_view(String(id))
			if v != null and String(id) != cur:
				others.append(v.head)
		for o: Control in others:
			if o != null and o.is_visible_in_tree():
				var r: Rect2 = o.get_global_rect()
				assert_bool(badge.grow(-1.0).intersects(r.grow(-1.0))).override_failure_message(
						"step %d (%s): badge %s covers %s %s" % [i, cur, badge, o.name, r]).is_false()
		var area: Rect2 = ed.program_area.get_global_rect()
		assert_bool(area.grow(1.0).encloses(badge)).override_failure_message("badge %s leaves the program area %s" % [badge, area]).is_true()
	assert_int(placed).is_greater(5)


# ⑥ R-α A2: IDLE = 지난 실행 표시 없음(발자국·실행 번호·「살펴볼 것 n」·명령 수·실패 패널) — 세 길: 실패 뒤 오류 프로그램으로 실행(화면 실행 버튼) ·
#    일시정지 메뉴 「다시 실행」과 같은 세션 prepare(오류) · 둘러보기(해 보기) 뒤 실행(오류)
func test_idle_after_failed_validation_shows_no_old_run() -> void:
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_BLOCKED)).is_not_null()
	var screen: CodingEditorScreen = _h.mount_screen()
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	var bad: Dictionary = P.main([{"block_id": "repeat_until", "body": [P.wait()]}])    # ◇ 칸이 빈 반복 — 검증 오류
	var expect_clean := func(where: String) -> void:
		for f: int in range(3):
			_h.frame(FRAME_MS)
		assert_int(_h.controller().get_state()).override_failure_message(where).is_equal(ExecutionController.State.IDLE)
		assert_dict(overlay.marks.get_path_numbers()).override_failure_message("%s: footprints %s" % [where, overlay.marks.get_path_numbers()]).is_empty()
		assert_bool(overlay.failure_panel.visible or overlay.failure_chip.visible).override_failure_message(where).is_false()
		assert_int(screen.control_bar.get_warning_count()).override_failure_message(where + ": 살펴볼 것").is_equal(0)
		assert_bool(screen.control_bar.warnings_button.visible).override_failure_message(where + ": 살펴볼 것 칩").is_false()
		assert_str(screen.get_highlighted_node()).override_failure_message(where).is_empty()
		for m: Dictionary in screen.editor.program_area.main_list.dot_marks():
			assert_str(String(m["kind"])).override_failure_message("%s: rail %s" % [where, str(m)]).is_equal("idle")
	# 길 1: 실패(경고 있음) → 오류 프로그램 → 화면 실행 버튼
	_run(screen, 3.0)
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.FAILED)
	assert_int(screen.control_bar.get_warning_count()).is_greater(0)
	assert_bool(overlay.marks.get_path_numbers().is_empty()).is_false()
	_h.set_program(bad)
	screen.control_bar.run_button.pressed.emit()
	expect_clean.call("after FAILED → run(invalid)")
	# 길 2: 다시 실패를 만든 뒤 세션 prepare(일시정지 메뉴 「다시 실행」과 같은 길) — 오류
	_h.set_program(S.S01_BLOCKED)
	_run(screen, 3.0)
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.FAILED)
	_h.set_program(bad)
	assert_bool(ProgramValidator.has_errors(_h.session.prepare())).is_true()
	expect_clean.call("after FAILED → session.prepare(invalid)")
	# 길 3: 둘러보기(해 보기) 뒤 오류 프로그램 실행
	screen.editor.instant_requested.emit(P.program(P.main([P.move(1)])))
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.EXPLORED)
	assert_bool(overlay.marks.get_path_numbers().is_empty()).is_false()
	screen.control_bar.run_button.pressed.emit()
	expect_clean.call("after EXPLORED → run(invalid)")


# ⑦ R-α A4: 해 보기 시작 = 실행 표시 초기화 — 명령 수(상태 칩 "n번째")가 지난 실행에서 이어지지 않고, 「길을 찾았어!」 배너·실패 패널이 남지 않는다
#    ⑦b R-β R15b: 해 보기 프로그램이 검증에 걸리면 편집기 말풍선 + 상태 칩 "아직 준비가 덜 됐어"
func test_instant_run_start_resets_run_display() -> void:
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_BLOCKED)).is_not_null()
	var screen: CodingEditorScreen = _h.mount_screen()
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	_run(screen, 3.0)
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(screen.control_bar.get_counter()).is_greater(1)
	assert_bool(overlay.failure_panel.visible).is_true()
	# 해 보기 1: 깃발까지(목표 도달 — 둘러보기 배너)
	screen.editor.instant_requested.emit(P.program(S.S01_SOLUTION))
	assert_bool(overlay.failure_panel.visible or overlay.failure_chip.visible).is_false()
	assert_int(screen.control_bar.get_counter()).is_equal(0)
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.EXPLORED)
	assert_int(screen.control_bar.get_counter()).is_equal(4)                         # 이 해 보기의 명령 수만
	assert_bool(overlay.banner.visible).is_true()
	# 해 보기 2: 한 칸(목표 못 감) — 지난 배너가 남지 않는다
	screen.editor.instant_requested.emit(P.program(P.main([P.move(1)])))
	assert_bool(overlay.banner.visible).is_false()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(screen.control_bar.get_counter()).is_equal(1)
	assert_bool(overlay.banner.visible).is_false()
	# 해 보기 검증 실패(R15b): ◇ 칸이 빈 반복 — 편집기 말풍선 + 상태 칩
	var bad: ProgramModel = P.program(P.main([{"block_id": "repeat_until", "body": [P.wait()]}]))
	screen.editor.instant_requested.emit(bad)
	assert_str(screen.editor.last_notice_key()).starts_with("core.validate.")
	assert_str(screen.control_bar.get_status_key()).is_equal("core.validate.cheer")


# ⑧ R-α A5 · R-β R21: 해 보기(둘러보기) 실패는 같은 실패 횟수에 넣지 않는다. 진짜 실패 2회(같은 코드·칸) = 힌트 단추 빛남(기본 2회 — §6.8)
func test_exploration_failures_do_not_count_toward_hint_glow() -> void:
	_h = H.new(self, true)
	var fall: Dictionary = P.main([P.right(), P.move(1)])                             # s02: 남쪽 구멍 — fell_void 같은 칸
	assert_object(_h.enter_flow(&"engine_lab.s02", fall)).is_not_null()
	var screen: CodingEditorScreen = _h.mount_screen()
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	var real_fail := func() -> void:
		_run(screen, 3.0)
		assert_int(_h.run_to_end()).is_greater_equal(0)
		_h.frame(FRAME_MS)
		assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.FAILED)
	var instant_fail := func() -> void:
		screen.editor.instant_requested.emit(P.program(fall))
		assert_int(_h.run_to_end()).is_greater_equal(0)
		_h.frame(FRAME_MS)
		assert_bool(_h.controller().get_last_report().exploration).is_true()
	real_fail.call()
	assert_int(overlay.get_failure_repeat()).is_equal(1)
	assert_bool(screen.control_bar.is_hint_glowing()).is_false()
	instant_fail.call()
	instant_fail.call()
	assert_int(overlay.get_failure_repeat()).override_failure_message("exploration failures counted").is_equal(1)
	assert_bool(overlay.failure_panel.is_repeat_line_shown()).is_false()
	assert_bool(screen.control_bar.is_hint_glowing()).is_false()
	real_fail.call()
	assert_int(overlay.get_failure_repeat()).is_equal(2)
	assert_bool(overlay.failure_panel.is_repeat_line_shown()).is_true()
	assert_bool(screen.control_bar.is_hint_glowing()).override_failure_message("2 same failures must glow the hint button (§6.8)").is_true()


# ⑨ R-β B22(SV-2 ①): 퍼즐 시작 소개(목표 반짝임) 동안 BoardFrame은 편집 중이어도 매 프레임 그린다 — 끝나면 편집 정책으로
func test_board_frame_is_live_during_intro() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . . . G"]), P.main([P.move(1)]))
	var stage: PuzzleStage = _h.stage_node
	assert_bool(stage.is_intro_playing()).is_true()                                  # 카메라는 건너뛰었어도 반짝임이 남음
	screen.step_run_view(0.016)
	assert_bool(screen.board_frame.is_live()).is_true()
	assert_int(screen.board_frame.get_update_mode()).is_equal(SubViewport.UPDATE_ALWAYS)
	stage.get_presenter().advance_sparkle(CameraTuning.BOARD_INTRO_SEC + 1.0)
	assert_bool(stage.is_intro_playing()).is_false()
	screen.step_run_view(0.016)
	assert_bool(screen.board_frame.is_live()).is_false()


# ⑩ Queen Q-L1: 설명 문장의 이름 인수는 아이가 읽는 이름 — 실패 패널의 {item}(엔티티 id·종류 → "보석"/"Gem")·{npc}(→ "친구"/"Friend"),
#    한 단계 꼬리표의 변수 {name}(variable_id → 그 변수 그림 이름 core.var.preset_*) — ko·en 둘 다, 내부 값("gem_1"·"gem"·"v1")은 보이지 않는다
func test_failure_and_step_texts_show_names_not_ids() -> void:
	var prog: Dictionary = P.main([P.if_(P.less(P.var_("v1"), 3), [P.move(1)])], [],
			[{"variable_id": "v1", "label_key": "core.var.preset_b", "initial": 0}])
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . . G"]), prog, [{"type": "reach"}],
			{"entities": [{"id": "gem_1", "type": "gem", "cell": [1, 0]}]})
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	for loc: String in ["ko", "en"]:
		_h.services.localization.set_locale(loc)
		var f := FailureInfo.new()
		f.code = FailureCodes.GOALS_NOT_MET
		f.terminal = true
		f.message_key = "core.fail.goals_not_met.deliver"
		f.message_args = {"item": "gem_1", "npc": "npc_x"}
		overlay.show_failure(screen.explain_failure(f))
		var msg: String = (overlay.failure_panel.find_child("Message", true, false) as Label).text
		assert_str(msg).override_failure_message("%s: %s" % [loc, msg]).contains(tr("core.mechanic.gem.name"))
		assert_str(msg).contains(tr("core.mechanic.npc.name"))
		assert_bool(msg.contains("gem_1") or msg.contains("npc_x")).override_failure_message("%s: raw id shown: %s" % [loc, msg]).is_false()
		var g := FailureInfo.new()
		g.code = FailureCodes.GOALS_NOT_MET
		g.terminal = true
		g.message_key = "core.fail.goals_not_met.deliver"
		g.message_args = {"item": "gem", "npc": "npc_x"}                         # 종류 값 그대로 와도
		overlay.show_failure(screen.explain_failure(g))
		msg = (overlay.failure_panel.find_child("Message", true, false) as Label).text
		assert_str(msg).contains(tr("core.mechanic.gem.name"))
		if loc == "ko":
			assert_bool(msg.contains("gem")).override_failure_message(msg).is_false()
		# 한 단계 꼬리표 — 변수 값 설명의 {name} = 그림 이름
		var info := StepInfo.new()
		info.statement_id = "n1"
		var ce := ConditionExplanation.new()
		ce.statement_id = "n1"
		ce.value = true
		ce.nodes = [{"node_id": "n3", "block_id": &"value_variable", "value": 0, "reason_key": "core.debug.value.variable",
				"args": {"name": "v1", "value": 0}}]
		info.condition = ce
		screen.editor.show_step_info(info)
		var badge: String = (screen.editor.step_badge().find_child("StepText", true, false) as Label).text
		assert_str(badge).override_failure_message("%s: %s" % [loc, badge]).contains(tr("core.var.preset_b"))
		assert_bool(badge.contains("v1")).override_failure_message("%s: raw variable id: %s" % [loc, badge]).is_false()
	_h.services.localization.set_locale("ko")


# ⑪ R-β B7(§6.15): 구름 발판 박자 구슬·4상태 예고 — 구슬 period개(있음 = solid_ticks개), 지금 틱 구슬·다음 틱(▶) 구슬, 상태 = 다음 틱 기준
#    (있음 → 곧 사라짐 → 없음 → 곧 나타남). 규칙은 TimedPlatformRule.is_solid와 같다(다시 만들지 않음). 처음 자리(IDLE) = 틱 0
func test_cloud_rhythm_beads_and_four_state_preview() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ c(4,2,0) . G"]), P.main([P.wait(), P.wait(), P.wait()]))
	var marks: OverlayMarks = screen.board_frame.get_overlay().marks
	var params: Dictionary = _h.session.cloud_params()["cloud_1"]
	var cm: Array[Dictionary] = marks.cloud_marks()
	assert_int(cm.size()).is_equal(1)
	assert_that(cm[0]["cell"]).is_equal(Vector2i(1, 0))
	var expect: Array[StringName] = [&"solid", &"vanishing", &"gone", &"appearing"]
	for t: int in range(6):
		marks.set_tick(t)
		var m: Dictionary = marks.cloud_marks()[0]
		var beads: Array = m["beads"]
		assert_int(beads.size()).is_equal(4)
		for j: int in range(4):
			var b: Dictionary = beads[j]
			assert_bool(bool(b["solid"])).is_equal(TimedPlatformRule.is_solid(params, j))
			assert_bool(bool(b["current"])).override_failure_message("t=%d bead %d current" % [t, j]).is_equal(j == t % 4)
			assert_bool(bool(b["next"])).override_failure_message("t=%d bead %d next" % [t, j]).is_equal(j == (t + 1) % 4)
		assert_str(String(m["state"])).override_failure_message("t=%d" % t).is_equal(String(expect[t % 4]))
	# 실행하면 박자가 오르고, 처음 자리로 = 0
	_run(screen, 3.0)
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(marks.get_tick()).is_equal(3)
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_int(marks.get_tick()).is_equal(0)



# ⑫ CR-M1(NOTES_M N-M-02): 퍼즐도 args.perf_sampler가 있으면 controller.tick = 스크립트 구간 vm_sim, 화면 반영 = editor, 그 프레임의 실행 기록 수 =
#    set_vm_steps_this_frame — 벤치가 _process를 끄지 않아도 된다(SceneManager가 화면·PuzzleStage 둘 다에 넘긴다 — 셸 경로는 P3-K 벤치)
func test_perf_sampler_segments_for_puzzle() -> void:
	_h = H.new(self)
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . . G"]), [{"type": "reach"}], {"palette": PALETTE})
	assert_object(_h.session_for(st, P.main([P.move(3)]))).is_not_null()
	var rec := RecSampler.new()
	var screen: CodingEditorScreen = (load(H.SCREEN_SCENE) as PackedScene).instantiate() as CodingEditorScreen
	screen.setup(_h.services, {"session": _h.session, "perf_sampler": rec})
	add_child(screen)
	var stage: PuzzleStage = (load(H.PUZZLE_SCENE) as PackedScene).instantiate() as PuzzleStage
	stage.setup(_h.services, {"session": _h.session, "rig": RecordingRig.new(), "perf_sampler": rec})
	screen.get_3d_host().add_child(stage)
	_h.screen = screen
	_h.stage_node = stage
	screen.control_bar.run_button.pressed.emit()
	for f: int in range(5):
		_h.clock.advance(FRAME_MS)
		stage._process(float(FRAME_MS) / 1000.0)
		screen._process(float(FRAME_MS) / 1000.0)
	assert_int(int(rec.segs.get(&"vm_sim", 0))).is_greater_equal(5)
	assert_int(int(rec.segs.get(&"editor", 0))).is_greater(0)
	assert_int(rec.steps.size()).is_greater_equal(5)
	assert_int(rec.steps.max()).is_greater(0)                                       # 첫 프레임에 실행 기록(문장 진입)이 있었다


# ⑬ (P3-J가 시연 그림에서 찾은 결함) "함수 안이야" 꼬리표·상태 줄은 함수 안일 때만 — VM call_stack은 언제나 "main"으로 시작한다(main만 = 함수 밖)
func test_in_function_line_only_inside_functions() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . . . G"]), P.main([P.wait(), P.call_fn("f1")], [P.define("f1", [P.wait()])]))
	var issues: Array[ValidationIssue] = _h.session.prepare()
	assert_bool(ProgramValidator.has_errors(issues)).override_failure_message(str(issues.map(func(x: ValidationIssue) -> String: return String(x.code)))).is_false()
	var keys: Array[String] = []
	var stacks: Array[int] = []
	var callings: Array[bool] = []                                                   # (P8-E) 부르기 블록(n2)의 "⤵ 함수 실행 중"
	for i: int in range(4):
		screen.control_bar.step_pressed.emit()
		for f: int in range(60):
			_h.frame(FRAME_MS)
			if _h.controller().get_state() == ExecutionController.State.PAUSED or _ended():
				break
		if _ended():
			break
		keys.append(screen.editor.step_badge_key())
		stacks.append(_h.session.get_debugger().get_step_info().call_stack.size())
		callings.append(bool(screen.editor.run_aids_of("n2")["calling"]))
	assert_int(stacks[0]).is_equal(1)                                                # main의 기다리기 — ["main"]
	assert_str(keys[0]).override_failure_message(str(keys)).is_not_equal("core.ui.step.in_function")
	assert_bool(stacks.has(2)).override_failure_message(str(stacks)).is_true()        # 함수 안 단계가 있었다
	# (P8-E ⑤) 부르기 블록 자신에는 "⤵ 함수 실행 중"이 붙으므로 "함수 안이야"를 겹치지 않는다 — 함수 안 블록에는 그대로
	var call_at: int = stacks.find(2)
	assert_str(keys[call_at]).override_failure_message(str(keys)).is_empty()
	assert_bool(callings[call_at]).override_failure_message(str(callings)).is_true()
	assert_str(keys[call_at + 1]).override_failure_message(str(keys)).is_equal("core.ui.step.in_function")
	assert_bool(callings[0]).is_false()


# ⑭ R-α A3 · C6-1(P3-I 병합 뒤): 목표 칩 = 표현까지 끝난 상태(ExecutionDebugger.get_goal_status()) — 시뮬레이션은 이미 깃발이어도 보코가
#    닿는 걸음이 끝나기 전에는 0/1, 끝나면 1/1, 처음 자리로 = 0/1. 해 보기(둘러보기)는 칩을 바꾸지 않는다(h_08 — "해 보기 뒤 1/1" 원인 제거)
func test_goal_chip_follows_presentation_and_ignores_try() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . G"]), P.main([P.move(2)]))
	var chip: Button = screen.top_bar.get_goal_chips()[0]
	var shown := func(cur: int) -> String: return tr("core.ui.goal.progress").format({"current": cur, "required": 1})
	assert_str(chip.text).is_equal(shown.call(0))
	_run(screen, 1.0)
	_h.frame(FRAME_MS)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.WAITING_PRESENTATION)
	assert_str(chip.text).override_failure_message("goal chip ahead of the presentation").is_equal(shown.call(0))
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_str(chip.text).is_equal(shown.call(1))
	screen.control_bar.reset_pressed.emit()
	_h.frame(FRAME_MS)
	assert_str(chip.text).is_equal(shown.call(0))
	# 해 보기로 깃발까지 — 둘러보기 배너는 나와도 칩은 실행 전 값
	screen.editor.instant_requested.emit(P.program(P.main([P.move(2)])))
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.EXPLORED)
	assert_str(chip.text).override_failure_message("try-run must not move the goal chip").is_equal(shown.call(0))


# ⑮ R-β B7 · C6-1: 박자 칩·구슬의 박자 = 표현 기준(StepInfo.tick) — 기다리기를 표현하는 동안은 앞 박자, 끝나면 다음 박자
func test_rhythm_tick_follows_presentation() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ c(4,2,0) . G"]), P.main([P.wait(), P.wait()]))
	var marks: OverlayMarks = screen.board_frame.get_overlay().marks
	_run(screen, 1.0)
	_h.frame(FRAME_MS)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.WAITING_PRESENTATION)
	assert_int(marks.get_tick()).override_failure_message("rhythm ahead of the presentation").is_equal(0)
	for f: int in range(200):
		_h.frame(FRAME_MS)
		if marks.get_tick() == 1:
			break
	assert_int(marks.get_tick()).is_equal(1)
	assert_int(_h.run_to_end()).is_greater_equal(0)
	_h.frame(FRAME_MS)
	assert_int(marks.get_tick()).is_equal(2)
	assert_str(String(marks.cloud_marks()[0]["state"])).is_equal(String(OverlayMarks.cloud_state(_h.session.cloud_params()["cloud_1"], 2)))


# ⑯ Q-L1(실제 실행): 엔진이 채운 목표 문장 인수(item = 메커닉 id "gem")가 화면에서 ko "보석"·en 이름으로 — "gem"이 보이지 않는다
func test_goal_failure_text_names_the_item_in_each_language() -> void:
	var screen: CodingEditorScreen = _mount(PackedStringArray(["E→ . . G"]), P.main([P.move(3)]), [{"type": "reach"},
			{"type": "collect_all", "entity_type": "gem"}], {"entities": [{"id": "gem_1", "type": "gem", "cell": [1, 0]}]})
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	for loc: String in ["ko", "en"]:
		_h.services.localization.set_locale(loc)
		_run(screen, 3.0)
		assert_int(_h.run_to_end()).is_greater_equal(0)
		_h.frame(FRAME_MS)
		assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.FAILED)
		var r: RunReport = _h.controller().get_last_report()
		assert_str(String(r.failure.message_args.get("item", ""))).is_equal("gem")              # 엔진 = 메커닉 id(정본)
		var msg: String = (overlay.failure_panel.find_child("Message", true, false) as Label).text
		assert_str(msg).override_failure_message("%s: %s" % [loc, msg]).contains(tr("core.mechanic.gem.name"))
		if loc == "ko":
			assert_bool(msg.contains("gem")).override_failure_message(msg).is_false()
		screen.control_bar.reset_pressed.emit()
		_h.frame(FRAME_MS)
	_h.services.localization.set_locale("ko")
