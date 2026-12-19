extends GdUnitTestSuite
## 벤치 실행기 P7 연기 시험(headless — **성능 수치 확인이 아니다**). 계획 표 밖(ID 없음 — P7-K). PERFORMANCE_PLAN v0.6.0 §7.1 · §7.2:
## BENCH-04 메인 메뉴(bench_menu.tscn — 제품 셸, 업적 정산 뒤 토스트 0) · BENCH-02 실제 월드 허브(bench_hub.gd 월드 모드 — 정해진 길을 돌며
## 바람방울을 줍지 않음 · 막힘 0) · 다시 그리기 계수기(`--redraw-counters` — 진단 칸 `redraw_counters`, 주지 않으면 칸 없음) · 3D 배율 덮어쓰기.
## 실물만(대역 없음) — 하위 프로세스(에디터 바이너리 + 실행기 장면). 이 폴더는 C6 기본 묶음 밖이다(TEST_PLAN §4.1 — 성능 suite는 따로):
##   tools/ci/run_tests.sh --report-dir res://build/scratch/<이름> --add res://tests/performance/test_bench_runner_p7.gd

const RUNNER := "res://tests/performance/bench/bench_runner.tscn"
const OUT_REL := "test/bench_p7"
const PUZZLE_SCENE := "res://tests/performance/bench/bench_puzzle.tscn"
const MENU_SCENE := "res://tests/performance/bench/bench_menu.tscn"


func _run(args: Array[String], timeout_s: int = 120) -> Dictionary:
	var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), RUNNER, "--"])
	argv.append_array(PackedStringArray(args))
	return SubprocessRunner.run(argv, timeout_s)


func _with(base: Array[String], more: Array[String]) -> Array[String]:
	var a: Array[String] = base.duplicate()
	a.append_array(more)
	return a


func _result(r: Dictionary, out_dir: String, run_id: String, bench: String) -> Dictionary:
	var text := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(text).is_equal(0)
	assert_str(text).contains("BOKO_BENCH RESULT: COMPLETED bench=%s rep=1 file=%s.json written=true" % [bench, run_id])
	assert_str(text).contains(" driver=")
	assert_str(text).contains(" userdir=")                       # 사용자 폴더 이름(D-134 Q-K-1 — 에디터 실행 = BoKo, 벤치 빌드 = BoKo_bench)
	assert_str(text).not_contains("SCRIPT ERROR")
	assert_str(text).not_contains("ERROR:")
	var parser := JSON.new()
	assert_int(parser.parse(FileAccess.get_file_as_string(out_dir.path_join(run_id + ".json")))).is_equal(OK)
	return parser.data


## BENCH-04: 제품 셸 메인 메뉴. 부팅 때 열린 업적은 측정 전에 정산(토스트 0 — 측정 창에 토스트가 끼지 않게), 기기 기록에 모델 칸 없음.
func test_bench_04_menu_runs_the_product_shell_menu() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_menu")
	var res := _result(_run(["--bench=BENCH-04", "--warmup=0.2", "--window=0.5", "--quality=low", "--bench-out=" + out_dir, "--run-id=p7_menu",
			"--device-id=CI", "--build-commit=test"]), out_dir, "p7_menu", "BENCH-04")
	var settings: Dictionary = res["settings"]
	assert_str(String(settings["content"])).is_equal("scene:" + MENU_SCENE)
	assert_bool(bool(settings["redraw_counters"])).is_false()
	assert_bool(res.has("redraw_counters")).is_false()
	assert_bool(bool((res["device"] as Dictionary)["model_recorded"])).is_false()
	var st: Dictionary = res["content_stats"]
	assert_str(String(st["cycle"])).is_equal("p7_menu")
	assert_int(int(st["toasts_at_ready"])).is_equal(0)
	assert_str(String(st["quality_setting"])).is_equal("low")
	assert_str(String(st["failed"])).is_empty()
	SubprocessRunner.remove_tree(out_dir)


