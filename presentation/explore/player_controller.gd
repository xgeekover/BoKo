class_name PlayerController
extends CharacterBody3D
## 탐험 모드 물리 이동(ARCHITECTURE §5.15 — 허브 씬 Player, player.tscn). 걷기·달리기(입력 세기·달리기 키)·이동 방향으로 몸 돌리기·
## 제자리 회전(멈춘 채 크게 방향을 바꿀 때 — rig `turn`)·점프(코요테·입력 버퍼)·상호작용(InteractionArea가 고른 대상 하나)·
## 경사(floor_max_angle 46° — 그보다 완만하면 미끄러지지 않음, 가파르면 오르지 못하고 미끄러져 내려옴: 다리 광선이 받치는 면도 따로 본다 — A-06)·계단 오르기(step up ≤ 0.3 m — 몸통 캡슐을 0.3 m 띄우고 그 아래를 "다리" 광선
## SeparationRayShape3D가 받친다: 광선이 다음 단 윗면에 닿으면 몸을 들어 올린다 — Godot 문서의 계단 방식)·좁은 틈(지름 0.6 m)·
## 끼임 방지(StuckWatchdog)·
## 섬 밖 낙하 → 1.0 s 뒤 **정해진 복귀 지점**(허브가 준 복귀 지점 가운데 마지막 안전 지점에 가장 가까운 것, 없으면 시작 지점 — 벌점 없음)에
## **구름 퐁**(GAME_DESIGN §4.1.2·§3.4 — 발밑에 작은 구름이 퐁 나타나 받아 주고 리그 `fail {kind: fall}`, CLOUD_POP_SEC 동안 조작 쉼 — 수정 라운드 A-05).
## 모양·애니메이션은 주입받은 CharacterRig의 set_locomotion·play_state만 부른다 — 구체 리그 클래스를 모른다(§9, 리그 교체 시험).
## 리그가 없으면 자리 표시 캡슐을 보인다(P2 시험 허브 — 보코 리그 연결은 P2-D).
## 입력은 InputManager만(EXPLORE 문맥일 때만 값이 나온다 — 모달·퍼즐 중 이동 0). 퍼즐 모드에는 없다(REQ-MODE-902).
## 트리 일시정지 때 멈춘다(process_mode 상속 — 허브 루트 PAUSABLE, §7.1). 수치 = PlayerTuning(정본 GAME_DESIGN §4.1.2).
## (P6-EX — OD-11 클릭 이동) walk_to(자리): 키 입력이 없는 동안 그 자리 쪽 수평 방향을 이동 입력 대신 쓴다(세기 1 = 걷기 · 달리기 키 그대로).
##   끝 = 신호 walk_finished(arrived · cancelled(키 이동 · 입력 꺼짐 · 순간 이동 · 낙하) · stuck(끼임 감시 StuckWatchdog가 걸림 — 그대로 재사용) ·
##   blocked(벽에 막혀 WALK_BLOCKED_SEC 동안 거의 못 감) · timeout). 길 찾기는 없다(곧게 — 메모 N-EX-05).
## (P6-EX — CR-AR) 입력이 있으면(이동 · 클릭 이동 · 점프 · 상호작용) 리그에 reset_idle_timer()((P6-I0) CharacterRig 계약 메서드 — ARCHITECTURE v0.9.18 §9.1).
signal interacted(target_id: StringName)             # NPC·게시판·물체 — WorldHubController가 받는다
signal focus_target_changed(target_id: StringName)   # 가장 가까운 상호작용 대상(&"" = 없음) — HUD 말풍선
signal fell_and_recovered()                          # 섬 밖 낙하 → 1.0 s 뒤 복귀 지점(벌점 없음)
signal unstuck(recovered_to_point: bool)             # 끼임 감시가 빠져나오기를 했다(진단 — 1단계 들어 올림 false · 2단계 복귀 지점 true)
signal jumped()                                      # 점프가 시작됐다(P2-D — 효과음·진단. 계약 신호 3개는 그대로)
signal landed(fall_speed: float)                     # 공중(≥ LAND_MIN_AIR_SEC)에서 바닥에 닿았다 — fall_speed = 닿기 직전 아래 속도 m/s(P2-D 효과음)
signal cloud_popped()                                # 낙하 복귀 순간 "구름 퐁"이 시작됐다(수정 라운드 A-05 — 효과음·진단)
signal walk_finished(reason: StringName)             # (P6 클릭 이동) arrived · cancelled · stuck · blocked · timeout

