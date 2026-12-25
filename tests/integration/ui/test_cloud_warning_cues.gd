extends GdUnitTestSuite
## (P8-H — 계획 ID 없음 · Phase 8 단계 1.5 항목 ⑧ · ⑨, UI_UX_SPEC §6.15) 실제 W1 s10(구름 발판 둘 — 주기 4 · 2박자 있음)에서 아이가 구름을 읽는 단서.
## ① 실행 전(IDLE)에도 박자 구슬 · 예고가 **그려져 있다** — 소개 카메라가 움직이는 동안은 없고, 끝나면(건너뛰어도) 나온다. 고치기 전에는 첫 실행까지 화면에 없었다
##    (카메라가 준비되기 전에 한 번 그리고 다시 그릴 일이 없었음 — 메모 PHASE8_NOTES_H 1절). 연결 점선(§6.17)도 같은 길이라 함께 고쳐진다
## ② 구름에 마우스를 올리면(진짜 움직임 이벤트) "2박자 있고 2박자 없어" 말풍선이 보드 안에, 벗어나면 닫힘 — ko · en. 숫자는 이 시험이 스테이지 원본에서 센다
## ③ 키보드: Tab 사슬에 박자 칩(진짜 Tab 키) → 초점 = 첫 구름 말풍선 + 포커스 링, Enter = 다음 구름, 초점이 나가면 닫힘. 구름이 없는 스테이지에는 칩이 없다
## ④ 보코가 선 구름이 곧 사라지는 박자에 발밑 ⏳가 **한 번** 튄다(다른 박자 · 옆 구름에서는 안 튐), 같은 순간 3D 구름도 갈라져 있다. 처음 자리로 돌아가면
##    (박자 0도 "곧 사라짐"이지만 보코는 처음 칸) 튀지 않는다. 움직임 줄이기 = 경고 표시는 있고 튐 0
## **실물**: 셸 전부(App.boot · SceneManager PUZZLE 경로 · UIManager · 테마 · 번역) · 실제 W1 모듈 · CodingEditorScreen · 실행 엔진 · PuzzleStage(실제 리그 · 카메라).
## **대역**: TestServices(FakeClock · InMemory 저장 · MemoryLogSink) · 입력 저장 = W1~W4를 끝낸 저장에서 s10 기록만 뺀 것.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P4Main = preload("res://tools/development/auto_playcheck/p4_main.gd")
const B := preload("res://tests/support/program_builder.gd")
const S10: StringName = &"adventure_island.s10"
const S05: StringName = &"adventure_island.s05"
const CLOUD_1 := Vector2i(2, 1)
const CLOUD_2 := Vector2i(5, 1)

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", false)
	_p.services().settings.set_locale("ko")
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _open(reduce_motion: bool = false) -> void:
	var d: SaveData = P4Main.worlds_done_data(1700000000, 4)
	d.stages.erase(String(S10))
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(d.to_dict(), "  "))
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", reduce_motion)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()


func _enter(stage_id: StringName, program: Dictionary = {}) -> void:
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id, program)).is_true()
	await _p.sh.frames(4)


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


