class_name HubDecor
extends RefCounted
## 허브 섬 자동 꾸밈(그림 다듬기 — D-193): HubProps가 놓은 것을 보고 **길 · 접지 그림자 · 풀과 꽃 · 먼 섬 위 나무**를 더한다.
## 월드 데이터(modules/**)는 그대로 — 새 월드를 꽂아도 저절로 꾸며진다. 모두 보이기만(충돌 없음)이고 결정적(같은 월드 = 같은 배치)이다.
##   · 길: 착륙 광장 → 게시판 · 정거장 · NPC · 큰 건물. 이미 이어진 가장 가까운 자리에서 갈라져 나온다. 나무 · 연못 · 언덕을 덜 지나는 쪽으로 휜다
##   · 접지 그림자: 그림자를 끈 낮음 품질에서만(BLOB_SHADOW_GROUP — 켜고 끄기는 QualityPresets). 소품과 함께 숨도록 그 소품 노드의 자식
##   · 풀과 꽃: 무늬(tile_style)별 LowPolyDecor 목록. 길 · 광장 · 소품 자리를 비운다. PROP_GROUP(품질 밀도). 모양 하나 = MultiMesh 하나
## 부르는 곳 = WorldHubController(배치기 바로 뒤). 비용: draw call 약 10 + 접지 그림자(소품 묶음마다 1), 삼각형 약 1.5만.

const ROOT_NAME: String = "HubDecor"
const PATH_Y: float = 0.02
const PATH_HALF: float = 0.62
const PATH_STEP: float = 0.85
const PATH_BENDS: Array[float] = [0.10, -0.10, 0.24, -0.24, 0.42, -0.42]
const ISLAND_WALK: float = 0.86             # 섬 반지름의 이 비율 안에만 놓는다(둘레는 들쭉날쭉)
const SHADOW_COLOR: Color = Color(0.04, 0.09, 0.24)
const SHADOW_ALPHA: float = 0.30
const SHADOW_SEGMENTS: int = 14
const DEFAULT_ISLAND_RADIUS: float = 24.0
const FAR_TREES: Dictionary = {&"grass": [&"tree_pine", &"tree_round"], &"forest": [&"tree_pine", &"forest_mushroom_cluster"],
		&"metal": [&"rock_large"], &"space": [&"rock_large"]}

var _library: ProceduralAssetLibrary
var _style: StringName = &"grass"
var _radius: float = DEFAULT_ISLAND_RADIUS
var _blocks: Array[Vector3] = []            # 비워 둘 원(x, z, 반지름)
var _hills: Array[Vector3] = []
var _path_points: PackedVector2Array = PackedVector2Array()


## placed = HubProps.get_placed() · stops = 길이 닿을 자리 [{at: Vector3, radius: float}] · start = 광장(없으면 원점)
static func build(library: ProceduralAssetLibrary, style: StringName, placed: Array[Dictionary], stops: Array[Dictionary]) -> Node3D:
	var d := HubDecor.new()
	d._library = library
	d._style = style if LowPolyDecor.KINDS.has(style) else &"grass"
	var root := Node3D.new()
	root.name = ROOT_NAME
	var plaza := Vector3(0.0, 0.0, 3.0)
	for it: Dictionary in placed:
		plaza = d._read(it, plaza)
	root.add_child(d._make_paths(plaza, stops))
	root.add_child(d._make_scatter(plaza, stops))
	for it: Dictionary in placed:
		d._add_contact_shadow(it)
		d._add_far_trees(it)
	return root


## 놓인 것 하나를 읽어 섬 크기 · 광장 · 막힌 자리를 모은다 → 광장(x, z, 반지름)
func _read(it: Dictionary, plaza: Vector3) -> Vector3:
	var gen: StringName = it["generator"]
	var spots: Array[Transform3D] = it["spots"]
	if gen == &"island_hub":
		_radius = float(it["size"]) if float(it["size"]) > 0.0 else DEFAULT_ISLAND_RADIUS
		return plaza
	var foot: float = _footprint(it["mesh"], 0.6) if it["mesh"] != null else 0.0
	for xf: Transform3D in spots:
		var scale_xz: float = xf.basis.x.length()
		if absf(xf.origin.y) > 1.6 or gen == &"ground_cover" or gen == &"island_chunk":
			continue
		if gen == &"hill":
			_hills.append(Vector3(xf.origin.x, xf.origin.z, 4.1 * scale_xz))
		elif foot > 0.0:
			_blocks.append(Vector3(xf.origin.x, xf.origin.z, foot * scale_xz))
	if gen == &"plaza" or (gen == &"space_deck_panel" and Vector2(spots[0].origin.x, spots[0].origin.z).length() < 4.0):
		return Vector3(spots[0].origin.x, spots[0].origin.z, foot)
	return plaza


