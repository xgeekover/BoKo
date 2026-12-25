class_name LowPolySpace
extends RefCounted
## 별항구 월드 상징 소품 생성기(P5-WB — GAME_DESIGN §9.8 Core 0.2.0 자산 키 표 "별항구 상징 소품 9"): 착륙 데크(크기 = 반지름) · 별돛배(고장 · 고친) ·
## 망원경 · 별자리 조각 1~4 · 칠판(블록 무늬) · 신호등(꺼짐 · 켜짐) · 작은 행성(민 구 · 고리 · 달, 크기 = 반지름) · 안테나 접시 · 훈련 고리(크기 = 반지름).
## 자산 키 = `core.mesh.<생성기 이름>`(core/data/assets/asset_keys.json — 이 파일과 같은 커밋).
## 색(§9.8 "색"): 월드 팔레트 6색을 역할로 — 달빛 패널·윗면 = tile_top, 옆·받침 = tile_side, 신호·빛 = accent, 먼 별 안개 = fog.
##   팔레트 밖 색은 별항구 월드 파일 1.1절 "보조" 값을 아래 상수로(행성 · 별빛 · 연료). 글자·숫자는 그리지 않는다(칠판 = 블록 모양 무늬).
## 꼴(§9.8 "꼴 규칙"): 플랫 셰이딩 · 정점 색(재질 하나 공유) · 앞 = −Z · 원점 = 바닥 가운데 — 예외 둘(메모 N-WB): 작은 행성 = 구 가운데(공중 장식 ·
##   마커를 돌리면 제자리에서 돈다), 별자리 조각 = **네 조각을 모은 별자리 전체**의 바닥 가운데(조각마다 같은 마커에 두면 이어진다).
##   모양 번호 = 결정적 변형(SHAPE_COUNT 밖 = 0) · 크기 인수 = ProceduralAssetLibrary.SIZED. 생성기 파일 꼴 = LowPolyFactory(P5-WA)와 같다.
## 무섭지 않게(A-9 · 월드 파일 분위기): 어두운 면 없음 — 칠판도 남보라 회색. 독자 IP(§9.8): 별돛배 = 돛단 둥근 배(로켓 아님 — 뾰족한 코·분사구 없음).

# --- 보조색(별항구 월드 파일 1.1절) ---
const PLANET: Color = Color("#FF8FB1")         # 작은 행성 장식
const STAR: Color = Color("#FFF6C2")           # 별 조각 · 별빛
const FUEL: Color = Color("#7CF07A")           # 연료 전지

## 생성기 → 모양 수(모양 번호 0 … n−1, 그 밖 = 0)
const SHAPE_COUNT: Dictionary = {
	&"space_deck_panel": 1, &"space_starship": 2, &"space_telescope": 1, &"space_constellation": 4, &"space_blackboard": 1,
	&"space_signal_light": 2, &"space_planet_orb": 3, &"space_antenna": 1, &"space_training_ring": 1,
}

# --- 착륙 데크 ---
const DECK_DEFAULT_RADIUS: float = 5.0
const DECK_TOP: float = 0.16                   # 윗면 — 계단 자동 오름(0.3 m) 아래라 어디서나 걸어 올라선다
const DECK_SIDES: int = 16
# --- 별돛배 ---
const SHIP_HULL: Vector3 = Vector3(1.25, 0.95, 2.4)   # 배 몸 반폭 · 깊이 · 반길이
const SHIP_DECK_Y: float = 1.25
const SHIP_MAST_Z: float = -0.2
const SHIP_MAST_H: float = 3.4
const SHIP_BROKEN_ROLL_DEG: float = 9.0
const SHIP_BROKEN_MAST_DEG: float = 14.0
# --- 별자리 ---
## 별 7개(x-y 평면 — 앞 −Z를 본다). 아래 조각 표로 이어진다: 모양 k = 조각 k+1
const CONSTELLATION_STARS: Array[Vector2] = [Vector2(-1.4, 0.55), Vector2(-0.7, 0.0), Vector2(0.1, 0.45), Vector2(0.75, 1.25),
		Vector2(1.45, 0.85), Vector2(0.2, 1.9), Vector2(-0.75, 1.5)]
## 조각마다 [새 별 번호들, 새 막대(별 번호 쌍)들] — 조각 k의 첫 막대는 앞 조각의 별에서 시작한다(미션마다 이어짐)
const CONSTELLATION_PIECES: Array = [
	[[0, 1], [[0, 1]]],
	[[2], [[1, 2]]],
	[[3, 4], [[2, 3], [3, 4]]],
	[[5, 6], [[3, 5], [5, 6], [6, 0]]],
]
const CONSTELLATION_STAR_RADIUS: float = 0.17
# --- 신호등 ---
const SIGNAL_HEAD_Y: float = 1.2
# --- 작은 행성 ---
const PLANET_DEFAULT_RADIUS: float = 0.8
# --- 훈련 고리 ---
const RING_DEFAULT_RADIUS: float = 1.5


static func has(generator: StringName) -> bool:
	return SHAPE_COUNT.has(generator)


## 모양 번호 → 그릴 모양(표 밖 번호 = 0)
static func shape_of(generator: StringName, variant: int) -> int:
	var n: int = int(SHAPE_COUNT.get(generator, 1))
	return variant if variant >= 0 and variant < n else 0


