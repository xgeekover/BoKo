extends GdUnitTestSuite
## (P4-FP 단계 6 — 화면 기능 시험, 계획 ID 없음) **코치 마크 · 한 단계 첫 말풍선 · 안내 조건**을 실제 셸 퍼즐 화면 + 실제 W1(`modules/adventure_island`) +
## **실제 입력**(Viewport.push_input — 키 Tab·Enter·Space·Esc, 마우스 누름)으로 본다. 모델 사전이 아니라 **초점이 실제로 어디 있는가 · 누른 키가 무엇을
## 바꿨는가 · 그려진 사각형이 어디인가**를 단언한다(PHASE4_STEP6_BRIEF §1).
##   RB-01 키보드 덫: 새 블록 카드 Enter → 코치 → Tab으로 「건너뛰기」에 닿고 Enter로 닫힘 · Esc = 코치 닫기(일시정지 아님 — 다음 Esc가 일시정지) ·
##     대상 단계에서 키보드만으로 블록 넣기(초점 = 구멍 대상) · 한 단계 첫 말풍선 Space로 닫기.
##   RB-02 한 단계 첫 말풍선 「⏭ 건너뛰기」 실제 클릭 → 닫힘 + 어둠 없음 + seen_tips.
##   RB-03 Q-R1 되돌림: 안내 = 본 기록(seen_blocks·seen_tips)만 — 섬 첫 진입 기록이 없어도 뜨고, 본 기록이 있으면 섬에 들어왔어도 안 뜬다.
##   RB-09 대상 없는 단계 말풍선(첫 실행 중 s01 t4)이 보드와 겹치지 않고 프로그램 영역 가운데를 가리지 않는다(Compact·Regular) ·
##     「건너뛰기」가 구멍(대상)과 ≥ 12 떨어진다.
##   CR-I2-1 창 크기(Regular ↔ Compact)·언어가 바뀌어 팔레트 타일이 다시 만들어져도 코치가 대상을 다시 찾는다(구멍·어둠이 돌아온다).
##   R17 [다음]은 tap 단계에만(대상 단계·말풍선만 단계엔 없다) · R18 움직임 줄이기 = 숨쉬는 빛 없음(그려지는 빛 세기 고정).
## **실물**: 셸 전부(App.boot·SceneManager PUZZLE·UIManager·InputManager)·W1 모듈·StageManager·GameManager·CodingEditorScreen·CoachOverlay·
##   TutorialDirector·NewBlockCard·ProgressionService·SaveManager. **대역**: TestServices(InMemory 저장·FakeClock 등).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const WORLD: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const S02: StringName = &"adventure_island.s02"
const S03: StringName = &"adventure_island.s03"
const W1_BLOCKS: Array[String] = ["move_forward", "turn_left", "turn_right", "interact"]
const WAIT_MAX_MS: int = 20000
const TAB_MAX: int = 40

var _sh: ShellFixture = null
var _screen: CodingEditorScreen = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 3.0)


func after_test() -> void:
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 1.0)
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	_sh.ui().window_size_override = Vector2i.ZERO
	_sh.ui().recompute_scale()
	_sh.services.localization.set_locale("ko")
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

## 시험 씬 → T7 → 퍼즐 화면(실제 SceneManager PUZZLE). entered = 섬 첫 진입 기록(허브가 남기는 것)을 먼저 둘지 — 안내와는 무관(RB-03)
func _enter(stage_id: StringName, entered: bool = true) -> bool:
	if entered:
		_sh.services.progression.mark_world_entered(WORLD)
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


## s03까지 열고 W1 블록을 모두 본 아이(새 블록 카드 없음 — s03은 튜토리얼 없음)
func _prepare_s03() -> void:
	var data: SaveData = _sh.services.save.get_data()
	data.stages[String(S01)] = {"completed": true, "best_stars": 3, "attempts": 1}
	data.stages[String(S02)] = {"completed": true, "best_stars": 3, "attempts": 1}
	data.ui_state["seen_blocks"] = W1_BLOCKS.duplicate()


