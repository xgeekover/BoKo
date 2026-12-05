class_name ExploreTestHub
extends Node3D
## **시험용 허브 지형**(Phase 2 — 모듈이 아니라 Core 시험 콘텐츠, `modules/`에 두지 않는다). 프리미티브 상자 충돌 지형을 아래 표로 만든다:
## 섬 바닥 40 × 40 m(윗면 y = 0, 남쪽·서쪽 가장자리는 열려 있어 떨어질 수 있다) · 북쪽·동쪽 울타리 10칸 · 집(벽 4면) ·
## 높은 전망대(1.5 m)와 경사(약 22°)·계단(0.25 m × 5단) · 점프 턱(1.0 m) · 좁은 틈(0.8 m) · NPC 자리 2 · 상호작용 물체 1 ·
## 마커(PlayerSpawn · RecoveryPoints/* · NpcAnchors/* · FallLimit — WorldHubController가 읽는 이름, 모듈 entry_scene과 같은 규약).
## 수치는 SCN-01·SCN-02와 사용자 점검(MAN-P2-02·03)이 기대는 자리라 상수로 드러낸다.
## **꾸미기(P2-D)** — 위 충돌 지형은 그대로 두고 P2-A 절차 로우폴리 소품을 얹는다(ProceduralAssetLibrary — W1 팔레트):
##   · 땅 덮개(풀·꽃) = PropScatter MultiMesh(그룹 boko_prop — 품질의 밀도·보이는 거리 대상), 충돌 없음(걸어 지나가는 풀), 구조물 자리·
##     NPC·게시판·시작·복귀 지점 근처는 비운다(GROUND_CLEAR_*).
##   · 나무 10·큰 바위 2(+ 곁 작은 바위) = 고정 자리 TREES·BIG_ROCKS(SCN-01·02 길과 MAN-P2-02 울타리 밀기 자리에서 떨어진 구석) — 충돌 =
##     보이는 모양(LAYER_WORLD, 지나가지 못함 — 사용자 점검 "벽 통과 0"과 같은 규칙, 수정 라운드 A-04: 나무 = 보이는 면을 덮는 원기둥,
##     바위 = 메시 볼록 껍질). 밀도로 숨기지 않는다(boko_prop 아님 — 보이지 않는 충돌 방지).
##   · 울타리 = 충돌 상자는 그대로(높이 1.0 m), 보이는 것만 로우폴리 울타리 1 m 칸 × 80(MultiMesh, 높이를 충돌에 맞춰 늘림).
##     + 보이지 않는 막 FenceBlockerNorth·East(수정 라운드 2 F-5 — 정본 v0.4.1 "울타리는 넘을 수 없는 경계": 점프 1.1 m > 울타리 1.0 m라 넘어갔다)
##     — 울타리 줄 위 땅에서 FENCE_BLOCK_TOP까지, 줄 끝 너머 FENCE_BLOCK_OVERHANG. 층 = PlayerTuning.LAYER_BOUNDARY(보코만 막고 카메라는 보지 않음).
##   · 섬 = 충돌 상자 그대로, 보이는 것 = 잔디 윗판 + 흙 몸통 + 아래 바위 뿌리(island_hub 메시) · 하늘 구름 · 먼 작은 섬(충돌 없음).
##   · 집 = 벽 상자 그대로 + 박공 지붕·문·창(지붕·굴뚝만 볼록 껍질 충돌 — 보코는 닿지 못하는 높이, 카메라 구 쓸기용). 그림자를 만드는 빛은 없다(허브 Sun — 품질이 켠다).
##     문·창은 벽면 밖으로 TRIM_RELIEF만 나오게 벽에 붙인다(수정 라운드 2 F-4 — 예전 0.08 m는 충돌 없이 튀어나와 벽을 미는 보코 캡슐이 약 6 cm 겹쳤다).
## NPC 마커 메타 `rig`(WorldHubController가 RigFactory로 만든다): TestGuide = core.rig.npc_cylinder · TestBuilder = core.rig.npc_box.

