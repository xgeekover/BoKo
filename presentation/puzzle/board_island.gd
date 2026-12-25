class_name BoardIsland
extends RefCounted
## (그림 다듬기 — D-193) 퍼즐 판이 "떠 있는 섬"으로 보이게 하는 것 — 섬 뿌리 · 둘레 꾸밈. 표현 전용(놀이 정보 아님).
##   · 뿌리 = 타일 밑에 매달린 바위. **판의 윤곽을 따라간다**: 타일이 있는 칸 밑에만 있고 빈 칸은 뚫린 채다. 반 칸 격자의 점마다 가장 가까운 빈 칸까지의
##     거리로 깊이를 정한다(가장자리 = 짧은 절벽, 안쪽으로 갈수록 깊게). 판 안의 좁은 구멍 쪽은 얕고 완만하게 — 구멍으로 하늘이 보여야 "빈 곳"이다.
##   · 틈 = 타일 사이 0.04 m로 보이는 짙은 바닥(칸 경계가 또렷하게).
##   · 바깥 변 꾸밈(무늬마다) = 늘어진 풀 끝 · 덩굴 / 관과 볼트 / 선반버섯과 뿌리 / 수정. 언제나 타일 윗면보다 아래.
##   · 곁섬 · 먼 섬 = 판 사각형 **밖**, 판보다 낮은 작은 섬에 그 월드의 나무 · 꽃 · 버섯 · 수정. 어느 카메라에서도 칸을 가리지 않게: 꾸밈의 모든 점은
##     판에서 d만큼 떨어져 있으면 높이가 d × RISE_PER_M을 넘지 않는다(가장 낮게 보는 iso_low의 화면 위쪽 끝 22.5°에서도 칸 윗면이 보인다 — 돌려 봐도).
## 메시 하나 · 공유 정점 색 재질(draw call 1). 결정적(같은 판 = 같은 섬). 카메라 맞춤 상자는 타일만 본다(BoardView.get_board_aabb) — 판이 작아지지 않는다.

const BASE_Y: float = -BoardView.HEIGHT_STEP        # 바닥 줄 타일의 밑
const GAP_Y: float = -0.455                         # 타일 틈으로 보이는 짙은 바닥
const RISE_PER_M: float = 0.38
const EDGE_CLIFF: float = 0.60                      # 바깥 변의 절벽
const SLOPE: float = 1.75                           # 안쪽 1 m마다 깊어지는 몫(카메라 각보다 가팔라야 앞면이 보인다)
const HOLE_CLIFF: float = 0.07
const HOLE_SLOPE: float = 0.75
const HOLE_REACH: int = 3                           # 타일 사이가 이 칸 수 아래면 "구멍"
const DEPTH_MAX: float = 5.5
const FACE_LIGHT: Vector3 = Vector3(-0.42, 0.30, 0.86)    # 뿌리 면의 구운 명암 방향(카메라 쪽 왼쪽 위)

## 메시 조립기 + 하늘빛 덧칠(먼 것은 옅다 — 색을 곱하지 않고 섞는다)
class Builder:
	extends LowPolyMeshBuilder

	## from번째 정점부터 색을 tint 쪽으로 amount만큼 섞는다
	func veil(from: int, tint: Color, amount: float) -> void:
		for i: int in range(from, _colors.size()):
			_colors[i] = _colors[i].lerp(tint, amount)


const SOLID: int = 0
const OUTER: int = 1
const HOLE: int = 2

var _p: LowPolyPalette = null
var _library: ProceduralAssetLibrary = null
var _view: BoardView = null
var _b: Builder = null
var _size: Vector2i = Vector2i.ZERO
var _kind: PackedByteArray = PackedByteArray()       # (w + 2) × (d + 2) — 판 둘레 한 칸 여유
var _style: StringName = &"grass"
var _rng := RandomNumberGenerator.new()


## 섬 메시. full = 곁섬까지(퍼즐 · 카드 그림), 아니면 뿌리와 틈만(고치기 화면) · trims = 바깥 변 꾸밈(안개 스테이지는 뺀다 — 안개 타일 옆에 제 색 풀이 남지 않게).
## 타일이 없으면 빈 메시
static func build_mesh(view: BoardView, library: ProceduralAssetLibrary, full: bool, trims: bool = true) -> ArrayMesh:
	var island := BoardIsland.new()
	return island._build(view, library, full, trims)