const BODY_CENTER: float = PlayerTuning.BODY_HEIGHT * 0.5
const SECOND_TRIP_WINDOW_SEC: float = 3.0
const LAND_MIN_AIR_SEC: float = 0.12        # 이보다 짧은 공중(계단 한 단 등)은 착지로 치지 않는다
const CLOUD_PUFF_SCALE: float = 0.55        # 구름 퐁 구름 크기(생성기 구름 약 2.2 m 폭 → 약 1.2 m — 보코 발밑을 덮는다)
const CLOUD_PUFF_LIFT: float = 0.1          # 발밑에서 이만큼 위가 구름 가운데(윗면 약 0.35 m — 리그가 쏙 가라앉는 깊이)
const WALK_ARRIVE_RADIUS: float = 0.3       # (P6 클릭 이동) 이만큼(수평) 안이면 다 왔다
const WALK_BLOCKED_SEC: float = 0.5         # 벽에 막혀 거의 못 가는 시간이 이만큼 이어지면 그만
const WALK_MAX_SEC: float = 15.0            # 안전 장치 — 이 시간 안에 못 가면 그만

var _services: AppServices = null
var _input: InputManager = null
var _rig: CharacterRig = null
var _camera: CameraController = null
var _input_enabled: bool = true

var _rig_socket: Node3D = null
var _placeholder: Node3D = null
var _interaction: InteractionArea = null
var _watchdog := StuckWatchdog.new()

var _coyote: float = 0.0
var _jump_buffer: float = 0.0
var _floor_time: float = 0.0
var _turn_left: float = 0.0
var _turn_from: float = 0.0
var _turn_to: float = 0.0
var _locomotion: float = -1.0

var _spawn: Vector3 = Vector3.ZERO
var _recovery_points := PackedVector3Array()
var _fall_limit: float = -INF
var _last_safe: Vector3 = Vector3.ZERO
var _recovering: bool = false
var _recover_left: float = 0.0
var _since_trip: float = 999.0
var _air_time: float = 0.0
var _cloud: MeshInstance3D = null   # 발밑 구름(구름 퐁 — 평소 숨김)
var _popping: bool = false
var _pop_left: float = 0.0
var _pop_tween: Tween = null
var _move_yaw: float = 0.0          # 이동 입력을 세계 방향으로 바꿀 때 쓰는 카메라 yaw — 같은 입력을 누르는 동안 고정(A-02)
var _move_latch := Vector2.ZERO     # 그 yaw를 잡을 때의 이동 입력(이것과 MOVE_RELATCH_DEG 넘게 달라지면 다시 잡는다)
var _steep_normal := Vector3.ZERO   # 이번 프레임 발밑·앞 발끝의 가파른 면 법선(없으면 ZERO — A-06, 끼임 감시가 벽으로 본다)
var _walking: bool = false          # (P6 클릭 이동) walk_to 중
var _walk_target := Vector3.ZERO
var _walk_radius: float = WALK_ARRIVE_RADIUS
var _walk_left: float = 0.0
var _walk_blocked: float = 0.0

var jumps: int = 0                 # 진단·시험: 점프 횟수
## 계측 구간(PERFORMANCE_PLAN §1.2 `player_ms` — "탐험 PlayerController 물리 처리", 감싸기는 presentation 쪽에서만): 주면 물리 처리 한 번이
## 끝날 때마다 걸린 µs로 부른다(`func(usec: int)`). 허브가 PerfSampler(오버레이·벤치)를 받으면 넣는다(P2-D). 비면 재지 않는다.
var script_timer: Callable = Callable()
var recoveries: int = 0            # 진단·시험: 낙하 복귀 횟수


