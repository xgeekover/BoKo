extends GdUnitTestSuite
## (Core PATCH 0.2.2 — P5-F2, 계획 ID 없음) 편집기 키보드·칩 길을 **실제 셸 퍼즐 화면 + 실제 모듈 + 실제 입력**(Viewport.push_input 키·마우스)으로 본다.
## 단언 = 그려진 값(칩·알약 노드 · 초점 · 노란 점선 칩) · 실제 목적지(프로그램 자리) · 키보드 길(초점이 실제로 옮겨 감).
##   ① RA-03·RB-07 + Queen D-103 ③ 칩 삽입 대상의 수명(W1 모험섬 s04 — 0.2.1에서 바뀐 W1 동작을 되돌림): 칩을 열었다 Esc = 다음 탭이 끝에 ·
##      말풍선이 열린 채 문장 타일 = 칩을 열기 전 자리(끝) · 바깥 누름 = 같음 · 키보드(선택 → Enter → Esc → 팔레트 Enter) = 선택 뒤 자리.
##   ② RB-05 C2c 말풍선 Tab 방향(칩 3개 문장 — 변수 정하기 = 연료 + 숫자: 이름 · 왼쪽 · 오른쪽): Tab = 다음 칩(끝 → 처음) · Shift+Tab = 팔레트로
##      (칩 대상 그대로 — 값 블록 Enter = 그 칩 자리).
##   ③ RB-02 알약 키보드 빼기(W4 s05): 키만으로 칩 자리에 변수 알약 넣기 → 그 문장 Enter = 알약 이름 칩 → Delete = 알약 빼기 → 칩이 숫자(1)로 ·
##      ◇ 칸(W4 s12 만약 + 감지): 칩 없는 문장 Enter = 알약 선택 → Delete = ◇ 빈칸.
##   ④ RB-01 머리줄 도구 키보드 길(W4 s07 — 프리셋 변수 없음): Tab = 「변수 만들기」 → Enter = 변수 하나(초점 잃지 않음) · 꺼진 변수 타일도 ↑↓로
##      닿고 Enter = 이유 말풍선 · ⋯ Tab → Enter = 「모두 지우기」에 초점 → Esc = 닫고 ⋯로.
##   ⑤ RB-06 긴 프로그램 넘김(W4 s12 Compact 1280×720 — 기준 해답을 편집 연산으로 채움, R-β measure 꼴): 칩을 누르면 그 칩이 넘김 칸 안에 다 보인다
##      (전: 처음 노출 % 기록) · 프로그램 영역 넘김 막대 두께 = 테마 값 24. 채우기 = ProgramFill(tests/support — 제품 편집 연산만).
## **실물**: 셸 전부·실제 4월드 모듈·StageManager·CodingEditorScreen·BlockEditor·ParamPopover·NamePicker·PaletteView. **대역**: TestServices(InMemory 저장 ·
##   FakeClock). 잠금 = 개발 잠금 무시(StageManager.allow_locked — test_p5_f1_chip_tap_target.gd와 같음). ⑤의 채우기만 편집 연산(입력 길 판정 아님).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W1_S04: StringName = &"adventure_island.s04"
const W4_S05: StringName = &"space_adventure.s05"
const W4_S06: StringName = &"space_adventure.s06"
const W4_S07: StringName = &"space_adventure.s07"
const W4_S12: StringName = &"space_adventure.s12"
const TAB_MAX: int = 40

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


# ------------------------------------------------------------------ 도우미(test_p5_f1_chip_tap_target.gd와 같은 꼴)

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


func _palette_key_to(block_id: StringName) -> bool:
	var pv: PaletteView = _ed().palette_view
	var want: Control = _ed().palette_tile(block_id)
	for i: int in range(pv.tiles.size() * 2):
		if pv.keyboard_tile() == want:
			return true
		var target: int = pv.tiles.find(want as BlockView.Part)
		await _key(KEY_DOWN if pv.keyboard_index < target else KEY_UP)
	return pv.keyboard_tile() == want


func _select_key_to(node_id: String) -> bool:
	for i: int in range(16):
		if _ed().selected_node_id() == node_id:
			return true
		await _key(KEY_DOWN)
	return _ed().selected_node_id() == node_id


