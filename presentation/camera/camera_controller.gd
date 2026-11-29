class_name CameraController
extends Node3D
## 콘텐츠 씬 안 카메라 리그(ARCHITECTURE §5.15 — 허브 CameraRig·PuzzleStage CameraRig). 수치 = CameraTuning(정본 GAME_DESIGN §4.1.3).
## **P2 = 탐험 추적(EXPLORE_FOLLOW)**: 3인칭 따라가기 · 스프링 암(구 쓸기)으로 가릴 때 **당기기**(즉시) → 풀리면 천천히 원래 거리 ·
##   Q/R·오른쪽 드래그 수동 회전 · 이동 중 1.5 s 뒤 자동 정렬 · 휠 줌 5~10 m · 회전 속도 상한·감쇠(급회전 없음) · 떨어지는 동안 위치 고정.
##   대화 투샷(frame_two_shot)·컷신 이동(move_to)은 기본 구현(혼합 = 보간, 움직임 줄이기면 컷 — UI_UX_SPEC §7.7).
##   **퍼즐 보드 프리셋(frame_board·rotate_board, UX-A10)은 P3** — 지금은 모드만 바꾸고 아무것도 맞추지 않는다(스텁).
## 입력은 InputManager만 읽는다(EXPLORE 문맥일 때만 값이 나온다). 갱신은 물리 프레임(대상 PlayerController 뒤 — 우선순위 10).
## 트리 일시정지 때 멈춘다(process_mode 상속 — 허브 루트가 PAUSABLE, §7.1).
enum Mode { EXPLORE_FOLLOW, BOARD, DIALOGUE, CUTSCENE }
signal mode_changed(mode: Mode)

var _services: AppServices = null
var _input: InputManager = null
var _camera: Camera3D = null
var _mode: Mode = Mode.EXPLORE_FOLLOW
var _target: Node3D = null
var _exclude: Array[RID] = []

var _yaw: float = 0.0                    # 바라보는 수평 방향(0 = -Z를 봄 — ExploreLocomotion.yaw_of 규약)
var _yaw_speed: float = 0.0
var _pitch: float = deg_to_rad(CameraTuning.PITCH_DEG)
var _zoom: float = CameraTuning.FOLLOW_DISTANCE    # 바라는 거리(휠)
var _distance: float = CameraTuning.FOLLOW_DISTANCE   # 실제 거리(가림으로 당겨진 값)
var _pivot: Vector3 = Vector3.ZERO
var _floor_y: float = 0.0                # 대상(CharacterBody3D)이 마지막으로 바닥에 있던 높이
var _last_target_pos: Vector3 = Vector3.ZERO
var _moving_sec: float = 0.0
var _since_manual: float = 999.0
var _hold: bool = false
var _occluded: bool = false

# 모드 혼합(투샷·컷신·복귀)
var _blend_from: Transform3D = Transform3D.IDENTITY
var _blend_left: float = 0.0
var _blend_total: float = 0.0
var _fixed_xform: Transform3D = Transform3D.IDENTITY   # DIALOGUE·CUTSCENE의 목표 변환
var _move_from: Transform3D = Transform3D.IDENTITY
var _move_left: float = 0.0
var _move_total: float = 0.0
var reduce_motion_override: int = -1    # 시험 보조: -1 = 설정을 따름, 0 = 끔, 1 = 켬

var pull_in_count: int = 0              # 가림으로 당긴 횟수(시험·진단)
var _query: PhysicsShapeQueryParameters3D = null


func _init() -> void:
	process_physics_priority = 10


func _ready() -> void:
	_ensure_camera()


func setup(services: AppServices, input: InputManager) -> void:
	_services = services
	_input = input
	_ensure_camera()


func get_camera() -> Camera3D:
	_ensure_camera()
	return _camera


func get_mode() -> Mode:
	return _mode


## 탐험 이동이 쓰는 카메라 기준 yaw(라디안)
func get_view_yaw() -> float:
	return _yaw


func get_distance() -> float:
	return _distance


func get_zoom() -> float:
	return _zoom


func is_occluded() -> bool:
	return _occluded


func follow(target: Node3D, _preset_id: StringName = &"follow_default") -> void:
	_ensure_camera()
	_target = target
	_exclude.clear()
	var body := target as CollisionObject3D
	if body != null:
		_exclude.append(body.get_rid())
	if target != null:
		_yaw = target.global_rotation.y if target.is_inside_tree() else target.rotation.y
	if _camera.is_inside_tree():
		_camera.make_current()           # 탐험 중 화면 카메라는 이것(콘텐츠 씬마다 하나)
	set_mode(Mode.EXPLORE_FOLLOW, 0.0)
	snap()


