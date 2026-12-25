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
## (D-193) 윗면 = 흔든 격자점의 들로네 삼각형(바큇살 없음 — 격자라 점 고르기가 O(n)) — 공장(tile_style metal)은 이음매가 보이는 철판 격자.
## 색은 낮은 주파수 얼룩으로 섞고 가장자리로 갈수록 무늬마다 다르게(모험섬 모래톱 · 숲 이끼 · 별항구 보랏빛 · 공장 안전띠).
## 옆면 = 늘어진 풀 끝(들쭉날쭉) → 흙 세 겹 → 턱이 지며 좁아지는 층층 바위(밑으로 갈수록 하늘빛 그늘) + 매달린 것(덩굴 · 뿌리 · 수정 · 배관). 윗면은 그대로 평평한 y = 0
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
	if p.tile_style == &"metal" and radius > 8.0:
		_plate_top(b, p, outline, radius, rng, variant)
	else:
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
	if radius > 8.0:                                          # 모래톱 경계를 따라가는 안쪽 고리(띠가 톱니처럼 갈라지지 않게)
		for i: int in range(n * 2):
			var on: Vector2 = poly[i / 2].lerp(poly[(i / 2 + 1) % n], 0.5 * float(i % 2))
			pts.append(on * (0.93 + rng.randf_range(-0.012, 0.012)))
	var cell: float = clampf(radius * 0.16, 0.55, 1.75)
	var cells: int = int(ceilf(radius / cell))
	for gx: int in range(-cells, cells + 1):
		for gz: int in range(-cells, cells + 1):
			var at := Vector2((float(gx) + 0.5 * float(absi(gz) % 2)) * cell, float(gz) * cell * 0.88)
			at += Vector2(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3)) * cell
			if Geometry2D.is_point_in_polygon(at * (1.0 + (0.55 if radius <= 8.0 else 1.25) * cell / radius), poly):
				pts.append(at)
	var patch: FastNoiseLite = ground_noise(radius, variant)
	var tri: PackedInt32Array = Geometry2D.triangulate_delaunay(pts)
	for k: int in range(0, tri.size(), 3):
		var a: Vector2 = pts[tri[k]]
		var c: Vector2 = pts[tri[k + 1]]
		var d: Vector2 = pts[tri[k + 2]]
		var mid: Vector2 = (a + c + d) / 3.0
		if not Geometry2D.is_point_in_polygon(mid, poly):
			continue
		b.color = _tone(ground_color(p, patch.get_noise_2dv(mid), mid.length() / _rim_at(outline, mid)), rng, 0.022)
		b.add_triangle_facing(Vector3(a.x, 0.0, a.y), Vector3(c.x, 0.0, c.y), Vector3(d.x, 0.0, d.y), Vector3.UP)


## 땅 색: noise(-1~1)로 짙은 자리 ↔ 밝은 자리, edge(0 가운데 ~ 1 둘레)로 가장자리 색. 무늬(tile_style)마다 다르다
static func ground_color(p: LowPolyPalette, noise: float, edge: float) -> Color:
	var k: float = smoothstep(-0.42, 0.42, noise)
	match p.tile_style:
		&"metal":
			var steel: Color = p.tile_top.lerp(p.sky_top, 0.18).lightened(0.04)
			var warm: Color = p.tile_top.lerp(p.sky_bottom, 0.42)
			return steel.darkened(0.07 * (1.0 - k)).lerp(warm, smoothstep(0.47, 0.56, k) * 0.85)
		&"space":
			var shade: Color = p.tile_top.darkened(0.06).lerp(p.sky_bottom, 0.34)
			var bright: Color = p.tile_top.lerp(LowPolyPalette.WHITE_SOFT, 0.45)
			return shade.lerp(bright, k).lerp(p.sky_bottom.lerp(p.tile_top, 0.30), smoothstep(0.84, 0.98, edge) * 0.75)
		&"forest":
			var moss: Color = p.foliage_pine().lerp(p.tile_top, 0.50)
			var glade: Color = p.grass_sun().lerp(p.accent, 0.10)
			var c: Color = moss.lerp(p.grass_deep(), smoothstep(0.0, 0.45, k)).lerp(glade, smoothstep(0.45, 1.0, k))
			return c.lerp(p.tile_side.lerp(p.tile_top, 0.45), smoothstep(0.86, 0.98, edge) * 0.8)
	var grass: Color = p.grass_deep().lerp(p.grass_sun(), k)
	grass = grass.lerp(p.grass_dry(), smoothstep(0.80, 0.91, edge) * 0.7)
	return grass.lerp(sand(p), smoothstep(0.90, 0.945, edge))


