extends GdUnitTestSuite
## 성능 판정 스크립트 `tools/performance/judge_perf.py pt01`(PERFORMANCE_PLAN T-5 · §8 PT-01 첫 판정 — P4, 게이트 아님) — 계획 표 밖 회귀 시험(ID 없음).
## **실물**: 도구를 하위 프로세스(`python3 -I`)로. 입력 = 이 시험이 만든 BENCH-05 결과 견본(`boko.perf_result` — 숫자는 손으로 정한 값, 대역 없음).
## 판별력: 고장마다 판정이 바뀌는지 — 이전 월드 경로 캐시 잔존 · Core 재로드 · 진입 실패(ABORTED · 표식 짝 없음) → NOT_MET, RD-LOW 예산 초과 →
## NOT_MET, 기준 기기 아님(M4) → REFERENCE_ONLY, 반복 4 < 5 → reps=short, 표식 짝만(정확 검사 기록 없음) → 달성이라 하지 않음, 결과 없음 → NO_DATA.
## P4-I2: 예산은 `tests/performance/budgets.json` `transitions_ms`(§5.8 — CR-D2)에서 읽는다(예산 칸을 바꾼 파일이면 판정이 바뀌고, 칸이 없으면 사용법 오류) ·
## 전환 예산 대조 표(stage_enter_ms·stage_exit_ms 포함 — 경고, PT-01 판정 밖)가 넘은 행을 over로 세되 PT01_RESULT는 그대로.

const TOOL := "tools/performance/judge_perf.py"
const ROOT_REL := "test/judge_perf"

var _root := ""
var _n: int = 0


func before_test() -> void:
	_root = SubprocessRunner.fresh_dir(ROOT_REL)
	_n = 0


func after_test() -> void:
	SubprocessRunner.remove_tree(_root)


## 결과 하나: entries = [[world, entry, ms, stale(Array), core_reloads]], cls = device.class, result = result 칸
func _result(dir: String, entries: Array, cls: String = "low", result: String = "COMPLETED") -> void:
	var ts: Array = []
	for e: Variant in entries:
		var a: Array = e
		ts.append({"kind": "world_enter", "world": a[0], "entry": a[1], "ms": a[2], "ok": true, "stale_cached": a[3], "core_reloads": a[4],
			"before": {"static_mib": 90.0, "rss_mib": 300.0, "resource_count": 400}, "after": {"static_mib": 120.0, "rss_mib": 340.0,
			"resource_count": 520}})
	var d := {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-05", "device": {"device_id": "X", "class": cls},
		"transitions": ts, "result": result}
	_n += 1
	var path := _root.path_join(dir).path_join("r%02d.json" % _n)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func _judge(dir: String, extra: PackedStringArray = PackedStringArray()) -> Dictionary:
	var out := _root.path_join(dir + "_out")
	var argv := PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(TOOL), "pt01", _root.path_join(dir), "--out", out])
	argv.append_array(extra)
	var r := SubprocessRunner.run(argv, 60)
	var text := String(r["output"])
	assert_str(text).not_contains("Traceback")
	var last: PackedStringArray = SubprocessRunner.lines_with_prefix(text, "PT01_RESULT:")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("pt01.json"))) \
			if FileAccess.file_exists(out.path_join("pt01.json")) else null
	return {"exit": int(r["exit"]), "line": last[0] if not last.is_empty() else text, "v": parsed if parsed is Dictionary else {}, "text": text}


func _write_json(rel: String, d: Dictionary) -> String:
	var path := _root.path_join(rel)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	return path


func _five(dir: String, ms: float, cls: String = "low") -> void:
	for i: int in range(5):
		_result(dir, [["adventure_island", "first", ms + float(i), [], 0]], cls)


func test_reference_device_within_budget_is_met() -> void:
	_five("ok", 1800.0)
	var got := _judge("ok")
	assert_int(int(got["exit"])).is_equal(0)
	assert_str(String(got["line"])).is_equal("PT01_RESULT: MET exact=ok budget=ok reps=ok device=low transitions=5")
	var row: Dictionary = ((got["v"] as Dictionary)["table"] as Array)[0]
	assert_float(float(row["median_ms"])).is_equal(1802.0)
	assert_float(float((row["mem_after"] as Dictionary)["rss_mib"])).is_equal(340.0)        # 월드별 메모리 표(PERF-018)


func test_each_injected_fault_changes_the_verdict() -> void:
	# 이전 월드 경로가 캐시에 남음(정확 — 기기와 무관하게 NOT_MET)
	_five("stale", 1500.0, "m4")
	_result("stale", [["adventure_island", "cross", 1500.0, ["res://modules/robo_factory/scenes/hub.tscn"], 0]], "m4")
	assert_str(String(_judge("stale")["line"])).starts_with("PT01_RESULT: NOT_MET exact=fail")
	# Core 범위 재로드
	_five("reload", 1500.0)
	_result("reload", [["adventure_island", "return", 1500.0, [], 2]])
	assert_str(String(_judge("reload")["line"])).starts_with("PT01_RESULT: NOT_MET exact=fail")
	# 진입 실패(ABORTED)
	_five("abort", 1500.0)
	_result("abort", [], "low", "ABORTED")
	assert_str(String(_judge("abort")["line"])).starts_with("PT01_RESULT: NOT_MET exact=fail")
	# RD-LOW 예산 초과(중앙값 > 3 s)
	_five("slow", 3200.0)
	assert_str(String(_judge("slow")["line"])).starts_with("PT01_RESULT: NOT_MET exact=ok budget=over")
	# 같은 값이라도 M4(기준 기기 아님) = 참고
	_five("m4", 3200.0, "m4")
	assert_str(String(_judge("m4")["line"])).starts_with("PT01_RESULT: REFERENCE_ONLY exact=ok budget=over")
	# 반복 4 < 5
	for i: int in range(4):
		_result("short", [["adventure_island", "first", 1000.0, [], 0]])
	assert_str(String(_judge("short")["line"])).contains("reps=short")
	# 결과 없음
	DirAccess.make_dir_recursive_absolute(_root.path_join("empty"))
	assert_str(String(_judge("empty")["line"])).starts_with("PT01_RESULT: NO_DATA")