const ISLAND_HALF: float = 20.0
const ISLAND_THICKNESS: float = 3.0
const FENCE_HEIGHT: float = 1.0
const FENCE_THICKNESS: float = 0.15
const FENCE_SEGMENT: float = 8.0
const FENCE_BLOCK_TOP: float = FENCE_HEIGHT + 2.2     # m — 보이지 않는 막의 윗면(정본: 울타리 위 2.0 m 이상)
const FENCE_BLOCK_OVERHANG: float = 0.5               # m — 울타리 줄 양 끝 너머로 더(모서리 옆으로 돌아 넘지 못하게)
## m — 집 문·창 꾸밈이 벽면 밖으로 나온 두께(그림이 벽과 겹쳐 깜빡이지 않을 만큼만 — 보코 캡슐 안전 여유 SAFE_MARGIN 0.02 m보다 작다)
const TRIM_RELIEF: float = 0.01
const TRIM_DEPTH: float = 0.08                        # m — 꾸밈 상자 두께(나머지는 벽 속)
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
## 구름 바다(수정 라운드 V-2): 예전엔 #E4F2FF를 빛 받는 재질로 400 m 판에 칠해 햇빛·환경광을 받아 거의 흰색(255)이 되고, 판 끝(200 m)이
## 지평선 아래 약 10°에 걸려 울타리 너머 "흰 띠"로 보였다. → 빛 받지 않는 재질(색 그대로) · 하늘색(#BDE0FE)에 흰색 35 %를 섞은 연한 하늘빛 ·
## 판을 CLOUD_SEA_SIZE로 넓혀 끝이 지평선(약 1° 아래)에 붙게 — 하늘보다 조금 밝은 아지랑이 바다로 보인다(순백 넓은 면 금지 GAME_DESIGN §9.3-4)
const CLOUD := Color("#D4EBFE")          # = 하늘색 #BDE0FE에 흰색 35 %
const CLOUD_SEA_SIZE: float = 4000.0
const EDGE_TRIM: float = 0.6
const CLOUD_SEA_Y: float = -30.0
const GRASS_TOP_THICKNESS: float = 0.25
const NPC_RIGS: Dictionary = {"TestGuide": &"core.rig.npc_cylinder", "TestBuilder": &"core.rig.npc_box"}

## 꾸미기 고정 자리(머리 주석) — [생성기, variant, x, z, 크기 배율]
const TREES: Array = [
	[&"tree_round", 0, -17.5, -17.0, 1.25], [&"tree_pine", 1, -15.5, -18.0, 1.2], [&"tree_pine", 2, -18.0, -15.2, 1.05],
	[&"tree_round", 1, -17.8, -8.5, 1.15], [&"tree_pine", 0, -17.2, -5.0, 1.1],
	[&"tree_round", 2, 16.8, -8.0, 1.2], [&"tree_pine", 1, 17.4, -4.0, 1.15], [&"tree_round", 0, 17.2, 0.5, 1.0],
	[&"tree_pine", 2, 16.2, 13.6, 1.25], [&"tree_round", 1, 17.6, 16.6, 1.15],
]
const BIG_ROCKS: Array = [[&"rock_large", 0, 16.0, 9.6, 1.0], [&"rock_large", 1, -16.6, -12.0, 0.9]]
## 충돌 = 보이는 모양(수정 라운드 A-04 — 예전 줄기 원기둥 0.24 m·바위 원기둥 0.75 m × 배율·곁 작은 바위 충돌 없음은 보이는 것보다 작았다):
##   나무 = 세로 원기둥, 반지름 = 땅에서 TREE_COLLIDE_HEIGHT까지 보이는 면의 가장 먼 수평 거리(소나무 아랫가지·둥근 나무 잎 아랫면 포함 —
##   보코가 점프해도 머리가 잎 속으로 들어가지 않는 높이), 줄기보다 작지 않게 · 바위(큰·곁 작은) = 메시 꼭짓점의 볼록 껍질
const TREE_TRUNK_RADIUS: float = 0.24
const TREE_COLLIDE_HEIGHT: float = PlayerTuning.BODY_HEIGHT + PlayerTuning.JUMP_HEIGHT
## 땅 덮개를 비울 곳: 사각형 [x0, z0, x1, z1](구조물 + 0.3 m) · 원 [x, z, r]
const GROUND_CLEAR_RECTS: Array = [
	[5.7, -6.3, 12.3, -0.7], [-14.3, -14.3, -5.7, -5.7], [-14.3, -6.3, -10.7, -2.0], [-6.3, -12.3, -3.2, -7.7],
	[3.7, 9.7, 6.3, 12.3], [6.7, 9.7, 14.1, 11.8],
]
const GROUND_CLEAR_CIRCLES: Array = [[-4.0, 6.0, 1.2], [3.5, -14.0, 1.1], [0.0, 8.0, 1.0], [0.0, 15.5, 0.8], [-15.5, 0.0, 0.8],
		[-12.0, 12.0, 0.8]]
