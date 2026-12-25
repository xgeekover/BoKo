extends GdUnitTestSuite
## 퍼즐 화면 조작(P3-J 단계 6 — 계획 ID 없음, R-β 판별력): 실제 셸(UIManager·InputManager·테마) 위의 coding_editor 화면에 **진짜 입력 이벤트**를 넣는다.
## ① Tab·Shift+Tab 사슬 = 상단 바 → 팔레트 → 프로그램 → 제어 바 → 보드 위(실패 패널 — 넘친 몸통 포함) → 처음으로(§5.11 — R-β B1·R18)
## ② 단축키 다섯(F5 실행·F6 한 단계·F7 멈춤·F8 처음 자리로·F1 힌트)을 **InputEventKey 키 코드**로(InputMap 사본이 아니라 — R-β B9·R11·R12)
## ③ 「모두 지우기」 = ⋯ → 확인 대화 상자(취소 = 그대로) → EditOp.composite 하나 → 되돌리기 1칸, 잠긴 블록은 남김(C6-2 · Queen Q-N2 · R-β B4)
## ④ Compact 미션 줄 말줄임 = 누르면 전문 팝오버(B18) ⑤ 힌트 카드가 열린 채 실패 → 겹치지 않음(UX-A08 몫 — R-β R10)
## ⑥ 움직임 줄이기: 성공 배너 색종이 없음·튐 없음(R-β R13) ⑦ 블록 수 칩 한도 없음 = 🧩 + 글자(B19).
## **실물**: 셸 전부(main.tscn·App.boot·UIManager·InputManager·confirm 대화 상자)·CodingEditorScreen·BlockEditor·ControlBar·TopBar·BoardOverlay.
## **대역**: TestServices(ShellFixture 기본)·RecordingRig·BoardFixtures 견본 스테이지(test_puzzle_layout.gd 도우미 — 세션에 엔진 없음: 단축키는 신호까지만).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const L = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const P := preload("res://tests/support/program_builder.gd")

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh != null:
		_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
		await _sh.close()
		assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()
		_sh = null


func _open(session: StageSession = null, window: Vector2i = Vector2i.ZERO) -> CodingEditorScreen:
	_sh = ShellFixture.new()
	var o: Dictionary = {}
	if window != Vector2i.ZERO:
		o["window_size"] = window
	await _sh.open(self, o)
	L.register_sample_catalogs(_sh.services)
	var screen: CodingEditorScreen = L.open_screen(_sh, session if session != null else L.sample_session())
	await _sh.frames(3)
	return screen


func _key(code: Key, shift: bool = false) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.shift_pressed = shift
		ev.pressed = pressed
		Input.parse_input_event(ev)
	await _sh.frames(2)


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
	await _sh.frames(2)


func _focus_name() -> String:
	var f: Control = get_viewport().gui_get_focus_owner()
	return String(f.name) if f != null else ""


