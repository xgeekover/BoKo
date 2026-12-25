class_name ProceduralAssetLibrary
extends RefCounted
## 절차 메시 생성기 목록 + 캐시(ADR-0010 결정 1 — "절차 생성 비용은 캐시(core 범위)로 한 번만").
## 자산 키 → 생성기 연결: `core/data/assets/asset_keys.json`의 `source: "procedural:<생성기>"`(DATA_MODEL §1.6).
## 키를 읽어 이 목록을 부르는 조립(CompositionRoot·ResourceManager.resolve)은 단계 2(P2-D) — 여기는 생성기 이름만 안다.
## 리그(`procedural:boko`·`procedural:npc_*`)는 메시가 아니라 RigFactory가 만든다(RIG_SOURCES).
## 같은 (생성기, variant) = 같은 ArrayMesh 인스턴스(공유) — 팔레트를 바꾸면 캐시를 비운다.
## (P4-W) 허브 명소(LowPolyLandmarks — 분류 landmark) · 크기 인수: SIZED 생성기는 build_mesh_sized(생성기, variant, size)로 길이·높이·반지름을
##   바꾼 메시를 만든다(허브 props `variant` "모양/크기" — HubProps). 효과 키(core.fx.* — 메시가 아니라 입자 노드)는 ProceduralFx가 만든다.
## (P5-WA) Core 0.2.0 월드 상징 소품(GAME_DESIGN §9.8): 월드 묶음 생성기 파일이 `SHAPE_COUNT`(생성기 → 모양 수)·`has`·`build(생성기, 팔레트, 모양, 크기)`를
##   내고 builder()는 그 파일로 넘긴다(공장 = LowPolyFactory). 분류·크기 인수는 이 파일의 MESH_GENERATORS·SIZED, 예산 행은 budgets.json(새 행 없음).
## (P5-WB) 숲 = LowPolyForest · 별항구 = LowPolySpace(같은 넘김 줄) · NPC 액세서리 6 · 월드 모자 3 = LowPolyCosmetics(붙일 소켓 = DEFAULT_ATTACH) ·
##   우주 헬멧 구 = 두 번째 반투명 표면(_add_glass_surface — 재질 = glass_material, 라이브러리당 하나).
## (P6-AR — GAME_DESIGN §9.9) Core 0.3.0 꾸미기 7(LowPolyCosmetics — 바람개비 variant 1 = 도는 날개, 랜턴 발광 구 = 그늘 없는 두 번째 표면
##   _add_glow_surface · glow_material) + 허브 수집품 바람방울(LowPolyCollectibles.wind_bell — prop). 자산 키 줄은 P6-SN 병합 뒤(PHASE6_NOTES_AR 4절).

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
	# 허브 명소(P4-W — LowPolyLandmarks)
	&"map_tower": &"landmark", &"tower_map": &"landmark", &"mission_board": &"landmark", &"wind_gate": &"landmark",
	&"wind_ribbon": &"landmark", &"boko_statue": &"landmark", &"bridge_span": &"landmark", &"fountain": &"landmark",
	&"stepping_stone": &"prop", &"pond": &"landmark", &"flag_pole": &"landmark", &"flag_cloth": &"landmark",
	&"plaza": &"landmark", &"ground_cover": &"prop",
	# 공장 월드 상징 소품(P5-WA — LowPolyFactory, GAME_DESIGN §9.8 "예산 범주" 칸의 분류)
	&"factory_windmill": &"landmark", &"factory_hall": &"landmark", &"factory_lamp": &"prop", &"factory_shelf": &"landmark",
	&"factory_crate_stack": &"prop", &"factory_conveyor": &"landmark", &"factory_charger": &"prop", &"factory_gear": &"landmark",
	&"factory_bubble_vent": &"landmark",
	# 숲 월드 상징 소품(P5-WB — LowPolyForest, §9.8 "예산 범주" 칸의 분류)
	&"forest_mushroom_giant": &"prop", &"forest_mushroom_cluster": &"prop", &"forest_firefly_lantern": &"prop",
	&"forest_fog_bank": &"landmark", &"forest_turtle_rock": &"landmark", &"forest_vine_arch": &"landmark", &"forest_signpost": &"prop",
	&"forest_log": &"prop",
	# 별항구 상징 소품(P5-WB — LowPolySpace)
	&"space_deck_panel": &"landmark", &"space_starship": &"landmark", &"space_telescope": &"landmark", &"space_constellation": &"landmark",
	&"space_blackboard": &"landmark", &"space_signal_light": &"prop", &"space_planet_orb": &"prop", &"space_antenna": &"landmark",
	&"space_training_ring": &"landmark",
	# NPC 액세서리 6 · 월드 모자 3(P5-WB — LowPolyCosmetics, §9.8 cosmetic · cosmetic_item)
	&"acc_gear_top": &"cosmetic", &"acc_antenna": &"cosmetic", &"acc_leaf_wings": &"cosmetic", &"acc_mushroom_cap": &"cosmetic",
	&"acc_round_helmet": &"cosmetic", &"acc_number_screen": &"cosmetic",
	&"hat_gear": &"cosmetic", &"hat_mushroom": &"cosmetic", &"hat_bubble": &"cosmetic",
	# Core 0.3.0 꾸미기 7 · 허브 수집품(P6-AR — GAME_DESIGN §9.9)
	&"outfit_bowtie": &"cosmetic", &"outfit_star_vest": &"cosmetic", &"acc_pinwheel": &"cosmetic", &"acc_lantern": &"cosmetic",
	&"acc_kite": &"cosmetic", &"hat_crown": &"cosmetic", &"acc_tangly": &"cosmetic",
	&"wind_bell": &"prop",
}

