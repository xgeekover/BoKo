class_name LowPolyForest
extends RefCounted
## 숲 월드 상징 소품 생성기(P5-WB — GAME_DESIGN §9.8 Core 0.2.0 자산 키 표 "신비의 숲섬 상징 소품 8"): 거대 버섯(둥근 · 납작한 · 기운 갓,
## 크기 = 키) · 작은 버섯 무더기(배치 3) · 반딧불 등불(꺼짐 · 켜짐) · 안개 덩어리(배치 3, 크기 = 반지름) · 거북 바위(올라선다) · 덩굴 아치(지나간다) ·
## 갈림길 표지(화살표 판 둘) · 쓰러진 통나무(크기 = 길이). 자산 키 = `core.mesh.<생성기 이름>`(core/data/assets/asset_keys.json — 이 파일과 같은 커밋).
## 색(§9.8 "색"): 월드 팔레트 6색을 역할로 — 이끼·윗면 = tile_top, 흙·나무·받침 = tile_side(계산색 trunk·wood·rock), 등불 빛 = accent,
##   안개 = fog. 팔레트 밖 색은 숲 월드 파일 1.1절 "보조" 값을 아래 상수로(버섯 갓 · 반딧불 · 시냇물). 글자·숫자는 그리지 않는다.
## 꼴(§9.8 "꼴 규칙"): 플랫 셰이딩 · 정점 색(재질 하나 공유) · 앞 = −Z · 원점 = 바닥 가운데 · 모양 번호 = 결정적 변형(SHAPE_COUNT 밖 = 0) ·
##   크기 인수 = ProceduralAssetLibrary.SIZED(버섯 키 · 안개 반지름 · 통나무 길이). 생성기 파일 꼴 = LowPolyFactory(P5-WA)와 같다.
## 무섭지 않게(REQ-SAFE-802 · A-9): 뾰족한 가지 · 눈 달린 나무 · 어두운 덩어리 없음 — 둥근 갓 · 밝은 안개 · 꽃 달린 덩굴.
## 독자 IP(§9.8): 거대 버섯은 광장 **둘레** 소품(한가운데 무리 금지 — 배치는 C3 몫, 생성기는 한 그루씩) · 거북 바위는 이끼 무늬 바위(눈 없음).

# --- 보조색(숲 월드 파일 1.1절) ---
const MUSHROOM: Color = Color("#E46F9C")       # 버섯 갓
const FIREFLY: Color = Color("#FFF3A3")        # 반딧불 · 반딧불 열매
const WATER: Color = Color("#5FC8E0")          # 시냇물

## 생성기 → 모양 수(모양 번호 0 … n−1, 그 밖 = 0). ProceduralAssetLibrary.builder가 이 표로 이 파일에 넘긴다
const SHAPE_COUNT: Dictionary = {
	&"forest_mushroom_giant": 3, &"forest_mushroom_cluster": 3, &"forest_firefly_lantern": 2, &"forest_fog_bank": 3,
	&"forest_turtle_rock": 1, &"forest_vine_arch": 1, &"forest_signpost": 1, &"forest_log": 1,
}

# --- 거대 버섯 ---
const MUSHROOM_DEFAULT_HEIGHT: float = 2.4
## 갓 아랫면 높이 = 키 × 이 값(둥근·기운 갓). 기본 키 2.4 m에서 1.54 m — 보코 키(1.2 m)보다 높아 갓 밑으로 걸어 들어간다(충돌 = 밑동 원기둥)
const MUSHROOM_CAP_UNDER: float = 0.64
const MUSHROOM_FLAT_UNDER: float = 0.78        # 납작한 갓은 더 높이 — 넓은 탁자처럼
const MUSHROOM_STEM_RADIUS: float = 0.085      # 줄기 반지름 = 키 × 이 값
const MUSHROOM_TILT_DEG: float = 12.0          # 기운 갓(모양 2) — 낮은 쪽 갓 끝도 보코 키 + 0.1 m 위(기본 키)
# --- 반딧불 등불 ---
const LANTERN_HOOK_Z: float = -0.26            # 등불이 매달린 자리(기둥 앞 −Z)
const LANTERN_JAR_BOTTOM: float = 0.64
const LANTERN_JAR_HEIGHT: float = 0.2
# --- 안개 덩어리 ---
const FOG_DEFAULT_RADIUS: float = 4.0
## 안개 키(반지름 × 0.72, 이 범위로 자름) — 점프한 보코(1.2 + 1.1 m)보다 높아 넘어가지 못한다
const FOG_MIN_HEIGHT: float = 2.6
const FOG_MAX_HEIGHT: float = 6.5
# --- 거북 바위 ---
const TURTLE_SHELL: Vector3 = Vector3(1.55, 1.0, 1.85)   # 등딱지 반지름(x · 높이 · z)
const TURTLE_SHELL_Z: float = 0.15
const TURTLE_HEAD: Vector3 = Vector3(0.0, 0.44, -1.85)   # 머리 돌(앞 디딤돌) 가운데 — 윗면 약 0.86 m(점프로 닿고 등딱지로 이어진다)
# --- 덩굴 아치 ---
const ARCH_PILLAR_X: float = 1.15
const ARCH_PILLAR_RADIUS: float = 0.24
const ARCH_SPRING_Y: float = 1.65              # 아치 반원 가운데 높이
const ARCH_RADIUS: float = 1.15
const ARCH_THICK: float = 0.3
# --- 통나무 ---
const LOG_DEFAULT_LENGTH: float = 3.0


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
		&"forest_mushroom_giant": return mushroom_giant(p, shape, size)
		&"forest_mushroom_cluster": return mushroom_cluster(p, shape)
		&"forest_firefly_lantern": return firefly_lantern(p, shape)
		&"forest_fog_bank": return fog_bank(p, shape, size)
		&"forest_turtle_rock": return turtle_rock(p, shape)
		&"forest_vine_arch": return vine_arch(p, shape)
		&"forest_signpost": return signpost(p, shape)
		&"forest_log": return fallen_log(p, shape, size)
	return null


