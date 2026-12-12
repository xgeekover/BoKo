extends Node
## BENCH-08 `boot` + **`module_discover_ms`**(P5-M — PERFORMANCE_PLAN §5.8 "module_discover_ms(4개 월드) ≤ 300 ms" · §7.1 BENCH-08 · §10.1 P5 행
## "4개 월드 부팅 module_discover_ms · 리허설 모듈 추가 전후 부팅 시간 비교"). 벤치 실행기 `--bench=BENCH-08 [--modules=real|rehearsal]`.
##
## 제품은 BokoLog `module.discover_ms`를 내지 않는다(BRIEF D-105 — MODULE_SYSTEM §11.1의 측정 지점은 계획만). 그래서 **벤치 쪽에서** 잰다:
##   ① discover_cold_ms: 이 프로세스에서 맨 처음, **제품 조립 그대로**(CompositionRoot.build — 제품과 같은 ResModuleSource(루트마다)·ModuleValidator
##      (자산 키 표·Core 카탈로그 색인·스크립트 규칙·모듈 탐침)·옵션(디버그 빌드 여부·모듈 거르기)·보고서 싱크(저장 루트 logs/module_report.json))로
##      만든 **새 ModuleService**의 discover_all() 한 번 — App.boot와 같은 순서로 그 앞의 Core 카탈로그 읽기(load_core_catalogs)를 먼저 하고,
##      discover_all() 호출만 잰다(Time.get_ticks_usec). 저장 루트 = user://bench/discover/(실행마다 비움 — 단일 인스턴스 잠금도 이 루트).
##      잰 뒤 이 조립은 잠금을 풀고 Translation 객체를 빼고 dispose한다(제품 셸 부팅에 남지 않게)
##   ② boot_ms: 그다음 제품 셸 부팅(bench_transition과 같은 길 — CompositionRoot.build + main.tscn + App.boot(셸 프로필 release) → 메인 메뉴 입력 가능,
##      저장 루트 user://bench/boot/ 실행마다 비우고 bench_p5.seed_save로 "묶음의 월드를 모두 끝낸" 저장을 둔다 — 돌아온 사용자, 첫 실행 화면 없이
##      메인 메뉴. bench_worlds와 같은 저장이라 BENCH-05의 boot_ms와 견줄 수 있다). 제품 discover_all은 이 안에서 한 번 더 돈다(시간은 따로 못 잰다 —
##      위 까닭)
##   ③ discover_warm_ms: 셸이 뜬 뒤 ①과 같은 새 조립으로 discover_all() 한 번 더(같은 프로세스 두 번째 — 파일 캐시가 데워진 값, 참고)
##   ④ engine_ms_at_menu: 엔진 시작(Time.get_ticks_msec 0)부터 메인 메뉴 입력 가능까지(프로세스 안 시계 — 바깥 시계(런처)는 실행 파일 시작 전
##      시간도 든다). 그 뒤 실행기 측정 창 = 메인 메뉴 대기(짧게 — 런처 계획 p5가 워밍업 1 s + 창 5 s).
## 모듈 묶음 = bench_p5.gd 머리 주석(real = 제품 4개 · rehearsal = + sky_garden 복사본). 첫 실행 = 냉(새 프로세스 — 런처가 실행마다 새로 띄운다,
## 냉시작용 새 사용자 폴더는 아님 — 셰이더 캐시는 discover와 무관). 등록 수·격리 수·보고서 상태를 content_stats에 싣는다.

const BenchTransition := preload("res://tests/performance/bench/bench_transition.gd")
const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const DISCOVER_ROOT: String = "user://bench/discover/"
const BOOT_ROOT: String = "user://bench/boot/"
const STEP_MAX_MS: int = 30000
const READY_MAX_S: float = 90.0

var services: AppServices = null
var main: Node = null
var scenes: SceneManager = null

