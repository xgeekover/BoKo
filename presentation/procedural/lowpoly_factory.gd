class_name LowPolyFactory
extends RefCounted
## 공장 월드 상징 소품 생성기(P5-WA — GAME_DESIGN §9.8 Core 0.2.0 자산 키 표 "로보 공장섬 상징 소품 9"): 바람개비(탑 · 날개) · 생산 라인 홀 ·
## 램프(꺼짐 · 켜짐) · 선반(정리됨 · 어지러움) · 상자 더미(1~3단) · 컨베이어(멈춤 · 돎, 크기 = 길이) · 충전기(꺼짐 · 켜짐) · 톱니바퀴(크기 = 반지름) ·
## 비눗방울 통풍구. 자산 키 = `core.mesh.<생성기 이름>`(core/data/assets/asset_keys.json — 이 파일과 같은 커밋).
## 색(§9.8 "색"): 월드 팔레트 6색을 역할로 — 윗면·금속판 = tile_top, 옆·받침 = tile_side, 빛·신호 = accent, 방울·증기 = fog.
##   팔레트 밖 색은 공장 월드 파일 1.1절 "보조" 값을 아래 상수로(월드가 팔레트를 바꿔도 그대로). 글자·숫자는 그리지 않는다(무늬만).
## 꼴(§9.8 "꼴 규칙"): 플랫 셰이딩 · 정점 색(재질 하나 공유 — MM-6) · 앞 = −Z · 원점 = 바닥 가운데(돌아가는 부품 = 회전축 — 날개·톱니) ·
##   모양 번호 = 결정적 변형(SHAPE_COUNT 밖 번호 = 0으로 그린다) · 크기 인수 = ProceduralAssetLibrary.SIZED(컨베이어 길이 · 톱니 반지름).
## 상태 쌍(램프·선반·컨베이어·충전기)은 **서로 다른 마커**에 두고 하나는 `visible_when`, 하나는 `hidden_when`(DATA_MODEL §8.2.2) — 그래서
##   두 모양은 겹쳐 그리지 않는 **통째 대안**이다(P4 다리·지도처럼 나눠 겹치는 방식이 아님). 색만으로 나누지 않는다(§9.3 5 — 모양도 다르다).
## 독자 디자인(§9.8 독자 IP · 월드 파일 "장난감 공방"): 종이 바람개비 날개 · 반원 지붕 홀(비대칭 앞면 — 얼굴처럼 읽히지 않게) · 꽃처럼 열리는 램프 갓 ·
##   Γ 팔 충전기 — 로봇처럼 보이는 실루엣(상자 머리·눈 두 개)을 피한다(R-β). 삼각형: 검사 상한 = budgets.json(PB-T01), 디자인 목표 = 시험 표.

# --- 보조색(공장 월드 파일 1.1절) ---
const BRASS: Color = Color("#D9A441")          # 놋쇠 기계·톱니
const TEAL: Color = Color("#3DD6C6")           # 청록 불빛·유리
const DEVICE_OFF: Color = Color("#8A94A6")     # 꺼진 장치
const DEVICE_ON: Color = Color("#7CF0C0")      # 켜진 장치

## 생성기 → 모양 수(모양 번호 0 … n−1, 그 밖 = 0). ProceduralAssetLibrary.builder가 이 표로 이 파일에 넘긴다
const SHAPE_COUNT: Dictionary = {
	&"factory_windmill": 2, &"factory_hall": 1, &"factory_lamp": 2, &"factory_shelf": 2, &"factory_crate_stack": 3,
	&"factory_conveyor": 2, &"factory_charger": 2, &"factory_gear": 1, &"factory_bubble_vent": 1,
}

# --- 바람개비 ---
## 날개(모양 1)를 붙일 자리 = 탑(모양 0) 원점 기준 회전축. 날개 마커는 탑 마커의 **자식 Marker3D가 아니라** 형제 마커로(자식 Marker3D는
## HubProps가 "여러 자리"로 읽는다) — 탑 자리 + 이 값(탑 yaw만큼 돌림). 모듈 씬이 그 마커의 rotation.z를 돌린다(D-030 값 트랙)
const WINDMILL_AXIS: Vector3 = Vector3(0.0, 5.0, -0.92)
const WINDMILL_BLADE_RADIUS: float = 2.3
const WINDMILL_HEAD_FRONT_Z: float = -0.65
# --- 홀 ---
const HALL_WIDTH: float = 7.0
const HALL_DEPTH: float = 5.5
const HALL_PLINTH: float = 0.25
const HALL_WALL_TOP: float = 2.85              # 벽 윗면(받침 + 벽 2.6) — 반원 지붕이 여기서 시작
const HALL_ROOF_RISE: float = 1.6
# --- 컨베이어 ---
const CONVEYOR_DEFAULT_LENGTH: float = 4.0
const CONVEYOR_WIDTH: float = 1.2
const CONVEYOR_TOP: float = 0.26               # 띠 윗면 — 계단 자동 오름(0.3 m) 아래라 걸어 올라선다
const CONVEYOR_RAIL_TOP: float = 0.29
const CONVEYOR_ARROW_PITCH: float = 0.8
# --- 톱니 ---
const GEAR_DEFAULT_RADIUS: float = 1.2
const GEAR_TEETH: int = 10
# --- 통풍구 ---
## 효과 `core.fx.bubbles`를 붙일 자리(통풍구 입 위 — 원점 기준)
const BUBBLE_VENT_MOUTH: Vector3 = Vector3(0.0, 1.78, 0.0)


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
		&"factory_windmill": return windmill(p, shape)
		&"factory_hall": return hall(p, shape)
		&"factory_lamp": return lamp(p, shape)
		&"factory_shelf": return shelf(p, shape)
		&"factory_crate_stack": return crate_stack(p, shape)
		&"factory_conveyor": return conveyor(p, shape, size)
		&"factory_charger": return charger(p, shape)
		&"factory_gear": return gear(p, shape, size)
		&"factory_bubble_vent": return bubble_vent(p, shape)
	return null


