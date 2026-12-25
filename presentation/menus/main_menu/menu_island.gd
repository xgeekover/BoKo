class_name MenuIsland
extends RefCounted
## 첫 화면의 작은 섬(그림 다듬기 — D-193): 넓적한 풀 섬 + 앞에서 보코에게 이어지는 길 + 나무 · 꽃 · 울타리 + 블록바람이 두고 간 코딩 블록 셋.
## 메시 셋(땅 · 소품 · 바위 뿌리 — 차지하는 상자가 저마다 좁아 무대를 더 크게 맞출 수 있다) · 재질 하나(부르는 쪽이 준 정점 색 재질) — 앱이 처음 그리는 3D라
## 셰이더를 늘리지 않는다(menu_backdrop.gd 머리 주석). 그림자도 땅 색으로 그려 둔다.
## 원점 = 보코 발밑(윗면 y = 0), 앞 = +Z. 소품은 월드맵 · 허브와 같은 생성기.

const HALF := Vector2(3.15, 1.85)                 # 섬 반폭(옆 · 앞뒤)
const SIDE_SCALE: float = 0.50                    # 흙 옆면 두께(LowPolyTerrain.island 세로 배율)
const ROOT_ROWS: Array[Vector2] = [Vector2(0.74, -0.78), Vector2(0.56, -1.12), Vector2(0.36, -1.52), Vector2(0.17, -1.86)]    # 바위 뿌리 고리(섬 반폭 비율, 높이)
const ROOT_TIP: float = -2.12
## [생성기, 모양, 자리(x, z), 크기 배율, 도는 각]
const PROPS: Array = [
	[&"tree_round", 1, Vector2(-1.95, -0.55), 0.86, 0.4], [&"tree_pine", 2, Vector2(-2.62, -0.05), 0.62, 0.0], [&"tree_pine", 0, Vector2(-1.15, -1.25), 0.70, 1.1],
	[&"tree_pine", 1, Vector2(2.55, -0.40), 0.74, 0.7], [&"tree_round", 3, Vector2(1.35, -1.20), 0.66, 2.1],
	[&"rock_small", 0, Vector2(-2.35, 0.82), 0.85, 0.3], [&"rock_small", 2, Vector2(2.45, 0.62), 0.70, 1.7],
]
const FENCE: Array = [[Vector2(0.22, -1.52), 0.06], [Vector2(-0.62, -1.50), -0.05], [Vector2(2.05, -1.02), -0.62]]
const BLOOMS: Array[StringName] = [&"daisy", &"sunny", &"bell_pink"]
const BLOOM_LEAN: float = 0.62
const FENCE_SCALE: float = 0.80
## [LowPolyDecor 모양, 갈래, 자리, 배율]
const PLANTS: Array = [
	[&"bush", 1, Vector2(-1.38, 0.10), 1.15], [&"bush", 0, Vector2(2.30, -0.72), 1.0], [&"bush", 0, Vector2(-2.72, 0.42), 0.80],
	[&"daisy", 0, Vector2(-1.62, 0.86), 1.70], [&"sunny", 0, Vector2(-1.02, 1.18), 1.55], [&"bell_pink", 0, Vector2(-2.10, 0.50), 1.70],
	[&"bell_pink", 0, Vector2(2.72, 0.34), 1.55], [&"daisy", 0, Vector2(2.42, 0.86), 1.50], [&"sunny", 0, Vector2(2.90, -0.10), 1.45], [&"bell_pink", 0, Vector2(-0.98, -0.70), 1.5],
	[&"tuft", 0, Vector2(-0.70, 1.02), 1.5], [&"tuft", 0, Vector2(-1.92, 1.12), 1.4], [&"tuft", 0, Vector2(1.86, 1.16), 1.4],
	[&"tuft", 1, Vector2(-0.95, -0.78), 1.3], [&"tuft", 0, Vector2(2.62, 0.62), 1.3], [&"tuft", 0, Vector2(-0.35, -1.15), 1.4], [&"clover", 0, Vector2(-1.72, 0.45), 1.2],
	[&"clover", 0, Vector2(1.72, 0.86), 1.1], [&"pebble", 1, Vector2(0.98, 1.02), 1.5],
]
## 코딩 블록(블록 갈래 색 — 움직이기 파랑 · 반복 보라 · 행동 노랑): [가운데, 도는 각, 갈래, 화살표]
const BLOCKS: Array = [[Vector3(1.42, 0.27, -0.12), 0.30, &"motion", true], [Vector3(2.02, 0.27, 0.14), -0.24, &"loop", false], [Vector3(1.68, 0.81, 0.0), 0.10, &"action", true]]
const BLOCK_SIZE: float = 0.54
const SHADE: float = 0.22


