extends GdUnitTestSuite
## PB — PerfSampler 결과 형식 `boko.perf_result` v1(TEST_PLAN §3.13 PB-T08, PERFORMANCE_PLAN §1.2·§1.3·§7.2).
## **대역 사용**: FakePerfSource(모니터 값·시계 고정 — tests/support). PerfSampler·결과 JSON은 실물. 파일은 user://test/perf_sampler/(DT-5).

const OUT_DIR := "perf_sampler"
const FRAME_USEC: int = 16667


func _rids() -> Array[RID]:
	# 서로 다른 RID 두 개(FakePerfSource가 뷰포트별 값을 고르는 열쇠) — 실제 SubViewport 두 개의 RID
	var a: SubViewport = auto_free(SubViewport.new())
	var b: SubViewport = auto_free(SubViewport.new())
	add_child(a)
	add_child(b)
	return [a.get_viewport_rid(), b.get_viewport_rid()]


## 고정 값으로 warmup + window 동안 프레임을 돌린다. 프레임마다 player 1.2 ms · vm_sim 0.8 ms 계측 구간.
func _run(src: FakePerfSource, sampler: PerfSampler, warmup_s: float, window_s: float) -> int:
	sampler.start_run("BENCH-00", 1, warmup_s, window_s)
	var guard := 0
	while not sampler.is_finished() and guard < 100000:
		sampler.add_script_usec(&"player", 1200)
		sampler.add_script_usec(&"vm_sim", 800)
		sampler.add_script_usec(&"unknown_segment", 5000)   # 모르는 구간은 무시
		src.advance_usec(FRAME_USEC)
		sampler.frame()
		guard += 1
	return guard


func _write_and_read(result: Dictionary, file_name: String) -> Dictionary:
	var dir := SubprocessRunner.fresh_dir("test/" + OUT_DIR)
	var path := dir.path_join(file_name)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(PerfSampler.to_json_text(result))
	f.close()
	var parser := JSON.new()
	assert_int(parser.parse(FileAccess.get_file_as_string(path))).is_equal(OK)
	return parser.data as Dictionary


