class_name LowPolyCosmetics
extends RefCounted
## 꾸미기·NPC 액세서리 메시 생성기(GAME_DESIGN §3.5·§7.6, DATA_MODEL §11.2). 원점 = 붙을 리그 소켓.
## 좌표: 앞 = −Z(Godot 정면, D-025), 위 = +Y. 모자 바닥은 y = −0.075(head 소켓은 몸 꼭대기보다 약간 위 — GAME_DESIGN §3.5 (0, +0.33, 0) — 둥근 몸 위에 얹힌다).
## 규칙(§7.6): 모든 모자는 **앞으로 튀어나온 요소**(챙·바이저·줄기·별)를 하나 이상(방향 단서 D2), 높이 ≤ 0.35 m.
## 색은 고정 디자인 색. CosmeticDefinition.visual.color가 있으면 리그가 재질 알베도로 곱해 물들인다.
## (P5-WB — GAME_DESIGN §9.8) NPC 액세서리 6(오토 톱니 · 도·레·미 안테나 · 반디 잎 날개 · 포리·소리 버섯 갓 · 노바 헬멧 · 셈 둥근 머리 화면 —
##   원점 = 붙을 NPC 리그 소켓, 크기는 그 NPC 몸 치수 NpcParts.dims에 맞춤) + 월드 모자 3(톱니 헬멧 · 버섯 모자 · 우주 헬멧 — §7.6 규칙 ① 앞 요소 ·
##   ③ 높이 ≤ HAT_MAX_HEIGHT). 우주 헬멧의 반투명 구(α GLASS_ALPHA)는 공유 정점 색 재질 밖의 **두 번째 표면**(GLASS_GENERATORS ·
##   glass_builder — ProceduralAssetLibrary가 붙인다, 재질 = make_glass_material). 부품 도우미 slab · rod · spot_on_dome · gear_xy는 숲·우주 생성기도 쓴다.

const HAT_BASE_Y: float = -0.075
const HAT_MAX_HEIGHT: float = 0.35             # 모자 높이 상한(GAME_DESIGN §3.5 · §7.6 규칙 ③ — 카메라 가림 방지)
const GLASS_ALPHA: float = 0.35                # 우주 헬멧 구(§7.6 "반투명 구(α 0.35)")
## 반투명 두 번째 표면이 있는 생성기(ProceduralAssetLibrary.build_mesh_sized가 glass_builder 표면을 붙인다)
const GLASS_GENERATORS: Array[StringName] = [&"hat_bubble"]
# NPC 액세서리·월드 모자 고정 디자인 색(공장 · 숲 · 별항구 월드 파일 1.1절 색과 맞춤 — 꾸미기는 월드 팔레트를 따르지 않는다)
const BRASS: Color = Color("#D9A441")
const STEEL: Color = Color("#8FA3B8")
const TEAL: Color = Color("#3DD6C6")
const LEAF: Color = Color("#7CD36B")
const CREAM: Color = Color("#FFF1DA")
const MOON: Color = Color("#D3DCEB")
const STAR_LIGHT: Color = Color("#FFF6C2")
const VISOR: Color = Color("#2E6F8E")
const SCREEN: Color = Color("#355C70")
const SCREEN_DOT: Color = Color("#7CF0C0")
const SEM_HEAD: Color = Color("#A8E6E0")           # 셈 둥근 머리(민트 — 노바 헬멧의 흰빛과 갈리게)
const GLASS_TINT: Color = Color("#BFEFFF")


## 탐험 모자(기본 hat): 원기둥 + 앞 반원 챙(노란 화살촉 — 위에서 봐도 앞이 보인다)
static func hat_explorer() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_HAT
	b.add_cylinder(0.2, 0.19, 0.1, 8, Vector3(0.0, HAT_BASE_Y, 0.0), true, true, PI / 8.0)
	b.color = LowPolyPalette.BOKO_BRIM
	brim(b, 0.34, 0.14, 0.03, -0.17, HAT_BASE_Y, 4)
	b.color = LowPolyPalette.BOKO_BRIM.darkened(0.1)
	b.add_cylinder(0.205, 0.205, 0.025, 8, Vector3(0.0, HAT_BASE_Y + 0.005, 0.0), false, false, PI / 8.0)
	return b


## 밀짚 챙모자: 넓은 원판 챙(앞쪽이 살짝 들림) + 낮은 원기둥 + 앞 꽃
static func hat_straw() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var straw := Color("#F2D37A")
	b.color = straw
	var tilt := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-8.0)), Vector3(0.0, HAT_BASE_Y + 0.01, 0.0))
	b.transform = tilt
	b.add_cylinder(0.33, 0.33, 0.02, 10, Vector3.ZERO, true, true)
	b.transform = Transform3D.IDENTITY
	b.add_cylinder(0.17, 0.15, 0.1, 8, Vector3(0.0, HAT_BASE_Y, 0.0))
	b.color = Color("#FF7A59")
	b.add_cylinder(0.172, 0.172, 0.03, 8, Vector3(0.0, HAT_BASE_Y + 0.02, 0.0), false, false)
	b.color = Color("#FFF4E0")
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), Vector3(0.0, HAT_BASE_Y + 0.05, -0.18))
	b.add_disc(0.045, 5, Vector3.ZERO, true)
	b.add_disc(0.045, 5, Vector3(0.0, 0.004, 0.0), false)
	b.transform = Transform3D.IDENTITY
	return b


## 선장 모자: 원기둥 + 앞챙 + 앞 별 배지
static func hat_captain() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#2F3A66")
	b.add_cylinder(0.19, 0.22, 0.13, 8, Vector3(0.0, HAT_BASE_Y, 0.0), true, true, PI / 8.0)
	b.color = Color("#1E2A3B")
	brim(b, 0.3, 0.12, 0.025, -0.17, HAT_BASE_Y, 4)
	b.color = Color("#F4F7FB")
	b.add_cylinder(0.225, 0.225, 0.025, 8, Vector3(0.0, HAT_BASE_Y + 0.105, 0.0), false, false, PI / 8.0)
	b.color = LowPolyPalette.BOKO_HAT
	star(b, 0.05, 0.02, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), Vector3(0.0, HAT_BASE_Y + 0.07, -0.205)))
	return b


## 잎사귀 모자: 납작한 타원 잎 2장 + 앞쪽 줄기
static func hat_leaf() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#5FBF4A")
	for side: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(12.0 * side)).scaled(Vector3(1.0, 1.0, 1.6)),
				Vector3(0.09 * side, HAT_BASE_Y + 0.04, 0.02))
		b.add_disc(0.13, 7, Vector3.ZERO, true)
		b.add_disc(0.13, 7, Vector3(0.0, -0.01, 0.0), false)
	b.transform = Transform3D.IDENTITY
	b.color = Color("#3E8F34")
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-70.0)), Vector3(0.0, HAT_BASE_Y + 0.05, -0.12))
	b.add_cylinder(0.018, 0.012, 0.16, 4, Vector3.ZERO, false, true)
	b.transform = Transform3D.IDENTITY
	return b