## [땅, 소품, 바위 뿌리]
static func build(p: LowPolyPalette, material: Material, boko_foot: float) -> Array[ArrayMesh]:
	var lib := ProceduralAssetLibrary.new(p)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for it: Array in PROPS:
		var at: Vector2 = it[2]
		st.append_from(lib.build_mesh(it[0], it[1]), 0, Transform3D(Basis(Vector3.UP, float(it[4])).scaled(Vector3.ONE * float(it[3])), Vector3(at.x, 0.0, at.y)))
	for f: Array in FENCE:
		var at: Vector2 = f[0]
		st.append_from(lib.build_mesh(&"fence", 0), 0, Transform3D(Basis(Vector3.UP, float(f[1])).scaled(Vector3.ONE * FENCE_SCALE), Vector3(at.x, 0.0, at.y)))
	for it: Array in PLANTS:
		var at: Vector2 = it[2]
		var plant: ArrayMesh = LowPolyDecor.build(it[0], p, it[1]).bake_light(0.12, 0.9).commit()
		var lean := Basis(Vector3.RIGHT, BLOOM_LEAN if BLOOMS.has(it[0]) else 0.0)            # 꽃은 얼굴이 보이게 앞으로 숙인다
		st.append_from(plant, 0, Transform3D((lean * Basis(Vector3.UP, at.x * 5.0)).scaled(Vector3.ONE * float(it[3])), Vector3(at.x, 0.0, at.y)))
	for it: Array in BLOCKS:
		st.append_from(_block(it[2], it[3]).commit(), 0, Transform3D(Basis(Vector3.UP, float(it[1])), it[0]))
	var props: ArrayMesh = IslandDiorama.hazed(st.commit_to_arrays(), Color(0, 0, 0, 0), material)
	return [_ground(p, boko_foot).commit(material), props, _root(p).commit(material)]


## 아래로 좁아지는 바위(밑으로 갈수록 하늘빛 그늘)
static func _root(p: LowPolyPalette) -> LowPolyMeshBuilder:
	const SIDES: int = 14
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var b := LowPolyMeshBuilder.new()
	var prev := PackedVector3Array()
	for r: int in range(ROOT_ROWS.size()):
		var ring := PackedVector3Array()
		for i: int in range(SIDES):
			var a: float = TAU * float(i) / float(SIDES)
			var k: float = ROOT_ROWS[r].x * (1.0 if r == 0 else rng.randf_range(0.82, 1.14))
			ring.append(Vector3(cos(a) * HALF.x * k, ROOT_ROWS[r].y * (1.0 if r == 0 else rng.randf_range(0.92, 1.10)), sin(a) * HALF.y * k))
		for i: int in range(SIDES if r > 0 else 0):
			var j: int = (i + 1) % SIDES
			var out: Vector3 = prev[i] + prev[j]
			out.y = -0.6
			b.color = p.rock().lightened(0.03) if (i + r) % 3 != 0 else p.rock_dark()
			b.add_triangle_facing(prev[i], prev[j], ring[i], out)
			b.color = p.rock()
			b.add_triangle_facing(prev[j], ring[j], ring[i], out)
		prev = ring
	b.color = p.rock_dark()
	for i: int in range(SIDES):
		b.add_triangle_facing(prev[i], prev[(i + 1) % SIDES], Vector3(0.1, ROOT_TIP, 0.0), prev[i] + Vector3.DOWN)
	b.grade_height(0, ROOT_TIP, ROOT_ROWS[0].y, SceneLook.root_shade(p), Color.WHITE)
	return b.bake_light(0.0, 0.7)


