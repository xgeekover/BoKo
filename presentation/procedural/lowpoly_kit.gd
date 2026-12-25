class_name LowPolyKit
extends RefCounted
## 명소 세공 도우미(그림 다듬기 — D-193): 창 · 문틀 · 돌쌓기 · 기와 · 볼트 · 고리 돌판. 명소 생성기(Landmarks · Factory · Forest · Space)가 함께 쓴다.
## 벽에 붙는 부품은 **지역 좌표**로 그린다: x = 오른쪽, y = 위, −z = 바깥(on_wall이 벽 자리로 옮긴다). 보이지 않는 뒷면은 그리지 않는다.
## 모두 LowPolyMeshBuilder 위에 얹는다 — 면 법선 · 정점 색 · 결정적(rng는 부르는 쪽이 준다).


## 벽 자리: 세로축에서 yaw만큼 돌아 dist 나간 곳(높이 y). lean > 0 = 위가 안쪽으로 기운 벽
static func on_wall(yaw: float, dist: float, y: float, lean: float = 0.0) -> Transform3D:
	var turn := Basis(Vector3.UP, yaw)
	return Transform3D(turn * Basis(Vector3.RIGHT, lean), turn * Vector3(0.0, y, -dist))


## add_cylinder(n각형, 첫 꼭짓점 각 off)의 k번째 옆면을 보는 yaw
static func face_yaw(n: int, off: float, k: int) -> float:
	return -PI * 0.5 - (off + TAU * (float(k) + 0.5) / float(n))


static func tone(c: Color, rng: RandomNumberGenerator, amount: float) -> Color:
	var t: float = rng.randf_range(-amount, amount)
	return c.lightened(t) if t > 0.0 else c.darkened(-t)


# ------------------------------------------------------------------------------------------------ 납작한 판 · 도드라진 판
## 앞을 보는 네모 한 장
static func pane(b: LowPolyMeshBuilder, x0: float, y0: float, x1: float, y1: float, z: float) -> void:
	b.add_quad_facing([Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z)], Vector3.FORWARD)


## 벽에서 depth만큼 나온 네모 판(뒷면 없음 — 삼각형 10). base = 벽에서 이미 떨어진 거리
static func board(b: LowPolyMeshBuilder, x0: float, y0: float, x1: float, y1: float, depth: float, base: float = 0.0) -> void:
	var f: float = -base - depth
	var k: float = -base
	pane(b, x0, y0, x1, y1, f)
	b.add_quad_facing([Vector3(x0, y0, f), Vector3(x1, y0, f), Vector3(x1, y0, k), Vector3(x0, y0, k)], Vector3.DOWN)
	b.add_quad_facing([Vector3(x0, y1, f), Vector3(x1, y1, f), Vector3(x1, y1, k), Vector3(x0, y1, k)], Vector3.UP)
	b.add_quad_facing([Vector3(x0, y0, f), Vector3(x0, y1, f), Vector3(x0, y1, k), Vector3(x0, y0, k)], Vector3.LEFT)
	b.add_quad_facing([Vector3(x1, y0, f), Vector3(x1, y1, f), Vector3(x1, y1, k), Vector3(x1, y0, k)], Vector3.RIGHT)


## 볼록 윤곽(x-y, 반시계)의 도드라진 판: 앞면 + 옆 두께
static func plaque(b: LowPolyMeshBuilder, pts: PackedVector2Array, depth: float, base: float = 0.0) -> void:
	var f: float = -base - depth
	var face := PackedVector3Array()
	var mid := Vector2.ZERO
	for q: Vector2 in pts:
		face.append(Vector3(q.x, q.y, f))
		mid += q / float(pts.size())
	b.add_fan_facing(face, Vector3.FORWARD)
	if depth <= 0.0:
		return
	for i: int in range(pts.size()):
		var j: int = (i + 1) % pts.size()
		var out: Vector2 = (pts[i] + pts[j]) * 0.5 - mid
		b.add_quad_facing([face[i], face[j], Vector3(pts[j].x, pts[j].y, -base), Vector3(pts[i].x, pts[i].y, -base)], Vector3(out.x, out.y, 0.0))