func _init() -> void:
	collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_PLAYER)
	collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD) | PlayerTuning.bit(PlayerTuning.LAYER_NPC) \
			| PlayerTuning.bit(PlayerTuning.LAYER_BOUNDARY)
	floor_max_angle = deg_to_rad(PlayerTuning.FLOOR_MAX_ANGLE_DEG)
	floor_snap_length = PlayerTuning.FLOOR_SNAP
	floor_stop_on_slope = true
	floor_constant_speed = true
	floor_block_on_wall = true
	safe_margin = PlayerTuning.SAFE_MARGIN
	# 몸통 캡슐(발밑 0.3 m 위부터 머리 1.2 m까지) + 다리 광선(발밑까지 — 계단·경사에서 몸을 받친다, slide_on_slope 끔 = 계단 모서리에서도 위로 받침. 46°보다 가파른 면은 _steep_normal_at이 따로 본다)
	var shape := CollisionShape3D.new()
	shape.name = "Body"
	var capsule := CapsuleShape3D.new()
	capsule.radius = PlayerTuning.BODY_RADIUS
	capsule.height = PlayerTuning.BODY_HEIGHT - PlayerTuning.STEP_HEIGHT
	shape.shape = capsule
	shape.position = Vector3(0.0, PlayerTuning.STEP_HEIGHT + capsule.height * 0.5, 0.0)
	add_child(shape)
	var legs := CollisionShape3D.new()
	legs.name = "Legs"
	var ray := SeparationRayShape3D.new()
	ray.length = PlayerTuning.STEP_HEIGHT + PlayerTuning.LEG_RAY_OVERLAP
	ray.slide_on_slope = false
	legs.shape = ray
	legs.position = Vector3(0.0, PlayerTuning.STEP_HEIGHT + PlayerTuning.LEG_RAY_OVERLAP, 0.0)
	legs.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	add_child(legs)
	_rig_socket = Node3D.new()
	_rig_socket.name = "RigSocket"
	add_child(_rig_socket)
	_placeholder = _make_placeholder()
	add_child(_placeholder)
	_cloud = _make_cloud_puff()
	add_child(_cloud)
	_interaction = InteractionArea.new()
	_interaction.name = "InteractionArea"
	_interaction.position = Vector3(0.0, BODY_CENTER, 0.0)
	add_child(_interaction)
	_interaction.target_changed.connect(_on_target_changed)


func setup(services: AppServices, input: InputManager, rig: CharacterRig, camera: CameraController) -> void:
	_services = services
	set_input(input)
	set_camera(camera)
	set_rig(rig)


func set_input(input: InputManager) -> void:
	if _input != null and _input.action_triggered.is_connected(_on_action):
		_input.action_triggered.disconnect(_on_action)
	_input = input
	if _input != null:
		_input.action_triggered.connect(_on_action)


func set_camera(camera: CameraController) -> void:
	_camera = camera


## 리그 주입(RigFactory가 만든 것 — 구체 클래스를 모른다). null이면 자리 표시 캡슐. 앞 리그는 소켓에서 떼어 버린다.
func set_rig(rig: CharacterRig) -> void:
	if _rig == rig:
		return
	if _rig != null and is_instance_valid(_rig):
		if _rig.state_finished.is_connected(_on_rig_state_finished):
			_rig.state_finished.disconnect(_on_rig_state_finished)
		if _rig.get_parent() == _rig_socket:
			_rig_socket.remove_child(_rig)
			_rig.queue_free()
	_rig = rig
	_locomotion = -1.0
	if _rig != null:
		if _rig.get_parent() != null:
			_rig.get_parent().remove_child(_rig)
		_rig_socket.add_child(_rig)
		_rig.position = Vector3.ZERO
		_rig.rotation = Vector3.ZERO
		_rig.state_finished.connect(_on_rig_state_finished)
	_placeholder.visible = _rig == null
	_push_locomotion(0.0)


func get_rig() -> CharacterRig:
	return _rig


## 대화·컷신·전환 중 false — 이동 0, 점프·상호작용 무시(속도는 감속으로 멈춘다)
func set_input_enabled(enabled: bool) -> void:
	_input_enabled = enabled
	if not enabled:
		_jump_buffer = 0.0
		_watchdog.reset()
		_end_walk(&"cancelled")


func is_input_enabled() -> bool:
	return _input_enabled


## 마커 위치로(속도 0). facing = 바라볼 수평 방향(0이면 그대로)
func place_at(target_position: Vector3, facing: Vector3) -> void:
	global_position = target_position
	velocity = Vector3.ZERO
	var flat := Vector3(facing.x, 0.0, facing.z)
	if flat.length_squared() > 1e-6:
		rotation.y = ExploreLocomotion.yaw_of(flat)
	_last_safe = target_position
	_turn_left = 0.0
	_jump_buffer = 0.0
	_coyote = 0.0
	_floor_time = 0.0
	_air_time = 0.0
	_move_latch = Vector2.ZERO
	_stop_cloud_pop()
	_watchdog.reset()
	_end_walk(&"cancelled")
	_push_locomotion(0.0)
	if _camera != null and _camera.is_inside_tree():
		_camera.snap(true)


## 허브가 준다: 시작 지점(복귀 지점이 없을 때의 복귀 지점 · 복귀 뒤 바라볼 쪽) · 정해진 복귀 지점들 · 이 높이 아래 = 섬 밖
func set_spawn(spawn_position: Vector3) -> void:
	_spawn = spawn_position
	if _fall_limit == -INF:
		_fall_limit = spawn_position.y - PlayerTuning.FALL_BELOW_SPAWN


