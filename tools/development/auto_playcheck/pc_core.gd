extends RefCounted
## [자동 대리 점검 공용 몸통 — class_name 없음, preload로 쓴다] PHASE2_AUTO_CHECK_BRIEF(D-052) §1~§3.
## 실제 셸(project.godot 메인 씬 → App.boot → 메인 메뉴)을 띄운 프로세스 안에서 「탐험 시험」 단추를 **마우스 클릭 이벤트**로 눌러 조립된
## 시험 허브(보코·NPC 절차 리그·소품·효과음)에 들어가고, 입력은 사람과 같은 길(pc_input.gd — Input.parse_input_event)로만 넣는다.
## 게임 노드는 읽기만 한다(노드 경로·공개 메서드·공개 속성·신호 구독). 예외 = 검출기 고장 시험(pc_mutations.gd — 실행 중에만, 구간을 기록).
## 계층 규칙(ARCHITECTURE R-1·R-2 — tools는 presentation 클래스 이름·경로를 쓰지 않는다): 허브 지형 수치는 실행 중 시험 허브 노드의
## 스크립트 상수 표(get_script_constant_map)에서, 판정 기준 수치는 정본(GAME_DESIGN §4.1.2·§4.1.3) 사본을 아래 상수로 둔다.
## 틱 순서: SceneTree.physics_frame 신호 → ① 이 몸통이 관찰(직전 틱 결과 — 직전에 그린 화면과 같은 상태)·끼임 감시·놓인 키 다시 누르기
##   → ② 대본·봇 코루틴이 이번 틱 입력을 넣음 → ③ 게임 노드 물리(PlayerController → CameraController).

const PcLog = preload("res://tools/development/auto_playcheck/pc_log.gd")
const PcInput = preload("res://tools/development/auto_playcheck/pc_input.gd")
const PcProbe = preload("res://tools/development/auto_playcheck/pc_probe.gd")
const PcNav = preload("res://tools/development/auto_playcheck/pc_nav.gd")

# --- 정본 사본(판정 기준) — GAME_DESIGN §4.1.2·§4.1.3 v0.4 ---
const WALK_SPEED: float = 3.0
const RUN_SPEED: float = 5.5
const JUMP_HEIGHT: float = 1.1
const FALL_RECOVER_SEC: float = 1.0
const CLOUD_POP_SEC: float = 1.0
const CAM_ALIGN_DELAY_SEC: float = 1.5
const CAM_MAX_YAW_SPEED: float = 2.5
const BOKO_HEIGHT: float = 1.2
# --- 끼임 판정(PHASE2_AUTO_CHECK_BRIEF §2 02-5·12) ---
const STUCK_WINDOW_TICKS: int = 120     # 2 s
const STUCK_MIN_MOVE: float = 0.05      # m(수평)
const TICK_HZ: float = 60.0
const NPC_SUFFIX_IDS: Array[String] = ["test_guide", "test_builder"]

var tree: SceneTree = null
var host: Node = null
var main: Node = null
var hub: Node3D = null
var player: CharacterBody3D = null
var cc: Node3D = null
var camera: Camera3D = null
var content: Node3D = null
var input_mgr: Node = null
var audio_mgr: Node = null
var rec := PcLog.new()
var input := PcInput.new()
var probe := PcProbe.new()
var nav := PcNav.new()
var consts: Dictionary = {}
var args: Dictionary = {}

var tick: int = 0
var seg: String = "boot"
var mutation: String = ""
var sampling: bool = false
var stuck_watch: bool = true
var stuck_suspect: bool = false
var probing: bool = false
var counters: Dictionary = {"recoveries": 0, "unstuck_nudge": 0, "unstuck_point": 0, "jumps": 0, "landings": 0, "stuck_probes": 0,
		"stuck_events": 0, "npc_interacted": {}, "sfx": {}}