func _chip(node_id: String, input_name: String) -> BlockView.Part:
	var head: Control = _ed().block_head(node_id)
	var c: BlockView.Part = head.get_node_or_null(NodePath("Chip_" + input_name)) as BlockView.Part if head != null else null
	if c != null:
		return c
	for p: Variant in _ed()._ctx.parts:                            # 미리 채운 숫자(value_number)는 칩 조각만 그린다(머리 없음)
		var part: BlockView.Part = p as BlockView.Part
		if is_instance_valid(part) and part.role == &"chip" and part.node_id == node_id and String(part.param) == input_name:
			return part
	return null


func _cur() -> String:
	var c: SlotAddress = _pm().get_cursor()
	return "%s/%s/%d" % [c.parent_id, String(c.slot), c.index]


func _ids(list: Array[ProgramNode]) -> Array[String]:
	var out: Array[String] = []
	for n: ProgramNode in list:
		out.append("%s:%s" % [n.node_id, String(n.block_id)])
	return out


## 팔레트 타일을 눌러 main 끝에 문장 둘(n1 · n2 앞으로 가기)을 넣는다 — 커서 = main 끝
func _two_forwards() -> Array[String]:
	await _click(await _tile(&"move_forward"))
	await _click(await _tile(&"move_forward"))
	var ids: Array[String] = []
	for n: ProgramNode in _pm().get_main():
		ids.append(n.node_id)
	return ids


# ------------------------------------------------------------------ ① W1 칩 삽입 대상의 수명(RA-03·RB-07 · D-103 ③)

## W1 꼴 팔레트(앞으로 가기 칸 수 = 식을 받는 칩): 첫 블록 칩을 누르고 Esc로 닫기만 = 커서는 칩을 열기 전 자리(main 끝) → 다음 탭은 **끝에**
## (0.2.1: 첫 블록 바로 뒤 — R-α 실측 `n1 · n3 · n2`)
func test_w1_chip_then_escape_keeps_the_next_tap_at_the_end() -> void:
	assert_bool(await _enter(W1_S04)).override_failure_message("puzzle did not open").is_true()
	var ids: Array[String] = await _two_forwards()
	assert_int(ids.size()).is_equal(2)
	assert_str(_cur()).is_equal("/main/2")
	await _click(_chip(ids[0], "steps"))
	assert_bool(_ed().popover.is_open()).is_true()
	assert_str(_cur()).override_failure_message("opening the chip should aim at it (0.2.1 CD-2)").is_equal("%s/input:steps/-1" % ids[0])
	assert_bool(_chip(ids[0], "steps").cursor_on).is_true()
	await _key(KEY_ESCAPE)
	assert_bool(_ed().popover.is_open()).is_false()
	assert_str(_cur()).override_failure_message("Esc should put the cursor back where it was").is_equal("/main/2")
	assert_bool(_ed().is_chip_target_alive()).is_false()
	await _click(await _tile(&"turn_right"))
	var main: Array[String] = _ids(_pm().get_main())
	assert_array(main).override_failure_message("tap after Esc: %s" % [main]).is_equal(["%s:move_forward" % ids[0], "%s:move_forward" % ids[1],
			"n3:turn_right"])


## 말풍선이 열린 채 **문장** 타일 = 말풍선을 닫고 칩을 열기 전 자리(끝)에 넣기(0.2.1: 그 칩 문장 뒤) · 바깥(프로그램 영역 시작 발판) 누름 = 닫기만, 커서 = 끝
func test_w1_statement_tile_with_the_bubble_open_goes_to_the_old_place() -> void:
	assert_bool(await _enter(W1_S04)).is_true()
	var ids: Array[String] = await _two_forwards()
	await _click(_chip(ids[0], "steps"))
	assert_bool(_ed().popover.is_open()).is_true()
	await _click(await _tile(&"turn_right"))                       # 말풍선이 열린 채 — 한 번 누름 = 닫고 넣기
	assert_bool(_ed().popover.is_open()).is_false()
	assert_array(_ids(_pm().get_main())).is_equal(["%s:move_forward" % ids[0], "%s:move_forward" % ids[1], "n3:turn_right"])
	assert_str(_cur()).is_equal("/main/3")
	# 바깥 누름(프로그램 영역 끝 발판 — 말풍선 받개가 먼저 받는다, 말풍선은 칩 위에 뜬다) = 닫기, 커서는 열기 전 자리
	await _click(_chip(ids[1], "steps"))
	assert_str(_cur()).is_equal("%s/input:steps/-1" % ids[1])
	assert_bool(_ed().popover.panel_rect().has_point(_ed().program_area.end_tile.get_global_rect().get_center()
			- _ed().popover.get_global_rect().position)).override_failure_message("the bubble covers the end tile").is_false()
	await _click(_ed().program_area.end_tile)
	assert_bool(_ed().popover.is_open()).is_false()
	assert_str(_cur()).override_failure_message("outside press should put the cursor back").is_equal("/main/3")


