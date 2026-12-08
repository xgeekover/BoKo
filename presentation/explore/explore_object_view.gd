class_name ExploreObjectView
extends Node3D
## 허브의 상호작용 물체 하나(게시판·상자·스위치 같은 것 — 움직이지 않는다). 몸(LAYER_WORLD 상자) + Interactable + 골라졌을 때 위 표시.
## 겉모양은 자리 표시 상자(시험 허브 — 소품 메시는 P2-A 생성기·P2-D 연결). 반응은 interacted(target_id) 신호뿐(허브가 받는다).

signal interacted(target_id: StringName)

@export var target_id: StringName = &""
@export var size: Vector3 = Vector3(1.2, 1.0, 0.3)
@export var color: Color = Color("#C68B59")
## (P4-H) 모듈 허브의 게시판·정거장처럼 모양·충돌을 허브 소품(HubProps)이 이미 그린 자리 — false면 자리 표시 몸(상자·충돌)을 만들지 않고
## 상호작용 영역 + 골라졌을 때 위 표시만. 기본 true(시험 허브 그대로)
@export var with_body: bool = true
## 상호작용 영역 반지름(Interactable.radius — InteractionArea와 겹쳐야 후보가 된다)
@export var interact_radius: float = 0.6

var _interactable: Interactable = null
var _cue: MeshInstance3D = null
var activations: int = 0


func _ready() -> void:
	if with_body:
		_build_body()
	_interactable = Interactable.new()
	_interactable.name = "Use"
	_interactable.target_id = target_id
	_interactable.kind = &"object"
	_interactable.radius = interact_radius
	_interactable.position = Vector3(0.0, size.y * 0.5, 0.0)
	_interactable.interacted.connect(_on_interacted)
	_interactable.focus_changed.connect(_on_focus_changed)
	add_child(_interactable)
	_cue = MeshInstance3D.new()
	_cue.name = "FocusCue"
	var prism := PrismMesh.new()
	prism.size = Vector3(0.28, 0.28, 0.08)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color("#FFC93C")
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	prism.material = cmat
	_cue.mesh = prism
	_cue.rotation_degrees = Vector3(180.0, 0.0, 0.0)
	_cue.position = Vector3(0.0, size.y + 0.45, 0.0)
	_cue.visible = false
	add_child(_cue)


func _build_body() -> void:
	var body := StaticBody3D.new()
	body.name = "Body"
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = Vector3(0.0, size.y * 0.5, 0.0)
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	bm.material = mat
	mesh.mesh = bm
	mesh.position = shape.position
	body.add_child(mesh)
	add_child(body)


func get_interactable() -> Interactable:
	return _interactable


func is_focused() -> bool:
	return _interactable != null and _interactable.is_focused()


func _on_interacted(_by: Node3D) -> void:
	activations += 1
	interacted.emit(target_id)


func _on_focus_changed(focused: bool) -> void:
	_cue.visible = focused