const GROUND_MARGIN_OPEN: float = 1.0      # 열린 가장자리(남·서)에서 이만큼 안쪽까지만
const GROUND_MARGIN_FENCE: float = 0.5     # 울타리(북·동) 안쪽
const GROUND_COUNTS: Dictionary = {&"grass_tuft": 260, &"flower": 120}
const GROUND_SEED: int = 20261130
const CLOUD_COUNT: int = 12
const FAR_ISLANDS: Array = [[0, -40.0, -9.0, -34.0, 2.2], [1, 44.0, -12.0, -16.0, 2.8], [2, 32.0, -7.0, 42.0, 1.8],
		[0, -46.0, -14.0, 22.0, 2.5]]

var _materials: Dictionary = {}    # Color.to_html → StandardMaterial3D (같은 색 재질 하나)
var _library: ProceduralAssetLibrary = null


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
	_library = ProceduralAssetLibrary.new()
	var terrain := Node3D.new()
	terrain.name = "Terrain"
	add_child(terrain)
	# 섬 바닥(윗면 y = 0) — 충돌은 상자 하나, 보이는 것 = 잔디 윗판 + 흙 몸통(+ 아래 바위 뿌리는 _decorate)
	_block(terrain, "Island", Vector3(0.0, -ISLAND_THICKNESS * 0.5, 0.0), Vector3(ISLAND_HALF * 2.0, ISLAND_THICKNESS, ISLAND_HALF * 2.0), GRASS,
			true, false)
	_block(terrain, "IslandTop", Vector3(0.0, -GRASS_TOP_THICKNESS * 0.5, 0.0),
			Vector3(ISLAND_HALF * 2.0, GRASS_TOP_THICKNESS, ISLAND_HALF * 2.0), GRASS, false)
	_block(terrain, "IslandBody", Vector3(0.0, -GRASS_TOP_THICKNESS - (ISLAND_THICKNESS - GRASS_TOP_THICKNESS) * 0.5, 0.0),
			Vector3(ISLAND_HALF * 2.0 - 0.02, ISLAND_THICKNESS - GRASS_TOP_THICKNESS, ISLAND_HALF * 2.0 - 0.02), DIRT, false)
	# 열린 가장자리(남·서) 흙빛 띠 — "여기서 떨어질 수 있다"가 보이게(충돌 없음, 윗면보다 1 cm 위)
	_block(terrain, "EdgeTrimSouth", Vector3(0.0, 0.01, ISLAND_HALF - EDGE_TRIM * 0.5), Vector3(ISLAND_HALF * 2.0, 0.02, EDGE_TRIM), DIRT, false)
	_block(terrain, "EdgeTrimWest", Vector3(-ISLAND_HALF + EDGE_TRIM * 0.5, 0.01, 0.0), Vector3(EDGE_TRIM, 0.02, ISLAND_HALF * 2.0), DIRT, false)
	# 섬 아래 구름 바다(충돌 없음) — 가장자리 너머가 하늘과 같은 색이라 지평선처럼 보이지 않게
	var sea: StaticBody3D = _block(terrain, "CloudSea", Vector3(0.0, CLOUD_SEA_Y, 0.0), Vector3(CLOUD_SEA_SIZE, 0.1, CLOUD_SEA_SIZE), CLOUD, false)
	var sea_mesh := sea.get_child(0) as MeshInstance3D
	var sea_mat := StandardMaterial3D.new()
	sea_mat.albedo_color = CLOUD
	sea_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sea_mat.disable_receive_shadows = true
	(sea_mesh.mesh as BoxMesh).material = sea_mat
	sea_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 울타리: 북쪽(z = -20 안쪽) 5칸 · 동쪽(x = +20 안쪽) 5칸
	var edge: float = ISLAND_HALF - FENCE_THICKNESS * 0.5
	for i: int in range(5):
		var a: float = -ISLAND_HALF + FENCE_SEGMENT * (i + 0.5)
		_block(terrain, "FenceNorth%d" % (i + 1), Vector3(a, FENCE_HEIGHT * 0.5, -edge), Vector3(FENCE_SEGMENT, FENCE_HEIGHT, FENCE_THICKNESS), FENCE,
				true, false)
		_block(terrain, "FenceEast%d" % (i + 1), Vector3(edge, FENCE_HEIGHT * 0.5, a), Vector3(FENCE_THICKNESS, FENCE_HEIGHT, FENCE_SEGMENT), FENCE,
				true, false)
	# 울타리 위 보이지 않는 막(머리 주석) — 울타리 줄마다 하나
	var span: float = ISLAND_HALF * 2.0 + FENCE_BLOCK_OVERHANG * 2.0
	_boundary(terrain, "FenceBlockerNorth", Vector3(0.0, FENCE_BLOCK_TOP * 0.5, -edge), Vector3(span, FENCE_BLOCK_TOP, FENCE_THICKNESS))
	_boundary(terrain, "FenceBlockerEast", Vector3(edge, FENCE_BLOCK_TOP * 0.5, 0.0), Vector3(FENCE_THICKNESS, FENCE_BLOCK_TOP, span))
	# 집(벽) + 지붕(충돌 없음 — 보기만)
	_box_between(terrain, "House", HOUSE_MIN, HOUSE_MAX, WALL)   # 지붕·문·창은 _house_trim(보이는 것만)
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
	for c: Node in npcs.get_children():
		c.set_meta(&"rig", NPC_RIGS.get(String(c.name), &"core.rig.npc_basic"))
	_decorate(terrain)