# ================================================================================================ 바람개비
## 바람개비(바람개비 언덕 — 착륙). 모양 0 = 탑: 돌 받침 + 위로 좁아지는 팔각 기둥(놋쇠 띠 2) + 작은 문 + 머리 상자(뒤 꼬리 날개 — 장난감 바람개비)
## + 앞으로 나온 회전축 꼭지. 모양 1 = 종이 바람개비 날개 4장(원점 = 회전축, x-y 평면 — 앞 −Z를 본다, 마커 rotation.z로 돌린다)
static func windmill(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	return windmill_blades(p) if shape == 1 else windmill_tower(p)


static func windmill_tower(p: LowPolyPalette) -> LowPolyMeshBuilder:
	var rng := _rng(3001, 0)
	var b := LowPolyMeshBuilder.new()
	var head_bottom: float = WINDMILL_AXIS.y - 0.4
	var off: float = PI / 8.0
	var steel: Array[Color] = [p.tile_top, p.tile_top.lightened(0.10), p.tile_top.darkened(0.07)]
	# 받침 두 단(돌 · 놋쇠 테)
	LowPolyKit.masonry(b, 8, off, 1.1, 1.0, 0.0, 0.4, 2, 2, [p.tile_side, p.tile_side.lightened(0.10), p.tile_side.darkened(0.06)], p.tile_side.darkened(0.4), rng)
	b.color = p.tile_side.lightened(0.18)
	b.add_cylinder(1.0, 1.0, 0.004, 8, Vector3(0.0, 0.398, 0.0), false, true, off)
	b.color = BRASS
	b.add_cylinder(0.70, 0.67, 0.12, 8, Vector3(0.0, 0.4, 0.0), false, true, off)
	# 몸: 리벳 박은 철판을 줄마다 엇갈려 쌓았다
	LowPolyKit.masonry(b, 8, off, 0.62, 0.38, 0.4, head_bottom, 8, 1, steel, p.tile_side.darkened(0.12), rng, 0.03, 0.012)
	var slope: float = (0.62 - 0.38) / (head_bottom - 0.4)
	b.color = BRASS
	for y: float in [1.6, 3.2]:
		var r: float = 0.62 - slope * (y - 0.4) + 0.04
		b.transform = Transform3D.IDENTITY
		b.add_cylinder(r, r - 0.01, 0.12, 8, Vector3(0.0, y, 0.0), true, true, off)
		for k: int in range(8):
			b.transform = LowPolyKit.on_wall(LowPolyKit.face_yaw(8, off, k), (r - 0.005) * cos(PI / 8.0), y + 0.06)
			LowPolyKit.bolt(b, 0.0, 0.0, 0.03)
	b.transform = Transform3D.IDENTITY
	# 둘레 발코니(날개 원판 아래) + 까치발 + 난간
	var bal_y: float = 1.98
	b.color = p.tile_side.darkened(0.18)
	b.add_cylinder(0.78, 0.82, 0.07, 8, Vector3(0.0, bal_y, 0.0), true, true, off)
	for k2: int in range(8):
		var a0: float = off + TAU * float(k2) / 8.0
		var a1: float = off + TAU * float(k2 + 1) / 8.0
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		b.color = p.tile_side
		LowPolyCosmetics.rod(b, d0 * 0.56 + Vector3(0.0, bal_y - 0.3, 0.0), d0 * 0.76 + Vector3(0.0, bal_y, 0.0), 0.045)
		LowPolyCosmetics.rod(b, d0 * 0.79 + Vector3(0.0, bal_y + 0.05, 0.0), d0 * 0.79 + Vector3(0.0, bal_y + 0.34, 0.0), 0.035)
		b.color = p.accent
		LowPolyCosmetics.rod(b, d0 * 0.79 + Vector3(0.0, bal_y + 0.34, 0.0), d1 * 0.79 + Vector3(0.0, bal_y + 0.34, 0.0), 0.04)
	# 문(앞) + 둥근 창(옆마다 높이 다르게)
	b.transform = LowPolyKit.on_wall(0.0, 0.62 * cos(PI / 8.0) - 0.01, 0.4, atan(slope))
	b.color = BRASS
	LowPolyKit.trim(b, LowPolyKit.arch(0.38, 0.56, 4), LowPolyKit.arch(0.50, 0.56, 4), 0.05, false)
	LowPolyKit.plank_door(b, 0.38, 0.56, p.accent.darkened(0.10), p.tile_side.darkened(0.3), 3, 0.02, rng)
	for w: Vector2 in [Vector2(45.0, 1.2), Vector2(-90.0, 1.28), Vector2(135.0, 2.75), Vector2(-45.0, 2.72), Vector2(180.0, 1.2), Vector2(90.0, 3.75), Vector2(-135.0, 3.7)]:
		b.transform = LowPolyKit.on_wall(deg_to_rad(w.x), (0.62 - slope * (w.y - 0.4)) * cos(PI / 8.0), w.y, atan(slope))
		LowPolyKit.round_window(b, 0.115, 8, BRASS, TEAL, 0.035)
	b.transform = Transform3D.IDENTITY
	# 머리 상자 + 놋쇠 테 + 옆 톱니 무늬 + 꼬리 막대 · 꼬리 날개(뒤 +Z)
	var head_c := Vector3(0.0, WINDMILL_AXIS.y, 0.0)
	b.color = p.tile_top.lightened(0.08)
	b.add_box(Vector3(0.9, 0.8, -2.0 * WINDMILL_HEAD_FRONT_Z), head_c, 0.07)
	b.color = BRASS
	b.add_box(Vector3(0.96, 0.1, -2.0 * WINDMILL_HEAD_FRONT_Z + 0.06), head_c + Vector3(0.0, -0.3, 0.0))
	for sx: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.UP, -sx * PI * 0.5), head_c + Vector3(sx * 0.45, 0.05, 0.0))
		b.color = p.accent
		LowPolyCosmetics.gear_xy(b, 0.27, 0.20, 8, 0.05, Vector3.ZERO)
		b.color = p.tile_side.darkened(0.2)
		LowPolyKit.plaque(b, LowPolyKit.circle(0.08, 6), 0.02, 0.025)
	b.transform = Transform3D.IDENTITY
	b.color = p.tile_side.darkened(0.12)                                # 머리 지붕 골
	for z: float in [-0.4, -0.13, 0.13, 0.4]:
		b.add_box(Vector3(0.78, 0.03, 0.09), head_c + Vector3(0.0, 0.4, z))
	b.color = p.tile_side
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), head_c + Vector3(0.0, 0.0, -WINDMILL_HEAD_FRONT_Z - 0.02))
	b.add_cylinder(0.07, 0.06, 0.8, 6, Vector3.ZERO, false, true)
	b.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), head_c + Vector3(0.0, 0.1, -WINDMILL_HEAD_FRONT_Z + 0.95))
	b.color = p.accent
	LowPolyCosmetics.slab(b, PackedVector2Array([Vector2(-0.4, -0.35), Vector2(0.45, -0.08), Vector2(0.45, 0.08), Vector2(-0.4, 0.45)]), 0.05)
	b.color = LowPolyPalette.WHITE_SOFT
	LowPolyCosmetics.slab(b, PackedVector2Array([Vector2(-0.33, -0.22), Vector2(-0.18, -0.19), Vector2(-0.18, 0.24), Vector2(-0.33, 0.31)]), 0.062)
	# 회전축 꼭지(머리 앞 → 날개 자리 지나 앞으로)
	b.color = p.tile_side.darkened(0.15)
	var shaft_from: float = WINDMILL_HEAD_FRONT_Z + 0.02
	var shaft_len: float = shaft_from - (WINDMILL_AXIS.z - 0.12)
	b.transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, WINDMILL_AXIS.y, shaft_from))
	b.add_cylinder(0.09, 0.09, shaft_len, 8, Vector3.ZERO, false, false)
	b.color = p.accent
	b.add_cylinder(0.13, 0.0, 0.22, 8, Vector3(0.0, shaft_len, 0.0), true, false)
	b.transform = Transform3D.IDENTITY
	return b


