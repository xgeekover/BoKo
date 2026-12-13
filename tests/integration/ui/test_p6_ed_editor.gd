extends GdUnitTestSuite
## (P6-ED 단계 1a — 계획 ID 없음) Phase 5 미룸 편집기 다듬기를 **실제 셸 퍼즐 화면 + 실제 4월드 모듈 + 실제 입력**(Viewport.push_input 키·마우스·휠)으로 본다.
## 단언 = 그려진 값(보임·흐림·꺾쇠 방향·툴팁·칩 글·패널 사각형) · 목적지(넘긴 양 · 프로그램 자리 · 변수 이름) · 키보드 길(초점이 실제로 옮겨 감).
##   ① 긴 프로그램 배치(N-ED-01·02): W4 s12 Compact(1280×720)에 기준 해답(par)을 편집 연산으로 채움(ProgramFill — 입력 길 판정 아님) → ◀ ▶ 띠가 보이고
##      ▶ 누름 = 오른쪽으로 넘김 · ◀ 흐림이 풀림 · Tab으로 ◀ → Enter = 처음으로 · 머리줄 접기 = 변수 띠가 숨고 넘김 칸이 그만큼 길어짐 · 실행 중(잠금)은
##      접혀도 띠가 보임 · 짧은 프로그램·변수 없는 스테이지(W1 s04)는 접기·◀ ▶ 없음.
##   ② R-1(N-ED-03): W4 s06 변수 정하기 값 칩(넓은 범위 패널) — 패널이 팔레트와 겹치지 않고 화면 안 · 말풍선이 열린 채 팔레트 위 휠 = 말풍선만 닫고
##      칩 대상 그대로 · 팔레트가 넘어감 · 그 뒤 팔레트 끝 쪽 타일(더하기) 누름 = 그 칩 자리에.
##   ③ R-3(N-ED-04): W4 s08 그 화면의 **첫** 칩 말풍선(안내 줄 있음) 높이 = 다시 연 높이 · 화면 안.
##   ④ 변수 칩 이름 바꾸기 키보드(N-ED-05): W4 s07 키보드로 변수를 만들고 Tab = 변수 칩 → Enter = 이름 고르기 → → · Enter = 다른 이름(프로그램 · 그려진 칩 글) · 초점 = 그 칩 ·
##      Esc로 닫아도 초점 = 그 칩.
##   ⑤ 목표 요약 양(N-ED-06): W4 s06의 resource_at_least 목표에서 모듈 label_key를 뺀 정의(시험 안에서 — 정의 사전만) → 상단 목표 칩 툴팁 · 📜 미션
##      패널 칩 글 = "연료 2 이상 남기기"(지금 언어 문장 + 양) · 언어를 바꾸면 미션 패널 글도 새 언어.
## **실물**: 셸 전부 · 실제 모듈 · StageManager · CodingEditorScreen · BlockEditor · ProgramAreaView · ParamPopover · NamePicker · PaletteView · TopBar ·
##   MissionPanel. **대역**: TestServices(InMemory 저장 · FakeClock). 잠금 = 개발 잠금 무시(StageManager.allow_locked — F2 시험과 같음).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W1_S04: StringName = &"adventure_island.s04"
const W4_S06: StringName = &"space_adventure.s06"
const W4_S07: StringName = &"space_adventure.s07"
const W4_S08: StringName = &"space_adventure.s08"
const W4_S12: StringName = &"space_adventure.s12"
const TAB_MAX: int = 48

var _sh: ShellFixture = null
var _screen: CodingEditorScreen = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})


func after_test() -> void:
	_sh.services.stage_manager.allow_locked = false
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미(test_p5_f2_chip_keyboard.gd와 같은 꼴)

func _enter(stage_id: StringName) -> bool:
	var all: Array = []
	for d: BlockDefinition in _sh.services.blocks.get_all():
		all.append(String(d.block_id))
	_sh.services.save.get_data().ui_state["seen_blocks"] = all
	_sh.services.save.get_data().ui_state["seen_tips"] = ["tutorial:" + String(stage_id), "step_mode"]
	_sh.services.stage_manager.allow_locked = true
	var game: GameManager = _sh.services.game
	if not game.open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await _sh.idle()
	if not game.enter_stage(stage_id).ok:
		return false
	await _sh.idle()
	_screen = _sh.ui().get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = _sh.scenes().get_current_content() as PuzzleStage
	if _screen == null or stage == null:
		return false
	stage.get_camera_rig().skip_intro()
	await _sh.frames(3)
	return true


