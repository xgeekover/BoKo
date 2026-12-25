class_name LowPolyDecor
extends RefCounted
## 허브 바닥을 채우는 작은 꾸밈(그림 다듬기 — D-193): 풀 · 꽃 · 수풀 · 고사리 · 볼트 · 수정 …. 자산 키가 아니다 — 모듈은 모르고, HubDecor가 월드의
## `theme.tile_style`(grass · forest · metal · space)을 보고 고른다. 충돌 없음(보코가 지나간다 — 키 0.5 m 아래). 원점 = 바닥 가운데. 결정적.
## 모두 정점 색 + 면 법선(LowPolyMeshBuilder) · 잎은 앞뒤 두 면.

## 무늬 → [[모양, 개수(반지름 24 m 섬 기준), 가장 작은 크기, 가장 큰 크기, 뭉침 0~1], …]
const KINDS: Dictionary = {
	&"grass": [[&"tuft", 150, 0.8, 1.35, 0.6], [&"daisy", 46, 0.85, 1.25, 0.9], [&"bell_pink", 34, 0.85, 1.2, 0.9], [&"sunny", 30, 0.85, 1.2, 0.9],
			[&"bush", 26, 0.8, 1.3, 0.4], [&"clover", 40, 0.8, 1.4, 0.3], [&"pebble", 34, 0.6, 1.5, 0.2]],
	&"forest": [[&"tuft", 90, 0.8, 1.3, 0.5], [&"fern", 70, 0.8, 1.4, 0.7], [&"toadstool", 42, 0.7, 1.4, 0.9], [&"glowcap", 34, 0.7, 1.3, 0.9],
			[&"bell_pink", 30, 0.85, 1.2, 0.9], [&"bush", 26, 0.85, 1.4, 0.4], [&"pebble", 30, 0.6, 1.5, 0.2]],
	&"metal": [[&"plate", 40, 0.8, 1.3, 0.1], [&"bolt", 60, 0.8, 1.4, 0.5], [&"stripe", 18, 0.9, 1.2, 0.1], [&"grate", 14, 0.9, 1.2, 0.1],
			[&"tuft", 40, 0.7, 1.0, 0.9], [&"pebble", 24, 0.6, 1.3, 0.3]],
	&"space": [[&"crystal", 44, 0.6, 1.5, 0.85], [&"crater", 26, 0.7, 2.1, 0.1], [&"stardot", 60, 0.8, 1.5, 0.5], [&"pebble", 46, 0.6, 1.7, 0.4]],
}
const SHAPES: Dictionary = {&"tuft": 2, &"bush": 2, &"pebble": 2, &"crystal": 2}      # 모양 수(없으면 1)
const PINK: Color = Color("#FF8FB1")
const CREAM: Color = Color("#FFF8E7")
const SUNNY: Color = Color("#FFCE4A")


static func kinds(style: StringName) -> Array:
	return KINDS.get(style, KINDS[&"grass"])


static func shape_count(kind: StringName) -> int:
	return int(SHAPES.get(kind, 1))


static func build(kind: StringName, p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(kind)) + variant * 104729
	var b := LowPolyMeshBuilder.new()
	match kind:
		&"tuft": _tuft(b, p, rng, variant)
		&"daisy": _bloom(b, p, rng, CREAM, SUNNY, 3)
		&"bell_pink": _bloom(b, p, rng, PINK, CREAM, 3)
		&"sunny": _bloom(b, p, rng, p.flower(), CREAM, 2)
		&"bush": _bush(b, p, rng, variant)
		&"clover": _clover(b, p, rng)
		&"pebble": _pebble(b, p, rng, variant)
		&"fern": _fern(b, p, rng)
		&"toadstool": _toadstool(b, rng, Color("#E8587A"), CREAM)
		&"glowcap": _toadstool(b, rng, p.accent.lerp(Color("#8FF0E0"), 0.55), CREAM)
		&"plate": _plate(b, p, rng)
		&"bolt": _bolt(b, p)
		&"stripe": _stripe(b, p)
		&"grate": _grate(b, p)
		&"crystal": _crystal(b, p, rng, variant)
		&"crater": _crater(b, p, rng)
		&"stardot": _stardot(b, p)
	return b


