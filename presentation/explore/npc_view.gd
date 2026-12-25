class_name NpcView
extends Node3D
## 허브 NPC 하나(ARCHITECTURE §7.2 Npcs — 마커 위치에 WorldHubController가 둔다). 지나갈 수 없는 몸(LAYER_NPC) · 상호작용 대상(Interactable) ·
## 말풍선 자리(BubbleAnchor — HUD가 화면 위치로 바꿔 쓴다, P4) · 리그 자리(RigSocket — NPC 리그도 **주입**, 구체 클래스를 모른다).
## 상호작용 응답: 말 건 쪽으로 돌아보고(부드럽게) 리그 `interact` → interacted(npc_id). 대사·미션은 허브(P4 MissionService).
## 리그가 없으면 자리 표시 몸을 보인다. 가까이 와서 대상으로 골라지면 머리 위 표시(FocusCue)가 켜진다.
## (그래픽 점검 0.5.0) 임무 표시(set_mark — WF-04 `!` 새 임무 · `?` 하는 중 · `…` 이야기만)는 **꼬리가 머리를 가리키는 말풍선 그림**이다: 전에는 키와 상관없이
## 2.2 m에 뜬 글자라 누구 것인지 알 수 없었고 `…`는 까만 고리 셋으로 보였다. `!` · `?`는 멀어지면 조금씩 커져 멀리서도 찾고, `…`는 작고 옅게 — 가까이
## 있을 때만. 골라진 친구의 `!` · `?`는 노란 화살표를 대신하고(말하기 말풍선은 그 위), 대화하는 동안은 숨는다.

signal interacted(npc_id: StringName)

const BODY_RADIUS: float = 0.35     # 자리 표시 몸(리그 없음)의 반지름 = 그때 충돌 반지름
const BODY_HEIGHT: float = 1.3      # 충돌 원기둥 높이(보코가 점프해 올라서지 못하게 — 리그 모양과 무관)
const MIN_BODY_RADIUS: float = 0.2  # 리그가 아주 가늘어도 이보다 작게 두지 않는다
const BUBBLE_HEIGHT: float = 1.9           # 훅 말풍선의 높이
const CUE_GAP: float = 0.24                # 머리 꼭대기에서 노란 화살표 가운데까지
const CUE_SIZE: float = 0.28
## 임무 표시: 값(MissionService.npc_indicator) → [그림, 키(m), 진하기]
const MARKS: Dictionary = {
	&"new": ["res://assets/ui/icons/ui/mark_new.svg", 0.62, 1.0],
	&"in_progress": ["res://assets/ui/icons/ui/mark_progress.svg", 0.62, 1.0],
	&"done": ["res://assets/ui/icons/ui/mark_chat.svg", 0.42, 0.85],
}
const MARK_GAP: float = 0.10               # 머리 꼭대기에서 꼬리 끝까지
const MARK_NEAR: float = 9.0               # 이 거리(m)까지는 제 크기 — 더 멀면 그만큼 키운다(화면에서 작아지지 않게)
const MARK_GROW_MAX: float = 2.4
const MARK_BOB: float = 0.035              # 새 임무 표시가 살짝 오르내리는 폭(m)
const CHAT_RANGE: Vector2 = Vector2(9.0, 13.0)     # `…`가 또렷 → 사라지는 카메라 거리(m)
const TURN_RATE: float = 8.0       # 1/s — 돌아보기 감쇠

@export var npc_id: StringName = &""

var _rig: CharacterRig = null
var _body_shape: CylinderShape3D = null
var _rig_socket: Node3D = null
var _placeholder: Node3D = null
var _interactable: Interactable = null
var _bubble: Marker3D = null
var _cue: MeshInstance3D = null
var _mark: Sprite3D = null
var _mark_value: StringName = &""
var _mark_hidden: bool = false
var _mark_time: float = 0.0
var _reduce: bool = false
var _face_yaw: float = 0.0
var _facing_active: bool = false


func _init() -> void:
	var body := StaticBody3D.new()
	body.name = "Body"
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_NPC)
	body.collision_mask = 0
	body.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE   # 화면 밖 처리 중지(OFF-2) 때도 충돌은 남긴다(P4-H)
	var shape := CollisionShape3D.new()
	_body_shape = CylinderShape3D.new()     # 세로 원기둥 — 돌아볼 때 모서리로 보코를 밀지 않는다. 반지름은 리그 모양에 맞춘다(_fit_body)
	_body_shape.radius = BODY_RADIUS
	_body_shape.height = BODY_HEIGHT
	shape.shape = _body_shape
	shape.position = Vector3(0.0, BODY_HEIGHT * 0.5, 0.0)
	body.add_child(shape)
	add_child(body)
	_interactable = Interactable.new()
	_interactable.name = "Talk"
	_interactable.kind = &"npc"
	_interactable.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE
	_interactable.position = Vector3(0.0, BODY_HEIGHT * 0.5, 0.0)
	_interactable.interacted.connect(_on_interacted)
	_interactable.focus_changed.connect(_on_focus_changed)
	add_child(_interactable)
	_bubble = Marker3D.new()
	_bubble.name = "BubbleAnchor"
	_bubble.position = Vector3(0.0, BODY_HEIGHT + CUE_GAP, 0.0)
	add_child(_bubble)
	_rig_socket = Node3D.new()
	_rig_socket.name = "RigSocket"
	add_child(_rig_socket)
	_placeholder = _make_placeholder()
	add_child(_placeholder)
	_cue = _make_cue()
	_cue.visible = false
	_bubble.add_child(_cue)
	_mark = _make_mark()
	add_child(_mark)


