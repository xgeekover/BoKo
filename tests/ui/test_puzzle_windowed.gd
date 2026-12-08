extends GdUnitTestSuite
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창으로 돌린다, XML = build/ci/<run_id>/gdunit_wnd/) — P3-H 단계 4.
## **ES-T05** `test_window_resize_during_run`(TEST_PLAN §3.9 — 실행 중 창 크기 3번 변경 → SubViewport 크기 갱신(100 ms 디바운스 — ADR-0020), 실행 결과 동일)
## **UX-A09** `test_input_latency_press_and_run`(UI_UX_SPEC §11.2 · UX-R14 · REQ-UI-015 — 버튼 누름 → 눌림 그림까지 ≤ 100 ms, Run → 첫 이동 시작
##   ≤ 300 ms(검증 통과 프로그램)). 입력 = 실제 GUI 길(Viewport.push_input — 마우스 누름·뗌), 시각 = 실제 그린 프레임(RenderingServer.frame_post_draw)
##   의 벽시계(Time.get_ticks_usec). UX-A09는 그림을 재므로 창이 그릴 수 있어야 한다(잠긴 화면 = "창 실행 대기" — 꾸미지 않는다).
## **실물**: 실제 창·셸 전부(App.boot·SceneManager PUZZLE·UIManager·화면·BoardFrame SubViewport·PuzzleStage·실제 절차 보코 리그) ·
##   ExecutionController·HeadlessRunner(기준). **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink) · 견본 모듈 engine_lab(W1 — P4).

const S := preload("res://tests/integration/coding/puzzle_screen_support.gd")
## 실행 중 창 크기 3번(모니터 안에 드는 크기 — 16:9 둘 + 16:10)
const RESIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1440, 900)]
const PRESS_MAX_MS: float = 100.0
const MOVE_MAX_MS: float = 300.0
const TRIALS: int = 3
const DEBOUNCE_SPEC_MS: float = 100.0    # ADR-0020 · UI_UX_SPEC — 제품 상수(BoardFrame.DEBOUNCE_SEC)를 읽지 않는다(그 값을 바꾼 결함도 잡게, Queen D-070)

var _s: S = null
## (P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) 창 그리기 지킴이(tests/support/window_draw_guard.gd): 시험마다 창을 되살린 뒤 몇 프레임 안에
## window_can_draw()가 거짓이면 준비를 건너뛰고 시험 몸통 첫 줄에서 "창 실행 대기"로 바로 실패한다(GdUnit 300 s 한도까지 기다리지 않는다).
var _draw: String = ""


## (Queen D-069) GdUnit 명령줄 도구는 시작할 때와 suite마다 창을 **최소화**한다(GdUnitCmdTool · GdUnitTestSuiteAfterStage) — 최소화된 창은 그리지 않는다
## (`window_can_draw()` = false). P2 그리기 suite처럼 시험마다 창을 되살리고 앞으로 가져온다. 전에는 잠긴 화면(최소화가 먹지 않음)에서만 돌아 통과했다
## (P4-D) 되살리기·앞으로 = 창 그리기 지킴이(아래 _draw)
func before_test() -> void:
	_draw = await WindowDrawGuard.restore(get_tree())


func after_test() -> void:
	if _s != null:
		var errs: Array[Dictionary] = _s.sh.mem_log.unconsumed_errors()
		await _s.close()
		_s = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()
	get_window().size = Vector2i(1920, 1080)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)   # 도구가 둔 상태로 되돌림(P2 suite와 같음)


func _open() -> S:
	_s = S.new()
	await _s.open(self)
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("W1 must run with a real window").is_true()
	assert_bool(await _s.enter(&"engine_lab.s01", S.S01_SOLUTION)).override_failure_message("puzzle screen did not open").is_true()
	return _s