## 노란 목도리(outfit — 몸 아래쪽 띠, 소켓 = body): 몸 단면(모서리 깎은 상자)을 감싸는 8각 띠 + 옆으로 늘어진 꼬리 2개.
## 얼굴판(아래 끝 y 0.15)을 가리지 않게 몸 바닥 쪽에(GAME_DESIGN §3.5 outfit 규칙)
static func outfit_scarf() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#FFC83D")
	octagon_band(b, Vector2(0.296, 0.276), 0.11, 0.06, 0.04, 0.0)   # 둥근 몸(초타원) 그 높이 단면에 맞춤
	b.color = Color("#F2A91E")
	b.add_box(Vector3(0.03, 0.16, 0.07), Vector3(0.335, -0.08, -0.1))
	b.add_box(Vector3(0.03, 0.12, 0.07), Vector3(0.335, -0.06, -0.18))
	return b


## 둥근 안경(소켓 = face — DATA_MODEL §11.2 DM-GD-09): 고리 2개 + 다리
static func outfit_glasses() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#1E2A3B")
	var up := Basis(Vector3.RIGHT, deg_to_rad(90.0))
	for x: float in [-0.09, 0.09]:
		b.transform = Transform3D(up, Vector3(x, 0.0, -0.015))
		b.add_torus(0.06, 0.011, 8, 3, Vector3.ZERO)
	b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(90.0)), Vector3(-0.03, 0.0, -0.015))
	b.add_cylinder(0.008, 0.008, 0.06, 4, Vector3.ZERO, false, false)
	b.transform = Transform3D.IDENTITY
	return b


## 길잡이 깃발(hand_r): 대 + 삼각 깃발 + 꼭대기 공
static func acc_flag() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	# 손 앞(−Z)으로 조금 내밀어 쥔다 — 팔을 따라 몸 옆에 숨지 않게
	var hold := Vector3(0.02, 0.0, -0.075)
	b.color = Color("#B5835A")
	b.add_cylinder(0.014, 0.014, 0.6, 5, hold + Vector3(0.0, -0.1, 0.0))
	b.color = LowPolyPalette.BOKO_POUCH
	b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(-90.0)), hold + Vector3(0.09, 0.4, 0.0))
	b.add_prism(0.14, 0.17, 0.012, Vector3.ZERO)
	b.transform = Transform3D.IDENTITY
	b.color = LowPolyPalette.BOKO_HAT
	b.add_sphere(Vector3(0.025, 0.025, 0.025), 5, 3, hold + Vector3(0.0, 0.53, 0.0))
	return b


## (P6-AR) 망토 펄럭임 경첩(등 소켓 기준 — 판 위 끝 가운데: 리그가 이 점 둘레 x축으로 뒤로 젖힌다)
const CAPE_HINGE: Vector3 = Vector3(0.0, 0.2, 0.026)


## 바람 망토(back): 주머니(뒤 방향 단서 D3)를 가리지 않게 주머니 양옆으로 늘어진 얇은 판 2장(GAME_DESIGN §3.2 D3 규칙)
static func acc_cape() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	for side: float in [-1.0, 1.0]:
		var x0: float = 0.17 * side
		var x1: float = 0.31 * side
		var x2: float = 0.36 * side
		var t := Vector3(0.0, 0.0, 0.012)
		var p0 := Vector3(x0, 0.2, 0.02)
		var p1 := Vector3(x1, 0.2, 0.02)
		var p2 := Vector3(x2, -0.3, 0.1)
		var p3 := Vector3(x0 + 0.02 * side, -0.3, 0.16)
		b.color = Color("#7448E0")
		b.add_quad_facing([p0, p1, p2, p3], Vector3(0.0, 0.2, -1.0))
		b.add_quad_facing([p0 + t, p1 + t, p2 + t, p3 + t], Vector3(0.0, -0.2, 1.0))
		b.color = Color("#5736A8")
		b.add_quad_facing([p3, p2, p2 + t, p3 + t], Vector3.DOWN)
	return b


## (NPC) 둘둘 만 지도(등 — 루미): 가로 원기둥 + 끈
static func acc_map_roll() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#FFF1DA")
	b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(90.0)), Vector3(-0.2, 0.05, 0.06))
	b.add_cylinder(0.06, 0.06, 0.4, 7, Vector3.ZERO)
	b.color = Color("#B5835A")
	b.add_cylinder(0.063, 0.063, 0.03, 7, Vector3(0.0, 0.08, 0.0), false, false)
	b.add_cylinder(0.063, 0.063, 0.03, 7, Vector3(0.0, 0.29, 0.0), false, false)
	b.transform = Transform3D.IDENTITY
	return b


## (NPC) 노란 안전모(머리 — 바우): 반구 + 챙 고리 + 앞 바이저
static func acc_hardhat() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#FFC83D")
	b.add_dome(Vector3(0.24, 0.17, 0.24), 8, 3, Vector3(0.0, HAT_BASE_Y, 0.0), true)
	b.color = Color("#F2A91E")
	b.add_cylinder(0.27, 0.27, 0.025, 8, Vector3(0.0, HAT_BASE_Y, 0.0), true, true)
	brim(b, 0.3, 0.09, 0.025, -0.24, HAT_BASE_Y, 4)
	b.add_box(Vector3(0.04, 0.03, 0.36), Vector3(0.0, HAT_BASE_Y + 0.16, 0.0))
	return b


## (NPC) 빵 모양 모자(머리 — 솔 할머니): 눌린 덩어리 + 칼집 3줄
static func acc_bread_hat() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#E0A45A")
	b.add_sphere(Vector3(0.22, 0.11, 0.17), 8, 4, Vector3(0.0, HAT_BASE_Y + 0.07, 0.0))
	b.color = Color("#FFF1DA")
	for x: float in [-0.08, 0.0, 0.08]:
		b.add_box(Vector3(0.02, 0.012, 0.2), Vector3(x, HAT_BASE_Y + 0.178, 0.0))
	b.color = Color("#C9873F")
	brim(b, 0.18, 0.06, 0.02, -0.15, HAT_BASE_Y + 0.02, 3)
	return b


## (NPC) 목도리(몸 띠 — DATA_MODEL §8.1 예시 키)
static func acc_scarf() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#FF6FA8")
	b.add_torus(0.27, 0.04, 10, 4, Vector3.ZERO)
	b.add_box(Vector3(0.07, 0.16, 0.03), Vector3(0.1, -0.09, -0.27))
	return b


# ---------------------------------------------------------------- (P5-WB) NPC 액세서리 6 — GAME_DESIGN §9.8 · Q-P5-8

## (NPC) 머리 위 톱니(오토 — npc_cylinder head): 짧은 축 기둥 + 앞을 보고 선 놋쇠 톱니(x-y 평면, 이 8) + 가운데 청록 축통
static func acc_gear_top() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = STEEL.darkened(0.2)
	b.add_cylinder(0.035, 0.03, 0.1, 5, Vector3(0.0, -0.02, 0.0), false, false)
	b.color = BRASS
	gear_xy(b, 0.17, 0.135, 8, 0.06, Vector3(0.0, 0.24, 0.0))
	b.color = TEAL
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.24, -0.045))
	b.add_cylinder(0.045, 0.045, 0.09, 6, Vector3.ZERO, true, true)
	b.transform = Transform3D.IDENTITY
	return b


