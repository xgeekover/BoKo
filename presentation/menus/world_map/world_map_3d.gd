class_name WorldMap3D
extends Node3D
## 월드맵 3D(ARCHITECTURE §5.14.3 WORLD_MAP 행 — 경로 제안 `presentation/menus/world_map/world_map_3d.tscn` 그대로, ContentRoot 자식).
## Queen D-074 Q-P4-8: **3D 절차 섬**(메뉴 배경 menu_backdrop의 발판 타일 섬을 그대로 다시 쓴다 — 같은 타일은 MultiMesh 하나) + **등록된 월드만**
## (WorldMapModel.build — 미등록 자리 표시 없음). 섬 = 월드 팔레트(tile_top·tile_side) 5×5 발판 섬. 잠김·쉬는 중 = 구름 덮개(+ 쉬는 중은 회색),
## 완료 = 깃발, 선택 = 살짝 떠오름(움직임 줄이기면 즉시 — UX-R20). 바다·하늘은 단색(PERFORMANCE — 셰이더 없음).
## 화면과의 약속(WorldMapScreen이 그룹 GROUP으로 찾는다 — 두 파일 모두 이 폴더): show_islands(id 목록 — 지금 쪽에 보이는 섬, 왼쪽부터) ·
##   select(world_id) · signal island_pressed(world_id)(섬을 클릭). 보이는 섬 i는 화면 너비의 BAND 안 n등분 칸 i의 가운데에 선다 —
##   화면의 섬 이름표 줄이 같은 칸 나누기를 쓴다(같은 깊이의 점은 화면 x가 월드 x에 비례 — 카메라 시선에 x 성분이 없다).
## 노드를 캐시하지 않는다(SC-2) — 전환마다 새로 만들고 버린다. 흐름·저장을 부르지 않는다(R-19).

signal island_pressed(world_id: StringName)

const GROUP: StringName = &"world_map_3d"
const BAND: float = 0.8                      # 섬 줄이 차지하는 화면 너비 비율(이름표 줄과 같은 값 — WorldMapScreen.TAG_BAND)
const SCREEN_Y: float = 0.42                 # 섬 줄의 화면 높이 자리(위에서부터 비율)
const TILES: int = 5
const TILE: float = 1.0
const ISLAND_SPAN: float = 5.0               # 섬 한 변(타일 5개)
const MAX_ISLAND_SCALE: float = 0.9
const CAM_EYE := Vector3(0.0, 9.0, 13.0)
const CAM_FOV: float = 40.0
const RAISE: float = 0.6                     # 선택한 섬이 떠오르는 높이
const RAISE_SEC: float = 0.25
const PICK_RADIUS: float = 3.2               # 클릭 판정 반지름(섬 배율 곱하기 전 — 넉넉하게)
const SEA_COLOR := Color("#6EC6F0")
const CLOUD_COLOR := Color(1.0, 1.0, 1.0, 0.92)
const RESTING_TINT := Color("#B7C2CF")
const FLAG_COLOR := Color("#3DDC84")
const POLE_COLOR := Color("#1E2A3B")

var _services: AppServices = null
var _camera: Camera3D = null
var _islands: Dictionary = {}                # world_id → Node3D(섬 뿌리)
var _entries: Dictionary = {}                # world_id → WorldMapModel.Entry
var _visible: Array[StringName] = []
var _selected: StringName = &""
var _scale: float = 1.0
var _screen_y: float = SCREEN_Y              # 섬 줄 자리(화면 높이 비율) — 화면이 Compact에서 올린다(set_screen_y — P4-FH CR-I2-6)
var _tweens: Dictionary = {}


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	name = "WorldMap3D"
	add_to_group(GROUP)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = UiTokens.SKY_TOP
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = UiTokens.SKY_BOTTOM
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	add_child(sun)
	_camera = Camera3D.new()
	_camera.name = "Camera"
	_camera.fov = CAM_FOV
	_camera.transform = Transform3D(Basis.looking_at(-CAM_EYE, Vector3.UP), CAM_EYE)   # 원점을 본다(트리 밖에서도)
	add_child(_camera)
	add_child(_sea())
	var first: Array[StringName] = []
	for entry: WorldMapModel.Entry in WorldMapModel.build(services):
		_entries[entry.world_id] = entry
		var island: Node3D = _island(entry)
		island.visible = false
		_islands[entry.world_id] = island
		add_child(island)
		if first.size() < WorldMapModel.PAGE_SIZE:
			first.append(entry.world_id)
	show_islands(first)


