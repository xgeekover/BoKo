extends Node3D
## BENCH-02 **실제 장면** — 조립된 시험 허브(P2-D). 벤치 실행기 `--bench=BENCH-02 --scene=res://tests/performance/bench/bench_hub.tscn`이
## 이 씬을 인스턴스하고 bench_prepare(args) → 트리에 붙이기 → QualityPresets.apply(실행기) → 매 프레임 bench_animate(t)를 부른다.
## 내용: `presentation/explore/test_hub/test_hub.tscn`(충돌 지형 + P2-A 절차 소품 MultiMesh + 보코·NPC 2 절차 리그 — RigFactory가
##   Core 자산 키 표로 만든다) · 카메라 따라가기 · 이 허브 전용 InputManager(셸·App 서비스 없음 — 벤치 빌드는 저장·잠금·설정을 쓰지 않는다).
##   **효과음 없음**(셸 AudioManager가 없다 — 보고서에 적는다).
## 대본: 보코가 섬을 한 바퀴 도는 고정 경로(WAYPOINTS — 구조물·나무를 피한 길)를 달리고(Shift) 2.5 s마다 점프한다. 입력은 제품과 같은
##   InputMap 액션(Input.action_press 세기 · jump는 InputEventAction) → InputManager → PlayerController(물리)·CameraController.
##   경로는 "보코 위치 → 다음 점" 방향으로 정해지므로 물리 틱(60 Hz 고정)마다 같은 결과(결정적 — 프레임 속도와 무관한 경로).
## 위 옛 시험 허브는 **A/B 기준으로만** 남긴다(P2~P6 기록과 같은 장면끼리 비교 — PERFORMANCE_PLAN v0.6.0 §7.1 BENCH-02, Queen D-127 Q-PB-8).
##
## **실제 월드 허브 모드**(P7-K — `--bench=BENCH-02 --world=<module_id>`, 실행기가 --world면 이 장면을 고른다. 결과 content_stats.mode = "world_hub"):
##   제품 셸(main.tscn + App.boot, 셸 프로필 release) · 제품 서비스(CompositionRoot.build — 프로필 bench, 저장 루트 user://bench/hub/ 실행마다 비움 — MC-7) ·
##   실제 모듈(res://modules) · 저장 = bench_p5.seed_save(모든 월드를 끝낸 저장 — 첫 진입 연출 없음, **바람방울은 안 주움** = 8개 모두 그려짐) ·
##   흐름 요청 open_world_map → enter_world(<module_id>) → 허브 입력 가능(+ 1 s) → 준비. 측정 창 = 그 허브에서 대본.
##   대본 = 위와 같은 조향(제품 InputMap 액션 · 달리기 · 2.5 s마다 점프) + 허브 전용 경로(ROUTES — 월드 id → 바닥 점 목록, 구조물 · NPC를 피하고
##   **바람방울 마커에서 수평 2 m 넘게 떨어진 길** — 줍지 않아야 반짝이 그대로 남고 저장 쓰기 · 알림이 측정 창에 끼지 않는다). 경로가 없는 월드는
##   허브의 회복 지점(get_recovery_points) 차례를 경로로 쓴다(시험 안 한 경로 — 결과 route = "recovery_points").
##   막힘 처리: 3 s 동안 다음 점에 0.5 m도 가까워지지 않으면 그 점을 건너뛴다(stuck_skips에 센다 — 0이 아니면 경로를 고칠 일). NPC · 바람방울 반짝 ·
##   효과음(제품 AudioManager) · 허브 상태 소품은 제품 그대로. 기록(content_stats): laps · waypoints_reached · stuck_skips · bells_drawn_at_ready ·
##   bells_drawn_at_end · bells_picked · recovered(떨어져 돌아온 수) · boot_ms · enter_ms · hub_quality(허브가 건 품질 기록) · props(허브 소품 보고) ·
##   toasts_at_ready(측정 창 앞 토스트 대기 — 0이어야).
## **제품 길과 다른 점(측정 때문 — 숨기지 않는다)**: ① 저장 = 벤치가 쓴 저장 + 업적 미리 정산(bench_menu.gd 머리 주석 ③ — 부팅 때 업적 토스트 10개가
##   허브 측정 창에 끼지 않게) ② 셸 부팅을 실행기 장면 안에서 ③ 입력 = 대본이 InputMap 액션을 누른다.