func set_recovery_points(points: PackedVector3Array) -> void:
	_recovery_points = points.duplicate()


func set_fall_limit(y: float) -> void:
	_fall_limit = y


func get_fall_limit() -> float:
	return _fall_limit


func is_recovering() -> bool:
	return _recovering


## 복귀 지점에서 "구름 퐁" 연출 중(조작을 받지 않는다)
func is_cloud_popping() -> bool:
	return _popping


func get_last_safe_position() -> Vector3:
	return _last_safe


func get_interaction_area() -> InteractionArea:
	return _interaction


func get_focus_target_id() -> StringName:
	return _interaction.get_target_id()


func get_horizontal_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()


func get_facing() -> Vector3:
	return ExploreLocomotion.facing_of(rotation.y)


func is_turning_in_place() -> bool:
	return _turn_left > 0.0


func get_watchdog() -> StuckWatchdog:
	return _watchdog


## (P6 클릭 이동) 그 자리(수평)까지 곧게 걷기 시작 — stop_radius 안에 들면 arrived. 입력이 꺼졌거나 복귀 중이면 false.
## 걷는 중에 다시 부르면 앞 것은 cancelled로 끝나고 새로 간다
func walk_to(point: Vector3, stop_radius: float = WALK_ARRIVE_RADIUS) -> bool:
	if not _input_enabled or _recovering or _popping or not is_inside_tree():
		return false
	_end_walk(&"cancelled")
	_walk_target = point
	_walk_radius = maxf(stop_radius, WALK_ARRIVE_RADIUS)
	_walk_left = WALK_MAX_SEC
	_walk_blocked = 0.0
	_walking = true
	_watchdog.reset()
	_poke_idle()
	return true


func cancel_walk() -> void:
	_end_walk(&"cancelled")


func is_walking() -> bool:
	return _walking


func get_walk_target() -> Vector3:
	return _walk_target


func _end_walk(reason: StringName) -> void:
	if not _walking:
		return
	_walking = false
	walk_finished.emit(reason)


## 클릭 이동 한 프레임의 방향(세기 1) — 다 왔으면 arrived · 시간이 다 되면 timeout(둘 다 ZERO)
func _walk_direction(delta: float) -> Vector3:
	_walk_left -= delta
	var flat := Vector3(_walk_target.x - global_position.x, 0.0, _walk_target.z - global_position.z)
	if flat.length() <= _walk_radius:
		_end_walk(&"arrived")
		return Vector3.ZERO
	if _walk_left <= 0.0:
		_end_walk(&"timeout")
		return Vector3.ZERO
	return flat.normalized()


## 입력이 있었다 → 리그 두리번 시계를 처음부터(P6-AR reset_idle_timer — (P6-I0) CharacterRig 계약 메서드, ARCHITECTURE v0.9.18 §9.1)
func _poke_idle() -> void:
	if _rig != null:
		_rig.reset_idle_timer()


## 낙하 복귀 지점: 정해진 복귀 지점 가운데 마지막 안전 지점에 가장 가까운 것(없으면 시작 지점)
func recovery_target() -> Vector3:
	if _recovery_points.is_empty():
		return _spawn
	var best: Vector3 = _recovery_points[0]
	var best_d: float = INF
	for p: Vector3 in _recovery_points:
		var d: float = Vector2(p.x - _last_safe.x, p.z - _last_safe.z).length()
		if d < best_d:
			best_d = d
			best = p
	return best


func _physics_process(delta: float) -> void:
	if not script_timer.is_valid():
		_physics_step(delta)
		return
	var t0: int = Time.get_ticks_usec()
	_physics_step(delta)
	script_timer.call(Time.get_ticks_usec() - t0)


