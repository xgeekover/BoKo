extends GdUnitTestSuite
## 벤치 요약 도구 `tools/development/summarize_bench.py`(PERFORMANCE_PLAN §1.2·§3.1·§3.2·PT-06·§10.2) — 계획 표 밖 회귀 시험(ID 없음 —
## Phase 2 수정 라운드 B-01·B-02·B-03·B-08·B-10). **실물**: 도구를 하위 프로세스(`python3 -I`)로 돌린다. 입력 세션 폴더는 이 시험이
## 런처(`run_bench.sh`·`run_bench.ps1`)가 쓰는 모양 그대로 `user://test/summarize_bench/`에 만든다(숫자는 손으로 정한 견본 — 대역 없음).

const TOOL := "tools/development/summarize_bench.py"
const ROOT_REL := "test/summarize_bench"
const STAMP := "20261205T010000Z"

var _root := ""


func before_test() -> void:
	_root = SubprocessRunner.fresh_dir(ROOT_REL)


func after_test() -> void:
	SubprocessRunner.remove_tree(_root)


# ------------------------------------------------------------------------------------------------ 견본 만들기
func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## 실행 폴더 하나(런처 모양). o 키: bench, hub(bool), kind(실행 이름의 종류 조각 — 예 puzzleA_run, hub보다 먼저), rep, meas, tag, fps, rss_mib,
## cpu_pct, gpu(Array), scope, device(Dictionary), build(Dictionary), conditions(Dictionary), quality, scale, threads(-1 = 결과 파일에 없음),
## content_stats(Dictionary — 퍼즐 실제 장면), frame_ms(Array — 없으면 fps로 120개 같은 값)
func _run(base: String, o: Dictionary) -> String:
	var bench := String(o.get("bench", "BENCH-02"))
	var meas := String(o.get("meas", "real_use"))
	var tag := String(o.get("tag", ""))
	var kind := String(o.get("kind", "hub" if bool(o.get("hub", false)) else ""))
	var run_id := "%s-%s%s-r%d-%s%s" % [STAMP, bench, kind, int(o.get("rep", 1)), meas,
			("-" + tag) if not tag.is_empty() else ""]
	var dir := base.path_join(run_id)
	var fps := float(o.get("fps", 40.0))
	var frame_ms: Array = []
	for i: int in range(120):
		frame_ms.append(1000.0 / fps)
	if o.has("frame_ms"):                                # P4-D CR-J2-4 — 프레임 시간을 손으로 정한 견본
		frame_ms = (o["frame_ms"] as Array).duplicate()
	var device: Dictionary = (o.get("device", {"os": "macOS 27.2", "cpu": "Apple M4", "threads": 10}) as Dictionary).duplicate()
	if int(o.get("threads", 0)) == -1:
		device.erase("threads")
	elif o.has("threads"):
		device["threads"] = int(o["threads"])
	var result := {"format": "boko.perf_result", "schema_version": 1, "run_id": run_id, "bench_id": bench, "rep": int(o.get("rep", 1)),
		"settings": {"quality": String(o.get("quality", "low")), "resolution": "1280x720", "render_scale": float(o.get("scale", 1.0)),
			"vsync": meas == "real_use", "max_fps": 60 if meas == "real_use" else 0, "content": "standin", "measurement": meas},
		"device": device,
		"build": o.get("build", {"git_commit": "abc1234", "git_dirty": false, "source": "build_info.json"}),
		"frames": frame_ms.size(), "window_s": 3.0, "frame_ms": frame_ms, "summary": {"fps_avg": fps},
		"samples_1s": [{"t_s": 1.0, "cpu_process_ms_1s": 5.0, "cpu_physics_ms_1s": 0.1}], "samples": [{"nodes": 10}],
		"frame_cpu_gpu": {"cpu_script_ms": [0.2], "player_ms": [0.1], "vm_sim_ms": [0.0], "cpu_render_ms": [2.0], "gpu_render_ms": [0.0]},
		"gpu_timer_supported": false, "result": "COMPLETED"}
	if o.has("content_stats"):
		result["content_stats"] = o["content_stats"]
	if o.has("frames_drawn"):
		result["frames_drawn"] = int(o["frames_drawn"])
	_write(dir.path_join(run_id + ".json"), JSON.stringify(result))
	_write(dir.path_join("conditions.json"), JSON.stringify(o.get("conditions", {"load_avg_1m_before": 0.5, "load_ok": true,
			"other_godot_processes": 0, "process_count_method": "executable_name", "power": "AC Power"})))
	var rss := "t_s,rss_kib\n"
	var cpu := "t_s,proc_cpu_time_s,proc_cpu_pct\n"
	var gpu := "t_s,gpu_util_pct,scope\n"
	var gvals: Array = o.get("gpu", [10, 12, 11, 9, 10, 12, 11, 10, 9, 10])
	var scope := String(o.get("scope", "system"))
	for i: int in range(12):
		var t := float(i + 1)
		rss += "%.2f,%d\n" % [t, int(float(o.get("rss_mib", 200.0)) * 1024.0)]
		cpu += "%.2f,%.3f,%.1f\n" % [t, t, float(o.get("cpu_pct", 50.0))]
	for i: int in range(gvals.size()):
		gpu += "%.2f,%s,%s\n" % [float(i + 5), str(gvals[i]), scope]
	_write(dir.path_join("rss.csv"), rss)
	_write(dir.path_join("cpu.csv"), cpu)
	_write(dir.path_join("gpu_util.csv"), gpu)
	_write(dir.path_join("stdout.log"), "BOKO_MARK bench_start t=500 bench=%s\n" % bench)
	return run_id


