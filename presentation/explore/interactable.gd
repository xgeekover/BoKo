class_name Interactable
extends Area3D
## 상호작용 대상 하나(NPC·게시판·물체). PlayerController의 InteractionArea가 이 영역을 찾아 가장 가까운 하나를 고른다.
## 층 = PlayerTuning.LAYER_INTERACT(감시는 하지 않고 감시당하기만). 대상의 위치 = 이 노드의 전역 위치(대상 몸 가운데에 둔다).
## 반응(NPC가 돌아보기 등)은 주인이 interacted 신호로 한다 — 이 노드는 고르기·알리기만.

signal interacted(by: Node3D)
signal focus_changed(focused: bool)

@export var target_id: StringName = &""
@export var kind: StringName = &"object"      # &"npc" | &"object"
@export var radius: float = 0.6               # 감지 모양 반지름(InteractionArea와 겹쳐야 후보가 된다)

var _focused: bool = false


func _init() -> void:
	monitoring = false
	monitorable = true
	collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_INTERACT)
	collision_mask = 0


func _ready() -> void:
	if get_child_count() == 0:
		var shape := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = radius
		shape.shape = sphere
		add_child(shape)


func is_focused() -> bool:
	return _focused


func set_focused(value: bool) -> void:
	if value == _focused:
		return
	_focused = value
	focus_changed.emit(value)


## PlayerController가 상호작용 키 때 부른다
func activate(by: Node3D) -> void:
	interacted.emit(by)
