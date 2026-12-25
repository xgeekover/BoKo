class_name LowPolyDecor
extends RefCounted
## 허브 바닥을 채우는 작은 꾸밈(그림 다듬기 — D-193): 풀 · 꽃 · 조개 · 고사리 · 비비추 · 톱니 · 고깔 · 수정 · 분화구 …. 자산 키가 아니다 — 모듈은 모르고, HubDecor가 월드의
## `theme.tile_style`(grass · forest · metal · space)을 보고 고른다. 충돌 없음(보코가 지나간다 — 키 0.5 m 아래). 원점 = 바닥 가운데. 결정적.
## 모두 정점 색 + 면 법선(LowPolyMeshBuilder) · 잎은 앞뒤 두 면.

## 무늬 → [[모양, 개수(반지름 24 m 섬 기준), 가장 작은 크기, 가장 큰 크기, 뭉침 0~1, 자리], …]. 자리 = any(어디나) · path(길가) · rim(섬 둘레 띠)
const KINDS: Dictionary = {
	&"grass": [[&"tuft", 130, 0.8, 1.35, 0.6, &"any"], [&"daisy", 56, 0.9, 1.35, 0.85, &"any"], [&"daisy", 16, 0.8, 1.1, 0.0, &"path"], [&"bell_pink", 44, 0.9, 1.3, 0.85, &"any"],
			[&"bell_pink", 16, 0.8, 1.1, 0.0, &"path"], [&"sunny", 40, 0.9, 1.3, 0.85, &"any"], [&"sunny", 12, 0.8, 1.1, 0.0, &"path"], [&"bush", 22, 0.8, 1.3, 0.4, &"any"],
			[&"bush", 20, 0.9, 1.45, 0.3, &"rim"], [&"beachgrass", 34, 0.8, 1.3, 0.7, &"rim"], [&"shell", 26, 0.8, 1.4, 0.2, &"rim"], [&"starfish", 16, 0.8, 1.3, 0.1, &"rim"],
			[&"pebble", 22, 0.6, 1.4, 0.2, &"any"], [&"pebble", 22, 0.6, 1.1, 0.0, &"path"], [&"cobble", 90, 0.75, 1.2, 0.0, &"road"]],
	&"forest": [[&"tuft", 80, 0.8, 1.3, 0.5, &"any"], [&"fern", 64, 0.9, 1.6, 0.7, &"any"], [&"fern", 20, 0.8, 1.2, 0.0, &"path"], [&"toadstool", 32, 0.7, 1.4, 0.9, &"any"],
			[&"glowcap", 24, 0.8, 1.5, 0.9, &"any"], [&"glowcap", 16, 0.7, 1.1, 0.0, &"path"], [&"bell_pink", 24, 0.85, 1.2, 0.9, &"any"], [&"bush", 20, 0.85, 1.4, 0.4, &"any"],
			[&"bush", 18, 1.0, 1.5, 0.3, &"rim"], [&"hosta", 34, 0.9, 1.6, 0.5, &"any"], [&"hosta", 14, 0.9, 1.4, 0.0, &"path"], [&"leaves", 30, 0.8, 1.5, 0.5, &"any"], [&"cobble", 70, 0.8, 1.25, 0.0, &"road"]],
	&"metal": [[&"gearlet", 26, 0.7, 1.4, 0.7, &"any"], [&"bolt", 34, 0.8, 1.4, 0.7, &"any"], [&"hatch", 9, 0.9, 1.2, 0.0, &"any"],
			[&"cone", 14, 0.9, 1.1, 0.0, &"path"], [&"planter", 18, 0.9, 1.15, 0.0, &"path"], [&"planter", 10, 0.9, 1.2, 0.2, &"rim"], [&"pipe", 20, 0.9, 1.2, 0.2, &"rim"], [&"beacon", 20, 0.9, 1.1, 0.0, &"rim"]],
	&"space": [[&"crystal", 34, 0.6, 1.5, 0.85, &"any"], [&"crystal", 16, 0.9, 1.8, 0.4, &"rim"], [&"crater", 22, 0.7, 1.8, 0.1, &"any"], [&"bigcrater", 6, 1.9, 2.9, 0.0, &"any"], [&"stardot", 34, 0.8, 1.5, 0.5, &"any"],
			[&"glowbud", 40, 1.0, 1.7, 0.8, &"any"], [&"glowbud", 16, 1.0, 1.3, 0.0, &"path"], [&"pebble", 40, 0.6, 1.7, 0.4, &"any"], [&"stud", 60, 1.0, 1.0, 0.0, &"edge"]],
}
const SHAPES: Dictionary = {&"tuft": 2, &"bush": 2, &"pebble": 2, &"crystal": 2, &"cobble": 2}      # 모양 수(없으면 1)
## 바람에 기우는 모양(HubLife)
const SWAYS: Array[StringName] = [&"tuft", &"daisy", &"bell_pink", &"sunny", &"fern", &"hosta", &"beachgrass", &"glowbud"]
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
		&"pebble": _pebble(b, p, rng, variant)
		&"fern": _fern(b, p, rng)
		&"toadstool": _toadstool(b, rng, Color("#E8587A"), CREAM)
		&"glowcap": _toadstool(b, rng, p.accent.lerp(Color("#8FF0E0"), 0.55), CREAM)
		&"bolt": _bolt(b, p)
		&"stripe": _stripe(b, p)
		&"crystal": _crystal(b, p, rng, variant)
		&"crater": _crater(b, p, rng)
		&"stardot": _stardot(b, p)
		&"beachgrass": _beachgrass(b, p, rng)
		&"shell": _shell(b)
		&"starfish": _starfish(b)
		&"cobble": _cobble(b, p, rng, variant)
		&"hosta": _hosta(b, p, rng)
		&"leaves": _leaves(b, p, rng)
		&"gearlet": _gearlet(b, p)
		&"hatch": _hatch(b, p)
		&"cone": _cone(b, p)
		&"planter": _planter(b, p, rng)
		&"pipe": _pipe(b, p)
		&"beacon": _beacon(b, p)
		&"bigcrater": _bigcrater(b, p, rng)
		&"glowbud": _glowbud(b, p, rng)
		&"stud": _stud(b, p)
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
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var root: Vector3 = dir * rng.randf_range(0.01, 0.06)
		var side := Vector3(-dir.z, 0.0, dir.x) * 0.03
		var tall: float = rng.randf_range(0.17, 0.27) * grown
		var knee: Vector3 = root + dir * 0.04 + Vector3(0.0, tall * 0.55, 0.0)
		var tip: Vector3 = root + dir * rng.randf_range(0.09, 0.17) + Vector3(0.0, tall, 0.0)
		for s: float in [1.0, -1.0]:                                          # 앞뒤 두 면: 밑동 한 장 + 끝 한 장
			b.color = p.grass_deep()
			b.add_triangle(root - side * s, root + side * s, knee + side * s * 0.6)
			b.color = p.grass_sun().lightened(0.10)
			b.add_triangle(root - side * s * 0.9, knee + side * s * 0.6, tip)


