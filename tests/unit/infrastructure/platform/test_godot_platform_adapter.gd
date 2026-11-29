extends GdUnitTestSuite
## GodotPlatformAdapter · SystemClock(ARCHITECTURE §5.6·§5.8, ADR-0025) — 실물. headless에서 확인할 수 있는 것만:
## 값의 범위·꼴, 종료 처리기 위임, 시계 단조성. 창·디스플레이 적용(apply_display)은 창 모드에서만 의미가 있다(P1-E W1).
## FakePlatform(대역)이 같은 포트를 지키는지도 함께 본다. 계획 ID 없음.


func test_queries_return_contract_values() -> void:
	var p := GodotPlatformAdapter.new()
	assert_array([&"windows", &"macos", &"linux", &"other"]).contains([p.get_os_family()])
	assert_array(["ko", "en"]).contains([p.get_preferred_locale()])
	assert_bool(p.is_debug_build()).is_equal(OS.is_debug_build())
	assert_bool(p.has_build_feature(&"bench")).is_false()
	assert_bool(p.has_build_feature(&"pc")).is_true()   # 데스크톱 기능 태그
	assert_int(typeof(p.get_user_args())).is_equal(TYPE_PACKED_STRING_ARRAY)
	assert_float(p.get_screen_scale()).is_greater(0.0)
	assert_int(p.get_memory_usage_bytes()).is_greater(0)
	assert_str(p.get_user_data_dir_display()).is_not_empty()


func test_request_quit_goes_through_handler() -> void:
	var codes: Array = []
	var p := GodotPlatformAdapter.new(FakeClock.new(), func(code: int) -> void: codes.append(code))
	p.request_quit(3)
	assert_array(codes).is_equal([3])
	var silent := GodotPlatformAdapter.new()   # 처리기가 없으면 아무것도 하지 않는다(트리에 직접 닿지 않음 — R-3)
	silent.request_quit(0)
	silent.set_quit_handler(func(code: int) -> void: codes.append(code + 10))
	silent.request_quit(1)
	assert_array(codes).is_equal([3, 11])


func test_system_clock_is_monotonic_and_wall_clock_plausible() -> void:
	var c := SystemClock.new()
	var a := c.now_msec()
	var b := c.now_msec()
	assert_int(b).is_greater_equal(a)
	assert_int(c.unix_now()).is_greater(1764000000)   # 2025-11 이후
	SystemClock.delay_msec(0)                          # 0 = 기다리지 않음


func test_fake_platform_injects_lock_results() -> void:
	for status: StringName in [&"acquired", &"acquired_stale", &"held", &"unavailable"]:
		var p := FakePlatform.with_lock(status)
		p.lock_holder_started_unix = 123
		var r := p.acquire_instance_lock("user://test/x/")
		assert_str(String(r.status)).is_equal(String(status))
		assert_int(r.holder_started_unix).is_equal(123 if status == &"held" else 0)
		assert_bool(r.error != null).is_equal(status == &"unavailable")
		assert_array(p.acquire_calls).is_equal(["user://test/x/"])
	var q := FakePlatform.new()
	q.fail_next_refresh()
	assert_bool(q.refresh_instance_lock()).is_false()   # LK-7 잠금 잃음 주입
	assert_bool(q.refresh_instance_lock()).is_true()
	assert_int(q.refresh_calls).is_equal(2)
	q.release_instance_lock()
	assert_int(q.release_calls).is_equal(1)
	q.apply_display(&"fullscreen", false, 30)
	assert_int(q.apply_display_calls.size()).is_equal(1)