var last_events: Array[Dictionary] = []
var button_pressed_at: int = -1
var _window: Array[Vector3] = []
var _window_input: Array[bool] = []
var _window_combo: String = ""
var _last_check_tick: int = 0
var _prev_cf: Variant = []
var _auto_counts: Dictionary = {}
var _auto_last: Dictionary = {}
const AUTO_SHOT_MAX: int = 6
const AUTO_SHOT_GAP: int = 240


func _init() -> void:
	input.emit_event = func(r: Dictionary) -> void: rec.event(r)


# ================================================================================================ 부팅 → 허브
## 메인 메뉴의 「탐험 시험」(ExploreTest) 단추를 마우스로 눌러 허브에 들어간다. 성공하면 관찰을 켠다
func enter_hub() -> bool:
	start()
	input_mgr = main.call(&"input_manager") as Node
	audio_mgr = main.call(&"audio_manager") as Node
	var btn: Button = null
	for i: int in range(int(TICK_HZ * 40.0)):
		btn = main.find_child("ExploreTest", true, false) as Button
		if btn != null and btn.is_visible_in_tree() and not _input_locked():
			break
		btn = null
		await tree.physics_frame
	if btn == null:
		event({"type": "fatal", "reason": "explore_test_button_not_found"})
		return false
	await seconds(1.0)          # 메뉴 덮개(전환 연출)가 다 걷힐 때까지
	shot("menu_before_click")
	btn.pressed.connect(func() -> void: button_pressed_at = tick)
	var vp: Viewport = btn.get_viewport()
	var at: Vector2 = vp.get_final_transform() * (btn.get_global_transform_with_canvas() * (btn.size * 0.5))
	event({"type": "click_target", "x": snappedf(at.x, 0.1), "y": snappedf(at.y, 0.1), "window": [vp.get_visible_rect().size.x,
			vp.get_visible_rect().size.y]})
	input.mouse_move(at)
	await ticks(2)
	input.mouse_button(MOUSE_BUTTON_LEFT, true, at)
	await ticks(3)
	input.mouse_button(MOUSE_BUTTON_LEFT, false, at)
	await ticks(2)
	if button_pressed_at < 0:
		# 좌표 변환이 틀렸을 때만: 키보드로 같은 단추(포커스 이동 + Enter) — 사람도 쓰는 길. 기록에 남긴다
		event({"type": "click_fallback", "reason": "pressed_not_emitted"})
		for k: int in range(8):
			if btn.has_focus():
				break
			input.key("DOWN", true)
			input.key("DOWN", false)
			await ticks(2)
		input.key("ENTER", true)
		await ticks(2)
		input.key("ENTER", false)
		await ticks(2)
	event({"type": "button", "name": "ExploreTest", "pressed": button_pressed_at >= 0})
	# 허브가 뜨고 전환 잠금이 풀릴 때까지
	var content_root: Node = main.call(&"content_root") as Node
	for i: int in range(int(TICK_HZ * 60.0)):
		hub = null
		for c: Node in content_root.get_children():
			if c.has_method(&"get_player") and c is Node3D:
				hub = c as Node3D
		if hub != null and hub.call(&"get_player") != null and bool(input_mgr.call(&"is_explore_active")) and not _input_locked():
			break
		await tree.physics_frame
	if hub == null:
		event({"type": "fatal", "reason": "hub_not_entered"})
		return false
	player = hub.call(&"get_player") as CharacterBody3D
	cc = hub.call(&"get_camera_controller") as Node3D
	camera = cc.call(&"get_camera") as Camera3D
	content = hub.call(&"get_content") as Node3D
	await seconds(0.5)
	probe.setup(player, cc, hub)
	consts = probe.consts
	nav.build(player.get_world_3d().direct_space_state, [player.get_rid()], probe.island_half)
	_connect_signals()
	sampling = true
	event({"type": "hub_ready", "pos": PcLog.vec(player.global_position), "nav_walkable": nav.walkable_count})
	await ticks(2)
	shot("hub_spawn")
	return true