func _build(view: BoardView, library: ProceduralAssetLibrary, full: bool, trims: bool) -> ArrayMesh:
	_library = library
	_view = view
	_p = library.palette
	_style = LowPolyPuzzle.style_of(LowPolyPuzzle.tile_style_variant(_p.tile_style))
	_b = Builder.new()
	_size = view.get_board_size()
	_read_cells(view)
	_gaps()
	_root()
	if trims:
		_trims(full)
	if full:
		_islets()
	return _b.commit(library.material())


# ------------------------------------------------------------------------------------------------ 칸 읽기

func _read_cells(view: BoardView) -> void:
	var w: int = _size.x + 2
	_kind.resize(w * (_size.y + 2))
	_kind.fill(OUTER)
	var key: int = _size.x * 31 + _size.y * 17
	for z: int in range(_size.y):
		for x: int in range(_size.x):
			if view.get_tile(Vector2i(x, z)) != BoardView.VOID_TILE:
				_kind[(z + 1) * w + x + 1] = SOLID
				key = (key * 33 + x * 7 + z) & 0x7fffffff
	_rng.seed = key
	for z: int in range(_size.y):
		for x: int in range(_size.x):
			if kind_at(x, z) != SOLID and (_between(x, z, Vector2i.RIGHT) or _between(x, z, Vector2i.DOWN)):
				_kind[(z + 1) * w + x + 1] = HOLE