func _ed() -> BlockEditor:
	return _screen.editor


func _pm() -> ProgramModel:
	return _screen.editor.get_program()


func _tile(block_id: StringName) -> Control:
	var t: Control = _ed().palette_tile(block_id)
	_ed().palette_view.reveal_tile(t)
	await _sh.frames(3)
	return t


func _click_at(at: Vector2) -> void:
	await _sh.frames(1)
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(3)


func _click(c: Control) -> void:
	await _click_at(c.get_global_rect().get_center())


func _wheel_at(at: Vector2, button: MouseButton, times: int) -> void:
	for i: int in range(times):
		for pressed: bool in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = button
			ev.pressed = pressed
			ev.factor = 1.0
			ev.position = at
			ev.global_position = at
			get_viewport().push_input(ev, true)
			await _sh.frames(1)
	await _sh.frames(3)


func _key(code: Key, shift: bool = false) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.shift_pressed = shift
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(2)


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _tab_to(want: Control) -> bool:
	for i: int in range(TAB_MAX):
		if _focus() == want:
			return true
		await _key(KEY_TAB)
	return _focus() == want


func _fill_par(stage_id: StringName) -> bool:
	var sol: Dictionary = {}
	for r: Variant in _sh.services.worlds.get_stage(stage_id).reference_solutions():
		if String((r as Dictionary).get("solution_id", "")) == "par":
			sol = (r as Dictionary)["program"]
	if sol.is_empty():
		return false
	var filled: Result = ProgramFill.fill(_pm(), sol)
	await _sh.frames(4)
	return filled.ok


func _chip(node_id: String, input_name: String) -> BlockView.Part:
	for p: Variant in _ed()._ctx.parts:
		var part: BlockView.Part = p as BlockView.Part
		if is_instance_valid(part) and part.role == &"chip" and part.node_id == node_id and String(part.param) == input_name:
			return part
	return null


func _chevron_dir(b: Control) -> Vector2:
	var c: ProgramAreaView.Chevron = b.get_node_or_null(^"Chevron") as ProgramAreaView.Chevron
	return c.dir if c != null else Vector2.ZERO


# ------------------------------------------------------------------ ① 긴 프로그램 배치

## W4 s12 Compact + 기준 해답: 내용이 보이는 폭보다 넓다 → ◀ ▶ 띠(64×64)가 보이고 처음엔 ◀만 흐림 · ▶ 누름 = 오른쪽으로(≥ 76 px 또는 끝까지) ·
## ◀ 흐림 풀림 · Tab 사슬에 ◀ ▶가 머리줄 도구 뒤로 · ◀ Enter = 처음(0)으로
func test_long_program_shows_scroll_buttons_that_scroll_sideways() -> void:
	assert_bool(await _enter(W4_S12)).override_failure_message("puzzle did not open").is_true()
	assert_str(_screen.get_layout_mode()).is_equal("compact")
	var area: ProgramAreaView = _ed().program_area
	await _sh.frames(2)
	assert_bool(area.scroll_band.is_visible_in_tree()).override_failure_message("empty program should not show ◀ ▶").is_false()
	assert_bool(await _fill_par(W4_S12)).override_failure_message("fill failed").is_true()
	await _sh.frames(3)
	var sc: ScrollContainer = area.get_scroll()
	assert_bool(area.needs_hscroll()).override_failure_message("s12 par should be wider than the Compact program area").is_true()
	assert_bool(area.scroll_band.is_visible_in_tree()).override_failure_message("◀ ▶ band not shown").is_true()
	for b: Control in [area.scroll_left, area.scroll_right]:
		assert_bool(b.size.x >= 64.0 and b.size.y >= 64.0).override_failure_message("%s size %s" % [b.name, b.size]).is_true()
		assert_bool(area.get_global_rect().encloses(b.get_global_rect())).override_failure_message("%s outside the program area" % b.name).is_true()
	assert_vector(_chevron_dir(area.scroll_left)).is_equal(Vector2.LEFT)
	assert_vector(_chevron_dir(area.scroll_right)).is_equal(Vector2.RIGHT)
	sc.scroll_horizontal = 0
	await _sh.frames(2)
	assert_bool(area.scroll_left.dim).override_failure_message("◀ should be dim at the left end").is_true()
	assert_bool(area.scroll_right.dim).is_false()
	await _click(area.scroll_right)
	var moved: int = sc.scroll_horizontal
	var hb: HScrollBar = sc.get_h_scroll_bar()
	assert_bool(moved >= 76 or float(moved) >= hb.max_value - hb.page - 1.0).override_failure_message("▶ moved %d" % moved).is_true()
	assert_bool(area.scroll_left.dim).override_failure_message("◀ still dim after ▶").is_false()
	var chain: Array[Control] = _screen.focus_chain()
	assert_bool(chain.has(area.scroll_left) and chain.has(area.scroll_right)).override_failure_message("◀ ▶ not Tab stops").is_true()
	assert_bool(chain.find(area.scroll_left) > chain.find(area.more_button)).override_failure_message("◀ ▶ should come after ⋯").is_true()
	assert_bool(await _tab_to(area.scroll_left)).override_failure_message("Tab never reached ◀").is_true()
	for i: int in range(6):
		if sc.scroll_horizontal == 0:
			break
		await _key(KEY_ENTER)
	assert_int(sc.scroll_horizontal).override_failure_message("◀ by keyboard did not go back").is_equal(0)
	assert_object(_focus()).override_failure_message("focus left ◀").is_same(area.scroll_left)


