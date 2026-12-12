extends Node
## BENCH-03 `world_map_full`(P5-M — PERFORMANCE_PLAN §7.1 BENCH-03 · §8 PT-04 · 예산 SC-MAP §5.1). 벤치 실행기 `--bench=BENCH-03`.
## 실제 = 제품 셸(main.tscn + App.boot, 셸 프로필 release) + 제품 월드맵 화면(WorldMapScreen — 섬 이름표·카드·◀▶ 쪽 넘김 · WorldMap3D 섬 자동 배치)
##   + 모듈 묶음 map(bench_p5.gd 머리 주석 — 실제 4개 월드 + 견본 4개 perf_map_a~d = **섬 8개**). 저장 = 실제 4개 월드를 끝내고 견본 4개는 열림만
##   (bench_p5.seed_save — 월드맵에 끝낸 섬 4 + 새 섬 4). 견본은 map_anchor가 없다 → 자동 배치(MODULE_SYSTEM §10.2).
## 대본: 부팅 → 메인 메뉴 → T5 open_world_map → 월드맵 입력 가능(map_interactive 표식) → 실행기 측정 창. 측정 창 동안(bench_animate)
##   SELECT_EVERY_S마다 지도 순서대로 다음 섬을 고른다(WorldMapScreen.select_world — 이름표 누름·섬 클릭과 같은 공개 길). 다른 쪽의 섬을 고르면
##   화면이 쪽을 넘긴다(Compact 4개/쪽 · Regular 6개/쪽 — 창 크기로 정해진다: 논리 크기 < 1760×900 = Compact). 쪽 넘김 수를 센다.
## **썸네일**: 제품 월드맵은 썸네일을 그리지 않는다(WorldCard.thumbnail_ref를 풀기만 — WorldMap3D는 팔레트로 절차 섬을 만든다). 계획 BENCH-03
##   "썸네일 모두 로드"(SC-MAP 메모리 "썸네일 포함")를 맞추려고 벤치가 측정 창 앞에 카드마다 thumbnail_ref를 load해 쥐고 있는다
##   (제품 밖 동작 — content_stats `thumbnails_loaded_by_bench`·`thumbnails_drawn_by_product: false`로 숨기지 않는다).
## content_stats: 섬 수·자리(Island_* 노드의 x·z — 자동 배치 확인)·쪽 크기·쪽 수·Compact 여부·등록 월드·쪽 넘김 수·map_enter_ms.

const BenchTransition := preload("res://tests/performance/bench/bench_transition.gd")
const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const SAVE_ROOT: String = "user://bench/worldmap/"
const STEP_MAX_MS: int = 30000
const READY_MAX_S: float = 90.0
const SELECT_EVERY_S: float = 2.0
const SETTLE_FRAMES: int = 30

var services: AppServices = null
var main: Node = null
var scenes: SceneManager = null

var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _ready_ok: bool = false
var _failed: String = ""
var _marks: Array[Dictionary] = []
var _stats: Dictionary = {}
var _order: Array[StringName] = []
var _screen: WorldMapScreen = null
var _last_step: int = -1
var _selects: int = 0
var _page_turns: int = 0
var _pages_seen: Dictionary = {}
var _thumbs: Array[Resource] = []
var _display: Dictionary = {}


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
	out["cycle"] = "p5_worldmap"
	out["modules"] = "map"
	out["selects"] = _selects
	out["page_turns"] = _page_turns
	out["pages_seen"] = _pages_seen.keys()
	out["failed"] = _failed
	return out


## 측정 창 대본(머리 주석): t = 측정 창 시작 뒤 초(워밍업 중 음수)
func bench_animate(t: float) -> void:
	if not _ready_ok or t < 0.0 or _order.is_empty() or _screen == null or not is_instance_valid(_screen):
		return
	var step: int = int(floor(t / SELECT_EVERY_S))
	if step == _last_step:
		return
	_last_step = step
	var page0: int = _screen.get_page()
	var id: StringName = _order[(step + 1) % _order.size()]
	_screen.select_world(id)
	_selects += 1
	var page1: int = _screen.get_page()
	_pages_seen[page1] = true
	if page1 != page0:
		_page_turns += 1
		print("BOKO_MARK map_page t=%d page=%d world=%s" % [Time.get_ticks_msec(), page1, String(id)])


