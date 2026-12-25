class_name LowPolyTerrain
extends RefCounted
## 섬 지형 조각 생성기(GAME_DESIGN §9.1 A3·A4): 떠 있는 섬(윗면 잔디 + 흙 옆면 + 거꾸로 된 바위 뿌리), 언덕, 보드 타일 1칸.
## 윗면은 평평한 y = 0(걷는 면 — 충돌은 탐험 쪽 프리미티브가 맡는다, PHASE2_PLAN P2-B). 면마다 밝기를 조금씩 달리해 로우폴리 면이 보이게.
## 원점 = 윗면 가운데. 결정적(같은 variant = 같은 메시).


## 허브 섬(지름 약 48 m — GAME_DESIGN §4.1.1): 둘레 40점
static func island_hub(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	return island(p, 24.0, 40, 11.0, variant)


## 작은 떠 있는 섬(장식·월드맵 축소 모델용, 지름 약 6 m)
static func island_chunk(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	return island(p, 3.0, 12, 2.6, variant)


## 떠 있는 섬: radius(m) · 둘레 점 수 sides · 뿌리 깊이 depth.
## (D-193) 윗면 = 흔든 격자점의 들로네 삼각형(바큇살 없음 — 격자라 점 고르기가 O(n)). 풀 색은 낮은 주파수 얼룩 셋으로 섞고, 가장자리로 갈수록
## 마른 풀 → 모래빛. 옆면 = 늘어진 풀 끝(들쭉날쭉) → 흙 두 겹 → 아래로 좁아지는 바위(밑으로 갈수록 하늘빛 그늘). 윗면은 그대로 평평한 y = 0
static func island(p: LowPolyPalette, radius: float, sides: int, depth: float, variant: int) -> LowPolyMeshBuilder:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1201 * 7919 + variant * 104729 + sides
	var b := LowPolyMeshBuilder.new()
	var n: int = maxi(sides, 6)
	var outline := PackedVector3Array()
	for i: int in range(n):
		var ang: float = TAU * float(i) / float(n) + rng.randf_range(-0.25, 0.25) * TAU / float(n)
		var r: float = radius * rng.randf_range(0.9, 1.0)
		outline.append(Vector3(cos(ang) * r, 0.0, sin(ang) * r))
	_island_top(b, p, outline, radius, rng, variant)
	_island_sides(b, p, outline, radius, depth, rng)
	return b


static func _island_top(b: LowPolyMeshBuilder, p: LowPolyPalette, outline: PackedVector3Array, radius: float, rng: RandomNumberGenerator, variant: int) -> void:
	var n: int = outline.size()
	var poly := PackedVector2Array()
	for q: Vector3 in outline:
		poly.append(Vector2(q.x, q.z))
	var pts := PackedVector2Array()
	var steps: int = 3 if radius > 8.0 else 1                 # 둘레를 잘게 — 가장자리 띠가 고르게
	for i: int in range(n):
		for k: int in range(steps):
			pts.append(poly[i].lerp(poly[(i + 1) % n], float(k) / float(steps)))
	var cell: float = clampf(radius * 0.16, 0.55, 1.75)
	var cells: int = int(ceilf(radius / cell))
	for gx: int in range(-cells, cells + 1):
		for gz: int in range(-cells, cells + 1):
			var at := Vector2((float(gx) + 0.5 * float(absi(gz) % 2)) * cell, float(gz) * cell * 0.88)
			at += Vector2(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3)) * cell
			if Geometry2D.is_point_in_polygon(at * (1.0 + 0.55 * cell / radius), poly):
				pts.append(at)
	var patch := FastNoiseLite.new()
	patch.seed = 73 + variant
	patch.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	patch.frequency = 0.075 if radius > 8.0 else 0.22
	patch.fractal_octaves = 2
	var tri: PackedInt32Array = Geometry2D.triangulate_delaunay(pts)
	for k: int in range(0, tri.size(), 3):
		var a: Vector2 = pts[tri[k]]
		var c: Vector2 = pts[tri[k + 1]]
		var d: Vector2 = pts[tri[k + 2]]
		var mid: Vector2 = (a + c + d) / 3.0
		if not Geometry2D.is_point_in_polygon(mid, poly):
			continue
		var edge: float = mid.length() / (radius * 0.95)
		b.color = _tone(ground_color(p, patch.get_noise_2dv(mid), edge), rng, 0.022)
		b.add_triangle_facing(Vector3(a.x, 0.0, a.y), Vector3(c.x, 0.0, c.y), Vector3(d.x, 0.0, d.y), Vector3.UP)


## 땅 색: noise(-1~1)로 짙은 풀 ↔ 밝은 풀, edge(0 가운데 ~ 1 가장자리)로 마른 풀 → 모래빛
static func ground_color(p: LowPolyPalette, noise: float, edge: float) -> Color:
	var c: Color = p.grass_deep().lerp(p.grass_sun(), smoothstep(-0.42, 0.42, noise))
	return c.lerp(p.grass_dry(), smoothstep(0.80, 0.97, edge) * 0.85)


static func _island_sides(b: LowPolyMeshBuilder, p: LowPolyPalette, outline: PackedVector3Array, radius: float, depth: float, rng: RandomNumberGenerator) -> void:
	var n: int = outline.size()
	var big: float = clampf(radius / 24.0, 0.3, 1.0)
	# 풀 끝: 바깥으로 살짝 나왔다가 들쭉날쭉 늘어진다
	var lip := PackedVector3Array()
	var soil := PackedVector3Array()
	var clay := PackedVector3Array()
	var base := PackedVector3Array()
	for i: int in range(n):
		var q: Vector3 = outline[i]
		lip.append(Vector3(q.x * 1.012, -rng.randf_range(0.22, 0.62) * lerpf(0.7, 1.0, big), q.z * 1.012))
		soil.append(Vector3(q.x * 0.975, -0.35 * big, q.z * 0.975))
		clay.append(Vector3(q.x * 0.955, -1.15 * lerpf(0.75, 1.0, big), q.z * 0.955))
		base.append(Vector3(q.x * 0.90, -2.0 * lerpf(0.7, 1.0, big), q.z * 0.90))
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = (outline[i] + outline[j]) * 0.5
		var tip: Vector3 = (lip[i] + lip[j]) * 0.5 + Vector3(0.0, rng.randf_range(-0.25, 0.12) * big, 0.0)
		b.color = _tone(p.grass_deep(), rng)
		b.add_quad_facing([outline[i], outline[j], lip[j], lip[i]], out)
		b.add_triangle_facing(lip[i], lip[j], tip, out)
		b.color = _tone(p.dirt(), rng)
		b.add_quad_facing([soil[i], soil[j], clay[j], clay[i]], out)
		b.color = _tone(p.dirt().darkened(0.14), rng)
		b.add_quad_facing([clay[i], clay[j], base[j], base[i]], out)
	# 바위 뿌리: 고리 넷으로 좁아지다 끝점 셋(들쭉날쭉한 역피라미드) — 아래로 갈수록 그늘빛
	var from: int = b.vertex_count()
	var prev: PackedVector3Array = base
	var top_y: float = base[0].y
	var levels: Array[Vector2] = [Vector2(0.80, 0.20), Vector2(0.60, 0.44), Vector2(0.38, 0.68), Vector2(0.17, 0.90)]
	for lv: Vector2 in levels:
		var ring := PackedVector3Array()
		for i: int in range(n):
			var bulge: float = 1.0 + 0.16 * sin(float(i) * 2.7 + lv.y * 9.0)
			var q: Vector3 = outline[i] * lv.x * bulge * rng.randf_range(0.88, 1.08)
			q.y = top_y - depth * lv.y * (1.0 + 0.16 * cos(float(i) * 1.9)) * rng.randf_range(0.92, 1.06)
			ring.append(q)
		for i: int in range(n):
			var j: int = (i + 1) % n
			var mid: Vector3 = (prev[i] + prev[j] + ring[i] + ring[j]) * 0.25
			mid.y = 0.0
			var facing: Vector3 = mid + Vector3(0.0, -0.4 * mid.length(), 0.0)
			b.color = _tone(p.rock() if (i + int(lv.y * 10.0)) % 3 != 0 else p.rock_dark(), rng, 0.06)
			b.add_triangle_facing(prev[i], prev[j], ring[i], facing)
			b.color = _tone(p.rock(), rng, 0.06)
			b.add_triangle_facing(prev[j], ring[j], ring[i], facing)
		prev = ring
	var tip_y: float = top_y - depth * 1.12
	var point := Vector3(rng.randf_range(-0.05, 0.05) * radius, tip_y, rng.randf_range(-0.05, 0.05) * radius)
	for i: int in range(n):
		var j: int = (i + 1) % n
		b.color = _tone(p.rock_dark(), rng)
		b.add_triangle_facing(prev[i], prev[j], point, ((prev[i] + prev[j]) * 0.5 - point).normalized() * 0.3 + Vector3.DOWN)
	b.grade_height(from, tip_y, top_y, SceneLook.root_shade(p), Color.WHITE)


## 낮은 언덕(윗면 평평 — 걸어 올라갈 수 있는 1 m 단): 밑 반지름 4 · 윗 반지름 2.6.
## (D-193) 비탈을 두 띠로 나눠 색이 부드럽게 넘어가고, 윗면은 땅과 같은 풀 얼룩. **걷는 모양은 그대로**(윗면 y = 1, 비탈 기울기 같음)
static func hill(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1303 * 7919 + variant * 104729
	var b := LowPolyMeshBuilder.new()
	var n: int = 16
	var bottom := PackedVector3Array()
	var mid := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in range(n):
		var ang: float = TAU * float(i) / float(n)
		var k: float = rng.randf_range(0.93, 1.04)
		bottom.append(Vector3(cos(ang) * 4.0 * k, 0.0, sin(ang) * 4.0 * k))
		mid.append(Vector3(cos(ang) * 3.3 * k, 0.5, sin(ang) * 3.3 * k))
		top.append(Vector3(cos(ang) * 2.6 * k, 1.0, sin(ang) * 2.6 * k))
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = (bottom[i] + bottom[j]) * 0.5 + Vector3(0.0, 2.0, 0.0)
		b.color = _tone(p.grass_deep().darkened(0.06), rng, 0.03)
		b.add_triangle_facing(bottom[i], bottom[j], mid[i], out)
		b.color = _tone(p.grass_deep(), rng, 0.03)
		b.add_triangle_facing(bottom[j], mid[j], mid[i], out)
		b.color = _tone(p.grass_deep().lerp(p.grass_sun(), 0.35), rng, 0.03)
		b.add_quad_facing([mid[i], mid[j], top[j], top[i]], out)
	for i: int in range(n):
		b.color = _tone(p.grass_deep().lerp(p.grass_sun(), 0.7), rng, 0.03)
		b.add_triangle_facing(top[i], top[(i + 1) % n], Vector3(0.0, 1.0, 0.0), Vector3.UP)
	return b


## 보드 타일 1칸(0.96 m 윗면 + 0.04 m 틈 = 칸 1 m, GAME_DESIGN §9.1 A4): 윗면·모서리 깎기 잔디, 테두리 잔디 띠, 흙 옆면.
## 높이 height(기본 0.5 m = 높이 한 단). 삼각형 = 윗면 2 + 깎기 8 + 모서리 4+4 + 잔디 띠 8 + 흙 8 + 밑면 2 = 36.
static func tile_block(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	return tile(p.grass(), p.dirt(), 0.96, 0.5, 0.04)


static func tile(top_color: Color, side_color: Color, size: float, height: float, bevel: float) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var h: float = size * 0.5
	var i: float = h - bevel
	var lip_y: float = -bevel - 0.08
	var corners: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	var top_pts := PackedVector3Array()
	var edge_pts := PackedVector3Array()   # 각 변의 바깥 위 모서리 점 2개씩(변 순서)
	for c: Vector2 in corners:
		top_pts.append(Vector3(c.x * i, 0.0, c.y * i))
	b.color = top_color
	b.add_fan_facing(top_pts, Vector3.UP)
	for k: int in range(4):
		var c0: Vector2 = corners[k]
		var c1: Vector2 = corners[(k + 1) % 4]
		var d: Vector2 = (c0 + c1) * 0.5   # 변의 바깥 방향(축)
		var o0 := Vector3(c0.x * i + d.x * bevel, -bevel, c0.y * i + d.y * bevel)
		var o1 := Vector3(c1.x * i + d.x * bevel, -bevel, c1.y * i + d.y * bevel)
		edge_pts.append(o0)
		edge_pts.append(o1)
		b.add_quad_facing([top_pts[k], top_pts[(k + 1) % 4], o1, o0], Vector3(d.x, 1.0, d.y))
	# 꼭짓점 삼각형(깎은 두 변 사이)
	for k: int in range(4):
		var prev_end: Vector3 = edge_pts[((k + 3) % 4) * 2 + 1]
		var next_start: Vector3 = edge_pts[k * 2]
		var c: Vector2 = corners[k]
		b.add_triangle_facing(top_pts[k], prev_end, next_start, Vector3(c.x, 1.0, c.y))
		# 옆면 꼭대기 모서리 점과 이어 틈을 막는 작은 삼각형
		b.add_triangle_facing(prev_end, Vector3(c.x * h, -bevel, c.y * h), next_start, Vector3.UP)
	# 옆면: 바깥 경계는 8각형(깎은 모서리 포함) — 단순하게 4변 사각형 + 모서리 깎은 면은 위 삼각형이 덮는다
	for k: int in range(4):
		var c0: Vector2 = corners[k]
		var c1: Vector2 = corners[(k + 1) % 4]
		var d: Vector2 = (c0 + c1) * 0.5
		var a0: Vector3 = edge_pts[k * 2]
		var a1: Vector3 = edge_pts[k * 2 + 1]
		# 모서리까지 넓혀 틈이 없게
		var w0 := Vector3(c0.x * h, a0.y, c0.y * h)
		var w1 := Vector3(c1.x * h, a1.y, c1.y * h)
		var out := Vector3(d.x, 0.0, d.y)
		b.color = top_color.darkened(0.06)
		b.add_quad_facing([w0, w1, Vector3(w1.x, lip_y, w1.z), Vector3(w0.x, lip_y, w0.z)], out)
		b.color = side_color
		b.add_quad_facing([Vector3(w0.x, lip_y, w0.z), Vector3(w1.x, lip_y, w1.z), Vector3(w1.x, -height, w1.z),
				Vector3(w0.x, -height, w0.z)], out)
	b.color = side_color.darkened(0.2)
	var bottom := PackedVector3Array()
	for c: Vector2 in corners:
		bottom.append(Vector3(c.x * h, -height, c.y * h))
	b.add_fan_facing(bottom, Vector3.DOWN)
	return b


static func _offset_ring(ring: PackedVector3Array, scale_xz: float, y: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for q: Vector3 in ring:
		out.append(Vector3(q.x * scale_xz, y, q.z * scale_xz))
	return out


static func _tone(c: Color, rng: RandomNumberGenerator, amount: float = 0.05) -> Color:
	var t: float = rng.randf_range(-amount, amount)
	return c.lightened(t) if t > 0.0 else c.darkened(-t)