func _ready() -> void:
	_interactable.target_id = npc_id
	_face_yaw = rotation.y


## NPC 리그 주입(RigFactory가 만든 것 — 구체 클래스를 모른다). null이면 자리 표시 몸.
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
	if _rig != null:
		if _rig.get_parent() != null:
			_rig.get_parent().remove_child(_rig)
		_rig_socket.add_child(_rig)
		_rig.position = Vector3.ZERO
		_rig.rotation = Vector3.ZERO
		_rig.state_finished.connect(_on_rig_state_finished)
		_rig.set_locomotion(0.0)
	_placeholder.visible = _rig == null
	_fit_body()
	_fit_bubble()


## 충돌 반지름(수정 라운드 A-04 — 예전엔 모든 NPC가 0.35 m 캡슐이라 상자 NPC 몸·팔(0.49 m)·거북(0.74 m) 속으로 보코가 들어갔다):
## 리그의 보이는 메시(쉬는 자세 — 숨긴 효과·발밑 원형 그림자 제외)가 몸 높이 안에서 세로축으로부터 가장 먼 수평 거리. 구체 리그 클래스를
## 모른다(MeshInstance3D만 본다 — §9). 리그가 없거나 보이는 메시가 없으면 자리 표시 몸 반지름.
func _fit_body() -> void:
	if _body_shape == null:
		return
	var radius: float = BODY_RADIUS
	if _rig != null:
		var seen: float = PropCollision.meshes_footprint_radius(_rig, self, 0.0, BODY_HEIGHT, QualityPresets.BLOB_SHADOW_GROUP)
		if seen > 0.0:                       # 보이는 메시가 없는 리그(시험 대역 등)는 자리 표시 몸 반지름 그대로
			radius = maxf(seen, MIN_BODY_RADIUS)
	_body_shape.radius = radius


func get_body_radius() -> float:
	return _body_shape.radius if _body_shape != null else BODY_RADIUS


func get_rig() -> CharacterRig:
	return _rig


func set_npc_id(value: StringName) -> void:
	npc_id = value
	_interactable.target_id = value


func get_interactable() -> Interactable:
	return _interactable


func get_bubble_anchor() -> Marker3D:
	return _bubble


## 말풍선 자리의 전역 위치 = 머리 위 노란 화살표(또는 그 자리를 대신한 임무 표시) 바로 위(HUD가 camera.unproject_position으로 화면 좌표로)
func get_bubble_position() -> Vector3:
	if _mark.visible and not _cue.visible:
		return _mark.global_position + Vector3.UP * _mark_height()
	return _bubble.global_position + Vector3.UP * CUE_SIZE * 0.5


## 임무 표시: &"new" · &"in_progress" · &"done" · 그 밖 = 없음
func set_mark(value: StringName) -> void:
	_mark_value = value if MARKS.has(value) else &""
	if _mark_value != &"":
		var spec: Array = MARKS[_mark_value]
		_mark.texture = load(String(spec[0])) as Texture2D
		_mark.pixel_size = float(spec[1]) / float(maxi(_mark.texture.get_height(), 1))
		_mark.offset = Vector2(0.0, _mark.texture.get_height() * 0.5)          # 원점 = 꼬리 끝
	_mark_time = 0.0
	_refresh_mark()


func get_mark() -> StringName:
	return _mark_value


## 대화 · 컷신 동안 숨기기(값은 그대로)
func set_mark_hidden(on: bool) -> void:
	_mark_hidden = on
	_refresh_mark()


func get_mark_view() -> Sprite3D:
	return _mark


## 움직임 줄이기 — 표시가 오르내리지 않는다
func set_reduce_motion(on: bool) -> void:
	_reduce = on
	_refresh_mark()


func _mark_height() -> float:
	return float((MARKS[_mark_value] as Array)[1]) * _mark.scale.y if _mark_value != &"" else 0.0