## s03에 블록 하나 넣고 처음 한 단계 → 한 단계 첫 말풍선이 열림
func _open_step_tip() -> bool:
	_prepare_s03()
	if not await _enter(S03):
		return false
	_screen.editor.get_program().apply(EditOp.insert_node({"block_id": "move_forward", "params": {"steps": 1}}, _at(0)))
	await _sh.frames(2)
	_screen.control_bar.step_button.pressed.emit()
	await _sh.frames(3)
	if not await _wait(func() -> bool: return _screen.get_controller().get_state() == ExecutionController.State.PAUSED):
		return false                                                             # 한 단계가 끝나 멈춤(한 단계 단추가 다시 켜짐)
	return _screen.is_step_tip_open()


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
		await _sh.frames(1)
	await _sh.frames(3)


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _focus_name() -> String:
	var f: Control = _focus()
	return String(_screen.get_path_to(f)) if f != null and _screen.is_ancestor_of(f) else (String(f.name) if f != null else "<none>")


## Tab을 실제 키로 눌러 want에 초점이 갈 때까지(최대 TAB_MAX번). 지나간 초점 이름 기록을 돌려준다(닿으면 마지막 = want)
func _tab_to(want: Control) -> PackedStringArray:
	var trail := PackedStringArray()
	for i: int in range(TAB_MAX):
		if _focus() == want:
			break
		await _key(KEY_TAB)
		trail.append(_focus_name())
	return trail


func _ui_state(key: String) -> Array:
	var v: Variant = _sh.services.save.get_progress_view().get_ui_state().get(key, [])
	return v as Array if v is Array else []


func _dims_visible() -> int:
	var n: int = 0
	for d: Node in _screen.coach.find_children("Dim*", "ColorRect", false, false):
		if (d as ColorRect).is_visible_in_tree():
			n += 1
	return n


func _wait(cond: Callable) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > WAIT_MAX_MS:
			return false
		await get_tree().process_frame
	return true


func _set_window(win: Vector2i) -> void:
	_sh.ui().window_size_override = win
	_sh.ui().recompute_scale()
	await _sh.frames(4)


static func _at(index: int) -> SlotAddress:
	var at := SlotAddress.new()
	at.parent_id = ""
	at.slot = &"main"
	at.index = index
	return at


# ------------------------------------------------------------------ RB-01 키보드 덫

## 키보드만: 새 블록 카드(초점 = 「알았어!」) Enter → 코치 t1 → Tab(실제 키)으로 「건너뛰기」에 닿는다 → Enter = 튜토리얼 끝(seen_tips) · 어둠 없음
func test_rb01_keyboard_only_reaches_and_presses_coach_skip() -> void:
	assert_bool(await _enter(S01)).override_failure_message("puzzle did not open").is_true()
	var card: NewBlockCard = _screen.new_block_card
	assert_object(card).override_failure_message("new block card did not open").is_not_null()
	assert_object(_focus()).override_failure_message("focus after the card opened = %s" % _focus_name()).is_same(card.ok_button())
	await _key(KEY_ENTER)
	assert_bool(is_instance_valid(_screen.new_block_card)).override_failure_message("Enter did not close the new block card").is_false()
	assert_bool(_screen.tutorial.is_active()).is_true()
	assert_object(_focus()).override_failure_message("no keyboard focus after the card closed").is_not_null()
	var trail: PackedStringArray = await _tab_to(_screen.coach.skip_button())
	assert_object(_focus()).override_failure_message("Tab never reached the coach skip button: %s" % str(trail)).is_same(_screen.coach.skip_button())
	await _key(KEY_ENTER)
	assert_bool(_screen.tutorial.is_active()).override_failure_message("Enter on skip did not end the tutorial").is_false()
	assert_bool(_screen.coach.is_showing()).is_false()
	assert_int(_dims_visible()).is_equal(0)
	assert_bool(_ui_state("seen_tips").has("tutorial:" + String(S01))).is_true()
	assert_object(_focus()).override_failure_message("focus was lost when the coach closed").is_not_null()