func _summarize(session: String) -> Dictionary:
	var out_dir := _root.path_join("out_" + session.get_file())
	var r := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(TOOL), session, out_dir]), 60)
	assert_str(String(r["output"])).not_contains("Traceback")   # 예상 밖 도구 오류(DT-12 — 하위 프로세스는 출력으로 본다)
	var parser := JSON.new()
	var summary: Dictionary = {}
	if parser.parse(FileAccess.get_file_as_string(out_dir.path_join("summary.json"))) == OK:
		summary = parser.data
	return {"exit": int(r["exit"]), "output": String(r["output"]), "summary": summary,
		"tables": FileAccess.get_file_as_string(out_dir.path_join("tables.md"))}


func _config(summary: Dictionary, bench: String, meas: String, scene: String = "standin") -> Dictionary:
	for e: Dictionary in (summary.get("configs", []) as Array):
		if String(e["bench"]) == bench and String(e["measurement"]) == meas and String(e["scene"]) == scene:
			return e
	return {}


# ------------------------------------------------------------------------------------------------ B-03
# Windows 세션(run_bench.ps1 모양 — runs/ 없이 <stamp>/<run_id>, 조건 키 cpu_load_pct_10s_before)을 이 Mac(10코어)에서 요약해도
# CPU 사용률은 **측정한 기기의** 논리 코어 수(결과 device.threads, 없으면 세션 device.json)로 나눈다. 조건 키가 Windows 것이어도 죽지 않는다.
func test_cpu_percent_is_normalized_by_the_measured_device_threads() -> void:
	var win := _root.path_join("win")
	var base := win.path_join(STAMP)
	_write(base.path_join("device.json"), JSON.stringify({"device_id": "RD-LOW-01", "class": "low", "threads": 4, "cores": 2}))
	var cond := {"other_godot_processes": 0, "cpu_load_pct_10s_before": 8.0, "load_ok": true, "power": "ac"}
	var dev := {"os": "Windows 10 (build 19045)", "cpu": "Intel Core i5-7200U", "threads": 4}
	_run(base, {"bench": "BENCH-00", "cpu_pct": 280.0, "device": dev, "conditions": cond, "scope": "process"})
	_run(base, {"bench": "BENCH-02", "hub": true, "cpu_pct": 280.0, "device": dev, "conditions": cond, "scope": "process"})
	var got := _summarize(win)
	assert_int(int(got["exit"])).override_failure_message(String(got["output"])).is_equal(0)
	assert_str(String(got["tables"])).is_not_empty()
	var runs: Array = (got["summary"] as Dictionary).get("runs", [])
	assert_int(runs.size()).is_equal(2)
	for r: Dictionary in runs:
		assert_float(float(r["proc_cpu_pct_norm_med"])).override_failure_message(str(r)).is_equal_approx(70.0, 0.05)   # 280 ÷ 4
		assert_int(int((r["cores"] as Dictionary)["threads"])).is_equal(4)
		var mc2: Dictionary = r["mc2"]
		assert_str(String(mc2["metric"])).is_equal("cpu_load_pct_10s_before")
		assert_float(float(mc2["value"])).is_equal_approx(8.0, 0.001)
		assert_bool(bool(mc2["ok"])).is_true()
	assert_array((got["summary"] as Dictionary)["checks"]["cores"] as Array).is_equal([4.0])   # JSON 숫자 = float
	assert_str(String(got["tables"])).contains("논리 코어 4")
	assert_str(String(got["tables"])).contains("cpu_load_pct_10s_before")
	# 결과 파일·device.json 어디에도 코어 수가 없으면 분석하는 컴퓨터 값으로 나누지 않는다("기록 없음")
	var bare := _root.path_join("bare")
	_run(bare.path_join(STAMP), {"bench": "BENCH-00", "cpu_pct": 280.0, "threads": -1, "device": {"os": "Windows 10"}, "conditions": cond})
	var got2 := _summarize(bare)
	assert_int(int(got2["exit"])).override_failure_message(String(got2["output"])).is_equal(0)
	var r2: Dictionary = ((got2["summary"] as Dictionary)["runs"] as Array)[0]
	assert_that(r2["proc_cpu_pct_norm_med"]).is_null()
	assert_str(String(got2["tables"])).contains("코어 수 기록 없음")