## 보임 · 크기 · 진하기 · 자리(머리 꼭대기 바로 위)를 지금 카메라 거리로 다시
func _refresh_mark() -> void:
	var quiet: bool = _mark_value == &"done"
	var focused: bool = _interactable.is_focused()
	var away: float = MARK_NEAR
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		away = cam.global_position.distance_to(global_position)
	var ink: float = float((MARKS[_mark_value] as Array)[2]) if _mark_value != &"" else 0.0
	if quiet:
		ink *= 1.0 - smoothstep(CHAT_RANGE.x, CHAT_RANGE.y, away)
	_mark.visible = ink > 0.02 and not _mark_hidden and not (quiet and focused)
	_mark.modulate.a = ink
	_mark.scale = Vector3.ONE * (1.0 if quiet else clampf(away / MARK_NEAR, 1.0, MARK_GROW_MAX))
	var bob: float = 0.0 if _reduce or _mark_value != &"new" else MARK_BOB * (1.0 - cos(_mark_time * 3.0))
	_mark.position = Vector3(0.0, get_head_top() + MARK_GAP + bob, 0.0)
	_cue.visible = focused and not _mark.visible


## 머리 꼭대기 높이(발 기준 m — 리그가 없으면 자리 표시 몸)
func get_head_top() -> float:
	return _bubble.position.y - CUE_GAP


## (D-193 검토) 화살표 · 말풍선을 머리 바로 위로 — 친구들 키는 0.8 ~ 1.4 m인데 늘 1.9 m에 떠서 머리와 떨어져 보였다. 쉬는 자세의 보이는 메시로 잰다
func _fit_bubble() -> void:
	var top: float = BODY_HEIGHT
	if _rig != null:
		top = 0.0
		for n: Node in _rig.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh == null or mi.is_in_group(QualityPresets.BLOB_SHADOW_GROUP):
				continue
			var xf := Transform3D.IDENTITY
			var shown: bool = true
			var cur: Node = mi
			while cur != null and cur != self:
				if cur is Node3D:
					shown = shown and (cur as Node3D).visible
					xf = (cur as Node3D).transform * xf
				cur = cur.get_parent()
			if shown:
				top = maxf(top, (xf * mi.mesh.get_aabb()).end.y)
		if top <= 0.0:
			top = BODY_HEIGHT
	_bubble.position.y = top + CUE_GAP
	_refresh_mark()


func is_focused() -> bool:
	return _interactable.is_focused()


## 수평으로 그 점을 바라보게(instant = 즉시, 아니면 감쇠 회전)
func face_toward(point: Vector3, instant: bool = false) -> void:
	var flat := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	if flat.length_squared() < 1e-4:
		return
	_face_yaw = ExploreLocomotion.yaw_of(flat)
	_facing_active = not instant
	if instant:
		rotation.y = _face_yaw


func _process(delta: float) -> void:
	if _mark_value != &"":
		_mark_time += delta
		_refresh_mark()
	if not _facing_active:
		return
	rotation.y = ExploreLocomotion.turn_toward(rotation.y, _face_yaw, TURN_RATE, delta)
	if absf(angle_difference(rotation.y, _face_yaw)) < 0.01:
		rotation.y = _face_yaw
		_facing_active = false


func _on_interacted(by: Node3D) -> void:
	if by != null:
		face_toward(by.global_position)
	if _rig != null:
		_rig.play_state(&"interact", {})
	interacted.emit(npc_id)


## 한 번 재생 상태(interact 등)가 끝나면 서 있는 상태로 되돌린다(N-B10 — 혼합 값을 다시 보낸다)
func _on_rig_state_finished(_state: StringName) -> void:
	if _rig != null:
		_rig.set_locomotion(0.0)


func _on_focus_changed(_focused: bool) -> void:
	_refresh_mark()


func _make_mark() -> Sprite3D:
	var m := Sprite3D.new()
	m.name = "Mark"
	m.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	m.shaded = false
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.render_priority = 2                       # 땅 그림자 · 바람 리본보다 나중에
	m.visible = false
	return m


func _make_placeholder() -> Node3D:
	var root := Node3D.new()
	root.name = "Placeholder"
	var body := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = BODY_RADIUS * 0.8
	mesh.bottom_radius = BODY_RADIUS
	mesh.height = BODY_HEIGHT
	mesh.radial_segments = 10
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#8E7CC3")
	mesh.material = mat
	body.mesh = mesh
	body.position = Vector3(0.0, BODY_HEIGHT * 0.5, 0.0)
	root.add_child(body)
	var face := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.3, 0.12, 0.12)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color("#FFFFFF")
	box.material = fmat
	face.mesh = box
	face.position = Vector3(0.0, BODY_HEIGHT * 0.78, -BODY_RADIUS * 0.85)
	root.add_child(face)
	return root


## 대상으로 골라졌을 때 머리 위에 뜨는 작은 노란 마름모(HUD 말풍선 아이콘은 P4 — 이것은 시험 허브용 3D 표시)
func _make_cue() -> MeshInstance3D:
	var cue := MeshInstance3D.new()
	cue.name = "FocusCue"
	var mesh := PrismMesh.new()
	mesh.size = Vector3(CUE_SIZE, CUE_SIZE, 0.08)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#FFC93C")
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	cue.mesh = mesh
	cue.rotation_degrees = Vector3(180.0, 0.0, 0.0)   # 아래를 가리키는 삼각형
	return cue