## BENCH-02 실제 월드 허브(robo_factory): 한 바퀴 넘게 돌며 막힘 건너뛰기 0 · 바람방울 줍기 0 · 회복 0(길이 방울에서 떨어져 있다).
func test_bench_02_world_hub_walks_the_route_without_picking_bells() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_hub")
	var res := _result(_run(["--bench=BENCH-02", "--world=robo_factory", "--warmup=0.5", "--window=16", "--quality=low", "--bench-out=" + out_dir,
			"--run-id=p7_hub", "--device-id=CI", "--build-commit=test"]), out_dir, "p7_hub", "BENCH-02")
	assert_str(String((res["settings"] as Dictionary)["content"])).is_equal("scene:res://tests/performance/bench/bench_hub.tscn")
	var st: Dictionary = res["content_stats"]
	assert_str(String(st["mode"])).is_equal("world_hub")
	assert_str(String(st["world_id"])).is_equal("robo_factory")
	assert_int(int(st["route_points"])).is_equal(9)
	assert_int(int(st["laps"])).is_greater_equal(1)
	assert_int(int(st["stuck_skips"])).is_equal(0)
	assert_int(int(st["bells_picked"])).is_equal(0)
	assert_int(int(st["recovered"])).is_equal(0)
	assert_int(int(st["bells_drawn_at_end"])).is_equal(int(st["bells_drawn_at_ready"]))
	assert_str(String(st["failed"])).is_empty()
	SubprocessRunner.remove_tree(out_dir)


## --redraw-counters: 결과 `redraw_counters`(창 길이 · 센 노드 · 초당 합 · 상위 표 두 개)와 settings.redraw_counters = true.
## --render-scale은 퍼즐 판 SubViewport에도 다시 적용된다(quality_applied.board_render_scale).
func test_redraw_counters_and_board_render_scale_on_the_puzzle_scene() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_redraw")
	var res := _result(_run(["--bench=BENCH-01", "--scene=" + PUZZLE_SCENE, "--layout=A", "--puzzle-mode=run", "--warmup=0.3", "--window=1.0",
			"--quality=low", "--render-scale=0.5", "--redraw-counters", "--bench-out=" + out_dir, "--run-id=p7_redraw", "--device-id=CI",
			"--build-commit=test"]), out_dir, "p7_redraw", "BENCH-01")
	assert_bool(bool((res["settings"] as Dictionary)["redraw_counters"])).is_true()
	var rc: Dictionary = res["redraw_counters"]
	assert_int(int(rc["nodes_counted"])).is_greater(0)
	assert_float(float(rc["total_draw_per_s"])).is_greater(0.0)
	assert_bool(rc.has("total_resized_per_s")).is_true()
	var top: Array = rc["top"]
	assert_int(top.size()).is_greater(0)
	assert_int(top.size()).is_less_equal(10)
	for k: String in ["path", "class", "draw_per_s", "resized_per_s"]:
		assert_bool((top[0] as Dictionary).has(k)).override_failure_message(k).is_true()
	assert_bool(rc.has("top_resized")).is_true()
	var applied: Dictionary = (res["settings"] as Dictionary)["quality_applied"]
	assert_float(float(applied["board_render_scale"])).is_equal(0.5)
	SubprocessRunner.remove_tree(out_dir)