var _set: String = "real"
var _ready_ok: bool = false
var _failed: String = ""
var _marks: Array[Dictionary] = []
var _stats: Dictionary = {}
var _roots: PackedStringArray = PackedStringArray()


func bench_prepare(args: Dictionary) -> void:
	_set = BenchP5.normalize_set(String(args.get("modules", "real")))


func bench_is_ready() -> bool:
	return _ready_ok


func bench_failed() -> String:
	return _failed


func bench_ready_max_s() -> float:
	return READY_MAX_S


func bench_marks() -> Array[Dictionary]:
	return _marks.duplicate(true)


func bench_stats() -> Dictionary:
	var out: Dictionary = _stats.duplicate(true)
	out["cycle"] = "p5_boot"
	out["modules"] = _set
	out["module_roots"] = Array(_roots)
	out["failed"] = _failed
	return out


func bench_cleanup() -> void:
	_ready_ok = false
	if services == null:
		return
	var s: AppServices = services
	services = null
	var status: StringName = s.instance_lock.status if s.instance_lock != null else &"unavailable"
	if status == &"acquired" or status == &"acquired_stale":
		s.platform.release_instance_lock()
	var app: Node = get_tree().root.get_node_or_null(^"App") if get_tree() != null else null
	if app != null and app.has_method(&"shutdown") and app.call(&"get_services") == s:
		app.call(&"shutdown")
	else:
		s.dispose()


func _exit_tree() -> void:
	bench_cleanup()


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_stats["engine_ms_at_start"] = Time.get_ticks_msec()
	_roots = BenchP5.module_roots(_set)
	var display: Dictionary = {"mode": DisplayServer.window_get_mode(), "size": DisplayServer.window_get_size(),
			"vsync": DisplayServer.window_get_vsync_mode(), "max_fps": Engine.max_fps}
	# ① 냉 discover
	var cold: Dictionary = _discover_once("cold")
	if not _failed.is_empty():
		return
	_stats["discover_cold"] = cold
	# ② 제품 셸 부팅(저장 = 돌아온 사용자 — 묶음의 모든 월드를 끝낸 저장, 첫 실행 화면 없이 메인 메뉴)
	BenchTransition.clear_dir(BOOT_ROOT)
	var mods: Array[Dictionary] = BenchP5.list_modules(_roots)
	var done: Dictionary = {}
	for m: Dictionary in mods:
		done[String(m["id"])] = true
	var wrote: int = BenchP5.seed_save(BOOT_ROOT, int(Time.get_unix_time_from_system()), mods, done,
			func(sid: StringName) -> StringName: return TutorialDirector.seen_id(sid))
	if wrote != OK:
		_fail("bench save could not be written (%d)" % wrote)
		return
	var c0: int = Time.get_ticks_usec()
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = BOOT_ROOT
	cfg.enable_file_log = false
	cfg.module_roots = _roots
	_mark("boot_request", {"modules": _set})
	services = CompositionRoot.build(cfg, func(_code: int) -> void: pass)
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	main.set(&"auto_boot", false)
	add_child(main)
	scenes = main.call(&"scene_manager")
	var app: Node = get_tree().root.get_node_or_null(^"App")
	if app == null:
		_fail("App autoload missing")
		return
	app.call(&"boot", main, services, &"release")
	_restore_display(display)
	var t0: int = Time.get_ticks_msec()
	while not _menu_interactive():
		if Time.get_ticks_msec() - t0 > STEP_MAX_MS:
			_fail("main menu not interactive within %d ms (flow %s)" % [STEP_MAX_MS, GameState.flow_name(services.game.get_state())])
			return
		await get_tree().process_frame
	await get_tree().process_frame
	_stats["boot_ms"] = snappedf(float(Time.get_ticks_usec() - c0) / 1000.0, 0.1)
	_stats["engine_ms_at_menu"] = Time.get_ticks_msec()
	_stats["boot_outcome"] = String(app.call(&"get_boot_outcome"))
	_mark("main_menu_interactive", {"modules": _set})
	var rep: ModuleLoadReport = services.modules.get_report()
	_stats["product_registered"] = rep.count_status(&"loaded") if rep != null else -1
	_stats["product_worlds"] = services.worlds.list_worlds().size()
	# ③ 온 discover(참고)
	var warm: Dictionary = _discover_once("warm")
	if not _failed.is_empty():
		return
	_stats["discover_warm"] = warm
	_restore_display(display)
	_ready_ok = true