static func _island_sides(b: LowPolyMeshBuilder, p: LowPolyPalette, outline: PackedVector3Array, radius: float, depth: float, rng: RandomNumberGenerator) -> void:
	var n: int = outline.size()
	var big: float = clampf(radius / 24.0, 0.3, 1.0)
	var metal: bool = p.tile_style == &"metal"
	# 풀 끝: 바깥으로 살짝 나왔다가 들쭉날쭉 늘어진다. 아래쪽은 흙벽까지 막아 밑에서 봐도 틈이 없다
	var lip := PackedVector3Array()
	var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var soft: float = lerpf(0.7, 1.0, big)
	for i: int in range(n):
		var q: Vector3 = outline[i]
		lip.append(Vector3(q.x * 1.012, -(rng.randf_range(0.22, 0.62) if not metal else 0.42) * soft, q.z * 1.012))
		var wob: float = rng.randf_range(-0.012, 0.012)
		var spec: Array[Vector2] = [Vector2(0.975, -0.10), Vector2(0.968, -0.62 * soft), Vector2(0.958, -1.05 * soft), Vector2(0.935, -1.55 * soft), Vector2(0.90, -2.0 * soft)]
		for k: int in range(spec.size()):
			rows[k].append(Vector3(q.x * (spec[k].x + wob * float(k) * 0.5), spec[k].y + (rng.randf_range(-0.10, 0.10) * big if k > 0 and k < 4 else 0.0), q.z * (spec[k].x + wob * float(k) * 0.5)))
	var lip_color: Color = p.grass_deep()
	match p.tile_style:
		&"space": lip_color = p.tile_top.lerp(p.sky_bottom, 0.30)
		&"forest": lip_color = p.foliage_pine().lerp(p.tile_top, 0.35)
	var soil: Array[Color] = [p.dirt().lightened(0.16), p.dirt(), p.dirt().darkened(0.12), p.dirt().darkened(0.24)]
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = (outline[i] + outline[j]) * 0.5
		if metal:                                                     # 안전띠: 한 변을 넷으로 — 주황 · 짙은 회색
			for s: int in range(4):
				var t0: float = float(s) / 4.0
				var t1: float = float(s + 1) / 4.0
				b.color = p.accent if s % 2 == 0 else p.tile_side.darkened(0.30)
				b.add_quad_facing([outline[i].lerp(outline[j], t0), outline[i].lerp(outline[j], t1), lip[i].lerp(lip[j], t1), lip[i].lerp(lip[j], t0)], out)
		else:
			var tip: Vector3 = (lip[i] + lip[j]) * 0.5 + Vector3(0.0, rng.randf_range(-0.25, 0.12) * big, 0.0)
			b.color = _tone(lip_color, rng)
			b.add_quad_facing([outline[i], outline[j], lip[j], lip[i]], out)
			b.add_triangle_facing(lip[i], lip[j], tip, out)
		b.color = lip_color.darkened(0.38) if not metal else p.tile_side.darkened(0.45)
		b.add_quad_facing([lip[i], lip[j], rows[0][j], rows[0][i]], Vector3(-out.x, -out.length(), -out.z))
		for k: int in range(4):
			b.color = _tone(soil[k], rng, 0.045)
			b.add_quad_facing([rows[k][i], rows[k][j], rows[k + 1][j], rows[k + 1][i]], out)
	_rock_root(b, p, outline, rows[4], radius, depth, rng)
	_hangings(b, p, outline, radius, rng)