## size = 크기 인수(ProceduralAssetLibrary.clamp_size를 거친 값, 0 = 기본). 모르는 생성기 = null
static func build(generator: StringName, p: LowPolyPalette, variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var shape: int = shape_of(generator, variant)
	match generator:
		&"space_deck_panel": return deck_panel(p, shape, size)
		&"space_starship": return starship(p, shape)
		&"space_telescope": return telescope(p, shape)
		&"space_constellation": return constellation(p, shape)
		&"space_blackboard": return blackboard(p, shape)
		&"space_signal_light": return signal_light(p, shape)
		&"space_planet_orb": return planet_orb(p, shape, size)
		&"space_antenna": return antenna(p, shape)
		&"space_training_ring": return training_ring(p, shape, size)
	return null


# ================================================================================================ 착륙 데크
## 착륙 데크(착륙 — 광장 바닥처럼 걷는 면, 충돌 = 삼각형 그대로): 16각 낮은 판(윗면 DECK_TOP) = 가운데 판 + 고리 세 줄의 부채꼴 패널(달빛 세 톤 — 줄눈이 보이는 격자) +
## 비스듬한 옆면(tile_side · 빛 띠) + 착륙 표시(가운데 네 꼭지 별빛 · 안쪽 고리 · 고리 위 신호 점 8 — accent) + 가장자리 신호 점 8. size = 반지름(m)
static func deck_panel(p: LowPolyPalette, _shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var radius: float = size if size > 0.0 else DECK_DEFAULT_RADIUS
	var rng := _rng(5001, 0)
	var b := LowPolyMeshBuilder.new()
	var n: int = DECK_SIDES
	var y: float = DECK_TOP
	var seam: Color = p.tile_side.lerp(p.tile_top, 0.35)
	b.color = seam
	b.add_fan_facing(_deck_ring(radius, n, y), Vector3.UP)
	b.color = p.tile_top.lightened(0.10)
	b.add_fan_facing(_deck_ring(radius * 0.3, n, y + 0.003), Vector3.UP)
	var tones: Array[Color] = [p.tile_top, p.tile_top.lerp(p.sky_bottom, 0.20), p.tile_top.lerp(p.sky_top, 0.12)]
	var g: float = 0.045
	LowPolyKit.poly_tiles(b, n, 0.0, radius * 0.3 + g, radius * 0.60, y + 0.003, 1, g, tones, rng)
	LowPolyKit.poly_tiles(b, n, 0.0, radius * 0.60 + g, radius * 0.86, y + 0.003, 2, g, tones, rng)
	LowPolyKit.poly_tiles(b, n, 0.0, radius * 0.86 + g, radius * 0.99, y + 0.003, 1, 0.0, [p.tile_side.lerp(p.sky_bottom, 0.35).lightened(0.12), p.tile_side.lerp(p.sky_bottom, 0.35).lightened(0.24)], rng)
	var top: PackedVector3Array = _deck_ring(radius, n, y)
	var low: PackedVector3Array = _deck_ring(radius + 0.12, n, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = Vector3(top[i].x + top[j].x, radius, top[i].z + top[j].z)
		b.color = p.tile_side
		b.add_quad_facing([top[i], top[j], low[j], low[i]], out)
		if i % 2 == 0:                                                            # 옆면 빛 띠(한 칸 건너)
			b.color = p.accent
			var lift: Vector3 = Vector3(out.x, 0.0, out.z).normalized() * 0.006 + Vector3(0.0, 0.004, 0.0)
			b.add_quad_facing([top[i].lerp(low[i], 0.34).lerp(top[j].lerp(low[j], 0.34), 0.14) + lift, top[i].lerp(low[i], 0.34).lerp(top[j].lerp(low[j], 0.34), 0.86) + lift,
					top[i].lerp(low[i], 0.56).lerp(top[j].lerp(low[j], 0.56), 0.86) + lift, top[i].lerp(low[i], 0.56).lerp(top[j].lerp(low[j], 0.56), 0.14) + lift], out)
	# 착륙 표시(윗면 바로 위 — 걷는 면을 막지 않는 얇은 판)
	var mark_y: float = y + 0.008
	b.color = p.accent.lerp(p.tile_top, 0.35)
	LowPolyKit.ring_tiles(b, radius * 0.255, radius * 0.275, mark_y, 16, 0.0, 0.0, [b.color], rng, 0.0)
	b.color = STAR
	var arm: float = minf(radius * 0.22, 1.2)
	var waist: float = arm * 0.28
	var star := PackedVector3Array()
	for i2: int in range(8):
		var a2: float = PI * 0.25 * float(i2)
		var rr2: float = arm if i2 % 2 == 0 else waist
		star.append(Vector3(cos(a2) * rr2, mark_y, sin(a2) * rr2))
	for i3: int in range(8):
		b.color = STAR if i3 % 2 == 0 else STAR.darkened(0.14)
		b.add_triangle_facing(Vector3(0.0, mark_y, 0.0), star[i3], star[(i3 + 1) % 8], Vector3.UP)
	b.color = p.accent
	var dot: float = clampf(radius * 0.04, 0.08, 0.2)
	for i4: int in range(8):
		var a4: float = TAU * (float(i4) + 0.5) / 8.0
		b.add_box(Vector3(dot, 0.02, dot), Vector3(cos(a4) * radius * 0.48, y + 0.01, sin(a4) * radius * 0.48))
		b.add_box(Vector3(dot, 0.02, dot), Vector3(cos(a4) * radius * 0.92, y + 0.01, sin(a4) * radius * 0.92))
	return b


# ================================================================================================ 별돛배
## 별돛배(출항 부두 — 엔딩 출발): 둥근 배 몸(돛단 배 — 로켓 아님) = 띠 셋 그릇 모양(옆·바닥 tile_side · 가운데 띠 행성 분홍 · 뱃전 띠 tile_top)
## + 널 갑판 + 뱃전 난간(놋쇠빛 덮개) + 테 두른 둥근 창 + 받침 나무 둘(땅) + 돛대(꼭대기 별 · 밧줄) + 활대 + 뒤 키 · 작은 선실. 앞 = −Z = 뱃머리(앞 돛 · 뱃머리 막대).
## 모양 0 = 고장: 배가 옆으로 기울고 돛대가 비스듬하며 돛은 활대에 말려 묶였고 앞 돛은 구겨진 꾸러미 · 모양 1 = 고친: 반듯하고 큰 돛이 부풀어
## 펼쳐졌으며(별 무늬 — accent) 앞 돛이 뱃머리까지 펴졌다(색만이 아니라 모양으로도 — §9.3 5)
static func starship(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var fixed: bool = shape == 1
	var b := LowPolyMeshBuilder.new()
	# 받침 나무(땅에 놓인 그대로 — 기울지 않는다) + 앞뒤 안전띠
	for sz: float in [-1.0, 1.0]:
		b.color = p.tile_side.darkened(0.25)
		b.add_box(Vector3(1.1, 0.5, 0.42), Vector3(0.0, 0.25, sz * 1.15))
		b.color = p.accent.lerp(p.tile_side, 0.25)
		b.transform = Transform3D(Basis(Vector3.UP, 0.0 if sz < 0.0 else PI), Vector3(0.0, 0.0, sz * 1.36))
		for k: int in range(4):
			LowPolyKit.pane(b, -0.5 + 0.28 * float(k), 0.2, -0.36 + 0.28 * float(k), 0.3, -0.003)
		b.transform = Transform3D.IDENTITY
	var keel_y: float = SHIP_DECK_Y - SHIP_HULL.y
	var hull_xf := Transform3D.IDENTITY
	if not fixed:
		hull_xf = Transform3D(Basis(Vector3.BACK, deg_to_rad(-SHIP_BROKEN_ROLL_DEG)) * Basis(Vector3.RIGHT, deg_to_rad(3.0)),
				Vector3(0.0, keel_y, 0.0)) * Transform3D(Basis.IDENTITY, Vector3(0.0, -keel_y, 0.0))
	b.transform = hull_xf
	_bowl(b, SHIP_HULL, SHIP_DECK_Y, 10, 4, [p.tile_top.darkened(0.04), PLANET, p.tile_side, p.tile_side.darkened(0.12)])
	# 갑판(널 다섯 줄) + 뱃전 난간(바깥·안 두 면 · 윗덮개)
	var rail_top := PackedVector3Array()
	var rail_in := PackedVector3Array()
	for i: int in range(10):
		var a: float = TAU * float(i) / 10.0
		rail_top.append(Vector3(cos(a) * SHIP_HULL.x, SHIP_DECK_Y + 0.14, sin(a) * SHIP_HULL.z))
		rail_in.append(Vector3(cos(a) * SHIP_HULL.x * 0.92, SHIP_DECK_Y + 0.14, sin(a) * SHIP_HULL.z * 0.96))
	_deck_planks(b, p)
	for i2: int in range(10):
		var j: int = (i2 + 1) % 10
		var base_i := Vector3(rail_top[i2].x, SHIP_DECK_Y, rail_top[i2].z)
		var base_j := Vector3(rail_top[j].x, SHIP_DECK_Y, rail_top[j].z)
		var out: Vector3 = (base_i + base_j) * 0.5 - Vector3(0.0, SHIP_DECK_Y, 0.0)
		b.color = p.tile_top.darkened(0.1)
		b.add_quad_facing([base_i, base_j, rail_top[j], rail_top[i2]], out)
		b.add_quad_facing([Vector3(rail_in[i2].x, SHIP_DECK_Y, rail_in[i2].z), Vector3(rail_in[j].x, SHIP_DECK_Y, rail_in[j].z), rail_in[j], rail_in[i2]], -out)
		b.color = p.accent.lerp(p.tile_top, 0.3) if fixed else p.tile_side.lightened(0.18)
		b.add_quad_facing([rail_top[i2], rail_top[j], rail_in[j], rail_in[i2]], Vector3.UP)
	# 둥근 창(양옆 셋씩, 밝은 테 — 고친 배는 불빛 accent, 고장 난 배는 흐림)
	for sx: float in [-1.0, 1.0]:
		for z: float in [-1.1, 0.0, 1.1]:
			var yy: float = -0.36
			var px: float = SHIP_HULL.x * sqrt(maxf(0.0, 1.0 - pow(z / SHIP_HULL.z, 2.0) - pow(yy / SHIP_HULL.y, 2.0)))
			var out3 := Vector3(sx * px / pow(SHIP_HULL.x, 2.0), yy / pow(SHIP_HULL.y, 2.0), z / pow(SHIP_HULL.z, 2.0)).normalized()
			b.transform = hull_xf * Transform3D(Basis.looking_at(out3, Vector3.UP), Vector3(sx * px, SHIP_DECK_Y + yy, z) - out3 * 0.055)
			b.color = p.tile_top.lightened(0.12)
			LowPolyKit.plaque(b, LowPolyKit.circle(0.17, 8), 0.04)
			b.color = p.accent if fixed else p.tile_side.lightened(0.25)
			LowPolyKit.plaque(b, LowPolyKit.circle(0.115, 8), 0.0, 0.045)
	b.transform = hull_xf
	# 뒤 키(+Z) + 선미 등
	b.color = p.tile_side.darkened(0.2)
	b.add_box(Vector3(0.08, 0.7, 0.5), Vector3(0.0, SHIP_DECK_Y - 0.2, SHIP_HULL.z + 0.12))
	b.color = p.accent if fixed else p.tile_side.lightened(0.25)
	b.add_cylinder(0.06, 0.05, 0.13, 6, Vector3(0.0, SHIP_DECK_Y + 0.15, SHIP_HULL.z + 0.1), true, true)
	# 작은 선실(갑판 뒤쪽 — 활대 아래)
	b.color = p.tile_top
	b.add_box(Vector3(0.72, 0.30, 0.62), Vector3(0.0, SHIP_DECK_Y + 0.15, 1.25), 0.03)
	b.color = PLANET.darkened(0.08)
	b.add_box(Vector3(0.80, 0.06, 0.70), Vector3(0.0, SHIP_DECK_Y + 0.33, 1.25))
	b.transform = hull_xf * Transform3D(Basis.IDENTITY, Vector3(0.0, SHIP_DECK_Y + 0.14, 0.94))
	b.color = p.accent.lightened(0.25) if fixed else p.tile_side.lightened(0.18)
	for x: float in [-0.19, 0.19]:
		LowPolyKit.pane(b, x - 0.09, -0.06, x + 0.09, 0.08, -0.004)
	# 돛대(고장 = 비스듬히) + 꼭대기 별 + 활대 + 돛대 고리
	var mast_base := Vector3(0.0, SHIP_DECK_Y, SHIP_MAST_Z)
	var mast_xf := Transform3D(Basis.IDENTITY, mast_base)
	if not fixed:
		mast_xf = Transform3D(Basis(Vector3.BACK, deg_to_rad(-SHIP_BROKEN_MAST_DEG)), mast_base)
	b.transform = hull_xf * mast_xf
	b.color = p.tile_side.darkened(0.3)
	b.add_cylinder(0.09, 0.07, SHIP_MAST_H, 6, Vector3.ZERO, false, true)
	b.color = PLANET.darkened(0.08)
	for y0: float in [0.3, 1.5, 2.9]:
		b.add_cylinder(0.105, 0.105, 0.08, 6, Vector3(0.0, y0, 0.0), true, true)
	b.color = STAR
	LowPolyCosmetics.star(b, 0.26, 0.07, hull_xf * mast_xf * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, SHIP_MAST_H + 0.22, 0.0)))
	b.color = p.tile_side.darkened(0.2)
	LowPolyCosmetics.rod(b, Vector3(0.0, 0.55, 0.0), Vector3(0.0, 0.55, 1.7), 0.08)
	if fixed:
		_main_sail(b, p)
	else:
		b.color = LowPolyPalette.WHITE_SOFT.lerp(STAR, 0.4)
		b.transform = hull_xf * mast_xf * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.66, 0.15))
		b.add_cylinder(0.15, 0.13, 1.45, 6, Vector3.ZERO, true, true)
		b.color = p.tile_side.darkened(0.3)
		for zz: float in [0.5, 1.1]:
			b.transform = hull_xf * mast_xf * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.66, zz - 0.025))
			b.add_cylinder(0.165, 0.165, 0.05, 6, Vector3.ZERO, false, false)
	# 앞 돛(고친 = 돛대 → 뱃머리로 펼친 삼각 돛(분홍 자락), 고장 = 뱃머리에 구겨진 꾸러미) + 뱃머리 막대 + 옆 밧줄
	b.transform = hull_xf
	var bow := Vector3(0.0, SHIP_DECK_Y + 0.12, -SHIP_HULL.z)
	b.color = p.tile_side.darkened(0.2)
	LowPolyCosmetics.rod(b, bow, bow + Vector3(0.0, 0.18, -0.6), 0.07)
	var sail: Color = LowPolyPalette.WHITE_SOFT.lerp(STAR, 0.4)
	if fixed:
		b.color = p.tile_side.lightened(0.10)
		for sx1: float in [-1.0, 1.0]:                                              # 돛대 꼭대기 → 뱃전 밧줄
			LowPolyCosmetics.rod(b, Vector3(0.0, SHIP_DECK_Y + 2.95, SHIP_MAST_Z), Vector3(sx1 * SHIP_HULL.x * 0.9, SHIP_DECK_Y + 0.14, SHIP_MAST_Z - 0.4), 0.022)
		var head := Vector3(0.0, SHIP_DECK_Y + 2.7, SHIP_MAST_Z - 0.08)
		var foot := Vector3(0.0, SHIP_DECK_Y + 0.45, SHIP_MAST_Z - 0.12)
		var tip: Vector3 = bow + Vector3(0.0, 0.2, -0.5)
		var belly: Vector3 = (head + foot + tip) / 3.0 + Vector3(0.16, 0.0, 0.0)
		for face: Vector3 in [Vector3.LEFT, Vector3.RIGHT]:
			b.color = sail
			b.add_triangle_facing(head, foot, belly, face)
			b.add_triangle_facing(head, belly, tip, face)
			b.color = PLANET.lightened(0.25)
			b.add_triangle_facing(foot, tip, belly, face)
	else:
		b.color = sail
		b.add_sphere(Vector3(0.28, 0.2, 0.3), 6, 4, bow + Vector3(0.0, 0.18, 0.45))
	b.transform = Transform3D.IDENTITY
	return b


