extends GdUnitTestSuite
## (P8-H — 계획 ID 없음 · Phase 8 단계 1.5 항목 ⑨, UI_UX_SPEC §6.15) 실제 W1 s10(구름 발판 둘 — 주기 4 · 2박자 있음)에서 아이가 구름을 읽는 단서.
## ① 실행 전(IDLE)에도 박자 구슬 · 예고가 **그려져 있다** — 소개 카메라가 움직이는 동안은 없고, 끝나면(건너뛰어도) 나온다. 고치기 전에는 첫 실행까지 화면에 없었다
##    (카메라가 준비되기 전에 한 번 그리고 다시 그릴 일이 없었음 — 메모 PHASE8_NOTES_H 1절). 연결 점선(§6.17)도 같은 길이라 함께 고쳐진다
## ④ 보코가 선 구름이 곧 사라지는 박자에 발밑 ⏳가 **한 번** 튄다(다른 박자 · 옆 구름에서는 안 튐), 같은 순간 3D 구름도 갈라져 있다. 처음 자리로 돌아가면
##    (박자 0도 "곧 사라짐"이지만 보코는 처음 칸) 튀지 않는다. 움직임 줄이기 = 경고 표시는 있고 튐 0
## **실물**: 셸 전부(App.boot · SceneManager PUZZLE 경로 · UIManager · 테마 · 번역) · 실제 W1 모듈 · CodingEditorScreen · 실행 엔진 · PuzzleStage(실제 리그 · 카메라).
## **대역**: TestServices(FakeClock · InMemory 저장 · MemoryLogSink) · 입력 저장 = W1~W4를 끝낸 저장에서 s10 기록만 뺀 것.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P4Main = preload("res://tools/development/auto_playcheck/p4_main.gd")
const B := preload("res://tests/support/program_builder.gd")
const S10: StringName = &"adventure_island.s10"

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


## 한 단계 누르고 그 표현이 끝나 화면에 반영될 때까지(박자 = 부른 횟수)
func _step_to(tick: int) -> void:
	_p.press_step()
	assert_bool(await _p.wait_until(func() -> bool: return _overlay().marks.get_tick() == tick)).override_failure_message("never reached beat %d" % tick).is_true()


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
	for n: int in range(2, 9):
		var a: float = OverlayMarks.feet_angle(n)
		assert_float(sin(a)).override_failure_message("%d beats: %.2f" % [n, a]).is_greater_equal(-0.001)
		for j: int in range(n):
			var bead: float = -PI * 0.5 + TAU * float(j) / float(n)
			assert_float(absf(wrapf(a - bead, -PI, PI))).is_greater_equal(PI / float(n) - 0.001)