## 버섯 줄기 색(팔레트 밖 흰빛을 안개 쪽으로 — 월드 분위기를 따른다)
static func stem_color(p: LowPolyPalette) -> Color:
	return LowPolyPalette.WHITE_SOFT.lerp(p.fog, 0.3)


## 갓 아랫면 높이(m) — 크기 인수 = 키(0 = 기본). 시험·배치 계산용
static func mushroom_cap_under(shape: int, height: float) -> float:
	var h: float = height if height > 0.0 else MUSHROOM_DEFAULT_HEIGHT
	return h * (MUSHROOM_FLAT_UNDER if shape == 1 else MUSHROOM_CAP_UNDER)


## 안개 덩어리 키(m) — 크기 인수 = 반지름(0 = 기본)
static func fog_height(radius: float) -> float:
	var r: float = radius if radius > 0.0 else FOG_DEFAULT_RADIUS
	return clampf(r * 0.72, FOG_MIN_HEIGHT, FOG_MAX_HEIGHT)


# ================================================================================================ 거대 버섯
## 거대 버섯(버섯 광장 둘레): 이끼 깃(tile_top) + 넓게 퍼진 밑동 + 위로 조금 가늘어지는 줄기(결) + 턱받이 치마 + 갓(테 + 반구 — 위로 갈수록 밝다) + 아랫면 주름(밝고 어두운 부채) + 흰 점.
## 모양 0 = 둥근 갓 · 1 = 납작하고 넓은 갓(더 높이) · 2 = 둥근 갓을 옆(+X)으로 기울임. size = 키(m, 기본 MUSHROOM_DEFAULT_HEIGHT)
static func mushroom_giant(p: LowPolyPalette, shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var h: float = size if size > 0.0 else MUSHROOM_DEFAULT_HEIGHT
	var b := LowPolyMeshBuilder.new()
	var rs: float = h * MUSHROOM_STEM_RADIUS
	var under: float = mushroom_cap_under(shape, h)
	var flare_h: float = h * 0.09
	var stem: Color = stem_color(p)
	b.color = p.tile_top
	b.add_cylinder(rs * 1.75, rs * 1.55, 0.06, 8, Vector3.ZERO, true, true, PI / 8.0)
	b.color = stem.darkened(0.08)
	b.add_cylinder(rs * 1.45, rs, flare_h, 8, Vector3(0.0, 0.06, 0.0), false, false, PI / 8.0)
	b.color = stem
	var from: int = b.vertex_count()
	b.add_cylinder(rs, rs * 0.82, under - flare_h - 0.06 + 0.04, 8, Vector3(0.0, 0.06 + flare_h, 0.0), false, false, PI / 8.0)
	b.grade_height(from, 0.06, under, Color(0.86, 0.84, 0.94), Color.WHITE)
	# 턱받이 치마(갓 바로 밑, 줄기를 두른 얇은 고깔 — 밑동 충돌 원 안쪽)
	b.color = stem.lightened(0.18)
	b.add_cylinder(rs * 1.62, rs * 0.86, h * 0.055, 8, Vector3(0.0, under - h * 0.12, 0.0), false, false, PI / 8.0)
	b.color = stem.darkened(0.16)
	b.add_fan_facing(_ring_at(rs * 1.62, 8, under - h * 0.12, PI / 8.0), Vector3.DOWN)
	var cap_r: float = h * (0.5 if shape == 1 else 0.42)
	var cap_h: float = h * (0.16 if shape == 1 else 0.32)
	var rim: float = h * 0.04
	if shape == 2:
		b.transform = Transform3D(Basis(Vector3.BACK, deg_to_rad(-MUSHROOM_TILT_DEG)), Vector3(0.0, under, 0.0)) \
				* Transform3D(Basis.IDENTITY, Vector3(0.0, -under, 0.0))
	var cap_col: Color = MUSHROOM if shape == 0 else (MUSHROOM.lightened(0.1) if shape == 1 else MUSHROOM.darkened(0.06))
	_cap(b, cap_col, cap_r, cap_h, rim, under, 12, 3)
	b.color = LowPolyPalette.WHITE_SOFT
	var spots: Array[Vector3] = [Vector3(0.10, 0.6, 0.15), Vector3(0.52, 0.3, 0.13), Vector3(0.66, 1.35, 0.09), Vector3(0.58, 2.3, 0.14), Vector3(0.78, 3.1, 0.08), Vector3(0.50, 3.9, 0.10),
			Vector3(0.70, 4.75, 0.13), Vector3(0.46, 5.6, 0.08)]
	for s: Vector3 in spots:
		LowPolyCosmetics.spot_on_dome(b, Vector3(cap_r, cap_h, cap_r), Vector3(0.0, under + rim, 0.0), s.x, s.y + 0.4 * float(shape), cap_r * s.z)
	b.transform = Transform3D.IDENTITY
	return b


## 갓 = 테(세운 띠) + 반구(꼭대기 줄은 밝게) + 아랫면 주름(아래를 보는 부채 — 한 장 건너 어둡다). 현재 변환 적용
static func _cap(b: LowPolyMeshBuilder, col: Color, r: float, hgt: float, rim: float, under: float, radial: int, rings: int) -> void:
	b.color = col.darkened(0.12)
	b.add_cylinder(r, r * 0.985, rim, radial, Vector3(0.0, under, 0.0), false, false)
	b.color = col
	b.add_dome(Vector3(r * 0.985, hgt, r * 0.985), radial, rings, Vector3(0.0, under + rim, 0.0), false)
	var steps: int = radial * 2
	for i: int in range(steps):
		var a0: float = TAU * float(i) / float(steps)
		var a1: float = TAU * float(i + 1) / float(steps)
		# 주름 끝은 갓 테(radial각형) 변 위에 — 홀수 점은 이웃 꼭짓점의 가운데
		var p0: Vector3 = _on_polygon(a0, i, r, radial, under)
		var p1: Vector3 = _on_polygon(a1, i + 1, r, radial, under)
		b.color = col.lightened(0.35) if i % 2 == 0 else col.lightened(0.12)
		b.add_triangle_facing(Vector3(0.0, under, 0.0), p0, p1, Vector3.DOWN)


# ================================================================================================ 작은 버섯 무더기
## 작은 버섯 무더기(길가 — 충돌 없음, 품질 밀도 흩뿌림): 이끼 자리(tile_top) + 작은 버섯 3~4(줄기 + 갓 + 주름). 모양 0·1·2 = 서로 다른 배치(결정적)
static func mushroom_cluster(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	# [x, z, 키, 갓 반지름, 기울기(도), 갓 색 번호]
	var sets: Array = [
		[[0.0, 0.0, 0.5, 0.19, 0.0, 0], [0.24, 0.16, 0.32, 0.14, 10.0, 1], [-0.2, 0.18, 0.24, 0.11, -12.0, 2]],
		[[-0.12, -0.05, 0.44, 0.17, -6.0, 1], [0.2, -0.12, 0.36, 0.15, 8.0, 0], [0.06, 0.24, 0.26, 0.12, 0.0, 2],
				[-0.26, 0.2, 0.2, 0.1, -14.0, 0]],
		[[0.05, 0.02, 0.56, 0.2, 4.0, 2], [-0.24, -0.1, 0.3, 0.13, -18.0, 0], [0.26, 0.14, 0.22, 0.11, 16.0, 1],
				[-0.06, 0.28, 0.16, 0.09, 0.0, 0]],
	]
	var caps: Array[Color] = [MUSHROOM, p.accent, MUSHROOM.lightened(0.2)]
	b.color = p.tile_top.darkened(0.05)
	var patch := PackedVector3Array()
	for i: int in range(6):
		var a: float = TAU * float(i) / 6.0
		patch.append(Vector3(cos(a) * 0.46, 0.012, sin(a) * 0.46))
	b.add_fan_facing(patch, Vector3.UP)
	# 이끼 자리 옆 테두리(땅에 닿는 아래 가장자리 — 발자국 = 이끼 자리)
	var low := PackedVector3Array()
	for i: int in range(6):
		var a: float = TAU * float(i) / 6.0
		low.append(Vector3(cos(a) * 0.5, 0.0, sin(a) * 0.5))
	for i: int in range(6):
		var j: int = (i + 1) % 6
		b.add_quad_facing([low[i], low[j], patch[j], patch[i]], (low[i] + low[j]) * 0.5 + Vector3(0.0, 0.4, 0.0))
	for m: Array in sets[clampi(shape, 0, 2)]:
		var x: float = float(m[0])
		var z: float = float(m[1])
		var hm: float = float(m[2])
		var cr: float = float(m[3])
		var tilt: float = deg_to_rad(float(m[4]))
		# 기운 줄기의 밑 고리가 땅 밑으로 내려가지 않게 그만큼 올린다(원점 = 바닥 — 맨 아래는 이끼 자리 가장자리)
		var lift: float = cr * 0.32 * absf(sin(tilt)) + 0.002
		b.transform = Transform3D(Basis(Vector3.BACK, -tilt), Vector3(x, lift, z))
		b.color = stem_color(p)
		b.add_cylinder(cr * 0.32, cr * 0.26, hm * 0.72, 5, Vector3.ZERO, false, false)
		var col: Color = caps[int(m[5])]
		b.color = col
		b.add_dome(Vector3(cr, hm * 0.3, cr), 6, 2, Vector3(0.0, hm * 0.7, 0.0), false)
		b.color = col.lightened(0.35)
		var ring := PackedVector3Array()
		for i: int in range(6):
			var a: float = TAU * float(i) / 6.0
			ring.append(Vector3(cos(a) * cr, hm * 0.7, sin(a) * cr))
		b.add_fan_facing(ring, Vector3.DOWN)
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 반딧불 등불
## 반딧불 등불(미션마다 켜짐 — 0은 `hidden_when`): 그루터기 받침 + 나무 기둥 + 앞(−Z)으로 굽은 고리 + 손잡이에 매달린 유리병 + 둥근 뚜껑.
## 모양 0 = 꺼짐: 뚜껑이 병 위에 닫혀 있고 병이 흐리다 · 모양 1 = 켜짐: 뚜껑이 뒤로 젖혀 열리고 병 위로 빛 구(accent)와 반딧불 둘이 떠오른다
## (색만이 아니라 모양으로도 — §9.3 5). 예산 = hub_rock
static func firefly_lantern(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var on: bool = shape == 1
	var post_top: float = 1.12
	b.color = p.trunk()
	b.add_cylinder(0.17, 0.15, 0.12, 5, Vector3.ZERO, true, true)
	b.color = p.wood()
	b.add_cylinder(0.045, 0.04, post_top - 0.12, 5, Vector3(0.0, 0.12, 0.0), false, false)
	var hook_end := Vector3(0.0, post_top - 0.02, LANTERN_HOOK_Z)
	LowPolyCosmetics.rod(b, Vector3(0.0, post_top - 0.04, 0.02), hook_end, 0.06)
	var jar_top: float = LANTERN_JAR_BOTTOM + LANTERN_JAR_HEIGHT
	var lid_h: float = 0.06
	b.color = p.trunk()
	for sx: float in [-1.0, 1.0]:
		LowPolyCosmetics.rod(b, hook_end, Vector3(sx * 0.11, jar_top + 0.01, LANTERN_HOOK_Z), 0.025)    # 손잡이(병 양옆 — 빛 구가 사이로 오른다)
	b.color = FIREFLY.lerp(p.accent, 0.3) if on else p.tile_side.lightened(0.3)
	b.add_cylinder(0.11, 0.12, LANTERN_JAR_HEIGHT, 6, Vector3(0.0, LANTERN_JAR_BOTTOM, LANTERN_HOOK_Z), true, false)
	b.color = p.tile_top.darkened(0.12)
	if on:
		# 뒤(+Z) 가장자리 경첩으로 110° 젖힌 뚜껑
		b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(110.0)), Vector3(0.0, jar_top, LANTERN_HOOK_Z + 0.12)) \
				* Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.12))
	b.add_cylinder(0.13, 0.1, lid_h, 6, Vector3(0.0, 0.0 if on else jar_top, 0.0 if on else LANTERN_HOOK_Z), true, true)
	b.transform = Transform3D.IDENTITY
	if on:
		b.color = p.accent
		b.add_sphere(Vector3(0.1, 0.1, 0.1), 6, 3, Vector3(0.0, jar_top + 0.08, LANTERN_HOOK_Z))
		b.color = FIREFLY
		for d: Vector3 in [Vector3(0.17, jar_top + 0.2, LANTERN_HOOK_Z - 0.04), Vector3(-0.14, jar_top + 0.28, LANTERN_HOOK_Z + 0.03)]:
			b.add_sphere(Vector3(0.03, 0.03, 0.03), 4, 2, d)
	return b


