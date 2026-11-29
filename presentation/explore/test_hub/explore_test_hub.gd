class_name ExploreTestHub
extends Node3D
## **시험용 허브 지형**(Phase 2 — 모듈이 아니라 Core 시험 콘텐츠, `modules/`에 두지 않는다). 프리미티브 상자 충돌 지형을 아래 표로 만든다:
## 섬 바닥 40 × 40 m(윗면 y = 0, 남쪽·서쪽 가장자리는 열려 있어 떨어질 수 있다) · 북쪽·동쪽 울타리 10칸 · 집(벽 4면) ·
## 높은 전망대(1.5 m)와 경사(약 22°)·계단(0.25 m × 5단) · 점프 턱(1.0 m) · 좁은 틈(0.8 m) · NPC 자리 2 · 상호작용 물체 1 ·
## 마커(PlayerSpawn · RecoveryPoints/* · NpcAnchors/* · FallLimit — WorldHubController가 읽는 이름, 모듈 entry_scene과 같은 규약).
## 수치는 SCN-01·SCN-02와 사용자 점검(MAN-P2-02·03)이 기대는 자리라 상수로 드러낸다. 장식 소품·보코 리그는 P2-D.

const ISLAND_HALF: float = 20.0
const ISLAND_THICKNESS: float = 3.0
const FENCE_HEIGHT: float = 1.0
const FENCE_THICKNESS: float = 0.15
const FENCE_SEGMENT: float = 8.0
const SPAWN := Vector3(0.0, 0.0, 8.0)                 # 북쪽(-Z)을 본다 — 앞으로 약 25 m 빈 길(SCN-01 걷기·달리기)
const FALL_LIMIT_Y: float = -4.0
const RECOVERY_SOUTH := Vector3(0.0, 0.0, 15.5)
const RECOVERY_WEST := Vector3(-15.5, 0.0, 0.0)
const RECOVERY_SOUTHWEST := Vector3(-12.0, 0.0, 12.0)
## 집(벽 덩어리): x 6~12, z -6~-1, 높이 3
const HOUSE_MIN := Vector3(6.0, 0.0, -6.0)
const HOUSE_MAX := Vector3(12.0, 3.0, -1.0)
## 전망대: x -14~-6, z -14~-6, 윗면 1.5. 경사 = 남쪽(z -6 → -2.3, x -14~-11), 계단 = 동쪽(x -6 → -3.5, z -12~-8, 5단)
const DECK_MIN := Vector3(-14.0, 0.0, -14.0)
const DECK_MAX := Vector3(-6.0, 1.5, -6.0)
const RAMP_X := Vector2(-14.0, -11.0)
const RAMP_Z := Vector2(-6.0, -2.3)
const STAIR_STEPS: int = 5
const STAIR_RISE: float = 0.25
const STAIR_DEPTH: float = 0.5
const STAIR_Z := Vector2(-12.0, -8.0)
## 점프 턱: x 4~6, z 10~12, 높이 1.0
const LEDGE_MIN := Vector3(4.0, 0.0, 10.0)
const LEDGE_MAX := Vector3(6.0, 1.0, 12.0)
## 좁은 틈: 두 덩어리(z 10~11.5, 높이 2) 사이 x 10.0~10.8
const GAP_X := Vector2(10.0, 10.8)
const GAP_Z := Vector2(10.0, 11.5)
const GAP_BLOCK_HEIGHT: float = 2.0
const NPC_GUIDE := Vector3(3.5, 0.0, -14.0)           # NpcAnchors/TestGuide (npc_id test_guide)
const NPC_BUILDER := Vector3(-9.0, 1.5, -10.0)        # NpcAnchors/TestBuilder (전망대 위)
const BOARD_POS := Vector3(-4.0, 0.0, 6.0)            # 상호작용 물체 test_board

const GRASS := Color("#7BD389")
const DIRT := Color("#B98A5A")
const WALL := Color("#F2E8CF")
const ROOF := Color("#E76F51")
const FENCE := Color("#8D6E63")
const STONE := Color("#A8B5C0")
const DECK := Color("#9CCB86")
const CLOUD := Color("#F4FAFF")
const EDGE_TRIM: float = 0.6
const CLOUD_SEA_Y: float = -30.0