# ------------------------------------------------------------------------------------------------ B-01
# 편차 한도(§3.2 — fps_avg 15 %, rss_peak_mib 10 %)를 **모든 설정**(여유 측정 포함)에 검사하고, 반복 수가 계약(실사용 5 · 여유 3 · 스윕 3 ·
# 냉/온 각 5)보다 적으면 드러낸다. n < 2면 편차를 0으로 적지 않고 "판단 불가".
func test_spread_and_repetitions_are_checked_for_every_config() -> void:
	var s := _root.path_join("spread")
	var base := s.path_join("runs").path_join(STAMP)
	for i: int in range(3):   # 실사용 n = 3(계약 5) — 편차 안
		_run(base, {"bench": "BENCH-02", "rep": i + 1, "tag": "1280-low", "fps": [40.0, 40.5, 39.8][i], "rss_mib": [200.0, 201.0, 202.0][i]})
	# 여유 측정 n = 2(계약 3): fps 328.2 / 390.5 → 17.3 % · rss 214.5 / 155.6 → 31.8 %(검토 B-01 보관본 값)
	_run(base, {"bench": "BENCH-02", "rep": 1, "meas": "headroom", "tag": "1280-low", "fps": 328.2, "rss_mib": 214.5})
	_run(base, {"bench": "BENCH-02", "rep": 2, "meas": "headroom", "tag": "1280-low", "fps": 390.5, "rss_mib": 155.6})
	_run(base, {"bench": "BENCH-00", "rep": 1, "tag": "1280-low"})   # n = 1 → 편차 판단 불가
	var got := _summarize(s)
	assert_int(int(got["exit"])).override_failure_message(String(got["output"])).is_equal(0)
	var summary: Dictionary = got["summary"]
	var real := _config(summary, "BENCH-02", "real_use")
	assert_int(int(real["n"])).is_equal(3)
	assert_int(int(real["n_contract"])).is_equal(5)
	assert_bool(bool(real["reps_short"])).is_true()
	assert_array(real["spread_over"] as Array).is_empty()
	var head := _config(summary, "BENCH-02", "headroom")
	assert_int(int(head["n_contract"])).is_equal(3)
	assert_bool(bool(head["reps_short"])).is_true()
	assert_array(head["spread_over"] as Array).contains_exactly_in_any_order(["fps_avg", "rss_peak_mib"])
	var one := _config(summary, "BENCH-00", "real_use", "empty")
	assert_bool(bool(one["spread_unknown"])).is_true()
	var checks: Dictionary = summary["checks"]
	assert_int((checks["spread_over"] as Array).size()).is_equal(1)
	assert_int((checks["reps_short"] as Array).size()).is_equal(3)
	var t := String(got["tables"])
	assert_str(t).contains("편차 초과")
	assert_str(t).contains("rss_peak_mib")
	assert_str(t).contains("반복 수 미달")
	assert_str(t).not_contains("편차 초과(fps_avg (최대−최소)/중앙값 > 15 %): 없음")
	# 대조군: 계약대로(실사용 5 · 여유 3) + 편차 안 → "없음"·"미달 없음"
	var c := _root.path_join("control")
	var cb := c.path_join("runs").path_join(STAMP)
	for i: int in range(5):
		_run(cb, {"bench": "BENCH-02", "rep": i + 1, "tag": "1280-low", "fps": 40.0 + 0.1 * i, "rss_mib": 200.0 + i})
	for i: int in range(3):
		_run(cb, {"bench": "BENCH-02", "rep": i + 1, "meas": "headroom", "tag": "1280-low", "fps": 380.0 + i, "rss_mib": 210.0})
	var ok := _summarize(c)
	var oc: Dictionary = (ok["summary"] as Dictionary)["checks"]
	assert_array(oc["spread_over"] as Array).is_empty()
	assert_array(oc["reps_short"] as Array).is_empty()
	assert_array(oc["spread_unknown"] as Array).is_empty()
	assert_str(String(ok["tables"])).contains("편차 초과: 없음")
	assert_str(String(ok["tables"])).contains("반복 수 미달: 없음")


