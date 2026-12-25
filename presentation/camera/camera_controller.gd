class_name CameraController
extends Node3D
## 콘텐츠 씬 안 카메라 리그(ARCHITECTURE §5.15 — 허브 CameraRig·PuzzleStage CameraRig). 수치 = CameraTuning(정본 GAME_DESIGN §4.1.3).
## **P2 = 탐험 추적(EXPLORE_FOLLOW)**: 3인칭 따라가기 · 스프링 암(구 쓸기)으로 가릴 때 **당기기**(즉시) → 풀리면 천천히 원래 거리 ·
##   Q/R·오른쪽 드래그 수동 회전 · 이동 중 1.5 s 뒤 자동 정렬 · 휠 줌 5~10 m · 회전 속도 상한·감쇠(급회전 없음) · 떨어지는 동안 위치 고정.
##   대화 투샷(frame_two_shot)·컷신 이동(move_to)은 기본 구현(혼합 = 보간, 움직임 줄이기면 컷 — UI_UX_SPEC §7.7).
##   **퍼즐 보드(BOARD — P3-C 단계 2, UI_UX_SPEC §4.7)**: 프리셋(yaw·pitch·fov — CameraTuning.BOARD_PRESETS)으로 보드 남쪽에서 북쪽을 보고,
##   맞춤 상자(보드 + 여백 1칸 + 보코 키)의 8꼭짓점이 화면(뷰포트 = 퍼즐 SubViewport) 안 여백 6 %에 들 때까지 거리를 이분 탐색한다(UX-A10) —
##   거리마다 카메라를 자기 평면으로 옮겨 **투영한 상자를 화면 가운데에**(P3-G 단계 3 — 원근으로 아래로 치우쳐 높이 79 %만 채우던 것을 88 %로).
##   뷰포트 크기가 바뀌면 다시 맞춘다. 실행 중에는 스스로 움직이지 않는다(UX-R20). 소개(play_board_intro) = 보코 가까이 → 보드 전체 1.2 s,
##   누르면 건너뜀(skip_intro), 움직임 줄이기면 생략. 90° 돌려 보기(rotate_board)는 설정이 켜졌을 때 화면이 부른다.
## 입력은 InputManager만 읽는다(EXPLORE 문맥일 때만 값이 나온다). 갱신은 물리 프레임(대상 PlayerController 뒤 — 우선순위 10).
## 트리 일시정지 때 멈춘다(process_mode 상속 — 허브 루트가 PAUSABLE, §7.1).
enum Mode { EXPLORE_FOLLOW, BOARD, DIALOGUE, CUTSCENE }
signal mode_changed(mode: Mode)
signal board_intro_finished()
## 보드 맞춤 결과(get_board_xform)가 바뀜 — frame_board·보드 상자·90° 돌리기·뷰포트 크기(P3-J — 퍼즐 그림자 거리 다시 계산, R-β B23)
signal board_fit_changed()
## 팔 쓸기 · 자리 검사 · 시선이 보는 층: 지형 · 소품 몸 + 카메라만 막는 것(바람개비 날개처럼 크게 도는데 부딪히지는 않는 소품 — HubProps)
const VIEW_MASK: int = (1 << (PlayerTuning.LAYER_WORLD - 1)) | (1 << (PlayerTuning.LAYER_CAMERA - 1))

var _services: AppServices = null
var _input: InputManager = null
var _camera: Camera3D = null
var _mode: Mode = Mode.EXPLORE_FOLLOW
var _target: Node3D = null
var _exclude: Array[RID] = []

var _yaw: float = 0.0                    # 바라보는 수평 방향(0 = -Z를 봄 — ExploreLocomotion.yaw_of 규약)
var _yaw_speed: float = 0.0
var _pitch: float = deg_to_rad(CameraTuning.PITCH_DEG)   # 지금 높이각(벽에 등을 대면 올라간다 — A-01)
var _pitch_raised: bool = false
var _zoom: float = CameraTuning.FOLLOW_DISTANCE    # 바라는 거리(휠)
var _distance: float = CameraTuning.FOLLOW_DISTANCE   # 실제 거리(가림으로 당겨진 값)
var _pivot: Vector3 = Vector3.ZERO
var _floor_y: float = 0.0                # 대상(CharacterBody3D)이 마지막으로 바닥에 있던 높이
var _last_target_pos: Vector3 = Vector3.ZERO
var _moving_sec: float = 0.0
var _since_manual: float = 999.0
var _hold: bool = false
var _occluded: bool = false
var _eye: Vector3 = Vector3.ZERO          # 마지막 따라가기 카메라 자리(떨어지는 동안 멈춰 둔다)
var _look: Vector3 = Vector3.ZERO         # 마지막 따라가기 바라보는 점(팔 시작점)
var _has_eye: bool = false
var forced_pitch_count: int = 0           # 높이각 올림이 속도 상한으로 따라가지 못해 ②를 지키려고 바로 올린 횟수(시험·진단)
var _persisting: bool = false            # 이 틱: 막힌 팔 대신 지난 카메라 거리를 지킴(_update_pitch ⑴)
var _turn_free: bool = true              # 다음 따라가기 틱은 방향 거름 없이(모드를 바꾼 직후 — 컷은 컷으로)
var _persist_sec: float = 0.0
var _clear_query: PhysicsShapeQueryParameters3D = null

# 모드 혼합(투샷·컷신·복귀)
var _blend_from: Transform3D = Transform3D.IDENTITY
var _blend_left: float = 0.0
var _blend_total: float = 0.0
var _fixed_xform: Transform3D = Transform3D.IDENTITY   # DIALOGUE·CUTSCENE의 목표 변환
var _move_from: Transform3D = Transform3D.IDENTITY
var _move_left: float = 0.0
var _move_total: float = 0.0
# 대화 투샷
const SHOT_BOTH_SEEN: int = 13           # _shot_clearance: 두 사람의 가슴 · 머리가 다 보임
const SHOT_ALL_CLEAR: int = 17           # + 바깥 옆도 비어 있음
var _shot_a: Node3D = null
var _shot_b: Node3D = null
var _shot_dir: Vector3 = Vector3.BACK
var _shot_band: Vector2 = CameraTuning.TWO_SHOT_BAND
var reduce_motion_override: int = -1    # 시험 보조: -1 = 설정을 따름, 0 = 끔, 1 = 켬
# 퍼즐 보드(BOARD)
var _board_preset: StringName = CameraTuning.BOARD_DEFAULT_PRESET
var _board_bounds: AABB = AABB()          # 맞출 상자(부모 좌표 — PuzzleStage 원점 = 보드 원점). 비면 board_size로 짐작
var _board_size: Vector2i = Vector2i.ZERO
var _board_quarter: int = 0               # 90° 돌려 보기 횟수(0~3)
var _board_xform: Transform3D = Transform3D.IDENTITY
var _intro_left: float = 0.0
var _intro_from: Transform3D = Transform3D.IDENTITY
var _viewport_hooked: Viewport = null
var aspect_override: float = 0.0        # 시험 보조: 0이 아니면 뷰포트 가로/세로 대신 이 비율로 맞춘다(headless 뷰포트 크기가 고정이라)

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