func kind_at(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= _size.x or z >= _size.y:
		return OUTER
	return _kind[(z + 1) * (_size.x + 2) + x + 1]


## 그 빈 칸의 양쪽에 타일이 있고 사이가 HOLE_REACH칸을 넘지 않는가
func _between(x: int, z: int, step: Vector2i) -> bool:
	var width: int = 1
	for side: int in [-1, 1]:
		var hit: bool = false
		for k: int in range(1, HOLE_REACH + 1):
			if kind_at(x + step.x * k * side, z + step.y * k * side) == SOLID:
				width += k - 1
				hit = true
				break
		if not hit:
			return false
	return width <= HOLE_REACH


# ------------------------------------------------------------------------------------------------ 틈 · 뿌리

## 타일 사이로 보이는 짙은 바닥: 줄마다 이어진 칸을 한 장으로, 앞뒤로 이어진 칸 사이도 메운다
func _gaps() -> void:
	_b.color = _p.dirt().darkened(0.52).lerp(_p.sky_top.darkened(0.55), 0.18)
	const E: float = 0.47
	for z: int in range(_size.y):
		var x: int = 0
		while x < _size.x:
			if kind_at(x, z) != SOLID:
				x += 1
				continue
			var x0: int = x
			while x < _size.x and kind_at(x, z) == SOLID:
				x += 1
			_flat(float(x0) - E, float(x - 1) + E, float(z) - E, float(z) + E)
			var a: int = x0
			while a < x:                                                          # 아랫줄과 이어진 토막
				if kind_at(a, z + 1) != SOLID:
					a += 1
					continue
				var a0: int = a
				while a < x and kind_at(a, z + 1) == SOLID:
					a += 1
				_flat(float(a0) - E, float(a - 1) + E, float(z) + E, float(z + 1) - E)


func _flat(x0: float, x1: float, z0: float, z1: float) -> void:
	_b.add_quad_facing([Vector3(x0, GAP_Y, z0), Vector3(x1, GAP_Y, z0), Vector3(x1, GAP_Y, z1), Vector3(x0, GAP_Y, z1)], Vector3.UP)


## 뿌리: 반 칸 격자(점 = 칸 모서리 · 변 가운데 · 칸 가운데)
func _root() -> void:
	var w: int = _size.x * 2 + 1
	var d: int = _size.y * 2 + 1
	var far_out: PackedFloat32Array = _distances(w, d, OUTER)
	var far_hole: PackedFloat32Array = _distances(w, d, HOLE)
	var low := PackedVector3Array()                  # 뿌리 밑면 점
	var rim := PackedVector3Array()                  # 타일 밑 테두리 점(가장자리만 뜻이 있다)
	var mid := PackedVector3Array()                  # 절벽 가운데 점
	low.resize(w * d)
	rim.resize(w * d)
	mid.resize(w * d)
	for j: int in range(d):
		for i: int in range(w):
			var at: int = j * w + i
			var outer: float = far_out[at]
			var hole: float = far_hole[at]
			var n: float = _noise(i, j)
			var depth: float = minf(EDGE_CLIFF * (0.7 + 0.9 * n) + SLOPE * minf(outer, 1.5) + 0.9 * maxf(0.0, outer - 1.5), HOLE_CLIFF + HOLE_SLOPE * hole)
			if i % 2 == 1 and j % 2 == 1:
				depth *= 1.0 + 0.35 * _noise(i + 7, j + 3)                              # 칸 가운데 = 매달린 봉우리
			depth = minf(depth * (0.86 + 0.28 * n), DEPTH_MAX)
			var q := Vector3(float(i) * 0.5 - 0.5, 0.0, float(j) * 0.5 - 0.5)
			var inward: Vector3 = _inward(i, j)
			var edge: bool = minf(outer, hole) <= 0.0
			if not edge:
				q += Vector3(_noise(i + 3, j + 11) - 0.5, 0.0, _noise(i + 13, j + 5) - 0.5) * 0.22
			var tight: bool = hole <= 0.0 and outer > 0.0
			rim[at] = q + inward * 0.03 + Vector3(0.0, BASE_Y + 0.03, 0.0)
			low[at] = q + inward * (0.13 if not tight else 0.10) * (0.6 + 0.8 * n) * (1.0 if edge else 0.0) + Vector3(0.0, BASE_Y - depth, 0.0)
			mid[at] = q + inward * (0.05 if tight else -0.035 + 0.07 * n) + Vector3(0.0, BASE_Y - depth * (0.26 + 0.16 * n), 0.0)
	var soil: Color = _p.dirt().darkened(0.10)
	var rock: Color = _p.rock()
	var dark: Color = _p.rock_dark()
	var from: int = _b.vertex_count()
	for j: int in range(d - 1):
		for i: int in range(w - 1):
			if kind_at(i >> 1, j >> 1) != SOLID:
				continue
			var a: int = j * w + i
			var c: int = a + w
			var flip: bool = (i + j) % 2 == 0
			_rock_tri(low[a], low[a + 1], low[c + 1] if flip else low[c], rock if (i * 3 + j) % 3 != 0 else dark, Vector3.DOWN)
			_rock_tri(low[a] if flip else low[a + 1], low[c + 1], low[c], dark if (i + j * 2) % 3 == 0 else rock, Vector3.DOWN)
			for e: Array in [[i % 2 == 0, -1, 0, a, c], [i % 2 == 1, 1, 0, a + 1, c + 1], [j % 2 == 0, 0, -1, a, a + 1], [j % 2 == 1, 0, 1, c, c + 1]]:
				if not e[0] or kind_at((i >> 1) + int(e[1]), (j >> 1) + int(e[2])) == SOLID:
					continue
				var out := Vector3(float(e[1]), 0.0, float(e[2]))
				var u: int = e[3]
				var v: int = e[4]
				_rock_tri(rim[u], rim[v], mid[v], soil, out)
				_rock_tri(rim[u], mid[v], mid[u], soil.darkened(0.08), out)
				_rock_tri(mid[u], mid[v], low[v], rock, out)
				_rock_tri(mid[u], low[v], low[u], dark, out)
	_b.grade_height(from, BASE_Y - 3.2, BASE_Y - 0.3, SceneLook.root_shade(_p), Color.WHITE)


## 면 하나 — 앞(카메라 쪽 왼쪽 위)을 보는 면이 밝게 구운 명암 + 작은 색 흔들림
func _rock_tri(a: Vector3, b: Vector3, c: Vector3, color: Color, out: Vector3) -> void:
	var n: Vector3 = (b - a).cross(c - a).normalized()
	if n.dot(out) < 0.0:
		n = -n
	var k: float = 0.80 + 0.30 * n.dot(FACE_LIGHT) + _rng.randf_range(-0.05, 0.05)
	_b.color = Color(color.r * k, color.g * k, minf(1.0, color.b * (k + 0.03)))
	_b.add_triangle_facing(a, b, c, out)


## 격자 점 → 그 종류의 빈 칸에 닿은 가장 가까운 점까지의 거리(m — 두 번 훑는 어림). 닿은 점 = 0, 그런 칸이 없으면 큰 값
func _distances(w: int, d: int, kind: int) -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(w * d)
	f.fill(99.0)
	for j: int in range(d):
		for i: int in range(w):
			var x0: int = (i - 1) >> 1 if i % 2 == 0 else i >> 1
			var z0: int = (j - 1) >> 1 if j % 2 == 0 else j >> 1
			for q: Vector2i in [Vector2i(x0, z0), Vector2i(i >> 1, z0), Vector2i(x0, j >> 1), Vector2i(i >> 1, j >> 1)]:
				if kind_at(q.x, q.y) == kind:
					f[j * w + i] = 0.0
					break
	const S: float = 0.5
	const G: float = 0.7071
	for j: int in range(d):
		for i: int in range(w):
			var v: float = f[j * w + i]
			if i > 0:
				v = minf(v, f[j * w + i - 1] + S)
			if j > 0:
				v = minf(v, f[(j - 1) * w + i] + S)
				if i > 0:
					v = minf(v, f[(j - 1) * w + i - 1] + G)
				if i < w - 1:
					v = minf(v, f[(j - 1) * w + i + 1] + G)
			f[j * w + i] = v
	for j: int in range(d - 1, -1, -1):
		for i: int in range(w - 1, -1, -1):
			var v: float = f[j * w + i]
			if i < w - 1:
				v = minf(v, f[j * w + i + 1] + S)
			if j < d - 1:
				v = minf(v, f[(j + 1) * w + i] + S)
				if i < w - 1:
					v = minf(v, f[(j + 1) * w + i + 1] + G)
				if i > 0:
					v = minf(v, f[(j + 1) * w + i - 1] + G)
			f[j * w + i] = v
	return f


## 그 점에서 타일이 있는 쪽(가장자리 점을 살짝 안으로)
func _inward(i: int, j: int) -> Vector3:
	var out := Vector3.ZERO
	for s: Vector2i in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
		if kind_at((i + s.x) >> 1, (j + s.y) >> 1) == SOLID:
			out += Vector3(float(s.x) + 0.5, 0.0, float(s.y) + 0.5)
	return out.sign() if out.length_squared() > 0.01 else Vector3.ZERO


static func _noise(i: int, j: int) -> float:
	return float(posmod(i * 374761 + j * 668265 + (i * j) * 9973 + (i * 31 ^ j * 57) * 131, 1009)) / 1008.0


# ------------------------------------------------------------------------------------------------ 바깥 변 꾸밈

## 판의 바깥 변마다 매달린 것: 풀 끝은 늘(높이 단 끝에도), 큰 것(big — 덩굴 · 관 · 버섯 · 수정)은 띄엄띄엄
func _trims(big: bool) -> void:
	for z: int in range(_size.y):
		for x: int in range(_size.x):
			if kind_at(x, z) != SOLID:
				continue
			for k: int in range(4):
				var step: Vector2i = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT][k]
				var next: int = kind_at(x + step.x, z + step.y)
				var here := Vector2i(x, z)
				if next == SOLID and _view.get_height(here + step) >= _view.get_height(here):
					continue
				var xf := Transform3D(Basis(Vector3.UP, PI * 0.5 * float(k)), Vector3(float(x), 0.0, float(z)))
				_fringe(xf.translated(Vector3(0.0, _view.cell_top(here).y, 0.0)), _view.get_tile(here))
				if big and next == OUTER and _rng.randf() < 0.42:
					_hanging(xf * Transform3D(Basis.IDENTITY, Vector3(_rng.randf_range(-0.22, 0.22), 0.0, 0.0)))