## 틱 관찰 연결(한 번) — 허브 전(메뉴·오디오 신호음) 사건에도 틱 번호가 붙게 드라이버가 먼저 부른다
func start() -> void:
	if not tree.physics_frame.is_connected(_on_physics_frame):
		tree.physics_frame.connect(_on_physics_frame)


func _input_locked() -> bool:
	return input_mgr != null and bool(input_mgr.call(&"is_locked"))


func _connect_signals() -> void:
	player.connect(&"jumped", func() -> void: _sig("jumped", null))
	player.connect(&"landed", func(fall_speed: float) -> void: _sig("landed", snappedf(fall_speed, 0.01)))
	player.connect(&"interacted", func(target_id: StringName) -> void: _sig("interacted", String(target_id)))
	player.connect(&"fell_and_recovered", func() -> void: _sig("recovered", PcLog.vec(player.global_position)))
	player.connect(&"unstuck", func(to_point: bool) -> void: _sig("unstuck", to_point))
	player.connect(&"cloud_popped", func() -> void: _sig("cloud_popped", null))
	player.connect(&"focus_target_changed", func(target_id: StringName) -> void: _sig("focus", String(target_id)))
	hub.connect(&"npc_interacted", func(npc_id: StringName) -> void: _sig("npc_interacted", String(npc_id)))
	hub.connect(&"object_interacted", func(target_id: StringName) -> void: _sig("object_interacted", String(target_id)))
	connect_audio_early()


## 효과음 재생 요청 기록(AudioManager.sfx_played) — 메뉴 단계부터(오디오 대본 — 단추 소리). 두 번 잇지 않는다
func connect_audio_early() -> void:
	var am: Node = main.call(&"audio_manager") as Node
	if am != null and am.has_signal(&"sfx_played") and not am.is_connected(&"sfx_played", _on_sfx):
		am.connect(&"sfx_played", _on_sfx)


func _on_sfx(ref: StringName) -> void:
	_sig("sfx", String(ref))


func _sig(sig_name: String, arg: Variant) -> void:
	var e: Dictionary = {"type": "signal", "name": sig_name, "arg": arg, "seg": seg}
	if player != null:
		e["pos"] = PcLog.vec(player.global_position)
	event(e)
	match sig_name:
		"recovered":
			counters["recoveries"] = int(counters["recoveries"]) + 1
		"unstuck":
			var key: String = "unstuck_point" if bool(arg) else "unstuck_nudge"
			counters[key] = int(counters[key]) + 1
		"jumped":
			counters["jumps"] = int(counters["jumps"]) + 1
		"landed":
			counters["landings"] = int(counters["landings"]) + 1
		"npc_interacted":
			var d: Dictionary = counters["npc_interacted"]
			d[String(arg)] = int(d.get(String(arg), 0)) + 1
		"sfx":
			var s: Dictionary = counters["sfx"]
			s[String(arg)] = int(s.get(String(arg), 0)) + 1
	last_events.append({"tick": tick, "name": sig_name, "arg": arg})
	if last_events.size() > 64:
		last_events.remove_at(0)


# ================================================================================================ 틱
func _on_physics_frame() -> void:
	tick += 1
	rec.tick = tick
	if not sampling:
		input.guard()
		return
	var r: Dictionary = probe.sample()
	r["i"] = tick
	r["pf"] = Engine.get_physics_frames()
	r["pr"] = Engine.get_process_frames()
	r["df"] = Engine.get_frames_drawn()
	r["dt"] = snappedf(host.get_physics_process_delta_time(), 0.000001)
	r["seg"] = seg
	r["k"] = input.move_combo() + ("+" if input.is_held("SHIFT") else "")
	if mutation != "":
		r["mut"] = mutation
	rec.frame(r)
	_auto_shot(r)
	_watch_stuck()
	input.guard()