## transitions 칸이 없으면 표식 짝으로 world_enter_ms를 재지만 정확 검사 기록이 없으니 MET라 하지 않는다. 짝이 끊기면 진입 실패
func test_mark_pairs_fallback_never_claims_met() -> void:
	for i: int in range(5):
		var d := {"format": "boko.perf_result", "schema_version": 1, "device": {"class": "low"}, "result": "COMPLETED",
			"marks": [{"name": "world_enter_request", "t_ms": 1000, "args": {"world": "adventure_island", "entry": "first"}},
				{"name": "hub_interactive", "t_ms": 2400 + i, "args": {"world": "adventure_island"}}]}
		var f := FileAccess.open(_root.path_join("marks_%d.json" % i), FileAccess.WRITE)
		f.store_string(JSON.stringify(d))
		f.close()
	DirAccess.make_dir_recursive_absolute(_root.path_join("m"))
	for i2: int in range(5):
		DirAccess.rename_absolute(_root.path_join("marks_%d.json" % i2), _root.path_join("m/marks_%d.json" % i2))
	var got := _judge("m")
	assert_str(String(got["line"])).is_equal("PT01_RESULT: REFERENCE_ONLY exact=unknown budget=ok reps=ok device=low transitions=5")
	assert_float(float((((got["v"] as Dictionary)["table"] as Array)[0] as Dictionary)["median_ms"])).is_equal(1402.0)
	var broken := {"format": "boko.perf_result", "schema_version": 1, "device": {"class": "low"}, "result": "COMPLETED",
		"marks": [{"name": "world_enter_request", "t_ms": 1000, "args": {"world": "adventure_island", "entry": "first"}}]}
	DirAccess.make_dir_recursive_absolute(_root.path_join("b"))
	var g := FileAccess.open(_root.path_join("b/x.json"), FileAccess.WRITE)
	g.store_string(JSON.stringify(broken))
	g.close()
	assert_str(String(_judge("b")["line"])).starts_with("PT01_RESULT: NOT_MET exact=fail")


## 예산은 budgets.json transitions_ms에서 온다(사본 상수 아님 — CR-D2): 같은 1.5 s 결과가 저장소 파일(3000)이면 MET, world_enter_ms 1000인 파일이면
## NOT_MET budget=over. 표가 없거나 칸이 빠진 파일 = 사용법 오류(2 — 상수로 대신하지 않는다)
func test_budgets_come_from_budgets_json() -> void:
	_five("b", 1500.0)
	assert_str(String(_judge("b")["line"])).is_equal("PT01_RESULT: MET exact=ok budget=ok reps=ok device=low transitions=5")
	var low := _write_json("budgets_low.json", {"format": "boko.perf_budgets", "transitions_ms": {"world_enter_ms": 1000, "stage_enter_ms": 1500,
		"stage_exit_ms": 2000}})
	var got := _judge("b", PackedStringArray(["--budgets", low]))
	assert_str(String(got["line"])).is_equal("PT01_RESULT: NOT_MET exact=ok budget=over reps=ok device=low transitions=5")
	assert_float(float((got["v"] as Dictionary)["budget_ms"])).is_equal(1000.0)
	var none := _write_json("budgets_none.json", {"format": "boko.perf_budgets", "triangles": {}})
	var bad := _judge("b", PackedStringArray(["--budgets", none]))
	assert_int(int(bad["exit"])).is_equal(2)
	assert_str(String(bad["text"])).contains("no transitions_ms")
	var part := _write_json("budgets_part.json", {"transitions_ms": {"world_enter_ms": 3000, "stage_enter_ms": 1500}})
	var bad2 := _judge("b", PackedStringArray(["--budgets", part]))
	assert_int(int(bad2["exit"])).is_equal(2)
	assert_str(String(bad2["text"])).contains("transitions_ms.stage_exit_ms")


