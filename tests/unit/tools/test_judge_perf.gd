extends GdUnitTestSuite
## 성능 판정 스크립트 `tools/performance/judge_perf.py pt01`(PERFORMANCE_PLAN T-5 · §8 PT-01 첫 판정 — P4, 게이트 아님) — 계획 표 밖 회귀 시험(ID 없음).
## **실물**: 도구를 하위 프로세스(`python3 -I`)로. 입력 = 이 시험이 만든 BENCH-05 결과 견본(`boko.perf_result` — 숫자는 손으로 정한 값, 대역 없음).
## 판별력: 고장마다 판정이 바뀌는지 — 이전 월드 경로 캐시 잔존 · Core 재로드 · 진입 실패(ABORTED · 표식 짝 없음) → NOT_MET, RD-LOW 예산 초과 →
## NOT_MET, 기준 기기 아님(M4) → REFERENCE_ONLY, 반복 4 < 5 → reps=short, 표식 짝만(정확 검사 기록 없음) → 달성이라 하지 않음, 결과 없음 → NO_DATA.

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
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("pt01.json")))
	return {"exit": int(r["exit"]), "line": last[0] if not last.is_empty() else text, "v": parsed if parsed is Dictionary else {}}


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
