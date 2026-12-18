extends Node
## 벤치 실행기(PERFORMANCE_PLAN §7 — T-3 벤치 씬 + T-1 PerfSampler 구동). 실행 1회 = `boko.perf_result` v1 파일 1개(§7.2).
## 벤치 빌드(내보내기 프리셋 bench_* — 기능 태그 `bench`, tests/performance/* 포함)나 디버그 실행(에디터 바이너리 — 참고값)에서만 돈다.
##
## 시작 방법(App Autoload는 뜨지만 _ready에서 I/O를 하지 않는다 — 저장·잠금 없음):
##   · 벤치 빌드(공식 **릴리스** 템플릿): 명령줄 씬 경로·`--main-pack`·`--path`를 거부한다(disable_path_overrides — P2-C 실측). 그래서
##     tools/development/build_windows_bench.sh가 실행 파일 옆에 `override.cfg`(application/run/main_scene = 이 씬)를 둔다 →
##     `<BoKo_bench> --fullscreen -- --bench=BENCH-02 …`. `--bench`가 없으면 보통 게임 메인 씬(main.tscn)으로 넘긴다(HANDOFF).
##   · 에디터 바이너리(참고값 — §2.2): `godot --path . res://tests/performance/bench/bench_runner.tscn -- --bench=…`
##   인수: --bench=BENCH-00|01|02|03|05|08|09 [--rep=1] [--quality=low|medium|high]
##       [--measurement=real_use|headroom] [--warmup=3] [--window=30] [--bench-out=<폴더>] [--run-id=<id>] [--scene=res://…(BENCH-01·02)]
##       [--render-scale=<0.5~1.0>] [--device-id=RD-LOW-01] [--device-class=low] [--build-commit=<hash>] [--build-dirty=true|false]
##       [--layout=A|B] [--puzzle-mode=run|edit] [--puzzle-program=worst|busy](퍼즐 장면 — BENCH-01 실제 장면·BENCH-09, busy = Q-G2 측정용)
##       [--screenshot=<파일.png|.jpg>](측정 창이 끝난 뒤 루트 화면을 절반 크기로 한 장 — PT-AB 조명·그림자 확인용, 측정 값에 들지 않음. 창 모드만)
##       [--world=<module_id>](BENCH-05 P5 한 바퀴의 대상 월드) [--modules=real|rehearsal|map](P5 모듈 묶음)
##       [--p6=ui|status|music](BENCH-05 P6 확장 — P6_SCENE, bench_p6.gd 머리 주석)
##   장면(P3-M): BENCH-01 `--scene=res://tests/performance/bench/bench_puzzle.tscn` = **실제 퍼즐 장면**(제품 셸·퍼즐 화면·PuzzleStage·견본 모듈
##     perf_worst — bench_puzzle.gd 머리 주석), 없으면 대리 장면(standin). BENCH-09 = 같은 퍼즐 장면(PUZZLE_SCENE)의 배치 방식 --layout=A(제품
##     SubViewport)·B(전체 화면 3D — 비교용 Mock, PT-AB). 장면 루트에 bench_is_ready()가 있으면 true가 될 때까지 워밍업을 시작하지 않고(셸 부팅·
##     퍼즐 화면 조립이 측정 창에 들지 않게 — 상한 READY_MAX_S, 넘거나 bench_failed()가 비어 있지 않으면 ABORTED), bench_stats()가 있으면 결과에
##     `content_stats`(상위 집합 칸 — §7.2 schema_version 1 유지)로 싣고, bench_cleanup()이 있으면 결과를 쓴 뒤 끝내기 전에 부른다(퍼즐 장면 = 단일
##     인스턴스 잠금 풀기 — 다음 실행이 막히지 않게).
##   BENCH-05 W1 축약(P4-I2 — §7.1·§10.1 P4 행): 늘 TRANSITION_SCENE(bench_transition.tscn — 제품 셸 + 실제 W1 모듈: 월드맵 → 허브 → 퍼즐 → 허브
##     전환을 잰다). 장면이 bench_ready_max_s()를 주면 준비 상한을 그 값으로(한 바퀴가 READY_MAX_S보다 길다), bench_transitions()를 결과
##     `transitions[]`(§7.2 — judge_perf.py pt01 입력)로, bench_marks()를 결과 `marks` 앞에 싣는다(측정 창 앞 전환 표식 — PerfSampler.start_run이 지운다).
##   P5(P5-M — §7.1 BENCH-03·05·08 · §10.1 P5 행): `--bench=BENCH-05 --world=<module_id> [--modules=real|rehearsal]` = WORLDS_SCENE(네 월드 +
##     리허설 견본 한 바퀴 — 첫 진입 · 가장 큰·작은 보드 · 퍼즐에서 돌아옴 · 다음 월드로 교차 진입, bench_worlds.gd 머리 주석. --world가 없으면 위
##     W1 축약 그대로) · `--bench=BENCH-08 [--modules=…]` = BOOT_SCENE(제품 조립 새 ModuleService의 discover_all 시간 + 셸 부팅 — bench_boot.gd) ·
##     `--bench=BENCH-03` = WORLDMAP_SCENE(섬 8개 월드맵 — bench_worldmap.gd). 모듈 묶음 = bench_p5.gd 머리 주석.
##   P6(P6-M — PHASE6_STEP4_BRIEF 1~3): `--bench=BENCH-05 --p6=ui|status|music` = P6_SCENE(UI-016 틀 시간 · 보코 상태 미리보기 열고 닫기 · 음악 메모리 —
##     bench_p6.gd 머리 주석. --p6이 --world보다 먼저).
##   빌드 출처(결과 `build` — MC-6, Phase 2 수정 라운드 B-08): --build-commit·--build-dirty를 주면 그 값(source "args"), 없으면 **실행 파일 옆
##   build_info.json**(벤치 빌드 — tools/development/build_windows_bench.sh가 커밋·dirty·파일별 SHA-256을 쓴다 — source "build_info.json",
##   + pck_sha256), 둘 다 없으면 git_commit "unknown"·git_dirty null(source "none" — 깨끗하다고 적지 않는다).
##   real_use(판정용, 기본) = vsync 켬 + max_fps 60 · headroom(여유 측정) = vsync 끔 + max_fps 0(§3.2)
## 출력: <bench-out>/<run_id>.json(기본 bench-out = user://bench/results/) · 표준 출력 표식(절대 경로 없음 — 개인정보)
##   `BOKO_MARK bench_measure_start t=<ms> bench=<id>` · 끝 줄 `BOKO_BENCH RESULT: COMPLETED|ABORTED|REFUSED bench=<id> rep=<n> file=<name> …`
##   종료 코드 0 = COMPLETED, 4 = ABORTED, 2 = 인수 오류, 3 = 벤치·디버그 빌드 아님.
## 안전망: 워밍업 + 측정 창 + 60 s가 지나도 끝나지 않으면 ABORTED(timeout_internal). 바깥 시간 제한은 런처가 따로 건다(§2.3 5단계).
## 대본 결정성: 장면 움직임 = "측정 창 시작 뒤 경과 초"의 함수(워밍업 중에는 음수 시각), 난수 고정 시드(bench_scenes.gd).

