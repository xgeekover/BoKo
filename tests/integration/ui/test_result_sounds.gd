extends GdUnitTestSuite
## (P8-J — BUG-0111) 실행 결과 소리: 아이가 「실행」을 눌러 스테이지를 깨거나 실패하면 결과 소리가 **한 번** 난다(REQ-PLAY-021 · REQ-UI-017 —
## UI_UX_SPEC §6.14 "성공"·"실패" 줄 · GAME_DESIGN §10.2 별 수별 마무리). 소리 = 셸 AudioManager의 재생 기록(sfx_played — 재생 함수를 직접 부르지 않는다).
## ① 성공 = 평가된 별 수의 success_n 한 번(별 3 · 2 · 1 — 실제 기준 해답), 실패 = fail 한 번. 고치기 전 = 하나도 안 남
## ② 떨어짐·물·마지막 목표 소리가 먼저 나고, 결과 소리는 그 소리가 잦아든 뒤(가장 빠른 3배속에서도 겹치지 않음)
## ③ 멈춤·처음 자리로·다시 실행·일시정지 메뉴 「처음 자리로」로 끊으면 안 남 · 결과 연출을 건너뛰면 기다리던 소리도 안 남
## ④ 화면 짝이 없으면 소리도 없다: 튜토리얼이 실패 패널을 숨긴 실행(Q-P4-16) · 해 보기 성공(§5.9 — 성공이 아님). 해 보기 실패는 패널이 뜨므로 한 번
## ⑤ 효과음 음량 설정을 따른다(Sfx 버스) · 헤드리스에서는 재생하지 않는다(기록만)
## **실물**: 셸 전부(App.boot · SceneManager PUZZLE · UIManager · AudioManager) · 실제 W1 모듈 · 평가 사슬 · ExecutionController · PuzzleStage.
## **대역**: TestServices(FakeClock · InMemory 저장 · MemoryLogSink).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Puzzle := preload("res://tests/integration/coding/puzzle_screen_support.gd")
const B := preload("res://tests/support/program_builder.gd")
const S01: StringName = &"adventure_island.s01"
const S02: StringName = &"adventure_island.s02"
const S04: StringName = &"adventure_island.s04"
const S08: StringName = &"adventure_island.s08"
const RESULTS: Array[StringName] = [&"core.sfx.success_1", &"core.sfx.success_2", &"core.sfx.success_3", &"core.sfx.fail"]
const SETTLE_MS: int = 1400            # 결과 소리가 앞 소리를 기다리는 상한(1 s)보다 길게

var _p: P4Shell = null
var _heard: Array[Dictionary] = []     # {ref, ms}


func before_test() -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_audio().sfx_played.connect(func(ref: StringName) -> void: _heard.append({"ref": ref, "ms": Time.get_ticks_msec()}))


func after_test() -> void:
	_p.set_speed(1.0)
	_p.services().settings.set_value(&"audio", &"sfx", 0.8)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _audio() -> AudioManager:
	return _p.sh.main.call(&"audio_manager") as AudioManager


func _enter(stage_id: StringName, program: Dictionary, speed: float = 3.0) -> void:
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id, program)).is_true()
	_p.set_speed(speed)
	_heard.clear()


## 스테이지 데이터의 기준 해답: 성공(별 수) 또는 그 실패 코드
func _reference(stage_id: StringName, stars: int, failure: String = "") -> Dictionary:
	for sol: Dictionary in _p.services().worlds.get_stage(stage_id).reference_solutions():
		var e: Dictionary = sol["expect"]
		if (failure.is_empty() and bool(e.get("success", false)) and int(e.get("stars", 0)) == stars) or (not failure.is_empty() and str(e).contains(failure)):
			return (sol["program"] as Dictionary).duplicate(true)
	assert_bool(false).override_failure_message("%s has no reference solution %d/%s" % [stage_id, stars, failure]).is_true()
	return {}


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
	await _p.sh.frames(1)


func _wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame


## 들린 결과 소리만(차례대로)
func _results() -> Array[StringName]:
	var out: Array[StringName] = []
	for h: Dictionary in _heard:
		if RESULTS.has(h["ref"]):
			out.append(h["ref"])
	return out


func _at_ms(ref: StringName) -> int:
	for h: Dictionary in _heard:
		if h["ref"] == ref:
			return int(h["ms"])
	return -1


