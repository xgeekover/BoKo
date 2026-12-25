class_name HubDecor
extends RefCounted
## 허브 섬 자동 꾸밈(그림 다듬기 — D-193): HubProps가 놓은 것을 보고 **길 · 접지 그림자 · 풀과 꽃 · 떠 있는 곁섬 · 작은 움직임**을 더한다.
## 월드 데이터(modules/**)는 그대로 — 새 월드를 꽂아도 저절로 꾸며진다. 모두 보이기만(충돌 없음)이고 결정적(같은 월드 = 같은 배치)이다.
##   · 길: 착륙 광장 → 게시판 · 정거장 · NPC · 큰 건물. 이미 이어진 가장 가까운 자리에서 갈라져 나온다. 나무 · 연못 · 언덕을 덜 지나는 쪽으로 휜다.
##     무늬(tile_style)마다 다른 길 — 풀섬 흙길 + 자갈 · 숲 흙길 + 이끼 낀 돌 · 공장 철판 통로(안전선) · 별항구 매끈한 판 + 불빛. NPC 자리에는 둥근 터
##   · 접지 그림자: 그림자를 끈 낮음 품질에서만(BLOB_SHADOW_GROUP — 켜고 끄기는 QualityPresets). 늘 있는 소품의 것은 섬에 메시 하나로 모으고
##     (ContactShadows), 허브 변화로 숨는 소품(changes)의 것만 그 소품 노드의 자식 — 함께 숨는다
##   · 풀과 꽃: 무늬별 LowPolyDecor 목록(어디나 · 길가 · 섬 둘레) + 건물 · 나무 밑동 둘레. 길 · 광장 · 소품 자리를 비운다. PROP_GROUP(품질 밀도). 모양 하나 = MultiMesh 하나
##   · 마당: 넓은 빈터(공장섬)에 짐 내리는 자리 · 화단 · 배선 줄을 하나씩 — 섬 전체가 메시 하나(부름 1)
##   · 곁섬: 걸어서 닿지 않는 둘레 바깥 낮은 곳에 나무 선 작은 섬들. 키 큰 것은 여기에만 둔다(섬 위 것은 허리 아래 — 지나가도 가리지 않는다)
##   · 켜진 등 밑 빛 웅덩이 · 분수 물줄기 · 구름 · 깃발 · 풀의 움직임(HubLife)
## 부르는 곳 = WorldHubController(배치기 바로 뒤).

const ROOT_NAME: String = "HubDecor"
const LIFE_NAME: String = "Life"
const PATH_Y: float = 0.018                 # 첫 길 높이 — 뒤에 난 길일수록 PATH_DROP씩 낮아 먼저 난 길 밑으로 들어간다(가장자리 줄이 겹치지 않게). 광장 줄눈(0.02) 아래
const PATH_DROP: float = 0.0013
const PAD_Y: float = 0.0192
const PATH_HALF: float = 0.66
const PATH_STEP: float = 0.62
const PATH_BENDS: Array[float] = [0.08, -0.08, 0.20, -0.20, 0.34, -0.34, 0.52, -0.52, 0.75, -0.75]
const PAD_RADIUS: float = 1.05
const ISLAND_WALK: float = 0.86             # 섬 반지름의 이 비율 안에만 놓는다(둘레는 들쭉날쭉)
const RIM_BAND: Vector2 = Vector2(0.80, 0.885)
const SHADOW_COLOR: Color = Color(0.04, 0.09, 0.24)
const SHADOW_ALPHA: float = 0.30
const SHADOW_SEGMENTS: int = 14
const DEFAULT_ISLAND_RADIUS: float = 24.0
const MAX_PER_KIND: int = 480               # 한 모양의 상한(큰 섬에서도 입장이 느려지지 않게)
const FAR_TREES: Dictionary = {&"grass": [&"tree_pine", &"tree_round"], &"forest": [&"tree_pine", &"forest_mushroom_giant", &"tree_round"],
		&"metal": [&"rock_large", &"factory_lamp"], &"space": [&"rock_large", &"space_signal_light"]}
## 섬 위에서 이 높이(m)보다 높으면 공중 — 언덕 꼭대기보다 넉넉히 위
const AIR_HEIGHT: float = 3.0
## 켜진 등(모양 1)이 땅에 떨구는 빛 — 생성기 → 반지름(m)
const LIGHT_POOLS: Dictionary = {&"factory_lamp": 1.7, &"forest_firefly_lantern": 1.5, &"space_signal_light": 1.4}
## 밑동에 풀 · 꽃을 두르는 것 → 포기 수
const SKIRTS: Dictionary = {&"house_small": 26, &"map_tower": 14, &"boko_statue": 9, &"mission_board": 6, &"tree_round": 2, &"tree_pine": 2, &"rock_large": 3, &"forest_log": 5,
		&"forest_mushroom_giant": 4, &"forest_signpost": 4, &"forest_turtle_rock": 9, &"factory_hall": 10, &"factory_bubble_vent": 4, &"space_antenna": 4, &"space_telescope": 3}
const SKIRT_KINDS: Dictionary = {&"grass": [&"tuft", &"daisy", &"tuft", &"bell_pink", &"tuft"], &"forest": [&"fern", &"toadstool", &"hosta", &"fern", &"glowcap"],
		&"metal": [&"bolt", &"gearlet"], &"space": [&"crystal", &"glowbud", &"pebble"]}
const PASSABLE: Array[StringName] = [&"forest_vine_arch", &"space_training_ring", &"wind_gate"]
const YARD_ROOM: float = 0.35               # 마당 둘레에 더 비어 있어야 하는 폭(m)
const YARD_MAX: int = 9
const CLOUD_DRIFT: float = 0.045            # 가까운 구름이 오가는 각(라디안)
const CAMERA_REACH: float = CameraTuning.ZOOM_MAX        # 디딜 수 있는 땅 끝에서 카메라가 나갈 수 있는 거리 — 그 안에는 구름을 두지 않는다
const CAMERA_BAND: Vector2 = Vector2(-3.0, 12.0)         # 카메라가 오가는 높이(m) — 이보다 낮거나(발아래 구름) 높은 구름은 그대로
const CLOUD_MIN_SCALE: float = 2.6          # 이보다 작은 먼 구름은 키운다(점처럼 보이지 않게)

