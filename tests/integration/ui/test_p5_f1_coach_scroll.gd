extends GdUnitTestSuite
## (Core PATCH 0.2.1 — P5-F1 · CD-3 기존 결함, 계획 ID 없음) 코치 구멍과 팔레트 넘김: 실제 셸 퍼즐 화면(headless 1280×720 = Compact) + 실제 W2
## (`modules/robo_factory` s01 튜토리얼: t1 「N번 반복」 · t2 「앞으로 가기」 · t3 「상호작용」 — 팔레트 7칸이라 셋째 타일이 넘김 영역 밖) + 실제 입력.
##   ① t3 대상 타일을 코치가 보이게 넘긴다(넘김 영역 안 — 그려진 사각형) · 구멍 = 그 타일의 **보이는** 사각형(넘김 영역 안) — 전에는 팔레트 밖
##      자리(제어 바 💡 위)에 뚫려 구멍 가운데 누름 = 힌트 단추였다 ② 구멍 가운데 실제 누름 = 「상호작용」이 반복 몸 안에(실제 목적지) · 다음 단계(t4)
##   ③ 아이가 대상을 넘김 영역 밖으로 넘기면 구멍 = 그 넘김 칸(▲▼·휠이 어둠에 막히지 않는다) · 다시 넘겨 오면 구멍이 타일로 돌아온다.
## **실물**: 셸 전부 · 실제 4월드 모듈 · StageManager · CodingEditorScreen · TutorialDirector · CoachOverlay · PaletteView · BlockEditor.
## **대역**: TestServices(InMemory 저장·FakeClock) · 개발 잠금 무시(StageManager.allow_locked — 앞 월드 끝 저장을 만들지 않으려고).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const S01: StringName = &"robo_factory.s01"
const WAIT_MAX_MS: int = 20000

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


func _enter() -> bool:
	var all: Array = []
	for d: BlockDefinition in _sh.services.blocks.get_all():
		all.append(String(d.block_id))
	_sh.services.save.get_data().ui_state["seen_blocks"] = all              # 새 블록 카드 없이 바로 튜토리얼
	_sh.services.stage_manager.allow_locked = true
	var game: GameManager = _sh.services.game
	if not game.open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await _sh.idle()
	if not game.enter_stage(S01).ok:
		return false
	await _sh.idle()
	_screen = _sh.ui().get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = _sh.scenes().get_current_content() as PuzzleStage
	if _screen == null or stage == null:
		return false
	stage.get_camera_rig().skip_intro()
	await _sh.frames(4)
	return _screen.tutorial.is_active()


## 구멍(코치 좌표) → 전역 사각형
func _hole_global() -> Rect2:
	var h: Rect2 = _screen.coach.hole_rect()
	return Rect2(h.position + _screen.coach.get_global_rect().position, h.size)


## 팔레트 넘김 영역(전역 — 보이는 타일 자리)
func _scroll_global() -> Rect2:
	var sc: ScrollContainer = _screen.editor.palette_view.find_child("Scroll", true, false) as ScrollContainer
	return sc.get_global_rect()


