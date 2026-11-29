class_name InteractionArea
extends Area3D
## 플레이어 둘레의 상호작용 감지 영역(PlayerController 자식). 겹친 Interactable 가운데 **하나**를 고른다:
## 수평 거리 ≤ 1.6 m · 정면 ±60°(GAME_DESIGN §4.1.2) · 높이 차 ≤ 1.5 m, 그중 가장 가까운 것(같으면 정면에 가까운 것).
## 고른 대상이 바뀌면 target_changed(id) — &"" = 없음. 고르는 규칙은 pick()(순수 함수 — 단위 테스트 대상).

signal target_changed(target_id: StringName)

const SENSE_RADIUS: float = 2.4    # 겹침 감지 반지름(INTERACT_DISTANCE + 대상 모양 반지름 여유)

var _current: Interactable = null


func _init() -> void:
	monitoring = true
	monitorable = false
	collision_layer = 0
	collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_INTERACT)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = SENSE_RADIUS
	shape.shape = sphere
	add_child(shape)


func get_target() -> Interactable:
	if _current != null and not is_instance_valid(_current):
		_current = null
	return _current


func get_target_id() -> StringName:
	var t: Interactable = get_target()
	return t.target_id if t != null else &""


## 매 물리 프레임(PlayerController). origin = 몸 가운데, forward = 바라보는 수평 방향
func refresh(origin: Vector3, forward: Vector3) -> void:
	var candidates: Array[Dictionary] = []
	var by_id: Dictionary = {}
	if monitoring:
		for a: Area3D in get_overlapping_areas():
			var it := a as Interactable
			if it == null or it.target_id == &"" or not it.is_visible_in_tree():
				continue
			candidates.append({"id": it.target_id, "position": it.global_position})
			by_id[it.target_id] = it
	var chosen_id: StringName = pick(origin, forward, candidates, get_target_id())
	var chosen: Interactable = by_id.get(chosen_id, null) as Interactable
	_set_current(chosen)


## 대상 없이 비우기(입력 끔·낙하 중)
func clear() -> void:
	_set_current(null)


func _set_current(chosen: Interactable) -> void:
	var before: Interactable = get_target()
	if chosen == before:
		return
	if before != null:
		before.set_focused(false)
	_current = chosen
	if chosen != null:
		chosen.set_focused(true)
	target_changed.emit(chosen.target_id if chosen != null else &"")


## candidates: [{"id": StringName, "position": Vector3}]. current_id는 조금 더 멀어도 유지(깜빡임 방지 — INTERACT_KEEP_BONUS)
static func pick(origin: Vector3, forward: Vector3, candidates: Array[Dictionary], current_id: StringName = &"") -> StringName:
	var best_id: StringName = &""
	var best_dist: float = INF
	var best_angle: float = INF
	var fwd := Vector3(forward.x, 0.0, forward.z)
	if fwd.length_squared() < 1e-6:
		fwd = Vector3.FORWARD
	fwd = fwd.normalized()
	for c: Dictionary in candidates:
		var id: StringName = c["id"]
		var pos: Vector3 = c["position"]
		var flat := Vector3(pos.x - origin.x, 0.0, pos.z - origin.z)
		var dist: float = flat.length()
		var limit: float = PlayerTuning.INTERACT_DISTANCE + (PlayerTuning.INTERACT_KEEP_BONUS if id == current_id else 0.0)
		if dist > limit or absf(pos.y - origin.y) > PlayerTuning.INTERACT_MAX_HEIGHT_DIFF:
			continue
		var angle: float = 0.0
		if dist > 0.05:
			angle = rad_to_deg(fwd.angle_to(flat / dist))
		if angle > PlayerTuning.INTERACT_HALF_ANGLE_DEG:
			continue
		if dist < best_dist - 0.01 or (absf(dist - best_dist) <= 0.01 and angle < best_angle):
			best_id = id
			best_dist = dist
			best_angle = angle
	return best_id
