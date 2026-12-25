class_name HubProps
extends RefCounted
## 허브 소품 배치기(Queen D-074 Q-P4-3 — DATA_MODEL §8.2.2 HubSpec 선택 필드 `props: [{marker, asset, variant, collide}]`).
## 모듈 허브 씬은 스크립트·`groups=`를 가질 수 없고(D-030) Core 코드는 모듈 이름을 쓸 수 없어서(R-8) 허브 절차 아트를 **데이터로** 받아
## Core가 마커 자리에 붙인다: 절차 메시(단일 = MeshInstance3D, 여러 자리 = MultiMesh) · 충돌(`collide`) · 품질 밀도 그룹 · 늘 도는 효과(core.fx.*).
## 부르는 곳(단계 3 P4-H — WorldHubController): 허브 씬을 인스턴스한 직후, 마커를 읽기 전에 `HubProps.from_assets(...).apply_world(world, content)`.
## 그 뒤 품질 적용(QualityPresets.apply)이 PROP_GROUP 밀도·보이는 거리를 맞춘다. 허브 변화(state_props)로 마커를 숨길 때는 set_subtree_enabled
## (보이기 + 아래 CollisionShape3D.disabled를 함께 — DATA_MODEL §8.2.2 "충돌·물리 노드는 함께 켜고 끈다").
##
## 규칙(원소마다 — 원소 검사는 모듈 검증 G5·G7이 하고, 여기는 받은 대로 놓되 이상하면 경고 1줄 후 그 원소만 건너뛴다):
##   · marker: 허브 씬 안 노드 이름(Node3D — 보통 Marker3D, 씬 안에서 유일). 없으면 건너뜀.
##     **마커 아래 Marker3D 자식이 있으면 자식마다 하나씩**(여러 자리 — MultiMesh, 16 m 덩어리 — PERFORMANCE_PLAN MM-1·MM-4), 없으면 마커 자리 하나.
##     만든 노드는 마커의 자식(`HubProp<순번>_<생성기>`) — 마커를 숨기면 함께 숨는다.
##   · asset: Core 자산 키 `core.mesh.*`·`core.visual.*`(source = procedural 메시 생성기 — ProceduralAssetLibrary) 또는 `core.fx.*`(ProceduralFx —
##     늘 도는 효과로 붙임). 키 해석 = 주입한 resolve(AssetLoaderPort.resolve·AssetKeyTable). 표에 없는 키·res:// 원천·모르는 생성기는 건너뜀.
##   · variant: null | "<모양>" | "<모양>/<크기>"(모양 = 0~999 정수 — 생성기의 결정적 모양 번호, 크기 = 양수 — ProceduralAssetLibrary.SIZED의
##     길이·높이·반지름 m, SIZED 범위로 자름). 크기를 받지 않는 생성기에 크기를 주면 경고 후 무시. 꼴이 틀리면 경고 후 기본(0).
##     크기를 바꾸고 싶은 다른 소품은 마커 자식 Marker3D의 변환(scale)으로(균일 배율 권장 — 충돌 모양에 변환을 구워 넣는다).
##   · collide(기본 false): 보이는 모양을 덮는 충돌(GAME_DESIGN §4.1.2 충돌 행 · 시험 허브와 같은 규칙) — COLLISION_MODE 표:
##     나무 = 세운 원기둥(땅 ~ TREE_COLLIDE_HEIGHT 안 보이는 면의 가장 먼 수평 거리, 줄기보다 작지 않게) · 걷는 지형·구조물(섬·언덕·다리·
##     정거장·분수·연못) = 삼각형 그대로(ConcavePolygonShape3D, 양면) · 그 밖 = 꼭짓점 볼록 껍질. 층 = LAYER_WORLD(지나갈 수 없음·카메라 가림).
##     (P5-WB) Core 0.2.0 월드 소품은 GAME_DESIGN §9.8 `collide` 칸 그대로(거대 버섯 = 밑동 원기둥 — 반지름을 재는 높이 CYLINDER_PROBE_HEIGHT).
##     울타리(fence)는 + 보이지 않는 막(LAYER_BOUNDARY, 울타리 위 FENCE_BLOCK_ABOVE m — 정본 v0.4.1 "울타리는 넘을 수 없는 경계").
##     효과(core.fx.*)는 충돌 없음(collide = true면 경고 후 무시).
##   · 품질 밀도 그룹(QualityPresets.PROP_GROUP — 밀도·보이는 거리)은 **충돌 없는** 작은 흩뿌림(DENSITY_GENERATORS)만 — 충돌 있는 것을 밀도로
##     숨기면 보이지 않는 충돌이 남는다(PERFORMANCE_PLAN §5.4 아래 그룹 규칙).

