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


## 떠 있는 섬: radius(m) · 둘레 점 수 sides · 뿌리 깊이 depth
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
	# 윗면: 둘레 점 + 안쪽 흩뿌린 점(최소 간격)을 들로네 삼각분할 — 바큇살 무늬 없이 로우폴리 면이 고르게(면마다 밝기 ±)
	var outline2 := PackedVector2Array()
	for q: Vector3 in outline:
		outline2.append(Vector2(q.x, q.z))
	var pts := outline2.duplicate()
	var spacing: float = maxf(radius * 0.19, 0.6)
	var tries: int = 0
	var target: int = int(PI * radius * radius / (spacing * spacing))
	var inner_count: int = 0
	while inner_count < target and tries < target * 40:
		tries += 1
		var cand := Vector2(rng.randf_range(-radius, radius), rng.randf_range(-radius, radius))
		if not Geometry2D.is_point_in_polygon(cand * 1.08, outline2):
			continue
		var ok: bool = true
		for e: Vector2 in pts:
			if e.distance_to(cand) < spacing:
				ok = false
				break
		if ok:
			pts.append(cand)
			inner_count += 1
	var tri: PackedInt32Array = Geometry2D.triangulate_delaunay(pts)
	for k: int in range(0, tri.size(), 3):
		var a: Vector2 = pts[tri[k]]
		var c2: Vector2 = pts[tri[k + 1]]
		var d2: Vector2 = pts[tri[k + 2]]
		if not Geometry2D.is_point_in_polygon((a + c2 + d2) / 3.0, outline2):
			continue
		b.color = _tone(p.grass(), rng)
		b.add_triangle_facing(Vector3(a.x, 0.0, a.y), Vector3(c2.x, 0.0, c2.y), Vector3(d2.x, 0.0, d2.y), Vector3.UP)
	# 옆면: 잔디 테두리 → 흙 띠(살짝 안으로)
	var lip := _offset_ring(outline, 1.0, -0.3)
	var soil := _offset_ring(outline, 0.97, -1.4)
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = (outline[i] + outline[j]) * 0.5
		b.color = p.grass().darkened(0.08)
		b.add_quad_facing([outline[i], outline[j], lip[j], lip[i]], out)
		b.color = _tone(p.dirt(), rng)
		b.add_quad_facing([lip[i], lip[j], soil[j], soil[i]], out)
	# 바위 뿌리: 고리 3개로 좁아지다 끝점(역피라미드)
	var prev: PackedVector3Array = soil
	var levels: Array[Vector2] = [Vector2(0.78, 0.34), Vector2(0.5, 0.62), Vector2(0.24, 0.86)]
	for lv: Vector2 in levels:
		var ring2 := PackedVector3Array()
		for i: int in range(n):
			var q: Vector3 = outline[i] * lv.x * rng.randf_range(0.85, 1.1)
			q.y = -1.4 - depth * lv.y * rng.randf_range(0.9, 1.08)
			ring2.append(q)
		for i: int in range(n):
			var j: int = (i + 1) % n
			b.color = p.rock() if (i + int(lv.y * 10.0)) % 3 != 0 else p.rock_dark()
			b.color = _tone(b.color, rng)
			var mid: Vector3 = (prev[i] + prev[j] + ring2[i] + ring2[j]) * 0.25
			mid.y = 0.0
			b.add_quad_facing([prev[i], prev[j], ring2[j], ring2[i]], mid + Vector3(0.0, -0.4 * mid.length(), 0.0))
		prev = ring2
	var tip := Vector3(rng.randf_range(-0.1, 0.1) * radius, -1.4 - depth, rng.randf_range(-0.1, 0.1) * radius)
	for i: int in range(n):
		var j: int = (i + 1) % n
		b.color = _tone(p.rock_dark(), rng)
		b.add_triangle_facing(prev[i], prev[j], tip, Vector3.DOWN + ((prev[i] + prev[j]) * 0.5 - tip).normalized() * 0.3)
	return b


## 낮은 언덕(윗면 평평 — 걸어 올라갈 수 있는 1 m 단): 밑 반지름 4 · 윗 반지름 2.6
static func hill(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1303 * 7919 + variant * 104729
	var b := LowPolyMeshBuilder.new()
	var n: int = 10
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in range(n):
		var ang: float = TAU * float(i) / float(n)
		var k: float = rng.randf_range(0.92, 1.05)
		bottom.append(Vector3(cos(ang) * 4.0 * k, 0.0, sin(ang) * 4.0 * k))
		top.append(Vector3(cos(ang) * 2.6 * k, 1.0, sin(ang) * 2.6 * k))
	for i: int in range(n):
		var j: int = (i + 1) % n
		b.color = _tone(p.grass().darkened(0.05), rng)
		var out: Vector3 = (bottom[i] + bottom[j]) * 0.5
		b.add_quad_facing([bottom[i], bottom[j], top[j], top[i]], out + Vector3(0.0, 2.0, 0.0))
	b.color = p.grass()
	b.add_fan_facing(top, Vector3.UP)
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


static func _tone(c: Color, rng: RandomNumberGenerator) -> Color:
	var t: float = rng.randf_range(-0.05, 0.05)
	return c.lightened(t) if t > 0.0 else c.darkened(-t)
