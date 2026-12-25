class_name HubLife
extends Node
## 허브의 작은 움직임(그림 다듬기 — D-193): 구름바다가 천천히 돌고 가까운 구름은 느리게 오가며, 먼 섬이 떠 있듯 오르내리고, 깃발 · 풀 · 나무가 바람에 기운다. 분수 물줄기가 살랑인다.
## 비용: 노드 변환 스무 개쯤을 프레임마다 다시 넣을 뿐 — 새 셰이더 · 입자 · 할당 없음. 풀 · 나무는 MultiMesh 노드 하나를 **통째로 기울인다**(땅에 닿는 y = 0은 그대로,
## 높을수록 더 밀린다 — 충돌 노드는 따로라 움직이지 않는다). 움직임 줄이기(set_reduce_motion)면 멈추고 처음 자세로 돌아온다. 트리 일시정지면 함께 멈춘다.

const SPIN: int = 0       # 세로축 돌기(amount = 라디안/초)
const BOB: int = 1        # 오르내리기(amount = m)
const LEAN: int = 2       # 바람에 기울기(amount = 높이 1 m당 밀리는 m)
const FLAP: int = 3       # 깃발: 세로축으로 흔들기 + 기울기(amount = 라디안)
const PULSE: int = 4      # 물줄기: 조금 늘었다 줄었다(amount = 비율)
const DRIFT: int = 5      # 세로축으로 느리게 갔다 오기(amount = 라디안) — 섬 가까운 구름(한 바퀴 돌면 전망섬을 덮는다)

var _nodes: Array[Node3D] = []
var _rest: Array[Transform3D] = []
var _kind: PackedInt32Array = PackedInt32Array()
var _amount: PackedFloat32Array = PackedFloat32Array()
var _speed: PackedFloat32Array = PackedFloat32Array()
var _phase: PackedFloat32Array = PackedFloat32Array()
var _time: float = 0.0


func add(node: Node3D, kind: int, amount: float, speed: float = 1.0) -> void:
	if node == null:
		return
	_nodes.append(node)
	_rest.append(node.transform)
	_kind.append(kind)
	_amount.append(amount)
	_speed.append(speed)
	_phase.append(float(_nodes.size()) * 1.7)


func count() -> int:
	return _nodes.size()


func set_reduce_motion(on: bool) -> void:
	set_process(not on)
	if on:
		_time = 0.0
		for i: int in range(_nodes.size()):
			if is_instance_valid(_nodes[i]):
				_nodes[i].transform = _rest[i]


func _process(delta: float) -> void:
	_time += delta
	for i: int in range(_nodes.size()):
		var node: Node3D = _nodes[i]
		if not is_instance_valid(node) or not node.is_visible_in_tree():
			continue
		var xf: Transform3D = _rest[i]
		var wave: float = sin(_time * _speed[i] + _phase[i])
		match _kind[i]:
			SPIN:
				xf.basis = Basis(Vector3.UP, _time * _amount[i]) * xf.basis
				xf.origin = xf.origin.rotated(Vector3.UP, _time * _amount[i])
			DRIFT:
				xf.basis = Basis(Vector3.UP, wave * _amount[i]) * xf.basis
				xf.origin = xf.origin.rotated(Vector3.UP, wave * _amount[i])
			BOB:
				xf.origin.y += wave * _amount[i]
			LEAN:
				var gust: float = _amount[i] * (0.55 + wave * 0.6 + 0.25 * sin(_time * _speed[i] * 2.3 + _phase[i]))
				xf.basis.y += Vector3(gust, 0.0, -gust * 0.45)
			FLAP:
				xf.basis = xf.basis * Basis(Vector3.UP, (wave + 0.35 * sin(_time * _speed[i] * 2.7)) * _amount[i])
			PULSE:
				xf.basis = xf.basis.scaled(Vector3(1.0 + wave * _amount[i], 1.0 - wave * _amount[i] * 0.4, 1.0 + wave * _amount[i]))
		node.transform = xf