const NODE_PREFIX: String = "HubProp"
const META_PROP_INDEX: StringName = &"boko_hub_prop"
const LOG_CATEGORY: StringName = &"scene"
const PROP_KINDS: Array[String] = ["mesh", "visual", "fx"]
const COLLISION_CYLINDER: StringName = &"cylinder"
const COLLISION_HULL: StringName = &"hull"
const COLLISION_TRIMESH: StringName = &"trimesh"
## 생성기 → 충돌 모양(없으면 볼록 껍질). (P5-WB — CR-WA1 · GAME_DESIGN §9.8 `collide` 칸) Core 0.2.0 키: 컨베이어(낮은 띠 — 위를 걷는다) ·
## 거북 바위(올라선다) · 덩굴 아치(속이 빈 입구) · 착륙 데크(걷는 바닥) · 훈련 고리(사이로 지나감) = 삼각형 그대로, 거대 버섯 = 밑동 원기둥
const COLLISION_MODE: Dictionary = {
	&"tree_round": COLLISION_CYLINDER, &"tree_pine": COLLISION_CYLINDER,
	&"island_hub": COLLISION_TRIMESH, &"island_chunk": COLLISION_TRIMESH, &"hill": COLLISION_TRIMESH, &"tile_block": COLLISION_TRIMESH,
	&"bridge": COLLISION_TRIMESH, &"bridge_span": COLLISION_TRIMESH, &"wind_gate": COLLISION_TRIMESH, &"fountain": COLLISION_TRIMESH,
	&"pond": COLLISION_TRIMESH, &"plaza": COLLISION_TRIMESH,
	&"factory_conveyor": COLLISION_TRIMESH,
	&"forest_mushroom_giant": COLLISION_CYLINDER, &"forest_turtle_rock": COLLISION_TRIMESH, &"forest_vine_arch": COLLISION_TRIMESH,
	&"space_deck_panel": COLLISION_TRIMESH, &"space_training_ring": COLLISION_TRIMESH,
}
## (P5-WB) 세운 원기둥 반지름을 재는 높이(그 높이 안에서 보이는 면의 가장 먼 수평 거리) — 없으면 TREE_COLLIDE_HEIGHT(나무: 점프한 보코 키까지).
## 거대 버섯 = 보코 키까지만: 갓 아랫면이 보코 키보다 높으면(기본 키 이상) 밑동만 막아 갓 밑으로 걸어 들어가고, 낮으면(작은 버섯) 갓까지 막는다
const CYLINDER_PROBE_HEIGHT: Dictionary = {&"forest_mushroom_giant": PlayerTuning.BODY_HEIGHT}
## 충돌 없을 때 품질 밀도 그룹에 넣는 작은 흩뿌림
const DENSITY_GENERATORS: Array[StringName] = [&"grass_tuft", &"flower", &"rock_small", &"rock_large", &"tree_round", &"tree_pine",
		&"stepping_stone", &"ground_cover", &"forest_mushroom_cluster"]