## 머리줄 접기: s12 = 변수를 만들 수 있는 스테이지 → 접기 단추(⌃)가 머리줄에 · 누르면 변수 띠가 숨고 넘김 칸이 띠 높이 + 간격만큼 길어짐 · 꺾쇠 ⌄ ·
## 툴팁 = 펴기 · 실행 중(잠금)엔 띠가 다시 보임(지금 값) · 풀리면 다시 접힘 · 키보드 Enter로 펴기
func test_header_fold_hides_the_variables_band_but_not_during_a_run() -> void:
	assert_bool(await _enter(W4_S12)).is_true()
	assert_bool(await _fill_par(W4_S12)).is_true()
	var area: ProgramAreaView = _ed().program_area
	await _sh.frames(2)
	assert_bool(area.fold_button.is_visible_in_tree()).override_failure_message("fold button hidden on a variables stage").is_true()
	assert_bool(area.variables_band.is_visible_in_tree()).is_true()
	assert_bool(area.get_global_rect().encloses(area.fold_button.get_global_rect())).override_failure_message("fold button pushed out of the header").is_true()
	assert_bool(area.get_global_rect().encloses(area.redo_button.get_global_rect())).override_failure_message("↷ pushed out by the fold button").is_true()
	assert_vector(_chevron_dir(area.fold_button)).is_equal(Vector2.UP)
	var band_h: float = area.variables_band.size.y
	var h0: float = area.get_scroll().size.y
	await _click(area.fold_button)
	assert_bool(area.is_folded()).is_true()
	assert_bool(area.variables_band.is_visible_in_tree()).override_failure_message("band still shown when folded").is_false()
	var h1: float = area.get_scroll().size.y
	assert_float(h1 - h0).override_failure_message("scroll grew %.1f (band %.1f)" % [h1 - h0, band_h]).is_greater_equal(band_h + 12.0 - 1.0)
	assert_vector(_chevron_dir(area.fold_button)).is_equal(Vector2.DOWN)
	assert_str(area.fold_button.tooltip_text).is_equal("core.editor.header.unfold")
	_ed().set_locked(true)                                           # 실행 중 = 지금 값이 보여야 한다(REQ-BLOCK-020)
	await _sh.frames(2)
	assert_bool(area.variables_band.is_visible_in_tree()).override_failure_message("band hidden during a run").is_true()
	_ed().set_locked(false)
	await _sh.frames(2)
	assert_bool(area.variables_band.is_visible_in_tree()).override_failure_message("band did not fold back after the run").is_false()
	assert_bool(await _tab_to(area.fold_button)).override_failure_message("Tab never reached the fold button").is_true()
	await _key(KEY_ENTER)
	assert_bool(area.is_folded()).is_false()
	assert_bool(area.variables_band.is_visible_in_tree()).is_true()
	assert_object(_focus()).is_same(area.fold_button)


