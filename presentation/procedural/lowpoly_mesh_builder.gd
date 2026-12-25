class_name LowPolyMeshBuilder
extends RefCounted
## 플랫 셰이딩 로우폴리 메시 조립기 (ADR-0010 결정 1, GAME_DESIGN §9.5 "면마다 정점 복제 + 면 법선").
## 삼각형마다 정점 3개를 따로 넣고 면 법선을 단다 — 매끈한 셰이딩 없음. 색은 정점 색(팔레트 sRGB 값 그대로)이라
## 여러 색의 부품이 **재질 하나**(LowPolyPalette.vertex_material — PERFORMANCE_PLAN MM-6)를 공유한다.
## 입력 규칙: 삼각형 꼭짓점은 **바깥에서 볼 때 반시계**(오른손 법칙 법선 = 바깥). Godot 앞면은 시계 방향이라 내보낼 때 뒤집는다.
## 모든 add_* 는 현재 변환(`transform`)을 적용한다.

const BAKE_WARM: Color = Color(1.03, 1.0, 0.95)      # 위를 보는 면(햇볕)
const BAKE_COOL: Color = Color(0.70, 0.76, 0.96)     # 아래를 보는 면(하늘빛 그늘)
const BAKE_CONTACT: float = 0.72                      # 바닥에 닿는 곳의 밝기

var transform: Transform3D = Transform3D.IDENTITY
var color: Color = Color.WHITE

var _positions: PackedVector3Array = PackedVector3Array()
var _normals: PackedVector3Array = PackedVector3Array()
var _colors: PackedColorArray = PackedColorArray()


func triangle_count() -> int:
	return int(_positions.size() / 3.0)


func is_empty() -> bool:
	return _positions.is_empty()


## 삼각형 1개(반시계 입력). 넓이가 0인 삼각형은 버린다.
func add_triangle(a: Vector3, b: Vector3, c: Vector3) -> void:
	var wa: Vector3 = transform * a
	var wb: Vector3 = transform * b
	var wc: Vector3 = transform * c
	var n: Vector3 = (wb - wa).cross(wc - wa)
	if n.length_squared() < 1e-14:
		return
	n = n.normalized()
	# Godot 앞면 = 시계 방향 → a, c, b 순서로 넣는다
	_positions.append(wa)
	_positions.append(wc)
	_positions.append(wb)
	for i: int in range(3):
		_normals.append(n)
		_colors.append(color)


## 사각형(반시계 a→b→c→d) = 삼각형 2개
func add_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	add_triangle(a, b, c)
	add_triangle(a, c, d)


## 볼록 다각형(반시계) — 부채꼴 삼각형 n-2개
func add_polygon(points: PackedVector3Array) -> void:
	for i: int in range(1, points.size() - 1):
		add_triangle(points[0], points[i], points[i + 1])