# ① Tab 사슬(R-β B1 키보드 덫 · R18 넘친 본문 초점)
func test_tab_chain_reaches_every_area_and_wraps() -> void:
	var screen: CodingEditorScreen = await _open(null, Vector2i(1280, 720))
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	var f := FailureInfo.new()
	f.code = FailureCodes.FELL_VOID
	f.terminal = true
	f.message_key = FailureCodes.message_key(f.code)
	f.hint_key = FailureCodes.hint_key(f.code)
	f.cell = Vector2i(4, 1)
	var e: FailureExplanation = ExecutionDebugger.new().explain(f)
	e.suggest = {"try_step": true, "hint_level": 1}
	overlay.show_failure(e)
	await _sh.frames(3)
	assert_bool(overlay.failure_panel.is_body_scrolling()).override_failure_message("both lines of a real failure must show without scrolling").is_false()      # (D-193 검토) 전에는 둘째 줄이 넘김 막대 뒤에
	overlay.reset_failure_streak()
	e.tip_key = "a very long tip ".repeat(60)                                    # 보드보다 긴 글 — 그때만 몸통이 넘치고 Tab 정지점이 된다
	overlay.show_failure(e)
	screen.control_bar.show_state(ControlBar.UiState.FAILED, false)
	await _sh.frames(3)
	assert_bool(overlay.failure_panel.is_body_scrolling()).override_failure_message("text longer than the board should overflow").is_true()
	var chain: Array[Control] = screen.focus_chain()
	var names: Array[String] = []
	for c: Control in chain:
		names.append(String(c.name))
	# 영역 순서: 상단 바(≡) → 팔레트 → 프로그램 → 제어 바(실행) → 실패 패널(넘친 몸통·단추)
	var order: Array[String] = ["Pause", "PaletteView", "ProgramAreaView", "Run", "Body", "FoldButton"]
	var last: int = -1
	for n: String in order:
		var i: int = names.find(n)
		assert_int(i).override_failure_message("%s missing or out of order in %s" % [n, str(names)]).is_greater(last)
		last = i
	# 진짜 Tab 키로 한 바퀴: 팔레트에서 시작해 사슬 그대로, 끝에서 처음으로
	screen.editor.palette_view.grab_focus()
	await _sh.frames(1)
	var start: int = names.find("PaletteView")
	for k: int in range(1, names.size() + 2):
		await _key(KEY_TAB)
		var want: String = names[(start + k) % names.size()]
		assert_str(_focus_name()).override_failure_message("Tab %d: focus %s, chain %s" % [k, _focus_name(), str(names)]).is_equal(want)
	# Shift+Tab = 거꾸로
	screen.editor.palette_view.grab_focus()
	await _sh.frames(1)
	await _key(KEY_TAB, true)
	assert_str(_focus_name()).is_equal(names[(start - 1 + names.size()) % names.size()])
	# 모달 위에서는 화면 사슬이 끼어들지 않는다
	_sh.ui().open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	await _sh.frames(2)
	assert_str(_focus_name()).is_equal("Cancel")
	await _key(KEY_TAB)
	assert_bool(names.has(_focus_name())).override_failure_message("Tab under a modal jumped into the puzzle screen: %s" % _focus_name()).is_false()
	_sh.ui().close_modal()
	await _sh.frames(2)


# ② 단축키 다섯 — 키 코드로 만든 진짜 InputEventKey(InputMap 이벤트를 복사하면 F6↔F7 뒤바뀜을 못 잡는다 — P3-V 교훈)
func test_function_keys_drive_their_own_buttons() -> void:
	var screen: CodingEditorScreen = await _open()
	var bar: ControlBar = screen.control_bar
	var got: Array[String] = []
	bar.run_pressed.connect(func(intent: StringName) -> void: got.append("run:" + String(intent)))
	bar.step_pressed.connect(func() -> void: got.append("step"))
	bar.stop_pressed.connect(func(intent: StringName) -> void: got.append("stop:" + String(intent)))
	bar.reset_pressed.connect(func() -> void: got.append("reset"))
	bar.hint_pressed.connect(func() -> void: got.append("hint"))
	bar.show_state(ControlBar.UiState.READY, false)                        # 실행·한 단계·힌트 켜짐
	for pair: Array in [[KEY_F5, "run:run"], [KEY_F6, "step"], [KEY_F1, "hint"]]:
		got.clear()
		await _key(pair[0] as Key)
		assert_array(got).override_failure_message("key %s → %s" % [OS.get_keycode_string(pair[0] as Key), str(got)]).is_equal([pair[1]])
	bar.show_state(ControlBar.UiState.RUNNING, false)                      # 멈춤·처음 자리로 켜짐(실행은 꺼짐)
	for pair: Array in [[KEY_F7, "stop:stop"], [KEY_F8, "reset"], [KEY_F5, ""]]:
		got.clear()
		await _key(pair[0] as Key)
		var want: Array = [] if String(pair[1]).is_empty() else [pair[1]]
		assert_array(got).override_failure_message("key %s → %s" % [OS.get_keycode_string(pair[0] as Key), str(got)]).is_equal(want)