## 검출기가 울린 틱의 화면(직전에 그린 프레임 = 이 관찰과 같은 상태)을 남긴다 — Queen이 본다. 고장 시험 구간은 _begin이 따로 찍는다
func _auto_shot(r: Dictionary) -> void:
	if mutation != "":
		_prev_cf = r.get("cf", [])
		return
	var kind: String = ""
	var os_v: Variant = r.get("os")
	if int(r.get("ob", 0)) == 1 or (os_v != null and float(os_v) < -0.15):
		kind = "offscreen"
	elif String(r.get("pen", "")) != "" or int(r.get("hv", 0)) == 1:
		kind = "penetration"
	elif String(r.get("nm", "")) != "":
		kind = "npc_mesh"
	elif String(r.get("vm", "")) != "":
		kind = "visible_mesh"
	elif int(r.get("ci", 0)) == 1 or int(r.get("cn", 0)) == 1:
		kind = "camera_inside"
	elif r.get("cd") != null and float(r.get("cd")) < 0.9 and int(r.get("ch", 0)) == 0:
		kind = "camera_too_close"
	elif _cam_step_deg(r.get("cf", [])) > 12.0 and int(r.get("rc", 0)) == 0:
		kind = "camera_snap"
	_prev_cf = r.get("cf", [])
	if kind == "":
		return
	var n: int = int(_auto_counts.get(kind, 0))
	if n >= AUTO_SHOT_MAX or tick - int(_auto_last.get(kind, -999999)) < AUTO_SHOT_GAP:
		return
	_auto_counts[kind] = n + 1
	_auto_last[kind] = tick
	shot("AUTO_%s_%s" % [kind, seg])


func _cam_step_deg(cf: Variant) -> float:
	if not (cf is Array) or not (_prev_cf is Array) or (cf as Array).size() != 3 or (_prev_cf as Array).size() != 3:
		return 0.0
	var a: Array = cf
	var b: Array = _prev_cf
	if a.has(null) or b.has(null):
		return 0.0
	var va := Vector3(float(a[0]), float(a[1]), float(a[2]))
	var vb := Vector3(float(b[0]), float(b[1]), float(b[2]))
	if va.length_squared() < 1e-6 or vb.length_squared() < 1e-6:
		return 0.0
	return rad_to_deg(va.angle_to(vb))


## 끼임 감시(PHASE2_AUTO_CHECK_BRIEF 02-5): 이동 키를 2 s 내내 누르는데 그동안 수평으로 0.05 m 미만 → stuck_suspect(대본·봇이
## escape_probe로 반대 키 2 s를 눌러 본다). 낙하 복귀·구름 퐁(조작 쉼) 중은 세지 않는다
func _watch_stuck() -> void:
	var combo: String = input.move_combo()
	var held_move: bool = combo != "" and stuck_watch and not probing \
			and not bool(player.call(&"is_recovering")) and not bool(player.call(&"is_cloud_popping"))
	if combo != _window_combo:          # "같은 입력을 2 s" — 키 조합이 바뀌면 처음부터(바뀐 직후 제자리 회전 0.25 s를 끼임으로 세지 않게)
		_window_combo = combo
		_window.clear()
		_window_input.clear()
	_window.append(player.global_position)
	_window_input.append(held_move)
	if _window.size() > STUCK_WINDOW_TICKS + 1:
		_window.remove_at(0)
		_window_input.remove_at(0)
	if tick - _last_check_tick < 5 or _window.size() < STUCK_WINDOW_TICKS + 1 or stuck_suspect:
		return
	_last_check_tick = tick
	for b: bool in _window_input:
		if not b:
			return
	var a: Vector3 = _window[0]
	var far: float = 0.0
	for q: Vector3 in _window:
		far = maxf(far, Vector2(q.x - a.x, q.z - a.z).length())
	if far < STUCK_MIN_MOVE:
		stuck_suspect = true
		event({"type": "stuck_suspect", "pos": PcLog.vec(player.global_position), "keys": input.move_combo(), "moved": snappedf(far, 0.0001)})


## 일부러 미는 구간(울타리·벽·나무) 끝: 2 s 넘게 못 움직였으면 지금 누른 키의 반대로 2 s — 빠져나오는지(끼임 판정)
func resolve_suspect() -> void:
	if stuck_suspect and not probing:
		await escape_probe()