## 그림자를 만들지 않는 것(땅 덮개 — 시험 허브 수정 라운드 V-1과 같음 · 납작한 물 · 납작한 바닥 판 · 빛 띠)
const NO_SHADOW_GENERATORS: Array[StringName] = [&"grass_tuft", &"flower", &"pond", &"plaza", &"ground_cover", &"space_deck_panel", &"wind_ribbon"]
## (그래픽 점검 0.5.0) 충돌이 없는데 크게 도는 것 → 그 모양 번호. 도는 원판을 카메라 층(LAYER_CAMERA)에만 둔다 — 보코 · 클릭은 지나가고, 카메라 팔은 그 앞에서
## 멈춘다(미 앞에 서면 카메라가 바람개비 뒤에 있어서 날개가 보코와 미를 쓸고 지나갔다)
const CAMERA_GUARDS: Dictionary = {&"factory_windmill": 1}
const CAMERA_GUARD_THICKNESS: float = 0.5
## (D-193) 공중에 뜨거나 땅에 닿지 않아 접지 그림자를 만들지 않는 것
const FLOATING_GENERATORS: Array[StringName] = [&"cloud", &"wind_ribbon", &"tower_map", &"flag_cloth", &"space_constellation", &"forest_fog_bank",
		&"bridge_span", &"bridge", &"factory_gear", &"stepping_stone", &"hill", &"space_planet_orb"]
## (그래픽 점검 0.5.0) 갈 수 없는 먼 섬(충돌 없는 island_chunk)은 그 위에 선 명소의 섬답게 칠한다 — 전에는 서 있는 월드의 무늬를 따라 숲섬이 공장 안전띠를 두르고,
## 끝 이야기의 네 섬이 모두 같은 잿빛 바위였다. 명소의 무늬 = 생성기 이름 앞머리(factory_ · forest_ · space_) 또는 이 표. 표에 없는 것만 있으면 월드 무늬 그대로
const LANDMARK_LOOKS: Dictionary = {&"map_tower": &"grass", &"house_small": &"grass", &"boko_statue": &"grass"}
const LOOK_PREFIXES: Dictionary = {"factory_": &"metal", "forest_": &"forest", "space_": &"space"}
const FAR_LIFT: float = 4.0                    # 섬 윗면에서 이 높이(m)까지가 그 섬 위의 명소
## 먼 섬의 명소에 함께 세우는 부품 — 생성기#모양 → [모양, 자리]: 날개 없는 바람개비 탑은 등대로 보인다
const FAR_PARTS: Dictionary = {"factory_windmill#0": [1, LowPolyFactory.WINDMILL_AXIS]}
const TREE_TRUNK_RADIUS: float = 0.24
const TREE_COLLIDE_HEIGHT: float = PlayerTuning.BODY_HEIGHT + PlayerTuning.JUMP_HEIGHT
const FENCE_POST_HEIGHT: float = 0.7          # LowPolyProps.fence 기둥 높이
const FENCE_BLOCK_ABOVE: float = 2.2          # 울타리 위로 더 막는 높이(정본: 2.0 m 이상)
const FENCE_BLOCK_THICKNESS: float = 0.15
const SCATTER_CHUNK: float = PropScatter.DEFAULT_CHUNK
const SMALL_SCATTER: int = 3000          # 이보다 삼각형이 적은 흩뿌림은 구역으로 나누지 않는다(한 번에 그림) — 밀도로 솎지도 않는다(솎을 만큼 무겁지 않다)

var _resolve: Callable                 # (key: String) -> String(source)
var _library: ProceduralAssetLibrary
var _logger: BokoLog = null
var _warnings: PackedStringArray = PackedStringArray()
var _fx_ratio: float = 1.0
var _far: Array[Dictionary] = []          # 먼 섬들 [{at: Vector3, radius: float, look: StringName}] — 허브 루트 기준
var _dressed: Dictionary = {}             # 무늬 → 그 무늬로 칠하는 라이브러리(재질은 _library와 하나)
var _placed: Array[Dictionary] = []       # (D-193) 놓은 메시 소품 — HubDecor가 길 · 접지 그림자 · 풀을 놓을 때 본다


## resolve_source = (Core 자산 키) -> source("procedural:<생성기>" | "res://…" | ""). library = 월드 팔레트를 단 라이브러리(없으면 W1 기본 팔레트)
func _init(resolve_source: Callable, library: ProceduralAssetLibrary = null, logger: BokoLog = null) -> void:
	_resolve = resolve_source
	_library = library if library != null else ProceduralAssetLibrary.new()
	_logger = logger


