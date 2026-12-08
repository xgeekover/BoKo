extends Node
## BENCH-05 `transition_cycle` **W1 축약**(PERFORMANCE_PLAN §7.1 BENCH-05 · §10.1 P4 행 · §8 PT-01/PT-02 — P4-I2). 벤치 실행기
## `--bench=BENCH-05`가 이 씬을 인스턴스한다(늘 이 장면 — --scene=은 무시).
##
## **실제(제품 길)**: 제품 셸(main.tscn + App.boot, 셸 프로필 release) · 제품 서비스(CompositionRoot.build — 프로필 bench, 저장 루트
##   user://bench/transition/ — MC-7, 아이 저장을 건드리지 않는다) · **실제 W1 모듈**(ResModuleSource "res://modules" — adventure_island) ·
##   GameManager 흐름 요청만(T5 open_world_map · T6 enter_world · T7 enter_stage · T11 leave_stage) · SceneManager WORLD_MAP·HUB·PUZZLE 실제 전환
##   (**전환 연출 길이 = 제품 1.0** — 덮개 시간이 아이가 기다리는 시간에 든다) · 퍼즐 화면에서 기준 해답을 3배속으로 실제 표현과 함께 실행 → 보상(RESULT).
## 대본(한 프로세스 = 한 바퀴): 부팅 → 메인 메뉴 → 월드맵(idle 30프레임 = 검사점) → ① **월드 진입(첫)** `world_enter_ms` → 허브 1 s →
##   ② **스테이지 진입(첫)** `stage_enter_ms`(s01) → 기준 해답 실행 → 보상 → ③ **스테이지 나가기(돌아오기)** `stage_exit_ms` → 허브 = 실행기 측정 창
##   (워밍업 + 창 — PT-03 "허브 체류" 값). 교차 진입(다른 월드에서)은 월드가 하나라 **없다**(W1 축약 — P5 이후).
## 지표 정의(§1.2): 시작 = GameManager 요청 호출 직전 시각(Time.get_ticks_usec), 끝 = 상호작용 가능 조건이 처음 참이 된 프레임 **다음 프레임**:
##   · hub_interactive = 전환 끝(SceneManager 전환 없음 · Flow HUB) ∧ 허브 PlayerController 있음 ∧ (입력 켜짐 ∨ 진입 흐름이 대화·컷신을 열어 그 UI가
##     입력을 받음 — 그때는 `entry_ui`에 적는다)
##   · puzzle_interactive = 전환 끝 ∧ Flow PUZZLE ∧ UIManager 맨 위 화면 = 퍼즐 화면(coding_editor — 안내 카드가 덮으면 아직 아님)
## **제품 길과 다른 점(측정 때문 — 숨기지 않는다)**:
##   ① 저장 = 실행마다 비운 벤치 전용 루트에서 시작(실행마다 같은 상태 — PT-01 "실행마다 새 프로세스"). 그 위에 **제품이 남기는 같은 기록**을 공개
##      서비스로 미리 남긴다: W1 첫 진입 기록(ProgressionService.mark_world_entered — 오프닝 컷신은 이야기 시간이지 로딩이 아니다. 지표 "첫" = 이
##      프로세스에서 처음 = 리소스 캐시가 빈 세션 첫 진입, PT-01 ①)과 s01 안내 본 기록(mark_seen — 새 블록 카드·튜토리얼·첫 말풍선, Q-R1).
##   ② 미션 수락 대신 enter_stage를 직접 부른다(§1.2 정의의 시작점 = enter_stage 호출 — NPC 대화·미션 창은 재지 않는다).
##   ③ 퍼즐 카메라 소개는 puzzle_interactive를 잰 **뒤에** 건너뛴다(기준 해답 실행 시간을 줄이려고 — 측정 값에 들지 않음).
## 전환마다 기록(`transitions[]` — PERFORMANCE_PLAN §7.2 · P4-D N-D08 계약, tools/performance/judge_perf.py pt01이 읽는다):
##   {kind world_enter|stage_enter, metric world_enter_ms|stage_enter_ms|stage_exit_ms, world, stage, entry first|return, ms, ok,
##    stale_cached(이전 **월드** 전용 경로 중 ResourceLoader.has_cached 참 — 같은 월드·첫 진입은 검사 대상 0 = stale_checked 0),
##    core_reloads(전환 전 core 범위 경로의 디스크 로드 횟수 증가 합 — ResourceManager 계측, 벤치 프로필), before/after 검사점
##    {static_mib, rss_mib(ps·tasklist — 못 읽으면 null), resource_count, node_count, orphan_nodes, object_count}, max_frame_ms·frames(전환 중 프레임 —
##    첫 진입 끊김 U-AR-26), slow_frames[](SLOW_FRAME_MS 넘는 프레임마다 {at_ms 요청 뒤, ms, covered_before — 그 프레임 앞에서 덮개가 화면을 다
##    덮고 있었나(LoadingOverlay.is_covered)}) · slow_frames_uncovered(덮개 밖 끊김 수 — §5.8 "페이드 가림 구간 밖에서 frame_ms > 100 0회"),
##    route_transition·cover_nominal_ms(덮개 연출 명목 시간 = 덮기 + 걷기), entry_ui, stage_scope_after, note}
## 실행기와의 약속(bench_runner.gd): bench_is_ready()가 참이 될 때까지 측정을 시작하지 않는다(상한 bench_ready_max_s) · bench_failed() ·
##   bench_stats() → content_stats · bench_transitions() → 결과 transitions · bench_marks() → 결과 marks 앞에 · bench_cleanup().

