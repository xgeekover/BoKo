extends Node
## BENCH-05 P6 확장 `--p6=ui|status|music`(P6-M — PHASE6_STEP4_BRIEF 1~3 · PERFORMANCE_PLAN §3 · §5.8 · §5.9 · §10.1 P6 행 · REQ-UI-016 · ADR-0024).
## 벤치 실행기 `--bench=BENCH-05 --p6=<part>`가 이 씬을 인스턴스한다(--world · --p6가 없으면 P4 W1 축약 bench_transition, --world만 있으면 P5 bench_worlds).
##
## **실제(제품 길)**: bench_worlds와 같은 제품 셸(main.tscn + App.boot, 셸 프로필 release) · 제품 서비스(CompositionRoot.build — 프로필 bench, 저장 루트
##   user://bench/p6/ 실행마다 비움 — MC-7) · 실제 월드 모듈(res://modules) · 벤치 저장 = bench_p5.seed_save(모든 월드를 ★3으로 끝낸 저장 — 바람방울은 안 주움) ·
##   GameManager 흐름 요청(T5 open_world_map · T6 enter_world · T7 enter_stage · T11 leave_stage) · SceneManager 실제 전환(제품 1.0) · UIManager 실제 화면.
## **틀 시간 기록**(모든 부분): 이 노드의 _process 사이 간격(ms — PROCESS_MODE_ALWAYS, 트리 일시정지에도 센다)을 **구간**(segment)마다 모은다.
##   틀마다 그 틀이 시작될 때 전환 덮개(SceneManager LoadingOverlay — 로딩 화면 포함)가 덮고 있었는가(covered)를 함께 적는다 — "덮개 · 로딩 화면 안은 따로".
##   구간 = {name, cat, frames_ms[], covered[], ms(구간 길이), note}. 요약(최대 · p99 · 33.3 ms 넘는 틀 수 · 50 ms 넘는 틀 수 — 덮개 밖/안)은 결과
##   content_stats.segments[].summary와 tools/performance/p6_tables.py(여러 실행을 모음)가 낸다. 검사점(RSS = ps — 프로세스를 띄우므로 틀 기록 밖에서만).
##
## --p6=ui (할 일 1 — REQ-UI-016 "UI 전환 · 캐릭터 동작에 애니메이션이 있고 목표 프레임에서 끊김이 없다(성능 측정 기록)"):
##   ① 화면 전환: 메인 → 월드맵(T5) → 허브(T6, 첫 월드) → 스테이지(T7, 그 월드 첫 미션 첫 스테이지 — 카메라 소개 그대로) → 실행(기준 해답, 제품 속도 그대로 —
##      보코 걷기·성공) → 보상(RESULT — 보상 화면 연출 끝까지) → 허브(T11). 구간 이름 t_main_map · t_map_hub · t_hub_stage · puzzle_run · reward · t_reward_hub
##      (+ 시작 기준 idle_main · idle_map). ② 모달 열고 닫기(허브 위): settings · character_status · learning_guide(UIManager.push — 월드맵·일시정지가
##      누르는 단추와 같은 화면 id·인수) · break_reminder(UIManager.open_modal {minutes} — 시계 BreakReminderClock가 여는 것과 같은 모달). 닫기 = UIManager.back
##      (뒤로 규칙 — 쉬어 가기 카드는 handle_back = 「계속하기」). 설정만 제품 길 그대로 GameManager 겹창(set_overlay SETTINGS — UIManager가 push, 닫기 = 설정
##      handle_back이 겹창을 끔). 구간 modal_<id>_open(1.5 s) · modal_<id>_close(1.0 s).
##   ③ 보코 동작(허브): boko_idle 2 s · boko_walk(InputMap walk_forward 2.5 s — 제품 입력 길) · boko_jump(jump 두 번) · boko_success · boko_fail(리그 공개
##      play_state — 퍼즐 ActorView가 부르는 같은 리그 API, 허브에서 부름: 측정 때문 — 아래 "다른 점").
##   ④ 알림(허브): notice_achievement(UIManager.show_achievement_toast — 업적 카탈로그 첫 업적 · 토스트 2.5 s + 사라짐) · notice_bell(바람방울 줍기 —
##      마커 바로 아래 0.5 m에 보코를 둠(PlayerController.place_at) → HubBells 줍기 · HUD 수 · 소리 · 서비스 알림 그대로).
##   → 측정 창(실행기) = 허브 체류.
## --p6=status (할 일 2 — E-14 · ADR-0024 "닫으면 해제"): 월드맵 위 10번 · 허브 위 10번 보코 상태(character_status {tab: wardrobe}) 열고(2.0 s 틀 기록) 닫음(1.0 s).
##   검사점 = 처음(열기 전) · 열린 동안(매번) · 닫은 뒤(매번 — 2틀 뒤) {static_mib, rss_mib, resource_count, node_count, orphan_nodes, object_count} +
##   미리보기 SubViewport · 리그 약한 참조가 닫은 뒤 풀렸나(freed) · 트리의 SubViewport 수. → 측정 창 = 허브 체류.
## --p6=music (할 일 3 — OD-10): ① 월드맵에서 곡만 바꾸기(AudioManager.play_music — 흐름 없이 곡 전환만, 차가운 첫 로드): 네 월드 곡마다 → 곡 1.5 s → 타이틀 곡 1.5 s
##   (구간 music_switch_<곡> · music_back_<곡>) ② 흐름 두 바퀴(지도 순서 네 월드): 허브(월드 곡) → 첫 스테이지(같은 곡 + 편집 중 소리 결) → 허브 → 월드맵(타이틀 곡).
##   검사점 = 메뉴 · 월드맵 처음 · 곡 바꾼 뒤마다 · 월드마다(허브 · 퍼즐 · 월드맵 돌아옴) · 끝 — 곡 자원 `has_cached` · Core 범위에 든 곡 경로 · 곡 자원의
##   압축 패킷 바이트(OggPacketSequence) · RSS. music_changed 신호마다 그 뒤 0.5 s 안 최대 틀(덮개 여부). → 측정 창 = 월드맵 체류.
## **제품 길과 다른 점(측정 때문 — 숨기지 않는다)**: ① 저장 = seed_save(끝낸 저장 — 첫 실행 · 오프닝 · 안내 없음) ② 미션 수락·NPC 대화 대신 enter_stage 직접
##   ③ 모달을 단추 대신 UIManager 공개 API로(같은 화면 id · 인수) ④ 성공·실패 동작을 허브 리그에서 play_state로(퍼즐 실행 끝 성공은 ① puzzle_run에 실제로 있음)
##   ⑤ 방울 줍기를 걸어가지 않고 place_at으로 ⑥ 곡 바꾸기 ①은 흐름 없이 play_music 직접.