## 풀 · 이끼 끝: 타일 옆면 앞에 늘어진 뾰족한 잎 다섯 — 목표 타일은 제 윗 띠 색으로(공장 · 우주 · 물은 없음)
func _fringe(xf: Transform3D, tile: StringName) -> void:
	if _style == &"metal" or _style == &"space" or tile == &"water":
		return
	var blade: Color = _p.grass_deep() if tile != &"goal" else _p.accent.darkened(0.16)
	var z: float = LowPolyPuzzle.TILE_SIZE * 0.5 + 0.004
	var tall: float = 0.10 if _style == &"grass" else 0.17
	for k: int in range(5):
		var c: float = -0.36 + 0.18 * float(k) + _rng.randf_range(-0.03, 0.03)
		var w: float = _rng.randf_range(0.05, 0.085)
		_b.color = blade.darkened(_rng.randf_range(0.0, 0.10))
		_b.add_triangle_facing(xf * Vector3(c - w, -LowPolyPuzzle.LIP + 0.02, z), xf * Vector3(c + w, -LowPolyPuzzle.LIP + 0.02, z),
				xf * Vector3(c + _rng.randf_range(-0.03, 0.03), -LowPolyPuzzle.LIP - tall * _rng.randf_range(0.6, 1.3), z + 0.012), xf.basis * Vector3.BACK)