static func windmill_blades(p: LowPolyPalette) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var colors: Array[Color] = [p.accent, TEAL, p.accent, BRASS]
	var r: float = WINDMILL_BLADE_RADIUS
	for k: int in range(4):
		b.color = colors[k]
		# 날개 하나: 뿌리(축 가까이 좁게) → 끝(넓게, 한쪽으로 휜 종이 끝) — 반지름 방향 = +Y, 날개 면을 22° 비틀어 바람을 받는 모양.
		# 앞뒤 면에 밝은 접힌 자락 · 살 · 끝 띠를 얇게 얹는다
		b.transform = Transform3D(Basis(Vector3.FORWARD, TAU * float(k) / 4.0) * Basis(Vector3.UP, deg_to_rad(22.0)), Vector3.ZERO)
		LowPolyCosmetics.slab(b, PackedVector2Array([Vector2(-0.07, 0.2), Vector2(0.09, 0.2), Vector2(0.42, r - 0.25), Vector2(0.12, r), Vector2(-0.3, r - 0.1)]), 0.05)
		for s: float in [-1.0, 1.0]:
			var z: float = s * 0.029
			var face := Vector3(0.0, 0.0, s)
			b.color = colors[k].lightened(0.30)
			b.add_fan_facing(PackedVector3Array([Vector3(0.0, 0.25, z), Vector3(0.07, 0.25, z), Vector3(0.38, r - 0.27, z), Vector3(0.11, r - 0.05, z)]), face)
			b.color = LowPolyPalette.WHITE_SOFT
			b.add_fan_facing(PackedVector3Array([Vector3(-0.245, r - 0.45, z * 1.12), Vector3(0.365, r - 0.50, z * 1.12), Vector3(0.387, r - 0.38, z * 1.12), Vector3(-0.262, r - 0.33, z * 1.12)]), face)
			b.color = p.tile_side
			b.add_fan_facing(PackedVector3Array([Vector3(-0.02, 0.22, z * 1.24), Vector3(0.02, 0.22, z * 1.24), Vector3(0.09, r - 0.08, z * 1.24), Vector3(0.05, r - 0.08, z * 1.24)]), face)
	b.transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, 0.0, 0.08))
	b.color = BRASS
	b.add_cylinder(0.24, 0.24, 0.16, 8, Vector3.ZERO, true, true, PI / 8.0)
	b.color = p.tile_side.darkened(0.1)
	b.add_cylinder(0.17, 0.15, 0.03, 8, Vector3(0.0, 0.16, 0.0), false, true, PI / 8.0)
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 생산 라인 홀
## 생산 라인 홀(오토): 돌 받침 + 이음매 · 리벳이 있는 철판 벽(놋쇠 모서리 기둥 · 윗띠 · 안전띠) + 앞뒤로 뻗은 반원 골함석 지붕(채광창 · 환기 갓) + 앞 박공의 반원 햇살 창 +
## 비대칭 앞면(왼쪽 큰 미닫이문 · 오른쪽 큰 창 — 얼굴처럼 읽히지 않게) + 옆 둥근 창 2씩 · 물받이 관 + 뒤 배관 + 문 앞 디딤판. 앞 = −Z = 입구
static func hall(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(3051, 0)
	var b := LowPolyMeshBuilder.new()
	var hw: float = HALL_WIDTH * 0.5
	var hd: float = HALL_DEPTH * 0.5
	var wall_h: float = HALL_WALL_TOP - HALL_PLINTH
	b.color = p.tile_side
	b.add_box(Vector3(HALL_WIDTH + 0.4, HALL_PLINTH, HALL_DEPTH + 0.4), Vector3(0.0, HALL_PLINTH * 0.5, 0.0))
	b.color = p.tile_top
	b.add_box(Vector3(HALL_WIDTH, wall_h, HALL_DEPTH), Vector3(0.0, HALL_PLINTH + wall_h * 0.5, 0.0), 0.08)
	# 벽마다: 철판 이음 · 아래 안전띠(주황 · 짙은 빗금) · 리벳 줄
	var steel: Array[Color] = [p.tile_top, p.tile_top.lightened(0.09), p.tile_top.darkened(0.05)]
	for k: int in range(4):
		var half: float = (hw if k % 2 == 0 else hd) - 0.2
		b.transform = LowPolyKit.on_wall(PI * 0.5 * float(k), hd if k % 2 == 0 else hw, HALL_PLINTH)
		LowPolyKit.stone_band(b, half, 0.24, wall_h - 0.16, 2, 5 if k % 2 == 0 else 4, 0.012, steel, p.tile_side.darkened(0.05), rng)
		var n: int = 14 if k % 2 == 0 else 11
		for i: int in range(n):
			var x0: float = lerpf(-half, half, float(i) / float(n))
			var x1: float = lerpf(-half, half, float(i + 1) / float(n))
			var skew: float = (x1 - x0) * 0.5
			b.color = p.accent if i % 2 == 0 else p.tile_side.darkened(0.35)
			b.add_quad_facing([Vector3(x0, 0.02, -0.014), Vector3(x1, 0.02, -0.014), Vector3(minf(x1 + skew, half), 0.2, -0.014), Vector3(minf(x0 + skew, half), 0.2, -0.014)], Vector3.FORWARD)
	b.transform = Transform3D.IDENTITY
	b.color = BRASS
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			b.add_box(Vector3(0.26, wall_h, 0.26), Vector3(sx * (hw - 0.08), HALL_PLINTH + wall_h * 0.5, sz * (hd - 0.08)))
	b.color = p.tile_side.darkened(0.1)
	b.add_box(Vector3(HALL_WIDTH + 0.08, 0.16, HALL_DEPTH + 0.08), Vector3(0.0, HALL_WALL_TOP - 0.08, 0.0))
	# 반원 지붕(앞뒤 0.1 m 처마) — 단면 = 반타원(x 반지름 hw + 0.12, 높이 HALL_ROOF_RISE), z로 뻗음
	_barrel_roof(b, p, hw + 0.12, HALL_ROOF_RISE, hd + 0.1)
	# 앞 박공 햇살 창(반원 유리 + 놋쇠 살 3 + 놋쇠 테)
	var gable_z: float = -hd - 0.1 - 0.012
	var win_r: float = 1.0
	var ray := PackedVector3Array([Vector3(0.0, HALL_WALL_TOP + 0.02, gable_z)])
	for i: int in range(9):
		var a: float = PI * float(i) / 8.0
		ray.append(Vector3(cos(a) * win_r, HALL_WALL_TOP + 0.02 + sin(a) * win_r, gable_z))
	b.color = TEAL
	b.add_fan_facing(ray, Vector3.FORWARD)
	b.color = TEAL.lightened(0.42)
	b.add_quad_facing([Vector3(-0.62, HALL_WALL_TOP + 0.12, gable_z - 0.006), Vector3(-0.36, HALL_WALL_TOP + 0.12, gable_z - 0.006), Vector3(0.14, HALL_WALL_TOP + 0.86, gable_z - 0.006), Vector3(-0.12, HALL_WALL_TOP + 0.90, gable_z - 0.006)], Vector3.FORWARD)
	b.color = BRASS
	for i2: int in range(1, 4):
		var a2: float = PI * float(i2) / 4.0
		LowPolyCosmetics.rod(b, Vector3(0.0, HALL_WALL_TOP + 0.02, gable_z - 0.02),
				Vector3(cos(a2) * win_r, HALL_WALL_TOP + 0.02 + sin(a2) * win_r, gable_z - 0.02), 0.06)
	b.transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, HALL_WALL_TOP + 0.02, gable_z - 0.03))
	b.add_torus(win_r, 0.06, 10, 4, Vector3.ZERO, PI)
	b.transform = LowPolyKit.on_wall(0.0, hd + 0.1, HALL_WALL_TOP)
	for x: float in [-2.6, -2.05, 2.05, 2.6]:                                     # 박공 리벳
		LowPolyKit.bolt(b, x, 0.22, 0.055, 0.0)
	b.transform = Transform3D.IDENTITY
	_hall_front(b, p, hd)
	# 옆 둥근 창(±x 벽에 2씩 — 놋쇠 테 + 청록 유리) + 모서리 물받이 관 + 등
	for sx2: float in [-1.0, 1.0]:
		for z: float in [-1.1, 1.1]:
			b.transform = Transform3D(Basis(Vector3.UP, -sx2 * PI * 0.5), Vector3(sx2 * hw, HALL_PLINTH + 1.55, z))
			LowPolyKit.round_window(b, 0.31, 8, BRASS, TEAL, 0.07)
		b.color = p.tile_side.lightened(0.16)
		b.transform = Transform3D.IDENTITY
		b.add_cylinder(0.055, 0.055, wall_h, 6, Vector3(sx2 * (hw + 0.055), HALL_PLINTH, hd - 0.45), false, false)
		b.color = BRASS
		for y2: float in [0.8, 2.0]:
			b.add_cylinder(0.075, 0.075, 0.07, 6, Vector3(sx2 * (hw + 0.055), y2, hd - 0.45), true, true)
	# 뒤 벽 배관: 가로 관 둘 + 세로 관 + 이음쇠
	b.color = p.accent.lerp(BRASS, 0.35)
	for y3: float in [0.95, 1.25]:
		b.transform = Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(-hw + 0.3, y3, hd + 0.075))
		b.add_cylinder(0.06, 0.06, HALL_WIDTH - 0.6, 6, Vector3.ZERO, true, true)
	b.transform = Transform3D.IDENTITY
	b.color = TEAL.darkened(0.15)
	for x3: float in [-1.8, 0.4, 2.2]:
		b.add_cylinder(0.055, 0.055, HALL_WALL_TOP - 1.2, 6, Vector3(x3, 1.2, hd + 0.07), false, false)
		b.add_box(Vector3(0.18, 0.46, 0.12), Vector3(x3, 1.1, hd + 0.06))
	return b