func _physics_step(delta: float) -> void:
	if _recovering:
		_process_recovery(delta)
		return
	if _popping:
		_pop_left -= delta
		if _pop_left <= 0.0:
			_stop_cloud_pop()
	var accepting: bool = _input_enabled and _input != null and not _popping
	var move: Vector2 = _input.get_move_vector() if accepting else Vector2.ZERO
	var run_held: bool = _input.is_run_held() if accepting else false
	var dir: Vector3 = ExploreLocomotion.world_direction(move, _input_view_yaw(move))
	if _walking:
		if not accepting or move.length_squared() > 1e-6:
			_end_walk(&"cancelled")                 # 키 이동이 이긴다(클릭 이동은 덧붙인 것)
		else:
			dir = _walk_direction(delta)
	if accepting and (_walking or move.length_squared() > 1e-6):
		_poke_idle()
	var strength: float = dir.length()
	var on_floor: bool = is_on_floor()
	var hspeed: float = get_horizontal_speed()
	# --- 가파른 비탈(A-06): 다리 광선은 닿은 면이 무엇이든 위로 받치므로(slide_on_slope 끔 — 계단 모서리에서 필요) 46°보다 가파른 면은
	#     여기서 따로 본다 — 발밑이 가파르면 미끄러져 내려오고(점프·안전 지점 없음), 발밑·이동 방향 앞 발끝이 가파르면 오르막 쪽 속도를 뺀다
	var steep_under: Vector3 = _steep_normal_at(global_position) if on_floor else Vector3.ZERO
	var steep_ahead: Vector3 = steep_under
	if steep_ahead == Vector3.ZERO and on_floor and strength > 0.0:
		steep_ahead = _steep_normal_at(global_position + dir.normalized() * PlayerTuning.BODY_RADIUS)
	_steep_normal = steep_ahead
	var walkable: bool = on_floor and steep_under == Vector3.ZERO
	# --- 바닥·점프 시간
	if walkable:
		_coyote = PlayerTuning.COYOTE_SEC
		_floor_time += delta
	else:
		_coyote = maxf(_coyote - delta, 0.0)
		_floor_time = 0.0
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	_since_trip += delta
	# --- 몸 돌리기: 제자리 회전(멈춘 채 크게 바꿀 때) / 이동 방향으로 감쇠 회전
	if _turn_left > 0.0:
		_turn_left = maxf(_turn_left - delta, 0.0)
		var t: float = 1.0 - _turn_left / PlayerTuning.TURN_IN_PLACE_SEC
		rotation.y = wrapf(_turn_from + angle_difference(_turn_from, _turn_to) * t, -PI, PI)
	elif strength > 0.0:
		var want_yaw: float = ExploreLocomotion.yaw_of(dir)
		if walkable and ExploreLocomotion.needs_turn_in_place(rotation.y, want_yaw, hspeed):
			_start_turn_in_place(want_yaw)
		else:
			rotation.y = ExploreLocomotion.turn_toward(rotation.y, want_yaw, PlayerTuning.TURN_RATE, delta)
	# --- 수평 속도(제자리 회전 중에는 0으로)
	var target_vel := Vector3.ZERO
	if strength > 0.0 and _turn_left <= 0.0:
		target_vel = dir.normalized() * ExploreLocomotion.target_speed(strength, run_held)
	if steep_ahead != Vector3.ZERO:
		target_vel = _without_uphill(target_vel, steep_ahead)
	var hv: Vector3 = ExploreLocomotion.approach_velocity(velocity, target_vel, on_floor, delta)
	if steep_under != Vector3.ZERO:
		hv = _slide_down(_without_uphill(hv, steep_under), velocity, steep_under, delta)
	# --- 수직 속도·점프
	var vy: float = velocity.y
	if on_floor and vy <= 0.0:
		vy = 0.0
	else:
		vy = ExploreLocomotion.apply_gravity(vy, delta)
	if _jump_buffer > 0.0 and _coyote > 0.0 and accepting:
		vy = PlayerTuning.jump_velocity()
		_jump_buffer = 0.0
		_coyote = 0.0
		_turn_left = 0.0
		jumps += 1
		if _rig != null:
			_rig.play_state(&"jump", {})
		jumped.emit()
	velocity = Vector3(hv.x, vy, hv.z)
	# --- 미끄러지며 이동(계단은 다리 광선이 들어 올린다 — _init)
	var before: Vector3 = global_position
	var was_on_floor: bool = on_floor
	var fall_speed: float = maxf(-velocity.y, 0.0)
	move_and_slide()
	var after: Vector3 = global_position
	var moved: float = Vector2(after.x - before.x, after.z - before.z).length() + absf(after.y - before.y)
	on_floor = is_on_floor()
	if on_floor:
		if not was_on_floor and _air_time >= LAND_MIN_AIR_SEC:
			landed.emit(fall_speed)
		_air_time = 0.0
	else:
		_air_time += delta
	# --- 끼임 감시
	var wants_move: bool = strength > 0.0 and _turn_left <= 0.0
	var blocked: bool = _blocked_by_wall(dir)
	var vertical: bool = absf(velocity.y) > 0.5
	if _watchdog.update(delta, wants_move, moved, blocked, on_floor, vertical):
		_unstick()
	if _walking:
		_walk_blocked = _walk_blocked + delta if blocked and moved < PlayerTuning.WALK_SPEED * delta * 0.25 else 0.0
		if _walk_blocked >= WALK_BLOCKED_SEC:
			_end_walk(&"blocked")
	# --- 안전 지점 기억(가파른 비탈 위는 안전 지점이 아니다 — _floor_time이 0)
	if on_floor and _floor_time >= PlayerTuning.SAFE_POINT_MIN_FLOOR_SEC:
		_last_safe = global_position
	# --- 섬 밖 낙하
	if global_position.y < _fall_limit:
		_begin_fall()
		return
	# --- 리그·상호작용 대상
	_push_locomotion(ExploreLocomotion.speed_ratio(get_horizontal_speed()) if on_floor or _locomotion < 0.0 else _locomotion_or_zero())
	if accepting:
		_interaction.refresh(global_position + Vector3.UP * BODY_CENTER, get_facing())
	else:
		_interaction.clear()


