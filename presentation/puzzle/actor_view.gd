class_name ActorView
extends Node3D
## 퍼즐의 보코(ARCHITECTURE §7.2 ActorView · §9.2 "퍼즐: ActorView(Node3D) → CharacterRig"). P3-C 단계 2.
## 리그는 주입받는다(CharacterRig 계약만 — 구현 클래스 이름을 모른다, §9.1 N-A16). 위치·방향은 리그 밖 트윈(루트 모션 금지):
## 이 노드 = 칸 윗면 자리, Body(자식) = 방향(yaw), 리그는 Body 아래. turn은 리그가 뛰기·기울기만 하고 90° 회전은 Body를 트윈(§9.1 N-A03).
## 방향 표시(GAME_DESIGN §3.2 D4·D5, UI_UX_SPEC §4.7): 발밑 0.02 m V자 화살표(월드 accent 색, α 0.7) — 가려져도 보이게 깊이 검사 없이
## 맨 위(no_depth_test + render_priority 높음), Body와 함께 돈다. 회전 순간 원호 화살표 0.3 s(왼쪽 = 반시계, 오른쪽 = 시계). top_down에서도 보인다.

const ARROW_ALPHA: float = 0.7
const ARROW_LIFT: float = 0.02
const ARROW_PRIORITY: int = 100          # 투명 패스에서 가장 나중(맨 위)
const TURN_ARC_SEC: float = 0.3

var _body: Node3D = null
var _rig: CharacterRig = null
var _arrow: MeshInstance3D = null
var _arc: MeshInstance3D = null
var _arrow_material: StandardMaterial3D = null


func _init() -> void:
	name = "ActorView"
	_body = Node3D.new()
	_body.name = "Body"
	add_child(_body)


## 방향 글자(N·E·S·W) → Body yaw(라디안). N = −Z(Godot 정면) = 0, 시계 방향으로 E = −π/2 …(Dir 규약 — D-025)
static func facing_yaw(code: String) -> float:
	var i: int = Dir.CODES.find(code)
	return -float(maxi(i, 0)) * PI * 0.5


## 리그를 넣는다(있던 리그는 뺀다 — 해제는 호출자 몫이 아니라 여기서 free)
func set_rig(rig: CharacterRig) -> void:
	if _rig != null and is_instance_valid(_rig) and _rig != rig:
		_body.remove_child(_rig)
		_rig.queue_free()
	_rig = rig
	if _rig != null and _rig.get_parent() == null:
		_body.add_child(_rig)


func get_rig() -> CharacterRig:
	return _rig


func get_body() -> Node3D:
	return _body


## 방향 화살표·회전 궤적을 만든다(색 = 월드 accent)
func build_markers(library: ProceduralAssetLibrary, accent: Color) -> void:
	for old: MeshInstance3D in [_arrow, _arc]:
		if old != null and is_instance_valid(old):
			old.get_parent().remove_child(old)
			old.free()
	_arrow_material = StandardMaterial3D.new()
	_arrow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_arrow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_arrow_material.no_depth_test = true
	_arrow_material.render_priority = ARROW_PRIORITY
	_arrow_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_arrow_material.albedo_color = Color(accent.lerp(Color.WHITE, 0.22), ARROW_ALPHA)
	_arrow_material.vertex_color_use_as_albedo = true               # (D-193) 짙은 테(piece_arrow의 정점 색) — 밝은 타일 위에서도 읽힌다
	_arrow_material.vertex_color_is_srgb = true
	_arrow = MeshInstance3D.new()
	_arrow.name = "FacingArrow"
	_arrow.mesh = library.build_mesh(&"piece_arrow")
	_arrow.material_override = _arrow_material
	_arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arrow.position = Vector3(0.0, ARROW_LIFT, 0.0)
	_body.add_child(_arrow)
	_arc = MeshInstance3D.new()
	_arc.name = "TurnArc"
	_arc.mesh = library.build_mesh(&"piece_turn_arc")
	_arc.material_override = _arrow_material
	_arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arc.position = Vector3(0.0, ARROW_LIFT, 0.0)
	_arc.visible = false
	add_child(_arc)        # Body 밖 — 도는 동안 제자리에 그려진다


func get_arrow() -> MeshInstance3D:
	return _arrow


func get_turn_arc() -> MeshInstance3D:
	return _arc


## 즉시 놓기(sync_to·처음)
func place(at: Vector3, facing: String) -> void:
	position = at
	_body.rotation = Vector3(0.0, facing_yaw(facing), 0.0)
	_body.position = Vector3.ZERO
	if _arc != null:
		_arc.visible = false


func get_yaw() -> float:
	return _body.rotation.y


## 회전 궤적을 delay부터 TURN_ARC_SEC 동안 보인다(turn = &"left" → 반시계 = x 뒤집기)
func tween_turn_arc(tw: Tween, delay: float, turn: StringName, from_yaw: float) -> void:
	if _arc == null:
		return
	var mirror: float = -1.0 if turn == &"left" else 1.0
	tw.tween_callback(_show_arc.bind(true, mirror, from_yaw)).set_delay(delay)
	tw.tween_callback(_show_arc.bind(false, mirror, from_yaw)).set_delay(delay + TURN_ARC_SEC)


func _show_arc(on: bool, mirror: float, yaw: float) -> void:
	if not is_instance_valid(_arc):
		return
	_arc.visible = on
	_arc.rotation = Vector3(0.0, yaw, 0.0)
	_arc.scale = Vector3(mirror, 1.0, 1.0)
