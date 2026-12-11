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
## 착륙 데크(착륙 — 광장 바닥처럼 걷는 면, 충돌 = 삼각형 그대로): 16각 낮은 판(윗면 DECK_TOP) = 가운데 판 + 고리 두 줄의 부채꼴 패널(달빛 두 톤 —
## 패널 격자) + 비스듬한 옆면(tile_side) + 착륙 표시(가운데 네 꼭지 별빛 · 고리 위 신호 점 8 — accent) + 가장자리 신호 점 8. size = 반지름(m)
static func deck_panel(p: LowPolyPalette, _shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var radius: float = size if size > 0.0 else DECK_DEFAULT_RADIUS
	var b := LowPolyMeshBuilder.new()
	var n: int = DECK_SIDES
	var y: float = DECK_TOP
	var rings: Array[float] = [0.3, 0.65, 1.0]
	var pts: Array[PackedVector3Array] = []
	for rr: float in rings:
		var row := PackedVector3Array()
		for i: int in range(n):
			var a: float = TAU * float(i) / float(n)
			row.append(Vector3(cos(a) * radius * rr, y, sin(a) * radius * rr))
		pts.append(row)
	b.color = p.tile_top.lightened(0.06)
	b.add_fan_facing(pts[0], Vector3.UP)
	for k: int in range(2):
		for i: int in range(n):
			var j: int = (i + 1) % n
			b.color = p.tile_top if (i + k) % 2 == 0 else p.tile_top.darkened(0.07)
			b.add_quad_facing([pts[k][i], pts[k][j], pts[k + 1][j], pts[k + 1][i]], Vector3.UP)
	b.color = p.tile_side
	for i: int in range(n):
		var j: int = (i + 1) % n
		var lo_i: Vector3 = Vector3(pts[2][i].x, 0.0, pts[2][i].z) * ((radius + 0.12) / radius)
		var lo_j: Vector3 = Vector3(pts[2][j].x, 0.0, pts[2][j].z) * ((radius + 0.12) / radius)
		var out: Vector3 = (pts[2][i] + pts[2][j]) * 0.5
		b.add_quad_facing([pts[2][i], pts[2][j], lo_j, lo_i], Vector3(out.x, radius * 0.5, out.z))
	# 착륙 표시(윗면 바로 위 — 걷는 면을 막지 않는 얇은 판)
	var mark_y: float = y + 0.006
	b.color = STAR
	var arm: float = minf(radius * 0.22, 1.2)
	var waist: float = arm * 0.28
	var star := PackedVector3Array()
	for i2: int in range(8):
		var a2: float = PI * 0.25 * float(i2)
		var rr2: float = arm if i2 % 2 == 0 else waist
		star.append(Vector3(cos(a2) * rr2, mark_y, sin(a2) * rr2))
	for i3: int in range(8):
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
## + 갑판(tile_top) + 뱃전 난간 + 둥근 창 + 받침 나무 둘(땅) + 돛대(꼭대기 별) + 활대 + 뒤 키. 앞 = −Z = 뱃머리(앞 돛 · 뱃머리 막대).
## 모양 0 = 고장: 배가 옆으로 기울고 돛대가 비스듬하며 돛은 활대에 말려 묶였고 앞 돛은 구겨진 꾸러미 · 모양 1 = 고친: 반듯하고 큰 돛이 부풀어
## 펼쳐졌으며(별 무늬 — accent) 앞 돛이 뱃머리까지 펴졌다(색만이 아니라 모양으로도 — §9.3 5)
static func starship(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var fixed: bool = shape == 1
	var b := LowPolyMeshBuilder.new()
	# 받침 나무(땅에 놓인 그대로 — 기울지 않는다)
	b.color = p.tile_side.darkened(0.25)
	for sz: float in [-1.0, 1.0]:
		b.add_box(Vector3(1.1, 0.5, 0.42), Vector3(0.0, 0.25, sz * 1.15))
	var keel_y: float = SHIP_DECK_Y - SHIP_HULL.y
	var hull_xf := Transform3D.IDENTITY
	if not fixed:
		hull_xf = Transform3D(Basis(Vector3.BACK, deg_to_rad(-SHIP_BROKEN_ROLL_DEG)) * Basis(Vector3.RIGHT, deg_to_rad(3.0)),
				Vector3(0.0, keel_y, 0.0)) * Transform3D(Basis.IDENTITY, Vector3(0.0, -keel_y, 0.0))
	b.transform = hull_xf
	_bowl(b, SHIP_HULL, SHIP_DECK_Y, 10, 4, [p.tile_top.darkened(0.04), PLANET, p.tile_side, p.tile_side.darkened(0.12)])
	# 갑판 + 뱃전 난간(바깥·안 두 면)
	var deck := PackedVector3Array()
	var rail_top := PackedVector3Array()
	for i: int in range(10):
		var a: float = TAU * float(i) / 10.0
		deck.append(Vector3(cos(a) * SHIP_HULL.x * 0.97, SHIP_DECK_Y, sin(a) * SHIP_HULL.z * 0.97))
		rail_top.append(Vector3(cos(a) * SHIP_HULL.x, SHIP_DECK_Y + 0.14, sin(a) * SHIP_HULL.z))
	b.color = p.tile_top.lightened(0.05)
	b.add_fan_facing(deck, Vector3.UP)
	b.color = p.tile_top.darkened(0.1)
	for i2: int in range(10):
		var j: int = (i2 + 1) % 10
		var base_i := Vector3(rail_top[i2].x, SHIP_DECK_Y, rail_top[i2].z)
		var base_j := Vector3(rail_top[j].x, SHIP_DECK_Y, rail_top[j].z)
		var out: Vector3 = (base_i + base_j) * 0.5 - Vector3(0.0, SHIP_DECK_Y, 0.0)
		b.add_quad_facing([base_i, base_j, rail_top[j], rail_top[i2]], out)
		b.add_quad_facing([base_i, base_j, rail_top[j], rail_top[i2]], -out)
	# 둥근 창(양옆 셋씩 — 고친 배는 불빛 accent, 고장 난 배는 흐림)
	b.color = p.accent if fixed else p.tile_side.lightened(0.25)
	for sx: float in [-1.0, 1.0]:
		for z: float in [-1.1, 0.0, 1.1]:
			var px: float = SHIP_HULL.x * sqrt(maxf(0.0, 1.0 - (z * z) / (SHIP_HULL.z * SHIP_HULL.z))) * 0.93
			var yy: float = SHIP_DECK_Y - 0.36
			var saved: Transform3D = b.transform
			b.transform = saved * Transform3D(Basis(Vector3.FORWARD, sx * PI * 0.5), Vector3(sx * (px + 0.01), yy, z))
			b.add_disc(0.13, 6, Vector3.ZERO, true)
			b.transform = saved
	# 뒤 키(+Z)
	b.color = p.tile_side.darkened(0.2)
	b.add_box(Vector3(0.08, 0.7, 0.5), Vector3(0.0, SHIP_DECK_Y - 0.2, SHIP_HULL.z + 0.12))
	# 돛대(고장 = 비스듬히) + 꼭대기 별 + 활대
	var mast_base := Vector3(0.0, SHIP_DECK_Y, SHIP_MAST_Z)
	var mast_xf := Transform3D(Basis.IDENTITY, mast_base)
	if not fixed:
		mast_xf = Transform3D(Basis(Vector3.BACK, deg_to_rad(-SHIP_BROKEN_MAST_DEG)), mast_base)
	b.transform = hull_xf * mast_xf
	b.color = p.tile_side.darkened(0.3)
	b.add_cylinder(0.09, 0.07, SHIP_MAST_H, 6, Vector3.ZERO, false, true)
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
	# 앞 돛(고친 = 돛대 → 뱃머리로 펼친 삼각 돛, 고장 = 뱃머리에 구겨진 꾸러미) + 뱃머리 막대
	b.transform = hull_xf
	var bow := Vector3(0.0, SHIP_DECK_Y + 0.12, -SHIP_HULL.z)
	b.color = p.tile_side.darkened(0.2)
	LowPolyCosmetics.rod(b, bow, bow + Vector3(0.0, 0.18, -0.6), 0.07)
	b.color = LowPolyPalette.WHITE_SOFT.lerp(STAR, 0.4)
	if fixed:
		var head := Vector3(0.0, SHIP_DECK_Y + 2.7, SHIP_MAST_Z - 0.08)
		var foot := Vector3(0.0, SHIP_DECK_Y + 0.45, SHIP_MAST_Z - 0.12)
		var tip: Vector3 = bow + Vector3(0.0, 0.2, -0.5)
		b.add_triangle_facing(head, foot, tip, Vector3.LEFT)
		b.add_triangle_facing(head, foot, tip, Vector3.RIGHT)
	else:
		b.add_sphere(Vector3(0.28, 0.2, 0.3), 5, 3, bow + Vector3(0.0, 0.18, 0.45))
	b.transform = Transform3D.IDENTITY
	return b


## 큰 돛(고친 배): 돛대 앞 가장자리 ~ 활대 사이, +X로 부푼 곡면(3 × 2 칸, 양면) + 가운데 별 무늬(accent, 양쪽). 현재 변환(배 · 돛대) 기준
static func _main_sail(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var rows: int = 3
	var cols: int = 2
	var grid: Array[PackedVector3Array] = []
	for u: int in range(rows + 1):
		var fu: float = float(u) / float(rows)
		var row := PackedVector3Array()
		for v: int in range(cols + 1):
			var fv: float = float(v) / float(cols)
			var reach: float = 1.65 * (1.0 - fu * 0.8)
			row.append(Vector3(0.42 * sin(PI * fv) * (1.0 - fu * 0.6), 0.7 + fu * 2.45, 0.1 + fv * reach))
		grid.append(row)
	b.color = LowPolyPalette.WHITE_SOFT.lerp(STAR, 0.4)
	for u2: int in range(rows):
		for v2: int in range(cols):
			var q: Array = [grid[u2][v2], grid[u2][v2 + 1], grid[u2 + 1][v2 + 1], grid[u2 + 1][v2]]
			b.add_quad_facing(q, Vector3.RIGHT)
			b.add_quad_facing(q, Vector3.LEFT)
	b.color = p.accent
	var c: Vector3 = (grid[1][1] + grid[2][1]) * 0.5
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
## 망원경(별자리 관측대): 둥근 받침(tile_side) + 기둥(tile_top) + 갈래 받침대 + 경통(행성 분홍, 앞 −Z · 위로 35° — 하늘을 본다) + 앞 렌즈(accent) +
## 뒤 접안경 + 위 작은 보조 망원경 + 놋쇠 대신 별빛 띠
static func telescope(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.tile_side
	b.add_cylinder(0.48, 0.42, 0.16, 8, Vector3.ZERO, true, true, PI / 8.0)
	b.color = p.tile_top
	b.add_cylinder(0.11, 0.09, 0.95, 6, Vector3(0.0, 0.16, 0.0), false, false)
	b.color = p.tile_side.darkened(0.12)
	b.add_box(Vector3(0.5, 0.08, 0.16), Vector3(0.0, 1.13, 0.0))
	for sx: float in [-1.0, 1.0]:
		b.add_box(Vector3(0.06, 0.3, 0.14), Vector3(sx * 0.255, 1.3, 0.0))
	var pivot := Vector3(0.0, 1.36, 0.0)
	var tube := Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(90.0 - 35.0)), pivot)
	# 원기둥 축(+Y)을 앞 −Z 위로: X축으로 −55° → +Y가 (0, cos55, −sin55)
	b.transform = tube
	b.color = PLANET
	b.add_cylinder(0.19, 0.23, 1.5, 8, Vector3(0.0, -0.55, 0.0), true, false, PI / 8.0)
	b.color = STAR
	for y: float in [-0.25, 0.55]:
		b.add_cylinder(0.215, 0.215, 0.07, 8, Vector3(0.0, y, 0.0), false, false, PI / 8.0)
	b.color = p.accent
	b.add_disc(0.2, 8, Vector3(0.0, 0.95, 0.0), true)
	b.color = p.tile_side.darkened(0.3)
	b.add_cylinder(0.26, 0.26, 0.06, 8, Vector3(0.0, 0.92, 0.0), false, false, PI / 8.0)
	b.color = p.tile_side
	b.add_cylinder(0.06, 0.05, 0.22, 6, Vector3(0.0, -0.77, 0.0), true, false)
	b.color = PLANET.lightened(0.2)
	b.add_cylinder(0.05, 0.05, 0.5, 6, Vector3(0.0, 0.05, 0.27), true, true)       # 지역 +Z = 경통 위쪽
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
	var tops: Array[Vector3] = [Vector3(-0.6, 1.85, 0.02), Vector3(0.6, 1.85, 0.02), Vector3(0.0, 1.8, 0.1)]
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
## 신호등(조종 훈련장 · 부두): 둥근 받침 + 기둥 + 등 머리(tile_top). 모양 0 = 꺼짐: 머리에 낮은 덮개가 닫혀 있다(흐린 색) ·
## 모양 1 = 켜짐: 덮개가 열려 빛 구(accent)가 목 위로 솟고 머리에 빛 띠(accent)가 둘린다(키가 커진다 — 색만이 아니라 모양으로도). 예산 = hub_rock
static func signal_light(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var on: bool = shape == 1
	b.color = p.tile_side
	b.add_cylinder(0.22, 0.2, 0.1, 6, Vector3.ZERO, true, true)
	b.add_cylinder(0.06, 0.05, SIGNAL_HEAD_Y - 0.1, 6, Vector3(0.0, 0.1, 0.0), false, false)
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
## 작은 행성(공중 장식 — 마커 높이): 원점 = 구 가운데(돌리면 제자리에서 돈다). 모양 0 = 민 구(행성 분홍) · 1 = 비스듬한 고리(별빛) ·
## 2 = 작은 달 하나(달빛 tile_top — 옆 위). size = 반지름(m, 기본 PLANET_DEFAULT_RADIUS). 충돌 없음
static func planet_orb(p: LowPolyPalette, shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var r: float = size if size > 0.0 else PLANET_DEFAULT_RADIUS
	var b := LowPolyMeshBuilder.new()
	b.color = PLANET
	b.add_sphere(Vector3(r, r, r), 10, 6, Vector3.ZERO)
	if shape == 1:
		b.color = STAR
		b.transform = Transform3D(Basis(Vector3.BACK, deg_to_rad(-12.0)) * Basis(Vector3.RIGHT, deg_to_rad(20.0)), Vector3.ZERO)
		b.add_torus(r * 1.65, r * 0.07, 16, 3, Vector3.ZERO)
		b.transform = Transform3D.IDENTITY
	elif shape == 2:
		b.color = p.tile_top
		b.add_sphere(Vector3(r * 0.3, r * 0.3, r * 0.3), 6, 4, Vector3(r * 1.45, r * 0.55, -r * 0.3))
	return b


# ================================================================================================ 안테나
## 안테나 접시(관측대 옆): 둥근 받침 + 기둥 + 이음 구 + 앞(−Z) 위로 40° 기운 접시(안쪽 흰빛 · 바깥 tile_top — 양면) + 받침살 셋 + 끝 빛 구(accent)
static func antenna(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.tile_side
	b.add_cylinder(0.36, 0.3, 0.15, 8, Vector3.ZERO, true, true, PI / 8.0)
	b.color = p.tile_top
	b.add_cylinder(0.07, 0.06, 1.35, 6, Vector3(0.0, 0.15, 0.0), false, false)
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
		b.color = p.tile_top.darkened(0.05)
		b.add_quad_facing(q, down)
		b.add_triangle_facing(bottom, mid[i2], mid[j], Vector3(outward.x * 0.2, -1.0, outward.z * 0.2))
		b.color = LowPolyPalette.WHITE_SOFT.lerp(p.tile_top, 0.3)
		b.add_quad_facing(q, Vector3(-outward.x, 1.0, -outward.z))
		b.add_triangle_facing(bottom, mid[i2], mid[j], Vector3.UP)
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
## 훈련 고리(조종 훈련장 — 노바, 사이로 지나감, 충돌 = 삼각형 그대로): 세운 원 고리(x-y 평면 — 통로 방향 = Z) + 앞(−Z) 신호 점 8(accent) +
## 바닥 받침. 고리 바깥 아래 끝 = 땅(y = 0), 안쪽 아래 끝 = 2 × 굵기 ≤ 계단 높이(보코가 넘어 걷는다). size = 반지름(고리 가운데 선, m)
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
	b.transform = Transform3D.IDENTITY
	b.color = p.accent
	for k: int in range(8):
		var a: float = TAU * float(k) / 8.0 + TAU / 16.0
		b.add_box(Vector3(m * 0.9, m * 0.9, 0.04), Vector3(cos(a) * r, cy + sin(a) * r, -m - 0.015))
	return b


## 훈련 고리 굵기(관 반지름 m) — 안쪽 아래 끝(2 × 굵기)이 계단 높이(0.3 m)를 넘지 않게 0.15에서 자른다
static func ring_tube(radius: float) -> float:
	var r: float = radius if radius > 0.0 else RING_DEFAULT_RADIUS
	return clampf(0.05 * r + 0.07, 0.1, 0.15)
