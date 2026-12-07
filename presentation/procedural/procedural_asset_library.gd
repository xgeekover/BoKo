class_name ProceduralAssetLibrary
extends RefCounted
## 절차 메시 생성기 목록 + 캐시(ADR-0010 결정 1 — "절차 생성 비용은 캐시(core 범위)로 한 번만").
## 자산 키 → 생성기 연결: `core/data/assets/asset_keys.json`의 `source: "procedural:<생성기>"`(DATA_MODEL §1.6).
## 키를 읽어 이 목록을 부르는 조립(CompositionRoot·ResourceManager.resolve)은 단계 2(P2-D) — 여기는 생성기 이름만 안다.
## 리그(`procedural:boko`·`procedural:npc_*`)는 메시가 아니라 RigFactory가 만든다(RIG_SOURCES).
## 같은 (생성기, variant) = 같은 ArrayMesh 인스턴스(공유) — 팔레트를 바꾸면 캐시를 비운다.

const PREFIX: String = "procedural:"

## 메시 생성기 → (분류, 기본 붙일 자리). 분류 = 성능 예산 표(PERFORMANCE_PLAN §5.2)의 행 묶음 이름 — tests/performance/budgets.json
const MESH_GENERATORS: Dictionary = {
	&"tree_round": &"prop", &"tree_pine": &"prop", &"rock_small": &"prop", &"rock_large": &"prop",
	&"grass_tuft": &"prop", &"flower": &"prop", &"fence": &"prop", &"bridge": &"prop", &"house_small": &"prop",
	&"cloud": &"prop",
	&"island_hub": &"terrain", &"island_chunk": &"terrain", &"hill": &"terrain", &"tile_block": &"terrain",
	# 퍼즐 보드(P3-C — LowPolyPuzzle): 타일 5 + 오브젝트·표시
	&"tile_ground": &"board", &"tile_goal": &"board", &"tile_wall": &"board", &"tile_water": &"board", &"tile_pillar": &"board",
	&"piece_goal_flag": &"puzzle", &"piece_gem": &"puzzle", &"piece_coin": &"puzzle", &"piece_key": &"puzzle",
	&"piece_package": &"puzzle", &"piece_switch": &"puzzle", &"piece_lever": &"puzzle", &"piece_door_frame": &"puzzle",
	&"piece_door_panel": &"puzzle", &"piece_crate": &"puzzle", &"piece_conveyor": &"puzzle", &"piece_device": &"puzzle",
	&"piece_device_lamp": &"puzzle", &"piece_fuel_cell": &"puzzle", &"piece_arrow": &"puzzle", &"piece_turn_arc": &"puzzle",
	&"hat_explorer": &"cosmetic", &"hat_straw": &"cosmetic", &"hat_captain": &"cosmetic", &"hat_leaf": &"cosmetic",
	&"outfit_scarf": &"cosmetic", &"outfit_glasses": &"cosmetic", &"acc_flag": &"cosmetic", &"acc_cape": &"cosmetic",
	&"acc_map_roll": &"cosmetic", &"acc_hardhat": &"cosmetic", &"acc_bread_hat": &"cosmetic", &"acc_scarf": &"cosmetic",
}

## 꾸미기 메시를 붙일 기본 리그 자리(CosmeticDefinition.visual.socket이 없을 때 — DATA_MODEL §11.2). &"body" = 몸 띠(outfit)
const DEFAULT_ATTACH: Dictionary = {
	&"hat_explorer": &"head", &"hat_straw": &"head", &"hat_captain": &"head", &"hat_leaf": &"head",
	&"outfit_scarf": &"body", &"outfit_glasses": &"face", &"acc_flag": &"hand_r", &"acc_cape": &"back",
	&"acc_map_roll": &"back", &"acc_hardhat": &"head", &"acc_bread_hat": &"head", &"acc_scarf": &"body",
}

## RigFactory가 아는 리그 생성기(source = "procedural:" + 이름)
const RIG_SOURCES: Array[StringName] = [&"boko", &"npc_basic", &"npc_cylinder", &"npc_box", &"npc_cone", &"npc_sphere",
		&"npc_turtle", &"npc_tangly"]

var palette: LowPolyPalette
var _cache: Dictionary = {}   # "gen#variant" → ArrayMesh


func _init(p: LowPolyPalette = null) -> void:
	palette = p if p != null else LowPolyPalette.new()


func set_palette(p: LowPolyPalette) -> void:
	palette = p if p != null else LowPolyPalette.new()
	_cache.clear()


## "procedural:tree_round" → &"tree_round", 그 밖 → &""
static func generator_of(source: String) -> StringName:
	if source.begins_with(PREFIX) and source.length() > PREFIX.length():
		return StringName(source.substr(PREFIX.length()))
	return &""


func has_mesh(generator: StringName) -> bool:
	return MESH_GENERATORS.has(generator)


func mesh_generators() -> Array[StringName]:
	var out: Array[StringName] = []
	for k: StringName in MESH_GENERATORS.keys():
		out.append(k)
	return out