# ③ 「모두 지우기」(C6-2 · Q-N2): 잠긴 블록(스테이지 고정)만 남고, 되돌리기 1칸으로 전부 돌아온다. 취소 = 그대로·기록 없음. 실행 중 = 잠금 안내
func test_clear_all_confirm_keeps_locked_and_undoes_in_one_step() -> void:
	var prog: Dictionary = P.main([{"block_id": "move_forward", "params": {"steps": 1}, "locked": true}, P.wait(), P.move(2), P.right()])
	var session: StageSession = L.sample_session()
	var pr: Result = ProgramModel.from_dict(prog)
	var model: ProgramModel = pr.value
	session = StageSession.new(session.stage, session.world_id, model, session.get_world(), null, 1)
	var screen: CodingEditorScreen = await _open(session)
	var ed: BlockEditor = screen.editor
	var before: Dictionary = model.to_dict()
	# ⋯ → 「모두 지우기」 → 확인 대화 상자 → 취소: 그대로
	await _click(ed.program_area.more_button)
	assert_bool(ed.more_menu().visible).is_true()
	await _click(ed.more_menu().find_child("ClearAll", true, false) as Control)
	var dialog: Control = _sh.ui().get_top_screen()
	assert_object(dialog).is_not_same(screen)
	assert_str(String(_sh.ui().get_stack_ids()[-1])).is_equal("confirm")
	await _click(dialog.find_child("Cancel", true, false) as Control)
	assert_object(_sh.ui().get_top_screen()).is_same(screen)
	assert_dict(model.to_dict()).is_equal(before)
	# 다시 → 확인: 잠긴 블록만 남는다
	await _click(ed.program_area.more_button)
	await _click(ed.more_menu().find_child("ClearAll", true, false) as Control)
	dialog = _sh.ui().get_top_screen()
	await _click(dialog.find_child("Confirm", true, false) as Control)
	var main_after: Array = model.to_dict()["main"]
	assert_int(main_after.size()).is_equal(1)
	assert_bool(bool((main_after[0] as Dictionary).get("locked", false))).is_true()
	# 되돌리기 1칸 = 전부(묶음 하나)
	assert_bool(model.undo()).is_true()
	assert_dict(model.to_dict()).is_equal(before)
	assert_bool(model.redo()).is_true()
	assert_int((model.to_dict()["main"] as Array).size()).is_equal(1)
	# 지울 것이 없으면(잠긴 블록만) 아무 일도 없다 — 되돌리기 기록도 그대로
	var snapshot: Dictionary = model.to_dict()
	assert_bool(ed.clear_program()).is_false()
	assert_bool(model.undo()).is_true()                                   # 바로 앞 기록 = 위의 다시하기(모두 지우기) — 새 기록이 끼지 않았다
	assert_dict(model.to_dict()).is_equal(before)
	assert_bool(model.redo()).is_true()
	assert_dict(model.to_dict()).is_equal(snapshot)
	# 실행 중(잠금) = 다른 편집과 같이 "멈추고 고쳐 볼까?"
	model.undo()
	ed.set_locked(true)
	assert_bool(ed.clear_program()).is_false()
	assert_str(ed.last_notice_key()).is_equal("core.editor.drop.edit_locked")
	ed.set_locked(false)