const BenchScenes = preload("res://tests/performance/bench/bench_scenes.gd")
const DEFAULT_WARMUP_S: float = 3.0
const DEFAULT_WINDOW_S: float = 30.0
const SAFETY_EXTRA_S: float = 60.0
const DEFAULT_OUT: String = "user://bench/results/"
const EXIT_ABORTED: int = 4
const EXIT_BAD_ARGS: int = 2
const EXIT_NOT_BENCH: int = 3
const GAME_MAIN_SCENE: String = "res://presentation/app/main.tscn"   # project.godot run/main_scene(ARCHITECTURE §7.1)
const BUILD_INFO_FILE: String = "build_info.json"
const PUZZLE_SCENE: String = "res://tests/performance/bench/bench_puzzle.tscn"
const TRANSITION_SCENE: String = "res://tests/performance/bench/bench_transition.tscn"
const WORLDS_SCENE: String = "res://tests/performance/bench/bench_worlds.tscn"
const BOOT_SCENE: String = "res://tests/performance/bench/bench_boot.tscn"
const WORLDMAP_SCENE: String = "res://tests/performance/bench/bench_worldmap.tscn"
const P6_SCENE: String = "res://tests/performance/bench/bench_p6.tscn"
const SCENE_BENCHES: Array[String] = ["BENCH-01", "BENCH-02", "BENCH-03", "BENCH-05", "BENCH-08", "BENCH-09"]   # 장면 벤치(BENCH-03·05·08·09는 늘 고정 장면)
const READY_MAX_S: float = 60.0