## ResourceManager(AssetLoaderPort.resolve)로 키를 푼다
static func from_assets(assets: AssetLoaderPort, library: ProceduralAssetLibrary = null, logger: BokoLog = null) -> HubProps:
	return HubProps.new(func(key: String) -> String: return assets.resolve(key, "") if assets != null else "", library, logger)


## 자산 키 표(domain 값 객체)로 키를 푼다 — 시험·미리보기·도구
static func from_key_table(table: AssetKeyTable, library: ProceduralAssetLibrary = null, logger: BokoLog = null) -> HubProps:
	return HubProps.new(func(key: String) -> String: return table.get_source(key) if table != null else "", library, logger)


## 월드 팔레트(theme.palette)를 단 라이브러리 — 허브 소품 색이 월드를 따른다
static func library_for(world: WorldDefinition) -> ProceduralAssetLibrary:
	var pal: Variant = world.theme.get("palette", {}) if world != null else {}
	var look: LowPolyPalette = LowPolyPalette.from_theme(pal if pal is Dictionary else {})
	if world != null:
		look.tile_style = StringName(String(world.theme.get("tile_style", "grass")))      # (D-193) 땅 · 광장 무늬도 월드를 따른다
	return ProceduralAssetLibrary.new(look)


func library() -> ProceduralAssetLibrary:
	return _library


## 늘 도는 효과(core.fx.*)의 입자 비율(품질 particle_ratio — 트리에 붙은 뒤 QualityPresets.apply가 다시 맞춘다)
func set_fx_amount_ratio(ratio: float) -> void:
	_fx_ratio = clampf(ratio, 0.0, 1.0)


## 마지막 apply의 경고(원소마다 한 줄)
func get_warnings() -> PackedStringArray:
	return _warnings.duplicate()


func apply_world(world: WorldDefinition, scene_root: Node3D) -> Dictionary:
	return apply(world.hub_props if world != null else [], scene_root)


## props(world.json hub.props 원본 배열)를 scene_root(허브 씬 인스턴스) 마커에 붙인다. 다시 부르면 이 배치기가 전에 만든 노드를 먼저 지운다.
## → {placed: 붙인 원소 수, skipped: 건너뛴 원소 수, instances: 놓은 자리 수, colliders: 충돌 모양 수, triangles: 메시 삼각형 합(인스턴스 곱),
##    particles: 효과 입자 상한 합, warnings: PackedStringArray}
func apply(props: Array, scene_root: Node3D) -> Dictionary:
	_warnings = PackedStringArray()
	_placed = []
	var report: Dictionary = {"placed": 0, "skipped": 0, "instances": 0, "colliders": 0, "triangles": 0, "particles": 0}
	_far = []
	if scene_root != null:
		clear(scene_root)
		_read_far_islands(props, scene_root)
	for i: int in range(props.size()):
		var ok: bool = scene_root != null and _place(i, props[i], scene_root, report)
		if ok:
			report["placed"] = int(report["placed"]) + 1
		else:
			if scene_root == null:
				_warn(i, "no hub scene")
			report["skipped"] = int(report["skipped"]) + 1
	report["warnings"] = _warnings.duplicate()
	return report


## 명소 생성기의 무늬(없으면 &"")
static func look_of(gen: StringName) -> StringName:
	for head: String in LOOK_PREFIXES:
		if String(gen).begins_with(head):
			return LOOK_PREFIXES[head]
	return LANDMARK_LOOKS.get(gen, &"")


## 무늬로 칠하는 라이브러리(&"" · 모르는 무늬 · 이 월드의 무늬 = 월드 라이브러리 그대로)
func library_as(look: StringName) -> ProceduralAssetLibrary:
	if look == _library.palette.tile_style or not LowPolyPalette.STYLE_GROUNDS.has(look):
		return _library
	if not _dressed.has(look):
		_dressed[look] = ProceduralAssetLibrary.new(_library.palette.dressed_as(look))
	return _dressed[look]


