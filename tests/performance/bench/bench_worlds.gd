extends Node
## BENCH-05 `transition_cycle` **네 월드 + 리허설 견본**(P5-M — PERFORMANCE_PLAN §7.1 BENCH-05 · §8 PT-01 ①②③ · PT-02 · §10.1 P5 행).
## 벤치 실행기 `--bench=BENCH-05 --world=<module_id> [--modules=real|rehearsal]`가 이 씬을 인스턴스한다(--world가 없으면 P4 W1 축약 bench_transition).
##
## **실제(제품 길)**: P4 bench_transition과 같은 제품 셸(main.tscn + App.boot, 셸 프로필 release) · 제품 서비스(CompositionRoot.build — 프로필 bench, 저장 루트
##   user://bench/worlds/ 실행마다 비움 — MC-7) · 실제 월드 모듈(res://modules — 묶음 rehearsal이면 + sky_garden 복사본, bench_p5.gd 머리 주석) ·
##   GameManager 흐름 요청만(T5 open_world_map · T6 enter_world · T7 enter_stage · T10 next_stage · T11 leave_stage) · SceneManager 실제 전환
##   (전환 연출 길이 = 제품 1.0) · 기준 해답을 3배속으로 실제 표현과 함께 실행 → 보상(RESULT).
## 대본(한 프로세스 = 대상 월드 k 한 바퀴 — PT-01 "각 5회, 실행마다 새 프로세스"):
##   부팅 → 메인 메뉴 → 월드맵(idle 30프레임) → ① **k 첫 진입**(entry first — 이 세션의 첫 월드 진입, 리소스 캐시가 빈 상태) → 허브 1 s →
##   ② PT-02 **가장 큰 보드** 스테이지 진입(stage_enter_ms, entry first — 이 프로세스 첫 퍼즐) → 기준 해답 → 보상 → ③ 허브로(stage_exit_ms,
##   entry return — PT-01 ② 퍼즐에서 돌아온 재진입) → 허브 1 s → ④ **가장 작은 보드** 진입(entry hub) → 기준 해답 → 보상 →
##   (같은 미션에 다음 스테이지가 있으면) ⑤ 보상 → 다음 스테이지(stage_enter_ms, entry next — T10) → ⑥ 허브로(stage_exit_ms return)
##   (다음이 없으면 ④ 보상에서 바로 ⑥) → 허브 1 s → ⑦ 월드맵(map_enter_ms — 기록만, 예산 없음) → ⑧ **교차 진입**: 지도 순서 다음 월드 n
##   (world_enter_ms, entry cross, prev_world k — PT-01 ③. 정확 검사 = k 허브에 있을 때 잰 k 월드 범위 경로가 n 허브 도착 뒤 모두 has_cached 거짓)
##   → (k가 리허설 월드면) ⑨ 월드맵 → **k로 교차 진입**(prev n — 리허설 모듈로 넘어오는 진입) → 실행기 측정 창 = 마지막 허브 체류(워밍업 + 창 —
##   PT-03 월드별 허브 체류). 월드 k의 교차 진입 값은 지도 순서 앞 월드의 실행에서 나온다(W1 ← W4 — 지도 순서로 돈다).
## 지표 정의·기록 칸 = bench_transition.gd 머리 주석과 같다(transitions[] — PERFORMANCE_PLAN §7.2 · judge_perf.py pt01). 이 장면이 더하는 칸:
##   prev_world(교차 진입의 떠난 월드) · stage_cells(보드 칸 수) · pick(big|small|next) · fog(스테이지 fog_radius > 0 — D-098 안개 셰이더 첫 컴파일
##   끊김 표, PT 할 일 5) · shader_cache_files_at_start(벤치 시작 때 사용자 폴더 셰이더 캐시 파일 수 — 0이면 첫 컴파일).
## **제품 길과 다른 점(측정 때문 — 숨기지 않는다)**: ① 저장 = bench_p5.seed_save(모든 월드를 끝낸 저장 — 큰 보드 스테이지는 처음 저장에서 잠겨 있다)
##   ② 미션 수락·NPC 대화 대신 enter_stage를 직접(§1.2 시작점) ③ 퍼즐 카메라 소개는 puzzle_interactive를 잰 뒤 건너뛴다 ④ 보상 화면의 「다음」 단추
##   대신 next_stage를 직접(같은 흐름 요청 T10).

