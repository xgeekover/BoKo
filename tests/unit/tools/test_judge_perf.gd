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
## render_scale, p50, cpu_script_p95, result, static, video, card(v0.6.2 — open|closed: 퍼즐 실제 장면 · 런처 이름 종류 puzzleA_run[_closed]),
## card_ready(content_stats.card_open_at_ready — 기본 = 요청대로), name_only(content_stats.card 없이 이름 종류로만),
## win(P7-J2 — 런처 실행 이름 꼴 <stamp>-<벤치><종류>-r<n>-<측정>-<창 태그>-<품질>: 창 태그 = fs 또는 가로 폭), res(settings.resolution), wmode(settings.window_mode),
## load_failed(P7-P — conditions.json 부하 통제 실패: load_ok false · load_control_failed true, 런처가 MC-2를 못 맞춘 채 측정한 실행)}
func _run7(dir: String, o: Dictionary) -> String:
	_n += 1
	var card := String(o.get("card", ""))
	var name := "%s-%s-r%d-%s-%d" % [String(o.get("bench", "BENCH-01")), String(o.get("quality", "low")), int(o.get("rep", 1)),
		String(o.get("meas", "real_use")), _n]
	var content := "scene:res://x/" + String(o.get("bench", "")) + ".tscn"
	var stats := {}
	if not card.is_empty():                                                  # 런처 실행 이름 꼴 <stamp>-BENCH-01puzzleA_run_closed-r1-real_use-<tag>
		name = "20261220T0102%02dZ-%spuzzleA_run%s-r%d-%s-%d" % [_n % 60, String(o.get("bench", "BENCH-01")), "_closed" if card == "closed" else "",
			int(o.get("rep", 1)), String(o.get("meas", "real_use")), _n]
		content = "scene:res://tests/performance/bench/bench_puzzle.tscn"
		if not bool(o.get("name_only", false)):
			stats = {"card": card, "card_open_at_ready": bool(o.get("card_ready", card == "open")), "card_blocks": 21}
	var win := String(o.get("win", ""))
	if not win.is_empty():                                                   # run_matrix.sh · run_bench.ps1 p7 줄 이름(창 태그 = res_of(창))
		var kinds := {"BENCH-01": "puzzleA_run" + ("_closed" if card == "closed" else ""), "BENCH-02": "hub_robo_factory", "BENCH-03": "worldmap",
			"BENCH-04": "menu"}
		name = "20261220T%06dZ-%s%s-r%d-%s-%s-%s" % [_n, String(o.get("bench", "BENCH-01")), String(kinds.get(String(o.get("bench", "BENCH-01")), "")),
			int(o.get("rep", 1)), String(o.get("meas", "real_use")), win, String(o.get("quality", "low"))]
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
		"settings": {"measurement": String(o.get("meas", "real_use")), "quality": String(o.get("quality", "low")), "resolution": String(o.get("res", "1920x1080")),
			"window_mode": String(o.get("wmode", "fullscreen")), "render_scale": float(o.get("render_scale", 0.75)), "content": content,
			"puzzle_layout": "A" if not card.is_empty() else "", "puzzle_mode": "run" if not card.is_empty() else ""},
		"content_stats": stats, "summary": summary, "frame_ms": fm, "marks": [{"name": "bench_measure_start", "t_ms": 5000}]})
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
	if bool(o.get("load_failed", false)):
		_write_json(rel.path_join("conditions.json"), {"mc1_ok": true, "load_ok": false, "load_control_failed": true, "other_godot_processes": 0,
			"cpu_load_pct_10s_before": 66.0, "load_max_pct": 15, "mc_waited_s": 300})
	else:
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