## 이동 기준 카메라 yaw(A-02): 이동 입력을 새로 누르거나 방향을 MOVE_RELATCH_DEG 넘게 바꾸면, 또는 카메라를 손으로 돌리는 중이면 지금 카메라
## yaw로 다시 잡는다. 같은 입력을 누르고 있는 동안 **자동 정렬로** 카메라가 돌아도 기준은 그대로 — 카메라가 돌면 "오른쪽"도 같이 돌아
## 옆·비스듬히 누르는 동안 원을 그리던 되먹임을 끊는다(카메라는 걷는 방향 뒤로 돌아 멈추고, 보코는 누른 방향으로 곧게 간다).
func _input_view_yaw(move: Vector2) -> float:
	var cam_yaw: float = _camera.get_view_yaw() if _camera != null else 0.0
	if move.length_squared() < 1e-6:
		_move_latch = Vector2.ZERO
		_move_yaw = cam_yaw
	elif _move_latch == Vector2.ZERO or absf(move.angle_to(_move_latch)) > deg_to_rad(PlayerTuning.MOVE_RELATCH_DEG) \
			or (_camera != null and _camera.is_turning_by_hand()):
		_move_latch = move
		_move_yaw = cam_yaw
	return _move_yaw


func _start_turn_in_place(want_yaw: float) -> void:
	_turn_from = rotation.y
	_turn_to = want_yaw
	_turn_left = PlayerTuning.TURN_IN_PLACE_SEC
	if _rig != null:
		_rig.play_state(&"turn", {"direction": ExploreLocomotion.turn_direction_name(_turn_from, _turn_to)})


## 이 자리 발밑(다리 광선 자리) 면의 법선이 FLOOR_MAX_ANGLE_DEG보다 가파르면 그 법선, 아니면 Vector3.ZERO(A-06).
## 광선 = 다리 광선과 같은 구간(발 위 STEP_HEIGHT + 겹침 → 발 아래 0.1 m). 거의 수직인 면(n.y ≤ 0.05 — 벽 옆면 모서리)은 벽이 맡으니 뺀다.
func _steep_normal_at(feet: Vector3) -> Vector3:
	if not is_inside_tree():
		return Vector3.ZERO
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return Vector3.ZERO
	var top: Vector3 = feet + Vector3.UP * (PlayerTuning.STEP_HEIGHT + PlayerTuning.LEG_RAY_OVERLAP)
	var q := PhysicsRayQueryParameters3D.create(top, feet + Vector3.DOWN * 0.1, PlayerTuning.bit(PlayerTuning.LAYER_WORLD), [get_rid()])
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return Vector3.ZERO
	var n: Vector3 = hit["normal"]
	if n.y < cos(floor_max_angle) and n.y > 0.05:
		return n
	return Vector3.ZERO


## 수평 속도에서 가파른 면 오르막 쪽 성분을 뺀다(법선의 수평 성분 = 내리막 쪽)
static func _without_uphill(v: Vector3, steep: Vector3) -> Vector3:
	var down := Vector3(steep.x, 0.0, steep.z)
	if down.length_squared() < 1e-8:
		return v
	down = down.normalized()
	var into: float = v.dot(-down)
	if into <= 0.0:
		return v
	return v + down * into


## 가파른 면 위: 내리막 쪽으로 미끄러진다 — 지난 프레임 내리막 속도에서 STEEP_SLIDE_ACCEL로 STEEP_SLIDE_SPEED까지(땅 감속을 받지 않는다)
static func _slide_down(v: Vector3, prev: Vector3, steep: Vector3, delta: float) -> Vector3:
	var down := Vector3(steep.x, 0.0, steep.z)
	if down.length_squared() < 1e-8:
		return v
	down = down.normalized()
	var want: float = minf(maxf(prev.dot(down), 0.0) + PlayerTuning.STEEP_SLIDE_ACCEL * delta, PlayerTuning.STEEP_SLIDE_SPEED)
	var along: float = v.dot(down)
	if along >= want:
		return v
	return v + down * (want - along)


