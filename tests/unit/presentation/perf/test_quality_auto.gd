extends GdUnitTestSuite
## 자동 화질(D-194): 그래픽 칩 → 시작 화질(QualityAdvisor) · 설정과의 관계(quality_auto) · 느리면 내리기(QualityGuard).


func after_test() -> void:
	QualityPresets.set_auto_quality(&"")
	QualityPresets.set_lite(false)


func test_adapter_names_pick_a_starting_quality() -> void:
	var expected: Dictionary = {
		"": &"low", "llvmpipe (LLVM 17.0.6, 256 bits)": &"low", "Microsoft Basic Render Driver": &"low", "SwiftShader Device": &"low",
		"Intel(R) UHD Graphics 620": &"low", "Intel(R) HD Graphics 4000": &"low", "Intel(R) Iris(R) Xe Graphics": &"medium",
		"Intel(R) Arc(TM) A750 Graphics": &"high", "Apple M4": &"high", "Apple M1 Pro": &"high",
		"NVIDIA GeForce RTX 3060/PCIe/SSE2": &"high", "NVIDIA GeForce GTX 1060 6GB": &"high", "NVIDIA GeForce GT 710": &"medium",
		"AMD Radeon RX 6600": &"high", "AMD Radeon RX 580": &"medium", "AMD Radeon(TM) Graphics": &"medium", "AMD Radeon HD 6450": &"low",
		"VMware SVGA 3D": &"low", "Some Future Chip": &"low",
	}
	for name: String in expected:
		assert_str(String(QualityAdvisor.recommend(name))).override_failure_message(name).is_equal(String(expected[name]))


func test_new_settings_are_auto_and_choosing_a_quality_ends_auto_even_for_the_same_value() -> void:
	var s := SettingsData.create_default("ko")
	assert_bool(bool(s.get_value("display", "quality_auto"))).is_true()
	QualityPresets.set_auto_quality(&"medium")
	assert_str(String(QualityPresets.from_settings(s))).is_equal("medium")
	assert_str(String(s.get_value("display", "quality"))).is_equal("low")
	assert_bool(s.ends_auto("display", "quality")).is_true()
	assert_bool(s.set_value_checked("display", "quality", "low")).is_true()      # 이미 low여도 자동이 꺼진다
	assert_bool(bool(s.get_value("display", "quality_auto"))).is_false()
	assert_str(String(QualityPresets.from_settings(s))).is_equal("low")
	assert_bool(s.set_value_checked("display", "quality_auto", true)).is_true()
	assert_str(String(QualityPresets.from_settings(s))).is_equal("medium")


func test_old_settings_files_keep_a_chosen_quality_and_turn_the_old_default_into_auto() -> void:
	for row: Array in [["low", true], ["medium", false], ["high", false]]:
		var doc: Dictionary = SettingsData.create_default("ko").to_dict()
		(doc["display"] as Dictionary).erase("quality_auto")
		(doc["display"] as Dictionary)["quality"] = row[0]
		var r: Result = SettingsData.from_dict(doc)
		assert_bool(r.ok).is_true()
		assert_bool(bool((r.value as SettingsData).get_value("display", "quality_auto"))).override_failure_message(String(row[0])).is_equal(row[1])
		assert_str(String((r.value as SettingsData).get_value("display", "quality"))).is_equal(row[0])
	# 새 앱이 쓴 값은 그대로 읽는다(자동을 끄고 낮음을 고른 아이)
	var chosen := SettingsData.create_default("ko")
	chosen.set_value_checked("display", "quality", "low")
	assert_bool(bool((SettingsData.from_dict(chosen.to_dict()).value as SettingsData).get_value("display", "quality_auto"))).is_false()


func test_lite_only_changes_low() -> void:
	var low: Dictionary = QualityPresets.values(&"low")
	var high: Dictionary = QualityPresets.values(&"high")
	QualityPresets.set_lite(true)
	assert_int(int(QualityPresets.values(&"low")["msaa_3d"])).is_equal(Viewport.MSAA_DISABLED)
	assert_float(float(QualityPresets.values(&"low")["puzzle_render_scale"])).is_equal(0.75)
	assert_float(float(QualityPresets.values(&"low")["scaling_3d_scale"])).is_equal(1.0)
	assert_dict(QualityPresets.values(&"high")).is_equal(high)
	QualityPresets.set_lite(false)
	assert_dict(QualityPresets.values(&"low")).is_equal(low)