## P7-P(R-α L · PERFORMANCE_PLAN §3.1 MC-2 "부하 통제 실패 → 판정 무효" — 있던 규칙): 부하 통제 실패 실행은 PT-04 판정에 들지 않는다.
## 판별력: 고치기 전 판정기는 ① 섞인 느린 실행(fps 30 — 편차 25 % > 15 %)으로 UNDECIDABLE unstable ② 다섯 중 하나가 실패여도 reps=ok였다
func test_pt04_load_control_failed_runs_are_invalid() -> void:
	_pt04_set("p4load")
	_run7("p4load", {"bench": "BENCH-02", "rep": 6, "fps": 30.0, "load_failed": true})
	var got := _judge7("pt04", "p4load")
	assert_str(String(got["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	var dev: Dictionary = ((got["v"] as Dictionary)["devices"] as Array).back()
	assert_int(int(dev["load_failed_runs"])).is_equal(1)
	var hub: Dictionary = {}
	for r: Variant in ((got["v"] as Dictionary)["rows"] as Array):
		if String((r as Dictionary)["bench"]) == "BENCH-02":
			hub = r
	assert_int(int(hub["runs"])).is_equal(5)
	assert_int(int(hub["invalid_runs"])).is_equal(1)
	assert_int(int(hub["load_failed_runs"])).is_equal(1)
	assert_str(String(got["md"])).contains("5 (1 — 부하 1 · 0)")
	# 다섯 중 하나가 부하 통제 실패면 유효 4 → 반복 수 미달(실패 실행을 판정 표본으로 세지 않는다)
	for b: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep: int in range(1, 6):
			_run7("p4load2", {"bench": b, "rep": rep, "load_failed": b == "BENCH-04" and rep == 3})
	var short := _judge7("pt04", "p4load2")
	assert_str(String(short["line"])).is_equal("PT04_RESULT: UNDECIDABLE device=low scenes=4 reps=short id=RD-LOW-01")


## P7-P 후속(Queen D-157 Q-P-5 · PERFORMANCE_PLAN §5.8 v0.6.6): budgets.json `severity: fail` 예산은 기준 기기 등급(low · normal) 실행에서만 따로
## 대조한다(`BUDGET_CHECK:` 줄 — PT 줄 앞 · `budget_check` 칸). PT 판정 줄 · 종료 코드는 그대로. 판별력: 저장소 예산 파일의 fail = 확정 10행 ·
## 넘는 값 → NOT_MET · 미지원 → NO_DATA · 자료 없음 → NO_DATA · warn 예산(vm_sim · RSS 설계 상한 · 온시작 부팅)과 ref_dev(M4) 기기는 줄 없음 ·
## fail이 없는 예산 파일 → 줄 0. 고치기 전 판정기는 `BUDGET_CHECK:` 줄을 내지 않았다
func test_budget_check_fail_budgets_on_reference_classes_only() -> void:
	# ① 저장소 예산 파일: fail = 기준선에서 달성한 10행(값은 그대로 — 이 시험은 이름만 본다)
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/performance/budgets.json"))
	var fails: Array = []
	var tsev: Dictionary = doc["transitions_severity"]
	for k: Variant in tsev:
		if String(tsev[k]) == "fail":
			fails.append(String(k))
	var items: Dictionary = (doc["runtime_budgets"] as Dictionary)["items"]
	for k2: Variant in items:
		if String((items[k2] as Dictionary)["severity"]) == "fail":
			fails.append(String(k2))
	fails.sort()
	assert_array(fails).is_equal(["boot_to_menu_ms_cold", "cpu_render_ms_p95", "cpu_script_ms_p95", "gpu_render_ms_p95", "module_discover_ms",
		"proc_cpu_pct_norm_median", "stage_enter_ms", "stage_exit_ms", "video_mem_mib", "world_enter_ms"])
	# ② pt06: low BENCH-01 cpu_script p95 9 > 8 → NOT_MET · gpu 미지원 → NO_DATA · vm_sim(warn) 줄 없음 · M4(ref_dev — 12 ms) 줄 없음
	_run7("bc6", {"bench": "BENCH-01", "rep": 1, "cpu_script_p95": 9.0})
	_run7("bc6", {"bench": "BENCH-01", "rep": 1, "cpu_script_p95": 12.0, "cls": "ref_dev", "dev": "M4-DEV", "os": "macOS 27.2"})
	var p6 := _judge7("pt06", "bc6")
	assert_int(int(p6["exit"])).is_equal(0)
	var t6 := String(p6["text"])
	var bc6 := "\n".join(SubprocessRunner.lines_with_prefix(t6, "BUDGET_CHECK:"))
	assert_int(SubprocessRunner.lines_with_prefix(t6, "BUDGET_CHECK:").size()).is_equal(4)
	assert_str(bc6).contains("BUDGET_CHECK: NOT_MET budget=cpu_script_ms_p95 value=9 max=8 unit=ms device=low id=RD-LOW-01 source=BENCH-01")
	assert_str(bc6).contains("BUDGET_CHECK: MET budget=cpu_render_ms_p95 value=3 max=12 unit=ms device=low")
	assert_str(bc6).contains("BUDGET_CHECK: NO_DATA budget=gpu_render_ms_p95 value=미지원 max=25")
	assert_str(bc6).contains("BUDGET_CHECK: MET budget=proc_cpu_pct_norm_median value=30 max=70")    # 120 % ÷ 4스레드
	assert_str(bc6).not_contains("vm_sim_ms_p95")
	assert_str(bc6).not_contains("device=ref_dev")
	assert_bool(t6.rfind("BUDGET_CHECK:") < t6.find("PT06_RESULT:")).is_true()           # PT 줄 앞(마지막 줄 = low PT 줄 규칙 그대로)
	assert_str(String(p6["line"])).is_equal("PT06_RESULT: INCOMPLETE device=low scenes=1 over=1 id=RD-LOW-01")   # 판정 · 경고 열 그대로
	var v6: Dictionary = (p6["v"] as Dictionary)["budget_check"]
	assert_int(int((v6["counts"] as Dictionary)["NOT_MET"])).is_equal(1)
	assert_int(int((v6["counts"] as Dictionary)["NO_DATA"])).is_equal(1)
	assert_str(String(((v6["skipped_devices"] as Array)[0] as Dictionary)["device_id"])).is_equal("M4-DEV")
	assert_str(String(p6["md"])).contains("확정 예산 대조")
	# ③ pt03: 비디오 300 > 256 → NOT_MET · RSS 설계 상한(warn — 700 > 600)은 줄 없음(경고 열 over_design만)
	_run7("bc3", {"bench": "BENCH-02", "rep": 1, "video": 300.0, "rss_mib": 700.0})
	var p3 := _judge7("pt03", "bc3")
	var bc3 := "\n".join(SubprocessRunner.lines_with_prefix(String(p3["text"]), "BUDGET_CHECK:"))
	assert_str(bc3).contains("BUDGET_CHECK: NOT_MET budget=video_mem_mib value=300 max=256 unit=MiB device=low id=RD-LOW-01")
	assert_str(bc3).not_contains("rss_design_cap_mib")
	assert_str(String(p3["line"])).is_equal("PT03_RESULT: UNDECIDABLE device=low scenes=1 over_design=1 id=RD-LOW-01")
	# ④ pt01: BENCH-05 전환(stage_enter 1.6 s > 1.5 s · stage_exit 자료 없음) + BENCH-08 냉 · 온(PT-01 입력 밖 — 예산 대조만)
	for i: int in range(5):
		var ts: Array = []
		for row: Array in [["world_enter", "world_enter_ms", "", 1000.0], ["stage_enter", "stage_enter_ms", "adventure_island.s01", 1600.0]]:
			ts.append({"kind": row[0], "metric": row[1], "world": "adventure_island", "entry": "first", "stage": row[2], "ms": float(row[3]) + float(i),
				"ok": true, "stale_cached": [], "core_reloads": 0})
		_write_json("bc1/t%d.json" % i, {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-05", "result": "COMPLETED",
			"device": {"device_id": "RD-LOW-01", "class": "low"}, "transitions": ts})
		for kind: String in ["cold", "warm1"]:
			_write_json("bc1/b-%s-%d.json" % [kind, i], {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-08", "result": "COMPLETED",
				"run_id": "20261220T083720Z-BENCH-08boot_real-r%d-real_use-fs-low-%s" % [i + 1, kind], "device": {"device_id": "RD-LOW-01", "class": "low"},
				"content_stats": {"engine_ms_at_menu": (7700 if kind == "cold" else 6100) + i, "discover_cold": {"ms": (197.0 if kind == "cold" else 194.0) + float(i)}}})
	var p1 := _judge("bc1")
	assert_str(String(p1["line"])).is_equal("PT01_RESULT: MET exact=ok budget=ok reps=ok device=low transitions=5")
	var t1 := String(p1["text"])
	var bc1 := "\n".join(SubprocessRunner.lines_with_prefix(t1, "BUDGET_CHECK:"))
	assert_str(bc1).contains("BUDGET_CHECK: MET budget=world_enter_ms value=1002 max=3000 unit=ms device=low id=RD-LOW-01")
	assert_str(bc1).contains("BUDGET_CHECK: NOT_MET budget=stage_enter_ms value=1602 max=1500")
	assert_str(bc1).contains("BUDGET_CHECK: NO_DATA budget=stage_exit_ms value=- max=2000")
	assert_str(bc1).contains("BUDGET_CHECK: MET budget=boot_to_menu_ms_cold value=7702 max=10000")
	assert_str(bc1).contains("BUDGET_CHECK: MET budget=module_discover_ms value=199 max=300 unit=ms device=low id=RD-LOW-01 source=BENCH-08 냉")
	assert_str(bc1).not_contains("boot_to_menu_ms_warm")                                   # warn(BUG-0102) — 6,102 > 5,000이어도 줄 없음
	assert_str(t1).contains("TRANSITION_BUDGETS: over rows=2 over=1 device=low")
	assert_int(int(((p1["v"] as Dictionary)["excluded_runs"] as Dictionary)["BENCH-08"])).is_equal(10)
	# ⑤ fail이 없는 예산 파일(전환 표만 = 모두 경고) → BUDGET_CHECK 줄 0 · PT01_RESULT 같음
	var warn := _write_json("budgets_warn.json", {"format": "boko.perf_budgets", "transitions_ms": {"world_enter_ms": 3000, "stage_enter_ms": 1500,
		"stage_exit_ms": 2000}})
	var p1w := _judge("bc1", PackedStringArray(["--budgets", warn]))
	assert_int(SubprocessRunner.lines_with_prefix(String(p1w["text"]), "BUDGET_CHECK:").size()).is_equal(0)
	assert_str(String(p1w["line"])).is_equal("PT01_RESULT: MET exact=ok budget=ok reps=ok device=low transitions=5")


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
		if bool(o.get("no_static", false)):
			cp.erase("static_mib")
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
	# 정적 메모리 0(릴리스 템플릿) — v0.6.2 D-135 ①: 정적 칸만 판정 불가(static_unavailable), L-4 · L-5는 RSS · footprint로 → 나머지가 평탄하면 MET
	# (자세한 칸 · 기울기 참고 규칙 = test_pt05_static_unavailable_cells_and_short_slope_reference)
	_soak7("s_static0", 22, {"static": 0.0})
	var s0 := _judge7("pt05", "s_static0")
	assert_str(String(s0["line"])).is_equal("PT05_RESULT: MET device=low laps=22 leak=ok stability=ok id=RD-LOW-01")
	assert_str(String(((s0["v"] as Dictionary)["rows"] as Array).back()["static_memory"])).is_equal("unavailable")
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


## (P8-T — D-163 ⑤) SCN06-3RUN은 게이트 커밋과 같은 기록만 센다 → 견본 저장소에 완전한 게이트 증거(run.json · verdict.json)를 하나 둔다
func _write_gate(run_id: String, commit_full: String) -> void:
	var dir := "ev/docs/phase-reports/evidence/P7/" + run_id
	_write_json(dir + "/run.json", {"format": "boko.ci_run", "run_id": run_id, "phase": 7, "start_utc": "2026-12-21T01:02:03Z", "commit": commit_full, "dirty": false,
		"windowed": true})
	_write_json(dir + "/verdict.json", {"format": "boko.ci_verdict", "run_id": run_id, "phase": 7, "result": "PASS"})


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
	_write_gate("20261221T000000Z-abc1234-qwer", "abc1234def5678abc1234def5678abc1234def56")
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


## (Queen D-162) 짧은 해시가 숫자뿐인 커밋(게이트 `0918939`): 검사기의 해시 꼴은 글자 하나 이상이어야 해서 짧은 해시만 적은 기록은
## "증거 불완전"(build)이었다. 기록이 전체 해시를 함께 적고(md 커밋 칸) 검사기가 `commit_full`도 이름으로 받아 둘 다 "있음"이어야 한다
func test_scn06_record_with_all_digit_short_commit_is_present() -> void:
	var perf := "ev/docs/release/perf"
	var work := _root.path_join("scn06_digits")
	DirAccess.make_dir_recursive_absolute(work.path_join("run1/report_1"))
	var xml := "<?xml version=\"1.0\"?>\n<testsuites><testsuite name=\"scn06\" tests=\"1\" failures=\"0\" errors=\"0\" skipped=\"0\">" \
		+ "<testcase name=\"test_full_game_autoplay\"/></testsuite></testsuites>\n"
	_write_text("scn06_digits/run1/report_1/results.xml", xml)
	_write_text("scn06_digits/runs.tsv", "1\t2026-12-21T14:28:48Z\t412.4\t0\trun1/report_1/results.xml\t-\n")
	_write_json("scn06_digits/meta.json", {"format": "boko.scn06_meta", "run_id": "20261221T142844Z-scn06x1-0918939", "commit": "0918939",
		"commit_full": "09189399ff4ca90db6d47da6d11189be3015d6a1", "dirty": false, "started_at_utc": "2026-12-21T14:28:44Z",
		"suite": "res://tests/scenario/x.gd", "timeout_s": 2600, "runs_planned": 1})
	var sh := SubprocessRunner.repo_root().path_join("tools/performance/run_scn06_repeat.sh")
	var r := SubprocessRunner.run(PackedStringArray(["/bin/bash", sh, "--from-out", work, "--record-dir", _root.path_join(perf), "--executor", "Queen"]), 60)
	assert_str(String(r["output"])).contains("SCN06_REPEAT RESULT: PASS runs=1 passed=1 commit=0918939")
	var md := FileAccess.get_file_as_string(_root.path_join(perf).path_join("2026-12-21_M4-DEV_P7_scn06.md"))
	assert_str(md).contains("전체 `09189399ff4ca90db6d47da6d11189be3015d6a1`")
	_write_gate("20261221T122439Z-0918939-hvvs", "09189399ff4ca90db6d47da6d11189be3015d6a1")
	var ev_out := _root.path_join("evidence_digits.json")
	SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join("tools/ci/check_required_tests.py"), "--evidence",
		"--phase", "7", "--repo", _root.path_join("ev"), "--out", ev_out]), 60)
	var ev: Variant = JSON.parse_string(FileAccess.get_file_as_string(ev_out))
	assert_bool(ev is Dictionary).is_true()
	var item := {}
	for it: Variant in ((ev as Dictionary)["items"] as Array):
		if String((it as Dictionary)["id"]) == "SCN06-3RUN":
			item = it
	assert_str(String(item.get("status", ""))).is_equal("PRESENT")
	for f: Variant in (item.get("files", []) as Array):                         # md · json 둘 다 build 칸이 있다
		assert_array((f as Dictionary)["missing"] as Array).override_failure_message(str(f)).is_empty()


