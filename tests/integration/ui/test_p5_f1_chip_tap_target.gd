extends GdUnitTestSuite
## (Core PATCH 0.2.1 — P5-F1, 계획 ID 없음) **CD-1 · CD-2 · CD-4**를 실제 셸 퍼즐 화면 + 실제 W4 모듈(`modules/space_adventure` s05 — 프리셋 변수
## v1 처음 1 · 기준 해답 `repeat_times(7){ move_forward(steps = 변수) · turn_right · variable_change v1 }`) + **실제 입력**(Viewport.push_input 마우스·키)으로 본다.
## 단언 = 그려진 값(변수 띠 글 · 칩/알약 노드 · 말풍선 안내 줄 · 단추 사각형) · 실제 목적지(프로그램 자리 · 저장된 별) · 키보드 길(초점이 실제로 옮겨 감).
##   CD-1: 스테이지를 열면 변수 띠에 v1 "= 1" · 변수 타일이 켜져 있다(전에는 「변수 만들기」만 · 타일 꺼짐 "Make a variable first").
##   CD-4: 「변수 만들기」 사각형 ≥ 64×64(UX-A01 판정 몸통 — 보조 그룹 아님).
##   CD-2: 칩을 누르면 그 입력 자리가 탭 삽입 대상(노란 점선 = 칩) · 말풍선 안내 한 줄 · 그때 팔레트 변수 타일 **한 번** 누름 = 칩 자리에 알약(끌기 없음)
##     → 기준 해답을 누르기만으로 만들어 실행하면 ★3 저장 · 키보드만(Enter·Esc·Tab·↑↓)으로 같은 자리에 넣기 · 말풍선 안 Tab = 같은 문장의 다음 칩 ·
##     알약을 빼면 칩이 숫자로 돌아온다.
## (Core 0.2.2 — Queen D-103 ③, P5-F2가 고침) 칩 삽입 대상은 칩이 "골라진 동안"만: 값 블록 없이 말풍선을 닫으면(Esc) 커서는 칩을 열기 전 자리로 —
##   키보드 길은 말풍선 → Shift+Tab(팔레트로 — 닫기가 아님, 칩 대상 그대로) → 값 블록 Enter. 말풍선 안 Shift+Tab은 "앞 칩"이 아니라 팔레트(Tab = 다음 칩,
##   끝 → 처음). 0.2.1 판 단언("Esc 뒤에도 커서가 칩에")은 이 결정으로 바뀌었다.
## **실물**: 셸 전부(App.boot·SceneManager PUZZLE·UIManager)·실제 4월드 모듈·StageManager(빈 프로그램 = 프리셋)·평가 사슬·SaveManager·CodingEditorScreen·
##   BlockEditor·ParamPopover·NamePicker·PaletteView·ExecutionController. **대역**: TestServices(InMemory 저장·FakeClock). 잠금 = 개발 잠금 무시
##   (StageManager.allow_locked — MODULE_SYSTEM §8.1 `--unlock-all`과 같은 길: 앞 월드를 끝낸 저장을 만들지 않으려고).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const S05: StringName = &"space_adventure.s05"
const WAIT_MAX_MS: int = 30000
const TAB_MAX: int = 40

var _sh: ShellFixture = null
var _screen: CodingEditorScreen = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 3.0)


func after_test() -> void:
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 1.0)
	_sh.services.stage_manager.allow_locked = false
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

## 시험 씬 → 퍼즐(실제 GameManager.enter_stage · StageManager.open_stage). 새 블록 카드가 뜨지 않게 모든 블록을 본 아이
func _enter(stage_id: StringName) -> bool:
	var all: Array = []
	for d: BlockDefinition in _sh.services.blocks.get_all():
		all.append(String(d.block_id))
	_sh.services.save.get_data().ui_state["seen_blocks"] = all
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


## 팔레트 타일(넘김 영역 밖이면 보이게 넘긴 뒤 — 사람이 넘겨 보는 것과 같은 자리)
func _tile(block_id: StringName) -> Control:
	var t: Control = _ed().palette_tile(block_id)
	_ed().palette_view.reveal_tile(t)
	await _sh.frames(3)
	return t