## 상자. chamfer > 0이면 모서리를 1단 깎는다(면 6 + 모서리 12 + 꼭짓점 8 = 삼각형 44).
func add_box(size: Vector3, center: Vector3 = Vector3.ZERO, chamfer: float = 0.0) -> void:
	var h: Vector3 = size * 0.5
	if chamfer <= 0.0:
		var p: Array[Vector3] = []
		for i: int in range(8):
			p.append(center + Vector3(h.x if (i & 1) else -h.x, h.y if (i & 2) else -h.y, h.z if (i & 4) else -h.z))
		add_quad_facing([p[0], p[1], p[3], p[2]], Vector3.FORWARD)
		add_quad_facing([p[4], p[5], p[7], p[6]], Vector3.BACK)
		add_quad_facing([p[0], p[1], p[5], p[4]], Vector3.DOWN)
		add_quad_facing([p[2], p[3], p[7], p[6]], Vector3.UP)
		add_quad_facing([p[0], p[2], p[6], p[4]], Vector3.LEFT)
		add_quad_facing([p[1], p[3], p[7], p[5]], Vector3.RIGHT)
		return
	var c: float = minf(chamfer, minf(h.x, minf(h.y, h.z)) * 0.95)
	var inner := Vector3(h.x - c, h.y - c, h.z - c)
	var ix: float = inner.x
	var iy: float = inner.y
	var iz: float = inner.z
	# 면: 법선 방향으로 h, 나머지 두 축은 안쪽 범위(i)
	for axis: int in range(3):
		for s: float in [-1.0, 1.0]:
			var q: Array[Vector3] = []
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				q.append(center + _axis_point(axis, s, corner, h, inner))
			add_quad_facing(q, _axis_dir(axis) * s)
	# 모서리 띠: 두 축 방향 부호(s1, s2), 남은 축을 따라 뻗음
	for axis: int in range(3):
		var a1: int = (axis + 1) % 3
		var a2: int = (axis + 2) % 3
		for s1: float in [-1.0, 1.0]:
			for s2: float in [-1.0, 1.0]:
				var q2: Array[Vector3] = []
				for t: float in [-1.0, 1.0]:
					var pa: Vector3 = Vector3.ZERO
					pa[axis] = t * inner[axis]
					pa[a1] = s1 * h[a1]
					pa[a2] = s2 * inner[a2]
					var pb: Vector3 = Vector3.ZERO
					pb[axis] = t * inner[axis]
					pb[a1] = s1 * inner[a1]
					pb[a2] = s2 * h[a2]
					q2.append(center + pa)
					q2.append(center + pb)
				# q2 = [t-: pa, pb, t+: pa, pb] → 사각형 pa(-), pb(-), pb(+), pa(+)
				var outward: Vector3 = Vector3.ZERO
				outward[a1] = s1
				outward[a2] = s2
				add_quad_facing([q2[0], q2[1], q2[3], q2[2]], outward)
	# 꼭짓점 삼각형 8개
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var t1: Vector3 = center + Vector3(sx * h.x, sy * iy, sz * iz)
				var t2: Vector3 = center + Vector3(sx * ix, sy * h.y, sz * iz)
				var t3: Vector3 = center + Vector3(sx * ix, sy * iy, sz * h.z)
				add_triangle_facing(t1, t2, t3, Vector3(sx, sy, sz))