## 반원 지붕: 단면(x-y) 반타원 rx·ry를 z = −hz…hz로 뻗은 닫힌 각기둥 — 바깥 골함석 = accent 두 톤 번갈아 + z를 따라 늑골 · 채광창 두 장 · 환기 갓, 앞뒤 박공 = tile_top 밝게(이음매), 밑 = tile_side
static func _barrel_roof(b: LowPolyMeshBuilder, p: LowPolyPalette, rx: float, ry: float, hz: float) -> void:
	var segs: int = 10
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	for i: int in range(segs + 1):
		var a: float = PI * float(i) / float(segs)
		front.append(Vector3(cos(a) * rx, HALL_WALL_TOP + sin(a) * ry, -hz))
		back.append(Vector3(cos(a) * rx, HALL_WALL_TOP + sin(a) * ry, hz))
	var bays: int = 6
	for i: int in range(segs):
		var mid: Vector3 = (front[i] + front[i + 1]) * 0.5 - Vector3(0.0, HALL_WALL_TOP, 0.0)
		for k: int in range(bays):
			var t0: float = float(k) / float(bays)
			var t1: float = float(k + 1) / float(bays)
			var sky: bool = (i == 3 or i == 6) and (k == 1 or k == 2 or k == 4)      # 채광창 자리(양 비탈)
			b.color = p.accent if i % 2 == 0 else p.accent.darkened(0.10)
			if k % 2 == 1:
				b.color = b.color.lightened(0.07)
			if sky:
				b.color = TEAL.lightened(0.25) if k != 2 else TEAL.lightened(0.38)
			b.add_quad_facing([front[i].lerp(back[i], t0), front[i + 1].lerp(back[i + 1], t0), front[i + 1].lerp(back[i + 1], t1), front[i].lerp(back[i], t1)], Vector3(mid.x, mid.y, 0.0))
	# 늑골(판 사이 가는 띠 — 지붕면 바로 위)
	for k2: int in range(bays + 1):
		var z: float = lerpf(-hz + 0.05, hz - 0.05, float(k2) / float(bays))
		b.color = p.accent.darkened(0.26) if k2 > 0 and k2 < bays else BRASS
		for i2: int in range(segs):
			var up0: Vector3 = Vector3(front[i2].x, front[i2].y, z) + Vector3(front[i2].x / rx, sin(PI * float(i2) / float(segs)), 0.0) * 0.012
			var up1: Vector3 = Vector3(front[i2 + 1].x, front[i2 + 1].y, z) + Vector3(front[i2 + 1].x / rx, sin(PI * float(i2 + 1) / float(segs)), 0.0) * 0.012
			var w := Vector3(0.0, 0.0, 0.05)
			b.add_quad_facing([up0 - w, up1 - w, up1 + w, up0 + w], up0 + up1 - Vector3(0.0, HALL_WALL_TOP * 2.0, 0.0))
	b.color = p.tile_top.lightened(0.12)
	b.add_fan_facing(front, Vector3.FORWARD)
	b.add_fan_facing(back, Vector3.BACK)
	b.color = p.tile_side.lightened(0.08)                                    # 박공 테
	for s: float in [-1.0, 1.0]:
		for i3: int in range(segs):
			var q0 := Vector3(front[i3].x, front[i3].y, s * (hz + 0.004))
			var q1 := Vector3(front[i3 + 1].x, front[i3 + 1].y, s * (hz + 0.004))
			var c := Vector3(0.0, HALL_WALL_TOP, s * (hz + 0.004))
			b.add_quad_facing([q0, q1, q1.lerp(c, 0.055), q0.lerp(c, 0.055)], Vector3(0.0, 0.0, s))
	b.color = p.tile_side
	b.add_quad_facing([front[0], front[segs], back[segs], back[0]], Vector3.DOWN)


# ================================================================================================ 램프
## 램프(홀 둘레 — m02 "램프 켜짐"). 두 단 받침 + 기둥 + 놋쇠 고리 둘. 모양 0 = 꺼짐: 닫힌 종 모양 갓(꺼진 장치 색, 놋쇠 테) + 꼭지 —
## 모양 1 = 켜짐: 갓이 꽃잎 다섯으로 열리고 가운데 빛 구(accent, 속은 밝게)가 드러난다(색만이 아니라 모양으로도 — §9.3 5). 예산 = hub_rock(작은 소품)
static func lamp(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var post_top: float = 1.5
	b.color = p.tile_side
	b.add_cylinder(0.22, 0.18, 0.12, 6, Vector3.ZERO, false, true)
	b.color = p.tile_side.lightened(0.14)
	b.add_cylinder(0.12, 0.06, 0.16, 6, Vector3(0.0, 0.12, 0.0), false, false)
	b.add_cylinder(0.055, 0.05, post_top - 0.28, 6, Vector3(0.0, 0.28, 0.0), false, false)
	b.color = BRASS
	b.add_cylinder(0.075, 0.075, 0.05, 6, Vector3(0.0, 0.95, 0.0), false, true)
	b.add_cylinder(0.1, 0.09, 0.08, 6, Vector3(0.0, post_top, 0.0), false, true)
	var neck: float = post_top + 0.08
	if shape == 1:
		b.color = p.accent.lightened(0.45)
		b.add_sphere(Vector3(0.10, 0.10, 0.10), 5, 2, Vector3(0.0, neck + 0.36, 0.0))
		b.color = p.accent
		b.add_sphere(Vector3(0.16, 0.16, 0.16), 6, 3, Vector3(0.0, neck + 0.22, 0.0))
		for k: int in range(5):
			# 꽃잎: 목에서 바깥 위로 열린 판(앞뒤 두 면 · 놋쇠, 안쪽은 불빛에 물든 색)
			b.transform = Transform3D(Basis(Vector3.UP, TAU * float(k) / 5.0) * Basis(Vector3.RIGHT, deg_to_rad(-48.0)), Vector3(0.0, neck, 0.0))
			var petal := PackedVector3Array([Vector3(-0.05, 0.02, 0.0), Vector3(0.05, 0.02, 0.0), Vector3(0.13, 0.25, 0.0), Vector3(0.0, 0.36, 0.0), Vector3(-0.13, 0.25, 0.0)])
			b.color = BRASS
			b.add_fan_facing(petal, Vector3.FORWARD)
			b.color = BRASS.lerp(p.accent, 0.35).lightened(0.25)
			b.add_fan_facing(petal, Vector3.BACK)
		b.transform = Transform3D.IDENTITY
	else:
		b.color = DEVICE_OFF
		b.add_cylinder(0.3, 0.09, 0.32, 6, Vector3(0.0, neck, 0.0), true, true)
		b.color = BRASS
		b.add_cylinder(0.302, 0.285, 0.04, 6, Vector3(0.0, neck, 0.0), false, false)
		b.color = p.tile_side
		b.add_sphere(Vector3(0.05, 0.05, 0.05), 4, 2, Vector3(0.0, neck + 0.36, 0.0))
	return b


# ================================================================================================ 선반
## 창고 선반(창고 선반 거리 — m03 "선반 정리"): 기둥 4 + 칸 판 3(앞턱 주황 띠) + 위판 + 뒤판 · 엇가새(앞 −Z가 열린 쪽). 모양 0 = 정리됨: 칸마다 같은 크기 상자 3개가 줄 맞춰 —
## 모양 1 = 어지러움: 칸의 상자가 기울고 비뚤어지며, 셋은 앞 바닥에 흩어지고 하나는 비스듬히 기대 있다(결정적 — 같은 모양 = 같은 흩어짐)
static func shelf(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(3101, shape)
	var b := LowPolyMeshBuilder.new()
	var w: float = 2.4
	var d: float = 0.6
	var h: float = 2.0
	b.color = p.tile_side
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			b.add_box(Vector3(0.08, h, 0.08), Vector3(sx * (w * 0.5 - 0.04), h * 0.5, sz * (d * 0.5 - 0.04)))
	b.color = p.tile_side.darkened(0.2)
	b.add_box(Vector3(w - 0.08, h - 0.1, 0.03), Vector3(0.0, h * 0.5, d * 0.5 - 0.04))
	b.transform = LowPolyKit.on_wall(PI, d * 0.5 - 0.025, 0.0)
	b.color = p.tile_side.lightened(0.14)                               # 뒤판 골 · 엇가새(뒤에서 봐도 판자 한 장이 아니게)
	for k: int in range(5):
		var x0: float = -1.12 + 0.46 * float(k)
		LowPolyKit.pane(b, x0, 0.1, x0 + 0.40, h - 0.1, -0.004)
	b.color = p.accent.lerp(p.tile_side, 0.25)
	LowPolyKit.beam(b, Vector2(-1.1, 0.16), Vector2(1.1, h - 0.16), 0.07, 0.014)
	LowPolyKit.beam(b, Vector2(-1.1, h - 0.16), Vector2(1.1, 0.16), 0.07, 0.014)
	b.transform = Transform3D.IDENTITY
	var boards: Array[float] = [0.3, 0.95, 1.6]
	for y: float in boards:
		b.color = p.tile_top
		b.add_box(Vector3(w, 0.06, d), Vector3(0.0, y, 0.0))
		b.color = p.accent
		b.transform = LowPolyKit.on_wall(0.0, d * 0.5, y)
		LowPolyKit.pane(b, -w * 0.5 + 0.09, -0.024, w * 0.5 - 0.09, 0.024, -0.003)
		b.transform = Transform3D.IDENTITY
	b.color = p.tile_top
	b.add_box(Vector3(w + 0.06, 0.06, d + 0.04), Vector3(0.0, h, 0.0))
	var box_colors: Array[Color] = [BRASS, TEAL.darkened(0.12), p.accent]
	var size := Vector3(0.6, 0.42, 0.44)
	for row: int in range(boards.size()):
		for col: int in range(3):
			b.color = box_colors[(row + col) % box_colors.size()]
			var x: float = -0.75 + 0.75 * float(col)
			var fit: Vector3 = size if row < 2 else Vector3(size.x, 0.30, size.z)         # 맨 위 칸은 낮은 상자(위판을 뚫지 않게)
			var base := Vector3(x, boards[row] + 0.03 + fit.y * 0.5, 0.0)
			if shape == 0:
				b.transform = Transform3D(Basis.IDENTITY, base)
				_carton(b, fit)
				b.transform = Transform3D.IDENTITY
				continue
			# 어지러움: 칸에서 빠져 바닥에 흩어진 것(각 줄 하나씩 — 셋) · 기울고 비뚤어진 것 · 비스듬히 기댄 것(맨 아래 칸 첫 상자)
			if col == (row + 1) % 3:
				var fx: float = -0.8 + 0.8 * float(row) + rng.randf_range(-0.15, 0.15)
				var fz: float = -d * 0.5 - 0.45 - rng.randf_range(0.0, 0.35)
				b.transform = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.7, 0.7)), Vector3(fx, size.y * 0.5, fz))
				_carton(b, size)
			elif row == 0 and col == 0:
				var lean: float = deg_to_rad(28.0)
				var lift: float = size.y * 0.5 * cos(lean) + size.x * 0.5 * sin(lean)
				b.transform = Transform3D(Basis(Vector3.FORWARD, lean), Vector3(x - 0.05, boards[0] + 0.03 + lift, -0.04))
				_carton(b, size)
			else:
				var tilt := Basis(Vector3.UP, rng.randf_range(-0.45, 0.45)) * Basis(Vector3.FORWARD, rng.randf_range(-0.2, 0.2))
				b.transform = Transform3D(tilt, base + Vector3(rng.randf_range(-0.1, 0.1), 0.02, rng.randf_range(-0.12, 0.02)))
				_carton(b, fit * (0.94 if row < 2 else 0.86))
			b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 상자 더미
