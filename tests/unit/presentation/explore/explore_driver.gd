extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 시험 허브(`presentation/explore/test_hub/test_hub.tscn`)를 띄우고 **입력을 흉내** 낸다.
## 입력 두 길(둘 다 제품과 같은 InputMap 액션 → InputManager → PlayerController):
##   ① key(): 실제 키 이벤트(InputEventKey 물리 키)를 Input.parse_input_event로 — InputMap 키 배정(ADR-0026 표)까지 지난다(걷기·달리기·점프·상호작용)
##   ② steer(): 액션 세기(Input.action_press(walk_*, 세기)) — 아날로그 방향으로 목표 지점까지 길 찾기(충돌 시나리오의 길 따라가기)
## 창이 포커스를 잃으면 엔진이 눌린 액션을 놓는다 → 누르고 있어야 할 액션은 매 물리 프레임 다시 확인해 다시 누른다(focus_reasserts로 셈).
## 끼임 감시(TEST_PLAN §3.14 충돌 시나리오 행): 입력을 1 s 내내 누르는 동안 1 s 사이 이동이 STUCK_MIN_MOVE 미만이면 기록(stuck_windows).
## 리그 = FakeRig(대역 — 보코 리그는 P2-D). NPC 리그도 FakeRig.

const HUB_SCENE: String = "res://presentation/explore/test_hub/test_hub.tscn"
const MOVE_ACTIONS: Array[StringName] = [&"walk_forward", &"walk_back", &"walk_left", &"walk_right"]
const ALL_ACTIONS: Array[StringName] = [&"walk_forward", &"walk_back", &"walk_left", &"walk_right", &"run", &"jump", &"interact",
		&"camera_orbit_left", &"camera_orbit_right"]
const KEY_OF: Dictionary = {&"walk_forward": KEY_W, &"walk_back": KEY_S, &"walk_left": KEY_A, &"walk_right": KEY_D,
		&"run": KEY_SHIFT, &"jump": KEY_SPACE, &"interact": KEY_E, &"camera_orbit_left": KEY_Q, &"camera_orbit_right": KEY_R}
const STUCK_WINDOW_FRAMES: int = 60      # 1 s(물리 60 Hz)
const STUCK_MIN_MOVE: float = 0.05       # m — "이동 0"의 판정 여유

var suite: Node = null
var hub: WorldHubController = null
var input: InputManager = null
var rig: FakeRig = null
var npc_rigs: Dictionary = {}
var held: Dictionary = {}                # action → 세기(다시 누르기 감시)
var focus_reasserts: int = 0
var frames_run: int = 0
var stuck_windows: Array[String] = []
var offscreen_frames: Array[String] = []
var watch_label: String = ""
var watch_stuck: bool = true             # 벽 밀기처럼 일부러 멈춰 있는 구간에서는 끈다
var _trail: Array[Dictionary] = []       # {"pos": Vector3, "input": bool}


func open(p_suite: Node, with_rig: bool = true) -> void:
	suite = p_suite
	input = InputManager.new()
	input.name = "ExploreTestInput"
	suite.add_child(input)
	rig = FakeRig.new() if with_rig else null
	npc_rigs = {&"test_guide": FakeRig.new(), &"test_builder": FakeRig.new()}
	hub = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(null, {"input": input, "player_rig": rig, "npc_rigs": npc_rigs})
	suite.add_child(hub)
	await physics(10)


func close() -> void:
	release_all()
	if hub != null and is_instance_valid(hub):
		hub.queue_free()
	if input != null and is_instance_valid(input):
		input.queue_free()
	await suite.get_tree().process_frame
	await suite.get_tree().process_frame


func player() -> PlayerController:
	return hub.get_player()


func camera() -> CameraController:
	return hub.get_camera_controller()


# ------------------------------------------------------------------------------------------------ 프레임
## 물리 프레임 n개(매 프레임: 누른 액션 다시 확인 · 끼임 감시 · 화면 이탈 감시)
func physics(n: int) -> void:
	for i: int in range(n):
		_guard()
		await suite.get_tree().physics_frame
		_observe()


func seconds(s: float) -> void:
	await physics(int(round(s * Engine.physics_ticks_per_second)))


## 조건이 참이 될 때까지(최대 max_s 초). 참이 됐으면 true
func until(cond: Callable, max_s: float) -> bool:
	var limit: int = int(round(max_s * Engine.physics_ticks_per_second))
	for i: int in range(limit):
		if bool(cond.call()):
			return true
		await physics(1)
	return bool(cond.call())


# ------------------------------------------------------------------------------------------------ 입력 ① 실제 키 이벤트
func key(action: StringName, pressed: bool) -> void:
	var ev := InputEventKey.new()
	var code: Key = KEY_OF[action]
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()     # 다음 프레임을 기다리지 않고 지금 액션 상태·_unhandled_input까지
	if pressed:
		held[action] = 1.0
	else:
		held.erase(action)