## (NPC) 짧은 안테나 + 구슬(도·레·미 — npc_sphere head, 셋이 같은 것을 쓰고 몸 색으로 나눈다)
static func acc_antenna() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = BRASS
	b.add_dome(Vector3(0.06, 0.03, 0.06), 6, 1, Vector3(0.0, -0.015, 0.0), true)
	b.color = STEEL.darkened(0.25)
	b.add_cylinder(0.014, 0.012, 0.16, 4, Vector3(0.0, 0.01, 0.0), false, false)
	b.color = Color("#FF8C42")
	b.add_sphere(Vector3(0.045, 0.045, 0.045), 6, 3, Vector3(0.0, 0.2, 0.0))
	return b


## (NPC) 잎 날개 두 장(반디 — npc_sphere back): 등 가운데에서 옆·위·뒤로 펼친 잎(양면 판 + 잎맥) — 앞에서 봐도 몸 옆으로 날개 끝이 보인다
static func acc_leaf_wings() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	# 잎: 길이 0.6 · 반폭 0.13 — 구 몸(반지름 0.33) 밖으로 절반 넘게 나와 앞에서 보면 도·레·미(구 + 안테나)와 실루엣이 갈린다
	var leaf := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.09, 0.1), Vector2(0.13, 0.28), Vector2(0.09, 0.46), Vector2(0.0, 0.6),
			Vector2(-0.08, 0.44), Vector2(-0.09, 0.18)])
	for sx: float in [-1.0, 1.0]:
		var dir := Vector3(sx * 0.85, 0.52, 0.12).normalized()
		var side: Vector3 = Vector3.BACK.cross(dir).normalized()
		var normal: Vector3 = side.cross(dir).normalized()
		b.transform = Transform3D(Basis(side, dir, normal), Vector3(sx * 0.05, 0.03, 0.01))
		b.color = LEAF
		slab(b, leaf, 0.025)
		b.color = LEAF.darkened(0.3)
		rod(b, Vector3(0.0, 0.03, -0.016), Vector3(0.0, 0.52, -0.016), 0.016)
	b.transform = Transform3D.IDENTITY
	b.color = LEAF.darkened(0.15)
	b.add_sphere(Vector3(0.04, 0.04, 0.03), 4, 2, Vector3(0.0, 0.03, 0.01))
	return b


## (NPC) 버섯 갓(포리와 소리 — npc_basic head, 둘이 같은 것을 쓰고 몸 색으로 나눈다): 넓은 이끼 갓 + 라벤더 안개 줄 둘(나이테 꼴) + 보랏빛 흙
## 테 + 꼭대기 반딧불 꼭지 — **숲섬 고유 무늬**(Core 0.2.2 — R-β RB-08 · Queen D-103 ⑤: 0.2.0의 "분홍 갓 + 흰 점"은 알려진 캐릭터와 닮을 위험이
## 중간~높음이라 흰 점을 없애고 색을 숲 팔레트(1.1절 tile_top · tile_side · fog · accent)로 바꿈 — 자산 키·크기·자리 그대로).
## 갓 아래 끝이 머리 둥근 꼭대기에 얹히고 눈(dims eye_y)보다 위 — 얼굴을 가리지 않는다
const CAP_MOSS: Color = Color("#5DB88A")          # 숲 tile_top(이끼) — 갓
const CAP_EARTH: Color = Color("#7A5C8C")         # 숲 tile_side(보랏빛 흙) — 갓 테
const CAP_FOG: Color = Color("#DCD3F7")           # 숲 fog(라벤더 안개) — 갓 줄
const CAP_FIREFLY: Color = Color("#FFE66D")       # 숲 accent(반딧불 등불) — 꼭지
## 갓 줄(나이테 꼴) 자리 — 꼭대기에서 잰 각 비율(0 = 꼭대기 · 1 = 갓 끝)
const CAP_BANDS: Array[float] = [0.42, 0.74]


static func acc_mushroom_cap() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var under: float = -0.12
	var r: float = 0.4
	var h: float = 0.24
	var c := Vector3(0.0, under + 0.04, 0.0)
	b.color = CAP_EARTH
	b.add_cylinder(r, r * 0.985, 0.04, 10, Vector3(0.0, under, 0.0), false, false)
	b.color = CAP_MOSS
	b.add_dome(Vector3(r * 0.985, h, r * 0.985), 10, 3, c, false)
	b.color = CAP_MOSS.darkened(0.25)
	var ring := PackedVector3Array()
	for i: int in range(10):
		var a: float = TAU * float(i) / 10.0
		ring.append(Vector3(cos(a) * r, under, sin(a) * r))
	b.add_fan_facing(ring, Vector3.DOWN)
	b.color = CAP_FOG
	for t: float in CAP_BANDS:                       # 갓 겉면을 감는 얇은 고리(반구 위 그 높이의 둘레)
		var phi: float = t * PI * 0.5
		b.add_torus(sin(phi) * r * 0.985, 0.022, 12, 3, c + Vector3(0.0, cos(phi) * h, 0.0))
	b.color = CAP_FIREFLY
	b.add_sphere(Vector3(0.05, 0.04, 0.05), 6, 2, c + Vector3(0.0, h + 0.01, 0.0))
	return b


## (NPC) 둥근 헬멧(노바 선장 — npc_cone head): 원뿔 꼭대기를 감싸는 둥근 헬멧(달빛 흰색) + 아래 깃 고리(남색) + 앞(−Z) 창(짙은 청록) + 창 빛 점
static func acc_round_helmet() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = MOON.lerp(LowPolyPalette.WHITE_SOFT, 0.4)
	b.add_sphere(Vector3(0.2, 0.19, 0.2), 10, 5, Vector3(0.0, 0.1, 0.0))
	b.color = Color("#2F3A66")
	b.add_cylinder(0.165, 0.17, 0.05, 10, Vector3(0.0, -0.07, 0.0), false, false)
	b.color = VISOR
	b.add_sphere(Vector3(0.12, 0.085, 0.045), 8, 3, Vector3(0.0, 0.12, -0.175))
	b.color = LowPolyPalette.WHITE_SOFT
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), Vector3(-0.05, 0.155, -0.214))
	b.add_disc(0.018, 5, Vector3.ZERO, false)
	b.transform = Transform3D.IDENTITY
	return b


