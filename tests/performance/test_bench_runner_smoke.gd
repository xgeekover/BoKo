extends GdUnitTestSuite
## 벤치 실행기 연기 시험(headless — 렌더 모니터는 0이라 **성능 수치 확인이 아니다**, BRIEF §8 B5). 계획 표 밖(ID 없음).
## BENCH-00·01·02를 하위 프로세스(에디터 바이너리 + 씬 경로)로 아주 짧게 돌려 `boko.perf_result` 파일이 생기고 COMPLETED인지,
## 인수 오류가 REFUSED로 끝나는지 본다. 실물만(대역 없음). 이 폴더는 C6 기본 묶음 밖이다(TEST_PLAN §4.1 — 성능 suite는 따로):
##   tools/ci/run_tests.sh --report-dir res://build/scratch/<이름> --add res://tests/performance
## (벤치 빌드에도 tests/performance/*로 들어가지만 아무도 로드하지 않는다 — GdUnit4 애드온은 벤치 빌드에 없다.)

const RUNNER := "res://tests/performance/bench/bench_runner.tscn"
const OUT_REL := "test/bench_smoke"
const PUZZLE_SCENE := "res://tests/performance/bench/bench_puzzle.tscn"
const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")


func _run(args: Array[String]) -> Dictionary:
	var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), RUNNER, "--"])
	argv.append_array(PackedStringArray(args))
	return SubprocessRunner.run(argv, 90)


func test_bench_runner_writes_perf_result_for_each_bench() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL)
	for bench: String in ["BENCH-00", "BENCH-01", "BENCH-02"]:
		var run_id := "smoke_" + bench
		var r := _run(["--bench=" + bench, "--warmup=0.2", "--window=0.5", "--quality=medium", "--bench-out=" + out_dir,
				"--run-id=" + run_id, "--device-id=CI", "--build-commit=test"])
		var text := String(r["output"])
		assert_int(int(r["exit"])).override_failure_message(text).is_equal(0)
		assert_str(text).contains("BOKO_BENCH RESULT: COMPLETED bench=%s rep=1 file=%s.json written=true" % [bench, run_id])
		assert_str(text).contains("BOKO_MARK bench_measure_start")
		assert_str(text).not_contains("SCRIPT ERROR")
		assert_str(text).not_contains("ERROR:")          # 예상 밖 엔진·BokoLog ERROR 줄도 실패(DT-12 — 하위 프로세스는 출력으로 본다)
		var parser := JSON.new()
		assert_int(parser.parse(FileAccess.get_file_as_string(out_dir.path_join(run_id + ".json")))).is_equal(OK)
		var res: Dictionary = parser.data
		assert_str(String(res["format"])).is_equal("boko.perf_result")
		assert_str(String(res["result"])).is_equal("COMPLETED")
		assert_str(String(res["bench_id"])).is_equal(bench)
		assert_int(int(res["frames"])).is_greater(0)
		assert_str(String((res["build"] as Dictionary)["git_commit"])).is_equal("test")
		assert_str(String((res["device"] as Dictionary)["device_id"])).is_equal("CI")
		var settings: Dictionary = res["settings"]
		assert_str(String(settings["quality"])).is_equal("medium")
		assert_str(String(settings["content"])).is_equal("empty" if bench == "BENCH-00" else "standin")
		assert_str(String(settings["display_server"])).is_equal("headless")
		var vps: Array = (res["frame_cpu_gpu"] as Dictionary)["measured_viewports"]
		assert_array(vps).is_equal(["root", "puzzle_board"] if bench == "BENCH-01" else ["root"])
		assert_bool(bool(res["gpu_timer_supported"])).is_false()   # headless = 0 — "미지원"으로 적는다
		assert_str(str((res["summary"] as Dictionary)["gpu_render_ms"])).is_equal("미지원")
	SubprocessRunner.remove_tree(out_dir)


func test_bench_runner_refuses_unknown_bench() -> void:
	var r := _run(["--bench=BENCH-99"])
	assert_int(int(r["exit"])).is_equal(2)
	assert_str(String(r["output"])).contains("BOKO_BENCH RESULT: REFUSED bench=BENCH-99 reason=unknown_bench")
	assert_str(String(r["output"])).not_contains("SCRIPT ERROR")
	assert_str(String(r["output"])).not_contains("ERROR:")


