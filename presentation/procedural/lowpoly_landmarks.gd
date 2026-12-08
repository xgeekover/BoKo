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
const RIBBON_SEGMENTS: int = 36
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
## 지도탑(루미 — 튜토리얼 시작 자리): 돌 받침 + 육각 나무 몸통(위로 좁아짐) + 문·창 + 전망 발판·난간 + 작은 방 + 둥근(육각) 지붕 + 꼭대기 바람개비
static func map_tower(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1501, variant)
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock()
	b.add_cylinder(1.4, 1.3, TOWER_BASE_H, 8, Vector3.ZERO, false, true, PI / 8.0)
	b.color = p.wall()
	b.add_cylinder(1.05, 0.85, TOWER_BODY_H, 6, Vector3(0.0, TOWER_BASE_H, 0.0), false, false)
	b.color = p.wood()
	b.add_cylinder(0.985, 0.955, 0.16, 6, Vector3(0.0, 2.2, 0.0), true, true)   # 허리 띠(몸통보다 살짝 밖)
	# 문(앞 −Z 면) · 창 2(앞 위, 옆)
	b.color = p.trunk()
	b.add_box(Vector3(0.62, 1.05, 0.12), Vector3(0.0, TOWER_BASE_H + 0.52, -0.87))
	b.color = Color("#8FD3FF")
	b.add_box(Vector3(0.36, 0.36, 0.08), Vector3(0.0, 3.05, -0.79))
	b.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(-60.0)), Vector3.ZERO)
	b.add_box(Vector3(0.32, 0.32, 0.08), Vector3(0.0, 2.75, -0.81))
	b.transform = Transform3D.IDENTITY
	# 전망 발판 + 난간(기둥 6 · 가로대 6)
	b.color = p.wood().darkened(0.08)
	b.add_cylinder(1.3, 1.35, 0.15, 6, Vector3(0.0, TOWER_DECK_Y, 0.0), true, true)
	var rail_y: float = TOWER_DECK_Y + 0.15
	var posts: Array[Vector3] = []
	for k: int in range(6):
		var a: float = TAU * float(k) / 6.0
		posts.append(Vector3(cos(a) * 1.25, rail_y, sin(a) * 1.25))
	b.color = p.trunk()
	for q: Vector3 in posts:
		b.add_box(Vector3(0.08, 0.55, 0.08), q + Vector3(0.0, 0.275, 0.0))
	b.color = p.wood()
	for k: int in range(6):
		var a0: Vector3 = posts[k]
		var a1: Vector3 = posts[(k + 1) % 6]
		var mid: Vector3 = (a0 + a1) * 0.5 + Vector3(0.0, 0.47, 0.0)
		var yaw: float = atan2(-(a1.z - a0.z), a1.x - a0.x)
		b.transform = Transform3D(Basis(Vector3.UP, yaw), mid)
		b.add_box(Vector3(a0.distance_to(a1), 0.07, 0.06))
	b.transform = Transform3D.IDENTITY
	# 작은 방 + 지붕 + 바람개비
	b.color = p.wall().darkened(0.04)
	b.add_cylinder(0.72, 0.68, 0.9, 6, Vector3(0.0, rail_y, 0.0), false, false)
	b.color = Color("#8FD3FF")
	b.add_box(Vector3(0.34, 0.3, 0.06), Vector3(0.0, rail_y + 0.5, -0.6))
	b.color = p.roof()
	b.add_cylinder(1.1, 0.0, 1.15, 6, Vector3(0.0, rail_y + 0.9, 0.0), true, false)
	b.color = p.trunk()
	var tip: float = rail_y + 0.9 + 1.15
	b.add_cylinder(0.035, 0.03, 0.5, 4, Vector3(0.0, tip - 0.1, 0.0), false, true)
	b.color = p.accent
	b.transform = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.6, 0.6)), Vector3(0.0, tip + 0.28, 0.0))
	b.add_prism(0.28, 0.22, 0.03, Vector3(0.16, 0.0, 0.0))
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
## 모험 게시판(열린 스테이지 바로 고르기 — GAME_DESIGN §4.1.1): 기둥 2 + 나무판 + 작은 박공 지붕 + 앞면 쪽지 4장(색 쪽지 — 글자 없음)
static func mission_board(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1601, variant)
	var b := LowPolyMeshBuilder.new()
	b.color = p.trunk()
	for x: float in [-0.85, 0.85]:
		b.add_box(Vector3(0.14, 2.0, 0.14), Vector3(x, 1.0, 0.0))
	b.color = p.wood().darkened(0.06)
	b.add_box(Vector3(1.9, 1.1, 0.08), Vector3(0.0, 1.35, 0.0), 0.02)
	b.color = p.roof()
	b.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.0, 2.15, 0.0))
	b.add_prism(0.56, 0.3, 2.3)
	b.transform = Transform3D.IDENTITY
	# 쪽지(판 앞면 −0.04 바로 앞)
	var spots: Array[Vector2] = [Vector2(-0.55, 1.5), Vector2(-0.12, 1.42), Vector2(0.32, 1.52), Vector2(0.62, 1.18)]
	for k: int in range(spots.size()):
		b.color = NOTE_COLORS[k % NOTE_COLORS.size()]
		var s: Vector2 = spots[k]
		b.transform = Transform3D(Basis(Vector3.FORWARD, rng.randf_range(-0.15, 0.15)), Vector3(s.x, s.y, -0.047))
		b.add_box(Vector3(0.3, 0.36, 0.012))
	b.transform = Transform3D.IDENTITY
	b.color = Color("#FF6F61")
	for k2: int in range(spots.size()):
		b.add_box(Vector3(0.05, 0.05, 0.02), Vector3(spots[k2].x, spots[k2].y + 0.14, -0.06))   # 압정
	return b