func _ready() -> void:
	if _services == null:
		DevSceneFallback.ensure(self)   # F6 단독 실행(§4.3-3)
		return
	get_viewport().size_changed.connect(_relayout)
	_relayout()


## 등록 월드 섬들(id 목록 — 자리 순서). 시험·진단용
func get_island_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for k: Variant in _islands.keys():
		out.append(StringName(k))
	return out


func get_island(world_id: StringName) -> Node3D:
	return _islands.get(world_id, null) as Node3D


func get_visible_ids() -> Array[StringName]:
	return _visible.duplicate()


func get_selected() -> StringName:
	return _selected


## 지금 쪽에 보일 섬(왼쪽부터). 나머지 섬은 숨긴다
func show_islands(ids: Array[StringName]) -> void:
	_visible = []
	for id: StringName in ids:
		if _islands.has(id):
			_visible.append(id)
	for k: Variant in _islands.keys():
		(_islands[k] as Node3D).visible = _visible.has(StringName(k))
	_relayout()


## 섬 줄의 화면 높이 자리(위에서부터 비율, 0.1~0.9) — WorldMapScreen이 레이아웃 모드에 맞춰(Compact = 이름표 줄과 함께 위로) 부른다
func set_screen_y(y: float) -> void:
	_screen_y = clampf(y, 0.1, 0.9)
	_relayout()


func get_screen_y() -> float:
	return _screen_y