## (D-193) 분류 → (바닥 그늘 높이 m, 세기). 없는 분류 = 굽지 않음
const BAKE: Dictionary = {
	&"prop": Vector2(0.22, 1.0), &"landmark": Vector2(0.55, 1.0), &"terrain": Vector2(0.0, 0.8), &"board": Vector2(0.0, 0.8),
	&"puzzle": Vector2(0.0, 0.7), &"cosmetic": Vector2(0.0, 0.5),
}
## 납작한 것 — 바닥 그늘을 주면 통째로 어두워진다
const FLAT: Array[StringName] = [&"plaza", &"pond", &"stepping_stone", &"space_deck_panel", &"factory_conveyor", &"bridge_span", &"bridge"]
const NO_BAKE: Array[StringName] = [&"cloud", &"wind_ribbon", &"forest_fog_bank", &"piece_arrow", &"piece_turn_arc"]

## 몸 전체가 빛 띠인 생성기 — 공유 정점 색 재질 대신 band_material(라이브러리 하나당 하나)
const LIGHT_BANDS: Array[StringName] = [&"wind_ribbon"]

## 크기 인수를 받는 생성기 → (뜻, 기본값 m). size ≤ 0 = 기본값. 그 밖 생성기는 크기 인수를 받지 않는다(HubProps가 경고)
const SIZED: Dictionary = {
	&"island_hub": {"meaning": "radius", "default": 24.0, "min": 6.0, "max": 40.0},
	&"island_chunk": {"meaning": "radius", "default": 3.0, "min": 1.5, "max": 12.0},
	&"bridge_span": {"meaning": "length", "default": LowPolyLandmarks.BRIDGE_DEFAULT_LENGTH, "min": 2.0, "max": 24.0},
	&"wind_ribbon": {"meaning": "height", "default": LowPolyLandmarks.RIBBON_DEFAULT_HEIGHT, "min": 4.0, "max": 40.0},
	&"pond": {"meaning": "radius", "default": LowPolyLandmarks.POND_DEFAULT_RADIUS, "min": 0.8, "max": 8.0},
	&"plaza": {"meaning": "radius", "default": LowPolyLandmarks.PLAZA_DEFAULT_RADIUS, "min": 1.5, "max": 10.0},
	&"ground_cover": {"meaning": "radius", "default": LowPolyLandmarks.GROUND_COVER_DEFAULT_RADIUS, "min": 1.0, "max": 8.0},
	&"factory_conveyor": {"meaning": "length", "default": LowPolyFactory.CONVEYOR_DEFAULT_LENGTH, "min": 2.0, "max": 16.0},
	&"factory_gear": {"meaning": "radius", "default": LowPolyFactory.GEAR_DEFAULT_RADIUS, "min": 0.4, "max": 4.0},
	&"forest_mushroom_giant": {"meaning": "height", "default": LowPolyForest.MUSHROOM_DEFAULT_HEIGHT, "min": 1.2, "max": 5.0},
	&"forest_fog_bank": {"meaning": "radius", "default": LowPolyForest.FOG_DEFAULT_RADIUS, "min": 2.0, "max": 12.0},
	&"forest_log": {"meaning": "length", "default": LowPolyForest.LOG_DEFAULT_LENGTH, "min": 1.5, "max": 8.0},
	&"space_deck_panel": {"meaning": "radius", "default": LowPolySpace.DECK_DEFAULT_RADIUS, "min": 1.5, "max": 12.0},
	&"space_planet_orb": {"meaning": "radius", "default": LowPolySpace.PLANET_DEFAULT_RADIUS, "min": 0.3, "max": 3.0},
	&"space_training_ring": {"meaning": "radius", "default": LowPolySpace.RING_DEFAULT_RADIUS, "min": 1.0, "max": 4.0},
}