## 손(Q/R·오른쪽 드래그)으로 돌리는 중이거나 놓은 뒤 감쇠로 아직 도는 중 — PlayerController가 이동 기준 방향을 카메라에 바로 맞춘다(A-02)
func is_turning_by_hand() -> bool:
	return _since_manual < CameraTuning.MANUAL_SETTLE_SEC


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
	_camera.fov = CameraTuning.FOV_DEG
	set_mode(Mode.EXPLORE_FOLLOW, 0.0)
	snap()


## 보드 프리셋(presets.json board_camera — UI_UX_SPEC §4.7)으로 보드 전체를 맞춘다(UX-A10). 모르는 프리셋 = iso_default.
## 맞춤 상자는 set_board_bounds로 준 것(없으면 board_size·높이 0으로 짐작). 즉시 그 자리로(소개는 play_board_intro)
func frame_board(preset_id: StringName, board_size: Vector2i) -> void:
	_ensure_camera()
	_board_preset = preset_id if CameraTuning.BOARD_PRESETS.has(preset_id) else CameraTuning.BOARD_DEFAULT_PRESET
	_board_size = board_size
	_intro_left = 0.0
	_hook_viewport()
	_mode = Mode.BOARD
	_blend_left = 0.0
	_move_left = 0.0
	_refit_board()
	_apply(_board_xform)
	if _camera.is_inside_tree():
		_camera.make_current()
	mode_changed.emit(_mode)


## 맞출 상자(부모 좌표): BoardView.get_board_aabb()(+ 엔티티). 보드 둘레 여백 1칸·보코 키는 여기서 더한다
func set_board_bounds(bounds: AABB) -> void:
	_board_bounds = bounds
	if _mode == Mode.BOARD:
		_refit_board()
		_apply(_board_xform)


## 보드 90° 돌려 보기(설정 gameplay.allow_camera_rotate가 켜졌을 때 화면이 부른다 — UI_UX_SPEC §4.7). 누적, 4번이면 제자리
func rotate_board(quarter_turns: int) -> void:
	_board_quarter = posmod(_board_quarter + quarter_turns, 4)
	if _mode == Mode.BOARD:
		_refit_board()
		_apply(_board_xform)


func get_board_preset() -> StringName:
	return _board_preset


## 지금 보드 시점 변환(맞춤 결과 — 시험·진단)
func get_board_xform() -> Transform3D:
	return _board_xform


## 스테이지 시작 소개(GAME_DESIGN §4.2.2): focus(보코 발밑) 가까이에서 보드 전체로 BOARD_INTRO_SEC 동안 물러난다.
## 움직임 줄이기면 바로 전체 시점(소개 끝 신호는 그대로 보낸다). frame_board 뒤에 부른다
func play_board_intro(focus: Vector3) -> void:
	_ensure_camera()
	if _mode != Mode.BOARD:
		return
	if _reduce_motion():
		_intro_left = 0.0
		_apply(_board_xform)
		board_intro_finished.emit()
		return
	var look: Vector3 = focus + Vector3.UP * CameraTuning.CHEST_HEIGHT
	var back: Vector3 = (_board_xform.origin - look).normalized()
	var eye: Vector3 = look + back * CameraTuning.BOARD_INTRO_NEAR
	_intro_from = Transform3D(Basis.looking_at(look - eye, Vector3.UP), eye)
	_intro_left = CameraTuning.BOARD_INTRO_SEC
	_apply(_intro_from)


## 소개 건너뛰기(클릭) — 바로 전체 시점
func skip_intro() -> void:
	if _intro_left > 0.0:
		_intro_left = 0.0
		_apply(_board_xform)
		board_intro_finished.emit()


func is_intro_playing() -> bool:
	return _intro_left > 0.0


## 점 point(부모 좌표)가 화면에서 어디에 오는가: (x, y) = 정규 좌표 −1~1(y 위 +), z = 카메라 앞 거리(음수 = 뒤). xform = 볼 카메라 변환
func board_ndc(point: Vector3, xform: Transform3D) -> Vector3:
	var local: Vector3 = xform.affine_inverse() * point
	var depth: float = -local.z
	var t: float = tan(deg_to_rad(_board_fov()) * 0.5)
	if depth <= 1e-6:
		return Vector3(0.0, 0.0, depth)
	return Vector3(local.x / (depth * t * _aspect()), local.y / (depth * t), depth)


## 맞춤 상자(보드 + 여백 1칸 + 보코 키)의 8꼭짓점
func board_fit_corners() -> PackedVector3Array:
	var box: AABB = _board_bounds
	if box.size == Vector3.ZERO:
		var half: float = BoardView.CELL_SIZE * 0.5
		box = AABB(Vector3(-half, -BoardView.HEIGHT_STEP, -half),
				Vector3(float(maxi(_board_size.x, 1)) * BoardView.CELL_SIZE, BoardView.HEIGHT_STEP, float(maxi(_board_size.y, 1)) * BoardView.CELL_SIZE))
	var m: float = CameraTuning.BOARD_MARGIN_CELLS * BoardView.CELL_SIZE
	box = AABB(box.position - Vector3(m, 0.0, m), box.size + Vector3(2.0 * m, CameraTuning.BOARD_ACTOR_HEIGHT, 2.0 * m))
	var out := PackedVector3Array()
	for i: int in range(8):
		out.append(box.get_endpoint(i))
	return out