## 꾸미기(머리 주석) — 충돌 지형 위에 얹는 절차 소품. 결정적(같은 seed = 같은 배치)
func _decorate(terrain: Node3D) -> void:
	var decor := Node3D.new()
	decor.name = "Decor"
	terrain.add_child(decor)
	# 섬 아래 바위 뿌리(섬 상자 바닥 바로 위에 윗면을 숨긴다 — 아래로 드리운 흙·바위만 보인다)
	var roots := MeshInstance3D.new()
	roots.name = "IslandRoots"
	roots.mesh = _library.build_mesh(&"island_hub", 0)
	roots.scale = Vector3(0.8, 0.8, 0.8)
	roots.position = Vector3(0.0, -ISLAND_THICKNESS + 0.12, 0.0)
	decor.add_child(roots)
	# 울타리(보이는 것) — 1 m 칸, 높이를 충돌 상자(1.0 m)에 맞춘다(생성기 기둥 0.7 m)
	var fence_items: Array[Dictionary] = []
	var post_scale: float = FENCE_HEIGHT / 0.7
	var inner: float = ISLAND_HALF - FENCE_THICKNESS * 0.5
	for k: int in range(int(ISLAND_HALF * 2.0)):
		var a: float = -ISLAND_HALF + 0.5 + float(k)
		fence_items.append({"generator": &"fence", "transform": Transform3D(Basis().scaled(Vector3(1.0, post_scale, 1.0)),
				Vector3(a, 0.0, -inner))})
		fence_items.append({"generator": &"fence", "transform": Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(
				Vector3(1.0, post_scale, 1.0)), Vector3(inner, 0.0, a))})
	var fences: Node3D = PropScatter.build(_library, fence_items, 200.0)
	fences.name = "FenceMeshes"
	decor.add_child(fences)
	# 나무·바위(충돌 = 보이는 모양 — 고정 자리)
	var solid_items: Array[Dictionary] = solid_placements()
	var n_solid: int = 0
	for item: Dictionary in solid_items:
		n_solid += 1
		var xf: Transform3D = item["transform"]
		var mesh: ArrayMesh = _library.build_mesh(item["generator"], int(item["variant"]))
		if String(item["generator"]).begins_with("tree_"):
			var radius: float = maxf(PropCollision.footprint_radius(mesh, xf, 0.0, TREE_COLLIDE_HEIGHT), TREE_TRUNK_RADIUS)
			_collider(decor, "Tree%d" % n_solid, Vector3(xf.origin.x, TREE_COLLIDE_HEIGHT * 0.5, xf.origin.z), radius, TREE_COLLIDE_HEIGHT)
		else:
			_hull_collider(decor, "Rock%d" % n_solid, PropCollision.hull_points(mesh, xf))
	var solids: Node3D = PropScatter.build(_library, solid_items, 200.0)
	solids.name = "TreesAndRocks"
	decor.add_child(solids)
	# 땅 덮개(풀·꽃 — 충돌 없음, 품질 밀도 대상)
	var ground: Node3D = PropScatter.build(_library, ground_placements(), PropScatter.DEFAULT_CHUNK)
	ground.name = "GroundCover"
	for c: Node in ground.get_children():
		c.add_to_group(QualityPresets.PROP_GROUP)
		if c is GeometryInstance3D:
			# 풀·꽃은 그림자를 만들지 않는다(수정 라운드 V-1 — 작은 잎 그림자가 부드러운 필터로 번진 얼룩이 됐다 · 그림자 패스 비용도 줄임)
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	decor.add_child(ground)
	# 하늘 구름 · 먼 작은 섬(충돌 없음 — 섬 밖 멀리)
	var sky_items: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = GROUND_SEED + 7
	for i: int in range(CLOUD_COUNT):
		var ang2: float = TAU * float(i) / float(CLOUD_COUNT) + rng.randf_range(-0.2, 0.2)
		var dist: float = rng.randf_range(32.0, 48.0)
		var sc: float = rng.randf_range(3.0, 5.5)
		sky_items.append({"generator": &"cloud", "variant": i % 3, "transform": Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(
				Vector3(sc, sc * 0.8, sc)), Vector3(cos(ang2) * dist, rng.randf_range(-6.0, 6.0), sin(ang2) * dist))})
	for f: Array in FAR_ISLANDS:
		sky_items.append({"generator": &"island_chunk", "variant": int(f[0]), "transform": Transform3D(Basis().scaled(
				Vector3.ONE * float(f[4])), Vector3(float(f[1]), float(f[2]), float(f[3])))})
	var sky: Node3D = PropScatter.build(_library, sky_items, 400.0)
	sky.name = "SkyDecor"
	decor.add_child(sky)
	# 집 지붕·문·창(보이는 것만)
	_house_trim(decor)