## 상자 더미(창고 선반 거리 둘레): 깔판 + 쌓은 나무 상자(모양 0·1·2 = 1·2·3단). 단마다 조금 작아지고 조금 돌아간다(결정적). 상자 = 몸 + 면마다 위아래 테 · 빗댄 널 + 밝은 뚜껑. 예산 = hub_rock
static func crate_stack(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var tiers: int = clampi(shape, 0, 2) + 1
	var colors: Array[Color] = [BRASS, TEAL.darkened(0.12), p.accent]
	var yaws: Array[float] = [0.0, deg_to_rad(9.0), deg_to_rad(-7.0)]
	b.color = p.tile_side.darkened(0.2)
	b.add_box(Vector3(0.92, 0.1, 0.92), Vector3(0.0, 0.05, 0.0))
	var y: float = 0.1
	for k: int in range(tiers):
		var s: float = 0.8 - 0.06 * float(k)
		var hgt: float = 0.66 - 0.04 * float(k)
		var place := Transform3D(Basis(Vector3.UP, yaws[k]), Vector3(0.0, y, 0.0))
		b.transform = place
		b.color = colors[k]
		b.add_box(Vector3(s - 0.024, hgt, s - 0.024), Vector3(0.0, hgt * 0.5, 0.0))      # 테가 나온 만큼 몸을 줄여 바깥 크기는 그대로
		b.color = colors[k].lightened(0.24)
		var lid: float = s * 0.5 - 0.07
		b.add_quad_facing([Vector3(-lid, hgt + 0.003, -lid), Vector3(lid, hgt + 0.003, -lid), Vector3(lid, hgt + 0.003, lid), Vector3(-lid, hgt + 0.003, lid)], Vector3.UP)
		for f: int in range(4):
			b.transform = place * LowPolyKit.on_wall(PI * 0.5 * float(f), s * 0.5 - 0.012, 0.0)
			var x: float = s * 0.5 + 0.002
			b.color = p.tile_side
			LowPolyKit.pane(b, -x, 0.0, x, 0.1, -0.014)
			LowPolyKit.pane(b, -x, hgt - 0.1, x, hgt, -0.014)
			b.color = colors[k].darkened(0.26)
			var up: float = 1.0 if (f + k) % 2 == 0 else -1.0
			b.add_quad_facing([Vector3(-up * x * 0.94, 0.1, -0.010), Vector3(-up * x * 0.68, 0.1, -0.010), Vector3(up * x * 0.94, hgt - 0.1, -0.010), Vector3(up * x * 0.68, hgt - 0.1, -0.010)], Vector3.FORWARD)
		y += hgt
	b.transform = Transform3D.IDENTITY
	return b


# ================================================================================================ 컨베이어
## 컨베이어(허브 m04 — 보이기만, 올라타 실려 가기는 P6): 낮은 띠(윗면 CONVEYOR_TOP — 걸어 올라선다) = 받침 틀(옆 안전띠) + 마디 띠 + 놋쇠 가장자리 + 옆 굴림대 +
## 양 끝 드럼, 길이 = 앞뒤(Z), 보내는 방향 = 앞(−Z). size = 길이(m, 기본 CONVEYOR_DEFAULT_LENGTH). 모양 0 = 멈춤: 가늘고 흐린 화살표 줄 —
## 모양 1 = 돎: 넓고 밝은 화살표(accent) + 가장자리 청록 불빛(모양으로도 다르다)
static func conveyor(p: LowPolyPalette, shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var length: float = size if size > 0.0 else CONVEYOR_DEFAULT_LENGTH
	var hl: float = length * 0.5
	var hw: float = CONVEYOR_WIDTH * 0.5
	var b := LowPolyMeshBuilder.new()
	b.color = p.tile_side
	b.add_box(Vector3(CONVEYOR_WIDTH, 0.2, length - 0.3), Vector3(0.0, 0.1, 0.0))
	b.color = p.tile_side.darkened(0.42)
	b.add_box(Vector3(CONVEYOR_WIDTH - 0.16, CONVEYOR_TOP - 0.2, length - 0.04), Vector3(0.0, (CONVEYOR_TOP + 0.2) * 0.5, 0.0))
	b.color = p.tile_side.darkened(0.24)                                       # 띠 마디(윗면 바로 위 가는 줄)
	var seams: int = int(floor((length - 0.2) / 0.4))
	for k0: int in range(seams):
		var zs: float = (float(k0) - float(seams - 1) * 0.5) * 0.4 + 0.2
		var xs: float = hw - 0.09
		if absf(zs) > hl - 0.06:
			continue
		b.add_quad_facing([Vector3(-xs, CONVEYOR_TOP + 0.002, zs - 0.014), Vector3(xs, CONVEYOR_TOP + 0.002, zs - 0.014), Vector3(xs, CONVEYOR_TOP + 0.002, zs + 0.014), Vector3(-xs, CONVEYOR_TOP + 0.002, zs + 0.014)], Vector3.UP)
	b.color = BRASS
	for sx: float in [-1.0, 1.0]:
		b.add_box(Vector3(0.08, CONVEYOR_RAIL_TOP - 0.2, length - 0.3), Vector3(sx * (hw - 0.04), (CONVEYOR_RAIL_TOP + 0.2) * 0.5, 0.0))
	# 굴림대(옆에서 보이는 둥근 끝 — 약 1.2 m마다) · 양 끝 드럼(띠가 감기는 곳)
	b.color = p.tile_top.lightened(0.06)
	var rollers: int = maxi(int(round((length - 0.6) / 1.2)), 1)
	for i: int in range(rollers + 1):
		var z: float = lerpf(-hl + 0.45, hl - 0.45, float(i) / float(rollers))
		b.transform = Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(-hw - 0.03, 0.12, z))
		b.add_cylinder(0.09, 0.09, CONVEYOR_WIDTH + 0.06, 6, Vector3.ZERO, true, true)
	b.color = p.tile_side.darkened(0.42)
	for sz: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(-hw + 0.08, 0.13, sz * (hl - 0.13)))
		b.add_cylinder(0.13, 0.13, CONVEYOR_WIDTH - 0.16, 8, Vector3.ZERO, true, true)
	# 옆 안전띠(굴림대 사이 빗금 — 주황 대신 놋쇠 · 짙은 회색: 멈춘 띠에는 accent를 쓰지 않는다)
	for sx1: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.UP, -sx1 * PI * 0.5), Vector3(sx1 * hw, 0.0, 0.0))
		for i1: int in range(rollers):
			var za: float = lerpf(-hl + 0.45, hl - 0.45, float(i1) / float(rollers)) + 0.17
			var zb: float = lerpf(-hl + 0.45, hl - 0.45, float(i1 + 1) / float(rollers)) - 0.17
			for k1: int in range(3):
				var u0: float = lerpf(za, zb, (float(k1) + 0.1) / 3.0)
				b.color = BRASS if k1 % 2 == 0 else p.tile_side.darkened(0.4)
				var u1: float = u0 + (zb - za) * 0.2
				b.add_quad_facing([Vector3(u0, 0.04, -0.003), Vector3(u1, 0.04, -0.003), Vector3(u1 + 0.07, 0.16, -0.003), Vector3(u0 + 0.07, 0.16, -0.003)], Vector3.FORWARD)
	b.transform = Transform3D.IDENTITY
	# 화살표(띠 윗면 바로 위, 앞 −Z를 가리키는 V)
	var arrows: int = maxi(int(floor((length - 0.5) / CONVEYOR_ARROW_PITCH)), 1)
	var first: float = -float(arrows - 1) * CONVEYOR_ARROW_PITCH * 0.5
	var y: float = CONVEYOR_TOP + 0.004
	var arm: float = 0.07 if shape == 0 else 0.13
	var span: float = 0.26 if shape == 0 else 0.4
	b.color = p.tile_side.darkened(0.42).lerp(DEVICE_OFF, 0.55) if shape == 0 else p.accent
	for k: int in range(arrows):
		var z0: float = first + CONVEYOR_ARROW_PITCH * float(k)
		var tip := Vector3(0.0, y, z0 - span * 0.5)
		for sx2: float in [-1.0, 1.0]:
			var outer := Vector3(sx2 * span, y, z0 + span * 0.5)
			b.add_quad_facing([tip, outer, outer + Vector3(0.0, 0.0, arm * 1.4), tip + Vector3(0.0, 0.0, arm * 1.4)], Vector3.UP)
	if shape == 1:
		b.color = TEAL
		var lights: int = maxi(int(floor(length / 1.6)), 1)
		for i2: int in range(lights):
			var lz: float = lerpf(-hl + 0.5, hl - 0.5, (float(i2) + 0.5) / float(lights))
			for sx3: float in [-1.0, 1.0]:
				b.add_box(Vector3(0.05, 0.03, 0.18), Vector3(sx3 * (hw - 0.04), CONVEYOR_RAIL_TOP - 0.01, lz))   # 가장자리 위로 5 mm(계단 높이 아래)
	return b