# ------------------------------------------------------------------------------------------------ 길
func _make_paths(plaza: Vector3, stops: Array[Dictionary]) -> MeshInstance3D:
	var p: LowPolyPalette = _library.palette
	var b := LowPolyMeshBuilder.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 6151
	var hub := Vector2(plaza.x, plaza.y)
	var joined: Array[Vector3] = [plaza]         # 이어진 자리(x, z, 그 자리의 반지름)
	var order: Array[Dictionary] = stops.duplicate()
	order.sort_custom(func(m: Dictionary, n: Dictionary) -> bool:
		return Vector2(m["at"].x, m["at"].z).distance_squared_to(hub) < Vector2(n["at"].x, n["at"].z).distance_squared_to(hub))
	var made: int = 0
	for stop: Dictionary in order:
		var goal := Vector2(stop["at"].x, stop["at"].z)
		var from: Vector3 = joined[0]
		for q: Vector3 in joined:
			if Vector2(q.x, q.y).distance_to(goal) - q.z < Vector2(from.x, from.y).distance_to(goal) - from.z:
				from = q
		var start := Vector2(from.x, from.y)
		var gap: float = start.distance_to(goal) - from.z - float(stop["radius"])
		if gap < 0.8:
			continue
		var line: PackedVector2Array = _best_line(start, goal)
		line = _trim(line, start, from.z * 0.9, goal, float(stop["radius"]))
		if line.size() < 3:
			continue
		_ribbon(b, p, line, PATH_Y + 0.003 * float(made % 5), rng)
		made += 1
		for q: Vector2 in line:
			_path_points.append(q)
			joined.append(Vector3(q.x, q.y, PATH_HALF * 0.5))
	var mi := MeshInstance3D.new()
	mi.name = "Paths"
	mi.mesh = b.commit(_library.material())
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## 휘는 정도를 몇 가지 재 보고 막힌 자리를 가장 덜 지나는 줄
func _best_line(a: Vector2, z: Vector2) -> PackedVector2Array:
	var best := PackedVector2Array()
	var best_cost: float = INF
	var side: Vector2 = (z - a).orthogonal()
	for bend: float in PATH_BENDS:
		var ctrl: Vector2 = (a + z) * 0.5 + side * bend
		var n: int = maxi(int(a.distance_to(z) / PATH_STEP), 3)
		var line := PackedVector2Array()
		var cost: float = absf(bend) * 2.0
		for i: int in range(n + 1):
			var t: float = float(i) / float(n)
			var q: Vector2 = a.lerp(ctrl, t).lerp(ctrl.lerp(z, t), t)
			line.append(q)
			for c: Vector3 in _blocks:
				var near: float = Vector2(c.x, c.y).distance_to(q)
				if near < c.z + PATH_HALF and Vector2(c.x, c.y).distance_to(z) > c.z + 0.5:
					cost += 1.0
			for h: Vector3 in _hills:
				if Vector2(h.x, h.y).distance_to(q) < h.z:
					cost += 0.7
		if cost < best_cost:
			best_cost = cost
			best = line
	return best