## (NPC) 둥근 머리 + 숫자 화면(셈 — npc_box head): 상자 몸 위에 **둥근** 머리(상자 머리 로봇이 아니게 — GAME_DESIGN 1.3절) + 목 +
## 앞(−Z) 둥근 모서리 화면(숫자 대신 점 셋 — 글자 없음) + 양옆 귀 나사
static func acc_number_screen() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = STEEL.darkened(0.15)
	b.add_cylinder(0.12, 0.1, 0.08, 6, Vector3(0.0, -0.05, 0.0), false, false)
	b.color = SEM_HEAD
	b.add_rounded_box(Vector3(0.5, 0.42, 0.42), Vector3(0.0, 0.2, 0.0), 2.6, 10, 5)
	var w: float = 0.17
	var h: float = 0.12
	var c: float = 0.045
	var screen := PackedVector2Array([Vector2(w, -h + c), Vector2(w, h - c), Vector2(w - c, h), Vector2(-w + c, h), Vector2(-w, h - c),
			Vector2(-w, -h + c), Vector2(-w + c, -h), Vector2(w - c, -h)])
	b.color = SCREEN
	b.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.2, -0.19))
	slab(b, screen, 0.06)
	b.color = SCREEN_DOT
	for d: Vector2 in [Vector2(-0.09, 0.26), Vector2(0.0, 0.2), Vector2(0.09, 0.14)]:
		b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), Vector3(d.x, d.y, -0.222))
		b.add_disc(0.028, 6, Vector3.ZERO, false)
	b.transform = Transform3D.IDENTITY
	b.color = BRASS
	for sx: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.FORWARD, sx * PI * 0.5), Vector3(sx * 0.245, 0.2, 0.0))
		b.add_cylinder(0.04, 0.035, 0.05, 5, Vector3.ZERO, false, true)
	b.transform = Transform3D.IDENTITY
	return b


# ---------------------------------------------------------------- (P5-WB) 월드 모자 3 — GAME_DESIGN §7.6 · §9.8 · Q-P5-15

## 톱니 헬멧(robo_factory.cos_hat_gear): 강철 반구 + 놋쇠 톱니 고리(토러스 + 이 10) + 앞 청록 바이저(앞 요소 — D2) + 꼭대기 축 꼭지
static func hat_gear() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = STEEL
	b.add_dome(Vector3(0.22, 0.17, 0.22), 10, 3, Vector3(0.0, HAT_BASE_Y, 0.0), true)
	b.color = BRASS
	b.add_torus(0.222, 0.032, 12, 3, Vector3(0.0, HAT_BASE_Y + 0.03, 0.0))
	for k: int in range(10):
		var a: float = TAU * (float(k) + 0.5) / 10.0
		b.transform = Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.262, HAT_BASE_Y + 0.03, sin(a) * 0.262))
		b.add_box(Vector3(0.05, 0.05, 0.045))
	b.transform = Transform3D.IDENTITY
	b.color = TEAL
	brim(b, 0.3, 0.15, 0.025, -0.2, HAT_BASE_Y + 0.045, 4)
	b.color = BRASS.darkened(0.15)
	b.add_sphere(Vector3(0.035, 0.035, 0.035), 5, 2, Vector3(0.0, HAT_BASE_Y + 0.18, 0.0))
	return b


## 버섯 모자(W3 완료 보상 꾸미기 — 자산 키 core.mesh.hat_mushroom): 포리·소리 갓과 **같은 숲섬 고유 무늬**(Core 0.2.2 — Queen Q-F2-4 · R-β RB-08:
## 0.2.0의 "분홍 갓 + 흰 점"은 알려진 캐릭터와 닮을 위험이라 흰 점을 없앰) — 이끼 반구 갓 + 보랏빛 흙 테 + 라벤더 안개 줄 하나 + 반딧불 꼭지 +
## 앞 짧은 챙(크림 — 앞 요소 §7.6 ①). NPC 버섯 갓보다 작고 챙이 있다. 크기·자리 0.2.0 그대로
static func hat_mushroom() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var r: float = 0.26
	var h: float = 0.2
	var c := Vector3(0.0, HAT_BASE_Y + 0.03, 0.0)
	b.color = CAP_EARTH
	b.add_cylinder(r, r * 0.98, 0.03, 10, Vector3(0.0, HAT_BASE_Y, 0.0), true, false)
	b.color = CAP_MOSS
	b.add_dome(Vector3(r * 0.98, h, r * 0.98), 10, 3, c, false)
	b.color = CAP_FOG
	var phi: float = HAT_BAND * PI * 0.5
	b.add_torus(sin(phi) * r * 0.98, 0.016, 12, 3, c + Vector3(0.0, cos(phi) * h, 0.0))
	b.color = CAP_FIREFLY
	b.add_sphere(Vector3(0.035, 0.03, 0.035), 6, 2, c + Vector3(0.0, h + 0.008, 0.0))
	b.color = CREAM
	brim(b, 0.26, 0.09, 0.02, -0.24, HAT_BASE_Y + 0.005, 4)
	return b


## 버섯 모자 안개 줄 자리(꼭대기에서 잰 각 비율)
const HAT_BAND: float = 0.6


## 우주 헬멧 구 가운데 · 반지름(머리 소켓 기준 — 구 아래쪽은 몸 둥근 꼭대기 속에 묻힌다)
const HAT_BUBBLE_CENTER: Vector3 = Vector3(0.0, 0.045, 0.0)
const HAT_BUBBLE_RADIUS: float = 0.17


## 우주 헬멧(space_adventure.cos_hat_bubble) — 불투명 부분(표면 0): 머리에 얹히는 깃 고리(달빛) + 앞 안테나 + 끝 별(별빛 — 앞 요소).
## 반투명 구(α GLASS_ALPHA)는 hat_bubble_glass(두 번째 표면)
static func hat_bubble() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = MOON
	b.add_torus(0.15, 0.026, 12, 3, Vector3(0.0, -0.035, 0.0))
	b.color = STEEL.darkened(0.1)
	rod(b, Vector3(0.0, 0.1, -0.16), Vector3(0.0, 0.155, -0.255), 0.018)
	b.color = STAR_LIGHT
	star(b, 0.05, 0.02, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), Vector3(0.0, 0.165, -0.27)))
	return b


## 우주 헬멧의 반투명 구(두 번째 표면 — 정점 색 = 옅은 하늘빛, 재질 알파 = GLASS_ALPHA)
static func hat_bubble_glass() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = GLASS_TINT
	b.add_sphere(Vector3.ONE * HAT_BUBBLE_RADIUS, 10, 5, HAT_BUBBLE_CENTER)
	return b


## 반투명 두 번째 표면 빌더(GLASS_GENERATORS 밖 = null)
static func glass_builder(generator: StringName) -> LowPolyMeshBuilder:
	match generator:
		&"hat_bubble":
			return hat_bubble_glass()
	return null


## 반투명 재질(정점 색 × 알파 GLASS_ALPHA — 공유 정점 색 재질 밖의 재질 하나, 그리기 비용은 성능 예산 시험이 잰다)
static func make_glass_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 1.0, 1.0, GLASS_ALPHA)
	m.roughness = 0.25
	m.metallic_specular = 0.6
	return m


# ---------------------------------------------------------------- (P6-AR) Core 0.3.0 꾸미기 7 — GAME_DESIGN §7.5 표 · §9.9 표