# ================================================================================================ 충전기
## 충전기(충전소 마당 — 도·레·미): 팔각 발판(가장자리 안전띠 · 가운데 고리 줄) + 뒤(+Z) 기둥(번개 화면 · 냉각 골) + 앞으로 뻗은 팔(Γ — 로봇 몸처럼 보이지 않게) + 기둥 앞 소켓 + 줄과 플러그.
## 모양 0 = 꺼짐: 플러그가 발판 앞에 내려가 누웠고 줄이 늘어졌다 · 모양 1 = 켜짐: 플러그가 소켓에 꽂혔고 팔 밑에 빛 띠 + 발판 고리 · 번개가 켜진 장치 색
static func charger(p: LowPolyPalette, shape: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(3151, 0)
	var b := LowPolyMeshBuilder.new()
	var on: bool = shape == 1
	var lit: Color = DEVICE_ON if on else DEVICE_OFF
	var col_z: float = 0.55
	var col_h: float = 1.5
	var off: float = PI / 8.0
	b.color = p.tile_side
	b.add_cylinder(0.78, 0.74, 0.1, 8, Vector3.ZERO, false, true, off)
	LowPolyKit.poly_tiles(b, 8, off, 0.56, 0.71, 0.104, 3, 0.0, [BRASS, p.tile_side.darkened(0.35)], rng)
	b.color = lit
	b.add_cylinder(0.5, 0.5, 0.012, 8, Vector3(0.0, 0.1, 0.0), false, true, off)
	b.color = p.tile_side.lightened(0.08)
	b.add_cylinder(0.36, 0.36, 0.014, 8, Vector3(0.0, 0.1, 0.0), false, true, off)
	b.color = lit
	b.add_fan_facing(PackedVector3Array([Vector3(-0.02, 0.118, 0.2), Vector3(0.12, 0.118, -0.04), Vector3(0.0, 0.118, 0.0)]), Vector3.UP)
	b.add_fan_facing(PackedVector3Array([Vector3(0.02, 0.118, -0.2), Vector3(-0.12, 0.118, 0.04), Vector3(0.0, 0.118, 0.0)]), Vector3.UP)
	b.color = p.tile_top
	b.add_box(Vector3(0.26, col_h, 0.26), Vector3(0.0, col_h * 0.5, col_z), 0.04)
	b.add_box(Vector3(0.18, 0.12, 0.8), Vector3(0.0, col_h - 0.08, col_z - 0.4), 0.03)
	b.color = p.tile_side
	for sx0: float in [-1.0, 1.0]:                                                    # 옆 냉각 골
		b.transform = Transform3D(Basis(Vector3.UP, -sx0 * PI * 0.5), Vector3(sx0 * 0.13, 0.0, col_z))
		for k: int in range(4):
			LowPolyKit.board(b, -0.075, 0.42 + 0.1 * float(k), 0.075, 0.47 + 0.1 * float(k), 0.02)
	# 번개 화면(기둥 앞, 소켓 위)
	b.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 1.2, col_z - 0.13))
	b.color = p.tile_side.darkened(0.42)
	LowPolyKit.board(b, -0.09, -0.12, 0.09, 0.12, 0.012)
	b.color = lit
	b.add_fan_facing(PackedVector3Array([Vector3(0.03, 0.09, -0.016), Vector3(-0.055, -0.015, -0.016), Vector3(0.01, 0.0, -0.016)]), Vector3.FORWARD)
	b.add_fan_facing(PackedVector3Array([Vector3(-0.03, -0.09, -0.016), Vector3(0.055, 0.015, -0.016), Vector3(-0.01, 0.0, -0.016)]), Vector3.FORWARD)
	b.transform = Transform3D.IDENTITY
	b.color = BRASS
	b.add_box(Vector3(0.32, 0.08, 0.32), Vector3(0.0, col_h + 0.02, col_z))
	b.add_box(Vector3(0.32, 0.06, 0.32), Vector3(0.0, 0.13, col_z))
	b.add_box(Vector3(0.18, 0.18, 0.03), Vector3(0.0, 0.9, col_z - 0.14))                       # 소켓 판
	b.color = p.tile_side.darkened(0.45)
	b.add_box(Vector3(0.08, 0.08, 0.02), Vector3(0.0, 0.9, col_z - 0.16))                       # 소켓 구멍
	var cable: Color = p.tile_side.darkened(0.3)
	var plug_at: Vector3
	var pts: Array[Vector3] = []
	if on:
		plug_at = Vector3(0.0, 0.9, col_z - 0.25)
		pts = [Vector3(0.13, 0.18, col_z), Vector3(0.21, 0.26, col_z - 0.18), Vector3(0.21, 0.44, col_z - 0.32), Vector3(0.12, 0.66, col_z - 0.35), plug_at + Vector3(0.0, -0.07, 0.0)]
		b.color = DEVICE_ON
		b.add_box(Vector3(0.1, 0.03, 0.62), Vector3(0.0, col_h - 0.155, col_z - 0.42))              # 팔 밑 빛 띠
	else:
		plug_at = Vector3(0.2, 0.16, -0.5)
		pts = [Vector3(0.13, 0.18, col_z), Vector3(0.27, 0.13, 0.3), Vector3(0.3, 0.13, 0.05), Vector3(0.36, 0.13, -0.25), plug_at + Vector3(0.0, 0.0, 0.08)]
	b.color = cable
	for i: int in range(pts.size() - 1):
		LowPolyCosmetics.rod(b, pts[i], pts[i + 1], 0.05)
	b.color = p.accent
	if on:
		b.add_box(Vector3(0.14, 0.14, 0.18), plug_at)
	else:
		b.add_box(Vector3(0.14, 0.1, 0.18), plug_at)
		b.color = BRASS
		for sx: float in [-0.035, 0.035]:
			b.add_box(Vector3(0.02, 0.02, 0.06), plug_at + Vector3(sx, 0.0, -0.11))
	return b