## 키보드만으로 대상 단계를 지난다: t1·t2(구멍 = 팔레트 「앞으로 가기」) — 초점이 그 타일을 고른 팔레트에 있어 Enter = 블록 넣기 → 다음 단계 ·
## t3(구멍 = 실행 단추) Enter = 실행 → t4. 그동안 Tab은 코치 단추와 구멍 대상만 돈다(어두운 곳의 단추로 가지 않는다 — 마우스와 같은 규칙)
func test_rb01_keyboard_only_follows_target_steps() -> void:
	assert_bool(await _enter(S01)).is_true()
	await _key(KEY_ENTER)                                                        # 새 블록 카드 「알았어!」
	assert_int(_screen.tutorial.current_index()).is_equal(0)
	assert_object(_focus()).override_failure_message("t1 focus = %s" % _focus_name()).is_same(_screen.editor.palette_view)
	assert_object(_screen.editor.palette_view.keyboard_tile()).is_same(_screen.editor.palette_tile(&"move_forward"))
	var seen: Dictionary = {}
	for i: int in range(8):
		await _key(KEY_TAB)
		seen[_focus()] = _focus_name()
	assert_int(seen.size()).override_failure_message("Tab stops while the board is dimmed: %s" % str(seen.values())).is_equal(2)
	assert_bool(seen.has(_screen.coach.skip_button()) and seen.has(_screen.editor.palette_view)) \
			.override_failure_message("Tab stops while the board is dimmed: %s" % str(seen.values())).is_true()
	await _tab_to(_screen.editor.palette_view)
	await _key(KEY_ENTER)
	assert_int(_screen.editor.block_count()).override_failure_message("Enter on the palette did not insert the block").is_equal(1)
	assert_int(_screen.tutorial.current_index()).is_equal(1)
	await _tab_to(_screen.editor.palette_view)
	await _key(KEY_ENTER)
	assert_int(_screen.editor.block_count()).is_equal(2)
	assert_int(_screen.tutorial.current_index()).is_equal(2)
	assert_object(_focus()).override_failure_message("t3 focus = %s" % _focus_name()).is_same(_screen.control_bar.run_button)
	await _key(KEY_ENTER)
	assert_int(_screen.tutorial.current_index()).override_failure_message("Enter on the run button did not start the run").is_equal(3)
	assert_bool(await _wait(func() -> bool: return not _screen.tutorial.is_active())).is_true()
	assert_bool(_ui_state("seen_tips").has("tutorial:" + String(S01))).is_true()


## Esc = 코치 닫기(맨 위 덮개 — 일시정지가 아니다): 튜토리얼 끝 + 기록 · 일시정지 메뉴 없음. 코치가 없으면 다음 Esc가 일시정지(평소 규칙)
func test_rb01_esc_closes_the_coach_before_pause() -> void:
	assert_bool(await _enter(S01)).is_true()
	await _key(KEY_ENTER)
	assert_bool(_screen.tutorial.is_active()).is_true()
	await _key(KEY_ESCAPE)
	assert_bool(_screen.tutorial.is_active()).override_failure_message("Esc did not close the coach").is_false()
	assert_bool(_ui_state("seen_tips").has("tutorial:" + String(S01))).is_true()
	assert_str(String(_sh.ui().top_screen_id())).override_failure_message("Esc opened %s instead of closing the coach" % _sh.ui().top_screen_id()) \
			.is_equal("coding_editor")
	assert_bool(_sh.services.game.has_overlay(GameState.Overlay.PAUSED)).is_false()
	await _key(KEY_ESCAPE)
	assert_str(String(_sh.ui().top_screen_id())).is_equal("pause")