func _press_at(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(4)


## 지금 단계 구멍 가운데를 실제로 누른다(아이가 밝은 곳을 누르는 것과 같다)
func _press_hole() -> void:
	await _press_at(_hole_global().get_center())


func _wait(cond: Callable) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > WAIT_MAX_MS:
			return false
		await get_tree().process_frame
	return true


func _dims_visible() -> int:
	var n: int = 0
	for d: Node in _screen.coach.find_children("Dim*", "ColorRect", false, false):
		if (d as ColorRect).is_visible_in_tree():
			n += 1
	return n


## ①② t1·t2·t3 모두 구멍 가운데 누름으로 지난다 — t3 구멍은 넘김 영역 안 · 그 자리 = 「상호작용」 타일 · 누르면 반복 몸 안에
func test_t3_hole_is_on_the_scrolled_tile_and_pressing_it_adds_the_block() -> void:
	assert_bool(await _enter()).override_failure_message("puzzle or tutorial did not open").is_true()
	assert_int(_screen.tutorial.current_index()).is_equal(0)
	await _press_hole()
	assert_int(_screen.tutorial.current_index()).override_failure_message("t1 hole press did not add the loop").is_equal(1)
	await _press_hole()
	assert_int(_screen.tutorial.current_index()).override_failure_message("t2 hole press did not add move_forward").is_equal(2)
	var tile: Control = _screen.editor.palette_tile(&"interact")
	assert_bool(await _wait(func() -> bool: return _scroll_global().encloses(tile.get_global_rect()))) \
			.override_failure_message("t3 target tile %s was not scrolled into the palette %s" % [tile.get_global_rect(), _scroll_global()]).is_true()
	await _sh.frames(2)
	var hole: Rect2 = _hole_global()
	assert_bool(hole.has_area()).is_true()
	assert_bool(_scroll_global().grow(CoachOverlay.HOLE_PAD + 1.0).encloses(hole)) \
			.override_failure_message("hole %s is outside the palette scroll %s" % [hole, _scroll_global()]).is_true()
	assert_bool(hole.has_point(tile.get_global_rect().get_center())).is_true()
	var hint: Control = _screen.control_bar.hint_button
	assert_bool(hole.intersects(hint.get_global_rect())).override_failure_message("hole over the hint button %s" % hint.get_global_rect()).is_false()
	await _press_hole()
	assert_int(_screen.tutorial.current_index()).override_failure_message("t3 hole press did not add interact").is_equal(3)
	var rep: ProgramNode = _screen.editor.get_program().get_main()[0]
	var ids: Array[String] = []
	for n: ProgramNode in rep.body:
		ids.append(String(n.block_id))
	assert_array(ids).is_equal(["move_forward", "interact"])
	assert_bool(_sh.ui().top_screen_id() == &"coding_editor").is_true()


## ③ 보이는 사각형: 대상을 넘김 영역 밖으로 넘기면(일부만 보여도) 구멍 = 그 넘김 칸(팔레트 제목·타일·▲▼ — ▼가 구멍 안이라 실제로 누를 수 있다,
## 어둠은 그 밖만), ▼를 눌러 대상이 다 보이면 구멍이 그 타일로 돌아온다(자동으로 다시 넘기지 않는다 — 아이 손을 거스르지 않게)
func test_hole_follows_the_visible_part_of_the_target() -> void:
	assert_bool(await _enter()).is_true()
	await _press_hole()
	await _press_hole()
	var tile: Control = _screen.editor.palette_tile(&"interact")
	assert_bool(await _wait(func() -> bool: return _scroll_global().encloses(tile.get_global_rect()))).is_true()
	_screen.editor.palette_view.scroll_by(-4000.0)                           # 맨 위로(아이가 휠로 올린 것과 같은 자리)
	await _sh.frames(3)
	assert_bool(_scroll_global().intersects(tile.get_global_rect())).override_failure_message("precondition: tile still visible").is_false()
	var down: Control = _screen.editor.palette_view.find_child("ScrollDown", true, false) as Control
	assert_bool(_screen.coach.is_dimming()).is_true()
	assert_bool(_hole_global().encloses(down.get_global_rect())).override_failure_message(
			"hole %s does not open the palette ▼ %s" % [_hole_global(), down.get_global_rect()]).is_true()
	assert_bool(_hole_global().has_point(tile.get_global_rect().get_center())).is_false()
	for i: int in range(10):
		if _scroll_global().encloses(tile.get_global_rect()):
			break
		await _press_at(down.get_global_rect().get_center())               # ▼ 실제 누름(구멍 안 — 어둠에 막히지 않음)
	assert_bool(_scroll_global().encloses(tile.get_global_rect())).override_failure_message("▼ did not scroll the palette back to the target").is_true()
	await _sh.frames(2)
	assert_bool(_hole_global().has_point(tile.get_global_rect().get_center())).is_true()
	assert_bool(_hole_global().encloses(down.get_global_rect())).is_false()
	await _press_hole()
	assert_int(_screen.tutorial.current_index()).is_equal(3)