func _click(c: Control) -> void:
	await _sh.frames(1)
	var at: Vector2 = c.get_global_rect().get_center()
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


## Tab(실제 키)을 want에 초점이 갈 때까지(최대 TAB_MAX번) — 닿았으면 true
func _tab_to(want: Control) -> bool:
	for i: int in range(TAB_MAX):
		if _focus() == want:
			return true
		await _key(KEY_TAB)
	return _focus() == want


## 팔레트 키보드 고르기(↑↓ 실제 키)를 그 블록 타일까지
func _palette_key_to(block_id: StringName) -> bool:
	var pv: PaletteView = _ed().palette_view
	var want: Control = _ed().palette_tile(block_id)
	for i: int in range(pv.tiles.size() * 2):
		if pv.keyboard_tile() == want:
			return true
		var target: int = pv.tiles.find(want as BlockView.Part)
		await _key(KEY_DOWN if pv.keyboard_index < target else KEY_UP)
	return pv.keyboard_tile() == want


## 프로그램 영역 ↓(실제 키)로 그 블록이 선택될 때까지
func _select_key_to(node_id: String) -> bool:
	for i: int in range(12):
		if _ed().selected_node_id() == node_id:
			return true
		await _key(KEY_DOWN)
	return _ed().selected_node_id() == node_id


func _wait(cond: Callable) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > WAIT_MAX_MS:
			return false
		await get_tree().process_frame
	return true


## 숫자 칩(그려진 노드 — Head 바로 아래 Chip_<입력>)
func _chip(node_id: String, input_name: String) -> BlockView.Part:
	var head: Control = _ed().block_head(node_id)
	return head.get_node_or_null(NodePath("Chip_" + input_name)) as BlockView.Part if head != null else null


## 커서가 가리키는 자리(모델)와 그 칩이 노란 점선으로 그려졌나(cursor_on)
func _cursor_is(parent_id: String, slot: String) -> bool:
	var c: SlotAddress = _pm().get_cursor()
	return c.parent_id == parent_id and String(c.slot) == slot


func _cur() -> String:
	var c: SlotAddress = _pm().get_cursor()
	return "%s/%s/%d" % [c.parent_id, String(c.slot), c.index]


func _main0() -> ProgramNode:
	return _pm().get_main()[0] if not _pm().get_main().is_empty() else null


# ------------------------------------------------------------------ CD-1 · CD-4

## CD-1: 열자마자 변수 띠에 v1(프리셋 이름 · "= 1") · 변수 타일 켜짐(자물쇠·흐림 없음) · CD-4: 「변수 만들기」 ≥ 64×64(UX-A01 몸통)
func test_cd1_s05_opens_with_the_preset_variable_drawn() -> void:
	assert_bool(await _enter(S05)).override_failure_message("puzzle did not open").is_true()
	var band: HBoxContainer = _ed().program_area.variables_band
	var chip: Control = band.get_node_or_null(^"Var_v1") as Control
	assert_object(chip).override_failure_message("variables band has no v1: %s" % str(band.get_children())).is_not_null()
	assert_bool(chip.is_visible_in_tree()).is_true()
	assert_dict(_ed().program_area.variable_value_texts()).is_equal({"v1": "= 1"})
	var tile: BlockView.Part = await _tile(&"value_variable") as BlockView.Part
	assert_bool((tile.payload as PaletteItem).enabled).override_failure_message(
			"value_variable tile is off: %s" % (tile.payload as PaletteItem).disabled_reason_key).is_true()
	assert_bool(tile.dim).is_false()
	assert_object(tile.find_child("*lock*", true, false)).is_null()
	var mk: Control = band.get_node_or_null(^"MakeVariable") as Control
	assert_object(mk).is_not_null()
	var probs: PackedStringArray = UiCheck.min_size_problems([mk] as Array[Control], _screen, "variables band")
	assert_array(Array(probs)).override_failure_message(str(probs)).is_empty()
	assert_bool(mk.get_global_rect().size.y >= 64.0 and mk.get_global_rect().size.x >= 64.0).override_failure_message(
			"MakeVariable %s" % mk.get_global_rect()).is_true()