const BenchPuzzle := preload("res://tests/performance/bench/bench_puzzle.gd")
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const MODULE_ROOT: String = "res://modules"
const WORLD_ID: StringName = &"adventure_island"
const STAGE_ID: StringName = &"adventure_island.s01"
const SAVE_ROOT: String = "user://bench/transition/"
const RUN_SPEED: float = 3.0
const STEP_MAX_MS: int = 30000           # 전환 하나의 상한(넘으면 ok=false — SceneManager 느린 로딩 경고 10 s의 3배)
const RUN_MAX_MS: int = 90000            # 기준 해답 실행 → 보상 상한
const READY_MAX_S: float = 300.0         # 한 바퀴 상한(§7.1 BENCH-05 바퀴당 600 s의 절반 — 축약)
const MAP_IDLE_FRAMES: int = 30
const HUB_IDLE_MS: int = 1000
const SLOW_FRAME_MS: float = 100.0       # §5.8 전환 중 끊김 문턱

var services: AppServices = null
var main: Node = null
var scenes: SceneManager = null
var transitions: Array[Dictionary] = []

var _quality: StringName = QualityPresets.DEFAULT_QUALITY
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
var _run_state: String = ""
var _result_flow: bool = false
var _boot_ms: float = -1.0
var _cycle_ms: float = -1.0


func bench_prepare(args: Dictionary) -> void:
	_quality = QualityPresets.normalize(StringName(String(args.get("quality", String(QualityPresets.DEFAULT_QUALITY)))))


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
	var by_metric: Dictionary = {}
	for t: Dictionary in transitions:
		by_metric[String(t["metric"])] = t["ms"]
	return {"world_id": String(WORLD_ID), "stage_id": String(STAGE_ID), "cycle": "w1_short", "transitions": transitions.size(),
			"ms": by_metric, "all_ok": _all_ok(), "boot_ms": _boot_ms, "cycle_ms": _cycle_ms,
			"transition_time_scale": scenes.transition_time_scale if scenes != null else -1.0,
			"reference_run": _run_state, "reached_result": _result_flow, "cross_entry": "not measured (one world — W1 short cycle)",
			"failed": _failed}