## 먼 섬과 그 위 명소를 짝짓는다(놓기 전에 한 번 — 원소 차례와 무관)
func _read_far_islands(props: Array, scene_root: Node3D) -> void:
	var landmarks: Array[Dictionary] = []
	for raw: Variant in props:
		if not raw is Dictionary or (raw as Dictionary).get("collide", false) == true:
			continue
		var d: Dictionary = raw
		var gen: StringName = ProceduralAssetLibrary.generator_of(String(_resolve.call(String(d.get("asset", ""))))) if _resolve.is_valid() else &""
		var look: StringName = look_of(gen)
		if gen != &"island_chunk" and look == &"":
			continue
		var marker: Node3D = scene_root.find_child(String(d.get("marker", "")), true, false) as Node3D
		if marker == null:
			continue
		var place: Transform3D = _to_ancestor(marker, scene_root)
		for spot: Transform3D in _spots(marker):
			var xf: Transform3D = place * spot
			if gen == &"island_chunk":
				var size: float = ProceduralAssetLibrary.clamp_size(gen, float(parse_variant(d.get("variant", null))["size"]))
				var radius: float = size if size > 0.0 else float((ProceduralAssetLibrary.SIZED[gen] as Dictionary)["default"])
				_far.append({"at": xf.origin, "radius": radius * xf.basis.x.length(), "look": &""})
			else:
				landmarks.append({"at": xf.origin, "look": look})
	for l: Dictionary in landmarks:
		var home: Dictionary = _far_island_at(l["at"])
		if not home.is_empty() and home["look"] == &"":
			home["look"] = l["look"]


## 그 자리가 올라선 먼 섬(없으면 빈 사전)
func _far_island_at(at: Vector3) -> Dictionary:
	for f: Dictionary in _far:
		var c: Vector3 = f["at"]
		if Vector2(c.x - at.x, c.z - at.z).length() < float(f["radius"]) and absf(c.y - at.y) < FAR_LIFT:
			return f
	return {}


## (D-193) 놓은 메시 소품들 [{generator, variant, size, collide, mesh, holder, spots(허브 루트 기준 변환), to_holder(허브 루트 → holder), looks(자리마다 무늬 — 먼 섬 위가 아니면 &"")}]
func get_placed() -> Array[Dictionary]:
	return _placed