const BenchTransition := preload("res://tests/performance/bench/bench_transition.gd")
const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")
const BenchMenu := preload("res://tests/performance/bench/bench_menu.gd")
const HUB_SCENE: String = "res://presentation/explore/test_hub/test_hub.tscn"
const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const SAVE_ROOT: String = "user://bench/hub/"
const STEP_MAX_MS: int = 30000
const READY_MAX_S: float = 120.0
const HUB_SETTLE_MS: int = 1000
const STUCK_S: float = 3.0
const STUCK_PROGRESS_M: float = 0.5
## 월드 허브 경로(바닥 x, z — 허브 씬 좌표). 벤치 코드라 월드 id를 쓴다(R-8은 core · presentation 규칙). 공장: 남쪽 광장 → 동쪽(게시판 · 낮은 상자 · 선반 사이) →
## 공장 앞마당(램프 사이 — 오토 앞 3.5 m) → 풍차 남쪽 → 서쪽 언덕 앞 → 남쪽. 바람방울 8개 모두에서 수평 2 m 넘게 떨어진다(시험 — test_bench_runner_smoke)
const ROUTES: Dictionary = {
	"robo_factory": [Vector2(0.0, 9.0), Vector2(9.0, 9.5), Vector2(14.0, 6.0), Vector2(10.5, 0.0), Vector2(10.0, -4.0), Vector2(0.0, -3.5),
			Vector2(-4.0, 3.0), Vector2(-12.0, 8.0), Vector2(-6.0, 12.0)],
}
const WAYPOINTS: Array[Vector3] = [Vector3(0.0, 0.0, -11.0), Vector3(14.5, 0.0, -11.0), Vector3(14.5, 0.0, 15.0),
		Vector3(-9.0, 0.0, 15.0), Vector3(-9.0, 0.0, 2.0), Vector3(0.0, 0.0, 8.0)]
const ARRIVE_RADIUS: float = 1.2
const JUMP_PERIOD_S: float = 2.5
const MOVE_ACTIONS: Array[StringName] = [&"walk_forward", &"walk_back", &"walk_left", &"walk_right"]

var hub: WorldHubController = null
var input: InputManager = null
var laps: int = 0
var services: AppServices = null
var main: Node = null
var scenes: SceneManager = null
var _target: int = 0
var _next_jump_t: float = -INF
var _jump_release: bool = false
var _timed: bool = false
# 실제 월드 허브 모드
var _world: String = ""
var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _route: Array[Vector3] = []
var _route_name: String = "test_hub"
var _ready_ok: bool = false
var _failed: String = ""
var _marks: Array[Dictionary] = []
var _stats: Dictionary = {}
var _display: Dictionary = {}
var _reached: int = 0
var _stuck_skips: Array[Dictionary] = []
var _best_dist: float = INF
var _best_t: float = 0.0
var _bells_picked: int = 0
var _recovered: int = 0


func bench_prepare(args: Dictionary) -> void:
	_world = String(args.get("world", ""))
	_quality = QualityPresets.normalize(StringName(String(args.get("quality", String(QualityPresets.DEFAULT_QUALITY)))))
	if not _world.is_empty():
		return                                                   # 실제 월드 허브 — _ready에서 셸 부팅
	_route = WAYPOINTS.duplicate()
	_ready_ok = true                                             # 옛 시험 허브는 붙자마자 준비(실행기가 바로 워밍업 — P2~P6과 같은 시간)
	input = InputManager.new()
	input.name = "BenchHubInput"
	add_child(input)
	var factory: RigFactory = RigFactory.from_key_table(_read_keys())
	hub = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(null, {"input": input, "rig_factory": factory})
	add_child(hub)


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
	out["mode"] = "world_hub" if not _world.is_empty() else "test_hub"
	out["world_id"] = _world
	out["route"] = _route_name
	out["route_points"] = _route.size()
	out["laps"] = laps
	out["waypoints_reached"] = _reached
	out["stuck_skips"] = _stuck_skips.size()
	out["stuck_at"] = _stuck_skips.duplicate(true)
	if not _world.is_empty():
		var bells: HubBells = hub.get_bells() if hub != null and is_instance_valid(hub) else null
		out["bells_drawn_at_end"] = bells.get_drawn_ids().size() if bells != null else -1
		out["bells_picked"] = _bells_picked
		out["recovered"] = _recovered
	out["failed"] = _failed
	return out