## 실행기가 결과를 쓴 뒤 끝내기 전에 부른다(bench_puzzle.gd와 같은 순서 — 단일 인스턴스 잠금 풀기 · App.shutdown). 두 번 불러도 안전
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
	clear_dir(SAVE_ROOT)
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = SAVE_ROOT
	cfg.enable_file_log = false
	cfg.module_roots = PackedStringArray([MODULE_ROOT])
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
	app.call(&"boot", main, services, &"release")         # 셸 프로필 release = 성능 오버레이·디버그 키 없음
	_restore_display()
	_cover = find_cover(main.call(&"overlay_root") as Node)   # SceneManager.setup(App.boot 안)이 붙인 덮개
	if not await _settle():
		_fail("shell did not become idle after boot")
		return
	_boot_ms = _ms_since(c0)
	if String(app.call(&"get_boot_outcome")) != "started":
		_fail("boot outcome %s" % String(app.call(&"get_boot_outcome")))
		return
	if not services.modules.is_available(WORLD_ID):
		_fail("W1 module not available: %s" % _module_state(WORLD_ID))
		return
	services.settings.set_value(&"display", &"quality", String(_quality))
	services.settings.set_value(&"gameplay", &"execution_speed", RUN_SPEED)
	_restore_display()                                    # 설정 변경이 창·vsync·max_fps를 설정 값으로 되돌린다 → 실행기 값(real_use 60 · headroom 0)으로
	_prepare_progress()
	# 메인 메뉴 → 월드맵(검사점: 월드맵 idle)
	if not services.game.open_world_map().ok or not await _settle() or services.game.get_state() != GameState.Flow.WORLD_MAP:
		_fail("world map not reached (flow %s)" % GameState.flow_name(services.game.get_state()))
		return
	await _frames(MAP_IDLE_FRAMES)
	# ① 월드 진입(첫)
	var w: Dictionary = await _measure("world_enter", "world_enter_ms", "first", &"",
			func() -> Result: return services.game.enter_world(WORLD_ID), _hub_interactive)
	if not bool(w["ok"]):
		_fail("world_enter: %s" % String(w["note"]))
		return
	await _wait_ms(HUB_IDLE_MS)
	# ② 스테이지 진입(첫)
	var s: Dictionary = await _measure("stage_enter", "stage_enter_ms", "first", WORLD_ID,
			func() -> Result: return services.game.enter_stage(STAGE_ID), _puzzle_interactive)
	if not bool(s["ok"]):
		_fail("stage_enter: %s" % String(s["note"]))
		return
	await _run_reference()
	# ③ 스테이지 나가기(퍼즐 → 허브 — PT-01 ② 돌아온 재진입)
	var x: Dictionary = await _measure("world_enter", "stage_exit_ms", "return", WORLD_ID,
			func() -> Result: return services.game.leave_stage(Route.Kind.HUB), _hub_interactive)
	if not bool(x["ok"]):
		_fail("stage_exit: %s" % String(x["note"]))
		return
	_cycle_ms = _ms_since(c0)
	_restore_display()
	_ready_ok = true                                       # 실행기 측정 창 = 돌아온 허브 체류


## 전환 하나를 잰다. request = GameManager 흐름 요청(Result — value = Route), interactive = 도착 조건. prev_world = 떠나는 월드(없으면 &"")
func _measure(kind: String, metric: String, entry: String, prev_world: StringName, request: Callable, interactive: Callable) -> Dictionary:
	var rec: Dictionary = {"kind": kind, "metric": metric, "world": String(WORLD_ID), "entry": entry, "ms": null, "ok": false,
			"stale_cached": [], "stale_checked": 0, "core_reloads": 0, "note": ""}
	if metric != "world_enter_ms":
		rec["stage"] = String(STAGE_ID)
	var check_prev: bool = prev_world != &"" and prev_world != WORLD_ID
	var prev_paths: PackedStringArray = services.assets.list_scope(AssetLoaderPort.world_scope(prev_world)) if check_prev \
			else PackedStringArray()
	var core_paths: PackedStringArray = services.assets.list_scope(AssetLoaderPort.SCOPE_CORE)
	var counts0: Dictionary = services.assets.get_load_counts()
	rec["before"] = checkpoint()
	var req_name: String = metric.trim_suffix("_ms") + "_request"
	_mark(req_name, {"world": String(WORLD_ID), "entry": entry} if kind == "world_enter" else {"stage": String(STAGE_ID)})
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
	rec["cover_nominal_ms"] = cover_nominal_ms(route, scenes.transition_time_scale)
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
		await get_tree().process_frame                     # 조건이 참이 된 뒤 첫 프레임(§1.2)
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
		var done_name: String = "hub_interactive" if metric != "stage_enter_ms" else "puzzle_interactive"
		_mark(done_name, {"world": String(WORLD_ID)} if done_name == "hub_interactive" else {"stage": String(STAGE_ID)})
	if kind == "world_enter":
		var hub: WorldHubController = scenes.get_current_content() as WorldHubController
		rec["entry_ui"] = String(hub.get_busy()) if hub != null else ""
	# 정확 검사(PT-01) — 시간 밖에서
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
	rec["world_scope_after"] = services.assets.list_scope(AssetLoaderPort.world_scope(WORLD_ID)).size()
	rec["after"] = checkpoint()
	transitions.append(rec)
	print("BOKO_BENCH transition metric=%s entry=%s ok=%s ms=%s max_frame_ms=%s slow=%d slow_uncovered=%s core_reloads=%d stale=%d" % [
			metric, entry, str(arrived), str(rec["ms"]), str(rec["max_frame_ms"]), _slow.size(), str(rec["slow_frames_uncovered"]), reloads,
			stale.size()])
	return rec