## P2-D: BENCH-02 실제 장면 = 조립된 시험 허브(bench_hub.tscn — 보코·NPC 절차 리그·소품·카메라, 대본으로 달리며 점프). 품질 low 적용 기록에
## 소품(boko_prop)·발밑 그림자(리그 3개) 수가 들어가는지, 대본 오류 없이 COMPLETED인지 본다(headless — 수치 확인 아님).
func test_bench_02_runs_the_assembled_hub_scene() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_hub")
	var scene := "res://tests/performance/bench/bench_hub.tscn"
	var r := _run(["--bench=BENCH-02", "--scene=" + scene, "--warmup=0.5", "--window=1.0", "--quality=low", "--bench-out=" + out_dir,
			"--run-id=smoke_hub", "--device-id=CI", "--build-commit=test"])
	var text := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(text).is_equal(0)
	assert_str(text).contains("BOKO_BENCH RESULT: COMPLETED bench=BENCH-02 rep=1 file=smoke_hub.json written=true")
	assert_str(text).not_contains("SCRIPT ERROR")
	assert_str(text).not_contains("ERROR:")
	var parser := JSON.new()
	assert_int(parser.parse(FileAccess.get_file_as_string(out_dir.path_join("smoke_hub.json")))).is_equal(OK)
	var res: Dictionary = parser.data
	var settings: Dictionary = res["settings"]
	assert_str(String(settings["content"])).is_equal("scene:" + scene)
	var applied: Dictionary = settings["quality_applied"]
	assert_str(String(applied["quality"])).is_equal("low")
	assert_int(int(applied["props"])).is_greater(0)
	assert_int(int(applied["blob_shadows"])).is_greater_equal(3)
	assert_int(int(applied["shadow_lights"])).is_equal(0)
	var player_ms: Array = (res["frame_cpu_gpu"] as Dictionary)["player_ms"]   # 플레이어 물리 처리 계측 구간(§1.2 cpu_script_ms)
	assert_float(float(player_ms.max())).is_greater(0.0)
	SubprocessRunner.remove_tree(out_dir)


## P3-M: BENCH-01 실제 퍼즐 장면(bench_puzzle.tscn — 제품 셸 + 퍼즐 화면 + PuzzleStage + 견본 모듈 perf_worst)과 BENCH-09 방식 B(비교용 Mock).
## 셸 부팅·퍼즐 조립이 끝난 뒤에 측정이 시작되고(bench_is_ready), 실행 중이면 vm_sim·editor 계측 구간에 값이 있고, 결과에 content_stats
## (방식·구간·300노드·프레임당 VM 단계)가 들어가는지 본다(headless — 렌더 수치 확인 아님, 오류 줄 0).
func test_puzzle_scene_runs_layout_a_and_b() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_puzzle")
	var cases: Array[Array] = [["BENCH-01", "A", "run"], ["BENCH-09", "B", "edit"]]
	for c: Array in cases:
		var bench := String(c[0])
		var run_id := "smoke_puzzle_%s_%s" % [c[1], c[2]]
		var args: Array[String] = ["--bench=" + bench, "--warmup=0.3", "--window=1.5", "--quality=low", "--bench-out=" + out_dir,
				"--run-id=" + run_id, "--device-id=CI", "--build-commit=test", "--layout=" + String(c[1]), "--puzzle-mode=" + String(c[2])]
		if bench == "BENCH-01":
			args.append("--scene=" + PUZZLE_SCENE)
		var r := _run(args)
		var text := String(r["output"])
		assert_int(int(r["exit"])).override_failure_message(text).is_equal(0)
		assert_str(text).contains("BOKO_BENCH RESULT: COMPLETED bench=%s rep=1 file=%s.json written=true" % [bench, run_id])
		assert_str(text).not_contains("SCRIPT ERROR")
		assert_str(text).not_contains("ERROR:")
		var parser := JSON.new()
		assert_int(parser.parse(FileAccess.get_file_as_string(out_dir.path_join(run_id + ".json")))).is_equal(OK)
		var res: Dictionary = parser.data
		var settings: Dictionary = res["settings"]
		assert_str(String(settings["content"])).is_equal("scene:" + PUZZLE_SCENE)
		assert_str(String(settings["puzzle_layout"])).is_equal(String(c[1]))
		assert_str(String(settings["puzzle_mode"])).is_equal(String(c[2]))
		var cs: Dictionary = res["content_stats"]
		assert_str(String(cs["failed"])).is_empty()
		assert_int(int(cs["program_nodes"])).is_equal(300)
		assert_str(String(cs["stage_id"])).is_equal("perf_worst.s01")
		var fc: Dictionary = res["frame_cpu_gpu"]
		if String(c[1]) == "A":
			assert_array(fc["measured_viewports"] as Array).is_equal(["root", "puzzle_board"])
			assert_float(float((fc["vm_sim_ms"] as Array).max())).is_greater(0.0)          # 실행 중 — tick 계측 구간(제품 PuzzleStage가 잼 — CR-M1)
			assert_int(int((cs["vm_steps_per_frame"] as Dictionary)["max"])).is_greater(0)
			assert_float(float((fc["editor_ms"] as Array).max())).is_greater(0.0)          # 화면 반영 계측 구간(제품 화면이 잼 — CR-M1)
		else:
			assert_array(fc["measured_viewports"] as Array).is_equal(["root"])              # B: 3D는 루트 뷰포트(SubViewport 3D 끔)
			assert_int(int((cs["vm_steps_per_frame"] as Dictionary)["max"])).is_equal(0)  # 편집만 — VM 단계 없음
			assert_str(String(cs["layout_kind"])).contains("Mock")
		# P3-K 6b(CR-J1): 벤치가 제품 _process를 끄지 않는다 — 화면 표시 시계(강조 최소 표시 시간)가 흐른다
		assert_bool(bool(cs["product_process"])).is_true()
		assert_float(float(cs["display_clock_ms"])).is_greater(0.0)
		assert_float(float(cs["frame_time_cap_ms"])).is_equal(ExecutionLimits.FRAME_TIME_CAP_DEFAULT_MS)   # 제품 한도(C6-4 2.0 — 퍼즐은 끄지 않음)
	SubprocessRunner.remove_tree(out_dir)