## 나비넥타이 · 별무늬 조끼 · 바람개비 · 랜턴 · 연 날개 · 왕관 · 탱글이 고정 디자인 색(꾸미기는 월드 팔레트를 따르지 않는다)
const BOW_BLUE: Color = Color("#3B5BDB")
const BOW_KNOT: Color = Color("#2B44A8")
const VEST_INDIGO: Color = Color("#5B4BC4")
const VEST_TRIM: Color = Color("#F4F7FB")
const VEST_STAR: Color = Color("#FFD45C")
const PINWHEEL_BLADES: Array[Color] = [Color("#FFD45C"), Color("#5CC8FF"), Color("#FF8FB1"), Color("#7EE0B0")]
const PINWHEEL_STICK: Color = Color("#B5835A")
const LANTERN_FRAME: Color = Color("#2F3A66")
const LANTERN_ROOF: Color = Color("#3E8F5E")
const LANTERN_GLOW: Color = Color("#FFE98A")       # 반딧불 빛(두 번째 표면 — 그늘 없는 재질 make_glow_material)
const KITE_SKIN: Color = Color("#FF6F91")
const KITE_PANEL: Color = Color("#FFE27A")
const KITE_SPAR: Color = Color("#8A5A3B")
const CROWN_BAND: Color = Color("#F2C14E")
const CROWN_GEM: Color = Color("#5AD7E8")
## 왕관 블록 5개 = 블록 카테고리 색(BlockStyles.CATEGORY_FILL — 동작 · 행동 · 반복 · 함수 · 변수) — "블록바람" 왕관이 코딩 블록으로 보이게
const CROWN_BLOCKS: Array[StringName] = [&"motion", &"action", &"loop", &"function", &"variable"]
## 바람개비 회전축(등 소켓 기준 — 날개 4장 = variant 1의 원점, 리그가 이 자리에 돌림 노드를 둔다). 주머니 오른쪽 위 · 깃발(x = 0)과 떨어짐
const PINWHEEL_HUB: Vector3 = Vector3(0.2, 0.265, 0.1)
const PINWHEEL_RADIUS: float = 0.12
## 탱글이 구름 친구 크기(core.rig.tangly 몸 × 이 배율)와 떠 있는 자리(등 소켓 기준 — 왼 어깨 위, 모자 둘레 밖)
const TANGLY_SCALE: float = 0.42
const TANGLY_FLOAT: Vector3 = Vector3(-0.42, 0.38, -0.22)
## 랜턴: 손에 쥔 짧은 막대 끝에 매달린다(손 소켓 기준 — 손 앞 −Z · 위) — 걸을 때 바닥에 닿지 않게
const LANTERN_HANG: Vector3 = Vector3(0.0, 0.1, -0.2)
## 그늘 없는 두 번째 표면이 있는 생성기(약한 발광 — ProceduralAssetLibrary가 glow_builder 표면을 붙인다, 재질 = make_glow_material)
const GLOW_GENERATORS: Array[StringName] = [&"acc_lantern"]


## 나비넥타이(outfit — 소켓 = body): 몸 아래쪽을 감싼 얇은 띠 + 앞 가운데 프리즘 날개 2장 + 작은 매듭 상자. 얼굴판(아래 끝 Body y 0.15) 밑
static func outfit_bowtie() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var y: float = -0.025
	b.color = BOW_BLUE.darkened(0.12)
	octagon_band(b, Vector2(0.286, 0.268), 0.105, 0.028, 0.018, y)
	b.color = BOW_BLUE
	for side: float in [-1.0, 1.0]:
		# 프리즘 꼭짓점(+Y)을 매듭 쪽으로 돌린다: 왼 날개 = 꼭짓점 +X, 오른 날개 = −X
		b.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5 * side), Vector3(0.062 * side, y, -0.305))
		b.add_prism(0.1, 0.11, 0.035, Vector3.ZERO)
	b.transform = Transform3D.IDENTITY
	b.color = BOW_KNOT
	b.add_box(Vector3(0.042, 0.048, 0.045), Vector3(0.0, y, -0.31))
	return b


## 별무늬 조끼(outfit — 소켓 = body): 몸 아래쪽을 감싼 넓은 띠(아래로 좁아지는 둥근 몸을 따라 위가 넓은 깔때기 꼴 — tapered_band) + 앞 여밈 흰 줄 +
## 앞 별(프리즘) 2개. 위 끝 = Body y 0.142(얼굴판 아래 끝 0.15 밑) — 얼굴을 가리지 않는다
const VEST_LO: float = -0.08                          # OutfitAnchor 기준(Body y 0.04)
const VEST_HI: float = 0.022                          # Body y 0.142
const VEST_HALF_LO: Vector2 = Vector2(0.23, 0.215)    # 그 높이 몸 단면(초타원) 반폭 · 반깊이
const VEST_HALF_HI: Vector2 = Vector2(0.298, 0.279)
const VEST_THICK: float = 0.03


static func outfit_star_vest() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = VEST_INDIGO
	tapered_band(b, VEST_HALF_LO, VEST_HALF_HI, 0.082, 0.106, VEST_LO, VEST_HI, VEST_THICK)
	b.color = VEST_TRIM
	b.transform = _vest_front(0.0, -0.03, 0.006)
	b.add_box(Vector3(0.018, 0.012, 0.09))                      # 기저 y = 벽 법선 · z = 벽 위 방향
	b.transform = Transform3D.IDENTITY
	b.color = VEST_STAR
	star(b, 0.042, 0.02, _vest_front(0.1, -0.02, 0.012))
	star(b, 0.028, 0.018, _vest_front(-0.11, -0.045, 0.011))
	return b


## 조끼 앞면(기울어진 바깥 벽) 위 한 점의 변환: x · y(OutfitAnchor 기준) → 벽에서 lift만큼 앞, 기저 = (x, 벽 바깥 법선, 벽 위 방향) — 별(x-z 평면 판)이 벽에 눕는다
static func _vest_front(x: float, y: float, lift: float) -> Transform3D:
	var front_lo: float = VEST_HALF_LO.y + VEST_THICK
	var front_hi: float = VEST_HALF_HI.y + VEST_THICK
	var t: float = (y - VEST_LO) / (VEST_HI - VEST_LO)
	var up := Vector3(0.0, VEST_HI - VEST_LO, -(front_hi - front_lo)).normalized()
	var n: Vector3 = up.cross(Vector3.RIGHT)                    # 바깥(−Z · 아래쪽)
	var on_wall := Vector3(x, y, -lerpf(front_lo, front_hi, t))
	return Transform3D(Basis(Vector3.RIGHT, n, up), on_wall + n * lift)