var _library: ProceduralAssetLibrary
var _style: StringName = &"grass"
var _radius: float = DEFAULT_ISLAND_RADIUS
var _blocks: Array[Vector3] = []            # 비워 둘 원(x, z, 반지름)
var _hills: Array[Vector3] = []
var _passable: Array[Vector3] = []          # _blocks 가운데 길이 지나가도 되는 것(아치 · 고리)
var _floors: Array[Vector4] = []            # 땅보다 높은 바닥 판(x, z, 반지름, 윗면 y) — 광장 · 데크
var _grounds: Array[Vector3] = []           # 디딜 수 있는 땅(x, z, 반지름) — 본섬 · 전망섬
var _off_shore: Array[Vector2] = []         # 섬 밖에 놓인 것(다리 · 전망섬 · 먼 섬) — 곁섬이 피한다
var _path_points: PackedVector2Array = PackedVector2Array()
var _path_sides: PackedVector2Array = PackedVector2Array()      # 길 점마다 옆 방향
var _pads: Array[Vector2] = []
var _yards: Array[Vector3] = []             # 마당(x, z, 반지름) — 흩뿌림이 비켜 간다
var _life: HubLife = null
var _shade: Array = [PackedVector3Array(), PackedColorArray(), PackedInt32Array()]      # 늘 있는 소품의 접지 그림자(정점 · 색 · 번호 — 섬 좌표)


## placed = HubProps.get_placed() · stops = 길이 닿을 자리 [{at: Vector3, radius: float}] · start = 광장(없으면 원점)
static func build(library: ProceduralAssetLibrary, style: StringName, placed: Array[Dictionary], stops: Array[Dictionary]) -> Node3D:
	var d := HubDecor.new()
	d._library = library
	d._style = style if LowPolyDecor.KINDS.has(style) else &"grass"
	var root := Node3D.new()
	root.name = ROOT_NAME
	d._life = HubLife.new()
	d._life.name = LIFE_NAME
	root.add_child(d._life)
	var plaza := Vector3(0.0, 0.0, 3.0)
	for it: Dictionary in placed:
		plaza = d._read(it, plaza)
	root.add_child(d._make_paths(plaza, stops))
	d._make_yards(root, plaza, stops)
	root.add_child(d._make_scatter(plaza, stops, placed))
	root.add_child(d._make_islets())
	for it: Dictionary in placed:
		d._add_contact_shadow(it)
		d._add_light_pool(it)
		d._add_far_trees(it)
		d._add_motion(it)
	d._commit_disc(root, "ContactShadows", d._shade, true)
	return root