## 변수 없는 스테이지(W1 s04)·짧은 프로그램: 접기 단추·◀ ▶ 없음(머리줄 = 예전 그대로) · Tab 사슬에도 없음
func test_short_program_without_variables_has_no_fold_or_scroll_band() -> void:
	assert_bool(await _enter(W1_S04)).is_true()
	await _click(await _tile(&"move_forward"))
	var area: ProgramAreaView = _ed().program_area
	await _sh.frames(2)
	assert_bool(area.fold_button.is_visible_in_tree()).is_false()
	assert_bool(area.scroll_band.is_visible_in_tree()).is_false()
	assert_bool(area.variables_band.is_visible_in_tree()).is_false()
	var chain: Array[Control] = _screen.focus_chain()
	for c: Control in [area.fold_button, area.scroll_left, area.scroll_right]:
		assert_bool(chain.has(c)).override_failure_message("%s should not be a Tab stop" % c.name).is_false()


# ------------------------------------------------------------------ ② R-1 칩 말풍선 자리 · 팔레트 위 휠

## W4 s06: 변수 정하기 값 칩(−99~99 넓은 범위 — 패널 504)을 누름 → 패널이 팔레트와 안 겹침 · 화면 안 · 칩 위나 아래(칩을 안 가림) ·
## 팔레트 위 휠 = 말풍선만 닫힘 · 칩 대상 그대로(노란 점선 칸) · 팔레트 넘어감 · 그 뒤 더하기 타일 누름 = 그 칩 자리에
func test_chip_bubble_stays_off_the_palette_and_wheel_scrolls_it() -> void:
	assert_bool(await _enter(W4_S06)).is_true()
	await _click(await _tile(&"variable_set"))
	var vs: ProgramNode = _pm().get_main()[0]
	assert_str(String(vs.block_id)).is_equal("variable_set")
	var num0: ProgramNode = vs.value
	var chip: BlockView.Part = _chip(num0.node_id, "value")
	assert_object(chip).is_not_null()
	await _click(chip)
	var pop: ParamPopover = _ed().popover
	assert_bool(pop.is_open()).is_true()
	var panel: Rect2 = Rect2(pop.get_global_rect().position + pop.panel_rect().position, pop.panel_rect().size)
	var pal: Rect2 = _ed().palette_view.get_global_rect()
	var view: Rect2 = get_viewport().get_visible_rect()
	assert_bool(panel.intersects(pal)).override_failure_message("bubble %s covers the palette %s" % [panel, pal]).is_false()
	assert_bool(view.encloses(panel)).override_failure_message("bubble %s off screen %s" % [panel, view]).is_true()
	assert_bool(panel.intersects(_chip(num0.node_id, "value").get_global_rect())).override_failure_message("bubble covers its chip").is_false()
	var pscroll: ScrollContainer = _ed().palette_view.get_node(^"Column/Scroll") as ScrollContainer
	pscroll.scroll_vertical = 0
	await _sh.frames(2)
	var can_scroll: bool = pscroll.get_v_scroll_bar().max_value > pscroll.get_v_scroll_bar().page + 1.0
	await _wheel_at(pal.get_center(), MOUSE_BUTTON_WHEEL_DOWN, 3)
	assert_bool(pop.is_open()).override_failure_message("wheel over the palette did not close the bubble").is_false()
	assert_bool(_ed().is_chip_armed()).override_failure_message("wheel over the palette dropped the chip target").is_true()
	if can_scroll:
		assert_int(pscroll.scroll_vertical).override_failure_message("palette did not scroll").is_greater(0)
	var sock: BlockView.Part = _ed()._find_socket(vs.node_id, &"input:value")
	var add_tile: Control = _ed().palette_tile(&"op_add")
	assert_object(add_tile).is_not_null()
	var vis: Rect2 = pscroll.get_global_rect().intersection(add_tile.get_global_rect())
	for i: int in range(40):                                          # 아직 덜 보이면 휠로 더(누름 길 그대로 — 칩 대상은 남는다)
		if vis.size.y >= add_tile.size.y - 1.0:
			break
		await _wheel_at(pal.get_center(), MOUSE_BUTTON_WHEEL_DOWN, 1)
		add_tile = _ed().palette_tile(&"op_add")                       # (팔레트를 다시 만들었어도 — 지금 타일)
		vis = pscroll.get_global_rect().intersection(add_tile.get_global_rect())
	assert_bool(vis.has_area()).override_failure_message("op_add tile never became visible").is_true()
	assert_bool(_ed().is_chip_armed()).is_true()
	await _click_at(vis.get_center())
	var v2: ProgramNode = _pm().find_node(vs.node_id).value
	assert_str(String(v2.block_id)).override_failure_message("op_add did not go into the chip (sock %s)" % [sock]).is_equal("op_add")