## 지나갈 수 없는 소품 배치(결정적) — 나무 10 · 큰 바위 2 · 큰 바위마다 곁 작은 바위 3. {generator, variant, transform}. 시험이 같은 함수로 확인한다
static func solid_placements() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Array in TREES:
		out.append(_placement(t))
	for r: Array in BIG_ROCKS:
		out.append(_placement(r))
		for j: int in range(3):   # 곁 작은 바위(큰 바위에 붙은 자리)
			var ang: float = TAU * float(j) / 3.0 + float(r[1])
			out.append({"generator": &"rock_small", "variant": j, "transform": Transform3D(Basis(Vector3.UP, ang),
					Vector3(float(r[2]) + cos(ang) * 0.7, 0.0, float(r[3]) + sin(ang) * 0.7))})
	return out


## 땅 덮개 배치(결정적) — 섬 안쪽에서 GROUND_CLEAR_*·나무·바위 자리를 뺀 곳. 시험이 같은 함수로 확인한다
static func ground_placements() -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = GROUND_SEED
	var out: Array[Dictionary] = []
	var gens: Array = GROUND_COUNTS.keys()
	gens.sort()
	for g: Variant in gens:
		var n: int = int(GROUND_COUNTS[g])
		var placed: int = 0
		var tries: int = 0
		while placed < n and tries < n * 40:
			tries += 1
			var p := Vector3(rng.randf_range(-ISLAND_HALF + GROUND_MARGIN_OPEN, ISLAND_HALF - GROUND_MARGIN_FENCE), 0.0,
					rng.randf_range(-ISLAND_HALF + GROUND_MARGIN_FENCE, ISLAND_HALF - GROUND_MARGIN_OPEN))
			if not ground_is_clear(p):
				continue
			var sc: float = rng.randf_range(0.85, 1.3)
			out.append({"generator": StringName(String(g)), "variant": rng.randi_range(0, 2),
					"transform": Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc, sc)), p)})
			placed += 1
	return out