func reset_stuck_window() -> void:
	_window.clear()
	_window_input.clear()
	stuck_suspect = false


## 반대 키로 2 s — 빠져나오면(수평 ≥ 0.05 m) 벽 밀기, 못 빠지면 **끼임**(스크린샷)
func escape_probe() -> bool:
	stuck_suspect = false
	probing = true
	counters["stuck_probes"] = int(counters["stuck_probes"]) + 1
	var combo: String = input.move_combo()
	var opp: String = PcInput.opposite(combo)
	if opp == "":
		opp = "S"
	var start: Vector3 = player.global_position
	event({"type": "stuck_probe", "phase": "start", "keys": combo, "escape_keys": opp, "pos": PcLog.vec(start)})
	input.press_combo(opp, false, view_yaw())
	var far: float = 0.0
	for i: int in range(STUCK_WINDOW_TICKS):
		await tree.physics_frame
		var q: Vector3 = player.global_position
		far = maxf(far, Vector2(q.x - start.x, q.z - start.z).length())
	input.stop()
	var escaped: bool = far >= STUCK_MIN_MOVE
	var shot_file: String = ""
	if not escaped:
		counters["stuck_events"] = int(counters["stuck_events"]) + 1
		shot_file = shot("STUCK_%s" % seg)
	event({"type": "stuck_probe", "phase": "result", "escaped": escaped, "moved": snappedf(far, 0.0001), "keys": combo,
			"pos": PcLog.vec(player.global_position), "shot": shot_file})
	reset_stuck_window()
	probing = false
	return escaped


# ================================================================================================ 기록 도우미
func event(r: Dictionary) -> void:
	if not r.has("seg"):
		r["seg"] = seg
	if mutation != "" and not r.has("mut"):
		r["mut"] = mutation
	rec.event(r)


func set_seg(label: String, row: String = "") -> void:
	if seg != label:
		event({"type": "seg", "phase": "end", "seg": seg})
	seg = label
	event({"type": "seg", "phase": "start", "seg": label, "row": row})


## 대본이 그 자리에서 판정한 값 하나(analyze_playcheck.py가 행별로 모은다)
func check(row: String, check_name: String, value: Variant, passed: bool, expect: String, note: String = "") -> void:
	event({"type": "check", "row": row, "name": check_name, "value": value, "pass": passed, "expect": expect, "note": note})


func shot(label: String) -> String:
	return rec.shot(host.get_viewport(), label)


# ================================================================================================ 기다리기
func ticks(count: int) -> void:
	for i: int in range(count):
		await tree.physics_frame


func seconds(s: float) -> void:
	await ticks(roundi(s * TICK_HZ))


func until(cond: Callable, max_s: float) -> bool:
	for i: int in range(roundi(max_s * TICK_HZ)):
		if bool(cond.call()):
			return true
		await tree.physics_frame
	return bool(cond.call())


# ================================================================================================ 읽기 도우미
func pos() -> Vector3:
	return player.global_position


func view_yaw() -> float:
	return float(cc.call(&"get_view_yaw"))


func hand_turning() -> bool:
	return bool(cc.call(&"is_turning_by_hand"))


func is_recovering() -> bool:
	return bool(player.call(&"is_recovering")) or bool(player.call(&"is_cloud_popping"))


func hspeed() -> float:
	return Vector2(player.velocity.x, player.velocity.z).length()


func rig_state() -> String:
	var rig := player.call(&"get_rig") as Node
	return String(rig.call(&"get_current_state")) if rig != null and rig.has_method(&"get_current_state") else ""


func focus_id() -> String:
	return String(player.call(&"get_focus_target_id"))


func npc_node(npc_id: String) -> Node3D:
	return hub.call(&"get_npc", StringName(npc_id)) as Node3D


func const_v3(key: String, fallback: Vector3) -> Vector3:
	var v: Variant = consts.get(key, fallback)
	return v if v is Vector3 else fallback