## 꾸미기 메시를 붙일 기본 리그 자리(CosmeticDefinition.visual.socket이 없을 때 — DATA_MODEL §11.2). &"body" = 몸 띠(outfit)
const DEFAULT_ATTACH: Dictionary = {
	&"hat_explorer": &"head", &"hat_straw": &"head", &"hat_captain": &"head", &"hat_leaf": &"head",
	&"outfit_scarf": &"body", &"outfit_glasses": &"face", &"acc_flag": &"hand_r", &"acc_cape": &"back",
	&"acc_map_roll": &"back", &"acc_hardhat": &"head", &"acc_bread_hat": &"head", &"acc_scarf": &"body",
	# (P5-WB) §9.8 NPC 액세서리(리그 소켓) · 월드 모자
	&"acc_gear_top": &"head", &"acc_antenna": &"head", &"acc_leaf_wings": &"back", &"acc_mushroom_cap": &"head",
	&"acc_round_helmet": &"head", &"acc_number_screen": &"head",
	&"hat_gear": &"head", &"hat_mushroom": &"head", &"hat_bubble": &"head",
	&"outfit_bowtie": &"body", &"outfit_star_vest": &"body", &"acc_pinwheel": &"back", &"acc_lantern": &"hand_r",
	&"acc_kite": &"back", &"hat_crown": &"head", &"acc_tangly": &"back",
}

## RigFactory가 아는 리그 생성기(source = "procedural:" + 이름)
const RIG_SOURCES: Array[StringName] = [&"boko", &"npc_basic", &"npc_cylinder", &"npc_box", &"npc_cone", &"npc_sphere",
		&"npc_turtle", &"npc_tangly"]

var palette: LowPolyPalette
var baked: bool = true                # (D-193) 메시에 구운 빛을 칠함. 끄면 팔레트 값 그대로(raw — 색 역할을 보는 시험 · 진단)
var _cache: Dictionary = {}   # "gen#variant" → ArrayMesh
var _glass_material: StandardMaterial3D = null
var _glow_material: StandardMaterial3D = null
var _band_material: StandardMaterial3D = null


func _init(p: LowPolyPalette = null) -> void:
	palette = p if p != null else LowPolyPalette.new()


## (D-193) 구운 빛 없이 만드는 라이브러리 — 정점 색 = 팔레트 역할 색 그대로
static func raw(p: LowPolyPalette = null) -> ProceduralAssetLibrary:
	var lib := ProceduralAssetLibrary.new(p)
	lib.baked = false
	return lib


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
	return build_mesh_sized(generator, variant, 0.0)