var _materials: Dictionary = {}    # Color.to_html → StandardMaterial3D (같은 색 재질 하나)


func _init() -> void:
	_build()


## 울타리·벽 이름 목록(사용자 점검 MAN-P2-02 #1 "벽·울타리 10곳" — 이 이름의 StaticBody3D)
static func wall_names() -> PackedStringArray:
	var out := PackedStringArray()
	for i: int in range(5):
		out.append("FenceNorth%d" % (i + 1))
	for i: int in range(5):
		out.append("FenceEast%d" % (i + 1))
	out.append("House")
	return out


func _build() -> void:
	var terrain := Node3D.new()
	terrain.name = "Terrain"
	add_child(terrain)
	# 섬 바닥(윗면 y = 0)
	_block(terrain, "Island", Vector3(0.0, -ISLAND_THICKNESS * 0.5, 0.0), Vector3(ISLAND_HALF * 2.0, ISLAND_THICKNESS, ISLAND_HALF * 2.0), GRASS)
	_block(terrain, "IslandSkirt", Vector3(0.0, -ISLAND_THICKNESS - 0.5, 0.0), Vector3(ISLAND_HALF * 1.6, 1.0, ISLAND_HALF * 1.6), DIRT, false)
	# 열린 가장자리(남·서) 흙빛 띠 — "여기서 떨어질 수 있다"가 보이게(충돌 없음, 윗면보다 1 cm 위)
	_block(terrain, "EdgeTrimSouth", Vector3(0.0, 0.01, ISLAND_HALF - EDGE_TRIM * 0.5), Vector3(ISLAND_HALF * 2.0, 0.02, EDGE_TRIM), DIRT, false)
	_block(terrain, "EdgeTrimWest", Vector3(-ISLAND_HALF + EDGE_TRIM * 0.5, 0.01, 0.0), Vector3(EDGE_TRIM, 0.02, ISLAND_HALF * 2.0), DIRT, false)
	# 섬 아래 구름 바다(충돌 없음) — 가장자리 너머가 하늘과 같은 색이라 지평선처럼 보이지 않게
	_block(terrain, "CloudSea", Vector3(0.0, CLOUD_SEA_Y, 0.0), Vector3(400.0, 0.1, 400.0), CLOUD, false)
	# 울타리: 북쪽(z = -20 안쪽) 5칸 · 동쪽(x = +20 안쪽) 5칸
	var edge: float = ISLAND_HALF - FENCE_THICKNESS * 0.5
	for i: int in range(5):
		var a: float = -ISLAND_HALF + FENCE_SEGMENT * (i + 0.5)
		_block(terrain, "FenceNorth%d" % (i + 1), Vector3(a, FENCE_HEIGHT * 0.5, -edge), Vector3(FENCE_SEGMENT, FENCE_HEIGHT, FENCE_THICKNESS), FENCE)
		_block(terrain, "FenceEast%d" % (i + 1), Vector3(edge, FENCE_HEIGHT * 0.5, a), Vector3(FENCE_THICKNESS, FENCE_HEIGHT, FENCE_SEGMENT), FENCE)
	# 집(벽) + 지붕(충돌 없음 — 보기만)
	_box_between(terrain, "House", HOUSE_MIN, HOUSE_MAX, WALL)
	_block(terrain, "HouseRoof", Vector3((HOUSE_MIN.x + HOUSE_MAX.x) * 0.5, HOUSE_MAX.y + 0.25, (HOUSE_MIN.z + HOUSE_MAX.z) * 0.5),
			Vector3(HOUSE_MAX.x - HOUSE_MIN.x + 0.6, 0.5, HOUSE_MAX.z - HOUSE_MIN.z + 0.6), ROOF, false)
	# 전망대 + 경사 + 계단
	_box_between(terrain, "Deck", DECK_MIN, DECK_MAX, DECK)
	_ramp(terrain)
	for k: int in range(STAIR_STEPS):
		var top: float = DECK_MAX.y - STAIR_RISE * (k + 1)
		var x0: float = DECK_MAX.x + STAIR_DEPTH * k
		_box_between(terrain, "Stair%d" % (k + 1), Vector3(x0, 0.0, STAIR_Z.x), Vector3(x0 + STAIR_DEPTH, top, STAIR_Z.y), STONE)
	# 점프 턱
	_box_between(terrain, "Ledge", LEDGE_MIN, LEDGE_MAX, STONE)
	# 좁은 틈(0.8 m)
	_box_between(terrain, "GapWestBlock", Vector3(GAP_X.x - 3.0, 0.0, GAP_Z.x), Vector3(GAP_X.x, GAP_BLOCK_HEIGHT, GAP_Z.y), STONE)
	_box_between(terrain, "GapEastBlock", Vector3(GAP_X.y, 0.0, GAP_Z.x), Vector3(GAP_X.y + 3.0, GAP_BLOCK_HEIGHT, GAP_Z.y), STONE)
	# 상호작용 물체(게시판)
	var board := ExploreObjectView.new()
	board.name = "TestBoard"
	board.target_id = &"test_board"
	board.size = Vector3(1.4, 1.1, 0.25)
	board.position = BOARD_POS
	add_child(board)
	# 마커
	_marker(self, "PlayerSpawn", SPAWN, 0.0)
	_marker(self, "FallLimit", Vector3(0.0, FALL_LIMIT_Y, 0.0), 0.0)
	var rec := Node3D.new()
	rec.name = "RecoveryPoints"
	add_child(rec)
	_marker(rec, "South", RECOVERY_SOUTH, 0.0)
	_marker(rec, "West", RECOVERY_WEST, 0.0)
	_marker(rec, "SouthWest", RECOVERY_SOUTHWEST, 0.0)
	var npcs := Node3D.new()
	npcs.name = "NpcAnchors"
	add_child(npcs)
	_marker(npcs, "TestGuide", NPC_GUIDE, deg_to_rad(90.0))       # 서쪽(-X, 길 쪽)을 본다
	_marker(npcs, "TestBuilder", NPC_BUILDER, deg_to_rad(-90.0))  # 동쪽(+X, 계단 쪽)을 본다