## 전환 예산 대조(경고): BENCH-05 꼴 결과(월드 진입 첫 · 스테이지 진입 · 돌아온 재진입 metric stage_exit_ms) — stage_enter 1.6 s > 1.5 s 한 행만 over,
## PT-01(월드 진입 행 — first·return)은 그대로 MET. 실패한 전환(ok false)은 중앙값에 넣지 않고 failed로 센다
func test_transition_budget_table_warns_without_changing_pt01() -> void:
	for i: int in range(5):
		var ts: Array = []
		for row: Array in [["world_enter", "world_enter_ms", "first", 1000.0], ["stage_enter", "stage_enter_ms", "first", 1600.0 + float(i)],
				["world_enter", "stage_exit_ms", "return", 1900.0]]:
			ts.append({"kind": row[0], "metric": row[1], "world": "adventure_island", "entry": row[2], "ms": row[3], "ok": true,
				"stage": "" if row[1] == "world_enter_ms" else "adventure_island.s01", "stale_cached": [], "core_reloads": 0, "max_frame_ms": 40.0 + float(i),
				"slow_frames_uncovered": 1 if row[1] == "stage_exit_ms" else 0,
				"before": {"static_mib": 90.0, "rss_mib": 300.0, "resource_count": 400}, "after": {"static_mib": 91.0, "rss_mib": 301.0, "resource_count": 401}})
		_write_json("tb/r%d.json" % i, {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-05", "device": {"class": "low"},
			"transitions": ts, "result": "COMPLETED"})
	var got := _judge("tb")
	assert_str(String(got["text"])).contains("TRANSITION_BUDGETS: over rows=3 over=1 device=low")
	assert_str(String(got["line"])).is_equal("PT01_RESULT: MET exact=ok budget=ok reps=ok device=low transitions=10")
	var tb: Dictionary = (got["v"] as Dictionary)["transition_budgets"]
	var status: Dictionary = {}
	for t: Variant in (tb["table"] as Array):
		var d: Dictionary = t
		status[String(d["metric"])] = [String(d["status"]), float(d["median_ms"]), float(d["budget_ms"])]
	assert_dict(status).is_equal({"stage_enter_ms": ["over", 1602.0, 1500.0], "stage_exit_ms": ["ok", 1900.0, 2000.0],
		"world_enter_ms": ["ok", 1000.0, 3000.0]})
	var uncovered: Dictionary = {}                          # §5.8 덮개 밖 끊김 합(경고 — 판정 밖)
	for t1: Variant in (tb["table"] as Array):
		uncovered[String((t1 as Dictionary)["metric"])] = int((t1 as Dictionary)["slow_uncovered_total"])
	assert_dict(uncovered).is_equal({"stage_enter_ms": 0, "stage_exit_ms": 5, "world_enter_ms": 0})
	# 실패한 전환 1개 더(ok false · ms null) → 그 행 failed 1, 중앙값은 그대로
	_write_json("tb/r9.json", {"format": "boko.perf_result", "schema_version": 1, "device": {"class": "low"}, "result": "COMPLETED",
		"transitions": [{"kind": "stage_enter", "metric": "stage_enter_ms", "world": "adventure_island", "entry": "first", "stage": "adventure_island.s01",
			"ms": null, "ok": false}]})
	var got2 := _judge("tb")
	for t2: Variant in (((got2["v"] as Dictionary)["transition_budgets"] as Dictionary)["table"] as Array):
		var d2: Dictionary = t2
		if String(d2["metric"]) == "stage_enter_ms":
			assert_int(int(d2["failed"])).is_equal(1)
			assert_float(float(d2["median_ms"])).is_equal(1602.0)
			assert_bool(d2["slow_uncovered_total"] == null).is_true()   # 한 행이라도 기록이 없으면 "모름"(0이라 하지 않음)


# ================================================================================================ P7 — pt03 · pt04 · pt05 · pt06(v0.6.0 §8 머리, P7-L)
## 입력 = 이 시험이 만든 실행 폴더 견본(결과 JSON + 런처 파일 rss.csv · cpu.csv · gpu_util.csv · conditions.json · stdout.log — 숫자는 손으로 정한 값).
## 판별력: 고장마다 판정이 바뀌는지(아래 시험마다 한 가지씩 넣는다).

## P7 판정 한 번 → {exit, line(마지막 PTxx_RESULT 줄), lines(모든 줄), v(pt0N.json), text}
func _judge7(cmd: String, dir: String, extra: PackedStringArray = PackedStringArray()) -> Dictionary:
	var out := _root.path_join(dir + "_" + cmd)
	var argv := PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(TOOL), cmd, _root.path_join(dir), "--out", out])
	argv.append_array(extra)
	var r := SubprocessRunner.run(argv, 60)
	var text := String(r["output"])
	assert_str(text).not_contains("Traceback")
	var lines: PackedStringArray = SubprocessRunner.lines_with_prefix(text, cmd.to_upper() + "_RESULT:")
	var fp := out.path_join(cmd + ".json")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(fp)) if FileAccess.file_exists(fp) else null
	return {"exit": int(r["exit"]), "line": lines[lines.size() - 1] if not lines.is_empty() else text, "lines": lines,
		"v": parsed if parsed is Dictionary else {}, "text": text,
		"md": FileAccess.get_file_as_string(out.path_join(cmd + ".md")) if FileAccess.file_exists(out.path_join(cmd + ".md")) else ""}


func _write_text(rel: String, text: String) -> void:
	var path := _root.path_join(rel)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## 실행 하나(벤치 실행기 결과 꼴): o = {bench, rep, meas, quality, cls, dev, os, fps, frame_ms(한 값 — 900틀), slow(느린 틀 수), slow_ms, rss_mib,
## render_scale, p50, cpu_script_p95, result, static, video}
func _run7(dir: String, o: Dictionary) -> String:
	_n += 1
	var name := "%s-%s-r%d-%s-%d" % [String(o.get("bench", "BENCH-01")), String(o.get("quality", "low")), int(o.get("rep", 1)),
		String(o.get("meas", "real_use")), _n]
	var rel := dir.path_join(name)
	var fm: Array = []
	var slow: int = int(o.get("slow", 0))
	for i: int in range(900):
		fm.append(float(o.get("slow_ms", 80.0)) if i < slow else float(o.get("frame_ms", 25.0)))
	var stat := func(v: float) -> Dictionary: return {"median": v, "p95": v, "max": v, "n": 30}
	var summary := {"fps_avg": float(o.get("fps", 40.0)), "frame_ms_p50": float(o.get("p50", 25.0)), "static_mem_peak_mib": float(o.get("static", 0.0)),
		"video_mem_peak_mib": float(o.get("video", 45.0)), "texture_mem_mib": 30.0, "cpu_process_ms_1s": stat.call(5.0),
		"cpu_physics_ms_1s": stat.call(0.1), "cpu_script_ms": {"median": 1.0, "p95": float(o.get("cpu_script_p95", 2.0)), "max": 3.0, "n": 900},
		"vm_sim_ms": stat.call(0.5), "player_ms": stat.call(0.2), "editor_ms": stat.call(0.0), "hook_ms": stat.call(0.0),
		"cpu_render_ms": stat.call(3.0), "gpu_render_ms": "미지원"}
	_write_json(rel.path_join(name + ".json"), {"format": "boko.perf_result", "schema_version": 1, "bench_id": String(o.get("bench", "BENCH-01")),
		"rep": int(o.get("rep", 1)), "result": String(o.get("result", "COMPLETED")), "frames": 900, "frames_drawn": 900, "window_s": 30.0,
		"device": {"device_id": String(o.get("dev", "RD-LOW-01")), "class": String(o.get("cls", "low")), "os": String(o.get("os", "Windows 11")),
			"threads": 4},
		"settings": {"measurement": String(o.get("meas", "real_use")), "quality": String(o.get("quality", "low")), "resolution": "1920x1080",
			"window_mode": "fullscreen", "render_scale": float(o.get("render_scale", 0.75)), "content": "scene:res://x/" + String(o.get("bench", "")) + ".tscn"},
		"summary": summary, "frame_ms": fm, "marks": [{"name": "bench_measure_start", "t_ms": 5000}]})
	var fp_on: bool = o.has("fp_mib")                                            # v0.6.1 footprint_kib 열(없으면 옛 결과 꼴)
	var rss := "t_s,rss_kib,footprint_kib\n" if fp_on else "t_s,rss_kib\n"
	var cpu := "t_s,proc_cpu_time_s,proc_cpu_pct\n"
	var gpu := "t_s,gpu_util_pct,scope\n"
	for t: int in range(0, 40):
		if fp_on:
			rss += "%d,%d,%d\n" % [t, int(float(o.get("rss_mib", 500.0)) * 1024.0), int(float(o["fp_mib"]) * 1024.0)]
		else:
			rss += "%d,%d\n" % [t, int(float(o.get("rss_mib", 500.0)) * 1024.0)]
		cpu += "%d,%d,%.1f\n" % [t, t, 120.0]
		gpu += "%d,%d,system\n" % [t, 30 + t % 5]
	_write_text(rel.path_join("rss.csv"), rss)
	_write_text(rel.path_join("cpu.csv"), cpu)
	_write_text(rel.path_join("gpu_util.csv"), gpu)
	_write_json(rel.path_join("conditions.json"), {"mc1_ok": true, "load_ok": true, "other_godot_processes": 0})
	return rel