## 큰 돛(고친 배): 돛대 앞 가장자리 ~ 활대 사이, +X로 부푼 곡면(4 × 3 칸, 양면 — 가로 줄무늬 한 줄 분홍) + 가운데 별 무늬(accent, 양쪽). 현재 변환(배 · 돛대) 기준
static func _main_sail(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var rows: int = 4
	var cols: int = 3
	var grid: Array[PackedVector3Array] = []
	for u: int in range(rows + 1):
		var fu: float = float(u) / float(rows)
		var row := PackedVector3Array()
		for v: int in range(cols + 1):
			var fv: float = float(v) / float(cols)
			var reach: float = 1.65 * (1.0 - fu * 0.8)
			row.append(Vector3(0.42 * sin(PI * fv) * (1.0 - fu * 0.6), 0.7 + fu * 2.45, 0.1 + fv * reach))
		grid.append(row)
	for u2: int in range(rows):
		b.color = LowPolyPalette.WHITE_SOFT.lerp(STAR, 0.4) if u2 != 0 else PLANET.lightened(0.25)
		for v2: int in range(cols):
			var q: Array = [grid[u2][v2], grid[u2][v2 + 1], grid[u2 + 1][v2 + 1], grid[u2 + 1][v2]]
			b.add_quad_facing(q, Vector3.RIGHT)
			b.add_quad_facing(q, Vector3.LEFT)
	b.color = p.accent
	var c: Vector3 = (grid[2][1] + grid[2][2]) * 0.5
	for sx: float in [1.0, -1.0]:
		LowPolyCosmetics.star(b, 0.3, 0.02, b.transform * Transform3D(Basis(Vector3.BACK, sx * PI * 0.5), c + Vector3(sx * 0.03, 0.0, 0.0)))


## 배 몸 그릇: 가운데(0, deck_y, 0)에서 아래로 반타원체(반지름 radii — x 반폭 · y 깊이 · z 반길이). 띠마다 colors 순서(갑판 쪽 → 용골).
## 위(갑판 쪽)는 열어 둔다(갑판은 따로). 현재 변환 적용
static func _bowl(b: LowPolyMeshBuilder, radii: Vector3, deck_y: float, radial: int, rings: int, colors: Array) -> void:
	var center := Vector3(0.0, deck_y, 0.0)
	var rows: Array[PackedVector3Array] = []
	for r: int in range(rings):
		var t: float = (PI * 0.5) * float(r) / float(rings)
		var row := PackedVector3Array()
		for i: int in range(radial):
			var a: float = TAU * float(i) / float(radial)
			row.append(center + Vector3(cos(t) * cos(a) * radii.x, -sin(t) * radii.y, cos(t) * sin(a) * radii.z))
		rows.append(row)
	var keel: Vector3 = center - Vector3(0.0, radii.y, 0.0)
	for r2: int in range(rings - 1):
		b.color = colors[r2 % colors.size()]
		for i2: int in range(radial):
			var j: int = (i2 + 1) % radial
			var q: Array = [rows[r2][i2], rows[r2][j], rows[r2 + 1][j], rows[r2 + 1][i2]]
			b.add_quad_facing(q, (rows[r2][i2] + rows[r2 + 1][j]) * 0.5 - center)
	b.color = colors[(rings - 1) % colors.size()]
	var last: PackedVector3Array = rows[rings - 1]
	for i3: int in range(radial):
		var j3: int = (i3 + 1) % radial
		b.add_triangle_facing(last[i3], last[j3], keel, (last[i3] + last[j3] + keel) / 3.0 - center)


# ================================================================================================ 망원경
## 망원경(별자리 관측대): 둥근 받침(빛 띠) + 기둥 + 갈래 받침대(양옆 손잡이 바퀴) + 경통(행성 분홍 마디 셋, 앞 −Z · 위로 35° — 하늘을 본다) + 앞 렌즈(accent) +
## 뒤 접안경 + 위 작은 보조 망원경 + 놋쇠 대신 별빛 띠
static func telescope(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.tile_side
	b.add_cylinder(0.48, 0.42, 0.16, 8, Vector3.ZERO, true, true, PI / 8.0)
	b.color = p.accent.lerp(p.tile_top, 0.25)
	b.add_cylinder(0.464, 0.454, 0.03, 8, Vector3(0.0, 0.07, 0.0), false, false, PI / 8.0)
	b.color = p.tile_side.lightened(0.18)
	b.add_cylinder(0.25, 0.12, 0.16, 8, Vector3(0.0, 0.16, 0.0), false, false, PI / 8.0)
	b.color = p.tile_top
	b.add_cylinder(0.11, 0.09, 0.81, 6, Vector3(0.0, 0.30, 0.0), false, false)
	b.color = PLANET
	b.add_cylinder(0.125, 0.12, 0.08, 6, Vector3(0.0, 0.72, 0.0), true, true)
	b.color = p.tile_side.darkened(0.12)
	b.add_box(Vector3(0.5, 0.08, 0.16), Vector3(0.0, 1.13, 0.0))
	for sx: float in [-1.0, 1.0]:
		b.color = p.tile_side.darkened(0.12)
		b.add_box(Vector3(0.06, 0.3, 0.14), Vector3(sx * 0.255, 1.3, 0.0))
		b.transform = Transform3D(Basis(Vector3.UP, -sx * PI * 0.5), Vector3(sx * 0.285, 1.36, 0.0))
		b.color = STAR
		LowPolyKit.plaque(b, LowPolyKit.circle(0.055, 6), 0.03)
		b.transform = Transform3D.IDENTITY
	var pivot := Vector3(0.0, 1.36, 0.0)
	var tube := Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(90.0 - 35.0)), pivot)
	# 원기둥 축(+Y)을 앞 −Z 위로: X축으로 −55° → +Y가 (0, cos55, −sin55)
	b.transform = tube
	b.color = PLANET.darkened(0.10)
	b.add_cylinder(0.17, 0.18, 0.42, 8, Vector3(0.0, -0.55, 0.0), true, false, PI / 8.0)
	b.color = PLANET
	b.add_cylinder(0.20, 0.215, 0.62, 8, Vector3(0.0, -0.13, 0.0), true, false, PI / 8.0)
	b.color = PLANET.lightened(0.16)
	b.add_cylinder(0.225, 0.23, 0.46, 8, Vector3(0.0, 0.49, 0.0), true, false, PI / 8.0)
	b.color = STAR
	for y: Vector2 in [Vector2(-0.16, 0.215), Vector2(0.46, 0.242)]:
		b.add_cylinder(y.y, y.y, 0.07, 8, Vector3(0.0, y.x, 0.0), true, true, PI / 8.0)
	b.color = p.accent
	b.add_disc(0.2, 8, Vector3(0.0, 0.95, 0.0), true)
	b.color = p.accent.lightened(0.5)
	b.add_fan_facing(PackedVector3Array([Vector3(-0.12, 0.953, 0.02), Vector3(-0.04, 0.953, 0.12), Vector3(0.0, 0.953, 0.10), Vector3(-0.08, 0.953, 0.0)]), Vector3.UP)
	b.color = p.tile_side.darkened(0.3)
	b.add_cylinder(0.26, 0.26, 0.06, 8, Vector3(0.0, 0.92, 0.0), false, false, PI / 8.0)
	b.color = p.tile_side
	b.add_cylinder(0.06, 0.05, 0.22, 6, Vector3(0.0, -0.77, 0.0), true, false)
	b.color = p.tile_side.darkened(0.3)
	b.add_cylinder(0.075, 0.075, 0.06, 6, Vector3(0.0, -0.77, 0.0), true, true)
	b.color = PLANET.lightened(0.2)
	b.add_cylinder(0.05, 0.05, 0.5, 6, Vector3(0.0, 0.05, 0.27), true, true)       # 지역 +Z = 경통 위쪽
	b.color = p.accent
	b.add_disc(0.038, 6, Vector3(0.0, 0.553, 0.27), true)
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 별자리
## 별자리 조각(별자리 관측대 — 미션마다 이어짐 = 조각마다 `visible_when`): 모양 k = 조각 k+1 — 떠 있는 별(별빛 STAR · 뒤 작은 빛 구) +
## 앞 조각의 별과 잇는 막대(accent 쪽 흰빛). 네 조각을 같은 마커에 두면 하나의 별자리(돛 모양 — 실제 별자리를 따라 하지 않은 새 모양)가 된다.
## x-y 평면(앞 −Z를 본다), 원점 = 별자리 전체의 바닥 가운데(마커를 관측대 위 하늘 높이에 둔다). 충돌 없음
static func constellation(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var piece: Array = CONSTELLATION_PIECES[clampi(shape, 0, CONSTELLATION_PIECES.size() - 1)]
	var sr: float = CONSTELLATION_STAR_RADIUS
	for si: int in (piece[0] as Array):
		var c: Vector3 = constellation_star(si)
		b.color = STAR
		LowPolyCosmetics.star(b, sr, 0.06, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c))
		b.color = STAR.lerp(p.accent, 0.25)
		b.add_sphere(Vector3(sr * 0.45, sr * 0.45, sr * 0.3), 4, 2, c + Vector3(0.0, 0.0, 0.05))
	b.color = p.accent.lerp(LowPolyPalette.WHITE_SOFT, 0.45)
	for pair: Array in (piece[1] as Array):
		var a: Vector3 = constellation_star(int(pair[0]))
		var e: Vector3 = constellation_star(int(pair[1]))
		var d: Vector3 = (e - a).normalized()
		LowPolyCosmetics.rod(b, a + d * sr * 0.85, e - d * sr * 0.85, 0.045)
	return b