## P4-I2: BENCH-05 W1 축약(bench_transition.tscn — 제품 셸 + 실제 W1 모듈 res://modules: 월드맵 → 허브 → 퍼즐(기준 해답 3배속) → 허브).
## 결과 `transitions[]`(§7.2 — judge_perf.py pt01 계약 N-D08)에 세 전환(world_enter_ms first · stage_enter_ms first · stage_exit_ms return)이 ok로
## 들어가고, 정확 검사 칸(stale_cached·core_reloads)·전후 검사점·전환 표식이 marks 앞에 있는지 본다(headless — 시간 값은 확인하지 않음, 오류 줄 0)
func test_bench_05_w1_short_cycle_writes_transitions() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_transition")
	var r := _run(["--bench=BENCH-05", "--warmup=0.2", "--window=0.5", "--quality=low", "--bench-out=" + out_dir, "--run-id=smoke_w1",
			"--device-id=CI", "--build-commit=test"])
	var text := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(text).is_equal(0)
	assert_str(text).contains("BOKO_BENCH RESULT: COMPLETED bench=BENCH-05 rep=1 file=smoke_w1.json written=true")
	assert_str(text).contains("BOKO_MARK hub_interactive")
	assert_str(text).not_contains("SCRIPT ERROR")
	assert_str(text).not_contains("ERROR:")
	var parser := JSON.new()
	assert_int(parser.parse(FileAccess.get_file_as_string(out_dir.path_join("smoke_w1.json")))).is_equal(OK)
	var res: Dictionary = parser.data
	assert_str(String((res["settings"] as Dictionary)["content"])).is_equal("scene:res://tests/performance/bench/bench_transition.tscn")
	var cs: Dictionary = res["content_stats"]
	assert_str(String(cs["failed"])).is_empty()
	assert_bool(bool(cs["reached_result"])).is_true()                  # 기준 해답 → 보상(RESULT)까지 갔다
	var got: Array = []
	for t: Variant in (res["transitions"] as Array):
		var d: Dictionary = t
		got.append([String(d["kind"]), String(d["metric"]), String(d["entry"]), bool(d["ok"])])
		assert_str(String(d["world"])).is_equal("adventure_island")
		assert_float(float(d["ms"])).is_greater(0.0)
		assert_int(int(d["core_reloads"])).is_equal(0)
		assert_array(d["stale_cached"] as Array).is_empty()
		assert_bool(d["slow_frames_uncovered"] != null).override_failure_message("transition cover not found").is_true()   # 덮개 안/밖 끊김을 셀 수 있다
		assert_bool(d.has("slow_frames")).is_true()
		for side: String in ["before", "after"]:
			var cp: Dictionary = d[side]
			assert_int(int(cp["resource_count"])).is_greater(0)
			assert_float(float(cp["static_mib"])).is_greater(0.0)
	assert_array(got).is_equal([["world_enter", "world_enter_ms", "first", true], ["stage_enter", "stage_enter_ms", "first", true],
			["world_enter", "stage_exit_ms", "return", true]])
	var names: Array = []
	for m: Variant in (res["marks"] as Array):
		names.append(String((m as Dictionary)["name"]))
	assert_array(names.slice(0, 6)).is_equal(["world_enter_request", "hub_interactive", "stage_enter_request", "puzzle_interactive",
			"stage_exit_request", "hub_interactive"])
	assert_bool(names.has("bench_measure_start")).is_true()
	SubprocessRunner.remove_tree(out_dir)