## 보드 프리셋(presets.json board_camera) — **P3**(UX-A10). P2는 모드만 바꾼다.
func frame_board(_preset_id: StringName, _board_size: Vector2i) -> void:
	set_mode(Mode.BOARD, 0.0)


## 보드 90° 돌려 보기 — **P3**
func rotate_board(_quarter_turns: int) -> void:
	pass


## 대화 투샷: 두 대상을 옆에서 함께 담는다(가운데를 바라봄). 끝나면 호출자가 set_mode(EXPLORE_FOLLOW)
func frame_two_shot(a: Node3D, b: Node3D, duration_sec: float) -> void:
	if a == null or b == null:
		return
	var pa: Vector3 = a.global_position
	var pb: Vector3 = b.global_position
	var mid: Vector3 = (pa + pb) * 0.5 + Vector3.UP * CameraTuning.PIVOT_HEIGHT
	var axis := Vector3(pb.x - pa.x, 0.0, pb.z - pa.z)
	if axis.length_squared() < 1e-4:
		axis = Vector3.RIGHT
	var side: Vector3 = axis.normalized().cross(Vector3.UP)
	# 지금 카메라가 있는 쪽 옆으로(건너편으로 휘돌지 않게)
	if side.dot(_current_xform().origin - mid) < 0.0:
		side = -side
	var span: float = maxf(axis.length(), 1.0)
	var eye: Vector3 = mid + side * (CameraTuning.TWO_SHOT_SIDE + span * 0.5) + Vector3.UP * (CameraTuning.TWO_SHOT_HEIGHT - CameraTuning.PIVOT_HEIGHT)
	_fixed_xform = Transform3D(Basis.looking_at(mid - eye, Vector3.UP), eye)
	set_mode(Mode.DIALOGUE, duration_sec)


## 컷신 카메라 이동(CutsceneFacade.move_camera_to의 구현) — duration_sec 동안 보간, 움직임 줄이기면 즉시
func move_to(target_position: Vector3, look_at_point: Vector3, duration_sec: float) -> void:
	var dir: Vector3 = look_at_point - target_position
	if dir.length_squared() < 1e-6:
		dir = Vector3.FORWARD
	var up: Vector3 = Vector3.UP if absf(dir.normalized().dot(Vector3.UP)) < 0.99 else Vector3.BACK
	_move_from = _current_xform()
	_fixed_xform = Transform3D(Basis.looking_at(dir, up), target_position)
	_mode = Mode.CUTSCENE
	_blend_left = 0.0
	_move_total = 0.0 if _reduce_motion() else maxf(duration_sec, 0.0)
	_move_left = _move_total
	if _move_total <= 0.0:
		_apply(_fixed_xform)
	mode_changed.emit(_mode)


func set_mode(mode: Mode, blend_sec: float = CameraTuning.DEFAULT_BLEND_SEC) -> void:
	_ensure_camera()
	var changed: bool = mode != _mode
	_blend_from = _current_xform()
	_blend_total = 0.0 if _reduce_motion() else maxf(blend_sec, 0.0)
	_blend_left = _blend_total
	_move_left = 0.0
	_mode = mode
	if mode == Mode.EXPLORE_FOLLOW and _target != null:
		_last_target_pos = _target.global_position if _target.is_inside_tree() else _target.position
	if changed:
		mode_changed.emit(mode)


## 떨어지는 동안: 위치를 멈추고 대상을 바라보기만 한다(PlayerController가 낙하 시작·복귀 때 부른다)
func hold(enabled: bool) -> void:
	_hold = enabled


func is_holding() -> bool:
	return _hold


## 대상 쪽으로 즉시(복귀 직후 순간 이동 — 지도를 가로지르는 휘돌기 없음). align_behind = 대상 등 뒤로 돌기(생성·복귀 지점)
func snap(align_behind: bool = false) -> void:
	_ensure_camera()
	if _target == null or not _target.is_inside_tree():
		return
	if align_behind:
		_yaw = _target.global_rotation.y
	_pivot = _target.global_position + Vector3.UP * CameraTuning.PIVOT_HEIGHT
	_last_target_pos = _target.global_position
	_floor_y = _target.global_position.y
	_yaw_speed = 0.0
	_distance = _zoom
	_moving_sec = 0.0
	_blend_left = 0.0
	if is_inside_tree() and _mode == Mode.EXPLORE_FOLLOW:
		_update_follow(0.0, true)