## 대화 투샷: 두 대상(a = 보코, b = 말하는 친구)을 옆에서 함께 담는다. 끝나면 호출자가 set_mode(EXPLORE_FOLLOW).
## (그래픽 점검 0.5.0) 두 사람의 발끝 ~ 머리 꼭대기가 화면에서 **대화 상자 위 · 위쪽 막대 아래**(set_shot_band)에 들어오는 가장 가까운 자리를 찾는다 —
## 1280×720에서는 상자가 화면의 4할을 차지해 두 사람의 정수리만 보였다. 방향은 친구 얼굴이 보이게 보코 쪽으로 조금 돌린 옆(TWO_SHOT_TURNS_DEG)에서
## 시작해, 벽 · 탑 · 다른 친구가 가리면 다음 방향 → 건너편 → 조금 더 높은 곳을 본다
func frame_two_shot(a: Node3D, b: Node3D, duration_sec: float) -> void:
	if a == null or b == null:
		return
	_shot_a = a
	_shot_b = b
	_shot_dir = _pick_shot_direction()
	_fixed_xform = _shot_xform(_shot_dir)
	set_mode(Mode.DIALOGUE, duration_sec)


## 투샷이 쓸 수 있는 화면의 세로 띠(화면 높이 비율: x = 위 끝, y = 아래 끝 — 대화 상자의 위 변). 대화 중에 바뀌면(글자 크기 · 창 크기) 같은 방향에서 다시 맞춘다
func set_shot_band(band: Vector2) -> void:
	_shot_band = Vector2(clampf(band.x, 0.0, 0.5), clampf(band.y, minf(band.x, 0.5) + CameraTuning.TWO_SHOT_MIN_BAND, 1.0))
	if _mode == Mode.DIALOGUE and is_instance_valid(_shot_a) and is_instance_valid(_shot_b):
		_fixed_xform = _shot_xform(_shot_dir)


func get_shot_band() -> Vector2:
	return _shot_band


## 두 사람의 발끝과 머리 꼭대기(친구 = NpcView.get_head_top — 키가 저마다 다르다). 몸 너비는 좌우 여백이 맡는다
func _shot_points() -> PackedVector3Array:
	var out := PackedVector3Array()
	for n: Node3D in [_shot_a, _shot_b]:
		var top: float = float(n.call(&"get_head_top")) if n.has_method(&"get_head_top") else CameraTuning.HEAD_HEIGHT
		out.append(n.global_position)
		out.append(n.global_position + Vector3.UP * top)
	return out


func _shot_axis() -> Vector3:
	var axis := Vector3(_shot_b.global_position.x - _shot_a.global_position.x, 0.0, _shot_b.global_position.z - _shot_a.global_position.z)
	return axis.normalized() if axis.length_squared() > 1e-4 else Vector3.RIGHT


func _pick_shot_direction() -> Vector3:
	var axis: Vector3 = _shot_axis()
	var side: Vector3 = axis.cross(Vector3.UP)
	# 지금 카메라가 있는 쪽 옆으로(건너편으로 휘돌지 않게)
	if side.dot(_current_xform().origin - (_shot_a.global_position + _shot_b.global_position) * 0.5) < 0.0:
		side = -side
	var best := Vector3.ZERO
	var most: int = -1
	for lift: float in CameraTuning.TWO_SHOT_LIFTS_DEG:
		for s: float in [1.0, -1.0]:
			for turn: float in CameraTuning.TWO_SHOT_TURNS_DEG:
				var r: float = deg_to_rad(turn)
				var flat: Vector3 = side * s * cos(r) - axis * sin(r)              # turn + = 보코 쪽(친구 얼굴이 보인다)
				var dir: Vector3 = flat * cos(deg_to_rad(lift)) + Vector3.UP * sin(deg_to_rad(lift))
				var clear: int = _shot_clearance(_shot_xform(dir).origin)
				if clear > most:
					most = clear
					best = dir
				if most >= SHOT_ALL_CLEAR:
					return best
			if most >= SHOT_BOTH_SEEN:
				return best                                                      # 두 사람이 다 보이면 건너편까지 가지 않는다
	return best


## 그 자리에서 보이는 정도: 두 사람의 가슴 · 머리(3씩 넷) + 두 사람 바깥 옆(1씩 넷 — 표지판 · 다른 친구가 코앞에 걸리지 않게) + 카메라 둘레가 비어 있음(1).
## 트리 밖이면 늘 SHOT_ALL_CLEAR
func _shot_clearance(eye: Vector3) -> int:
	if not is_inside_tree() or get_world_3d().direct_space_state == null:
		return SHOT_ALL_CLEAR
	if not _is_clear(eye, CameraTuning.COLLISION_RADIUS):
		return 0                                         # 벽 · 바위 속
	var skip: Array[RID] = []
	for n: Node3D in [_shot_a, _shot_b]:
		if n is CollisionObject3D:
			skip.append((n as CollisionObject3D).get_rid())
		for c: Node in n.find_children("*", "CollisionObject3D", true, false):
			skip.append((c as CollisionObject3D).get_rid())
	var pts: PackedVector3Array = _shot_points()
	var a_mid: Vector3 = pts[0].lerp(pts[1], 0.5)
	var b_mid: Vector3 = pts[2].lerp(pts[3], 0.5)
	var marks: Array[Vector3] = [a_mid, pts[0].lerp(pts[1], 0.95), b_mid, pts[2].lerp(pts[3], 0.95)]
	for far: float in CameraTuning.TWO_SHOT_ASIDE:
		marks.append(a_mid - _shot_axis() * far)
		marks.append(b_mid + _shot_axis() * far)
	var seen: int = 1
	for i: int in range(marks.size()):
		var q := PhysicsRayQueryParameters3D.create(eye, marks[i])
		q.collision_mask = VIEW_MASK | PlayerTuning.bit(PlayerTuning.LAYER_NPC)
		q.exclude = skip
		if get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			seen += 3 if i < 4 else 1
	return seen