const BenchTransition := preload("res://tests/performance/bench/bench_transition.gd")
const BenchPuzzle := preload("res://tests/performance/bench/bench_puzzle.gd")
const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const SAVE_ROOT: String = "user://bench/p6/"
const PARTS: PackedStringArray = ["ui", "status", "music"]
const STEP_MAX_MS: int = 30000
const RUN_MAX_MS: int = 120000
const READY_MAX_S: float = 480.0
const MAP_IDLE_FRAMES: int = 30
const SLOW_MS: float = 33.3
const HITCH_MS: float = 50.0
const STATUS_CYCLES: int = 10
const STATUS_OPEN_MS: int = 2000
const STATUS_CLOSED_MS: int = 1000
const MODALS: Array[Dictionary] = [
	{"id": &"settings", "kind": "overlay", "args": {}},
	{"id": &"character_status", "kind": "push", "args": {"tab": &"wardrobe"}},
	{"id": &"learning_guide", "kind": "push", "args": {"tab": &"blocks", "stage_id": ""}},
	{"id": &"break_reminder", "kind": "modal", "args": {"minutes": 20}},
]

var services: AppServices = null
var main: Node = null
var scenes: SceneManager = null

var _part: String = "ui"
var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _ready_ok: bool = false
var _failed: String = ""
var _marks: Array[Dictionary] = []
var _display: Dictionary = {}
var _route_error: String = ""
var _cover: Node = null
var _boot_ms: float = -1.0
var _cycle_ms: float = -1.0
var _order: Array[String] = []
var _world: String = ""
var _stage: String = ""
var _notes: Dictionary = {}
var _checkpoints: Array[Dictionary] = []
var _music_events: Array[Dictionary] = []
var _status_rows: Array[Dictionary] = []
var _music_rows: Array[Dictionary] = []
var _audio: AudioManager = null
# 틀 기록
var _segments: Array[Dictionary] = []
var _seg: Dictionary = {}
var _last_usec: int = -1
var _prev_covered: bool = false
var _frame_no: int = 0
var _pending_music: Array[Dictionary] = []