## 시작 원 안 · 도착 원 안 · 언덕 위 · 섬 밖 점을 덜어 낸다(남은 가장 긴 한 토막)
func _trim(line: PackedVector2Array, a: Vector2, ra: float, z: Vector2, rz: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in line:
		var ok: bool = q.distance_to(a) > ra and q.distance_to(z) > rz and q.length() < _radius * ISLAND_WALK
		for h: Vector3 in _hills:
			ok = ok and Vector2(h.x, h.y).distance_to(q) > h.z
		if ok:
			out.append(q)
		elif out.size() >= 3:
			break
		else:
			out.clear()
	return out


## 흙길 띠: 가장자리가 들쭉날쭉하고 끝이 둥글게 좁아진다. 가운데는 밝고 가장자리는 짙다
func _ribbon(b: LowPolyMeshBuilder, p: LowPolyPalette, line: PackedVector2Array, y: float, rng: RandomNumberGenerator) -> void:
	var n: int = line.size()
	var rows: Array[PackedVector3Array] = []
	for i: int in range(n):
		var along: Vector2 = (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side: Vector2 = along.orthogonal()
		var ends: float = minf(float(mini(i, n - 1 - i)) / 1.5, 1.0)
		var wide: float = PATH_HALF * lerpf(0.55, 1.0, ends)
		var row := PackedVector3Array()
		for u: float in [-1.0, -0.62, 0.62, 1.0]:
			var w: float = wide * u * (1.0 + rng.randf_range(-0.14, 0.14))
			var q: Vector2 = line[i] + side * w + along * rng.randf_range(-0.10, 0.10)
			row.append(Vector3(q.x, y, q.y))
		rows.append(row)
	for i: int in range(n - 1):
		for k: int in range(3):
			var tone: float = rng.randf_range(-0.035, 0.035)
			var c: Color = p.path_edge() if k != 1 else p.path()
			b.color = c.lightened(tone) if tone > 0.0 else c.darkened(-tone)
			b.add_quad_facing([rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]], Vector3.UP)


# ------------------------------------------------------------------------------------------------ 풀 · 꽃
func _make_scatter(plaza: Vector3, stops: Array[Dictionary]) -> Node3D:
	var root := Node3D.new()
	root.name = "Scatter"
	var clear: Array[Vector3] = _blocks.duplicate()
	clear.append(Vector3(plaza.x, plaza.y, plaza.z + 0.2))
	for s: Dictionary in stops:
		clear.append(Vector3(s["at"].x, s["at"].z, 1.1))
	for h: Vector3 in _hills:
		clear.append(h)
	var clumps := FastNoiseLite.new()
	clumps.seed = 311
	clumps.frequency = 0.11
	var rng := RandomNumberGenerator.new()
	rng.seed = 7307
	var area: float = pow(_radius / DEFAULT_ISLAND_RADIUS, 2.0)
	var index: int = 0
	for spec: Array in LowPolyDecor.kinds(_style):
		index += 1
		var kind: StringName = spec[0]
		var shapes: int = LowPolyDecor.shape_count(kind)
		var per_shape: Array = []
		for s: int in range(shapes):
			per_shape.append([])
		var want: int = int(float(spec[1]) * area)
		var got: int = 0
		var tries: int = 0
		while got < want and tries < want * 14:
			tries += 1
			var r: float = _radius * ISLAND_WALK * sqrt(rng.randf())
			var a: float = rng.randf() * TAU
			var q := Vector2(cos(a), sin(a)) * r
			var lush: float = clumps.get_noise_3d(q.x, float(index) * 37.0, q.y) * 0.5 + 0.5
			if rng.randf() > lerpf(1.0, smoothstep(0.42, 0.72, lush), float(spec[4])) or not _is_free(q, clear):
				continue
			var k: float = rng.randf_range(float(spec[2]), float(spec[3]))
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * k)
			(per_shape[got % shapes] as Array).append(Transform3D(basis, Vector3(q.x, 0.0, q.y)))
			got += 1
		for s: int in range(shapes):
			_add_multimesh(root, kind, s, per_shape[s])
	return root


func _is_free(q: Vector2, clear: Array[Vector3]) -> bool:
	for c: Vector3 in clear:
		if Vector2(c.x, c.y).distance_squared_to(q) < (c.z + 0.12) * (c.z + 0.12):
			return false
	for w: Vector2 in _path_points:
		if w.distance_squared_to(q) < 0.72:
			return false
	return true


func _add_multimesh(root: Node3D, kind: StringName, shape: int, items: Array) -> void:
	if items.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = LowPolyDecor.build(kind, _library.palette, shape).bake_light(0.12, 0.9).commit(_library.material())
	mm.instance_count = items.size()
	for i: int in range(items.size()):
		mm.set_instance_transform(i, items[i])
	var node := MultiMeshInstance3D.new()
	node.name = "%s_%d" % [kind, shape]
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group(QualityPresets.PROP_GROUP)
	root.add_child(node)


