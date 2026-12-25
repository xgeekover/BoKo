class_name SmoothMeshBuilder
extends LowPolyMeshBuilder
## 매끈한 메시 조립기(그림 다듬기 — D-193, ART_POLISH 2절 "캐릭터와 꾸미기는 둥글고 매끈하게"). LowPolyMeshBuilder에 **격자 곡면**을 더한다:
## 점 격자(줄 × 칸)의 이웃에서 법선을 계산해 넣으므로 면이 적어도 둥글게 보인다(셰이더 · 텍스처 없음 — 재질은 같은 정점 색 재질).
## 각진 부품(add_box 등)은 부모 것을 그대로 섞어 쓴다. 모든 add_*는 지금 변환(`transform`)과 색(`color`)을 적용한다.
## 도우미가 다섯: add_ball(공 · 달걀) · add_lathe(돌림 — 모자 · 병 모양) · add_loft(높이마다 다른 둥근 단면 — 몸통) · add_tube(굽은 줄 — 띠 · 입 · 팔) ·
##   add_pillow(납작한 꼴에 볼록한 앞뒤 — 잎 · 별 · 깃발 · 눈). 표면에 붙는 그림(눈 · 볼 · 얼굴판)은 add_pillow의 base(자리 → 바탕 z)로 굽힌다.

const CREASE_DEG: float = 48.0        # 돌림 옆모습에서 이보다 크게 꺾이면 모서리로 남긴다


## 격자 곡면. rows[r][i] = 점(줄마다 칸 수 같음). ring = 칸이 한 바퀴 이어짐. facing = 바깥쪽(0이면 격자 가운데에서 바깥으로).
## row_colors가 있으면 줄마다 그 색(줄 사이는 부드럽게 섞인다). 한 점으로 모인 줄(꼭지)은 삼각형 부채가 된다
func add_grid(rows: Array[PackedVector3Array], ring: bool, facing: Vector3 = Vector3.ZERO, row_colors: PackedColorArray = PackedColorArray()) -> void:
	var m: int = rows.size()
	if m < 2 or rows[0].size() < 2:
		return
	var n: int = rows[0].size()
	var half: int = int(n * 0.5)
	var third: int = int(n / 3.0)
	var p: Array[PackedVector3Array] = []
	var mid := Vector3.ZERO
	for r: int in range(m):
		var row := PackedVector3Array()
		row.resize(n)
		for i: int in range(n):
			row[i] = transform * rows[r][i]
			mid += row[i]
		p.append(row)
	mid /= float(m * n)
	# 줄이 한 점으로 모였나(꼭지)
	var tip: Array[bool] = []
	for r: int in range(m):
		tip.append(p[r][0].distance_squared_to(p[r][half]) < 1e-10 and p[r][0].distance_squared_to(p[r][third]) < 1e-10)
	var nrm: Array[PackedVector3Array] = []
	var agree: float = 0.0
	var out_dir: Vector3 = (transform.basis * facing) if facing != Vector3.ZERO else Vector3.ZERO
	for r: int in range(m):
		var line := PackedVector3Array()
		line.resize(n)
		var above: PackedVector3Array = p[maxi(r - 1, 0)]
		var below: PackedVector3Array = p[mini(r + 1, m - 1)]
		var here: PackedVector3Array = p[r]
		if tip[r]:
			here = below if r == 0 else above          # 꼭지의 가로 방향 = 옆 줄의 가로 방향
		var sum := Vector3.ZERO
		for i: int in range(n):
			var a: int = (i + n - 1) % n if ring else maxi(i - 1, 0)
			var b: int = (i + 1) % n if ring else mini(i + 1, n - 1)
			var v: Vector3 = (here[b] - here[a]).cross(below[i] - above[i])
			line[i] = v
			sum += v.normalized()
		if tip[r]:
			line.fill(sum.normalized())
		else:
			for i: int in range(n):
				line[i] = line[i].normalized()
		for i: int in range(n):
			agree += line[i].dot(out_dir if out_dir != Vector3.ZERO else p[r][i] - mid)
		nrm.append(line)
	var s: float = 1.0 if agree >= 0.0 else -1.0
	var graded: bool = row_colors.size() == m
	for r: int in range(m - 1):
		var c0: Color = row_colors[r] if graded else color
		var c1: Color = row_colors[r + 1] if graded else color
		for i: int in range(n if ring else n - 1):
			var j: int = (i + 1) % n
			# 가로 × 세로 = 바깥(s > 0)이면 (r,i) → (r,j) → (r+1,j)가 반시계 — Godot 앞면은 시계 방향이라 뒤집어 넣는다
			if s > 0.0:
				if not tip[r]:
					_tri(p[r][i], p[r + 1][j], p[r][j], nrm[r][i], nrm[r + 1][j], nrm[r][j], c0, c1, c0)
				if not tip[r + 1]:
					_tri(p[r][i], p[r + 1][i], p[r + 1][j], nrm[r][i], nrm[r + 1][i], nrm[r + 1][j], c0, c1, c1)
			else:
				if not tip[r]:
					_tri(p[r][i], p[r][j], p[r + 1][j], -nrm[r][i], -nrm[r][j], -nrm[r + 1][j], c0, c0, c1)
				if not tip[r + 1]:
					_tri(p[r][i], p[r + 1][j], p[r + 1][i], -nrm[r][i], -nrm[r + 1][j], -nrm[r + 1][i], c0, c1, c1)


