class_name LowPolyLandmarks
extends RefCounted
## 허브 명소 생성기(P4-W — GAME_DESIGN §4.1.1 허브 구성 · §4.1.6 허브 변화): 지도탑 · 탑에 거는 지도 · 모험 게시판 · 바람길 정거장 · 바람 리본 ·
## 보코 동상(금색) · 긴 다리(통째 / 끊긴 양 끝 / 고친 가운데) · 분수 · 징검돌 · 연못 · 깃대 · 펄럭이는 깃발 · 착륙 광장 바닥 · 땅 덮개 무더기.
## 모두 정점 색 + 면 법선(플랫 셰이딩) — 재질 하나 공유(LowPolyPalette.vertex_material, MM-6). 색은 월드 팔레트에서 계산하므로 다른 월드도 같은
## 생성기를 쓸 수 있다(보코 동상 금색·물·블록 색처럼 뜻이 있는 색만 고정).
## 원점 = 바닥 가운데(y = 0 — 땅에 닿는 면), 앞 = −Z(Godot 정면 — 허브 마커 회전으로 돌린다). 결정적(같은 variant·size = 같은 메시).
## 독자 디자인(REQ-BRAND-016·017 · GAME_DESIGN §9.1 "가져오지 않는 것"): 육각 나무 탑 + 둥근 지붕, 떠 있는 팔각 타일 발판 + 반원 아치,
##   앞으로 휘어 하늘로 가는 띠 리본 — 무드보드·알려진 작품의 구도·형태를 따르지 않는다(아트 리뷰 A-8은 사람 확인 대기).
## 크기 인수 size(허브 props `variant` "모양/크기" — HubProps): 0 = 기본값. 크기를 받는 생성기와 뜻은 ProceduralAssetLibrary.SIZED.
## 삼각형: 검사 상한 = tests/performance/budgets.json(PB-T01 — 명소는 hub_building 행), 디자인 목표 = 시험 test_hub_landmarks의 표.

const WATER: Color = Color("#4FA8E8")          # = LowPolyPuzzle.WATER_COLOR(퍼즐 물 칸과 같은 물빛)
const GOLD: Color = Color("#F2B630")           # 보코 동상(GAME_DESIGN §4.1.6 "작은 금색 보코")
const PAPER: Color = Color("#FFF1DA")
const GLASS: Color = Color("#8FD3FF")          # 창 유리
const NOTE_COLORS: Array[Color] = [Color("#FFF1DA"), Color("#FFC93C"), Color("#FF9BB0"), Color("#8FD3FF")]
const BRAND_TEAL: Color = Color("#2BB3A3")     # = 보코 주머니·깃발(GAME_DESIGN §9.2) — 허브 깃발 위 띠

# --- 지도탑 치수(m) ---
const TOWER_BASE_H: float = 0.5
const TOWER_BODY_H: float = 3.6
const TOWER_DECK_Y: float = TOWER_BASE_H + TOWER_BODY_H      # 4.1 — 전망 발판 아랫면
## 탑에 거는 지도(tower_map)를 붙일 자리 — 앞(−Z) 난간 밖, 지도 윗막대 높이. 허브 배치 제안이 이 값으로 마커 자리를 정한다
const MAP_ANCHOR: Vector3 = Vector3(0.0, 4.72, -1.24)
# --- 바람길 정거장 ---
const GATE_PLATFORM_TOP: float = 0.25          # 발판 윗면(계단 자동 오름 0.3 m 아래 — 걸어 올라간다)
const GATE_HALF_SPAN: float = 1.7              # 기둥 가운데 x
const GATE_PILLAR_H: float = 3.0
# --- 바람 리본 ---
const RIBBON_DEFAULT_HEIGHT: float = 14.0
const RIBBON_SEGMENTS: int = 32
const RIBBON_CUTS: Array[float] = [-1.0, -0.42, 0.42, 1.0]      # 가로 자르는 자리(양 끝 = 투명)
const RIBBON_FOOT: Vector2 = Vector2(0.9, 3.0)                   # 이 높이(m) 사이에서 옅음 → 또렷(문 안에 선 보코를 가리지 않게)
const BAND_NEAR: Vector2 = Vector2(6.5, 12.0)                    # 빛 띠: 카메라에서 이 거리(m) 사이에서 사라짐 → 또렷
# --- 긴 다리 ---
const BRIDGE_DEFAULT_LENGTH: float = 8.0
const BRIDGE_WIDTH: float = 1.6
const BRIDGE_BREAK: float = 0.2                # |z| < 길이 × 이 값 = 가운데(끊긴 곳) — variant 1 = 양 끝, 2 = 가운데, 0 = 통째
# --- 깃대 ---
const FLAG_TOP: Vector3 = Vector3(0.0, 2.85, 0.0)   # 펄럭이는 깃발(flag_cloth)을 붙일 자리
# --- 연못 ---
const POND_DEFAULT_RADIUS: float = 2.5
# --- 광장 · 땅 덮개 ---
const PLAZA_DEFAULT_RADIUS: float = 4.0
const PLAZA_TOP: float = 0.03
const GROUND_COVER_DEFAULT_RADIUS: float = 4.0
const GROUND_COVER_AREA: float = 1.6           # m² 당 풀 1포기
const GROUND_COVER_MAX: int = 140              # 풀 상한(꽃 = 1/3) — 삼각형 ≤ 140·8 + 46·16 = 1,856
# --- 동상 ---
const STATUE_SCALE: float = 1.35
const STATUE_PEDESTAL_TOP: float = 1.05


