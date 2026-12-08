class_name LowPolyPuzzle
extends RefCounted
## 퍼즐 보드 조각 생성기(ADR-0010 결정 1·2, GAME_DESIGN §4.2.3·§9.1 A4 — 떠 있는 타일 발판) — P3-C 단계 2.
## 타일 5종(DATA_MODEL §6.4: ground·goal·wall·water·void — void는 그리지 않는다) + 높이 기둥 + 오브젝트 13종(gem·coin·key·package·switch·
## door·bridge·npc·obstacle·conveyor·device·fuel_cell·timed_platform)의 메시 + 보코 발밑 방향 화살표(GAME_DESIGN §3.2 D4·D5).
## 원점 = 칸 윗면 가운데(y = 0), 앞 = −Z(퍼즐 보드 북쪽). 색은 월드 팔레트(LowPolyPalette)에서 — 정점 색 + 공유 재질(MM-6).
## 다리(bridge)·바위(obstacle rock)·구름(timed_platform)은 허브 생성기(LowPolyProps)를 그대로 쓴다. NPC는 리그(RigFactory) — 메시 없음.
## 독자 디자인: 단순 도형 조합(보석 = 팔면 결정, 열쇠 = 고리 + 막대, 장치 = 상자 + 둥근 등) — 기존 게임·서비스의 모양을 따르지 않는다.
## (P4-FH RB-14 — GAME_DESIGN §4.2.3·§7.5 R2-013 차별 요소) 보석은 칸 위에 떠 있는 결정이 아니라 **덤불(짝수 variant)·받침대(홀수) 속에 박힌**
##   결정 + 위에 **손 아이콘 말풍선**("손으로 꺼내야 하는 것") — 길 바닥 동전(손 표시 없음)과 모양으로 가른다. 말풍선은 엇갈린 두 장(앞뒤·좌우 네 쪽에서
##   보임 — 보드 카메라 회전 Q/R).
## 삼각형 예산 = PERFORMANCE_PLAN §5.2(board_tile 60 · puzzle_entity 400 · door·device 800 — tests/performance/budgets.json, PB-T01).

const TILE_SIZE: float = 0.96            # 칸 1 m − 틈 0.04 m(GAME_DESIGN §9.1 A4)
const TILE_DEPTH: float = 0.5            # 높이 한 단(BoardView.HEIGHT_STEP)
const WATER_DROP: float = 0.16           # 물 표면 = 땅 윗면 아래
const WALL_RISE: float = 0.7             # 벽 = 바닥 윗면 위로 솟음

const GEM_COLOR: Color = Color("#5AD7E8")
const HAND_CUE_EDGE: Color = Color("#2E3A4B")     # (RB-14) 손 말풍선 테두리
const HAND_CUE_BUBBLE: Color = Color("#FFF8EC")   # 말풍선 바탕
const HAND_CUE_HAND: Color = Color("#FF7A59")     # 손(보코 코랄)
const HAND_CUE_Y: float = 0.8                     # 말풍선 가운데 높이(결정 꼭대기 0.6 위)
const NEST_TOP: float = 0.4                       # 덤불·받침대가 결정을 감싸는 높이(결정 가장 넓은 곳 0.38 위 — 아래 반이 묻힘)
const COIN_COLOR: Color = Color("#FFC93C")
const KEY_COLOR: Color = Color("#F2B233")
const PACKAGE_COLOR: Color = Color("#C98B55")
const PACKAGE_BAND: Color = Color("#F4E3C1")
const SWITCH_BASE: Color = Color("#6B7A8F")
const SWITCH_KNOB: Color = Color("#FF6F61")
const DOOR_FRAME: Color = Color("#8A5A3B")
const DOOR_PANEL: Color = Color("#B9774E")
const CRATE_COLOR: Color = Color("#C49A6C")
const CONVEYOR_BELT: Color = Color("#4C566A")
const CONVEYOR_ARROW: Color = Color("#FFE27A")
const DEVICE_BODY: Color = Color("#7FA7C9")
const DEVICE_LAMP: Color = Color("#FFF4C2")
const FUEL_BODY: Color = Color("#5CCB8F")
const FUEL_CAP: Color = Color("#E9F7EE")
const WATER_COLOR: Color = Color("#4FA8E8")
const GOAL_FLAG: Color = Color("#FF7A59")


# ---------------------------------------------------------------- 타일(board_tile ≤ 60)