func _hanging(xf: Transform3D) -> void:
	_b.transform = xf
	match _style:
		&"metal":
			_pipe()
		&"forest":
			if _rng.randf() < 0.55:
				_shelf_mushrooms()
			else:
				_vine(_p.trunk().lightened(0.12), _p.foliage_light())
		&"space":
			_crystals()
		_:
			_vine(_p.foliage(), _p.foliage_light())
	_b.transform = Transform3D.IDENTITY


## 덩굴: 가는 줄기 + 양쪽 잎, 가끔 끝에 꽃
func _vine(stem: Color, leaf: Color) -> void:
	var z: float = 0.50
	var y: float = -0.12
	var x: float = 0.0
	var n: int = _rng.randi_range(3, 5)
	for k: int in range(n):
		var next := Vector3(x + _rng.randf_range(-0.05, 0.05), y - 0.15, z + 0.012 * float(k))
		_b.color = stem
		_b.add_quad_facing([Vector3(x - 0.014, y, z), Vector3(x + 0.014, y, z), next + Vector3(0.012, 0, 0), next - Vector3(0.012, 0, 0)], Vector3.BACK)
		var side: float = 1.0 if k % 2 == 0 else -1.0
		var size: float = 0.105 - 0.012 * float(k)
		_b.color = leaf if k % 2 == 0 else leaf.darkened(0.10)
		_b.add_quad_facing([next, next + Vector3(side * size * 0.6, size * 0.45, 0.03), next + Vector3(side * size * 1.35, -size * 0.25, 0.05),
				next + Vector3(side * size * 0.5, -size * 0.5, 0.02)], Vector3.BACK)
		x = next.x
		y = next.y
		z = next.z
	if _rng.randf() < 0.6:
		_b.color = [LowPolyDecor.PINK, LowPolyDecor.CREAM, _p.accent][_rng.randi() % 3]
		_bloom(Vector3(x, y - 0.02, z + 0.03), 0.075)


## 앞을 보는 꽃(다섯 잎 별꼴)
func _bloom(at: Vector3, r: float) -> void:
	var pts := PackedVector3Array()
	for k: int in range(10):
		var t: float = TAU * float(k) / 10.0
		var q: float = r if k % 2 == 0 else r * 0.5
		pts.append(at + Vector3(sin(t) * q, cos(t) * q, 0.0))
	var heart: Vector3 = at + Vector3(0.0, 0.0, 0.02)
	for k: int in range(10):
		_b.add_triangle_facing(heart, pts[k], pts[(k + 1) % 10], Vector3.BACK)


## 선반버섯: 옆면에 붙은 반원 갓 셋
func _shelf_mushrooms() -> void:
	for k: int in range(3):
		var r: float = [0.17, 0.12, 0.09][k]
		var at := Vector3([0.0, 0.17, -0.13][k], [-0.34, -0.50, -0.56][k], 0.46)
		var cap: Color = LowPolyForest.MUSHROOM if k != 1 else _p.accent.lerp(LowPolyForest.MUSHROOM, 0.4)
		var n: int = 6
		var tip: Vector3 = at + Vector3(0.0, r * 0.42, r * 0.25)
		for i: int in range(n):
			var a0: float = PI * float(i) / float(n)
			var a1: float = PI * float(i + 1) / float(n)
			var p0: Vector3 = at + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
			var p1: Vector3 = at + Vector3(cos(a1) * r, 0.0, sin(a1) * r)
			_b.color = cap if i % 2 == 0 else cap.lightened(0.08)
			_b.add_triangle_facing(p0, p1, tip, Vector3(0.0, 1.0, 0.6))
			_b.color = LowPolyDecor.CREAM.darkened(0.08)
			_b.add_triangle_facing(p0, p1, at + Vector3(0.0, -r * 0.22, 0.0), Vector3(0.0, -1.0, 0.6))


## 관: 옆면을 가로지르는 관 + 이음 고리 둘 + 불빛
func _pipe() -> void:
	var turn := Basis(Vector3.BACK, PI * 0.5)
	var saved: Transform3D = _b.transform
	_b.transform = saved * Transform3D(turn, Vector3(0.44, -0.40, 0.53))
	_b.color = _p.tile_side.lightened(0.30)
	_b.add_cylinder(0.055, 0.055, 0.88, 6, Vector3.ZERO)
	_b.color = LowPolyFactory.BRASS
	for y: float in [0.10, 0.70]:
		_b.add_cylinder(0.078, 0.078, 0.07, 6, Vector3(0.0, y, 0.0))
	_b.transform = saved
	if _rng.randf() < 0.5:
		_b.color = _p.accent
		_b.add_sphere(Vector3(0.055, 0.055, 0.04), 6, 3, Vector3(0.0, -0.24, 0.49))


