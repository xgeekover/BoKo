class_name IslandDiorama
extends RefCounted
## 월드맵 섬 = 그 월드의 **작은 모형**(그림 다듬기 — D-193). 월드 이름을 모른다(R-8) — 재료는 모두 월드 데이터다:
##   · 명소 = 월드 `hub.props`에서 고른 큰 것 다섯까지(plan). 허브에 늘 있는 게시판 · 정거장 · 바닥 · 안개는 뺀다. 허브 씬의 마커 자리로 "붙어 있는 것"
##     (바람개비 날개 · 탑의 지도 · 지붕 톱니)을 제 건물에 붙인다. 이야기가 끝나면 사라지는 것(state_props에 hidden_when만 있는 것)과
##     섬 밖의 것(멀리 모인 섬 위의 탑 · 새 섬 — 그 월드의 명소가 아니다)은 고르지 않는다.
##   · 땅 · 잔 꾸밈 = `theme.tile_style`(grass · forest = 흙 섬, metal · space = 판을 두른 섬 — 모르는 무늬 = grass) · 색 = `theme.palette`.
##   · 고를 명소가 없는 월드 = 무늬별 기본 소품(STYLE_ITEMS) — 새 월드를 꽂아도 저절로 꾸며진다.
## 모양: 원점 = 섬 윗면 가운데(y = 0), 반지름 RADIUS, 앞 = +Z(카메라 쪽). 앞 왼쪽 한 칸은 보코 자리(BOKO_SPOT)라 비워 둔다.
## 메시 하나 · 재질 하나(부르는 쪽이 준다). 삼각형은 MAX_TRIANGLES에서 멈춘다(예산 world_map_island 8000). 결정적(같은 월드 = 같은 모형).

const RADIUS: float = 2.5
const MAX_TRIANGLES: int = 7600
const BOKO_SPOT := Vector3(-0.95, 1.45, 0.75)        # (x, z, 반지름) — 비워 두는 자리
const MAX_LANDMARKS: int = 5
## 명소 자리: at = 바닥, h · w = 들어갈 수 있는 높이 · 폭, yaw = 앞(−Z)을 카메라로 돌린 뒤 더 도는 각. 앞 순서 = 큰 것
const SLOTS: Array = [
	{"at": Vector3(0.55, 0.0, -0.62), "h": 2.5, "w": 2.3, "yaw": 0.10},
	{"at": Vector3(-1.32, 0.0, -0.92), "h": 2.2, "w": 1.45, "yaw": 0.42},
	{"at": Vector3(1.72, 0.0, 0.50), "h": 1.15, "w": 1.0, "yaw": -0.45},
	{"at": Vector3(0.62, 0.0, 1.32), "h": 0.72, "w": 1.05, "yaw": -0.12},
	{"at": Vector3(-1.95, 0.0, 0.30), "h": 1.0, "w": 0.75, "yaw": 0.5},
]
const SKY_SLOT: Dictionary = {"at": Vector3(1.75, 2.05, -0.75), "h": 0.85, "w": 1.0, "yaw": 0.25}      # 떠 있는 것(행성)
const POND_SLOT: Dictionary = {"at": Vector3(0.70, 0.014, 1.38), "w": 1.35}
## 둘레 작은 자리(나무 · 작은 소품) — 뒤에서 앞으로
const RIM: Array[Vector3] = [Vector3(-0.42, 0.0, -1.98), Vector3(1.55, 0.0, -1.55), Vector3(-2.02, 0.0, -0.42), Vector3(2.12, 0.0, -0.38),
		Vector3(0.42, 0.0, -2.08), Vector3(1.62, 0.0, 1.42), Vector3(-1.72, 0.0, -1.42)]
const RIM_H: Array[float] = [1.25, 1.05, 0.95, 0.85, 1.0, 0.6, 1.1]
## 섬마다 있는 것 · 모형에 맞지 않는 것(허브의 게시판 · 정거장 · 바닥 · 길이로만 뜻이 있는 것)
const SKIP: Array[StringName] = [&"mission_board", &"wind_gate", &"wind_ribbon", &"island_hub", &"island_chunk", &"hill", &"plaza",
		&"ground_cover", &"cloud", &"forest_fog_bank", &"bridge", &"bridge_span", &"stepping_stone", &"space_deck_panel", &"rock_small",
		&"rock_large", &"grass_tuft", &"flower", &"space_constellation", &"tile_block"]