## 바람개비 가방(back): variant 0 = 주머니 오른쪽에 붙은 통 + 위로 선 막대 + 축 받침(움직이지 않음),
## variant 1 = 프리즘 날개 4장 + 가운데 마개(원점 = 회전축 PINWHEEL_HUB — 리그가 걸을 때 z축으로 돌린다). 주머니(D3)를 가리지 않는다
static func acc_pinwheel(variant: int = 0) -> LowPolyMeshBuilder:
	if variant == 1:
		return pinwheel_blades()
	var b := LowPolyMeshBuilder.new()
	b.color = PINWHEEL_STICK.darkened(0.1)
	b.add_cylinder(0.04, 0.042, 0.12, 6, Vector3(0.2, -0.07, 0.01), true, true)
	b.color = PINWHEEL_STICK
	b.add_box(Vector3(0.05, 0.03, 0.05), Vector3(0.165, -0.02, 0.03))
	rod(b, Vector3(0.2, 0.05, 0.01), PINWHEEL_HUB + Vector3(0.0, 0.0, -0.03), 0.016)
	b.color = LANTERN_FRAME
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), PINWHEEL_HUB + Vector3(0.0, 0.0, -0.035))
	b.add_cylinder(0.012, 0.012, 0.03, 5, Vector3.ZERO, false, true)
	b.transform = Transform3D.IDENTITY
	return b


## 바람개비 날개 4장(x-y 평면 — 뒤 +Z에서 보인다, 원점 = 회전축). 날개마다 한쪽으로 치우친 삼각 프리즘(도는 방향이 보이게)
static func pinwheel_blades() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var r: float = PINWHEEL_RADIUS
	var blade := PackedVector2Array([Vector2(0.012, 0.0), Vector2(r, 0.0), Vector2(r * 0.78, r * 0.62)])
	for k: int in range(4):
		b.color = PINWHEEL_BLADES[k]
		b.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5 * float(k)), Vector3.ZERO)
		slab(b, blade, 0.012)
	b.transform = Transform3D.IDENTITY
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_sphere(Vector3(0.022, 0.022, 0.018), 5, 2, Vector3(0.0, 0.0, 0.012))
	return b


## 반딧불 랜턴(hand_r): 손에 쥔 짧은 막대 + 끝에 매달린 육각 원기둥 틀(지붕 · 바닥 · 기둥 3) — 가운데 약한 발광 구는 두 번째 표면(lantern_glow)
static func acc_lantern() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var hold := Vector3(0.02, 0.0, -0.06)
	var top: Vector3 = LANTERN_HANG
	b.color = PINWHEEL_STICK
	rod(b, hold + Vector3(0.0, -0.04, 0.03), top + Vector3(0.0, 0.03, 0.0), 0.016)
	b.color = LANTERN_FRAME
	b.add_cylinder(0.008, 0.008, 0.03, 4, top, false, false)
	b.color = LANTERN_ROOF
	b.add_cylinder(0.075, 0.02, 0.04, 6, top + Vector3(0.0, -0.04, 0.0), true, true)
	b.color = LANTERN_FRAME
	b.add_cylinder(0.07, 0.07, 0.022, 6, top + Vector3(0.0, -0.165, 0.0), true, true)
	for k: int in range(3):
		var a: float = TAU * float(k) / 3.0 + PI / 3.0          # 육각 꼭짓점 셋(60° · 180° · 300°)
		var c := Vector3(cos(a) * 0.064, 0.0, sin(a) * 0.064)
		rod(b, top + c + Vector3(0.0, -0.143, 0.0), top + c + Vector3(0.0, -0.04, 0.0), 0.012)
	return b


## 랜턴 가운데 약한 발광 구(두 번째 표면 — 그늘 없는 재질이라 어두운 곳에서도 밝게 보인다)
static func lantern_glow() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LANTERN_GLOW
	b.add_sphere(Vector3(0.042, 0.048, 0.042), 6, 3, LANTERN_HANG + Vector3(0.0, -0.092, 0.0))
	return b


## 연 날개(back): 주머니 위 등 양쪽에서 옆 · 위 · 뒤로 펼친 마름모(연 꼴) 판 2장 + 안쪽 노란 마름모 + 살 2개. 주머니(D3)·꼬리 깃발(x = 0)을 가리지 않는다
static func acc_kite() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var outer := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.11, 0.15), Vector2(0.0, 0.44), Vector2(-0.11, 0.15)])
	var inner := PackedVector2Array([Vector2(0.0, 0.08), Vector2(0.055, 0.155), Vector2(0.0, 0.3), Vector2(-0.055, 0.155)])
	for sx: float in [-1.0, 1.0]:
		var dir := Vector3(sx * 0.8, 0.55, 0.22).normalized()
		var side: Vector3 = Vector3.BACK.cross(dir).normalized()
		var normal: Vector3 = side.cross(dir).normalized()
		b.transform = Transform3D(Basis(side, dir, normal), Vector3(sx * 0.07, 0.09, -0.01))
		b.color = KITE_SKIN
		slab(b, outer, 0.014)
		b.color = KITE_PANEL
		slab(b, inner, 0.02)
		b.color = KITE_SPAR
		rod(b, Vector3(0.0, 0.02, 0.0), Vector3(0.0, 0.42, 0.0), 0.014)
		rod(b, Vector3(-0.1, 0.15, 0.0), Vector3(0.1, 0.15, 0.0), 0.012)
	b.transform = Transform3D.IDENTITY
	b.color = KITE_SPAR
	b.add_box(Vector3(0.2, 0.04, 0.04), Vector3(0.0, 0.09, -0.01))
	return b


## 블록바람 왕관(hat): 금빛 띠 + 띠 위에 마름모로 세운 작은 블록 5개(코딩 블록 색) + 앞 −Z로 튀어나온 보석(§7.6 ① 앞 요소 — D2).
## 블록은 앞 가운데를 비워 보석이 보이게(앞 = 각 −90°에서 36°씩 비킨 자리). 높이 ≈ 0.19 m(③)
static func hat_crown() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = CROWN_BAND
	b.add_cylinder(0.2, 0.19, 0.07, 10, Vector3(0.0, HAT_BASE_Y, 0.0), false, true, PI / 10.0)
	b.color = CROWN_BAND.darkened(0.15)
	b.add_cylinder(0.205, 0.205, 0.018, 10, Vector3(0.0, HAT_BASE_Y, 0.0), true, false, PI / 10.0)
	for k: int in range(5):
		var a: float = -PI * 0.5 + deg_to_rad(36.0) + TAU * float(k) / 5.0
		b.color = BlockStyles.fill_of(CROWN_BLOCKS[k])
		var at := Vector3(cos(a) * 0.17, HAT_BASE_Y + 0.105, sin(a) * 0.17)
		b.transform = Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, PI * 0.25), at)
		b.add_box(Vector3(0.075, 0.075, 0.075))
	b.transform = Transform3D.IDENTITY
	b.color = CROWN_GEM
	b.transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, HAT_BASE_Y + 0.04, -0.215))   # 원뿔 끝 = 앞(−Z)
	b.add_cylinder(0.045, 0.0, 0.07, 6, Vector3.ZERO, false, false)
	b.add_cylinder(0.045, 0.03, 0.02, 6, Vector3(0.0, -0.02, 0.0), false, true)
	b.transform = Transform3D.IDENTITY
	return b