static func _ground(p: LowPolyPalette, boko_foot: float) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	const R: float = 3.0
	var isle: LowPolyMeshBuilder = LowPolyTerrain.island(p, R, 22, 0.35, 5)
	b.append_transformed(isle, Transform3D(Basis.from_scale(Vector3(HALF.x / R, SIDE_SCALE, HALF.y / R)), Vector3.ZERO))
	var grass: Color = p.grass_deep()
	for it: Array in PROPS:                                              # 나무 · 돌 발밑 그늘(해 반대쪽으로)
		var at: Vector2 = it[2]
		var wide: float = (0.62 if it[0] != &"rock_small" else 0.34) * float(it[3])
		_shade(b, Vector3(at.x + wide * 0.28, 0.0, at.y + wide * 0.22), wide, grass)
	_shade(b, Vector3(1.86, 0.0, 0.14), 0.82, grass)
	_path(b, p)
	b.color = p.path().darkened(0.10)
	b.add_disc(boko_foot * 1.35, 18, Vector3(0.05, 0.030, 0.06))
	b.color = p.path().darkened(SHADE)
	b.add_disc(boko_foot, 16, Vector3(0.03, 0.036, 0.03))
	return b.bake_light(0.0, 0.7)


static func _shade(b: LowPolyMeshBuilder, at: Vector3, r: float, ground: Color) -> void:
	for k: int in range(2):
		b.color = ground.darkened(SHADE * (0.45 if k == 0 else 0.95))
		b.add_disc(r * (1.32 if k == 0 else 1.0), 14, Vector3(at.x, 0.012 + 0.004 * float(k), at.z))


## 앞 가장자리에서 보코 발밑의 둥근 마당까지 휘어 오는 길
static func _path(b: LowPolyMeshBuilder, p: LowPolyPalette) -> void:
	for layer: int in range(2):
		b.color = p.path_edge() if layer == 0 else p.path()
		b.add_disc(0.98 if layer == 0 else 0.86, 20, Vector3(0.0, 0.020 + 0.004 * float(layer), 0.0))
		var half: float = 0.40 if layer == 0 else 0.30
		var a := Vector2(0.62, 1.70)
		var c := Vector2(0.72, 0.95)
		var z := Vector2(0.10, 0.45)
		var last := PackedVector3Array()
		for i: int in range(8):
			var t: float = float(i) / 7.0
			var q: Vector2 = a.lerp(c, t).lerp(c.lerp(z, t), t)
			var side: Vector2 = (c.lerp(z, t) - a.lerp(c, t)).normalized().orthogonal() * half
			var row := PackedVector3Array([Vector3(q.x + side.x, 0.021 + 0.004 * float(layer), q.y + side.y), Vector3(q.x - side.x, 0.021 + 0.004 * float(layer), q.y - side.y)])
			if i > 0:
				b.add_quad_facing([last[0], last[1], row[1], row[0]], Vector3.UP)
			last = row


## 코딩 블록 하나: 모서리를 깎은 상자 + 위 돌기 + 앞면 그림(움직이기 · 행동 = 화살표, 반복 = 고리) — 글자 없음
static func _block(category: StringName, arrow: bool) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var fill: Color = BlockStyles.fill_of(category)
	b.color = fill
	b.add_box(Vector3.ONE * BLOCK_SIZE, Vector3.ZERO, 0.055)
	b.color = fill.lightened(0.12)
	b.add_cylinder(0.11, 0.10, 0.07, 10, Vector3(0.0, BLOCK_SIZE * 0.5, 0.0), false, true)
	b.color = LowPolyPalette.WHITE_SOFT
	var z: float = BLOCK_SIZE * 0.5 + 0.004
	if arrow:
		b.add_quad_facing([Vector3(-0.15, -0.045, z), Vector3(0.02, -0.045, z), Vector3(0.02, 0.045, z), Vector3(-0.15, 0.045, z)], Vector3.BACK)
		b.add_triangle_facing(Vector3(0.01, -0.13, z), Vector3(0.16, 0.0, z), Vector3(0.01, 0.13, z), Vector3.BACK)
	else:
		for k: int in range(9):
			var a0: float = 0.5 + TAU * 0.80 * float(k) / 9.0
			var a1: float = 0.5 + TAU * 0.80 * float(k + 1) / 9.0
			b.add_quad_facing([Vector3(cos(a0) * 0.10, sin(a0) * 0.10, z), Vector3(cos(a1) * 0.10, sin(a1) * 0.10, z), Vector3(cos(a1) * 0.16, sin(a1) * 0.16, z),
					Vector3(cos(a0) * 0.16, sin(a0) * 0.16, z)], Vector3.BACK)
	return b.bake_light(0.0, 0.6)