static func _bloom(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator, petal: Color, heart: Color, stems: int) -> void:
	for s: int in range(stems):
		var at := Vector3(rng.randf_range(-0.17, 0.17), 0.0, rng.randf_range(-0.17, 0.17)) if s > 0 else Vector3.ZERO
		var h: float = rng.randf_range(0.17, 0.30)
		var top: Vector3 = at + Vector3(0.0, h, 0.0)
		b.color = p.foliage()
		for side: Vector3 in [Vector3(0.018, 0.0, 0.008), Vector3(-0.018, 0.0, -0.008)]:
			b.add_triangle(at - side, at + side, top + side * 0.6)
		var u: float = rng.randf() * TAU
		b.color = p.grass_sun()
		LowPolyKit.leaf(b, at, at + Vector3(cos(u) * 0.12, h * 0.62, sin(u) * 0.12), Vector3(-sin(u), 0.0, cos(u)) * 0.03)
		var tilt := Basis(Vector3(rng.randf_range(-1.0, 1.0), 0.0, rng.randf_range(-1.0, 1.0)).normalized(), 0.35)
		for k: int in range(5):                                             # 꽃잎 다섯(위에서 보는 면 + 끝만 뒤집어 옆에서도 보인다)
			var a0: float = TAU * float(k) / 5.0
			var out := Vector3(cos(a0), 0.18, sin(a0))
			var wide := Vector3(-sin(a0), 0.0, cos(a0)) * 0.042
			b.color = petal if k % 2 == 0 else petal.darkened(0.06)
			b.add_quad_facing([top, top + tilt * (out * 0.055 - wide), top + tilt * (out * 0.108), top + tilt * (out * 0.055 + wide)], Vector3.UP)
			b.add_triangle_facing(top, top + tilt * (out * 0.055 - wide), top + tilt * (out * 0.108), Vector3.DOWN)
		b.color = heart
		b.transform = Transform3D(tilt, top)
		b.add_cylinder(0.034, 0.0, 0.034, 5, Vector3.ZERO, false, false)
		b.transform = Transform3D.IDENTITY


