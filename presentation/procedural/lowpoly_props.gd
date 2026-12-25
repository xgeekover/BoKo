class_name LowPolyProps
extends RefCounted
## 허브 소품 생성기(ADR-0010 결정 1·2): 나무·바위·풀·꽃·울타리·다리·작은 건물·구름. 모두 정점 색 + 면 법선(플랫 셰이딩).
## 색은 월드 팔레트에서 계산한다(LowPolyPalette — 월드가 바뀌면 같은 생성기가 다른 분위기). 반복 배치는 PropScatter(MultiMesh).
## 원점 = 소품이 땅에 닿는 바닥 가운데(y = 0). 삼각형 예산 = PERFORMANCE_PLAN §5.2(tests/performance/budgets.json, PB-T01).
## variant(int)는 결정적 모양 변화(같은 값 = 같은 메시).


const LEAF_LOW: Color = Color(0.70, 0.76, 0.86)      # 잎 아래쪽에 곱하는 그늘
const LEAF_HIGH: Color = Color(1.08, 1.05, 0.94)     # 잎 위쪽에 곱하는 볕


## 둥근 나무: 밑이 벌어진 줄기(육각) + 곁가지 + 잎 뭉치 4 — 잎은 아래가 짙고 위가 밝다(D-193)
static func tree_round(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(101, variant)
	var b := LowPolyMeshBuilder.new()
	var h: float = rng.randf_range(0.9, 1.2)
	b.color = p.trunk()
	b.add_cylinder(0.19, 0.11, 0.22, 6, Vector3.ZERO, false, false)
	b.add_cylinder(0.11, 0.085, h - 0.1, 6, Vector3(0.0, 0.22, 0.0), false, false)
	b.transform = Transform3D(Basis(Vector3.BACK, -0.75), Vector3(0.05, h * 0.72, 0.0))
	b.add_cylinder(0.05, 0.035, 0.42, 4, Vector3.ZERO, false, false)
	b.transform = Transform3D.IDENTITY
	var from: int = b.vertex_count()
	b.color = p.foliage()
	b.add_blob(Vector3(0.72, 0.62, 0.72), 8, 5, Vector3(0.0, h + 0.5, 0.0), 0.09, rng)
	b.add_blob(Vector3(0.44, 0.38, 0.44), 7, 4, Vector3(0.52, h + 0.3, 0.16), 0.1, rng)
	b.add_blob(Vector3(0.42, 0.36, 0.42), 7, 4, Vector3(-0.5, h + 0.36, -0.12), 0.1, rng)
	b.color = p.foliage_light()
	b.add_blob(Vector3(0.48, 0.42, 0.48), 7, 4, Vector3(0.1, h + 0.98, -0.1), 0.09, rng)
	b.grade_height(from, h, h + 1.25, LEAF_LOW, LEAF_HIGH)
	return b


## 뾰족 나무: 줄기 + 치마 4단(끝이 들쭉날쭉 — 점마다 반지름 · 높이를 번갈아). 단마다 아래가 짙다(D-193)
static func tree_pine(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(202, variant)
	var b := LowPolyMeshBuilder.new()
	b.color = p.trunk()
	b.add_cylinder(0.15, 0.09, 0.5, 6, Vector3.ZERO, false, false)
	var y: float = 0.36
	var r: float = rng.randf_range(0.74, 0.84)
	var needle: Color = p.foliage_pine()
	for i: int in range(4):
		var from: int = b.vertex_count()
		var tall: float = 0.78 - 0.07 * float(i)
		var ring := PackedVector3Array()
		var turn: float = rng.randf_range(0.0, 0.8)
		for k: int in range(12):
			var ang: float = turn + TAU * float(k) / 12.0
			var out: float = r * (1.0 if k % 2 == 0 else 0.78)
			ring.append(Vector3(cos(ang) * out, y + (0.0 if k % 2 == 0 else 0.09), sin(ang) * out))
		var apex := Vector3(rng.randf_range(-0.03, 0.03), y + tall, rng.randf_range(-0.03, 0.03))
		b.color = needle.lerp(p.foliage_light(), 0.13 * float(i))
		for k: int in range(12):
			var j: int = (k + 1) % 12
			b.add_triangle_facing(ring[k], ring[j], apex, (ring[k] + ring[j]) * 0.5 + Vector3(0.0, 0.4, 0.0) - Vector3(0.0, y, 0.0))
			b.add_triangle_facing(ring[k], ring[j], Vector3(0.0, y + 0.12, 0.0), Vector3.DOWN)
		b.grade_height(from, y, y + tall, LEAF_LOW, LEAF_HIGH)
		y += 0.45
		r *= 0.76
	return b


## 작은 바위(지름 약 0.6 m)
static func rock_small(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(303, variant)
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock().lightened(0.08)
	b.add_blob(Vector3(0.32, 0.22, 0.28), 6, 3, Vector3(0.0, 0.14, 0.0), 0.18, rng)
	_weather(b, p, 0.40)
	return b


## 큰 바위(지름 약 1.6 m) + 곁 바위
static func rock_large(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(404, variant)
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock()
	b.add_blob(Vector3(0.8, 0.62, 0.7), 7, 4, Vector3(0.0, 0.45, 0.0), 0.16, rng)
	b.color = p.rock_dark().lightened(0.10)
	b.add_blob(Vector3(0.36, 0.28, 0.32), 5, 3, Vector3(0.72, 0.18, 0.3), 0.18, rng)
	_weather(b, p, 1.05)
	return b


## 바위 색 다듬기: 아래는 그늘, 하늘을 보는 면에는 그 섬의 것(풀섬 · 숲 = 이끼, 별항구 = 달먼지, 공장 = 볕)이 내려앉는다. 모양은 그대로
static func _weather(b: LowPolyMeshBuilder, p: LowPolyPalette, tall: float) -> void:
	b.grade_height(0, 0.0, tall, Color(0.72, 0.76, 0.90), Color.WHITE)
	match p.tile_style:
		&"space": LowPolyKit.dust(b, 0, Vector3.UP, 0.62, p.tile_top.lightened(0.20), 0.55)
		&"metal": LowPolyKit.dust(b, 0, Vector3.UP, 0.62, p.tile_top.lightened(0.10), 0.35)
		_: LowPolyKit.dust(b, 0, Vector3.UP, 0.72, p.foliage_light(), 0.42)


## 풀 한 포기: 잎 4장(양면 삼각형)
static func grass_tuft(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(505, variant)
	var b := LowPolyMeshBuilder.new()
	for i: int in range(4):
		var ang: float = TAU * float(i) / 4.0 + rng.randf_range(-0.3, 0.3)
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-dir.z, 0.0, dir.x) * 0.05
		var tip: Vector3 = dir * rng.randf_range(0.06, 0.14) + Vector3(0.0, rng.randf_range(0.22, 0.34), 0.0)
		b.color = p.grass().lightened(0.06 * float(i % 2))
		b.add_triangle(-side, side, tip)
		b.add_triangle(side, -side, tip)
	return b


## 꽃 한 송이: 줄기(양면) + 꽃잎 원판(양면) + 꽃술
static func flower(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(606, variant)
	var b := LowPolyMeshBuilder.new()
	var h: float = rng.randf_range(0.22, 0.3)
	b.color = p.foliage()
	b.add_triangle(Vector3(-0.015, 0.0, 0.0), Vector3(0.015, 0.0, 0.0), Vector3(0.0, h, 0.0))
	b.add_triangle(Vector3(0.015, 0.0, 0.0), Vector3(-0.015, 0.0, 0.0), Vector3(0.0, h, 0.0))
	var petal: Color = p.flower()
	if variant % 3 == 1:
		petal = Color("#FF9BB0")
	elif variant % 3 == 2:
		petal = Color("#F4F7FB")
	b.color = petal
	b.add_disc(0.07, 5, Vector3(0.0, h, 0.0), true)
	b.add_disc(0.07, 5, Vector3(0.0, h - 0.005, 0.0), false)
	b.color = Color("#FFE27A") if variant % 3 != 0 else Color("#FF7A59")
	b.add_cylinder(0.025, 0.0, 0.03, 4, Vector3(0.0, h, 0.0), false, false)
	return b


## 울타리 1칸(1 m): 뾰족 기둥 2 + 가로대 2 + 살 3(높이가 조금씩 다르다)
static func fence(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.wood()
	for x: float in [-0.45, 0.45]:
		b.add_cylinder(0.07, 0.065, 0.62, 4, Vector3(x, 0.0, 0.0), false, false, PI * 0.25)
		b.add_cylinder(0.075, 0.0, 0.08, 4, Vector3(x, 0.62, 0.0), false, false, PI * 0.25)
	b.color = p.wood().lightened(0.10)
	b.add_box(Vector3(1.0, 0.07, 0.04), Vector3(0.0, 0.5, 0.0))
	b.add_box(Vector3(1.0, 0.07, 0.04), Vector3(0.0, 0.25, 0.0))
	b.color = p.wood().darkened(0.06)
	for k: int in range(3):
		var y: float = 0.60 + 0.03 * float(k % 2)
		b.transform = Transform3D(Basis.IDENTITY, Vector3(-0.22 + 0.22 * float(k), 0.0, -0.02))
		LowPolyKit.pane(b, -0.045, 0.06, 0.045, y, -0.008)
		b.add_quad_facing([Vector3(-0.045, 0.06, 0.048), Vector3(0.045, 0.06, 0.048), Vector3(0.045, y, 0.048), Vector3(-0.045, y, 0.048)], Vector3.BACK)
	b.transform = Transform3D.IDENTITY
	return b


## 다리 한 칸(1 m × 1 m — 퍼즐 칸과 같은 크기, 허브에서는 이어 붙인다): 판자 4 + 기둥 4 + 난간 2. 원점 = 판자 윗면 가운데
static func bridge(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(707, variant)
	var b := LowPolyMeshBuilder.new()
	for i: int in range(4):
		b.color = p.wood().darkened(rng.randf_range(0.0, 0.12))
		b.add_box(Vector3(0.9, 0.06, 0.22), Vector3(rng.randf_range(-0.03, 0.03), -0.03, -0.375 + 0.25 * float(i)))
	b.color = p.trunk()
	for x: float in [-0.46, 0.46]:
		for z: float in [-0.44, 0.44]:
			b.add_box(Vector3(0.07, 0.5, 0.07), Vector3(x, 0.19, z))
		b.add_box(Vector3(0.05, 0.05, 1.0), Vector3(x, 0.4, 0.0))
	return b


## 작은 건물(빵집·우체국 같은 집 한 채, 약 3 × 3 m): 돌 밑단 + 회벽 · 나무 뼈대 + 기와 박공 지붕(처마 널) + 아치 널문 + 진열창(줄무늬 차양 · 빵) + 덧문 창 · 꽃 상자 +
## 다락 둥근 창 + 빵 간판 + 벽돌 굴뚝. 앞 = −Z. (D-193) 벽 · 처마 · 용마루 · 굴뚝 자리는 처음 그대로 — 새 부품은 모두 그 볼록 껍질 안(충돌이 그대로)
static func house_small(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(808, variant)
	var b := LowPolyMeshBuilder.new()
	var w: float = rng.randf_range(2.6, 3.2)
	var d: float = rng.randf_range(2.4, 2.8)
	var hw: float = w * 0.5
	var hd: float = d * 0.5
	var stone: Array[Color] = LowPolyLandmarks._stones(p)
	var beam: Color = p.trunk()
	var glass: Color = LowPolyLandmarks.GLASS
	b.color = p.wall()
	b.add_box(Vector3(w, 1.9, d), Vector3(0.0, 0.95, 0.0), 0.08)
	# 네 벽: 돌 밑단 + 모서리 기둥 + 윗보 + 가새
	for k: int in range(4):
		var half: float = hw if k % 2 == 0 else hd
		b.transform = LowPolyKit.on_wall(PI * 0.5 * float(k), hd if k % 2 == 0 else hw, 0.0)
		LowPolyKit.stone_band(b, half - 0.08, 0.05, 0.34, 2, 7, 0.012, stone, p.rock_dark(), rng)
		b.color = beam
		LowPolyKit.board(b, -half + 0.02, 0.34, -half + 0.15, 1.86, 0.03)
		LowPolyKit.board(b, half - 0.15, 0.34, half - 0.02, 1.86, 0.03)
		LowPolyKit.board(b, -half + 0.15, 1.73, half - 0.15, 1.86, 0.03)
		for s: float in [-1.0, 1.0]:                                        # 밑보(앞은 문 자리를 비운다)
			var gap: float = 0.38 if k == 0 else 0.0
			LowPolyKit.board(b, minf(s * gap, s * (half - 0.15)), 0.34, maxf(s * gap, s * (half - 0.15)), 0.42, 0.03)
		if k > 0:
			LowPolyKit.beam(b, Vector2(-half + 0.14, 1.0), Vector2(-half + 0.62, 1.74), 0.09, 0.024)
			LowPolyKit.beam(b, Vector2(half - 0.14, 1.0), Vector2(half - 0.62, 1.74), 0.09, 0.024)
	b.transform = Transform3D.IDENTITY
	b.color = stone[0]
	for sx: float in [-1.0, 1.0]:                                           # 깎은 모서리의 돌
		for sz: float in [-1.0, 1.0]:
			var lift := Vector3(sx, 0.0, sz) * 0.006
			b.add_quad_facing([Vector3(sx * (hw - 0.08), 0.06, sz * hd) + lift, Vector3(sx * hw, 0.06, sz * (hd - 0.08)) + lift,
					Vector3(sx * hw, 0.36, sz * (hd - 0.08)) + lift, Vector3(sx * (hw - 0.08), 0.36, sz * hd) + lift], Vector3(sx, 0.0, sz))
	# 앞: 아치문
	b.transform = LowPolyKit.on_wall(0.0, hd, 0.0)
	b.color = p.rock().lightened(0.26)
	LowPolyKit.trim(b, LowPolyKit.arch(0.6, 0.78, 6), LowPolyKit.arch(0.78, 0.78, 6), 0.055, false)
	LowPolyKit.plank_door(b, 0.6, 0.78, LowPolyLandmarks.BRAND_TEAL.darkened(0.10), LowPolyLandmarks.GOLD, 4, 0.02, rng)
	# 앞 오른쪽: 진열창 + 빵 + 줄무늬 차양
	var shop: float = w * 0.30
	b.transform = LowPolyKit.on_wall(0.0, hd, 1.06) * Transform3D(Basis.IDENTITY, Vector3(shop, 0.0, 0.0))
	LowPolyKit.window(b, 0.62, 0.52, p.wood().lightened(0.10), Color("#FFE2A8"), 0.05, false)
	for q: Vector3 in [Vector3(-0.17, -0.22, 0.11), Vector3(0.06, -0.22, 0.13), Vector3(0.22, -0.22, 0.09)]:
		b.color = Color("#D98B3A")
		b.add_dome(Vector3(q.z, q.z * 0.9, 0.03), 6, 2, Vector3(q.x, q.y, -0.016), false)
	_awning(b, 0.86, 0.50, 0.17, 0.155, Color("#FF6F61"), Color("#FFF6E6"))
	# 앞 왼쪽: 덧문 창 + 꽃 상자
	b.transform = LowPolyKit.on_wall(0.0, hd, 1.18) * Transform3D(Basis.IDENTITY, Vector3(-w * 0.30, 0.0, 0.0))
	LowPolyKit.window(b, 0.34, 0.42, p.wood().lightened(0.10), glass)
	LowPolyLandmarks._shutters(b, 0.34, 0.42, LowPolyLandmarks.BRAND_TEAL)
	LowPolyLandmarks._flower_box(b, p, 0.58, -0.32, 0.10)
	# 옆 · 뒤 창
	for k2: int in [1, 2, 3]:
		b.transform = LowPolyKit.on_wall(PI * 0.5 * float(k2), hd if k2 == 2 else hw, 1.14)
		LowPolyKit.window(b, 0.44, 0.46, p.wood().lightened(0.10), glass)
		LowPolyLandmarks._shutters(b, 0.44, 0.46, LowPolyLandmarks.BRAND_TEAL)
		if k2 != 2:
			LowPolyLandmarks._flower_box(b, p, 0.72, -0.34, 0.09)
	b.transform = Transform3D.IDENTITY
	_gable_roof(b, p, hw, hd, rng)
	# 간판(문 위, 글자 없음): 나무 판 + 칼집 난 빵
	b.transform = LowPolyKit.on_wall(0.0, hd + 0.02, 1.62)
	b.color = p.trunk()
	LowPolyKit.plaque(b, LowPolyKit.circle(0.21, 10, Vector2.ZERO, PI * 0.1), 0.05)
	b.color = Color("#FFF1DA")
	LowPolyKit.plaque(b, LowPolyKit.circle(0.175, 10, Vector2.ZERO, PI * 0.1), 0.006, 0.05)
	b.color = Color("#E09A45")
	LowPolyKit.plaque(b, PackedVector2Array([Vector2(-0.13, -0.05), Vector2(0.13, -0.05), Vector2(0.14, 0.02), Vector2(0.07, 0.075), Vector2(-0.07, 0.075), Vector2(-0.14, 0.02)]), 0.02, 0.056)
	b.color = Color("#FFE3B0")
	for x: float in [-0.065, 0.0, 0.065]:
		LowPolyKit.beam(b, Vector2(x - 0.02, -0.01), Vector2(x + 0.02, 0.05), 0.018, 0.0, 0.080)
	# 굴뚝: 벽돌 몸 + 갓돌 + 연기 구멍
	b.transform = Transform3D(Basis.IDENTITY, Vector3(w * 0.28, 0.0, d * 0.15))
	var brick: Array[Color] = [Color("#C9705A"), Color("#B9604C"), Color("#D68268")]
	LowPolyKit.masonry(b, 4, PI * 0.25, 0.155 * sqrt(2.0), 0.155 * sqrt(2.0), 2.32, 3.06, 5, 1, brick, Color("#8E4C40"), rng, 0.02, 0.01)
	b.color = p.rock().lightened(0.22)
	b.add_box(Vector3(0.35, 0.09, 0.35), Vector3(0.0, 3.105, 0.0))
	b.color = Color("#4A3A3A")
	b.add_disc(0.10, 6, Vector3(0.0, 3.153, 0.0))
	b.transform = Transform3D.IDENTITY
	return b


## 뭉게구름(하늘 장식 · 구름 발판 표현의 바탕): 납작한 바닥 + 봉우리 4 + 곁 덩어리 1 (D-193 — LowPolySky)
static func cloud(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(909, variant)
	var b := LowPolyMeshBuilder.new()
	LowPolySky.puff_cluster(b, p, Vector3(0.0, -0.18, 0.0), 0.95, rng, 4)
	return b


static func _rng(salt: int, variant: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = salt * 7919 + variant * 104729
	return rng


## 줄무늬 차양(벽 지역 좌표): 폭 w, 위 높이 y, 내려온 높이 h, 나온 깊이 out — 줄 7 + 끝 물결 자락
static func _awning(b: LowPolyMeshBuilder, w: float, y: float, h: float, out: float, one: Color, two: Color) -> void:
	var n: int = 7
	for k: int in range(n):
		var x0: float = -w * 0.5 + w * float(k) / float(n)
		var x1: float = -w * 0.5 + w * float(k + 1) / float(n)
		var hi: float = -0.01
		var q: Array = [Vector3(x0, y - h, -out), Vector3(x1, y - h, -out), Vector3(x1, y, hi), Vector3(x0, y, hi)]
		b.color = one if k % 2 == 0 else two
		b.add_quad_facing(q, Vector3(0.0, 1.0, -1.0))
		var tip := Vector3((x0 + x1) * 0.5, y - h - 0.09, -out)
		b.add_triangle_facing(q[0], q[1], tip, Vector3.FORWARD)
		b.color = b.color.darkened(0.35)
		b.add_quad_facing(q, Vector3(0.0, -1.0, 1.0))


## 박공지붕(용마루 = Z): 처마 y 1.85 · 용마루 y 3.05 · 벽 밖 0.2 m. 양 비탈 기와 6줄 + 앞뒤 박공벽(뼈대 · 둥근 창) + 처마 널 + 용마루 덮개
static func _gable_roof(b: LowPolyMeshBuilder, p: LowPolyPalette, hw: float, hd: float, rng: RandomNumberGenerator) -> void:
	var ex: float = hw + 0.2
	var ez: float = hd + 0.2
	var y0: float = 1.85
	var y1: float = 3.05
	var slope: float = (y1 - y0) / ex
	var tiles: Array[Color] = LowPolyLandmarks._tiles(p)
	for s: float in [-1.0, 1.0]:
		LowPolyKit.shingles(b, Vector3(s * ex, y0, -ez), Vector3(s * ex, y0, ez), Vector3(0.0, y1, ez), Vector3(0.0, y1, -ez), 6, 6, 0.035, Vector3(s, 1.0, 0.0), tiles, rng)
		b.color = p.wood().darkened(0.18)                               # 처마 밑(옆 · 앞뒤)
		b.add_quad_facing([Vector3(s * ex, y0, -ez), Vector3(s * ex, y0, ez), Vector3(s * (hw - 0.05), y0 + 0.03, ez), Vector3(s * (hw - 0.05), y0 + 0.03, -ez)], Vector3.DOWN)
		for z: float in [-1.0, 1.0]:
			b.add_quad_facing([Vector3(s * ex, y0 - 0.0, z * ez), Vector3(0.0, y1 - 0.09, z * ez), Vector3(0.0, y1 - 0.09, z * (hd - 0.02)), Vector3(s * ex, y0, z * (hd - 0.02))], Vector3(-s, -1.0, 0.0))
	for turn: float in [0.0, PI]:
		b.transform = LowPolyKit.on_wall(turn, hd, 0.0)
		b.color = p.wall()
		b.add_triangle_facing(Vector3(-hw, y0, 0.0), Vector3(hw, y0, 0.0), Vector3(0.0, y0 + hw * slope + 0.14, 0.0), Vector3.FORWARD)
		b.color = p.trunk()
		LowPolyKit.board(b, -hw, y0 - 0.02, hw, y0 + 0.09, 0.05)
		LowPolyKit.board(b, -0.05, y0 + 0.75, 0.05, y1 - 0.1, 0.035)
		for s: float in [-1.0, 1.0]:
			LowPolyKit.beam(b, Vector2(s * hw * 0.62, y0 + 0.08), Vector2(s * hw * 0.30, y0 + 0.52), 0.08, 0.035)
		b.transform = LowPolyKit.on_wall(turn, hd, y0 + 0.46)
		LowPolyKit.round_window(b, 0.17, 8, p.wood().lightened(0.10), LowPolyLandmarks.GLASS)
		b.transform = LowPolyKit.on_wall(turn, ez - 0.03, 0.0)
		b.color = p.wood().lightened(0.14)
		for s2: float in [-1.0, 1.0]:                                        # 처마 널(지붕 선 바로 아래)
			LowPolyKit.plaque(b, PackedVector2Array([Vector2(s2 * ex, y0), Vector2(0.0, y1), Vector2(0.0, y1 - 0.15), Vector2(s2 * (ex - 0.13), y0)]), 0.03)
	b.transform = Transform3D.IDENTITY
	b.color = p.roof().darkened(0.22)
	b.add_box(Vector3(0.13, 0.07, ez * 2.0), Vector3(0.0, y1 - 0.035, 0.0))