static func _to_ancestor(node: Node3D, root: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != root:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf


## 이 배치기가 만든 노드(메타 boko_hub_prop)를 모두 지운다
static func clear(scene_root: Node) -> void:
	for n: Node in scene_root.find_children(NODE_PREFIX + "*", "Node3D", true, false):
		if n.has_meta(META_PROP_INDEX) and is_instance_valid(n):
			n.get_parent().remove_child(n)
			n.free()


## 허브 변화(state_props)로 노드를 켜고 끌 때 — 보이기와 그 아래 충돌 모양을 함께(DATA_MODEL §8.2.2)
static func set_subtree_enabled(node: Node, on: bool) -> void:
	if node is Node3D:
		(node as Node3D).visible = on
	for c: Node in node.find_children("*", "CollisionShape3D", true, false):
		(c as CollisionShape3D).disabled = not on


## variant(null | "<모양>" | "<모양>/<크기>") → {ok, shape: int, size: float, error: String}
static func parse_variant(v: Variant) -> Dictionary:
	var out: Dictionary = {"ok": true, "shape": 0, "size": 0.0, "error": ""}
	if v == null:
		return out
	if typeof(v) != TYPE_STRING:
		out["ok"] = false
		out["error"] = "variant must be a string or null"
		return out
	var text: String = v
	if text.is_empty():
		return out
	var parts: PackedStringArray = text.split("/", true)
	if parts.size() > 2 or not _is_shape(parts[0]):
		out["ok"] = false
		out["error"] = "variant \"%s\" must be <shape 0-999> or <shape>/<size>" % text
		return out
	out["shape"] = int(parts[0])
	if parts.size() == 2:
		if not parts[1].is_valid_float() or float(parts[1]) <= 0.0:
			out["ok"] = false
			out["shape"] = 0
			out["error"] = "variant \"%s\" size must be a positive number" % text
			return out
		out["size"] = float(parts[1])
	return out


static func _is_shape(s: String) -> bool:
	if s.is_empty() or s.length() > 3:
		return false
	for k: int in range(s.length()):
		var c: int = s.unicode_at(k)
		if c < 48 or c > 57:
			return false
	return true


static func collision_mode(gen: StringName) -> StringName:
	return COLLISION_MODE.get(gen, COLLISION_HULL)


# ------------------------------------------------------------------------------------------------ 원소 하나
func _place(index: int, raw: Variant, scene_root: Node3D, report: Dictionary) -> bool:
	if typeof(raw) != TYPE_DICTIONARY:
		_warn(index, "prop must be an object")
		return false
	var d: Dictionary = raw
	var marker_name: String = String(d.get("marker", "")) if typeof(d.get("marker", null)) == TYPE_STRING else ""
	var key: String = String(d.get("asset", "")) if typeof(d.get("asset", null)) == TYPE_STRING else ""
	var collide: bool = d.get("collide", false) == true
	if marker_name.is_empty() or key.is_empty():
		_warn(index, "marker and asset are required strings")
		return false
	var marker: Node3D = scene_root.find_child(marker_name, true, false) as Node3D
	if marker == null:
		_warn(index, "marker \"%s\" not found in hub scene" % marker_name)
		return false
	var kind: String = AssetKeyTable.kind_of_key(key)
	if not PROP_KINDS.has(kind):
		_warn(index, "asset \"%s\" is not a core.mesh / core.visual / core.fx key" % key)
		return false
	var source: String = String(_resolve.call(key)) if _resolve.is_valid() else ""
	var gen: StringName = ProceduralAssetLibrary.generator_of(source)
	if gen == &"":
		_warn(index, "asset \"%s\" has no procedural source (\"%s\")" % [key, source])
		return false
	var is_fx: bool = kind == "fx"
	if (is_fx and not ProceduralFx.has_effect(gen)) or (not is_fx and not _library.has_mesh(gen)):
		_warn(index, "asset \"%s\" → unknown generator \"%s\"" % [key, gen])
		return false
	var pv: Dictionary = parse_variant(d.get("variant", null))
	if not bool(pv["ok"]):
		_warn(index, String(pv["error"]) + " — using 0")
	var shape: int = int(pv["shape"])
	var size: float = float(pv["size"])
	if size > 0.0 and (is_fx or not ProceduralAssetLibrary.is_sized(gen)):
		_warn(index, "asset \"%s\" takes no size — size ignored" % key)
		size = 0.0
	var spots: Array[Transform3D] = _spots(marker)
	var holder := Node3D.new()
	holder.name = "%s%d_%s" % [NODE_PREFIX, index, gen]
	holder.set_meta(META_PROP_INDEX, index)
	marker.add_child(holder)
	report["instances"] = int(report["instances"]) + spots.size()
	if is_fx:
		if collide:
			_warn(index, "effect \"%s\" has no collision — collide ignored" % key)
		for k: int in range(spots.size()):
			var fx: Node3D = ProceduralFx.build(gen, _library.palette, true, _fx_ratio)
			fx.name = "Fx%d" % k
			fx.transform = spots[k]
			holder.add_child(fx)
			report["particles"] = int(report["particles"]) + ProceduralFx.particle_total(fx)
		return true
	var place: Transform3D = _to_ancestor(holder, scene_root)
	var looks: Array[StringName] = []
	var groups: Dictionary = {}                        # 무늬 → 그 무늬로 칠할 자리들(먼 섬 위가 아니면 모두 &"" = 한 묶음)
	var dresses: bool = not collide and (gen == &"island_chunk" or look_of(gen) != &"")
	for xf: Transform3D in spots:
		var look: StringName = StringName(_far_island_at(place * xf.origin).get("look", &"")) if dresses else &""
		looks.append(look)
		if not groups.has(look):
			groups[look] = [] as Array[Transform3D]
		(groups[look] as Array[Transform3D]).append(xf)
	var mesh: ArrayMesh = library_as(looks[0]).build_mesh_sized(gen, shape, size)
	var weight: int = LowPolyMeshBuilder.count_triangles(mesh) * spots.size()
	report["triangles"] = int(report["triangles"]) + weight
	var small: bool = spots.size() > 1 and weight <= SMALL_SCATTER
	var visuals: Array[GeometryInstance3D] = []
	for look: StringName in groups:
		var lib: ProceduralAssetLibrary = library_as(look)
		var here: Array[Transform3D] = groups[look]
		if here.size() == 1:
			var mi := MeshInstance3D.new()
			mi.name = "Mesh"
			mi.mesh = lib.build_mesh_sized(gen, shape, size)
			mi.transform = here[0]
			holder.add_child(mi)
			visuals.append(mi)
			var part: Array = FAR_PARTS.get("%s#%d" % [gen, shape], []) if look != &"" else []
			if not part.is_empty():
				var extra := MeshInstance3D.new()
				extra.name = "Part"
				extra.mesh = lib.build_mesh(gen, int(part[0]))
				extra.transform = here[0] * Transform3D(Basis.IDENTITY, part[1] as Vector3)
				holder.add_child(extra)
				visuals.append(extra)
			continue
		var items: Array[Dictionary] = []
		for xf: Transform3D in here:
			items.append({"generator": gen, "variant": shape, "size": size, "transform": xf})
		var mm_root: Node3D = PropScatter.build(lib, items, PropScatter.ONE_CHUNK if small else SCATTER_CHUNK)
		mm_root.name = "MultiMesh"
		holder.add_child(mm_root)
		for c: Node in mm_root.get_children():
			visuals.append(c as GeometryInstance3D)
	for g: GeometryInstance3D in visuals:
		if NO_SHADOW_GENERATORS.has(gen):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not collide and not small and DENSITY_GENERATORS.has(gen):
			g.add_to_group(QualityPresets.PROP_GROUP)
	if collide:
		report["colliders"] = int(report["colliders"]) + _add_collision(holder, gen, mesh, spots)
	if int(CAMERA_GUARDS.get(gen, -1)) == shape:
		_add_camera_guard(holder, mesh, spots)
	var at_root: Array[Transform3D] = []
	for xf: Transform3D in spots:
		at_root.append(place * xf)
	_placed.append({"generator": gen, "variant": shape, "size": ProceduralAssetLibrary.clamp_size(gen, size), "collide": collide, "mesh": mesh, "holder": holder, "spots": at_root,
			"to_holder": place.affine_inverse(), "looks": looks})
	return true


## 놓을 자리(마커 기준 변환): 마커 아래 Marker3D 자식마다, 없으면 마커 자리 하나
static func _spots(marker: Node3D) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for c: Node in marker.get_children():
		if c is Marker3D:
			out.append((c as Marker3D).transform)
	if out.is_empty():
		out.append(Transform3D.IDENTITY)
	return out


## 충돌 몸 하나(LAYER_WORLD) + 자리마다 모양(변환을 모양에 구움 — 마커 자식 배율이 있어도 충돌 노드는 배율 없음). 울타리는 + 경계 막. → 모양 수
func _add_collision(holder: Node3D, gen: StringName, mesh: ArrayMesh, spots: Array[Transform3D]) -> int:
	var body := StaticBody3D.new()
	body.name = "Body"
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	body.collision_mask = 0
	holder.add_child(body)
	var mode: StringName = collision_mode(gen)
	var count: int = 0
	for k: int in range(spots.size()):
		var xf: Transform3D = spots[k]
		var cs := CollisionShape3D.new()
		cs.name = "Shape%d" % k
		match mode:
			COLLISION_CYLINDER:
				var cyl := CylinderShape3D.new()
				var probe: float = float(CYLINDER_PROBE_HEIGHT.get(gen, TREE_COLLIDE_HEIGHT))
				cyl.radius = maxf(PropCollision.footprint_radius(mesh, xf, 0.0, probe), TREE_TRUNK_RADIUS)
				cyl.height = TREE_COLLIDE_HEIGHT
				cs.shape = cyl
				cs.position = xf.origin + Vector3(0.0, TREE_COLLIDE_HEIGHT * 0.5, 0.0)
			COLLISION_TRIMESH:
				var tri := ConcavePolygonShape3D.new()
				tri.set_faces(triangle_faces(mesh, xf))
				tri.backface_collision = true
				cs.shape = tri
			_:
				var hull := ConvexPolygonShape3D.new()
				hull.points = PropCollision.hull_points(mesh, xf)
				cs.shape = hull
		body.add_child(cs)
		count += 1
	if gen == &"fence":
		count += _add_fence_boundary(holder, spots)
	return count


## 도는 원판(축 = 앞뒤 Z) 하나 — 마커와 함께 돌고 함께 숨는다(set_subtree_enabled)
static func _add_camera_guard(holder: Node3D, mesh: ArrayMesh, spots: Array[Transform3D]) -> void:
	var body := StaticBody3D.new()
	body.name = "CameraGuard"
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_CAMERA)
	body.collision_mask = 0
	holder.add_child(body)
	var box: AABB = mesh.get_aabb()
	for k: int in range(spots.size()):
		var disc := CylinderShape3D.new()
		disc.radius = maxf(maxf(-box.position.x, box.end.x), maxf(-box.position.y, box.end.y)) * spots[k].basis.x.length()
		disc.height = CAMERA_GUARD_THICKNESS
		var cs := CollisionShape3D.new()
		cs.name = "Disc%d" % k
		cs.shape = disc
		cs.transform = Transform3D(Basis(spots[k].basis.get_rotation_quaternion()) * Basis(Vector3.RIGHT, PI * 0.5), spots[k].origin)
		body.add_child(cs)