## 두 사람 쪽 단위 방향 dir에서 보는 변환: 띠에 드는 가장 짧은 거리(이분 탐색), 거리마다 카메라를 위아래로 기울여 두 사람을 띠 가운데에
func _shot_xform(dir: Vector3) -> Transform3D:
	var pts: PackedVector3Array = _shot_points()
	var mid := Vector3.ZERO
	for p: Vector3 in pts:
		mid += p / float(pts.size())
	var near: float = CameraTuning.TWO_SHOT_NEAR
	var far: float = CameraTuning.TWO_SHOT_FAR
	if not _shot_fits(_shot_at(mid, dir, near, pts), pts):
		for i: int in range(18):
			var d: float = (near + far) * 0.5
			if _shot_fits(_shot_at(mid, dir, d, pts), pts):
				far = d
			else:
				near = d
		near = far
	return _shot_at(mid, dir, near, pts)


func _shot_at(mid: Vector3, dir: Vector3, dist: float, pts: PackedVector3Array) -> Transform3D:
	var x := Transform3D(Basis.looking_at(-dir, Vector3.UP), mid + dir * dist)
	var tan_v: float = tan(deg_to_rad(CameraTuning.FOV_DEG * 0.5))
	var want: float = atan((1.0 - (_shot_band.x + _shot_band.y)) * tan_v)           # 띠 가운데(정규 y, 위 +)를 보는 각
	for i: int in range(5):
		var y: Vector2 = _shot_range(x, pts)
		var off: float = want - atan((y.x + y.y) * 0.5 * tan_v)
		if absf(off) < 1e-4:
			break
		x.basis = x.basis * Basis(Vector3.RIGHT, -off)                        # 두 사람을 올리려면 카메라를 숙인다
	return x


## 점들의 정규 y 범위(아래, 위). 카메라 뒤 점 = 아주 큰 범위
func _shot_range(x: Transform3D, pts: PackedVector3Array) -> Vector2:
	var tan_v: float = tan(deg_to_rad(CameraTuning.FOV_DEG * 0.5))
	var inv: Transform3D = x.affine_inverse()
	var out := Vector2(INF, -INF)
	for p: Vector3 in pts:
		var l: Vector3 = inv * p
		var ny: float = l.y / (maxf(-l.z, 0.05) * tan_v)
		out = Vector2(minf(out.x, ny), maxf(out.y, ny))
	return out


func _shot_fits(x: Transform3D, pts: PackedVector3Array) -> bool:
	var size: Vector2 = _viewport_size()
	var aspect: float = aspect_override if aspect_override > 0.0 else size.x / maxf(size.y, 1.0)
	var tan_v: float = tan(deg_to_rad(CameraTuning.FOV_DEG * 0.5))
	var y: Vector2 = _shot_range(x, pts)
	var pad: float = CameraTuning.TWO_SHOT_PAD
	if y.x < 1.0 - 2.0 * (_shot_band.y - pad) or y.y > 1.0 - 2.0 * (_shot_band.x + pad):
		return false
	var inv: Transform3D = x.affine_inverse()
	for p: Vector3 in pts:
		var l: Vector3 = inv * p
		if (absf(l.x) + CameraTuning.TWO_SHOT_BODY) / (maxf(-l.z, 0.05) * tan_v * aspect) > 0.94:
			return false
	return true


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
	_turn_free = true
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
			if _intro_left > 0.0:
				_intro_left = maxf(_intro_left - delta, 0.0)
				var t: float = 1.0 - _intro_left / CameraTuning.BOARD_INTRO_SEC
				_apply(_intro_from.interpolate_with(_board_xform, _ease(t)))
				if _intro_left <= 0.0:
					board_intro_finished.emit()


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
		if absf(rad_to_deg(diff)) <= CameraTuning.ALIGN_FORWARD_DEG:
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
		# 수평은 대상과 같이(수정 라운드 2 F-1·F-3 — 머리 주석 "스프링 암"), 수직만 감쇠(점프로 화면이 출렁이지 않게)
		var ky: float = 1.0 - exp(-CameraTuning.FOLLOW_RATE_Y * delta)
		_pivot = Vector3(want_pivot.x, lerpf(_pivot.y, want_pivot.y, ky), want_pivot.z)
		_pivot.y = clampf(_pivot.y, want_pivot.y - CameraTuning.MAX_LAG, want_pivot.y + CameraTuning.MAX_LAG)
	# --- 스프링 암(정본 GAME_DESIGN §4.1.3 v0.4.1 — 우선순위: 충돌 지형 안 금지 > ② 가슴 거리 ≥ 1.0 m > ① 몸 전체 화면 안 > ④ 한 틱 ≤ 6°):
	#   · 쓸기 시작점 = 바라보는 점 = 대상 가슴 높이 축(몸 캡슐 안 — 늘 비어 있다)에서 수직으로만 감쇠한 높이까지 구를 쓸어 닿는 곳. 수평은
	#     대상과 같이 간다(수정 라운드 2 F-1·F-3: 예전에는 수평으로도 뒤처진 바라보는 점 쪽으로 시작점을 옮기고 그 점을 바라봤다 — ① 카메라가
	#     가슴에 팔 길이보다 가까워지고 ② 모서리에서 그 쓸기가 막히는 순간 시작점이 한 틱에 수십 cm 튀고 ③ 팔이 당겨질 때 팔 선 밖의 점을
	#     바라보던 시차로 방향이 한 틱 8~55° 튀었다). 이제 카메라는 늘 팔 선 위의 점(시작점)을 바라본다 — 당김·풀림은 방향을 바꾸지 않는다
	#   · 높이각: 가슴까지 COMFORT_DISTANCE가 안 닿을 것 같으면(앞날 보기 포함) 감쇠·속도 상한으로 미리 올린다 · 그래도 ②가 깨지면 그 틱에 바로
	#   · 막힌 길이는 올려 잡지 않고 그대로(즉시 당김) — 풀리면 천천히 원래 거리. 다만 가슴과 ② 거리보다 가까운 자리까지는 당기지 않는다
	#   · 떨어지는 동안(hold)은 자리와 바라보는 점을 멈추고, 떨어지는 몸이 화면 안에 남게 기울이기만 한다(①과 같은 기울이기 — 예전에는
	#     hold 첫 틱에 가슴 쪽으로 바로 돌려 한 틱 15~28° 튀었다: 낙하 직전 공중에서는 바라보는 점이 마지막 바닥 − 0.1 m에 멈춰 있고
	#     몸은 화면 아래 가장자리에 기울여 담겨 있었다)
	var chest: Vector3 = tpos + Vector3.UP * CameraTuning.PIVOT_HEIGHT
	if _hold and not instant and _has_eye:
		_blend_toward(_limit_turn(_keep_in_view(_look_xform(_eye, _look), tpos), tpos), delta)
		return
	var mid: Vector3 = tpos + Vector3.UP * CameraTuning.CHEST_HEIGHT
	var origin: Vector3 = _safe_origin(chest, Vector3(chest.x, _pivot.y, chest.z))
	_update_pitch(origin, mid, moved / delta if delta > 0.0 else Vector3.ZERO, delta, instant)
	var back: Vector3 = _arm_direction()
	var allowed: float = _cast_arm(origin, back, _zoom)
	_occluded = allowed < _zoom - 0.01
	if _persisting:
		allowed = _distance          # 모서리를 스친 팔 — 지난 거리를 잠깐 지킨다(_update_pitch ⑴)
	if instant or allowed < _distance:
		if allowed < _distance - 0.05 and not instant:
			pull_in_count += 1
		_distance = allowed
	else:
		_distance = minf(lerpf(_distance, allowed, 1.0 - exp(-CameraTuning.RETURN_RATE * delta)), allowed)
	var near_limit: float = _min_arm_for(origin, back, mid)
	if near_limit <= allowed:
		_distance = maxf(_distance, near_limit)
	_eye = origin + back * _distance
	_look = origin
	_has_eye = true
	var xform: Transform3D = _look_xform(_eye, origin)
	xform = _keep_in_view(xform, tpos)
	if not instant and not _turn_free:
		xform = _limit_turn(xform, tpos)
	_turn_free = false
	_blend_toward(xform, delta)


