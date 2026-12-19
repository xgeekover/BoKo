extends Node
## BENCH-04 `menu` — 메인 메뉴 머묾(P7-K — PERFORMANCE_PLAN v0.6.0 §7.1 BENCH-04 · PT-04 · PT-06 · 예산 SC-MENU).
## 벤치 실행기 `--bench=BENCH-04`가 이 씬을 인스턴스한다(결과 `settings.content = "scene:res://tests/performance/bench/bench_menu.tscn"`).
##
## **실제(제품 길)**: bench_boot.gd ②와 같은 제품 셸 부팅 — 제품 서비스(CompositionRoot.build — 프로필 bench, 저장 루트 user://bench/menu/ 실행마다
##   비움 — MC-7) · main.tscn + App.boot(셸 프로필 release) · 실제 모듈(res://modules — 묶음 real). 저장 = **돌아온 사용자**(bench_p5.seed_save — 네 월드를
##   모두 끝낸 저장, 첫 실행 화면 없이 메인 메뉴: BENCH-08과 같은 저장).
## 대본: 부팅 → 메인 메뉴가 **입력 가능**(흐름 MAIN_MENU · 전환 끝 · 맨 위 화면 main_menu)해진 뒤 2프레임 → 준비(실행기 워밍업 + 측정 창 시작).
##   측정 창 동안 이 장면은 아무것도 하지 않는다 — 입력 · 커서 움직임 없음(결정적), 배경 섬 연출(MenuBackdrop)은 제품 그대로.
## 품질: 메인 메뉴 배경은 루트 뷰포트에 그린다(제품 메뉴는 품질 프리셋을 따로 걸지 않는다) — 실행기가 시작 때 루트 뷰포트에 건 QualityPresets 값이 그대로
##   쓰인다(결과 settings.quality_applied). 설정 display.quality도 같은 값으로 맞춰 둔다(설정 화면 값과 어긋나지 않게).
## **제품 길과 다른 점(측정 때문 — 숨기지 않는다)**: ① 저장 = 벤치가 쓴 돌아온 사용자 저장 ② 셸 부팅을 실행기 장면 안에서(App 자동 부팅 끔 — bench_boot와 같다)
##   ③ **업적 미리 정산**(settle_achievements): seed_save 저장에는 업적이 비어 있어 부팅 때 업적 10개가 한꺼번에 열리고(evaluate_achievements_after_load)
##   메인 메뉴에 토스트 10개가 줄지어 뜬다(M4 headless 실측 — 메뉴 준비 때 대기 10). 실제 돌아온 사용자는 이 업적을 이미 저장에 갖고 있으므로, 제품 부팅
##   전에 같은 저장으로 서비스를 한 번 만들어 App.boot와 같은 차례(카탈로그 → 설정 → 모듈 → 저장 → 업적 정산 → 저장 쓰기)만 돌리고 버린다. 그래서 측정 창에
##   토스트가 없다(결과 toasts_at_ready). BENCH-08(bench_boot)은 이 정산을 하지 않는다 — 저장이 같지 않다(부팅 시간에는 업적 저장 한 번이 들어 있다).

const BenchTransition := preload("res://tests/performance/bench/bench_transition.gd")
const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const SAVE_ROOT: String = "user://bench/menu/"
const STEP_MAX_MS: int = 30000
const READY_MAX_S: float = 90.0

var services: AppServices = null
var main: Node = null
var scenes: SceneManager = null

var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _ready_ok: bool = false
var _failed: String = ""
var _marks: Array[Dictionary] = []
var _stats: Dictionary = {}
var _display: Dictionary = {}
var _roots: PackedStringArray = PackedStringArray()