## 탱글이 구름 친구(back — 원점 = 등 소켓, 모양은 왼 어깨 위 TANGLY_FLOAT에 떠 있다 · 둥실 움직임은 리그):
## core.rig.tangly 몸과 **같은 구름**(NpcParts.body("tangly") 덩어리 4개 · 같은 씨앗) × TANGLY_SCALE + 앞 눈 2
static func acc_tangly() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var s: float = TANGLY_SCALE
	var base: Vector3 = TANGLY_FLOAT - Vector3(0.0, 0.2 * s, 0.0)    # 구름 몸 원점(바닥) — 가운데 덩어리 중심이 TANGLY_FLOAT
	var cloud := LowPolyMeshBuilder.new()
	cloud.color = NpcParts.default_color(&"tangly")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	cloud.add_blob(Vector3(0.26, 0.2, 0.24), 7, 4, Vector3(0.0, 0.2, 0.0), 0.06, rng)
	cloud.add_blob(Vector3(0.16, 0.14, 0.15), 5, 3, Vector3(0.22, 0.14, 0.04), 0.06, rng)
	cloud.add_blob(Vector3(0.15, 0.13, 0.14), 5, 3, Vector3(-0.21, 0.15, 0.05), 0.06, rng)
	cloud.add_blob(Vector3(0.13, 0.12, 0.12), 5, 3, Vector3(0.05, 0.36, 0.06), 0.06, rng)
	var place := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), base)
	b.append_transformed(cloud, place)
	var d: Dictionary = NpcParts.dims(&"tangly")
	var eye: LowPolyMeshBuilder = _small_eye()
	for sx: float in [-1.0, 1.0]:
		var at := Vector3(sx * float(d["eye_dx"]), float(d["eye_y"]), float(d["front_z"]) + 0.01)
		b.append_transformed(eye, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), base + at * s))
	return b


## 탱글이 친구 눈(NPC 큰 눈 꼴을 낮은 면 수로 — 구름 친구 삼각형을 디자인 목표 안에)
static func _small_eye() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_EYE
	b.add_sphere(Vector3(0.045, 0.06, 0.024), 5, 3, Vector3.ZERO)
	b.color = LowPolyPalette.WHITE_SOFT
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(0.015, 0.022, -0.023))
	b.add_disc(0.014, 4, Vector3.ZERO, true)
	b.transform = Transform3D.IDENTITY
	return b


## 그늘 없는 두 번째 표면 빌더(GLOW_GENERATORS 밖 = null)
static func glow_builder(generator: StringName) -> LowPolyMeshBuilder:
	match generator:
		&"acc_lantern":
			return lantern_glow()
	return null


## 약한 발광 재질(정점 색, 그늘 없음 — 빛 계산 없이 제 색 그대로 = 어두운 별항구에서도 빛나 보인다. 공유 정점 색 재질 밖의 재질 하나)
static func make_glow_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


# ---------------------------------------------------------------- (P5-WB) 부품 도우미 — 숲·우주 생성기 · 액세서리가 쓴다

## 볼록 다각형 판(x-y 평면 점 — 반시계)을 z 두께로: 앞(−Z)·뒤(+Z) 면 + 옆 띠. 현재 변환·색 적용
static func slab(b: LowPolyMeshBuilder, pts: PackedVector2Array, thickness: float) -> void:
	var h: float = thickness * 0.5
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	for q: Vector2 in pts:
		front.append(Vector3(q.x, q.y, -h))
		back.append(Vector3(q.x, q.y, h))
	b.add_fan_facing(front, Vector3.FORWARD)
	b.add_fan_facing(back, Vector3.BACK)
	for i: int in range(pts.size()):
		var j: int = (i + 1) % pts.size()
		var e: Vector2 = pts[j] - pts[i]
		b.add_quad_facing([front[i], front[j], back[j], back[i]], Vector3(e.y, -e.x, 0.0))