## PT-04 기준 기기 세트: BENCH-01~04 × 실사용 5(fps 40 · 틀 25 ms → low1 40)
func _pt04_set(dir: String, o: Dictionary = {}) -> void:
	for b: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep: int in range(1, 6):
			var x := o.duplicate()
			x["bench"] = b
			x["rep"] = rep
			_run7(dir, x)


func test_pt04_reference_device_and_faults() -> void:
	_pt04_set("p4ok")
	var got := _judge7("pt04", "p4ok")
	assert_int(int(got["exit"])).is_equal(0)
	assert_str(String(got["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	# 일반 PC 결과 없음 = 계획된 판정 불가 행을 남긴다(D-128)
	assert_str("\n".join(got["lines"] as PackedStringArray)).contains("PT04_RESULT: UNDECIDABLE device=normal scenes=0")
	var rows: Array = (got["v"] as Dictionary)["rows"]
	assert_float(float((rows[0] as Dictionary)["low1_fps"])).is_equal(40.0)
	# 한 장면 미달(BENCH-03 fps 28)
	_pt04_set("p4slow")
	for rep: int in range(1, 6):
		_run7("p4slow", {"bench": "BENCH-03", "rep": rep, "fps": 28.0, "dev": "RD-LOW-01"})
	# 같은 기기의 BENCH-03이 10회(40 다섯 + 28 다섯) → 중앙값 34 — 미달을 보려면 따로 둔다
	DirAccess.make_dir_recursive_absolute(_root.path_join("p4slow2"))
	for b: String in ["BENCH-01", "BENCH-02", "BENCH-04"]:
		for rep: int in range(1, 6):
			_run7("p4slow2", {"bench": b, "rep": rep})
	for rep2: int in range(1, 6):
		_run7("p4slow2", {"bench": "BENCH-03", "rep": rep2, "fps": 28.0})
	assert_str(String(_judge7("pt04", "p4slow2")["line"])).starts_with("PT04_RESULT: NOT_MET device=low scenes=4")
	# 1 % low 미달(느린 틀 20개 × 80 ms → low1 12.5)
	_pt04_set("p4low1", {"slow": 20})
	assert_str(String(_judge7("pt04", "p4low1")["line"])).starts_with("PT04_RESULT: NOT_MET")
	# 반복 4 < 5
	for b2: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep3: int in range(1, 5):
			_run7("p4short", {"bench": b2, "rep": rep3})
	assert_str(String(_judge7("pt04", "p4short")["line"])).is_equal("PT04_RESULT: UNDECIDABLE device=low scenes=4 reps=short id=RD-LOW-01")
	# 편차 초과(한 실행 fps 30 — (40 − 30) / 40 = 25 % > 15 %)
	_pt04_set("p4spread")
	_run7("p4spread", {"bench": "BENCH-02", "rep": 6, "fps": 30.0})
	var sp := _judge7("pt04", "p4spread")
	assert_str(String(sp["line"])).starts_with("PT04_RESULT: UNDECIDABLE")
	assert_array(((sp["v"] as Dictionary)["devices"] as Array).back()["reason"]).contains(["unstable"])
	# 장면 빠짐(BENCH-04 없음)
	for b3: String in ["BENCH-01", "BENCH-02", "BENCH-03"]:
		for rep4: int in range(1, 6):
			_run7("p4miss", {"bench": b3, "rep": rep4})
	var miss := _judge7("pt04", "p4miss")
	assert_str(String(miss["line"])).starts_with("PT04_RESULT: UNDECIDABLE device=low scenes=3")
	# 기준 기기 아님(M4) = 참고
	_pt04_set("p4m4", {"cls": "ref_dev", "dev": "M4-DEV", "os": "macOS 27.2"})
	var m4 := _judge7("pt04", "p4m4")
	assert_str("\n".join(m4["lines"] as PackedStringArray)).contains("PT04_RESULT: REFERENCE_ONLY device=ref_dev scenes=4 reps=ok id=M4-DEV")
	assert_str(String(m4["line"])).starts_with("PT04_RESULT: NO_DATA device=low")


## 가장 나쁜 실행이 기준의 90 % 미만(fps 26 < 27)이면 달성이라도 unstable_worst 표시 — 편차 한도(15 %) 안
func test_pt04_worst_run_marks_unstable_worst() -> void:
	for b: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep: int in range(1, 6):
			_run7("p4w", {"bench": b, "rep": rep, "fps": 26.0 if (b == "BENCH-01" and rep == 1) else 30.5, "frame_ms": 32.0})
	var got := _judge7("pt04", "p4w")
	assert_str(String(got["line"])).starts_with("PT04_RESULT: MET device=low")
	assert_array(((got["v"] as Dictionary)["devices"] as Array).back()["flags"]).contains(["unstable_worst"])


func _pt03_set(dir: String, rss: float, soak_rss: float = 700.0, with_soak: bool = true, fp: float = -1.0) -> void:
	for b: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04", "BENCH-05"]:
		for rep: int in range(1, 6):
			var o := {"bench": b, "rep": rep, "rss_mib": rss}
			if fp > 0.0:
				o["fp_mib"] = fp
			_run7(dir, o)
	if with_soak:
		var so := {"bench": "BENCH-06", "rep": 1, "rss_mib": soak_rss}
		if fp > 0.0:
			so["fp_mib"] = maxf(fp, soak_rss)
		_run7(dir, so)


func test_pt03_memory_rows_and_faults() -> void:
	_pt03_set("p3ok", 500.0)
	var got := _judge7("pt03", "p3ok")
	assert_str(String(got["line"])).is_equal("PT03_RESULT: MET device=low scenes=6 over_design=1 id=RD-LOW-01")   # soak 700 > 600 경고
	var row: Dictionary = ((got["v"] as Dictionary)["rows"] as Array)[0]
	assert_float(float(row["rss_peak_mib"])).is_equal(500.0)
	assert_str(String(row["static_note"])).contains("미지원")                 # 릴리스 템플릿 정적 0 = 미지원(0 MiB라 하지 않음)
	for e: Variant in (row["evidence"] as Array):
		assert_bool(String(e).begins_with("/")).is_false()                   # 근거 = 입력 폴더 기준 상대 경로
	_pt03_set("p3over", 500.0, 1100.0)
	assert_str(String(_judge7("pt03", "p3over")["line"])).starts_with("PT03_RESULT: NOT_MET device=low")
	_pt03_set("p3nosoak", 500.0, 0.0, false)
	var ns := _judge7("pt03", "p3nosoak")
	assert_str(String(ns["line"])).starts_with("PT03_RESULT: UNDECIDABLE device=low scenes=5")
	assert_array(((ns["v"] as Dictionary)["devices"] as Array).back()["missing"]).contains(["BENCH-06"])
	# v0.6.1(D-131): footprint 열이 없는 옛 결과 = RSS만(표에 rss_only로 적음)
	assert_str(String(row["memory_basis"])).is_equal("rss_only")
	assert_str(String(row["memory_note"])).contains("RSS만")
	assert_str(String(got["md"])).contains("rss_only")
	# footprint가 RSS보다 크면 판정 값 = footprint(둘 중 큰 값) — RSS 500 · footprint 1100 > 1024 → NOT_MET
	_pt03_set("p3fp", 500.0, 700.0, true, 1100.0)
	var fp := _judge7("pt03", "p3fp")
	assert_str(String(fp["line"])).starts_with("PT03_RESULT: NOT_MET device=low")
	var frow: Dictionary = ((fp["v"] as Dictionary)["rows"] as Array)[0]
	assert_str(String(frow["memory_basis"])).is_equal("max(rss,footprint)")
	assert_float(float(frow["mem_peak_mib"])).is_equal(1100.0)
	assert_float(float(frow["rss_peak_mib"])).is_equal(500.0)
	# footprint 900 ≤ 1024 → MET(footprint 열이 있어도 한도 안이면)
	_pt03_set("p3fpok", 500.0, 700.0, true, 900.0)
	assert_str(String(_judge7("pt03", "p3fpok")["line"])).starts_with("PT03_RESULT: MET device=low")


## soak 실행 하나: laps 바퀴 · 바퀴 사이 span_s초 · 검사점 값 고정(o로 바꿈) + rss.csv(검사점 시각에 맞춘 표본 — rss_step MiB씩 늘어남,
## footprint_kib 열 = 기본 있음(v0.6.1 — fp_step MiB씩 늘어남 · no_fp = 옛 결과 꼴로 열 없음)
func _soak7(dir: String, laps: int, o: Dictionary = {}) -> String:
	_n += 1
	var name := "soak-%d" % _n
	var rel := dir.path_join(name)
	var span: float = float(o.get("span_s", 7300.0 / float(maxi(laps, 1))))
	var cps: PackedStringArray = PackedStringArray()
	var fp_on: bool = not bool(o.get("no_fp", false))
	var rss := "t_s,rss_kib,footprint_kib\n" if fp_on else "t_s,rss_kib\n"
	var cp_list: Array = []
	for lap: int in range(1, laps + 1):
		var t_ms: int = int(10000.0 + span * 1000.0 * float(lap))
		var cp := {"format": "boko.soak_checkpoint", "lap": lap, "t_ms": t_ms, "wall_s": span * float(lap), "lap_ms": span * 1000.0,
			"node_count": 127 + (1 if lap == int(o.get("node_jump_lap", -1)) else 0), "object_count": 3000,
			"resource_count": 365 + (5 if lap >= int(o.get("res_jump_lap", 1 << 30)) else 0),
			"orphan_nodes": 1 if lap == int(o.get("orphan_lap", -1)) else 0, "static_mib": float(o.get("static", 200.0)), "video_mib": 45.0,
			"event_connections": 8, "error_lines": 0, "presentation_timeouts": 0, "hook_errors": 0}
		cps.append(JSON.stringify(cp))
		cp_list.append(cp)
		var rss_kib: int = int((500.0 + float(o.get("rss_step", 0.0)) * float(lap)) * 1024.0)
		if fp_on:
			rss += "%.2f,%d,%d\n" % [float(t_ms) / 1000.0, rss_kib, int((700.0 + float(o.get("fp_step", 0.0)) * float(lap)) * 1024.0)]
		else:
			rss += "%.2f,%d\n" % [float(t_ms) / 1000.0, rss_kib]
	_write_text(rel.path_join("soak_checkpoints.jsonl"), "\n".join(cps) + "\n")
	_write_text(rel.path_join("rss.csv"), rss)
	_write_text(rel.path_join("stdout.log"), String(o.get("stdout", "BOKO_MARK soak_start t=100\n")))
	if bool(o.get("timeout", false)):
		_write_json(rel.path_join("timeout.json"), {"result": "TIMEOUT", "timeout_s": 7800})
	if not bool(o.get("crash", false)):
		_write_json(rel.path_join(name + ".json"), {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-06", "result": "COMPLETED",
			"device": {"device_id": String(o.get("dev", "RD-LOW-01")), "class": String(o.get("cls", "low")), "os": String(o.get("os", "Windows 11"))},
			"settings": {"measurement": "real_use", "quality": "low"}, "summary": {},
			"soak": {"laps": laps, "duration_s": span * float(laps), "stopped": "done", "checkpoints": cp_list}})
	else:
		_write_json(dir.path_join("device.json"), {"device_id": String(o.get("dev", "RD-LOW-01")), "class": String(o.get("cls", "low")),
			"os": String(o.get("os", "Windows 11"))})
	return rel


func test_pt05_soak_met_and_each_fault() -> void:
	_soak7("s_ok", 22)
	var got := _judge7("pt05", "s_ok")
	assert_int(int(got["exit"])).is_equal(0)
	assert_str(String(got["line"])).is_equal("PT05_RESULT: MET device=low laps=22 leak=ok stability=ok id=RD-LOW-01")
	var row: Dictionary = ((got["v"] as Dictionary)["rows"] as Array).back()
	assert_str(String(row["rss_source"])).is_equal("rss.csv")
	assert_array(row["evidence"] as Array).contains([("s_ok/soak-%d/soak_checkpoints.jsonl" % _n).trim_prefix("s_ok/")])
	# L-1 고아 노드(예열 바퀴라도)
	_soak7("s_orphan", 22, {"orphan_lap": 1})
	assert_str(String(_judge7("pt05", "s_orphan")["line"])).starts_with("PT05_RESULT: NOT_MET device=low laps=22 leak=fail stability=ok")
	# L-2 노드 수가 기준과 다름
	_soak7("s_node", 22, {"node_jump_lap": 12})
	var nd := _judge7("pt05", "s_node")
	assert_str(String(nd["line"])).starts_with("PT05_RESULT: NOT_MET")
	assert_array(((nd["v"] as Dictionary)["rows"] as Array).back()["leak_fail"]).contains(["L-2"])
	# L-6 resource_count 끝 − 기준 = 5 > 2
	_soak7("s_res", 22, {"res_jump_lap": 20})
	assert_array(((_judge7("pt05", "s_res")["v"] as Dictionary)["rows"] as Array).back()["leak_fail"]).contains(["L-6"])
	# RSS가 바퀴마다 2 MiB씩(2 h에 ~40 MiB — L-5 > 32 · L-4 > 10 MiB/h)
	_soak7("s_rss", 22, {"rss_step": 2.0})
	var rs := _judge7("pt05", "s_rss")
	assert_array(((rs["v"] as Dictionary)["rows"] as Array).back()["leak_fail"]).contains(["L-5", "L-4"])
	# v0.6.1(D-131): RSS는 평탄한데 footprint가 바퀴마다 2 MiB씩(M4 시험 운전 꼴 — 압축으로 RSS가 가림) → L-4 · L-5 어김
	_soak7("s_fp", 22, {"fp_step": 2.0})
	var fp := _judge7("pt05", "s_fp")
	assert_str(String(fp["line"])).starts_with("PT05_RESULT: NOT_MET device=low laps=22 leak=fail")
	var fprow: Dictionary = ((fp["v"] as Dictionary)["rows"] as Array).back()
	assert_array(fprow["leak_fail"]).contains(["L-5", "L-4"])
	assert_str(String((((fprow["criteria"] as Dictionary)["L-5"] as Dictionary)["parts"] as Dictionary)["footprint"]["status"])).is_equal("fail")
	assert_str(String((((fprow["criteria"] as Dictionary)["L-5"] as Dictionary)["parts"] as Dictionary)["rss"]["status"])).is_equal("ok")
	# footprint 열이 없는 옛 결과 → L-4 · L-5 판정 불가(달성이라 하지 않음)
	_soak7("s_nofp", 22, {"no_fp": true})
	var nf := _judge7("pt05", "s_nofp")
	assert_str(String(nf["line"])).starts_with("PT05_RESULT: UNDECIDABLE device=low laps=22 leak=unknown stability=ok")
	var nfrow: Dictionary = ((nf["v"] as Dictionary)["rows"] as Array).back()
	assert_array(nfrow["reason"]).contains(["footprint_missing"])
	assert_str(String(((nfrow["criteria"] as Dictionary)["L-5"] as Dictionary)["status"])).is_equal("unknown")
	assert_str(String(((nfrow["criteria"] as Dictionary)["L-4"] as Dictionary)["status"])).is_equal("unknown")
	# 정적 메모리 0(릴리스 템플릿) → 누수 판정 못 함(달성이라 하지 않는다)
	_soak7("s_static0", 22, {"static": 0.0})
	var s0 := _judge7("pt05", "s_static0")
	assert_str(String(s0["line"])).starts_with("PT05_RESULT: UNDECIDABLE device=low laps=22 leak=unknown")
	assert_array(((s0["v"] as Dictionary)["rows"] as Array).back()["reason"]).contains(["static_unsupported"])
	# 20바퀴 미만
	_soak7("s_short", 10)
	assert_str(String(_judge7("pt05", "s_short")["line"])).starts_with("PT05_RESULT: UNDECIDABLE device=low laps=10")
	# 2 h 미만(바퀴는 충분)
	_soak7("s_30m", 40, {"span_s": 45.0})
	var sm := _judge7("pt05", "s_30m")
	assert_array(((sm["v"] as Dictionary)["rows"] as Array).back()["reason"]).contains(["duration_short"])
	# 안정성: stdout ERROR 줄 · HOOK_ · 외부 시간 초과 + 결과 없음(크래시)
	_soak7("s_err", 22, {"stdout": "ERROR: [BoKo ERROR] save: write failed\n"})
	assert_str(String(_judge7("pt05", "s_err")["line"])).starts_with("PT05_RESULT: NOT_MET device=low laps=22 leak=ok stability=fail")
	_soak7("s_hook", 22, {"stdout": "WARNING: [BoKo WARN] hook: x {\"code\":\"HOOK_TIMEOUT\"}\n"})
	assert_str(String(_judge7("pt05", "s_hook")["line"])).contains("stability=fail")
	_soak7("s_crash", 8, {"crash": true, "timeout": true})
	var cr := _judge7("pt05", "s_crash")
	assert_str(String(cr["line"])).starts_with("PT05_RESULT: NOT_MET device=low laps=8")
	assert_str(String(cr["line"])).contains("stability=fail")
	# PT-05 예외 — M4(macOS 몫)는 그 OS 몫으로 판정 · 근사(approx)는 참고
	_soak7("s_m4", 22, {"cls": "ref_dev", "dev": "M4-DEV", "os": "macOS 27.2"})
	var m4 := _judge7("pt05", "s_m4")
	assert_str("\n".join(m4["lines"] as PackedStringArray)).contains("PT05_RESULT: MET device=ref_dev laps=22 leak=ok stability=ok id=M4-DEV")
	assert_str(String(m4["line"])).starts_with("PT05_RESULT: NO_DATA device=low")
	_soak7("s_ap", 22, {"cls": "approx", "dev": "PC-2"})
	assert_str("\n".join(_judge7("pt05", "s_ap")["lines"] as PackedStringArray)).contains("PT05_RESULT: REFERENCE_ONLY device=approx")
	# 44스테이지 메모리 패스(bench_soak --soak-pass=stages — PT-02 자료)는 soak 실행으로 세지 않는다
	_write_json("s_pass/pass-1/pass-1.json", {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-06", "result": "COMPLETED",
		"device": {"device_id": "RD-LOW-01", "class": "low", "os": "Windows 11"}, "settings": {"measurement": "real_use", "quality": "low"},
		"summary": {}, "content_stats": {"cycle": "soak_stage_pass"}, "soak": {"mode": "stages", "laps": 0, "checkpoints": []}})
	_write_text("s_pass/pass-1/soak_stage_pass.jsonl", "{\"kind\":\"map_start\",\"node_count\":120}\n")
	assert_str(String(_judge7("pt05", "s_pass")["line"])).starts_with("PT05_RESULT: NO_DATA device=low")


func test_pt06_profile_complete_and_gaps() -> void:
	for b: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep: int in range(1, 6):
			_run7("p6", {"bench": b, "rep": rep, "cpu_script_p95": 9.0 if b == "BENCH-01" else 2.0})
		for rep2: int in range(1, 4):
			_run7("p6", {"bench": b, "rep": rep2, "meas": "headroom"})
	for b2: String in ["BENCH-01", "BENCH-02"]:
		for sc: float in [1.0, 0.5]:                                       # 0.75 = 위 여유 3회(기본 배율)
			for rep3: int in range(1, 4):
				_run7("p6", {"bench": b2, "rep": rep3, "meas": "headroom", "render_scale": sc, "p50": 20.0 if sc == 1.0 else 12.0})
	var got := _judge7("pt06", "p6")
	assert_str(String(got["line"])).is_equal("PT06_RESULT: COMPLETE device=low scenes=4 over=1 id=RD-LOW-01")   # BENCH-01 실사용 cpu_script p95 9 > 8
	var sweeps: Array = (got["v"] as Dictionary)["sweeps"]
	assert_int(sweeps.size()).is_equal(2)                                   # 자료 있는 기기만(BENCH-01 · 02)
	var sw: Dictionary = sweeps[0]
	assert_str(String(sw["bench"])).is_equal("BENCH-01")
	assert_float(float((sw["reduction_pct"] as Dictionary)["0.5"])).is_equal(40.0)
	assert_str(String(sw["bottleneck"])).contains("GPU")
	var row: Dictionary = ((got["v"] as Dictionary)["rows"] as Array)[0]
	assert_str(String((row["cells"] as Dictionary)["gpu_render_ms"])).is_equal("미지원")
	assert_float(float(((row["cells"] as Dictionary)["proc_cpu_pct_norm"] as Dictionary)["median"])).is_equal(30.0)   # 120 % ÷ 4스레드
	# 스윕 0.5 빠짐 → INCOMPLETE(빠진 칸을 적는다)
	for b3: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep4: int in range(1, 6):
			_run7("p6gap", {"bench": b3, "rep": rep4})
		for rep5: int in range(1, 4):
			_run7("p6gap", {"bench": b3, "rep": rep5, "meas": "headroom"})
	var gap := _judge7("pt06", "p6gap")
	assert_str(String(gap["line"])).starts_with("PT06_RESULT: INCOMPLETE device=low scenes=4")
	assert_str(JSON.stringify(((gap["v"] as Dictionary)["devices"] as Array).back()["gaps"])).contains("sweep BENCH-01 x0.5")


## 사용법 오류 = 2: 모르는 선택 · 입력 없음 · budgets.json에 runtime_budgets가 없음
func test_p7_usage_errors() -> void:
	_pt04_set("u")
	assert_int(int(_judge7("pt04", "u", PackedStringArray(["--bogus"]))["exit"])).is_equal(2)
	var none := _write_json("budgets_rt_none.json", {"transitions_ms": {"world_enter_ms": 3000, "stage_enter_ms": 1500, "stage_exit_ms": 2000}})
	var bad := _judge7("pt03", "u", PackedStringArray(["--budgets", none]))
	assert_int(int(bad["exit"])).is_equal(2)
	assert_str(String(bad["text"])).contains("runtime_budgets")
	var r := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(TOOL), "pt05"]), 60)
	assert_int(int(r["exit"])).is_equal(2)