## 키보드: ↓ 선택(커서 = 그 블록 뒤) → Enter = 첫 칩(커서 = 칩) → Esc = **선택 뒤 자리**로 → (Tab) 팔레트 Enter = 그 자리에
func test_w1_keyboard_chip_escape_returns_to_the_selection_place() -> void:
	assert_bool(await _enter(W1_S04)).is_true()
	var ids: Array[String] = await _two_forwards()
	var area: ProgramAreaView = _ed().program_area
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(ids[0])).is_true()
	assert_str(_cur()).is_equal("/main/1")
	await _key(KEY_ENTER)
	assert_bool(_ed().popover.is_open()).is_true()
	assert_str(_cur()).is_equal("%s/input:steps/-1" % ids[0])
	await _key(KEY_ESCAPE)
	assert_str(_cur()).is_equal("/main/1")
	assert_object(_focus()).is_same(area)
	assert_bool(await _tab_to(_ed().palette_view)).is_true()
	assert_bool(await _palette_key_to(&"turn_right")).is_true()
	await _key(KEY_ENTER)
	assert_array(_ids(_pm().get_main())).is_equal(["%s:move_forward" % ids[0], "n3:turn_right", "%s:move_forward" % ids[1]])


# ------------------------------------------------------------------ ② RB-05 C2c 말풍선 Tab 방향(칩 3개)

