extends GdUnitTestSuite
## 벤치 실행기 연기 시험(headless — 렌더 모니터는 0이라 **성능 수치 확인이 아니다**, BRIEF §8 B5). 계획 표 밖(ID 없음).
## BENCH-00·01·02를 하위 프로세스(에디터 바이너리 + 씬 경로)로 아주 짧게 돌려 `boko.perf_result` 파일이 생기고 COMPLETED인지,
## 인수 오류가 REFUSED로 끝나는지 본다. 실물만(대역 없음). 이 폴더는 C6 기본 묶음 밖이다(TEST_PLAN §4.1 — 성능 suite는 따로):
##   tools/ci/run_tests.sh --report-dir res://build/scratch/<이름> --add res://tests/performance
## (벤치 빌드에도 tests/performance/*로 들어가지만 아무도 로드하지 않는다 — GdUnit4 애드온은 벤치 빌드에 없다.)

const RUNNER := "res://tests/performance/bench/bench_runner.tscn"
const OUT_REL := "test/bench_smoke"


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