## 경사: 전망대 남쪽 가장자리(z = -6, y = 1.5)에서 바닥(z = -2.3, y = 0)까지 기운 판
func _ramp(parent: Node3D) -> void:
	var run: float = RAMP_Z.y - RAMP_Z.x
	var rise: float = DECK_MAX.y
	var angle: float = atan2(rise, run)
	var length: float = sqrt(run * run + rise * rise) + 0.4      # 아래 끝을 땅속으로 조금 더
	var thick: float = 0.4
	var up := Vector3(0.0, cos(angle), sin(angle))
	var top_mid := Vector3((RAMP_X.x + RAMP_X.y) * 0.5, rise * 0.5, (RAMP_Z.x + RAMP_Z.y) * 0.5)
	# 위 끝을 맞춘 채 아래로 0.4 m 늘렸으니 가운데를 경사 아래쪽(+z·-y)으로 0.2 m 옮긴다
	var along := Vector3(0.0, -sin(angle), cos(angle))
	var center: Vector3 = top_mid - up * thick * 0.5 + along * 0.2
	var body: StaticBody3D = _block(parent, "Ramp", center, Vector3(RAMP_X.y - RAMP_X.x, thick, length), DECK)
	body.rotation = Vector3(angle, 0.0, 0.0)


func ramp_angle_deg() -> float:
	return rad_to_deg(atan2(DECK_MAX.y, RAMP_Z.y - RAMP_Z.x))


func _box_between(parent: Node3D, node_name: String, a: Vector3, b: Vector3, color: Color) -> StaticBody3D:
	return _block(parent, node_name, (a + b) * 0.5, (b - a).abs(), color)


func _block(parent: Node3D, node_name: String, center: Vector3, size: Vector3, color: Color, solid: bool = true) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = center
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_WORLD) if solid else 0
	body.collision_mask = 0
	if solid:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = _material(color)
	mesh.mesh = bm
	body.add_child(mesh)
	parent.add_child(body)
	return body


func _material(color: Color) -> StandardMaterial3D:
	var key: String = color.to_html()
	if not _materials.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		_materials[key] = m
	return _materials[key]


func _marker(parent: Node3D, node_name: String, at: Vector3, yaw: float) -> Marker3D:
	var m := Marker3D.new()
	m.name = node_name
	m.position = at
	m.rotation = Vector3(0.0, yaw, 0.0)
	parent.add_child(m)
	return m