## BENCH-01 새 블록 카드(Queen 결정 P7-O1 Q-O1-1 · BUG-0090): --card=closed = 측정 창 전에 「알았어!」 단추로 닫음(겹창 없음) ·
## 기본(open) = 옛 값과 같은 카드 열린 화면. closed 실행이 블록을 "본 것"으로 저장해도 다음 open 실행은 카드가 다시 뜬다(벤치가 본 기록을 뺀다).
func test_bench_01_card_closed_then_open_again() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_card")
	var common: Array[String] = ["--bench=BENCH-01", "--scene=" + PUZZLE_SCENE, "--layout=A", "--puzzle-mode=edit", "--warmup=0.3", "--window=0.6",
			"--quality=low", "--bench-out=" + out_dir, "--device-id=CI", "--build-commit=test"]
	var rc := _run(_with(common, ["--run-id=p7_card_closed", "--card=closed"]))
	var closed := _result(rc, out_dir, "p7_card_closed", "BENCH-01")
	assert_str(String(rc["output"])).contains(" card=closed:shut")   # 끝 줄 card 조각(런처 RD_RESULT card=)
	var ud: Dictionary = closed["user_dir"]
	assert_str(String(ud["name"])).is_equal(String(ud["path"]).get_file().replace(" ", "_"))
	assert_bool(String(ud["path"]).begins_with("~") or String(ud["path"]).begins_with("%APPDATA%") or String(ud["path"]).begins_with("$XDG_DATA_HOME")) \
			.override_failure_message(str(ud)).is_true()                 # 사용자 이름이 담긴 절대 경로를 남기지 않음
	var st: Dictionary = closed["content_stats"]
	assert_str(String(st["card"])).is_equal("closed")
	assert_bool(bool(st["card_open_at_ready"])).override_failure_message(str(st["card_close"])).is_false()
	assert_int(int(st["card_blocks"])).is_greater(0)
	var cc: Dictionary = st["card_close"]
	assert_bool(bool(cc["shown"])).is_true()
	assert_str(String(cc["closed_by"])).is_equal("ok_button")
	assert_bool(bool(cc["overlay_after_close"])).is_false()
	assert_str(String(st["failed"])).is_empty()
	var ro := _run(_with(common, ["--run-id=p7_card_open"]))
	var opened := _result(ro, out_dir, "p7_card_open", "BENCH-01")
	assert_str(String(ro["output"])).contains(" card=open:open")
	var so: Dictionary = opened["content_stats"]
	assert_str(String(so["card"])).is_equal("open")
	assert_bool(bool(so["card_open_at_ready"])).override_failure_message(str(so)).is_true()
	assert_int(int(so["card_blocks"])).is_equal(int(st["card_blocks"]))
	assert_int(int(so["seen_blocks_reset"])).is_greater_equal(0)
	# 잘못된 값은 거절(측정하지 않음)
	var bad := _run(_with(common, ["--run-id=p7_card_bad", "--card=half"]))
	assert_str(String(bad["output"])).contains("BOKO_BENCH RESULT: ABORTED bench=BENCH-01")
	assert_str(FileAccess.get_file_as_string(out_dir.path_join("p7_card_bad.json"))).contains("unknown card half")
	SubprocessRunner.remove_tree(out_dir)


## BENCH-06 장시간(P7-L bench_soak.tscn — PHASE7_NOTES_L 0절 진입 꼴): 런처가 넘기는 사용자 인수 `--soak-s=<초>` · `--soak-laps=<n>`를 장면이
## 그대로 받는다(결과 `soak.soak_s_requested` · `laps_min`) · 결과 최상위 `soak` 칸 · 실행 폴더 `soak_checkpoints.jsonl`. 1초 · 1바퀴(headless 약 30 s).
func test_bench_06_soak_takes_launcher_arguments() -> void:
	var out_dir := SubprocessRunner.fresh_dir(OUT_REL + "_soak")
	var r := _run(["--bench=BENCH-06", "--soak-s=1", "--soak-laps=1", "--warmup=0.3", "--window=0.5", "--quality=low",
			"--bench-out=" + out_dir, "--run-id=p7_soak", "--device-id=CI", "--build-commit=test"], 240)
	var res := _result(r, out_dir, "p7_soak", "BENCH-06")
	assert_str(String(r["output"])).contains("BOKO_MARK soak_start")
	assert_str(String(r["output"])).contains("soak_s=1 laps_min=1")
	var soak: Dictionary = res["soak"]
	assert_str(String(soak["mode"])).is_equal("laps")
	assert_float(float(soak["soak_s_requested"])).is_equal(1.0)
	assert_int(int(soak["laps_min"])).is_equal(1)
	assert_int(int(soak["laps"])).is_greater_equal(1)
	assert_str(String(soak["stopped"])).is_equal("done")
	assert_bool(FileAccess.file_exists(out_dir.path_join("soak_checkpoints.jsonl"))).is_true()
	SubprocessRunner.remove_tree(out_dir)