## @test-id PB-T08
func test_perf_result_has_cpu_gpu_fields() -> void:
	var rids := _rids()
	var src := FakePerfSource.new()
	src.cpu_ms_by_rid = {rids[0]: 1.0, rids[1]: 0.5}
	src.gpu_ms_by_rid = {}            # GPU 타이머가 0만 준다(macOS M4 Compatibility와 같음 — F4-E1)
	var sampler := PerfSampler.new(src)
	sampler.register_viewport("root", rids[0])
	sampler.register_viewport("puzzle_board", rids[1])
	assert_int(src.measure_calls.size()).is_equal(2)
	assert_bool(bool(src.measure_calls[0]["enabled"])).is_true()
	_run(src, sampler, 0.5, 3.0)       # 3 s 측정 창(계획 표: "3 s 돌려")
	var meta := {"run_id": "20261130T000000Z-BENCH-00-r1-test", "started_at_unix": 1795833600,
			"build": {"core_version": "0.1.0", "build_kind": "test"}, "settings": {"quality": "low"}}
	var r := _write_and_read(sampler.build_result(meta), "unsupported.json")
	# 머리·형식
	assert_str(String(r["format"])).is_equal("boko.perf_result")
	assert_int(int(r["schema_version"])).is_equal(1)
	assert_str(String(r["result"])).is_equal("COMPLETED")
	for k: String in ["run_id", "bench_id", "rep", "started_at_unix", "warmup_s", "window_s", "build", "device", "settings", "conditions",
			"gpu_timer_supported", "frames", "frame_ms", "first_entry_hitch_ms", "samples", "frame_cpu_gpu", "marks", "result"]:
		assert_bool(r.has(k)).override_failure_message("missing field " + k).is_true()
	for k: String in ["core_version", "git_commit", "git_dirty", "godot_version", "build_kind", "export_preset"]:
		assert_bool((r["build"] as Dictionary).has(k)).override_failure_message("build." + k).is_true()
	for k: String in ["device_id", "class", "os", "cpu", "threads", "ram_mib", "gpu", "gpu_driver", "video_api_line", "rendering_driver",
			"display", "os_scale_percent"]:
		assert_bool((r["device"] as Dictionary).has(k)).override_failure_message("device." + k).is_true()
	assert_float(float(r["window_s"])).is_equal_approx(3.0, 0.0001)
	var frames := int(r["frames"])
	assert_int(frames).is_between(178, 182)          # 3 s ÷ 16.667 ms ≈ 180
	assert_int((r["frame_ms"] as Array).size()).is_equal(frames)
	assert_float(float((r["frame_ms"] as Array)[0])).is_equal_approx(16.667, 0.001)
	# CPU 필드 — samples[]마다 1 s CPU 시간(§7.2 이름 cpu_process_ms_1s·cpu_physics_ms_1s) + 모니터
	var samples: Array = r["samples"]
	assert_int(samples.size()).is_greater_equal(frames / PerfSampler.SAMPLE_EVERY_FRAMES)
	for s: Variant in samples:
		for k: String in ["t_s", "draw_calls", "primitives", "objects", "static_mib", "video_mib", "texture_mib", "buffer_mib", "nodes",
				"objects_total", "resources", "orphans", "cpu_process_ms_1s", "cpu_physics_ms_1s"]:
			assert_bool((s as Dictionary).has(k)).override_failure_message("samples[]." + k).is_true()
	assert_float(float((samples[0] as Dictionary)["cpu_process_ms_1s"])).is_equal_approx(3.9, 0.001)
	assert_float(float((samples[0] as Dictionary)["cpu_physics_ms_1s"])).is_equal_approx(0.8, 0.001)
	assert_int((r["samples_1s"] as Array).size()).is_between(3, 4)   # t = 0·1·2(·3) s
	# 프레임별 CPU/GPU 원자료 — 모든 계열이 프레임 수만큼
	var fcg: Dictionary = r["frame_cpu_gpu"]
	for k: String in ["cpu_script_ms", "vm_sim_ms", "player_ms", "editor_ms", "hook_ms", "cpu_render_ms", "gpu_render_ms"]:
		assert_bool(fcg.has(k)).override_failure_message("frame_cpu_gpu." + k).is_true()
		assert_int((fcg[k] as Array).size()).is_equal(frames)
	assert_float(float((fcg["cpu_script_ms"] as Array)[0])).is_equal_approx(2.0, 0.001)      # player 1.2 + vm 0.8(모르는 구간 제외)
	assert_float(float((fcg["player_ms"] as Array)[0])).is_equal_approx(1.2, 0.001)
	assert_float(float((fcg["cpu_render_ms"] as Array)[0])).is_equal_approx(1.55, 0.001)   # 1.0 + 0.5 + frame setup 0.05
	assert_array(fcg["measured_viewports"] as Array).is_equal(["root", "puzzle_board"])
	# GPU 값이 전 프레임 0 → gpu_timer_supported = false, 요약 = "미지원"(0으로 적지 않음)
	assert_bool(bool(r["gpu_timer_supported"])).is_false()
	var summ: Dictionary = r["summary"]
	assert_str(str(summ["gpu_render_ms"])).is_equal("미지원")
	assert_int(typeof(summ["gpu_render_ms"])).is_equal(TYPE_STRING)
	for k: String in ["cpu_process_ms_1s", "cpu_physics_ms_1s", "cpu_script_ms", "vm_sim_ms", "player_ms", "editor_ms", "hook_ms",
			"cpu_render_ms"]:
		assert_bool(summ.has(k)).override_failure_message("summary." + k).is_true()
		assert_int(typeof(summ[k])).is_equal(TYPE_DICTIONARY)
	assert_float(float((summ["cpu_render_ms"] as Dictionary)["median"])).is_equal_approx(1.55, 0.001)
	assert_float(float(summ["fps_avg"])).is_equal_approx(60.0, 0.1)
	assert_float(float(summ["frame_ms_p95"])).is_equal_approx(16.667, 0.001)
	assert_float(float(summ["low1_fps"])).is_equal_approx(60.0, 0.1)
	# GPU 타이머가 값을 주면 supported = true, 요약 = 수치(중앙값·p95·최대)
	var src2 := FakePerfSource.new()
	src2.gpu_ms_by_rid = {rids[0]: 2.5, rids[1]: 1.0}
	var sampler2 := PerfSampler.new(src2)
	sampler2.register_viewport("root", rids[0])
	sampler2.register_viewport("puzzle_board", rids[1])
	_run(src2, sampler2, 0.0, 3.0)
	var r2 := _write_and_read(sampler2.build_result({}), "supported.json")
	assert_bool(bool(r2["gpu_timer_supported"])).is_true()
	assert_int(typeof((r2["summary"] as Dictionary)["gpu_render_ms"])).is_equal(TYPE_DICTIONARY)
	assert_float(float(((r2["summary"] as Dictionary)["gpu_render_ms"] as Dictionary)["median"])).is_equal_approx(3.5, 0.001)
	assert_str(String(r2["result"])).is_equal("COMPLETED")
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path("user://test/" + OUT_DIR))


