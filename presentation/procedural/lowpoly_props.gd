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
	b.color = p.rock()
	b.add_blob(Vector3(0.32, 0.22, 0.28), 6, 3, Vector3(0.0, 0.14, 0.0), 0.18, rng)
	return b


## 큰 바위(지름 약 1.6 m) + 곁 바위
static func rock_large(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(404, variant)
	var b := LowPolyMeshBuilder.new()
	b.color = p.rock()
	b.add_blob(Vector3(0.8, 0.62, 0.7), 7, 4, Vector3(0.0, 0.45, 0.0), 0.16, rng)
	b.color = p.rock_dark()
	b.add_blob(Vector3(0.36, 0.28, 0.32), 5, 3, Vector3(0.72, 0.18, 0.3), 0.18, rng)
	return b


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


## 울타리 1칸(1 m): 기둥 2 + 가로대 2
static func fence(p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = p.wood()
	for x: float in [-0.45, 0.45]:
		b.add_box(Vector3(0.1, 0.7, 0.1), Vector3(x, 0.35, 0.0))
	b.color = p.wood().lightened(0.08)
	b.add_box(Vector3(1.0, 0.08, 0.05), Vector3(0.0, 0.5, 0.0))
	b.add_box(Vector3(1.0, 0.08, 0.05), Vector3(0.0, 0.25, 0.0))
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


## 작은 건물(빵집·우체국 같은 집 한 채, 약 3 × 3 m): 벽 + 지붕(삼각 기둥) + 문 + 창 2 + 굴뚝
static func house_small(p: LowPolyPalette, variant: int = 0) -> LowPolyMeshBuilder:
	var rng := _rng(808, variant)
	var b := LowPolyMeshBuilder.new()
	var w: float = rng.randf_range(2.6, 3.2)
	var d: float = rng.randf_range(2.4, 2.8)
	b.color = p.wall()
	b.add_box(Vector3(w, 1.9, d), Vector3(0.0, 0.95, 0.0), 0.08)
	b.color = p.roof()
	b.add_prism(w + 0.4, 1.2, d + 0.4, Vector3(0.0, 2.45, 0.0))
	b.color = p.trunk()
	b.add_box(Vector3(0.7, 1.15, 0.08), Vector3(0.0, 0.58, -d * 0.5 - 0.02))
	b.color = Color("#8FD3FF")
	for x: float in [-w * 0.3, w * 0.3]:
		b.add_box(Vector3(0.45, 0.45, 0.06), Vector3(x, 1.25, -d * 0.5 - 0.02))
	b.color = p.rock_dark()
	b.add_box(Vector3(0.35, 0.8, 0.35), Vector3(w * 0.28, 2.75, d * 0.15))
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