func bench_prepare(args: Dictionary) -> void:
	_quality = QualityPresets.normalize(StringName(String(args.get("quality", String(QualityPresets.DEFAULT_QUALITY)))))
	_part = String(args.get("p6", "ui"))
	process_mode = Node.PROCESS_MODE_ALWAYS


func bench_is_ready() -> bool:
	return _ready_ok


func bench_failed() -> String:
	return _failed


func bench_ready_max_s() -> float:
	return READY_MAX_S


func bench_marks() -> Array[Dictionary]:
	return _marks.duplicate(true)


func bench_stats() -> Dictionary:
	var segs: Array = []
	for s: Dictionary in _segments:
		var d: Dictionary = s.duplicate(true)
		d["summary"] = summarize(s["frames_ms"] as Array, s["covered"] as Array)
		segs.append(d)
	return {"cycle": "p6_" + _part, "p6": _part, "world_id": _world, "stage_id": _stage, "world_order": _order.duplicate(),
			"boot_ms": _boot_ms, "cycle_ms": _cycle_ms, "segments": segs, "checkpoints": _checkpoints.duplicate(true),
			"status_rows": _status_rows.duplicate(true), "music_rows": _music_rows.duplicate(true), "music_events": _music_events.duplicate(true),
			"notes": _notes.duplicate(true), "cover_found": _cover != null,
			"audio_output": _audio.is_output_enabled() if _audio != null else null,
			"window": {"size": [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y],
					"layout": str(_ui().get_layout_mode()) if main != null else ""},
			"failed": _failed}


func bench_cleanup() -> void:
	_ready_ok = false
	_seg = {}
	for a: StringName in [&"walk_forward", &"walk_back", &"walk_left", &"walk_right", &"run"]:
		Input.action_release(a)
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


func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	var covered: bool = _cover != null and is_instance_valid(_cover) and bool(_cover.call(&"is_covered"))
	if _last_usec >= 0:
		var dt: float = float(now - _last_usec) / 1000.0
		_frame_no += 1
		if not _seg.is_empty():
			(_seg["f"] as Array).append(snappedf(dt, 0.01))      # Array(참조) — 꾸러미 배열은 사전에서 꺼내면 사본이다
			(_seg["c"] as Array).append(1 if _prev_covered else 0)
		for p: Dictionary in _pending_music:
			p["max_ms"] = maxf(float(p["max_ms"]), dt)
			p["covered_any"] = bool(p["covered_any"]) or _prev_covered
			p["frames"] = int(p["frames"]) + 1
	_prev_covered = covered
	_last_usec = now
	var keep: Array[Dictionary] = []
	for p2: Dictionary in _pending_music:
		if now - int(p2["t0_usec"]) < 500000:
			keep.append(p2)
		else:
			p2.erase("t0_usec")
			_music_events.append(p2)
	_pending_music = keep


# ------------------------------------------------------------------------------------------------ 틀 기록
func _begin(seg_name: String, cat: String, note: String = "") -> void:
	if not _seg.is_empty():
		_end()
	_seg = {"name": seg_name, "cat": cat, "note": note, "t0": Time.get_ticks_usec(), "f": [], "c": []}
	_mark("seg_" + seg_name, {})


func _end(note: String = "") -> void:
	if _seg.is_empty():
		return
	var frames: Array = _seg["f"] as Array
	var cov: Array = _seg["c"] as Array
	var n: String = String(_seg["note"])
	if not note.is_empty():
		n = note if n.is_empty() else n + "; " + note
	_segments.append({"name": String(_seg["name"]), "cat": String(_seg["cat"]), "note": n,
			"ms": snappedf(float(Time.get_ticks_usec() - int(_seg["t0"])) / 1000.0, 0.1), "frames_ms": frames, "covered": cov})
	_seg = {}