## 땅 타일 = 허브 보드 타일 그대로(잔디 윗면 + 흙 옆면, 36)
static func tile_ground(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	return LowPolyTerrain.tile(p.grass(), p.dirt(), TILE_SIZE, TILE_DEPTH, 0.04)


## 목표 칸: 윗면이 월드 강조색으로 밝은 타일(36) — 깃발은 따로(piece_goal_flag)
static func tile_goal(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	return LowPolyTerrain.tile(p.accent.lerp(Color.WHITE, 0.25), p.dirt(), TILE_SIZE, TILE_DEPTH, 0.04)


## 벽: 바위 색 블록(깊이 = 한 단 + WALL_RISE). 원점 = 벽 윗면 — BoardView가 칸 바닥 윗면보다 WALL_RISE 위에 둔다(36)
static func tile_wall(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	return LowPolyTerrain.tile(p.rock(), p.rock_dark(), TILE_SIZE, TILE_DEPTH + WALL_RISE, 0.06)


## 물: 칸 윗면보다 조금 낮은 물 면 + 짧은 옆 테두리(10)
static func tile_water(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var h: float = TILE_SIZE * 0.5
	var y: float = -WATER_DROP
	b.color = WATER_COLOR
	b.add_fan_facing(PackedVector3Array([Vector3(-h, y, -h), Vector3(h, y, -h), Vector3(h, y, h), Vector3(-h, y, h)]), Vector3.UP)
	b.color = WATER_COLOR.darkened(0.25)
	var corners: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for k: int in range(4):
		var c0: Vector2 = corners[k] * h
		var c1: Vector2 = corners[(k + 1) % 4] * h
		var out := Vector3((c0.x + c1.x) * 0.5, 0.0, (c0.y + c1.y) * 0.5)
		b.add_quad_facing([Vector3(c0.x, y, c0.y), Vector3(c1.x, y, c1.y), Vector3(c1.x, -TILE_DEPTH, c1.y),
				Vector3(c0.x, -TILE_DEPTH, c0.y)], out)
	return b


## 높이 기둥 한 단(흙 상자 0.96 × 0.5 × 0.96, 윗면 = 원점) — 높이 h 칸 밑에 h개 쌓는다(12)
static func tile_pillar(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.dirt().darkened(0.08)
	b.add_box(Vector3(TILE_SIZE, TILE_DEPTH, TILE_SIZE), Vector3(0.0, -TILE_DEPTH * 0.5, 0.0))
	return b


# ---------------------------------------------------------------- 오브젝트(puzzle_entity ≤ 400, door·device ≤ 800)

## 목표 깃발(목표 칸 표시): 기둥 + 삼각 깃발
static func piece_goal_flag(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.wood()
	b.add_cylinder(0.03, 0.03, 0.8, 6, Vector3(0.28, 0.0, 0.28))
	b.color = GOAL_FLAG
	b.add_prism(0.3, 0.22, 0.03, Vector3(0.43, 0.66, 0.28))
	b.color = p.accent
	b.add_cylinder(0.12, 0.1, 0.04, 8, Vector3(0.28, 0.0, 0.28))
	return b


## 보석: 팔면 결정(위 뾰족 + 아래 짧게 — 0.24~0.6 m) + 그 아래 반을 감싼 둥지(짝수 variant = 덤불 · 홀수 = 받침대 — 바닥에 붙음) +
## 위에 손 아이콘 말풍선(HAND_CUE_Y — RB-14 · R2-013). 삼각형 ≤ puzzle_entity
static func piece_gem(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = GEM_COLOR if variant % 2 == 0 else GEM_COLOR.lerp(Color("#B47CFF"), 0.6)
	b.add_cylinder(0.16, 0.0, 0.22, 6, Vector3(0.0, 0.38, 0.0), false, false)
	b.color = b.color.darkened(0.2)
	b.add_cylinder(0.0, 0.16, 0.14, 6, Vector3(0.0, 0.24, 0.0), false, false)
	if variant % 2 == 0:
		_gem_bush(b, p)
	else:
		_gem_pedestal(b, p)
	_hand_cue(b, Vector3(0.0, HAND_CUE_Y, 0.0))
	return b


## 덤불 둥지: 낮은 둔덕 + 결정 둘레 잎 덩이 7개(높이를 번갈아 — 위 끝 ≈ NEST_TOP). 결정 아래 반이 잎 속에 묻힌다
static func _gem_bush(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.color = p.foliage()
	b.add_dome(Vector3(0.3, 0.12, 0.3), 8, 2, Vector3.ZERO)
	var lumps: int = 7
	for i: int in range(lumps):
		var ang: float = TAU * float(i) / float(lumps) + 0.3
		var r: float = 0.2 if i % 2 == 0 else 0.18
		var h: float = NEST_TOP - 0.12 if i % 2 == 0 else NEST_TOP - 0.16
		b.color = p.foliage() if i % 2 == 0 else p.foliage_light()
		b.add_sphere(Vector3(0.12, 0.12, 0.12), 6, 3, Vector3(cos(ang) * r, h, sin(ang) * r), ang)


## 받침대 둥지: 돌 밑판 + 기둥 + 위가 벌어진 잔(결정 아래 반이 잔 속) + 결정을 잡는 발톱 4개
static func _gem_pedestal(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	b.color = p.rock_dark()
	b.add_cylinder(0.22, 0.19, 0.06, 8, Vector3.ZERO)
	b.color = p.rock()
	b.add_cylinder(0.11, 0.11, 0.18, 8, Vector3(0.0, 0.06, 0.0), false, true)
	b.add_cylinder(0.11, 0.2, 0.1, 8, Vector3(0.0, 0.24, 0.0), false, false)
	b.color = p.rock_dark()
	for i: int in range(4):
		var ang: float = TAU * float(i) / 4.0 + PI * 0.25
		b.add_box(Vector3(0.05, NEST_TOP - 0.3, 0.05), Vector3(cos(ang) * 0.17, 0.3 + (NEST_TOP - 0.3) * 0.5, sin(ang) * 0.17))


## 손 아이콘 말풍선(at = 가운데): 세운 둥근 판(테두리 + 바탕) + 아래 꼬리 + 손바닥·손가락 4·엄지 — 앞뒤 두 면, 엇갈린 두 장(XY·ZY 평면)
static func _hand_cue(b: LowPolyMeshBuilder, at: Vector3) -> void:
	var saved: Transform3D = b.transform
	for k: int in range(2):
		b.transform = saved * Transform3D(Basis(Vector3.UP, PI * 0.5 * float(k)), at)
		for side: float in [1.0, -1.0]:
			var n := Vector3(0.0, 0.0, side)
			b.color = HAND_CUE_EDGE
			_flat_disc(b, 0.125, 10, 0.0, n)
			b.add_fan_facing(PackedVector3Array([Vector3(-0.045, -0.09, 0.0), Vector3(0.0, -0.19, 0.0), Vector3(0.045, -0.09, 0.0)]), n)
			b.color = HAND_CUE_BUBBLE
			_flat_disc(b, 0.105, 10, 0.003 * side, n)
			b.add_fan_facing(PackedVector3Array([Vector3(-0.03, -0.09, 0.003 * side), Vector3(0.0, -0.165, 0.003 * side),
					Vector3(0.03, -0.09, 0.003 * side)]), n)
			b.color = HAND_CUE_HAND
			var z: float = 0.006 * side
			_flat_rect(b, Vector2(-0.042, -0.058), Vector2(0.042, 0.004), z, n)              # 손바닥
			for f: int in range(4):
				var x: float = -0.033 + 0.022 * float(f)
				var top: float = 0.05 if f == 0 or f == 3 else 0.062
				_flat_rect(b, Vector2(x - 0.009, 0.0), Vector2(x + 0.009, top), z, n)       # 손가락
			_flat_rect(b, Vector2(-0.072, -0.04), Vector2(-0.04, -0.016), z, n)            # 엄지
	b.transform = saved


## z 평면의 원판(법선 n = ±Z) — 반지름 r, 꼭짓점 segs
static func _flat_disc(b: LowPolyMeshBuilder, r: float, segs: int, z: float, n: Vector3) -> void:
	var pts := PackedVector3Array()
	for i: int in range(segs):
		var ang: float = TAU * float(i) / float(segs)
		pts.append(Vector3(cos(ang) * r, sin(ang) * r, z))
	b.add_fan_facing(pts, n)


static func _flat_rect(b: LowPolyMeshBuilder, lo: Vector2, hi: Vector2, z: float, n: Vector3) -> void:
	b.add_quad_facing([Vector3(lo.x, lo.y, z), Vector3(hi.x, lo.y, z), Vector3(hi.x, hi.y, z), Vector3(lo.x, hi.y, z)], n)


## 동전: 납작한 원기둥(세움) + 가운데 띠
static func piece_coin(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = COIN_COLOR
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.32, 0.03))
	b.add_cylinder(0.16, 0.16, 0.06, 10, Vector3.ZERO)
	b.color = COIN_COLOR.darkened(0.15)
	b.add_cylinder(0.08, 0.08, 0.07, 6, Vector3(0.0, -0.005, 0.0))
	return b


## 열쇠: 고리(토러스) + 막대 + 이 2개 — 눕힌 채 살짝 기울여 떠 있음
static func piece_key(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = KEY_COLOR
	b.transform = Transform3D(Basis(Vector3.BACK, deg_to_rad(18.0)), Vector3(0.0, 0.3, 0.0))
	b.add_torus(0.09, 0.03, 8, 4, Vector3(-0.14, 0.0, 0.0))
	b.add_box(Vector3(0.26, 0.05, 0.05), Vector3(0.06, 0.0, 0.0))
	b.add_box(Vector3(0.04, 0.05, 0.08), Vector3(0.15, 0.0, 0.05))
	b.add_box(Vector3(0.04, 0.05, 0.06), Vector3(0.08, 0.0, 0.04))
	return b


## 소포: 모서리 깎은 상자 + 끈 띠 2줄
static func piece_package(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = PACKAGE_COLOR
	b.add_box(Vector3(0.4, 0.3, 0.32), Vector3(0.0, 0.15, 0.0), 0.03)
	b.color = PACKAGE_BAND
	b.add_box(Vector3(0.06, 0.31, 0.33), Vector3(0.0, 0.15, 0.0))
	b.add_box(Vector3(0.41, 0.31, 0.06), Vector3(0.0, 0.15, 0.0))
	return b


## 스위치 받침(바닥 판 + 홈) — 손잡이는 따로(piece_lever, 상태마다 기울기)
static func piece_switch(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = SWITCH_BASE
	b.add_box(Vector3(0.5, 0.08, 0.5), Vector3(0.0, 0.04, 0.0), 0.02)
	b.color = SWITCH_BASE.darkened(0.3)
	b.add_box(Vector3(0.1, 0.02, 0.3), Vector3(0.0, 0.085, 0.0))
	return b


## 스위치 손잡이(원점 = 회전축, 위로 뻗음) — EntityView가 off/on에 따라 ±30° 기울인다
static func piece_lever(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = SWITCH_BASE.lightened(0.3)
	b.add_cylinder(0.025, 0.025, 0.26, 6, Vector3.ZERO)
	b.color = SWITCH_KNOB
	b.add_sphere(Vector3(0.06, 0.06, 0.06), 8, 4, Vector3(0.0, 0.28, 0.0))
	return b


## 문틀(양 기둥 + 윗보) — 문짝은 따로(piece_door_panel, 열리면 옆으로 돈다)
static func piece_door_frame(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = DOOR_FRAME
	b.add_box(Vector3(0.1, 1.0, 0.16), Vector3(-0.4, 0.5, 0.0), 0.02)
	b.add_box(Vector3(0.1, 1.0, 0.16), Vector3(0.4, 0.5, 0.0), 0.02)
	b.add_box(Vector3(0.9, 0.1, 0.18), Vector3(0.0, 1.03, 0.0), 0.02)
	return b


## 문짝(원점 = 왼쪽 경첩, 오른쪽으로 0.7 m) + 손잡이 + 열쇠 구멍 판
static func piece_door_panel(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = DOOR_PANEL
	b.add_box(Vector3(0.7, 0.92, 0.08), Vector3(0.35, 0.47, 0.0), 0.015)
	b.color = DOOR_PANEL.darkened(0.2)
	b.add_box(Vector3(0.6, 0.05, 0.09), Vector3(0.35, 0.3, 0.0))
	b.add_box(Vector3(0.6, 0.05, 0.09), Vector3(0.35, 0.7, 0.0))
	b.color = KEY_COLOR
	b.add_sphere(Vector3(0.035, 0.035, 0.035), 6, 4, Vector3(0.6, 0.5, -0.06))
	b.add_box(Vector3(0.08, 0.12, 0.02), Vector3(0.6, 0.38, -0.05))
	return b


## 나무 상자(장애물 crate)
static func piece_crate(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = CRATE_COLOR
	b.add_box(Vector3(0.7, 0.62, 0.7), Vector3(0.0, 0.31, 0.0), 0.04)
	b.color = p.wood().darkened(0.15)
	b.add_box(Vector3(0.72, 0.08, 0.72), Vector3(0.0, 0.08, 0.0))
	b.add_box(Vector3(0.72, 0.08, 0.72), Vector3(0.0, 0.54, 0.0))
	return b


## 컨베이어: 납작한 띠 판 + 노란 화살표 셋(앞 = −Z 방향으로 보낸다 — EntityView가 dir로 돌린다)
static func piece_conveyor(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = CONVEYOR_BELT
	b.add_box(Vector3(0.9, 0.06, 0.92), Vector3(0.0, 0.03, 0.0), 0.015)
	b.color = CONVEYOR_ARROW
	for k: int in range(3):
		var z: float = 0.28 - 0.28 * float(k)
		b.add_triangle_facing(Vector3(-0.18, 0.065, z + 0.06), Vector3(0.18, 0.065, z + 0.06), Vector3(0.0, 0.065, z - 0.12), Vector3.UP)
	return b


## 장치: 둥근 모서리 상자 몸 + 다리 + 앞 판 — 등은 따로(piece_device_lamp, on이면 밝게)
static func piece_device(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = DEVICE_BODY
	b.add_box(Vector3(0.56, 0.48, 0.44), Vector3(0.0, 0.32, 0.0), 0.05)
	b.color = DEVICE_BODY.darkened(0.35)
	b.add_box(Vector3(0.6, 0.08, 0.48), Vector3(0.0, 0.04, 0.0))
	b.add_box(Vector3(0.3, 0.16, 0.02), Vector3(0.0, 0.32, -0.225))
	return b


## 장치 등(반구) — 원점 = 장치 윗면 가운데
static func piece_device_lamp(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = DEVICE_LAMP
	b.add_dome(Vector3(0.12, 0.12, 0.12), 8, 3, Vector3.ZERO)
	return b


## 연료 전지: 원기둥 몸 + 밝은 뚜껑 + 띠
static func piece_fuel_cell(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = FUEL_BODY
	b.add_cylinder(0.12, 0.12, 0.34, 8, Vector3(0.0, 0.0, 0.0))
	b.color = FUEL_CAP
	b.add_cylinder(0.08, 0.06, 0.06, 8, Vector3(0.0, 0.34, 0.0))
	b.color = FUEL_BODY.darkened(0.3)
	b.add_cylinder(0.125, 0.125, 0.05, 8, Vector3(0.0, 0.14, 0.0), false, false)
	return b


# ---------------------------------------------------------------- 보코 방향 표시(GAME_DESIGN §3.2 D4·D5) — 재질은 BoardPresenter가 따로(맨 위)

## 발밑 V자 화살표(앞 = −Z): 납작한 두 팔
static func piece_arrow(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	var tip := Vector3(0.0, 0.0, -0.42)
	b.add_fan_facing(PackedVector3Array([tip, Vector3(0.3, 0.0, -0.14), Vector3(0.22, 0.0, -0.06), Vector3(0.0, 0.0, -0.3)]), Vector3.UP)
	b.add_fan_facing(PackedVector3Array([tip, Vector3(0.0, 0.0, -0.3), Vector3(-0.22, 0.0, -0.06), Vector3(-0.3, 0.0, -0.14)]), Vector3.UP)
	return b


## 회전 궤적(원호 화살표 — 반지름 0.36, 4분의 1 바퀴 + 끝 삼각형). 시계 방향 원본 — 왼쪽 회전은 x를 뒤집어 쓴다
static func piece_turn_arc(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	var segs: int = 8
	var r0: float = 0.32
	var r1: float = 0.4
	for i: int in range(segs):
		var a0: float = -PI * 0.5 + (PI * 0.5) * float(i) / float(segs)
		var a1: float = -PI * 0.5 + (PI * 0.5) * float(i + 1) / float(segs)
		b.add_quad_facing([Vector3(cos(a0) * r0, 0.0, sin(a0) * r0), Vector3(cos(a1) * r0, 0.0, sin(a1) * r0),
				Vector3(cos(a1) * r1, 0.0, sin(a1) * r1), Vector3(cos(a0) * r1, 0.0, sin(a0) * r1)], Vector3.UP)
	b.add_triangle_facing(Vector3(0.26, 0.0, 0.0), Vector3(0.46, 0.0, 0.0), Vector3(0.36, 0.0, 0.14), Vector3.UP)
	return b

