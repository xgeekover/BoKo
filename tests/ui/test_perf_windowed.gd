extends GdUnitTestSuite
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창으로 돌린다) — 성능 계측의 실물 경로(계획 표 밖 회귀 시험,
## ID 없음 — Phase 2 수정 라운드 B-06). headless에서는 렌더 모니터·뷰포트 렌더 시간이 0이라 가를 수 없는 것을 실제 창에서 본다:
## ① 실제 계측 어댑터 GodotPerfSource가 실제 렌더 CPU 시간(> 0)과 엔진의 GPU 타이머 값을 **그대로** 읽는다(GPU 자리에서 CPU를 읽으면 실패 —
##    검토 변이 M3) ② 벤치 실행기가 게이트 CI 안에서 한 번 실제 창으로 돈다: BENCH-00 빈 장면 + BENCH-02 허브 실제 장면(조립된 시험 허브)을
##    하위 프로세스(에디터 바이너리 + 씬 경로 — 참고값, §2.2)로 짧게 — COMPLETED · 렌더 값이 실제 값 · gpu_timer_supported가 GPU 값과 맞음 ·
##    플레이어 계측 구간 > 0(N-D11과 같은 회귀) · ERROR 줄 0. 수치 판정이 아니다(측정은 docs/release/perf/).
## **실물만**(대역 없음): 실제 창·GodotPerfSource·PerfSampler·bench_runner.tscn·bench_hub.tscn.

const RUNNER := "res://tests/performance/bench/bench_runner.tscn"
const HUB := "res://tests/performance/bench/bench_hub.tscn"
const OUT_REL := "test/perf_windowed"

var _out := ""
## (P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) 창 그리기 지킴이(tests/support/window_draw_guard.gd): 시험마다 창을 되살린 뒤 몇 프레임 안에
## window_can_draw()가 거짓이면 준비를 건너뛰고 시험 몸통 첫 줄에서 "창 실행 대기"로 바로 실패한다(GdUnit 300 s 한도까지 기다리지 않는다).
var _draw: String = ""


func before_test() -> void:
	_draw = await WindowDrawGuard.restore(get_tree())
	_out = SubprocessRunner.fresh_dir(OUT_REL)


func after_test() -> void:
	SubprocessRunner.remove_tree(_out)


## 그릴 것(카메라 + 상자)을 붙이고 창을 보이게 해 몇 프레임 그린다. → 실제로 그린 프레임 수
## GdUnit 명령줄 실행기는 창을 최소화해 둔다(GdUnitCmdTool — 최소화된 창은 그리지 않는다: Engine.get_frames_drawn()이 늘지 않음, 실측).
## 장면 실행기의 move_window_to_foreground와 같게 창을 보이게 한다 — 끝나면 부르는 쪽이 다시 최소화한다.
func _show_and_draw_a_box() -> int:
	var world: Node3D = auto_free(Node3D.new())
	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 0.0, 4.0)
	world.add_child(cam)
	var box := MeshInstance3D.new()
	box.mesh = BoxMesh.new()
	world.add_child(box)
	add_child(world)
	cam.make_current()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_move_to_foreground()
	var drawn0 := Engine.get_frames_drawn()
	for i: int in range(120):
		await get_tree().process_frame
		if Engine.get_frames_drawn() - drawn0 >= 5:
			break
	return Engine.get_frames_drawn() - drawn0


## 이 기기·렌더러에서 엔진 GPU 타이머가 값을 주는가(루트 뷰포트 20프레임 — 엔진 함수를 직접 읽는다)
func _engine_gpu_timer_gives_values() -> bool:
	var rid := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	var seen := false
	for i: int in range(20):
		await get_tree().process_frame
		seen = seen or RenderingServer.viewport_get_measured_render_time_gpu(rid) > 0.0
	RenderingServer.viewport_set_measure_render_time(rid, false)
	return seen