## (P4-W) 크기 인수가 있는 캐시된 메시 — size ≤ 0 또는 크기를 받지 않는 생성기면 build_mesh와 같은 메시. 크기는 SIZED 범위로 자른다
func build_mesh_sized(generator: StringName, variant: int, size: float) -> ArrayMesh:
	var s: float = clamp_size(generator, size)
	var cache_key: String = "%s#%d" % [generator, variant] if s <= 0.0 else "%s#%d@%.3f" % [generator, variant, s]
	if _cache.has(cache_key):
		return _cache[cache_key]
	var b: LowPolyMeshBuilder = builder(generator, variant, s)
	if b == null:
		return null
	var mesh: ArrayMesh = (bake(b, generator) if baked else b).commit(band_material() if LIGHT_BANDS.has(generator) else material())
	_add_glass_surface(mesh, generator)
	_add_glow_surface(mesh, generator)
	_cache[cache_key] = mesh
	return mesh


## (D-193) 분류마다 구운 빛(LowPolyMeshBuilder.bake_light): 땅에 서는 것은 바닥 가까이 살짝 어둡게. 구름은 자기 색(LowPolySky)을 쓴다
static func bake(b: LowPolyMeshBuilder, generator: StringName) -> LowPolyMeshBuilder:
	if NO_BAKE.has(generator):
		return b
	var spec: Vector2 = BAKE.get(category_of(generator), Vector2.ZERO)
	if FLAT.has(generator):
		spec.x = 0.0
	return b.bake_light(spec.x, spec.y) if spec.y > 0.0 else b


## (P5-WB) 반투명 부분이 있는 생성기(LowPolyCosmetics.GLASS_GENERATORS — 우주 헬멧 구)는 두 번째 표면 + 반투명 재질 하나(공유 정점 색 재질 밖 —
## GAME_DESIGN §9.8 hat_bubble · PHASE5_NOTES_S N-S11). 삼각형 수(count_triangles)는 두 표면을 함께 센다
func _add_glass_surface(mesh: ArrayMesh, generator: StringName) -> void:
	if not LowPolyCosmetics.GLASS_GENERATORS.has(generator):
		return
	var g: LowPolyMeshBuilder = LowPolyCosmetics.glass_builder(generator)
	if g == null or g.is_empty():
		return
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, g.commit().surface_get_arrays(0))
	mesh.surface_set_material(mesh.get_surface_count() - 1, glass_material())


## (P6-AR) 약한 발광 부분이 있는 생성기(LowPolyCosmetics.GLOW_GENERATORS — 랜턴 구)는 두 번째 표면 + 그늘 없는 재질 하나
func _add_glow_surface(mesh: ArrayMesh, generator: StringName) -> void:
	if not LowPolyCosmetics.GLOW_GENERATORS.has(generator):
		return
	var g: LowPolyMeshBuilder = LowPolyCosmetics.glow_builder(generator)
	if g == null or g.is_empty():
		return
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, g.commit().surface_get_arrays(0))
	mesh.surface_set_material(mesh.get_surface_count() - 1, glow_material())


## 그늘 없는 발광 재질(라이브러리 하나당 하나)
func glow_material() -> StandardMaterial3D:
	if _glow_material == null:
		_glow_material = LowPolyCosmetics.make_glow_material()
	return _glow_material


## 반투명 재질(라이브러리 하나당 하나 — 우주 헬멧 구가 공유)
func glass_material() -> StandardMaterial3D:
	if _glass_material == null:
		_glass_material = LowPolyCosmetics.make_glass_material()
	return _glass_material


## 빛 띠 재질(바람 리본 — LowPolyLandmarks.make_band_material)
func band_material() -> StandardMaterial3D:
	if _band_material == null:
		_band_material = LowPolyLandmarks.make_band_material()
	return _band_material


static func is_sized(generator: StringName) -> bool:
	return SIZED.has(generator)