# ================================================================================================ 지도탑
## 지도탑(루미 — 튜토리얼 시작 자리): 돌쌓기 받침 + 육각 몸통(아래 돌 · 위 회벽 · 모서리 각목) + 아치 널문·처마 + 창 6(덧문 · 꽃 상자) + 버팀목이 받친 전망 발판·난간 +
## 작은 방 + 기와 지붕 + 꼭대기 바람개비. (D-193) 바깥 크기 · 발판 높이 · 지도 자리는 처음 모양 그대로 — 새 부품은 모두 그 볼록 껍질 안
static func map_tower(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1501, variant)
	var vane: float = rng.randf_range(-0.6, 0.6)
	var b := LowPolyMeshBuilder.new()
	var stone: Array[Color] = _stones(p)
	var beam: Color = p.trunk()
	var sky: Color = GLASS
	LowPolyKit.masonry(b, 8, PI / 8.0, 1.4, 1.3, 0.0, TOWER_BASE_H, 2, 2, stone, p.rock_dark(), rng)
	b.color = p.rock().lightened(0.22)
	b.add_fan_facing(_ring(1.3, 8, TOWER_BASE_H, PI / 8.0), Vector3.UP)
	# 몸통: 아래 1.1 m = 돌쌓기, 그 위 = 회벽 + 모서리 각목
	var shrink: float = (1.05 - 0.85) / TOWER_BODY_H
	var split: float = TOWER_BASE_H + 1.1
	LowPolyKit.masonry(b, 6, 0.0, 1.05, 1.05 - shrink * 1.1, TOWER_BASE_H, split, 4, 2, stone, p.rock_dark(), rng)
	b.color = p.wall()
	b.add_cylinder(1.05 - shrink * 1.1, 0.85, TOWER_BODY_H - 1.1, 6, Vector3(0.0, split, 0.0), false, false)
	b.color = beam
	for k: int in range(6):
		var dir := Vector3(cos(TAU * float(k) / 6.0), 0.0, sin(TAU * float(k) / 6.0))
		LowPolyCosmetics.rod(b, dir * 0.985 + Vector3(0.0, split, 0.0), dir * 0.85 + Vector3(0.0, TOWER_DECK_Y, 0.0), 0.1)
	b.color = p.rock().lightened(0.26)
	b.add_cylinder(1.05, 1.03, 0.1, 6, Vector3(0.0, split - 0.05, 0.0), true, true)
	b.color = p.wood()
	b.add_cylinder(0.98, 0.965, 0.13, 6, Vector3(0.0, 2.72, 0.0), true, true)
	# 문(앞 −Z): 돌 테 + 널문 + 작은 처마
	var lean: float = atan(shrink * cos(PI / 6.0))
	b.transform = LowPolyKit.on_wall(0.0, 1.05 * cos(PI / 6.0), TOWER_BASE_H, lean)
	b.color = p.rock().lightened(0.28)
	LowPolyKit.trim(b, LowPolyKit.arch(0.62, 0.66, 5), LowPolyKit.arch(0.88, 0.66, 5), 0.09, false)
	LowPolyKit.plank_door(b, 0.62, 0.66, p.trunk().lightened(0.12), GOLD, 4, 0.035, rng)
	b.transform = LowPolyKit.on_wall(0.0, 0.88, split + 0.16)
	_porch(b, p, 0.98, 0.26, 0.28, rng)
	# 창: 앞 위(덧문 · 꽃 상자) + 옆면마다 높이를 달리(나선 계단처럼)
	b.transform = LowPolyKit.on_wall(0.0, 0.79, 3.32, lean)
	LowPolyKit.window(b, 0.32, 0.4, p.wood(), sky)
	_shutters(b, 0.32, 0.4, BRAND_TEAL)
	_flower_box(b, p, 0.46, -0.31, 0.13)
	var side: Array[Vector2] = [Vector2(60.0, 2.2), Vector2(120.0, 3.25), Vector2(180.0, 2.2), Vector2(-120.0, 3.25), Vector2(-60.0, 2.25)]
	for s: Vector2 in side:
		var at: float = (1.05 - shrink * (s.y - TOWER_BASE_H)) * cos(PI / 6.0)
		b.transform = LowPolyKit.on_wall(deg_to_rad(s.x), at, s.y, lean)
		if s.y > 3.0:
			LowPolyKit.round_window(b, 0.17, 8, p.wood(), sky)
		else:
			LowPolyKit.window(b, 0.3, 0.38, p.wood(), sky)
	b.transform = Transform3D.IDENTITY
	_ivy(b, p, 6, 0.0, 1.05, 0.95, TOWER_BASE_H, 2.0, [1, 2, 5], 10, rng)
	# 전망 발판: 두 겹 판 + 버팀목 6 + 난간(모서리 · 가운데 기둥, 가로대 둘)
	b.color = beam
	b.add_cylinder(1.12, 1.2, 0.12, 6, Vector3(0.0, TOWER_DECK_Y - 0.12, 0.0), true, false)
	b.color = p.wood().darkened(0.08)
	b.add_cylinder(1.3, 1.35, 0.15, 6, Vector3(0.0, TOWER_DECK_Y, 0.0), true, true)
	var rail_y: float = TOWER_DECK_Y + 0.15
	var posts: Array[Vector3] = []
	for k: int in range(6):
		var a: float = TAU * float(k) / 6.0
		posts.append(Vector3(cos(a) * 1.25, rail_y, sin(a) * 1.25))
	b.color = beam
	for q: Vector3 in posts:
		b.add_box(Vector3(0.08, 0.55, 0.08), q + Vector3(0.0, 0.275, 0.0))
		var out := Vector3(q.x, 0.0, q.z).normalized()
		LowPolyCosmetics.rod(b, out * 0.86 + Vector3(0.0, TOWER_DECK_Y - 0.62, 0.0), out * 1.2 + Vector3(0.0, TOWER_DECK_Y - 0.05, 0.0), 0.075)
	for k: int in range(6):
		var a0: Vector3 = posts[k]
		var a1: Vector3 = posts[(k + 1) % 6]
		b.color = p.wood()
		LowPolyCosmetics.rod(b, a0 + Vector3(0.0, 0.47, 0.0), a1 + Vector3(0.0, 0.47, 0.0), 0.065)
		b.color = beam
		LowPolyCosmetics.rod(b, a0 + Vector3(0.0, 0.08, 0.0), a1 + Vector3(0.0, 0.44, 0.0), 0.035)
		LowPolyCosmetics.rod(b, a0 + Vector3(0.0, 0.44, 0.0), a1 + Vector3(0.0, 0.08, 0.0), 0.035)
	# 작은 방(모서리 각목 · 창 3) + 기와 지붕
	b.color = p.wall()
	b.add_cylinder(0.72, 0.68, 0.9, 6, Vector3(0.0, rail_y, 0.0), false, false)
	b.color = beam
	for k: int in range(6):
		var dir2 := Vector3(cos(TAU * float(k) / 6.0), 0.0, sin(TAU * float(k) / 6.0))
		LowPolyCosmetics.rod(b, dir2 * 0.71 + Vector3(0.0, rail_y, 0.0), dir2 * 0.68 + Vector3(0.0, rail_y + 0.9, 0.0), 0.07)
	for yaw: float in [0.0, 120.0, -120.0]:
		b.transform = LowPolyKit.on_wall(deg_to_rad(yaw), 0.61, rail_y + 0.52)
		LowPolyKit.window(b, 0.3, 0.32, p.wood(), sky, 0.04, true, false)
	b.transform = Transform3D.IDENTITY
	var eave: float = rail_y + 0.9
	_cone_roof(b, p, 6, 0.0, 1.1, eave, 1.15, 4, 2, rng)
	b.color = beam
	var tip: float = eave + 1.15
	b.add_cylinder(0.035, 0.03, 0.5, 4, Vector3(0.0, tip - 0.1, 0.0), false, true)
	b.color = GOLD
	b.add_sphere(Vector3(0.075, 0.075, 0.075), 6, 3, Vector3(0.0, tip + 0.04, 0.0))
	b.color = p.accent
	b.transform = Transform3D(Basis(Vector3.UP, vane), Vector3(0.0, tip + 0.28, 0.0))
	LowPolyCosmetics.slab(b, PackedVector2Array([Vector2(0.02, -0.11), Vector2(0.30, -0.02), Vector2(0.24, 0.03), Vector2(0.02, 0.11)]), 0.03)
	b.transform = Transform3D.IDENTITY
	return b


## 탑에 거는 지도(루미의 새 지도 — m02 완료 허브 변화): 위·아래 나무 막대 + 종이판 + 앞면 표시(섬 · 점선 길 · X 표). 원점 = 윗막대 가운데,
## 아래(−Y)로 늘어지고 앞 = −Z. 지도탑의 MAP_ANCHOR 자리에 붙인다
static func tower_map(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.trunk()
	b.add_box(Vector3(1.34, 0.07, 0.07), Vector3.ZERO)
	b.add_box(Vector3(1.34, 0.07, 0.07), Vector3(0.0, -0.95, 0.0))
	b.color = PAPER
	b.add_box(Vector3(1.2, 0.9, 0.025), Vector3(0.0, -0.475, 0.0))
	# 앞면 표시(종이 앞 0.0125 — 두께 0.01 상자, 뒷면은 종이 안)
	var front: float = -0.0125 - 0.004
	b.color = p.grass()
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(-0.22, -0.5, front - 0.002))
	b.add_disc(0.26, 7, Vector3.ZERO, true)
	b.transform = Transform3D.IDENTITY
	b.color = p.trunk()
	for k: int in range(4):
		b.add_box(Vector3(0.07, 0.025, 0.01), Vector3(0.08 + 0.1 * float(k), -0.42 + 0.05 * float(k % 2), front))
	b.color = Color("#FF6F61")
	for s: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(45.0 * s)), Vector3(0.42, -0.3, front - 0.002))
		b.add_box(Vector3(0.16, 0.035, 0.01))
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 모험 게시판
## 모험 게시판(열린 스테이지 바로 고르기 — GAME_DESIGN §4.1.1): 기둥 2(쇠띠 · 버팀목) + 널판 + 액자 테 + 기와 박공 지붕 + 앞면 쪽지 4장(색 쪽지 + 그림 도장 — 글자 없음) +
## 뒷면 별 나침반 + 처마 밑 등. 바깥 크기는 처음 모양 그대로
static func mission_board(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1601, variant)
	var b := LowPolyMeshBuilder.new()
	for x: float in [-0.85, 0.85]:
		b.color = p.trunk()
		b.add_box(Vector3(0.14, 2.0, 0.14), Vector3(x, 1.0, 0.0))
		b.color = GOLD.darkened(0.12)
		for y: float in [0.34, 1.96]:
			b.add_box(Vector3(0.155, 0.05, 0.155), Vector3(x, y, 0.0))
		b.color = p.trunk().lightened(0.10)
		LowPolyCosmetics.rod(b, Vector3(x * 0.99, 0.42, 0.0), Vector3(x * 0.62, 0.82, 0.0), 0.07)
	b.color = p.wood().darkened(0.20)
	b.add_box(Vector3(1.9, 1.1, 0.06), Vector3(0.0, 1.35, 0.0))
	for turn: float in [0.0, PI]:
		b.transform = Transform3D(Basis(Vector3.UP, turn), Vector3(0.0, 1.35, 0.0))
		for k: int in range(5):                                             # 가로 널 다섯(틈으로 짙은 바탕이 보인다)
			b.color = LowPolyKit.tone(p.wood().lightened(0.06), rng, 0.06)
			LowPolyKit.pane(b, -0.88, -0.5 + 0.2 * float(k) + 0.008, 0.88, -0.5 + 0.2 * float(k + 1) - 0.008, -0.036)
		b.color = p.trunk().lightened(0.06)
		LowPolyKit.trim(b, LowPolyKit.rect(-0.84, -0.46, 0.84, 0.46), LowPolyKit.rect(-0.95, -0.55, 0.95, 0.55), 0.065)
	# 지붕: 앞뒤 비탈 기와 + 옆 박공 + 밑면
	b.transform = Transform3D.IDENTITY
	for s: float in [-1.0, 1.0]:
		LowPolyKit.shingles(b, Vector3(-1.15, 2.0, s * 0.28), Vector3(1.15, 2.0, s * 0.28), Vector3(1.15, 2.3, 0.0), Vector3(-1.15, 2.3, 0.0), 3, 7, 0.022, Vector3(0.0, 1.0, s), _tiles(p), rng)
		b.color = p.wood()
		b.add_triangle_facing(Vector3(s * 1.13, 2.0, -0.27), Vector3(s * 1.13, 2.0, 0.27), Vector3(s * 1.13, 2.28, 0.0), Vector3(s, 0.0, 0.0))
	b.color = _tiles(p)[0].darkened(0.42)
	b.add_quad_facing([Vector3(-1.15, 2.0, -0.28), Vector3(1.15, 2.0, -0.28), Vector3(1.15, 2.0, 0.28), Vector3(-1.15, 2.0, 0.28)], Vector3.DOWN)
	# 쪽지(판 앞면): 종이 + 도장 그림 + 압정
	var spots: Array[Vector2] = [Vector2(-0.58, 1.47), Vector2(-0.16, 1.36), Vector2(0.28, 1.48), Vector2(0.62, 1.22)]
	for k2: int in range(spots.size()):
		b.transform = Transform3D(Basis(Vector3.FORWARD, rng.randf_range(-0.15, 0.15)), Vector3(spots[k2].x, spots[k2].y, -0.037))
		b.color = NOTE_COLORS[k2 % NOTE_COLORS.size()]
		LowPolyKit.board(b, -0.16, -0.2, 0.16, 0.18, 0.014)
		b.color = NOTE_COLORS[k2 % NOTE_COLORS.size()].darkened(0.30)
		_note_mark(b, k2)
		b.color = Color("#FF6F61")
		LowPolyKit.bolt(b, 0.0, 0.14, 0.032, 0.014)
	# 뒷면 별 나침반
	b.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 1.35, 0.0))
	b.color = _tiles(p)[0]
	LowPolyKit.plaque(b, LowPolyKit.circle(0.33, 12), 0.018, 0.036)
	b.color = PAPER
	LowPolyKit.plaque(b, LowPolyKit.circle(0.27, 12), 0.006, 0.054)
	for k3: int in range(4):
		var a: float = PI * 0.5 * float(k3)
		b.color = GOLD if k3 % 2 == 1 else BRAND_TEAL
		b.add_triangle_facing(Vector3(0.0, 0.0, -0.075), Vector3(cos(a), sin(a), 0.0) * 0.25 + Vector3(0.0, 0.0, -0.062), Vector3(cos(a + 0.78), sin(a + 0.78), 0.0) * 0.075 + Vector3(0.0, 0.0, -0.062), Vector3.FORWARD)
		b.color = b.color.darkened(0.22)
		b.add_triangle_facing(Vector3(0.0, 0.0, -0.075), Vector3(cos(a), sin(a), 0.0) * 0.25 + Vector3(0.0, 0.0, -0.062), Vector3(cos(a - 0.78), sin(a - 0.78), 0.0) * 0.075 + Vector3(0.0, 0.0, -0.062), Vector3.FORWARD)
	b.transform = Transform3D.IDENTITY
	# 처마 밑 등(오른쪽 끝)
	b.color = p.trunk()
	LowPolyCosmetics.rod(b, Vector3(1.04, 2.0, 0.0), Vector3(1.04, 1.9, 0.0), 0.025)
	b.add_cylinder(0.07, 0.02, 0.05, 6, Vector3(1.04, 1.86, 0.0), true, false)
	b.color = Color("#FFE9A8")
	b.add_cylinder(0.045, 0.055, 0.1, 6, Vector3(1.04, 1.76, 0.0), true, false)
	return b