func const_v2(key: String, fallback: Vector2) -> Vector2:
	var v: Variant = consts.get(key, fallback)
	return v if v is Vector2 else fallback


func const_f(key: String, fallback: float) -> float:
	return float(consts.get(key, fallback))


static func flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func yaw_of(dir: Vector3) -> float:
	return atan2(-dir.x, -dir.z)


static func dir_of(yaw: float) -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


# ================================================================================================ 움직이기(키만)
## 세계 방향으로 한 틱 키를 잡는다
func steer(world_dir: Vector3, run: bool = false) -> void:
	input.steer(world_dir, run, view_yaw(), hand_turning())


## 그 방향으로 s초 키를 누른 채(매 틱 방향을 다시 잡는다 — 카메라가 돌아도 세계 방향 유지). jump_at = 그 초에 Space 한 번(음수 = 없음)
func hold_dir(world_dir: Vector3, s: float, run: bool = false, jump_at: float = -1.0) -> void:
	var n: int = roundi(s * TICK_HZ)
	var jump_tick: int = roundi(jump_at * TICK_HZ) if jump_at >= 0.0 else -1
	for i: int in range(n):
		if stuck_suspect and not probing:
			await escape_probe()
		steer(world_dir, run)
		if i == jump_tick:
			input.key("SPACE", true)
		elif i == jump_tick + 4:
			input.key("SPACE", false)
		await tree.physics_frame
	if input.is_held("SPACE"):
		input.key("SPACE", false)
	input.stop()


## 키 조합을 그대로 s초(카메라 기준 — 옆걸음 대본)
func hold_combo(combo: String, s: float, run: bool = false) -> void:
	input.press_combo(combo, run, view_yaw())
	for i: int in range(roundi(s * TICK_HZ)):
		await tree.physics_frame
	await resolve_suspect()
	input.stop()


func tap(key_name: String, hold_ticks: int = 4) -> void:
	input.key(key_name, true)
	await ticks(hold_ticks)
	input.key(key_name, false)
	await ticks(1)


## 멈출 때까지(수평 속도 < 0.05) 최대 max_s
func settle(max_s: float = 1.0) -> void:
	input.stop()
	await until(func() -> bool: return hspeed() < 0.05 and player.is_on_floor(), max_s)


## 땅 위 목표까지 길 찾기 + 8방향 키. 도착(수평 ≤ radius)이면 true
func go_to(target: Vector3, run: bool = false, max_s: float = 40.0, radius: float = 0.4, per_tick: Callable = Callable()) -> bool:
	if on_deck():
		await leave_deck()
	var path: PackedVector3Array = nav.path(pos(), target)
	if path.is_empty():
		path = PackedVector3Array([Vector3(target.x, 0.0, target.z)])
	var idx: int = 0
	var best: float = INF
	var best_at: int = tick
	var replans: int = 0
	var limit: int = tick + roundi(max_s * TICK_HZ)
	while tick < limit:
		if stuck_suspect and not probing:
			await escape_probe()
		if is_recovering():
			input.stop()
			await tree.physics_frame
			path = nav.path(pos(), target)
			idx = 0
			best_at = tick
			continue
		var p: Vector3 = pos()
		var left: float = flat(target - p).length()
		if left <= radius:
			input.stop()
			return true
		while idx < path.size() - 1 and flat(path[idx] - p).length() < 0.6:
			idx += 1
		var aim: Vector3 = path[mini(idx + 1, path.size() - 1)] if idx < path.size() - 1 else path[path.size() - 1]
		if left < 1.2:
			aim = target
		steer(aim - p, run and left > 2.5)
		if per_tick.is_valid():
			per_tick.call()
		if left < best - 0.2:
			best = left
			best_at = tick
		elif tick - best_at > 90:
			replans += 1
			if replans > 4:
				break
			path = nav.path(p, target)
			if path.is_empty():
				path = PackedVector3Array([Vector3(target.x, 0.0, target.z)])
			idx = 0
			best_at = tick
		await tree.physics_frame
	input.stop()
	event({"type": "nav_fail", "target": PcLog.vec(target), "pos": PcLog.vec(pos())})
	return false