# ------------------------------------------------------------------ ③ R-3 첫 말풍선 높이

## W4 s08: 이 화면에서 **처음** 여는 칩 말풍선(변수 정하기 값 — 안내 줄 있음) 높이 = 닫고 다시 연 높이(±1) · 화면 높이 안 · 안내 줄이 보임
func test_first_chip_bubble_is_as_tall_as_the_second() -> void:
	assert_bool(await _enter(W4_S08)).is_true()
	await _click(await _tile(&"variable_set"))
	var vs: ProgramNode = null
	for n: ProgramNode in _pm().get_main():
		if n.block_id == &"variable_set":
			vs = n
	assert_object(vs).is_not_null()
	var chip: BlockView.Part = _chip(vs.value.node_id, "value")
	await _click(chip)
	var pop: ParamPopover = _ed().popover
	assert_bool(pop.is_open()).is_true()
	assert_str(pop.hint_key()).override_failure_message("this chip should show the hint line").is_equal("core.editor.chip.tap_value")
	var first: Vector2 = pop.panel_rect().size
	await _key(KEY_ESCAPE)
	assert_bool(pop.is_open()).is_false()
	await _click(_chip(vs.value.node_id, "value"))
	assert_bool(pop.is_open()).is_true()
	var second: Vector2 = pop.panel_rect().size
	print("P6ED_R3 first bubble %s · second %s" % [first, second])
	assert_float(absf(first.y - second.y)).override_failure_message("first %s vs second %s" % [first, second]).is_less_equal(1.0)
	assert_float(first.y).is_less(get_viewport().get_visible_rect().size.y * 0.5)


# ------------------------------------------------------------------ ④ 변수 칩 이름 바꾸기 키보드

## W4 s07(변수 만들기 1개 — 미리 둔 변수 없음): 키보드로 「변수 만들기」 Enter → 변수 칩 Var_v1(아이가 만든 변수 — 미리 둔 변수는 이름을 못 바꾼다 ·
## locked) → Tab = 변수 칩(머리줄 도구 사슬) → Enter = 이름 고르기(지금 이름 칸) → → · Enter = 옆 이름 → 프로그램 변수 이름 · 띠 칩 글 = 새 이름 ·
## 초점 = 그 칩 · 다시 Enter → Esc = 닫기(이름 그대로), 초점 = 그 칩
func test_variable_chip_renames_by_keyboard() -> void:
	assert_bool(await _enter(W4_S07)).is_true()
	var area: ProgramAreaView = _ed().program_area
	var mk: Control = area.variables_band.get_node_or_null(^"MakeVariable") as Control
	assert_object(mk).is_not_null()
	assert_bool(await _tab_to(mk)).override_failure_message("Tab never reached 「make a variable」").is_true()
	await _key(KEY_ENTER)
	assert_int(_pm().get_variables().size()).is_equal(1)
	var v: VariableDecl = _pm().get_variables()[0]
	var chip: Control = area.variables_band.get_node_or_null(NodePath("Var_" + v.variable_id)) as Control
	assert_object(chip).override_failure_message("variable chip missing").is_not_null()
	var chain: Array[Control] = _screen.focus_chain()
	assert_bool(chain.has(chip)).override_failure_message("variable chip is not a Tab stop").is_true()
	assert_bool(chain.find(chip) > chain.find(area)).is_true()
	assert_bool(await _tab_to(chip)).override_failure_message("Tab never reached the variable chip").is_true()
	var before: String = v.label_key
	await _key(KEY_ENTER)
	var picker: NamePicker = _ed().picker
	assert_bool(picker.is_open()).override_failure_message("Enter on the variable chip opened nothing").is_true()
	assert_str(String(picker.kind)).is_equal("variable")
	var at: int = picker.keyboard_index()
	assert_str(String(picker.cells()[at].payload)).override_failure_message("picker did not start on the current name").is_equal(before)
	await _key(KEY_RIGHT)
	assert_int(picker.keyboard_index()).is_equal(at + 1)
	var want: String = String(picker.cells()[at + 1].payload)
	await _key(KEY_ENTER)
	assert_bool(picker.is_open()).is_false()
	var after: String = _pm().get_variables()[0].label_key
	assert_str(after).override_failure_message("name did not change from %s (notice %s)" % [before, _ed().last_notice_key()]).is_equal(want)
	assert_str(after).is_not_equal(before)
	var chip2: Control = area.variables_band.get_node_or_null(NodePath("Var_" + v.variable_id)) as Control
	assert_object(chip2).is_not_null()
	var drawn: Array[String] = []
	for l: Node in chip2.find_children("*", "Label", true, false):
		drawn.append((l as Label).text)
	assert_array(drawn).override_failure_message("chip draws %s" % [drawn]).contains([want])
	assert_object(_focus()).override_failure_message("focus did not come back to the chip: %s" % [_focus()]).is_same(chip2)
	await _key(KEY_ENTER)
	assert_bool(picker.is_open()).is_true()
	await _key(KEY_ESCAPE)
	assert_bool(picker.is_open()).is_false()
	assert_str(_pm().get_variables()[0].label_key).is_equal(want)
	assert_object(_focus()).override_failure_message("Esc did not return the focus to the chip: %s" % [_focus()]).is_same(chip2)