## 대상의 머리 위 점이 화면(뷰포트 사각형) 안에 보이는가 — MAN-P2-03 "화면 밖으로 나가지 않음"의 자동 몫
func is_target_on_screen(target_point: Vector3) -> bool:
	_ensure_camera()
	if not _camera.is_inside_tree() or _camera.is_position_behind(target_point):
		return false
	var rect := Rect2(Vector2.ZERO, _camera.get_viewport().get_visible_rect().size)
	return rect.has_point(_camera.unproject_position(target_point))


func _physics_process(delta: float) -> void:
	step(delta)


## 한 물리 프레임 갱신(_physics_process의 본체 — 단위 테스트는 물리 처리를 끄고 이것을 직접 부른다)
func step(delta: float) -> void:
	_ensure_camera()
	match _mode:
		Mode.EXPLORE_FOLLOW:
			if _target != null and is_instance_valid(_target) and _target.is_inside_tree():
				_update_follow(delta, false)
		Mode.DIALOGUE:
			_blend_toward(_fixed_xform, delta)
		Mode.CUTSCENE:
			if _move_left > 0.0:
				_move_left = maxf(_move_left - delta, 0.0)
				var t: float = 1.0 - _move_left / _move_total
				_apply(_move_from.interpolate_with(_fixed_xform, _ease(t)))
			else:
				_apply(_fixed_xform)
		Mode.BOARD:
			pass


func _update_follow(delta: float, instant: bool) -> void:
	var tpos: Vector3 = _target.global_position
	# --- 수동 회전·줌(InputManager — EXPLORE일 때만 값이 있다)
	var orbit: float = _input.get_camera_orbit() if _input != null else 0.0
	var zoom_steps: float = _input.get_camera_zoom() if _input != null else 0.0
	if zoom_steps != 0.0:
		_zoom = clampf(_zoom + zoom_steps * CameraTuning.ZOOM_STEP, CameraTuning.ZOOM_MIN, CameraTuning.ZOOM_MAX)
	if absf(orbit) > 0.01:
		_since_manual = 0.0
	else:
		_since_manual += delta
	# --- 이동 중 자동 정렬(1.5 s 지연)
	var moved := Vector3(tpos.x - _last_target_pos.x, 0.0, tpos.z - _last_target_pos.z)
	var speed: float = moved.length() / delta if delta > 0.0 else 0.0
	_last_target_pos = tpos
	if speed > CameraTuning.ALIGN_MIN_SPEED and not _hold:
		_moving_sec += delta
	else:
		_moving_sec = 0.0
	var want_speed: float = -orbit * CameraTuning.ORBIT_SPEED      # orbit + = 시계 방향 = yaw 감소
	if absf(orbit) <= 0.01 and _moving_sec >= CameraTuning.ALIGN_DELAY_SEC and _since_manual >= CameraTuning.ALIGN_DELAY_SEC:
		var behind_yaw: float = _target.global_rotation.y
		var diff: float = angle_difference(_yaw, behind_yaw)
		if absf(rad_to_deg(diff)) < CameraTuning.ALIGN_SKIP_DEG:
			want_speed = clampf(diff * CameraTuning.ALIGN_RATE, -CameraTuning.ALIGN_MAX_SPEED, CameraTuning.ALIGN_MAX_SPEED)
	if instant:
		_yaw_speed = 0.0
	else:
		_yaw_speed = lerpf(_yaw_speed, want_speed, 1.0 - exp(-CameraTuning.ORBIT_DAMP * delta))
		_yaw_speed = clampf(_yaw_speed, -CameraTuning.MAX_YAW_SPEED, CameraTuning.MAX_YAW_SPEED)
		_yaw = wrapf(_yaw + _yaw_speed * delta, -PI, PI)
	# --- 바라보는 점(감쇠 따라가기 · 뒤처짐 한계). 공중에서는 마지막 바닥보다 1 m 넘게 내려가지 않고, 떨어지는 동안(hold)은 멈춘다
	var want_pivot: Vector3 = tpos + Vector3.UP * CameraTuning.PIVOT_HEIGHT
	var body := _target as CharacterBody3D
	if body != null:
		if body.is_on_floor():
			_floor_y = tpos.y
		else:
			want_pivot.y = maxf(want_pivot.y, _floor_y + CameraTuning.PIVOT_HEIGHT - CameraTuning.AIR_DROP_LIMIT)
	if instant:
		_pivot = want_pivot
	elif not _hold:
		var kx: float = 1.0 - exp(-CameraTuning.FOLLOW_RATE_XZ * delta)
		var ky: float = 1.0 - exp(-CameraTuning.FOLLOW_RATE_Y * delta)
		_pivot = Vector3(lerpf(_pivot.x, want_pivot.x, kx), lerpf(_pivot.y, want_pivot.y, ky), lerpf(_pivot.z, want_pivot.z, kx))
		var lag: Vector3 = want_pivot - _pivot
		if lag.length() > CameraTuning.MAX_LAG:
			_pivot = want_pivot - lag.normalized() * CameraTuning.MAX_LAG
	# --- 스프링 암: 바라는 위치까지 구를 쓸어 가리는 것이 있으면 즉시 당긴다
	var back: Vector3 = _arm_direction()
	var allowed: float = _cast_arm(_pivot, back, _zoom)
	_occluded = allowed < _zoom - 0.01
	if instant or allowed < _distance:
		if allowed < _distance - 0.05 and not instant:
			pull_in_count += 1
		_distance = allowed
	else:
		_distance = minf(lerpf(_distance, allowed, 1.0 - exp(-CameraTuning.RETURN_RATE * delta)), allowed)
	var eye: Vector3 = _pivot + back * _distance
	var look: Vector3 = tpos + Vector3.UP * CameraTuning.PIVOT_HEIGHT if _hold else _pivot
	var dir: Vector3 = look - eye
	if dir.length_squared() < 1e-6:
		dir = -back
	var xform := Transform3D(Basis.looking_at(dir, Vector3.UP), eye)
	_blend_toward(xform, delta)