# ================================================================================================ 톱니바퀴
## 톱니바퀴(홀 벽·언덕 장식 — 마커를 돌린다): x-y 평면(앞 −Z를 본다), 원점 = 중심축, 톱니 GEAR_TEETH. size = 반지름(톱니 끝, 기본
## GEAR_DEFAULT_RADIUS). 놋쇠 몸 + 앞면 도드라진 테 · 부채꼴 창 5(살이 보인다) + 가운데 축통 · 볼트
static func gear(p: LowPolyPalette, _shape: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var radius: float = size if size > 0.0 else GEAR_DEFAULT_RADIUS
	var root_r: float = radius * 0.8
	var thick: float = clampf(radius * 0.18, 0.07, 0.45)
	var hz: float = thick * 0.5
	var b := LowPolyMeshBuilder.new()
	var profile := PackedVector2Array()
	var pitch: float = TAU / float(GEAR_TEETH)
	for t: int in range(GEAR_TEETH):
		var c: float = pitch * float(t)       # 톱니 가운데 각(0 = +X)
		profile.append(Vector2(cos(c - pitch * 0.3), sin(c - pitch * 0.3)) * root_r)
		profile.append(Vector2(cos(c - pitch * 0.17), sin(c - pitch * 0.17)) * radius)
		profile.append(Vector2(cos(c + pitch * 0.17), sin(c + pitch * 0.17)) * radius)
		profile.append(Vector2(cos(c + pitch * 0.3), sin(c + pitch * 0.3)) * root_r)
	var n: int = profile.size()
	b.color = BRASS
	for i: int in range(n):
		var j: int = (i + 1) % n
		var a := Vector3(profile[i].x, profile[i].y, 0.0)
		var c2 := Vector3(profile[j].x, profile[j].y, 0.0)
		b.add_triangle_facing(Vector3(0.0, 0.0, -hz), a + Vector3(0.0, 0.0, -hz), c2 + Vector3(0.0, 0.0, -hz), Vector3.FORWARD)
		b.add_triangle_facing(Vector3(0.0, 0.0, hz), a + Vector3(0.0, 0.0, hz), c2 + Vector3(0.0, 0.0, hz), Vector3.BACK)
		var e: Vector2 = profile[j] - profile[i]
		b.add_quad_facing([a + Vector3(0.0, 0.0, -hz), c2 + Vector3(0.0, 0.0, -hz), c2 + Vector3(0.0, 0.0, hz), a + Vector3(0.0, 0.0, hz)],
				Vector3(e.y, -e.x, 0.0))
	# 앞면 무늬: 테(밝은 놋쇠) · 부채꼴 창 5(짙은 바탕 — 사이가 살) · 축통 · 볼트
	b.color = BRASS.lightened(0.22)
	LowPolyKit.trim(b, LowPolyKit.circle(radius * 0.62, 15), LowPolyKit.circle(radius * 0.72, 15), thick * 0.12, true, hz)
	b.color = p.tile_side.darkened(0.30)
	for k: int in range(5):
		var a0: float = TAU * (float(k) + 0.14) / 5.0
		var a1: float = TAU * (float(k) + 0.86) / 5.0
		var am: float = (a0 + a1) * 0.5
		b.add_fan_facing(PackedVector3Array([Vector3(cos(a0) * radius * 0.28, sin(a0) * radius * 0.28, -hz - 0.004), Vector3(cos(a0) * radius * 0.56, sin(a0) * radius * 0.56, -hz - 0.004),
				Vector3(cos(am) * radius * 0.6, sin(am) * radius * 0.6, -hz - 0.004), Vector3(cos(a1) * radius * 0.56, sin(a1) * radius * 0.56, -hz - 0.004), Vector3(cos(a1) * radius * 0.28, sin(a1) * radius * 0.28, -hz - 0.004)]), Vector3.FORWARD)
	b.color = p.tile_side
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.0, -hz - 0.06))
	b.add_cylinder(radius * 0.18, radius * 0.18, thick + 0.12, 8, Vector3.ZERO, true, true, PI / 8.0)
	b.transform = Transform3D.IDENTITY
	b.color = p.accent
	LowPolyKit.plaque(b, LowPolyKit.circle(radius * 0.08, 6), 0.02, hz + 0.06)
	return b