var _args: Dictionary = {}
var _sampler: PerfSampler = null
var _content: Dictionary = {}
var _started_unix: int = 0
var _start_usec: int = 0
var _deadline_usec: int = 0
var _quality_report: Dictionary = {}
var _run_id: String = ""
var _done: bool = false
var _measure_marked: bool = false
var _waiting_ready: bool = false
var _drawn0: int = -1                    # 측정 창 시작 때 Engine.get_frames_drawn() — 창이 실제로 그렸는가(잠긴 화면 — P3-M)
var _ready_deadline_usec: int = 0
var _ready_max_s: float = READY_MAX_S


func _ready() -> void:
	_args = parse_args(OS.get_cmdline_user_args())
	var bench_id := String(_args.get("bench", ""))
	if not (OS.has_feature("bench") or OS.is_debug_build()):
		_refuse(bench_id, "not_bench_build", EXIT_NOT_BENCH)
		return
	if bench_id.is_empty() and get_tree().current_scene == self:
		# 벤치 빌드의 시작 씬(override.cfg — 공식 릴리스 템플릿은 명령줄 씬 경로를 거부한다)인데 --bench가 없다 = 보통 게임 실행
		_done = true
		print("BOKO_BENCH RESULT: HANDOFF reason=no_bench_argument scene=%s" % GAME_MAIN_SCENE)
		get_tree().change_scene_to_file.call_deferred(GAME_MAIN_SCENE)
		return
	if not (BenchScenes.supported_ids().has(bench_id) or SCENE_BENCHES.has(bench_id)):
		_refuse(bench_id, "unknown_bench", EXIT_BAD_ARGS)
		return
	var measurement := String(_args.get("measurement", "real_use"))
	if measurement == "headroom":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	else:
		measurement = "real_use"
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		Engine.max_fps = 60
	_args["measurement"] = measurement
	_content = _build_content(bench_id)
	if _content.is_empty():
		_refuse(bench_id, "content_unavailable", EXIT_BAD_ARGS)
		return
	add_child(_content["root"] as Node)
	var vp: Viewport = _content["viewport"] as Viewport if _content.get("viewport") != null else get_viewport()
	var quality := QualityPresets.quality_from_args(OS.get_cmdline_user_args(), QualityPresets.DEFAULT_QUALITY)
	_quality_report = QualityPresets.apply(quality, _content["world"] as Node, vp)
	if _args.has("render_scale"):
		vp.scaling_3d_scale = clampf(float(_args["render_scale"]), 0.25, 1.0)
		_quality_report["scaling_3d_scale"] = vp.scaling_3d_scale
	_sampler = PerfSampler.new(GodotPerfSource.new())
	_sampler.register_viewport("root", get_viewport().get_viewport_rid())
	for ev: Dictionary in (_content.get("extra_viewports", []) as Array):
		_sampler.register_viewport(String(ev["name"]), (ev["viewport"] as Viewport).get_viewport_rid())
	var warmup := float(_args.get("warmup", DEFAULT_WARMUP_S))
	var window := float(_args.get("window", DEFAULT_WINDOW_S))
	var rep := int(_args.get("rep", 1))
	_run_id = String(_args.get("run_id", make_run_id(bench_id, rep)))
	_args["warmup_s"] = warmup
	_args["window_s"] = window
	_args["quality_name"] = String(quality)
	_sampler.run_finished.connect(_on_finished)
	var root: Node = _content["root"] as Node
	if root.has_method(&"bench_is_ready"):
		_waiting_ready = true                                    # 장면이 준비될 때까지 워밍업을 미룬다(머리 주석)
		_ready_max_s = float(root.call(&"bench_ready_max_s")) if root.has_method(&"bench_ready_max_s") else READY_MAX_S
		_ready_deadline_usec = Time.get_ticks_usec() + int(_ready_max_s * 1000000.0)
	else:
		_begin_measure()


func _begin_measure() -> void:
	_waiting_ready = false
	var bench_id := String(_args.get("bench", ""))
	var warmup := float(_args.get("warmup_s", DEFAULT_WARMUP_S))
	var window := float(_args.get("window_s", DEFAULT_WINDOW_S))
	var rep := int(_args.get("rep", 1))
	_started_unix = int(Time.get_unix_time_from_system())
	_start_usec = Time.get_ticks_usec()
	_deadline_usec = _start_usec + int((warmup + window + SAFETY_EXTRA_S) * 1000000.0)
	_sampler.start_run(bench_id, rep, warmup, window)
	print("BOKO_MARK bench_start t=%d bench=%s rep=%d quality=%s measurement=%s content=%s" % [Time.get_ticks_msec(), bench_id, rep,
			String(_args.get("quality_name", "")), String(_args.get("measurement", "")), String(_content.get("content", ""))])