# ================================================================================================ v0.6.2 — D-134 · D-135 후속(P7-J)
## 판별력: 카드 열림 · 닫힘을 섞으면 판정이 바뀌는 숫자를 고른다(열림 40 · 닫힘 32 fps를 한 표본으로 섞으면 편차 (40 − 32) ÷ 36 = 22 % > 15 % →
## UNDECIDABLE unstable — 따로 묶어야 MET).

## pt04 기준 세트 + BENCH-01을 카드 설정마다(fps 0 = 그 설정 없음)
func _pt04_card_set(dir: String, open_fps: float, closed_fps: float, o: Dictionary = {}) -> void:
	for b: String in ["BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep: int in range(1, 6):
			_run7(dir, {"bench": b, "rep": rep})
	for rep2: int in range(1, 6):
		if open_fps > 0.0:
			_run7(dir, {"bench": "BENCH-01", "rep": rep2, "card": "open", "fps": open_fps, "frame_ms": 1000.0 / open_fps})
		if closed_fps > 0.0:
			_run7(dir, {"bench": "BENCH-01", "rep": rep2, "card": "closed", "fps": closed_fps, "frame_ms": 1000.0 / closed_fps,
				"name_only": bool(o.get("name_only", false))})


## pt04 결과에서 BENCH-01 행 → {"open": 행, "closed": 행, "worst": 나쁜 쪽 행}
func _puzzle_rows(v: Dictionary) -> Dictionary:
	var out := {}
	for r: Variant in (v["rows"] as Array):
		var d: Dictionary = r
		if String(d["bench"]) != "BENCH-01" or String(d["measurement"]) != "real_use":
			continue
		out["worst" if String(d["role"]) == "puzzle_worst" else String(d["card"])] = d
	return out


func test_pt04_puzzle_card_worst_of_open_and_closed() -> void:
	# 둘 다 달성 — 닫힘(32)이 나쁜 쪽, 판정 칸 = 닫힘 값 · 두 값 모두 남김(섞였다면 unstable)
	_pt04_card_set("c_both", 40.0, 32.0)
	var both := _judge7("pt04", "c_both")
	assert_str(String(both["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	var pr := _puzzle_rows(both["v"] as Dictionary)
	assert_str(String((pr["open"] as Dictionary)["scene_key"])).is_equal("puzzle:A:run")
	assert_str(String((pr["closed"] as Dictionary)["scene_key"])).is_equal("puzzle:A:run_closed")
	assert_float(float((pr["open"] as Dictionary)["fps_avg"])).is_equal(40.0)
	assert_float(float((pr["closed"] as Dictionary)["fps_avg"])).is_equal(32.0)
	var w: Dictionary = pr["worst"]
	assert_str(String(w["worst_card"])).is_equal("closed")
	assert_float(float(w["fps_avg"])).is_equal(32.0)
	assert_float(float(((w["by_card"] as Dictionary)["open"] as Dictionary)["fps_avg"])).is_equal(40.0)
	assert_float(float(((w["by_card"] as Dictionary)["closed"] as Dictionary)["fps_avg"])).is_equal(32.0)
	assert_bool(w["card_missing"] == null).is_true()
	assert_str(String(both["md"])).contains("나쁜 쪽(닫힘)")
	# 닫힘만 미달(28 < 30) → 퍼즐 NOT_MET(열림이 달성이어도)
	_pt04_card_set("c_closed_bad", 40.0, 28.0)
	var cb := _judge7("pt04", "c_closed_bad")
	assert_str(String(cb["line"])).starts_with("PT04_RESULT: NOT_MET device=low scenes=4")
	var cbr := _puzzle_rows(cb["v"] as Dictionary)
	assert_str(String((cbr["open"] as Dictionary)["verdict"])).is_equal("MET")
	assert_str(String((cbr["worst"] as Dictionary)["verdict"])).is_equal("NOT_MET")
	assert_str(String((cbr["worst"] as Dictionary)["worst_card"])).is_equal("closed")
	# 열림만 미달 — 반대쪽도 같은 규칙
	_pt04_card_set("c_open_bad", 28.0, 40.0)
	var ob := _judge7("pt04", "c_open_bad")
	assert_str(String(ob["line"])).starts_with("PT04_RESULT: NOT_MET device=low scenes=4")
	assert_str(String((_puzzle_rows(ob["v"] as Dictionary)["worst"] as Dictionary)["worst_card"])).is_equal("open")
	# 열림만 있음 → 그 값으로 판정 + card_missing=closed
	_pt04_card_set("c_open_only", 40.0, 0.0)
	var oo := _judge7("pt04", "c_open_only")
	assert_str(String(oo["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	var oow: Dictionary = _puzzle_rows(oo["v"] as Dictionary)["worst"]
	assert_str(String(oow["card_missing"])).is_equal("closed")
	assert_array(oow["flags"] as Array).contains(["card_missing=closed"])
	assert_array(((oo["v"] as Dictionary)["devices"] as Array).back()["flags"]).contains(["card_missing=closed"])
	# 닫힘만 있음 · 결과에 content_stats.card가 없음 → 실행 이름 종류 조각 puzzleA_run_closed로 알아본다 → card_missing=open
	_pt04_card_set("c_closed_only", 0.0, 32.0, {"name_only": true})
	var co := _judge7("pt04", "c_closed_only")
	assert_str(String(co["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	var cow: Dictionary = _puzzle_rows(co["v"] as Dictionary)["worst"]
	assert_str(String(cow["worst_card"])).is_equal("closed")
	assert_str(String(cow["card_missing"])).is_equal("open")
	# 한 설정만 반복 미달(닫힘 3회) — 나쁜 쪽이 열림(NOT_MET)이어도 reps=short(카드마다 5회)
	_pt04_card_set("c_short", 28.0, 0.0)
	for rep: int in range(1, 4):
		_run7("c_short", {"bench": "BENCH-01", "rep": rep, "card": "closed", "fps": 40.0, "frame_ms": 25.0})
	assert_str(String(_judge7("pt04", "c_short")["line"])).is_equal("PT04_RESULT: NOT_MET device=low scenes=4 reps=short id=RD-LOW-01")


## card_open_at_ready가 요청과 다른 실행(닫힘인데 떠 있음 · 열림인데 안 떴음)은 판정에서 빼고 센다 — 넣었다면 fps 10 실행 때문에 편차 UNDECIDABLE
func test_pt04_card_state_mismatch_runs_are_excluded_and_counted() -> void:
	_pt04_card_set("c_mis", 40.0, 32.0)
	_run7("c_mis", {"bench": "BENCH-01", "rep": 6, "card": "closed", "card_ready": true, "fps": 10.0, "frame_ms": 100.0})
	_run7("c_mis", {"bench": "BENCH-01", "rep": 6, "card": "open", "card_ready": false, "fps": 10.0, "frame_ms": 100.0})
	var got := _judge7("pt04", "c_mis")
	assert_str(String(got["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	var pr := _puzzle_rows(got["v"] as Dictionary)
	assert_int(int((pr["closed"] as Dictionary)["runs"])).is_equal(5)
	assert_int(int((pr["closed"] as Dictionary)["card_mismatch_runs"])).is_equal(1)
	assert_int(int((pr["open"] as Dictionary)["card_mismatch_runs"])).is_equal(1)
	assert_int(int((pr["worst"] as Dictionary)["card_mismatch_runs"])).is_equal(2)
	assert_int(int(((got["v"] as Dictionary)["devices"] as Array).back()["card_mismatch_runs"])).is_equal(2)


## pt03 · pt06도 카드 열림 · 닫힘을 다른 행으로 — pt06 스윕(② 열림만)은 0.75 점에 ① 여유 닫힘 실행을 섞지 않는다
func test_pt03_pt06_card_settings_are_separate_rows() -> void:
	for b: String in ["BENCH-02", "BENCH-03", "BENCH-04", "BENCH-05"]:
		for rep: int in range(1, 6):
			_run7("c3", {"bench": b, "rep": rep})
	_run7("c3", {"bench": "BENCH-06", "rep": 1})
	for rep2: int in range(1, 6):
		_run7("c3", {"bench": "BENCH-01", "rep": rep2, "card": "open", "rss_mib": 500.0})
		_run7("c3", {"bench": "BENCH-01", "rep": rep2, "card": "closed", "rss_mib": 1100.0})
	var p3 := _judge7("pt03", "c3")
	assert_str(String(p3["line"])).starts_with("PT03_RESULT: NOT_MET device=low")
	var by := {}
	for r: Variant in ((p3["v"] as Dictionary)["rows"] as Array):
		if String((r as Dictionary)["bench"]) == "BENCH-01":
			by[String((r as Dictionary)["scene_key"])] = [String((r as Dictionary)["verdict"]), float((r as Dictionary)["mem_peak_mib"]), int((r as Dictionary)["runs"])]
	assert_dict(by).is_equal({"puzzle:A:run": ["MET", 500.0, 5], "puzzle:A:run_closed": ["NOT_MET", 1100.0, 5]})
	assert_str(String(p3["md"])).contains("| 닫힘 |")
	_pt06_card_set("c6")
	var p6 := _judge7("pt06", "c6")
	assert_str(String(p6["line"])).is_equal("PT06_RESULT: COMPLETE device=low scenes=4 over=0 id=RD-LOW-01")
	var keys: Array = []
	for r2: Variant in ((p6["v"] as Dictionary)["rows"] as Array):
		var d2: Dictionary = r2
		if String(d2["bench"]) == "BENCH-01" and String(d2["measurement"]) == "real_use":
			keys.append([String(d2["scene_key"]), int(d2["runs"])])
	assert_array(keys).is_equal([["puzzle:A:run", 5], ["puzzle:A:run_closed", 5]])
	var sw: Dictionary = ((p6["v"] as Dictionary)["sweeps"] as Array)[0]
	assert_str(String(sw["bench"])).is_equal("BENCH-01")
	assert_float(float((sw["frame_ms_p50"] as Dictionary)["0.75"])).is_equal(25.0)        # 닫힘(40)을 섞었다면 32.5
	assert_float(float((sw["reduction_pct"] as Dictionary)["0.75"])).is_equal(16.7)
	assert_int(int((sw["runs"] as Dictionary)["0.75"])).is_equal(3)


## pt06 카드 세트: BENCH-01 실사용 · 여유를 열림 · 닫힘 모두 + 스윕(열림) 1.0 p50 30 · 0.5 p50 15, 0.75 = ① 여유(열림 p50 25 · 닫힘 p50 40)
func _pt06_card_set(dir: String) -> void:
	for b2: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		var c := "open" if b2 == "BENCH-01" else ""
		for rep3: int in range(1, 6):
			_run7(dir, {"bench": b2, "rep": rep3, "card": c})
			if b2 == "BENCH-01":
				_run7(dir, {"bench": b2, "rep": rep3, "card": "closed"})
		for rep4: int in range(1, 4):
			_run7(dir, {"bench": b2, "rep": rep4, "meas": "headroom", "card": c})
			if b2 == "BENCH-01":
				_run7(dir, {"bench": b2, "rep": rep4, "meas": "headroom", "card": "closed", "p50": 40.0})
	for b3: String in ["BENCH-01", "BENCH-02"]:
		var c2 := "open" if b3 == "BENCH-01" else ""
		for sc: float in [1.0, 0.5]:
			for rep5: int in range(1, 4):
				_run7(dir, {"bench": b3, "rep": rep5, "meas": "headroom", "render_scale": sc, "p50": 30.0 if sc == 1.0 else 15.0, "card": c2})


## Queen 결정(P7-J 검증 뒤): 카드 상태가 요청과 다른 실행은 pt03 · pt06에서도 뺀다(설정 이름이 틀린 실행 — 어느 표에도 넣지 않음) · 같은 셈
## card_mismatch_runs(행 · 기기). pt03: 닫힘 요청인데 카드가 떠 있던 실행(RSS 1100)을 넣었다면 편차 120 % → UNDECIDABLE. pt06: 실사용 표 실행 수 ·
## 스윕 0.75 점 실행 수가 그대로
func test_pt03_pt06_card_mismatch_runs_are_excluded() -> void:
	for b: String in ["BENCH-02", "BENCH-03", "BENCH-04", "BENCH-05"]:
		for rep: int in range(1, 6):
			_run7("cm3", {"bench": b, "rep": rep})
	_run7("cm3", {"bench": "BENCH-06", "rep": 1, "rss_mib": 500.0})
	for rep2: int in range(1, 6):
		_run7("cm3", {"bench": "BENCH-01", "rep": rep2, "card": "open"})
		_run7("cm3", {"bench": "BENCH-01", "rep": rep2, "card": "closed"})
	_run7("cm3", {"bench": "BENCH-01", "rep": 6, "card": "closed", "card_ready": true, "rss_mib": 1100.0})
	var p3 := _judge7("pt03", "cm3")
	assert_str(String(p3["line"])).is_equal("PT03_RESULT: MET device=low scenes=7 over_design=0 id=RD-LOW-01")
	for r: Variant in ((p3["v"] as Dictionary)["rows"] as Array):
		var d: Dictionary = r
		if String(d["scene_key"]) == "puzzle:A:run_closed":
			assert_int(int(d["runs"])).is_equal(5)
			assert_int(int(d["card_mismatch_runs"])).is_equal(1)
			assert_float(float(d["mem_peak_mib"])).is_equal(500.0)
	assert_int(int(((p3["v"] as Dictionary)["devices"] as Array).back()["card_mismatch_runs"])).is_equal(1)
	_pt06_card_set("cm6")
	_run7("cm6", {"bench": "BENCH-01", "rep": 6, "card": "closed", "card_ready": true})
	_run7("cm6", {"bench": "BENCH-01", "rep": 4, "meas": "headroom", "card": "open", "card_ready": false, "p50": 40.0})
	var p6 := _judge7("pt06", "cm6")
	assert_str(String(p6["line"])).is_equal("PT06_RESULT: COMPLETE device=low scenes=4 over=0 id=RD-LOW-01")
	for r2: Variant in ((p6["v"] as Dictionary)["rows"] as Array):
		var d2: Dictionary = r2
		if String(d2["bench"]) == "BENCH-01" and String(d2["measurement"]) == "real_use" and String(d2["scene_key"]) == "puzzle:A:run_closed":
			assert_int(int(d2["runs"])).is_equal(5)
			assert_int(int(d2["card_mismatch_runs"])).is_equal(1)
	var sw: Dictionary = ((p6["v"] as Dictionary)["sweeps"] as Array)[0]
	assert_int(int((sw["runs"] as Dictionary)["0.75"])).is_equal(3)                 # 넣었다면 4
	assert_int(int(((p6["v"] as Dictionary)["devices"] as Array).back()["card_mismatch_runs"])).is_equal(2)


## D-135 ①: static_mib가 모두 0 · 없음 → L-4 · L-5 정적 칸 = UNDECIDABLE static_unavailable, 묶음은 RSS · footprint로(어김이면 그대로 NOT_MET).
## D-135 ②: 20바퀴 · 2 h 미만 L-4 기울기 = 참고(reference_*) — 기울기가 한도를 넘어도 L-4 어김으로 세지 않는다(laps_short · duration_short와 같은 규칙)
func test_pt05_static_unavailable_cells_and_short_slope_reference() -> void:
	_soak7("st0", 22, {"static": 0.0})
	var s0 := _judge7("pt05", "st0")
	assert_str(String(s0["line"])).is_equal("PT05_RESULT: MET device=low laps=22 leak=ok stability=ok id=RD-LOW-01")
	var row: Dictionary = ((s0["v"] as Dictionary)["rows"] as Array).back()
	var l4p: Dictionary = ((row["criteria"] as Dictionary)["L-4"] as Dictionary)["parts"]
	var l5p: Dictionary = ((row["criteria"] as Dictionary)["L-5"] as Dictionary)["parts"]
	for part: Dictionary in [l4p["static_mib_per_h"], l5p["static"]]:
		assert_str(String(part["verdict"])).is_equal("UNDECIDABLE")
		assert_str(String(part["reason"])).is_equal("static_unavailable")
	assert_str(String(((row["criteria"] as Dictionary)["L-4"] as Dictionary)["status"])).is_equal("ok")   # RSS · footprint · 객체로
	assert_str(String(((row["criteria"] as Dictionary)["L-5"] as Dictionary)["status"])).is_equal("ok")
	assert_int((row["cells_undecidable"] as Array).size()).is_equal(2)
	assert_str(String(s0["md"])).contains("static_unavailable")
	# 칸이 아예 없음(static_mib 키 없음)도 같은 규칙
	_soak7("stn", 22, {"no_static": true})
	assert_str(String(_judge7("pt05", "stn")["line"])).is_equal("PT05_RESULT: MET device=low laps=22 leak=ok stability=ok id=RD-LOW-01")
	# 정적 칸이 없어도 footprint가 늘면 L-4 · L-5 어김(RSS · footprint로 판정한다는 뜻 — 판정 불가로 덮지 않는다)
	_soak7("st0fp", 22, {"static": 0.0, "fp_step": 2.0})
	var sf := _judge7("pt05", "st0fp")
	assert_str(String(sf["line"])).starts_with("PT05_RESULT: NOT_MET device=low laps=22 leak=fail")
	assert_array(((sf["v"] as Dictionary)["rows"] as Array).back()["leak_fail"]).contains(["L-5", "L-4"])
	# 10바퀴(20 미만) · RSS 바퀴마다 0.5 MiB(기울기 40 MiB/h > 10 — L-5 차 3.5 MiB ≤ 32) → L-4 = reference_fail, 어김 아님 → UNDECIDABLE laps_short
	_soak7("sts", 10, {"span_s": 45.0, "rss_step": 0.5})
	var ss := _judge7("pt05", "sts")
	assert_str(String(ss["line"])).starts_with("PT05_RESULT: UNDECIDABLE device=low laps=10 leak=unknown")
	var srow: Dictionary = ((ss["v"] as Dictionary)["rows"] as Array).back()
	assert_str(String((((srow["criteria"] as Dictionary)["L-4"] as Dictionary)["parts"] as Dictionary)["rss_mib_per_h"]["status"])).is_equal("reference_fail")
	assert_array(srow["leak_fail"] as Array).not_contains(["L-4"])
	assert_array(srow["reason"] as Array).contains(["laps_short"])
	# 40바퀴지만 30분(2 h 미만) · 같은 기울기 → reference_fail · duration_short
	_soak7("std", 40, {"span_s": 45.0, "rss_step": 0.5})
	var sd := _judge7("pt05", "std")
	var drow: Dictionary = ((sd["v"] as Dictionary)["rows"] as Array).back()
	assert_str(String((((drow["criteria"] as Dictionary)["L-4"] as Dictionary)["parts"] as Dictionary)["rss_mib_per_h"]["status"])).is_equal("reference_fail")
	assert_array(drow["reason"] as Array).contains(["duration_short"])
	assert_str(String(drow["verdict"])).is_equal("UNDECIDABLE")


## 판정 줄(§8 머리 v0.6.2): 기기 등급 행마다 한 줄 · 마지막 줄 device=low · 자료 없는 등급도 줄(pt03 · pt04 normal = UNDECIDABLE no_reference_device,
## pt05 · pt06 · pt02 = NO_DATA)
func test_p7_result_lines_one_per_class_low_last() -> void:
	DirAccess.make_dir_recursive_absolute(_root.path_join("ln_empty"))
	var want_normal := {"pt02": "NO_DATA", "pt03": "UNDECIDABLE", "pt04": "UNDECIDABLE", "pt05": "NO_DATA", "pt06": "NO_DATA"}
	for cmd: String in ["pt02", "pt03", "pt04", "pt05", "pt06"]:
		var e := _judge7(cmd, "ln_empty")
		var ls: PackedStringArray = e["lines"]
		assert_int(ls.size()).is_equal(2)
		assert_str(ls[0]).starts_with("%s_RESULT: %s device=normal" % [cmd.to_upper(), String(want_normal[cmd])])
		assert_str(ls[1]).starts_with("%s_RESULT: NO_DATA device=low" % cmd.to_upper())
		if cmd == "pt02":                                                   # 게이트 값 줄 — 자료가 없으면 NO_DATA · devices=-
			assert_str(String(e["text"])).contains("PT02_OVERALL: NO_DATA devices=-")
	# 자료 있는 기기 둘(M4 · RD-LOW) → M4 줄 · normal 줄 · low 줄 차례(low가 마지막)
	_soak7("ln_two", 22, {"cls": "ref_dev", "dev": "M4-DEV", "os": "macOS 27.2"})
	_soak7("ln_two", 22)
	var two: PackedStringArray = _judge7("pt05", "ln_two")["lines"]
	assert_array(Array(two)).is_equal(["PT05_RESULT: MET device=ref_dev laps=22 leak=ok stability=ok id=M4-DEV",
		"PT05_RESULT: NO_DATA device=normal laps=0 leak=unknown stability=unknown id=-",
		"PT05_RESULT: MET device=low laps=22 leak=ok stability=ok id=RD-LOW-01"])
	_pt04_set("ln_p4", {"cls": "ref_dev", "dev": "M4-DEV", "os": "macOS 27.2"})
	_pt04_set("ln_p4")
	var p4: PackedStringArray = _judge7("pt04", "ln_p4")["lines"]
	assert_int(p4.size()).is_equal(3)
	assert_str(p4[0]).starts_with("PT04_RESULT: REFERENCE_ONLY device=ref_dev")
	assert_str(p4[1]).starts_with("PT04_RESULT: UNDECIDABLE device=normal")
	assert_str(p4[2]).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")


## 스테이지 패스 실행 하나(bench_soak --soak-pass=stages 꼴): worlds = [[world, 첫 진입 nodes, [스테이지 뒤 허브 nodes…]]…],
## o = {cls, dev, os, crash(결과 JSON 없음 · map_end 없음 — 세션 device.json), orphan = [world, 스테이지 뒤 순번, 수], no_map_end}
func _stage_pass7(dir: String, worlds: Array, o: Dictionary = {}) -> String:
	_n += 1
	var name := "20261220T0203%02dZ-BENCH-06soak_stages-r1-real_use-%d" % [_n % 60, _n]
	var rel := dir.path_join(name)
	var rows: Array = [{"kind": "map_start", "world": "", "stage": "", "node_count": 100, "orphan_nodes": 0, "stable": true}]
	var orphan: Array = o.get("orphan", [])
	for wv: Variant in worlds:
		var wa: Array = wv
		rows.append({"kind": "hub_first", "world": wa[0], "stage": "", "node_count": wa[1], "orphan_nodes": 0, "stable": true})
		var k: int = 0
		for nv: Variant in (wa[2] as Array):
			var orph: int = int(orphan[2]) if (not orphan.is_empty() and String(orphan[0]) == String(wa[0]) and int(orphan[1]) == k) else 0
			rows.append({"kind": "hub_after_stage", "world": wa[0], "stage": "%s.s%02d" % [String(wa[0]), k + 1], "run": "RESULT", "node_count": nv,
				"orphan_nodes": orph, "stable": true, "node_delta_vs_hub_first": int(nv) - int(wa[1])})
			k += 1
	if not bool(o.get("crash", false)) and not bool(o.get("no_map_end", false)):
		rows.append({"kind": "map_end", "world": "", "stage": "", "node_count": 100, "orphan_nodes": 0, "stable": true})
	var lines: PackedStringArray = PackedStringArray()
	for i: int in range(rows.size()):
		var r: Dictionary = rows[i]
		r["format"] = "boko.soak_stage_row"
		r["i"] = i
		lines.append(JSON.stringify(r))
	_write_text(rel.path_join("soak_stage_pass.jsonl"), "\n".join(lines) + "\n")
	var dev := {"device_id": String(o.get("dev", "M4-DEV")), "class": String(o.get("cls", "ref_dev")), "os": String(o.get("os", "macOS 27.2"))}
	if bool(o.get("crash", false)):
		_write_json(dir.path_join("device.json"), dev)
	else:
		_write_json(rel.path_join(name + ".json"), {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-06", "result": "COMPLETED",
			"device": dev, "settings": {"measurement": "real_use", "quality": "low"}, "summary": {}, "content_stats": {"cycle": "soak_stage_pass"},
			"soak": {"format": "boko.soak", "mode": "stages", "laps": 0, "stopped": "stage_pass", "checkpoints": [], "stage_pass_file": "soak_stage_pass.jsonl",
				"stage_pass": rows}})
	return rel


func _world_rows(v: Dictionary) -> Dictionary:
	var out := {}
	for p: Variant in (v["rows"] as Array):
		for w: Variant in ((p as Dictionary)["world_rows"] as Array):
			out[String((w as Dictionary)["world"])] = w
	return out


## D-135 ④ PT-02: 기준 = 허브 두 번째 진입(첫 hub_after_stage) — 첫 진입에만 있는 노드(132 → 127)는 어김이 아니다. 그 뒤 늘면 NOT_MET, 줄면 통과 +
## decreased(값). orphan 0. 정확 기준이라 M4 행도 MET · NOT_MET, 마지막 줄은 늘 device=low
func test_pt02_hub_nodes_second_visit_baseline() -> void:
	_stage_pass7("sp_ok", [["adventure_island", 132, [127, 127, 127]], ["robo_factory", 120, [120, 120]]])
	var ok := _judge7("pt02", "sp_ok")
	assert_int(int(ok["exit"])).is_equal(0)
	assert_str(String((ok["v"] as Dictionary)["format"])).is_equal("boko.pt02_verdict")
	assert_array(Array(ok["lines"] as PackedStringArray)).is_equal(["PT02_RESULT: MET device=ref_dev worlds=2 increased=0 decreased=0 id=M4-DEV",
		"PT02_RESULT: NO_DATA device=normal worlds=0 increased=0 decreased=0 id=-",
		"PT02_RESULT: NO_DATA device=low worlds=0 increased=0 decreased=0 id=-"])
	# 게이트 값(Queen 결정) = 자료가 있는 행 가운데 가장 나쁜 값(NO_DATA 뺌) — OVERALL 줄은 마지막 줄(device=low) 바로 앞
	var okp: PackedStringArray = SubprocessRunner.lines_with_prefix(String(ok["text"]), "PT02_")
	assert_str(okp[okp.size() - 2]).is_equal("PT02_OVERALL: MET devices=ref_dev")
	assert_str(okp[okp.size() - 1]).starts_with("PT02_RESULT: NO_DATA device=low")
	assert_str(String(((ok["v"] as Dictionary)["overall"] as Dictionary)["verdict"])).is_equal("MET")
	var w1: Dictionary = _world_rows(ok["v"] as Dictionary)["adventure_island"]
	assert_int(int(w1["hub_first_nodes"])).is_equal(132)
	assert_int(int(w1["baseline_nodes"])).is_equal(127)
	assert_str(String(w1["baseline_stage"])).is_equal("adventure_island.s01")
	assert_bool(FileAccess.file_exists(_root.path_join("sp_ok_pt02/pt02.md"))).is_true()
	for e: Variant in (((ok["v"] as Dictionary)["devices"] as Array)[0] as Dictionary)["evidence"]:
		assert_bool(String(e).begins_with("/")).is_false()                   # 근거 = 입력 폴더 기준 상대 경로
	# 기준 뒤 줄어듦(W1 허브 −1 · −5 — P7-L 4절 관찰 꼴) → 통과 + decreased 표시와 값
	_stage_pass7("sp_dec", [["adventure_island", 132, [127, 126, 122]], ["robo_factory", 120, [120, 120]]])
	var dec := _judge7("pt02", "sp_dec")
	assert_str(String((dec["lines"] as PackedStringArray)[0])).is_equal("PT02_RESULT: MET device=ref_dev worlds=2 increased=0 decreased=1 id=M4-DEV")
	var dw: Dictionary = _world_rows(dec["v"] as Dictionary)["adventure_island"]
	assert_array(dw["flags"] as Array).contains(["decreased"])
	var got_dec: Array = []
	for x: Variant in (dw["decreased"] as Array):
		got_dec.append([String((x as Dictionary)["stage"]), int((x as Dictionary)["nodes"]), int((x as Dictionary)["delta"])])
	assert_array(got_dec).is_equal([["adventure_island.s02", 126, -1], ["adventure_island.s03", 122, -5]])
	assert_str(String(dec["md"])).contains("adventure_island.s03 122 -5")
	# 기준 뒤 늘어남 → NOT_MET(늘어난 월드 수)
	_stage_pass7("sp_inc", [["adventure_island", 132, [127, 127]], ["robo_factory", 120, [120, 121, 120]]])
	var inc := _judge7("pt02", "sp_inc")
	assert_str(String((inc["lines"] as PackedStringArray)[0])).is_equal("PT02_RESULT: NOT_MET device=ref_dev worlds=2 increased=1 decreased=0 id=M4-DEV")
	assert_array((((inc["v"] as Dictionary)["devices"] as Array)[0] as Dictionary)["reason"]).contains(["increased"])
	assert_str(String(inc["text"])).contains("PT02_OVERALL: NOT_MET devices=ref_dev")
	# M4 늘어남(NOT_MET) + RD-LOW 달성 → 게이트 값 = NOT_MET(마지막 줄 device=low는 MET 그대로 — 두 규칙이 따로)
	_stage_pass7("sp_mix", [["adventure_island", 132, [127, 128]]])
	_stage_pass7("sp_mix", [["adventure_island", 132, [127, 127]]], {"cls": "low", "dev": "RD-LOW-01", "os": "Windows 11"})
	var mix := _judge7("pt02", "sp_mix")
	var mixp: PackedStringArray = SubprocessRunner.lines_with_prefix(String(mix["text"]), "PT02_")
	assert_array(Array(mixp)).is_equal(["PT02_RESULT: NOT_MET device=ref_dev worlds=1 increased=1 decreased=0 id=M4-DEV",
		"PT02_RESULT: NO_DATA device=normal worlds=0 increased=0 decreased=0 id=-",
		"PT02_OVERALL: NOT_MET devices=ref_dev,low",
		"PT02_RESULT: MET device=low worlds=1 increased=0 decreased=0 id=RD-LOW-01"])
	assert_array(((mix["v"] as Dictionary)["overall"] as Dictionary)["devices"]).is_equal(["ref_dev", "low"])
	# orphan 1(노드 수는 그대로) → NOT_MET
	_stage_pass7("sp_orph", [["adventure_island", 132, [127, 127]]], {"orphan": ["adventure_island", 1, 1]})
	var orph := _judge7("pt02", "sp_orph")
	assert_str(String((orph["lines"] as PackedStringArray)[0])).starts_with("PT02_RESULT: NOT_MET device=ref_dev worlds=1 increased=0")
	assert_array((((orph["v"] as Dictionary)["devices"] as Array)[0] as Dictionary)["reason"]).contains(["orphans"])
	# 허브 진입이 한 번뿐인 월드(스테이지 뒤 줄 없음) → 기준 없음 = UNDECIDABLE
	_stage_pass7("sp_one", [["adventure_island", 132, []]])
	var one := _judge7("pt02", "sp_one")
	assert_str(String((one["lines"] as PackedStringArray)[0])).starts_with("PT02_RESULT: UNDECIDABLE device=ref_dev")
	assert_array((((one["v"] as Dictionary)["devices"] as Array)[0] as Dictionary)["reason"]).contains(["baseline_missing"])
	# 결과 JSON 없음(크래시 — 줄은 남음) · RD-LOW → 그 폴더도 읽고, 끝나지 않은 패스 = UNDECIDABLE pass_incomplete(마지막 줄 = low)
	_stage_pass7("sp_crash", [["adventure_island", 132, [127, 127]]], {"crash": true, "cls": "low", "dev": "RD-LOW-01", "os": "Windows 11"})
	var cr := _judge7("pt02", "sp_crash")
	assert_str(String(cr["line"])).is_equal("PT02_RESULT: UNDECIDABLE device=low worlds=1 increased=0 decreased=0 id=RD-LOW-01")
	assert_array(((cr["v"] as Dictionary)["devices"] as Array).back()["reason"]).contains(["pass_incomplete"])
	assert_str(String(cr["text"])).contains("PT02_OVERALL: UNDECIDABLE devices=low")
	# 끝나지 않은 패스라도 늘어남은 그대로 NOT_MET(확정 어김)
	_stage_pass7("sp_crash_inc", [["adventure_island", 132, [127, 128]]], {"crash": true, "cls": "low", "dev": "RD-LOW-01", "os": "Windows 11"})
	assert_str(String(_judge7("pt02", "sp_crash_inc")["line"])).starts_with("PT02_RESULT: NOT_MET device=low worlds=1 increased=1")
	# 스테이지 패스는 pt03 · pt04 표에 들어가지 않는다
	assert_str(String(_judge7("pt03", "sp_ok")["line"])).starts_with("PT03_RESULT: NO_DATA device=low scenes=0")


## K 변경 요청 6: SubprocessRunner.remove_tree가 숨은 파일 · 폴더까지 지운다(격리 HOME .config · .local 꼴) · 링크는 따라가지 않고 링크만 지운다
func test_subprocess_runner_remove_tree_removes_hidden_entries() -> void:
	var tree := _root.path_join("rm_tree")
	_write_text("rm_tree/.hidden_file", "x")
	_write_text("rm_tree/.hidden_dir/.inner", "x")
	_write_text("rm_tree/home/.config/godot/x.cfg", "x")
	_write_text("rm_tree/home/.local/share/y.txt", "x")
	_write_text("rm_tree/plain/z.txt", "x")
	_write_text("rm_outside/keep.txt", "keep")
	var da := DirAccess.open(tree)
	assert_int(da.create_link(_root.path_join("rm_outside"), tree.path_join(".link_dir"))).is_equal(OK)
	SubprocessRunner.remove_tree(tree)
	assert_bool(DirAccess.dir_exists_absolute(tree)).is_false()
	assert_bool(FileAccess.file_exists(_root.path_join("rm_outside/keep.txt"))).is_true()   # 링크 너머는 그대로
	# fresh_dir도 숨은 것을 남기지 않는다(같은 도우미를 씀)
	_write_text("rm_fresh/.hidden_dir/.inner", "x")
	var fresh := SubprocessRunner.fresh_dir("test/judge_perf/rm_fresh")
	assert_bool(DirAccess.dir_exists_absolute(fresh)).is_true()
	assert_bool(DirAccess.dir_exists_absolute(fresh.path_join(".hidden_dir"))).is_false()


# ================================================================================================ P7-J2 — 판정 도구 결함 J-1 ~ J-3(D-143 Q-M-6)
## 판별력: 시험마다 고치기 전 도구가 내던 줄(PHASE7_NOTES_J2.md 2절)과 다른 줄을 단정한다.

## J-1: PT-01 입력 = BENCH-05 월드 전환 대본(§8 PT-01 절차 · §2.4 p7 ⑤). 같은 입력 폴더의 다른 벤치(BENCH-02 허브 — 진입 표식 world_enter_request →
## hub_interactive가 있다 · BENCH-08 부팅)와 BENCH-05 P6 부분(settings.p6 — p7 ⑦)은 세지 않고 까닭별 수만 남긴다. bench_id가 없는 옛 결과는 그대로 읽는다
## (위 표식 짝 시험). 고치기 전: BENCH-02 표식 짝이 진입으로 들어가 REFERENCE_ONLY exact=unknown transitions=7 · 끝나지 않은 P6 실행이 진입 실패로 NOT_MET
func test_pt01_counts_only_bench05_transition_runs() -> void:
	for dir: String in ["j1", "j1p6"]:
		_five(dir, 1500.0)
		for i: int in range(2):
			_write_json("%s/b02_%d.json" % [dir, i], {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-02",
				"device": {"device_id": "X", "class": "low"}, "result": "COMPLETED", "settings": {"world": "robo_factory", "p6": ""},
				"marks": [{"name": "world_enter_request", "t_ms": 1000, "args": {"world": "robo_factory", "entry": "first"}},
					{"name": "hub_interactive", "t_ms": 2400 + i, "args": {"world": "robo_factory"}}]})
		_write_json(dir + "/b08.json", {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-08",
			"device": {"device_id": "X", "class": "low"}, "result": "COMPLETED", "settings": {"p6": ""}})
	_write_json("j1p6/p6.json", {"format": "boko.perf_result", "schema_version": 1, "bench_id": "BENCH-05", "device": {"device_id": "X", "class": "low"},
		"result": "ABORTED", "settings": {"p6": "ui"}})
	var got := _judge("j1")
	assert_str(String(got["line"])).is_equal("PT01_RESULT: MET exact=ok budget=ok reps=ok device=low transitions=5")
	var v: Dictionary = got["v"]
	assert_int(int(v["results"])).is_equal(5)
	assert_int(int(v.get("results_read", -1))).is_equal(8)
	assert_int(int((v.get("excluded_runs", {}) as Dictionary).get("BENCH-02", -1))).is_equal(2)
	assert_int(int((v.get("excluded_runs", {}) as Dictionary).get("BENCH-08", -1))).is_equal(1)
	assert_int((v["table"] as Array).size()).is_equal(1)                            # robo_factory 진입 행 없음
	assert_str(FileAccess.get_file_as_string(_root.path_join("j1_out/pt01.md"))).contains("넣지 않은 실행")
	var p6 := _judge("j1p6")
	assert_str(String(p6["line"])).is_equal("PT01_RESULT: MET exact=ok budget=ok reps=ok device=low transitions=5")
	assert_int(int(((p6["v"] as Dictionary).get("excluded_runs", {}) as Dictionary).get("BENCH-05 p6", -1))).is_equal(1)


## J-2: p7 ⑧ 최소 창(1280x720 창 · BENCH-01 · 02 실사용 3 — §2.4 "참고 · 카드 열림만")은 PT-04 입력(§8 머리 표 = p7 ①)이 아니다. 세션 plan.json의
## p7_small_window와 실행 이름 창 태그로 가려 참고 행(판정 "-" · reference_small_window)으로 두고, 반복 수는 그 행의 계획 반복 수(reps.small_window)와
## 대조한다(모자라면 reps_below_plan 표시 — 기기 판정 밖). 고치기 전: ⑧ 행이 판정 행이 되어 3 < 5 → UNDECIDABLE scenes=6 reps=short
func _p7_plan(dir: String, window: String = "fs") -> void:
	_write_json(dir.path_join("plan.json"), {"format": "boko.bench_plan", "schema_version": 1, "plan": "p7", "p7_window": window,
		"p7_small_window": "1280x720", "reps": {"real_use": 5, "headroom": 3, "small_window": 3}})


## ① BENCH-01 ~ 04 실사용 5(BENCH-01 카드 열림 · 닫힘) + ⑧ BENCH-01(열림) · 02 실사용 small회(1280 창)
func _p7_main_and_small(dir: String, win: String, res: String, mode: String, small: int) -> void:
	for b: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep: int in range(1, 6):
			if b == "BENCH-01":
				for c: String in ["open", "closed"]:
					_run7(dir, {"bench": b, "rep": rep, "card": c, "win": win, "res": res, "wmode": mode})
			else:
				_run7(dir, {"bench": b, "rep": rep, "win": win, "res": res, "wmode": mode})
	for b2: String in ["BENCH-01", "BENCH-02"]:
		for rep2: int in range(1, small + 1):
			_run7(dir, {"bench": b2, "rep": rep2, "card": "open" if b2 == "BENCH-01" else "", "win": "1280", "res": "1280x720", "wmode": "windowed"})


## pt04 결과의 1280x720 행 → [[bench, verdict, runs, planned_reps, plan_part, flags]]
func _small_rows(v: Dictionary) -> Array:
	var out: Array = []
	for r: Variant in (v["rows"] as Array):
		var d: Dictionary = r
		if String(d["resolution"]) == "1280x720":
			out.append([String(d["bench"]), String(d["verdict"]), int(d["runs"]), int(d.get("planned_reps", -1)), String(d.get("plan_part", "")),
				Array(d["flags"])])
	return out


func test_pt04_small_window_rows_are_reference_by_plan() -> void:
	_p7_plan("sw")
	_p7_main_and_small("sw", "fs", "1920x1080", "fullscreen", 3)
	var got := _judge7("pt04", "sw")
	assert_str(String(got["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	var dv: Dictionary = ((got["v"] as Dictionary)["devices"] as Array).back()
	assert_int(int(dv.get("small_window_rows", -1))).is_equal(2)
	assert_array(dv["card_missing"] as Array).is_empty()                     # ⑧은 카드 열림만(§2.4) — 닫힘 빠짐으로 세지 않는다
	assert_array(_small_rows(got["v"] as Dictionary)).is_equal([["BENCH-01", "-", 3, 3, "small_window", ["reference_small_window"]],
		["BENCH-02", "-", 3, 3, "small_window", ["reference_small_window"]]])
	assert_str(String(got["md"])).contains("⑧")
	# ⑧ 반복이 계획(3)보다 적음 → 그 행에 reps_below_plan 표시 · 기기 판정(①)은 그대로
	_p7_plan("sw2")
	_p7_main_and_small("sw2", "fs", "1920x1080", "fullscreen", 2)
	var g2 := _judge7("pt04", "sw2")
	assert_str(String(g2["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	assert_array(_small_rows(g2["v"] as Dictionary)[1]).is_equal(["BENCH-02", "-", 2, 3, "small_window", ["reference_small_window", "reps_below_plan"]])
	# ①을 창으로 돈 세션(run_bench.ps1 -Window 1920x1080 — P7-K N-K-5): 창 모드가 아니라 계획의 창 태그로 가르므로 ① = 판정 행 그대로
	_p7_plan("swwin", "1920x1080")
	_p7_main_and_small("swwin", "1920", "1920x1080", "windowed", 3)
	assert_str(String(_judge7("pt04", "swwin")["line"])).is_equal("PT04_RESULT: MET device=low scenes=4 reps=ok id=RD-LOW-01")
	# 대조군: plan.json 없음 → 가를 근거가 없어 예전대로(⑧ 행 = 판정 행)
	_p7_main_and_small("swnp", "fs", "1920x1080", "fullscreen", 3)
	assert_str(String(_judge7("pt04", "swnp")["line"])).is_equal("PT04_RESULT: UNDECIDABLE device=low scenes=6 reps=short id=RD-LOW-01")


## J-3: PT-06 ② 스윕은 같은 품질끼리만 — §2.4 p7 ② "0.75 점 = ① 여유 실행(low 기본 배율)" → low. ③ medium 여유(medium 기본 배율 1.0)를 1.0 점에
## 섞으면 p50 · 감소율이 바뀐다. 고치기 전: 1.0 점 실행 6 · p50 30(20 · 40 섞임) · 감소 0.5 = 60 %
func test_pt06_sweep_compares_same_quality_only() -> void:
	for b: String in ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04"]:
		for rep: int in range(1, 6):
			_run7("sq", {"bench": b, "rep": rep})
		for rep2: int in range(1, 4):
			_run7("sq", {"bench": b, "rep": rep2, "meas": "headroom"})
	for b2: String in ["BENCH-01", "BENCH-02"]:
		for rep3: int in range(1, 4):
			for sc: float in [1.0, 0.5]:
				_run7("sq", {"bench": b2, "rep": rep3, "meas": "headroom", "render_scale": sc, "p50": 20.0 if sc == 1.0 else 12.0})
			_run7("sq", {"bench": b2, "rep": rep3, "meas": "headroom", "quality": "medium", "render_scale": 1.0, "p50": 40.0})
	var got := _judge7("pt06", "sq")
	assert_str(String(got["line"])).is_equal("PT06_RESULT: COMPLETE device=low scenes=4 over=0 id=RD-LOW-01")
	for s: Variant in ((got["v"] as Dictionary)["sweeps"] as Array):
		var sw: Dictionary = s
		assert_int(int((sw["runs"] as Dictionary)["1.0"])).is_equal(3)
		assert_float(float((sw["frame_ms_p50"] as Dictionary)["1.0"])).is_equal(20.0)
		assert_float(float((sw["reduction_pct"] as Dictionary)["0.5"])).is_equal(40.0)
		assert_str(String(sw.get("quality", ""))).is_equal("low")
		assert_int(int(sw.get("other_quality_runs", -1))).is_equal(3)
	# medium 여유 행은 표에 따로 남는다(품질이 다른 설정 — 지우지 않음)
	var medium: int = 0
	for r: Variant in ((got["v"] as Dictionary)["rows"] as Array):
		if String((r as Dictionary)["quality"]) == "medium":
			medium += int((r as Dictionary)["runs"])
	assert_int(medium).is_equal(6)