## 놓인 것 하나를 읽어 섬 크기 · 광장 · 막힌 자리를 모은다 → 광장(x, z, 반지름)
func _read(it: Dictionary, plaza: Vector3) -> Vector3:
	var gen: StringName = it["generator"]
	var spots: Array[Transform3D] = it["spots"]
	if gen == &"island_hub":
		_radius = float(it["size"]) if float(it["size"]) > 0.0 else DEFAULT_ISLAND_RADIUS
		_grounds.append(Vector3(spots[0].origin.x, spots[0].origin.z, _radius))
		return plaza
	var foot: float = _footprint(it["mesh"], 0.6) if it["mesh"] != null else 0.0
	for xf: Transform3D in spots:
		var scale_xz: float = xf.basis.x.length()
		if gen == &"island_chunk" and bool(it["collide"]):
			_grounds.append(Vector3(xf.origin.x, xf.origin.z, foot * scale_xz))
		var flat := Vector2(xf.origin.x, xf.origin.z)
		if flat.length() > _radius * 0.95 and gen != &"cloud":
			_off_shore.append(flat)
		# 안개는 걷히면 지나는 자리 — 길 · 풀이 그 밑에도 있다
		if absf(xf.origin.y) > 1.6 or gen == &"ground_cover" or gen == &"island_chunk" or gen == &"forest_fog_bank":
			continue
		if gen == &"plaza" or gen == &"space_deck_panel":
			_floors.append(Vector4(flat.x, flat.y, foot * scale_xz, xf.origin.y + (it["mesh"] as Mesh).get_aabb().end.y))
		if gen == &"hill":
			_hills.append(Vector3(flat.x, flat.y, 4.1 * scale_xz))
		elif foot > 0.0:
			_blocks.append(Vector3(flat.x, flat.y, foot * scale_xz))
			if PASSABLE.has(gen):
				_passable.append(_blocks[_blocks.size() - 1])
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
		var reach: float = float(stop["radius"])
		var line: PackedVector2Array = _route(joined, goal, reach)
		if line.size() >= 3:
			_ribbon(b, p, line, PATH_Y - PATH_DROP * float(mini(made, 9)), rng)
			made += 1
			for i: int in range(line.size()):
				_path_points.append(line[i])
				_path_sides.append((line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized().orthogonal())
				joined.append(Vector3(line[i].x, line[i].y, 0.0))
		if reach <= 0.35 and goal.length() < _radius * ISLAND_WALK and _is_open_ground(goal, PAD_RADIUS):
			_pad(b, p, goal, rng)
			_pads.append(goal)
	var mi := MeshInstance3D.new()
	mi.name = "Paths"
	mi.mesh = b.commit(_library.material())
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## 이어진 자리 가운데 가까운 몇 곳에서 휘는 정도를 바꿔 재 보고 막힌 자리를 가장 덜 지나는 줄(이미 닿아 있으면 빈 줄)
func _route(joined: Array[Vector3], goal: Vector2, reach: float) -> PackedVector2Array:
	var near: Array[Vector3] = joined.duplicate()
	near.sort_custom(func(m: Vector3, n: Vector3) -> bool:
		return Vector2(m.x, m.y).distance_to(goal) - m.z < Vector2(n.x, n.y).distance_to(goal) - n.z)
	if Vector2(near[0].x, near[0].y).distance_to(goal) - near[0].z - reach < 0.9:
		return PackedVector2Array()
	var best := PackedVector2Array()
	var best_cost: float = INF
	for k: int in range(0, mini(near.size(), 13), 4):
		var from: Vector3 = near[k]
		var start := Vector2(from.x, from.y)
		for bend: float in PATH_BENDS:
			var line: PackedVector2Array = _curve(start, goal, bend)
			line = _trim(line, start, maxf(from.z - 0.75, 0.0), goal, maxf(reach - 0.35, 0.0))
			if line.size() < 3:
				continue
			var cost: float = float(line.size()) * 0.10 + float(k) * 0.12 + absf(bend) * 2.0 + _crossing(line, goal) * 3.0 + line[line.size() - 1].distance_to(goal) * 0.8
			if cost < best_cost:
				best_cost = cost
				best = line
	return best


func _curve(a: Vector2, z: Vector2, bend: float) -> PackedVector2Array:
	var ctrl: Vector2 = (a + z) * 0.5 + (z - a).orthogonal() * bend
	var n: int = maxi(int(a.distance_to(z) / PATH_STEP), 3)
	var line := PackedVector2Array()
	for i: int in range(n + 1):
		var t: float = float(i) / float(n)
		line.append(a.lerp(ctrl, t).lerp(ctrl.lerp(z, t), t))
	return line


## 줄이 막힌 원에 파고든 깊이의 합(닿을 자리가 선 물건은 세지 않는다)
func _crossing(line: PackedVector2Array, goal: Vector2) -> float:
	var sum: float = 0.0
	for c: Vector3 in _blocks:
		var center := Vector2(c.x, c.y)
		if center.distance_to(goal) < c.z + 0.6 or _is_floor(center, c.z) or _passable.has(c):
			continue
		for q: Vector2 in line:
			sum += maxf(c.z + PATH_HALF * 0.9 - center.distance_to(q), 0.0)
	return sum


func _is_floor(at: Vector2, r: float) -> bool:
	for f: Vector4 in _floors:
		if Vector2(f.x, f.y).distance_to(at) < 0.1 and absf(f.z - r) < 0.05:
			return true
	return false


## 시작 원 안 · 도착 원 안 · 언덕 위 · 섬 밖 점을 덜어 낸다(남은 가장 긴 한 토막)
func _trim(line: PackedVector2Array, a: Vector2, ra: float, z: Vector2, rz: float) -> PackedVector2Array:
	var best := PackedVector2Array()
	var run := PackedVector2Array()
	for q: Vector2 in line:
		var ok: bool = q.distance_to(a) >= ra and q.distance_to(z) >= rz - 0.02 and q.length() < _radius * ISLAND_WALK
		for h: Vector3 in _hills:
			ok = ok and Vector2(h.x, h.y).distance_to(q) > h.z - 0.25
		if ok:
			run.append(q)
		else:
			run = PackedVector2Array()
		if run.size() > best.size():
			best = run
	return best


## 길 띠: 무늬마다 다른 단면 · 색. 양 끝은 둥글게 마무리한다
func _ribbon(b: LowPolyMeshBuilder, p: LowPolyPalette, line: PackedVector2Array, y: float, rng: RandomNumberGenerator) -> void:
	var n: int = line.size()
	var neat: bool = _style == &"metal" or _style == &"space"
	# [가로 자리(−1~1), …] 칸 사이마다 색 하나
	var cuts: Array[float] = [-1.0, -0.62, 0.62, 1.0]
	if neat:
		cuts = [-1.0, -0.90, -0.76, 0.76, 0.90, 1.0]
	var rows: Array[PackedVector3Array] = []
	for i: int in range(n):
		var along: Vector2 = (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side: Vector2 = along.orthogonal()
		var row := PackedVector3Array()
		for u: float in cuts:
			var w: float = PATH_HALF * u * (1.0 + (0.0 if neat else rng.randf_range(-0.12, 0.12)))
			var q: Vector2 = line[i] + side * w + (Vector2.ZERO if neat else along * rng.randf_range(-0.08, 0.08))
			row.append(Vector3(q.x, y, q.y))
		rows.append(row)
	for i: int in range(n - 1):
		for k: int in range(cuts.size() - 1):
			b.color = _path_color(p, k, i, rng)
			b.add_quad_facing([rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]], Vector3.UP)
	for e: int in [0, n - 1]:
		var dir: Vector2 = (line[0] - line[1]).normalized() if e == 0 else (line[n - 1] - line[n - 2]).normalized()
		var left: Vector3 = rows[e][0]
		var right: Vector3 = rows[e][cuts.size() - 1]
		var mid: Vector3 = (left + right) * 0.5
		var prev: Vector3 = left
		for s: int in range(1, 6):
			var a: float = PI * float(s) / 5.0
			var tip: Vector3 = right if s == 5 else mid + (left - mid) * cos(a) + Vector3(dir.x, 0.0, dir.y) * sin(a) * PATH_HALF * 0.9
			b.color = _path_color(p, 0 if s % 2 == 0 else 1, 0, rng) if not neat else _path_color(p, 2, 0, rng)
			b.add_triangle_facing(mid, prev, tip, Vector3.UP)
			prev = tip


func _path_color(p: LowPolyPalette, band: int, step: int, rng: RandomNumberGenerator) -> Color:
	var c: Color
	match _style:
		&"metal":
			c = [p.tile_side.lightened(0.06), p.accent.lerp(LowPolyFactory.BRASS, 0.45), p.tile_side.lightened(0.20 if (step / 2) % 2 == 0 else 0.26), p.accent.lerp(LowPolyFactory.BRASS, 0.45), p.tile_side.lightened(0.06)][band]
			return LowPolyKit.tone(c, rng, 0.012)
		&"space":
			var slab: Color = p.sky_bottom.lerp(p.tile_side, 0.42).lightened(0.12)
			c = [slab.darkened(0.12), p.accent.lerp(p.tile_top, 0.35), slab.lightened(0.05 if (step / 2) % 2 == 0 else 0.0), p.accent.lerp(p.tile_top, 0.35), slab.darkened(0.12)][band]
			return LowPolyKit.tone(c, rng, 0.012)
		&"forest":
			c = p.path().lerp(p.tile_side, 0.10) if band == 1 else p.path_edge().lerp(p.foliage_pine(), 0.22)
		_:
			c = p.path() if band == 1 else p.path_edge()
	return LowPolyKit.tone(c, rng, 0.035)


## NPC · 게시판 자리의 둥근 터(길 끝) — 가장자리 돌 · 안전띠 · 불빛 고리
func _pad(b: LowPolyMeshBuilder, p: LowPolyPalette, at: Vector2, rng: RandomNumberGenerator) -> void:
	var y: float = PAD_Y
	b.transform = Transform3D(Basis.IDENTITY, Vector3(at.x, 0.0, at.y))
	var inner: Array[Color] = [p.path().lightened(0.06)]
	var edge: Array[Color] = [p.rock().lightened(0.30), p.rock().lightened(0.18), p.path().lightened(0.10)]
	var gap: float = 0.06
	match _style:
		&"metal":
			inner = [p.tile_side.lightened(0.24)]
			edge = [p.accent, p.tile_side.darkened(0.28)]
			gap = 0.0
		&"space":
			inner = [p.tile_top.lightened(0.04)]
			edge = [p.accent.lerp(p.tile_top, 0.30), p.sky_bottom.lerp(p.tile_side, 0.4)]
			gap = 0.0
		&"forest":
			edge = [p.rock().lightened(0.22), p.foliage().lerp(p.rock(), 0.4), p.rock().lightened(0.10)]
	b.color = p.path_edge().darkened(0.10) if gap > 0.0 else edge[1]
	b.add_disc(PAD_RADIUS, 16, Vector3(0.0, y, 0.0))
	LowPolyKit.ring_tiles(b, 0.0, PAD_RADIUS * 0.74, y + 0.004, 10, 0.0, 0.0, inner, rng, 0.02)
	LowPolyKit.ring_tiles(b, PAD_RADIUS * 0.80, PAD_RADIUS * 0.985, y + 0.005, 16 if gap <= 0.0 else 14, rng.randf(), gap, edge, rng, 0.03)
	b.transform = Transform3D.IDENTITY


## 그 자리가 광장 · 데크 · 언덕 위가 아닌 맨땅인가
func _is_open_ground(at: Vector2, r: float) -> bool:
	for f: Vector4 in _floors:
		if Vector2(f.x, f.y).distance_to(at) < f.z + r * 0.4:
			return false
	for h: Vector3 in _hills:
		if Vector2(h.x, h.y).distance_to(at) < h.z + r * 0.4:
			return false
	return true


## 그 자리의 바닥 판 높이(맨땅 0)
func _floor_y(at: Vector2) -> float:
	var y: float = 0.0
	for f: Vector4 in _floors:
		if Vector2(f.x, f.y).distance_to(at) < f.z:
			y = maxf(y, f.w)
	return y


# ------------------------------------------------------------------------------------------------ 마당
## 가장 넓은 빈터부터 마당을 하나씩(LowPolyDecor.YARDS 차례대로) — 길 · 소품 · 언덕 · 광장 · 다른 마당과 겹치지 않는 자리. 앞을 광장 쪽으로(직각으로만) 돌린다.
## 마당이 없는 무늬 = 아무 일 없음
func _make_yards(root: Node3D, plaza: Vector3, stops: Array[Dictionary]) -> void:
	var kinds: Array = LowPolyDecor.YARDS.get(_style, [])
	if kinds.is_empty():
		return
	var taken: Array[Vector3] = _blocks.duplicate()
	taken.append(plaza)
	taken.append_array(_hills)
	for s: Dictionary in stops:
		taken.append(Vector3(s["at"].x, s["at"].z, 1.1))
	for q: Vector2 in _path_points:
		taken.append(Vector3(q.x, q.y, PATH_HALF))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4409
	var b := LowPolyMeshBuilder.new()
	var need: float = LowPolyDecor.YARD_RADIUS + YARD_ROOM
	var reach: int = int(_radius / 1.2)
	while _yards.size() < YARD_MAX:
		var best := Vector2.ZERO
		var most: float = 0.0
		for gx: int in range(-reach, reach + 1):
			for gz: int in range(-reach, reach + 1):
				var q := Vector2(float(gx), float(gz)) * 1.2                     # 철판 격자(2.4 m)의 반 칸마다
				var room: float = _radius * ISLAND_WALK - q.length()
				for c: Vector3 in taken:
					room = minf(room, Vector2(c.x, c.y).distance_to(q) - c.z)
					if room <= most:
						break
				if room > most:
					most = room
					best = q
		if most < need:
			break
		var to: Vector2 = Vector2(plaza.x, plaza.y) - best
		var turn: float = 0.0
		if absf(to.x) > absf(to.y):
			turn = -PI * 0.5 if to.x > 0.0 else PI * 0.5
		elif to.y > 0.0:
			turn = PI
		var piece := LowPolyMeshBuilder.new()
		LowPolyDecor.yard(piece, kinds[_yards.size() % kinds.size()], _library.palette, rng)
		b.append_transformed(piece, Transform3D(Basis(Vector3.UP, turn), Vector3(best.x, 0.0, best.y)))
		_yards.append(Vector3(best.x, best.y, LowPolyDecor.YARD_RADIUS))
		taken.append(_yards[_yards.size() - 1])
	if b.is_empty():
		return
	var node := MeshInstance3D.new()
	node.name = "Yards"
	node.mesh = b.bake_light(0.0, 0.8).commit(_library.material())
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)