## E 게이트 이름 규칙(P7-T C-T-3 — check_required_tests.py --evidence --phase 7): pt0N.json은 경로에 `_P7`이 든 폴더 아래, SCN-06 기록은 이름에
## scn06 + 칸(실행자 · 일시 · 커밋 · 결과). 판정 도구 · run_scn06_repeat.sh의 **기본** 출력이 그 꼴인지, 실제 검사기가 "있음"으로 찾는지 본다
func test_p7_default_outputs_follow_evidence_names() -> void:
	var perf := "ev/docs/release/perf"
	var session := perf.path_join("data/2026-12-20_RD-LOW-01_P7/2026-12-20_RD-LOW-01_P7_soak_abc1234")
	_soak7(session, 22)
	var tool := SubprocessRunner.repo_root().path_join(TOOL)
	# --out 없음 + 경로에 _P7 → 그 세션 폴더에 pt05.json · pt05.md
	var r1 := SubprocessRunner.run(PackedStringArray(["python3", "-I", tool, "pt05", _root.path_join(session)]), 60)
	assert_int(int(r1["exit"])).is_equal(0)
	assert_bool(FileAccess.file_exists(_root.path_join(session).path_join("pt05.json"))).is_true()
	assert_bool(FileAccess.file_exists(_root.path_join(session).path_join("pt05.md"))).is_true()
	# --out 없음 + 경로에 _P7 없음 → 그 아래 judge_P7/
	_soak7("plain", 22)
	var r2 := SubprocessRunner.run(PackedStringArray(["python3", "-I", tool, "pt05", _root.path_join("plain")]), 60)
	assert_int(int(r2["exit"])).is_equal(0)
	assert_bool(FileAccess.file_exists(_root.path_join("plain/judge_P7/pt05.json"))).is_true()
	# --out에 _P7이 없으면 경고(출력은 그대로)
	var r3 := SubprocessRunner.run(PackedStringArray(["python3", "-I", tool, "pt05", _root.path_join("plain"), "--out", _root.path_join("elsewhere")]), 60)
	assert_int(int(r3["exit"])).is_equal(0)
	assert_str(String(r3["output"])).contains("no _P7")
	# SCN-06 기록: 실행 없이 작업 폴더(meta.json · runs.tsv · 결과 XML)에서 기록만 — --record-dir = 견본 저장소의 docs/release/perf
	var work := _root.path_join("scn06_work")
	DirAccess.make_dir_recursive_absolute(work.path_join("run1/report_1"))
	var xml := "<?xml version=\"1.0\"?>\n<testsuites><testsuite name=\"scn06\" tests=\"1\" failures=\"0\" errors=\"0\" skipped=\"0\">" \
		+ "<testcase name=\"test_full_game_autoplay\"/></testsuite></testsuites>\n"
	_write_text("scn06_work/run1/report_1/results.xml", xml)
	_write_text("scn06_work/runs.tsv", "1\t2026-12-21T01:02:03Z\t420.5\t0\trun1/report_1/results.xml\t-\n")
	_write_json("scn06_work/meta.json", {"format": "boko.scn06_meta", "run_id": "20261221T010203Z-scn06x1-abc1234", "commit": "abc1234",
		"commit_full": "abc1234def", "dirty": false, "started_at_utc": "2026-12-21T01:02:03Z", "suite": "res://tests/scenario/x.gd", "timeout_s": 2600,
		"runs_planned": 1})
	var sh := SubprocessRunner.repo_root().path_join("tools/performance/run_scn06_repeat.sh")
	var r4 := SubprocessRunner.run(PackedStringArray(["/bin/bash", sh, "--from-out", work, "--record-dir", _root.path_join(perf), "--executor", "P7-M"]), 60)
	assert_str(String(r4["output"])).contains("SCN06_REPEAT RESULT: PASS runs=1 passed=1 commit=abc1234")
	assert_bool(FileAccess.file_exists(_root.path_join(perf).path_join("2026-12-21_M4-DEV_P7_scn06.md"))).is_true()
	assert_bool(FileAccess.file_exists(_root.path_join(perf).path_join("data/2026-12-21_M4-DEV_P7/scn06_20261221T010203Z-scn06x1-abc1234/run1_results.xml"))).is_true()
	var md := FileAccess.get_file_as_string(_root.path_join(perf).path_join("2026-12-21_M4-DEV_P7_scn06.md"))
	assert_str(md).not_contains(_root)                                        # 절대 경로를 남기지 않는다
	# 실제 E 게이트 검사기가 둘 다 "있음"으로 찾는다
	var ev_out := _root.path_join("evidence.json")
	SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join("tools/ci/check_required_tests.py"), "--evidence",
		"--phase", "7", "--repo", _root.path_join("ev"), "--out", ev_out]), 60)
	var ev: Variant = JSON.parse_string(FileAccess.get_file_as_string(ev_out))
	assert_bool(ev is Dictionary).is_true()
	var status := {}
	for it: Variant in ((ev as Dictionary)["items"] as Array):
		status[String((it as Dictionary)["id"])] = String((it as Dictionary)["status"])
	assert_str(String(status.get("PT05", ""))).is_equal("PRESENT")
	assert_str(String(status.get("SCN06-3RUN", ""))).is_equal("PRESENT")
	assert_str(String(status.get("PT03", ""))).is_equal("NOT_RUN")              # 대조: 내지 않은 판정은 없다고 나온다