## P5-M: BENCH-05 P5 한 바퀴(bench_worlds.tscn — 제품 셸 + 모듈 묶음 rehearsal, 대상 월드 = 리허설 견본 sky_garden: 첫 진입 → 가장 큰 보드 → 허브 →
## 가장 작은 보드 → 다음 스테이지 → 허브 → 월드맵 → adventure_island 교차 → 월드맵 → sky_garden 교차). 모든 전환이 ok이고 정확 검사 칸
## (core_reloads 0 · 교차 진입의 앞 월드 경로 has_cached 거짓)이 있는지, 그리고 p5_tables.py(실물 — python3 -I)가 이 결과를 리허설 묶음으로 따로
## 판정하는지(PT01_RESULT[rehearsal_headless] exact=ok) 본다(headless — 시간 값은 확인하지 않음, 오류 줄 0)
func test_bench_05_p5_rehearsal_cycle_and_tables() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_p5_worlds")
	var r := _run(["--bench=BENCH-05", "--world=sky_garden", "--modules=rehearsal", "--warmup=0.2", "--window=0.5", "--quality=low",
			"--bench-out=" + out_dir, "--run-id=smoke_sky", "--device-id=CI", "--build-commit=test"])
	var text := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(text).is_equal(0)
	assert_str(text).contains("BOKO_BENCH RESULT: COMPLETED bench=BENCH-05 rep=1 file=smoke_sky.json written=true")
	assert_str(text).not_contains("SCRIPT ERROR")
	assert_str(text).not_contains("ERROR:")
	var parser := JSON.new()
	assert_int(parser.parse(FileAccess.get_file_as_string(out_dir.path_join("smoke_sky.json")))).is_equal(OK)
	var res: Dictionary = parser.data
	assert_str(String((res["settings"] as Dictionary)["content"])).is_equal("scene:res://tests/performance/bench/bench_worlds.tscn")
	var cs: Dictionary = res["content_stats"]
	assert_str(String(cs["failed"])).is_empty()
	assert_bool(bool(cs["all_ok"])).is_true()
	assert_int(int(cs["registered"])).is_equal(5)
	assert_str(String((cs["pick"] as Dictionary)["big"])).is_equal("sky_garden.s02")
	assert_str(String((cs["pick"] as Dictionary)["small"])).is_equal("sky_garden.s01")
	var got: Array = []
	for t: Variant in (res["transitions"] as Array):
		var d: Dictionary = t
		got.append([String(d["metric"]), String(d["world"]), String(d["entry"])])
		assert_bool(bool(d["ok"])).override_failure_message(str(d.get("note", ""))).is_true()
		assert_int(int(d["core_reloads"])).is_equal(0)
		assert_array(d["stale_cached"] as Array).is_empty()
		if String(d["entry"]) == "cross":
			assert_int(int(d["stale_checked"])).is_greater(0)                  # 앞 월드 경로를 실제로 봤다
	assert_array(got).is_equal([["world_enter_ms", "sky_garden", "first"], ["stage_enter_ms", "sky_garden", "first"],
			["stage_exit_ms", "sky_garden", "return"], ["stage_enter_ms", "sky_garden", "hub"], ["stage_enter_ms", "sky_garden", "next"],
			["stage_exit_ms", "sky_garden", "return"], ["map_enter_ms", "sky_garden", "from_hub"], ["world_enter_ms", "adventure_island", "cross"],
			["map_enter_ms", "adventure_island", "from_hub"], ["world_enter_ms", "sky_garden", "cross"]])
	var tables_out := out_dir.path_join("tables")
	var py := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join("tools/performance/p5_tables.py"),
			out_dir, "--out", tables_out]), 60)
	var ptext := String(py["output"])
	assert_int(int(py["exit"])).override_failure_message(ptext).is_equal(0)
	assert_str(ptext).contains("PT01_RESULT[rehearsal_headless]: REFERENCE_ONLY exact=ok")
	assert_str(ptext).not_contains("PT01_RESULT[real_")
	assert_bool(FileAccess.file_exists(tables_out.path_join("p5_tables.md"))).is_true()
	SubprocessRunner.remove_tree(out_dir)


