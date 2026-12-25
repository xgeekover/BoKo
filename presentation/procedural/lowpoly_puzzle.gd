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
const HAND_CUE_Y: float = 0.93                    # 말풍선 가운데 높이(꼬리 끝이 결정 꼭대기 0.68 위)
const NEST_TOP: float = 0.4                       # 덤불·받침대가 결정을 감싸는 높이(결정 가장 넓은 곳 0.38 위 — 아래 반이 묻힘)
const COIN_COLOR: Color = Color("#FFC93C")
const KEY_COLOR: Color = Color("#F2B233")
const PACKAGE_COLOR: Color = Color("#C98B55")
const PACKAGE_BAND: Color = Color("#F4E3C1")
const SWITCH_BASE: Color = Color("#6B7A8F")
const SWITCH_KNOB: Color = Color("#FF6F61")
const SWITCH_ON: Color = Color("#8CF08A")
const DOOR_FRAME: Color = Color("#8A5A3B")
const DOOR_STONE: Color = Color("#A9A3A6")
const DOOR_PANEL: Color = Color("#B9774E")
const CRATE_COLOR: Color = Color("#C49A6C")
const CONVEYOR_BELT: Color = Color("#4C566A")
const CONVEYOR_ARROW: Color = Color("#FFE27A")
const CONVEYOR_RAIL: Color = Color("#8FA0B8")
const DEVICE_BODY: Color = Color("#4F86D6")
const DEVICE_TRIM: Color = Color("#DCE7F5")
const DEVICE_FOOT: Color = Color("#3A4766")
const DEVICE_LAMP: Color = Color("#FFEE8C")
const DEVICE_LAMP_OFF: Color = Color("#5D6880")
const FUEL_BODY: Color = Color("#5CCB8F")
const FUEL_CAP: Color = Color("#E9F7EE")
const WATER_COLOR: Color = Color("#4FA8E8")
const ARROW_EDGE: Color = Color(0.10, 0.12, 0.25, 0.96)      # 재질 α(ActorView.ARROW_ALPHA)에 곱해진다
const GOAL_FLAG: Color = Color("#FF5F57")
const ARCH_Y: float = 0.80                        # 문 아치가 시작하는 높이


# ---------------------------------------------------------------- 타일(board_tile ≤ 60)

## (P6-AR — GAME_DESIGN §9.9 "타일 윗면 무늬 4종 — 기존 타일 생성기 인수", DATA_MODEL Theme.tile_style) 타일 variant = 무늬 번호.
## (D-193) 땅만이 아니라 목표 · 벽 · 물 · 기둥도 같은 variant로 그 월드의 재료가 된다(벽 = 바위 · 쇠 상자 · 나무 밑동 · 기계 기둥)
const TILE_STYLES: Array[StringName] = [&"grass", &"metal", &"forest", &"space"]
## 무늬 판 높이(윗면 y = 0 위 — 같은 면에 겹쳐 깜빡이지 않게) · 무늬가 들어가는 윗면 안쪽 반폭(테두리 빗면 안)
const PATTERN_LIFT: float = 0.004
const PATTERN_HALF: float = 0.4
## (D-193) 타일 모서리: 네 귀를 둥글게 깎고(CORNER) 윗변을 빗면으로(BEVEL) — 칸과 칸 사이 어두운 틈 + 밝은 테가 칸 경계를 말한다
const CORNER: float = 0.09
const BEVEL: float = 0.045
const LIP: float = 0.15                          # 윗면에서 풀(윗 재료)이 덮는 깊이


## tile_style 이름 → 타일 variant(모르는 이름 = 0 grass)
static func tile_style_variant(style: StringName) -> int:
	return maxi(TILE_STYLES.find(style), 0)


static func style_of(variant: int) -> StringName:
	return TILE_STYLES[posmod(variant, TILE_STYLES.size())]


## 무늬마다의 타일 재료 색: [윗면, 빗면 테, 윗 띠, 옆면]
static func tile_colors(p: LowPolyPalette, style: StringName) -> Array[Color]:
	match style:
		&"metal":
			return [p.tile_top.lightened(0.04), p.tile_top.lightened(0.34), p.tile_side.lightened(0.24), p.tile_side]
		&"forest":
			return [p.grass(), p.foliage_light().lightened(0.10), p.grass_deep().darkened(0.08), p.dirt()]
		&"space":
			return [p.tile_top, p.tile_top.lightened(0.5), p.accent.lerp(p.tile_side, 0.42), p.tile_side]
	return [p.grass(), p.grass_sun().lightened(0.13), p.grass_deep(), p.dirt()]