## 변수 정하기(연료) = 더하기(숫자 · 숫자) — 칩 3개(이름 · 왼쪽 · 오른쪽). Tab = 다음(왼쪽 → 오른쪽 → 이름 → 왼쪽) · 왼쪽에서 Shift+Tab = **팔레트**
## (오른쪽·이름이 아님 — 방향이 갈린다) · 칩 대상(왼쪽 숫자 자리) 그대로 → 변수 Enter = 왼쪽 숫자를 알약으로 바꿔 끼움
func test_bubble_tab_goes_forward_and_shift_tab_goes_to_the_palette() -> void:
	assert_bool(await _enter(W4_S06)).is_true()
	await _click(await _tile(&"variable_set"))
	var vs: ProgramNode = _pm().get_main()[0]
	assert_str(String(vs.block_id)).is_equal("variable_set")
	var num0: ProgramNode = vs.value
	await _click(_chip(num0.node_id, "value"))                     # 미리 채운 숫자 칩 = 그 식 자리(바꿔 끼우기)
	assert_bool(_ed().popover.is_open()).is_true()
	await _key(KEY_TAB, true)                                       # 말풍선 → 팔레트(Compact — 말풍선 패널이 팔레트 타일을 덮을 수 있어 키로)
	assert_bool(await _palette_key_to(&"op_add")).is_true()
	await _key(KEY_ENTER)
	var add: ProgramNode = _pm().find_node(vs.node_id).value
	assert_str(String(add.block_id)).override_failure_message("op_add did not replace the number").is_equal("op_add")
	var left: ProgramNode = add.left
	var right: ProgramNode = add.right
	assert_object(left).is_not_null()
	assert_object(right).is_not_null()
	var area: ProgramAreaView = _ed().program_area
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(vs.node_id)).is_true()
	await _key(KEY_ENTER)
	assert_bool(_ed().picker.is_open()).override_failure_message("Enter should open the name chip first").is_true()
	await _key(KEY_TAB)
	assert_str(_ed().popover.node_id).override_failure_message("Tab from the name chip").is_equal(left.node_id)
	await _key(KEY_TAB)
	assert_str(_ed().popover.node_id).override_failure_message("Tab from the left chip should go to the right chip").is_equal(right.node_id)
	await _key(KEY_TAB)
	assert_bool(_ed().picker.is_open()).override_failure_message("Tab at the last chip should wrap to the first").is_true()
	await _key(KEY_TAB)
	assert_str(_ed().popover.node_id).is_equal(left.node_id)
	assert_str(_cur()).is_equal("%s/left/-1" % add.node_id)
	await _key(KEY_TAB, true)                                       # 왼쪽(가운데 칩)에서 Shift+Tab
	assert_bool(_ed().popover.is_open()).override_failure_message("Shift+Tab opened another chip: %s" % _ed().popover.node_id).is_false()
	assert_bool(_ed().picker.is_open()).override_failure_message("Shift+Tab went back to the name chip").is_false()
	assert_object(_focus()).override_failure_message("Shift+Tab did not go to the palette").is_same(_ed().palette_view)
	assert_str(_cur()).override_failure_message("the chip stopped being the target").is_equal("%s/left/-1" % add.node_id)
	var sock: BlockView.Part = _ed()._find_socket(add.node_id, &"left")      # 미리 채운 숫자 = 그 식 칸(칩을 담은 칸)이 노란 점선
	assert_bool(sock != null and sock.cursor_on).override_failure_message("the target slot is not drawn as the insert place").is_true()
	assert_bool(await _palette_key_to(&"value_variable")).is_true()
	await _key(KEY_ENTER)
	var l2: ProgramNode = (_pm().find_node(vs.node_id).value as ProgramNode).left
	assert_str(String(l2.block_id)).override_failure_message("the left number was not replaced").is_equal("value_variable")
	assert_str(String((_pm().find_node(vs.node_id).value as ProgramNode).right.block_id)).is_equal("value_number")
	# 팔레트를 떠나면(Tab) 칩 고르기 끝 — 다시 Shift+Tab으로 팔레트에 와도 대상 없음
	assert_bool(_ed().is_chip_target_alive()).is_false()


# ------------------------------------------------------------------ ③ RB-02 알약 키보드 빼기

## 키만: 앞으로 가기 넣기 → 선택 → Enter(칸 수 칩) → Shift+Tab → 변수 Enter = 칩 자리에 알약 → 다시 선택 → Enter = **알약 이름 칩**(이름 고르기) →
## Delete = 알약 빼기 → 칩이 숫자 1로(그려진 칩 글) · 초점 = 프로그램 영역 · 되돌리기 = 알약 다시
func test_keyboard_puts_and_removes_a_pill_in_a_chip() -> void:
	assert_bool(await _enter(W4_S05)).is_true()
	var pv: PaletteView = _ed().palette_view
	var area: ProgramAreaView = _ed().program_area
	assert_bool(await _tab_to(pv)).is_true()
	assert_bool(await _palette_key_to(&"move_forward")).is_true()
	await _key(KEY_ENTER)
	var mf: String = _pm().get_main()[0].node_id
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(mf)).is_true()
	await _key(KEY_ENTER)
	assert_bool(_ed().popover.is_open()).is_true()
	await _key(KEY_TAB, true)
	assert_bool(await _palette_key_to(&"value_variable")).is_true()
	await _key(KEY_ENTER)
	var pill: Variant = _pm().find_node(mf).params.get("steps", null)
	assert_bool(pill is ProgramNode).override_failure_message("the pill did not go in: %s" % str(pill)).is_true()
	assert_object(_chip(mf, "steps")).is_null()
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(mf)).is_true()
	await _key(KEY_ENTER)
	assert_bool(_ed().picker.is_open()).override_failure_message("Enter on a statement whose chip holds a pill opened nothing").is_true()
	await _key(KEY_DELETE)
	assert_bool(_ed().picker.is_open()).is_false()
	assert_object(_pm().find_node(mf)).override_failure_message("Delete removed the whole statement").is_not_null()
	assert_bool(_pm().find_node(mf).params.get("steps", null) is ProgramNode).override_failure_message("the pill is still there").is_false()
	var chip: BlockView.Part = _chip(mf, "steps")
	assert_object(chip).override_failure_message("the number chip did not come back").is_not_null()
	assert_str((chip.get_child(0) as Label).text).is_equal("1")
	assert_object(_focus()).is_same(area)
	assert_bool(_pm().undo()).is_true()
	await _sh.frames(2)
	assert_bool(_pm().find_node(mf).params.get("steps", null) is ProgramNode).is_true()