func bench_prepare(args: Dictionary) -> void:
	_quality = QualityPresets.normalize(StringName(String(args.get("quality", String(QualityPresets.DEFAULT_QUALITY)))))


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
	out["cycle"] = "p7_menu"
	out["save"] = "returning_user"
	out["module_roots"] = Array(_roots)
	out["top_screen_at_end"] = String((main.call(&"ui") as UIManager).top_screen_id()) if main != null and is_instance_valid(main) else ""
	out["toasts_at_end"] = (main.call(&"ui") as UIManager).get_toast_queue_size() if main != null and is_instance_valid(main) else -1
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
	_display = {"mode": DisplayServer.window_get_mode(), "size": DisplayServer.window_get_size(),
			"vsync": DisplayServer.window_get_vsync_mode(), "max_fps": Engine.max_fps}
	_roots = BenchP5.module_roots("real")
	BenchTransition.clear_dir(SAVE_ROOT)
	var mods: Array[Dictionary] = BenchP5.list_modules(_roots)
	var done: Dictionary = {}
	for m: Dictionary in mods:
		done[String(m["id"])] = true
	var wrote: int = BenchP5.seed_save(SAVE_ROOT, int(Time.get_unix_time_from_system()), mods, done,
			func(sid: StringName) -> StringName: return TutorialDirector.seen_id(sid))
	if wrote != OK:
		_fail("bench save could not be written (%d)" % wrote)
		return
	var settled: int = settle_achievements(SAVE_ROOT, _roots)
	_stats["achievements_settled"] = settled
	var c0: int = Time.get_ticks_usec()
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = SAVE_ROOT
	cfg.enable_file_log = false
	cfg.module_roots = _roots
	_mark("boot_request", {})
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
	_restore_display()
	var t0: int = Time.get_ticks_msec()
	while not _menu_interactive():
		if Time.get_ticks_msec() - t0 > STEP_MAX_MS:
			_fail("main menu not interactive within %d ms (flow %s)" % [STEP_MAX_MS, GameState.flow_name(services.game.get_state())])
			return
		await get_tree().process_frame
	services.settings.set_value(&"display", &"quality", String(_quality))
	await get_tree().process_frame
	await get_tree().process_frame
	_stats["boot_ms"] = snappedf(float(Time.get_ticks_usec() - c0) / 1000.0, 0.1)
	_stats["boot_outcome"] = String(app.call(&"get_boot_outcome"))
	var rep: ModuleLoadReport = services.modules.get_report()
	_stats["product_registered"] = rep.count_status(&"loaded") if rep != null else -1
	_stats["product_worlds"] = services.worlds.list_worlds().size()
	_stats["quality_setting"] = String(services.settings.get_settings().get_value("display", "quality"))
	_stats["toasts_at_ready"] = (main.call(&"ui") as UIManager).get_toast_queue_size()
	_mark("main_menu_interactive", {})
	if String(_stats["boot_outcome"]) != "started":
		_fail("boot outcome %s" % String(_stats["boot_outcome"]))
		return
	_restore_display()
	_ready_ok = true


## 업적 미리 정산(머리 주석 ③ — bench_hub 실제 월드 허브 모드도 쓴다): save_root 저장으로 제품 서비스를 한 번 만들어 App.boot 차례(Core 카탈로그 →
## 설정 → 모듈 discover → 저장 불러오기 → evaluate_achievements_after_load — 새 업적이 있으면 저장 한 번)를 돌리고 버린다. → 새로 열린 업적 수(-1 = 실패)
static func settle_achievements(save_root: String, roots: PackedStringArray) -> int:
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = save_root
	cfg.enable_file_log = false
	cfg.module_roots = roots
	var s: AppServices = CompositionRoot.build(cfg, func(_code: int) -> void: pass)
	var n: int = -1
	if s.boot_errors.is_empty() and s.localization.load_core_catalogs().ok:
		s.settings.load_or_default()
		s.modules.discover_all()
		s.save.load_or_create()
		n = s.progression.evaluate_achievements_after_load().size() if s.progression != null else -1
	var status: StringName = s.instance_lock.status if s.instance_lock != null else &"unavailable"
	if status == &"acquired" or status == &"acquired_stale":
		s.platform.release_instance_lock()
	if s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()
	s.dispose()
	return n


func _menu_interactive() -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.MAIN_MENU:
		return false
	var ui: UIManager = main.call(&"ui")
	return ui.top_screen_id() == &"main_menu"


func _mark(mark_name: String, args: Dictionary) -> void:
	var t: int = int(floor(float(Time.get_ticks_usec()) / 1000.0))
	_marks.append({"name": mark_name, "t_ms": t, "args": args.duplicate()})
	print("BOKO_MARK %s t=%d" % [mark_name, t])


func _restore_display() -> void:
	if _display.is_empty():
		return
	if DisplayServer.window_get_mode() != int(_display["mode"]):
		DisplayServer.window_set_mode(int(_display["mode"]))
	if int(_display["mode"]) == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_size() != _display["size"]:
		DisplayServer.window_set_size(_display["size"])
	DisplayServer.window_set_vsync_mode(int(_display["vsync"]))
	Engine.max_fps = int(_display["max_fps"])


func _fail(why: String) -> void:
	_failed = why
	print("BOKO_BENCH menu bench failed: %s" % why)
