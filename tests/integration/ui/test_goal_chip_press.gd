extends GdUnitTestSuite
## (P8-H — BUG-0103, UI_UX_SPEC §4.8 목표 칩 "누르면 툴팁·해당 칸 반짝임(보드)") 상단 바 목표 칩을 **진짜로 눌렀을 때** 보드의 그 칸이 반짝이는가.
## ① BUG-0103 재현 조건: 실제 셸 · W1 s05(보석 → 깃발)에서 칩을 마우스로 누름 → 보드 표시가 그 목표의 칸만 반짝이고 칩 아래에 그 목표 문장이 열린다,
##    GOAL_SEC 뒤 저절로 꺼진다. 고치기 전 = 신호는 나갔지만 듣는 곳 0 → 보드 그대로
## ② 키보드(초점 + Enter)로도 같고, Esc는 문장만 닫는다(일시정지가 열리지 않음). 움직임 줄이기 = 크기가 변하지 않는 고리가 같은 시간 동안
## ③ 실행해서 보석을 주운 뒤 보석 칩 = 반짝일 칸 없음(이미 모은 것) — 그래도 문장은 열린다(눌러도 아무 일 없는 단추 0)
## ④ 등록된 모든 스테이지 × 모든 칩("+n" 묶음 칩 포함 — Compact): 누르면 문장이 비지 않고, 반짝이는 칸 = 이 시험이 스테이지 원본 · 안개로 따로 센 칸.
## **실물**: 셸 전부 · 실제 모듈 4 · CodingEditorScreen · TopBar · BoardOverlay · OverlayMarks · BoardPresenter · 실행 엔진. **대역**: TestServices · (④만) RecordingRig.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const L = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const S05: StringName = &"adventure_island.s05"

var _p: P4Shell = null
var _sh: ShellFixture = null


func after_test() -> void:
	var sh: ShellFixture = _p.sh if _p != null else _sh
	if sh == null:
		return
	sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	var errs: Array[Dictionary] = sh.mem_log.unconsumed_errors()
	await sh.close()
	_p = null
	_sh = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 화면 배선 한 줄(coding_editor_screen.gd `_load_stage` — P8-E 파일이라 Queen이 병합 때 넣는다, 메모 PHASE8_NOTES_H "연결 요청"). 그 줄이 들어오면
## 이 함수는 아무 일도 하지 않는다 — **병합 때 이 함수와 부르는 줄을 지우면** 이 시험이 그 배선도 지킨다
static func wire_if_missing(sh: ShellFixture, screen: CodingEditorScreen, stage: StageDefinition) -> void:
	if screen.top_bar.goal_chip_pressed.get_connections().is_empty():
		screen.top_bar.bind_stage(sh.services, stage, screen.board_frame.get_overlay().show_goals)


func _open_s05(program: Dictionary = {}) -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(S05)
	assert_bool(await _p.enter_stage(S05, program)).is_true()
	wire_if_missing(_p.sh, _p.screen, _p.session().stage)
	await _p.sh.frames(3)


func _marks() -> OverlayMarks:
	return _p.screen.board_frame.get_overlay().marks