## ◇ 칸 알약(칩 없음): 만약 + 감지(아이템 위?) → 만약 선택 → Enter = 그 알약 선택 → Delete = ◇ 빈칸(만약은 남음) · 숫자 칩 문장에서 Delete(말풍선) =
## 아무 일 없음(문장에 바로 붙은 칩 — 알약 아님)
func test_keyboard_selects_and_removes_a_condition_pill() -> void:
	assert_bool(await _enter(W4_S12)).is_true()
	await _click(await _tile(&"if"))
	var iff: ProgramNode = _pm().get_main()[0]
	assert_str(String(iff.block_id)).is_equal("if")
	await _click(await _tile(&"sense_item"))                        # 커서 = 빈 ◇(ED-CUR2) → 그 칸에
	assert_object(_pm().find_node(iff.node_id).condition).override_failure_message("sense did not go into the condition").is_not_null()
	var cond: String = _pm().find_node(iff.node_id).condition.node_id
	var area: ProgramAreaView = _ed().program_area
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(iff.node_id)).is_true()
	await _key(KEY_ENTER)
	assert_str(_ed().selected_node_id()).override_failure_message("Enter did not select the condition pill").is_equal(cond)
	await _key(KEY_DELETE)
	assert_object(_pm().find_node(iff.node_id)).is_not_null()
	assert_object(_pm().find_node(iff.node_id).condition).override_failure_message("the condition pill is still there").is_null()
	# 숫자 칩 문장(앞으로 가기) 말풍선 Delete = 아무 일 없음
	await _click(await _tile(&"move_forward"))
	var mf: ProgramNode = null
	for n: ProgramNode in _pm().get_main():
		if n.block_id == &"move_forward":
			mf = n
	assert_object(mf).is_not_null()
	if mf == null:
		return
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(mf.node_id)).is_true()
	await _key(KEY_ENTER)
	assert_bool(_ed().popover.is_open()).is_true()
	await _key(KEY_DELETE)
	assert_object(_pm().find_node(mf.node_id)).override_failure_message("Delete in a statement chip removed the statement").is_not_null()


# ------------------------------------------------------------------ ④ RB-01 머리줄 도구 키보드 길

