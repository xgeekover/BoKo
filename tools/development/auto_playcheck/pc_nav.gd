extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] 땅(섬 윗면 y = 0) 길 찾기 격자. 칸 CELL m, 칸 가운데 높이 PROBE_Y에 반지름 CLEAR_R
## 구를 놓아 World·NPC 충돌체와 겹치면 막힌 칸(전망대·경사 윗부분·집·턱·좁은 틈 덩어리·나무·바위·NPC·게시판). 열린 가장자리(남·서)에서
## EDGE_MARGIN m 안쪽, 울타리(북·동) FENCE_MARGIN m 안쪽까지만 다닌다(가장자리·울타리로 가는 일은 대본·봇이 따로 키로 한다).
## 길 = AStarGrid2D(대각선은 양옆이 비었을 때만). 전망대 위(높이 > DECK_Y)는 이 격자 밖 — 대본이 경사·계단 길을 따로 쓴다.

const CELL: float = 0.5
const PROBE_Y: float = 0.8
const CLEAR_R: float = 0.45
const EDGE_MARGIN: float = 1.2
const FENCE_MARGIN: float = 0.6

var half: float = 20.0
var n: int = 0
var grid := AStarGrid2D.new()
var walkable_count: int = 0


func build(space: PhysicsDirectSpaceState3D, exclude: Array[RID], island_half: float) -> void:
	half = island_half
	n = int(round(half * 2.0 / CELL))
	grid.region = Rect2i(0, 0, n, n)
	grid.cell_size = Vector2(CELL, CELL)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var q := PhysicsShapeQueryParameters3D.new()
	var sph := SphereShape3D.new()
	sph.radius = CLEAR_R
	q.shape = sph
	q.collision_mask = 1 | 4
	q.exclude = exclude
	walkable_count = 0
	for iz: int in range(n):
		for ix: int in range(n):
			var c: Vector3 = center(Vector2i(ix, iz))
			var ok: bool = c.x > -half + EDGE_MARGIN and c.z < half - EDGE_MARGIN and c.x < half - FENCE_MARGIN and c.z > -half + FENCE_MARGIN
			if ok:
				q.transform = Transform3D(Basis.IDENTITY, Vector3(c.x, PROBE_Y, c.z))
				ok = space.intersect_shape(q, 1).is_empty()
			grid.set_point_solid(Vector2i(ix, iz), not ok)
			if ok:
				walkable_count += 1


func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(clampi(int(floor((p.x + half) / CELL)), 0, n - 1), clampi(int(floor((p.z + half) / CELL)), 0, n - 1))


func center(c: Vector2i) -> Vector3:
	return Vector3(-half + (float(c.x) + 0.5) * CELL, 0.0, -half + (float(c.y) + 0.5) * CELL)


func is_walkable(p: Vector3) -> bool:
	var c: Vector2i = cell_of(p)
	return not grid.is_point_solid(c)


## 가장 가까운 다닐 수 있는 칸(나선 탐색, 최대 radius_cells 칸) — 없으면 (-1, -1)
func nearest_walkable(p: Vector3, radius_cells: int = 12) -> Vector2i:
	var c0: Vector2i = cell_of(p)
	if not grid.is_point_solid(c0):
		return c0
	var best := Vector2i(-1, -1)
	var best_d: float = INF
	for r: int in range(1, radius_cells + 1):
		for dz: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if absi(dx) != r and absi(dz) != r:
					continue
				var c := Vector2i(c0.x + dx, c0.y + dz)
				if c.x < 0 or c.y < 0 or c.x >= n or c.y >= n or grid.is_point_solid(c):
					continue
				var d: float = center(c).distance_to(Vector3(p.x, 0.0, p.z))
				if d < best_d:
					best_d = d
					best = c
		if best.x >= 0:
			return best
	return best


## 수평 길(세계 점 목록, 마지막 = 목표 칸 가운데 대신 목표 그 자체). 못 찾으면 빈 목록
func path(from: Vector3, to: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	var a: Vector2i = nearest_walkable(from)
	var b: Vector2i = nearest_walkable(to)
	if a.x < 0 or b.x < 0:
		return out
	var ids: Array[Vector2i] = grid.get_id_path(a, b)
	for c: Vector2i in ids:
		out.append(center(c))
	if out.is_empty():
		return out
	out[out.size() - 1] = Vector3(to.x, 0.0, to.z)
	return out