# (P6-I0 대리 점검 CD-P6-04) 「모두 지우기」 뒤 "블록 n개를 뺐어 · ↶ 되돌리기" 말풍선은 그 뺌만 가리킨다 — 다른 편집(블록 더하기)이 오면 닫힌다.
# 안 닫히면 그 사이 더한 블록을 [되돌리기]가 되돌리고(문장과 다른 일) 말풍선이 4초 동안 팔레트 아래를 덮는다
## @test-id BUG-0069
func test_removed_undo_bubble_closes_on_the_next_edit() -> void:
	var prog: Dictionary = P.main([P.wait(), P.move(2), P.right()])
	var session: StageSession = L.sample_session()
	var model: ProgramModel = ProgramModel.from_dict(prog).value
	session = StageSession.new(session.stage, session.world_id, model, session.get_world(), null, 1)
	var screen: CodingEditorScreen = await _open(session)
	var ed: BlockEditor = screen.editor
	await _click(ed.program_area.more_button)
	await _click(ed.more_menu().find_child("ClearAll", true, false) as Control)
	await _click(_sh.ui().get_top_screen().find_child("Confirm", true, false) as Control)
	var bubble: Control = ed.find_child("Bubble", true, false) as Control
	var action: Control = ed.find_child("BubbleAction", true, false) as Control
	assert_bool(bubble.visible).override_failure_message("removed bubble after clear all").is_true()
	assert_bool(action.visible).is_true()
	assert_str(ed.last_notice_key()).is_equal("core.ui.toast.removed")
	var at := SlotAddress.new()
	at.parent_id = ""
	at.slot = &"main"
	at.index = 0
	assert_bool(model.apply(EditOp.insert_node({"block_id": "move_forward", "params": {"steps": 1}}, at)).ok).is_true()
	await _sh.frames(1)
	assert_bool(bubble.visible).override_failure_message("undo bubble must close once another edit lands").is_false()
	assert_int((model.to_dict()["main"] as Array).size()).is_equal(1)
	# 실패 안내(단추 없는 말풍선)는 편집으로 닫지 않는다 — 그대로 시간이 지나야 닫힘(바뀐 것은 되돌리기 말풍선뿐)
	ed.set_locked(true)
	assert_bool(ed.clear_program()).is_false()
	assert_bool(bubble.visible).is_true()
	ed.set_locked(false)
	assert_bool(model.apply(EditOp.insert_node({"block_id": "move_forward", "params": {"steps": 1}}, at)).ok).is_true()
	await _sh.frames(1)
	assert_bool(bubble.visible).override_failure_message("stop bubble is not an undo bubble").is_true()


# ④ R-β B18: Compact에서 미션 줄이 말줄임이면 제목 블록이 단추 — 한 번 누르면 전문 팝오버, 다시 누르거나 Esc(handle_back)면 닫힘. Regular는 말줄임 없음
func test_compact_briefing_ellipsis_opens_full_text_popover() -> void:
	var screen: CodingEditorScreen = await _open(null, Vector2i(1280, 720))
	var long_text: String = "구름이 있을 때만 건너갈 수 있어. 박자를 잘 보고 기다렸다가 깃발까지 가 보자! 보석도 둘 다 주워야 해."
	_sh.services.localization.register_catalog(StringName(L.SAMPLE_NS), "ko", {L.SAMPLE_NS + ".stage.board.briefing": long_text})
	screen.top_bar.relayout()
	await _sh.frames(2)
	var tb: TopBar = screen.top_bar
	assert_str(screen.get_layout_mode()).is_equal("compact")
	assert_bool(tb.is_briefing_ellipsized()).is_true()
	assert_bool(tb.briefing_button.visible).is_true()
	await _click(tb.briefing_button)
	assert_bool(tb.briefing_popover.visible).is_true()
	var full: Label = tb.briefing_popover.find_child("Text", true, false) as Label
	assert_str(tr(full.text)).is_equal(long_text)
	assert_bool(full.get_visible_line_count() >= 2).is_true()               # 줄바꿈 — 말줄임 아님
	await _click(tb.briefing_button)
	assert_bool(tb.briefing_popover.visible).is_false()
	await _click(tb.briefing_button)
	assert_bool(screen.handle_back()).is_true()
	assert_bool(tb.briefing_popover.visible).is_false()
	await _click(tb.briefing_button)
	await _click(screen.control_bar.status_chip)                              # 바깥 누르기 = 닫힘
	assert_bool(tb.briefing_popover.visible).is_false()
	# Regular(1920×1080 논리) — 두 줄이 들어가 말줄임 없음 → 단추 없음
	screen.size = Vector2(1920.0, 1080.0)
	await _sh.frames(2)
	assert_str(screen.get_layout_mode()).is_equal("regular")
	assert_bool(tb.is_briefing_ellipsized()).is_false()
	assert_bool(tb.briefing_button.visible).is_false()