# ------------------------------------------------------------------------------------------------ B-02
# GPU 사용률 대체 지표: 샘플러가 0을 연달아(또는 많이) 내면 값이 아니라 "미측정", 시스템 전체 값(macOS)은 MC-1·MC-2가 통과한 실행만 값으로
# 쓴다(§1.2). 한 설정의 실행 중 하나라도 무효면 그 설정 칸은 "미측정"(부분 값으로 정상 범위를 만들지 않는다).
func test_gpu_util_that_is_zero_or_unconditioned_is_unmeasured() -> void:
	var s := _root.path_join("gpu")
	var base := s.path_join("runs").path_join(STAMP)
	var zeros: Array = []
	for i: int in range(29):
		zeros.append(40 if i == 7 else 0)
	_run(base, {"bench": "BENCH-02", "hub": true, "rep": 1, "meas": "headroom", "tag": "1280-low", "gpu": zeros})   # 28/29 = 0
	_run(base, {"bench": "BENCH-02", "hub": true, "rep": 2, "meas": "headroom", "tag": "1280-low", "gpu": [50, 52, 48, 51, 49, 50]})
	var high_load := {"load_avg_1m_before": 1.9, "load_ok": false, "load_control_failed": true, "other_godot_processes": 0,
			"process_count_method": "executable_name", "power": "AC Power"}
	_run(base, {"bench": "BENCH-01", "rep": 1, "tag": "1280-low", "conditions": high_load})   # 시스템 전체 + MC-2 실패
	_run(base, {"bench": "BENCH-00", "rep": 1, "tag": "1280-low", "gpu": [9, 0, 10, 11, 9, 8, 10, 9]})   # 0 하나 — 값으로 인정
	var got := _summarize(s)
	assert_int(int(got["exit"])).override_failure_message(String(got["output"])).is_equal(0)
	var summary: Dictionary = got["summary"]
	var hub := _config(summary, "BENCH-02", "headroom", "hub")
	assert_str(str(hub["gpu_util_pct"])).starts_with("미측정")
	var puzzle := _config(summary, "BENCH-01", "real_use")
	assert_str(str(puzzle["gpu_util_pct"])).starts_with("미측정")
	assert_str(str(puzzle["gpu_util_pct"])).contains("MC-2")
	var empty := _config(summary, "BENCH-00", "real_use", "empty")
	assert_bool(typeof(empty["gpu_util_pct"]) == TYPE_DICTIONARY).override_failure_message(str(empty["gpu_util_pct"])).is_true()
	var gu: Dictionary = (summary["checks"] as Dictionary)["gpu_util"]
	assert_int(int(gu["configs"])).is_equal(3)
	assert_int(int(gu["measured_configs"])).is_equal(1)
	assert_str(String(got["tables"])).contains("GPU 사용률 대체 지표")
	# 모든 설정이 무효면 요약 문장이 "미측정"이다(정상 범위 숫자를 만들지 않는다)
	var all_bad := _root.path_join("gpu_all_bad")
	_run(all_bad.path_join("runs").path_join(STAMP), {"bench": "BENCH-02", "rep": 1, "tag": "1280-low", "conditions": high_load})
	var got2 := _summarize(all_bad)
	assert_str(String((((got2["summary"] as Dictionary)["checks"] as Dictionary)["gpu_util"] as Dictionary)["verdict"])).is_equal("미측정")