## 울타리 위 보이지 않는 막(LAYER_BOUNDARY — 보코만 막고 카메라는 보지 않음): 칸마다 상자(울타리 1 m 칸 폭 · 기둥 높이 + FENCE_BLOCK_ABOVE)
static func _add_fence_boundary(holder: Node3D, spots: Array[Transform3D]) -> int:
	var body := StaticBody3D.new()
	body.name = "Boundary"
	body.collision_layer = PlayerTuning.bit(PlayerTuning.LAYER_BOUNDARY)
	body.collision_mask = 0
	holder.add_child(body)
	for k: int in range(spots.size()):
		var xf: Transform3D = spots[k]
		var sc: Vector3 = xf.basis.get_scale()
		var top: float = FENCE_POST_HEIGHT * sc.y + FENCE_BLOCK_ABOVE
		var box := BoxShape3D.new()
		box.size = Vector3(1.0 * sc.x, top, FENCE_BLOCK_THICKNESS)
		var cs := CollisionShape3D.new()
		cs.name = "Block%d" % k
		cs.shape = box
		var rot := Basis(xf.basis.get_rotation_quaternion())
		cs.transform = Transform3D(rot, xf.origin + rot * Vector3(0.0, top * 0.5, 0.0))
		body.add_child(cs)
	return spots.size()


## 메시 삼각형 꼭짓점(xform 적용, 색인 있으면 색인 순서) — ConcavePolygonShape3D.set_faces
static func triangle_faces(mesh: Mesh, xform: Transform3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	if mesh == null:
		return out
	for s: int in range(mesh.get_surface_count()):
		var arrays: Array = mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var idx: Variant = arrays[Mesh.ARRAY_INDEX]
		if idx is PackedInt32Array and (idx as PackedInt32Array).size() > 0:
			for i: int in (idx as PackedInt32Array):
				out.append(xform * verts[i])
		else:
			for v: Vector3 in verts:
				out.append(xform * v)
	return out


func _warn(index: int, message: String) -> void:
	var line: String = "hub.props[%d]: %s" % [index, message]
	_warnings.append(line)
	if _logger != null:
		_logger.warn(LOG_CATEGORY, "HubProps: " + line, {"index": index})