# ------------------------------------------------------------------------------------------------ 풀 · 꽃
## 잎 하나: 밑이 넓고 위로 휘는 잎(두 마디 — 앞뒤 두 면). 아래가 짙다
static func _blade(b: LowPolyMeshBuilder, at: Vector3, ang: float, tall: float, lean: float, wide: float, low: Color, high: Color) -> void:
	var dir := Vector3(cos(ang), 0.0, sin(ang))
	var side := Vector3(-dir.z, 0.0, dir.x) * wide
	var knee: Vector3 = at + dir * lean * 0.35 + Vector3(0.0, tall * 0.6, 0.0)
	var tip: Vector3 = at + dir * lean + Vector3(0.0, tall, 0.0)
	b.color = low
	for s: float in [1.0, -1.0]:
		b.add_triangle(at - side * s, at + side * s, knee + side * s * 0.7)
		b.add_triangle(at - side * s, knee + side * s * 0.7, knee - side * s * 0.7)
	b.color = high
	for s: float in [1.0, -1.0]:
		b.add_triangle(knee - side * s * 0.7, knee + side * s * 0.7, tip)


static func _tuft(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator, variant: int) -> void:
	var n: int = 6 if variant == 0 else 5
	var grown: float = 1.0 if variant == 0 else 1.5
	for i: int in range(n):
		var ang: float = TAU * float(i) / float(n) + rng.randf_range(-0.4, 0.4)
		var root := Vector3(cos(ang), 0.0, sin(ang)) * rng.randf_range(0.01, 0.07)
		_blade(b, root, ang, rng.randf_range(0.17, 0.27) * grown, rng.randf_range(0.07, 0.15), 0.026, p.grass_deep(), p.grass_sun().lightened(0.10))


static func _bloom(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator, petal: Color, heart: Color, stems: int) -> void:
	for s: int in range(stems):
		var at := Vector3(rng.randf_range(-0.16, 0.16), 0.0, rng.randf_range(-0.16, 0.16)) if s > 0 else Vector3.ZERO
		var h: float = rng.randf_range(0.17, 0.30)
		_blade(b, at, rng.randf() * TAU, h, 0.02, 0.012, p.foliage(), p.foliage())
		_blade(b, at, rng.randf() * TAU, h * 0.55, 0.10, 0.028, p.grass_deep(), p.grass_sun())
		var top: Vector3 = at + Vector3(0.0, h, 0.0)
		var tilt := Basis(Vector3(rng.randf_range(-1.0, 1.0), 0.0, rng.randf_range(-1.0, 1.0)).normalized(), 0.35)
		for k: int in range(5):
			var a0: float = TAU * float(k) / 5.0
			var out := Vector3(cos(a0), 0.18, sin(a0))
			var side := Vector3(-sin(a0), 0.0, cos(a0)) * 0.036
			var q0: Vector3 = top + tilt * (out * 0.045 - side)
			var q1: Vector3 = top + tilt * (out * 0.045 + side)
			var q2: Vector3 = top + tilt * (out * 0.095)
			b.color = petal if k % 2 == 0 else petal.darkened(0.05)
			b.add_triangle(top, q0, q2)
			b.add_triangle(top, q2, q0)
			b.add_triangle(top, q2, q1)
			b.add_triangle(top, q1, q2)
		b.color = heart
		b.transform = Transform3D(tilt, top)
		b.add_cylinder(0.030, 0.016, 0.028, 5, Vector3.ZERO, false, true)
		b.transform = Transform3D.IDENTITY


static func _bush(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator, variant: int) -> void:
	b.color = p.foliage()
	b.add_blob(Vector3(0.34, 0.27, 0.32), 7, 4, Vector3(0.0, 0.16, 0.0), 0.1, rng)
	b.add_blob(Vector3(0.23, 0.19, 0.22), 6, 4, Vector3(0.28, 0.11, 0.08), 0.1, rng)
	b.color = p.foliage_light()
	b.add_blob(Vector3(0.21, 0.17, 0.2), 6, 4, Vector3(-0.22, 0.13, 0.12), 0.1, rng)
	b.grade_height(0, 0.0, 0.42, LowPolyProps.LEAF_LOW, LowPolyProps.LEAF_HIGH)
	if variant % 2 == 1:                                         # 열매
		b.color = Color("#FF6B6B")
		for k: int in range(5):
			var a: float = TAU * float(k) / 5.0 + 0.3
			b.add_sphere(Vector3.ONE * 0.032, 4, 3, Vector3(cos(a) * 0.27, 0.27 + 0.05 * float(k % 2), sin(a) * 0.25))