## 수정: 옆면 아래에서 비스듬히 솟은 결정 셋
func _crystals() -> void:
	var saved: Transform3D = _b.transform
	var tint: Color = _p.accent.lerp(Color("#B9A6FF"), 0.2 if _rng.randf() < 0.6 else 0.8)
	for k: int in range(3):
		var tall: float = [0.42, 0.28, 0.24][k]
		var r: float = [0.075, 0.055, 0.05][k]
		_b.transform = saved * Transform3D(Basis(Vector3.BACK, [0.12, -0.55, 0.7][k]) * Basis(Vector3.RIGHT, 2.55), Vector3([0.0, 0.10, -0.10][k], -0.36, 0.40))
		_b.color = tint.darkened(0.12)
		_b.add_cylinder(r * 0.8, r, tall * 0.7, 5, Vector3.ZERO, false, false)
		_b.color = tint.lightened(0.30)
		_b.add_cylinder(r, 0.0, tall * 0.3, 5, Vector3(0.0, tall * 0.7, 0.0), false, false)
	_b.transform = saved


# ------------------------------------------------------------------------------------------------ 곁섬 · 먼 섬

## 무늬마다 섬에 세울 큰 것 [생성기, 모양 수, 크기 인수, 배율] — 허브와 같은 생성기라 그 월드의 물건 그대로
const TALL: Dictionary = {
	&"grass": [[&"tree_round", 3, 0.0, 0.46], [&"rock_large", 2, 0.0, 0.42], [&"tree_round", 3, 0.0, 0.38], [&"tree_round", 3, 0.0, 0.42]],
	&"metal": [[&"factory_crate_stack", 2, 0.0, 0.50], [&"factory_lamp", 1, 0.0, 0.52], [&"factory_charger", 1, 0.0, 0.50], [&"factory_gear", 1, 0.6, 0.62]],
	&"forest": [[&"forest_mushroom_giant", 3, 1.4, 0.80], [&"tree_round", 3, 0.0, 0.42], [&"forest_mushroom_cluster", 2, 0.0, 0.70], [&"tree_round", 3, 0.0, 0.40]],
	&"space": [[&"space_planet_orb", 3, 0.42, 0.85], [&"rock_large", 2, 0.0, 0.42], [&"space_antenna", 1, 0.0, 0.34], [&"space_signal_light", 1, 0.0, 0.52]],
}
## 발치의 작은 것(LowPolyDecor) — 섬보다 넓은 판(plate · stripe · grate · crater)은 넣지 않는다
const SMALL: Dictionary = {
	&"grass": [&"daisy", &"tuft", &"bell_pink", &"bush", &"sunny", &"pebble"], &"metal": [&"bolt", &"pebble", &"bolt", &"tuft"],
	&"forest": [&"toadstool", &"fern", &"glowcap", &"bush", &"bell_pink"], &"space": [&"crystal", &"pebble", &"crystal", &"stardot"],
}