# ⑤ R-β R10: 힌트 카드가 열린 채 실패가 오면 실패 패널은 아래 가장자리(힌트 카드 = 왼쪽 위)로 — 겹침 0(Regular·Compact)
func test_failure_while_hint_open_does_not_overlap() -> void:
	var screen: CodingEditorScreen = await _open()
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	for logical: Vector2 in [Vector2(1280.0, 720.0), Vector2(1920.0, 1080.0)]:
		screen.size = logical
		await _sh.frames(2)
		overlay.clear()
		overlay.hide_hint()
		overlay.show_hint(1, 3, L.SAMPLE_NS + ".stage.hint.1")
		var f := FailureInfo.new()
		f.code = FailureCodes.FELL_VOID
		f.terminal = true
		f.message_key = FailureCodes.message_key(f.code)
		f.cell = Vector2i(6, 7)                                             # 아래쪽 칸 — 힌트가 없으면 패널은 위 가장자리
		overlay.show_failure(ExecutionDebugger.new().explain(f))
		await _sh.frames(2)
		assert_bool(overlay.hint_card.visible).is_true()
		assert_str(String(overlay.get_failure_edge())).is_equal("bottom")
		assert_array(Array(overlay.layout_problems())).override_failure_message("%s: %s" % [logical, str(overlay.layout_problems())]).is_empty()


# ⑥ R-β R13: 움직임 줄이기면 성공 배너가 튀어 오르지 않고(크기 1 그대로 — 페이드) 색종이가 없다. 끄면 색종이
func test_reduce_motion_success_banner_has_no_confetti_or_pop() -> void:
	var screen: CodingEditorScreen = await _open()
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	await _sh.frames(1)
	overlay.show_banner("core.ui.success.header")
	await _sh.frames(1)
	assert_bool(overlay.is_confetti_playing()).is_false()
	assert_vector(overlay.banner.scale).is_equal(Vector2.ONE)
	overlay.clear()
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	await _sh.frames(1)
	overlay.show_banner("core.ui.success.header")
	assert_bool(overlay.is_confetti_playing()).is_true()
	assert_bool(overlay.banner.scale.x < 1.0).is_true()                        # 튀어 오름이 작은 데서 시작


# ⑦ R-β B19: 블록 수 칩 — 한도가 없으면 🧩 아이콘 + "블록 n"(맨 숫자 아님), 한도가 있으면 "블록 n/m" + 칸 막대
func test_block_counter_shows_icon_and_words() -> void:
	var screen: CodingEditorScreen = await _open()
	var counter: BlockCounter = screen.editor.program_area.counter
	counter.set_counts(3, null)
	var shown: Array[String] = []
	var icon_visible: bool = false
	for c: Node in counter.get_children():
		if c is Label and (c as Label).visible:
			shown.append((c as Label).text)
		elif c is Control and (c as Control).visible and not (c is Label):
			icon_visible = true
	assert_bool(icon_visible).override_failure_message("no 🧩 icon without a limit").is_true()
	assert_array(shown).contains([tr("core.editor.counter.plain").format({"used": 3})])
	counter.set_counts(3, 12)
	shown.clear()
	for c: Node in counter.get_children():
		if c is Label and (c as Label).visible:
			shown.append((c as Label).text)
	assert_array(shown).contains([tr("core.ui.block_count").format({"used": 3, "max": 12})])