# ------------------------------------------------------------------ ⑤ 목표 요약 양

## W4 s06 resource_at_least(연료 2) — 모듈 label_key를 뺀 정의(이 시험 안 사전만): 상단 칩 툴팁 = Core 요약 + 양 · 미션 패널 칩 글 = 같은 문장 ·
## 언어를 바꾸면(en) 미션 패널 글도 "Keep at least 2 fuel"
func test_resource_goal_summary_says_the_amount() -> void:
	var st: StageDefinition = _sh.services.worlds.get_stage(W4_S06)
	var list: Array = (st.goals as Dictionary)["list"]
	var idx: int = -1
	for i: int in range(list.size()):
		if String((list[i] as Dictionary).get("type", "")) == "resource_at_least":
			idx = i
	assert_int(idx).is_greater_equal(0)
	(list[idx] as Dictionary).erase("label_key")
	var amount: int = int((list[idx] as Dictionary)["amount"])
	assert_int(amount).is_equal(2)
	assert_bool(await _enter(W4_S06)).is_true()
	var key: String = "core.goal.resource_at_least.summary"
	var expect: String = TranslationServer.translate(key).format({"amount": amount})
	assert_str(expect).contains("2")
	assert_str(expect).not_contains("{amount}")
	var chips: Array[Button] = _screen.top_bar.get_goal_chips()
	assert_int(chips.size()).is_greater(idx)
	assert_str(chips[idx].tooltip_text).override_failure_message("top chip tooltip").is_equal(expect)
	_screen.top_bar.mission_pressed.emit()
	await _sh.idle(3)
	var panel: MissionPanel = _find_panel(get_tree().root)
	assert_object(panel).is_not_null()
	var gchip: Node = panel.find_child("Goal%d" % idx, true, false)
	assert_object(gchip).is_not_null()
	var labels: Array[Node] = gchip.find_children("*", "Label", true, false)
	assert_str((labels[0] as Label).text).override_failure_message("mission panel goal text").is_equal(expect)
	var loc: LocalizationManager = _sh.services.localization
	var was: String = loc.get_locale()
	var other: String = "en" if was != "en" else "ko"
	loc.set_locale(other)
	await _sh.frames(2)
	var expect2: String = TranslationServer.translate(key).format({"amount": amount})
	assert_str(expect2).is_not_equal(expect)
	assert_str((labels[0] as Label).text).override_failure_message("mission panel text after the locale change").is_equal(expect2)
	assert_str(_screen.top_bar.get_goal_chips()[idx].tooltip_text).is_equal(expect2)
	loc.set_locale(was)
	await _sh.frames(2)


static func _find_panel(n: Node) -> MissionPanel:
	if n is MissionPanel and n.is_inside_tree():
		return n as MissionPanel
	for c: Node in n.get_children():
		var found: MissionPanel = _find_panel(c)
		if found != null:
			return found
	return null