static func _bush(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator, variant: int) -> void:
	b.color = p.foliage()
	b.add_blob(Vector3(0.34, 0.27, 0.32), 7, 4, Vector3(0.0, 0.16, 0.0), 0.1, rng)
	b.add_blob(Vector3(0.23, 0.19, 0.22), 6, 3, Vector3(0.28, 0.11, 0.08), 0.1, rng)
	b.color = p.foliage_light()
	b.add_blob(Vector3(0.21, 0.17, 0.2), 6, 3, Vector3(-0.22, 0.13, 0.12), 0.1, rng)
	b.grade_height(0, 0.0, 0.42, LowPolyProps.LEAF_LOW, LowPolyProps.LEAF_HIGH)
	if variant % 2 == 1:                                         # 열매 · 꽃
		for k: int in range(5):
			var a: float = TAU * float(k) / 5.0 + 0.3
			b.color = Color("#FF6B6B") if k % 2 == 0 else PINK.lightened(0.35)
			b.add_sphere(Vector3.ONE * 0.036, 4, 2, Vector3(cos(a) * 0.27, 0.27 + 0.05 * float(k % 2), sin(a) * 0.25))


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
		b.add_cylinder(0.036 * s, 0.028 * s, 0.16 * s, 4, at, false, false)
		b.color = cap
		b.add_dome(Vector3(0.115, 0.095, 0.115) * s, 6, 2, at + Vector3(0.0, 0.14 * s, 0.0), true)
		b.color = stem
		for d: int in range(3 if k == 0 else 1):
			var a: float = TAU * float(d) / 3.0 + 0.5
			b.add_disc(0.022 * s, 4, at + Vector3(cos(a) * 0.055 * s, 0.224 * s, sin(a) * 0.055 * s))


# ------------------------------------------------------------------------------------------------ 공장 바닥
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