## 구간 요약(머리 주석): 덮개 밖(open)·안(covered) 따로 — 틀 수 · 최대 · p99 · > 33.3 ms 수 · > 50 ms 수 + 전체 p50
static func summarize(frames: Array, covered: Array) -> Dictionary:
	var out: Dictionary = {}
	var all := PackedFloat32Array()
	for i: int in range(frames.size()):
		all.append(float(frames[i]))
	all.sort()
	out["n"] = all.size()
	out["p50"] = snappedf(_pct(all, 0.5), 0.01)
	for part: String in ["open", "covered"]:
		var v := PackedFloat32Array()
		for i2: int in range(frames.size()):
			var cv: bool = i2 < covered.size() and int(covered[i2]) != 0
			if (part == "covered") == cv:
				v.append(float(frames[i2]))
		v.sort()
		var n33: int = 0
		var n50: int = 0
		for x: float in v:
			n33 += 1 if x > SLOW_MS else 0
			n50 += 1 if x > HITCH_MS else 0
		out[part] = {"n": v.size(), "max": snappedf(v[v.size() - 1], 0.01) if not v.is_empty() else null,
				"p99": snappedf(_pct(v, 0.99), 0.01) if not v.is_empty() else null, "over_33": n33, "over_50": n50}
	return out


static func _pct(sorted: PackedFloat32Array, q: float) -> float:
	if sorted.is_empty():
		return 0.0
	var k: float = q * float(sorted.size() - 1)
	var lo: int = int(floor(k))
	var hi: int = mini(lo + 1, sorted.size() - 1)
	return lerpf(sorted[lo], sorted[hi], k - float(lo))


# ------------------------------------------------------------------------------------------------ 대본
func _run() -> void:
	var c0: int = Time.get_ticks_usec()
	_display = {"mode": DisplayServer.window_get_mode(), "size": DisplayServer.window_get_size(),
			"vsync": DisplayServer.window_get_vsync_mode(), "max_fps": Engine.max_fps}
	if not PARTS.has(_part):
		_fail("--p6 must be one of %s (got %s)" % [str(PARTS), _part])
		return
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
	scenes.transition_failed.connect(_on_transition_failed)
	var app: Node = get_tree().root.get_node_or_null(^"App")
	if app == null:
		_fail("App autoload missing")
		return
	app.call(&"boot", main, services, &"release")
	_restore_display()
	_cover = BenchTransition.find_cover(main.call(&"overlay_root") as Node)
	_audio = main.call(&"audio_manager") as AudioManager
	if _audio != null:
		_audio.music_changed.connect(_on_music_changed)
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
	if _order.is_empty():
		_fail("no registered world")
		return
	_world = _order[0]
	_stage = _first_stage(StringName(_world))
	services.settings.set_value(&"display", &"quality", String(_quality))
	_restore_display()
	await _frames(10)
	match _part:
		"ui":
			await _part_ui()
		"status":
			await _part_status()
		"music":
			await _part_music()
	_end()
	if not _failed.is_empty():
		return
	_cycle_ms = _ms_since(c0)
	_restore_display()
	_ready_ok = true