## 원기둥·원뿔대(밑 반지름 r0, 위 반지름 r1 — r1 = 0이면 원뿔). 바닥 y = base_y, 높이 height. 세그먼트 radial.
## 삼각형 = 옆 radial·2(원뿔이면 radial) + 뚜껑 radial−2씩.
func add_cylinder(r0: float, r1: float, height: float, radial: int, base: Vector3 = Vector3.ZERO,
		cap_bottom: bool = true, cap_top: bool = true, angle_offset: float = 0.0) -> void:
	var n: int = maxi(radial, 3)
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in range(n):
		var ang: float = angle_offset + TAU * float(i) / float(n)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		bottom.append(base + dir * r0)
		top.append(base + Vector3(0.0, height, 0.0) + dir * r1)
	var apex: Vector3 = base + Vector3(0.0, height, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		if r1 <= 0.0:
			add_triangle_facing(bottom[i], bottom[j], apex, _radial_out(bottom[i], bottom[j], base))
		else:
			add_quad_facing([bottom[i], bottom[j], top[j], top[i]], _radial_out(bottom[i], bottom[j], base))
	if cap_bottom and r0 > 0.0:
		add_fan_facing(bottom, Vector3.DOWN)
	if cap_top and r1 > 0.0:
		add_fan_facing(top, Vector3.UP)


## 낮은 다면 구(위도 rings, 경도 radial) — 반지름 축별(타원체). 삼각형 = radial·2 + radial·2·(rings−2).
func add_sphere(radii: Vector3, radial: int, rings: int, center: Vector3 = Vector3.ZERO, angle_offset: float = 0.0) -> void:
	var n: int = maxi(radial, 3)
	var m: int = maxi(rings, 2)
	var grid: Array[PackedVector3Array] = []
	for r: int in range(1, m):
		var phi: float = PI * float(r) / float(m)
		var row := PackedVector3Array()
		for i: int in range(n):
			var ang: float = angle_offset + TAU * float(i) / float(n)
			row.append(center + Vector3(sin(phi) * cos(ang) * radii.x, cos(phi) * radii.y, sin(phi) * sin(ang) * radii.z))
		grid.append(row)
	var north: Vector3 = center + Vector3(0.0, radii.y, 0.0)
	var south: Vector3 = center - Vector3(0.0, radii.y, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		add_triangle_facing(north, grid[0][j], grid[0][i], (grid[0][i] + grid[0][j] + north) / 3.0 - center)
		var last: PackedVector3Array = grid[grid.size() - 1]
		add_triangle_facing(south, last[i], last[j], (last[i] + last[j] + south) / 3.0 - center)
	for r: int in range(grid.size() - 1):
		var a: PackedVector3Array = grid[r]
		var b: PackedVector3Array = grid[r + 1]
		for i: int in range(n):
			var j: int = (i + 1) % n
			add_quad_facing([a[i], a[j], b[j], b[i]], (a[i] + a[j] + b[i] + b[j]) * 0.25 - center)


## 반구(위쪽, 바닥 없음 선택) — 돔·버섯갓·헬멧
func add_dome(radii: Vector3, radial: int, rings: int, center: Vector3 = Vector3.ZERO, cap_bottom: bool = true) -> void:
	var n: int = maxi(radial, 3)
	var m: int = maxi(rings, 1)
	var rows: Array[PackedVector3Array] = []
	for r: int in range(m + 1):
		var phi: float = (PI * 0.5) * float(r) / float(m)   # 0 = 꼭대기, PI/2 = 적도
		var row := PackedVector3Array()
		for i: int in range(n):
			var ang: float = TAU * float(i) / float(n)
			row.append(center + Vector3(sin(phi) * cos(ang) * radii.x, cos(phi) * radii.y, sin(phi) * sin(ang) * radii.z))
		rows.append(row)
	var top: Vector3 = center + Vector3(0.0, radii.y, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		add_triangle_facing(top, rows[1][j], rows[1][i], (rows[1][i] + rows[1][j] + top) / 3.0 - center)
	for r: int in range(1, m):
		for i: int in range(n):
			var j: int = (i + 1) % n
			add_quad_facing([rows[r][i], rows[r][j], rows[r + 1][j], rows[r + 1][i]],
					(rows[r][i] + rows[r + 1][j]) * 0.5 - center)
	if cap_bottom:
		add_fan_facing(rows[m], Vector3.DOWN)


## 원판(위를 보는 부채꼴, y = 0 평면) — 블롭 그림자·볼·챙
func add_disc(radius: float, segments: int, center: Vector3 = Vector3.ZERO, normal_up: bool = true) -> void:
	var pts := PackedVector3Array()
	var n: int = maxi(segments, 3)
	for i: int in range(n):
		var ang: float = TAU * float(i) / float(n)
		pts.append(center + Vector3(cos(ang) * radius, 0.0, sin(ang) * radius))
	add_fan_facing(pts, Vector3.UP if normal_up else Vector3.DOWN)


## 삼각 기둥: 단면 삼각형(밑변 width, 높이 height, x-y 평면), 깊이 depth(z). 삼각형 8개.
func add_prism(width: float, height: float, depth: float, center: Vector3 = Vector3.ZERO) -> void:
	var hz: float = depth * 0.5
	var a := Vector3(-width * 0.5, -height * 0.5, 0.0)
	var b := Vector3(width * 0.5, -height * 0.5, 0.0)
	var c := Vector3(0.0, height * 0.5, 0.0)
	var f: Array[Vector3] = [center + a + Vector3(0, 0, -hz), center + b + Vector3(0, 0, -hz), center + c + Vector3(0, 0, -hz)]
	var k: Array[Vector3] = [center + a + Vector3(0, 0, hz), center + b + Vector3(0, 0, hz), center + c + Vector3(0, 0, hz)]
	add_triangle_facing(f[0], f[1], f[2], Vector3.FORWARD)
	add_triangle_facing(k[0], k[1], k[2], Vector3.BACK)
	for i: int in range(3):
		var j: int = (i + 1) % 3
		var mid: Vector3 = (f[i] + f[j]) * 0.5 - center
		mid.z = 0.0
		add_quad_facing([f[i], f[j], k[j], k[i]], mid)


## 토러스(x-z 평면의 고리) — 목도리·안경·톱니. 삼각형 = radial·tube·2.
func add_torus(major: float, minor: float, radial: int, tube: int, center: Vector3 = Vector3.ZERO,
		arc: float = TAU) -> void:
	var n: int = maxi(radial, 3)
	var m: int = maxi(tube, 3)
	var full: bool = is_equal_approx(arc, TAU)
	var count: int = n if full else n + 1
	var rings: Array[PackedVector3Array] = []
	for i: int in range(count):
		var u: float = arc * float(i) / float(n)
		var ring := PackedVector3Array()
		for j: int in range(m):
			var v: float = TAU * float(j) / float(m)
			var r: float = major + minor * cos(v)
			ring.append(center + Vector3(r * cos(u), minor * sin(v), r * sin(u)))
		rings.append(ring)
	var segs: int = n
	for i: int in range(segs):
		var a: PackedVector3Array = rings[i]
		var b: PackedVector3Array = rings[(i + 1) % count]
		var cu: float = arc * (float(i) + 0.5) / float(n)
		var ring_center: Vector3 = center + Vector3(major * cos(cu), 0.0, major * sin(cu))
		for j: int in range(m):
			var k: int = (j + 1) % m
			add_quad_facing([a[j], b[j], b[k], a[k]], (a[j] + b[k]) * 0.5 - ring_center)


## 띠(곡선을 따라가는 납작한 줄) — 입 모양 등. points는 x-y 평면, 두께 width(y), 깊이 depth(z, 앞으로 −z).
func add_strip(points: PackedVector2Array, width: float, depth: float, center: Vector3 = Vector3.ZERO) -> void:
	for i: int in range(points.size() - 1):
		var p0: Vector2 = points[i]
		var p1: Vector2 = points[i + 1]
		var d: Vector2 = (p1 - p0).normalized()
		var nrm := Vector2(-d.y, d.x) * (width * 0.5)
		var a := Vector3(p0.x - nrm.x, p0.y - nrm.y, 0.0) + center
		var b := Vector3(p1.x - nrm.x, p1.y - nrm.y, 0.0) + center
		var c := Vector3(p1.x + nrm.x, p1.y + nrm.y, 0.0) + center
		var e := Vector3(p0.x + nrm.x, p0.y + nrm.y, 0.0) + center
		var front: Vector3 = Vector3(0.0, 0.0, -depth)
		add_quad_facing([a + front, b + front, c + front, e + front], Vector3.FORWARD)
		add_quad_facing([a + front, b + front, b, a], Vector3(-nrm.x, -nrm.y, 0.0))
		add_quad_facing([e + front, c + front, c, e], Vector3(nrm.x, nrm.y, 0.0))


## 울퉁불퉁한 구(바위·구름·섬 뿌리) — add_sphere와 같은 격자에 반지름을 rng로 흔든다(결정적: 같은 seed = 같은 모양)
func add_blob(radii: Vector3, radial: int, rings: int, center: Vector3, jitter: float, rng: RandomNumberGenerator) -> void:
	var n: int = maxi(radial, 3)
	var m: int = maxi(rings, 2)
	var grid: Array[PackedVector3Array] = []
	for r: int in range(1, m):
		var phi: float = PI * float(r) / float(m)
		var row := PackedVector3Array()
		for i: int in range(n):
			var ang: float = TAU * float(i) / float(n) + rng.randf_range(-0.15, 0.15)
			var k: float = 1.0 + rng.randf_range(-jitter, jitter)
			row.append(center + Vector3(sin(phi) * cos(ang) * radii.x * k, cos(phi) * radii.y * k, sin(phi) * sin(ang) * radii.z * k))
		grid.append(row)
	var north: Vector3 = center + Vector3(0.0, radii.y * (1.0 + rng.randf_range(-jitter, jitter) * 0.5), 0.0)
	var south: Vector3 = center - Vector3(0.0, radii.y * (1.0 + rng.randf_range(-jitter, jitter) * 0.5), 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		add_triangle_facing(north, grid[0][j], grid[0][i], (grid[0][i] + grid[0][j] + north) / 3.0 - center)
		var last: PackedVector3Array = grid[grid.size() - 1]
		add_triangle_facing(south, last[i], last[j], (last[i] + last[j] + south) / 3.0 - center)
	for r: int in range(grid.size() - 1):
		var a: PackedVector3Array = grid[r]
		var b: PackedVector3Array = grid[r + 1]
		for i: int in range(n):
			var j: int = (i + 1) % n
			add_quad_facing([a[i], a[j], b[j], b[i]], (a[i] + a[j] + b[i] + b[j]) * 0.25 - center)


## 둥근 상자(초타원체 — "보석 같은 둥근 상자", GAME_DESIGN §3.1 몸통): 지수 roundness(2 = 타원체, 4 = 둥근 모서리 상자, 클수록 각짐).
## 위도 rings·경도 radial 격자를 초타원 꼴로 민다. 삼각형 = radial·2 + radial·2·(rings−2)
func add_rounded_box(size: Vector3, center: Vector3, roundness: float, radial: int, rings: int) -> void:
	var n: int = maxi(radial, 4)
	var m: int = maxi(rings, 3)
	var e: float = 2.0 / maxf(roundness, 1.0)
	var h: Vector3 = size * 0.5
	var grid: Array[PackedVector3Array] = []
	for r: int in range(1, m):
		var lat: float = PI * 0.5 - PI * float(r) / float(m)   # +π/2(위) → −π/2(아래)
		var row := PackedVector3Array()
		for i: int in range(n):
			var lon: float = TAU * float(i) / float(n) + PI / float(n)
			var cl: float = _spow(cos(lat), e)
			row.append(center + Vector3(h.x * cl * _spow(cos(lon), e), h.y * _spow(sin(lat), e), h.z * cl * _spow(sin(lon), e)))
		grid.append(row)
	var north: Vector3 = center + Vector3(0.0, h.y, 0.0)
	var south: Vector3 = center - Vector3(0.0, h.y, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		add_triangle_facing(north, grid[0][j], grid[0][i], (grid[0][i] + grid[0][j] + north) / 3.0 - center)
		var last: PackedVector3Array = grid[grid.size() - 1]
		add_triangle_facing(south, last[i], last[j], (last[i] + last[j] + south) / 3.0 - center)
	for r: int in range(grid.size() - 1):
		var a: PackedVector3Array = grid[r]
		var b: PackedVector3Array = grid[r + 1]
		for i: int in range(n):
			var j: int = (i + 1) % n
			add_quad_facing([a[i], a[j], b[j], b[i]], (a[i] + a[j] + b[i] + b[j]) * 0.25 - center)


static func _spow(v: float, e: float) -> float:
	return signf(v) * pow(absf(v), e)


## 다른 빌더의 삼각형을 현재 변환·색 무시하고 그대로 붙인다(이미 변환된 값)
func append_builder(other: LowPolyMeshBuilder) -> void:
	_positions.append_array(other._positions)
	_normals.append_array(other._normals)
	_colors.append_array(other._colors)


## (P4-W) 다른 빌더의 삼각형을 xform으로 옮겨 붙인다 — 위치 = xform, 법선 = 역전치 기저(회전·배율. 거울 변환은 쓰지 않는다 — 감김이 뒤집힌다).
## 색은 그대로. 부품 빌더(보코 부품 등)를 한 메시로 모을 때(보코 동상)
func append_transformed(other: LowPolyMeshBuilder, xform: Transform3D) -> void:
	var nb: Basis = xform.basis.inverse().transposed()
	for i: int in range(other._positions.size()):
		_positions.append(xform * other._positions[i])
		_normals.append((nb * other._normals[i]).normalized())
	_colors.append_array(other._colors)


## (P4-W) 모든 정점 색을 한 색조로 — 밝기는 원래 색의 휘도를 따른다(얼굴판은 밝은 금, 눈은 어두운 금 — 동상이 한 덩어리로 뭉개지지 않게).
## 원래 휘도 0 → target × lo, 1 → target × hi(채널마다 0~1로 자름)
func tint(target: Color, lo: float = 0.55, hi: float = 1.2) -> void:
	for i: int in range(_colors.size()):
		var k: float = lerpf(lo, hi, _colors[i].get_luminance())
		_colors[i] = Color(clampf(target.r * k, 0.0, 1.0), clampf(target.g * k, 0.0, 1.0), clampf(target.b * k, 0.0, 1.0), 1.0)


## (그림 다듬기 — D-193) **구운 빛**: 정점 색에 부드러운 명암을 미리 칠한다 — 실행 중 비용 0, 그림자를 끈 낮음 품질에서도 입체로 보인다.
##   · 위를 보는 면 = 따뜻하게 · 아래를 보는 면 = 푸른 그늘(BAKE_WARM · BAKE_COOL — 세로 방향만 보므로 소품을 돌려 놓아도 맞다)
##   · contact > 0 = 바닥(y = 0)에서 contact m까지 살짝 어둡게(땅에 붙어 보인다)
##   · strength 0 = 그대로 · 1 = 표준. 알파는 그대로 둔다
func bake_light(contact: float = 0.0, strength: float = 1.0) -> LowPolyMeshBuilder:
	for i: int in range(_colors.size()):
		var k: float = smoothstep(-1.0, 0.9, _normals[i].y)
		var t: Color = BAKE_COOL.lerp(BAKE_WARM, k)
		var ao: float = 1.0 if contact <= 0.0 else lerpf(BAKE_CONTACT, 1.0, smoothstep(0.0, contact, _positions[i].y))
		var c: Color = _colors[i]
		_colors[i] = Color(clampf(c.r * lerpf(1.0, t.r * ao, strength), 0.0, 1.0), clampf(c.g * lerpf(1.0, t.g * ao, strength), 0.0, 1.0),
				clampf(c.b * lerpf(1.0, lerpf(ao, 1.0, 0.25) * t.b, strength), 0.0, 1.0), c.a)
	return self


## (D-193) from번째 정점부터 높이로 물들인다: y0 = low 색을 곱하고 y1 = high 색을 곱함(나무 잎 아래쪽 그늘 · 구름 밑면). 정점 번호 = vertex_count()
func grade_height(from: int, y0: float, y1: float, low: Color, high: Color) -> void:
	for i: int in range(from, _colors.size()):
		var g: Color = low.lerp(high, smoothstep(y0, y1, _positions[i].y))
		var c: Color = _colors[i]
		_colors[i] = Color(clampf(c.r * g.r, 0.0, 1.0), clampf(c.g * g.g, 0.0, 1.0), clampf(c.b * g.b, 0.0, 1.0), c.a)


## (D-193) from번째 정점부터 y0 아래를 y0으로 눌러 바닥을 납작하게(구름 밑면)
func flatten_below(from: int, y0: float) -> void:
	for i: int in range(from, _positions.size()):
		if _positions[i].y < y0:
			_positions[i].y = y0


## (D-193) from번째 정점부터 법선을 toward 쪽으로 눕힌다(구름 · 잎 뭉치 — 그늘진 면이 덜 거칠어 폭신하다)
func soften_normals(from: int, toward: Vector3, amount: float) -> void:
	for i: int in range(from, _normals.size()):
		_normals[i] = _normals[i].lerp(toward, amount).normalized()


## (D-193) from번째 정점부터 **매끈한 법선**: 같은 자리 정점의 면 법선을 넓이로 섞는다(사이 각이 max_angle_deg보다 크면 모서리로 남긴다) —
## 캐릭터처럼 둥글어야 귀여운 것만. 땅 · 나무 · 바위는 면이 보이는 로우폴리 그대로(GAME_DESIGN 9.1절 A1)
func smooth_normals(from: int, max_angle_deg: float = 70.0) -> void:
	var limit: float = cos(deg_to_rad(max_angle_deg))
	var at: Dictionary = {}   # 자리(0.1 mm) → 정점 번호들
	for i: int in range(from, _positions.size()):
		var key := Vector3i((_positions[i] * 10000.0).round())
		if not at.has(key):
			at[key] = PackedInt32Array()
		var list: PackedInt32Array = at[key]
		list.append(i)
		at[key] = list
	var face := PackedVector3Array()       # 면 법선 × 넓이(정점마다)
	face.resize(_positions.size() - from)
	for t: int in range(from, _positions.size(), 3):
		var n: Vector3 = (_positions[t + 2] - _positions[t]).cross(_positions[t + 1] - _positions[t])
		for k: int in range(3):
			face[t - from + k] = n
	var out: PackedVector3Array = _normals.duplicate()
	for key: Vector3i in at:
		var list: PackedInt32Array = at[key]
		for i: int in list:
			var sum := Vector3.ZERO
			for j: int in list:
				if _normals[i].dot(_normals[j]) >= limit:
					sum += face[j - from]
			if sum.length_squared() > 1e-18:
				out[i] = sum.normalized()
	_normals = out


## 지금까지 넣은 정점 수(grade_height · smooth_normals의 from)
func vertex_count() -> int:
	return _positions.size()


## 표면 1개짜리 ArrayMesh. 비었으면 빈 ArrayMesh(표면 0).
func commit(material: Material = null) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if _positions.is_empty():
		return mesh
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _positions
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if material != null:
		mesh.surface_set_material(0, material)
	return mesh


## 메시의 삼각형 수(모든 표면, 색인 있으면 색인 기준) — PB-T01이 쓴다
static func count_triangles(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	var total: int = 0
	for s: int in range(mesh.get_surface_count()):
		var arrays: Array = mesh.surface_get_arrays(s)
		var idx: Variant = arrays[Mesh.ARRAY_INDEX]
		if idx is PackedInt32Array and (idx as PackedInt32Array).size() > 0:
			total += int((idx as PackedInt32Array).size() / 3.0)
		else:
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			total += int(verts.size() / 3.0)
	return total


# ---------------------------------------------------------------- 방향 지정 도우미(꼭짓점 순서를 몰라도 바깥 방향만 주면 된다)

func add_triangle_facing(a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	var n: Vector3 = (b - a).cross(c - a)
	if n.dot(outward) < 0.0:
		add_triangle(a, c, b)
	else:
		add_triangle(a, b, c)


func add_quad_facing(q: Array, outward: Vector3) -> void:
	var a: Vector3 = q[0]
	var b: Vector3 = q[1]
	var c: Vector3 = q[2]
	var d: Vector3 = q[3]
	add_triangle_facing(a, b, c, outward)
	add_triangle_facing(a, c, d, outward)


## 꼭짓점마다 색이 다른 사각형(빛 띠 — 가장자리 · 끝이 옅어진다). shades = q와 같은 차례
func add_quad_shaded(q: Array, shades: Array[Color], outward: Vector3) -> void:
	for tri: Array in [[0, 1, 2], [0, 2, 3]]:
		var from: int = _positions.size()
		add_triangle_facing(q[tri[0]], q[tri[1]], q[tri[2]], outward)
		for i: int in range(from, _positions.size()):
			for k: int in tri:
				if _positions[i].is_equal_approx(transform * (q[k] as Vector3)):
					_colors[i] = shades[k]


func add_fan_facing(points: PackedVector3Array, outward: Vector3) -> void:
	for i: int in range(1, points.size() - 1):
		add_triangle_facing(points[0], points[i], points[i + 1], outward)


static func _radial_out(p: Vector3, q: Vector3, base: Vector3) -> Vector3:
	var m: Vector3 = (p + q) * 0.5 - base
	m.y = 0.0
	return m


static func _axis_dir(axis: int) -> Vector3:
	if axis == 0:
		return Vector3.RIGHT
	if axis == 1:
		return Vector3.UP
	return Vector3.BACK


static func _axis_point(axis: int, s: float, corner: Vector2, h: Vector3, inner: Vector3) -> Vector3:
	var p := Vector3.ZERO
	var a1: int = (axis + 1) % 3
	var a2: int = (axis + 2) % 3
	p[axis] = s * h[axis]
	p[a1] = corner.x * inner[a1]
	p[a2] = corner.y * inner[a2]
	return p