## 정본 ④ 마지막 거름(수정 라운드 2 F-3): 이번 틱 카메라 방향이 지난 틱보다 MAX_TURN_DEG 넘게 돌면(회전 + 높이각 + 화면 안 기울이기가 겹치거나
## 팔이 갑자기 당겨져 기울이기가 바뀐 경우) 지난 방향에서 MAX_TURN_DEG만큼만 돌린다 — 그래도 몸 세 점이 정본 ① 여백(VIEW_HARD_MARGIN) 안에
## 남을 때만(우선순위 ① > ④ — 아니면 ①을 지키는 데 필요한 만큼 더 돈다). 자리는 바꾸지 않는다(충돌 지형·② 거리는 자리로 이미 지켰다).
## 모드 혼합 중·순간 맞춤(snap)에서는 하지 않는다
func _limit_turn(xform: Transform3D, feet: Vector3) -> Transform3D:
	if _blend_left > 0.0 or not _camera.is_inside_tree():
		return xform
	var prev: Basis = _camera.global_transform.basis.orthonormalized()
	var want: Basis = xform.basis.orthonormalized()
	var turn: float = rad_to_deg((-prev.z).angle_to(-want.z))
	if turn <= CameraTuning.MAX_TURN_DEG:
		return xform
	var q0 := Quaternion(prev)
	var q1 := Quaternion(want)
	var t: float = CameraTuning.MAX_TURN_DEG / turn
	while t < 1.0:
		var cand := Transform3D(Basis(q0.slerp(q1, t)), xform.origin)
		if _body_margin(cand, feet) >= CameraTuning.VIEW_HARD_MARGIN:
			return cand
		t += 0.1
	return xform


## 몸 세 점(발·가슴·머리)의 화면 가장자리까지 가장 짧은 거리(화면 높이 비율 — 카메라 뒤 점이면 −1). 자동 점검 os와 같은 식(투영 대신 시야각 tan)
func _body_margin(xform: Transform3D, feet: Vector3) -> float:
	var size: Vector2 = _viewport_size()
	var aspect: float = size.x / maxf(size.y, 1.0)
	var tan_v: float = tan(deg_to_rad(CameraTuning.FOV_DEG * 0.5))
	var inv: Basis = xform.basis.transposed()
	var worst: float = INF
	for h: float in CameraTuning.BODY_POINT_HEIGHTS:
		var local: Vector3 = inv * (feet + Vector3.UP * h - xform.origin)
		var depth: float = -local.z
		if depth <= 0.05:
			return -1.0
		var ny: float = local.y / depth / tan_v                 # −1 ~ 1 = 화면 아래 ~ 위
		var nx: float = local.x / depth / (tan_v * aspect)
		worst = minf(worst, minf((1.0 - absf(ny)) * 0.5, (1.0 - absf(nx)) * 0.5 * aspect))
	return worst


## eye에서 look을 바라보는 변환. 화면 위 = 위쪽(높이각이 낮을 때) · 대상 앞쪽(높이각이 높을 때 — 머리 위에서 내려다보기, 90° 너머 포함).
## 90°보다 낮은 높이각에서는 두 위 방향이 같은 화면을 만든다(시선에 수직인 성분이 같은 방향) — 바꾸는 높이각에서 화면이 돌지 않는다
func _look_xform(eye: Vector3, look: Vector3) -> Transform3D:
	var dir: Vector3 = look - eye
	if dir.length_squared() < 1e-6:
		dir = -_arm_direction()
	var up: Vector3 = Vector3.UP
	if _pitch > deg_to_rad(CameraTuning.UP_FROM_FACING_DEG) or absf(dir.normalized().y) > 0.98:
		up = ExploreLocomotion.facing_of(_yaw)
	return Transform3D(Basis.looking_at(dir, up), eye)


## 대상 → 카메라 단위 방향(yaw 뒤쪽 + 높이각)
func _arm_direction() -> Vector3:
	return _arm_direction_at(_pitch)


func _arm_direction_at(pitch: float) -> Vector3:
	return _arm_dir(_yaw, pitch)


## 지금 높이각(라디안) — 기본 35°, 벽에 등을 대면 올라간다(A-01)
func get_pitch() -> float:
	return _pitch


## 쓸기 시작점: from(대상 가슴 — 비어 있는 곳)에서 to 쪽으로 구를 쓸어 막히기 전까지
func _safe_origin(from: Vector3, to_point: Vector3) -> Vector3:
	var to: Vector3 = to_point - from
	var span: float = to.length()
	if span < 1e-4:
		return from
	return from + to / span * _cast_arm(from, to / span, span)