const TREES: Array[StringName] = [&"tree_round", &"tree_pine"]
## 명소를 고를 수 없는 월드의 기본 소품(무늬별 — [생성기, 모양])
const STYLE_ITEMS: Dictionary = {
	&"grass": [[&"house_small", 0], [&"tree_round", 1], [&"tree_pine", 2]],
	&"forest": [[&"forest_mushroom_giant", 0], [&"forest_mushroom_giant", 2], [&"tree_pine", 1]],
	&"metal": [[&"factory_crate_stack", 2], [&"factory_lamp", 1], [&"factory_crate_stack", 1]],
	&"space": [[&"space_antenna", 0], [&"space_signal_light", 1], [&"space_planet_orb", 1]],
}
## 잔 꾸밈: 무늬 → [[LowPolyDecor 모양, 개수, 크기], …] — 허브보다 크게(멀리서 보인다)
const SCATTER: Dictionary = {
	&"grass": [[&"bush", 4, 1.0], [&"sunny", 5, 1.7], [&"bell_pink", 5, 1.7], [&"daisy", 4, 1.7], [&"tuft", 12, 1.6], [&"pebble", 4, 1.6]],
	&"forest": [[&"fern", 7, 1.3], [&"toadstool", 7, 1.9], [&"glowcap", 5, 1.9], [&"bush", 3, 1.0], [&"tuft", 9, 1.6], [&"pebble", 3, 1.6]],
	&"metal": [[&"bolt", 8, 1.7], [&"stripe", 2, 0.85], [&"hatch", 1, 0.9], [&"cone", 2, 1.3], [&"tuft", 4, 1.3], [&"pebble", 4, 1.6]],
	&"space": [[&"crystal", 8, 1.75], [&"crater", 4, 0.95], [&"stardot", 9, 1.5], [&"pebble", 5, 1.8]],
}
const PLATED: Array[StringName] = [&"metal", &"space"]
const SHADOW_DARK: float = 0.24                       # 명소 발밑 그늘(땅 색을 이만큼 어둡게 — 그림자를 끈 품질에서도 땅에 붙어 보인다)
const HANG_Y: float = 1.5                             # 허브에서 이보다 높은 자리의 소품 = 건물에 붙은 것(바람개비 날개 · 탑의 지도)
const MAX_CANDIDATES: int = 64                         # 고를 때 재 보는 소품 수 상한(허브 소품 묶음 — 지금 섬은 25 ~ 40)
const HAZE_AMOUNT: float = 0.40                       # 잠긴 섬: 하늘색으로 이만큼 흐리게

var _p: LowPolyPalette
var _lib: ProceduralAssetLibrary
var _style: StringName = &"grass"
var _st: SurfaceTool
var _count: int = 0
var _blocks: Array[Vector3] = []                      # (x, z, 반지름) — 잔 꾸밈이 비켜 갈 자리
var _rng := RandomNumberGenerator.new()