func _click(sh: ShellFixture, c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
	await sh.frames(2)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
	await _p.sh.frames(2)


static func _popover_text(tb: TopBar) -> String:
	return (tb.briefing_popover.find_child("Text", true, false) as Label).text if tb.briefing_popover.visible else ""


## @test-id BUG-0103
func test_pressing_a_goal_chip_makes_its_cell_sparkle_on_the_board() -> void:
	await _open_s05()
	var tb: TopBar = _p.screen.top_bar
	var chips: Array[Button] = tb.get_goal_chips()
	assert_int(chips.size()).is_equal(2)
	assert_array(_marks().get_goal_cells()).is_empty()
	var gem: Vector2i = _p.presenter().get_entity_view("gem_1").cell
	await _click(_p.sh, chips[0])
	assert_array(_marks().get_goal_cells()).override_failure_message("BUG-0103: the board does not answer the goal chip").is_equal([gem])
	assert_str(_popover_text(tb)).is_equal(String(TranslationServer.translate("core.goal.collect_all.summary")))
	assert_bool(tb.briefing_popover.get_global_rect().size.y < 120.0).override_failure_message("popover %s" % tb.briefing_popover.size).is_true()
	var scales: Array[float] = []
	assert_bool(await _p.wait_until(func() -> bool:
		scales.append(_marks().goal_ring_scale())
		return _marks().get_goal_cells().is_empty())).override_failure_message("the sparkle never ends").is_true()
	assert_float(float(scales.max()) - float(scales.min())).is_greater(0.1)                    # 움직인다
	await _click(_p.sh, chips[1])
	assert_array(_marks().get_goal_cells()).is_equal([Vector2i(5, 2)])                          # 깃발 칸(스테이지 원본 goals[1].cell)
	assert_str(_popover_text(tb)).is_equal(String(TranslationServer.translate("core.goal.reach.summary")))
	await _click(_p.sh, chips[1])                                                                # 다시 누르기 = 문장 닫힘
	assert_str(_popover_text(tb)).is_empty()


func test_goal_chip_works_from_the_keyboard_and_without_motion() -> void:
	await _open_s05()
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", true)
	await _p.sh.frames(2)
	var tb: TopBar = _p.screen.top_bar
	tb.get_goal_chips()[1].grab_focus()
	await _key(KEY_ENTER)
	assert_array(_marks().get_goal_cells()).is_equal([Vector2i(5, 2)])
	assert_str(_popover_text(tb)).is_not_empty()
	var t0: int = Time.get_ticks_msec()
	assert_bool(await _p.wait_until(func() -> bool:
		assert_float(_marks().goal_ring_scale()).is_equal(1.0)
		return _marks().get_goal_cells().is_empty())).is_true()
	assert_int(Time.get_ticks_msec() - t0).override_failure_message("a still ring must stay as long as the moving one").is_greater(int(OverlayMarks.GOAL_SEC * 700.0))
	assert_bool(_p.screen.handle_back()).is_true()                                               # Esc = 문장만 닫는다
	assert_str(_popover_text(tb)).is_empty()
	assert_bool(_p.pause_menu() == null).is_true()


func test_collected_gems_no_longer_sparkle_but_the_chip_still_answers() -> void:
	await _open_s05()
	_solve(_p)
	_p.set_speed(3.0)
	_p.press_run()
	assert_bool(await _p.wait_until(func() -> bool: return _p.presenter().get_entity_view("gem_1").collected)).is_true()
	assert_array(_p.presenter().goal_cells(0)).is_empty()
	await _click(_p.sh, _p.screen.top_bar.get_goal_chips()[0])
	assert_array(_marks().get_goal_cells()).is_empty()
	assert_str(_popover_text(_p.screen.top_bar)).is_not_empty()


## 별 셋 해답을 편집 원본에 넣는다
static func _solve(p: P4Shell) -> void:
	P4Shell.Puzzle.set_program(p.session(), p.reference_program(S05))


## ④ 독립 기대값: 스테이지 원본의 목표 g가 가리키는 칸(처음 보드) — 안개 밖만
static func _want_cells(st: Dictionary, g: Dictionary, presenter: BoardPresenter) -> Array:
	var ents: Array = st.get("entities", []) as Array
	var out: Array = []
	match String(g["type"]):
		"reach":
			out.append(Vector2i(int((g["cell"] as Array)[0]), int((g["cell"] as Array)[1])))
		"collect_all", "activate_all":
			for e: Dictionary in ents:
				if e["type"] == g["entity_type"] and String(e.get("state", "")) != String(g.get("state", "on")):   # 처음부터 켜진 덫 스위치(W4 s12)는 이미 채운 것
					out.append(Vector2i(int(e["cell"][0]), int(e["cell"][1])))
		"deliver", "entity_state":
			for e: Dictionary in ents:
				if e["id"] == g.get("to_entity_id", g.get("entity_id", "")):
					out.append(Vector2i(int(e["cell"][0]), int(e["cell"][1])))
	return out.filter(func(c: Vector2i) -> bool: return not presenter.is_cell_fogged(c))


func test_every_goal_chip_of_every_stage_answers() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	var pressed: int = 0
	var grouped: int = 0
	var problems: PackedStringArray = PackedStringArray()
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		for st: StageDefinition in _sh.services.worlds.list_stages(w.module_id):
			var screen: CodingEditorScreen = L.open_screen(_sh, L.stage_session(_sh, st))
			wire_if_missing(_sh, screen, st)
			await _sh.frames(3)
			var d: Dictionary = st.to_dict()
			var goals: Array = (d["goals"] as Dictionary)["list"]
			var presenter: BoardPresenter = (screen.get_3d_host().get_child(0) as PuzzleStage).get_presenter()
			var chips: Array[Button] = screen.top_bar.get_goal_chips()
			for i: int in range(chips.size()):
				var mine: Array = [goals[i]] if i < chips.size() - 1 else goals.slice(i)
				grouped += 1 if mine.size() > 1 else 0
				var want: Array = []
				for g: Dictionary in mine:
					for c: Vector2i in _want_cells(d, g, presenter):
						if not want.has(c):
							want.append(c)
				await _click(_sh, chips[i])
				pressed += 1
				var got: Array = Array(screen.board_frame.get_overlay().marks.get_goal_cells())
				var where: String = "%s chip %d" % [st.stage_id, i]
				if got.size() != want.size() or want.any(func(c: Vector2i) -> bool: return not got.has(c)):
					problems.append("%s: sparkles %s, want %s" % [where, str(got), str(want)])
				if _popover_text(screen.top_bar).split("\n", false).size() != mine.size():
					problems.append("%s: text '%s' for %d goals" % [where, _popover_text(screen.top_bar), mine.size()])
			_sh.ui().pop()
			await _sh.frames(2)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	assert_int(pressed).is_greater(44)
	assert_int(grouped).override_failure_message("no +n chip was pressed (space_adventure.s11 has 4 goals, Compact shows 3)").is_greater(0)
	print("GOAL_CHIPS pressed=%d grouped=%d" % [pressed, grouped])