# ================================================================================================ 안개 덩어리
## 안개 덩어리(미션마다 한 구역씩 걷힘 = 덩어리마다 `hidden_when`): 뭉게구름처럼 — 바닥이 평평한 몸 덩어리 + 땅에 닿는 둘레 뭉게(바깥으로 불룩 —
## 볼록 껍질 충돌의 옆면이 곧거나 바깥으로 기울어 점프로 올라서지 못한다) + 위 뭉게 + 꼭대기 뭉게. 불투명(반투명 없음 — §9.8), 색 = fog에서 흰빛
## 쪽으로(위가 밝다 — 바위가 아니라 안개로 읽히게 법선도 위로 눕힌다). 키 = fog_height(반지름) ≥ FOG_MIN_HEIGHT(점프한 보코보다 높다). 좁고 높은 기둥 무리(유령처럼 읽힘)가 되지 않게 위가 둥글게 뭉친다.
## 모양 0 = 둥근 언덕 · 1 = 옆(X)으로 긴 둑 · 2 = 봉우리 둘. size = 반지름(m, 기본 FOG_DEFAULT_RADIUS — 가장 먼 꼭짓점이 이 원 안)
static func fog_bank(p: LowPolyPalette, shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var r: float = size if size > 0.0 else FOG_DEFAULT_RADIUS
	var h: float = fog_height(r)
	var rng := _rng(4101, shape)
	var b := LowPolyMeshBuilder.new()
	# 몸(바닥 평평한 반구) [x, z, 반지름 x(× r), 반지름 z(× r), 키(× h)]
	var body: Array[Array] = []
	# 뭉게(구) [x(× r), 가운데 높이(× h), z(× r), 가로 반지름(× r), 세로 반지름(× h)] — 둘레 뭉게는 가운데 높이 = 세로 반지름(맨 아래 = 땅)
	var puffs: Array[Array] = []
	match shape:
		1:
			body.append([0.0, 0.0, 0.72, 0.3, 0.55])
			for k: int in range(5):
				var vr: float = 0.3 + 0.03 * float(k % 2)
				puffs.append([lerpf(-0.62, 0.62, float(k) / 4.0), vr, 0.0, 0.3, vr])
			for k2: int in range(4):
				puffs.append([lerpf(-0.45, 0.45, float(k2) / 3.0), 0.62 + 0.06 * float(k2 % 2), 0.04 * (1.0 if k2 % 2 == 0 else -1.0), 0.22, 0.22])
			puffs.append([0.05, 0.84, 0.0, 0.24, 0.16])
		2:
			body.append([-0.35, 0.0, 0.45, 0.45, 0.55])
			body.append([0.38, 0.03, 0.42, 0.42, 0.45])
			for k3: int in range(7):
				var a3: float = TAU * float(k3) / 7.0 + 0.2
				puffs.append([cos(a3) * 0.62, 0.28, sin(a3) * 0.62, 0.3, 0.28])
			puffs.append([-0.35, 0.62, 0.05, 0.28, 0.22])
			puffs.append([0.38, 0.55, -0.05, 0.26, 0.2])
			puffs.append([-0.38, 0.84, 0.0, 0.22, 0.16])
		_:
			body.append([0.0, 0.0, 0.7, 0.7, 0.55])
			for k4: int in range(6):
				var a4: float = TAU * float(k4) / 6.0 + 0.3
				puffs.append([cos(a4) * 0.62, 0.3, sin(a4) * 0.62, 0.32, 0.3])
			for k5: int in range(5):
				var a5: float = TAU * float(k5) / 5.0 + 0.8
				puffs.append([cos(a5) * 0.33, 0.6 + 0.04 * float(k5 % 2), sin(a5) * 0.33, 0.27, 0.24])
			puffs.append([0.0, 0.82, 0.0, 0.28, 0.18])
	b.color = p.fog
	for k6: int in range(body.size()):
		var d: Array = body[k6]
		b.add_dome(Vector3(float(d[2]) * r, float(d[4]) * h, float(d[3]) * r), 10, 3, Vector3(float(d[0]) * r, 0.0, float(d[1]) * r), true)
	var last: int = puffs.size() - 1
	for k7: int in range(puffs.size()):
		var q: Array = puffs[k7]
		var grow: float = 1.0 if k7 == last else 1.0 + rng.randf_range(-0.05, 0.05)    # 꼭대기 뭉게는 그대로(맨 위 = 키)
		var wide: float = float(q[3]) * r * grow * 0.985          # 면을 늘린 만큼 살짝 줄여 막는 자리(볼록 껍질)를 처음 크기에 맞춘다
		var radii := Vector3(wide, float(q[4]) * h, wide)
		var at := Vector3(float(q[0]) * r, float(q[1]) * h, float(q[2]) * r)
		var from: int = b.vertex_count()
		b.add_sphere(radii, 9, 6, at, rng.randf_range(0.0, 0.6))
		# 뭉게마다 아래 = fog, 위 = 흰빛 쪽(높은 뭉게일수록 더) — 사이 색만 쓴다
		var bright: float = lerpf(0.34, 0.50, clampf(float(q[1]) * 1.15, 0.0, 1.0))
		LowPolyKit.paint_height(b, from, at.y - radii.y * 0.75, at.y + radii.y * 0.7, p.fog, p.fog.lerp(LowPolyPalette.WHITE_SOFT, bright))
	b.soften_normals(0, Vector3.UP, 0.42)
	return b


# ================================================================================================ 거북 바위
## 거북 바위(모스 — 올라설 수 있음, 충돌 = 삼각형 그대로): 넓고 낮은 등딱지 바위(윗면 TURTLE_SHELL.y — 점프로 닿는 높이, 위는 완만해 선다) +
## 이끼 판(tile_top — 등딱지 무늬, 밝은 테) + 앞(−Z) 머리 돌(디딤돌 — 땅 → 머리 → 등) + 발 돌 넷 + 짧은 꼬리 돌. 눈·얼굴 없음(바위 — NPC 모스와 다르게).
## (D-193) 걷는 모양은 그대로 — 색(아래 그늘 · 줄마다 다른 돌빛 · 윗면 이끼)과 판 무늬만 더했다
static func turtle_rock(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var shell_c := Vector3(0.0, 0.0, TURTLE_SHELL_Z)
	b.color = p.rock()
	b.add_dome(TURTLE_SHELL, 10, 3, shell_c, true)
	b.color = p.tile_top
	var plates: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(0.42, 0.0), Vector2(0.42, 1.26), Vector2(0.42, 2.52), Vector2(0.42, 3.77),
			Vector2(0.42, 5.03)]
	for k: int in range(plates.size()):
		var pl: Vector2 = plates[k]
		var phi: float = pl.x * PI * 0.5
		var q := Vector3(sin(phi) * cos(pl.y) * TURTLE_SHELL.x, cos(phi) * TURTLE_SHELL.y, sin(phi) * sin(pl.y) * TURTLE_SHELL.z)
		var n := Vector3(q.x / (TURTLE_SHELL.x * TURTLE_SHELL.x), q.y / (TURTLE_SHELL.y * TURTLE_SHELL.y),
				q.z / (TURTLE_SHELL.z * TURTLE_SHELL.z)).normalized()
		b.transform = Transform3D(Basis(Quaternion(Vector3.UP, n)), shell_c + q - n * 0.03)
		b.color = p.tile_top if k % 2 == 0 else p.tile_top.darkened(0.1)
		var r0: float = 0.36 if k == 0 else 0.3
		b.add_cylinder(r0, r0 - 0.03, 0.07, 6, Vector3.ZERO, false, true)
		b.color = p.tile_top.lightened(0.16)                                 # 판 가운데 밝은 이끼 + 꽃 하나
		b.add_fan_facing(_ring_at(r0 * 0.62, 6, 0.073, 0.0), Vector3.UP)
		b.color = p.accent if k % 2 == 1 else MUSHROOM.lightened(0.2)
		b.add_fan_facing(_ring_at(0.05, 5, 0.077, 0.4 * float(k)), Vector3.UP)
	b.transform = Transform3D.IDENTITY
	var rng := _rng(4201, 0)
	var from: int = b.vertex_count()
	b.color = p.rock().lightened(0.06)
	b.add_blob(Vector3(0.52, 0.42, 0.55), 8, 4, TURTLE_HEAD, 0.06, rng)
	b.color = p.rock().darkened(0.08)
	for f: Vector3 in [Vector3(-1.3, 0.0, -0.85), Vector3(1.3, 0.0, -0.85), Vector3(-1.2, 0.0, 1.25), Vector3(1.2, 0.0, 1.25)]:
		b.add_dome(Vector3(0.45, 0.22, 0.32), 6, 2, f, true)
	LowPolyKit.dust(b, from, Vector3.UP, 0.86, p.tile_top.lightened(0.05), 0.72)
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.2, TURTLE_SHELL_Z + TURTLE_SHELL.z - 0.15))
	b.color = p.rock().darkened(0.08)
	b.add_cylinder(0.2, 0.0, 0.45, 6, Vector3.ZERO, true, false)
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 덩굴 아치
## 덩굴 아치(쌍둥이 갈림길·정거장 앞 — 지나갈 수 있는 입구, 충돌 = 삼각형 그대로): 나무 기둥 둘(밑동 이끼) + 반원 아치(덩굴 줄기) + 기둥을 감는 덩굴 · 잎 +
## 빽빽한 잎(foliage 세 톤) + 꽃 송이(accent · 버섯 분홍 · 반딧불 색). 가운데 통로 = 기둥 사이 · 아치 아래(시험이 빈 공간을 본다). 앞 = −Z(통로 방향 = Z)
static func vine_arch(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var bark: Color = p.wood().lightened(0.20)
	var vine_wood: Color = bark.lerp(p.foliage_light(), 0.25)
	for sx: float in [-1.0, 1.0]:
		b.color = bark
		var from: int = b.vertex_count()
		b.add_cylinder(ARCH_PILLAR_RADIUS, ARCH_PILLAR_RADIUS * 0.82, ARCH_SPRING_Y + 0.05, 6, Vector3(sx * ARCH_PILLAR_X, 0.0, 0.0), true, false)
		b.grade_height(from, 0.0, 0.7, Color(0.62, 0.78, 0.66), Color.WHITE)
		# 기둥을 감아 오르는 덩굴(지그재그 막대 4) + 마디마다 잎
		for k: int in range(4):
			var y0: float = 0.15 + 0.4 * float(k)
			var a0: float = 1.3 * float(k)
			var r0: float = ARCH_PILLAR_RADIUS + 0.03
			var pa := Vector3(sx * ARCH_PILLAR_X + cos(a0) * r0, y0, sin(a0) * r0)
			var pb := Vector3(sx * ARCH_PILLAR_X + cos(a0 + 1.3) * r0, y0 + 0.4, sin(a0 + 1.3) * r0)
			b.color = p.foliage()
			LowPolyCosmetics.rod(b, pa, pb, 0.06)
			b.color = p.foliage_light() if k % 2 == 0 else p.foliage()
			for z: float in [-1.0, 1.0]:                                             # 앞뒤 벽면의 잎(통로 쪽은 비운다)
				var at := Vector3(sx * (ARCH_PILLAR_X + 0.05), y0 + 0.06 + 0.12 * z, z * (ARCH_PILLAR_RADIUS + 0.02))
				LowPolyKit.leaf(b, at, at + Vector3(sx * 0.12, 0.16, z * 0.05), Vector3(0.07, -0.03, 0.0))
	# 아치(반원, 9 마디)
	var segs: int = 9
	var pts: Array[Vector3] = []
	for i: int in range(segs + 1):
		var a: float = PI * float(i) / float(segs)
		pts.append(Vector3(cos(a) * ARCH_RADIUS, ARCH_SPRING_Y + sin(a) * ARCH_RADIUS, 0.0))
	for i2: int in range(segs):
		b.color = vine_wood if i2 % 2 == 0 else vine_wood.darkened(0.08)
		LowPolyCosmetics.rod(b, pts[i2], pts[i2 + 1], ARCH_THICK)
	# 잎: 아치 바깥 · 앞뒤로 세 줄(통로 안으로 늘어지지 않게 바깥 쪽으로만)
	var greens: Array[Color] = [p.foliage(), p.foliage_light(), p.foliage_light().lightened(0.16)]
	for k2: int in range(39):
		var t: float = (float(k2) + 0.5) / 39.0
		var a2: float = PI * t
		var out := Vector3(cos(a2), sin(a2), 0.0)
		var side: float = [-1.0, 0.0, 1.0][k2 % 3]
		var base: Vector3 = Vector3(0.0, ARCH_SPRING_Y, 0.0) + out * (ARCH_RADIUS + ARCH_THICK * (0.42 if side == 0.0 else 0.18)) + Vector3(0.0, 0.0, side * ARCH_THICK * 0.52)
		var along := Vector3(-out.y, out.x, 0.0) * (1.0 if (k2 / 3) % 2 == 0 else -1.0)
		b.color = greens[(k2 + k2 / 3) % 3]
		LowPolyKit.leaf(b, base, base + out * 0.24 + along * 0.12 + Vector3(0.0, 0.0, side * 0.1), along * 0.085 + Vector3(0.0, 0.0, 0.05 * (1.0 if side == 0.0 else 0.0)))
	# 꽃 송이(아치 앞뒤 면)
	var flowers: Array[Color] = [p.accent, MUSHROOM, FIREFLY, MUSHROOM.lightened(0.3), p.accent, MUSHROOM, FIREFLY]
	for k3: int in range(flowers.size()):
		var a3: float = PI * (0.08 + 0.14 * float(k3))
		var z3: float = -ARCH_THICK * 0.56 if k3 % 2 == 0 else ARCH_THICK * 0.56
		var c := Vector3(cos(a3) * ARCH_RADIUS, ARCH_SPRING_Y + sin(a3) * ARCH_RADIUS, z3)
		b.color = flowers[k3]
		for i3: int in range(5):
			var u: float = TAU * float(i3) / 5.0
			var tip: Vector3 = c + Vector3(cos(u) * 0.10, sin(u) * 0.10, signf(z3) * 0.03)
			var w := Vector3(-sin(u), cos(u), 0.0) * 0.04
			b.add_triangle_facing(c, tip + w, tip - w, Vector3(0.0, 0.0, z3))
		b.color = LowPolyPalette.WHITE_SOFT
		b.add_sphere(Vector3(0.03, 0.03, 0.025), 4, 2, c + Vector3(0.0, 0.0, signf(z3) * 0.02))
	return b


## 아치 통로의 빈 공간(시험·배치용): 반폭 · 높이(m) — 기둥 안쪽 면과 아치 안쪽 끝에서 잰다
static func arch_clearance() -> Vector2:
	var half: float = ARCH_PILLAR_X - ARCH_PILLAR_RADIUS - 0.08          # 기둥을 감는 덩굴만큼 안쪽
	return Vector2(half, ARCH_SPRING_Y + ARCH_RADIUS * cos(PI / 18.0) - ARCH_THICK * 0.5)


# ================================================================================================ 갈림길 표지
## 갈림길 표지(포리와 소리): 이끼 둔덕 + 나무 기둥 + 꼭대기 작은 버섯 갓 + 화살표 판 둘(왼쪽 −X 위 · 오른쪽 +X 아래, 기둥 앞 −Z — 글자 없음,
## 색이 다르다: accent · 버섯 분홍 — 나무 테 · 못). 예산 = hub_rock
static func signpost(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var post_h: float = 1.5
	b.color = p.tile_top
	b.add_dome(Vector3(0.24, 0.1, 0.24), 6, 2, Vector3.ZERO, true)
	b.color = p.wood()
	b.add_cylinder(0.07, 0.06, post_h, 6, Vector3(0.0, 0.0, 0.0), false, true)
	b.color = MUSHROOM
	b.add_dome(Vector3(0.15, 0.1, 0.15), 6, 2, Vector3(0.0, post_h, 0.0), true)
	var arrow := PackedVector2Array([Vector2(-0.56, 0.0), Vector2(-0.36, -0.15), Vector2(0.14, -0.15), Vector2(0.14, 0.15), Vector2(-0.36, 0.15)])
	var inner := PackedVector2Array([Vector2(-0.50, 0.0), Vector2(-0.34, -0.115), Vector2(0.105, -0.115), Vector2(0.105, 0.115), Vector2(-0.34, 0.115)])
	var faces: Array[Color] = [p.accent, MUSHROOM.lightened(0.15)]
	for k: int in range(2):
		b.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(-12.0)), Vector3(-0.06, 1.18, -0.1)) if k == 0 \
				else Transform3D(Basis(Vector3.UP, deg_to_rad(12.0)) * Basis(Vector3.UP, PI), Vector3(0.06, 0.86, -0.1))
		b.color = faces[k]
		LowPolyCosmetics.slab(b, arrow, 0.04)
		b.color = faces[k].lightened(0.34)                                     # 앞뒤 밝은 속판 + 나무 못
		for z: float in [-0.023, 0.023]:
			var face := PackedVector3Array()
			for q: Vector2 in inner:
				face.append(Vector3(q.x, q.y, z))
			b.add_fan_facing(face, Vector3(0.0, 0.0, z))
		b.color = p.trunk()
		for y: float in [-0.07, 0.07]:                                               # 못 둘은 위아래로(나란하면 눈처럼 읽힌다)
			LowPolyKit.pane(b, 0.046, y - 0.014, 0.074, y + 0.014, -0.026)
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 쓰러진 통나무
## 쓰러진 통나무(길 가장자리): 옆으로 누운 팔각 통나무(길이 = X — 앞에서 보면 길게, 밑면이 평평해 구르지 않음 · 나무껍질 골 두 톤) + 양 끝 나이테 셋 + 윗면 이끼 자락 +
## 부러진 가지 그루 + 작은 버섯 셋. size = 길이(m, 기본 LOG_DEFAULT_LENGTH). 반지름 = 길이에 따라 0.26~0.45 m
static func fallen_log(p: LowPolyPalette, _shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var rng := _rng(4301, 0)
	var length: float = size if size > 0.0 else LOG_DEFAULT_LENGTH
	var r: float = log_radius(length)
	var hl: float = length * 0.5
	var axis_y: float = r * cos(PI / 8.0)          # 팔각 밑면(평평한 변)이 땅(y = 0)에 닿는다
	var b := LowPolyMeshBuilder.new()
	# 축을 따라 토막 셋 × 여덟 면 — 면마다 껍질 색을 조금씩(원기둥 지역 각 = π/8 + kπ/4 → 아래를 보는 변이 평평하다)
	for s: int in range(3):
		for i: int in range(8):
			var a0: float = PI / 8.0 + TAU * float(i) / 8.0
			var a1: float = PI / 8.0 + TAU * float(i + 1) / 8.0
			var x0: float = lerpf(-hl, hl, float(s) / 3.0)
			var x1: float = lerpf(-hl, hl, float(s + 1) / 3.0)
			var r0: float = r * lerpf(1.0, 0.96, float(s) / 3.0)
			var r1: float = r * lerpf(1.0, 0.96, float(s + 1) / 3.0)
			b.color = p.wood() if (i + s) % 2 == 0 else p.wood().darkened(0.13)
			b.add_quad_facing([Vector3(x0, axis_y - cos(a0) * r0, sin(a0) * r0), Vector3(x1, axis_y - cos(a0) * r1, sin(a0) * r1),
					Vector3(x1, axis_y - cos(a1) * r1, sin(a1) * r1), Vector3(x0, axis_y - cos(a1) * r0, sin(a1) * r0)], Vector3(0.0, -cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5)))
	for sx: float in [-1.0, 1.0]:
		var rr: float = r if sx < 0.0 else r * 0.96
		var bands: Array = [[1.0, 0.004, p.wood().darkened(0.10)], [0.84, 0.008, p.wood().lightened(0.35)], [0.52, 0.012, p.wood().lightened(0.18)], [0.22, 0.016, p.wood().lightened(0.38)]]
		for band: Array in bands:
			var ring := PackedVector3Array()
			for i2: int in range(8):
				var a: float = PI / 8.0 + TAU * float(i2) / 8.0
				# 원기둥 지역 (cos a, 0, sin a) → 세계 (x, y, z) = (축, −cos a, sin a)
				ring.append(Vector3(sx * (hl + float(band[1])), axis_y - cos(a) * rr * float(band[0]), sin(a) * rr * float(band[0])))
			b.color = band[2]
			b.add_fan_facing(ring, Vector3(sx, 0.0, 0.0))
	# 이끼 자락: 윗면 판 + 앞뒤로 들쭉날쭉 늘어진 끝
	var moss_x0: float = -length * 0.355
	var moss_x1: float = length * 0.195
	var top: float = axis_y + r * 0.955
	b.color = p.tile_top
	b.add_quad_facing([Vector3(moss_x0, top, -r * 0.45), Vector3(moss_x1, top, -r * 0.45), Vector3(moss_x1, top, r * 0.45), Vector3(moss_x0, top, r * 0.45)], Vector3.UP)
	for z: float in [-1.0, 1.0]:
		for k: int in range(6):
			var u0: float = lerpf(moss_x0, moss_x1, float(k) / 6.0)
			var u1: float = lerpf(moss_x0, moss_x1, float(k + 1) / 6.0)
			b.color = p.tile_top if k % 2 == 0 else p.tile_top.lightened(0.10)
			var drop: float = rng.randf_range(0.35, 0.95)
			b.add_triangle_facing(Vector3(u0, top, z * r * 0.45), Vector3(u1, top, z * r * 0.45),
					Vector3((u0 + u1) * 0.5, lerpf(top, axis_y + r * 0.38, drop), z * lerpf(r * 0.45, r * 0.955, drop)), Vector3(0.0, 1.0, z))
	b.color = p.trunk().darkened(0.1)
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(35.0)), Vector3(length * 0.22, axis_y + r * 0.7, r * 0.3))
	b.add_cylinder(0.08, 0.06, 0.32, 5, Vector3.ZERO, false, true)
	b.transform = Transform3D.IDENTITY
	# 작은 버섯 셋(앞면 −Z 아래쪽에서 비스듬히)
	for m: Vector3 in [Vector3(-0.3, 1.0, 0.0), Vector3(-0.24, 0.72, 0.12), Vector3(0.06, 0.8, 0.05)]:
		b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-40.0)).scaled(Vector3.ONE * m.y), Vector3(length * m.x, axis_y - r * 0.1 + m.z, -r * (0.92 if m.z <= 0.0 else 0.86)))
		b.color = stem_color(p)
		b.add_cylinder(0.035, 0.03, 0.12, 5, Vector3.ZERO, false, false)
		b.color = MUSHROOM if m.y > 0.75 else p.accent
		b.add_dome(Vector3(0.09, 0.05, 0.09), 6, 2, Vector3(0.0, 0.11, 0.0), true)
	b.transform = Transform3D.IDENTITY
	return b


static func log_radius(length: float) -> float:
	return clampf(0.2 + 0.035 * length, 0.26, 0.45)


static func _rng(salt: int, shape: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = salt * 7919 + shape * 104729
	return rng


static func _ring_at(r: float, n: int, y: float, off: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i: int in range(n):
		var a: float = off + TAU * float(i) / float(n)
		out.append(Vector3(cos(a) * r, y, sin(a) * r))
	return out


static func _on_polygon(ang: float, index: int, r: float, n: int, y: float) -> Vector3:
	var k: float = r * (1.0 if index % 2 == 0 else cos(PI / float(n)))
	return Vector3(cos(ang) * k, y, sin(ang) * k)