const BenchTransition := preload("res://tests/performance/bench/bench_transition.gd")
const BenchPuzzle := preload("res://tests/performance/bench/bench_puzzle.gd")
const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const SAVE_ROOT: String = "user://bench/worlds/"
const RUN_SPEED: float = 3.0
const STEP_MAX_MS: int = 30000
const RUN_MAX_MS: int = 120000
const READY_MAX_S: float = 420.0         # 한 바퀴 상한(§7.1 BENCH-05 바퀴당 600 s 안 — 런처 외부 시간 제한 600 s)
const MAP_IDLE_FRAMES: int = 30
const HUB_IDLE_MS: int = 1000
const SLOW_FRAME_MS: float = 100.0

var services: AppServices = null
var main: Node = null
var scenes: SceneManager = null
var transitions: Array[Dictionary] = []

var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _world: String = ""
var _set: String = "real"
var _ready_ok: bool = false
var _failed: String = ""
var _marks: Array[Dictionary] = []
var _display: Dictionary = {}
var _route_error: String = ""
var _track: bool = false
var _last_usec: int = -1
var _max_frame_ms: float = 0.0
var _frames_in: int = 0
var _t0_usec: int = 0
var _slow: Array[Dictionary] = []
var _prev_covered: bool = false
var _cover: Node = null
var _boot_ms: float = -1.0
var _cycle_ms: float = -1.0
var _runs: Dictionary = {}               # stage_id → 기준 해답 결과(ExecutionController 상태 이름)
var _pick: Dictionary = {}
var _order: Array[String] = []
var _window_world: String = ""
var _shader_cache0: int = -1
var _roots: PackedStringArray = PackedStringArray()


func bench_prepare(args: Dictionary) -> void:
	_quality = QualityPresets.normalize(StringName(String(args.get("quality", String(QualityPresets.DEFAULT_QUALITY)))))
	_world = String(args.get("world", ""))
	_set = BenchP5.normalize_set(String(args.get("modules", "real")))


func bench_is_ready() -> bool:
	return _ready_ok


func bench_failed() -> String:
	return _failed


func bench_ready_max_s() -> float:
	return READY_MAX_S


func bench_transitions() -> Array[Dictionary]:
	return transitions.duplicate(true)


func bench_marks() -> Array[Dictionary]:
	return _marks.duplicate(true)


func bench_stats() -> Dictionary:
	return {"cycle": "p5_worlds", "world_id": _world, "modules": _set, "module_roots": Array(_roots), "world_order": _order.duplicate(),
			"pick": _pick.duplicate(), "reference_runs": _runs.duplicate(), "transitions": transitions.size(), "all_ok": _all_ok(),
			"boot_ms": _boot_ms, "cycle_ms": _cycle_ms, "window_world": _window_world,
			"registered": services.modules.get_report().count_status(&"loaded") if services != null and services.modules.get_report() != null else -1,
			"transition_time_scale": scenes.transition_time_scale if scenes != null else -1.0,
			"shader_cache_files_at_start": _shader_cache0, "failed": _failed}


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
	_run_cycle.call_deferred()


func _process(_delta: float) -> void:
	if not _track:
		return
	var now: int = Time.get_ticks_usec()
	var covered: bool = _cover != null and is_instance_valid(_cover) and bool(_cover.call(&"is_covered"))
	if _last_usec >= 0:
		var dt: float = float(now - _last_usec) / 1000.0
		_max_frame_ms = maxf(_max_frame_ms, dt)
		_frames_in += 1
		if dt > SLOW_FRAME_MS:
			_slow.append({"at_ms": snappedf(float(now - _t0_usec) / 1000.0, 0.1), "ms": snappedf(dt, 0.1), "covered_before": _prev_covered})
	_prev_covered = covered
	_last_usec = now