# ------------------------------------------------------------------ CD-2 누르기만

## 칩 누름 = 그 자리가 삽입 대상(노란 점선 칩) + 안내 줄 → 변수 타일 한 번 = 칩 자리에 알약(말풍선 닫힘 · 칩 없음 · Socket 안 value_variable 블록).
## 기준 해답을 누르기만으로 → 실행 → 성공 ★3 저장(실제 목적지)
func test_cd2_tap_only_builds_s05_and_earns_three_stars() -> void:
	assert_bool(await _enter(S05)).is_true()
	await _click(await _tile(&"repeat_times"))
	var rep: ProgramNode = _main0()
	assert_str(String(rep.block_id)).is_equal("repeat_times")
	await _click(_chip(rep.node_id, "count"))
	assert_bool(_ed().popover.is_open()).is_true()
	assert_bool(_cursor_is(rep.node_id, "input:count")).override_failure_message("cursor %s" % _cur()).is_true()
	assert_bool(_chip(rep.node_id, "count").cursor_on).override_failure_message("the chip is not drawn as the insert target").is_true()
	assert_str(_ed().popover.hint_key()).is_equal("core.editor.chip.tap_value")
	assert_bool(_ed().popover.hint_label().is_visible_in_tree()).is_true()
	for i: int in range(5):                                                   # 2 → 7
		await _click(_ed().popover.step_button(1))
	assert_int(int(_pm().find_node(rep.node_id).params["count"])).is_equal(7)
	await _click(await _tile(&"move_forward"))                               # 말풍선이 열린 채 팔레트 누름 = 닫고 그대로 넣기(반복 몸 안 — 커서가 반복 칩)
	assert_bool(_ed().popover.is_open()).is_false()
	var body: Array[ProgramNode] = _pm().find_node(rep.node_id).body
	assert_int(body.size()).override_failure_message("move_forward did not land in the loop body").is_equal(1)
	var mf: String = body[0].node_id
	await _click(_chip(mf, "steps"))
	assert_bool(_cursor_is(mf, "input:steps")).is_true()
	assert_str(_ed().popover.hint_key()).is_equal("core.editor.chip.tap_value")
	await _click(await _tile(&"value_variable"))                             # 한 번 = 칩 자리에(끌기 없음)
	assert_bool(_ed().popover.is_open()).override_failure_message("the bubble stayed open after the chip was replaced").is_false()
	var steps: Variant = _pm().find_node(mf).params.get("steps", null)
	assert_bool(steps is ProgramNode).override_failure_message("steps = %s" % str(steps)).is_true()
	assert_str(String((steps as ProgramNode).block_id)).is_equal("value_variable")
	assert_str(str((steps as ProgramNode).params.get("variable_id", ""))).is_equal("v1")
	assert_object(_chip(mf, "steps")).override_failure_message("the number chip is still drawn").is_null()
	var sock: Node = _ed().block_head(mf).get_node_or_null(^"Socket_input_steps")
	assert_object(sock).is_not_null()
	assert_object(sock.find_children("*", "BlockView", false, false).front() if not sock.find_children("*", "BlockView", false, false).is_empty() else null) \
			.override_failure_message("the pill is not drawn in the chip slot").is_not_null()
	await _click(await _tile(&"turn_right"))
	await _click(await _tile(&"variable_change"))
	var ids: Array[String] = []
	for n: ProgramNode in _pm().find_node(rep.node_id).body:
		ids.append(String(n.block_id))
	assert_array(ids).is_equal(["move_forward", "turn_right", "variable_change"])
	assert_int(_pm().get_main().size()).is_equal(1)
	var results: Array[StageResult] = []
	_sh.services.stage_manager.stage_evaluated.connect(func(r: StageResult, _g: RewardGrant) -> void: results.append(r))
	await _click(_screen.control_bar.run_button)
	assert_bool(await _wait(func() -> bool: return not results.is_empty())).override_failure_message("the run was never evaluated").is_true()
	assert_bool(results[0].success).override_failure_message("tap-only s05 did not succeed").is_true()
	assert_int(results[0].stars).is_equal(3)
	assert_int(_sh.services.save.get_progress_view().get_stage_best_stars(S05)).is_equal(3)