func _move_mouse(at: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = at
	ev.global_position = at
	get_viewport().push_input(ev, true)
	await _p.sh.frames(2)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
	await _p.sh.frames(2)


func _cell_on_screen(cell: Vector2i) -> Vector2:
	return _overlay().get_global_rect().position + (_overlay().marks.cell_point(cell) as Vector2)


## 한 단계 누르고 그 표현이 끝나 화면에 반영될 때까지(박자 = 부른 횟수)
func _step_to(tick: int) -> void:
	_p.press_step()
	assert_bool(await _p.wait_until(func() -> bool: return _overlay().marks.get_tick() == tick)).override_failure_message("never reached beat %d" % tick).is_true()


## @test-id BUG-0105
## ①
func test_cloud_marks_are_drawn_before_the_first_run() -> void:
	await _open()
	_p.mark_stage_guides_seen(S10)
	assert_bool(_p.game().enter_stage(S10).ok).is_true()                       # 소개를 건너뛰지 않는 길(P4Shell.enter_stage는 건너뛴다)
	await _p.idle()
	_p.screen = _p.sh.ui().get_top_screen() as CodingEditorScreen
	var marks: OverlayMarks = _overlay().marks
	assert_bool(_p.stage().get_camera_rig().is_intro_playing()).is_true()
	await _p.sh.frames(3)
	assert_int(marks.drawn_cloud_count()).override_failure_message("marks must not float over a moving intro camera").is_equal(0)
	assert_bool(await _p.wait_until(func() -> bool: return not _p.stage().get_camera_rig().is_intro_playing())).is_true()
	await _p.sh.frames(3)
	assert_str(_p.state_name()).is_equal("IDLE")
	assert_int(marks.get_tick()).is_equal(0)
	assert_int(marks.drawn_cloud_count()).override_failure_message("beads and warnings of both clouds must be on screen before the first run").is_equal(2)


## ②
func test_hovering_a_cloud_explains_its_rhythm() -> void:
	await _open()
	await _enter(S10)
	var ov: BoardOverlay = _overlay()
	var params: Dictionary = {}
	for e: Variant in (_p.session().stage.to_dict()["entities"] as Array):
		if (e as Dictionary)["id"] == "cloud_1":
			params = (e as Dictionary)["params"]
	var on: int = int(params["solid_ticks"])
	var off: int = int(params["period"]) - on
	assert_bool(ov.pattern_bubble.visible).is_false()
	for loc: String in ["ko", "en"]:
		_p.services().settings.set_locale(loc)
		await _p.sh.frames(2)
		await _move_mouse(_cell_on_screen(CLOUD_1))
		assert_bool(ov.pattern_bubble.visible).is_true()
		assert_str(ov.get_pattern_cloud()).is_equal("cloud_1")
		var text: String = (ov.pattern_bubble.find_child("Text", true, false) as Label).text
		var want: String = "%d박자 있고 %d박자 없어" % [on, off] if loc == "ko" else "Cloud beats: %d on, %d off" % [on, off]
		assert_str(text).is_equal(want)
		assert_bool(Rect2(Vector2.ZERO, ov.size).encloses(Rect2(ov.pattern_bubble.position, ov.pattern_bubble.size))).is_true()
		assert_bool(ov.pattern_bubble.get_global_rect().has_point(_cell_on_screen(CLOUD_1))).override_failure_message("the bubble must not hide its cloud").is_false()
		assert_array(Array(ov.layout_problems())).is_empty()
		await _move_mouse(_cell_on_screen(CLOUD_2))
		assert_str(ov.get_pattern_cloud()).is_equal("cloud_2")
		await _move_mouse(_cell_on_screen(Vector2i(0, 1)))                           # 구름이 아닌 칸
		assert_bool(ov.pattern_bubble.visible).is_false()


## ③
func test_keyboard_reaches_the_rhythm_through_the_beat_chip() -> void:
	await _open()
	await _enter(S10)
	var ov: BoardOverlay = _overlay()
	var chain: Array[Control] = _p.screen.focus_chain()
	var at: int = chain.find(ov.rhythm_chip)
	assert_int(at).override_failure_message("the beat chip is not a Tab stop").is_greater(0)
	chain[at - 1].grab_focus()
	await _key(KEY_TAB)
	assert_bool(ov.rhythm_chip.has_focus()).is_true()
	assert_bool(ov.pattern_bubble.visible).is_true()
	assert_str(ov.get_pattern_cloud()).is_equal("cloud_1")
	await _key(KEY_ENTER)
	assert_str(ov.get_pattern_cloud()).is_equal("cloud_2")
	await _key(KEY_ENTER)
	assert_str(ov.get_pattern_cloud()).is_equal("cloud_1")
	await _key(KEY_TAB)
	assert_bool(ov.rhythm_chip.has_focus()).is_false()
	assert_bool(ov.pattern_bubble.visible).is_false()


func test_no_beat_chip_without_clouds() -> void:
	await _open()
	await _enter(S05)
	assert_bool(_p.screen.focus_chain().has(_overlay().rhythm_chip)).is_false()
	await _move_mouse(_cell_on_screen(Vector2i(2, 2)))
	assert_bool(_overlay().pattern_bubble.visible).is_false()


## ④ 기다리기 둘 → 앞으로 둘: 박자 4에 구름 1 위에 선다(그 구름은 박자 5에 없다)
func test_hourglass_bounces_once_when_boko_stands_on_a_vanishing_cloud() -> void:
	await _open()
	await _enter(S10, B.main([B.wait(), B.wait(), B.move(2), B.wait()]))
	var marks: OverlayMarks = _overlay().marks
	assert_bool(marks.is_actor_warned()).is_false()                                 # 박자 0: 두 구름 다 곧 사라지지만 보코는 땅 위
	assert_bool(marks.is_bouncing()).is_false()
	for t: int in range(1, 4):
		await _step_to(t)
		assert_bool(marks.is_actor_warned()).is_false()
		assert_bool(marks.is_bouncing()).override_failure_message("bounced at beat %d" % t).is_false()
	await _step_to(4)
	assert_bool(marks.is_actor_warned()).is_true()
	assert_bool(marks.is_bouncing()).is_true()
	assert_str(String(_p.presenter().get_entity_view("cloud_1").cloud_drawn())).is_equal("thin")
	var top: Array[float] = [0.0]
	assert_bool(await _p.wait_until(func() -> bool:
		top[0] = maxf(top[0], marks.bounce_height())
		return not marks.is_bouncing())).is_true()
	assert_float(top[0]).is_greater(OverlayMarks.BOUNCE_PX * 0.5)
	assert_float(marks.bounce_height()).is_equal(0.0)
	await _p.sh.frames(10)
	assert_bool(marks.is_bouncing()).override_failure_message("it must bounce only once").is_false()
	assert_bool(marks.is_actor_warned()).is_true()                                  # 튄 뒤에도 표시는 남는다
	_p.screen.control_bar.reset_pressed.emit()                                      # 처음 자리로 — 지난 실행의 보코 칸이 남으면 여기서 다시 튄다
	await _p.sh.frames(4)
	assert_int(marks.get_tick()).is_equal(0)
	assert_bool(marks.is_actor_warned()).is_false()
	assert_bool(marks.is_bouncing()).is_false()


func test_reduced_motion_keeps_the_warning_without_the_bounce() -> void:
	await _open(true)
	await _enter(S10, B.main([B.wait(), B.wait(), B.move(2), B.wait()]))
	var marks: OverlayMarks = _overlay().marks
	assert_int(marks.drawn_cloud_count()).is_equal(2)                               # 소개가 없어도 ① 그대로
	for t: int in range(1, 5):
		await _step_to(t)
	assert_bool(marks.is_actor_warned()).is_true()
	for _i: int in range(20):
		assert_bool(marks.is_bouncing()).is_false()
		assert_float(marks.bounce_height()).is_equal(0.0)
		await _p.sh.frames(1)


## 발밑 ⏳ 자리: 구슬 사이(구슬 · ▶를 덮지 않음)이면서 발 아래쪽 — 가능한 모든 박자 수
func test_feet_hourglass_sits_between_beads_below_the_feet() -> void:
	var marks: OverlayMarks = auto_free(OverlayMarks.new())
	for n: int in range(2, 9):
		var a: float = OverlayMarks.feet_spot(marks.bead_layout(Vector2.ZERO, n, 30.0)).angle()
		assert_float(sin(a)).override_failure_message("%d beats: %.2f" % [n, a]).is_greater_equal(-0.001)
		for j: int in range(n):
			var bead: float = -PI * 0.5 + TAU * float(j) / float(n)
			assert_float(absf(wrapf(a - bead, -PI, PI))).is_greater_equal(PI / float(n) - 0.001)