## 높이각(F-1·F-3 — 정본 ②·④): 기본 높이각(35°)부터 OCCLUDED_PITCH_STEPS_DEG까지 차례로, 가슴(mid)까지 COMFORT_DISTANCE가 닿는 첫
## 높이각을 바란다. "닿는다" = 지금 yaw·자리뿐 아니라 앞날 보기(지금 회전 속도·이동 속도로 LOOKAHEAD_SEC 뒤의 yaw·자리)의 쓸기에서도.
## 올릴 때는 감쇠 + 속도 상한(PITCH_RAISE_MAX_SPEED — 한 틱 4°) · 내릴 때는 낮은 높이각이 COMFORT + PITCH_RELEASE_MARGIN 닿을 때만 천천히.
## 그래도 지금 높이각에서 가슴 거리 ②(MIN_DISTANCE + DISTANCE_SAFETY)가 안 되면 되는 가장 낮은 높이각으로 바로 올린다(우선순위 ② > ④).
func _update_pitch(origin: Vector3, mid: Vector3, velocity: Vector3, delta: float, instant: bool) -> void:
	var base: float = deg_to_rad(CameraTuning.PITCH_DEG)
	var top: float = deg_to_rad(CameraTuning.PITCH_MAX_DEG)
	var hard: float = CameraTuning.MIN_DISTANCE + CameraTuning.DISTANCE_SAFETY
	var probes: Array[Dictionary] = [{"o": origin, "m": mid, "yaw": _yaw}]
	if not instant:
		var ahead: float = clampf(_yaw_speed * CameraTuning.LOOKAHEAD_SEC, -deg_to_rad(CameraTuning.LOOKAHEAD_MAX_YAW_DEG),
				deg_to_rad(CameraTuning.LOOKAHEAD_MAX_YAW_DEG))
		if absf(ahead) > deg_to_rad(1.0):
			probes.append({"o": origin, "m": mid, "yaw": _yaw + ahead})
		var v := Vector3(velocity.x, 0.0, velocity.z)
		if v.length() > CameraTuning.ALIGN_MIN_SPEED:
			var shift: Vector3 = v.limit_length(PlayerTuning.RUN_SPEED * 1.5) * CameraTuning.LOOKAHEAD_SEC
			var o2: Vector3 = _safe_origin(origin, origin + shift)
			probes.append({"o": o2, "m": mid + (o2 - origin), "yaw": _yaw})
	# 멈춰 있다 막 움직이기 시작해도(속도 앞날 보기가 아직 짧을 때) 팔이 스치는 모서리를 미리 보게 — 앞·뒤·옆으로 조금 옮긴 자리
	var fwd: Vector3 = ExploreLocomotion.facing_of(_yaw)
	var right := Vector3(-fwd.z, 0.0, fwd.x)
	for side: Vector3 in [fwd, -fwd, right, -right]:
		var o3: Vector3 = _safe_origin(origin, origin + side * CameraTuning.LOOKAHEAD_SIDE_M)
		probes.append({"o": o3, "m": mid + (o3 - origin), "yaw": _yaw})
	# 바라는 높이각 — 내릴 때는 여유를 더 요구한다(경계에서 깜빡임 없음)
	var want: float = top
	var best_reach: float = -1.0
	var best_pitch: float = top
	var candidates: Array[float] = [base]
	for deg: float in CameraTuning.OCCLUDED_PITCH_STEPS_DEG:
		candidates.append(deg_to_rad(deg))
	var found: bool = false
	for p: float in candidates:
		var need: float = CameraTuning.COMFORT_DISTANCE + (CameraTuning.PITCH_RELEASE_MARGIN if p < _pitch - 1e-4 else 0.0)
		var reach: float = INF
		for pr: Dictionary in probes:
			reach = minf(reach, _reach(pr["o"], pr["yaw"], p, pr["m"]))
		if reach > best_reach + 1e-3:
			best_reach = reach
			best_pitch = p
		if reach >= need:
			want = p
			found = true
			break
	if not found:
		want = best_pitch
	_pitch_raised = want > base + 1e-4
	if instant:
		_pitch = maxf(want, _lowest_pitch_for(origin, mid, hard, base))
		return
	var next: float = _pitch
	if want > _pitch:
		var step: float = maxf((want - _pitch) * (1.0 - exp(-CameraTuning.PITCH_RAISE_RATE * delta)), CameraTuning.PITCH_RAISE_MIN_SPEED * delta)
		next = minf(_pitch + minf(step, CameraTuning.PITCH_RAISE_MAX_SPEED * delta), want)
	elif want < _pitch:
		next = lerpf(_pitch, want, 1.0 - exp(-CameraTuning.PITCH_RETURN_RATE * delta))
		if _reach(origin, _yaw, next, mid) < CameraTuning.COMFORT_DISTANCE:
			next = _pitch          # 내리는 중 그 높이각이 다시 막히면 그대로 둔다(벽 위로 넘겨 보는 자리를 지킨다)
	_pitch = next
	# ② 가슴 거리 — 지금 높이각의 팔이 막혀 가슴까지 닿지 못하면:
	#   ⑴ 지난 틱 카메라 거리를 지금 높이각에 두어도 그 자리가 비어 있고(카메라 둘레 PERSIST_CLEARANCE 구 — 충돌 지형 안 아님) 가슴과 ②
	#      거리이면, 그 자리를 PERSIST_MAX_SEC까지 지킨다 — 팔 쓸기가 모서리를 스쳐 막혔을 뿐 카메라는 빈 곳에 있다(③ 시선이 모두 막혀도
	#      0.5 s 안). 그동안 높이각은 속도 상한으로 계속 오른다(④)
	#   ⑵ 아니면 닿는 가장 낮은 높이각으로 바로(이 틱의 ④보다 ②가 먼저)
	_persisting = false
	if _reach(origin, _yaw, _pitch, mid) < hard:
		var keep: Vector3 = origin + _arm_dir(_yaw, _pitch) * _distance
		if _persist_sec + delta <= CameraTuning.PERSIST_MAX_SEC and (keep - mid).length() >= hard and _is_clear(keep, CameraTuning.PERSIST_CLEARANCE):
			_persisting = true
			_persist_sec += delta
			return
		var forced: float = _lowest_pitch_for(origin, mid, hard, _pitch)
		if forced > _pitch + 1e-4:
			forced_pitch_count += 1
			_pitch = forced
	_persist_sec = 0.0