## 별 번호 → 원점 기준 자리(별자리 전체의 바닥 가운데가 원점: 가장 낮은 별의 아래 두 꼭지 y = 0 — 꼭지가 위인 다섯 꼭지 별의
## 아래 끝 = 가운데 − 반지름 × cos 36°, 좌우 가운데)
static func constellation_star(index: int) -> Vector3:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for s: Vector2 in CONSTELLATION_STARS:
		lo = Vector2(minf(lo.x, s.x), minf(lo.y, s.y))
		hi = Vector2(maxf(hi.x, s.x), maxf(hi.y, s.y))
	var q: Vector2 = CONSTELLATION_STARS[index]
	return Vector3(q.x - (lo.x + hi.x) * 0.5, q.y - lo.y + CONSTELLATION_STAR_RADIUS * cos(PI / 5.0), 0.0)


# ================================================================================================ 칠판
## 칠판(계산 교실 — 셈): 세 다리 받침(이젤) + 뒤로 조금 기운 판(남보라 회색 — 어둡지 않게) + 달빛 테 + 분필 받침 + 앞(−Z) 무늬 =
## 코딩 블록 넷(이동 · 행동 · 반복 · 조건 색 — 둘째·셋째 줄은 들여 씀, 블록 왼쪽 위 이음 턱) + 점 셋. 글자·숫자 없음(값이 바뀌는 칠판은 P6)
static func blackboard(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.tile_side.darkened(0.15)
	var feet: Array[Vector3] = [Vector3(-0.7, 0.0, -0.18), Vector3(0.7, 0.0, -0.18), Vector3(0.0, 0.0, 0.62)]
	var tops: Array[Vector3] = [Vector3(-0.6, 1.85, 0.13), Vector3(0.6, 1.85, 0.13), Vector3(0.0, 1.8, 0.15)]
	for k0: int in range(feet.size()):
		b.add_box(Vector3(0.14, 0.05, 0.14), feet[k0] + Vector3(0.0, 0.025, 0.0))
		LowPolyCosmetics.rod(b, feet[k0] + Vector3(0.0, 0.05, 0.0), tops[k0], 0.09 if k0 < 2 else 0.08)
	var lean := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(8.0)), Vector3(0.0, 1.2, -0.04))      # 위가 뒤(+Z)로
	b.transform = lean
	b.color = p.tile_side.darkened(0.22)
	b.add_box(Vector3(1.6, 1.0, 0.06), Vector3.ZERO, 0.02)
	b.color = p.tile_top
	b.add_box(Vector3(1.72, 0.08, 0.1), Vector3(0.0, 0.54, 0.0))
	b.add_box(Vector3(1.72, 0.08, 0.1), Vector3(0.0, -0.54, 0.0))
	b.add_box(Vector3(0.08, 1.0, 0.1), Vector3(-0.82, 0.0, 0.0))
	b.add_box(Vector3(0.08, 1.0, 0.1), Vector3(0.82, 0.0, 0.0))
	b.add_box(Vector3(1.3, 0.05, 0.14), Vector3(0.0, -0.6, -0.06))
	var face_z: float = -0.035
	for k: int in range(ProceduralFx.BLOCK_CATEGORIES.size()):
		b.color = BlockStyles.CATEGORY_FILL[ProceduralFx.BLOCK_CATEGORIES[k]]
		var indent: float = 0.12 if (k == 1 or k == 2) else 0.0
		var cy: float = 0.32 - 0.19 * float(k)
		b.add_box(Vector3(0.62, 0.13, 0.015), Vector3(-0.35 + indent, cy, face_z))
		b.add_box(Vector3(0.1, 0.05, 0.015), Vector3(-0.35 + indent - 0.17, cy + 0.08, face_z))
	b.color = STAR
	for k2: int in range(3):
		b.add_box(Vector3(0.09, 0.09, 0.015), Vector3(0.34 + 0.15 * float(k2), 0.12 - 0.05 * float(k2 % 2), face_z))
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 신호등
## 신호등(조종 훈련장 · 부두): 두 단 받침 + 기둥(가운데 고리) + 등 머리(tile_top). 모양 0 = 꺼짐: 머리에 낮은 덮개가 닫혀 있다(흐린 색) ·
## 모양 1 = 켜짐: 덮개가 열려 빛 구(accent)가 목 위로 솟고 머리에 빛 띠(accent)가 둘린다(키가 커진다 — 색만이 아니라 모양으로도). 예산 = hub_rock
static func signal_light(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var on: bool = shape == 1
	b.color = p.tile_side
	b.add_cylinder(0.22, 0.2, 0.1, 6, Vector3.ZERO, true, true)
	b.color = p.tile_side.lightened(0.16)
	b.add_cylinder(0.12, 0.06, 0.12, 6, Vector3(0.0, 0.1, 0.0), false, false)
	b.color = p.tile_side
	b.add_cylinder(0.06, 0.05, SIGNAL_HEAD_Y - 0.22, 6, Vector3(0.0, 0.22, 0.0), false, false)
	b.color = STAR.darkened(0.08)
	b.add_cylinder(0.075, 0.075, 0.06, 6, Vector3(0.0, 0.66, 0.0), false, true)
	b.color = p.tile_top
	b.add_cylinder(0.14, 0.14, 0.16, 6, Vector3(0.0, SIGNAL_HEAD_Y, 0.0), true, true)
	var head_top: float = SIGNAL_HEAD_Y + 0.16
	if on:
		b.color = p.accent
		b.add_cylinder(0.16, 0.16, 0.05, 6, Vector3(0.0, SIGNAL_HEAD_Y + 0.055, 0.0), false, false)
		b.color = p.tile_side
		b.add_cylinder(0.05, 0.05, 0.08, 5, Vector3(0.0, head_top, 0.0), false, false)
		b.color = p.accent
		b.add_sphere(Vector3(0.15, 0.15, 0.15), 6, 3, Vector3(0.0, head_top + 0.2, 0.0))
	else:
		b.color = p.tile_side.lightened(0.22)
		b.add_dome(Vector3(0.15, 0.1, 0.15), 6, 2, Vector3(0.0, head_top, 0.0), true)
	return b


# ================================================================================================ 작은 행성
## 작은 행성(공중 장식 — 마커 높이): 원점 = 구 가운데(돌리면 제자리에서 돈다). 줄무늬 구(행성 분홍 — 띠마다 톤이 다르다) + 큰 반점. 모양 0 = 민 구 ·
## 1 = 비스듬한 납작한 고리 두 겹(별빛 · 분홍, 위아래 두 면) · 2 = 작은 달 하나(달빛 tile_top — 옆 위). size = 반지름(m, 기본 PLANET_DEFAULT_RADIUS). 충돌 없음
static func planet_orb(p: LowPolyPalette, shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var r: float = size if size > 0.0 else PLANET_DEFAULT_RADIUS
	var b := LowPolyMeshBuilder.new()
	var n: int = 14
	var rows: int = 9
	var bands: Array[Color] = [PLANET, PLANET, PLANET.lightened(0.28), PLANET, PLANET.darkened(0.12), PLANET, PLANET.lightened(0.42), PLANET, PLANET]
	for k: int in range(rows):
		var f0: float = PI * float(k) / float(rows)
		var f1: float = PI * float(k + 1) / float(rows)
		b.color = bands[k]
		for i: int in range(n):
			var a0: float = TAU * float(i) / float(n)
			var a1: float = TAU * float(i + 1) / float(n)
			var q0 := Vector3(sin(f0) * cos(a0), cos(f0), sin(f0) * sin(a0)) * r
			var q1 := Vector3(sin(f0) * cos(a1), cos(f0), sin(f0) * sin(a1)) * r
			var q2 := Vector3(sin(f1) * cos(a1), cos(f1), sin(f1) * sin(a1)) * r
			var q3 := Vector3(sin(f1) * cos(a0), cos(f1), sin(f1) * sin(a0)) * r
			b.add_quad_facing([q0, q1, q2, q3], q0 + q2)
	b.color = PLANET.lightened(0.5)
	for s: Vector2 in [Vector2(0.72, 0.8), Vector2(0.80, 3.6)]:                    # 반점
		LowPolyCosmetics.spot_on_dome(b, Vector3.ONE * r, Vector3.ZERO, s.x, s.y, r * 0.17)
	if shape == 1:
		b.transform = Transform3D(Basis(Vector3.BACK, deg_to_rad(-12.0)) * Basis(Vector3.RIGHT, deg_to_rad(20.0)), Vector3.ZERO)
		for ring: Array in [[1.36, 1.62, STAR], [1.68, 1.80, PLANET.lightened(0.35)]]:
			for i2: int in range(24):
				var u0: float = TAU * float(i2) / 24.0
				var u1: float = TAU * float(i2 + 1) / 24.0
				var c0 := Vector3(cos(u0), 0.0, sin(u0)) * r
				var c1 := Vector3(cos(u1), 0.0, sin(u1)) * r
				b.color = ring[2] if i2 % 2 == 0 else (ring[2] as Color).darkened(0.07)
				var q: Array = [c0 * float(ring[0]), c1 * float(ring[0]), c1 * float(ring[1]), c0 * float(ring[1])]
				b.add_quad_facing(q, Vector3.UP)
				b.add_quad_facing(q, Vector3.DOWN)
		b.transform = Transform3D.IDENTITY
	elif shape == 2:
		b.color = p.tile_top
		b.add_sphere(Vector3(r * 0.3, r * 0.3, r * 0.3), 8, 5, Vector3(r * 1.45, r * 0.55, -r * 0.3))
	return b


# ================================================================================================ 안테나
## 안테나 접시(관측대 옆): 둥근 받침(빛 띠) + 기둥 + 이음 구 + 앞(−Z) 위로 40° 기운 접시(안쪽 흰빛 두 톤 줄무늬 · 바깥 tile_top — 양면, 테) + 받침살 셋 + 끝 빛 구(accent) + 옆 상자
static func antenna(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.tile_side
	b.add_cylinder(0.36, 0.3, 0.15, 8, Vector3.ZERO, true, true, PI / 8.0)
	b.color = p.tile_side.lightened(0.18)
	b.add_cylinder(0.17, 0.08, 0.14, 6, Vector3(0.0, 0.15, 0.0), false, false)
	b.color = p.tile_top
	b.add_cylinder(0.07, 0.06, 1.21, 6, Vector3(0.0, 0.29, 0.0), false, false)
	b.color = PLANET
	b.add_cylinder(0.085, 0.085, 0.07, 6, Vector3(0.0, 0.62, 0.0), true, true)
	b.add_cylinder(0.08, 0.08, 0.07, 6, Vector3(0.0, 1.18, 0.0), true, true)
	b.color = p.tile_side.lightened(0.05)
	b.add_box(Vector3(0.2, 0.3, 0.14), Vector3(0.0, 0.88, 0.12), 0.02)
	b.color = p.tile_side.darkened(0.1)
	b.add_sphere(Vector3(0.11, 0.11, 0.11), 6, 3, Vector3(0.0, 1.52, 0.0))
	var dish := Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(50.0)), Vector3(0.0, 1.58, 0.0))
	b.transform = dish
	var radial: int = 10
	var lip := PackedVector3Array()
	var mid := PackedVector3Array()
	for i: int in range(radial):
		var a: float = TAU * float(i) / float(radial)
		lip.append(Vector3(cos(a) * 0.72, 0.28, sin(a) * 0.72))
		mid.append(Vector3(cos(a) * 0.4, 0.08, sin(a) * 0.4))
	var bottom := Vector3.ZERO
	for i2: int in range(radial):
		var j: int = (i2 + 1) % radial
		var q: Array = [mid[i2], mid[j], lip[j], lip[i2]]
		var outward: Vector3 = (mid[i2] + lip[j]) * 0.5
		var down := Vector3(outward.x, -0.6, outward.z)
		b.color = p.tile_top.darkened(0.05) if i2 % 2 == 0 else p.tile_top.darkened(0.14)
		b.add_quad_facing(q, down)
		b.add_triangle_facing(bottom, mid[i2], mid[j], Vector3(outward.x * 0.2, -1.0, outward.z * 0.2))
		b.color = LowPolyPalette.WHITE_SOFT.lerp(p.tile_top, 0.3) if i2 % 2 == 0 else p.tile_top.darkened(0.03)
		b.add_quad_facing(q, Vector3(-outward.x, 1.0, -outward.z))
		b.color = p.accent.lerp(LowPolyPalette.WHITE_SOFT, 0.55)
		b.add_triangle_facing(bottom, mid[i2], mid[j], Vector3.UP)
		b.color = PLANET                                                          # 접시 테
		var up := Vector3(0.0, 0.004, 0.0)
		b.add_quad_facing([lip[i2] + up, lip[j] + up, lip[j] * Vector3(0.93, 1.0, 0.93) + up, lip[i2] * Vector3(0.93, 1.0, 0.93) + up], Vector3.UP)
	b.color = p.tile_side.darkened(0.2)
	var focus := Vector3(0.0, 0.75, 0.0)
	for k: int in range(3):
		var a2: float = TAU * float(k) / 3.0 + 0.5
		LowPolyCosmetics.rod(b, Vector3(cos(a2) * 0.7, 0.28, sin(a2) * 0.7), focus, 0.03)
	b.color = p.accent
	b.add_sphere(Vector3(0.08, 0.08, 0.08), 6, 3, focus)
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 훈련 고리
## 훈련 고리(조종 훈련장 — 노바, 사이로 지나감, 충돌 = 삼각형 그대로): 세운 원 고리(x-y 평면 — 통로 방향 = Z, 마디마다 달빛 · 분홍 · 달빛) + 앞(−Z) 신호 점 8(accent) +
## 뒤 신호 점 + 바닥 받침. 고리 바깥 아래 끝 = 땅(y = 0), 안쪽 아래 끝 = 2 × 굵기 ≤ 계단 높이(보코가 넘어 걷는다). size = 반지름(고리 가운데 선, m)
static func training_ring(p: LowPolyPalette, _shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var r: float = size if size > 0.0 else RING_DEFAULT_RADIUS
	var m: float = ring_tube(r)
	var cy: float = r + m
	var b := LowPolyMeshBuilder.new()
	b.color = p.tile_side.darkened(0.1)
	b.add_box(Vector3(maxf(0.5 * r, 0.6), 0.12, 2.0 * m + 0.16), Vector3(0.0, 0.06, 0.0))
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, cy, 0.0))
	b.color = p.tile_top
	b.add_torus(r, m, 16, 4, Vector3.ZERO)
	# 마디 색: 토러스 삼각형 순서(마디마다 4면 × 2) — 네 마디마다 하나를 분홍으로
	var first: int = b.vertex_count() - 16 * 4 * 2 * 3
	for t: int in range(first, b.vertex_count()):
		var seg: int = (t - first) / 24
		if seg % 4 == 1:
			b._colors[t] = PLANET
		elif seg % 4 == 3:
			b._colors[t] = p.tile_top.darkened(0.08)
	b.transform = Transform3D.IDENTITY
	for k: int in range(8):
		var a: float = TAU * float(k) / 8.0 + TAU / 16.0
		var at := Vector2(cos(a) * r, cy + sin(a) * r)
		b.color = p.tile_side
		b.transform = Transform3D(Basis(Vector3.BACK, a), Vector3(at.x, at.y, -m + 0.03))
		LowPolyKit.plaque(b, LowPolyKit.circle(m * 0.72, 8), 0.035)
		b.transform = Transform3D.IDENTITY
		b.color = p.accent
		b.add_box(Vector3(m * 0.9, m * 0.9, 0.04), Vector3(at.x, at.y, -m - 0.015))
	return b