# ------------------------------------------------------------------------------------------------ 접지 그림자 · 먼 섬
## 메시 아래쪽(높이 low m까지)의 가장 먼 수평 거리
static func _footprint(mesh: Mesh, low: float) -> float:
	var far: float = 0.0
	for s: int in range(mesh.get_surface_count()):
		for v: Vector3 in (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			if v.y < low:
				far = maxf(far, Vector2(v.x, v.z).length())
	return far


func _add_contact_shadow(it: Dictionary) -> void:
	var gen: StringName = it["generator"]
	var cat: StringName = ProceduralAssetLibrary.category_of(gen)
	var mesh: ArrayMesh = it["mesh"]
	if mesh == null or (cat != &"prop" and cat != &"landmark") or HubProps.NO_SHADOW_GENERATORS.has(gen) or HubProps.FLOATING_GENERATORS.has(gen):
		return
	var box: AABB = mesh.get_aabb()
	if box.size.y < 0.25:
		return
	var tree: bool = gen == &"tree_round" or gen == &"tree_pine" or gen == &"forest_mushroom_giant"
	var half := Vector2(box.size.x, box.size.z) * (0.5 if not tree else 0.46)
	var mid := Vector2(box.get_center().x, box.get_center().z)
	var lean := Vector2(SceneLook.SUN_DIRECTION.x, SceneLook.SUN_DIRECTION.z).normalized() * minf(box.size.y * 0.16, 0.55)
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()
	for xf: Transform3D in (it["spots"] as Array[Transform3D]):
		var local: Transform3D = (it["to_holder"] as Transform3D) * xf
		var turned: Vector2 = Vector2(lean.x, lean.y)
		var at: int = pos.size()
		var center: Vector3 = local * Vector3(mid.x, 0.0, mid.y) + Vector3(turned.x, 0.03, turned.y)
		pos.append(center)
		col.append(Color(SHADOW_COLOR, SHADOW_ALPHA))
		for ring: Array in [[0.62, SHADOW_ALPHA * 0.8], [1.12, 0.0]]:
			for i: int in range(SHADOW_SEGMENTS):
				var a: float = TAU * float(i) / float(SHADOW_SEGMENTS)
				var out: Vector3 = local.basis * Vector3(cos(a) * half.x, 0.0, sin(a) * half.y) * float(ring[0])
				pos.append(center + Vector3(out.x, 0.0, out.z))
				col.append(Color(SHADOW_COLOR, float(ring[1])))
		for i: int in range(SHADOW_SEGMENTS):
			var j: int = (i + 1) % SHADOW_SEGMENTS
			var r0: int = at + 1
			var r1: int = r0 + SHADOW_SEGMENTS
			idx.append_array(PackedInt32Array([at, r0 + i, r0 + j, r0 + i, r1 + i, r1 + j, r0 + i, r1 + j, r0 + j]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_INDEX] = idx
	var out_mesh := ArrayMesh.new()
	out_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	out_mesh.surface_set_material(0, _library.palette.contact_material())
	var node := MeshInstance3D.new()
	node.name = "ContactShadow"
	node.mesh = out_mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group(QualityPresets.BLOB_SHADOW_GROUP)
	(it["holder"] as Node3D).add_child(node)


## 갈 수 없는 먼 섬(충돌 없는 island_chunk) 위에 나무를 심는다
func _add_far_trees(it: Dictionary) -> void:
	if it["generator"] != &"island_chunk" or bool(it["collide"]):
		return
	var kinds: Array = FAR_TREES.get(_style, FAR_TREES[&"grass"])
	var rng := RandomNumberGenerator.new()
	rng.seed = 5209
	var items: Array[Dictionary] = []
	for xf: Transform3D in (it["spots"] as Array[Transform3D]):
		var local: Transform3D = (it["to_holder"] as Transform3D) * xf
		for k: int in range(5):
			var a: float = TAU * float(k) / 5.0 + rng.randf_range(-0.4, 0.4)
			var r: float = rng.randf_range(0.5, 1.9)
			var s: float = rng.randf_range(0.55, 0.9)
			var stand := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(cos(a) * r, 0.0, sin(a) * r))
			items.append({"generator": kinds[k % kinds.size()], "variant": k % 3, "transform": local * stand})
	var trees: Node3D = PropScatter.build(_library, items, 400.0)
	trees.name = "FarTrees"
	(it["holder"] as Node3D).add_child(trees)