func bench_cleanup() -> void:
	_ready_ok = false
	for a: StringName in MOVE_ACTIONS:
		Input.action_release(a)
	Input.action_release(&"run")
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


func _ready() -> void:
	if not _world.is_empty():
		_run_world.call_deferred()


## t = 측정 창 시작 뒤 경과 초(워밍업 중 음수). 워밍업부터 움직여 측정 창은 이미 달리는 상태에서 시작한다
func bench_animate(t: float) -> void:
	if not _ready_ok or hub == null or not is_instance_valid(hub) or hub.get_player() == null:
		return
	if not _timed:
		_timed = true
		# 벤치 실행기(부모)의 표본기 — 플레이어 물리 처리 시간을 player_ms 계측 구간으로(PERFORMANCE_PLAN §1.2 cpu_script_ms)
		var sampler: PerfSampler = get_parent().get(&"_sampler") as PerfSampler if get_parent() != null else null
		hub.set_perf_sampler(sampler)
	if _jump_release:
		Input.parse_input_event(_jump_event(false))
		_jump_release = false
	var p: PlayerController = hub.get_player()
	var at: Vector3 = p.global_position
	var goal: Vector3 = _route[_target]
	var to := Vector3(goal.x - at.x, 0.0, goal.z - at.z)
	if to.length() <= ARRIVE_RADIUS or _stuck(t, to.length(), at):
		if to.length() <= ARRIVE_RADIUS:
			_reached += 1
		_target = (_target + 1) % _route.size()
		if _target == 0:
			laps += 1
		goal = _route[_target]
		to = Vector3(goal.x - at.x, 0.0, goal.z - at.z)
		_best_dist = to.length()
		_best_t = t
	_steer(to)
	if _next_jump_t == -INF:
		_next_jump_t = t + JUMP_PERIOD_S
	elif t >= _next_jump_t:
		_next_jump_t += JUMP_PERIOD_S
		Input.parse_input_event(_jump_event(true))
		_jump_release = true


func _exit_tree() -> void:
	bench_cleanup()


## 막힘: STUCK_S 동안 다음 점에 STUCK_PROGRESS_M도 가까워지지 않았다(실제 월드 허브만 — 옛 시험 허브는 P2~P6과 같은 동작)
func _stuck(t: float, dist: float, at: Vector3) -> bool:
	if _world.is_empty():
		return false
	if dist < _best_dist - STUCK_PROGRESS_M or _best_dist == INF:
		_best_dist = dist
		_best_t = t
		return false
	if t - _best_t < STUCK_S:
		return false
	_stuck_skips.append({"target": _target, "t": snappedf(t, 0.01), "x": snappedf(at.x, 0.01), "z": snappedf(at.z, 0.01)})
	return true


