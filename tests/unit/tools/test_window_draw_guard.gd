extends GdUnitTestSuite
## 창 그리기 지킴이 `tests/support/window_draw_guard.gd`(P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) — 계획 표 밖 회귀 시험(ID 없음), headless C6.
## **일부러 넣은 고장**으로 판별력을 본다: ① 그릴 수 없는 창(그리기 질의가 늘 거짓) → 정해 둔 프레임 수 안에 "창 실행 대기" 이유를 돌려준다
## (300 s 기다리지 않음) ② 몇 프레임 뒤 그릴 수 있게 됨 → "" ③ headless → 곧바로 이유 ④ 오지 않는 신호 기다림 → 시간 상한에 false로 돌아옴
## ⑤ 오는 신호 → true(상한보다 훨씬 빨리) ⑥ stop: 이유가 있으면 true(시험 몸통이 return), 없으면 false.
## 실제 창 경로(DisplayServer 되살리기)는 W1 창 suite 7개가 쓴다. **실물만**(대역 없음 — 그리기 질의는 이 시험이 넣는 함수).

signal _never
signal _soon


func test_restore_fails_fast_when_the_window_cannot_draw() -> void:
	var calls: Array[int] = [0]
	var never_draws := func() -> bool:
		calls[0] += 1
		return false
	var t0: int = Time.get_ticks_msec()
	var f0: int = Engine.get_process_frames()
	var why: String = await WindowDrawGuard.restore(get_tree(), 12, never_draws)
	assert_str(why).starts_with(WindowDrawGuard.WAIT_TAG)
	assert_str(why).contains("12 frames")
	assert_int(calls[0]).is_equal(12)
	assert_int(Engine.get_process_frames() - f0).is_between(12, 14)
	assert_int(Time.get_ticks_msec() - t0).override_failure_message("guard waited too long").is_less(5000)


func test_restore_passes_once_the_window_can_draw() -> void:
	var calls: Array[int] = [0]
	var draws_on_third := func() -> bool:
		calls[0] += 1
		return calls[0] >= 3
	var why: String = await WindowDrawGuard.restore(get_tree(), 30, draws_on_third)
	assert_str(why).is_empty()
	assert_int(calls[0]).is_equal(3)


func test_restore_in_headless_is_a_wait_reason_at_once() -> void:
	if DisplayServer.get_name() != "headless":
		return                                    # 창 실행에서는 이 갈래를 보지 않는다(실제 창은 되살아난다)
	var f0: int = Engine.get_process_frames()
	var why: String = await WindowDrawGuard.restore(get_tree())
	assert_str(why).starts_with(WindowDrawGuard.WAIT_TAG)
	assert_str(why).contains("headless")
	assert_int(Engine.get_process_frames() - f0).is_less_equal(1)


func test_wait_signal_has_a_time_limit() -> void:
	var t0: int = Time.get_ticks_msec()
	var got: bool = await WindowDrawGuard.wait_signal(get_tree(), _never, 200)
	var waited: int = Time.get_ticks_msec() - t0
	assert_bool(got).is_false()
	assert_int(waited).is_between(150, 3000)
	assert_int(_never.get_connections().size()).override_failure_message("waiter left connected").is_equal(0)


func test_wait_signal_returns_true_when_the_signal_comes() -> void:
	get_tree().create_timer(0.05).timeout.connect(func() -> void: _soon.emit())
	var t0: int = Time.get_ticks_msec()
	var got: bool = await WindowDrawGuard.wait_signal(get_tree(), _soon, 5000)
	assert_bool(got).is_true()
	assert_int(Time.get_ticks_msec() - t0).is_less(2000)
	assert_int(_soon.get_connections().size()).is_equal(0)
	# post_draw도 상한 안에 돌아온다(headless에서 그리기 신호가 오든 안 오든)
	var t1: int = Time.get_ticks_msec()
	await WindowDrawGuard.post_draw(get_tree(), 300)
	assert_int(Time.get_ticks_msec() - t1).is_less(3000)


func test_stop_reports_only_a_reason() -> void:
	assert_bool(WindowDrawGuard.stop(self, "")).is_false()
	var stopped: Array[bool] = [false]
	assert_failure(func() -> void: stopped[0] = WindowDrawGuard.stop(self, "창 실행 대기 — test")) \
		.is_failed().has_message("창 실행 대기 — test")
	assert_bool(stopped[0]).is_true()