## W4 s07(프리셋 없음): 변수 타일은 꺼져 있지만 ↑↓로 닿고 Enter = 이유 말풍선 · Tab = 「변수 만들기」(머리줄 도구 — 프로그램 영역 다음) → Enter = 변수
## 하나(띠에 v1 · 변수 타일 켜짐) · 초점을 잃지 않음 · ⋯ = Tab → Enter = 「모두 지우기」에 초점 → Esc = 닫고 ⋯로 → Enter·Enter = 확인 대화 상자
func test_header_tools_are_reachable_by_keyboard() -> void:
	assert_bool(await _enter(W4_S07)).is_true()
	var pv: PaletteView = _ed().palette_view
	var area: ProgramAreaView = _ed().program_area
	var tile: BlockView.Part = _ed().palette_tile(&"variable_set") as BlockView.Part
	assert_bool((tile.payload as PaletteItem).enabled).is_false()
	assert_bool(await _tab_to(pv)).is_true()
	assert_bool(await _palette_key_to(&"variable_set")).override_failure_message("↑↓ skipped the off variable tile").is_true()
	await _key(KEY_ENTER)
	assert_str(_ed().last_notice_key()).override_failure_message("Enter on an off tile showed no reason").is_equal(
			(tile.payload as PaletteItem).disabled_reason_key)
	assert_int(_pm().get_main().size()).is_equal(0)
	var mk: Control = area.variables_band.get_node_or_null(^"MakeVariable") as Control
	assert_object(mk).is_not_null()
	assert_bool(await _tab_to(mk)).override_failure_message("Tab never reached 「make a variable」").is_true()
	assert_bool(_screen.focus_chain().find(mk) > _screen.focus_chain().find(area)).override_failure_message("header tools come after the program area").is_true()
	await _key(KEY_ENTER)
	assert_int(_pm().get_variables().size()).override_failure_message("Enter did not make a variable").is_equal(1)
	assert_object(area.variables_band.get_node_or_null(^"Var_v1")).is_not_null()
	assert_bool(((_ed().palette_tile(&"variable_set") as BlockView.Part).payload as PaletteItem).enabled).is_true()
	var f: Control = _focus()
	assert_bool(f != null and (f == area or f.name == "MakeVariable")).override_failure_message("focus was lost: %s" % [f]).is_true()
	# ⋯ 메뉴
	assert_bool(await _tab_to(area.more_button)).override_failure_message("Tab never reached ⋯").is_true()
	await _key(KEY_ENTER)
	var menu: Control = _ed().more_menu()
	assert_bool(menu.visible).is_true()
	assert_str(String(_focus().name)).override_failure_message("the menu item did not get the focus").is_equal("ClearAll")
	await _key(KEY_ESCAPE)
	assert_bool(menu.visible).is_false()
	assert_object(_focus()).is_same(area.more_button)
	await _key(KEY_ENTER)
	await _key(KEY_ENTER)
	assert_str(String(_sh.ui().top_screen_id())).override_failure_message("Enter on 「clear all」 did not ask").is_equal("confirm")
	await _key(KEY_ESCAPE)
	await _sh.frames(3)


# ------------------------------------------------------------------ ⑤ RB-06 긴 프로그램 넘김

## W4 s12 Compact: 기준 해답을 편집 연산으로 채우고(입력 길 판정 아님) 칩마다 — 처음 노출 %(보고 줄) → 그 칩을 누르면(실제 클릭 — 보이는 부분) 넘김 칸
## 안에 98 % 이상 · 첫 문장 값 칩(바꿔야 하는 6 — R-β: 처음 36 %) 포함. 넘김 막대 두께 = UiTokens.PROGRAM_SCROLLBAR(24)
func test_long_program_chips_scroll_into_view_when_chosen() -> void:
	assert_bool(await _enter(W4_S12)).is_true()
	var sol: Dictionary = {}
	for r: Variant in _sh.services.worlds.get_stage(W4_S12).reference_solutions():
		if String((r as Dictionary).get("solution_id", "")) == "par":
			sol = (r as Dictionary)["program"]
	assert_dict(sol).is_not_empty()
	var filled: Result = ProgramFill.fill(_pm(), sol)
	assert_bool(filled.ok).override_failure_message("fill: %s" % [filled.error.code if filled.error != null else ""]).is_true()
	await _sh.frames(4)
	var area: ProgramAreaView = _ed().program_area
	var vb: VScrollBar = area.get_scroll().get_v_scroll_bar()
	var hb: HScrollBar = area.get_scroll().get_h_scroll_bar()
	assert_float(vb.get_combined_minimum_size().x).override_failure_message("v bar %s" % vb.get_combined_minimum_size()).is_greater_equal(float(UiTokens.PROGRAM_SCROLLBAR))
	assert_float(hb.get_combined_minimum_size().y).is_greater_equal(float(UiTokens.PROGRAM_SCROLLBAR))
	var chips: Array[BlockView.Part] = _chips_in(area)
	assert_int(chips.size()).override_failure_message("chips %d" % chips.size()).is_greater_equal(8)
	var report: Array[String] = []
	var bad: Array[String] = []
	for c: BlockView.Part in chips:
		var key: String = "%s.%s" % [c.node_id, String(c.param)]
		area.get_scroll().scroll_vertical = 0
		area.get_scroll().scroll_horizontal = 0
		await _sh.frames(2)
		var c2: BlockView.Part = _find_chip(key)
		var before: float = _exposed(c2)
		var vis: Rect2 = _visible_part(c2)
		if vis.has_area():
			await _click_at(vis.get_center())
		else:
			_ed()._open_for_part(c2)                                  # 다 가려진 칩 = 키보드 Tab 고리로 닿는 꼴(누를 수 없음)
			await _sh.frames(3)
		await _sh.frames(2)
		var c3: BlockView.Part = _find_chip(key)
		var after: float = _exposed(c3)
		report.append("%s %d%%→%d%%" % [key, roundi(before * 100.0), roundi(after * 100.0)])
		if after < 0.98:
			bad.append("%s %d%%" % [key, roundi(after * 100.0)])
		_ed().popover.close()                                      # 다음 칩 재기 전에 닫기(이 시험의 대상 아님)
		_ed().picker.close()
		await _sh.frames(2)
	print("P5F2_RB06 s12 chips exposure (first → chosen): %s" % ", ".join(report))
	assert_array(bad).override_failure_message("chosen chips still not fully visible: %s" % [bad]).is_empty()