static func category_of(generator: StringName) -> StringName:
	return MESH_GENERATORS.get(generator, &"")


static func default_attach(generator: StringName) -> StringName:
	return DEFAULT_ATTACH.get(generator, &"")


## 공유 정점 색 재질(팔레트 하나당 하나 — MM-6)
func material() -> StandardMaterial3D:
	return palette.vertex_material()


## 캐시된 메시(표면 재질 = 공유 정점 색 재질). 모르는 생성기 = null
func build_mesh(generator: StringName, variant: int = 0) -> ArrayMesh:
	var cache_key: String = "%s#%d" % [generator, variant]
	if _cache.has(cache_key):
		return _cache[cache_key]
	var b: LowPolyMeshBuilder = builder(generator, variant)
	if b == null:
		return null
	var mesh: ArrayMesh = b.commit(material())
	_cache[cache_key] = mesh
	return mesh


func cached_count() -> int:
	return _cache.size()


## 캐시하지 않은 원본 빌더(삼각형 수 검사·병합용). 모르는 생성기 = null
func builder(generator: StringName, variant: int = 0) -> LowPolyMeshBuilder:
	var p: LowPolyPalette = palette
	match generator:
		&"tree_round": return LowPolyProps.tree_round(p, variant)
		&"tree_pine": return LowPolyProps.tree_pine(p, variant)
		&"rock_small": return LowPolyProps.rock_small(p, variant)
		&"rock_large": return LowPolyProps.rock_large(p, variant)
		&"grass_tuft": return LowPolyProps.grass_tuft(p, variant)
		&"flower": return LowPolyProps.flower(p, variant)
		&"fence": return LowPolyProps.fence(p, variant)
		&"bridge": return LowPolyProps.bridge(p, variant)
		&"house_small": return LowPolyProps.house_small(p, variant)
		&"cloud": return LowPolyProps.cloud(p, variant)
		&"island_hub": return LowPolyTerrain.island_hub(p, variant)
		&"island_chunk": return LowPolyTerrain.island_chunk(p, variant)
		&"hill": return LowPolyTerrain.hill(p, variant)
		&"tile_block": return LowPolyTerrain.tile_block(p, variant)
		&"tile_ground": return LowPolyPuzzle.tile_ground(p, variant)
		&"tile_goal": return LowPolyPuzzle.tile_goal(p, variant)
		&"tile_wall": return LowPolyPuzzle.tile_wall(p, variant)
		&"tile_water": return LowPolyPuzzle.tile_water(p, variant)
		&"tile_pillar": return LowPolyPuzzle.tile_pillar(p, variant)
		&"piece_goal_flag": return LowPolyPuzzle.piece_goal_flag(p, variant)
		&"piece_gem": return LowPolyPuzzle.piece_gem(p, variant)
		&"piece_coin": return LowPolyPuzzle.piece_coin(p, variant)
		&"piece_key": return LowPolyPuzzle.piece_key(p, variant)
		&"piece_package": return LowPolyPuzzle.piece_package(p, variant)
		&"piece_switch": return LowPolyPuzzle.piece_switch(p, variant)
		&"piece_lever": return LowPolyPuzzle.piece_lever(p, variant)
		&"piece_door_frame": return LowPolyPuzzle.piece_door_frame(p, variant)
		&"piece_door_panel": return LowPolyPuzzle.piece_door_panel(p, variant)
		&"piece_crate": return LowPolyPuzzle.piece_crate(p, variant)
		&"piece_conveyor": return LowPolyPuzzle.piece_conveyor(p, variant)
		&"piece_device": return LowPolyPuzzle.piece_device(p, variant)
		&"piece_device_lamp": return LowPolyPuzzle.piece_device_lamp(p, variant)
		&"piece_fuel_cell": return LowPolyPuzzle.piece_fuel_cell(p, variant)
		&"piece_arrow": return LowPolyPuzzle.piece_arrow(p, variant)
		&"piece_turn_arc": return LowPolyPuzzle.piece_turn_arc(p, variant)
		&"hat_explorer": return LowPolyCosmetics.hat_explorer()
		&"hat_straw": return LowPolyCosmetics.hat_straw()
		&"hat_captain": return LowPolyCosmetics.hat_captain()
		&"hat_leaf": return LowPolyCosmetics.hat_leaf()
		&"outfit_scarf": return LowPolyCosmetics.outfit_scarf()
		&"outfit_glasses": return LowPolyCosmetics.outfit_glasses()
		&"acc_flag": return LowPolyCosmetics.acc_flag()
		&"acc_cape": return LowPolyCosmetics.acc_cape()
		&"acc_map_roll": return LowPolyCosmetics.acc_map_roll()
		&"acc_hardhat": return LowPolyCosmetics.acc_hardhat()
		&"acc_bread_hat": return LowPolyCosmetics.acc_bread_hat()
		&"acc_scarf": return LowPolyCosmetics.acc_scarf()
	return null