func _count(ref: StringName) -> int:
	return _heard.filter(func(h: Dictionary) -> bool: return h["ref"] == ref).size()


func _length_ms(file: String) -> int:
	return int((load("res://assets/audio/sfx/boko_synth/%s.wav" % file) as AudioStream).get_length() * 1000.0)


## @test-id BUG-0111
## ①
func test_a_finished_run_plays_its_result_sound_once() -> void:
	for row: Array in [[S01, 3, ""], [S01, 2, ""], [S04, 1, ""], [S01, 0, "goals_not_met"]]:
		var stage_id: StringName = row[0]
		var stars: int = row[1]
		var tag: String = "%s stars=%d %s" % row
		await _enter(stage_id, _reference(stage_id, stars, String(row[2])))
		await _click(_p.screen.control_bar.run_button)
		assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED if stars > 0 else ExecutionController.State.FAILED)).override_failure_message(tag).is_true()
		await _wait_ms(SETTLE_MS)
		var want: StringName = StringName("core.sfx.success_%d" % stars) if stars > 0 else &"core.sfx.fail"
		assert_array(_results()).override_failure_message("%s: heard %s" % [tag, str(_heard)]).is_equal([want])
		assert_bool(_p.game().leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
		await _p.idle()
		assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
		await _p.idle()


## ②
func test_the_result_waits_for_the_sound_that_is_still_ringing() -> void:
	await _enter(S02, _reference(S02, 0, "fell_void"))                                  # 떨어짐: 3배속이면 휘슬(0.78 s)이 떨어지는 그림(0.4 s)보다 길다
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_until(func() -> bool: return not _results().is_empty())).override_failure_message(str(_heard)).is_true()
	await _wait_ms(SETTLE_MS)
	assert_array(_results()).is_equal([&"core.sfx.fail"])
	assert_int(_count(&"core.sfx.fall")).is_equal(1)
	assert_int(_at_ms(&"core.sfx.fail") - _at_ms(&"core.sfx.fall")).override_failure_message("fail started over the fall whistle: %s" % str(_heard)) \
			.is_greater_equal(_length_ms("fall") - 40)
	_p.screen.control_bar.reset_pressed.emit()
	await _p.sh.frames(3)
	Puzzle.set_program(_p.session(), _reference(S02, 3))                               # 마지막 목표의 팡파르 → 잦아들며 성공 소리
	_heard.clear()
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_until(func() -> bool: return not _results().is_empty())).is_true()
	assert_array(_results()).is_equal([&"core.sfx.success_3"])
	assert_int(_count(&"core.sfx.goal")).is_equal(1)
	assert_int(_at_ms(&"core.sfx.success_3") - _at_ms(&"core.sfx.goal")).override_failure_message(str(_heard)).is_between(400, 700)


func test_a_splash_is_followed_by_one_gentle_fail_sound() -> void:
	await _enter(S08, _reference(S08, 0, "fell_water"), 1.0)
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_state(ExecutionController.State.FAILED)).is_true()
	await _wait_ms(SETTLE_MS)
	assert_array(_results()).is_equal([&"core.sfx.fail"])
	assert_int(_count(&"core.sfx.splash")).is_equal(1)
	assert_int(_at_ms(&"core.sfx.fail") - _at_ms(&"core.sfx.splash")).is_greater_equal(_length_ms("splash"))
	assert_float(AudioManager.sfx_volume_db(&"core.sfx.fail")).override_failure_message("the fail sound must not be boosted").is_less_equal(0.0)


## ③
func test_an_interrupted_run_has_no_result_sound() -> void:
	var walk: Dictionary = _reference(S04, 3)
	await _enter(S04, walk, 1.0)
	var bar: ControlBar = _p.screen.control_bar
	for how: String in ["stop", "reset", "restart", "menu_reset"]:
		await _click(bar.run_button)
		assert_bool(await _p.wait_walking()).override_failure_message("%s: %s" % [how, _p.state_name()]).is_true()
		match how:
			"stop":
				await _click(bar.stop_button)
			"reset":
				await _click(bar.reset_button)
			"restart":
				_p.controller().restart()
				await _p.sh.frames(3)
				await _click(bar.stop_button)
			"menu_reset":
				assert_object(await _p.open_pause()).is_not_null()
				_p.game().set_overlay(GameState.Overlay.PAUSED, false)
				_p.controller().reset()
		await _wait_ms(300)
		assert_array(_results()).override_failure_message("%s: %s" % [how, str(_heard)]).is_empty()
		bar.reset_pressed.emit()
		await _p.sh.frames(3)