## 키를 한 번 눌렀다 뗀다(눌림 1회 액션 — jump·interact)
func tap(action: StringName, hold_frames: int = 3) -> void:
	key(action, true)
	await physics(hold_frames)
	key(action, false)
	await physics(1)


# ------------------------------------------------------------------------------------------------ 입력 ② 액션 세기(방향 잡기)
## 세계 수평 방향으로 걷게 하는 이동 액션 세기를 건다(카메라 기준으로 바꿔서 — 제품과 같은 InputManager 경로)
func steer(world_dir: Vector3, run_held: bool = false, strength: float = 1.0) -> void:
	var flat := Vector3(world_dir.x, 0.0, world_dir.z)
	if flat.length_squared() < 1e-6:
		stop_moving()
		return
	var local: Vector3 = flat.normalized().rotated(Vector3.UP, -camera().get_view_yaw()) * clampf(strength, 0.0, 1.0)
	_set_action(&"walk_right", maxf(local.x, 0.0))
	_set_action(&"walk_left", maxf(-local.x, 0.0))
	_set_action(&"walk_back", maxf(local.z, 0.0))
	_set_action(&"walk_forward", maxf(-local.z, 0.0))
	_set_action(&"run", 1.0 if run_held else 0.0)


func stop_moving() -> void:
	for a: StringName in MOVE_ACTIONS:
		_set_action(a, 0.0)
	_set_action(&"run", 0.0)


## 목표 지점(수평)까지 길 찾기. 도착(수평 거리 ≤ radius)하면 true. 길을 가는 동안 끼임·화면 이탈을 감시한다.
func go_to(target: Vector3, run_held: bool, max_s: float, radius: float = 0.35) -> bool:
	var limit: int = int(round(max_s * Engine.physics_ticks_per_second))
	for i: int in range(limit):
		var p: Vector3 = player().global_position
		var d := Vector3(target.x - p.x, 0.0, target.z - p.z)
		if d.length() <= radius:
			stop_moving()
			return true
		# 다가가면 늦춘다(지나치며 맴돌지 않게): 1.5 m 안 = 걷기, 0.6 m 안 = 세기를 거리에 비례(최소 0.45 — 액션 데드존 0.2를 넘겨 약 0.9 m/s)
		var dist: float = d.length()
		steer(d, run_held and dist > 1.5, clampf(dist / 0.6, 0.45, 1.0))
		await physics(1)
	stop_moving()
	return false


func release_all() -> void:
	for a: StringName in ALL_ACTIONS:
		if KEY_OF.has(a):
			var ev := InputEventKey.new()
			ev.physical_keycode = KEY_OF[a]
			ev.keycode = KEY_OF[a]
			ev.pressed = false
			Input.parse_input_event(ev)
		Input.action_release(a)
	Input.flush_buffered_events()
	held.clear()


func reset_watch(label: String) -> void:
	watch_label = label
	_trail.clear()


func _set_action(action: StringName, strength: float) -> void:
	if strength > 0.001:
		Input.action_press(action, strength)
		held[action] = strength
	else:
		Input.action_release(action)
		held.erase(action)


## 포커스를 잃어 엔진이 놓은 액션을 다시 누른다
func _guard() -> void:
	for a: Variant in held.keys():
		var action := StringName(a)
		if not Input.is_action_pressed(action):
			Input.action_press(action, float(held[action]))
			focus_reasserts += 1


func _observe() -> void:
	frames_run += 1
	if hub == null or not is_instance_valid(hub):
		return
	var p: PlayerController = player()
	var moving_input: bool = false
	for a: StringName in MOVE_ACTIONS:
		if held.has(a):
			moving_input = true
	_trail.append({"pos": p.global_position, "input": moving_input and watch_stuck and not p.is_recovering()})
	if _trail.size() > STUCK_WINDOW_FRAMES + 1:
		_trail.pop_front()
	if _trail.size() == STUCK_WINDOW_FRAMES + 1:
		var all_input: bool = true
		for e: Dictionary in _trail:
			if not bool(e["input"]):
				all_input = false
				break
		if all_input:
			var a0: Vector3 = _trail[0]["pos"]
			var a1: Vector3 = _trail[_trail.size() - 1]["pos"]
			if a0.distance_to(a1) < STUCK_MIN_MOVE:
				stuck_windows.append("%s @%s moved %.3f m in 1 s" % [watch_label, str(a1), a0.distance_to(a1)])
				_trail.clear()
	if not p.is_recovering() and not camera().is_holding():
		var head: Vector3 = p.global_position + Vector3.UP * PlayerTuning.BODY_HEIGHT
		if not camera().is_target_on_screen(head):
			offscreen_frames.append("%s @%s" % [watch_label, str(p.global_position)])