# ------------------------------------------------------------------------------------------------ B-10 · B-08
# 조건 불충족(MC-1 건너뜀·MC-2 부하 통제 실패)·옛 런처의 Godot 수(N-D13 — 명령줄 셈)·빌드 출처(build_info.json / 인수 / 모름)·빌드 섞임을
# 실행·설정·세션 단위로 센다. 조건이 맞지 않은 설정은 "판정 무효"로 표시한다.
func test_conditions_and_build_provenance_are_reported() -> void:
	var s := _root.path_join("cond")
	var base := s.path_join("runs").path_join(STAMP)
	var bad_load := {"load_avg_1m_before": 2.4, "load_ok": false, "load_control_failed": true, "other_godot_processes": 0,
			"process_count_method": "executable_name", "mc_wait_s": 300, "power": "AC Power"}
	_run(base, {"bench": "BENCH-02", "rep": 1, "tag": "1280-low", "conditions": bad_load})
	_run(base, {"bench": "BENCH-02", "rep": 2, "tag": "1280-low"})
	var old_count := {"load_avg_1m_before": 0.6, "load_ok": true, "other_godot_processes": 2, "power": "AC Power"}   # 옛 런처(N-D13)
	_run(base, {"bench": "BENCH-01", "rep": 1, "tag": "1280-low", "conditions": old_count,
			"build": {"git_commit": "", "git_dirty": false}})   # 옛 실행기 — 인수가 없으면 "" / false
	# MC-1로 건너뛴 실행(런처가 결과 파일 대신 skipped.json만 남김)
	var skip_dir := base.path_join(STAMP + "-BENCH-01-r2-real_use-1280-low")
	_write(skip_dir.path_join("conditions.json"), JSON.stringify({"other_godot_processes": 1, "process_count_method": "executable_name",
			"mc1_ok": false, "load_avg_1m_before": 0.5, "load_ok": true}))
	_write(skip_dir.path_join("skipped.json"), JSON.stringify({"result": "SKIPPED", "reason": "MC-1", "other_godot_processes": 1}))
	var got := _summarize(s)
	assert_int(int(got["exit"])).override_failure_message(String(got["output"])).is_equal(0)
	var summary: Dictionary = got["summary"]
	var checks: Dictionary = summary["checks"]
	assert_int(int((checks["mc2"] as Dictionary)["failed"])).is_equal(1)
	assert_int(int((checks["mc1"] as Dictionary)["skipped"])).is_equal(1)
	assert_int(int((checks["mc1"] as Dictionary)["unknown"])).is_equal(1)        # 옛 런처의 수는 믿지 않는다(N-D13)
	var b02 := _config(summary, "BENCH-02", "real_use")
	assert_bool(bool(b02["valid"])).is_false()
	assert_str(str(b02["problems"])).contains("MC-2")
	assert_bool(bool(checks["build_mixed"])).is_true()
	assert_int(int(checks["build_unknown"])).is_equal(1)
	var t := String(got["tables"])
	assert_str(t).contains("판정 무효")
	assert_str(t).contains("SKIPPED")
	assert_str(t).contains("빌드")
	# D-REQ3(P3-K 6b): MC-2 기준 문장 = PERFORMANCE_PLAN v0.5.1 §3.1(macOS·Windows = 10 s CPU ≤ 15 %, Linux = 1분 load ≤ 1.0)
	assert_str(t).contains("기준 macOS·Windows cpu_load_pct_10s_before ≤ 15 % · Linux load_avg_1m_before ≤ 1.0")