# 측정 규칙(계획 표 밖 — §1.2 정의 확인, ID 없음): 워밍업 버림·hitch, 중단, 백분위·1 % low, 표식
func test_sampler_window_rules() -> void:
	var src := FakePerfSource.new()
	var sampler := PerfSampler.new(src)
	sampler.start_run("BENCH-02", 3, 1.0, 2.0)
	# 워밍업 중 한 번 끊김(250 ms) → first_entry_hitch_ms, frame_ms에는 들어가지 않는다
	for i: int in range(5):
		src.advance_usec(250000 if i == 2 else FRAME_USEC)
		sampler.frame()
	assert_bool(sampler.is_measuring()).is_false()
	while not sampler.is_measuring():
		src.advance_usec(FRAME_USEC)
		sampler.frame()
	sampler.mark("hub_interactive", {"world": "test_world"})
	while not sampler.is_finished():
		src.advance_usec(FRAME_USEC)
		sampler.frame()
	var r := sampler.build_result({})
	assert_float(float(r["first_entry_hitch_ms"])).is_equal_approx(250.0, 0.001)
	assert_float(PerfSampler.percentile(r["frame_ms"] as Array, 1.0)).is_equal_approx(16.667, 0.001)
	assert_int(int(r["rep"])).is_equal(3)
	assert_str(String(((r["marks"] as Array)[0] as Dictionary)["name"])).is_equal("hub_interactive")
	# 중단 → ABORTED + 이유
	var s2 := PerfSampler.new(src)
	s2.start_run("BENCH-01", 1, 0.0, 30.0)
	src.advance_usec(FRAME_USEC)
	s2.frame()
	s2.abort("script_error")
	var r2 := s2.build_result({})
	assert_str(String(r2["result"])).is_equal("ABORTED")
	assert_str(String(r2["abort_reason"])).is_equal("script_error")
	# 백분위 = 최근접 순위법, 1 % low = 100프레임 미만이면 "표본 부족"
	var xs: Array = []
	for i: int in range(1, 101):
		xs.append(float(i))
	assert_float(PerfSampler.percentile(xs, 0.95)).is_equal(95.0)
	assert_float(PerfSampler.percentile(xs, 0.50)).is_equal(50.0)
	assert_float(float(PerfSampler.low1_fps(xs))).is_equal_approx(10.0, 0.001)   # 가장 느린 1 % = 100 ms
	assert_str(str(PerfSampler.low1_fps([16.7, 16.7]))).is_equal("표본 부족")