func _process(_delta: float) -> void:
	if _done or _sampler == null:
		return
	if _waiting_ready:
		var root: Node = _content["root"] as Node
		var why: String = String(root.call(&"bench_failed")) if root.has_method(&"bench_failed") else ""
		if why.is_empty() and Time.get_ticks_usec() > _ready_deadline_usec:
			why = "content_not_ready_%ds" % int(_ready_max_s)
		if not why.is_empty():
			_begin_measure()
			_sampler.abort("content_setup_failed: " + why)
			return
		if bool(root.call(&"bench_is_ready")):
			_begin_measure()
		else:
			var animate0: Callable = _content.get("animate", Callable())
			if animate0.is_valid():
				animate0.call(-1.0)
			return
	_sampler.frame()
	if _done:
		return
	if _sampler.is_measuring() and not _measure_marked:
		_measure_marked = true
		_drawn0 = Engine.get_frames_drawn()
		_sampler.mark("bench_measure_start", {"bench": String(_args.get("bench", ""))})
		print("BOKO_MARK bench_measure_start t=%d bench=%s" % [Time.get_ticks_msec(), String(_args.get("bench", ""))])
	var t := float(Time.get_ticks_usec() - _start_usec) / 1000000.0 - float(_args.get("warmup_s", DEFAULT_WARMUP_S))
	var animate: Callable = _content.get("animate", Callable())
	if animate.is_valid():
		animate.call(t)
	if Time.get_ticks_usec() > _deadline_usec:
		_sampler.abort("timeout_internal")