# ------------------------------------------------------------------------------------------------ ui (할 일 1)
func _part_ui() -> void:
	_begin("idle_main", "baseline")
	await _wait_ms(2000)
	# ① 화면 전환
	_begin("t_main_map", "transition")
	if not await _request(func() -> Result: return services.game.open_world_map(), _map_idle):
		_fail("world map not reached: " + _route_error)
		return
	await _wait_ms(1000)
	_begin("idle_map", "baseline")
	await _wait_ms(2000)
	var w: StringName = StringName(_world)
	_begin("t_map_hub", "transition")
	if not await _request(func() -> Result: return services.game.enter_world(w), _hub_interactive.bind(w)):
		_fail("hub not reached: " + _route_error)
		return
	await _wait_ms(1500)
	var s: StringName = StringName(_stage)
	_begin("t_hub_stage", "transition")
	if not await _request(func() -> Result: return services.game.enter_stage(s), _puzzle_interactive.bind(s)):
		_fail("stage not reached: " + _route_error)
		return
	await _wait_ms(2000)
	_begin("puzzle_run", "transition", "reference solution, product speed (Boko walk + success)")
	var run_state: String = await _run_reference(s)
	_notes["reference_run"] = run_state
	if services.game.get_state() != GameState.Flow.RESULT:
		_fail("reference run did not reach RESULT: " + run_state)
		return
	_begin("reward", "transition", "reward screen animation to idle + 1 s")
	var t_r: int = Time.get_ticks_msec()
	await _frames(2)
	while Time.get_ticks_msec() - t_r < 10000:
		var rs: Control = _ui().get_screen(&"reward")
		if rs != null and rs.has_method(&"is_animating") and not bool(rs.call(&"is_animating")):
			break
		await get_tree().process_frame
	_notes["reward_anim_ms"] = Time.get_ticks_msec() - t_r
	await _wait_ms(1000)
	_begin("t_reward_hub", "transition")
	if not await _request(func() -> Result: return services.game.leave_stage(Route.Kind.HUB), _hub_interactive.bind(w)):
		_fail("hub not reached after reward: " + _route_error)
		return
	await _wait_ms(1500)
	_end()
	# ② 모달 열고 닫기(허브 위)
	for m: Dictionary in MODALS:
		var mid: StringName = StringName(m["id"])
		_begin("modal_%s_open" % String(mid), "modal")
		var node: Control = null
		match String(m["kind"]):
			"overlay":
				services.game.set_overlay(GameState.Overlay.SETTINGS, true)       # 제품 길(월드맵 · 일시정지 「설정」 = GameManager 겹창 → UIManager push)
				node = _ui().get_screen(mid)
			"push":
				node = _ui().push(mid, (m["args"] as Dictionary).duplicate())
			_:
				node = _ui().open_modal(mid, (m["args"] as Dictionary).duplicate())
		if node == null:
			_fail("modal not opened: " + String(mid))
			return
		await _wait_ms(1500)
		var top_open: StringName = _ui().top_screen_id()
		_begin("modal_%s_close" % String(mid), "modal")
		_ui().back()
		await _wait_ms(1000)
		_end()
		_notes["modal_" + String(mid)] = {"top_while_open": String(top_open), "top_after_close": String(_ui().top_screen_id())}
		if _ui().top_screen_id() != &"explore_hud":
			_fail("modal %s did not close (top %s)" % [String(mid), String(_ui().top_screen_id())])
			return
	# ③ 보코 동작(허브)
	var hub: WorldHubController = scenes.get_current_content() as WorldHubController
	var player: PlayerController = hub.get_player() if hub != null else null
	if player == null:
		_fail("no hub player")
		return
	await _wait_until(func() -> bool: return player.is_input_enabled(), 3000)
	_begin("boko_idle", "action")
	await _wait_ms(2000)
	_begin("boko_walk", "action", "InputMap walk_forward 2.5 s")
	var p0: Vector3 = player.global_position
	Input.action_press(&"walk_forward", 1.0)
	await _wait_ms(2500)
	Input.action_release(&"walk_forward")
	await _wait_ms(500)
	_notes["walk_distance_m"] = snappedf(Vector2(player.global_position.x - p0.x, player.global_position.z - p0.z).length(), 0.01)
	_begin("boko_jump", "action", "jump x2")
	for i: int in range(2):
		Input.parse_input_event(_jump_event(true))
		await _frames(2)
		Input.parse_input_event(_jump_event(false))
		await _wait_ms(1200)
	var rig: CharacterRig = player.get_rig()
	for st: StringName in [&"success", &"fail"]:
		_begin("boko_" + String(st), "action", "rig play_state (hub)")
		if rig != null:
			rig.play_state(st)
			await _wait_ms(int(rig.get_state_duration(st) * 1000.0) + 300)
		else:
			await _wait_ms(1000)
	_end()
	# ④ 알림(허브)
	var ach: Array[AchievementDefinition] = services.progression.all_achievements()
	_begin("notice_achievement", "notice", "achievement toast (2.5 s + out)")
	if not ach.is_empty():
		_ui().show_achievement_toast(ach[0].achievement_id)
		_notes["toast_achievement"] = String(ach[0].achievement_id)
	await _wait_ms(3500)
	_begin("notice_bell", "notice", "wind bell pick (place_at 0.5 m under the marker)")
	var picked: bool = await _pick_bell(hub, player)
	_notes["bell_picked"] = picked
	await _wait_ms(2500)
	_end()