func test_skipping_the_ending_drops_the_waiting_sound() -> void:
	await _enter(S01, _reference(S01, 3))
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_state(ExecutionController.State.ENDING)).is_true()
	assert_array(_results()).override_failure_message("the success sound must wait for the goal fanfare").is_empty()
	await _click(_p.screen.control_bar.stop_button)                                    # 결과 연출 중 = 건너뛰기(EC-END2)
	assert_int(_p.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	await _wait_ms(SETTLE_MS)
	assert_array(_results()).override_failure_message(str(_heard)).is_empty()


## ④
func test_no_sound_without_its_picture() -> void:
	(_p.services().save.get_data().ui_state["seen_tips"] as Array).erase(String(TutorialDirector.seen_id(S02)))   # 이 섬의 안내를 아직 안 본 아이
	assert_bool(await _p.enter_stage(S02, _reference(S02, 0, "fell_void"))).is_true()
	_p.set_speed(3.0)
	var tut: TutorialDirector = _p.screen.tutorial
	assert_bool(tut.is_active() and tut.suppresses_failure()).override_failure_message("s02 no longer starts by waiting for the run to end").is_true()
	_heard.clear()
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.FAILED)).is_true()
	await _wait_ms(SETTLE_MS)
	assert_bool(_p.screen.board_frame.get_overlay().failure_panel.visible).is_false()
	assert_array(_results()).override_failure_message("a hidden failure must stay silent: %s" % str(_heard)).is_empty()
	tut.skip()
	_p.screen.control_bar.reset_pressed.emit()
	await _p.sh.frames(3)
	_heard.clear()
	_p.screen.editor.instant_requested.emit(B.program(_reference(S02, 3)))                 # 해 보기로 깃발까지 = "길을 찾았어!"(성공이 아니다)
	assert_bool(await _p.wait_state(ExecutionController.State.EXPLORED)).is_true()
	await _wait_ms(SETTLE_MS)
	assert_array(_results()).override_failure_message(str(_heard)).is_empty()
	_p.screen.control_bar.reset_pressed.emit()
	await _p.sh.frames(3)
	_p.screen.editor.instant_requested.emit(B.program(_reference(S02, 0, "fell_void")))    # 해 보기 실패 = 실패 패널 → 한 번
	assert_bool(await _p.wait_state(ExecutionController.State.FAILED)).is_true()
	await _wait_ms(SETTLE_MS)
	assert_bool(_p.screen.board_frame.get_overlay().failure_panel.visible).is_true()
	assert_array(_results()).is_equal([&"core.sfx.fail"])


## ⑤
func test_the_result_follows_the_volume_setting_and_stays_silent_headless() -> void:
	var sfx: int = AudioServer.get_bus_index(&"Sfx")
	_p.services().settings.set_value(&"audio", &"sfx", 0.0)
	await _enter(S01, _reference(S01, 0, "goals_not_met"))
	assert_bool(_audio().is_output_enabled()).is_false()                                 # 헤드리스(Dummy) — 재생하지 않는다
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_until(func() -> bool: return not _results().is_empty())).is_true()
	var fail: AudioStream = load(_p.services().assets.resolve("core.sfx.fail", "")) as AudioStream
	var players: Array[Node] = _audio().find_children("Sfx*", "AudioStreamPlayer", false, false).filter(
			func(n: Node) -> bool: return (n as AudioStreamPlayer).stream == fail)
	assert_int(players.size()).is_equal(1)
	if players.is_empty():
		return
	assert_str(String((players[0] as AudioStreamPlayer).bus)).is_equal("Sfx")
	assert_bool((players[0] as AudioStreamPlayer).playing).is_false()
	assert_bool(AudioServer.is_bus_mute(sfx)).is_true()
	_p.services().settings.set_value(&"audio", &"sfx", 0.5)
	assert_bool(AudioServer.is_bus_mute(sfx)).is_false()
	assert_float(AudioServer.get_bus_volume_db(sfx)).is_equal_approx(linear_to_db(0.5), 0.01)