# ------------------------------------------------------------------------------------------------ 실제 월드 허브(셸 부팅)
func _run_world() -> void:
	_display = {"mode": DisplayServer.window_get_mode(), "size": DisplayServer.window_get_size(),
			"vsync": DisplayServer.window_get_vsync_mode(), "max_fps": Engine.max_fps}
	BenchTransition.clear_dir(SAVE_ROOT)
	var roots: PackedStringArray = BenchP5.module_roots("real")
	var mods: Array[Dictionary] = BenchP5.list_modules(roots)
	var done: Dictionary = {}
	for m: Dictionary in mods:
		done[String(m["id"])] = true
	var wrote: int = BenchP5.seed_save(SAVE_ROOT, int(Time.get_unix_time_from_system()), mods, done,
			func(sid: StringName) -> StringName: return TutorialDirector.seen_id(sid))
	if wrote != OK:
		_fail("bench save could not be written (%d)" % wrote)
		return
	_stats["achievements_settled"] = BenchMenu.settle_achievements(SAVE_ROOT, roots)   # 업적 토스트가 측정 창에 끼지 않게(bench_menu 머리 주석 ③)
	var c0: int = Time.get_ticks_usec()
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
	_stats["boot_ms"] = snappedf(float(Time.get_ticks_usec() - c0) / 1000.0, 0.1)
	if String(app.call(&"get_boot_outcome")) != "started":
		_fail("boot outcome %s" % String(app.call(&"get_boot_outcome")))
		return
	var wid := StringName(_world)
	if not services.modules.is_available(wid):
		_fail("world module not available: %s" % _world)
		return
	services.settings.set_value(&"display", &"quality", String(_quality))
	_restore_display()
	if not services.game.open_world_map().ok or not await _settle() or services.game.get_state() != GameState.Flow.WORLD_MAP:
		_fail("world map not reached (flow %s)" % GameState.flow_name(services.game.get_state()))
		return
	var e0: int = Time.get_ticks_usec()
	_mark("world_enter_request", {"world": _world})
	if not services.game.enter_world(wid).ok:
		_fail("enter_world refused: %s" % _world)
		return
	var t0: int = Time.get_ticks_msec()
	while not _hub_interactive(wid):
		if Time.get_ticks_msec() - t0 > STEP_MAX_MS:
			_fail("hub not interactive within %d ms (flow %s)" % [STEP_MAX_MS, GameState.flow_name(services.game.get_state())])
			return
		await get_tree().process_frame
	_stats["enter_ms"] = snappedf(float(Time.get_ticks_usec() - e0) / 1000.0, 0.1)
	_mark("hub_interactive", {"world": _world})
	hub = scenes.get_current_content() as WorldHubController
	await _wait_ms(HUB_SETTLE_MS)
	if not hub.get_player().is_input_enabled():
		_fail("hub player input disabled after settle (busy %s)" % String(hub.get_busy()))
		return
	_route = _route_for(hub)
	if _route.size() < 2:
		_fail("hub route has fewer than 2 points")
		return
	var bells: HubBells = hub.get_bells()
	if bells != null:
		bells.bell_picked.connect(func(_id: StringName, _v: Dictionary) -> void: _bells_picked += 1)
	hub.player_recovered.connect(func() -> void: _recovered += 1)
	_stats["bells_drawn_at_ready"] = bells.get_drawn_ids().size() if bells != null else -1
	_stats["hub_quality"] = hub.get_quality_report()
	_stats["props"] = hub.get_props_report()
	_stats["npcs"] = hub.get_npc_ids().size()
	_stats["toasts_at_ready"] = (main.call(&"ui") as UIManager).get_toast_queue_size()
	_restore_display()
	_ready_ok = true


## 이 허브의 경로 — ROUTES에 있으면 그것(바닥 높이 = 보코 생성 자리 높이), 없으면 회복 지점 차례
func _route_for(h: WorldHubController) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var y: float = h.get_spawn_transform().origin.y
	if ROUTES.has(_world):
		_route_name = _world
		for v: Vector2 in (ROUTES[_world] as Array):
			out.append(Vector3(v.x, y, v.y))
		return out
	_route_name = "recovery_points"
	for p: Vector3 in h.get_recovery_points():
		out.append(p)
	return out


func _hub_interactive(world: StringName) -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.HUB:
		return false
	if services.game.get_current_world_id() != world:
		return false
	var h: WorldHubController = scenes.get_current_content() as WorldHubController
	if h == null or h.get_player() == null:
		return false
	return h.get_player().is_input_enabled()


func _settle() -> bool:
	var t0: int = Time.get_ticks_msec()
	while services.game.is_transitioning() or scenes.is_transitioning():
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > STEP_MAX_MS:
			return false
	await get_tree().process_frame
	await get_tree().process_frame
	return true


func _wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame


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
	print("BOKO_BENCH hub bench failed: %s" % why)


func _steer(world_dir: Vector3) -> void:
	if world_dir.length_squared() < 1e-6:
		return
	var local: Vector3 = world_dir.normalized().rotated(Vector3.UP, -hub.get_camera_controller().get_view_yaw())
	_press(&"walk_right", maxf(local.x, 0.0))
	_press(&"walk_left", maxf(-local.x, 0.0))
	_press(&"walk_back", maxf(local.z, 0.0))
	_press(&"walk_forward", maxf(-local.z, 0.0))
	_press(&"run", 1.0)


func _press(action: StringName, strength: float) -> void:
	if strength > 0.01:
		Input.action_press(action, clampf(strength, 0.0, 1.0))
	else:
		Input.action_release(action)


static func _jump_event(pressed: bool) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = &"jump"
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	return ev


static func _read_keys() -> AssetKeyTable:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(KEYS_FILE)) != OK:
		return AssetKeyTable.new()
	var r: Result = AssetKeyTable.from_dict(j.data)
	return r.value as AssetKeyTable if r.ok else AssetKeyTable.new()