# ================================================================================================ 바람길 정거장
## 바람길 정거장(다음 섬으로 — W2 해금 때 리본이 이어진다): 떠 있는 팔각 타일 발판(윗면 0.25 m — 걸어 올라감) + 가운데 무늬 + 돌기둥 2 +
## 반원 아치 + 꼭대기 바람 소용돌이 장식. 아치는 앞뒤(±Z)로 지나간다
static func wind_gate(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.path()
	b.add_cylinder(2.35, 2.3, GATE_PLATFORM_TOP, 8, Vector3.ZERO, false, true, PI / 8.0)
	b.color = p.accent.lerp(Color.WHITE, 0.35)
	b.add_cylinder(1.0, 1.0, 0.012, 8, Vector3(0.0, GATE_PLATFORM_TOP, 0.0), false, true, PI / 8.0)
	b.color = p.rock_dark()
	b.add_cylinder(1.5, 2.3, 0.5, 8, Vector3(0.0, -0.5, 0.0), true, false, PI / 8.0)    # 발판 밑 바위(떠 있는 타일 느낌 — 섬 가장자리에 걸치면 보인다)
	b.color = p.rock()
	var top: float = GATE_PLATFORM_TOP + GATE_PILLAR_H
	for s: float in [-1.0, 1.0]:
		var x: float = GATE_HALF_SPAN * s
		b.add_cylinder(0.28, 0.24, GATE_PILLAR_H, 6, Vector3(x, GATE_PLATFORM_TOP, 0.0), false, false)
		b.add_box(Vector3(0.6, 0.22, 0.6), Vector3(x, top, 0.0), 0.04)
		b.add_box(Vector3(0.66, 0.16, 0.66), Vector3(x, GATE_PLATFORM_TOP + 0.08, 0.0))
	b.color = p.accent
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(0.0, top, 0.0))
	b.add_torus(GATE_HALF_SPAN, 0.17, 10, 5, Vector3.ZERO, PI)
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(0.0, top + GATE_HALF_SPAN + 0.42, 0.0))
	b.add_torus(0.3, 0.07, 8, 4, Vector3.ZERO, PI * 1.5)
	b.transform = Transform3D.IDENTITY
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_sphere(Vector3(0.13, 0.13, 0.13), 6, 3, Vector3(0.0, top + GATE_HALF_SPAN + 0.42, 0.0))
	return b