## 한 단계 첫 말풍선: 초점 = [다음](tap) → Space(실제 키) = 닫힘 · Tab 정지점 = [다음]·「건너뛰기」·한 단계 단추(구멍)뿐
func test_rb01_step_tip_space_closes_and_tab_stays_inside() -> void:
	assert_bool(await _open_step_tip()).override_failure_message("step tip did not open").is_true()
	assert_object(_focus()).override_failure_message("step tip focus = %s" % _focus_name()).is_same(_screen.coach.next_button())
	var seen: Dictionary = {}
	for i: int in range(6):
		await _key(KEY_TAB)
		seen[_focus()] = _focus_name()
	assert_int(seen.size()).override_failure_message("Tab stops: %s" % str(seen.values())).is_equal(3)
	assert_bool(seen.has(_screen.coach.next_button()) and seen.has(_screen.coach.skip_button()) and seen.has(_screen.control_bar.step_button)) \
			.override_failure_message("Tab stops: %s" % str(seen.values())).is_true()
	await _tab_to(_screen.coach.next_button())
	await _key(KEY_SPACE)
	assert_bool(_screen.is_step_tip_open()).override_failure_message("Space on [next] did not close the step tip").is_false()
	assert_bool(_screen.coach.is_showing()).is_false()
	assert_object(_focus()).override_failure_message("focus was lost when the step tip closed").is_same(_screen.control_bar.step_button)


## 한 단계 첫 말풍선 Esc = 닫기(일시정지 아님)
func test_rb01_step_tip_esc_closes_before_pause() -> void:
	assert_bool(await _open_step_tip()).is_true()
	await _key(KEY_ESCAPE)
	assert_bool(_screen.is_step_tip_open()).override_failure_message("Esc did not close the step tip").is_false()
	assert_str(String(_sh.ui().top_screen_id())).is_equal("coding_editor")


## (P4-FP N-FP01 — RB-01 작업 중 찾음) s02 t3 "앞으로 두 칸 더 붙이고 [실행]!": 구멍 = 「앞으로 가기」 타일 · 기다림 = 실행 시작. 실행 단추는 구멍 밖이지만
## 작은 구멍으로 밝아 **마우스로 누를 수 있다**(전에는 어둠 밑 — 「건너뛰기」 말고 길이 없었다) · 키보드 Tab 정지점에도 든다 · 다른 어두운 단추(속도)는 그대로 막힘
func test_s02_t3_run_button_stays_pressable_for_run_started_step() -> void:
	var data: SaveData = _sh.services.save.get_data()
	data.stages[String(S01)] = {"completed": true, "best_stars": 3, "attempts": 1}
	data.ui_state["seen_blocks"] = W1_BLOCKS.duplicate()
	assert_bool(await _enter(S02)).is_true()
	await _click(_screen.control_bar.run_button)                                 # t1(구멍 = 실행 · 실행 끝) — 시작 프로그램이 깃발에 못 감
	assert_bool(await _wait(func() -> bool: return _screen.tutorial.current_index() == 1)).is_true()
	await _click(_screen.editor.palette_tile(&"turn_right"))                       # t2(구멍 = 오른쪽 돌기 · 블록 넣기)
	assert_int(_screen.tutorial.current_index()).is_equal(2)
	assert_str(String(_screen.tutorial.waiting_for())).is_equal("run_started")
	assert_object(_screen.coach.current_target()).is_same(_screen.editor.palette_tile(&"move_forward"))
	var run: Button = _screen.control_bar.run_button
	var pass_rects: Array[Rect2] = _screen.coach.pass_rects()
	assert_int(pass_rects.size()).is_equal(1)
	var run_local := Rect2(run.get_global_rect().position - _screen.coach.get_global_rect().position, run.get_size())
	assert_bool(pass_rects[0].encloses(run_local)).override_failure_message("run button %s not in a lit hole %s" % [run_local, pass_rects]).is_true()
	for d: Node in _screen.coach.find_children("Dim*", "ColorRect", false, false):
		if (d as ColorRect).is_visible_in_tree():
			assert_bool((d as ColorRect).get_global_rect().intersects(run.get_global_rect().grow(-1.0))).override_failure_message("a dim covers the run button").is_false()
	var stops: Array[Control] = _screen.focus_chain()
	assert_bool(stops.has(run)).override_failure_message("run button is not a Tab stop: %s" % str(stops)).is_true()
	assert_bool(stops.has(_screen.control_bar.speed_button)).is_false()                 # 어두운 곳은 그대로
	var speed: float = _screen.control_bar.get_speed()
	await _click(_screen.control_bar.speed_button)
	assert_float(_screen.control_bar.get_speed()).is_equal(speed)
	await _click(_screen.editor.palette_tile(&"move_forward"))
	await _click(run)
	assert_int(_screen.tutorial.current_index()).override_failure_message("clicking run did not start the run (run under the dim)").is_equal(3)