# ------------------------------------------------------------------------------------------------ 고르기(월드 데이터 → 소품 목록)
## 월드 hub.props → 모형에 놓을 소품들(큰 것부터). resolve = Core 자산 키 → 원천("procedural:<생성기>"). scene_path = 허브 씬(없으면 붙이기 생략)
static func plan(world: WorldDefinition, resolve: Callable, scene_path: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if world == null or not resolve.is_valid():
		return out
	var spots: Dictionary = marker_spots(scene_path)
	var leaving: Dictionary = {}                       # 처음부터 있다가 사라지는 노드(고장 난 것) — 이야기 도중 나타난 것은 떠나도 그 섬의 명소다(고친 별돛배)
	for s: Variant in world.state_props:
		if s is Dictionary and (s as Dictionary).has("hidden_when") and not (s as Dictionary).has("visible_when"):
			leaving[String((s as Dictionary).get("node", ""))] = true
	var shore: float = HubDecor.DEFAULT_ISLAND_RADIUS
	for g: Variant in world.hub_props:                 # 그 허브 섬의 반지름(variant "모양/크기")
		if g is Dictionary and String((g as Dictionary).get("asset", "")).ends_with(".island_hub"):
			var size: float = float(HubProps.parse_variant((g as Dictionary).get("variant", null))["size"])
			shore = size if size > 0.0 else shore
	for raw: Variant in world.hub_props:
		if not raw is Dictionary:
			continue
		var d: Dictionary = raw
		var marker: String = String(d.get("marker", ""))
		var gen: StringName = ProceduralAssetLibrary.generator_of(String(resolve.call(String(d.get("asset", "")))))
		if gen == &"" or not ProceduralAssetLibrary.MESH_GENERATORS.has(gen) or SKIP.has(gen) or leaving.has(marker) \
				or marker == world.hub_stage_board_anchor or _off_shore(spots.get(marker, []) as Array, shore):
			continue
		var v: Dictionary = HubProps.parse_variant(d.get("variant", null))
		out.append({"gen": gen, "shape": int(v["shape"]), "size": float(v["size"]), "spots": spots.get(marker, [])})
	return out


static func _off_shore(spots: Array, shore: float) -> bool:
	for xf: Transform3D in spots:
		if Vector2(xf.origin.x, xf.origin.z).length() <= shore:
			return false
	return not spots.is_empty()


## 허브 씬의 마커 이름 → 놓이는 자리들(자식 마커가 있으면 자식마다). 씬을 인스턴스하지 않고 저장된 상태만 읽는다. 못 읽으면 빈 것
static func marker_spots(scene_path: String) -> Dictionary:
	var out: Dictionary = {}
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return out
	var scene: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if scene == null:
		return out
	var state: SceneState = scene.get_state()
	var at: Dictionary = {}                            # 경로 → 허브 기준 변환
	var kids: Dictionary = {}
	for i: int in range(state.get_node_count()):
		var path: String = String(state.get_node_path(i))
		var parent: String = String(state.get_node_path(i, true))
		var xf := Transform3D.IDENTITY
		for k: int in range(state.get_node_property_count(i)):
			if state.get_node_property_name(i, k) == &"transform" and state.get_node_property_value(i, k) is Transform3D:
				xf = state.get_node_property_value(i, k)
		at[path] = (at.get(parent, Transform3D.IDENTITY) as Transform3D) * xf if i > 0 else Transform3D.IDENTITY
		if i > 0 and parent != ".":
			kids[parent] = (kids.get(parent, []) as Array) + [path]
	for path: String in at.keys():
		var list: Array = []
		for kid: String in kids.get(path, []):
			list.append(at[kid])
		out[path.get_file()] = list if not list.is_empty() else [at[path]]
	return out


# ------------------------------------------------------------------------------------------------ 짓기
## 모형 메시 하나. items = plan()의 결과. haze.a > 0 = 그 색으로 흐리게(잠긴 섬 — 모습은 비치고 색은 옅다)
static func build(p: LowPolyPalette, items: Array[Dictionary], seed_value: int, material: Material, haze: Color = Color(0, 0, 0, 0)) -> ArrayMesh:
	var d := IslandDiorama.new()
	d._p = p
	d._lib = ProceduralAssetLibrary.new(p)
	d._style = p.tile_style if SCATTER.has(p.tile_style) else &"grass"
	d._st = SurfaceTool.new()
	d._st.begin(Mesh.PRIMITIVE_TRIANGLES)
	d._rng.seed = seed_value
	d._ground()
	d._blocks.append(BOKO_SPOT)
	d._furnish(items)
	d._scatter()
	return d._finish(material, haze)


## 쉬는 섬(모듈이 없어 데이터가 없는 섬): 땅과 돌만
static func build_bare(p: LowPolyPalette, seed_value: int, material: Material) -> ArrayMesh:
	var d := IslandDiorama.new()
	d._p = p
	d._lib = ProceduralAssetLibrary.new(p)
	d._st = SurfaceTool.new()
	d._st.begin(Mesh.PRIMITIVE_TRIANGLES)
	d._rng.seed = seed_value
	d._ground()
	d._put(&"rock_large", 0, 0.0, {"at": Vector3(0.7, 0.0, -0.6), "h": 0.9, "w": 1.5, "yaw": 0.4}, [])
	d._put(&"rock_large", 1, 0.0, {"at": Vector3(-1.4, 0.0, -0.9), "h": 0.6, "w": 0.9, "yaw": 2.0}, [])
	return d._finish(material, Color(0, 0, 0, 0))


func _finish(material: Material, haze: Color) -> ArrayMesh:
	return hazed(_st.commit_to_arrays(), haze, material)


## 표면 배열 → 메시. haze.a만큼 모든 정점 색을 그 색으로 섞는다(멀리 있거나 잠긴 것)
static func hazed(arrays: Array, haze: Color, material: Material) -> ArrayMesh:
	if haze.a > 0.0:
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var tone := Color(haze, 1.0)
		for i: int in range(colors.size()):
			colors[i] = colors[i].lerp(tone, haze.a)
		arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	return mesh


func _add(mesh: Mesh, xf: Transform3D) -> void:
	_st.append_from(mesh, 0, xf)
	_count += LowPolyMeshBuilder.count_triangles(mesh)


func _room() -> int:
	return MAX_TRIANGLES - _count


# ------------------------------------------------------------------------------------------------ 땅
func _ground() -> void:
	var b := LowPolyMeshBuilder.new()
	if PLATED.has(_style):
		_plated_ground(b)
	else:
		b.append_transformed(LowPolyTerrain.island(_p, RADIUS, 18, 1.25, _rng.randi() % 97), Transform3D(Basis.from_scale(Vector3(1.0, 0.86, 1.0)), Vector3.ZERO))
	_path(b)
	b.bake_light(0.0, 0.8)
	_add(b.commit(), Transform3D.IDENTITY)


## 판을 두른 섬(metal · space): 이은 판 윗면 + 강조색 띠 + 매끈한 옆면 + 바위 뿌리
func _plated_ground(b: LowPolyMeshBuilder) -> void:
	const SIDES: int = 16
	var top_a: Color = _p.tile_top.lightened(0.03)
	var top_b: Color = _p.tile_top.darkened(0.07)
	var rings: Array[float] = [0.0, 0.9, 1.75, RADIUS * 0.96]
	for r: int in range(1, rings.size()):
		for i: int in range(SIDES):
			b.color = top_a if (i / 2 + r) % 2 == 0 else top_b
			b.add_quad_facing([_polar(i, SIDES, rings[r - 1]), _polar(i + 1, SIDES, rings[r - 1]), _polar(i + 1, SIDES, rings[r]), _polar(i, SIDES, rings[r])], Vector3.UP)
	# 옆면: [반지름, 높이, 색, 번갈아 칠할 색]
	var seam: Color = _p.tile_side
	var rows: Array = [[RADIUS * 0.96, 0.0], [RADIUS * 1.02, -0.07], [RADIUS * 1.02, -0.26], [RADIUS * 0.97, -0.32], [RADIUS * 0.95, -0.72], [RADIUS * 0.80, -0.95]]
	var tint: Array = [top_a.lightened(0.05), _p.accent, seam.darkened(0.25), seam.lightened(0.06), seam.darkened(0.12)]
	for r: int in range(rows.size() - 1):
		for i: int in range(SIDES):
			b.color = tint[r]
			if r == 1 and i % 2 == 1:
				b.color = _p.accent.lerp(Color.WHITE, 0.55) if _style == &"space" else seam.darkened(0.45)      # 불빛 띠 · 안전 줄무늬
			var hi: float = rows[r][0]
			var lo: float = rows[r + 1][0]
			var out: Vector3 = _polar(i, SIDES, 1.0) + _polar(i + 1, SIDES, 1.0) + Vector3(0.0, 0.8 if r == 0 else 0.0, 0.0)
			b.add_quad_facing([_polar(i, SIDES, hi, rows[r][1]), _polar(i + 1, SIDES, hi, rows[r][1]), _polar(i + 1, SIDES, lo, rows[r + 1][1]),
					_polar(i, SIDES, lo, rows[r + 1][1])], out)
	# 뿌리
	var from: int = b.vertex_count()
	var prev := PackedVector3Array()
	for i: int in range(SIDES):
		prev.append(_polar(i, SIDES, rows[5][0], rows[5][1]))
	for lv: Vector2 in [Vector2(0.60, -1.35), Vector2(0.36, -1.85), Vector2(0.14, -2.3)]:
		var ring := PackedVector3Array()
		for i: int in range(SIDES):
			ring.append(_polar(i, SIDES, RADIUS * lv.x * _rng.randf_range(0.84, 1.12), lv.y * _rng.randf_range(0.94, 1.06)))
		for i: int in range(SIDES):
			var j: int = (i + 1) % SIDES
			var out: Vector3 = prev[i] + prev[j]
			out.y = -0.5
			b.color = _p.rock() if i % 3 != 0 else _p.rock_dark()
			b.add_triangle_facing(prev[i], prev[j], ring[i], out)
			b.add_triangle_facing(prev[j], ring[j], ring[i], out)
		prev = ring
	for i: int in range(SIDES):
		b.color = _p.rock_dark()
		b.add_triangle_facing(prev[i], prev[(i + 1) % SIDES], Vector3(0.0, -2.75, 0.0), prev[i] + Vector3.DOWN)
	b.grade_height(from, -2.75, -0.95, SceneLook.root_shade(_p), Color.WHITE)


static func _polar(i: int, sides: int, r: float, y: float = 0.0) -> Vector3:
	var a: float = TAU * float(i % sides) / float(sides)
	return Vector3(cos(a) * r, y, sin(a) * r)


## 섬 앞에서 큰 명소까지 휘어 가는 길(가장자리 한 겹 + 안쪽 밝은 길)
func _path(b: LowPolyMeshBuilder) -> void:
	var a := Vector2(-0.10, 2.36)
	var c := Vector2(-0.55, 0.75)
	var z := Vector2(0.42, 0.18)
	var n: int = 9
	for layer: int in range(2):
		var half: float = 0.27 if layer == 0 else 0.19
		var y: float = 0.014 + 0.008 * float(layer)
		var prev_l := Vector3.ZERO
		var prev_r := Vector3.ZERO
		for i: int in range(n + 1):
			var t: float = float(i) / float(n)
			var q: Vector2 = a.lerp(c, t).lerp(c.lerp(z, t), t)
			var dir: Vector2 = (c.lerp(z, t) - a.lerp(c, t)).normalized()
			var side: Vector2 = dir.orthogonal() * half * (1.0 + 0.10 * sin(float(i) * 2.3))
			var l := Vector3(q.x + side.x, y, q.y + side.y)
			var r := Vector3(q.x - side.x, y, q.y - side.y)
			if i > 0:
				b.color = _p.path_edge() if layer == 0 else (_p.path() if i % 2 == 0 else _p.path().darkened(0.035))
				b.add_quad_facing([prev_l, prev_r, r, l], Vector3.UP)
			if layer == 0 and i % 2 == 0:
				_blocks.append(Vector3(q.x, q.y, 0.26))
			prev_l = l
			prev_r = r


# ------------------------------------------------------------------------------------------------ 명소
func _furnish(items: Array[Dictionary]) -> void:
	var pond: bool = false
	var trees: Array[Dictionary] = []
	var floats: Array[Dictionary] = []
	var grounded: Array[Dictionary] = []
	var pool: Array[Dictionary] = items if not items.is_empty() else _default_items()
	for it: Dictionary in pool.slice(0, MAX_CANDIDATES):        # 소품이 수천 개인 월드도 지도를 늦추지 않게
		var gen: StringName = it["gen"]
		if gen == &"pond":
			pond = true
		elif TREES.has(gen):
			trees.append(it)
		elif HubProps.FLOATING_GENERATORS.has(gen) or (not (it["spots"] as Array).is_empty() and ((it["spots"] as Array)[0] as Transform3D).origin.y > HANG_Y):
			floats.append(it)
		else:
			grounded.append(it)
	if grounded.is_empty():
		for it: Dictionary in _default_items():
			(trees if TREES.has(it["gen"]) else grounded).append(it)
	for it: Dictionary in grounded:
		it["box"] = _lib.build_mesh_sized(it["gen"], it["shape"], it["size"]).get_aabb()
		it["volume"] = (it["box"] as AABB).get_volume()
		it["parts"] = _parts_of(it, floats)
		for part: Dictionary in it["parts"]:
			it["box"] = (it["box"] as AABB).merge((part["to_host"] as Transform3D) * _lib.build_mesh_sized(part["gen"], part["shape"], part["size"]).get_aabb())
	grounded.sort_custom(func(a: Dictionary, z: Dictionary) -> bool: return float(a["volume"]) > float(z["volume"]))
	var chosen: Array[Dictionary] = _choose(grounded, 4 if pond else MAX_LANDMARKS)
	if pond:
		_pond()
	for i: int in range(SLOTS.size()):
		if chosen.is_empty() or (pond and i == 3):
			continue
		var best: int = 0
		if i > 0:                                         # 큰 것은 맨 먼저, 나머지는 자리 꼴에 가장 꽉 차는 것부터
			var best_fill: float = -1.0
			for k: int in range(chosen.size()):
				var fill: float = _fill(chosen[k]["box"], SLOTS[i]) * pow(float(chosen[k]["volume"]), 0.30)
				if fill > best_fill:
					best_fill = fill
					best = k
		var it: Dictionary = chosen[best]
		chosen.remove_at(best)
		grounded.erase(it)
		_put(it["gen"], it["shape"], it["size"], SLOTS[i], it["parts"], it["box"])
	for it: Dictionary in floats:
		if not it.get("used", false) and it["gen"] == &"space_planet_orb":
			_put(it["gen"], it["shape"], it["size"], SKY_SLOT, [], AABB(), false)
			break
	# 둘레: 나무가 있는 월드는 나무, 없으면 남은 소품
	var ring: Array[Dictionary] = trees if not trees.is_empty() else grounded
	for i: int in range(RIM.size()):
		if ring.is_empty() or _room() < 700:
			break
		if trees.is_empty() and i >= mini(grounded.size() + 1, 5):
			break
		var it: Dictionary = ring[i % ring.size()]
		var h: float = RIM_H[i] * (1.0 if not trees.is_empty() else 0.72)
		_put(it["gen"], (int(it["shape"]) + (i if TREES.has(it["gen"]) else 0)) % 7 if TREES.has(it["gen"]) else int(it["shape"]), it["size"],
				{"at": RIM[i], "h": h, "w": 1.0, "yaw": 0.7 * float(i % 3) - 0.6}, [])


func _default_items() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: Array in STYLE_ITEMS.get(_style, STYLE_ITEMS[&"grass"]):
		out.append({"gen": d[0], "shape": d[1], "size": 0.0, "spots": []})
	return out


## 큰 것부터 서로 다른 생성기로 하나씩, 자리가 남으면 같은 생성기의 다른 모양도(거대 버섯 셋 …)
static func _choose(sorted_items: Array[Dictionary], limit: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}
	for it: Dictionary in sorted_items:
		var tall: float = (it["box"] as AABB).size.y
		if out.size() < limit and int(seen.get(it["gen"], 0)) < (3 if tall > 1.6 else 1) and (seen.size() < 2 or not seen.has(it["gen"]) or tall > 1.6):
			out.append(it)
			seen[it["gen"]] = int(seen.get(it["gen"], 0)) + 1
	return out


## 자리의 높이 · 폭을 얼마나 채우나(0 ~ 1)
static func _fill(box: AABB, slot: Dictionary) -> float:
	var s: float = _scale_for(box, slot)
	return box.size.y * s / float(slot["h"]) * minf(1.0, maxf(box.size.x, box.size.z) * s / float(slot["w"]))


static func _scale_for(box: AABB, slot: Dictionary) -> float:
	return minf(float(slot["h"]) / maxf(box.size.y, 0.05), float(slot["w"]) / maxf(maxf(box.size.x, box.size.z * 0.8), 0.05))


## 떠 있는 소품 가운데 이 건물에 붙은 것(허브 씬 자리로 — 건물 폭 안 · 건물 높이 근처)
func _parts_of(host: Dictionary, floats: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if (host["spots"] as Array).is_empty():
		return out
	var home: Transform3D = (host["spots"] as Array)[0]
	var box: AABB = host["box"]
	var reach: float = maxf(box.size.x, box.size.z) * 0.5 + 0.8
	for f: Dictionary in floats:
		if f.get("used", false) or (f["spots"] as Array).is_empty():
			continue
		var rel: Transform3D = home.affine_inverse() * ((f["spots"] as Array)[0] as Transform3D)
		if Vector2(rel.origin.x, rel.origin.z).length() > reach or rel.origin.y < 0.3 or rel.origin.y > box.size.y + 0.8:
			continue
		f["used"] = true
		out.append({"gen": f["gen"], "shape": f["shape"], "size": f["size"], "to_host": rel})
	return out


## 소품 하나를 자리에 맞춰(크기 · 가운데) 놓는다. stands = 땅에 선 것(발밑 그늘 + 비켜 갈 자리)
func _put(gen: StringName, shape: int, size: float, slot: Dictionary, parts: Array, whole: AABB = AABB(), stands: bool = true) -> void:
	var mesh: ArrayMesh = _lib.build_mesh_sized(gen, shape, size)
	if mesh == null or LowPolyMeshBuilder.count_triangles(mesh) > _room():
		return
	var box: AABB = whole if whole.has_volume() else mesh.get_aabb()
	var s: float = _scale_for(box, slot)
	var turn := Basis(Vector3.UP, PI + float(slot["yaw"]))
	var mid := Vector3(box.get_center().x, 0.0 if stands else box.get_center().y, box.get_center().z)
	var xf := Transform3D(turn.scaled(Vector3.ONE * s), Vector3.ZERO)
	xf.origin = (slot["at"] as Vector3) - xf.basis * mid
	if stands:
		var own: AABB = mesh.get_aabb()
		var foot: float = minf(maxf(own.size.x, own.size.z) * 0.5 * s, 1.15) * (0.62 if own.size.y > own.size.x * 1.5 or TREES.has(gen) else 1.0)
		var stand: Vector3 = slot["at"]
		_shade(stand, foot)
		_blocks.append(Vector3(stand.x, stand.z, foot))
	_add(mesh, xf)
	for part: Dictionary in parts:
		var pm: ArrayMesh = _lib.build_mesh_sized(part["gen"], part["shape"], part["size"])
		if LowPolyMeshBuilder.count_triangles(pm) <= _room():
			_add(pm, xf * (part["to_host"] as Transform3D))


## 발밑 그늘: 땅 색을 어둡게 한 납작한 원 둘(안쪽이 더 짙다) — 해 반대쪽(오른쪽 앞)으로 조금
func _shade(at: Vector3, foot: float) -> void:
	var b := LowPolyMeshBuilder.new()
	var lean := Vector3(SceneLook.SUN_DIRECTION.x, 0.0, -SceneLook.SUN_DIRECTION.z).normalized() * foot * 0.22
	var ground: Color = _p.tile_top if PLATED.has(_style) else _p.grass_deep()
	for k: int in range(2):
		b.color = ground.darkened(SHADOW_DARK * (0.5 if k == 0 else 1.0))
		b.add_disc(foot * (1.34 if k == 0 else 1.08), 12, Vector3(at.x, 0.024 + 0.004 * float(k), at.z) + lean)
	_add(b.commit(), Transform3D.IDENTITY)


func _pond() -> void:
	var mesh: ArrayMesh = _lib.build_mesh_sized(&"pond", 0, 2.4)
	var box: AABB = mesh.get_aabb()
	var s: float = float(POND_SLOT["w"]) / maxf(box.size.x, box.size.z)
	_add(mesh, Transform3D(Basis.from_scale(Vector3(s, s, s)), POND_SLOT["at"]))
	_blocks.append(Vector3(0.70, 1.38, 0.72))


# ------------------------------------------------------------------------------------------------ 잔 꾸밈
func _scatter() -> void:
	for spec: Array in SCATTER[_style]:
		var kind: StringName = spec[0]
		var shapes: int = LowPolyDecor.shape_count(kind)
		var meshes: Array[ArrayMesh] = []
		for s: int in range(shapes):
			meshes.append(LowPolyDecor.build(kind, _p, s).bake_light(0.12, 0.9).commit())
		var got: int = 0
		var tries: int = 0
		while got < int(spec[1]) and tries < int(spec[1]) * 12:
			tries += 1
			var a: float = _rng.randf() * TAU
			var r: float = RADIUS * lerpf(0.30, 0.86, sqrt(_rng.randf()))
			var q := Vector2(cos(a), sin(a)) * r
			var k: float = float(spec[2]) * _rng.randf_range(0.82, 1.18)
			if not _free(q, 0.10 * k):
				continue
			var mesh: ArrayMesh = meshes[got % shapes]
			if LowPolyMeshBuilder.count_triangles(mesh) > _room():
				return
			_add(mesh, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * k), Vector3(q.x, 0.0, q.y)))
			_blocks.append(Vector3(q.x, q.y, 0.10 * k))
			got += 1


func _free(q: Vector2, room: float) -> bool:
	for c: Vector3 in _blocks:
		if Vector2(c.x, c.y).distance_to(q) < c.z + room:
			return false
	return true