## 프로그램 넘김 칸 안 칩·이름 칩(그려진 나무 — 머리 줄 차례)
func _chips_in(area: ProgramAreaView) -> Array[BlockView.Part]:
	var out: Array[BlockView.Part] = []
	for n: Node in area.content().find_children("*", "", true, false):
		var part: BlockView.Part = n as BlockView.Part
		if part != null and (part.role == &"chip" or part.role == &"name_chip") and part.is_visible_in_tree():
			out.append(part)
	return out


func _find_chip(key: String) -> BlockView.Part:
	for part: BlockView.Part in _chips_in(_ed().program_area):
		if "%s.%s" % [part.node_id, String(part.param)] == key:
			return part
	return null


## 넘김 칸(막대 뺀 보이는 칸)과 칩 사각형의 겹친 부분(전역)
func _visible_part(c: Control) -> Rect2:
	var sc: ScrollContainer = _ed().program_area.get_scroll()
	var view: Rect2 = sc.get_global_rect()
	if sc.get_v_scroll_bar().visible:
		view.size.x -= sc.get_v_scroll_bar().size.x
	if sc.get_h_scroll_bar().visible:
		view.size.y -= sc.get_h_scroll_bar().size.y
	return view.intersection(c.get_global_rect()) if c != null else Rect2()


func _exposed(c: Control) -> float:
	if c == null:
		return 0.0
	var r: Rect2 = c.get_global_rect()
	var area: float = r.get_area()
	return _visible_part(c).get_area() / area if area > 0.0 else 0.0


# ------------------------------------------------------------------ ⑥ Queen Q-F2-5 · Q-F2-3