## 화면에 남는 자리를 어림해(카메라가 판을 맞춘 뒤의 폭 — 기본 프리셋 기준) 두 겹으로 놓는다:
##   · 곁섬 = 판 사각형의 귀퉁이 바깥(가까이, 조금 낮게) 많아야 하나 — 귀퉁이 칸에 타일이 있으면 붐비므로 비운다. 보코가 판 밖으로 떨어지는 자리(바깥 변 옆 칸)는 비운다(_is_free)
##   · 먼 섬 = 화면 네 귀 쪽 저 아래(3.7 m 넘게 — 낙하 연출보다 깊고 구름보다 위) 셋. 하늘빛을 많이 섞어 멀리 물러난다
func _islets() -> void:
	var hw: float = float(_size.x) * 0.5
	var hd: float = float(_size.y) * 0.5
	var center := Vector3(hw - 0.5, 0.0, hd - 0.5)
	const ASPECT: float = 1.15                                                   # BoardFrame 가로 ÷ 세로(608 × 536 · 1008 × 848)
	const SIN: float = 0.82                                                       # iso_default 피치 55°
	const YAW: float = 0.26
	var tall: float = maxf((hd * 2.0 + 2.0) * SIN + 1.1, (hw * 2.0 + 2.0) / ASPECT) / 0.88      # 화면 세로에 들어오는 길이(m)
	var right := Vector3(cos(YAW), 0.0, -sin(YAW))
	var north := Vector3(-sin(YAW), 0.0, -cos(YAW))
	# 먼 섬
	var skip: int = _rng.randi() % 4
	var sky: Color = BoardSky.color_at(_p, -56.0)
	var from: int = _b.vertex_count()
	for k: int in range(4):
		if k == skip:
			continue
		var u: float = tall * ASPECT * 0.5 * [-0.74, 0.76, -0.66, 0.72][k] + _rng.randf_range(-0.5, 0.5)
		var v: float = tall * 0.5 / SIN * [0.62, 0.50, -0.66, -0.74][k] + _rng.randf_range(-0.4, 0.4)
		var deep: float = 3.7 + tall * _rng.randf_range(0.02, 0.12)
		var r: float = tall * _rng.randf_range(0.095, 0.14)
		var at := Vector3.ZERO
		for lower: float in [0.0, 1.5]:                                                # 떨어지는 보코가 지나는 자리면 나무 끝도 닿지 않게 더 아래로
			var y: float = deep + lower
			var grow: float = 1.0 + SIN * y / (tall * 1.586)                             # 멀수록 작게 보이는 만큼 벌린다
			at = center + right * u * grow + north * (v * grow + y * 0.7) + Vector3(0.0, -y, 0.0)
			if _is_free(at, r * 1.2):
				break
		_islet(at, r * 1.25, k, 1.9)
	_b.veil(from, sky, 0.36)
	# 곁섬 — 먼 섬이 비운 귀 쪽에(한곳에 겹쳐 뭉치지 않게)
	from = _b.vertex_count()
	var sx: float = -1.0 if skip == 0 or skip == 2 else 1.0
	var sz: float = -1.0 if skip < 2 else 1.0
	var near: float = _rng.randf_range(0.50, 0.66)
	var spot: Vector3 = center + Vector3(sx * (hw + 0.16 + near * 0.8), -_rng.randf_range(0.7, 1.2), sz * (hd + 0.16 + near * 0.8))
	if kind_at(0 if sx < 0.0 else _size.x - 1, 0 if sz < 0.0 else _size.y - 1) != SOLID and _is_free(spot, near):
		_islet(spot, near, skip + 1, 1.0)
	_b.veil(from, sky, 0.14)


## 그 자리에 보코가 떨어질 수 있는가(타일 옆의 판 밖 칸 — 한 칸 옆으로 나갔다가 내려간다)
func _is_free(at: Vector3, r: float) -> bool:
	for z: int in range(_size.y):
		for x: int in range(_size.x):
			if kind_at(x, z) != SOLID or (x > 0 and x < _size.x - 1 and z > 0 and z < _size.y - 1):
				continue
			for s: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q := Vector2(float(x + s.x), float(z + s.y))
				if kind_at(x + s.x, z + s.y) == OUTER and q.distance_to(Vector2(at.x, at.z)) < r + 0.40:
					return false
	return true