## 목표 쪽으로 키만(길 찾기 없음 — 전망대 위·경사·가장자리 너머 등). 도착이면 true
func walk_straight(target: Vector3, run: bool = false, max_s: float = 10.0, radius: float = 0.35) -> bool:
	for i: int in range(roundi(max_s * TICK_HZ)):
		if stuck_suspect and not probing:
			await escape_probe()
		var d: Vector3 = flat(target - pos())
		if d.length() <= radius:
			input.stop()
			return true
		steer(d, run and d.length() > 2.0)
		await tree.physics_frame
	input.stop()
	return false


## 전망대 위로(경사로): 경사 아래 → 경사 위 → 목표
func go_deck(target: Vector3, run: bool = false) -> bool:
	var rx: Vector2 = const_v2("RAMP_X", Vector2(-14.0, -11.0))
	var rz: Vector2 = const_v2("RAMP_Z", Vector2(-6.0, -2.3))
	var mid_x: float = (rx.x + rx.y) * 0.5
	for attempt: int in range(3):
		if on_deck():
			break
		# 경사 아래 가운데 → 카메라를 북쪽(경사 위)으로 → W로 곧게(8방향 키로 비스듬히 오르다 3 m 폭 경사 옆으로 떨어지지 않게)
		if not await go_to(Vector3(mid_x, 0.0, rz.y + 1.3), false, 40.0, 0.3):
			continue
		await align_camera(0.0, 2.0)
		input.press_combo("W", run, view_yaw())
		await until(func() -> bool: return pos().z < rz.x - 0.8 or (pos().y < 0.05 and pos().z < rz.y - 0.6), 6.0)
		input.stop()
		await settle(0.5)
	if not on_deck():
		event({"type": "nav_fail", "target": PcLog.vec(target), "pos": PcLog.vec(pos()), "what": "deck not reached"})
		return false
	return await walk_straight(target, run, 10.0)


## 전망대 윗면 위에 있는가(점프 턱·계단 중간은 아님)
func on_deck() -> bool:
	var dmin: Vector3 = const_v3("DECK_MIN", Vector3(-14.0, 0.0, -14.0))
	var dmax: Vector3 = const_v3("DECK_MAX", Vector3(-6.0, 1.5, -6.0))
	var p: Vector3 = pos()
	return p.y > dmax.y - 0.4 and p.x > dmin.x - 0.5 and p.x < dmax.x + 0.1 and p.z > dmin.z - 0.5 and p.z < dmax.z + 0.3


## 전망대에서 내려오기(계단): 계단 위 → 계단 아래
func leave_deck() -> bool:
	if not on_deck():
		return true
	var sz: Vector2 = const_v2("STAIR_Z", Vector2(-12.0, -8.0))
	var dmax: Vector3 = const_v3("DECK_MAX", Vector3(-6.0, 1.5, -6.0))
	var steps: int = int(const_f("STAIR_STEPS", 5.0))
	var depth: float = const_f("STAIR_DEPTH", 0.5)
	var mid_z: float = (sz.x + sz.y) * 0.5
	if not await walk_straight(Vector3(dmax.x - 0.7, 0.0, mid_z), false, 10.0):
		return false
	return await walk_straight(Vector3(dmax.x + depth * float(steps) + 0.8, 0.0, mid_z), false, 6.0)