# ------------------------------------------------------------------------------------------------ P3-M 퍼즐 실제 장면 · PT-AB
# 실행 이름 `<벤치>puzzle<A|B>_<run|edit>`(run_bench.sh·run_bench.ps1) → 장면 키 puzzle:<방식>:<구간>, BENCH-09 A/B 짝마다 Δ = (A p50 − B p50) / B p50,
# BENCH-09 계약 반복 수 5(PT-AB), 결과 content_stats(프레임당 VM 단계·다시 실행) 요약, Windows 전체 화면 태그(fs-<품질>)는 창 "기본"
func test_puzzle_runs_and_pt_ab_delta_are_summarized() -> void:
	var s := _root.path_join("p3/runs/" + STAMP)
	for rep: int in [1, 2, 3, 4, 5]:
		# 여유 측정: A 100 FPS(10 ms) · B 125 FPS(8 ms) → Δ = (10 − 8) / 8 = +25 %
		_run(s, {"bench": "BENCH-09", "kind": "puzzleA_run", "rep": rep, "meas": "headroom", "tag": "1920-low", "fps": 100.0,
				"content_stats": {"vm_steps_per_frame": {"p50": 3, "p95": 40, "max": 200, "frames_at_budget": 2}, "reruns": 1,
					"subviewport_px": [960, 600]}})
		_run(s, {"bench": "BENCH-09", "kind": "puzzleB_run", "rep": rep, "meas": "headroom", "tag": "1920-low", "fps": 125.0})
	# Windows 전체 화면 태그 — 3회뿐(계약 5 → 반복 수 미달), 창 크기 칸 = 기본
	for rep2: int in [1, 2, 3]:
		_run(s, {"bench": "BENCH-09", "kind": "puzzleA_edit", "rep": rep2, "meas": "headroom", "tag": "fs-low", "fps": 200.0})
		_run(s, {"bench": "BENCH-09", "kind": "puzzleB_edit", "rep": rep2, "meas": "headroom", "tag": "fs-low", "fps": 100.0})
	var got := _summarize(_root.path_join("p3"))
	assert_int(int(got["exit"])).override_failure_message(String(got["output"])).is_equal(0)
	var summary: Dictionary = got["summary"]
	var a := _config(summary, "BENCH-09", "headroom", "puzzle:A:run")
	assert_int(int(a.get("n", 0))).is_equal(5)
	assert_int(int(a.get("n_contract", 0))).is_equal(5)
	assert_float(float((a["vm_steps_max"] as Dictionary)["med"])).is_equal(200.0)
	assert_float(float((a["subviewport_px"] as Dictionary)["med"])).is_equal(576000.0)
	var ab: Array = summary["pt_ab"]
	assert_int(ab.size()).is_equal(2)
	var run_row: Dictionary = {}
	var edit_row: Dictionary = {}
	for x: Dictionary in ab:
		if String(x["mode"]) == "run":
			run_row = x
		else:
			edit_row = x
	assert_float(float(run_row["delta_pct"])).is_equal_approx(25.0, 0.01)
	assert_bool(bool(run_row["same_direction"])).is_true()
	assert_bool(bool(run_row["valid"])).is_true()
	assert_float(float(edit_row["delta_pct"])).is_equal_approx(-50.0, 0.01)            # 편집만: A 5 ms · B 10 ms
	assert_bool(bool(edit_row["valid"])).is_false()                                      # 3/5 — 반복 수 미달
	assert_that(edit_row["resolution_req"]).is_null()                                    # fs-low → 창 "기본"
	var tables := String(got["tables"])
	assert_str(tables).contains("### PT-AB 퍼즐 3D 배치 A/B")
	assert_str(tables).contains("+25.0 %")
	assert_str(tables).contains("퍼즐 B(Mock 비교용) 실행 중")
	assert_str(tables).contains("반복 수 미달 3/5")
	assert_str(tables).contains("| BENCH-09 | 퍼즐 3D 배치 A/B(PT-AB) | 측정(비교용 Mock(방식 B), 실제 장면)")


# 창이 실제로 그린 프레임(frames_drawn)이 측정 프레임의 90 % 아래인 실행 = "창 그리기 부족"(잠긴 화면 — 판정 무효), 칸이 없는 옛 결과는 점검하지 않는다
func test_runs_that_did_not_draw_are_flagged() -> void:
	var s := _root.path_join("drawn/runs/" + STAMP)
	for rep: int in [1, 2, 3, 4, 5]:
		_run(s, {"bench": "BENCH-02", "hub": true, "rep": rep, "meas": "real_use", "tag": "1920-low", "frames_drawn": 0 if rep == 2 else 120})
		_run(s, {"bench": "BENCH-00", "rep": rep, "meas": "real_use", "tag": "1920-low"})
	var got := _summarize(_root.path_join("drawn"))
	assert_int(int(got["exit"])).override_failure_message(String(got["output"])).is_equal(0)
	var hub := _config(got["summary"], "BENCH-02", "real_use", "hub")
	assert_str("; ".join(PackedStringArray(hub["problems"] as Array))).contains("창 그리기 부족 1/5")
	assert_bool(bool(hub["valid"])).is_false()
	var empty := _config(got["summary"], "BENCH-00", "real_use", "empty")
	assert_str("; ".join(PackedStringArray(empty["problems"] as Array))).not_contains("창 그리기")