## 섬 하나: 울퉁불퉁한 둔덕 윗면 + 늘어진 풀 띠 + 흙 + 바위 뿌리, 그 위에 큰 것(crowd > 1이면 둘) · 작은 것
func _islet(at: Vector3, r: float, index: int, crowd: float) -> void:
	var n: int = 10
	var turn: float = _rng.randf() * TAU
	var oval: float = _rng.randf_range(0.72, 0.9)
	var rings: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for i: int in range(n):
		var t: float = TAU * float(i) / float(n)
		var k: float = r * _rng.randf_range(0.84, 1.04)
		var dir: Vector3 = Vector3(cos(t), 0.0, sin(t) * oval).rotated(Vector3.UP, turn)
		rings[0].append(at + dir * k * 0.55 + Vector3(0.0, r * _rng.randf_range(0.03, 0.10), 0.0))
		rings[1].append(at + dir * k - Vector3(0.0, r * 0.06, 0.0))
		rings[2].append(at + dir * k * 1.02 - Vector3(0.0, r * _rng.randf_range(0.20, 0.38), 0.0))
		rings[3].append(at + dir * k * 0.80 - Vector3(0.0, r * _rng.randf_range(0.62, 0.86), 0.0))
		rings[4].append(at + dir * k * 0.40 - Vector3(0.0, r * _rng.randf_range(1.15, 1.55), 0.0))
	var tip: Vector3 = at - Vector3(_rng.randf_range(-0.1, 0.1) * r, r * 2.0, 0.0)
	var colors: Array[Color] = LowPolyPuzzle.tile_colors(_p, _style)
	var peak: Vector3 = at + Vector3(0.0, r * 0.10, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = (rings[1][i] + rings[1][j] - at * 2.0) * Vector3(1.0, 0.0, 1.0)
		_b.color = colors[0].darkened(_rng.randf_range(0.02, 0.10))
		_b.add_triangle_facing(rings[0][i], rings[0][j], peak, Vector3.UP)
		_b.color = colors[0].darkened(_rng.randf_range(0.04, 0.16))
		_b.add_quad_facing([rings[0][i], rings[0][j], rings[1][j], rings[1][i]], Vector3.UP)
		_b.color = colors[2].darkened(_rng.randf_range(0.0, 0.08))
		_b.add_quad_facing([rings[1][i], rings[1][j], rings[2][j], rings[2][i]], out)
		_rock_tri(rings[2][i], rings[2][j], rings[3][j], _p.dirt(), out)
		_rock_tri(rings[2][i], rings[3][j], rings[3][i], _p.dirt().darkened(0.1), out)
		_rock_tri(rings[3][i], rings[3][j], rings[4][j], _p.rock(), out + Vector3.DOWN * 0.2 * r)
		_rock_tri(rings[3][i], rings[4][j], rings[4][i], _p.rock_dark(), out + Vector3.DOWN * 0.2 * r)
		_rock_tri(rings[4][i], rings[4][j], tip, _p.rock_dark(), out + Vector3.DOWN * r)
	var list: Array = TALL[_style]
	var many: int = 1 if crowd <= 1.0 else 2
	for k: int in range(many):
		var pick: Array = list[(index + k) % list.size()]
		var spot := Vector3(cos(turn + 2.4 * float(k)), 0.0, sin(turn + 2.4 * float(k))) * r * (0.10 if many == 1 else 0.40)
		_put(_library.builder(pick[0], _rng.randi() % int(pick[1]), float(pick[2])), pick[0], at + spot + Vector3(0.0, r * 0.05, 0.0), float(pick[3]) * clampf(r / 0.6, 0.85, 1.0 if crowd <= 1.0 else 1.5))
	var small: Array = SMALL[_style]
	for k: int in range(3):
		var kind: StringName = small[(index + k * 2) % small.size()]
		var t: float = turn + 1.1 + 2.0 * float(k)
		_put(LowPolyDecor.build(kind, _p, _rng.randi() % LowPolyDecor.shape_count(kind)), &"", at + Vector3(cos(t), 0.0, sin(t) * oval) * r * 0.66,
				_rng.randf_range(0.8, 1.1) * clampf(r / 0.6, 0.9, 1.6))


## 물건 하나를 섬에: 규칙(RISE_PER_M)에 맞게 — 판에서 떨어진 거리로 허용 높이를 재고, 넘으면 줄인다
func _put(prop: LowPolyMeshBuilder, generator: StringName, at: Vector3, scale: float) -> void:
	if prop == null or prop.is_empty():
		return
	if generator != &"":
		ProceduralAssetLibrary.bake(prop, generator)
	else:
		prop.bake_light(0.0, 0.9)
	var box: AABB = prop.commit().get_aabb()
	var wide: float = maxf(maxf(absf(box.position.x), absf(box.end.x)), maxf(absf(box.position.z), absf(box.end.z))) * 1.2
	for _k: int in range(6):
		var allowed: float = maxf(0.0, _away(at) - wide * scale) * RISE_PER_M - at.y
		if box.end.y * scale <= allowed:
			break
		scale *= maxf(0.6, allowed / (box.end.y * scale))
	if at.y + box.end.y * scale > -BoardPresenter.FALL_DEPTH and not _is_free(at, wide * scale):      # 보코가 떨어지는 길에는 솟지 않는다
		scale = minf(scale, (-BoardPresenter.FALL_DEPTH - 0.05 - at.y) / box.end.y)
	if scale < 0.12:
		return
	_b.append_transformed(prop, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * scale), at))


## 판 사각형까지의 거리(m — 안이면 0)
func _away(at: Vector3) -> float:
	var dx: float = maxf(maxf(-0.5 - at.x, at.x - (float(_size.x) - 0.5)), 0.0)
	var dz: float = maxf(maxf(-0.5 - at.z, at.z - (float(_size.y) - 0.5)), 0.0)
	return sqrt(dx * dx + dz * dz)