# ------------------------------------------------------------------------------------------------ 대본
func _run_cycle() -> void:
	var c0: int = Time.get_ticks_usec()
	_display = {"mode": DisplayServer.window_get_mode(), "size": DisplayServer.window_get_size(),
			"vsync": DisplayServer.window_get_vsync_mode(), "max_fps": Engine.max_fps}
	_shader_cache0 = BenchP5.shader_cache_files()
	if _world.is_empty():
		_fail("--world=<module_id> is required")
		return
	BenchTransition.clear_dir(SAVE_ROOT)
	_roots = BenchP5.module_roots(_set)
	var mods: Array[Dictionary] = BenchP5.list_modules(_roots)
	var done: Dictionary = {}
	for m: Dictionary in mods:
		done[String(m["id"])] = true
	var wrote: int = BenchP5.seed_save(SAVE_ROOT, int(Time.get_unix_time_from_system()), mods, done,
			func(sid: StringName) -> StringName: return TutorialDirector.seen_id(sid))
	if wrote != OK:
		_fail("bench save could not be written (%d)" % wrote)
		return
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = SAVE_ROOT
	cfg.enable_file_log = false
	cfg.module_roots = _roots
	services = CompositionRoot.build(cfg, func(_code: int) -> void: pass)
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	main.set(&"auto_boot", false)
	add_child(main)
	scenes = main.call(&"scene_manager")
	scenes.transition_failed.connect(_on_transition_failed)
	var app: Node = get_tree().root.get_node_or_null(^"App")
	if app == null:
		_fail("App autoload missing")
		return
	app.call(&"boot", main, services, &"release")
	_restore_display()
	_cover = BenchTransition.find_cover(main.call(&"overlay_root") as Node)
	if not await _settle():
		_fail("shell did not become idle after boot")
		return
	_boot_ms = _ms_since(c0)
	if String(app.call(&"get_boot_outcome")) != "started":
		_fail("boot outcome %s" % String(app.call(&"get_boot_outcome")))
		return
	for rw: RegisteredWorld in services.worlds.list_worlds():
		_order.append(String(rw.world.world_id))
	_order.sort_custom(func(a: String, b: String) -> bool:
		return services.worlds.get_world(StringName(a)).world.map_order < services.worlds.get_world(StringName(b)).world.map_order)
	if not services.modules.is_available(StringName(_world)):
		_fail("world module not available: %s" % _world)
		return
	var nxt: String = BenchP5.next_world(_order, _world)
	if nxt.is_empty():
		_fail("no other world for the cross entry (registered %s)" % str(_order))
		return
	services.settings.set_value(&"display", &"quality", String(_quality))
	services.settings.set_value(&"gameplay", &"execution_speed", RUN_SPEED)
	_restore_display()
	if not services.game.open_world_map().ok or not await _settle() or services.game.get_state() != GameState.Flow.WORLD_MAP:
		_fail("world map not reached (flow %s)" % GameState.flow_name(services.game.get_state()))
		return
	await _frames(MAP_IDLE_FRAMES)
	var wk: StringName = StringName(_world)
	# ① k 첫 진입
	if not await _step_world(wk, "first", &"", PackedStringArray()):
		return
	await _wait_ms(HUB_IDLE_MS)
	_pick = BenchP5.pick_stages(services.worlds.list_stages(wk))
	if String(_pick["big"]).is_empty() or String(_pick["small"]).is_empty():
		_fail("stage pick failed: %s" % str(_pick))
		return
	# ②③ 가장 큰 보드
	if not await _step_stage(wk, StringName(String(_pick["big"])), "first", "big"):
		return
	await _run_reference(StringName(String(_pick["big"])))
	if not await _step_exit(wk, StringName(String(_pick["big"])), "big"):
		return
	await _wait_ms(HUB_IDLE_MS)
	# ④⑤⑥ 가장 작은 보드(+ 보상 → 다음 스테이지)
	var small: StringName = StringName(String(_pick["small"]))
	if not await _step_stage(wk, small, "hub", "small"):
		return
	await _run_reference(small)
	var after_small: StringName = small
	var nid: StringName = services.missions.next_stage_in_mission(small) if services.missions != null else &""
	_pick["small_next"] = String(nid)
	if nid != &"" and services.game.get_state() == GameState.Flow.RESULT:
		if not await _step_next(wk, nid):
			return
		after_small = nid
	if not await _step_exit(wk, after_small, "next" if after_small != small else "small"):
		return
	await _wait_ms(HUB_IDLE_MS)
	# ⑦⑧ 월드맵 → 지도 순서 다음 월드(교차)
	var k_paths: PackedStringArray = services.assets.list_scope(AssetLoaderPort.world_scope(wk))
	if not await _step_map(wk, k_paths):
		return
	await _frames(MAP_IDLE_FRAMES)
	if not await _step_world(StringName(nxt), "cross", wk, k_paths):
		return
	_window_world = nxt
	# ⑨ 리허설 월드면 k로 다시 교차 진입(리허설 모듈로 넘어오는 진입)
	if _world == BenchP5.REHEARSAL_ID:
		await _wait_ms(HUB_IDLE_MS)
		var n_paths: PackedStringArray = services.assets.list_scope(AssetLoaderPort.world_scope(StringName(nxt)))
		if not await _step_map(StringName(nxt), n_paths):
			return
		await _frames(MAP_IDLE_FRAMES)
		if not await _step_world(wk, "cross", StringName(nxt), n_paths):
			return
		_window_world = _world
	_cycle_ms = _ms_since(c0)
	_restore_display()
	_ready_ok = true