## (Q-F2-5 important — 키보드 막다른 곳) ↑↓ 맨 위 정지점 = 🚩 시작 발판: 함수를 먼저 만들고 그 몸통에 넣은 뒤(커서 = 함수 몸통) ↑로 시작 발판을 고르면
## 커서 = 빈 main 처음 → 팔레트 Enter = main에 · 시작 발판이 고른 모습(흰 테두리) · 블록이 있으면 ↑(첫 블록에서) = 시작 발판 → Enter = 첫 블록 **앞**에 ·
## Esc = 고름 풀기
func test_up_reaches_the_start_tile_and_an_empty_main() -> void:
	assert_bool(await _enter(W4_S12)).is_true()
	var pv: PaletteView = _ed().palette_view
	var area: ProgramAreaView = _ed().program_area
	assert_bool(await _tab_to(pv)).is_true()
	assert_bool(await _palette_key_to(&"function_define")).is_true()
	await _key(KEY_ENTER)
	assert_int(_pm().get_functions().size()).is_equal(1)
	var fid: String = _pm().get_functions()[0].node_id
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(fid)).is_true()
	await _key(KEY_RIGHT)                                           # 함수 몸통 안
	assert_str(_cur()).is_equal("%s/body/0" % fid)
	assert_bool(await _tab_to(pv)).is_true()
	assert_bool(await _palette_key_to(&"turn_right")).is_true()
	await _key(KEY_ENTER)
	assert_int(_pm().get_functions()[0].body.size()).is_equal(1)
	assert_int(_pm().get_main().size()).is_equal(0)
	assert_bool(await _tab_to(area)).is_true()
	for i: int in range(6):
		if _ed().is_start_picked():
			break
		await _key(KEY_UP)
	assert_bool(_ed().is_start_picked()).override_failure_message("↑ never reached the start tile (cursor %s)" % _cur()).is_true()
	assert_str(_cur()).is_equal("/main/0")
	assert_str(_ed().selected_node_id()).is_equal("")
	assert_bool(area.start_tile.selected).override_failure_message("the start tile is not drawn as picked").is_true()
	assert_bool(await _tab_to(pv)).is_true()
	assert_bool(await _palette_key_to(&"move_forward")).is_true()
	await _key(KEY_ENTER)
	assert_array(_ids(_pm().get_main()).map(func(x: String) -> String: return x.get_slice(":", 1))).is_equal(["move_forward"])
	assert_bool(_ed().is_start_picked()).is_false()
	assert_bool(area.start_tile.selected).is_false()
	# 블록이 있으면: 첫 블록에서 ↑ = 시작 발판 → 그 앞에
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(_pm().get_main()[0].node_id)).is_true()
	await _key(KEY_UP)
	assert_bool(_ed().is_start_picked()).is_true()
	await _key(KEY_ESCAPE)
	assert_bool(_ed().is_start_picked()).override_failure_message("Esc did not unpick the start tile").is_false()
	await _key(KEY_DOWN)                                            # 선택 없음 → ↓ = 첫 블록 → ↑ = 시작 발판
	await _key(KEY_UP)
	assert_bool(_ed().is_start_picked()).is_true()
	assert_bool(await _tab_to(pv)).is_true()
	assert_bool(await _palette_key_to(&"jump")).is_true()
	await _key(KEY_ENTER)
	assert_str(String(_pm().get_main()[0].block_id)).override_failure_message("did not go before the first block: %s" % [_ids(_pm().get_main())]).is_equal("jump")


## (Q-F2-3) 이름 고르기 격자 키보드: 함수 정의 선택 → Enter = 이름 칩(이름 고르기 — 지금 이름 칸이 고른 칸) → → → = 둘째 다음 칸 · ↓ = 한 줄 아래 ·
## ↑ = 다시 위 · Enter = 그 이름으로(그려진 이름 · 함수 정의 label_key) · 닫힘 · 초점 = 프로그램 영역
func test_name_picker_grid_moves_and_chooses_by_keys() -> void:
	assert_bool(await _enter(W4_S12)).is_true()
	var area: ProgramAreaView = _ed().program_area
	assert_bool(await _tab_to(_ed().palette_view)).is_true()
	assert_bool(await _palette_key_to(&"function_define")).is_true()
	await _key(KEY_ENTER)
	var f: ProgramNode = _pm().get_functions()[0]
	var before: String = str(f.params.get("label_key", ""))
	var start: int = ProgramModel.FUNC_LABELS.find(before)
	assert_int(start).is_greater_equal(0)
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(f.node_id)).is_true()
	await _key(KEY_ENTER)
	var pk: NamePicker = _ed().picker
	assert_bool(pk.is_open()).override_failure_message("Enter on the function did not open its name").is_true()
	assert_int(pk.keyboard_index()).override_failure_message("the current name is not the picked cell").is_equal(start)
	assert_bool(pk.cells()[start].selected).is_true()
	await _key(KEY_RIGHT)
	await _key(KEY_RIGHT)
	assert_int(pk.keyboard_index()).is_equal(start + 2)
	await _key(KEY_DOWN)
	assert_int(pk.keyboard_index()).is_equal(start + 2 + NamePicker.COLUMNS)
	await _key(KEY_UP)
	assert_int(pk.keyboard_index()).is_equal(start + 2)
	assert_bool(pk.cells()[start + 2].selected and not pk.cells()[start].selected).is_true()
	await _key(KEY_ENTER)
	assert_bool(pk.is_open()).is_false()
	assert_str(str(_pm().get_functions()[0].params.get("label_key", ""))).override_failure_message("Enter did not choose the name").is_equal(
			ProgramModel.FUNC_LABELS[start + 2])
	assert_object(_focus()).is_same(area)