## 바람 리본(W2 해금 = s10 완료 허브 변화 `WindRoadRibbon`): 정거장 가운데에서 아치를 지나 뒤(+Z)로 휘며 하늘로 이어지는 띠(앞면 = 밝은 줄무늬,
## 뒷면 = 하늘빛). 폭은 위로 갈수록 좁아지고 살짝 비틀린다. size = 높이(m, 기본 RIBBON_DEFAULT_HEIGHT). 양면(얇은 띠 — 앞뒤 삼각형 따로)
static func wind_ribbon(p: LowPolyPalette, _variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var height: float = size if size > 0.0 else RIBBON_DEFAULT_HEIGHT
	var b := LowPolyMeshBuilder.new()
	var n: int = RIBBON_SEGMENTS
	var lefts: Array[Vector3] = []
	var rights: Array[Vector3] = []
	var normals: Array[Vector3] = []
	for i: int in range(n + 1):
		var t: float = float(i) / float(n)
		var c: Vector3 = _ribbon_center(t, height)
		var tangent: Vector3 = (_ribbon_center(minf(t + 0.01, 1.0), height) - _ribbon_center(maxf(t - 0.01, 0.0), height)).normalized()
		var side: Vector3 = (Vector3.RIGHT - tangent * Vector3.RIGHT.dot(tangent)).normalized()
		side = side.rotated(tangent, 0.6 * sin(3.0 * PI * t))
		var w: float = 0.45 * (1.0 - 0.55 * t)
		lefts.append(c - side * w)
		rights.append(c + side * w)
		normals.append(tangent.cross(side))
	var stripe_a: Color = p.accent
	var stripe_b: Color = p.accent.lerp(LowPolyPalette.WHITE_SOFT, 0.55)
	var back: Color = p.sky_bottom.lerp(p.sky_top, 0.25)
	for i: int in range(n):
		var q: Array = [lefts[i], rights[i], rights[i + 1], lefts[i + 1]]
		var face: Vector3 = (normals[i] + normals[i + 1]) * 0.5
		b.color = stripe_a if i % 6 < 3 else stripe_b
		b.add_quad_facing(q, face)
		b.color = back
		b.add_quad_facing(q, -face)
	return b


## 리본 가운데 선(t 0 → 1): 정거장 발판 위 0.4 m에서 시작해 위로 height, 뒤(+Z)로 t²·0.9·height, 옆으로 살랑(1.25번)
static func _ribbon_center(t: float, height: float) -> Vector3:
	return Vector3(1.2 * t * sin(TAU * 1.25 * t), GATE_PLATFORM_TOP + 0.15 + height * t, 0.9 * height * t * t)


# ================================================================================================ 보코 동상
## 보코 동상(m05 완료 — 지도탑 옆, "작은 금색 보코"): 돌 받침(팔각 3단) + 보코 부품(BokoParts — 같은 실루엣)을 STATUE_SCALE배로 모아 금색으로 물들임
## (밝기는 원래 부품 색을 따라 얼굴판 = 밝은 금, 눈 = 어두운 금). 왼팔을 들어 앞을 가리키는 자세. 앞 = −Z
static func boko_statue(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock_dark()
	b.add_cylinder(0.78, 0.74, 0.16, 8, Vector3.ZERO, false, true, PI / 8.0)
	b.color = p.rock()
	b.add_cylinder(0.6, 0.55, 0.78, 8, Vector3(0.0, 0.16, 0.0), false, false, PI / 8.0)
	b.color = p.rock().lightened(0.08)
	b.add_cylinder(0.68, 0.66, 0.11, 8, Vector3(0.0, 0.94, 0.0), true, true, PI / 8.0)
	b.color = GOLD.darkened(0.1)
	b.add_box(Vector3(0.36, 0.08, 0.02), Vector3(0.0, 0.62, -0.585))      # 앞 명판(글자 없음)
	var boko := _boko_figure()
	boko.tint(GOLD)
	b.append_transformed(boko, Transform3D(Basis().scaled(Vector3.ONE * STATUE_SCALE), Vector3(0.0, STATUE_PEDESTAL_TOP, 0.0)))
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
## 긴 다리(허브 — 작은 섬으로 건너가는 다리, 퍼즐 칸 다리 `bridge`와 다름): 판자(윗면 y = 0 — 걷는 면) + 밑 들보 2 + 난간 기둥·가로대.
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
		b.color = p.wood().darkened(shade)
		b.add_box(Vector3(BRIDGE_WIDTH - 0.1, 0.08, 0.42), Vector3(jitter, -0.04, z))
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
		b.color = p.wood()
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
	b.color = p.trunk()
	for z2: float in post_z:
		if not _bridge_keep(mode, absf(z2) < brk - 0.001):
			continue
		for x3: float in [-0.78, 0.78]:
			b.add_box(Vector3(0.1, 1.0, 0.1), Vector3(x3, 0.38, z2))
	return b


static func _bridge_keep(mode: int, middle: bool) -> bool:
	if mode == 0:
		return true
	return middle if mode == 2 else not middle


# ================================================================================================ 분수 · 징검돌 · 연못
## 분수(착륙 광장): 팔각 돌 테두리(높이 0.5 — 점프로 올라감) + 물 + 가운데 기둥 + 위 그릇 + 그릇 물 + 꼭지
static func fountain(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var outer: float = 1.35
	var inner: float = 1.08
	var rim: float = 0.5
	var n: int = 8
	var off: float = PI / 8.0
	b.color = p.rock()
	b.add_cylinder(outer, outer * 0.97, rim, n, Vector3.ZERO, false, false, off)
	var ring_o := PackedVector3Array()
	var ring_i := PackedVector3Array()
	var ring_ib := PackedVector3Array()
	for i: int in range(n):
		var a: float = off + TAU * float(i) / float(n)
		var dir := Vector3(cos(a), 0.0, sin(a))
		ring_o.append(dir * outer * 0.97 + Vector3(0.0, rim, 0.0))
		ring_i.append(dir * inner + Vector3(0.0, rim, 0.0))
		ring_ib.append(dir * inner + Vector3(0.0, 0.3, 0.0))
	b.color = p.rock().lightened(0.1)
	for i: int in range(n):
		var j: int = (i + 1) % n
		b.add_quad_facing([ring_o[i], ring_o[j], ring_i[j], ring_i[i]], Vector3.UP)
	b.color = p.rock_dark()
	for i: int in range(n):
		var j: int = (i + 1) % n
		var mid: Vector3 = (ring_i[i] + ring_i[j]) * 0.5
		b.add_quad_facing([ring_i[i], ring_i[j], ring_ib[j], ring_ib[i]], Vector3(-mid.x, 0.0, -mid.z))
	b.color = WATER
	b.add_fan_facing(_ring(inner, n, 0.38, off), Vector3.UP)
	b.color = p.rock()
	b.add_cylinder(0.18, 0.15, 0.65, 6, Vector3(0.0, 0.38, 0.0), false, false)
	b.add_cylinder(0.15, 0.5, 0.2, 8, Vector3(0.0, 1.0, 0.0), true, false, off)
	b.color = WATER.lightened(0.15)
	b.add_fan_facing(_ring(0.44, 8, 1.17, off), Vector3.UP)
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_sphere(Vector3(0.08, 0.12, 0.08), 5, 3, Vector3(0.0, 1.3, 0.0))
	return b


## 징검돌 하나(납작한 둥근 돌, 윗면 약 0.2 m): variant마다 모양이 조금 다르다
static func stepping_stone(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(1801, variant)
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock().lightened(0.12)
	b.add_blob(Vector3(rng.randf_range(0.4, 0.5), 0.13, rng.randf_range(0.36, 0.46)), 6, 3, Vector3(0.0, 0.07, 0.0), 0.1, rng)
	return b


## 연못(얕은 물 — 물 원판 + 낮은 돌 테두리, 섬 윗면 위 2 cm): size = 반지름(m, 기본 POND_DEFAULT_RADIUS). 충돌 없이 쓰는 장식(걸어 지나감)
static func pond(p: LowPolyPalette, variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var radius: float = size if size > 0.0 else POND_DEFAULT_RADIUS
	var rng := _rng(1901, variant)
	var b := LowPolyMeshBuilder.new()
	var n: int = 12
	var inner := PackedVector3Array()
	var outer := PackedVector3Array()
	var outer_low := PackedVector3Array()
	for i: int in range(n):
		var a: float = TAU * float(i) / float(n)
		var k: float = rng.randf_range(0.9, 1.05)
		var dir := Vector3(cos(a), 0.0, sin(a))
		inner.append(dir * radius * k + Vector3(0.0, 0.03, 0.0))
		outer.append(dir * (radius * k + 0.35) + Vector3(0.0, 0.08, 0.0))
		outer_low.append(dir * (radius * k + 0.45))
	b.color = WATER
	b.add_fan_facing(inner, Vector3.UP)
	for i: int in range(n):
		var j: int = (i + 1) % n
		var out: Vector3 = (outer[i] + outer[j]) * 0.5
		b.color = p.rock().lightened(0.05) if i % 2 == 0 else p.rock()
		b.add_quad_facing([inner[i], inner[j], outer[j], outer[i]], Vector3.UP)
		b.color = p.rock_dark()
		b.add_quad_facing([outer[i], outer[j], outer_low[j], outer_low[i]], Vector3(out.x, 0.5, out.z))
	return b


# ================================================================================================ 깃대 · 깃발
## 깃대(착륙 광장 — 바람 깃발을 다는 대): 돌 받침 + 가는 대 + 꼭대기 공. 깃발은 따로(flag_cloth — FLAG_TOP 자리)
static func flag_pole(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock()
	b.add_cylinder(0.24, 0.2, 0.22, 6, Vector3.ZERO, false, true)
	b.color = Color("#E8ECF2")
	b.add_cylinder(0.05, 0.04, 3.0, 5, Vector3(0.0, 0.22, 0.0), false, false)
	b.color = p.accent
	b.add_sphere(Vector3(0.09, 0.09, 0.09), 6, 3, Vector3(0.0, 3.25, 0.0))
	return b


## 펄럭이는 바람 깃발(m01 완료 허브 변화 `FlagWaving`): 대에서 +X로 1.0 m · 높이 0.6 m, 물결(앞뒤 Z) 4칸, 위 청록 띠 + 아래 노란 띠, 양면.
## 원점 = 대에 붙는 윗모서리
static func flag_cloth(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var cols: int = 4
	var phase: float = 0.7 * float(variant % 4)
	var tops: Array[Vector3] = []
	var mids: Array[Vector3] = []
	var bots: Array[Vector3] = []
	for i: int in range(cols + 1):
		var x: float = float(i) / float(cols)
		var z: float = sin(x * PI * 1.6 + phase) * 0.12 * x
		var droop: float = -0.06 * x * x
		tops.append(Vector3(x, droop, z))
		mids.append(Vector3(x, -0.3 + droop * 1.2, z))
		bots.append(Vector3(x * 0.96, -0.6 + droop * 1.5, z))
	for i: int in range(cols):
		var face := Vector3(0.0, 0.0, -1.0)
		var upper: Array = [tops[i], tops[i + 1], mids[i + 1], mids[i]]
		var lower: Array = [mids[i], mids[i + 1], bots[i + 1], bots[i]]
		b.color = BRAND_TEAL
		b.add_quad_facing(upper, face)
		b.add_quad_facing(upper, -face)
		b.color = p.accent
		b.add_quad_facing(lower, face)
		b.add_quad_facing(lower, -face)
	return b


# ================================================================================================ 광장 · 땅 덮개
## 착륙 광장 바닥(PlayerSpawn 둘레): 납작한 16각 돌판(윗면 0.03 m — 걸어 지나감, z-싸움 없게 섬 윗면 위) + 안쪽 고리 + 가운데 2×2 블록 무늬
## (코딩 블록 범주 색 — BoKo 표지). size = 반지름(m, 기본 PLAZA_DEFAULT_RADIUS)
static func plaza(p: LowPolyPalette, variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var radius: float = size if size > 0.0 else PLAZA_DEFAULT_RADIUS
	var rng := _rng(2001, variant)
	var b := LowPolyMeshBuilder.new()
	var n: int = 16
	var y: float = PLAZA_TOP
	var outer := PackedVector3Array()
	var low := PackedVector3Array()
	var inner := PackedVector3Array()
	for i: int in range(n):
		var a: float = TAU * float(i) / float(n)
		var dir := Vector3(cos(a), 0.0, sin(a))
		outer.append(dir * radius + Vector3(0.0, y, 0.0))
		low.append(dir * (radius + 0.12))
		inner.append(dir * radius * 0.45 + Vector3(0.0, y, 0.0))
	for i: int in range(n):
		var j: int = (i + 1) % n
		b.color = p.path().darkened(rng.randf_range(0.0, 0.06))
		b.add_quad_facing([outer[i], outer[j], inner[j], inner[i]], Vector3.UP)
		b.color = p.path().darkened(0.18)
		var out: Vector3 = (outer[i] + outer[j]) * 0.5
		b.add_quad_facing([outer[i], outer[j], low[j], low[i]], Vector3(out.x, 1.0, out.z))
	b.color = p.path().lightened(0.08)
	b.add_fan_facing(inner, Vector3.UP)
	var cells: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
	var cell: float = minf(radius * 0.09, 0.45)
	for k: int in range(cells.size()):
		b.color = BlockStyles.CATEGORY_FILL[ProceduralFx.BLOCK_CATEGORIES[k]]
		var c: Vector2 = cells[k] * (cell * 0.55)
		var h: float = cell * 0.5
		b.add_fan_facing(PackedVector3Array([Vector3(c.x - h, y + 0.006, c.y - h), Vector3(c.x + h, y + 0.006, c.y - h),
				Vector3(c.x + h, y + 0.006, c.y + h), Vector3(c.x - h, y + 0.006, c.y + h)]), Vector3.UP)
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
	for i: int in range(grass_n + flower_n):
		var r: float = radius * sqrt(rng.randf())
		var a: float = rng.randf() * TAU
		var sc: float = rng.randf_range(0.85, 1.3)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * sc), Vector3(cos(a) * r, 0.0, sin(a) * r))
		var piece: LowPolyMeshBuilder = LowPolyProps.grass_tuft(p, i % 3) if i < grass_n else LowPolyProps.flower(p, i % 3)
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