## P5-M: BENCH-08(bench_boot.tscn — 제품 조립 새 ModuleService의 discover_all 냉·온 + 셸 부팅)과 BENCH-03(bench_worldmap.tscn — 섬 8개 월드맵).
## discover 결과에 등록 = res://modules 모듈 수(real — 지금 4), 월드맵에 섬 = 그 수 + 견본 4·쪽 2개 이상·썸네일을 벤치가 모두 로드했는지 본다
## (headless — 수치 확인 아님, 오류 줄 0). 수는 폴더를 읽어 정한다 — G-3 플러그 리허설(modules/에 sky_garden)에서도 같은 결과(PR1 · P5-M N-5M-11)
func test_bench_08_discover_and_bench_03_world_map() -> void:
	var n_real: int = BenchP5.list_modules(BenchP5.module_roots("real")).size()
	var n_map: int = BenchP5.list_modules(BenchP5.module_roots("map")).size()
	assert_int(n_real).is_greater_equal(4)
	assert_int(n_map).is_equal(n_real + 4)
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_p5_boot_map")
	var r := _run(["--bench=BENCH-08", "--modules=real", "--warmup=0.2", "--window=0.5", "--quality=low", "--bench-out=" + out_dir,
			"--run-id=smoke_boot", "--device-id=CI", "--build-commit=test"])
	var text := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(text).is_equal(0)
	assert_str(text).not_contains("SCRIPT ERROR")
	assert_str(text).not_contains("ERROR:")
	var parser := JSON.new()
	assert_int(parser.parse(FileAccess.get_file_as_string(out_dir.path_join("smoke_boot.json")))).is_equal(OK)
	var cs: Dictionary = (parser.data as Dictionary)["content_stats"]
	assert_str(String(cs["failed"])).is_empty()
	for k: String in ["discover_cold", "discover_warm"]:
		var dc: Dictionary = cs[k]
		assert_int(int(dc["registered"])).is_equal(n_real)
		assert_float(float(dc["ms"])).is_greater(0.0)
	assert_float(float(cs["boot_ms"])).is_greater(0.0)
	assert_str(String(cs["boot_outcome"])).is_equal("started")
	var m := _run(["--bench=BENCH-03", "--warmup=0.2", "--window=2.5", "--quality=low", "--bench-out=" + out_dir, "--run-id=smoke_map",
			"--device-id=CI", "--build-commit=test"])
	var mtext := String(m["output"])
	assert_int(int(m["exit"])).override_failure_message(mtext).is_equal(0)
	assert_str(mtext).not_contains("SCRIPT ERROR")
	assert_str(mtext).not_contains("ERROR:")
	assert_int(parser.parse(FileAccess.get_file_as_string(out_dir.path_join("smoke_map.json")))).is_equal(OK)
	var ms: Dictionary = (parser.data as Dictionary)["content_stats"]
	assert_str(String(ms["failed"])).is_empty()
	assert_int(int(ms["islands"])).is_equal(n_map)
	assert_int(int(ms["entries"])).is_equal(n_map)
	assert_int(int(ms["pages"])).is_greater_equal(2)
	assert_int(int(ms["thumbnails_loaded_by_bench"])).is_equal(n_map)
	assert_int(int(ms["selects"])).is_greater(0)
	SubprocessRunner.remove_tree(out_dir)