## 대상 → 카메라 단위 방향(yaw 뒤쪽 + 높이각)
func _arm_direction() -> Vector3:
	var fwd: Vector3 = ExploreLocomotion.facing_of(_yaw)
	return (-fwd * cos(_pitch) + Vector3.UP * sin(_pitch)).normalized()


## 바라는 길이만큼 구를 쓸어 막히지 않는 길이(m)
func _cast_arm(from: Vector3, direction: Vector3, length: float) -> float:
	if not is_inside_tree():
		return length
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return length
	if _query == null:
		_query = PhysicsShapeQueryParameters3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = CameraTuning.COLLISION_RADIUS
		_query.shape = sphere
	var q: PhysicsShapeQueryParameters3D = _query
	q.transform = Transform3D(Basis.IDENTITY, from)
	q.motion = direction * length
	q.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	q.exclude = _exclude
	var r: PackedFloat32Array = space.cast_motion(q)
	if r.size() < 2:
		return length
	var safe: float = r[0] * length
	if r[0] >= 1.0:
		return length
	return clampf(safe - CameraTuning.COLLISION_MARGIN, CameraTuning.MIN_DISTANCE, length)


func _blend_toward(xform: Transform3D, delta: float) -> void:
	if _blend_left > 0.0 and _blend_total > 0.0:
		_blend_left = maxf(_blend_left - delta, 0.0)
		var t: float = 1.0 - _blend_left / _blend_total
		_apply(_blend_from.interpolate_with(xform, _ease(t)))
	else:
		_apply(xform)


func _apply(xform: Transform3D) -> void:
	_camera.global_transform = xform


func _current_xform() -> Transform3D:
	_ensure_camera()
	if _camera.is_inside_tree():
		return _camera.global_transform
	return _camera.transform


func _ease(t: float) -> float:
	return 0.5 - 0.5 * cos(PI * clampf(t, 0.0, 1.0))   # in_out_sine(UI_UX_SPEC §7.7 카메라)


func _reduce_motion() -> bool:
	if reduce_motion_override >= 0:
		return reduce_motion_override == 1
	if _services == null or _services.settings == null or not _services.settings.is_loaded():
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func _ensure_camera() -> void:
	if _camera != null:
		return
	_camera = get_node_or_null(^"Camera") as Camera3D
	if _camera == null:
		_camera = Camera3D.new()
		_camera.name = "Camera"
		add_child(_camera)
	_camera.top_level = true
	_camera.fov = CameraTuning.FOV_DEG
	_camera.near = CameraTuning.NEAR