func _step_world(world: StringName, entry: String, prev: StringName, prev_paths: PackedStringArray) -> bool:
	var rec: Dictionary = await _measure("world_enter", "world_enter_ms", entry, world, &"", prev, prev_paths,
			func() -> Result: return services.game.enter_world(world), _hub_interactive.bind(world))
	if not bool(rec["ok"]):
		_fail("world_enter %s %s: %s" % [String(world), entry, String(rec["note"])])
	return bool(rec["ok"])


func _step_stage(world: StringName, stage: StringName, entry: String, pick: String) -> bool:
	var rec: Dictionary = await _measure("stage_enter", "stage_enter_ms", entry, world, stage, &"", PackedStringArray(),
			func() -> Result: return services.game.enter_stage(stage), _puzzle_interactive.bind(stage), pick)
	if not bool(rec["ok"]):
		_fail("stage_enter %s: %s" % [String(stage), String(rec["note"])])
	return bool(rec["ok"])


func _step_next(world: StringName, stage: StringName) -> bool:
	var rec: Dictionary = await _measure("stage_enter", "stage_enter_ms", "next", world, stage, &"", PackedStringArray(),
			func() -> Result: return services.game.next_stage(), _puzzle_interactive.bind(stage), "next")
	if not bool(rec["ok"]):
		_fail("next_stage %s: %s" % [String(stage), String(rec["note"])])
	return bool(rec["ok"])


func _step_exit(world: StringName, stage: StringName, pick: String) -> bool:
	var rec: Dictionary = await _measure("world_enter", "stage_exit_ms", "return", world, stage, &"", PackedStringArray(),
			func() -> Result: return services.game.leave_stage(Route.Kind.HUB), _hub_interactive.bind(world), pick)
	if not bool(rec["ok"]):
		_fail("stage_exit %s: %s" % [String(stage), String(rec["note"])])
	return bool(rec["ok"])


func _step_map(from_world: StringName, from_paths: PackedStringArray) -> bool:
	var rec: Dictionary = await _measure("world_map", "map_enter_ms", "from_hub", from_world, &"", from_world, from_paths,
			func() -> Result: return services.game.open_world_map(), _map_idle)
	if not bool(rec["ok"]):
		_fail("world_map from %s: %s" % [String(from_world), String(rec["note"])])
	return bool(rec["ok"])


