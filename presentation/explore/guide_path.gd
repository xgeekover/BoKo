class_name GuidePath
extends RefCounted
## (P6-EX — RB-12 · BUG-0022 "허브 길 안내 곡선", WF-04 "길 안내 반짝이 길의 곡선 다듬기 = P6") 길 안내 점 길 계산.
## P4의 직선 점선은 집·바위·울타리 위로 곧장 지나갔다. 여기서는:
##   ① plan — 보코 발 → 목표로 한 걸음(step)씩 나아가되, 걸음마다 probe(a, b)로 "걸을 수 있나"를 묻는다(허브 = 물리 광선: 땅 있음 ·
##      기울기 ≤ 46° · 높이 차 ≤ MAX_RISE · 무릎 높이 사이에 지형·소품·경계 없음). 막히면 목표 방향에서 DEFLECT_DEG씩 꺾어 본다 — 처음 막히면
##      양쪽을 번갈아(덜 꺾는 쪽), 그 뒤로는 **그 한쪽으로만**(벽을 따라 한 방향으로 돈다 — 양쪽을 오가며 제자리걸음하지 않게) · 곧게 갈 수 있으면
##      다시 처음처럼. 어느 쪽도 막히면 거기서 멈춘다. 목표 stop_short 안이면 끝.
##   ② smooth — 꺾인 점을 Chaikin 모서리 깎기로(양 끝 그대로) ③ resample — 곡선을 따라 같은 간격 점(상한 max_points).
## 내비게이션 메시는 쓰지 않는다(ARCHITECTURE U-UX-15 결정 전 — 메모 N-EX-05). 물(연못)처럼 충돌이 없는 곳은 가려내지 못한다.
## probe = func(a: Vector3, b: Vector3) -> Dictionary {ok: bool, y: float(b 자리 땅 높이)} — 시험은 가짜 probe를 준다.

const DEFLECT_DEG: float = 25.0
const SWEEP_STEPS: int = 7            # 한쪽으로 25°씩 175°까지
const SMOOTH_ITERATIONS: int = 2
const MAX_RISE: float = 0.6           # 한 걸음 높이 차 상한(m) — 계단 한 단 0.3 + 완만한 비탈
const MIN_NORMAL_Y: float = 0.69      # cos 46°(PlayerTuning floor_max_angle과 같은 뜻)
const KNEE: float = 0.5               # 장애물 광선 높이(발 위 m)
const PROBE_UP: float = 1.2
const PROBE_DOWN: float = 2.5


## ① 걸을 수 있는 꺾은 선(처음 = from). 막혀 한 걸음도 못 나가면 [from]만
static func plan(from: Vector3, to: Vector3, step: float, stop_short: float, max_steps: int, probe: Callable) -> PackedVector3Array:
	var pts := PackedVector3Array([from])
	var cur: Vector3 = from
	var side: float = 0.0             # 0 = 곧게 가는 중 · ±1 = 그쪽으로 벽을 따라 도는 중
	for _i: int in range(max_steps):
		var flat := Vector3(to.x - cur.x, 0.0, to.z - cur.z)
		var dist: float = flat.length()
		if dist <= stop_short:
			break
		var heading: Vector3 = flat / dist
		var length: float = minf(step, dist)
		var angles := PackedFloat32Array([0.0])
		angles.append_array(sweep_angles(side))
		var moved: bool = false
		for angle: float in angles:
			var cand: Vector3 = cur + heading.rotated(Vector3.UP, deg_to_rad(angle)) * length
			var r: Dictionary = probe.call(cur, cand)
			if not bool(r.get("ok", false)):
				continue
			cand.y = float(r.get("y", cand.y))
			side = 0.0 if angle == 0.0 else signf(angle)
			pts.append(cand)
			cur = cand
			moved = true
			break
		if not moved:
			break
	return pts


## 막혔을 때 해 볼 꺾임(도) 차례: side 0 = 양쪽을 번갈아(+25 −25 +50 −50 …) · ±1 = 그쪽만(±25 ±50 … ±175)
static func sweep_angles(side: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for n: int in range(1, SWEEP_STEPS + 1):
		var a: float = DEFLECT_DEG * float(n)
		if side == 0.0:
			out.append(a)
			out.append(-a)
		else:
			out.append(a * signf(side))
	return out


## ② Chaikin 모서리 깎기 — 양 끝은 그대로, y도 같이 섞는다
static func smooth(points: PackedVector3Array, iterations: int = SMOOTH_ITERATIONS) -> PackedVector3Array:
	var cur: PackedVector3Array = points
	for _it: int in range(iterations):
		if cur.size() < 3:
			return cur
		var nxt := PackedVector3Array([cur[0]])
		for i: int in range(cur.size() - 1):
			var a: Vector3 = cur[i]
			var b: Vector3 = cur[i + 1]
			nxt.append(a.lerp(b, 0.25))
			nxt.append(a.lerp(b, 0.75))
		nxt.append(cur[cur.size() - 1])
		cur = nxt
	return cur


## ③ 선을 따라 spacing마다 점(처음 자리 빼고 · 마지막 반 칸 안은 빼고), 많아야 max_points
static func resample(points: PackedVector3Array, spacing: float, max_points: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	if points.size() < 2 or spacing <= 0.0:
		return out
	var total: float = length_of(points)
	var want: float = spacing
	var walked: float = 0.0
	for i: int in range(points.size() - 1):
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var seg: float = Vector2(b.x - a.x, b.z - a.z).length()
		while seg > 1e-6 and want <= walked + seg and want <= total - spacing * 0.5 and out.size() < max_points:
			out.append(a.lerp(b, (want - walked) / seg))
			want += spacing
		walked += seg
	return out


## 수평 길이 합
static func length_of(points: PackedVector3Array) -> float:
	var total: float = 0.0
	for i: int in range(points.size() - 1):
		total += Vector2(points[i + 1].x - points[i].x, points[i + 1].z - points[i].z).length()
	return total


## 물리 probe(허브가 쓴다): b 자리 땅(LAYER_WORLD 아래 광선)이 있고 기울기·높이 차가 걸을 만하고, a→b 무릎 높이 사이에
## 지형·소품(LAYER_WORLD)·경계(LAYER_BOUNDARY)가 없으면 {ok: true, y}
static func physics_probe(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> Dictionary:
	if space == null:
		return {"ok": false}
	var q := PhysicsRayQueryParameters3D.create(Vector3(b.x, a.y + PROBE_UP, b.z), Vector3(b.x, a.y - PROBE_DOWN, b.z))
	q.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return {"ok": false}
	var y: float = (hit["position"] as Vector3).y
	if (hit["normal"] as Vector3).y < MIN_NORMAL_Y or absf(y - a.y) > MAX_RISE:
		return {"ok": false}
	var wall := PhysicsRayQueryParameters3D.create(a + Vector3.UP * KNEE, Vector3(b.x, y + KNEE, b.z))
	wall.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD) | PlayerTuning.bit(PlayerTuning.LAYER_BOUNDARY)
	if not space.intersect_ray(wall).is_empty():
		return {"ok": false}
	return {"ok": true, "y": y}