## 크기 인수 → SIZED 범위 안 값. 0 이하·크기를 받지 않는 생성기 = 0(기본 모양)
static func clamp_size(generator: StringName, size: float) -> float:
	if size <= 0.0 or not SIZED.has(generator):
		return 0.0
	var spec: Dictionary = SIZED[generator]
	return clampf(size, float(spec["min"]), float(spec["max"]))


func cached_count() -> int:
	return _cache.size()


## 캐시하지 않은 원본 빌더(삼각형 수 검사·병합용). 모르는 생성기 = null. size = 크기 인수(SIZED 생성기만 — 0 = 기본)
func builder(generator: StringName, variant: int = 0, size: float = 0.0) -> LowPolyMeshBuilder:
	var p: LowPolyPalette = palette
	var s: float = clamp_size(generator, size)
	if LowPolyFactory.has(generator):
		return LowPolyFactory.build(generator, p, variant, s)
	if LowPolyForest.has(generator):
		return LowPolyForest.build(generator, p, variant, s)
	if LowPolySpace.has(generator):
		return LowPolySpace.build(generator, p, variant, s)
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
		&"island_hub": return LowPolyTerrain.island_hub(p, variant) if s <= 0.0 else LowPolyTerrain.island(p, s, 40, s * 11.0 / 24.0, variant)
		&"island_chunk": return LowPolyTerrain.island_chunk(p, variant) if s <= 0.0 \
				else LowPolyTerrain.island(p, s, 12, s * 2.6 / 3.0, variant)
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
		&"acc_gear_top": return LowPolyCosmetics.acc_gear_top()
		&"acc_antenna": return LowPolyCosmetics.acc_antenna()
		&"acc_leaf_wings": return LowPolyCosmetics.acc_leaf_wings()
		&"acc_mushroom_cap": return LowPolyCosmetics.acc_mushroom_cap()
		&"acc_round_helmet": return LowPolyCosmetics.acc_round_helmet()
		&"acc_number_screen": return LowPolyCosmetics.acc_number_screen()
		&"hat_gear": return LowPolyCosmetics.hat_gear()
		&"hat_mushroom": return LowPolyCosmetics.hat_mushroom()
		&"hat_bubble": return LowPolyCosmetics.hat_bubble()
		&"outfit_bowtie": return LowPolyCosmetics.outfit_bowtie()
		&"outfit_star_vest": return LowPolyCosmetics.outfit_star_vest()
		&"acc_pinwheel": return LowPolyCosmetics.acc_pinwheel(variant)
		&"acc_lantern": return LowPolyCosmetics.acc_lantern()
		&"acc_kite": return LowPolyCosmetics.acc_kite()
		&"hat_crown": return LowPolyCosmetics.hat_crown()
		&"acc_tangly": return LowPolyCosmetics.acc_tangly()
		&"wind_bell": return LowPolyCollectibles.wind_bell(p, variant)
		&"map_tower": return LowPolyLandmarks.map_tower(p, variant)
		&"tower_map": return LowPolyLandmarks.tower_map(p, variant)
		&"mission_board": return LowPolyLandmarks.mission_board(p, variant)
		&"wind_gate": return LowPolyLandmarks.wind_gate(p, variant)
		&"wind_ribbon": return LowPolyLandmarks.wind_ribbon(p, variant, s)
		&"boko_statue": return LowPolyLandmarks.boko_statue(p, variant)
		&"bridge_span": return LowPolyLandmarks.bridge_span(p, variant, s)
		&"fountain": return LowPolyLandmarks.fountain(p, variant)
		&"stepping_stone": return LowPolyLandmarks.stepping_stone(p, variant)
		&"pond": return LowPolyLandmarks.pond(p, variant, s)
		&"flag_pole": return LowPolyLandmarks.flag_pole(p, variant)
		&"flag_cloth": return LowPolyLandmarks.flag_cloth(p, variant)
		&"plaza": return LowPolyLandmarks.plaza(p, variant, s)
		&"ground_cover": return LowPolyLandmarks.ground_cover(p, variant, s)
	return null