## 사용자 인수(`--` 뒤) → 사전. 키: bench, rep, quality, measurement, warmup, window, bench_out, run_id, scene, render_scale, device_id,
## device_class, build_commit, build_dirty, layout, puzzle_mode, puzzle_program, screenshot, world, modules, p6. 모르는 인수는 무시한다.
static func parse_args(args: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	var keys: Array[String] = ["bench", "rep", "quality", "measurement", "warmup", "window", "bench-out", "run-id", "scene",
			"render-scale", "device-id", "device-class", "build-commit", "build-dirty", "layout", "puzzle-mode", "puzzle-program", "screenshot",
			"world", "modules", "p6"]
	for a: String in args:
		for k: String in keys:
			var prefix := "--%s=" % k
			if a.begins_with(prefix):
				out[k.replace("-", "_")] = a.substr(prefix.length())
	return out


## 빌드 출처(머리 주석 — B-08). args = parse_args 결과, build_info = 실행 파일 옆 build_info.json(없으면 {}).
## → {git_commit, git_dirty(bool 또는 null = 모름), source("args" | "build_info.json" | "none"), pck_sha256("" = 모름)}
static func build_provenance(args: Dictionary, build_info: Dictionary) -> Dictionary:
	var out: Dictionary = {"git_commit": "unknown", "git_dirty": null, "source": "none", "pck_sha256": ""}
	if not build_info.is_empty():
		var c := String(build_info.get("git_commit", ""))
		out["git_commit"] = c if not c.is_empty() else "unknown"
		var d: Variant = build_info.get("git_dirty", null)
		out["git_dirty"] = d if typeof(d) == TYPE_BOOL else null
		out["source"] = BUILD_INFO_FILE
		for f: Variant in (build_info.get("files", []) as Array):
			if typeof(f) == TYPE_DICTIONARY and String((f as Dictionary).get("name", "")).ends_with(".pck"):
				out["pck_sha256"] = String((f as Dictionary).get("sha256", ""))
	var commit := String(args.get("build_commit", ""))
	var dirty := String(args.get("build_dirty", "")).to_lower()
	if not commit.is_empty() or not dirty.is_empty():
		if not commit.is_empty():
			out["git_commit"] = commit
		if dirty == "true" or dirty == "false":
			out["git_dirty"] = dirty == "true"
		out["source"] = "args"
	return out


## 실행 파일 옆 build_info.json(없거나 읽을 수 없으면 {}). 에디터 바이너리로 돌면 그 폴더에는 없다.
static func read_build_info(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	return parser.data


static func make_run_id(bench_id: String, rep: int) -> String:
	var d := Time.get_datetime_dict_from_system(true)
	return "%04d%02d%02dT%02d%02d%02dZ-%s-r%d-%04x" % [int(d["year"]), int(d["month"]), int(d["day"]), int(d["hour"]), int(d["minute"]),
			int(d["second"]), bench_id, rep, Time.get_ticks_usec() % 65536]


func _build_content(bench_id: String) -> Dictionary:
	var scene_path := String(_args.get("scene", ""))
	if bench_id == "BENCH-09":
		scene_path = PUZZLE_SCENE                                # 배치 방식 A/B는 늘 실제 퍼즐 장면으로(PT-AB)
	elif bench_id == "BENCH-05":
		scene_path = WORLDS_SCENE if not String(_args.get("world", "")).is_empty() else TRANSITION_SCENE   # P5 네 월드 한 바퀴 | W1 축약(P4)
		if not String(_args.get("p6", "")).is_empty():
			scene_path = P6_SCENE                                # P6 UI-016 · 보코 상태 · 음악(P6-M)
	elif bench_id == "BENCH-08":
		scene_path = BOOT_SCENE                                  # discover·부팅(P5)
	elif bench_id == "BENCH-03":
		scene_path = WORLDMAP_SCENE                              # 섬 8개 월드맵(P5)
	if SCENE_BENCHES.has(bench_id) and not scene_path.is_empty():
		if not ResourceLoader.exists(scene_path):
			return {}
		var ps := load(scene_path) as PackedScene
		if ps == null:
			return {}
		var root := ps.instantiate()
		if root.has_method(&"bench_prepare"):
			root.call(&"bench_prepare", _args.duplicate())
		var animate: Callable = Callable(root, &"bench_animate") if root.has_method(&"bench_animate") else Callable()
		return {"root": root, "world": root, "viewport": null, "extra_viewports": [], "content": "scene:" + scene_path,
				"animate": animate}
	return BenchScenes.build(bench_id)


func _on_finished() -> void:
	_done = true
	var result := _sampler.build_result(_meta())
	# 창이 실제로 그린 프레임 수(측정 창) — 잠긴 화면·가려진 창은 _process는 돌아도 그리지 않는다(TEST_PLAN W1 "창 실행 대기"와 같은 현상).
	# 상위 집합 칸 — summarize_bench.py가 frames보다 적게 그린 실행을 "창 그리기 부족"으로 센다
	result["frames_drawn"] = Engine.get_frames_drawn() - _drawn0 if _drawn0 >= 0 else 0
	result["window_can_draw_at_end"] = DisplayServer.window_can_draw()
	var root: Node = _content.get("root") as Node
	if root != null and root.has_method(&"bench_stats"):
		result["content_stats"] = root.call(&"bench_stats")     # 상위 집합 칸(머리 주석)
	if root != null and root.has_method(&"bench_transitions"):
		result["transitions"] = root.call(&"bench_transitions") # BENCH-05 전환 기록(§7.2 transitions[] — N-D08)
	if root != null and root.has_method(&"bench_marks"):
		var early: Array = (root.call(&"bench_marks") as Array).duplicate(true)
		early.append_array(result["marks"] as Array)
		result["marks"] = early                                  # 측정 창 앞 전환 표식 + 측정 창 표식
	var out_dir := String(_args.get("bench_out", DEFAULT_OUT))
	if out_dir.begins_with("user://") or out_dir.begins_with("res://"):
		out_dir = ProjectSettings.globalize_path(out_dir)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var file_name := _run_id + ".json"
	var f := FileAccess.open(out_dir.path_join(file_name), FileAccess.WRITE)
	var written := f != null
	if written:
		f.store_string(PerfSampler.to_json_text(result))
		f.close()
	_save_screenshot(String(_args.get("screenshot", "")))
	if root != null and root.has_method(&"bench_cleanup"):
		root.call(&"bench_cleanup")                             # 장면 정리(퍼즐 장면 = 단일 인스턴스 잠금 풀기·셸 서비스 정리)
	var summ: Dictionary = result["summary"]
	var status := String(result["result"])
	print("BOKO_BENCH RESULT: %s bench=%s rep=%d file=%s written=%s frames=%d fps_avg=%s gpu_timer=%s" % [status,
			String(result["bench_id"]), int(result["rep"]), file_name, str(written), int(result["frames"]), str(summ["fps_avg"]),
			"supported" if bool(result["gpu_timer_supported"]) else "unsupported"])
	get_tree().quit(0 if status == "COMPLETED" and written else EXIT_ABORTED)


## --screenshot(머리 주석): 측정 창이 끝난 뒤 루트 화면 한 장(절반 크기). headless·빈 경로면 하지 않는다
func _save_screenshot(path: String) -> void:
	if path.is_empty() or DisplayServer.get_name() == "headless":
		return
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		return
	img.resize(maxi(1, img.get_width() / 2), maxi(1, img.get_height() / 2), Image.INTERPOLATE_BILINEAR)
	var err: Error = img.save_jpg(path, 0.8) if path.ends_with(".jpg") else img.save_png(path)
	print("BOKO_MARK bench_screenshot saved=%s size=%dx%d" % [str(err == OK), img.get_width(), img.get_height()])


func _refuse(bench_id: String, reason: String, code: int) -> void:
	_done = true
	print("BOKO_BENCH RESULT: REFUSED bench=%s reason=%s" % [bench_id, reason])
	get_tree().quit(code)


func _meta() -> Dictionary:
	var info := Engine.get_version_info()
	var godot_version := "%d.%d.%d.%s.%s.%s" % [int(info["major"]), int(info["minor"]), int(info["patch"]), String(info["status"]),
			String(info["build"]), String(info["hash"]).substr(0, 9)]
	var kind := "bench" if OS.has_feature("bench") else ("debug" if OS.is_debug_build() else "release")
	var preset := ""
	if OS.has_feature("bench"):
		preset = "bench_windows" if OS.has_feature("windows") else ("bench_macos" if OS.has_feature("macos") else "bench_linux")
	var mem := OS.get_memory_info()
	var drv := OS.get_video_adapter_driver_info()
	var screen := DisplayServer.window_get_current_screen()
	var screen_size := DisplayServer.screen_get_size(screen)
	var win := DisplayServer.window_get_size()
	var mode := DisplayServer.window_get_mode()
	var vp: Viewport = _content["viewport"] as Viewport if _content.get("viewport") != null else get_viewport()
	var prov := build_provenance(_args, read_build_info(OS.get_executable_path().get_base_dir().path_join(BUILD_INFO_FILE)))
	return {
		"run_id": _run_id,
		"started_at_unix": _started_unix,
		"build": {"core_version": String(ProjectSettings.get_setting("application/config/version", "")),
				"git_commit": prov["git_commit"], "git_dirty": prov["git_dirty"], "source": prov["source"], "pck_sha256": prov["pck_sha256"],
				"godot_version": godot_version, "build_kind": kind, "export_preset": preset},
		"device": {"device_id": String(_args.get("device_id", "")), "class": String(_args.get("device_class", "")),
				"os": "%s %s" % [OS.get_name(), OS.get_version()], "cpu": OS.get_processor_name(), "threads": OS.get_processor_count(),
				"ram_mib": int(float(mem.get("physical", 0)) / 1048576.0), "gpu": RenderingServer.get_video_adapter_name(),
				"gpu_driver": " ".join(drv) if not drv.is_empty() else "",
				"video_api_line": "OpenGL API %s - Compatibility - Using Device: %s - %s" % [RenderingServer.get_video_adapter_api_version(),
						RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()],
				"rendering_driver": RenderingServer.get_current_rendering_driver_name(),
				"display": "%dx%d@%d" % [screen_size.x, screen_size.y, roundi(DisplayServer.screen_get_refresh_rate(screen))],
				"os_scale_percent": roundi(DisplayServer.screen_get_scale(screen) * 100.0)},
		"settings": {"quality": String(_quality_report.get("quality", "")), "resolution": "%dx%d" % [win.x, win.y],
				"window_mode": "fullscreen" if mode >= DisplayServer.WINDOW_MODE_FULLSCREEN else "windowed",
				"vsync": DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED, "max_fps": Engine.max_fps,
				"ui_scale": get_window().content_scale_factor, "render_scale": vp.scaling_3d_scale,
				"measurement": String(_args.get("measurement", "real_use")), "content": String(_content.get("content", "")),
				"puzzle_layout": String(_args.get("layout", "A")).to_upper() if String(_content.get("content", "")) == "scene:" + PUZZLE_SCENE else "",
				"puzzle_mode": String(_args.get("puzzle_mode", "run")) if String(_content.get("content", "")) == "scene:" + PUZZLE_SCENE else "",
				"quality_applied": _quality_report.duplicate(), "display_server": DisplayServer.get_name(),
				"world": String(_args.get("world", "")), "modules": String(_args.get("modules", "")), "p6": String(_args.get("p6", ""))},
		"conditions": {"load_avg_1m_before": -1.0, "other_godot_processes": -1, "power": "",
				"notes": "conditions are recorded by the launcher (conditions.json)"},
		"measurement_note": "content=%s; headless=%s" % [String(_content.get("content", "")), str(DisplayServer.get_name() == "headless")],
	}