# ------------------------------------------------------------------------------------------------ P4-D — CR-J2-4(10 ms 넘는 프레임)
## 실행마다 10 ms **넘는**(> 10.0) 프레임 수·%·몰림 간격을 적는다. 견본: 실행 1 = 5 ms 100개 중 25개마다 하나 12 ms(주기적 끊김 — 수 4 · 4 % ·
## 간격 25), 실행 2 = 정확히 10.0 ms(문턱 — 세지 않음) 50개 + 10.01 ms 한 개(경계 바로 위 — 센다, 간격 없음). 설정 대표값·표 줄도 본다.
## p50·p95는 두 실행 모두 문턱 아래라 이 칸이 없으면 끊김이 보이지 않는다(회귀 모습 그대로)
func test_frames_over_10ms_count_percent_and_gap_per_run() -> void:
	var sess := _root.path_join("over10")
	var base := sess.path_join("runs").path_join(STAMP)
	var periodic: Array = []
	for i: int in range(100):
		periodic.append(12.0 if i % 25 == 24 else 5.0)
	var edge: Array = []
	for i: int in range(50):
		edge.append(10.0)
	edge.append(10.01)
	var r1 := _run(base, {"bench": "BENCH-00", "rep": 1, "frame_ms": periodic})
	var r2 := _run(base, {"bench": "BENCH-00", "rep": 2, "frame_ms": edge})
	var got := _summarize(sess)
	assert_int(int(got["exit"])).override_failure_message(String(got["output"])).is_equal(0)
	var by_id: Dictionary = {}
	for r: Dictionary in ((got["summary"] as Dictionary).get("runs", []) as Array):
		by_id[String(r["run_id"])] = r
	var a: Dictionary = by_id[r1]
	assert_int(int(a["frames_over_10ms"])).is_equal(4)
	assert_float(float(a["frames_over_10ms_pct"])).is_equal_approx(4.0, 0.001)
	assert_float(float(a["over_10ms_gap_frames_med"])).is_equal(25.0)
	assert_float(float(a["over_10ms_gap_frames_min"])).is_equal(25.0)
	assert_float(float(a["frame_ms_p95"])).is_less(10.0)                 # p95로는 보이지 않는 끊김(CR-J2-4의 이유)
	var b: Dictionary = by_id[r2]
	assert_int(int(b["frames_over_10ms"])).override_failure_message("10.0 ms itself must not count, 10.01 must").is_equal(1)
	assert_float(float(b["frames_over_10ms_pct"])).is_equal_approx(100.0 / 51.0, 0.01)
	assert_that(b["over_10ms_gap_frames_med"]).is_null()                  # 초과 1개 — 간격 없음
	var cfg := _config(got["summary"] as Dictionary, "BENCH-00", "real_use", "empty")
	assert_bool(cfg.is_empty()).override_failure_message(str((got["summary"] as Dictionary).get("configs"))).is_false()
	var cnt: Dictionary = cfg["frames_over_10ms"]
	assert_int(int(cnt["n"])).is_equal(2)
	assert_float(float(cnt["min"])).is_equal(1.0)
	assert_float(float(cnt["max"])).is_equal(4.0)
	var tables := String(got["tables"])
	assert_str(tables).contains("### 실행별 10 ms 넘는 프레임")
	assert_str(tables).contains("| %s | real_use | 기본 | low | 100 | 4 | 4.00 | 25 / 25 |" % r1)
	assert_str(tables).contains("| %s | real_use | 기본 | low | 51 | 1 | 1.96 | — |" % r2)


