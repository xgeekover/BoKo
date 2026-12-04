extends Node
## 벤치 실행기(PERFORMANCE_PLAN §7 — T-3 벤치 씬 + T-1 PerfSampler 구동). 실행 1회 = `boko.perf_result` v1 파일 1개(§7.2).
## 벤치 빌드(내보내기 프리셋 bench_* — 기능 태그 `bench`, tests/performance/* 포함)나 디버그 실행(에디터 바이너리 — 참고값)에서만 돈다.
##
## 시작 방법(App Autoload는 뜨지만 _ready에서 I/O를 하지 않는다 — 저장·잠금 없음):
##   · 벤치 빌드(공식 **릴리스** 템플릿): 명령줄 씬 경로·`--main-pack`·`--path`를 거부한다(disable_path_overrides — P2-C 실측). 그래서
##     tools/development/build_windows_bench.sh가 실행 파일 옆에 `override.cfg`(application/run/main_scene = 이 씬)를 둔다 →
##     `<BoKo_bench> --fullscreen -- --bench=BENCH-02 …`. `--bench`가 없으면 보통 게임 메인 씬(main.tscn)으로 넘긴다(HANDOFF).
##   · 에디터 바이너리(참고값 — §2.2): `godot --path . res://tests/performance/bench/bench_runner.tscn -- --bench=…`
##   인수: --bench=BENCH-00|01|02 [--rep=1] [--quality=low|medium|high]
##       [--measurement=real_use|headroom] [--warmup=3] [--window=30] [--bench-out=<폴더>] [--run-id=<id>] [--scene=res://…(BENCH-02)]
##       [--render-scale=<0.5~1.0>] [--device-id=RD-LOW-01] [--device-class=low] [--build-commit=<hash>] [--build-dirty=true|false]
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
	if not BenchScenes.supported_ids().has(bench_id):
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
	_started_unix = int(Time.get_unix_time_from_system())
	_start_usec = Time.get_ticks_usec()
	_deadline_usec = _start_usec + int((warmup + window + SAFETY_EXTRA_S) * 1000000.0)
	_args["warmup_s"] = warmup
	_sampler.run_finished.connect(_on_finished)
	_sampler.start_run(bench_id, rep, warmup, window)
	print("BOKO_MARK bench_start t=%d bench=%s rep=%d quality=%s measurement=%s content=%s" % [Time.get_ticks_msec(), bench_id, rep,
			String(quality), measurement, String(_content.get("content", ""))])


func _process(_delta: float) -> void:
	if _done or _sampler == null:
		return
	_sampler.frame()
	if _done:
		return
	if _sampler.is_measuring() and not _measure_marked:
		_measure_marked = true
		_sampler.mark("bench_measure_start", {"bench": String(_args.get("bench", ""))})
		print("BOKO_MARK bench_measure_start t=%d bench=%s" % [Time.get_ticks_msec(), String(_args.get("bench", ""))])
	var t := float(Time.get_ticks_usec() - _start_usec) / 1000000.0 - float(_args.get("warmup_s", DEFAULT_WARMUP_S))
	var animate: Callable = _content.get("animate", Callable())
	if animate.is_valid():
		animate.call(t)
	if Time.get_ticks_usec() > _deadline_usec:
		_sampler.abort("timeout_internal")


## 사용자 인수(`--` 뒤) → 사전. 키: bench, rep, quality, measurement, warmup, window, bench_out, run_id, scene, render_scale, device_id,
## device_class, build_commit, build_dirty. 모르는 인수는 무시한다.
static func parse_args(args: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	var keys: Array[String] = ["bench", "rep", "quality", "measurement", "warmup", "window", "bench-out", "run-id", "scene",
			"render-scale", "device-id", "device-class", "build-commit", "build-dirty"]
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
	if bench_id == "BENCH-02" and not scene_path.is_empty():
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
	var summ: Dictionary = result["summary"]
	var status := String(result["result"])
	print("BOKO_BENCH RESULT: %s bench=%s rep=%d file=%s written=%s frames=%d fps_avg=%s gpu_timer=%s" % [status,
			String(result["bench_id"]), int(result["rep"]), file_name, str(written), int(result["frames"]), str(summ["fps_avg"]),
			"supported" if bool(result["gpu_timer_supported"]) else "unsupported"])
	get_tree().quit(0 if status == "COMPLETED" and written else EXIT_ABORTED)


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
				"quality_applied": _quality_report.duplicate(), "display_server": DisplayServer.get_name()},
		"conditions": {"load_avg_1m_before": -1.0, "other_godot_processes": -1, "power": "",
				"notes": "conditions are recorded by the launcher (conditions.json)"},
		"measurement_note": "content=%s; headless=%s" % [String(_content.get("content", "")), str(DisplayServer.get_name() == "headless")],
	}