# ------------------------------------------------------------------------------------------------ 풀 · 꽃
func _make_scatter(plaza: Vector3, stops: Array[Dictionary], placed: Array[Dictionary]) -> Node3D:
	var root := Node3D.new()
	root.name = "Scatter"
	var clear: Array[Vector3] = _blocks.duplicate()
	clear.append(Vector3(plaza.x, plaza.y, plaza.z + 0.2))
	for s: Dictionary in stops:
		clear.append(Vector3(s["at"].x, s["at"].z, 1.1))
	for h: Vector3 in _hills:
		clear.append(h)
	clear.append_array(_yards)
	var clumps := FastNoiseLite.new()
	clumps.seed = 311
	clumps.frequency = 0.11
	var rng := RandomNumberGenerator.new()
	rng.seed = 7307
	var bins: Dictionary = {}                      # "모양 이름#모양 번호" → Array[Transform3D]
	_plant_skirts(bins, placed, rng)
	_plant_hills(bins, placed, rng)
	var index: int = 0
	for spec: Array in LowPolyDecor.kinds(_style):
		index += 1
		_scatter_kind(bins, spec, index, clear, clumps, rng)
	for key: String in bins:
		_add_multimesh(root, StringName(key.get_slice("#", 0)), int(key.get_slice("#", 1)), bins[key], rng)
	return root