## 땅 타일 = 몸통(46 — 모든 무늬가 같은 모양) + (P6-AR) 윗면 무늬(≤ 14). 무늬 색 = 윗면 색을 밝게·어둡게(월드 팔레트를 따른다) —
## 무늬가 칸 경계·목표 칸보다 튀지 않게 옅게
static func tile_ground(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var style: StringName = style_of(variant)
	var b: LowPolyMeshBuilder = tile_body(tile_colors(p, style))
	tile_pattern(b, p, style)
	return b


## 타일 몸통: 둥근 귀 팔각 윗면 6 + 빗면 테 16 + 앞뒤좌우 옆면(윗 띠 8 + 몸 8) + 깎인 귀 8 = 46. 밑면은 없다(섬 뿌리가 받친다 — 위에서만 본다).
## 땅과 목표가 **같은 몸통**을 쓴다 — 안개 속에서는 색이 같아지므로 모양까지 같아야 목표 자리가 새지 않는다(UI_UX_SPEC §6.16)
static func tile_body(colors: Array[Color], height: float = TILE_DEPTH) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var half: float = TILE_SIZE * 0.5
	var top: PackedVector3Array = octagon(half - BEVEL, CORNER - BEVEL * 0.5, 0.0)
	var edge: PackedVector3Array = octagon(half, CORNER, -BEVEL)
	b.color = colors[0]
	b.add_fan_facing(top, Vector3.UP)
	b.color = colors[1]
	_band(b, top, edge, 1.0)
	_side(b, half, -BEVEL, -LIP, -height, colors[2], colors[3])
	return b


## 옆면: 네 큰 면 = 윗 띠(y0 → y1) + 몸(y1 → y2), 깎인 귀 넷 = 한 면씩(두 색 사이) — 삼각형 24
static func _side(b: LowPolyMeshBuilder, half: float, y0: float, y1: float, y2: float, lip: Color, body: Color) -> void:
	var a: PackedVector3Array = octagon(half, CORNER, y0)
	var m: PackedVector3Array = octagon(half, CORNER, y1)
	var z: PackedVector3Array = octagon(half, CORNER, y2)
	for i: int in range(8):
		var j: int = (i + 1) % 8
		var out: Vector3 = Vector3(a[i].x + a[j].x, 0.0, a[i].z + a[j].z)
		if i % 2 == 0:
			b.color = lip
			b.add_quad_facing([a[i], a[j], m[j], m[i]], out)
			b.color = body
			b.add_quad_facing([m[i], m[j], z[j], z[i]], out)
		else:
			b.color = body.lerp(lip, 0.3)
			b.add_quad_facing([a[i], a[j], z[j], z[i]], out)


## 네 귀를 깎은 정사각(반폭 half, 귀 cut)의 여덟 점 — 짝수 번 변 = 북 · 동 · 남 · 서, 홀수 = 귀
static func octagon(half: float, cut: float, y: float) -> PackedVector3Array:
	var k: float = half - cut
	return PackedVector3Array([Vector3(-k, y, -half), Vector3(k, y, -half), Vector3(half, y, -k), Vector3(half, y, k),
			Vector3(k, y, half), Vector3(-k, y, half), Vector3(-half, y, k), Vector3(-half, y, -k)])


## 두 고리 사이 띠(점 수가 같다). up = 바깥 방향에 더하는 위쪽 몫(빗면)
static func _band(b: LowPolyMeshBuilder, a: PackedVector3Array, c: PackedVector3Array, up: float = 0.0) -> void:
	for i: int in range(a.size()):
		var j: int = (i + 1) % a.size()
		var out: Vector3 = (a[i] + a[j]) * 0.5
		out.y = up
		b.add_quad_facing([a[i], a[j], c[j], c[i]], out)


## 윗면 무늬(y = PATTERN_LIFT 평면, 위를 본다 — 삼각형 ≤ 14): grass = 풀잎 다발 2 + 토끼풀 얼룩 + 작은 꽃 · metal = 모서리 리벳 4 + 미끄럼 막이 줄 3 ·
## forest = 이끼 무더기 2 + 잎 둘 + 풀잎 다발 · space = 안쪽 판 테 + 신호 점(강조색). 칸 방향 단서가 아니다(BoardView가 칸마다 돌린다)
static func tile_pattern(b: LowPolyMeshBuilder, p: LowPolyPalette, style: StringName) -> void:
	var top: Color = p.grass()
	var y: float = PATTERN_LIFT
	match style:
		&"metal":
			b.color = p.tile_side.lerp(top, 0.35)
			for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				_flat_quad(b, c * 0.31, Vector2(0.034, 0.034), PI * 0.25, y)
			b.color = top.darkened(0.13)
			for k: int in range(3):
				_flat_quad(b, Vector2(-0.13 + 0.13 * float(k), 0.13 - 0.13 * float(k)), Vector2(0.10, 0.016), PI * 0.25, y)
		&"forest":
			b.color = p.grass_deep().darkened(0.06)
			_flat_poly(b, Vector2(-0.19, 0.17), 0.12, 5, 0.3, y)
			_flat_poly(b, Vector2(0.23, -0.2), 0.075, 4, 0.9, y)
			b.color = p.foliage_light().lightened(0.12)
			_flat_quad(b, Vector2(0.17, 0.2), Vector2(0.055, 0.02), 0.7, y)
			_flat_quad(b, Vector2(0.10, 0.25), Vector2(0.045, 0.018), -0.5, y)
			b.color = p.grass_deep()
			_flat_tuft(b, Vector2(-0.2, -0.18), 0.11, y)
			b.color = LowPolyPalette.BOKO_FACE
			_flat_quad(b, Vector2(0.27, 0.05), Vector2(0.02, 0.02), 0.4, y)
		&"space":
			var r: float = 0.29
			b.color = p.tile_side.lerp(top, 0.52)
			_flat_quad(b, Vector2(0.0, -r), Vector2(r * 0.62, 0.013), 0.0, y)
			_flat_quad(b, Vector2(0.0, r), Vector2(r * 0.62, 0.013), 0.0, y)
			_flat_quad(b, Vector2(-r, 0.0), Vector2(0.013, r * 0.62), 0.0, y)
			_flat_quad(b, Vector2(r, 0.0), Vector2(0.013, r * 0.62), 0.0, y)
			b.color = p.accent.lerp(p.tile_side, 0.25)
			_flat_quad(b, Vector2(r, -r), Vector2(0.032, 0.032), PI * 0.25, y)
			_flat_quad(b, Vector2(-r, r), Vector2(0.032, 0.032), PI * 0.25, y)
		_:
			b.color = p.grass_deep()
			_flat_tuft(b, Vector2(-0.2, 0.2), 0.12, y)
			b.color = p.grass_sun().lightened(0.16)
			_flat_tuft(b, Vector2(0.23, -0.14), 0.12, y)
			b.color = p.grass_deep().lerp(top, 0.45)
			_flat_poly(b, Vector2(-0.19, -0.2), 0.11, 6, 0.5, y)
			b.color = LowPolyPalette.BOKO_FACE
			_flat_quad(b, Vector2(0.18, 0.25), Vector2(0.036, 0.013), 0.4, y)
			_flat_quad(b, Vector2(0.18, 0.25), Vector2(0.013, 0.036), 0.4, y)


## 납작한 풀잎 다발(잎 셋 — 끝이 뾰족한 삼각형) — 삼각형 3
static func _flat_tuft(b: LowPolyMeshBuilder, c: Vector2, tall: float, y: float) -> void:
	for k: int in range(3):
		var a: float = deg_to_rad(-38.0 + 38.0 * float(k))
		var dir := Vector2(sin(a), -cos(a))
		var side := Vector2(-dir.y, dir.x) * 0.017
		var at: Vector2 = c + dir * 0.012
		var tip: Vector2 = c + dir * tall * (1.0 if k == 1 else 0.8)
		b.add_triangle_facing(Vector3(at.x - side.x, y, at.y - side.y), Vector3(at.x + side.x, y, at.y + side.y), Vector3(tip.x, y, tip.y), Vector3.UP)


## 윗면 위 납작한 사각형(가운데 c · 반크기 half · y축 회전 각 a) — 삼각형 2
static func _flat_quad(b: LowPolyMeshBuilder, c: Vector2, half: Vector2, a: float, y: float) -> void:
	var pts := PackedVector3Array()
	for q: Vector2 in [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]:
		var r: Vector2 = q.rotated(a) + c
		pts.append(Vector3(clampf(r.x, -PATTERN_HALF, PATTERN_HALF), y, clampf(r.y, -PATTERN_HALF, PATTERN_HALF)))
	b.add_fan_facing(pts, Vector3.UP)


## 윗면 위 납작한 볼록 다각형(가운데 c · 반지름 radius · 변 n · 돌림 a) — 삼각형 n − 2
static func _flat_poly(b: LowPolyMeshBuilder, c: Vector2, radius: float, n: int, a: float, y: float, dent: float = 0.82) -> void:
	var pts := PackedVector3Array()
	for i: int in range(n):
		var t: float = a + TAU * float(i) / float(n)
		var k: float = 1.0 if i % 2 == 0 else dent
		pts.append(Vector3(c.x + cos(t) * radius * k, y, c.y + sin(t) * radius * k))
	b.add_fan_facing(pts, Vector3.UP)


## 목표 칸: 땅과 같은 몸통에 월드 강조색 윗면 + 과녁(크림 고리 → 강조색 → 크림 점 — 색을 못 봐도 동심원으로 읽힌다) — 60. 깃발은 따로(piece_goal_flag)
static func tile_goal(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var colors: Array[Color] = tile_colors(p, style_of(variant))
	var gold: Color = p.accent.lerp(Color.WHITE, 0.12)
	colors[0] = gold
	colors[1] = p.accent.lerp(Color.WHITE, 0.55)
	colors[2] = p.accent.darkened(0.16)
	var b: LowPolyMeshBuilder = tile_body(colors)
	b.color = LowPolyPalette.BOKO_FACE
	_flat_poly(b, Vector2.ZERO, 0.32, 8, PI / 8.0, PATTERN_LIFT, 1.0)
	b.color = p.accent.darkened(0.08)
	_flat_poly(b, Vector2.ZERO, 0.235, 8, PI / 8.0, PATTERN_LIFT * 2.0, 1.0)
	b.color = LowPolyPalette.BOKO_FACE
	_flat_poly(b, Vector2.ZERO, 0.10, 4, 0.0, PATTERN_LIFT * 3.0, 1.0)
	return b


## 벽: 그 월드의 큰 덩어리 — grass = 이끼 낀 바위 · metal = 쇠 상자 · forest = 나무 밑동 · space = 기계 기둥. 밑은 그 월드의 땅(22).
## 원점 = 벽 윗면 — BoardView가 칸 바닥 윗면보다 WALL_RISE 위에 둔다. 칸을 꽉 채워 "못 간다"가 보이게, 윗면은 땅과 다른 색
static func tile_wall(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var style: StringName = style_of(variant)
	var colors: Array[Color] = tile_colors(p, style)
	var b := LowPolyMeshBuilder.new()
	var half: float = TILE_SIZE * 0.5
	b.color = colors[0].darkened(0.14)                                                  # 벽 발치 = 그늘진 땅
	b.add_fan_facing(octagon(half, CORNER, -WALL_RISE), Vector3.UP)
	b.color = colors[3]
	_band(b, octagon(half, CORNER, -WALL_RISE), octagon(half, CORNER, -WALL_RISE - TILE_DEPTH))
	match style:
		&"metal":
			_wall_crate(b, p)
		&"forest":
			_wall_stump(b, p)
		&"space":
			_wall_pylon(b, p)
		_:
			_wall_rock(b, p)
	return b


## 바위: 칸을 꽉 채운 일곱 모 덩어리(배가 부르고 위가 좁다) + 이끼 — 삼각형 38
static func _wall_rock(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var foot: PackedVector3Array = _lumpy(0.47, 7, -WALL_RISE, 0.05, 0.0)
	var belly: PackedVector3Array = _lumpy(0.49, 7, -0.36, 0.08, 1.7)
	var crown: PackedVector3Array = _lumpy(0.31, 7, -0.03, 0.10, 3.1)
	for i: int in range(7):
		crown[i].y += 0.045 * sin(float(i) * 2.3)
		belly[i].y += 0.07 * sin(float(i) * 1.9 + 1.0)
	var stone: Color = p.rock().lightened(0.08)
	for i: int in range(7):
		var j: int = (i + 1) % 7
		var out: Vector3 = belly[i] + belly[j]
		out.y = 0.0
		b.color = stone.darkened(0.16 + 0.05 * float(i % 3))
		b.add_quad_facing([foot[i], foot[j], belly[j], belly[i]], out)
		b.color = stone.darkened(0.04 * float((i * 2) % 3))
		b.add_quad_facing([belly[i], belly[j], crown[j], crown[i]], out + Vector3.UP * 0.6)
	for i: int in range(5):                                                            # 윗면 — 셋은 이끼
		b.color = p.grass_deep().lerp(stone, 0.12 * float(i)) if i < 3 else stone.lightened(0.16)
		b.add_triangle_facing(crown[0], crown[i + 1], crown[i + 2], Vector3.UP)


## 울퉁불퉁한 고리(정사각에 가깝게 부푼 n각형 — 결정적): 칸을 채우되 모서리가 둥글다
static func _lumpy(radius: float, n: int, y: float, jitter: float, phase: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i: int in range(n):
		var t: float = TAU * float(i) / float(n) + 0.2
		var square: float = 1.0 / maxf(absf(cos(t)), absf(sin(t)))                    # 1 ~ 1.41
		var r: float = radius * lerpf(1.0, square, 0.3) * (1.0 - jitter * (0.5 + 0.5 * sin(float(i) * 2.6 + phase)))
		out.append(Vector3(clampf(cos(t) * r, -0.475, 0.475), y, clampf(sin(t) * r, -0.475, 0.475)))
	return out


## 쇠 상자: 몸 + 빗면 뚜껑 + 귀퉁이 기둥 8 + 뚜껑 판 — 삼각형 38
static func _wall_crate(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var r: float = 0.44
	var body: Color = p.tile_side.lightened(0.22)
	var frame: Color = p.tile_side.lightened(0.34)
	var lo: PackedVector3Array = _square(r, -WALL_RISE)
	var hi: PackedVector3Array = _square(r, -0.05)
	b.color = body
	_band(b, lo, hi)
	b.color = frame.lightened(0.12)
	_band(b, hi, _square(r - 0.05, 0.0), 1.0)
	b.color = body.darkened(0.08)
	b.add_fan_facing(_square(r - 0.05, 0.0), Vector3.UP)
	b.color = p.accent
	b.add_fan_facing(PackedVector3Array([Vector3(0.0, 0.004, -0.15), Vector3(0.15, 0.004, 0.0), Vector3(0.0, 0.004, 0.15), Vector3(-0.15, 0.004, 0.0)]), Vector3.UP)
	b.color = frame
	for i: int in range(4):                                                            # 면마다 양 끝 기둥 — 상자 틀
		var a: Vector3 = lo[i]
		var c: Vector3 = lo[(i + 1) % 4]
		var out: Vector3 = (a + c) * 0.5
		out.y = 0.0
		var lift: Vector3 = out.normalized() * 0.006
		for pair: Array in [[a, c], [c, a]]:
			var s: Vector3 = pair[0]
			var t: Vector3 = s.lerp(pair[1], 0.15)
			b.add_quad_facing([s + lift, t + lift, Vector3(t.x, -0.05, t.z) + lift, Vector3(s.x, -0.05, s.z) + lift], out)


## 나무 밑동: 밑이 벌어진 줄기 + 나이테 윗면 — 삼각형 38
static func _wall_stump(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var bark: Color = p.trunk().lerp(Color("#A06A4A"), 0.35)
	var foot: PackedVector3Array = _lumpy(0.48, 7, -WALL_RISE, 0.12, 0.4)
	var waist: PackedVector3Array = _lumpy(0.40, 7, -0.46, 0.03, 0.4)
	var top: PackedVector3Array = _lumpy(0.39, 7, 0.0, 0.02, 1.1)
	for i: int in range(7):
		var j: int = (i + 1) % 7
		var out: Vector3 = waist[i] + waist[j]
		out.y = 0.0
		b.color = bark.darkened(0.12 if i % 2 == 0 else 0.0)
		b.add_quad_facing([foot[i], foot[j], waist[j], waist[i]], out + Vector3.UP * 0.4)
		b.color = bark.lightened(0.03) if i % 2 == 0 else bark.darkened(0.12)
		b.add_quad_facing([waist[i], waist[j], top[j], top[i]], out)
	var wood: Color = Color("#E9C48F").lerp(p.dirt(), 0.12)
	b.color = wood.darkened(0.16)
	b.add_fan_facing(top, Vector3.UP)
	var ring := PackedVector3Array()
	for q: Vector3 in top:
		ring.append(Vector3(q.x * 0.78, 0.004, q.z * 0.78))
	b.color = wood.lightened(0.1)
	b.add_fan_facing(ring, Vector3.UP)


## 기계 기둥: 여섯 모 몸 + 빗면 + 빛나는 뚜껑 — 삼각형 32
static func _wall_pylon(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	var foot: PackedVector3Array = _lumpy(0.45, 6, -WALL_RISE, 0.0, 0.0)
	var neck: PackedVector3Array = _lumpy(0.45, 6, -0.12, 0.0, 0.0)
	var top: PackedVector3Array = _lumpy(0.33, 6, 0.0, 0.0, 0.0)
	b.color = p.tile_side.lightened(0.12)
	_band(b, foot, neck)
	b.color = p.accent.lerp(Color.WHITE, 0.15)
	_band(b, neck, top, 1.0)
	b.color = p.tile_top.darkened(0.12)
	b.add_fan_facing(top, Vector3.UP)
	b.color = p.tile_side
	b.add_fan_facing(_lumpy(0.20, 6, 0.004, 0.0, 0.0), Vector3.UP)


static func _square(half: float, y: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(-half, y, -half), Vector3(half, y, -half), Vector3(half, y, half), Vector3(-half, y, half)])


## 물: 칸 윗면보다 낮은 못 — 흰 물가 → 얕은 물 → 깊은 물(물결 모양 가장자리) + 잔물결 셋 + 옆으로 떨어지는 물(48). 칸마다 물가가 있어 물 칸도 셀 수 있다
static func tile_water(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var half: float = TILE_SIZE * 0.5
	var y: float = -WATER_DROP
	var water: Color = WATER_COLOR.lerp(p.sky_top, 0.18)
	b.color = water.lerp(Color.WHITE, 0.62)
	b.add_fan_facing(octagon(half, CORNER, y), Vector3.UP)
	b.color = water.lerp(Color("#8FF0EC"), 0.42)
	b.add_fan_facing(octagon(half - 0.05, CORNER + 0.03, y + PATTERN_LIFT), Vector3.UP)
	b.color = water
	var deep := PackedVector3Array()
	for i: int in range(10):
		var t: float = TAU * float(i) / 10.0 + 0.2
		var r: float = 0.335 + (0.035 if i % 2 == 0 else -0.02) + 0.02 * sin(float(i) * 2.1)
		deep.append(Vector3(cos(t) * r, y + PATTERN_LIFT * 2.0, sin(t) * r))
	b.add_fan_facing(deep, Vector3.UP)
	b.color = water.lerp(Color.WHITE, 0.72)
	for m: Array in [[Vector2(-0.10, -0.12), 0.085, 0.15], [Vector2(0.12, 0.03), 0.07, -0.1], [Vector2(-0.06, 0.16), 0.05, 0.2]]:
		_flat_quad(b, m[0], Vector2(m[1], 0.013), m[2], y + PATTERN_LIFT * 3.0)
	_side(b, half, y, y - 0.10, -TILE_DEPTH, water.lerp(Color.WHITE, 0.45), water.darkened(0.12))
	return b


## 높이 기둥 한 단(0.96 × 0.5 × 0.96, 윗면 = 원점) — 높이 h 칸 밑에 h개 쌓는다. 단마다 위쪽에 짙은 줄 + 박힌 돌(metal · space = 판 이음) —
## 몇 단인지 셀 수 있다(40)
static func tile_pillar(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var style: StringName = style_of(variant)
	var side: Color = tile_colors(p, style)[3]
	var half: float = TILE_SIZE * 0.5
	var b := LowPolyMeshBuilder.new()
	_side(b, half, 0.0, -0.05, -TILE_DEPTH, side.darkened(0.34), side.darkened(0.07))
	var plates: bool = style == &"metal" or style == &"space"
	b.color = side.lightened(0.16) if plates else side.lerp(p.rock(), 0.7)
	for k: int in range(4):
		var turn := Basis(Vector3.UP, PI * 0.5 * float(k))
		var spots: Array = [[Vector2(-0.19, -0.2), Vector2(0.10, 0.055)], [Vector2(0.18, -0.34), Vector2(0.075, 0.045)]]
		if plates:
			spots = [[Vector2(0.0, -0.14), Vector2(0.33, 0.014)], [Vector2(0.0, -0.42), Vector2(0.33, 0.014)]]
		for s: Array in spots:
			var c: Vector2 = s[0]
			var h: Vector2 = s[1]
			var z: float = half + 0.005
			var skew: float = 0.0 if plates else 0.022
			b.add_quad_facing([turn * Vector3(c.x - h.x, c.y - h.y, z), turn * Vector3(c.x + h.x - skew, c.y - h.y + skew, z),
					turn * Vector3(c.x + h.x, c.y + h.y, z), turn * Vector3(c.x - h.x + skew, c.y + h.y - skew * 0.5, z)], turn * Vector3.BACK)
	return b


# ---------------------------------------------------------------- 오브젝트(puzzle_entity ≤ 400, door·device ≤ 800)

## 목표 깃발(목표 칸 표시): 돌 받침 + 크림색 깃대 + 금 구슬 + 바람에 물결치는 코랄 깃발(끝이 갈라지고 가운데 별 — 앞뒤 두 면).
## 깃대는 칸의 앞쪽 오른 모서리 — 보코가 가운데 서도, 뒤 칸도 가리지 않는다
static func piece_goal_flag(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var at := Vector3(0.28, 0.0, 0.28)
	b.color = p.rock().lightened(0.12)
	b.add_cylinder(0.12, 0.085, 0.07, 8, at, false, true)
	b.color = LowPolyPalette.BOKO_FACE
	b.add_cylinder(0.028, 0.024, 0.98, 6, at, false, false)
	b.color = p.accent
	b.add_sphere(Vector3(0.05, 0.05, 0.05), 6, 4, at + Vector3(0.0, 1.0, 0.0))
	const SEGS: int = 4
	const LONG: float = 0.44
	var top := PackedVector3Array()
	var low := PackedVector3Array()
	for i: int in range(SEGS + 1):
		var t: float = float(i) / float(SEGS)
		var wave := Vector3(t * LONG, 0.018 * sin(t * PI * 1.6), 0.055 * sin(t * PI * 2.0))
		top.append(at + wave + Vector3(0.02, 0.94 - 0.03 * t, 0.0))
		low.append(at + wave + Vector3(0.02, 0.59 + 0.03 * t, 0.0))
	for side: float in [1.0, -1.0]:
		var n := Vector3(0.0, 0.0, side)
		for i: int in range(SEGS):
			b.color = GOAL_FLAG if i % 2 == 0 else GOAL_FLAG.lightened(0.10)
			if i < SEGS - 1:
				b.add_quad_facing([top[i], top[i + 1], low[i + 1], low[i]], n)
			else:                                                                    # 제비 꼬리
				var notch: Vector3 = (top[i] + low[i]) * 0.5 + (top[i + 1] - top[i]) * 0.35
				b.add_triangle_facing(top[i], top[i + 1], notch, n)
				b.add_triangle_facing(top[i], notch, low[i], n)
				b.add_triangle_facing(low[i], notch, low[i + 1], n)
		b.color = LowPolyPalette.BOKO_FACE
		var heart: Vector3 = (top[1] + low[1] + top[2] + low[2]) * 0.25 + n * 0.022
		var pts := PackedVector3Array()
		for k: int in range(10):
			var ang: float = TAU * float(k) / 10.0
			pts.append(heart + Vector3(sin(ang), cos(ang), 0.0) * (0.092 if k % 2 == 0 else 0.042))
		for k: int in range(10):
			b.add_triangle_facing(heart, pts[k], pts[(k + 1) % 10], n)
	return b


## 보석: 팔면 결정(위 뾰족 + 아래 짧게 — 0.22~0.68 m, 어깨에 한 단 더 깎은 면) + 그 아래 반을 감싼 둥지(짝수 variant = 덤불 · 홀수 = 받침대 —
## 바닥에 붙음) + 위에 손 아이콘 말풍선(HAND_CUE_Y — RB-14 · R2-013). 삼각형 ≤ puzzle_entity.
## 넣는 차례가 약속이다(EntityView.gem_parts가 앞 · 뒤에서 잘라 나눈다): 결정(gem_crystal) → 둥지 → 말풍선(gem_cue)
static func piece_gem(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	_gem_crystal(b, variant)
	if variant % 2 == 0:
		_gem_bush(b, p)
	else:
		_gem_pedestal(b, p)
	_hand_cue(b, Vector3(0.0, HAND_CUE_Y, 0.0))
	return b


static func _gem_crystal(b: LowPolyMeshBuilder, variant: int) -> void:
	var c: Color = GEM_COLOR if variant % 2 == 0 else GEM_COLOR.lerp(Color("#B47CFF"), 0.6)
	var tones: Array[Color] = [c, c.lightened(0.42), c.darkened(0.08)]
	var girdle := PackedVector3Array()
	var crown := PackedVector3Array()
	for i: int in range(6):
		var t: float = TAU * float(i) / 6.0 + 0.26
		girdle.append(Vector3(cos(t) * 0.19, 0.39, sin(t) * 0.19))
		crown.append(Vector3(cos(t) * 0.125, 0.53, sin(t) * 0.125))
	for i: int in range(6):
		var j: int = (i + 1) % 6
		var out: Vector3 = (girdle[i] + girdle[j]) * Vector3(0.5, 0.0, 0.5)
		b.color = tones[i % 3]
		b.add_quad_facing([girdle[i], girdle[j], crown[j], crown[i]], out + Vector3.UP * 0.05)
		b.color = tones[(i + 1) % 3].lightened(0.14)
		b.add_triangle_facing(crown[i], crown[j], Vector3(0.0, 0.68, 0.0), out + Vector3.UP * 0.1)
		b.color = c.darkened(0.2)
		b.add_triangle_facing(girdle[i], girdle[j], Vector3(0.0, 0.22, 0.0), out + Vector3.DOWN * 0.1)


## 결정 · 손 말풍선만(구운 빛 없이 — 또렷한 표지 색 그대로). EntityView가 날아가는 몫으로 쓴다
static func gem_crystal(variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	_gem_crystal(b, variant)
	return b


static func gem_cue() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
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


## 손 아이콘 말풍선(at = 가운데): 짙은 테의 둥근 네모 덩이 + 아래 꼬리 — 네 옆면과 **윗면**마다 크림 바탕에 손(손바닥 · 손가락 넷 · 엄지).
## 보드 카메라는 내려다보므로 윗면의 손이 가장 크게 보이고, 돌려 보거나(Q/R) 낮게 봐도 옆면의 손이 남는다(D-193 — 전에는 엇갈린 얇은 판 두 장)
static func _hand_cue(b: LowPolyMeshBuilder, at: Vector3) -> void:
	var saved: Transform3D = b.transform
	b.transform = saved * Transform3D(Basis.IDENTITY, at)
	const R: float = 0.150
	var low: PackedVector3Array = octagon(R, 0.05, -0.095)
	var high: PackedVector3Array = octagon(R, 0.05, 0.095)
	b.color = HAND_CUE_EDGE
	_band(b, low, high)
	b.add_fan_facing(high, Vector3.UP)
	for i: int in range(8):                                                             # 꼬리
		b.add_triangle_facing(low[i] * Vector3(0.55, 1.0, 0.55), low[(i + 1) % 8] * Vector3(0.55, 1.0, 0.55), Vector3(0.0, -0.215, 0.0), low[i] + low[(i + 1) % 8])
	b.color = HAND_CUE_BUBBLE
	b.add_fan_facing(octagon(R - 0.022, 0.045, 0.098), Vector3.UP)
	for k: int in range(5):
		var face := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, 0.101, 0.0))      # 윗면: 손가락이 북쪽(화면 위)
		if k < 4:
			face = Transform3D(Basis(Vector3.UP, PI * 0.5 * float(k)), Vector3.ZERO) * Transform3D(Basis.from_scale(Vector3(0.75, 0.75, 1.0)), Vector3(0.0, 0.0, R + 0.002))
		b.transform = saved * Transform3D(Basis.IDENTITY, at) * face
		var n := Vector3.BACK
		if k < 4:
			b.color = HAND_CUE_BUBBLE
			_flat_rect(b, Vector2(-0.125, -0.104), Vector2(0.125, 0.104), 0.0, n)
		b.color = HAND_CUE_HAND
		_flat_rect(b, Vector2(-0.052, -0.078), Vector2(0.056, 0.006), 0.003, n)          # 손바닥
		for f: int in range(4):
			var x: float = -0.041 + 0.0282 * float(f)
			var top: float = 0.066 if f == 0 or f == 3 else 0.086
			_flat_rect(b, Vector2(x - 0.0112, 0.004), Vector2(x + 0.0112, top), 0.003, n)    # 손가락
		_flat_rect(b, Vector2(-0.090, -0.052), Vector2(-0.050, -0.024), 0.003, n)          # 엄지
	b.transform = saved


static func _flat_rect(b: LowPolyMeshBuilder, lo: Vector2, hi: Vector2, z: float, n: Vector3) -> void:
	b.add_quad_facing([Vector3(lo.x, lo.y, z), Vector3(hi.x, lo.y, z), Vector3(hi.x, hi.y, z), Vector3(lo.x, hi.y, z)], n)


## 동전(P6-AR — GAME_DESIGN §4.2.3 "길 바닥에 붙어 빙글 도는 납작한 금색 원판 — 손 아이콘 없음", CR-FH-5): 바닥에 눕힌 원판(짙은 테 + 솟은 면) +
## 가운데 돋을새김 별(돌 때 별 끝이 돌아 보인다 — 회전은 EntityView). 원점 = 칸 윗면 가운데, 높이 ≈ 0.08 m
static func piece_coin(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = COIN_COLOR.darkened(0.26)
	b.add_cylinder(0.215, 0.215, 0.036, 14, Vector3(0.0, 0.010, 0.0), true, false)
	b.color = COIN_COLOR.lightened(0.12)
	b.add_cylinder(0.215, 0.185, 0.014, 14, Vector3(0.0, 0.046, 0.0), false, false)
	b.color = COIN_COLOR.darkened(0.06)
	b.add_disc(0.185, 14, Vector3(0.0, 0.060, 0.0))
	b.color = COIN_COLOR.lightened(0.45)
	LowPolyCosmetics.star(b, 0.125, 0.016, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.069, 0.0)))
	return b


## 열쇠: 고리(토러스) + 굵은 막대 + 이 2개 — 카메라 쪽으로 비스듬히 누워 떠 있다(위에서 내려다봐도 옆모습이 다 보인다)
static func piece_key(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var tilt := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(40.0)) * Basis(Vector3.UP, deg_to_rad(-20.0)), Vector3(0.0, 0.32, 0.0))
	b.transform = tilt                                                                  # 열쇠는 x-z 평면에 눕혀 만들고 앞으로 40° 세운다
	b.color = KEY_COLOR
	b.add_torus(0.105, 0.036, 10, 4, Vector3(-0.17, 0.0, 0.0))
	b.color = KEY_COLOR.lightened(0.16)
	b.add_box(Vector3(0.33, 0.062, 0.062), Vector3(0.10, 0.0, 0.0), 0.014)
	b.color = KEY_COLOR.darkened(0.14)
	b.add_box(Vector3(0.045, 0.085, 0.10), Vector3(-0.035, 0.0, 0.0))                # 목 고리
	b.add_box(Vector3(0.05, 0.055, 0.12), Vector3(0.225, 0.0, 0.075))
	b.add_box(Vector3(0.05, 0.055, 0.09), Vector3(0.135, 0.0, 0.06))
	return b


## 소포: 모서리 깎은 상자 + 끈 띠 2줄 + 리본(고리 둘 · 매듭) + 이름표
static func piece_package(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = PACKAGE_COLOR
	b.add_box(Vector3(0.46, 0.32, 0.38), Vector3(0.0, 0.16, 0.0), 0.03)
	b.color = PACKAGE_BAND
	b.add_box(Vector3(0.075, 0.328, 0.388), Vector3(0.0, 0.16, 0.0))
	b.add_box(Vector3(0.468, 0.328, 0.075), Vector3(0.0, 0.16, 0.0))
	b.color = GOAL_FLAG
	for s: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.UP, 0.5 * s) * Basis(Vector3.BACK, 0.42 * s), Vector3(0.085 * s, 0.375, 0.0))
		b.add_box(Vector3(0.15, 0.045, 0.095), Vector3.ZERO, 0.02)
	b.transform = Transform3D.IDENTITY
	b.color = GOAL_FLAG.darkened(0.15)
	b.add_box(Vector3(0.065, 0.065, 0.075), Vector3(0.0, 0.355, 0.0), 0.015)
	b.color = LowPolyPalette.WHITE_SOFT
	for s: float in [-1.0, 1.0]:                                                       # 이름표(앞뒤)
		b.add_quad_facing([Vector3(0.07, 0.07, 0.193 * s), Vector3(0.19, 0.07, 0.193 * s), Vector3(0.19, 0.14, 0.193 * s), Vector3(0.07, 0.14, 0.193 * s)],
				Vector3(0.0, 0.0, s))
	return b


## 스위치 받침: 둥근 발판 + 손잡이 홈 + 양쪽 표시(꺼짐 쪽 = 빈 고리 · 켜짐 쪽 = 꽉 찬 점 — 손잡이가 가리킨다. 색 없이도 읽힌다). 손잡이는 따로(piece_lever)
static func piece_switch(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = SWITCH_BASE.darkened(0.12)
	b.add_cylinder(0.34, 0.31, 0.06, 14, Vector3.ZERO, false, false)
	b.color = SWITCH_BASE.lightened(0.28)
	b.add_cylinder(0.31, 0.27, 0.035, 14, Vector3(0.0, 0.06, 0.0), false, false)
	b.color = SWITCH_BASE.lightened(0.10)
	b.add_disc(0.27, 14, Vector3(0.0, 0.095, 0.0))
	b.color = SWITCH_BASE.darkened(0.45)
	b.add_box(Vector3(0.24, 0.02, 0.085), Vector3(0.0, 0.097, 0.0))
	b.color = SWITCH_ON                                                                  # 켜짐 쪽(−x — LEVER_ON_DEG)
	b.add_cylinder(0.052, 0.045, 0.016, 8, Vector3(-0.19, 0.095, 0.0), false, true)
	b.color = SWITCH_BASE.darkened(0.38)                                                  # 꺼짐 쪽(+x)
	b.add_torus(0.040, 0.012, 8, 3, Vector3(0.19, 0.098, 0.0))
	return b


## 스위치 손잡이(원점 = 회전축, 위로 뻗음) — EntityView가 off/on에 따라 ±30° 기울인다
static func piece_lever(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.WHITE_SOFT.darkened(0.12)
	b.add_cylinder(0.034, 0.026, 0.30, 6, Vector3.ZERO, false, false)
	b.color = SWITCH_BASE.darkened(0.2)
	b.add_cylinder(0.05, 0.04, 0.05, 6, Vector3.ZERO, false, true)
	b.color = SWITCH_KNOB
	b.add_sphere(Vector3(0.085, 0.085, 0.085), 8, 5, Vector3(0.0, 0.34, 0.0))
	return b


## 문틀: 돌 받침 위 두 기둥 + 둥근 아치 + 가운데 금 자물쇠돌 — 문짝은 따로(piece_door_panel, 열리면 옆으로 돈다)
static func piece_door_frame(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	for x: float in [-0.41, 0.41]:
		b.color = DOOR_STONE.darkened(0.12)
		b.add_box(Vector3(0.17, 0.12, 0.27), Vector3(x, 0.06, 0.0), 0.02)
		b.color = DOOR_FRAME
		b.add_box(Vector3(0.12, 0.68, 0.20), Vector3(x, 0.46, 0.0), 0.02)
	const N: int = 7                                                                    # 아치 돌 일곱(번갈아 밝고 어둡게)
	for i: int in range(N):
		var a0: float = PI * float(i) / float(N)
		var a1: float = PI * float(i + 1) / float(N)
		b.color = DOOR_FRAME.lightened(0.14) if i % 2 == 0 else DOOR_FRAME
		if i == 3:
			b.color = KEY_COLOR
		var grow: float = 0.035 if i == 3 else 0.0
		var hz: float = 0.10 + grow * 0.6
		var q: Array[Vector2] = [_arch(a0, 0.35), _arch(a1, 0.35), _arch(a1, 0.47 + grow), _arch(a0, 0.47 + grow)]
		for s: float in [-1.0, 1.0]:
			b.add_quad_facing([Vector3(q[0].x, q[0].y, hz * s), Vector3(q[1].x, q[1].y, hz * s), Vector3(q[2].x, q[2].y, hz * s), Vector3(q[3].x, q[3].y, hz * s)],
					Vector3(0.0, 0.0, s))
		var up: Vector2 = (q[2] + q[3]) * 0.5 - Vector2(0.0, ARCH_Y)
		b.add_quad_facing([Vector3(q[3].x, q[3].y, -hz), Vector3(q[2].x, q[2].y, -hz), Vector3(q[2].x, q[2].y, hz), Vector3(q[3].x, q[3].y, hz)], Vector3(up.x, up.y, 0.0))
		b.add_quad_facing([Vector3(q[0].x, q[0].y, -hz), Vector3(q[1].x, q[1].y, -hz), Vector3(q[1].x, q[1].y, hz), Vector3(q[0].x, q[0].y, hz)], Vector3(-up.x, -up.y, 0.0))
	return b


## 아치 위의 점(가운데 높이 ARCH_Y, 세로는 조금 눌러 낮게)
static func _arch(a: float, r: float) -> Vector2:
	return Vector2(cos(a) * r, ARCH_Y + sin(a) * r * 0.86)


## 문짝(원점 = 왼쪽 경첩, 오른쪽으로 0.7 m): 위가 둥근 널문 + 널 이음 · 쇠 띠 2 + 큰 금 자물쇠(열쇠 구멍 — 앞뒤)
static func piece_door_panel(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	const HZ: float = 0.045
	var outline: Array[Vector2] = [Vector2(0.0, 0.02), Vector2(0.70, 0.02)]
	for i: int in range(7):
		var a: Vector2 = _arch(PI * float(i) / 6.0, 0.35)
		outline.append(Vector2(a.x + 0.35, a.y))
	for s: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		for q: Vector2 in outline:
			pts.append(Vector3(q.x, q.y, HZ * s))
		b.color = DOOR_PANEL
		b.add_fan_facing(pts, Vector3(0.0, 0.0, s))
		b.color = DOOR_PANEL.darkened(0.30)
		for x: float in [0.175, 0.35, 0.525]:                                          # 널 이음
			var h: float = 0.98 if is_equal_approx(x, 0.35) else 0.94
			b.add_quad_facing([Vector3(x - 0.010, 0.04, (HZ + 0.004) * s), Vector3(x + 0.010, 0.04, (HZ + 0.004) * s), Vector3(x + 0.010, h, (HZ + 0.004) * s),
					Vector3(x - 0.010, h, (HZ + 0.004) * s)], Vector3(0.0, 0.0, s))
	b.color = DOOR_PANEL.lightened(0.12)
	for i: int in range(outline.size()):
		var u: Vector2 = outline[i]
		var v: Vector2 = outline[(i + 1) % outline.size()]
		var mid: Vector2 = (u + v) * 0.5 - Vector2(0.35, 0.5)
		b.add_quad_facing([Vector3(u.x, u.y, -HZ), Vector3(v.x, v.y, -HZ), Vector3(v.x, v.y, HZ), Vector3(u.x, u.y, HZ)], Vector3(mid.x, mid.y, 0.0))
	b.color = SWITCH_BASE.darkened(0.35)
	for y: float in [0.24, 0.72]:
		b.add_box(Vector3(0.66, 0.06, 0.115), Vector3(0.35, y, 0.0))
	b.color = KEY_COLOR
	b.add_box(Vector3(0.20, 0.20, 0.15), Vector3(0.52, 0.47, 0.0), 0.025)
	b.color = DOOR_PANEL.darkened(0.72)
	for s: float in [-1.0, 1.0]:                                                       # 열쇠 구멍
		var z: float = 0.078 * s
		var hole := PackedVector3Array()
		for k: int in range(6):
			hole.append(Vector3(0.52 + cos(TAU * float(k) / 6.0) * 0.032, 0.495 + sin(TAU * float(k) / 6.0) * 0.032, z))
		b.add_fan_facing(hole, Vector3(0.0, 0.0, s))
		b.add_triangle_facing(Vector3(0.52, 0.50, z), Vector3(0.49, 0.41, z), Vector3(0.55, 0.41, z), Vector3(0.0, 0.0, s))
	return b


## 나무 상자(장애물 crate): 널 몸 + 굵은 모서리 틀 + 옆면마다 빗장 + 뚜껑 널 셋
static func piece_crate(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var frame: Color = CRATE_COLOR.lerp(p.trunk(), 0.55)
	const H: float = 0.66
	b.color = CRATE_COLOR.darkened(0.06)
	b.add_box(Vector3(0.66, H - 0.06, 0.66), Vector3(0.0, H * 0.5, 0.0))
	b.color = CRATE_COLOR.lightened(0.10)
	for k: int in range(3):
		b.add_box(Vector3(0.17, 0.03, 0.62), Vector3(-0.19 + 0.19 * float(k), H - 0.02, 0.0))
	b.color = frame
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			b.add_box(Vector3(0.10, H, 0.10), Vector3(x * 0.31, H * 0.5, z * 0.31), 0.015)
	b.color = frame.lightened(0.10)
	for k: int in range(4):
		var turn := Basis(Vector3.UP, PI * 0.5 * float(k))
		var z: float = 0.345
		b.add_quad_facing([turn * Vector3(-0.27, 0.10, z), turn * Vector3(-0.17, 0.05, z), turn * Vector3(0.27, H - 0.10, z), turn * Vector3(0.17, H - 0.05, z)],
				turn * Vector3.BACK)
		for y: float in [0.055, H - 0.055]:
			b.add_quad_facing([turn * Vector3(-0.27, y - 0.04, z + 0.004), turn * Vector3(0.27, y - 0.04, z + 0.004), turn * Vector3(0.27, y + 0.04, z + 0.004),
					turn * Vector3(-0.27, y + 0.04, z + 0.004)], turn * Vector3.BACK)
	return b


## 컨베이어: 띠 판(번갈아 짙은 널) + 양옆 난간 + 앞뒤 굴림대 + 꺾인 화살표 셋(앞 = −Z 방향으로 보낸다 — EntityView가 dir로 돌린다)
static func piece_conveyor(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = CONVEYOR_BELT
	b.add_box(Vector3(0.78, 0.05, 0.90), Vector3(0.0, 0.025, 0.0))
	b.color = CONVEYOR_BELT.darkened(0.22)
	for k: int in range(5):
		var z: float = -0.36 + 0.18 * float(k)
		b.add_quad_facing([Vector3(-0.38, 0.052, z - 0.045), Vector3(0.38, 0.052, z - 0.045), Vector3(0.38, 0.052, z + 0.045), Vector3(-0.38, 0.052, z + 0.045)], Vector3.UP)
	b.color = CONVEYOR_RAIL
	for x: float in [-0.425, 0.425]:
		b.add_box(Vector3(0.085, 0.10, 0.92), Vector3(x, 0.05, 0.0), 0.018)
	b.color = CONVEYOR_RAIL.darkened(0.25)
	for z: float in [-0.45, 0.45]:
		b.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.38, 0.03, z))
		b.add_cylinder(0.034, 0.034, 0.76, 6, Vector3.ZERO, false, false)
	b.transform = Transform3D.IDENTITY
	b.color = CONVEYOR_ARROW
	for k: int in range(3):
		var tip: float = 0.10 - 0.27 * float(k)
		for s: float in [-1.0, 1.0]:
			b.add_quad_facing([Vector3(0.0, 0.057, tip), Vector3(0.24 * s, 0.057, tip + 0.19), Vector3(0.24 * s, 0.057, tip + 0.29), Vector3(0.0, 0.057, tip + 0.10)], Vector3.UP)
	return b


## 장치: 짙은 발 + 위가 좁은 몸 + 밝은 윗판 + 등 자리(어두운 받침 고리) + 앞뒤 화면 — 등은 따로(piece_device_lamp, on이면 솟고 빛난다)
static func piece_device(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = DEVICE_FOOT
	b.add_box(Vector3(0.64, 0.10, 0.56), Vector3(0.0, 0.05, 0.0), 0.025)
	b.color = DEVICE_BODY
	var low: PackedVector3Array = octagon(0.28, 0.07, 0.10)
	var high: PackedVector3Array = octagon(0.24, 0.06, 0.48)
	_band(b, low, high)
	b.color = DEVICE_TRIM
	_band(b, octagon(0.27, 0.07, 0.48), octagon(0.27, 0.07, 0.53))
	_band(b, octagon(0.27, 0.07, 0.53), octagon(0.235, 0.06, 0.555), 1.0)
	b.add_fan_facing(octagon(0.235, 0.06, 0.555), Vector3.UP)
	b.color = DEVICE_FOOT
	b.add_cylinder(0.165, 0.15, 0.014, 10, Vector3(0.0, 0.552, 0.0), false, true)
	for s: float in [-1.0, 1.0]:                                                       # 화면(기운 몸 앞에 붙인 판) + 눈금 셋
		var lean := Basis(Vector3.RIGHT, -0.105 * s)
		var at := Vector3(0.0, 0.29, 0.266 * s)
		var n: Vector3 = lean * Vector3(0.0, 0.0, s)
		b.color = DEVICE_FOOT.darkened(0.25)
		b.add_quad_facing([at + lean * Vector3(-0.17, -0.11, 0.0), at + lean * Vector3(0.17, -0.11, 0.0), at + lean * Vector3(0.17, 0.11, 0.0), at + lean * Vector3(-0.17, 0.11, 0.0)], n)
		for k: int in range(3):
			b.color = [Color("#7CF0C0"), Color("#FFD866"), DEVICE_TRIM][k]
			var x: float = -0.095 + 0.095 * float(k)
			var h: float = [0.05, 0.08, 0.035][k]
			b.add_quad_facing([at + lean * Vector3(x - 0.028, -0.075, 0.005 * s), at + lean * Vector3(x + 0.028, -0.075, 0.005 * s),
					at + lean * Vector3(x + 0.028, -0.075 + h * 1.6, 0.005 * s), at + lean * Vector3(x - 0.028, -0.075 + h * 1.6, 0.005 * s)], n)
	return b


## 장치 등(반구) — 원점 = 장치 윗면 가운데
static func piece_device_lamp(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = DEVICE_LAMP
	b.add_dome(Vector3(0.12, 0.12, 0.12), 10, 4, Vector3.ZERO, false)
	b.grade_height(0, 0.0, 0.11, Color(1.0, 0.72, 0.42), Color(1.0, 1.0, 1.4))          # 켜짐은 그늘 없는 재질이라 둥근 맛을 색으로(밑 = 주황, 꼭대기 = 흰빛)
	return b


## 연료 전지: 세운 캡슐 — 짙은 발 고리 + 초록 몸(밝은 창 띠) + 크림 뚜껑 + 꼭지 + 번개 그림(앞뒤)
static func piece_fuel_cell(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = FUEL_BODY.darkened(0.45)
	b.add_cylinder(0.175, 0.165, 0.06, 10, Vector3.ZERO, false, true)
	b.color = FUEL_BODY.darkened(0.12)
	b.add_cylinder(0.135, 0.155, 0.05, 10, Vector3(0.0, 0.06, 0.0), false, false)
	b.color = FUEL_BODY
	b.add_cylinder(0.155, 0.155, 0.23, 10, Vector3(0.0, 0.11, 0.0), false, false)
	b.color = FUEL_CAP
	b.add_cylinder(0.165, 0.165, 0.05, 10, Vector3(0.0, 0.34, 0.0), true, false)
	b.add_cylinder(0.165, 0.10, 0.06, 10, Vector3(0.0, 0.39, 0.0), false, true)
	b.color = COIN_COLOR
	b.add_cylinder(0.055, 0.045, 0.055, 6, Vector3(0.0, 0.45, 0.0), false, true)
	for s: float in [-1.0, 1.0]:
		var z: float = 0.162 * s
		b.add_triangle_facing(Vector3(0.025 * s, 0.32, z), Vector3(-0.055 * s, 0.215, z), Vector3(0.012 * s, 0.215, z), Vector3(0.0, 0.0, s))
		b.add_triangle_facing(Vector3(-0.025 * s, 0.125, z), Vector3(0.055 * s, 0.235, z), Vector3(-0.012 * s, 0.235, z), Vector3(0.0, 0.0, s))
	return b


# ---------------------------------------------------------------- 보코 방향 표시(GAME_DESIGN §3.2 D4·D5) — 재질은 BoardPresenter가 따로(맨 위)

## 앞 방향 화살표(앞 = −Z): 굵은 잉크 테 + 흰 화살촉 — 노란 모자 · 코인, 네 섬의 타일 색 어디에도 없는 짝이라 또렷하다(D-193 검토 — 전에는 월드 accent라 모험섬에서 모자에 묻혔다).
## 자리 = 발밑이 아니라 **다음 칸으로 넘어가는 경계**(D-193): 보코가 등을 보일 때도 모자 위로 보이고, 다음 칸 가운데의 물건은 가리지 않는다
static func piece_arrow(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	for layer: int in range(2):
		b.color = ARROW_EDGE if layer == 0 else Color.WHITE
		var g: float = 0.045 if layer == 0 else 0.0                                      # 테 두께
		var y: float = 0.0 if layer == 0 else 0.003
		var tip := Vector3(0.0, y, -0.90 - g * 1.5)
		var notch := Vector3(0.0, y, -0.68 + g)
		for s: float in [1.0, -1.0]:
			b.add_triangle_facing(tip, Vector3((0.25 + g * 1.4) * s, y, -0.60 + g), notch, Vector3.UP)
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