## a → c를 잇는 네모 막대(굵기 thick) — 줄·살·다리. 현재 변환 위에 얹는다
static func rod(b: LowPolyMeshBuilder, a: Vector3, c: Vector3, thick: float) -> void:
	var d: Vector3 = c - a
	var length: float = d.length()
	if length < 0.0001:
		return
	var z: Vector3 = d / length
	var up: Vector3 = Vector3.UP if absf(z.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x: Vector3 = up.cross(z).normalized()
	var y: Vector3 = z.cross(x)
	var prev: Transform3D = b.transform
	b.transform = prev * Transform3D(Basis(x, y, z), (a + c) * 0.5)
	b.add_box(Vector3(thick, thick, length))
	b.transform = prev


## 반구(radii, 가운데 c) 표면의 점(꼭대기에서 φ 비율 0~1 · 둘레 각 θ)에 작은 납작한 점(반지름 s)을 표면 법선 쪽으로 붙인다 — 버섯 점
static func spot_on_dome(b: LowPolyMeshBuilder, radii: Vector3, c: Vector3, phi_ratio: float, theta: float, s: float) -> void:
	var phi: float = phi_ratio * PI * 0.5
	var q := Vector3(sin(phi) * cos(theta) * radii.x, cos(phi) * radii.y, sin(phi) * sin(theta) * radii.z)
	var n := Vector3(q.x / (radii.x * radii.x), q.y / (radii.y * radii.y), q.z / (radii.z * radii.z)).normalized()
	var saved: Transform3D = b.transform
	b.transform = saved * Transform3D(Basis(Quaternion(Vector3.UP, n)), c + q - n * 0.008)
	b.add_dome(Vector3(s, s * 0.4, s), 5, 1, Vector3.ZERO, false)
	b.transform = saved


## x-y 평면 톱니바퀴(앞 −Z를 본다): 이 끝 반지름 tip, 뿌리 root, 이 teeth, 두께 thick, 가운데 center(이 하나가 위를 본다). 현재 변환·색 적용
static func gear_xy(b: LowPolyMeshBuilder, tip: float, root: float, teeth: int, thick: float, center: Vector3) -> void:
	var profile := PackedVector2Array()
	var pitch: float = TAU / float(teeth)
	for t: int in range(teeth):
		var a: float = pitch * float(t) + PI * 0.5
		profile.append(Vector2(cos(a - pitch * 0.3), sin(a - pitch * 0.3)) * root)
		profile.append(Vector2(cos(a - pitch * 0.16), sin(a - pitch * 0.16)) * tip)
		profile.append(Vector2(cos(a + pitch * 0.16), sin(a + pitch * 0.16)) * tip)
		profile.append(Vector2(cos(a + pitch * 0.3), sin(a + pitch * 0.3)) * root)
	var hz: float = thick * 0.5
	var n: int = profile.size()
	for i: int in range(n):
		var j: int = (i + 1) % n
		var pa := center + Vector3(profile[i].x, profile[i].y, 0.0)
		var pc := center + Vector3(profile[j].x, profile[j].y, 0.0)
		b.add_triangle_facing(center + Vector3(0.0, 0.0, -hz), pa + Vector3(0.0, 0.0, -hz), pc + Vector3(0.0, 0.0, -hz), Vector3.FORWARD)
		b.add_triangle_facing(center + Vector3(0.0, 0.0, hz), pa + Vector3(0.0, 0.0, hz), pc + Vector3(0.0, 0.0, hz), Vector3.BACK)
		var e: Vector2 = profile[j] - profile[i]
		b.add_quad_facing([pa + Vector3(0.0, 0.0, -hz), pc + Vector3(0.0, 0.0, -hz), pc + Vector3(0.0, 0.0, hz), pa + Vector3(0.0, 0.0, hz)],
				Vector3(e.y, -e.x, 0.0))


# ---------------------------------------------------------------- 부품 도우미(리그 부품 생성기도 쓴다)

## 앞으로 튀어나온 반원 챙: 폭 width, 앞으로 depth, 두께 thick, 챙 뿌리 z = z_back(보통 모자 앞면), 바닥 y0
static func brim(b: LowPolyMeshBuilder, width: float, depth: float, thick: float, z_back: float, y0: float, segments: int) -> void:
	var arc := PackedVector3Array()
	var n: int = maxi(segments, 2)
	for i: int in range(n + 1):
		var a: float = PI * float(i) / float(n)
		arc.append(Vector3(cos(a) * width * 0.5, y0, z_back - sin(a) * depth))
	var up := Vector3(0.0, thick, 0.0)
	var top := PackedVector3Array()
	for q: Vector3 in arc:
		top.append(q + up)
	b.add_fan_facing(top, Vector3.UP)
	b.add_fan_facing(arc, Vector3.DOWN)
	for i: int in range(n):
		var out: Vector3 = (arc[i] + arc[i + 1]) * 0.5 - Vector3(0.0, y0, z_back)
		b.add_quad_facing([arc[i], arc[i + 1], top[i + 1], top[i]], out)
	b.add_quad_facing([arc[n], arc[0], top[0], top[n]], Vector3.BACK)


## 모서리 깎은 직사각형(반폭 half.x·반깊이 half.y, 깎기 chamfer)을 감싸는 띠: 높이 height, 두께 thick, 중심 높이 y.
## 바깥 벽·윗면·아랫면(안쪽 벽은 몸에 가려 생략) = 삼각형 48
static func octagon_band(b: LowPolyMeshBuilder, half: Vector2, chamfer: float, height: float, thick: float, y: float) -> void:
	var inner := _octagon(half, chamfer)
	var outer := _octagon(half + Vector2(thick, thick), chamfer + thick * 0.4)
	var lo: float = y - height * 0.5
	var hi: float = y + height * 0.5
	for i: int in range(8):
		var j: int = (i + 1) % 8
		var out := Vector3((outer[i].x + outer[j].x) * 0.5, 0.0, (outer[i].y + outer[j].y) * 0.5)
		var oi_lo := Vector3(outer[i].x, lo, outer[i].y)
		var oj_lo := Vector3(outer[j].x, lo, outer[j].y)
		var oi_hi := Vector3(outer[i].x, hi, outer[i].y)
		var oj_hi := Vector3(outer[j].x, hi, outer[j].y)
		var ii_lo := Vector3(inner[i].x, lo, inner[i].y)
		var ij_lo := Vector3(inner[j].x, lo, inner[j].y)
		var ii_hi := Vector3(inner[i].x, hi, inner[i].y)
		var ij_hi := Vector3(inner[j].x, hi, inner[j].y)
		b.add_quad_facing([oi_lo, oj_lo, oj_hi, oi_hi], out)
		b.add_quad_facing([ii_hi, ij_hi, oj_hi, oi_hi], Vector3.UP)
		b.add_quad_facing([ii_lo, oi_lo, oj_lo, ij_lo], Vector3.DOWN)


## (P6-AR) 위아래 단면이 다른 8각 띠(아래로 좁아지는 둥근 몸 — 조끼): 아래 단면 half_lo·깎기 c_lo(높이 lo) → 위 half_hi·c_hi(높이 hi), 두께 thick.
## 바깥 벽·윗면·아랫면(안쪽 벽은 몸에 가려 생략) = 삼각형 48
static func tapered_band(b: LowPolyMeshBuilder, half_lo: Vector2, half_hi: Vector2, c_lo: float, c_hi: float, lo: float, hi: float,
		thick: float) -> void:
	var in_lo := _octagon(half_lo, c_lo)
	var in_hi := _octagon(half_hi, c_hi)
	var out_lo := _octagon(half_lo + Vector2(thick, thick), c_lo + thick * 0.4)
	var out_hi := _octagon(half_hi + Vector2(thick, thick), c_hi + thick * 0.4)
	for i: int in range(8):
		var j: int = (i + 1) % 8
		var out := Vector3((out_hi[i].x + out_hi[j].x) * 0.5, 0.0, (out_hi[i].y + out_hi[j].y) * 0.5)
		var oi_lo := Vector3(out_lo[i].x, lo, out_lo[i].y)
		var oj_lo := Vector3(out_lo[j].x, lo, out_lo[j].y)
		var oi_hi := Vector3(out_hi[i].x, hi, out_hi[i].y)
		var oj_hi := Vector3(out_hi[j].x, hi, out_hi[j].y)
		b.add_quad_facing([oi_lo, oj_lo, oj_hi, oi_hi], out)
		b.add_quad_facing([Vector3(in_hi[i].x, hi, in_hi[i].y), Vector3(in_hi[j].x, hi, in_hi[j].y), oj_hi, oi_hi], Vector3.UP)
		b.add_quad_facing([Vector3(in_lo[i].x, lo, in_lo[i].y), oi_lo, oj_lo, Vector3(in_lo[j].x, lo, in_lo[j].y)], Vector3.DOWN)


static func _octagon(half: Vector2, c: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(half.x, -half.y + c), Vector2(half.x, half.y - c), Vector2(half.x - c, half.y),
			Vector2(-half.x + c, half.y), Vector2(-half.x, half.y - c), Vector2(-half.x, -half.y + c),
			Vector2(-half.x + c, -half.y), Vector2(half.x - c, -half.y)])


## 다섯 꼭지 별(납작한 판, 두께 depth) — 배지·반짝임. xf로 놓는다(기본 평면 x-z, 법선 +Y)
static func star(b: LowPolyMeshBuilder, radius: float, depth: float, xf: Transform3D) -> void:
	var saved: Transform3D = b.transform
	b.transform = xf
	var pts := PackedVector3Array()
	for i: int in range(10):
		var a: float = TAU * float(i) / 10.0 - PI * 0.5
		var r: float = radius if i % 2 == 0 else radius * 0.45
		pts.append(Vector3(cos(a) * r, 0.0, sin(a) * r))
	var c_top := Vector3(0.0, depth * 0.5, 0.0)
	var c_bot := Vector3(0.0, -depth * 0.5, 0.0)
	for i: int in range(10):
		var j: int = (i + 1) % 10
		b.add_triangle_facing(c_top, pts[i], pts[j], Vector3.UP + (pts[i] + pts[j]) * 0.5)
		b.add_triangle_facing(c_bot, pts[j], pts[i], Vector3.DOWN + (pts[i] + pts[j]) * 0.5)
	b.transform = saved