## 입력 방향을 막는 가파른 면에 닿아 있는가(벽 밀기 = 끼임 아님). 46°보다 가파른 비탈(다리 광선이 받쳐 충돌로는 안 보인다 — A-06)도 벽
func _blocked_by_wall(dir: Vector3) -> bool:
	if dir.length_squared() < 1e-6:
		return false
	var d: Vector3 = dir.normalized()
	if _steep_normal != Vector3.ZERO and Vector3(_steep_normal.x, 0.0, _steep_normal.z).normalized().dot(d) < -0.2:
		return true
	for i: int in range(get_slide_collision_count()):
		var c: KinematicCollision3D = get_slide_collision(i)
		var n: Vector3 = c.get_normal()
		if n.y < cos(floor_max_angle) and Vector3(n.x, 0.0, n.z).normalized().dot(d) < -0.2:
			return true
	return false


## 끼임 빠져나오기: 1단계 살짝 들어 올림 · 3 s 안에 또 걸리면 2단계 복귀 지점으로
func _unstick() -> void:
	_end_walk(&"stuck")
	if _since_trip < SECOND_TRIP_WINDOW_SEC:
		_since_trip = 999.0
		place_at(recovery_target(), _spawn - recovery_target())
		unstuck.emit(true)
		return
	_since_trip = 0.0
	global_position += Vector3.UP * PlayerTuning.STUCK_NUDGE_UP
	velocity = Vector3.ZERO
	unstuck.emit(false)


func _begin_fall() -> void:
	_end_walk(&"cancelled")
	_recovering = true
	_recover_left = PlayerTuning.FALL_RECOVER_DELAY_SEC
	_turn_left = 0.0
	_jump_buffer = 0.0
	_interaction.clear()
	_push_locomotion(0.0)
	if _camera != null:
		_camera.hold(true)


func _process_recovery(delta: float) -> void:
	_recover_left -= delta
	velocity = Vector3(0.0, ExploreLocomotion.apply_gravity(velocity.y, delta), 0.0)
	move_and_slide()
	if _recover_left > 0.0:
		return
	_recovering = false
	var target: Vector3 = recovery_target()
	if _camera != null:
		_camera.hold(false)
	place_at(target, _spawn - target)
	recoveries += 1
	_start_cloud_pop()
	fell_and_recovered.emit()