## 카메라 yaw를 Q·R 키로 목표에 맞춘다(사람처럼 누르고 — 가까우면 톡톡). 맞추면 true
func align_camera(target_yaw: float, tol_deg: float = 2.0, max_s: float = 6.0) -> bool:
	var limit: int = tick + roundi(max_s * TICK_HZ)
	while tick < limit:
		var d: float = rad_to_deg(angle_difference(view_yaw(), target_yaw))
		if absf(d) <= tol_deg:
			if input.is_held("Q"):
				input.key("Q", false)
			if input.is_held("R"):
				input.key("R", false)
			await ticks(20)    # 놓은 뒤 감쇠로 더 도는 몫(0.3 s)
			if absf(rad_to_deg(angle_difference(view_yaw(), target_yaw))) <= tol_deg:
				return true
			continue
		var want: String = "Q" if d > 0.0 else "R"
		var other: String = "R" if want == "Q" else "Q"
		if input.is_held(other):
			input.key(other, false)
		if absf(d) > 25.0:
			if not input.is_held(want):
				input.key(want, true)
			await tree.physics_frame
		else:
			if input.is_held(want):
				input.key(want, false)
			input.key(want, true)
			await ticks(1 if absf(d) < 8.0 else 3)
			input.key(want, false)
			await ticks(12)
	if input.is_held("Q"):
		input.key("Q", false)
	if input.is_held("R"):
		input.key("R", false)
	return false


## 제자리에서 그 방향을 보게(멈춘 채 크게 다르면 제자리 회전 — 키를 톡). 위치 변화가 거의 없다
func face(world_dir: Vector3) -> void:
	await settle(1.0)
	var want: float = yaw_of(world_dir)
	if absf(rad_to_deg(angle_difference(player.rotation.y, want))) < 8.0:
		return
	steer(world_dir, false)
	await ticks(3)
	input.stop()
	await ticks(20)


## NPC 몸에 바짝 붙었다가(틱마다 NPC 쪽으로 다시 겨눔 — 상자 몸을 미끄러져 지나치지 않게) 선 자리로 돌아와 NPC를 보고 E. 열렸으면 true
func bump_and_talk(npc_id: String, stand: Vector3) -> bool:
	var npc: Node3D = npc_node(npc_id)
	if npc == null:
		return false
	var before: int = int((counters["npc_interacted"] as Dictionary).get(npc_id, 0))
	# 일부러 NPC 몸을 미는 동안은 끼임 감시를 끈다(반대 키 2 s가 전망대 밖으로 걸어 나가 대본이 깨졌다 — 실측). 한 방향으로만 0.5 s
	stuck_watch = false
	var toward: Vector3 = flat(npc.global_position - pos())
	for t: int in range(30):
		steer(toward, false)
		await tree.physics_frame
	input.stop()
	await settle(0.4)
	await walk_straight(Vector3(stand.x, 0.0, stand.z), false, 3.0, 0.25)
	stuck_watch = true
	reset_stuck_window()
	await face(flat(npc.global_position - pos()))
	await ticks(5)
	var focus: String = focus_id()
	await tap("E", 4)
	await seconds(0.8)
	var after: int = int((counters["npc_interacted"] as Dictionary).get(npc_id, 0))
	event({"type": "talk", "npc": npc_id, "opened": after > before, "focus_before_e": focus,
			"dist": snappedf(flat(npc.global_position - pos()).length(), 0.001)})
	return after > before


## 회의록용 메타(끝날 때 meta.json)
func meta() -> Dictionary:
	var buses: Array[Dictionary] = []
	for b: int in range(AudioServer.bus_count):
		buses.append({"name": String(AudioServer.get_bus_name(b)), "volume_db": snappedf(AudioServer.get_bus_volume_db(b), 0.01),
				"mute": AudioServer.is_bus_mute(b)})
	var win: Window = host.get_window()
	var vi: Dictionary = Engine.get_version_info()
	return {"args": args, "ticks": tick, "physics_ticks_per_second": Engine.physics_ticks_per_second,
			"max_physics_steps_per_frame": Engine.max_physics_steps_per_frame, "godot": String(vi.get("string", "")),
			"window": [win.size.x, win.size.y] if win != null else [], "viewport": [host.get_viewport().get_visible_rect().size.x,
			host.get_viewport().get_visible_rect().size.y], "movie": Engine.get_write_movie_path() != "",
			"probe": probe.meta() if player != null else {}, "nav_walkable_cells": nav.walkable_count, "key_reasserts": input.reasserts,
			"counters": counters, "buses": buses, "shots": rec.shot_count}