func test_godot_perf_source_reads_real_render_times_in_a_window() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("W1 must run with a real window").is_true()
	assert_int(await _show_and_draw_a_box()).override_failure_message("the W1 window did not draw").is_greater_equal(5)
	var src := GodotPerfSource.new()
	var rid := get_viewport().get_viewport_rid()
	src.set_measure_render_time(rid, true)
	var cpu_seen := 0.0
	for i: int in range(20):
		await get_tree().process_frame
		# 같은 순간(이 블록 안 — 기다림 없음)에 어댑터 값과 엔진 값을 읽어 비교한다
		var cpu := src.viewport_render_cpu_ms(rid)
		var gpu := src.viewport_render_gpu_ms(rid)
		var cpu_engine := RenderingServer.viewport_get_measured_render_time_cpu(rid)
		var gpu_engine := RenderingServer.viewport_get_measured_render_time_gpu(rid)
		assert_float(cpu).is_equal(cpu_engine)
		assert_float(gpu).override_failure_message("frame %d: adapter GPU %.4f ms but engine GPU timer %.4f ms (CPU %.4f ms)" % [i, gpu,
				gpu_engine, cpu]).is_equal(gpu_engine)
		cpu_seen = maxf(cpu_seen, cpu)
	src.set_measure_render_time(rid, false)
	assert_float(cpu_seen).override_failure_message("render CPU time stayed 0 in a real window").is_greater(0.0)
	assert_int(src.draw_calls()).is_equal(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	assert_int(src.draw_calls()).is_greater(0)                                       # 상자를 실제로 그렸다
	assert_int(src.video_mem_bytes()).is_greater(0)                                  # 실제 렌더러(headless = 0)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)


func test_bench_runner_runs_in_a_real_window() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	# 기대 GPU 타이머 지원 여부 = 이 프로세스에서 엔진 GPU 타이머를 직접 읽은 결과(같은 기기·렌더러 — 하위 프로세스도 같아야 한다)
	assert_int(await _show_and_draw_a_box()).override_failure_message("the W1 window did not draw").is_greater_equal(5)
	var gpu_timer_here: bool = await _engine_gpu_timer_gives_values()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	for bench: Array in [["BENCH-00", ""], ["BENCH-02", HUB]]:
		var run_id := "w1_" + String(bench[0]).to_lower().replace("-", "_")
		var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--windowed", "--resolution", "1280x720", "--path",
				SubprocessRunner.repo_root(), RUNNER, "--", "--bench=" + String(bench[0]), "--warmup=0.5", "--window=1.5", "--quality=low",
				"--bench-out=" + _out, "--run-id=" + run_id, "--device-id=CI-W1"])
		if not String(bench[1]).is_empty():
			argv.append("--scene=" + String(bench[1]))
		var r := SubprocessRunner.run(argv, 120)
		var text := String(r["output"])
		assert_int(int(r["exit"])).override_failure_message(text).is_equal(0)
		assert_str(text).contains("BOKO_BENCH RESULT: COMPLETED bench=%s rep=1 file=%s.json written=true" % [String(bench[0]), run_id])
		assert_str(text).not_contains("SCRIPT ERROR")
		assert_str(text).not_contains("ERROR:")
		var parser := JSON.new()
		assert_int(parser.parse(FileAccess.get_file_as_string(_out.path_join(run_id + ".json")))).is_equal(OK)
		var res: Dictionary = parser.data
		assert_str(String((res["settings"] as Dictionary)["display_server"])).is_not_equal("headless")
		assert_int(int(res["frames"])).is_greater(0)
		var fc: Dictionary = res["frame_cpu_gpu"]
		var cpu_r: Array = fc["cpu_render_ms"]
		var gpu_r: Array = fc["gpu_render_ms"]
		assert_float(float(cpu_r.max())).override_failure_message("cpu_render_ms all 0 in a window").is_greater(0.0)
		# GPU 타이머: 값이 하나라도 있으면 지원, 모두 0이면 미지원(§1.2) · 지원 여부가 이 기기 엔진 GPU 타이머와 같다(GPU 자리에서 CPU를
		# 읽으면 미지원 기기에서 "지원"이 된다 — 검토 변이 M3) · GPU 칸이 CPU 칸의 복사본이 아니다
		assert_bool(bool(res["gpu_timer_supported"])).is_equal(float(gpu_r.max()) > 0.0)
		assert_bool(bool(res["gpu_timer_supported"])).override_failure_message("%s: gpu_timer_supported=%s but the engine GPU timer here %s" % [
				String(bench[0]), str(res["gpu_timer_supported"]), "gives values" if gpu_timer_here else "is all 0"]).is_equal(gpu_timer_here)
		assert_bool(gpu_r == cpu_r).override_failure_message("gpu_render_ms is a copy of cpu_render_ms").is_false()
		# 빌드 출처: 에디터 바이너리 옆에는 build_info.json이 없고 인수도 안 줬다 → 모름(깨끗하다고 적지 않는다 — B-08)
		var build: Dictionary = res["build"]
		assert_str(String(build["source"])).is_equal("none")
		assert_that(build["git_dirty"]).is_null()
		if not String(bench[1]).is_empty():
			assert_float(float((res["summary"] as Dictionary)["draw_calls_med"])).is_greater(0.0)   # 허브를 실제로 그렸다(빈 장면은 0일 수 있다)
			assert_float(float((fc["player_ms"] as Array).max())).override_failure_message("player_ms not instrumented").is_greater(0.0)
			assert_str(String((res["settings"] as Dictionary)["content"])).is_equal("scene:" + HUB)