func test_guard_steps_down_after_two_slow_windows_and_never_touches_a_chosen_high() -> void:
	var services: AppServices = TestServices.build()
	services.settings.load_or_default()
	var guard: QualityGuard = auto_free(QualityGuard.new())
	guard.bind(services)
	QualityPresets.set_auto_quality(&"high")
	assert_int(_run(guard, 40.0, 5.0)).is_equal(0)                 # 자리 잡기 2초 + 창 하나 = 아직
	assert_int(_run(guard, 40.0, 4.0)).is_equal(1)
	assert_str(String(QualityPresets.auto_quality())).is_equal("medium")
	assert_int(_run(guard, 40.0, 9.0)).is_equal(1)
	assert_int(_run(guard, 40.0, 9.0)).is_equal(1)                 # 낮음 → 가벼운 낮음
	assert_bool(QualityPresets.is_lite()).is_true()
	assert_int(_run(guard, 40.0, 30.0)).is_equal(0)                # 더 내릴 곳 없음
	QualityPresets.set_lite(false)
	services.settings.set_value(&"display", &"quality", "high")
	assert_int(_run(guard, 40.0, 30.0)).is_equal(0)
	assert_str(String(QualityPresets.from_settings(services.settings.get_settings()))).is_equal("high")


func test_guard_ignores_fast_frames_single_hitches_and_hidden_windows() -> void:
	var services: AppServices = TestServices.build()
	services.settings.load_or_default()
	var guard: QualityGuard = auto_free(QualityGuard.new())
	guard.bind(services)
	QualityPresets.set_auto_quality(&"high")
	assert_int(_run(guard, 16.7, 20.0)).is_equal(0)
	for k: int in range(6):
		_run(guard, 16.7, 2.9)
		guard.feed(400.0, true)                                     # 불러오기 멈칫
	for k: int in range(400):
		guard.feed(60.0, false)                                     # 가린 창
	assert_str(String(QualityPresets.auto_quality())).is_equal("high")


func _run(guard: QualityGuard, frame_ms: float, seconds: float) -> int:
	var lowered: int = 0
	for k: int in range(int(seconds * 1000.0 / frame_ms)):
		lowered += 1 if guard.feed(frame_ms, true) else 0
	return lowered


func test_radeon_numbers_are_read_from_the_first_group_only() -> void:
	assert_str(String(QualityAdvisor.recommend("AMD Radeon RX 580 Series (radeonsi, polaris10, LLVM 17.0.6, DRM 3.57)"))).is_equal("medium")
	assert_str(String(QualityAdvisor.recommend("ANGLE (AMD, AMD Radeon RX 580 Direct3D11 vs_5_0 ps_5_0, D3D11-31.0)"))).is_equal("medium")
	assert_str(String(QualityAdvisor.recommend("AMD Radeon RX 7600 (radeonsi, navi33)"))).is_equal("high")


## 틀마다 0.25초를 넘는 아주 느린 컴퓨터와, 끊김이 섞인 느린 컴퓨터도 내린다
func test_guard_also_saves_the_slowest_machines() -> void:
	var services: AppServices = TestServices.build()
	services.settings.load_or_default()
	var guard: QualityGuard = auto_free(QualityGuard.new())
	guard.bind(services)
	QualityPresets.set_auto_quality(&"high")
	assert_int(_run(guard, 260.0, 12.0)).is_greater_equal(1)
	QualityPresets.set_auto_quality(&"high")
	guard.call(&"_restart", QualityGuard.SETTLE_SEC)
	var lowered: int = 0
	for k: int in range(16):
		lowered += _run(guard, 60.0, 2.4)
		lowered += 1 if guard.feed(255.0, true) else 0
	assert_int(lowered).is_greater_equal(1)


## 창 없는 실행(그래픽 칩 없음)에서는 스스로 내리지 않는다 — 느린 시험 기계가 다른 시험의 화질을 바꾸지 않게
func test_guard_sleeps_without_a_graphics_chip() -> void:
	var services: AppServices = TestServices.build()
	services.settings.load_or_default()
	var guard: QualityGuard = auto_free(QualityGuard.new())
	guard.bind(services)
	assert_bool(bool(guard.call(&"_watching"))).is_false()
	assert_bool(QualityPresets.is_lite()).is_false()