## 윤곽 둘 사이의 테(앞면 + 바깥 옆면 + 안쪽 옆면). 두 윤곽의 점 수가 같다. closed = 처음과 끝을 잇는다
static func trim(b: LowPolyMeshBuilder, inner: PackedVector2Array, outer: PackedVector2Array, depth: float, closed: bool = true, base: float = 0.0) -> void:
	var f: float = -base - depth
	var n: int = inner.size()
	for i: int in range(n if closed else n - 1):
		var j: int = (i + 1) % n
		var a := Vector3(inner[i].x, inner[i].y, f)
		var c := Vector3(inner[j].x, inner[j].y, f)
		var d := Vector3(outer[j].x, outer[j].y, f)
		var e := Vector3(outer[i].x, outer[i].y, f)
		var out: Vector2 = (outer[i] + outer[j]) - (inner[i] + inner[j])
		var side := Vector3(out.x, out.y, 0.0)
		var back := Vector3(0.0, 0.0, depth)
		b.add_quad_facing([a, c, d, e], Vector3.FORWARD)
		b.add_quad_facing([e, d, d + back, e + back], side)
		b.add_quad_facing([a, c, c + back, a + back], -side)


static func rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])


## 원(반지름 r, 가운데 c) — start부터 n각형
static func circle(r: float, n: int, c: Vector2 = Vector2.ZERO, start: float = 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i: int in range(n):
		var a: float = start + TAU * float(i) / float(n)
		out.append(c + Vector2(cos(a), sin(a)) * r)
	return out


## 아치 문 윤곽: 폭 w, 곧은 높이 h, 위는 반원(segs 마디) — 오른쪽 아래부터 반시계. 바닥 y = 0
static func arch(w: float, h: float, segs: int) -> PackedVector2Array:
	var r: float = w * 0.5
	var out := PackedVector2Array([Vector2(r, 0.0)])
	for i: int in range(segs + 1):
		var a: float = PI * float(i) / float(segs)
		out.append(Vector2(cos(a) * r, h + sin(a) * r))
	out.append(Vector2(-r, 0.0))
	return out


# ------------------------------------------------------------------------------------------------ 창 · 문
## 네모 창(가운데 = 지역 원점): 유리 두 톤(비스듬한 빛) + 테 + 살 + 창턱. depth = 테가 벽에서 나온 정도
static func window(b: LowPolyMeshBuilder, w: float, h: float, frame: Color, glass: Color, depth: float = 0.05, cross: bool = true, sill: bool = true) -> void:
	var x: float = w * 0.5
	var y: float = h * 0.5
	var t: float = minf(w, h) * 0.16
	b.color = glass
	pane(b, -x, -y, x, y, -0.008)
	b.color = glass.lightened(0.38)
	b.add_quad_facing([Vector3(-x * 0.75, -y, -0.012), Vector3(-x * 0.15, -y, -0.012), Vector3(x * 0.75, y, -0.012), Vector3(x * 0.15, y, -0.012)], Vector3.FORWARD)
	b.color = frame
	trim(b, rect(-x, -y, x, y), rect(-x - t, -y - t, x + t, y + t), depth)
	if cross:
		pane(b, -t * 0.28, -y, t * 0.28, y, -depth * 0.7)
		pane(b, -x, -t * 0.28, x, t * 0.28, -depth * 0.72)
	if sill:
		b.color = frame.lightened(0.10)
		board(b, -x - t * 1.5, -y - t * 1.7, x + t * 1.5, -y - t * 0.8, depth * 1.7)


## 둥근 창(n각형): 유리 + 테 + 십자 살
static func round_window(b: LowPolyMeshBuilder, r: float, n: int, frame: Color, glass: Color, depth: float = 0.05) -> void:
	var start: float = PI / float(n)
	b.color = glass
	plaque(b, circle(r, n, Vector2.ZERO, start), 0.0, 0.008)
	b.color = glass.lightened(0.38)
	b.add_quad_facing([Vector3(-r * 0.62, -r * 0.55, -0.012), Vector3(-r * 0.25, -r * 0.8, -0.012), Vector3(r * 0.62, r * 0.55, -0.012), Vector3(r * 0.25, r * 0.8, -0.012)], Vector3.FORWARD)
	b.color = frame
	trim(b, circle(r, n, Vector2.ZERO, start), circle(r * 1.28, n, Vector2.ZERO, start), depth)
	pane(b, -r * 0.07, -r * 0.95, r * 0.07, r * 0.95, -depth * 0.7)
	pane(b, -r * 0.95, -r * 0.07, r * 0.95, r * 0.07, -depth * 0.72)


## 널문(아치 위): 세로 널 planks장 + 가로 띠쇠 2 + 손잡이. 바닥 가운데 = 지역 원점
static func plank_door(b: LowPolyMeshBuilder, w: float, h: float, wood: Color, metal: Color, planks: int, base: float, rng: RandomNumberGenerator) -> void:
	var r: float = w * 0.5
	for k: int in range(planks):
		var x0: float = -r + w * float(k) / float(planks)
		var x1: float = -r + w * float(k + 1) / float(planks)
		var y0: float = h + sqrt(maxf(r * r - x0 * x0, 0.0))
		var y1: float = h + sqrt(maxf(r * r - x1 * x1, 0.0))
		b.color = tone(wood, rng, 0.10)
		b.add_quad_facing([Vector3(x0, 0.0, -base), Vector3(x1, 0.0, -base), Vector3(x1, y1, -base), Vector3(x0, y0, -base)], Vector3.FORWARD)
	b.color = metal
	pane(b, -r * 0.92, h * 0.26, r * 0.92, h * 0.34, -base - 0.008)
	pane(b, -r * 0.92, h * 0.88, r * 0.92, h * 0.96, -base - 0.008)
	board(b, r * 0.52, h * 0.52, r * 0.70, h * 0.64, 0.035, base)


# ------------------------------------------------------------------------------------------------ 돌쌓기 · 기와
## 각뿔대 벽(add_cylinder와 같은 n · off · r0 → r1 · y0 → y1)에 돌쌓기: 줄눈 색 벽 + 줄마다 엇갈린 돌판(앞면만 — lift만큼 나옴). 바깥 크기는 r0 · r1 그대로
static func masonry(b: LowPolyMeshBuilder, n: int, off: float, r0: float, r1: float, y0: float, y1: float, rows: int, per_face: int,
		tones: Array[Color], mortar: Color, rng: RandomNumberGenerator, joint: float = 0.025, lift: float = 0.02) -> void:
	var half: float = PI / float(n)
	b.color = mortar
	b.add_cylinder(r0 - lift / cos(half), r1 - lift / cos(half), y1 - y0, n, Vector3(0.0, y0, 0.0), false, false, off)
	for k: int in range(n):
		var turn := Basis(Vector3.UP, face_yaw(n, off, k))
		for row: int in range(rows):
			var ya: float = lerpf(y0, y1, float(row) / float(rows)) + (joint * 0.5 if row > 0 else 0.0)
			var yb: float = lerpf(y0, y1, float(row + 1) / float(rows)) - (joint * 0.5 if row < rows - 1 else 0.0)
			var ra: float = lerpf(r0, r1, (ya - y0) / (y1 - y0))
			var rb: float = lerpf(r0, r1, (yb - y0) / (y1 - y0))
			var shift: float = 0.5 if (row + k) % 2 == 1 else 0.0
			var count: int = per_face + (1 if shift > 0.0 else 0)
			for c: int in range(count):
				var u0: float = clampf((float(c) - shift) / float(per_face), 0.0, 1.0) * 2.0 - 1.0
				var u1: float = clampf((float(c + 1) - shift) / float(per_face), 0.0, 1.0) * 2.0 - 1.0
				var g0: float = joint * 0.5 if u0 > -0.999 else 0.0
				var g1: float = joint * 0.5 if u1 < 0.999 else 0.0
				var ha: float = ra * sin(half)
				var hb: float = rb * sin(half)
				b.color = tone(tones[(c + row * 2 + k) % tones.size()], rng, 0.05)
				b.add_quad_facing([turn * Vector3(u0 * ha + g0, ya, -ra * cos(half)), turn * Vector3(u1 * ha - g1, ya, -ra * cos(half)),
						turn * Vector3(u1 * hb - g1, yb, -rb * cos(half)), turn * Vector3(u0 * hb + g0, yb, -rb * cos(half))], turn * Vector3.FORWARD)


## 기와 비탈: 처마(el → er)에서 용마루(tl → tr)로 rows줄 · 줄마다 cols장(홀수 줄은 반 장 엇갈림). 줄 아래 끝은 지붕면, 위 끝은 step만큼 가라앉아
## 줄마다 턱이 진다 — 바깥 윤곽은 지붕면 그대로. out = 지붕 바깥 방향
static func shingles(b: LowPolyMeshBuilder, el: Vector3, er: Vector3, tr: Vector3, tl: Vector3, rows: int, cols: int, step: float, out: Vector3,
		tones: Array[Color], rng: RandomNumberGenerator) -> void:
	var nrm: Vector3 = (er - el).cross(tl - el)
	if nrm.length_squared() < 1e-9:
		return
	nrm = nrm.normalized() * (1.0 if nrm.dot(out) >= 0.0 else -1.0)
	var down: Vector3 = ((el + er) - (tl + tr)).normalized()
	for r: int in range(rows):
		var t0: float = float(r) / float(rows)
		var t1: float = float(r + 1) / float(rows)
		var sink: Vector3 = nrm * (step if r < rows - 1 else 0.0)
		var a: Vector3 = el.lerp(tl, t0)
		var c: Vector3 = er.lerp(tr, t0)
		var d: Vector3 = er.lerp(tr, t1) - sink
		var e: Vector3 = el.lerp(tl, t1) - sink
		var shift: float = 0.5 if r % 2 == 1 else 0.0
		for k: int in range(cols + (1 if shift > 0.0 else 0)):
			var u0: float = clampf((float(k) - shift) / float(cols), 0.0, 1.0)
			var u1: float = clampf((float(k + 1) - shift) / float(cols), 0.0, 1.0)
			b.color = tone(tones[(k + r) % tones.size()], rng, 0.045)
			b.add_quad_facing([a.lerp(c, u0), a.lerp(c, u1), e.lerp(d, u1), e.lerp(d, u0)], nrm)
		if r < rows - 1:
			b.color = tones[0].darkened(0.34)
			b.add_quad_facing([e, d, d + sink, e + sink], down)


# ------------------------------------------------------------------------------------------------ 고리 돌판 · 볼트 · 돌
## 위를 보는 고리 띠(r0 → r1)를 n장으로: 한 장 건너 색이 다르고 gap만큼 틈을 둔다(gap 0 = 붙임). sub = 한 장의 호를 몇 마디로(넓은 판이 각져 틈이 벌어지지 않게)
static func ring_tiles(b: LowPolyMeshBuilder, r0: float, r1: float, y: float, n: int, off: float, gap: float, tones: Array[Color], rng: RandomNumberGenerator, amount: float = 0.05, sub: int = 1) -> void:
	for i: int in range(n):
		var a0: float = off + TAU * float(i) / float(n)
		var a1: float = off + TAU * float(i + 1) / float(n)
		var g0: float = gap * 0.5 / maxf(r0, 0.2)
		var g1: float = gap * 0.5 / r1
		b.color = tone(tones[i % tones.size()], rng, amount)
		for s: int in range(sub):
			var i0: float = lerpf(a0 + g0, a1 - g0, float(s) / float(sub))
			var i1: float = lerpf(a0 + g0, a1 - g0, float(s + 1) / float(sub))
			var o0: float = lerpf(a0 + g1, a1 - g1, float(s) / float(sub))
			var o1: float = lerpf(a0 + g1, a1 - g1, float(s + 1) / float(sub))
			b.add_quad_facing([Vector3(cos(i0) * r0, y, sin(i0) * r0), Vector3(cos(i1) * r0, y, sin(i1) * r0),
					Vector3(cos(o1) * r1, y, sin(o1) * r1), Vector3(cos(o0) * r1, y, sin(o0) * r1)], Vector3.UP)


## 각진 고리(add_cylinder와 같은 n각형)를 면마다 cols장 돌판으로: 꼭짓점 사이 곧은 변을 따라 나눠 바깥 윤곽이 n각형 그대로
static func poly_tiles(b: LowPolyMeshBuilder, n: int, off: float, r0: float, r1: float, y: float, cols: int, gap: float, tones: Array[Color], rng: RandomNumberGenerator) -> void:
	for i: int in range(n):
		var d0 := Vector3(cos(off + TAU * float(i) / float(n)), 0.0, sin(off + TAU * float(i) / float(n)))
		var d1 := Vector3(cos(off + TAU * float(i + 1) / float(n)), 0.0, sin(off + TAU * float(i + 1) / float(n)))
		var g: Vector3 = (d1 - d0).normalized() * gap * 0.5
		for c: int in range(cols):
			var a: Vector3 = d0.lerp(d1, float(c) / float(cols))
			var e: Vector3 = d0.lerp(d1, float(c + 1) / float(cols))
			var h := Vector3(0.0, y, 0.0)
			b.color = tone(tones[(c + i) % tones.size()], rng, 0.05)
			b.add_quad_facing([a * r0 + g + h, e * r0 - g + h, e * r1 - g + h, a * r1 + g + h], Vector3.UP)


## 벽 지역 좌표의 돌띠: x −half ~ half · y0 ~ y1을 rows줄 · count장(홀수 줄 엇갈림)으로, 줄눈 색 바탕 위에 lift만큼 나온 앞면만
static func stone_band(b: LowPolyMeshBuilder, half: float, y0: float, y1: float, rows: int, count: int, lift: float, tones: Array[Color], mortar: Color, rng: RandomNumberGenerator) -> void:
	b.color = mortar
	pane(b, -half, y0, half, y1, -lift * 0.4)
	var g: float = 0.014
	for r: int in range(rows):
		var shift: float = 0.5 if r % 2 == 1 else 0.0
		for c: int in range(count + (1 if shift > 0.0 else 0)):
			var u0: float = clampf((float(c) - shift) / float(count), 0.0, 1.0) * 2.0 - 1.0
			var u1: float = clampf((float(c + 1) - shift) / float(count), 0.0, 1.0) * 2.0 - 1.0
			b.color = tone(tones[(c + r) % tones.size()], rng, 0.05)
			pane(b, u0 * half + (g if u0 > -0.999 else 0.0), lerpf(y0, y1, float(r) / float(rows)) + (g if r > 0 else 0.0),
					u1 * half - (g if u1 < 0.999 else 0.0), lerpf(y0, y1, float(r + 1) / float(rows)) - g, -lift)


## 벽 위 비스듬한 각목: from → to(x-y), 폭 wide, 두께 depth
static func beam(b: LowPolyMeshBuilder, from: Vector2, to: Vector2, wide: float, depth: float, base: float = 0.0) -> void:
	var s: Vector2 = (to - from).normalized().orthogonal() * wide * 0.5
	plaque(b, PackedVector2Array([from - s, to - s, to + s, from + s]), depth, base)


## 무지개꼴 아치(x-y 평면, 가운데 = 지역 원점 · 반지름 major)를 네모 단면 쐐기돌 segs개로. 앞뒤 두께 half_z, 위아래 두께 half_r. key = 가운데 이맛돌 색
static func voussoirs(b: LowPolyMeshBuilder, major: float, half_r: float, half_z: float, segs: int, tones: Array[Color], key: Color) -> void:
	for i: int in range(segs):
		var a0: float = PI * float(i) / float(segs)
		var a1: float = PI * float(i + 1) / float(segs)
		var mid: bool = segs % 2 == 1 and i == segs / 2
		var hz: float = half_z * (1.0 if mid or i % 2 == 0 else 0.86)
		var r0: float = major - half_r
		var r1: float = major + half_r * (1.0 if mid or i % 2 == 0 else 0.86)
		var c0 := Vector3(cos(a0), sin(a0), 0.0)
		var c1 := Vector3(cos(a1), sin(a1), 0.0)
		var z := Vector3(0.0, 0.0, hz)
		b.color = key if mid else tones[i % tones.size()]
		var out: Vector3 = c0 + c1
		b.add_quad_facing([c0 * r0 - z, c1 * r0 - z, c1 * r1 - z, c0 * r1 - z], Vector3.FORWARD)
		b.add_quad_facing([c0 * r0 + z, c1 * r0 + z, c1 * r1 + z, c0 * r1 + z], Vector3.BACK)
		b.add_quad_facing([c0 * r1 - z, c1 * r1 - z, c1 * r1 + z, c0 * r1 + z], out)
		b.add_quad_facing([c0 * r0 - z, c1 * r0 - z, c1 * r0 + z, c0 * r0 + z], -out)
		# 두꺼운 돌의 옆 턱(얇은 돌과 만나는 곳)
		if mid or i % 2 == 0:
			b.add_quad_facing([c0 * r0 - z, c0 * r1 - z, c0 * r1 + z, c0 * r0 + z], c0.cross(Vector3.BACK))
			b.add_quad_facing([c1 * r0 - z, c1 * r1 - z, c1 * r1 + z, c1 * r0 + z], c1.cross(Vector3.FORWARD))


## 볼트 머리(육각 뿔대 — 지역 −z로 나온다)
static func bolt(b: LowPolyMeshBuilder, x: float, y: float, r: float, base: float = 0.0) -> void:
	plaque(b, circle(r, 5, Vector2(x, y), 0.3), r * 0.7, base)


## 잎 한 장(마름모 — 앞뒤 두 면): 밑 at, 끝 tip, 폭 wide
static func leaf(b: LowPolyMeshBuilder, at: Vector3, tip: Vector3, wide: Vector3) -> void:
	var mid: Vector3 = at.lerp(tip, 0.45)
	b.add_triangle(at, mid + wide, tip)
	b.add_triangle(at, tip, mid + wide)
	b.add_triangle(at, tip, mid - wide)
	b.add_triangle(at, mid - wide, tip)


# ------------------------------------------------------------------------------------------------ 색 다듬기
## from번째 정점부터 dir을 보는 면(내적 ≥ at_least)에 color를 amount만큼 섞는다(바위 위 이끼 · 눈 · 달먼지)
static func dust(b: LowPolyMeshBuilder, from: int, dir: Vector3, at_least: float, color: Color, amount: float) -> void:
	for i: int in range(from, b._colors.size()):
		if b._normals[i].dot(dir) >= at_least:
			b._colors[i] = b._colors[i].lerp(color, amount)


## from번째 정점부터 색을 높이로만 정한다: y0 = low, y1 = high(두 색 사이 직선 — 안개)
static func paint_height(b: LowPolyMeshBuilder, from: int, y0: float, y1: float, low: Color, high: Color) -> void:
	for i: int in range(from, b._colors.size()):
		b._colors[i] = low.lerp(high, smoothstep(y0, y1, b._positions[i].y))


## 다른 빌더를 xform으로 옮겨 붙이되 **면 법선으로 다시** 넣는다 — 매끈한 부품(캐릭터)을 각진 조각상으로
static func append_flat(b: LowPolyMeshBuilder, other: LowPolyMeshBuilder, xform: Transform3D) -> void:
	var saved: Transform3D = b.transform
	b.transform = saved * xform
	for i: int in range(0, other._positions.size(), 3):
		b.color = (other._colors[i] + other._colors[i + 1] + other._colors[i + 2]) / 3.0
		b.add_triangle(other._positions[i], other._positions[i + 2], other._positions[i + 1])
	b.transform = saved