# ================================================================================================ 비눗방울 통풍구
## 비눗방울 통풍구(굴뚝 대신 — 월드 파일 분위기 행): 깎은 상자 받침(앞 청록 불빛 · 압력계 · 볼트) + 이음매 있는 관(놋쇠 고리 2) + 벌어진 입(안 어둡게 · 놋쇠 살 3) +
## 입 위 둥근 구름 방울 셋(올라갈수록 작게, fog 쪽 흰빛). 효과 `core.fx.bubbles` 자리 = BUBBLE_VENT_MOUTH
static func bubble_vent(p: LowPolyPalette, _shape: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(3201, 0)
	var b := LowPolyMeshBuilder.new()
	var off: float = PI / 8.0
	b.color = p.tile_side
	b.add_box(Vector3(1.2, 0.35, 1.2), Vector3(0.0, 0.175, 0.0), 0.05)
	b.color = p.tile_side.lightened(0.16)
	for sx: float in [-0.46, 0.46]:
		for sz: float in [-0.46, 0.46]:
			b.add_cylinder(0.055, 0.045, 0.03, 5, Vector3(sx, 0.35, sz), false, true)
	b.color = TEAL
	b.add_box(Vector3(0.3, 0.08, 0.03), Vector3(0.0, 0.2, -0.61))
	LowPolyKit.masonry(b, 8, off, 0.38, 0.34, 0.35, 1.5, 3, 1, [p.tile_top, p.tile_top.lightened(0.10), p.tile_top.darkened(0.06)], p.tile_side.darkened(0.1), rng, 0.025, 0.010)
	b.color = BRASS
	for y: float in [0.62, 1.18]:
		b.add_cylinder(0.42, 0.41, 0.1, 8, Vector3(0.0, y, 0.0), true, true, off)
	# 압력계(앞) + 옆 굽은 관
	b.transform = LowPolyKit.on_wall(0.0, 0.34, 0.95)
	b.color = BRASS
	LowPolyKit.plaque(b, LowPolyKit.circle(0.13, 8, Vector2.ZERO, off), 0.06)
	b.color = LowPolyPalette.WHITE_SOFT
	LowPolyKit.plaque(b, LowPolyKit.circle(0.10, 8, Vector2.ZERO, off), 0.004, 0.06)
	b.color = p.accent
	LowPolyKit.beam(b, Vector2(0.0, -0.02), Vector2(0.05, 0.065), 0.022, 0.0, 0.069)
	b.transform = Transform3D.IDENTITY
	b.color = TEAL.darkened(0.10)
	b.add_cylinder(0.07, 0.07, 0.55, 6, Vector3(0.47, 0.35, 0.12), false, true)
	LowPolyCosmetics.rod(b, Vector3(0.47, 0.85, 0.12), Vector3(0.25, 0.98, 0.08), 0.12)
	b.color = p.tile_top.lightened(0.08)
	var mouth_y: float = 1.5
	b.add_cylinder(0.34, 0.5, 0.25, 8, Vector3(0.0, mouth_y, 0.0), false, false, off)
	b.color = BRASS
	b.add_cylinder(0.505, 0.505, 0.05, 8, Vector3(0.0, mouth_y + 0.2, 0.0), false, false, off)
	b.color = p.tile_side.darkened(0.45)
	b.add_disc(0.45, 8, Vector3(0.0, mouth_y + 0.2, 0.0), true)
	b.color = BRASS
	for x: float in [-0.22, 0.0, 0.22]:
		b.add_box(Vector3(0.05, 0.04, 0.9 - absf(x) * 1.2), Vector3(x, mouth_y + 0.23, 0.0))
	var puff: Color = LowPolyPalette.WHITE_SOFT.lerp(p.fog, 0.4)
	# 방울은 바람에 밀리듯 비스듬히(+X) 오르며 작아지고 납작하다 — 곧게 쌓인 공(눈사람)으로 읽히지 않게 사이를 띄운다
	var puffs: Array[Vector4] = [Vector4(0.05, 2.02, 0.0, 0.4), Vector4(0.4, 2.62, 0.04, 0.31), Vector4(0.74, 3.1, -0.03, 0.23)]
	for k: int in range(puffs.size()):
		var q: Vector4 = puffs[k]
		b.color = puff if k % 2 == 0 else puff.darkened(0.04)
		b.add_sphere(Vector3(q.w * 1.1, q.w * 0.78, q.w), 8, 4, Vector3(q.x, q.y, q.z), 0.2 * float(k))
	return b


# ------------------------------------------------------------------------------------------------ 도우미
## (P5-I0 CR-WB2) 판(slab)·막대(rod)는 LowPolyCosmetics의 공유 부품 도우미를 쓴다(같은 동작 — 중복 없앰)
## x-y 평면 원(정 n각형) 꼭짓점 — z 고정
static func _ring_xy(radius: float, n: int, z: float, center: Vector2 = Vector2.ZERO) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i: int in range(n):
		var a: float = TAU * float(i) / float(n)
		out.append(Vector3(center.x + cos(a) * radius, center.y + sin(a) * radius, z))
	return out


static func _rng(salt: int, shape: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = salt * 7919 + shape * 104729
	return rng


## 홀 앞면(z = −hd): 왼쪽 미닫이문(골 문짝 + 놋쇠 틀 · 손잡이 · 위 등) · 오른쪽 큰 창(유리 + 틀 + 살) · 문 앞 디딤판(안전띠)
static func _hall_front(b: LowPolyMeshBuilder, p: LowPolyPalette, hd: float) -> void:
	var front: float = -hd
	var door_x: float = -1.55
	b.color = p.tile_side.darkened(0.18)
	b.add_box(Vector3(2.2, 2.0, 0.08), Vector3(door_x, HALL_PLINTH + 1.0, front - 0.03))
	for k: int in range(8):                                                   # 접이문 골(밝고 어두운 줄)
		b.color = p.tile_side.darkened(0.30) if k % 2 == 0 else p.tile_side.darkened(0.06)
		b.transform = Transform3D(Basis.IDENTITY, Vector3(door_x, HALL_PLINTH, front - 0.072))
		LowPolyKit.pane(b, -1.06, 0.06 + 0.24 * float(k), 1.06, 0.06 + 0.24 * float(k + 1) - 0.02, 0.0)
	b.color = p.accent
	LowPolyKit.board(b, -0.35, 0.86, 0.35, 0.96, 0.03)
	b.transform = Transform3D.IDENTITY
	b.color = BRASS
	b.add_box(Vector3(0.14, 2.1, 0.12), Vector3(door_x - 1.17, HALL_PLINTH + 1.05, front - 0.05))
	b.add_box(Vector3(0.14, 2.1, 0.12), Vector3(door_x + 1.17, HALL_PLINTH + 1.05, front - 0.05))
	b.add_box(Vector3(2.48, 0.14, 0.12), Vector3(door_x, HALL_PLINTH + 2.1, front - 0.05))
	b.color = p.accent.lightened(0.45)
	b.add_box(Vector3(0.5, 0.1, 0.1), Vector3(door_x, HALL_PLINTH + 2.28, front - 0.05))
	var win_x: float = 1.75
	var win_y: float = HALL_PLINTH + 1.45
	b.color = TEAL
	b.add_box(Vector3(2.0, 1.2, 0.05), Vector3(win_x, win_y, front - 0.02))
	b.color = TEAL.lightened(0.42)
	for x0: float in [-0.75, 0.2]:
		b.add_quad_facing([Vector3(win_x + x0, win_y - 0.58, front - 0.049), Vector3(win_x + x0 + 0.2, win_y - 0.58, front - 0.049), Vector3(win_x + x0 + 0.62, win_y + 0.58, front - 0.049), Vector3(win_x + x0 + 0.42, win_y + 0.58, front - 0.049)], Vector3.FORWARD)
	b.color = BRASS
	b.add_box(Vector3(2.16, 0.1, 0.1), Vector3(win_x, win_y + 0.65, front - 0.05))
	b.add_box(Vector3(2.16, 0.1, 0.1), Vector3(win_x, win_y - 0.65, front - 0.05))
	b.add_box(Vector3(0.1, 1.2, 0.1), Vector3(win_x - 1.03, win_y, front - 0.05))
	b.add_box(Vector3(0.1, 1.2, 0.1), Vector3(win_x + 1.03, win_y, front - 0.05))
	b.add_box(Vector3(0.06, 1.2, 0.07), Vector3(win_x, win_y, front - 0.05))
	b.add_box(Vector3(2.0, 0.05, 0.07), Vector3(win_x, win_y + 0.1, front - 0.05))
	# 문 앞 디딤판
	b.color = p.tile_side.lightened(0.1)
	b.add_box(Vector3(2.4, 0.12, 0.7), Vector3(door_x, 0.06, front - 0.45))
	for k2: int in range(10):
		b.color = p.accent if k2 % 2 == 0 else p.tile_side.darkened(0.3)
		var x1: float = door_x - 1.2 + 0.24 * float(k2)
		b.add_quad_facing([Vector3(x1, 0.123, front - 0.8), Vector3(x1 + 0.24, 0.123, front - 0.8), Vector3(x1 + 0.24, 0.123, front - 0.68), Vector3(x1, 0.123, front - 0.68)], Vector3.UP)


## 상자 하나(현재 색): 몸 + 밝은 테이프 줄(위 · 앞) + 앞 이름표
static func _carton(b: LowPolyMeshBuilder, size: Vector3) -> void:
	var body: Color = b.color
	var h: Vector3 = size * 0.5
	b.add_box(size)
	b.color = body.lightened(0.34)
	b.add_quad_facing([Vector3(-0.05, h.y + 0.002, -h.z), Vector3(0.05, h.y + 0.002, -h.z), Vector3(0.05, h.y + 0.002, h.z), Vector3(-0.05, h.y + 0.002, h.z)], Vector3.UP)
	LowPolyKit.pane(b, -0.05, h.y * 0.1, 0.05, h.y, -h.z - 0.002)
	b.color = LowPolyPalette.WHITE_SOFT
	LowPolyKit.pane(b, h.x * 0.30, -h.y * 0.72, h.x * 0.86, -h.y * 0.18, -h.z - 0.002)
	b.color = body