## 점 at 둘레 반지름 r 구가 충돌 지형(World·NPC)과 겹치지 않는가
func _is_clear(at: Vector3, r: float) -> bool:
	if not is_inside_tree():
		return true
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return true
	if _clear_query == null:
		_clear_query = PhysicsShapeQueryParameters3D.new()
		_clear_query.shape = SphereShape3D.new()
	(_clear_query.shape as SphereShape3D).radius = r
	_clear_query.transform = Transform3D(Basis.IDENTITY, at)
	_clear_query.collision_mask = VIEW_MASK | PlayerTuning.bit(PlayerTuning.LAYER_NPC)
	_clear_query.exclude = _exclude
	return space.intersect_shape(_clear_query, 1).is_empty()


## from(라디안)부터 위로 1°씩, 가슴까지 need m 닿는 가장 낮은 높이각. 없으면 가장 멀리 닿는 높이각
func _lowest_pitch_for(origin: Vector3, mid: Vector3, need: float, from: float) -> float:
	var top: float = deg_to_rad(CameraTuning.PITCH_MAX_DEG)
	var p: float = from
	var best: float = from
	var best_reach: float = -1.0
	while true:
		var r: float = _reach(origin, _yaw, p, mid)
		if r >= need:
			return p
		if r > best_reach + 1e-3:
			best_reach = r
			best = p
		if p >= top - 1e-5:
			break
		p = minf(p + deg_to_rad(1.0), top)
	return best


## 높이각 pitch·yaw의 팔을 origin에서 끝까지 쓸었을 때(막히면 막힌 자리) 그 자리와 가슴 점 mid 사이 거리
func _reach(origin: Vector3, yaw: float, pitch: float, mid: Vector3) -> float:
	var d: Vector3 = _arm_dir(yaw, pitch)
	return (origin + d * _cast_arm(origin, d, _zoom) - mid).length()


func _arm_dir(yaw: float, pitch: float) -> Vector3:
	var fwd: Vector3 = ExploreLocomotion.facing_of(yaw)
	return (-fwd * cos(pitch) + Vector3.UP * sin(pitch)).normalized()


## 팔 방향 back 위에서 가슴 점 mid와 ② 거리(MIN_DISTANCE + DISTANCE_SAFETY)를 지키는 가장 짧은 팔 길이(0 이상)
func _min_arm_for(origin: Vector3, back: Vector3, mid: Vector3) -> float:
	var need: float = CameraTuning.MIN_DISTANCE + CameraTuning.DISTANCE_SAFETY
	var w: Vector3 = origin - mid
	var b: float = w.dot(back)
	var disc: float = b * b - w.length_squared() + need * need
	if disc <= 0.0:
		return 0.0
	return maxf(-b + sqrt(disc), 0.0)


## 정본 ① 몸 전체(발 0.1·가슴 0.6·머리 1.2 m)가 화면 안·여백 VIEW_EDGE_MARGIN(화면 높이 비율): 세 점 가운데 하나라도 여백 안이면 카메라를
## 그만큼 위·아래로 기울이고 옆으로 돌린다(A-03은 머리 점만 — 수정 라운드 2 F-2: 당겨진 카메라 쪽으로 걷거나 점프할 때 발이 화면 아래로 잘렸다).
## 위치는 바꾸지 않는다(벽 밖 보장 그대로). 세 점이 시야보다 크면 가운데에 둔다.
func _keep_in_view(xform: Transform3D, feet: Vector3) -> Transform3D:
	var size: Vector2 = _viewport_size()
	var tan_v: float = tan(deg_to_rad(CameraTuning.FOV_DEG * 0.5))
	var lim_v: float = atan((1.0 - 2.0 * CameraTuning.VIEW_EDGE_MARGIN) * tan_v)
	var aspect: float = size.x / maxf(size.y, 1.0)
	var lim_h: float = atan((1.0 - 2.0 * CameraTuning.VIEW_EDGE_MARGIN / aspect) * tan_v * aspect)
	var out: Transform3D = xform
	for pass_i: int in range(2):
		var lo: float = -INF
		var hi: float = INF
		var lo_h: float = -INF
		var hi_h: float = INF
		var inv: Basis = out.basis.transposed()
		for h: float in CameraTuning.BODY_POINT_HEIGHTS:
			var local: Vector3 = inv * (feet + Vector3.UP * h - out.origin)
			var depth: float = -local.z
			if depth <= 0.05:
				continue
			var av: float = atan2(local.y, depth)
			lo = maxf(lo, av - lim_v)
			hi = minf(hi, av + lim_v)
			var ah: float = atan2(local.x, depth)
			lo_h = maxf(lo_h, ah - lim_h)
			hi_h = minf(hi_h, ah + lim_h)
		var tilt: float = _shift_into(lo, hi)
		var pan: float = _shift_into(lo_h, hi_h)
		if tilt == 0.0 and pan == 0.0:
			break
		out = Transform3D(out.basis * Basis(Vector3.RIGHT, tilt) * Basis(Vector3.UP, -pan), out.origin)
	return out


## [lo, hi] 안에 0이 있으면 0, 아니면 0에 가장 가까운 값(lo > hi면 가운데)
static func _shift_into(lo: float, hi: float) -> float:
	if lo == -INF:
		return 0.0
	if lo > hi:
		return (lo + hi) * 0.5
	if lo > 0.0:
		return lo
	if hi < 0.0:
		return hi
	return 0.0