# ================================================================================================ 바람길 정거장
## 바람길 정거장(다음 섬으로 — W2 해금 때 리본이 이어진다): 떠 있는 팔각 돌판 발판(윗면 0.25 m — 걸어 올라감) + 가운데 바람 무늬 + 쌓은 돌기둥 2(빛나는 문양) +
## 쐐기돌 아치 + 꼭대기 바람 소용돌이. 아치는 앞뒤(±Z)로 지나간다. 걷는 면 · 기둥 굵기 · 통로는 처음 모양 그대로(충돌 = 삼각형 그대로)
static func wind_gate(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1651, 0)
	var b := LowPolyMeshBuilder.new()
	var stone: Array[Color] = _stones(p)
	var glow: Color = p.accent.lerp(Color.WHITE, 0.35)
	var off: float = PI / 8.0
	LowPolyKit.masonry(b, 8, off, 2.35, 2.3, 0.0, GATE_PLATFORM_TOP, 1, 3, stone, p.rock_dark(), rng, 0.03, 0.015)
	var pave: Array[Color] = [p.path(), p.path().darkened(0.07), p.path().lerp(p.rock().lightened(0.3), 0.45)]
	if p.tile_style == &"space" or p.tile_style == &"metal":
		pave = [p.tile_top, p.tile_top.darkened(0.07), p.tile_top.lerp(p.sky_bottom, 0.16)]
	b.color = pave[0].darkened(0.34)
	b.add_fan_facing(_ring(2.3, 8, GATE_PLATFORM_TOP - 0.008, off), Vector3.UP)
	LowPolyKit.poly_tiles(b, 8, off, 1.62, 2.3, GATE_PLATFORM_TOP, 3, 0.03, pave, rng)
	LowPolyKit.poly_tiles(b, 8, off, 1.03, 1.6, GATE_PLATFORM_TOP, 2, 0.03, pave, rng)
	b.color = glow
	b.add_cylinder(1.0, 1.0, 0.012, 8, Vector3(0.0, GATE_PLATFORM_TOP, 0.0), false, true, off)
	b.color = p.accent
	for k: int in range(8):                                                     # 바람개비 무늬
		var a: float = TAU * float(k) / 8.0
		b.add_triangle_facing(Vector3(0.0, GATE_PLATFORM_TOP + 0.016, 0.0), Vector3(cos(a) * 0.82, GATE_PLATFORM_TOP + 0.016, sin(a) * 0.82),
				Vector3(cos(a + 0.42) * 0.46, GATE_PLATFORM_TOP + 0.016, sin(a + 0.42) * 0.46), Vector3.UP)
	b.color = p.rock_dark()
	b.add_cylinder(1.5, 2.3, 0.5, 8, Vector3(0.0, -0.5, 0.0), true, false, off)    # 발판 밑 바위(떠 있는 타일 느낌 — 섬 가장자리에 걸치면 보인다)
	var top: float = GATE_PLATFORM_TOP + GATE_PILLAR_H
	for s: float in [-1.0, 1.0]:
		var x: float = GATE_HALF_SPAN * s
		b.transform = Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 0.0))
		LowPolyKit.masonry(b, 6, 0.0, 0.28, 0.24, GATE_PLATFORM_TOP, top, 8, 1, stone, p.rock_dark(), rng, 0.035, 0.014)
		b.color = p.rock().lightened(0.12)
		b.add_box(Vector3(0.66, 0.16, 0.66), Vector3(0.0, GATE_PLATFORM_TOP + 0.08, 0.0), 0.03)
		b.add_box(Vector3(0.6, 0.22, 0.6), Vector3(0.0, top, 0.0), 0.04)
		b.color = p.accent
		b.add_cylinder(0.285, 0.285, 0.06, 6, Vector3(0.0, top - 0.2, 0.0), true, true)
		b.add_cylinder(0.31, 0.3, 0.05, 6, Vector3(0.0, GATE_PLATFORM_TOP + 0.16, 0.0), false, true)
		for turn: float in [0.0, PI]:
			for y: float in [1.15, 1.75, 2.35]:
				b.transform = Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 0.0)) * LowPolyKit.on_wall(turn, 0.24, y)
				b.color = glow if y != 1.75 else p.accent
				LowPolyKit.plaque(b, PackedVector2Array([Vector2(0.0, -0.13), Vector2(0.06, 0.0), Vector2(0.0, 0.13), Vector2(-0.06, 0.0)]), 0.012)
	b.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, top + 0.04, 0.0))
	var arch: Array[Color] = [p.accent, p.accent.lerp(LowPolyPalette.WHITE_SOFT, 0.42)]
	LowPolyKit.voussoirs(b, GATE_HALF_SPAN, 0.17, 0.17, 13, arch, p.accent.darkened(0.12))
	# 꼭대기 바람 소용돌이(감기며 가늘어진다) + 가운데 구슬
	b.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, top + GATE_HALF_SPAN + 0.42, 0.0))
	var prev := Vector3.ZERO
	for k2: int in range(15):
		var t: float = float(k2) / 14.0
		var a2: float = -PI * 0.5 + TAU * 1.35 * t
		var at := Vector3(cos(a2), sin(a2), 0.0) * lerpf(0.36, 0.13, t)
		if k2 > 0:
			b.color = p.accent.lerp(LowPolyPalette.WHITE_SOFT, 0.4 * t)
			LowPolyCosmetics.rod(b, prev, at, lerpf(0.13, 0.055, t))
		prev = at
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_sphere(Vector3(0.09, 0.09, 0.09), 6, 4)
	b.transform = Transform3D.IDENTITY
	return b