## 전환 하나(bench_transition._measure와 같은 셈 — 시작 = 흐름 요청 호출 직전, 끝 = 도착 조건이 처음 참인 프레임의 다음 프레임).
## prev_world·prev_paths = 떠나는 월드와 그 월드 범위 경로(교차 진입·월드맵 — 도착 뒤 has_cached 거짓이어야, PT-01 정확 기준)
func _measure(kind: String, metric: String, entry: String, world: StringName, stage: StringName, prev_world: StringName,
		prev_paths: PackedStringArray, request: Callable, interactive: Callable, pick: String = "") -> Dictionary:
	var rec: Dictionary = {"kind": kind, "metric": metric, "world": String(world), "entry": entry, "ms": null, "ok": false,
			"stale_cached": [], "stale_checked": 0, "core_reloads": 0, "note": ""}
	if stage != &"":
		rec["stage"] = String(stage)
		var st: StageDefinition = services.worlds.get_stage(stage)
		rec["stage_cells"] = BenchP5.board_cells(st)
		rec["fog"] = st != null and st.fog_radius() > 0
	if pick != "":
		rec["pick"] = pick
	if prev_world != &"":
		rec["prev_world"] = String(prev_world)
	var core_paths: PackedStringArray = services.assets.list_scope(AssetLoaderPort.SCOPE_CORE)
	var counts0: Dictionary = services.assets.get_load_counts()
	rec["before"] = BenchTransition.checkpoint()
	var req_name: String = metric.trim_suffix("_ms") + "_request"
	var margs: Dictionary = {"world": String(world), "entry": entry}
	if stage != &"":
		margs["stage"] = String(stage)
	_mark(req_name, margs)
	_route_error = ""
	_max_frame_ms = 0.0
	_frames_in = 0
	_last_usec = -1
	_slow = []
	_prev_covered = false
	_track = true
	var t0: int = Time.get_ticks_usec()
	_t0_usec = t0
	var res: Result = request.call()
	if not res.ok:
		_track = false
		rec["note"] = "request rejected: %s" % (String(res.error.code) if res.error != null else "?")
		transitions.append(rec)
		return rec
	var route: Route = res.value as Route
	rec["route_transition"] = String(route.transition) if route != null else ""
	rec["cover_nominal_ms"] = BenchTransition.cover_nominal_ms(route, scenes.transition_time_scale)
	var deadline: int = Time.get_ticks_msec() + STEP_MAX_MS
	var arrived: bool = false
	while true:
		if bool(interactive.call()):
			arrived = true
			break
		if not _route_error.is_empty() or Time.get_ticks_msec() > deadline:
			break
		await get_tree().process_frame
	if arrived:
		await get_tree().process_frame
	var t1: int = Time.get_ticks_usec()
	_track = false
	rec["ok"] = arrived
	rec["ms"] = snappedf(float(t1 - t0) / 1000.0, 0.1) if arrived else null
	rec["max_frame_ms"] = snappedf(_max_frame_ms, 0.1)
	rec["frames"] = _frames_in
	rec["slow_frames"] = _slow.duplicate(true)
	var uncovered_slow: int = 0
	for sf: Dictionary in _slow:
		uncovered_slow += 0 if bool(sf["covered_before"]) else 1
	rec["slow_frames_uncovered"] = uncovered_slow if _cover != null else null
	if not arrived:
		rec["note"] = _route_error if not _route_error.is_empty() else "not interactive within %d ms (flow %s, top %s)" % [STEP_MAX_MS,
				GameState.flow_name(services.game.get_state()), String((main.call(&"ui") as UIManager).top_screen_id())]
	else:
		var done_name: String = "puzzle_interactive" if metric == "stage_enter_ms" else ("map_interactive" if kind == "world_map" else "hub_interactive")
		_mark(done_name, margs)
	if kind == "world_enter":
		var hub: WorldHubController = scenes.get_current_content() as WorldHubController
		rec["entry_ui"] = String(hub.get_busy()) if hub != null else ""
	var stale: Array = []
	for p: String in prev_paths:
		if ResourceLoader.has_cached(p):
			stale.append(p)
	rec["stale_cached"] = stale
	rec["stale_checked"] = prev_paths.size()
	var counts1: Dictionary = services.assets.get_load_counts()
	var reloads: int = 0
	for p2: String in core_paths:
		reloads += maxi(0, int(counts1.get(p2, 0)) - int(counts0.get(p2, 0)))
	rec["core_reloads"] = reloads
	rec["core_paths_checked"] = core_paths.size()
	rec["stage_scope_after"] = services.assets.list_scope(AssetLoaderPort.SCOPE_STAGE).size()
	rec["world_scope_after"] = services.assets.list_scope(AssetLoaderPort.world_scope(world)).size()
	rec["after"] = BenchTransition.checkpoint()
	transitions.append(rec)
	print("BOKO_BENCH transition metric=%s world=%s entry=%s stage=%s ok=%s ms=%s max_frame_ms=%s slow=%d slow_uncovered=%s core_reloads=%d stale=%d/%d" % [
			metric, String(world), entry, String(stage), str(arrived), str(rec["ms"]), str(rec["max_frame_ms"]), _slow.size(),
			str(rec["slow_frames_uncovered"]), reloads, stale.size(), prev_paths.size()])
	return rec