# ------------------------------------------------------------------ CD-2 키보드만

## 키보드만: 팔레트 Enter = 반복 → (Tab) 프로그램 ↓ 선택 → Enter = 첫 칩 말풍선(커서 = 칩) → → ×5 = 7 → Esc(0.2.2 — 커서 = 칩을 열기 전 자리
## = 반복 뒤) → → = 반복 몸 안 → (Tab) 팔레트 ↑↓ 앞으로 가기 Enter = 반복 몸 안 → 프로그램 ↓↓ 선택 → Enter(칸 수 칩) → **Shift+Tab = 팔레트로(칩 대상
## 그대로)** → 변수 Enter = 칩 자리에 알약
func test_cd2_keyboard_only_puts_the_variable_into_the_steps_chip() -> void:
	assert_bool(await _enter(S05)).is_true()
	var pv: PaletteView = _ed().palette_view
	var area: ProgramAreaView = _ed().program_area
	assert_bool(await _tab_to(pv)).override_failure_message("Tab never reached the palette").is_true()
	assert_bool(await _palette_key_to(&"repeat_times")).is_true()
	await _key(KEY_ENTER)
	var rep: ProgramNode = _main0()
	assert_object(rep).override_failure_message("Enter on the palette did not insert").is_not_null()
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(rep.node_id)).is_true()
	await _key(KEY_ENTER)
	assert_bool(_ed().popover.is_open()).override_failure_message("Enter did not open the first chip").is_true()
	assert_bool(_cursor_is(rep.node_id, "input:count")).is_true()
	for i: int in range(5):
		await _key(KEY_RIGHT)
	await _key(KEY_ESCAPE)
	assert_bool(_ed().popover.is_open()).is_false()
	assert_int(int(_pm().find_node(rep.node_id).params["count"])).is_equal(7)
	assert_bool(_cursor_is("", "main")).override_failure_message("Esc did not take the cursor back to where it was (after the loop): %s" % _cur()).is_true()
	assert_int(_pm().get_cursor().index).is_equal(1)
	assert_object(_focus()).is_same(area)
	await _key(KEY_RIGHT)                                                      # → = 반복 몸 안(§5.11)
	assert_bool(_cursor_is(rep.node_id, "body")).override_failure_message("cursor %s" % _cur()).is_true()
	assert_bool(await _tab_to(pv)).is_true()
	assert_bool(await _palette_key_to(&"move_forward")).is_true()
	await _key(KEY_ENTER)
	var body: Array[ProgramNode] = _pm().find_node(rep.node_id).body
	assert_int(body.size()).is_equal(1)
	var mf: String = body[0].node_id
	assert_bool(await _tab_to(area)).is_true()
	assert_bool(await _select_key_to(mf)).is_true()
	await _key(KEY_ENTER)
	assert_bool(_cursor_is(mf, "input:steps")).is_true()
	await _key(KEY_TAB, true)                                                  # 말풍선 → 팔레트(칩 대상 그대로)
	assert_bool(_ed().popover.is_open()).is_false()
	assert_object(_focus()).override_failure_message("Shift+Tab in the bubble did not go to the palette").is_same(pv)
	assert_bool(_cursor_is(mf, "input:steps")).override_failure_message("moving to the palette dropped the chip target: %s" % _cur()).is_true()
	assert_bool(_ed().is_chip_armed()).is_true()
	assert_bool(await _palette_key_to(&"value_variable")).is_true()
	assert_bool(_cursor_is(mf, "input:steps")).override_failure_message("↑↓ in the palette dropped the chip target").is_true()
	await _key(KEY_ENTER)
	var steps: Variant = _pm().find_node(mf).params.get("steps", null)
	assert_bool(steps is ProgramNode and String((steps as ProgramNode).block_id) == "value_variable") \
			.override_failure_message("keyboard path did not put the variable in the chip: %s" % str(steps)).is_true()
	assert_object(_chip(mf, "steps")).is_null()


