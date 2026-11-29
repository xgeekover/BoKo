class_name ExploreLocomotion
extends RefCounted
## 탐험 이동 계산(순수 함수 — 노드·물리 없음, 단위 테스트 대상). PlayerController가 매 물리 프레임 부른다.
## 좌표: 입력 벡터 Vector2(x = 오른쪽 +, y = 뒤 +)(InputManager.get_move_vector — Input.get_vector 규약), 3D는 Godot 정면 -Z(D-025 N = -Z).
## 카메라 기준 이동: 화면 위쪽 = 카메라가 바라보는 수평 방향. view_yaw = 카메라 기준 yaw(라디안, 0 = -Z를 봄).


## 입력 벡터 → 카메라 기준 세계 수평 방향(길이 = 입력 세기 0~1, 데드존 아래는 0)
static func world_direction(move: Vector2, view_yaw: float) -> Vector3:
	var strength: float = minf(move.length(), 1.0)
	if strength < PlayerTuning.MIN_INPUT_STRENGTH:
		return Vector3.ZERO
	var local := Vector3(move.x, 0.0, move.y).normalized() * strength
	return local.rotated(Vector3.UP, view_yaw)


## 목표 수평 속도(m/s): 입력 세기 × 걷기 속도, 달리기 키 + 세기 충분 → 달리기 속도
static func target_speed(strength: float, run_held: bool) -> float:
	if strength < PlayerTuning.MIN_INPUT_STRENGTH:
		return 0.0
	if run_held and strength >= PlayerTuning.RUN_MIN_STRENGTH:
		return PlayerTuning.RUN_SPEED
	return PlayerTuning.WALK_SPEED * clampf(strength, 0.0, 1.0)


## 리그 이동 혼합 값(CharacterRig.set_locomotion): 0 = idle, 0~1 = walk(걷기 속도 비율), 1~2 = run
static func speed_ratio(horizontal_speed: float) -> float:
	if horizontal_speed <= PlayerTuning.STOP_SPEED:
		return 0.0
	if horizontal_speed <= PlayerTuning.WALK_SPEED:
		return horizontal_speed / PlayerTuning.WALK_SPEED
	var over: float = (horizontal_speed - PlayerTuning.WALK_SPEED) / (PlayerTuning.RUN_SPEED - PlayerTuning.WALK_SPEED)
	return clampf(1.0 + over, 1.0, 2.0)


## 수평 속도를 목표로 가속·감속(한 프레임). 가속 = 목표가 더 빠를 때, 감속 = 손을 뗐거나 반대 방향
static func approach_velocity(current: Vector3, target: Vector3, on_floor: bool, delta: float) -> Vector3:
	var cur := Vector3(current.x, 0.0, current.z)
	var rate: float
	if not on_floor:
		rate = PlayerTuning.AIR_ACCEL
	elif target.length_squared() < cur.length_squared() or cur.dot(target) < 0.0:
		rate = PlayerTuning.GROUND_DECEL
	else:
		rate = PlayerTuning.GROUND_ACCEL
	return cur.move_toward(target, rate * delta)


## 세계 수평 방향 → yaw(라디안, 0 = -Z를 봄 — Node3D.rotation.y와 같은 규약)
static func yaw_of(direction: Vector3) -> float:
	return atan2(-direction.x, -direction.z)


## yaw → 바라보는 수평 단위 방향
static func facing_of(yaw: float) -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


## 지수 감쇠로 yaw를 목표 쪽으로(가장 짧은 쪽으로 돈다)
static func turn_toward(current_yaw: float, target_yaw: float, rate: float, delta: float) -> float:
	var diff: float = angle_difference(current_yaw, target_yaw)
	return wrapf(current_yaw + diff * (1.0 - exp(-rate * delta)), -PI, PI)


## 멈춰 있는데 입력 방향이 지금 몸 방향과 크게 다르면 제자리 회전(rig `turn`)부터
static func needs_turn_in_place(current_yaw: float, target_yaw: float, horizontal_speed: float) -> bool:
	if horizontal_speed > PlayerTuning.STOP_SPEED:
		return false
	return absf(rad_to_deg(angle_difference(current_yaw, target_yaw))) > PlayerTuning.TURN_IN_PLACE_MIN_DEG


## 제자리 회전 방향 이름(CharacterRig turn params "direction"): 위에서 볼 때 시계 방향 = right(D-025)
static func turn_direction_name(current_yaw: float, target_yaw: float) -> StringName:
	return &"left" if angle_difference(current_yaw, target_yaw) > 0.0 else &"right"


## 수직 속도: 중력·최대 낙하 속도
static func apply_gravity(vertical: float, delta: float) -> float:
	return maxf(vertical - PlayerTuning.GRAVITY * delta, -PlayerTuning.MAX_FALL_SPEED)