## 시계 방향(앞면) 삼각형 하나. 넓이가 없으면 버리고, 섞인 법선이 면과 반대로 누웠으면(얇게 접힌 챙 끝) 면 법선을 쓴다
func _tri(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	var g: Vector3 = (c - a).cross(b - a)
	if g.length_squared() < 1e-15:
		return
	if g.dot(na + nb + nc) <= 0.0:
		var flat: Vector3 = g.normalized()
		_put(a, b, c, flat, flat, flat)
	else:
		_put(a, b, c, na, nb, nc)
	_colors.append(ca)
	_colors.append(cb)
	_colors.append(cc)


## 공 · 달걀(축마다 반지름). top_cut · bottom_cut(0~1) = 위 · 아래를 잘라 낸 비율(반구 = bottom_cut 0.5)
func add_ball(radii: Vector3, radial: int, rings: int, center: Vector3 = Vector3.ZERO, bottom_cut: float = 0.0) -> void:
	var rows: Array[PackedVector3Array] = []
	for r: int in range(rings + 1):
		var phi: float = PI * (1.0 - bottom_cut) * float(r) / float(rings)
		var row := PackedVector3Array()
		for i: int in range(radial):
			var ang: float = TAU * float(i) / float(radial)
			row.append(center + Vector3(sin(phi) * cos(ang) * radii.x, cos(phi) * radii.y, sin(phi) * sin(ang) * radii.z))
		rows.append(row)
	add_grid(rows, true)


## 돌림 곡면: 옆모습 점(x = 반지름, y = 높이 — 위에서 아래로)을 세로축 둘레로 돌린다. squash = (x, z) 배율. 크게 꺾인 곳은 모서리로 남긴다
func add_lathe(profile: PackedVector2Array, radial: int, center: Vector3 = Vector3.ZERO, squash: Vector2 = Vector2.ONE, crease_deg: float = CREASE_DEG) -> void:
	var from: int = 0
	for k: int in range(1, profile.size()):
		var last: bool = k == profile.size() - 1
		if not last:
			var d0: Vector2 = (profile[k] - profile[k - 1]).normalized()
			var d1: Vector2 = (profile[k + 1] - profile[k]).normalized()
			if rad_to_deg(absf(d0.angle_to(d1))) < crease_deg:
				continue
		var rows: Array[PackedVector3Array] = []
		for q: int in range(from, k + 1):
			var row := PackedVector3Array()
			for i: int in range(radial):
				var ang: float = TAU * float(i) / float(radial)
				row.append(center + Vector3(cos(ang) * profile[q].x * squash.x, profile[q].y, sin(ang) * profile[q].x * squash.y))
			rows.append(row)
		# 바깥 = 옆모습이 내려가는 방향의 바깥쪽
		var a: Vector2 = profile[from]
		var b: Vector2 = profile[k]
		add_grid(rows, true, Vector3.UP * signf(b.x - a.x) if absf(b.y - a.y) < absf(b.x - a.x) * 0.6 and absf(b.x - a.x) > 0.0001 else Vector3.ZERO)
		from = k


## 둥근 단면을 쌓은 몸통: levels = (높이 y, 반폭 x, 반깊이 z, 단면 지수 — 2 = 타원 · 4 = 둥근 네모) 위에서 아래로. x = z = 0이면 꼭지
func add_loft(levels: Array[Vector4], radial: int, center: Vector3 = Vector3.ZERO, row_colors: PackedColorArray = PackedColorArray()) -> void:
	var rows: Array[PackedVector3Array] = []
	for lv: Vector4 in levels:
		var e: float = 2.0 / maxf(lv.w, 1.0)
		var row := PackedVector3Array()
		for i: int in range(radial):
			var ang: float = TAU * (float(i) + 0.5) / float(radial)
			row.append(center + Vector3(lv.y * _spow(cos(ang), e), lv.x, lv.z * _spow(sin(ang), e)))
		rows.append(row)
	add_grid(rows, true, Vector3.ZERO, row_colors)


## 부드러운 네모 상자(모서리 반지름 radius — 장난감 블록 느낌): 여섯 면은 평평하고 모서리만 둥글다(법선을 식으로 넣어 면이 우글거리지 않는다).
## 삼각형 = steps 1이면 60 · 2이면 164
func add_soft_box(size: Vector3, center: Vector3 = Vector3.ZERO, radius: float = 0.02, steps: int = 1) -> void:
	var h: Vector3 = size * 0.5
	var r: float = minf(radius, minf(h.x, minf(h.y, h.z)) * 0.98)
	var rows: Array[PackedVector3Array] = []
	var dirs: Array[PackedVector3Array] = []
	for side: float in [1.0, -1.0]:
		for k: int in range(steps + 1):
			var a: float = PI * 0.5 * float(k if side > 0.0 else steps - k) / float(steps)
			var row := PackedVector3Array()
			var dir := PackedVector3Array()
			for q: int in range(4):
				var sx: float = 1.0 if q == 0 or q == 3 else -1.0
				var sz: float = 1.0 if q < 2 else -1.0
				for j: int in range(steps + 1):
					var f: float = PI * 0.5 * (float(q) + float(j) / float(steps))
					var n := Vector3(cos(f) * sin(a), side * cos(a), sin(f) * sin(a))
					dir.append(n)
					row.append(center + Vector3(sx * (h.x - r), side * (h.y - r), sz * (h.z - r)) + n * r)
			rows.append(row)
			dirs.append(dir)
	var nb: Basis = transform.basis.inverse().transposed()
	var top: PackedVector3Array = rows[0]
	var low: PackedVector3Array = rows[rows.size() - 1]
	var up: Vector3 = (nb * Vector3.UP).normalized()
	for i: int in range(1, top.size() - 1):                                # 위 · 아래 평평한 면
		_face(transform * top[0], transform * top[i], transform * top[i + 1], up, up, up)
		_face(transform * low[0], transform * low[i], transform * low[i + 1], -up, -up, -up)
	for m: int in range(rows.size() - 1):
		for i: int in range(top.size()):
			var j: int = (i + 1) % top.size()
			var a: Vector3 = transform * rows[m][i]
			var b: Vector3 = transform * rows[m][j]
			var c: Vector3 = transform * rows[m + 1][j]
			var d: Vector3 = transform * rows[m + 1][i]
			var na: Vector3 = (nb * dirs[m][i]).normalized()
			var nc: Vector3 = (nb * dirs[m + 1][j]).normalized()
			_face(a, b, c, na, (nb * dirs[m][j]).normalized(), nc)
			_face(a, c, d, na, nc, (nb * dirs[m + 1][i]).normalized())


## 삼각형 하나(꼭짓점마다 법선) — 법선 쪽이 앞이 되게 감는다. 넓이가 없으면 버린다
func _face(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
	var g: Vector3 = (b - a).cross(c - a)
	if g.length_squared() < 1e-16:
		return
	if g.dot(na + nb + nc) > 0.0:
		_put(a, c, b, na, nc, nb)
	else:
		_put(a, b, c, na, nb, nc)
	for k: int in range(3):
		_colors.append(color)


## 굽은 줄: path를 따라 반지름 radii(하나면 모두 같음)의 둥근 단면. closed = 고리. 열린 줄의 끝은 둥글게 닫는다(round_ends)
func add_tube(path: PackedVector3Array, radii: PackedFloat32Array, radial: int, closed: bool = false, round_ends: bool = true, flat: float = 1.0,
		up: Vector3 = Vector3.ZERO) -> void:
	var m: int = path.size()
	if m < 2:
		return
	var rows: Array[PackedVector3Array] = []
	var side := Vector3.ZERO
	for k: int in range(m):
		var prev: Vector3 = path[(k + m - 1) % m] if closed else path[maxi(k - 1, 0)]
		var next: Vector3 = path[(k + 1) % m] if closed else path[mini(k + 1, m - 1)]
		var dir: Vector3 = (next - prev).normalized()
		if up != Vector3.ZERO:
			side = up.cross(dir).normalized()
		elif side == Vector3.ZERO:
			side = (Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).cross(dir).normalized()
		else:
			side = (side - dir * side.dot(dir)).normalized()
		var over: Vector3 = dir.cross(side)
		var r: float = radii[k] if radii.size() > 1 else radii[0]
		if not closed and round_ends and k == 0:
			rows.append(_tube_ring(path[k] - dir * r, side, over, 0.0, radial, flat))
			rows.append(_tube_ring(path[k] - dir * r * 0.62, side, over, r * 0.72, radial, flat))
		rows.append(_tube_ring(path[k], side, over, r, radial, flat))
		if not closed and round_ends and k == m - 1:
			rows.append(_tube_ring(path[k] + dir * r * 0.62, side, over, r * 0.72, radial, flat))
			rows.append(_tube_ring(path[k] + dir * r, side, over, 0.0, radial, flat))
	if closed:
		rows.append(rows[0])
		_add_ring_grid(rows, path)
	else:
		_add_ring_grid(rows, PackedVector3Array())


static func _tube_ring(at: Vector3, side: Vector3, over: Vector3, r: float, radial: int, flat: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i: int in range(radial):
		var a: float = TAU * float(i) / float(radial)
		out.append(at + side * cos(a) * r + over * sin(a) * r * flat)
	return out


## 줄 격자의 바깥 = 단면 가운데에서 바깥(격자 전체 가운데로 재면 고리 안쪽이 뒤집힌다) — 첫 줄 둘로 방향만 정하고 넘긴다
func _add_ring_grid(rows: Array[PackedVector3Array], loop: PackedVector3Array) -> void:
	var a: PackedVector3Array = rows[mini(2, rows.size() - 2)]
	var b: PackedVector3Array = rows[mini(3, rows.size() - 1)]
	var c := Vector3.ZERO
	for q: Vector3 in a:
		c += q
	c /= float(a.size())
	var flip: bool = (a[1] - a[a.size() - 1]).cross(b[0] - a[0]).dot(a[0] - c) < 0.0
	var use: Array[PackedVector3Array] = rows
	if flip:
		use = []
		for row: PackedVector3Array in rows:
			var back: PackedVector3Array = row.duplicate()
			back.reverse()
			use.append(back)
	_add_oriented(use, loop.size() > 0)


## 방향이 이미 맞은 격자(가로 × 세로 = 바깥)를 그대로 넣는다. looped = 줄도 한 바퀴(첫 줄 = 끝 줄)
func _add_oriented(rows: Array[PackedVector3Array], looped: bool) -> void:
	var m: int = rows.size()
	var n: int = rows[0].size()
	var half: int = int(n * 0.5)
	var from: int = _positions.size()
	var p: Array[PackedVector3Array] = []
	for row: PackedVector3Array in rows:
		p.append(transform * row)
	var mirrored: bool = transform.basis.determinant() < 0.0
	var nrm: Array[PackedVector3Array] = []
	for r: int in range(m):
		var above: PackedVector3Array = p[r - 1] if r > 0 else (p[m - 2] if looped else p[0])
		var below: PackedVector3Array = p[r + 1] if r < m - 1 else (p[1] if looped else p[m - 1])
		var here: PackedVector3Array = p[r]
		var at_tip: bool = here[0].distance_squared_to(here[half]) < 1e-12
		if at_tip:
			here = below if r == 0 else above
		var line := PackedVector3Array()
		var sum := Vector3.ZERO
		for i: int in range(n):
			var v: Vector3 = (here[(i + 1) % n] - here[(i + n - 1) % n]).cross(below[i] - above[i]).normalized()
			line.append(-v if mirrored else v)
			sum += line[i]
		if at_tip:
			line.fill(sum.normalized())
		nrm.append(line)
	for r: int in range(m - 1):
		var top_tip: bool = p[r][0].distance_squared_to(p[r][half]) < 1e-12
		var end_tip: bool = p[r + 1][0].distance_squared_to(p[r + 1][half]) < 1e-12
		for i: int in range(n):
			var j: int = (i + 1) % n
			if not top_tip:
				_put(p[r][i], p[r + 1][j], p[r][j], nrm[r][i], nrm[r + 1][j], nrm[r][j])
			if not end_tip:
				_put(p[r][i], p[r + 1][i], p[r + 1][j], nrm[r][i], nrm[r + 1][i], nrm[r + 1][j])
	if mirrored:
		for t: int in range(from, _positions.size(), 3):
			var keep: Vector3 = _positions[t]
			_positions[t] = _positions[t + 1]
			_positions[t + 1] = keep
			var kn: Vector3 = _normals[t]
			_normals[t] = _normals[t + 1]
			_normals[t + 1] = kn
	for k: int in range(_positions.size() - from):
		_colors.append(color)


func _put(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
	_positions.append(a)
	_positions.append(b)
	_positions.append(c)
	_normals.append(na)
	_normals.append(nb)
	_normals.append(nc)


## 납작한 꼴(x-y 평면 외곽선 — 가운데에서 모든 점이 보이는 꼴)에 볼록한 앞(−Z)과 뒤(+Z). front · back = 볼록한 깊이(back < 0 = 뒷면 없음).
## base(Vector2 → z) = 바탕 곡면(몸에 붙는 눈 · 볼 · 얼굴판) — 없으면 평면. steps = 가운데에서 가장자리까지 비율(1 앞까지).
## rim_color가 있으면 가장자리로 갈수록 그 색(볼 터치처럼 번지는 가장자리)
func add_pillow(outline: PackedVector2Array, front: float, back: float = -1.0, steps: PackedFloat32Array = PackedFloat32Array([0.55, 0.88]),
		base: Callable = Callable(), rim_color: Variant = null, center: Vector2 = Vector2.INF) -> void:
	var n: int = outline.size()
	var mid := Vector2.ZERO
	if center == Vector2.INF:
		for q: Vector2 in outline:
			mid += q
		mid /= float(n)
	else:
		mid = center
	var ks := PackedFloat32Array([0.0])
	ks.append_array(steps)
	ks.append(1.0)
	for side: float in [-1.0, 1.0]:
		var depth: float = front if side < 0.0 else back
		if depth < 0.0:
			continue
		var rows: Array[PackedVector3Array] = []
		var cols := PackedColorArray()
		for k: float in ks:
			var row := PackedVector3Array()
			var lift: float = depth * sqrt(maxf(0.0, 1.0 - k * k))
			for q: Vector2 in outline:
				var at: Vector2 = mid.lerp(q, k)
				row.append(Vector3(at.x, at.y, (float(base.call(at)) if base.is_valid() else 0.0) + side * lift))
			rows.append(row)
			if rim_color != null:
				cols.append(color.lerp(rim_color as Color, smoothstep(0.35, 1.0, k)))
		add_grid(rows, true, Vector3(0.0, 0.0, side), cols)


# ---------------------------------------------------------------- 외곽선(add_pillow에 넣는 꼴)

## 초타원(half = 반폭 · 반높이, 지수 n: 2 = 타원 · 4 = 둥근 네모)
static func oval(half: Vector2, points: int, n: float = 2.0, at: Vector2 = Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i: int in range(points):
		var a: float = TAU * (float(i) + 0.5) / float(points)
		out.append(at + Vector2(half.x * _spow(cos(a), 2.0 / n), half.y * _spow(sin(a), 2.0 / n)))
	return out


## 끝이 둥근 별(tips개) — 둥근 정도 soft(0 = 뾰족)
static func star_outline(radius: float, tips: int = 5, inner: float = 0.55, at: Vector2 = Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	var pitch: float = TAU / float(tips)
	for k: int in range(tips):
		var a: float = PI * 0.5 + pitch * float(k)
		out.append(at + Vector2(cos(a - pitch * 0.09), sin(a - pitch * 0.09)) * radius)
		out.append(at + Vector2(cos(a + pitch * 0.09), sin(a + pitch * 0.09)) * radius)
		out.append(at + Vector2(cos(a + pitch * 0.5), sin(a + pitch * 0.5)) * radius * inner)
	return out


## 꽃(꽃잎 petals장 — 둥근 끝)
static func flower_outline(radius: float, petals: int = 5) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k: int in range(petals * 4):
		var a: float = TAU * float(k) / float(petals * 4)
		out.append(Vector2(sin(a), cos(a)) * radius * [1.0, 0.94, 0.58, 0.94][k % 4])
	return out


## 잎(길이 length가 +Y로, 가장 넓은 곳 반폭 half) — 뾰족한 끝
static func leaf_outline(length: float, half: float, points: int = 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k: int in range(points + 1):
		var t: float = float(k) / float(points)
		out.append(Vector2(half * sin(PI * pow(t, 0.8)), length * t))
	for k: int in range(points - 1, 0, -1):
		var t: float = float(k) / float(points)
		out.append(Vector2(-half * sin(PI * pow(t, 0.8)), length * t))
	return out


## 곡선 점들(활꼴): 가운데 c, 반지름 r, 각 a0 → a1(라디안), x-y 평면 z
static func arc(c: Vector3, r: Vector2, a0: float, a1: float, points: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	for k: int in range(points):
		var a: float = lerpf(a0, a1, float(k) / float(points - 1))
		out.append(c + Vector3(cos(a) * r.x, sin(a) * r.y, 0.0))
	return out