## 말풍선·이름 고르기 안 Tab(실제 키) = 같은 문장의 다음 칩: 변수 바꾸기(이름 칩 → 미리 채운 숫자 칩) — 숫자 칩이 열리면 커서 = 그 식 자리(바꿔 끼우기 대상) ·
## Tab 한 번 더 = 끝 → 처음(이름 고르기). (0.2.2 — D-103 ③) Shift+Tab = 팔레트로(칩 대상 그대로) → 변수 타일 = 그 자리 숫자를 알약으로 바꿔 끼움
func test_cd2_tab_walks_the_chips_of_one_statement() -> void:
	assert_bool(await _enter(S05)).is_true()
	await _click(await _tile(&"variable_change"))
	var vc: ProgramNode = _main0()
	assert_str(String(vc.block_id)).is_equal("variable_change")
	var num: ProgramNode = vc.value
	assert_object(num).override_failure_message("variable_change has no autofilled number").is_not_null()
	assert_bool(await _tab_to(_ed().program_area)).is_true()
	assert_bool(await _select_key_to(vc.node_id)).is_true()
	await _key(KEY_ENTER)
	assert_bool(_ed().picker.is_open()).override_failure_message("Enter should open the first chip (name picker)").is_true()
	await _key(KEY_TAB)
	assert_bool(_ed().picker.is_open()).is_false()
	assert_bool(_ed().popover.is_open()).override_failure_message("Tab did not move to the number chip").is_true()
	assert_str(_ed().popover.node_id).is_equal(num.node_id)
	assert_bool(_cursor_is(vc.node_id, "value")).override_failure_message("cursor %s" % _cur()).is_true()
	assert_object(_focus()).is_same(_ed().popover)
	await _key(KEY_TAB)
	assert_bool(_ed().picker.is_open()).override_failure_message("Tab at the last chip did not wrap to the name chip").is_true()
	await _key(KEY_TAB)
	assert_bool(_ed().popover.is_open()).is_true()
	await _key(KEY_TAB, true)
	assert_object(_focus()).override_failure_message("Shift+Tab did not go to the palette").is_same(_ed().palette_view)
	assert_bool(_cursor_is(vc.node_id, "value")).override_failure_message("cursor %s" % _cur()).is_true()
	await _click(await _tile(&"value_variable"))
	var v: ProgramNode = _pm().find_node(vc.node_id).value
	assert_str(String(v.block_id)).override_failure_message("the autofilled number was not replaced").is_equal("value_variable")


## 넣은 알약을 빼면(선택 → Delete 실제 키) 칩이 숫자로 돌아온다(그려진 칩 글 = 기본값 1) — 되돌리기 한 번 = 알약 다시
func test_cd2_removing_the_pill_brings_the_number_chip_back() -> void:
	assert_bool(await _enter(S05)).is_true()
	await _click(await _tile(&"move_forward"))
	var mf: String = _main0().node_id
	await _click(_chip(mf, "steps"))
	await _click(await _tile(&"value_variable"))
	var pill: ProgramNode = _pm().find_node(mf).params["steps"] as ProgramNode
	var pill_head: Control = _ed().block_head(pill.node_id)
	var at: Vector2 = pill_head.get_global_rect().position + Vector2(6.0, pill_head.size.y * 0.5)   # 머리 왼쪽 끝(이름 칩 밖) = 선택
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
	assert_str(_ed().selected_node_id()).is_equal(pill.node_id)
	await _key(KEY_DELETE)
	var chip: BlockView.Part = _chip(mf, "steps")
	assert_object(chip).override_failure_message("the number chip did not come back").is_not_null()
	assert_str((chip.get_child(0) as Label).text).is_equal("1")
	assert_bool(_pm().find_node(mf).params.get("steps", null) is ProgramNode).is_false()
	assert_bool(_pm().undo()).is_true()
	await _sh.frames(2)
	assert_bool(_pm().find_node(mf).params.get("steps", null) is ProgramNode).is_true()