## SubViewport 물리 크기 기대값(BoardFrame 식 — 사각형 논리 크기 × 캔버스 최종 배율 × render_scale, SV-1 상한)
static func expected_render_size(frame: BoardFrame) -> Vector2i:
	var v: Dictionary = QualityPresets.values(frame.get_quality())
	var cs: Vector2 = frame.get_viewport().get_final_transform().get_scale()
	return BoardFrame.capped_size(frame.size * cs * float(v["puzzle_render_scale"]), float(v["puzzle_pixel_cap_mp"]) * BoardFrame.PIXELS_PER_MP)


## @test-id ES-T05
## 실행 중 창 크기 3번 변경 → 바꿀 때마다 BoardFrame SubViewport 물리 크기가 새 사각형에 맞게 다시 계산(디바운스 — 끄는 동안 프레임마다가 아니라
## 멈춘 뒤 한 번 몇 번) · 실행은 끊기지 않고 결과(명령 결과·끝 스냅숏)가 기준(HeadlessRunner)과 같다
func test_window_resize_during_run() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	var s: S = await _open()
	s.set_speed(0.5)                                                                 # 세 번 바꾸는 동안 실행이 이어지게
	var ref: RunReport = s.reference_run()
	var frame: BoardFrame = s.screen.board_frame
	var c: ExecutionController = s.controller()
	s.press_run()
	assert_bool(await s.wait_walking()).is_true()
	var lines: Array[String] = []
	for size: Vector2i in RESIZES:
		assert_bool(c.is_editing_locked()).override_failure_message("run ended before the resize to %s" % size).is_true()
		var before_px: Vector2i = frame.get_render_size()
		var before_n: int = frame.resize_count
		var t0: int = Time.get_ticks_msec()
		get_window().size = size
		# 디바운스: 첫 다시 계산은 크기를 바꾼 뒤 100 ms가 지나서(프레임마다 아님 — 느린 프레임에서도 시각으로 잰다).
		# (Queen D-070) Godot Timer는 프레임 delta를 빼 가며 세므로 시작한 프레임이 통째로 들어가 벽시계로는 **한 프레임까지 일찍** 울린다 —
		# 하한 = 100 ms − 기다리는 동안 본 가장 긴 프레임 − 2 ms, 그리고 바로 다음 프레임에 다시 계산하면 실패(디바운스 없음). 전 하한 90 ms는 풀린 화면의
		# 실제 창 크기 바꾸기(느린 프레임)에서 88 ms로 한 번 걸렸다
		var waited_frames: int = 0
		var longest_frame_ms: float = 0.0
		var last_us: int = Time.get_ticks_usec()
		while frame.resize_count <= before_n and Time.get_ticks_msec() - t0 <= 2000:
			await get_tree().process_frame
			var now_us: int = Time.get_ticks_usec()
			longest_frame_ms = maxf(longest_frame_ms, float(now_us - last_us) / 1000.0)
			last_us = now_us
			waited_frames += 1
		assert_bool(frame.resize_count > before_n).override_failure_message("SubViewport never resized for %s" % size).is_true()
		var first_ms: int = Time.get_ticks_msec() - t0
		var floor_ms: float = DEBOUNCE_SPEC_MS - longest_frame_ms - 2.0
		assert_int(waited_frames).override_failure_message("SubViewport resized on the next frame (%d) — no debounce" % waited_frames).is_greater(1)
		assert_float(float(first_ms)).override_failure_message("SubViewport resized %d ms after the window change (debounce 100 ms, floor %.1f ms = 100 − longest frame %.1f − 2)" % [
				first_ms, floor_ms, longest_frame_ms]).is_greater_equal(floor_ms)
		var updated := func() -> bool:
			return frame.get_render_size() == expected_render_size(frame)
		assert_bool(await s.wait_until(updated, 2000)).override_failure_message("SubViewport size not updated for %s: %s vs %s" % [
				size, frame.get_render_size(), expected_render_size(frame)]).is_true()
		await s.sh.frames(10)                                                         # 디바운스가 끝난 뒤 — 더 바뀌지 않음
		assert_vector(Vector2(frame.get_render_size())).is_equal(Vector2(expected_render_size(frame)))
		assert_vector(Vector2(frame.get_board_viewport().size)).is_equal(Vector2(frame.get_render_size()))
		var recomputed: int = frame.resize_count - before_n
		assert_int(recomputed).override_failure_message("recomputed %d times for one resize (debounce 100 ms)" % recomputed).is_less_equal(3)
		lines.append("%s: %s → %s (recomputed %d, first after %d ms · %d frames · longest frame %.1f ms)" % [size, before_px, frame.get_render_size(), recomputed, first_ms, waited_frames, longest_frame_ms])
	print("ES_T05 %s" % str(lines))
	assert_bool(await s.wait_end()).override_failure_message("run did not end (%s)" % s.state_name()).is_true()
	assert_int(c.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_dict(S.signature(c.get_last_report())).is_equal(S.signature(ref))
	assert_array(s.board_matches_simulation()).is_empty()


## @test-id UX-A09
## 입력 반응 지연(UX-R14): ① 실행 버튼을 누름(마우스 누름 — 실제 GUI 길) → 눌림 모습으로 그린 첫 프레임까지 ≤ 100 ms ② 뗌(= Run) → 보코가 움직이기
## 시작한 첫 그린 프레임까지 ≤ 300 ms(검증 통과 프로그램). 3번 재고(처음 자리로 뒤) 모두 상한 안
func test_input_latency_press_and_run() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	var s: S = await _open()
	assert_bool(DisplayServer.window_can_draw()).override_failure_message("the window cannot draw (screen locked?) — 창 실행 대기").is_true()
	s.set_speed(1.0)
	await s.sh.frames(10)
	var bar: ControlBar = s.screen.control_bar
	var actor: Node3D = s.presenter().get_actor_view()
	var press_ms: Array[float] = []
	var move_ms: Array[float] = []
	for trial: int in range(TRIALS):
		assert_bool(bar.run_button.disabled).is_false()
		var at: Vector2 = bar.run_button.get_global_rect().get_center()
		var start: Vector3 = actor.position
		# ① 누름 → 눌림 그림
		var t0: int = Time.get_ticks_usec()
		_mouse(at, true)
		while bar.run_button.get_draw_mode() != BaseButton.DRAW_PRESSED and Time.get_ticks_usec() - t0 < 2000000:
			await WindowDrawGuard.post_draw(get_tree())
		await WindowDrawGuard.post_draw(get_tree())                                        # 눌림 모습을 그린 프레임이 끝날 때
		press_ms.append(float(Time.get_ticks_usec() - t0) / 1000.0)
		# ② 뗌(= Run) → 첫 이동을 그린 프레임
		var t1: int = Time.get_ticks_usec()
		_mouse(at, false)
		while actor.position.distance_to(start) < 0.001 and Time.get_ticks_usec() - t1 < 3000000:
			await WindowDrawGuard.post_draw(get_tree())
		move_ms.append(float(Time.get_ticks_usec() - t1) / 1000.0)
		assert_bool(actor.position.distance_to(start) >= 0.001).override_failure_message("Boko never moved after Run (trial %d)" % trial).is_true()
		# 다음 회: 멈추고 처음 자리로
		bar.stop_pressed.emit(&"stop")
		bar.reset_pressed.emit()
		await s.sh.frames(5)
	print("UX_A09 press_ms=%s move_ms=%s" % [str(press_ms), str(move_ms)])
	for v: float in press_ms:
		assert_float(v).override_failure_message("press → pressed look took %.1f ms (≤ %.0f)" % [v, PRESS_MAX_MS]).is_less_equal(PRESS_MAX_MS)
	for v2: float in move_ms:
		assert_float(v2).override_failure_message("Run → first move took %.1f ms (≤ %.0f)" % [v2, MOVE_MAX_MS]).is_less_equal(MOVE_MAX_MS)


func _mouse(at: Vector2, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	ev.position = at
	ev.global_position = at
	get_viewport().push_input(ev, true)