# ------------------------------------------------------------------------------------------------ P7-J2 J-4 — BENCH-08 냉/온
## p7 ⑥ BENCH-08 `boot_real` 냉 5 · 온 5(PERFORMANCE_PLAN §1.2 · §2.2 v0.6.0 — P7 초기 로딩 값 = 결과 content_stats.engine_ms_at_menu · boot_ms)를
## 냉시작 / 온시작 표에 낸다. 부팅 실행은 장면 프레임 설정 · 판정 표(configs · runs)에 넣지 않는다(옛 동작 그대로 — summary.json boot_configs · boot_runs만).
## 옛 BENCH-02 허브 냉/온 행도 같은 표에 그대로. 고치기 전: 실행 이름이 TAG_RE에 맞지 않아 건너뛰고 표 = "미측정 — 이 세션에 냉/온 실행 없음"
func _boot(base: String, phase: String, rep: int, menu_ms: int) -> void:
	_run(base, {"bench": "BENCH-08", "kind": "boot_real", "rep": rep, "tag": "fs-low-" + phase,
		"content_stats": {"cycle": "p5_boot", "boot_outcome": "started", "engine_ms_at_menu": menu_ms, "engine_ms_at_start": 1089,
			"boot_ms": 530.0 + rep, "discover_cold": {"ms": 64.0 + 0.1 * rep}, "discover_warm": {"ms": 63.0}}})


func test_boot_real_cold_warm_rows_are_in_cold_warm_table() -> void:
	var s := _root.path_join("boot")
	var base := s.path_join("runs").path_join(STAMP)
	var cold: Array = [1724, 1750, 1762, 1770, 1780]
	var warm: Array = [1675, 1700, 1744, 1760, 2033]
	for i: int in range(5):
		_boot(base, "cold", i + 1, int(cold[i]))
		_boot(base, "warm1", i + 1, int(warm[i]))
	_run(base, {"bench": "BENCH-02", "kind": "hub_robo_factory", "rep": 1, "tag": "fs-low"})   # 장면 실행 하나(표 · configs는 그대로)
	var got := _summarize(s)
	assert_int(int(got["exit"])).override_failure_message(String(got["output"])).is_equal(0)
	var t := String(got["tables"])
	assert_str(t).not_contains("이 세션에 냉/온 실행 없음")
	assert_str(t).contains("| BENCH-08 부팅(실제) · 냉시작(새 사용자 폴더 — 셰이더 캐시 없음) | 기본 · low | 5 (5) | 1762 (1724–1780, 5) | 533.0 (531.0–535.0, 5) |")
	assert_str(t).contains("| BENCH-08 부팅(실제) · 온시작(바로 다음 실행) | 기본 · low | 5 (5) | 1744 (1675–2033, 5) |")
	var summary: Dictionary = got["summary"]
	var boot: Array = summary.get("boot_configs", [])
	assert_int(boot.size()).is_equal(2)
	var by_phase := {}
	for e: Dictionary in boot:
		by_phase[String(e["phase"])] = e
	var ce: Dictionary = by_phase.get("cold", {})
	assert_float(float((ce.get("engine_ms_at_menu", {}) as Dictionary).get("med", -1.0))).is_equal(1762.0)
	assert_float(float((ce.get("discover_cold_ms", {}) as Dictionary).get("med", -1.0))).is_equal_approx(64.3, 0.001)
	assert_bool(bool((by_phase.get("warm1", {}) as Dictionary).get("valid", false))).is_true()
	for e2: Dictionary in (summary["configs"] as Array):                     # 부팅 실행은 장면 설정 표 밖
		assert_str(String(e2["bench"])).is_not_equal("BENCH-08")
	assert_int((summary["runs"] as Array).size()).is_equal(1)
	# 옛 BENCH-02 허브 냉/온(P2 꼴) + BENCH-08 온 4회(계약 5) → 두 벤치 행이 한 표에 · 반복 수 미달은 점검 칸에
	var mix := _root.path_join("boot_mix")
	var mb := mix.path_join("runs").path_join(STAMP)
	for i2: int in range(4):
		_boot(mb, "warm1", i2 + 1, 1700 + i2)
	_run(mb, {"bench": "BENCH-02", "hub": true, "rep": 1, "tag": "1280-low-cold"})
	var g2 := _summarize(mix)
	var t2 := String(g2["tables"])
	assert_str(t2).contains("| BENCH-08 부팅(실제) · 온시작(바로 다음 실행) | 기본 · low | 4 (5) |")
	assert_str(t2).contains("반복 수 미달 4/5")
	assert_str(t2).contains("| BENCH-02 허브 · 냉시작(새 사용자 폴더 — 셰이더 캐시 없음) | 1280 · low | 1 (5) |")