func _scatter_kind(bins: Dictionary, spec: Array, index: int, clear: Array[Vector3], clumps: FastNoiseLite, rng: RandomNumberGenerator) -> void:
	var kind: StringName = spec[0]
	var zone: StringName = spec[5]
	var want: int = mini(int(float(spec[1]) * pow(_radius / DEFAULT_ISLAND_RADIUS, 2.0)), MAX_PER_KIND)
	if zone == &"edge":
		_line_edges(bins, kind)
		return
	var got: int = 0
	var tries: int = 0
	while got < want and tries < want * 14:
		tries += 1
		var q := Vector2.ZERO
		if zone == &"path" or zone == &"road":
			if _path_points.is_empty():
				return
			var at: int = rng.randi_range(0, _path_points.size() - 1)
			var off: float = rng.randf_range(-0.40, 0.40) if zone == &"road" else rng.randf_range(0.95, 1.75) * (1.0 if rng.randf() < 0.5 else -1.0)
			q = _path_points[at] + _path_sides[at] * off
		else:
			var a: float = rng.randf() * TAU
			q = Vector2(cos(a), sin(a)) * _radius * (ISLAND_WALK * sqrt(rng.randf()) if zone == &"any" else rng.randf_range(RIM_BAND.x, RIM_BAND.y))
		var lush: float = clumps.get_noise_3d(q.x, float(index) * 37.0, q.y) * 0.5 + 0.5
		if rng.randf() > lerpf(1.0, smoothstep(0.42, 0.72, lush), float(spec[4])):
			continue
		var room: float = 0.12 if zone != &"road" else -0.10
		if (zone == &"road" and not _road_free(q, bins, kind)) or (zone != &"road" and not _off_path(q)) or not _is_free(q, clear, room):
			continue
		var turn: float = rng.randf() * TAU
		if kind == &"pipe":                                             # 배관은 둘레를 따라 눕는다
			turn = -q.angle() + PI * 0.5
		var basis := Basis(Vector3.UP, turn).scaled(Vector3.ONE * rng.randf_range(float(spec[2]), float(spec[3])))
		_put(bins, kind, got, Transform3D(basis, Vector3(q.x, 0.0 if zone != &"road" else PATH_Y - 0.008, q.y)))
		got += 1


## 길 양 가장자리에 같은 간격으로(별항구 불빛)
func _line_edges(bins: Dictionary, kind: StringName) -> void:
	for i: int in range(1, _path_points.size(), 3):
		for s: float in [-1.0, 1.0]:
			var q: Vector2 = _path_points[i] + _path_sides[i] * s * (PATH_HALF + 0.16)
			if _is_open_ground(q, 0.3) and _off_path(q, 0.55):
				_put(bins, kind, i, Transform3D(Basis.IDENTITY, Vector3(q.x, 0.0, q.y)))


## 건물 · 나무 · 바위 밑동을 두른 풀과 꽃(맨땅에 툭 놓인 느낌을 지운다)
func _plant_skirts(bins: Dictionary, placed: Array[Dictionary], rng: RandomNumberGenerator) -> void:
	var kinds: Array = SKIRT_KINDS[_style]
	for it: Dictionary in placed:
		var gen: StringName = it["generator"]
		if not SKIRTS.has(gen) or it["mesh"] == null or not bool(it["collide"]) or bool(it.get("later", false)):
			continue
		var box: AABB = _foot_box(it["mesh"], 0.35)
		var half := Vector2(box.size.x, box.size.z) * 0.5
		var mid := Vector2(box.get_center().x, box.get_center().z)
		for xf: Transform3D in (it["spots"] as Array[Transform3D]):
			if xf.origin.y > 1.6 or xf.origin.y < -0.5:
				continue
			var n: int = int(SKIRTS[gen])
			for k: int in range(n):
				var a: float = TAU * (float(k) + rng.randf_range(-0.35, 0.35)) / float(n)
				var dir := Vector2(cos(a), sin(a))
				var edge: float = 1.0 / maxf(absf(dir.x) / maxf(half.x, 0.05), absf(dir.y) / maxf(half.y, 0.05))
				if gen != &"house_small" and gen != &"factory_hall" and gen != &"forest_log":
					edge = minf(edge, maxf(half.x, half.y))                          # 둥근 밑동
				var local: Vector2 = mid + dir * (edge + rng.randf_range(0.14, 0.34))
				if (gen == &"house_small" or gen == &"factory_hall") and local.y < 0.0 and absf(local.x) < half.x * 0.55:
					continue                                                        # 문 앞은 비운다
				var w: Vector3 = xf * Vector3(local.x, 0.0, local.y)
				var q := Vector2(w.x, w.z)
				if not _off_path(q, 0.7) or q.length() > _radius * 0.885 or _floor_y(q) > 0.0:
					continue
				var kind: StringName = kinds[(k + int(absf(w.x) * 3.0)) % kinds.size()]
				_put(bins, kind, k, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.2)), Vector3(w.x, xf.origin.y, w.z)))


## 언덕 윗면에도 풀과 꽃을 조금(탑이 선 자리는 비운다)
func _plant_hills(bins: Dictionary, placed: Array[Dictionary], rng: RandomNumberGenerator) -> void:
	var tops: Array[Vector3] = []
	for it: Dictionary in placed:
		if it["generator"] != &"hill" and it["mesh"] != null and it["generator"] != &"cloud":
			for xf: Transform3D in (it["spots"] as Array[Transform3D]):
				if xf.origin.y > 0.5 and xf.origin.y < 3.0:
					tops.append(Vector3(xf.origin.x, xf.origin.z, 1.5))
	var kinds: Array = SKIRT_KINDS[_style]
	for it: Dictionary in placed:
		if it["generator"] != &"hill":
			continue
		for xf: Transform3D in (it["spots"] as Array[Transform3D]):
			if xf.origin.y > 0.5:
				tops.append(Vector3(xf.origin.x, xf.origin.z, 2.4))              # 위에 얹힌 언덕
			for k: int in range(16 if _style != &"metal" else 6):
				var a: float = rng.randf() * TAU
				var w: Vector3 = xf * (Vector3(cos(a), 0.0, sin(a)) * 2.35 * sqrt(rng.randf()) + Vector3(0.0, 1.0, 0.0))
				if xf.origin.y > 0.5 or _is_free(Vector2(w.x, w.z), tops, 0.1):
					_put(bins, kinds[k % kinds.size()], k, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.85, 1.3)), w))