# ------------------------------------------------------------------ RB-02 첫 말풍선 「건너뛰기」

## s03 처음 한 단계 → 말풍선 + 어둠 → 「⏭ 건너뛰기」 실제 클릭 → 닫힘 · 어둠 없음 · seen_tips step_mode · 다음 한 단계엔 없음
func test_rb02_step_tip_skip_click_closes() -> void:
	assert_bool(await _open_step_tip()).is_true()
	assert_bool(_screen.coach.skip_button().is_visible_in_tree()).is_true()
	assert_int(_dims_visible()).is_greater(0)
	await _click(_screen.coach.skip_button())
	assert_bool(_screen.is_step_tip_open()).override_failure_message("clicking skip did not close the step tip").is_false()
	assert_bool(_screen.coach.is_showing()).is_false()
	assert_int(_dims_visible()).is_equal(0)
	assert_bool(_ui_state("seen_tips").has("step_mode")).is_true()
	_screen.get_controller().reset()
	await _sh.frames(2)
	_screen.control_bar.step_button.pressed.emit()
	await _sh.frames(3)
	assert_bool(_screen.coach.is_showing()).is_false()


# ------------------------------------------------------------------ RB-03 안내 = 본 기록만

## 섬 첫 진입 기록이 없어도(월드맵 📋로 처음 들어온 섬) 안 본 블록이면 새 블록 카드 → 튜토리얼이 뜬다
func test_rb03_guides_without_world_entry_record() -> void:
	assert_that(_sh.services.save.get_progress_view().get_world_record(WORLD).get("first_entered_at", null)).is_null()
	assert_bool(await _enter(S01, false)).is_true()
	assert_bool(_screen.guides_allowed()).is_true()
	assert_object(_screen.new_block_card).override_failure_message("no new block card without a world entry record").is_not_null()
	await _click(_screen.new_block_card.ok_button())
	assert_bool(_screen.tutorial.is_active()).is_true()


## 본 기록(블록·튜토리얼·한 단계 말풍선)이 있으면 섬에 들어왔어도 안내 없음 — 시험이 안내를 보지 않으려면 이 기록을 준비한다(Q-R1 되돌림)
func test_rb03_seen_records_suppress_guides_even_after_world_entry() -> void:
	var data: SaveData = _sh.services.save.get_data()
	data.ui_state["seen_blocks"] = W1_BLOCKS.duplicate()
	data.ui_state["seen_tips"] = ["tutorial:" + String(S01), "step_mode"]
	assert_bool(await _enter(S01, true)).is_true()
	assert_object(_screen.new_block_card).is_null()
	assert_bool(_screen.tutorial.is_active()).is_false()
	assert_bool(_screen.coach.is_showing()).is_false()
	_screen.editor.get_program().apply(EditOp.insert_node({"block_id": "move_forward", "params": {"steps": 1}}, _at(0)))
	await _sh.frames(2)
	_screen.control_bar.step_button.pressed.emit()
	await _sh.frames(3)
	assert_bool(_screen.is_step_tip_open()).is_false()


