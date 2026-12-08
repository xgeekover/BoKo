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