## 선택한 섬이 떠오른다(움직임 줄이기면 즉시)
func select(world_id: StringName) -> void:
	_selected = world_id
	for k: Variant in _islands.keys():
		var id := StringName(k)
		var island: Node3D = _islands[id]
		var target_y: float = RAISE if id == world_id else 0.0
		if _tweens.has(id):
			(_tweens[id] as Tween).kill()
			_tweens.erase(id)
		if _reduce_motion() or not is_inside_tree():
			island.position.y = target_y
		else:
			var tw: Tween = create_tween()
			tw.tween_property(island, "position:y", target_y, RAISE_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_tweens[id] = tw


## 화면 좌표(이 뷰포트) → 그 자리의 섬(없으면 &""). 섬이 선 평면(y = 0)과 시선의 교점에서 가장 가까운 섬 중심 — PICK_RADIUS 안
func island_at(screen_pos: Vector2) -> StringName:
	if _camera == null or not _camera.is_inside_tree():
		return &""
	var from: Vector3 = _camera.project_ray_origin(screen_pos)
	var dir: Vector3 = _camera.project_ray_normal(screen_pos)
	if absf(dir.y) < 0.0001:
		return &""
	var t: float = -from.y / dir.y
	if t < 0.0:
		return &""
	var hit: Vector3 = from + dir * t
	var best: StringName = &""
	var best_d: float = PICK_RADIUS * _scale
	for id: StringName in _visible:
		var p: Vector3 = (_islands[id] as Node3D).position
		var d: float = Vector2(hit.x - p.x, hit.z - p.z).length()
		if d <= best_d:
			best_d = d
			best = id
	return best


func _unhandled_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var id: StringName = island_at(mb.position)
	if id != &"":
		get_viewport().set_input_as_handled()
		island_pressed.emit(id)


## 보이는 섬 i → 화면 너비 BAND 안 n등분 칸 i의 가운데(같은 깊이라 x가 화면 x에 비례). 섬 배율 = 칸 폭에 맞춤(최대 MAX_ISLAND_SCALE)
func _relayout() -> void:
	if _camera == null:
		return
	var aspect: float = 16.0 / 9.0
	if is_inside_tree():
		var vs: Vector2 = get_viewport().get_visible_rect().size
		if vs.y > 0.0:
			aspect = vs.x / vs.y
	var depth: float = CAM_EYE.length()                        # 원점까지 시선 거리(섬 줄은 원점을 지나는 x 축 위)
	var half_h: float = depth * tan(deg_to_rad(CAM_FOV) * 0.5)
	var half_w: float = half_h * aspect
	_camera.v_offset = -(0.5 - _screen_y) * 2.0 * half_h        # 섬 줄을 화면 위쪽 _screen_y 자리로(음수 = 물체가 위로)
	var n: int = maxi(1, _visible.size())
	var col_w: float = 2.0 * half_w * BAND / float(n)
	_scale = minf(MAX_ISLAND_SCALE, col_w * 0.8 / ISLAND_SPAN)
	for i: int in range(_visible.size()):
		var island: Node3D = _islands[_visible[i]]
		var x: float = (-1.0 + 2.0 * (float(i) + 0.5) / float(n)) * half_w * BAND
		island.position = Vector3(x, island.position.y, 0.0)
		island.scale = Vector3.ONE * _scale


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func _sea() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = "Sea"
	var plane := PlaneMesh.new()
	plane.size = Vector2(400.0, 400.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = SEA_COLOR
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plane.material = mat
	m.mesh = plane
	m.position = Vector3(0.0, -1.6, 0.0)
	return m


## 섬 하나 — 발판 타일(MultiMesh) + 바닥 상자 + 상태 장식(구름 덮개·깃발)
func _island(e: WorldMapModel.Entry) -> Node3D:
	var root := Node3D.new()
	root.name = "Island_" + String(e.world_id)
	var resting: bool = e.state == &"resting"
	var top: Color = RESTING_TINT if resting else e.tile_top
	var side: Color = RESTING_TINT.darkened(0.25) if resting else e.tile_side
	var mesh := BoxMesh.new()
	mesh.size = Vector3(TILE * 0.96, 0.4, TILE * 0.96)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = top
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = TILES * TILES
	var i: int = 0
	for x: int in range(TILES):
		for z: int in range(TILES):
			var y: float = -0.15 * float((x + z) % 2)
			mm.set_instance_transform(i, Transform3D(Basis(), Vector3((x - 2) * TILE, y, (z - 2) * TILE)))
			i += 1
	var tiles := MultiMeshInstance3D.new()
	tiles.name = "Tiles"
	tiles.multimesh = mm
	root.add_child(tiles)
	var base := MeshInstance3D.new()
	base.name = "Base"
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(TILE * TILES, 0.8, TILE * TILES)
	var base_mat := StandardMaterial3D.new()
	base_mat.albedo_color = side
	base_mesh.material = base_mat
	base.mesh = base_mesh
	base.position = Vector3(0.0, -0.75, 0.0)
	root.add_child(base)
	if e.state == &"locked" or resting:
		root.add_child(_clouds())
	elif e.state == &"completed":
		root.add_child(_flag(e.accent))
	return root


## 구름 덮개(흰 공 몇 개 — 잠김·쉬는 중)
func _clouds() -> Node3D:
	var c := Node3D.new()
	c.name = "Clouds"
	var mat := StandardMaterial3D.new()
	mat.albedo_color = CLOUD_COLOR
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var puffs: Array[Vector4] = [Vector4(-1.2, 1.0, 0.6, 1.5), Vector4(0.6, 1.3, -0.4, 1.8), Vector4(1.6, 0.9, 1.0, 1.3),
			Vector4(-0.3, 1.1, -1.5, 1.4), Vector4(-1.8, 0.8, -0.9, 1.1)]
	for p: Vector4 in puffs:
		var s := SphereMesh.new()
		s.radius = p.w
		s.height = p.w * 1.6
		s.radial_segments = 16
		s.rings = 8
		s.material = mat
		var m := MeshInstance3D.new()
		m.mesh = s
		m.position = Vector3(p.x, p.y, p.z)
		c.add_child(m)
	return c


## 완료 깃발(기둥 + 천 — 월드 강조색)
func _flag(color: Color) -> Node3D:
	var f := Node3D.new()
	f.name = "Flag"
	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.06
	cyl.bottom_radius = 0.06
	cyl.height = 2.4
	var pm := StandardMaterial3D.new()
	pm.albedo_color = POLE_COLOR
	cyl.material = pm
	pole.mesh = cyl
	pole.position = Vector3(0.0, 1.3, 0.0)
	f.add_child(pole)
	var cloth := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.0, 0.6, 0.05)
	var cm := StandardMaterial3D.new()
	cm.albedo_color = color if color != Color() else FLAG_COLOR
	box.material = cm
	cloth.mesh = box
	cloth.position = Vector3(0.5, 2.2, 0.0)
	f.add_child(cloth)
	return f