static func ground_is_clear(p: Vector3) -> bool:
	for r: Array in GROUND_CLEAR_RECTS:
		if p.x >= float(r[0]) and p.x <= float(r[2]) and p.z >= float(r[1]) and p.z <= float(r[3]):
			return false
	for c: Array in GROUND_CLEAR_CIRCLES:
		if Vector2(p.x - float(c[0]), p.z - float(c[1])).length() < float(c[2]):
			return false
	for t: Array in TREES + BIG_ROCKS:
		if Vector2(p.x - float(t[2]), p.z - float(t[3])).length() < 1.0:
			return false
	return true


## 고정 자리 소품 배치 하나 — [생성기, variant, x, z, 배율]
static func _placement(item: Array) -> Dictionary:
	var sc: float = float(item[4])
	return {"generator": item[0], "variant": int(item[1]),
			"transform": Transform3D(Basis(Vector3.UP, float(item[2]) * 0.37 + float(item[3]) * 0.11).scaled(Vector3(sc, sc, sc)),
					Vector3(float(item[2]), 0.0, float(item[3])))}


## 볼록 껍질 충돌(바위·지붕 — LAYER_WORLD, 점은 이 허브 공간)
func _hull_collider(parent: Node3D, node_name: String, points: PackedVector3Array) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var hull := ConvexPolygonShape3D.new()
	hull.points = points
	shape.shape = hull
	body.add_child(shape)
	parent.add_child(body)


## 보이지 않는 경계 상자(LAYER_BOUNDARY — 보코만 막는다, 보이는 메시 없음)
func _boundary(parent: Node3D, node_name: String, center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = center
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_BOUNDARY)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)


## 나무 충돌(세운 원기둥, LAYER_WORLD — 플레이어·카메라 가림 검사가 본다)
func _collider(parent: Node3D, node_name: String, center: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = center
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	shape.shape = cyl
	body.add_child(shape)
	parent.add_child(body)


## 집 박공 지붕 + 문(서쪽 면 — 길 쪽) + 창 2(남쪽 면) + 굴뚝. 충돌 없음 — 벽은 House 상자
func _house_trim(parent: Node3D) -> void:
	var b := LowPolyMeshBuilder.new()
	var w: float = HOUSE_MAX.x - HOUSE_MIN.x
	var d: float = HOUSE_MAX.z - HOUSE_MIN.z
	var cx: float = (HOUSE_MIN.x + HOUSE_MAX.x) * 0.5
	var cz: float = (HOUSE_MIN.z + HOUSE_MAX.z) * 0.5
	b.color = _library.palette.roof()
	b.add_prism(w + 0.6, 1.6, d + 0.6, Vector3(cx, HOUSE_MAX.y + 0.8, cz))
	b.color = _library.palette.trunk()
	var inset: float = TRIM_DEPTH * 0.5 - TRIM_RELIEF        # 꾸밈 상자 가운데를 벽 안쪽으로 — 바깥 면이 벽면 밖 TRIM_RELIEF
	b.add_box(Vector3(TRIM_DEPTH, 1.6, 1.0), Vector3(HOUSE_MIN.x + inset, 0.8, cz))
	b.color = Color("#8FD3FF")
	for x: float in [HOUSE_MIN.x + w * 0.28, HOUSE_MAX.x - w * 0.28]:
		b.add_box(Vector3(0.9, 0.8, TRIM_DEPTH), Vector3(x, 1.7, HOUSE_MAX.z - inset))
	b.color = _library.palette.rock_dark()
	b.add_box(Vector3(0.5, 1.2, 0.5), Vector3(cx + w * 0.25, HOUSE_MAX.y + 1.3, cz - d * 0.15))
	var mi := MeshInstance3D.new()
	mi.name = "HouseTrim"
	mi.mesh = b.commit(_library.material())
	parent.add_child(mi)
	# 지붕·굴뚝 충돌(벽 위 — 보코는 닿지 못하는 높이. 카메라 구 쓸기가 지붕 처마 속에 들어가지 않게 — 수정 라운드 A-01)
	var roof := PackedVector3Array()
	for p: Vector3 in PropCollision.hull_points(mi.mesh, Transform3D.IDENTITY):
		if p.y >= HOUSE_MAX.y - 0.01:
			roof.append(p)
	_hull_collider(parent, "HouseRoof", roof)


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


func _block(parent: Node3D, node_name: String, center: Vector3, size: Vector3, color: Color, solid: bool = true,
		show_mesh: bool = true) -> StaticBody3D:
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
	if show_mesh:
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