# ------------------------------------------------------------------ RB-09 자리

## 대상 없는 단계(s01 t4 — 첫 실행 동안 보임) 말풍선: 보드와 겹치지 않고 프로그램 영역 가운데(가운데 절반)를 가리지 않는다 — Compact·Regular.
## 같은 실행에서 t1 「건너뛰기」 ↔ 구멍 ≥ 12(UX-R06)
func test_rb09_bubble_without_target_keeps_board_and_program_center_clear() -> void:
	for win: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		await _set_window(win)
		var d: SaveData = _sh.services.save.get_data()
		d.ui_state["seen_tips"] = []
		d.ui_state["seen_blocks"] = W1_BLOCKS.duplicate()
		_sh.services.settings.set_value(&"gameplay", &"execution_speed", 0.5)       # t4가 보이는 동안 잰다(실행이 느리게)
		assert_bool(await _enter(S01)).is_true()
		assert_bool(_screen.tutorial.is_active()).is_true()
		var hole: Rect2 = _screen.coach.hole_rect()
		var skip: Rect2 = _screen.coach.skip_button().get_rect()
		assert_bool(hole.has_area()).is_true()
		assert_bool(skip.intersects(hole.grow(CoachOverlay.SKIP_CLEAR - 0.5))).override_failure_message("%s skip %s too close to hole %s" % [win, skip, hole]).is_false()
		await _click(_screen.editor.palette_tile(&"move_forward"))
		await _click(_screen.editor.palette_tile(&"move_forward"))
		await _click(_screen.control_bar.run_button)
		assert_int(_screen.tutorial.current_index()).is_equal(3)
		await _sh.frames(2)
		var lay: Dictionary = _screen.get_layout()
		var bubble: Rect2 = _screen.coach.bubble().get_global_rect()
		var origin: Vector2 = _screen.get_global_rect().position
		bubble.position -= origin
		var board: Rect2 = lay["board"]
		var program: Rect2 = lay["program"]
		var center := Rect2(program.position + program.size * 0.25, program.size * 0.5)
		assert_bool(bubble.intersects(board)).override_failure_message("%s bubble %s covers the board %s" % [win, bubble, board]).is_false()
		assert_bool(bubble.intersects(center)).override_failure_message("%s bubble %s covers the program center %s" % [win, bubble, center]).is_false()
		assert_bool(Rect2(Vector2.ZERO, _screen.size).encloses(bubble)).is_true()
		assert_bool(bubble.intersects(lay["control_bar"] as Rect2)).override_failure_message("%s bubble covers the control bar" % win).is_false()
		_sh.services.game.leave_stage(Route.Kind.MAIN_MENU)
		await _sh.idle()


# ------------------------------------------------------------------ CR-I2-1 다시 찾기