## 바람 리본(W2 해금 = s10 완료 허브 변화 `WindRoadRibbon`): 정거장 가운데에서 아치를 지나 뒤(+Z)로 휘며 하늘로 이어지는 **빛 띠**. size = 높이(m, 기본
## RIBBON_DEFAULT_HEIGHT). 앞뒤가 같은 빛깔(월드 강조색 ↔ 크림빛 물결)이고 가장자리 · 아래 끝 · 꼭대기로 갈수록 옅어진다 — 전에는 뒷면이 하늘색 단색이라
## 문 뒤에서 보면 그림에 구멍이 난 것 같았다(그래픽 점검 0.5.0). 재질 = make_band_material(그늘 없음 · 카메라 가까이에서는 스며들어 사라짐)
static func wind_ribbon(p: LowPolyPalette, _variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var height: float = size if size > 0.0 else RIBBON_DEFAULT_HEIGHT
	var b := LowPolyMeshBuilder.new()
	var glow: Color = p.accent.lerp(LowPolyPalette.WHITE_SOFT, 0.18)
	var pale: Color = p.accent.lerp(LowPolyPalette.WHITE_SOFT, 0.55)
	var rows: Array[PackedVector3Array] = []
	var shades: Array[Color] = []
	var normals: Array[Vector3] = []
	for i: int in range(RIBBON_SEGMENTS + 1):
		var t: float = float(i) / float(RIBBON_SEGMENTS)
		var c: Vector3 = _ribbon_center(t, height)
		var tangent: Vector3 = (_ribbon_center(minf(t + 0.01, 1.0), height) - _ribbon_center(maxf(t - 0.01, 0.0), height)).normalized()
		var side: Vector3 = (Vector3.RIGHT - tangent * Vector3.RIGHT.dot(tangent)).normalized()
		side = side.rotated(tangent, 0.6 * sin(3.0 * PI * t))
		var rise: float = smoothstep(RIBBON_FOOT.x, RIBBON_FOOT.y, c.y)              # 보코 키 위에서부터 또렷해진다
		var w: float = lerpf(0.22, 0.56, rise) * (1.0 - 0.50 * t)
		var row := PackedVector3Array()
		for u: float in RIBBON_CUTS:
			row.append(c + side * w * u)
		rows.append(row)
		normals.append(tangent.cross(side))
		shades.append(Color(glow.lerp(pale, 0.5 + 0.5 * sin(TAU * t * 5.0)), 0.92 * rise * (1.0 - smoothstep(0.74, 1.0, t))))
	for i: int in range(RIBBON_SEGMENTS):
		for k: int in range(RIBBON_CUTS.size() - 1):
			var near: float = 1.0 if absf(RIBBON_CUTS[k]) < 1.0 else 0.0                # 가장자리 줄은 투명
			var far: float = 1.0 if absf(RIBBON_CUTS[k + 1]) < 1.0 else 0.0
			b.add_quad_shaded([rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]],
					[Color(shades[i], shades[i].a * near), Color(shades[i], shades[i].a * far),
					Color(shades[i + 1], shades[i + 1].a * far), Color(shades[i + 1], shades[i + 1].a * near)], normals[i])
	return b


## 빛 띠 재질: 정점 색 · 알파 그대로(그늘 없음 — 안개 속 등불처럼 어느 쪽에서 보아도 밝다) · 양면 · 깊이를 쓰지 않음. **카메라에서 BAND_NEAR.x m 안은
## 보이지 않고 BAND_NEAR.y m부터 또렷** — 카메라는 보코에게서 늘 10 m 안(CameraTuning.ZOOM_MAX)이고 띠의 아래 끝도 옅어서, 문 둘레 어디에 서도 띠가 보코를
## 2할 넘게 덮지 않는다(시험 test_the_wind_ribbon_never_hides_boko). 엔진 기본 재질만(새 셰이더 없음)
static func make_band_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance = BAND_NEAR.x
	m.distance_fade_max_distance = BAND_NEAR.y
	m.render_priority = 1                     # 땅의 접지 그림자(섬 전체 메시 하나)보다 나중에 — 띠 위에 얼룩지지 않게
	return m


## 리본 가운데 선(t 0 → 1): 정거장 발판 위 0.4 m에서 시작해 위로 height, 뒤(+Z)로 t²·0.9·height, 옆으로 살랑(1.25번)
static func _ribbon_center(t: float, height: float) -> Vector3:
	return Vector3(1.2 * t * sin(TAU * 1.25 * t), GATE_PLATFORM_TOP + 0.15 + height * t, 0.9 * height * t * t)


# ================================================================================================ 보코 동상
## 보코 동상(m05 완료 — 지도탑 옆, "작은 금색 보코"): 돌 받침(팔각 계단 · 돌쌓기 몸 · 갓돌 · 금 별 명판) + 보코 부품(BokoParts — 같은 실루엣)을 STATUE_SCALE배로 모아
## 금색으로 물들임(밝기는 원래 부품 색을 따라 얼굴판 = 밝은 금, 눈 = 어두운 금). 캐릭터 부품이 매끈해도 조각상은 면이 보이게(append_flat). 앞 = −Z
static func boko_statue(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1681, 0)
	var b := LowPolyMeshBuilder.new()
	var off: float = PI / 8.0
	b.color = p.rock().lightened(0.10)
	b.add_cylinder(0.78, 0.74, 0.16, 8, Vector3.ZERO, false, true, off)
	LowPolyKit.masonry(b, 8, off, 0.62, 0.57, 0.16, 0.94, 2, 1, _stones(p), p.rock_dark(), rng, 0.025, 0.014)
	b.color = p.rock().lightened(0.26)
	b.add_cylinder(0.68, 0.66, 0.11, 8, Vector3(0.0, 0.94, 0.0), true, true, off)
	b.transform = LowPolyKit.on_wall(0.0, 0.565, 0.58)
	b.color = GOLD.darkened(0.12)
	LowPolyKit.plaque(b, LowPolyKit.rect(-0.2, -0.13, 0.2, 0.13), 0.02)          # 앞 명판(글자 없음 — 별)
	b.color = GOLD.lightened(0.25)
	var star := PackedVector2Array()
	for k: int in range(10):
		var a: float = PI * 0.5 + TAU * float(k) / 10.0
		star.append(Vector2(cos(a), sin(a)) * (0.1 if k % 2 == 0 else 0.045))
	for k2: int in range(10):
		b.add_triangle_facing(Vector3(0.0, 0.0, -0.034), Vector3(star[k2].x, star[k2].y, -0.022), Vector3(star[(k2 + 1) % 10].x, star[(k2 + 1) % 10].y, -0.022), Vector3.FORWARD)
	b.transform = Transform3D.IDENTITY
	var boko := _boko_figure()
	boko.tint(GOLD)
	LowPolyKit.append_flat(b, boko, Transform3D(Basis().scaled(Vector3.ONE * STATUE_SCALE), Vector3(0.0, STATUE_PEDESTAL_TOP, 0.0)))
	return b


## 보코 한 덩어리(발바닥 y = 0, 앞 −Z) — ProceduralBokoRig와 같은 부품·자리(동상용 고정 자세)
static func _boko_figure() -> LowPolyMeshBuilder:
	var fig := LowPolyMeshBuilder.new()
	var body_at := Vector3(0.0, BokoParts.BODY_BOTTOM_Y, 0.0)
	fig.append_transformed(BokoParts.body(), Transform3D(Basis(), body_at))
	fig.append_transformed(BokoParts.face(), Transform3D(Basis(), body_at))
	for x: float in [-0.09, 0.09]:
		fig.append_transformed(BokoParts.eye(), Transform3D(Basis(), body_at + Vector3(x, 0.335, BokoParts.plate_front_z(x, 0.335) - 0.004)))
	fig.append_transformed(BokoParts.mouth(&"big"), Transform3D(Basis(), body_at + Vector3(0.0, 0.235,
			BokoParts.plate_front_z(0.0, 0.235) + 0.002)))
	fig.append_transformed(BokoParts.pouch(), Transform3D(Basis(), body_at))
	fig.append_transformed(BokoParts.pouch_lid(), Transform3D(Basis(), body_at + BokoParts.LID_HINGE))
	var pole_xf := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(BokoParts.FLAG_TILT_DEG)), body_at + BokoParts.FLAG_PIVOT)
	fig.append_transformed(BokoParts.flag_pole(), pole_xf)
	fig.append_transformed(BokoParts.flag_cloth(), pole_xf * Transform3D(Basis(), Vector3(0.0, 0.22, 0.0)))
	# 왼팔(−X) 들어 앞을 가리킴 · 오른팔 살짝 벌림
	var arm_l := Basis(Vector3.FORWARD, deg_to_rad(150.0)) * Basis(Vector3.RIGHT, deg_to_rad(25.0))
	fig.append_transformed(BokoParts.arm(), Transform3D(arm_l, body_at + Vector3(-BokoParts.SHOULDER.x, BokoParts.SHOULDER.y, 0.0)))
	fig.append_transformed(BokoParts.arm(), Transform3D(Basis(Vector3.FORWARD, deg_to_rad(-20.0)),
			body_at + Vector3(BokoParts.SHOULDER.x, BokoParts.SHOULDER.y, 0.0)))
	for s: float in [-1.0, 1.0]:
		var hip := Vector3(BokoParts.LEG_X * s, BokoParts.HIP_Y, 0.0)
		fig.append_transformed(BokoParts.leg(), Transform3D(Basis(), hip))
		fig.append_transformed(BokoParts.shoe(), Transform3D(Basis(), hip))
	fig.append_transformed(LowPolyCosmetics.hat_explorer(), Transform3D(Basis(), body_at + BokoParts.HEAD_SOCKET))
	return fig