func _hub_interactive(world: StringName) -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.HUB:
		return false
	if services.game.get_current_world_id() != world:
		return false
	var hub: WorldHubController = scenes.get_current_content() as WorldHubController
	if hub == null or hub.get_player() == null:
		return false
	return hub.get_player().is_input_enabled() or hub.get_busy() != &""


func _puzzle_interactive(stage: StringName) -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.PUZZLE:
		return false
	var session: StageSession = services.stage_manager.get_session()
	if session == null or session.stage == null or session.stage.stage_id != stage:
		return false
	var ui: UIManager = main.call(&"ui")
	return ui.top_screen_id() == &"coding_editor" and ui.get_top_screen() is CodingEditorScreen


func _map_idle() -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.WORLD_MAP:
		return false
	return (main.call(&"ui") as UIManager).top_screen_id() == &"world_map"


## 기준 해답(★3)을 3배속으로 실행 → 보상(RESULT)까지. 측정 값에 들지 않는다(전환 사이 준비)
func _run_reference(stage_id: StringName) -> void:
	var ui: UIManager = main.call(&"ui")
	var screen: CodingEditorScreen = ui.get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = scenes.get_current_content() as PuzzleStage
	if screen == null or stage == null:
		_runs[String(stage_id)] = "no puzzle screen"
		return
	stage.get_camera_rig().skip_intro()
	var program: Dictionary = BenchTransition.reference_program(services.worlds.get_stage(stage_id))
	if program.is_empty():
		_runs[String(stage_id)] = "no reference solution"
		return
	var put: Result = BenchPuzzle.set_program(services.stage_manager.get_session(), program)
	if not put.ok:
		_runs[String(stage_id)] = "program: %s" % put.error.message
		return
	await _frames(2)
	screen.control_bar.run_button.pressed.emit()
	var t0: int = Time.get_ticks_msec()
	var reached: bool = false
	while Time.get_ticks_msec() - t0 < RUN_MAX_MS:
		if services.game.get_state() == GameState.Flow.RESULT:
			reached = true
			break
		var c: ExecutionController = screen.get_controller() if is_instance_valid(screen) else null
		if c != null and c.get_state() == ExecutionController.State.FAILED:
			break
		await get_tree().process_frame
	var ctl: ExecutionController = screen.get_controller() if is_instance_valid(screen) else null
	var state: String = String(ExecutionController.State.keys()[ctl.get_state()]) if ctl != null else "screen gone"
	_runs[String(stage_id)] = ("RESULT " if reached else "") + state + " %.1fs" % (float(Time.get_ticks_msec() - t0) / 1000.0)
	await _frames(10)


# ------------------------------------------------------------------------------------------------
func _all_ok() -> bool:
	if transitions.size() < 6:
		return false
	for t: Dictionary in transitions:
		if not bool(t["ok"]):
			return false
	return true


func _on_transition_failed(route: Route, _gen: int, error: BokoError) -> void:
	_route_error = "transition failed %s: %s" % [Route.kind_name(route.kind), String(error.code) if error != null else "?"]


func _mark(mark_name: String, args: Dictionary) -> void:
	var t: int = int(floor(float(Time.get_ticks_usec()) / 1000.0))
	_marks.append({"name": mark_name, "t_ms": t, "args": args.duplicate()})
	var kv: PackedStringArray = PackedStringArray()
	for k: Variant in args.keys():
		kv.append("%s=%s" % [String(k), str(args[k])])
	print("BOKO_MARK %s t=%d %s" % [mark_name, t, " ".join(kv)])


func _settle() -> bool:
	var t0: int = Time.get_ticks_msec()
	while services.game.is_transitioning() or scenes.is_transitioning():
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > STEP_MAX_MS:
			return false
	await _frames(2)
	return true


func _frames(n: int) -> void:
	for i: int in range(n):
		await get_tree().process_frame


func _wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame


static func _ms_since(usec0: int) -> float:
	return snappedf(float(Time.get_ticks_usec() - usec0) / 1000.0, 0.1)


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
	print("BOKO_BENCH worlds cycle failed: %s" % why)
