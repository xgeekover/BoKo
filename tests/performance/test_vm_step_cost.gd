extends GdUnitTestSuite
## PB-T07 — BENCH-07 프로그램 묶음을 headless로 돌려 `vm_us_per_step` 기록(TEST_PLAN §3.13). **판정 아님**(기록 전용).
## Queen D-056 C-14: C6 안에서는 프로그램마다 100회, 1,000회는 측정 실행(tests/performance/bench/vm_microbench.gd 단독). 직전 값은
## build/perf/에 두고(git 무시) 같은 기기(OS·CPU 모델)의 직전 값보다 50 % 넘게 느려지면 경고 줄을 표준 출력에 남긴다(push_warning은 쓰지 않는다 —
## 시험 프로필에서 런타임 오류로 집계, DT-12). 이 시험이 보는 것 = 기록이 실제로 생겼는가(묶음 4개 모두 실행·단계 > 0·값 > 0·파일 씀).

const MB := preload("res://tests/performance/bench/vm_microbench.gd")
const REPS: int = 100
const OUT_DIR: String = "res://build/perf/"
const HISTORY: String = "res://build/perf/vm_step_cost_history.json"
const SLOWER_WARN_RATIO: float = 1.5


## @test-id PB-T07
func test_vm_step_cost_recorded() -> void:
	var result: Dictionary = MB.measure(REPS)
	var programs: Dictionary = result["programs"]
	assert_array(programs.keys()).contains_exactly_in_any_order(["maze", "sense_worst", "no_command_loop", "nested_12"])
	for id: Variant in programs.keys():
		var p: Dictionary = programs[id]
		assert_int(int(p["runs"])).is_equal(REPS)
		assert_int(int(p["steps_total"])).override_failure_message(String(id)).is_greater(0)
		assert_float(float(p["vm_us_per_step"])).override_failure_message(String(id)).is_greater(0.0)
		assert_str(String(p["ended_by"])).override_failure_message(String(id)).not_contains("internal_error")
	var path: String = MB.write_result(result, OUT_DIR)
	assert_bool(FileAccess.file_exists(path)).is_true()
	# 같은 기기의 직전 값과 비교(경고만) → 이번 값을 이력에 남긴다
	var key: String = "%s|%s" % [result["device"]["os"], result["device"]["cpu"]]
	var history: Dictionary = {}
	if FileAccess.file_exists(HISTORY):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(HISTORY))
		if typeof(parsed) == TYPE_DICTIONARY:
			history = parsed
	var prev: Variant = history.get(key, null)
	if typeof(prev) == TYPE_DICTIONARY:
		for id2: Variant in programs.keys():
			var before: float = float(((prev as Dictionary).get("programs", {}) as Dictionary).get(String(id2), 0.0))
			var now: float = float((programs[id2] as Dictionary)["vm_us_per_step"])
			if before > 0.0 and now > before * SLOWER_WARN_RATIO:
				print("BOKO_PERF WARN PB-T07 %s vm_us_per_step %.3f > previous %.3f × %.1f (record only)" % [id2, now, before,
						SLOWER_WARN_RATIO])
	var entry: Dictionary = {"programs": {}, "worst": result["worst_us_per_step"], "unix": result["unix"]}
	for id3: Variant in programs.keys():
		(entry["programs"] as Dictionary)[String(id3)] = (programs[id3] as Dictionary)["vm_us_per_step"]
	history[key] = entry
	var f: FileAccess = FileAccess.open(HISTORY, FileAccess.WRITE)
	assert_object(f).is_not_null()
	f.store_string(JSON.stringify(history, "  ", true))
	f.close()
	print("BOKO_PERF PB-T07 reps=%d worst_us_per_step=%.3f budget_low=%d (record only)" % [REPS, float(result["worst_us_per_step"]),
			int(result["frame_step_budget_low"])])