## 구름 퐁(A-05): 발밑 구름이 퐁 커졌다 잠깐 받친 뒤 줄어 사라진다 + 리그 `fail {kind: fall}`(쏙 가라앉았다 퐁 튕김·웃음 — P2-A 연출).
## CLOUD_POP_SEC 동안 이동·점프·상호작용을 받지 않는다(연출이 보이게). place_at(다른 순간 이동)이 끊는다.
func _start_cloud_pop() -> void:
	_popping = true
	_pop_left = PlayerTuning.CLOUD_POP_SEC
	_cloud.visible = true
	_cloud.scale = Vector3.ONE * 0.2
	if _pop_tween != null and _pop_tween.is_valid():
		_pop_tween.kill()
	var d: float = PlayerTuning.CLOUD_POP_SEC
	var full := Vector3.ONE * CLOUD_PUFF_SCALE
	_pop_tween = create_tween()
	_pop_tween.tween_property(_cloud, "scale", full * 1.15, 0.15 * d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pop_tween.tween_property(_cloud, "scale", full, 0.1 * d)
	_pop_tween.tween_interval(0.45 * d)
	_pop_tween.tween_property(_cloud, "scale", full * 0.05, 0.25 * d).set_ease(Tween.EASE_IN)
	_pop_tween.tween_callback(_hide_cloud)
	if _rig != null:
		_rig.play_state(&"fail", {"kind": &"fall"})
	cloud_popped.emit()


func _stop_cloud_pop() -> void:
	_popping = false
	_pop_left = 0.0
	if _pop_tween != null and _pop_tween.is_valid():
		_pop_tween.kill()
	_pop_tween = null
	_hide_cloud()


func _hide_cloud() -> void:
	if _cloud != null:
		_cloud.visible = false
		_cloud.scale = Vector3.ONE * CLOUD_PUFF_SCALE


func _on_action(action: StringName) -> void:
	if not _input_enabled or _recovering or _popping or not is_inside_tree() or not can_process():
		return
	_poke_idle()
	if action == &"jump":
		_jump_buffer = PlayerTuning.JUMP_BUFFER_SEC
	elif action == &"interact":
		_interact()


func _interact() -> void:
	interact_with(_interaction.get_target())


## 그 대상과 상호작용(E·Enter와 같은 길 — 리그 interact · 대상 activate · interacted). 입력이 꺼졌거나(대화·컷신) 복귀 중이면 하지 않는다.
## (P4-FH RB-04) 클릭 길(WorldHubController.use_target)도 이것을 부른다 — face = 대상 쪽으로 몸을 돌림(클릭은 정면이 아닐 수 있다). 거리 판정은 can_reach
func interact_with(target: Interactable, face: bool = false) -> bool:
	if target == null or not is_instance_valid(target) or not _input_enabled or _recovering or _popping or not is_inside_tree() \
			or not can_process():
		return false
	if face and target.is_inside_tree():
		var flat := Vector3(target.global_position.x - global_position.x, 0.0, target.global_position.z - global_position.z)
		if flat.length_squared() > 1e-4:
			rotation.y = ExploreLocomotion.yaw_of(flat)
			_turn_left = 0.0
	if _rig != null:
		_rig.play_state(&"interact", {"target": target.target_id})
	target.activate(self)
	interacted.emit(target.target_id)
	return true


## (P4-FH RB-04) 그 대상이 상호작용 거리 안인가 — InteractionArea와 같은 거리(PlayerTuning.INTERACT_DISTANCE)·높이 차 한계(몸 가운데 ↔ 대상 가운데).
## 정면 각도는 보지 않는다(클릭 = 아이가 직접 고른 대상)
func can_reach(target: Interactable) -> bool:
	if target == null or not is_instance_valid(target) or not is_inside_tree() or not target.is_inside_tree():
		return false
	var origin: Vector3 = global_position + Vector3.UP * BODY_CENTER
	var pos: Vector3 = target.global_position
	var flat := Vector3(pos.x - origin.x, 0.0, pos.z - origin.z)
	return flat.length() <= PlayerTuning.INTERACT_DISTANCE and absf(pos.y - origin.y) <= PlayerTuning.INTERACT_MAX_HEIGHT_DIFF


func _on_target_changed(target_id: StringName) -> void:
	focus_target_changed.emit(target_id)


## 한 번 재생 상태(jump·turn·interact)가 끝나면 다음 프레임에 지금 이동 혼합 값을 다시 보낸다(N-B10 — 혼합 값이 그대로여도)
func _on_rig_state_finished(_state: StringName) -> void:
	_locomotion = -1.0


func _locomotion_or_zero() -> float:
	return maxf(_locomotion, 0.0)


func _push_locomotion(ratio: float) -> void:
	if _rig == null:
		_locomotion = ratio
		return
	if absf(ratio - _locomotion) < 0.001:
		return
	_locomotion = ratio
	_rig.set_locomotion(ratio)


## 구름 퐁 구름(절차 로우폴리 구름 — LowPolyProps.cloud, 기본 팔레트 구름색). 발밑 가운데, 평소 숨김, 그림자 없음
func _make_cloud_puff() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "CloudPuff"
	var palette := LowPolyPalette.new()
	mi.mesh = LowPolyProps.cloud(palette, 1).commit(palette.vertex_material())
	mi.position = Vector3(0.0, CLOUD_PUFF_LIFT, 0.0)
	mi.scale = Vector3.ONE * CLOUD_PUFF_SCALE
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	return mi


## 리그가 없을 때 보이는 자리 표시 몸(캡슐 + 앞 표시 — 방향이 보이게)
func _make_placeholder() -> Node3D:
	var root := Node3D.new()
	root.name = "Placeholder"
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = PlayerTuning.BODY_RADIUS
	capsule.height = PlayerTuning.BODY_HEIGHT
	capsule.radial_segments = 12
	capsule.rings = 4
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#FFC93C")
	capsule.material = mat
	body.mesh = capsule
	body.position = Vector3(0.0, BODY_CENTER, 0.0)
	root.add_child(body)
	var nose := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.22, 0.14, 0.2)
	var nmat := StandardMaterial3D.new()
	nmat.albedo_color = Color("#3A86FF")
	box.material = nmat
	nose.mesh = box
	nose.position = Vector3(0.0, BODY_CENTER + 0.25, -PlayerTuning.BODY_RADIUS)
	root.add_child(nose)
	return root