func _put(bins: Dictionary, kind: StringName, index: int, xf: Transform3D) -> void:
	var key: String = "%s#%d" % [kind, index % LowPolyDecor.shape_count(kind)]
	if not bins.has(key):
		bins[key] = []
	(bins[key] as Array).append(xf)


func _is_free(q: Vector2, clear: Array[Vector3], room: float) -> bool:
	for c: Vector3 in clear:
		if Vector2(c.x, c.y).distance_squared_to(q) < (c.z + room) * (c.z + room):
			return false
	return true


func _off_path(q: Vector2, room: float = 0.86) -> bool:
	for w: Vector2 in _path_points:
		if w.distance_squared_to(q) < room * room:
			return false
	for d: Vector2 in _pads:
		if d.distance_squared_to(q) < 1.3:
			return false
	return true


## 길 위 돌은 서로 겹치지 않게, 둥근 터는 비운다
func _road_free(q: Vector2, bins: Dictionary, kind: StringName) -> bool:
	for d: Vector2 in _pads:
		if d.distance_squared_to(q) < 1.5:
			return false
	if not _is_open_ground(q, 0.6):
		return false
	for s: int in range(LowPolyDecor.shape_count(kind)):
		for xf: Transform3D in (bins.get("%s#%d" % [kind, s], []) as Array):
			if Vector2(xf.origin.x, xf.origin.z).distance_squared_to(q) < 0.36:
				return false
	return true


func _add_multimesh(root: Node3D, kind: StringName, shape: int, items: Array, rng: RandomNumberGenerator) -> void:
	if items.is_empty():
		return
	for i: int in range(items.size() - 1, 0, -1):                       # 품질 밀도는 앞에서부터 남긴다 — 섞어 두면 섬 전체에서 고르게 준다
		var j: int = rng.randi_range(0, i)
		var tmp: Transform3D = items[i]
		items[i] = items[j]
		items[j] = tmp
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
	if LowPolyDecor.SWAYS.has(kind):
		_life.add(node, HubLife.LEAN, 0.10, 1.5)


# ------------------------------------------------------------------------------------------------ 곁섬
## 곁섬 자리: 둘레 바깥 낮은 곳에 고르게 아홉 — 닿을 수 없게(섬 끝에서 멀고 3 m 넘게 아래), 다리 · 전망섬 · 먼 섬 쪽은 비운다
static func islet_spots(radius: float, off_shore: Array[Vector2]) -> Array[Transform3D]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8093
	var out: Array[Transform3D] = []
	for k: int in range(9):
		var a: float = TAU * (float(k) + rng.randf_range(-0.28, 0.28)) / 9.0
		var at := Vector2(cos(a), sin(a)) * (radius + rng.randf_range(6.5, 13.0))
		var s: float = rng.randf_range(0.55, 1.15)
		var turn: float = rng.randf() * TAU
		var y: float = rng.randf_range(-7.0, -3.2)
		var free: bool = true
		for o: Vector2 in off_shore:
			free = free and o.distance_to(at) > 8.5 and absf(angle_difference(o.angle(), a)) > 0.16
		if free:
			out.append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * s), Vector3(at.x, y, at.y)))
	return out


## 곁섬 + 그 위 나무 — 통째로 오르내리므로 메시 하나로 굳힌다(PropScatter.fuse)
func _make_islets() -> Node3D:
	var root := Node3D.new()
	root.name = "Islets"
	var rng := RandomNumberGenerator.new()
	rng.seed = 8101
	var spots: Array[Transform3D] = islet_spots(_radius, _off_shore)
	var trees: Array[Dictionary] = []
	var kinds: Array = FAR_TREES.get(_style, FAR_TREES[&"grass"])
	for k: int in range(spots.size()):
		for t: int in range(3):
			var u: float = TAU * float(t) / 3.0 + rng.randf_range(-0.5, 0.5)
			var gen: StringName = kinds[(k + t) % kinds.size()]
			var size: float = rng.randf_range(0.65, 1.0) * (0.7 if gen == &"forest_mushroom_giant" else 1.0)
			trees.append({"generator": gen, "variant": 1 if gen == &"factory_lamp" or gen == &"space_signal_light" else t,
					"transform": spots[k] * Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * size), Vector3(cos(u) * 1.1, 0.0, sin(u) * 1.1))})
	if spots.is_empty():
		return root
	var rock: ArrayMesh = LowPolyTerrain.island(_library.palette, 2.3, 9, 2.6, 3).bake_light(0.0, 0.8).commit(_library.material())
	var isles: MeshInstance3D = PropScatter.fuse(_library, trees, [{"mesh": rock, "spots": spots}])
	isles.name = "Isles"
	isles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(isles)
	_life.add(root, HubLife.BOB, 0.16, 0.45)
	return root


static func _no_shadow(root: Node) -> void:
	for c: Node in root.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ------------------------------------------------------------------------------------------------ 접지 그림자 · 빛 웅덩이 · 먼 섬