func _hub_interactive() -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.HUB:
		return false
	var hub: WorldHubController = scenes.get_current_content() as WorldHubController
	if hub == null or hub.get_player() == null:
		return false
	return hub.get_player().is_input_enabled() or hub.get_busy() != &""


func _puzzle_interactive() -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.PUZZLE:
		return false
	var ui: UIManager = main.call(&"ui")
	return ui.top_screen_id() == &"coding_editor" and ui.get_top_screen() is CodingEditorScreen


## 기준 해답(expect.success ∧ 별 3)을 3배속으로 실행 → 보상(RESULT)까지. 측정 값에 들지 않는다(③ 앞 준비)
func _run_reference() -> void:
	var ui: UIManager = main.call(&"ui")
	var screen: CodingEditorScreen = ui.get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = scenes.get_current_content() as PuzzleStage
	if screen == null or stage == null:
		_run_state = "no puzzle screen"
		return
	stage.get_camera_rig().skip_intro()
	var program: Dictionary = reference_program(services.worlds.get_stage(STAGE_ID))
	if program.is_empty():
		_run_state = "no reference solution"
		return
	var put: Result = BenchPuzzle.set_program(services.stage_manager.get_session(), program)
	if not put.ok:
		_run_state = "program: %s" % put.error.message
		return
	await _frames(2)
	screen.control_bar.run_button.pressed.emit()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < RUN_MAX_MS:
		if services.game.get_state() == GameState.Flow.RESULT:
			_result_flow = true
			break
		var c: ExecutionController = screen.get_controller() if is_instance_valid(screen) else null
		if c != null and c.get_state() == ExecutionController.State.FAILED:
			break
		await get_tree().process_frame
	var ctl: ExecutionController = screen.get_controller() if is_instance_valid(screen) else null
	_run_state = String(ExecutionController.State.keys()[ctl.get_state()]) if ctl != null else "screen gone"
	await _frames(10)                                      # 보상 화면이 뜬 뒤(아이가 「섬으로」를 누르는 자리)


## 제품이 남기는 같은 기록(머리 주석 ①): W1 첫 진입 · s01 안내(팔레트 블록 · 튜토리얼 · 한 단계 첫 말풍선) 본 기록
func _prepare_progress() -> void:
	var prog: ProgressionService = services.progression
	prog.mark_world_entered(WORLD_ID)
	var st: StageDefinition = services.worlds.get_stage(STAGE_ID)
	if st != null:
		var pal: Result = PaletteSpec.from_dict(st.palette)
		if pal.ok:
			for b: StringName in (pal.value as PaletteSpec).blocks:
				prog.mark_seen(&"block", b)
	prog.mark_seen(&"tip", TutorialDirector.seen_id(STAGE_ID))
	prog.mark_seen(&"tip", CodingEditorScreen.STEP_TIP_ID)


# ------------------------------------------------------------------------------------------------ 도우미(정적 — 시험이 직접 부른다)
## 셸 전환 덮개(SceneManager가 overlay_root에 붙인 LoadingOverlay — 공개 질의 is_covered). 없으면 null(끊김의 덮개 안/밖을 모름 → null로 적는다)
static func find_cover(overlay_root: Node) -> Node:
	if overlay_root == null:
		return null
	for c: Node in overlay_root.get_children():
		var sc: Script = c.get_script() as Script
		if sc != null and sc.resource_path == SceneManager.LOADING_OVERLAY_SCRIPT and c.has_method(&"is_covered"):
			return c
	return null