## s01 t1(구멍 = 팔레트 「앞으로 가기」): Regular → Compact(팔레트 타일을 다시 만든다) → 코치 대상 = 지금 타일 · 구멍·어둠 그대로 / 언어 ko → en → 같음
func test_cr_i2_1_coach_refinds_its_target_after_resize_and_locale() -> void:
	await _set_window(Vector2i(1920, 1080))
	assert_bool(await _enter(S01)).is_true()
	await _click(_screen.new_block_card.ok_button())
	assert_str(_screen.get_layout_mode()).is_equal("regular")
	assert_object(_screen.coach.current_target()).is_same(_screen.editor.palette_tile(&"move_forward"))
	var before: Control = _screen.coach.current_target()
	await _set_window(Vector2i(1280, 720))
	assert_str(_screen.get_layout_mode()).is_equal("compact")
	var tile: Control = _screen.editor.palette_tile(&"move_forward")
	assert_object(tile).is_not_null()
	assert_bool(tile != before).override_failure_message("the palette was not rebuilt — the test does not see CR-I2-1").is_true()
	assert_object(_screen.coach.current_target()).override_failure_message("coach lost its target after resize").is_same(tile)
	assert_bool(_screen.coach.hole_rect().has_area()).is_true()
	assert_int(_dims_visible()).is_equal(4)
	var hole_g := Rect2(_screen.coach.hole_rect().position + _screen.coach.get_global_rect().position, _screen.coach.hole_rect().size)
	assert_bool(hole_g.encloses(tile.get_global_rect())).override_failure_message("hole %s does not surround the tile %s" % [hole_g, tile.get_global_rect()]).is_true()
	_sh.services.localization.set_locale("en")
	await _sh.frames(4)
	tile = _screen.editor.palette_tile(&"move_forward")
	assert_object(_screen.coach.current_target()).override_failure_message("coach lost its target after the locale change").is_same(tile)
	assert_bool(_screen.coach.hole_rect().has_area()).is_true()
	assert_int(_dims_visible()).is_equal(4)
	# 다시 찾은 대상을 누르면 그대로 다음 단계(구멍 안 누름이 아래 화면으로 간다)
	await _click(tile)
	assert_int(_screen.tutorial.current_index()).is_equal(1)


# ------------------------------------------------------------------ R17 · R18

## [다음]은 tap 단계에만: s01 t1(block_added — 대상 있음)·t4(stage_succeeded — 말풍선만)엔 없고 한 단계 첫 말풍선(tap)엔 있다(그려진 단추)
func test_r17_next_button_only_on_tap_steps() -> void:
	assert_bool(await _enter(S01)).is_true()
	await _click(_screen.new_block_card.ok_button())
	assert_str(String(_screen.tutorial.waiting_for())).is_equal("block_added")
	assert_bool(_screen.coach.next_button().is_visible_in_tree()).override_failure_message("[next] shown on a block_added step").is_false()
	_screen.tutorial.skip()
	await _sh.frames(2)
	_screen.editor.get_program().apply(EditOp.insert_node({"block_id": "move_forward", "params": {"steps": 1}}, _at(0)))
	await _sh.frames(2)
	_screen.control_bar.step_button.pressed.emit()
	await _sh.frames(3)
	assert_bool(_screen.is_step_tip_open()).is_true()
	assert_bool(_screen.coach.next_button().is_visible_in_tree()).is_true()


## 움직임 줄이기(UX-R20): 코치 빛 세기(그려지는 테두리 알파의 몫) = 1.0 고정 · 빛 트윈 없음 — 0.8 s 흘려도 그대로. 끄면 숨쉰다(대조)
func test_r18_reduce_motion_keeps_the_glow_still() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	assert_bool(await _enter(S01)).is_true()
	await _click(_screen.new_block_card.ok_button())
	assert_bool(_screen.coach.is_showing()).is_true()
	var levels: Array[float] = await _sample_glow(0.8)
	assert_bool(_screen.coach.is_glow_animating()).override_failure_message("glow tween runs with reduce motion").is_false()
	assert_bool(levels.min() == 1.0 and levels.max() == 1.0) \
			.override_failure_message("glow changed with reduce motion: min %s max %s (%d samples)" % [levels.min(), levels.max(), levels.size()]).is_true()
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	_screen.coach.set_reduce_motion(false)
	levels = await _sample_glow(0.8)
	assert_bool(_screen.coach.is_glow_animating()).is_true()
	assert_float(levels.min()).override_failure_message("glow did not breathe: %s" % str(levels)).is_less(0.9)


func _sample_glow(sec: float) -> Array[float]:
	var out: Array[float] = []
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(sec * 1000.0):
		await get_tree().process_frame
		out.append(_screen.coach.glow_level())
	return out