func _pick_bell(hub: WorldHubController, player: PlayerController) -> bool:
	var bells: HubBells = hub.get_bells()
	if bells == null or bells.get_drawn_ids().is_empty():
		_notes["bell"] = "no drawn bell"
		return false
	var id: StringName = bells.get_drawn_ids()[0]
	var marker: Node3D = bells.get_marker(id)
	if marker == null:
		_notes["bell"] = "no marker"
		return false
	var got: Array = [false]
	var on_pick := func(cid: StringName, _v: Dictionary) -> void:
		if cid == id:
			got[0] = true
	bells.bell_picked.connect(on_pick)
	player.place_at(marker.global_position - Vector3(0.0, 0.5, 0.0), player.get_facing())
	await _wait_until(func() -> bool: return bool(got[0]), 3000)
	bells.bell_picked.disconnect(on_pick)
	_notes["bell"] = String(id)
	return bool(got[0])


# ------------------------------------------------------------------------------------------------ status (할 일 2)
func _part_status() -> void:
	if not await _request(func() -> Result: return services.game.open_world_map(), _map_idle):
		_fail("world map not reached: " + _route_error)
		return
	await _wait_ms(1500)
	await _status_cycles("map")
	if not _failed.is_empty():
		return
	var w: StringName = StringName(_world)
	if not await _request(func() -> Result: return services.game.enter_world(w), _hub_interactive.bind(w)):
		_fail("hub not reached: " + _route_error)
		return
	await _wait_ms(1500)
	await _status_cycles("hub")


func _status_cycles(surface: String) -> void:
	var base: StringName = _ui().top_screen_id()
	_cp("%s_before" % surface)
	for i: int in range(1, STATUS_CYCLES + 1):
		_begin("status_%s_open_%02d" % [surface, i], "status")
		var t0: int = Time.get_ticks_usec()
		var node: Control = _ui().push(&"character_status", {"tab": &"wardrobe"})
		if node == null or not (node is CharacterStatusScreen):
			_fail("character_status did not open on " + surface)
			return
		var screen: CharacterStatusScreen = node as CharacterStatusScreen
		await get_tree().process_frame
		var open_ms: float = snappedf(float(Time.get_ticks_usec() - t0) / 1000.0, 0.1)
		var vp_ref: WeakRef = weakref(screen.get_preview_viewport()) if screen.get_preview_viewport() != null else null
		var rig_ref: WeakRef = weakref(screen.get_preview_rig()) if screen.get_preview_rig() != null else null
		await _wait_ms(STATUS_OPEN_MS)
		_end()
		var cp_open: Dictionary = _cp("%s_open_%02d" % [surface, i])
		cp_open["subviewports"] = _count_subviewports()
		_begin("status_%s_close_%02d" % [surface, i], "status")
		_ui().back()
		await _wait_ms(STATUS_CLOSED_MS)
		_end()
		var cp_closed: Dictionary = _cp("%s_closed_%02d" % [surface, i])
		cp_closed["subviewports"] = _count_subviewports()
		var row: Dictionary = {"surface": surface, "cycle": i, "open_call_ms": open_ms, "top_after_close": String(_ui().top_screen_id()),
				"preview_viewport_freed": vp_ref == null or vp_ref.get_ref() == null,
				"preview_rig_freed": rig_ref == null or rig_ref.get_ref() == null,
				"had_preview": vp_ref != null}
		_status_rows.append(row)
		if _ui().top_screen_id() != base:
			_fail("character_status did not close on %s (top %s)" % [surface, String(_ui().top_screen_id())])
			return


func _count_subviewports() -> int:
	return get_tree().root.find_children("*", "SubViewport", true, false).size()


# ------------------------------------------------------------------------------------------------ music (할 일 3)
func _part_music() -> void:
	if _audio == null:
		_fail("no AudioManager")
		return
	await _wait_ms(2000)
	_cp("menu", true)
	if not await _request(func() -> Result: return services.game.open_world_map(), _map_idle):
		_fail("world map not reached: " + _route_error)
		return
	await _wait_ms(2500)
	_cp("map_start", true)
	# ① 흐름 없이 곡만 바꾸기(차가운 첫 로드)
	var title: StringName = _audio.get_music_ref()
	_notes["title_ref"] = String(title)
	for wid: String in _order:
		var ref: StringName = _world_music(StringName(wid))
		if ref == &"":
			continue
		_begin("music_switch_%s" % String(ref).get_slice(".", 2), "music", "play_music on the world map (cold)")
		_audio.play_music(ref)
		await _wait_ms(1500)
		_end()
		_cp("switch_%s" % String(ref), true)
		_begin("music_back_%s" % String(ref).get_slice(".", 2), "music", "back to the title track")
		_audio.play_music(title)
		await _wait_ms(1500)
		_end()
		_cp("back_from_%s" % String(ref), true)
	# ② 흐름 두 바퀴(지도 순서 — 1바퀴 = 처음 값 대비 차이, 2바퀴 = 1바퀴 끝 대비 차이: 한 번 쌓이는 캐시와 새는 것을 가른다)
	for loop: int in [1, 2]:
		await _music_loop(loop)
		if not _failed.is_empty():
			return
		_cp("map_end_loop%d" % loop, true)