static func _clover(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	for k: int in range(7):
		var a: float = rng.randf() * TAU
		var r: float = rng.randf_range(0.0, 0.34)
		b.color = p.grass_sun().lightened(rng.randf_range(0.02, 0.12))
		b.add_disc(rng.randf_range(0.045, 0.075), 5, Vector3(cos(a) * r, 0.02 + 0.012 * float(k % 3), sin(a) * r))


static func _pebble(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator, variant: int) -> void:
	b.color = p.rock().lightened(0.10)
	b.add_blob(Vector3(0.12, 0.07, 0.10), 6, 3, Vector3(0.0, 0.04, 0.0), 0.16, rng)
	b.color = p.rock()
	b.add_blob(Vector3(0.07, 0.045, 0.06), 5, 3, Vector3(0.14, 0.025, 0.05), 0.16, rng)
	if variant % 2 == 1:
		b.add_blob(Vector3(0.05, 0.035, 0.05), 5, 3, Vector3(-0.08, 0.02, 0.12), 0.16, rng)


static func _fern(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	for i: int in range(7):
		var ang: float = TAU * float(i) / 7.0 + rng.randf_range(-0.2, 0.2)
		_blade(b, Vector3.ZERO, ang, rng.randf_range(0.20, 0.34), rng.randf_range(0.24, 0.34), 0.058, p.foliage_pine(), p.foliage_light())


static func _toadstool(b: LowPolyMeshBuilder, rng: RandomNumberGenerator, cap: Color, stem: Color) -> void:
	for k: int in range(3):
		var at := Vector3.ZERO if k == 0 else Vector3(rng.randf_range(-0.2, 0.2), 0.0, rng.randf_range(-0.2, 0.2))
		var s: float = [1.0, 0.68, 0.5][k]
		b.color = stem
		b.add_cylinder(0.036 * s, 0.028 * s, 0.16 * s, 5, at, false, false)
		b.color = cap
		b.add_dome(Vector3(0.115, 0.095, 0.115) * s, 7, 2, at + Vector3(0.0, 0.14 * s, 0.0), true)
		b.color = stem
		for d: int in range(3):
			var a: float = TAU * float(d) / 3.0 + 0.5
			b.add_disc(0.018 * s, 4, at + Vector3(cos(a) * 0.055 * s, 0.224 * s, sin(a) * 0.055 * s))


# ------------------------------------------------------------------------------------------------ 공장 바닥
static func _slab(b: LowPolyMeshBuilder, half: Vector2, y: float, edge: Color, top: Color) -> void:
	var i: Vector2 = half - Vector2(0.03, 0.03)
	var o: Array[Vector3] = [Vector3(-half.x, 0.004, -half.y), Vector3(half.x, 0.004, -half.y), Vector3(half.x, 0.004, half.y), Vector3(-half.x, 0.004, half.y)]
	var t: Array[Vector3] = [Vector3(-i.x, y, -i.y), Vector3(i.x, y, -i.y), Vector3(i.x, y, i.y), Vector3(-i.x, y, i.y)]
	b.color = edge
	for k: int in range(4):
		b.add_quad_facing([o[k], o[(k + 1) % 4], t[(k + 1) % 4], t[k]], (o[k] + o[(k + 1) % 4]) * 0.5 + Vector3.UP)
	b.color = top
	b.add_quad_facing([t[0], t[1], t[2], t[3]], Vector3.UP)


static func _plate(b: LowPolyMeshBuilder, p: LowPolyPalette, _rng: RandomNumberGenerator) -> void:
	_slab(b, Vector2(0.55, 0.55), 0.035, p.tile_side, p.tile_top.lightened(0.10))
	b.color = p.tile_side
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		b.add_cylinder(0.045, 0.035, 0.022, 6, Vector3(c.x * 0.42, 0.035, c.y * 0.42), false, true)


static func _bolt(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.color = p.tile_side.lightened(0.18)
	b.add_cylinder(0.075, 0.075, 0.05, 6, Vector3.ZERO, false, true)
	b.color = p.accent
	b.add_cylinder(0.04, 0.035, 0.05, 6, Vector3(0.0, 0.05, 0.0), false, true)


static func _stripe(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	for k: int in range(5):
		b.color = p.accent if k % 2 == 0 else p.tile_side.darkened(0.25)
		var x: float = -0.6 + 0.24 * float(k)
		b.add_quad_facing([Vector3(x, 0.014, 0.12), Vector3(x + 0.24, 0.014, 0.12), Vector3(x + 0.36, 0.014, -0.12), Vector3(x + 0.12, 0.014, -0.12)], Vector3.UP)


static func _grate(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	_slab(b, Vector2(0.45, 0.45), 0.03, p.tile_side.darkened(0.1), p.tile_side.darkened(0.35))
	b.color = p.tile_side.lightened(0.15)
	for k: int in range(4):
		var x: float = -0.3 + 0.2 * float(k)
		b.add_quad_facing([Vector3(x - 0.035, 0.034, -0.38), Vector3(x + 0.035, 0.034, -0.38), Vector3(x + 0.035, 0.034, 0.38), Vector3(x - 0.035, 0.034, 0.38)], Vector3.UP)


# ------------------------------------------------------------------------------------------------ 별항구 바닥
static func _crystal(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator, variant: int) -> void:
	var tint: Color = p.accent.lerp(Color("#B9A6FF"), 0.15 if variant == 0 else 0.75)
	for k: int in range(4):
		var a: float = TAU * float(k) / 4.0 + rng.randf_range(-0.4, 0.4)
		var lean: float = 0.0 if k == 0 else rng.randf_range(0.25, 0.55)
		var tall: float = 0.38 if k == 0 else rng.randf_range(0.16, 0.27)
		b.transform = Transform3D(Basis(Vector3(-sin(a), 0.0, cos(a)), -lean), Vector3(cos(a), 0.0, sin(a)) * (0.0 if k == 0 else 0.07))
		b.color = tint.darkened(0.10)
		b.add_cylinder(0.05, 0.07, tall * 0.7, 5, Vector3.ZERO, false, false)
		b.color = tint.lightened(0.28)
		b.add_cylinder(0.07, 0.0, tall * 0.3, 5, Vector3(0.0, tall * 0.7, 0.0), false, false)
	b.transform = Transform3D.IDENTITY


static func _crater(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	var n: int = 10
	var rings: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for i: int in range(n):
		var a: float = TAU * float(i) / float(n)
		var k: float = rng.randf_range(0.92, 1.08)
		var d := Vector3(cos(a), 0.0, sin(a)) * k
		rings[0].append(d * 0.62 + Vector3(0.0, 0.004, 0.0))
		rings[1].append(d * 0.46 + Vector3(0.0, 0.06, 0.0))
		rings[2].append(d * 0.34 + Vector3(0.0, 0.012, 0.0))
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = rings[0][i] + rings[0][j]
		b.color = p.tile_top.lightened(0.05)
		b.add_quad_facing([rings[0][i], rings[0][j], rings[1][j], rings[1][i]], out + Vector3.UP)
		b.color = p.tile_side.lightened(0.12)
		b.add_quad_facing([rings[1][i], rings[1][j], rings[2][j], rings[2][i]], Vector3.UP * 2.0 - out)
	b.color = p.tile_side.lightened(0.26)
	b.add_fan_facing(rings[2], Vector3.UP)


static func _stardot(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.color = p.accent.lightened(0.25)
	var pts := PackedVector3Array()
	for k: int in range(8):
		var a: float = TAU * float(k) / 8.0
		var r: float = 0.13 if k % 2 == 0 else 0.045
		pts.append(Vector3(cos(a) * r, 0.012, sin(a) * r))
	for k: int in range(8):
		b.add_triangle_facing(Vector3(0.0, 0.016, 0.0), pts[k], pts[(k + 1) % 8], Vector3.UP)