## 훈련 고리 굵기(관 반지름 m) — 안쪽 아래 끝(2 × 굵기)이 계단 높이(0.3 m)를 넘지 않게 0.15에서 자른다
static func ring_tube(radius: float) -> float:
	var r: float = radius if radius > 0.0 else RING_DEFAULT_RADIUS
	return clampf(0.05 * r + 0.07, 0.1, 0.15)


static func _deck_ring(r: float, n: int, y: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i: int in range(n):
		var a: float = TAU * float(i) / float(n)
		out.append(Vector3(cos(a) * r, y, sin(a) * r))
	return out


## 갑판 널(배 몸 안쪽 10각을 z 방향 다섯 줄로 자른다 — 한 줄 건너 다른 톤)
static func _deck_planks(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var rim := PackedVector2Array()
	for i: int in range(10):
		var a: float = TAU * float(i) / 10.0
		rim.append(Vector2(cos(a) * SHIP_HULL.x * 0.97, sin(a) * SHIP_HULL.z * 0.97))
	for k: int in range(5):
		var x0: float = SHIP_HULL.x * (-1.0 + 0.4 * float(k))
		var x1: float = x0 + SHIP_HULL.x * 0.4
		var strip := PackedVector2Array([Vector2(x0, -3.0), Vector2(x1, -3.0), Vector2(x1, 3.0), Vector2(x0, 3.0)])
		b.color = p.tile_top.lightened(0.05) if k % 2 == 0 else p.tile_top.darkened(0.08)
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(rim, strip):
			var face := PackedVector3Array()
			for q: Vector2 in piece:
				face.append(Vector3(q.x, SHIP_DECK_Y, q.y))
			b.add_fan_facing(face, Vector3.UP)


static func _rng(salt: int, shape: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = salt * 7919 + shape * 104729
	return rng