func bench_cleanup() -> void:
	_ready_ok = false
	_thumbs.clear()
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
	BenchTransition.clear_dir(SAVE_ROOT)
	var roots: PackedStringArray = BenchP5.module_roots("map")
	var mods: Array[Dictionary] = BenchP5.list_modules(roots)
	var done: Dictionary = {}
	for m: Dictionary in mods:
		if String(m["root"]) == BenchP5.REAL_ROOT:
			done[String(m["id"])] = true
	var wrote: int = BenchP5.seed_save(SAVE_ROOT, int(Time.get_unix_time_from_system()), mods, done,
			func(sid: StringName) -> StringName: return TutorialDirector.seen_id(sid))
	if wrote != OK:
		_fail("bench save could not be written (%d)" % wrote)
		return
	_stats["module_roots"] = Array(roots)
	_stats["worlds_done"] = done.keys()
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = SAVE_ROOT
	cfg.enable_file_log = false
	cfg.module_roots = roots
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
	if not await _settle():
		_fail("shell did not become idle after boot")
		return
	services.settings.set_value(&"display", &"quality", String(_quality))
	_restore_display()
	for rw: RegisteredWorld in services.worlds.list_worlds():
		_order.append(rw.world.world_id)
	_stats["registered_worlds"] = _order.map(func(x: StringName) -> String: return String(x))
	var t0: int = Time.get_ticks_usec()
	_mark("map_enter_request", {})
	if not services.game.open_world_map().ok:
		_fail("open_world_map rejected")
		return
	var deadline: int = Time.get_ticks_msec() + STEP_MAX_MS
	while not _map_interactive():
		if Time.get_ticks_msec() > deadline:
			_fail("world map not interactive (flow %s)" % GameState.flow_name(services.game.get_state()))
			return
		await get_tree().process_frame
	await get_tree().process_frame
	_stats["map_enter_ms"] = snappedf(float(Time.get_ticks_usec() - t0) / 1000.0, 0.1)
	_mark("map_interactive", {})
	_screen = (main.call(&"ui") as UIManager).get_top_screen() as WorldMapScreen
	for i: int in range(SETTLE_FRAMES):
		await get_tree().process_frame               # 섬 3D 붙이기(_attach_map은 지연 호출)·이름표 맞춤이 끝나게
	var islands: Array[Node] = main.find_children("Island_*", "Node3D", true, false)
	var places: Array = []
	for n: Node in islands:
		var p: Vector3 = (n as Node3D).global_position
		places.append({"id": String(n.name).trim_prefix("Island_"), "x": snappedf(p.x, 0.01), "z": snappedf(p.z, 0.01),
				"visible": (n as Node3D).is_visible_in_tree()})
	_stats["islands"] = islands.size()
	_stats["island_places"] = places
	_stats["entries"] = _screen.get_entries().size() if _screen != null else -1
	_stats["page_size"] = _screen.page_size() if _screen != null else -1
	_stats["compact"] = _stats["page_size"] == WorldMapScreen.PAGE_SIZE_COMPACT
	_stats["pages"] = int(ceil(float(_stats["entries"]) / float(maxi(1, int(_stats["page_size"])))))
	_stats["first_page_ids"] = (_screen.get_card_world_ids() if _screen != null else []).map(func(x: StringName) -> String: return String(x))
	var thumbs: Array = []
	for card: WorldCard in services.world_manager.list_world_cards():
		var ref: String = card.thumbnail_ref
		var res: Resource = load(ref) if not ref.is_empty() and ResourceLoader.exists(ref) else null
		if res != null:
			_thumbs.append(res)
		var tex := res as Texture2D
		thumbs.append({"world": String(card.world_id), "loaded": res != null,
				"size": [tex.get_width(), tex.get_height()] if tex != null else []})
	_stats["thumbnails"] = thumbs
	_stats["thumbnails_loaded_by_bench"] = _thumbs.size()
	_stats["thumbnails_drawn_by_product"] = false
	_stats["checkpoint_ready"] = BenchTransition.checkpoint()
	_pages_seen[_screen.get_page() if _screen != null else 0] = true
	if islands.size() < 8:
		_fail("expected 8 islands, got %d (registered %s)" % [islands.size(), str(_stats["registered_worlds"])])
		return
	_restore_display()
	_ready_ok = true


func _map_interactive() -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.WORLD_MAP:
		return false
	return (main.call(&"ui") as UIManager).top_screen_id() == &"world_map"


func _settle() -> bool:
	var t0: int = Time.get_ticks_msec()
	while services.game.is_transitioning() or scenes.is_transitioning():
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > STEP_MAX_MS:
			return false
	for i: int in range(2):
		await get_tree().process_frame
	return true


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
	print("BOKO_BENCH worldmap bench failed: %s" % why)