func _music_loop(loop: int) -> void:
	for wid2: String in _order:
		var w: StringName = StringName(wid2)
		var tag: String = "%s_l%d" % [wid2, loop]
		_begin("flow_hub_%s" % tag, "music_flow")
		if not await _request(func() -> Result: return services.game.enter_world(w), _hub_interactive.bind(w)):
			_fail("hub not reached: " + _route_error)
			return
		await _wait_ms(3000)
		_end()
		_cp("hub_%s" % tag, true)
		var s: StringName = StringName(_first_stage(w))
		_begin("flow_puzzle_%s" % tag, "music_flow")
		if not await _request(func() -> Result: return services.game.enter_stage(s), _puzzle_interactive.bind(s)):
			_fail("stage not reached: " + _route_error)
			return
		await _wait_ms(2000)
		_end()
		_cp("puzzle_%s" % tag, true)
		_begin("flow_hub_back_%s" % tag, "music_flow")
		if not await _request(func() -> Result: return services.game.leave_stage(Route.Kind.HUB), _hub_interactive.bind(w)):
			_fail("hub not reached after the stage: " + _route_error)
			return
		await _wait_ms(1000)
		_begin("flow_map_%s" % tag, "music_flow")
		if not await _request(func() -> Result: return services.game.open_world_map(), _map_idle):
			_fail("world map not reached: " + _route_error)
			return
		await _wait_ms(3000)
		_end()
		_cp("map_after_%s" % tag, true)


func _world_music(w: StringName) -> StringName:
	var rw: RegisteredWorld = services.worlds.get_world(w)
	return StringName(rw.world.music) if rw != null and rw.world != null else &""


## 곡 자원 상태(머리 주석 — 할 일 3): 곡마다 경로 · has_cached · Core 범위에 들었나 · 압축 패킷 바이트(쥔 것만)
func _music_state() -> Dictionary:
	var out: Dictionary = {"playing": String(_audio.get_music_ref()) if _audio != null else ""}
	var core: PackedStringArray = services.assets.list_scope(AssetLoaderPort.SCOPE_CORE)
	var refs: Array[StringName] = [AudioManager.MUSIC_TITLE]
	for wid: String in _order:
		var r: StringName = _world_music(StringName(wid))
		if r != &"" and not refs.has(r):
			refs.append(r)
	var tracks: Dictionary = {}
	for r2: StringName in refs:
		var path: String = services.assets.resolve(String(r2), "")
		var cached: bool = not path.is_empty() and ResourceLoader.has_cached(path)
		var row: Dictionary = {"path": path, "cached": cached, "in_core_scope": core.has(path)}
		if cached:
			var res: Resource = ResourceLoader.get_cached_ref(path)
			row["class"] = res.get_class() if res != null else ""
			row["packet_bytes"] = _ogg_bytes(res)
			row["length_s"] = snappedf((res as AudioStream).get_length(), 0.01) if res is AudioStream else null
		tracks[String(r2)] = row
	out["tracks"] = tracks
	return out


static func _ogg_bytes(res: Resource) -> int:
	if not (res is AudioStreamOggVorbis):
		return -1
	var seq: OggPacketSequence = (res as AudioStreamOggVorbis).packet_sequence
	if seq == null:
		return -1
	var total: int = 0
	for page: Variant in seq.packet_data:
		for pkt: Variant in (page as Array):
			total += (pkt as PackedByteArray).size()
	return total


func _on_music_changed(ref: StringName) -> void:
	_pending_music.append({"ref": String(ref), "t0_usec": Time.get_ticks_usec(), "at_frame": _frame_no, "max_ms": 0.0, "covered_any": false,
			"frames": 0, "segment": String(_seg.get("name", "")), "covered_at_change": _cover != null and is_instance_valid(_cover)
			and bool(_cover.call(&"is_covered"))})