## 낮은 언덕(윗면 평평 — 걸어 올라갈 수 있는 1 m 단): 밑 반지름 4 · 윗 반지름 2.6.
## (D-193) 비탈을 두 띠로 나눠 색이 부드럽게 넘어가고, 윗면은 땅과 같은 얼룩(무늬마다 — 공장은 철판 단). **걷는 모양은 그대로**(윗면 y = 1, 비탈 기울기 같음)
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
	var metal: bool = p.tile_style == &"metal"
	var low: Color = ground_color(p, -0.5, 0.0).darkened(0.06)
	var high: Color = ground_color(p, 0.5, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = (bottom[i] + bottom[j]) * 0.5 + Vector3(0.0, 2.0, 0.0)
		if metal:                                                       # 철판 비탈: 판 이음매 · 위 단 주황 띠
			b.color = _tone(p.tile_side.lerp(p.tile_top, 0.30 if i % 2 == 0 else 0.42), rng, 0.03)
			b.add_quad_facing([bottom[i], bottom[j], mid[j], mid[i]], out)
			b.color = _tone(p.tile_side.lerp(p.tile_top, 0.62 if i % 2 == 1 else 0.50), rng, 0.03)
			b.add_quad_facing([mid[i], mid[j], mid[j].lerp(top[j], 0.78), mid[i].lerp(top[i], 0.78)], out)
			b.color = p.accent if i % 2 == 0 else p.tile_side.darkened(0.25)
			b.add_quad_facing([mid[i].lerp(top[i], 0.78), mid[j].lerp(top[j], 0.78), top[j], top[i]], out)
			continue
		b.color = _tone(low, rng, 0.03)
		b.add_triangle_facing(bottom[i], bottom[j], mid[i], out)
		b.color = _tone(low.lerp(high, 0.18), rng, 0.03)
		b.add_triangle_facing(bottom[j], mid[j], mid[i], out)
		b.color = _tone(low.lerp(high, 0.45), rng, 0.03)
		b.add_quad_facing([mid[i], mid[j], top[j], top[i]], out)
	for i: int in range(n):
		b.color = _tone(high, rng, 0.03)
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


## 공장 바닥: 네모 철판 격자(한 판 = 안쪽 판 + 이음매 네 줄, 모두 y = 0 한 평면). 판마다 톤 · 구역마다 색(푸른 철 · 데워진 콘크리트), 드문드문 환기 살판 · 주황 모서리.
## 둘레에 걸친 판은 짙은 갓돌
static func _plate_top(b: LowPolyMeshBuilder, p: LowPolyPalette, outline: PackedVector3Array, radius: float, rng: RandomNumberGenerator, variant: int) -> void:
	var poly := PackedVector2Array()
	for q: Vector3 in outline:
		poly.append(Vector2(q.x, q.z))
	var patch: FastNoiseLite = ground_noise(radius, variant, p.tile_style)
	var cell: float = 2.4
	var g: float = 0.05
	var cells: int = int(ceilf(radius / cell)) + 1
	var seam: Color = p.tile_side.lerp(p.tile_top, 0.38)
	for gx: int in range(-cells, cells):
		for gz: int in range(-cells, cells):
			var x: float = (float(gx) + (0.5 if absi(gz) % 2 == 1 else 0.0)) * cell
			var z: float = float(gz) * cell
			var box := PackedVector2Array([Vector2(x, z), Vector2(x + cell, z), Vector2(x + cell, z + cell), Vector2(x, z + cell)])
			var inside: int = 0
			for q: Vector2 in box:
				inside += 1 if Geometry2D.is_point_in_polygon(q, poly) and q.length() < _rim_at(outline, q) * 0.985 else 0
			var mid := Vector2(x + cell * 0.5, z + cell * 0.5)
			var tint: Color = _tone(ground_color(p, patch.get_noise_2dv(mid), 0.2), rng, 0.035)
			if inside < 4:
				for piece: PackedVector2Array in Geometry2D.intersect_polygons(poly, box):
					var idx: PackedInt32Array = Geometry2D.triangulate_polygon(piece)
					b.color = _tone(p.tile_side.lerp(p.tile_top, 0.22), rng, 0.05)
					for t: int in range(0, idx.size(), 3):
						b.add_triangle_facing(_flat(piece[idx[t]]), _flat(piece[idx[t + 1]]), _flat(piece[idx[t + 2]]), Vector3.UP)
				continue
			var i0 := Vector2(x + g, z + g)
			var i1 := Vector2(x + cell - g, z + cell - g)
			b.color = seam
			_rect(b, Vector2(x, z), Vector2(x + cell, z + g))
			_rect(b, Vector2(x, z + cell - g), Vector2(x + cell, z + cell))
			_rect(b, Vector2(x, z + g), Vector2(x + g, z + cell - g))
			_rect(b, Vector2(x + cell - g, z + g), Vector2(x + cell, z + cell - g))
			var kind: float = rng.randf()
			if kind < 0.08:                                            # 환기 살판
				for s: int in range(13):
					b.color = tint.lerp(p.tile_side, 0.42) if s % 2 == 1 else tint
					_rect(b, Vector2(i0.x, lerpf(i0.y, i1.y, float(s) / 13.0)), Vector2(i1.x, lerpf(i0.y, i1.y, float(s + 1) / 13.0)))
			elif kind < 0.16:                                          # 네 쪽 작은 판
				for s: int in range(4):
					b.color = _tone(tint, rng, 0.05)
					var c0 := Vector2(lerpf(i0.x, i1.x, 0.5 * float(s % 2)), lerpf(i0.y, i1.y, 0.5 * float(s / 2)))
					_rect(b, c0, c0 + (i1 - i0) * 0.5)
			else:
				b.color = tint
				_rect(b, i0, i1)


static func _flat(q: Vector2) -> Vector3:
	return Vector3(q.x, 0.0, q.y)


static func _rect(b: LowPolyMeshBuilder, a: Vector2, c: Vector2) -> void:
	b.add_quad_facing([Vector3(a.x, 0.0, a.y), Vector3(c.x, 0.0, a.y), Vector3(c.x, 0.0, c.y), Vector3(a.x, 0.0, c.y)], Vector3.UP)


## 윤곽의 그 방향 반지름(이웃 두 점 사이 직선 보간 — 점은 각도 순서)
static func _rim_at(outline: PackedVector3Array, at: Vector2) -> float:
	var n: int = outline.size()
	var u: float = fposmod(at.angle(), TAU) / TAU * float(n)
	var i: int = int(u) % n
	return maxf(lerpf(Vector2(outline[i].x, outline[i].z).length(), Vector2(outline[(i + 1) % n].x, outline[(i + 1) % n].z).length(), u - floorf(u)), 0.01)


## 땅 얼룩(낮은 주파수) — 섬 윗면 · 언덕이 같은 얼룩을 쓴다
static func ground_noise(radius: float, variant: int, tile_style: StringName = &"grass") -> FastNoiseLite:
	var patch := FastNoiseLite.new()
	patch.seed = 73 + variant
	patch.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	patch.frequency = 0.075 if radius > 8.0 else 0.22
	patch.fractal_octaves = 2
	if tile_style == &"metal":                                    # 철판 구역은 크고 또렷하게
		patch.frequency = 0.036
		patch.fractal_octaves = 1
	return patch


## 바닷가처럼 밝은 모래(모험섬 둘레)
static func sand(p: LowPolyPalette) -> Color:
	return Color("#F6E2B3").lerp(p.path(), 0.25)


## 바위 뿌리: 층층이 — 가파른 벽 한 단 · 안으로 파인 턱 한 단이 번갈아 좁아지다 끝점. 층마다 돌빛이 달라 지층이 보이고, 아래로 갈수록 그늘빛
static func _rock_root(b: LowPolyMeshBuilder, p: LowPolyPalette, outline: PackedVector3Array, base: PackedVector3Array, radius: float, depth: float, rng: RandomNumberGenerator) -> void:
	var n: int = outline.size()
	var from: int = b.vertex_count()
	var top_y: float = base[0].y
	var strata: Array[Color] = [p.rock().lightened(0.10), p.rock().lerp(p.dirt(), 0.35), p.rock(), p.rock_dark().lerp(p.dirt(), 0.15), p.rock().lightened(0.04)]
	# 층마다 [벽 아래 비율, 벽 아래 깊이, 턱 안쪽 비율, 턱 깊이]
	var levels: Array[Vector4] = [Vector4(0.86, 0.15, 0.76, 0.185), Vector4(0.71, 0.36, 0.60, 0.395), Vector4(0.53, 0.56, 0.42, 0.60), Vector4(0.34, 0.77, 0.24, 0.81), Vector4(0.15, 0.95, 0.0, 0.0)]
	if radius <= 3.0:                                            # 작은 섬은 층 셋이면 충분하다
		levels = [Vector4(0.84, 0.20, 0.68, 0.25), Vector4(0.56, 0.55, 0.40, 0.61), Vector4(0.20, 0.92, 0.0, 0.0)]
	var rib := PackedFloat32Array()
	for i: int in range(n):
		rib.append(1.0 + 0.10 * sin(float(i) * 2.7) + rng.randf_range(-0.07, 0.07))
	var prev: PackedVector3Array = base
	for k: int in range(levels.size()):
		var lv: Vector4 = levels[k]
		for part: int in range(2 if lv.z > 0.0 else 1):
			var ring := PackedVector3Array()
			for i: int in range(n):
				var s: float = lv.x if part == 0 else lv.z
				var d: float = lv.y if part == 0 else lv.w
				var q: Vector3 = outline[i] * s * lerpf(1.0, rib[(i + k * 3) % n], 0.4 + 0.15 * float(k)) * rng.randf_range(0.96, 1.03)
				q.y = top_y - depth * d * (1.0 + 0.11 * cos(float(i) * 1.9 + float(k))) * rng.randf_range(0.97, 1.03)
				ring.append(q)
			for i: int in range(n):
				var j: int = (i + 1) % n
				var mid: Vector3 = (prev[i] + prev[j] + ring[i] + ring[j]) * 0.25
				var facing := Vector3(mid.x, -mid.length() * (0.3 if part == 0 else 2.2), mid.z)
				var c: Color = strata[(k + (1 if i % 7 == 3 else 0)) % strata.size()] if part == 0 else p.rock_dark().darkened(0.16)
				b.color = _tone(c, rng, 0.07)
				b.add_triangle_facing(prev[i], prev[j], ring[i], facing)
				b.color = _tone(c, rng, 0.05)
				b.add_triangle_facing(prev[j], ring[j], ring[i], facing)
			prev = ring
	var tip_y: float = top_y - depth * 1.14
	var point := Vector3(rng.randf_range(-0.05, 0.05) * radius, tip_y, rng.randf_range(-0.05, 0.05) * radius)
	for i: int in range(n):
		var j: int = (i + 1) % n
		b.color = _tone(p.rock_dark(), rng)
		b.add_triangle_facing(prev[i], prev[j], point, ((prev[i] + prev[j]) * 0.5 - point).normalized() * 0.3 + Vector3.DOWN)
	# 곁 뿔바위: 턱 밑에 거꾸로 달린 돌기둥
	var spikes: int = 7 if radius > 8.0 else 2
	for s2: int in range(spikes):
		var a: float = TAU * (float(s2) + rng.randf_range(-0.3, 0.3)) / float(spikes)
		var rr: float = radius * rng.randf_range(0.36, 0.66)
		var r0: float = radius * rng.randf_range(0.045, 0.085)
		var y0: float = top_y - depth * lerpf(0.62, 0.18, clampf((rr / radius - 0.36) / 0.3, 0.0, 1.0))
		var foot := Vector3(cos(a) * rr, y0, sin(a) * rr)
		var end := foot + Vector3(rng.randf_range(-0.4, 0.4) * r0, -depth * rng.randf_range(0.22, 0.38), rng.randf_range(-0.4, 0.4) * r0)
		for i2: int in range(5):
			var u0: float = TAU * float(i2) / 5.0
			var u1: float = TAU * float(i2 + 1) / 5.0
			var e0: Vector3 = foot + Vector3(cos(u0), 0.0, sin(u0)) * r0
			var e1: Vector3 = foot + Vector3(cos(u1), 0.0, sin(u1)) * r0
			b.color = _tone(strata[s2 % strata.size()], rng, 0.07)
			b.add_triangle_facing(e0, e1, end, (e0 + e1) * 0.5 - foot)
	b.grade_height(from, tip_y, top_y, SceneLook.root_shade(p), Color.WHITE)


## 섬 옆에 매달린 것(무늬마다): 모험섬 · 숲 = 늘어진 덩굴과 뿌리, 별항구 = 박힌 수정, 공장 = 배관과 불빛. 둘레 안쪽이라 걷는 자리와 겹치지 않는다
static func _hangings(b: LowPolyMeshBuilder, p: LowPolyPalette, outline: PackedVector3Array, radius: float, rng: RandomNumberGenerator) -> void:
	var count: int = 26 if radius > 8.0 else 7
	var big: float = clampf(radius / 24.0, 0.3, 1.0)
	for k: int in range(count):
		var at: Vector3 = outline[(k * outline.size()) / count].lerp(outline[((k * outline.size()) / count + 1) % outline.size()], rng.randf())
		var out: Vector3 = at.normalized()
		var side := Vector3(-out.z, 0.0, out.x)
		match p.tile_style:
			&"metal":
				if k % 2 == 1:
					continue
				var x: Vector3 = at * 0.985
				b.color = [p.accent.darkened(0.10), p.tile_side.lightened(0.20), p.tile_side.lightened(0.05)][(k / 2) % 3]
				LowPolyCosmetics.rod(b, x + Vector3(0.0, -0.5, 0.0), x + Vector3(0.0, -2.2, 0.0) * lerpf(0.5, 1.0, big) - out * 0.12 * radius * 0.1, 0.20 * lerpf(0.4, 1.0, big))
				b.color = p.accent.lightened(0.45)
				LowPolyCosmetics.rod(b, x + side * 0.9 * big + Vector3(0.0, -0.95, 0.0), x + side * 1.5 * big + Vector3(0.0, -0.95, 0.0), 0.13 * lerpf(0.5, 1.0, big))
			&"space":
				var root: Vector3 = at * rng.randf_range(0.80, 0.93) + Vector3(0.0, -rng.randf_range(1.2, 3.6) * lerpf(0.4, 1.0, big), 0.0)
				var tip: Vector3 = root + (out + Vector3(0.0, rng.randf_range(-0.7, 0.2), 0.0)).normalized() * rng.randf_range(0.8, 1.7) * lerpf(0.35, 1.0, big)
				var w: float = rng.randf_range(0.14, 0.26) * lerpf(0.4, 1.0, big)
				for s: int in range(4):
					var u0: float = TAU * float(s) / 4.0
					var u1: float = TAU * float(s + 1) / 4.0
					var e0: Vector3 = root + side * cos(u0) * w + Vector3.UP * sin(u0) * w
					var e1: Vector3 = root + side * cos(u1) * w + Vector3.UP * sin(u1) * w
					b.color = p.accent.lerp(Color("#B9A6FF"), 0.7 if k % 3 == 0 else 0.1).lightened(0.12 * float(s % 2))
					b.add_triangle_facing(e0, e1, tip, (e0 + e1) * 0.5 - root)
			_:
				var forest: bool = p.tile_style == &"forest"
				var brown: bool = k % 3 == 0
				var hang: float = rng.randf_range(0.7, 1.9) * lerpf(0.35, 1.0, big) * (1.3 if forest else 1.0)
				var w2: float = (0.05 if brown else 0.10) * lerpf(0.5, 1.0, big)
				var a0: Vector3 = at * 1.004 + Vector3(0.0, -0.25 * big, 0.0)
				var a1: Vector3 = a0 + Vector3(0.0, -hang * 0.55, 0.0) + side * rng.randf_range(-0.12, 0.12) - out * 0.10
				var a2: Vector3 = a1 + Vector3(0.0, -hang * 0.45, 0.0) + side * rng.randf_range(-0.15, 0.15) - out * 0.12
				b.color = p.trunk() if brown else (p.foliage() if k % 2 == 0 else p.foliage_light())
				b.add_quad_facing([a0 - side * w2, a0 + side * w2, a1 + side * w2, a1 - side * w2], out)
				b.add_triangle_facing(a1 - side * w2, a1 + side * w2, a2, out)
				if not brown:                                                  # 잎 둘
					for y: float in [0.35, 0.75]:
						var c: Vector3 = a0.lerp(a1, y) + out * 0.02
						var s2: float = 1.0 if y < 0.5 else -1.0
						b.add_triangle_facing(c, c + side * s2 * w2 * 3.2 + Vector3(0.0, -0.10, 0.0) * big, c + Vector3(0.0, -0.26, 0.0) * big, out)