# ------------------------------------------------------------------------------------------------ 바닷가 · 길돌
static func _beachgrass(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	for i: int in range(6):
		var ang: float = TAU * float(i) / 6.0 + rng.randf_range(-0.4, 0.4)
		_blade(b, Vector3.ZERO, ang, rng.randf_range(0.22, 0.36), rng.randf_range(0.10, 0.22), 0.018, p.grass_dry().darkened(0.14), p.grass_dry().lightened(0.22))


static func _shell(b: LowPolyMeshBuilder) -> void:
	for i: int in range(6):                                              # 부채조개: 골마다 두 톤
		var a0: float = PI * float(i) / 6.0
		var a1: float = PI * float(i + 1) / 6.0
		b.color = Color("#FFB7A6") if i % 2 == 0 else Color("#FFF0E2")
		b.add_triangle_facing(Vector3(0.0, 0.03, 0.0), Vector3(cos(a0) * 0.10, 0.045, sin(a0) * 0.10), Vector3(cos(a1) * 0.10, 0.045, sin(a1) * 0.10), Vector3.UP)
		b.add_quad_facing([Vector3(cos(a0) * 0.10, 0.045, sin(a0) * 0.10), Vector3(cos(a1) * 0.10, 0.045, sin(a1) * 0.10), Vector3(cos(a1) * 0.11, 0.0, sin(a1) * 0.11), Vector3(cos(a0) * 0.11, 0.0, sin(a0) * 0.11)], Vector3(cos(a0), 0.3, sin(a0)))
	b.color = Color("#F29C8C")
	b.add_cylinder(0.035, 0.02, 0.045, 5, Vector3(0.0, 0.0, -0.01), false, true)


static func _starfish(b: LowPolyMeshBuilder) -> void:
	for i: int in range(5):
		var a: float = TAU * float(i) / 5.0
		var tip := Vector3(cos(a) * 0.13, 0.008, sin(a) * 0.13)
		var l := Vector3(cos(a - 0.63) * 0.045, 0.008, sin(a - 0.63) * 0.045)
		var r := Vector3(cos(a + 0.63) * 0.045, 0.008, sin(a + 0.63) * 0.045)
		b.color = Color("#FF8A5C")
		b.add_triangle_facing(Vector3(0.0, 0.04, 0.0), l, tip, Vector3.UP)
		b.color = Color("#FFA878")
		b.add_triangle_facing(Vector3(0.0, 0.04, 0.0), tip, r, Vector3.UP)


## 길 위 납작한 돌(윗면 2 cm — 길 안내 점보다 낮다)
static func _cobble(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator, variant: int) -> void:
	var n: int = 6 + variant
	var top := PackedVector3Array()
	var low := PackedVector3Array()
	for i: int in range(n):
		var a: float = TAU * float(i) / float(n) + rng.randf_range(-0.16, 0.16)
		var r: float = rng.randf_range(0.17, 0.23)
		top.append(Vector3(cos(a) * r, 0.026, sin(a) * r * 0.82))
		low.append(Vector3(cos(a) * (r + 0.025), 0.012, sin(a) * (r + 0.025) * 0.82))
	b.color = p.rock().lightened(0.34).lerp(p.path(), 0.30) if variant == 0 else p.path().lightened(0.30)
	if p.tile_style == &"forest" and variant == 1:                         # 숲길 돌은 이끼가 꼈다
		b.color = p.rock().lightened(0.20).lerp(p.foliage_light(), 0.42)
	b.add_fan_facing(top, Vector3.UP)
	b.color = p.path().darkened(0.24)
	for i: int in range(n):
		b.add_quad_facing([top[i], top[(i + 1) % n], low[(i + 1) % n], low[i]], top[i] + top[(i + 1) % n] + Vector3.UP * 0.2)


# ------------------------------------------------------------------------------------------------ 숲
## 떨어진 잎(납작 — 넉 장)
static func _leaves(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	var tones: Array[Color] = [p.accent.lerp(p.tile_side, 0.25), Color("#E8879B"), p.foliage_light(), p.accent.darkened(0.12)]
	for k: int in range(5):
		var a: float = rng.randf() * TAU
		var c := Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(0.05, 0.36) + Vector3(0.0, 0.014 + 0.003 * float(k), 0.0)
		var u: float = rng.randf() * TAU
		var d := Vector3(cos(u), 0.12, sin(u)) * 0.085
		var w := Vector3(-sin(u), 0.0, cos(u)) * 0.042
		b.color = tones[k % tones.size()]
		b.add_quad_facing([c - d, c + w, c + d, c - w], Vector3.UP)


# ------------------------------------------------------------------------------------------------ 공장
static func _gearlet(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.FORWARD, 0.3), Vector3(0.0, 0.03, 0.0))
	b.color = LowPolyFactory.BRASS
	LowPolyCosmetics.gear_xy(b, 0.17, 0.125, 7, 0.05, Vector3.ZERO)
	b.transform = Transform3D.IDENTITY
	b.color = p.tile_side.darkened(0.2)
	b.add_disc(0.05, 6, Vector3(0.0, 0.058, 0.0))


## 둥근 맨홀 뚜껑(납작)
static func _hatch(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.color = p.tile_side.darkened(0.15)
	b.add_cylinder(0.50, 0.47, 0.02, 12, Vector3.ZERO, false, true)
	b.color = p.tile_side.lightened(0.24)
	b.add_disc(0.42, 12, Vector3(0.0, 0.024, 0.0))
	b.color = p.tile_side.darkened(0.05)
	for k: int in range(3):
		var z: float = -0.2 + 0.2 * float(k)
		b.add_quad_facing([Vector3(-0.27, 0.028, z - 0.04), Vector3(0.27, 0.028, z - 0.04), Vector3(0.27, 0.028, z + 0.04), Vector3(-0.27, 0.028, z + 0.04)], Vector3.UP)


## 안전 고깔
static func _cone(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.color = p.tile_side.darkened(0.25)
	b.add_box(Vector3(0.24, 0.03, 0.24), Vector3(0.0, 0.015, 0.0))
	b.color = p.accent
	b.add_cylinder(0.09, 0.065, 0.12, 7, Vector3(0.0, 0.03, 0.0), false, false)
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_cylinder(0.065, 0.047, 0.08, 7, Vector3(0.0, 0.15, 0.0), false, false)
	b.color = p.accent
	b.add_cylinder(0.047, 0.018, 0.12, 7, Vector3(0.0, 0.23, 0.0), false, true)


## 화분(철판 상자 + 둥근 나무 두 덩이) — 공장섬에도 푸른 것이 있다
static func _planter(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	b.color = p.tile_side.lightened(0.20)
	b.add_box(Vector3(0.62, 0.17, 0.26), Vector3(0.0, 0.085, 0.0))
	b.color = p.accent
	for s: float in [-1.0, 1.0]:
		b.add_quad_facing([Vector3(-0.31, 0.12, s * 0.133), Vector3(0.31, 0.12, s * 0.133), Vector3(0.31, 0.155, s * 0.133), Vector3(-0.31, 0.155, s * 0.133)], Vector3(0.0, 0.0, s))
	var from: int = b.vertex_count()
	b.color = Color("#6FBF73")
	b.add_blob(Vector3(0.16, 0.13, 0.13), 6, 3, Vector3(-0.15, 0.25, 0.0), 0.1, rng)
	b.color = Color("#8FD07A")
	b.add_blob(Vector3(0.14, 0.11, 0.12), 6, 3, Vector3(0.14, 0.23, 0.0), 0.1, rng)
	b.grade_height(from, 0.14, 0.38, LowPolyProps.LEAF_LOW, LowPolyProps.LEAF_HIGH)


## 바닥 배관(두 줄 + 이음쇠 — 둘레)
static func _pipe(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	for k: int in range(2):
		var z: float = -0.12 + 0.24 * float(k)
		b.color = [p.accent.darkened(0.06), LowPolyFactory.TEAL.darkened(0.12)][k]
		b.transform = Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(-0.8, 0.10, z))
		b.add_cylinder(0.07, 0.07, 1.6, 6, Vector3.ZERO, false, false)
		b.color = p.tile_side.darkened(0.10)
		for x: float in [0.05, 0.8, 1.55]:
			b.add_cylinder(0.095, 0.095, 0.10, 6, Vector3(0.0, x - 0.05, 0.0), true, true)
	b.transform = Transform3D.IDENTITY


## 둘레 불빛(낮은 말뚝 등)
static func _beacon(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.color = p.tile_side.darkened(0.18)
	b.add_cylinder(0.10, 0.08, 0.06, 6, Vector3.ZERO, false, true)
	b.add_cylinder(0.045, 0.045, 0.16, 6, Vector3(0.0, 0.06, 0.0), false, false)
	b.color = p.accent.lightened(0.38)
	b.add_cylinder(0.07, 0.06, 0.09, 6, Vector3(0.0, 0.22, 0.0), true, true)
	b.color = p.tile_side.darkened(0.18)
	b.add_cylinder(0.085, 0.03, 0.05, 6, Vector3(0.0, 0.31, 0.0), true, true)


# ------------------------------------------------------------------------------------------------ 별항구
## 큰 분화구(낮은 테 + 어두운 바닥 + 튄 돌빛 줄기 — 거의 납작해 걸어 지나간다)
static func _bigcrater(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	var n: int = 14
	var floor_c: Color = p.sky_bottom.lerp(p.tile_top, 0.22)
	var specs: Array = [[0.72, 0.004, p.tile_top], [0.60, 0.034, p.tile_top.lightened(0.25)], [0.50, 0.010, floor_c.lightened(0.18)], [0.28, 0.008, floor_c]]
	var wob := PackedFloat32Array()
	for i: int in range(n):
		wob.append(rng.randf_range(0.93, 1.07))
	for k: int in range(3):
		for i: int in range(n):
			var j: int = (i + 1) % n
			var a0: float = TAU * float(i) / float(n)
			var a1: float = TAU * float(j) / float(n)
			var d0 := Vector3(cos(a0), 0.0, sin(a0)) * wob[i]
			var d1 := Vector3(cos(a1), 0.0, sin(a1)) * wob[j]
			b.color = specs[k + 1][2] if k > 0 else p.tile_top.lightened(0.18)
			b.add_quad_facing([d0 * float(specs[k][0]) + Vector3.UP * float(specs[k][1]), d1 * float(specs[k][0]) + Vector3.UP * float(specs[k][1]),
					d1 * float(specs[k + 1][0]) + Vector3.UP * float(specs[k + 1][1]), d0 * float(specs[k + 1][0]) + Vector3.UP * float(specs[k + 1][1])], Vector3.UP)
	b.color = floor_c.darkened(0.06)
	var pit := PackedVector3Array()                          # 바닥도 안쪽 고리의 흔들린 점을 그대로 잇는다 — 고른 원판을 깔면 고리와 어긋난 틈으로 흰 땅이 비쳤다
	for i: int in range(n):
		var a: float = TAU * float(i) / float(n)
		pit.append(Vector3(cos(a), 0.0, sin(a)) * wob[i] * 0.28 + Vector3.UP * 0.008)
	b.add_fan_facing(pit, Vector3.UP)


## 빛나는 별싹(가는 줄기 + 빛 방울 + 두 잎)
static func _glowbud(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	for k: int in range(3):
		var at := Vector3.ZERO if k == 0 else Vector3(rng.randf_range(-0.16, 0.16), 0.0, rng.randf_range(-0.16, 0.16))
		var h: float = rng.randf_range(0.16, 0.32)
		_blade(b, at, rng.randf() * TAU, h, 0.03, 0.013, p.tile_side, p.tile_side.lightened(0.2))
		_blade(b, at, rng.randf() * TAU, h * 0.45, 0.10, 0.030, p.sky_bottom.darkened(0.1), p.sky_bottom.lightened(0.25))
		b.color = [p.accent.lightened(0.30), Color("#FFD9F0"), p.accent.lightened(0.10)][k]
		b.add_sphere(Vector3(0.042, 0.05, 0.042), 5, 2, at + Vector3(0.0, h + 0.02, 0.0))


## 길 가장자리 불빛(납작한 점등)
static func _stud(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.color = p.tile_side
	b.add_cylinder(0.10, 0.085, 0.02, 6, Vector3(0.0, 0.01, 0.0), false, true)
	b.color = p.accent.lightened(0.22)
	b.add_cylinder(0.06, 0.05, 0.012, 6, Vector3(0.0, 0.03, 0.0), false, true)


# ------------------------------------------------------------------------------------------------ 따로 얹는 것(HubDecor가 소품에 붙인다 — 흩뿌리지 않는다)
## 분수 물줄기: 위 그릇 가장자리에서 물 위로 떨어지는 여덟 가닥 + 꼭지 물보라 + 물결 고리. 원점 = 분수 바닥 가운데(LowPolyLandmarks.fountain 치수)
static func fountain_water(p: LowPolyPalette) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var water: Color = LowPolyLandmarks.WATER.lightened(0.30)
	var foam: Color = LowPolyLandmarks.WATER.lerp(LowPolyPalette.WHITE_SOFT, 0.72)
	for k: int in range(8):
		var a: float = TAU * float(k) / 8.0
		var out := Vector3(cos(a), 0.0, sin(a))
		var side := Vector3(-out.z, 0.0, out.x)
		var pts: Array[Vector3] = [out * 0.44 + Vector3(0.0, 1.21, 0.0), out * 0.56 + Vector3(0.0, 1.16, 0.0), out * 0.65 + Vector3(0.0, 0.90, 0.0), out * 0.70 + Vector3(0.0, 0.39, 0.0)]
		var wide: Array[float] = [0.045, 0.055, 0.045, 0.035]
		for i: int in range(3):
			var q: Array = [pts[i] - side * wide[i], pts[i] + side * wide[i], pts[i + 1] + side * wide[i + 1], pts[i + 1] - side * wide[i + 1]]
			b.color = foam if (i + k) % 2 == 0 else water
			b.add_quad_facing(q, out + Vector3.UP * 0.2)
			b.add_quad_facing(q, -out - Vector3.UP * 0.2)
		b.color = foam
		b.add_disc(0.085, 6, out * 0.71 + Vector3(0.0, 0.388, 0.0))
	for k2: int in range(5):                                                   # 꼭지에서 솟는 물보라
		var a2: float = TAU * float(k2) / 5.0
		var dir := Vector3(cos(a2), 0.0, sin(a2))
		b.color = foam
		LowPolyKit.leaf(b, Vector3(0.0, 1.38, 0.0), dir * 0.20 + Vector3(0.0, 1.52, 0.0), Vector3(-dir.z, 0.0, dir.x) * 0.03)
	if p.tile_style == &"space":
		b.tint(p.accent, 0.8, 1.2)
	return b


## 넓은 잎 포기(비비추 — 숲 그늘): 둥글게 퍼진 두 톤 잎 여섯
static func _hosta(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	var deep: Color = p.foliage_pine().lerp(p.sky_top, 0.18)
	for i: int in range(7):
		var ang: float = TAU * float(i) / 7.0 + rng.randf_range(-0.2, 0.2)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var wide := Vector3(-dir.z, 0.0, dir.x) * rng.randf_range(0.085, 0.115)
		var far: float = rng.randf_range(0.26, 0.36)
		var mid: Vector3 = dir * far * 0.55 + Vector3(0.0, rng.randf_range(0.13, 0.19), 0.0)
		var tip: Vector3 = dir * far + Vector3(0.0, 0.06, 0.0)
		b.color = deep.lightened(0.06 * float(i % 2))
		b.add_triangle_facing(Vector3.ZERO, mid - wide, mid, Vector3.UP)
		b.add_triangle_facing(mid - wide, tip, mid, Vector3.UP)
		b.color = deep.lerp(p.foliage_light(), 0.55)
		b.add_triangle_facing(Vector3.ZERO, mid, mid + wide, Vector3.UP)
		b.add_triangle_facing(mid, tip, mid + wide, Vector3.UP)
	b.color = PINK.lightened(0.30)
	for k: int in range(3):
		b.add_sphere(Vector3(0.028, 0.035, 0.028), 4, 2, Vector3(0.03 * float(k - 1), 0.22 + 0.05 * float(k % 2), 0.02 * float(k % 2)))


# ------------------------------------------------------------------------------------------------ 마당(HubDecor가 넓은 빈터에 하나씩 놓는다 — 흩뿌리지 않는다)
## 무늬 → 차례로 놓는 마당. 공장섬 남쪽은 빈 철판뿐이라 휑했다(그래픽 점검 0.5.0)
const YARDS: Dictionary = {&"metal": [&"loading_bay", &"garden", &"cable_run"]}
const YARD_RADIUS: float = 2.9             # 마당 하나가 차지하는 반지름
const MARK_Y: float = 0.012                # 바닥에 칠한 표시의 높이(길 안내 점보다 낮다)


## 마당 하나를 b에 더한다(원점 = 가운데, 앞 = −Z = 광장 쪽). 모두 낮다: 칠 · 두께 3 cm 철판 · 높이 10 cm 화단 턱 — 충돌이 없으니 밟고 지나간다
static func yard(b: LowPolyMeshBuilder, kind: StringName, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	match kind:
		&"loading_bay": _loading_bay(b, p)
		&"garden": _garden(b, p, rng)
		&"cable_run": _cable_run(b, p)


static func _paint(b: LowPolyMeshBuilder, x0: float, z0: float, x1: float, z1: float, y: float = MARK_Y) -> void:
	b.add_quad_facing([Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)], Vector3.UP)


## 밟는 철판(두께 3 cm + 네 귀 볼트 + 가운데 미끄럼 살)
static func _tread_plate(b: LowPolyMeshBuilder, p: LowPolyPalette, x: float, z: float, w: float, d: float) -> void:
	b.color = p.tile_top.lerp(p.tile_side, 0.34)
	b.add_box(Vector3(w, 0.03, d), Vector3(x, 0.015, z))
	b.color = p.tile_top.lightened(0.10)
	var bars: int = maxi(int(w / 0.34), 2)
	for k: int in range(bars):
		var at: float = x - w * 0.5 + w * (float(k) + 0.5) / float(bars)
		_paint(b, at - 0.05, z - d * 0.32, at + 0.05, z + d * 0.32, 0.034)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			b.color = p.tile_side.darkened(0.10)
			b.add_cylinder(0.055, 0.045, 0.022, 6, Vector3(x + sx * (w * 0.5 - 0.11), 0.03, z + sz * (d * 0.5 - 0.11)), false, true)


## 짐 내리는 자리: 주황 테두리(앞이 트임) · 뒤쪽 빗금 띠 · 들어가는 방향의 큰 꺾쇠 셋 · 짐 놓는 철판
static func _loading_bay(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var line: Color = p.accent.lerp(LowPolyFactory.BRASS, 0.25)
	var cream: Color = p.sky_bottom.lerp(LowPolyPalette.WHITE_SOFT, 0.35)
	b.color = line
	_paint(b, -2.1, -1.7, -1.96, 1.70)
	_paint(b, 1.96, -1.7, 2.1, 1.70)
	for k: int in range(12):                                         # 뒤쪽 빗금 띠(주황 · 짙은 철)
		b.color = line if k % 2 == 0 else p.tile_side.darkened(0.25)
		var x: float = lerpf(-2.1, 2.1 - 0.35, float(k) / 11.0)
		var skew: float = 0.16
		b.add_quad_facing([Vector3(x, MARK_Y, 1.70), Vector3(x + 0.35, MARK_Y, 1.70), Vector3(minf(x + 0.35 + skew, 2.1), MARK_Y, 2.05), Vector3(minf(x + skew, 2.1), MARK_Y, 2.05)], Vector3.UP)
	b.color = cream
	for k: int in range(3):                                          # 꺾쇠: 앞(−Z)에서 안쪽(+Z)으로
		var z: float = -1.85 + 0.52 * float(k)
		for s: float in [-1.0, 1.0]:
			b.add_quad_facing([Vector3(0.0, MARK_Y, z + 0.42), Vector3(0.0, MARK_Y, z + 0.66), Vector3(s * 0.62, MARK_Y, z + 0.24), Vector3(s * 0.62, MARK_Y, z)], Vector3.UP)
	_tread_plate(b, p, 0.0, 0.88, 2.3, 1.25)
	for s: float in [-1.0, 1.0]:                                     # 짐 받침(낮은 나무 판 두 줄)
		b.color = LowPolyFactory.BRASS.lerp(p.tile_side, 0.30)
		for k: int in range(3):
			b.add_box(Vector3(0.62, 0.035, 0.13), Vector3(s * 1.55, 0.085, 0.60 + 0.24 * float(k)))
		b.color = LowPolyFactory.BRASS.lerp(p.tile_side, 0.55)
		for x: float in [-0.24, 0.24]:
			b.add_box(Vector3(0.09, 0.065, 0.62), Vector3(s * 1.55 + x, 0.0325, 0.84))


## 쉼터 화단: 낮은 턱을 두른 반달 화단 둘(둥근 떨기 + 꽃) · 가운데 둥근 표시
static func _garden(b: LowPolyMeshBuilder, p: LowPolyPalette, rng: RandomNumberGenerator) -> void:
	b.color = p.accent.lerp(LowPolyFactory.BRASS, 0.25)
	LowPolyKit.ring_tiles(b, 0.72, 0.86, MARK_Y, 16, 0.0, 0.0, [b.color] as Array[Color], rng, 0.0)
	b.color = LowPolyFactory.TEAL.lerp(p.tile_top, 0.35)
	LowPolyKit.ring_tiles(b, 0.0, 0.46, MARK_Y, 12, 0.0, 0.0, [b.color] as Array[Color], rng, 0.02)
	for s: float in [-1.0, 1.0]:
		var n: int = 9
		var inner := PackedVector3Array()
		var outer := PackedVector3Array()
		for i: int in range(n + 1):
			var a: float = lerpf(-1.05, 1.05, float(i) / float(n)) + (PI if s < 0.0 else 0.0)
			inner.append(Vector3(cos(a), 0.0, sin(a)) * 1.55)
			outer.append(Vector3(cos(a), 0.0, sin(a)) * 2.55)
		var up := Vector3.UP * 0.10
		for i: int in range(n):                                       # 흙 · 턱
			b.color = Color("#6B4F3A").lerp(p.tile_side, 0.25)
			b.add_quad_facing([inner[i] + up * 0.7, inner[i + 1] + up * 0.7, outer[i + 1] + up * 0.7, outer[i] + up * 0.7], Vector3.UP)
			b.color = p.tile_side.lightened(0.24) if i % 2 == 0 else p.tile_side.lightened(0.16)
			for ring: Array in [[outer, 1.0, 0.09], [inner, -1.0, -0.09]]:
				var q: PackedVector3Array = ring[0]
				var out0: Vector3 = q[i].normalized() * float(ring[2])
				var out1: Vector3 = q[i + 1].normalized() * float(ring[2])
				b.add_quad_facing([q[i], q[i + 1], q[i + 1] + up, q[i] + up], -(q[i] * float(ring[1])))
				b.add_quad_facing([q[i] + out0, q[i + 1] + out1, q[i + 1] + out1 + up, q[i] + out0 + up], q[i] * float(ring[1]))
				b.add_quad_facing([q[i] + up, q[i + 1] + up, q[i + 1] + out1 + up, q[i] + out0 + up], Vector3.UP)
		for e: int in [0, n]:                                         # 양 끝 마개
			b.color = p.accent
			var mid: Vector3 = (inner[e] + outer[e]) * 0.5
			b.transform = Transform3D(Basis(Vector3.UP, -atan2(mid.z, mid.x)), mid)
			b.add_box(Vector3(1.20, 0.13, 0.12), Vector3(0.0, 0.065, 0.0))
			b.transform = Transform3D.IDENTITY
		var from: int = b.vertex_count()
		for i: int in range(5):                                       # 떨기
			var a: float = lerpf(-0.86, 0.86, float(i) / 4.0) + (PI if s < 0.0 else 0.0)
			b.color = Color("#6FBF73") if i % 2 == 0 else Color("#8FD07A")
			var r: float = rng.randf_range(0.20, 0.27)
			b.add_blob(Vector3(r * 1.1, r * 0.80, r), 6, 3, Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(1.95, 2.2) + Vector3.UP * 0.24, 0.1, rng)
		b.grade_height(from, 0.05, 0.40, LowPolyProps.LEAF_LOW, LowPolyProps.LEAF_HIGH)
		for i: int in range(4):                                       # 꽃
			var a: float = lerpf(-0.70, 0.70, float(i) / 3.0) + (PI if s < 0.0 else 0.0)
			b.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(cos(a), 0.0, sin(a)) * 1.76 + Vector3.UP * 0.06)
			var bloom := LowPolyMeshBuilder.new()
			_bloom(bloom, p, rng, SUNNY if i % 2 == 0 else PINK, CREAM, 2)
			b.append_transformed(bloom, b.transform)
			b.transform = Transform3D.IDENTITY


## 배선 줄: 낮은 함 둘을 잇는 굵은 줄 셋(살짝 휨 · 고정쇠) + 뚜껑 · 밟는 철판
static func _cable_run(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var tones: Array[Color] = [p.accent.darkened(0.04), LowPolyFactory.TEAL.darkened(0.06), p.tile_side.darkened(0.28)]
	var steps: int = 8
	for k: int in range(3):
		b.color = tones[k]
		var prev := Vector3.ZERO
		for i: int in range(steps + 1):
			var t: float = float(i) / float(steps)
			var at := Vector3(lerpf(-2.2, 2.2, t), 0.045, 0.55 * sin(TAU * t) + 0.13 * float(k - 1))
			if i > 0:
				LowPolyCosmetics.rod(b, prev, at, 0.045)
			prev = at
	for t: float in [0.25, 0.5, 0.75]:
		b.color = p.tile_side.darkened(0.12)
		b.add_box(Vector3(0.12, 0.11, 0.52), Vector3(lerpf(-2.2, 2.2, t), 0.055, 0.55 * sin(TAU * t)))
	for s: float in [-1.0, 1.0]:                                     # 배선함
		b.color = p.tile_side.lightened(0.16)
		b.add_box(Vector3(0.62, 0.24, 0.72), Vector3(s * 2.42, 0.12, 0.0), 0.03)
		b.color = p.accent
		_paint(b, s * 2.42 - 0.31, -0.10, s * 2.42 + 0.31, 0.10, 0.246)
		b.color = LowPolyFactory.TEAL.lightened(0.30)
		b.add_cylinder(0.06, 0.05, 0.04, 6, Vector3(s * 2.42, 0.24, 0.24), false, true)
	_tread_plate(b, p, -1.05, -1.55, 1.7, 1.05)
	_tread_plate(b, p, 1.05, 1.55, 1.7, 1.05)
	b.color = p.accent.lerp(LowPolyFactory.BRASS, 0.25)
	for s: float in [-1.0, 1.0]:                                     # 철판 옆 모서리 표시
		_paint(b, s * 1.05 - 1.1, s * 1.55 - 0.72, s * 1.05 - 0.6, s * 1.55 - 0.62)
		_paint(b, s * 1.05 + 0.6, s * 1.55 + 0.62, s * 1.05 + 1.1, s * 1.55 + 0.72)