# ------------------------------------------------------------------------------------------------ 공용
## 검사점(§1.2 — RSS = ps 한 번: 틀 기록 구간 밖에서만 부른다)
func _cp(cp_name: String, music: bool = false) -> Dictionary:
	var cp: Dictionary = BenchTransition.checkpoint()
	cp["name"] = cp_name
	cp["t_ms"] = Time.get_ticks_msec()
	cp["top"] = String(_ui().top_screen_id())
	if music:
		cp["music"] = _music_state()
	_checkpoints.append(cp)
	return cp


## 흐름 요청 하나 → 도착 조건(그 다음 틀까지). 실패 = false(_route_error)
func _request(request: Callable, arrived: Callable) -> bool:
	_route_error = ""
	var res: Result = request.call()
	if not res.ok:
		_route_error = "request rejected: %s" % (String(res.error.code) if res.error != null else "?")
		return false
	var deadline: int = Time.get_ticks_msec() + STEP_MAX_MS
	while true:
		if bool(arrived.call()):
			await get_tree().process_frame
			return true
		if not _route_error.is_empty() or Time.get_ticks_msec() > deadline:
			if _route_error.is_empty():
				_route_error = "not reached within %d ms (flow %s, top %s)" % [STEP_MAX_MS, GameState.flow_name(services.game.get_state()),
						String(_ui().top_screen_id())]
			return false
		await get_tree().process_frame
	return false


func _first_stage(w: StringName) -> String:
	var rw: RegisteredWorld = services.worlds.get_world(w)
	if rw == null:
		return ""
	for m: MissionDefinition in rw.world.missions:
		if not m.stage_ids.is_empty():
			return String(m.stage_ids[0])
	var sts: Array[StageDefinition] = services.worlds.list_stages(w)
	return String(sts[0].stage_id) if not sts.is_empty() else ""


## 기준 해답(★3)을 제품 속도로 실행 → RESULT까지(퍼즐 카메라 소개는 이미 끝남). → 실행기 상태 이름
func _run_reference(stage_id: StringName) -> String:
	var screen: CodingEditorScreen = _ui().get_top_screen() as CodingEditorScreen
	if screen == null:
		return "no puzzle screen"
	var program: Dictionary = BenchTransition.reference_program(services.worlds.get_stage(stage_id))
	if program.is_empty():
		return "no reference solution"
	var put: Result = BenchPuzzle.set_program(services.stage_manager.get_session(), program)
	if not put.ok:
		return "program: %s" % put.error.message
	await _frames(2)
	screen.control_bar.run_button.pressed.emit()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < RUN_MAX_MS:
		if services.game.get_state() == GameState.Flow.RESULT:
			break
		var c: ExecutionController = screen.get_controller() if is_instance_valid(screen) else null
		if c != null and c.get_state() == ExecutionController.State.FAILED:
			break
		await get_tree().process_frame
	var ctl: ExecutionController = screen.get_controller() if is_instance_valid(screen) else null
	var state: String = String(ExecutionController.State.keys()[ctl.get_state()]) if ctl != null else "screen gone"
	return state + " %.1fs" % (float(Time.get_ticks_msec() - t0) / 1000.0)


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
	return _ui().top_screen_id() == &"coding_editor" and _ui().get_top_screen() is CodingEditorScreen


func _map_idle() -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.WORLD_MAP:
		return false
	return _ui().top_screen_id() == &"world_map"


func _ui() -> UIManager:
	return main.call(&"ui") as UIManager


static func _jump_event(pressed: bool) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = &"jump"
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	return ev


func _on_transition_failed(route: Route, _gen: int, error: BokoError) -> void:
	_route_error = "transition failed %s: %s" % [Route.kind_name(route.kind), String(error.code) if error != null else "?"]


func _mark(mark_name: String, args: Dictionary) -> void:
	var t: int = int(floor(float(Time.get_ticks_usec()) / 1000.0))
	_marks.append({"name": mark_name, "t_ms": t, "args": args.duplicate()})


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


func _wait_until(cond: Callable, ms: int) -> bool:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		if bool(cond.call()):
			return true
		await get_tree().process_frame
	return bool(cond.call())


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
	_end("failed")
	_failed = why
	print("BOKO_BENCH p6 %s failed: %s" % [_part, why])