# ================================================================================================ 긴 다리
## 긴 다리(허브 — 작은 섬으로 건너가는 다리, 퍼즐 칸 다리 `bridge`와 다름): 판자(윗면 y = 0 — 걷는 면, 양 끝 못 자국) + 밑 들보 2 + 난간 기둥(뾰족 갓) · 위 가로대 · 처진 밧줄.
## 원점 = 다리 가운데 윗면, 길이 = 앞뒤(Z). size = 길이(m, 기본 BRIDGE_DEFAULT_LENGTH). 폭 BRIDGE_WIDTH.
## variant: 0 = 통째 · 1 = 끊긴 다리(양 끝만 — 가운데 |z| < 길이 × BRIDGE_BREAK가 비었다) · 2 = 고친 가운데(1이 비운 곳만 — 1과 함께 보이면 0과 같은 다리).
## 허브 변화(m03)는 데이터로 "끊긴 다리는 늘 보이고, 고친 가운데가 나중에 보인다" — state_props가 숨기기를 못 하므로 겹치지 않게 나눈다
static func bridge_span(p: LowPolyPalette, variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var length: float = size if size > 0.0 else BRIDGE_DEFAULT_LENGTH
	var rng := _rng(1701, 0)
	var b := LowPolyMeshBuilder.new()
	var mode: int = clampi(variant, 0, 2)
	var brk: float = length * BRIDGE_BREAK
	var half: float = length * 0.5
	# 판자: 간격 0.48(판자 0.42 + 틈 0.06), 가운데 정렬
	var pitch: float = 0.48
	var count: int = maxi(int(floor(length / pitch)), 1)
	var start: float = -float(count - 1) * pitch * 0.5
	for i: int in range(count):
		var z: float = start + pitch * float(i)
		var shade: float = rng.randf_range(0.0, 0.12)
		var jitter: float = rng.randf_range(-0.03, 0.03)
		if not _bridge_keep(mode, absf(z) < brk):
			continue
		b.color = p.wood().lightened(0.12).darkened(shade * 1.6)
		b.add_box(Vector3(BRIDGE_WIDTH - 0.1, 0.08, 0.42), Vector3(jitter, -0.04, z))
		b.color = p.trunk().darkened(0.15)
		for x0: float in [-0.67, 0.67]:                                     # 못 자국(윗면 3 mm 위)
			b.add_quad_facing([Vector3(x0 - 0.025, 0.003, z - 0.12), Vector3(x0 + 0.025, 0.003, z - 0.12), Vector3(x0 + 0.025, 0.003, z - 0.07), Vector3(x0 - 0.025, 0.003, z - 0.07)], Vector3.UP)
	# 들보·가로대: 가운데 경계(±brk)에서 나눈 조각
	var cuts: Array[float] = [-half, -brk, brk, half]
	for k: int in range(3):
		var z0: float = cuts[k]
		var z1: float = cuts[k + 1]
		if not _bridge_keep(mode, k == 1):
			continue
		b.color = p.trunk()
		for x: float in [-0.6, 0.6]:
			b.add_box(Vector3(0.12, 0.12, z1 - z0), Vector3(x, -0.14, (z0 + z1) * 0.5))
		b.color = p.wood().lightened(0.06)
		for x2: float in [-0.78, 0.78]:
			b.add_box(Vector3(0.06, 0.06, z1 - z0), Vector3(x2, 0.8, (z0 + z1) * 0.5))
	# 난간 기둥: 양 끝 + 끊긴 곳 경계 + 그 사이 약 2 m마다(경계 기둥은 끊긴 다리 쪽)
	var post_z: Array[float] = [-half + 0.1, half - 0.1, -brk, brk]
	var inner_n: int = maxi(int(round((2.0 * brk) / 2.0)), 1)
	for j: int in range(1, inner_n):
		post_z.append(-brk + 2.0 * brk * float(j) / float(inner_n))
	var outer_n: int = maxi(int(round((half - brk) / 2.0)), 1)
	for j2: int in range(1, outer_n):
		var d: float = brk + (half - brk) * float(j2) / float(outer_n)
		post_z.append(d)
		post_z.append(-d)
	for z2: float in post_z:
		if not _bridge_keep(mode, absf(z2) < brk - 0.001):
			continue
		for x3: float in [-0.78, 0.78]:
			b.color = p.trunk()
			b.add_box(Vector3(0.1, 0.94, 0.1), Vector3(x3, 0.35, z2))
			b.color = GOLD.darkened(0.10)
			b.add_cylinder(0.078, 0.0, 0.06, 4, Vector3(x3, 0.82, z2), false, false, PI * 0.25)
	# 처진 밧줄: 이웃한 기둥 사이마다(가운데 토막이면 가운데 쪽 메시에)
	post_z.sort()
	b.color = Color("#E8CFA0")
	for i2: int in range(post_z.size() - 1):
		var za: float = post_z[i2]
		var zb: float = post_z[i2 + 1]
		var mid: float = (za + zb) * 0.5
		if zb - za < 0.2 or not _bridge_keep(mode, absf(mid) < brk):
			continue
		for x4: float in [-0.78, 0.78]:
			LowPolyCosmetics.rod(b, Vector3(x4, 0.5, za), Vector3(x4, 0.36, mid), 0.035)
			LowPolyCosmetics.rod(b, Vector3(x4, 0.36, mid), Vector3(x4, 0.5, zb), 0.035)
	return b


static func _bridge_keep(mode: int, middle: bool) -> bool:
	if mode == 0:
		return true
	return middle if mode == 2 else not middle


# ================================================================================================ 분수 · 징검돌 · 연못
## 분수(착륙 광장): 팔각 돌쌓기 테두리(높이 0.5 — 점프로 올라감) + 두 색 물(깊은 가운데 · 밝은 가장자리 · 물결 고리) + 가운데 기둥 · 접시 받침 + 위 그릇 + 꼭지.
## 물줄기는 충돌이 없어야 해서 따로다(LowPolyDecor fountain_water — HubDecor가 얹는다). 테두리 · 물 높이 · 기둥 굵기는 처음 그대로
static func fountain(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1751, 0)
	var b := LowPolyMeshBuilder.new()
	var outer: float = 1.35
	var inner: float = 1.08
	var rim: float = 0.5
	var n: int = 8
	var off: float = PI / 8.0
	var stone: Array[Color] = _stones(p)
	LowPolyKit.masonry(b, n, off, outer, outer * 0.97, 0.0, rim - 0.12, 2, 2, stone, p.rock_dark(), rng, 0.03, 0.015)
	b.color = p.rock().lightened(0.26)
	b.add_cylinder(outer * 0.976, outer * 0.97, 0.12, n, Vector3(0.0, rim - 0.12, 0.0), false, false, off)
	var cap: Array[Color] = [p.rock().lightened(0.30), p.rock().lightened(0.20)]
	b.color = p.rock_dark()
	LowPolyKit.poly_tiles(b, n, off, inner, outer * 0.97, rim, 2, 0.0, [p.rock().darkened(0.05)], rng)
	LowPolyKit.poly_tiles(b, n, off, inner + 0.012, outer * 0.97 - 0.012, rim + 0.003, 2, 0.025, cap, rng)
	var top: PackedVector3Array = _ring(inner, n, rim, off)
	var low: PackedVector3Array = _ring(inner, n, 0.3, off)
	b.color = p.rock_dark()
	for i: int in range(n):
		var j: int = (i + 1) % n
		b.add_quad_facing([top[i], top[j], low[j], low[i]], Vector3(-top[i].x - top[j].x, 0.0, -top[i].z - top[j].z))
	var foam: Color = WATER.lerp(LowPolyPalette.WHITE_SOFT, 0.55)
	LowPolyKit.poly_tiles(b, n, off, 0.86, inner, 0.38, 1, 0.0, [WATER.lightened(0.24), WATER.lightened(0.30)], rng)
	LowPolyKit.poly_tiles(b, n, off, 0.5, 0.86, 0.38, 1, 0.0, [WATER, WATER.lightened(0.06)], rng)
	LowPolyKit.poly_tiles(b, n, off, 0.1, 0.5, 0.38, 1, 0.0, [WATER.darkened(0.10)], rng)
	LowPolyKit.ring_tiles(b, 0.62, 0.66, 0.384, 10, 0.2, 0.09, [foam], rng)
	b.color = p.rock().lightened(0.14)
	b.add_cylinder(0.18, 0.15, 0.65, 6, Vector3(0.0, 0.38, 0.0), false, false)
	b.color = p.rock().lightened(0.28)
	b.add_cylinder(0.185, 0.185, 0.05, 6, Vector3(0.0, 0.66, 0.0), true, true)
	b.color = p.rock().lightened(0.16)
	b.add_cylinder(0.15, 0.46, 0.13, 8, Vector3(0.0, 1.0, 0.0), true, false, off)
	b.color = p.rock().lightened(0.30)
	b.add_cylinder(0.49, 0.5, 0.07, 8, Vector3(0.0, 1.13, 0.0), true, true, off)
	b.color = WATER.lightened(0.22)
	b.add_fan_facing(_ring(0.42, 8, 1.206, off), Vector3.UP)
	b.color = foam
	b.add_fan_facing(_ring(0.17, 6, 1.212, 0.0), Vector3.UP)
	b.color = p.accent
	b.add_cylinder(0.055, 0.04, 0.16, 6, Vector3(0.0, 1.18, 0.0), false, false)
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_sphere(Vector3(0.08, 0.08, 0.08), 6, 4, Vector3(0.0, 1.34, 0.0))
	return b


## 징검돌 하나(납작한 둥근 돌, 윗면 약 0.2 m): variant마다 모양이 조금 다르다. (D-193) 윗면 가장자리에 이끼 · 물에 닿는 아래는 짙게
static func stepping_stone(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1801, variant)
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock().lightened(0.24)
	b.add_blob(Vector3(rng.randf_range(0.4, 0.5), 0.13, rng.randf_range(0.36, 0.46)), 6, 3, Vector3(0.0, 0.07, 0.0), 0.1, rng)
	b.grade_height(0, 0.0, 0.16, Color(0.56, 0.68, 0.86), Color.WHITE)
	return b


## 연못(얕은 물, 섬 윗면 위 3 cm): 모래톱 → 밝은 얕은 물 → 짙은 깊은 물 + 물가 조약돌 + 연잎 · 연꽃 + 부들. size = 반지름(m, 기본 POND_DEFAULT_RADIUS).
## 충돌 없이 쓰는 장식(걸어 지나감) — 물 위 것은 낮고, 가운데 가로줄(징검돌 자리)은 비운다
static func pond(p: LowPolyPalette, variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var radius: float = size if size > 0.0 else POND_DEFAULT_RADIUS
	var rng := _rng(1901, variant)
	var b := LowPolyMeshBuilder.new()
	var n: int = 18
	var wob: Array[float] = []
	for i: int in range(n):
		wob.append(rng.randf_range(0.93, 1.05) + 0.05 * sin(float(i) * 1.7))
	var sand: Color = p.path().lightened(0.10)
	var rows: Array = [[0.0, radius + 0.52, 0.0, sand.darkened(0.12)], [1.0, 0.30, 0.055, sand], [1.0, 0.0, 0.03, WATER.lerp(sand, 0.42)], [0.80, 0.0, 0.031, WATER.lightened(0.16)],
			[0.56, 0.0, 0.032, WATER], [0.30, 0.0, 0.033, WATER.darkened(0.12)]]
	var rings: Array[PackedVector3Array] = []
	for row: Array in rows:
		var ring := PackedVector3Array()
		for i: int in range(n):
			var a: float = TAU * float(i) / float(n)
			var scale_r: float = radius * wob[i] * float(row[0]) + float(row[1]) if float(row[0]) > 0.0 else radius * wob[i] + 0.52
			ring.append(Vector3(cos(a) * scale_r, float(row[2]), sin(a) * scale_r))
		rings.append(ring)
	for k: int in range(rings.size() - 1):
		for i: int in range(n):
			var j: int = (i + 1) % n
			b.color = LowPolyKit.tone(rows[k + 1][3] if k > 0 else rows[0][3], rng, 0.02)
			b.add_quad_facing([rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]], Vector3.UP)
	b.color = rows[5][3]
	b.add_fan_facing(rings[5], Vector3.UP)
	# 물가 조약돌(모둠으로 — 고리처럼 고르게 두르지 않는다)
	for k2: int in range(15):
		var a2: float = TAU * (float(k2) + rng.randf_range(-0.42, 0.42)) / 15.0
		if k2 % 5 == 3:
			continue
		var at := Vector3(cos(a2), 0.0, sin(a2)) * (radius + rng.randf_range(0.10, 0.34))
		var s: float = rng.randf_range(0.10, 0.24)
		b.color = LowPolyKit.tone(p.rock().lightened(0.14), rng, 0.08)
		b.add_blob(Vector3(s, s * 0.55, s * 0.85), 6, 2, at + Vector3(0.0, 0.05, 0.0), 0.12, rng)
	# 연잎(한 쪽이 트인 원판) + 연꽃
	for k3: int in range(6):
		var a3: float = [0.95, 1.5, 2.2, 4.1, 4.75, 5.4][k3] + rng.randf_range(-0.12, 0.12)
		var r3: float = radius * rng.randf_range(0.5, 0.78)
		var c := Vector3(cos(a3) * r3, 0.045 + 0.002 * float(k3), sin(a3) * r3)
		var pad: float = rng.randf_range(0.17, 0.27)
		b.color = p.foliage_light() if k3 % 2 == 0 else p.foliage()
		var turn: float = rng.randf() * TAU
		for i: int in range(7):
			var u0: float = turn + 0.32 + (TAU - 0.64) * float(i) / 7.0
			var u1: float = turn + 0.32 + (TAU - 0.64) * float(i + 1) / 7.0
			b.add_triangle_facing(c, c + Vector3(cos(u0), 0.0, sin(u0)) * pad, c + Vector3(cos(u1), 0.0, sin(u1)) * pad, Vector3.UP)
		if k3 % 3 == 1:
			b.color = Color("#FF9BB8")
			for i2: int in range(6):
				var u2: float = TAU * float(i2) / 6.0
				LowPolyKit.leaf(b, c + Vector3(0.0, 0.01, 0.0), c + Vector3(cos(u2) * 0.11, 0.085, sin(u2) * 0.11), Vector3(-sin(u2), 0.0, cos(u2)) * 0.032)
			b.color = Color("#FFD86B")
			b.add_cylinder(0.025, 0.018, 0.05, 5, c + Vector3(0.0, 0.01, 0.0), false, true)
	# 부들 두 포기
	for a4: float in [2.75, 5.85]:
		var root := Vector3(cos(a4), 0.0, sin(a4)) * (radius * 0.97)
		for k4: int in range(5):
			var lean := Vector3(rng.randf_range(-0.12, 0.12), 0.0, rng.randf_range(-0.12, 0.12))
			var foot: Vector3 = root + lean * 0.8
			var tall: float = rng.randf_range(0.34, 0.5)
			b.color = p.foliage() if k4 % 2 == 0 else p.foliage_light()
			LowPolyKit.leaf(b, foot, foot + lean + Vector3(0.0, tall, 0.0), Vector3(0.022, 0.0, 0.012))
			if k4 < 2:
				b.color = p.trunk()
				b.add_cylinder(0.02, 0.02, 0.1, 5, foot + lean * 0.95 + Vector3(0.0, tall * 0.9, 0.0), true, true)
	return b


# ================================================================================================ 깃대 · 깃발
## 깃대(착륙 광장 — 바람 깃발을 다는 대): 두 단 돌 받침 + 놋쇠 목 + 흰 대(줄 · 고리) + 꼭대기 공. 깃발은 따로(flag_cloth — FLAG_TOP 자리)
static func flag_pole(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock().lightened(0.10)
	b.add_cylinder(0.24, 0.225, 0.11, 6, Vector3.ZERO, false, true)
	b.color = p.rock().lightened(0.24)
	b.add_cylinder(0.205, 0.19, 0.11, 6, Vector3(0.0, 0.11, 0.0), false, true)
	b.color = GOLD
	b.add_cylinder(0.085, 0.06, 0.16, 6, Vector3(0.0, 0.22, 0.0), false, true)
	b.color = Color("#F1F4F8")
	b.add_cylinder(0.05, 0.04, 3.0, 6, Vector3(0.0, 0.22, 0.0), false, false)
	b.color = BRAND_TEAL
	for y: float in [0.9, 1.6]:
		b.add_cylinder(0.054, 0.053, 0.12, 6, Vector3(0.0, y, 0.0), true, true)
	b.color = p.accent
	b.add_sphere(Vector3(0.09, 0.09, 0.09), 7, 4, Vector3(0.0, 3.25, 0.0))
	return b


## 펄럭이는 바람 깃발(m01 완료 허브 변화 `FlagWaving`): 대에서 +X로 1.0 m · 높이 0.6 m, 물결(앞뒤 Z) 6칸, 위 청록 띠 + 아래 노란 띠 + 가운데 바람개비 무늬,
## 끝은 제비 꼬리, 양면. 원점 = 대에 붙는 윗모서리
static func flag_cloth(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var cols: int = 6
	var phase: float = 0.7 * float(variant % 4)
	var rows: Array[Array] = [[], [], []]
	for i: int in range(cols + 1):
		var x: float = float(i) / float(cols)
		var z: float = sin(x * PI * 1.8 + phase) * 0.13 * x
		var droop: float = -0.06 * x * x
		rows[0].append(Vector3(x, droop, z))
		rows[1].append(Vector3(x if i < cols else 0.86, -0.3 + droop * 1.2, z))
		rows[2].append(Vector3(x * 0.98, -0.6 + droop * 1.5, z))
	for i: int in range(cols):
		for r: int in range(2):
			var q: Array = [rows[r][i], rows[r][i + 1], rows[r + 1][i + 1], rows[r + 1][i]]
			b.color = [BRAND_TEAL, p.accent][r]
			if i % 2 == 1:
				b.color = b.color.lightened(0.08)
			b.add_quad_facing(q, Vector3.FORWARD)
			b.add_quad_facing(q, Vector3.BACK)
	b.color = PAPER
	for turn: float in [-1.0, 1.0]:
		var mid: Vector3 = (rows[1][2] as Vector3) + Vector3(0.0, 0.0, 0.02 * turn)
		for k: int in range(4):
			var a: float = PI * 0.5 * float(k)
			b.add_triangle_facing(mid, mid + Vector3(cos(a), sin(a), 0.0) * 0.16, mid + Vector3(cos(a + 0.8), sin(a + 0.8), 0.0) * 0.12, Vector3(0.0, 0.0, turn))
	return b


# ================================================================================================ 광장 · 땅 덮개
## 착륙 광장 바닥(PlayerSpawn 둘레): 납작한 돌판 고리(윗면 0.03 m — 걸어 지나감, z-싸움 없게 섬 윗면 위). 줄눈 바탕 위에 고리 네 줄의 돌 + 밝은 가운데 원 +
## 가운데 2×2 블록 무늬(코딩 블록 범주 색 — BoKo 표지). 공장(tile_style metal)은 볼트 박은 강철판 고리 + 주황 안전띠. size = 반지름(m, 기본 PLAZA_DEFAULT_RADIUS)
static func plaza(p: LowPolyPalette, variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var radius: float = size if size > 0.0 else PLAZA_DEFAULT_RADIUS
	var rng := _rng(2001, variant)
	var b := LowPolyMeshBuilder.new()
	var metal: bool = p.tile_style == &"metal"
	var y: float = PLAZA_TOP
	var n: int = 32
	var base: Color = p.path().darkened(0.22) if not metal else p.tile_side.darkened(0.12)
	b.color = base
	b.add_fan_facing(_ring(radius + 0.02, n, y - 0.010, 0.0), Vector3.UP)
	b.color = base.darkened(0.10)
	var rim: PackedVector3Array = _ring(radius + 0.02, n, y - 0.010, 0.0)
	var low: PackedVector3Array = _ring(radius + 0.12, n, 0.0, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		b.add_quad_facing([rim[i], rim[j], low[j], low[i]], Vector3(rim[i].x + rim[j].x, 1.0, rim[i].z + rim[j].z))
	var stone: Color = p.path().lightened(0.10)                                 # 광장은 길보다 한 단계 밝게 — 보코의 어떤 몸 색도 바닥에 묻히지 않게(GAME_DESIGN 7.6절 규칙 ②)
	var pave: Array[Color] = [stone, stone.darkened(0.06), stone.lightened(0.08), stone.lerp(p.rock().lightened(0.35), 0.22)]
	var edge: Array[Color] = [p.rock().lightened(0.22), p.rock().lightened(0.10)]
	var mid: Color = p.path().lightened(0.26)
	if metal:
		pave = [p.tile_top.lightened(0.05), p.tile_top.darkened(0.06), p.tile_top.lerp(p.tile_side, 0.22)]
		edge = [p.accent, p.tile_side.darkened(0.30)]
		mid = p.tile_top.lightened(0.16)
	var g: float = 0.045
	LowPolyKit.ring_tiles(b, radius * 0.925, radius, y, n, 0.0, 0.03 if not metal else 0.0, edge, rng)
	LowPolyKit.ring_tiles(b, radius * 0.70, radius * 0.925 - g, y, 24 if not metal else 16, 0.1, g, pave, rng, 0.05, 2)
	LowPolyKit.ring_tiles(b, radius * 0.48, radius * 0.70 - g, y, 18 if not metal else 16, 0.3, g, pave, rng, 0.05, 2)
	LowPolyKit.ring_tiles(b, radius * 0.27, radius * 0.48 - g, y, 12, 0.0, g, pave, rng, 0.05, 2)
	b.color = mid
	b.add_fan_facing(_ring(radius * 0.27 - g, 16, y, 0.0), Vector3.UP)
	if metal:                                                                   # 판마다 볼트
		b.color = p.tile_side
		for i: int in range(16):
			var a: float = 0.1 + TAU * (float(i) + 0.5) / 16.0
			b.add_cylinder(0.06, 0.045, 0.016, 5, Vector3(cos(a) * radius * 0.87, y, sin(a) * radius * 0.87), false, true)
	var cells: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
	if not metal:                                                                # 모랫빛 돌 위에서는 노란 칸을 보코 발 왼쪽 뒤에(파란 칸이 바로 곁이면 라벤더색 몸이 묻힌다)
		cells = [Vector2(1, -1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]
	var cell: float = minf(radius * 0.09, 0.45)
	b.color = mid.lightened(0.12)                                                # 흰 바탕 · 짙은 네 칸이면 출발 자리의 보코 몸 색(라벤더 · 바다)이 묻힌다 — GAME_DESIGN 7.6절 규칙 ②
	b.add_fan_facing(_ring(cell * 1.75, 12, y + 0.004, 0.0), Vector3.UP)
	for k: int in range(cells.size()):
		b.color = (BlockStyles.CATEGORY_FILL[ProceduralFx.BLOCK_CATEGORIES[k]] as Color).lerp(LowPolyPalette.WHITE_SOFT, 0.30)
		var c: Vector2 = cells[k] * (cell * 0.52)
		var h: float = cell * 0.40
		b.add_fan_facing(PackedVector3Array([Vector3(c.x - h, y + 0.008, c.y - h), Vector3(c.x + h, y + 0.008, c.y - h),
				Vector3(c.x + h, y + 0.008, c.y + h), Vector3(c.x - h, y + 0.008, c.y + h)]), Vector3.UP)
	return b


## 땅 덮개 한 무더기(풀 포기 + 꽃을 원 안에 흩뿌려 **메시 하나로** — 허브 마커를 수백 개 두지 않게, draw call 1): 결정적(variant = 배치 씨앗).
## 개수 = 넓이에 비례(풀 1포기 / GROUND_COVER_AREA m², 꽃 = 풀의 1/3, 상한 GROUND_COVER_MAX). size = 반지름(m, 기본 GROUND_COVER_DEFAULT_RADIUS).
## 충돌 없이 쓴다(걸어 지나가는 풀) — 구조물·길 위에 놓지 않는 것은 배치(마커 자리·반지름) 몫
static func ground_cover(p: LowPolyPalette, variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var radius: float = size if size > 0.0 else GROUND_COVER_DEFAULT_RADIUS
	var rng := _rng(2101, variant)
	var b := LowPolyMeshBuilder.new()
	var grass_n: int = clampi(int(PI * radius * radius / GROUND_COVER_AREA), 6, GROUND_COVER_MAX)
	var flower_n: int = maxi(int(grass_n / 3.0), 2)
	var look: LowPolyPalette = p
	if p.tile_style == &"metal":                       # 철판 섬의 풀은 이음매 사이로 돋은 초록 싹(회청색 가시가 아니라)
		look = LowPolyPalette.from_theme({"tile_top": Color("#8CC27A"), "tile_side": p.tile_side, "accent": p.accent})
	for i: int in range(grass_n + flower_n):
		var r: float = radius * sqrt(rng.randf())
		var a: float = rng.randf() * TAU
		var sc: float = rng.randf_range(0.85, 1.3)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * sc), Vector3(cos(a) * r, 0.0, sin(a) * r))
		var piece: LowPolyMeshBuilder = LowPolyProps.grass_tuft(look, i % 3) if i < grass_n else LowPolyProps.flower(look, i % 3)
		b.append_transformed(piece, xf)
	return b


# ------------------------------------------------------------------------------------------------
static func _ring(radius: float, n: int, y: float, offset: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i: int in range(n):
		var a: float = offset + TAU * float(i) / float(n)
		out.append(Vector3(cos(a) * radius, y, sin(a) * radius))
	return out


static func _rng(salt: int, variant: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = salt * 7919 + variant * 104729
	return rng


## 돌 색 셋(밝은 쪽부터) — 받침 · 계단 · 테두리가 함께 쓴다
static func _stones(p: LowPolyPalette) -> Array[Color]:
	return [p.rock().lightened(0.20), p.rock().lightened(0.08), p.rock().lerp(p.wall(), 0.32)]


## 기와 색 셋(지붕). 별항구는 남보라(accent가 청록이라 roof()가 잿빛이 된다)
static func _tiles(p: LowPolyPalette) -> Array[Color]:
	var c: Color = p.roof() if p.tile_style != &"space" else p.sky_bottom.lerp(p.sky_top, 0.25).lightened(0.10)
	return [c, c.lightened(0.10), c.darkened(0.07)]


## 각뿔 지붕(n각, 처마 반지름 r · 높이 y, 키 h): 면마다 기와 rows줄 + 어두운 밑면
static func _cone_roof(b: LowPolyMeshBuilder, p: LowPolyPalette, n: int, off: float, r: float, y: float, h: float, rows: int, cols: int, rng: RandomNumberGenerator) -> void:
	var ring: PackedVector3Array = _ring(r, n, y, off)
	var apex := Vector3(0.0, y + h, 0.0)
	for i: int in range(n):
		var a: Vector3 = ring[i]
		var c: Vector3 = ring[(i + 1) % n]
		LowPolyKit.shingles(b, a, c, apex, apex, rows, cols, 0.03, Vector3(a.x + c.x, r, a.z + c.z), _tiles(p), rng)
	b.color = p.trunk()
	b.add_fan_facing(ring, Vector3.DOWN)


## 문 위 작은 박공 처마(벽 지역 좌표): 폭 w, 키 h, 나온 깊이 d + 받침 까치발 2
static func _porch(b: LowPolyMeshBuilder, p: LowPolyPalette, w: float, h: float, d: float, rng: RandomNumberGenerator) -> void:
	var x: float = w * 0.5
	for s: float in [-1.0, 1.0]:
		LowPolyKit.shingles(b, Vector3(s * x, 0.0, -d), Vector3(s * x, 0.0, 0.0), Vector3(0.0, h, 0.0), Vector3(0.0, h, -d), 2, 2, 0.02, Vector3(s, 1.0, 0.0), _tiles(p), rng)
		b.color = p.roof().darkened(0.45)
		b.add_quad_facing([Vector3(s * x, 0.0, -d), Vector3(s * x, 0.0, 0.0), Vector3(0.0, h - 0.05, 0.0), Vector3(0.0, h - 0.05, -d)], Vector3(-s, -1.0, 0.0))
		b.color = p.trunk()
		LowPolyCosmetics.rod(b, Vector3(s * x * 0.82, -0.26, 0.0), Vector3(s * x * 0.82, 0.03, -d * 0.8), 0.05)
	b.color = p.wood()
	b.add_triangle_facing(Vector3(-x * 0.9, 0.0, -d * 0.9), Vector3(x * 0.9, 0.0, -d * 0.9), Vector3(0.0, h * 0.88, -d * 0.9), Vector3.FORWARD)
	b.color = _tiles(p)[1]                                                    # 앞에서 보이는 처마 널
	for s: float in [-1.0, 1.0]:
		b.add_quad_facing([Vector3(s * x, -0.035, -d), Vector3(s * x, 0.02, -d), Vector3(0.0, h + 0.02, -d), Vector3(0.0, h - 0.055, -d)], Vector3.FORWARD)


## 창 양옆 덧문(벽 지역 좌표 — 창 가운데가 원점)
static func _shutters(b: LowPolyMeshBuilder, w: float, h: float, col: Color) -> void:
	var t: float = minf(w, h) * 0.16
	for s: float in [-1.0, 1.0]:
		var x0: float = s * (w * 0.5 + t)
		var x1: float = s * (w * 0.5 + t + w * 0.42)
		b.color = col
		LowPolyKit.board(b, minf(x0, x1), -h * 0.5 - t * 0.5, maxf(x0, x1), h * 0.5 + t * 0.5, 0.035)
		b.color = col.darkened(0.16)
		for k: int in range(3):
			var y: float = lerpf(-h * 0.36, h * 0.36, float(k) / 2.0)
			LowPolyKit.pane(b, minf(x0, x1) + 0.02, y - h * 0.05, maxf(x0, x1) - 0.02, y + h * 0.05, -0.042)


## 창 밑 꽃 상자: 폭 w, 윗면 높이 y, 깊이 d — 나무 상자 + 잎 덩이 + 꽃
static func _flower_box(b: LowPolyMeshBuilder, p: LowPolyPalette, w: float, y: float, d: float) -> void:
	b.color = p.wood().darkened(0.10)
	LowPolyKit.board(b, -w * 0.5, y - 0.12, w * 0.5, y, d)
	var petals: Array[Color] = [Color("#FF7F9C"), Color("#FFF1DA"), Color("#FFC93C")]
	var n: int = maxi(int(w / 0.12), 3)
	for k: int in range(n):
		var x: float = lerpf(-w * 0.42, w * 0.42, float(k) / float(n - 1))
		b.color = p.foliage() if k % 2 == 0 else p.foliage_light()
		b.add_cylinder(0.055, 0.02, 0.07, 4, Vector3(x, y, -d * 0.55), false, true, 0.4 * float(k))
		b.color = petals[k % petals.size()]
		b.add_sphere(Vector3(0.032, 0.03, 0.032), 4, 2, Vector3(x, y + 0.085, -d * (0.45 + 0.2 * float(k % 2))))


## 담쟁이: n각 벽(r0 → r1, y0 → y1)의 고른 면(faces)에 마름모 잎을 아래로 갈수록 빽빽이
static func _ivy(b: LowPolyMeshBuilder, p: LowPolyPalette, n: int, off: float, r0: float, r1: float, y0: float, y1: float, faces: Array[int], leaves: int, rng: RandomNumberGenerator) -> void:
	for k: int in faces:
		var yaw: float = LowPolyKit.face_yaw(n, off, k)
		var drift: float = rng.randf_range(-0.3, 0.3)
		for i: int in range(leaves):
			var t: float = pow(rng.randf(), 1.4)
			var r: float = lerpf(r0, r1, t)
			var x: float = (drift + rng.randf_range(-0.45, 0.45) * (1.0 - t * 0.6)) * r * sin(PI / float(n)) * 1.3
			var s: float = rng.randf_range(0.07, 0.12)
			b.transform = LowPolyKit.on_wall(yaw, r * cos(PI / float(n)) + 0.012 + 0.004 * float(i % 3), lerpf(y0, y1, t)) * Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.7, 0.7)), Vector3(x, 0.0, 0.0))
			b.color = [p.foliage(), p.foliage_light(), p.foliage().darkened(0.12)][i % 3]
			LowPolyKit.plaque(b, PackedVector2Array([Vector2(0.0, -s), Vector2(s * 0.8, 0.0), Vector2(0.0, s), Vector2(-s * 0.8, 0.0)]), 0.0)
	b.transform = Transform3D.IDENTITY


## 쪽지 도장 그림(글자 없음): 줄 둘 + 별 · 화살 · 집 · 하트 꼴 가운데 하나
static func _note_mark(b: LowPolyMeshBuilder, k: int) -> void:
	LowPolyKit.pane(b, -0.11, -0.155, 0.11, -0.135, -0.017)
	LowPolyKit.pane(b, -0.11, -0.115, 0.05, -0.095, -0.017)
	var pts := PackedVector2Array()
	match k:
		0: pts = PackedVector2Array([Vector2(-0.08, 0.0), Vector2(0.0, -0.06), Vector2(0.08, 0.0), Vector2(0.0, 0.07)])
		1: pts = PackedVector2Array([Vector2(-0.07, -0.05), Vector2(0.09, 0.01), Vector2(-0.07, 0.07)])
		2: pts = PackedVector2Array([Vector2(-0.07, -0.06), Vector2(0.07, -0.06), Vector2(0.07, 0.02), Vector2(0.0, 0.08), Vector2(-0.07, 0.02)])
		_: pts = LowPolyKit.circle(0.065, 7, Vector2(0.0, 0.01))
	LowPolyKit.plaque(b, pts, 0.0, 0.018)