## 메시 아래쪽(높이 low m까지)의 가장 먼 수평 거리
static func _footprint(mesh: Mesh, low: float) -> float:
	var far: float = 0.0
	for s: int in range(mesh.get_surface_count()):
		for v: Vector3 in (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			if v.y < low:
				far = maxf(far, Vector2(v.x, v.z).length())
	return far


## 메시 아래쪽(높이 low m까지)의 바깥 상자
static func _foot_box(mesh: Mesh, low: float) -> AABB:
	var box := AABB()
	var first: bool = true
	for v: Vector3 in (mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
		if v.y < low:
			box = AABB(v, Vector3.ZERO) if first else box.expand(v)
			first = false
	return box


## 섬 위 하늘에 뜬 것(별항구의 떠오른 별돛배) — 디딘 땅이 없으니 접지 그림자도 없다
func _in_the_air(spots: Array[Transform3D]) -> bool:
	for xf: Transform3D in spots:
		if xf.origin.y < AIR_HEIGHT or Vector2(xf.origin.x, xf.origin.z).length() > _radius:
			return false
	return not spots.is_empty()


func _add_contact_shadow(it: Dictionary) -> void:
	var gen: StringName = it["generator"]
	var cat: StringName = ProceduralAssetLibrary.category_of(gen)
	var mesh: ArrayMesh = it["mesh"]
	if mesh == null or (cat != &"prop" and cat != &"landmark") or HubProps.NO_SHADOW_GENERATORS.has(gen) or HubProps.FLOATING_GENERATORS.has(gen):
		return
	var box: AABB = mesh.get_aabb()
	if box.size.y < 0.25 or _in_the_air(it["spots"] as Array[Transform3D]):
		return
	var tree: bool = gen == &"tree_round" or gen == &"tree_pine" or gen == &"forest_mushroom_giant"
	var half := Vector2(box.size.x, box.size.z) * (0.5 if not tree else 0.46)
	var mid := Vector2(box.get_center().x, box.get_center().z)
	var lean := Vector2(SceneLook.SUN_DIRECTION.x, SceneLook.SUN_DIRECTION.z).normalized() * minf(box.size.y * 0.16, 0.55)
	var rings: Array[Vector2] = [Vector2(0.0, SHADOW_ALPHA), Vector2(0.62, SHADOW_ALPHA * 0.8), Vector2(1.12, 0.0)]
	_add_glow_disc(it, "ContactShadow", mid, half, lean, SHADOW_COLOR, rings, 0.015, true)


## 켜진 등 밑의 부드러운 빛 — 그 등과 함께 숨는다(품질과 무관)
func _add_light_pool(it: Dictionary) -> void:
	if int(it["variant"]) != 1 or not LIGHT_POOLS.has(it["generator"]):
		return
	var r: float = float(LIGHT_POOLS[it["generator"]])
	var glow: Color = _library.palette.accent.lerp(Color("#FFF3C8"), 0.35)
	var rings: Array[Vector2] = [Vector2(0.0, 0.42), Vector2(0.45, 0.24), Vector2(1.0, 0.0)]
	_add_glow_disc(it, "LightPool", Vector2.ZERO, Vector2(r, r), Vector2.ZERO, glow, rings, 0.011, false)


## 소품 자리마다 땅에 까는 옅은 원판(rings = 반지름 비율 · 알파). 광장 · 데크 위에 선 것은 그 바닥 높이에 맞춘다. 소품 노드의 자식 — 함께 숨는다.
## 늘 있는 소품의 접지 그림자(blob)는 _shade에 모아 섬 전체를 한 번에 그린다(PERFORMANCE_PLAN §5.1)
func _add_glow_disc(it: Dictionary, title: String, mid: Vector2, half: Vector2, lean: Vector2, tint: Color, rings: Array[Vector2], lift: float, blob: bool) -> void:
	var shared: bool = blob and not bool(it.get("changes", false))
	var disc: Array = _shade if shared else [PackedVector3Array(), PackedColorArray(), PackedInt32Array()]
	var pos: PackedVector3Array = disc[0]
	var col: PackedColorArray = disc[1]
	var idx: PackedInt32Array = disc[2]
	for xf: Transform3D in (it["spots"] as Array[Transform3D]):
		var up: float = maxf(_floor_y(Vector2(xf.origin.x, xf.origin.z)) - xf.origin.y, 0.022 - xf.origin.y if xf.origin.y < 0.03 else 0.0) + lift
		var at: int = pos.size()
		var center: Vector3 = xf * Vector3(mid.x, 0.0, mid.y) + Vector3(lean.x, up, lean.y)
		pos.append(center)
		col.append(Color(tint, rings[0].y))
		for k: int in range(1, rings.size()):
			for i: int in range(SHADOW_SEGMENTS):
				var a: float = TAU * float(i) / float(SHADOW_SEGMENTS)
				var out: Vector3 = xf.basis * Vector3(cos(a) * half.x, 0.0, sin(a) * half.y) * rings[k].x
				pos.append(center + Vector3(out.x, 0.0, out.z))
				col.append(Color(tint, rings[k].y))
		for i: int in range(SHADOW_SEGMENTS):
			var j: int = (i + 1) % SHADOW_SEGMENTS
			var r0: int = at + 1
			var r1: int = r0 + SHADOW_SEGMENTS
			idx.append_array(PackedInt32Array([at, r0 + i, r0 + j, r0 + i, r1 + i, r1 + j, r0 + i, r1 + j, r0 + j]))
	disc[0] = pos
	disc[1] = col
	disc[2] = idx
	if shared:
		return
	disc[0] = (it["to_holder"] as Transform3D) * pos
	_commit_disc(it["holder"] as Node3D, title, disc, blob)


func _commit_disc(parent: Node3D, title: String, disc: Array, blob: bool) -> void:
	if (disc[0] as PackedVector3Array).is_empty():
		return
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = disc[0]
	arrays[Mesh.ARRAY_COLOR] = disc[1]
	arrays[Mesh.ARRAY_INDEX] = disc[2]
	var out_mesh := ArrayMesh.new()
	out_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	out_mesh.surface_set_material(0, _library.palette.contact_material())
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = out_mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if blob:
		node.add_to_group(QualityPresets.BLOB_SHADOW_GROUP)
	parent.add_child(node)


## 갈 수 없는 먼 섬(충돌 없는 island_chunk) 위에 나무를 심는다 — 다른 섬의 명소를 인 섬(looks)은 그 섬의 나무 · 색으로. 재질이 하나라 메시도 하나로 굳는다
func _add_far_trees(it: Dictionary) -> void:
	if it["generator"] != &"island_chunk" or bool(it["collide"]):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 5209
	var parts: Array[Dictionary] = []
	var spots: Array[Transform3D] = it["spots"]
	var libraries: Dictionary = {}
	for n: int in range(spots.size()):
		var look: StringName = (it["looks"] as Array[StringName])[n] if it.has("looks") else &""
		var own: bool = look == &"" or look == _style
		if not libraries.has(look):
			libraries[look] = _library if own else ProceduralAssetLibrary.new(_library.palette.dressed_as(look))
		var lib: ProceduralAssetLibrary = libraries[look]
		var kinds: Array = FAR_TREES.get(_style if own else look, FAR_TREES[&"grass"])
		var local: Transform3D = (it["to_holder"] as Transform3D) * spots[n]
		for k: int in range(5):
			var a: float = TAU * float(k) / 5.0 + rng.randf_range(-0.4, 0.4)
			var r: float = rng.randf_range(0.5, 1.9)
			var s: float = rng.randf_range(0.55, 0.9)
			var stand := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(cos(a) * r, 0.0, sin(a) * r))
			var gen: StringName = kinds[k % kinds.size()]
			var lit: bool = gen == &"factory_lamp" or gen == &"space_signal_light"
			parts.append({"mesh": lib.build_mesh(gen, 1 if lit else k % 3), "spots": [local * stand] as Array[Transform3D]})
	var trees: MeshInstance3D = PropScatter.fuse(_library, [], parts)
	trees.name = "FarTrees"
	trees.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(it["holder"] as Node3D).add_child(trees)


## 놓인 것에 작은 움직임: 구름 떼 = 느리게 오가기(작은 구름은 키움) · 바람 리본 = 살랑 · 먼 섬 = 오르내리기 · 깃발 = 펄럭 · 나무 = 아주 조금 기울기 · 분수 = 물줄기
func _add_motion(it: Dictionary) -> void:
	var holder := it["holder"] as Node3D
	var many: bool = (it["spots"] as Array).size() > 1
	match it["generator"]:
		&"cloud":
			if many:
				_settle_clouds(it)
				_life.add(holder, HubLife.DRIFT, CLOUD_DRIFT, 0.05)
		&"ground_cover":
			_pull_cover_inside(it)
		&"island_chunk":
			if not bool(it["collide"]):
				_life.add(holder, HubLife.BOB, 0.35, 0.32)
		&"flag_cloth":
			_life.add(holder, HubLife.FLAP, 0.20, 2.6)
		&"wind_ribbon":
			_life.add(holder, HubLife.LEAN, 0.025, 0.7)                   # 바람에 천천히 흔들리는 빛 띠
		&"tree_round", &"tree_pine":
			var crowns: Node3D = holder.get_node_or_null(^"MultiMesh") as Node3D
			_life.add(crowns, HubLife.LEAN, 0.012, 1.1)
		&"fountain":
			var water := MeshInstance3D.new()
			water.name = "Water"
			water.mesh = LowPolyDecor.fountain_water(_library.palette).commit(_library.material())
			water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			water.transform = (it["to_holder"] as Transform3D) * (it["spots"] as Array[Transform3D])[0]
			holder.add_child(water)
			_life.add(water, HubLife.PULSE, 0.035, 5.0)


## 둘레 밖으로 삐져나온 풀 무더기를 섬 안으로 당긴다(허공에 뜬 풀이 없게)
func _pull_cover_inside(it: Dictionary) -> void:
	var r: float = float(it["size"]) if float(it["size"]) > 0.0 else LowPolyLandmarks.GROUND_COVER_DEFAULT_RADIUS
	var to_root: Transform3D = (it["to_holder"] as Transform3D).affine_inverse()
	for n: Node in (it["holder"] as Node3D).find_children("*", "MultiMeshInstance3D", true, false):
		var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
		for i: int in range(mm.instance_count):
			var xf: Transform3D = to_root * mm.get_instance_transform(i)
			var flat := Vector2(xf.origin.x, xf.origin.z)
			var most: float = _radius * 0.90 - r
			if flat.length() > most:
				flat = flat.normalized() * most
				xf.origin = Vector3(flat.x, xf.origin.y, flat.y)
				mm.set_instance_transform(i, (it["to_holder"] as Transform3D) * xf)


## 가까운 구름 떼: 작은 것은 키우고, 카메라가 드나드는 자리 밖으로 물린다(그래픽 점검 0.5.0 — 전망섬에서 다리를 돌아보면 구름이 카메라와 보코 사이에 끼어 화면
## 아래 절반이 오래 하얬다). 디딜 수 있는 땅마다 끝에서 CAMERA_REACH + 구름 반지름 + 오가는 폭만큼 — 섬 가운데에서 바깥으로만 옮긴다(보이는 방향은 그대로).
## 다시 놓을 때 구역으로 나누지 않는다 — 떼 하나 = 그리는 부름 하나
func _settle_clouds(it: Dictionary) -> void:
	var holder := it["holder"] as Node3D
	var to_holder: Transform3D = it["to_holder"]
	var box: AABB = (it["mesh"] as Mesh).get_aabb()
	var spots: Array[Transform3D] = it["spots"]
	var items: Array[Dictionary] = []
	for i: int in range(spots.size()):
		var xf: Transform3D = spots[i]
		var s: float = xf.basis.x.length()
		if s < CLOUD_MIN_SCALE:
			xf.basis = Basis(Vector3.UP, float(i) * 1.9) * xf.basis.scaled(Vector3.ONE * (CLOUD_MIN_SCALE + 0.7 * float(i % 3)) / s)
		var body: AABB = xf * box
		if body.end.y >= CAMERA_BAND.x and body.position.y <= CAMERA_BAND.y:
			var half: float = maxf(body.size.x, body.size.z) * 0.5
			var flat := Vector2(body.get_center().x, body.get_center().z)
			var out: Vector2 = flat.normalized() if flat.length() > 0.1 else Vector2.RIGHT
			var step: float = 0.0
			while step < 60.0 and not _is_camera_free(flat + out * step, half + CLOUD_DRIFT * (flat.length() + step)):
				step += 0.5
			xf.origin += Vector3(out.x, 0.0, out.y) * step
		spots[i] = xf
		items.append({"generator": it["generator"], "variant": it["variant"], "transform": to_holder * xf})
	var old: Node = holder.get_node_or_null(^"MultiMesh")
	if old != null:
		holder.remove_child(old)
		old.free()
	var fresh: Node3D = PropScatter.build(_library, items, PropScatter.ONE_CHUNK)
	fresh.name = "MultiMesh"
	holder.add_child(fresh)


func _is_camera_free(at: Vector2, room: float) -> bool:
	for g: Vector3 in _grounds:
		if Vector2(g.x, g.y).distance_to(at) < g.z + CAMERA_REACH + room:
			return false
	return true