## 보드 시점 다시 맞추기(프리셋 yaw·pitch·fov 그대로, 북쪽 = 화면 위): 거리 = 8꼭짓점이 여백 안에 드는 가장 가까운 거리(이분 탐색),
## 그리고 그 거리마다 카메라를 **자기 평면(오른쪽·위)으로 옮겨 투영한 상자 범위의 가운데를 화면 가운데로**(_centred_board_xform).
## P3-G 단계 3(Queen — P3-V 실측): 예전에는 바라보는 점 = 상자 가운데(3D)라 원근 때문에 투영 범위가 아래로 치우쳐(아래 꼭짓점만 6 % 여백에
## 닿고 위 13~16 %가 비어) 상자가 BoardFrame 높이의 약 79 %만 채웠다. 맞춤은 frame_board·보드 상자·90° 돌리기·뷰포트 크기 바뀜에서만 —
## 실행 중에는 카메라가 움직이지 않는다(UI_UX_SPEC §4.7).
func _refit_board() -> void:
	var preset: Array = CameraTuning.BOARD_PRESETS[_board_preset]
	_camera.fov = float(preset[2])
	var yaw: float = deg_to_rad(float(preset[0])) + PI * 0.5 * float(_board_quarter)
	var pitch: float = deg_to_rad(float(preset[1]))
	var corners: PackedVector3Array = board_fit_corners()
	var center := Vector3.ZERO
	for c: Vector3 in corners:
		center += c
	center /= float(corners.size())
	var arm := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var view_basis: Basis = _board_view_xform(center, arm, 1.0).basis     # 방향(맞춤 동안 바뀌지 않음)
	var lo: float = CameraTuning.BOARD_DIST_MIN
	var hi: float = CameraTuning.BOARD_DIST_MAX
	var best: Transform3D = _centred_board_xform(center, arm, view_basis, hi, corners)
	for _i: int in range(CameraTuning.BOARD_FIT_STEPS):
		var mid: float = (lo + hi) * 0.5
		var xf: Transform3D = _centred_board_xform(center, arm, view_basis, mid, corners)
		if _board_fits(xf, corners):
			hi = mid
			best = xf
		else:
			lo = mid
	var changed: bool = not _board_xform.is_equal_approx(best)
	_board_xform = best
	if changed:
		board_fit_changed.emit()


## 상자 가운데에서 팔 방향으로 dist 떨어진 자리에서 시작해, 방향은 그대로 두고 카메라를 자기 오른쪽·위로 옮겨 8꼭짓점 투영 범위
## (정규 좌표 x·y의 최소~최대)의 가운데를 0으로. 원근이라 점마다 깊이가 달라 한 번에 맞지 않으므로 평균 깊이로 몇 번 되풀이한다
## (BOARD_CENTRE_STEPS번 또는 어긋남 < BOARD_CENTRE_EPS). 꼭짓점이 카메라 뒤면 그 자리 그대로 — _board_fits가 거른다.
func _centred_board_xform(center: Vector3, arm: Vector3, view_basis: Basis, dist: float, corners: PackedVector3Array) -> Transform3D:
	var eye: Vector3 = center + arm * dist
	var t: float = tan(deg_to_rad(_board_fov()) * 0.5)
	var aspect: float = _aspect()
	for _k: int in range(CameraTuning.BOARD_CENTRE_STEPS):
		var xf := Transform3D(view_basis, eye)
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		var depth: float = 0.0
		for c: Vector3 in corners:
			var p: Vector3 = board_ndc(c, xf)
			if p.z <= CameraTuning.NEAR:
				return xf
			lo = lo.min(Vector2(p.x, p.y))
			hi = hi.max(Vector2(p.x, p.y))
			depth += p.z
		depth /= float(corners.size())
		var mid: Vector2 = (lo + hi) * 0.5
		if absf(mid.x) < CameraTuning.BOARD_CENTRE_EPS and absf(mid.y) < CameraTuning.BOARD_CENTRE_EPS:
			return xf
		eye += view_basis.x * (mid.x * depth * t * aspect) + view_basis.y * (mid.y * depth * t)
	return Transform3D(view_basis, eye)


## 정북(−Z)이 화면 위가 되도록 바라보는 변환(top_down 80°에서도 위 방향 = 북쪽 쪽)
func _board_view_xform(center: Vector3, arm: Vector3, dist: float) -> Transform3D:
	var eye: Vector3 = center + arm * dist
	var fwd: Vector3 = (center - eye).normalized()
	var up: Vector3 = Vector3.UP if absf(fwd.dot(Vector3.UP)) < 0.98 else Vector3(-arm.x, 0.0, -arm.z).normalized()
	return Transform3D(Basis.looking_at(fwd, up), eye)


func _board_fits(xform: Transform3D, corners: PackedVector3Array) -> bool:
	var limit: float = 1.0 - 2.0 * CameraTuning.BOARD_MIN_MARGIN
	for c: Vector3 in corners:
		var p: Vector3 = board_ndc(c, xform)
		if p.z <= CameraTuning.NEAR or absf(p.x) > limit or absf(p.y) > limit:
			return false
	return true


func _board_fov() -> float:
	return float((CameraTuning.BOARD_PRESETS[_board_preset] as Array)[2])


func _aspect() -> float:
	if aspect_override > 0.0:
		return aspect_override
	var s: Vector2 = _viewport_size()
	return s.x / maxf(s.y, 1.0)


func _hook_viewport() -> void:
	if not is_inside_tree():
		return
	var vp: Viewport = get_viewport()
	if vp == _viewport_hooked or vp == null:
		return
	if _viewport_hooked != null and is_instance_valid(_viewport_hooked) and _viewport_hooked.size_changed.is_connected(_on_viewport_resized):
		_viewport_hooked.size_changed.disconnect(_on_viewport_resized)
	_viewport_hooked = vp
	vp.size_changed.connect(_on_viewport_resized)


func _on_viewport_resized() -> void:
	if _mode != Mode.BOARD:
		return
	_refit_board()
	if _intro_left <= 0.0:
		_apply(_board_xform)


func _viewport_size() -> Vector2:
	if _camera != null and _camera.is_inside_tree():
		var s: Vector2 = _camera.get_viewport().get_visible_rect().size
		if s.x > 0.0 and s.y > 0.0:
			return s
	return Vector2(16.0, 9.0)


## 바라는 길이만큼 구를 쓸어 막히지 않는 길이(m) — 막히면 막힌 자리에서 COLLISION_MARGIN 앞(0 아래로는 안 감). **올려 잡지 않는다**(A-01)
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
	q.collision_mask = VIEW_MASK
	q.exclude = _exclude
	var r: PackedFloat32Array = space.cast_motion(q)
	if r.size() < 2:
		return length
	var safe: float = r[0] * length
	if r[0] >= 1.0:
		return length
	return clampf(safe - CameraTuning.COLLISION_MARGIN, 0.0, length)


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