## 검사점: 정적 메모리·RSS·리소스·노드·고아 노드·객체 수(§1.2)
static func checkpoint() -> Dictionary:
	return {"static_mib": snappedf(float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0, 0.01), "rss_mib": rss_mib(),
			"resource_count": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
			"node_count": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			"orphan_nodes": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
			"object_count": int(Performance.get_monitor(Performance.OBJECT_COUNT))}


## 이 프로세스의 상주 메모리(MiB) — macOS·Linux `ps -o rss=`(KiB) · Windows `tasklist`의 메모리 칸(작업 집합 KiB — run_bench.ps1 WorkingSet64와
## 같은 정의). 못 읽으면 null(0이라고 쓰지 않는다)
static func rss_mib() -> Variant:
	var out: Array = []
	var pid: int = OS.get_process_id()
	var kib: int = -1
	if OS.get_name() == "Windows":
		if OS.execute("tasklist", PackedStringArray(["/FI", "PID eq %d" % pid, "/FO", "CSV", "/NH"]), out) == 0 and not out.is_empty():
			var cols: PackedStringArray = String(out[0]).strip_edges().split("\",\"")
			if cols.size() >= 5:
				kib = _digits(cols[4])
	elif OS.execute("ps", PackedStringArray(["-o", "rss=", "-p", str(pid)]), out) == 0 and not out.is_empty():
		kib = _digits(String(out[0]))
	return snappedf(float(kib) / 1024.0, 0.1) if kib > 0 else null


static func _digits(s: String) -> int:
	var d: String = ""
	for ch: String in s:
		if ch >= "0" and ch <= "9":
			d += ch
	return int(d) if not d.is_empty() else -1


## 덮개 연출 명목 시간(ms) = 덮기 + 걷기(SceneManager._duration과 같은 규칙 — UI_UX_SPEC §2.2: none 0 · tile_flip 0.8 s의 절반씩 · 그 밖 구름 와이프)
static func cover_nominal_ms(route: Route, time_scale: float) -> float:
	if route == null or time_scale <= 0.0 or route.transition == &"none":
		return 0.0
	var one: float = UiTokens.TILE_FLIP_SEC * 0.5 if route.transition == &"tile_flip" else UiTokens.WIPE_SEC
	return snappedf(2.0 * one * time_scale * 1000.0, 0.1)


## 스테이지 기준 해답 프로그램(expect.success ∧ 별 stars — 없으면 {})
static func reference_program(st: StageDefinition, stars: int = 3) -> Dictionary:
	if st == null:
		return {}
	for sol: Dictionary in st.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(e.get("success", false)) and int(e.get("stars", 0)) == stars:
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	return {}


## 벤치 전용 저장 루트 비우기(user://bench/ 아래만 — 다른 곳이면 아무것도 하지 않는다)
static func clear_dir(path: String) -> void:
	if not path.begins_with("user://bench/"):
		return
	var d: DirAccess = DirAccess.open(path)
	if d == null:
		return
	d.include_hidden = true
	for f: String in d.get_files():
		d.remove(f)
	for sub: String in d.get_directories():
		clear_dir(path.path_join(sub) + "/")
		d.remove(sub)


# ------------------------------------------------------------------------------------------------
func _all_ok() -> bool:
	if transitions.size() < 3:
		return false
	for t: Dictionary in transitions:
		if not bool(t["ok"]):
			return false
	return true


func _on_transition_failed(route: Route, _gen: int, error: BokoError) -> void:
	_route_error = "transition failed %s: %s" % [Route.kind_name(route.kind), String(error.code) if error != null else "?"]


func _module_state(id: StringName) -> String:
	var rec: ModuleRecord = services.modules.get_record(id)
	if rec == null:
		return "no record"
	var codes: Array[String] = []
	for i: ModuleIssue in rec.issues:
		codes.append(String(i.code))
	return "%s %s" % [String(ModuleRecord.State.keys()[rec.state]), str(codes)]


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
	print("BOKO_BENCH transition cycle failed: %s" % why)