## 제품 조립으로 새 ModuleService를 만들어 discover_all() 한 번(머리 주석 ①③). → {ms, build_ms, registered, quarantined, worlds, report_status}
func _discover_once(label: String) -> Dictionary:
	BenchTransition.clear_dir(DISCOVER_ROOT)
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = DISCOVER_ROOT
	cfg.enable_file_log = false
	cfg.module_roots = _roots
	var b0: int = Time.get_ticks_usec()
	var s: AppServices = CompositionRoot.build(cfg, func(_code: int) -> void: pass)
	var build_ms: float = snappedf(float(Time.get_ticks_usec() - b0) / 1000.0, 0.01)
	var out: Dictionary = {"label": label, "build_ms": build_ms}
	if not s.boot_errors.is_empty():
		_fail("discover %s: composition boot error %s" % [label, String(s.boot_errors[0].code)])
		_dispose(s)
		return out
	var cat: Result = s.localization.load_core_catalogs()
	if not cat.ok:
		_fail("discover %s: core catalogs failed" % label)
		_dispose(s)
		return out
	_mark("discover_start", {"label": label, "modules": _set})
	var t0: int = Time.get_ticks_usec()
	var report: ModuleLoadReport = s.modules.discover_all()
	var ms: float = snappedf(float(Time.get_ticks_usec() - t0) / 1000.0, 0.01)
	_mark("discover_end", {"label": label, "ms": ms})
	out["ms"] = ms
	out["registered"] = report.count_status(&"loaded") if report != null else -1
	out["quarantined"] = report.count_status(&"quarantined") if report != null else -1
	out["worlds"] = s.worlds.list_worlds().size()
	out["world_ids"] = []
	for rw: RegisteredWorld in s.worlds.list_worlds():
		(out["world_ids"] as Array).append(String(rw.world.world_id))
	print("BOKO_BENCH discover label=%s modules=%s ms=%.2f build_ms=%.2f registered=%d worlds=%d" % [label, _set, ms, build_ms,
			int(out["registered"]), int(out["worlds"])])
	_dispose(s)
	return out


func _dispose(s: AppServices) -> void:
	var status: StringName = s.instance_lock.status if s.instance_lock != null else &"unavailable"
	if status == &"acquired" or status == &"acquired_stale":
		s.platform.release_instance_lock()
	if s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()
	s.dispose()


func _menu_interactive() -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.MAIN_MENU:
		return false
	var ui: UIManager = main.call(&"ui")
	return ui.top_screen_id() == &"main_menu"


func _mark(mark_name: String, args: Dictionary) -> void:
	var t: int = int(floor(float(Time.get_ticks_usec()) / 1000.0))
	_marks.append({"name": mark_name, "t_ms": t, "args": args.duplicate()})
	print("BOKO_MARK %s t=%d" % [mark_name, t])


func _restore_display(d: Dictionary) -> void:
	if DisplayServer.window_get_mode() != int(d["mode"]):
		DisplayServer.window_set_mode(int(d["mode"]))
	if int(d["mode"]) == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_size() != d["size"]:
		DisplayServer.window_set_size(d["size"])
	DisplayServer.window_set_vsync_mode(int(d["vsync"]))
	Engine.max_fps = int(d["max_fps"])


func _fail(why: String) -> void:
	_failed = why
	print("BOKO_BENCH boot bench failed: %s" % why)
