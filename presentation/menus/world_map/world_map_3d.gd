class_name WorldMap3D
extends Node3D
## 월드맵 3D(ARCHITECTURE §5.14.3 WORLD_MAP 행 — 경로 제안 `presentation/menus/world_map/world_map_3d.tscn` 그대로, ContentRoot 자식).
## Queen D-074 Q-P4-8: **3D 절차 섬**(메뉴 배경 menu_backdrop과 같은 꼴의 발판 타일 섬) + **등록된 월드만**
## (WorldMapModel.build — 미등록 자리 표시 없음). 섬 = 월드 팔레트(tile_top·tile_side) 5×5 발판 섬. 잠김·쉬는 중 = 구름 덮개(+ 쉬는 중은 회색),
## 완료 = 깃발, 선택 = 살짝 떠오름(움직임 줄이기면 즉시 — UX-R20). 바다·하늘은 단색(PERFORMANCE — 셰이더 없음).
## 화면과의 약속(WorldMapScreen이 그룹 GROUP으로 찾는다 — 두 파일 모두 이 폴더): show_islands(id 목록 — 지금 쪽에 보이는 섬, 왼쪽부터) ·
##   select(world_id) · signal island_pressed(world_id)(섬을 클릭). 보이는 섬 i는 화면 너비의 BAND 안 n등분 칸 i의 가운데에 선다 —
##   화면의 섬 이름표 줄이 같은 칸 나누기를 쓴다(같은 깊이의 점은 화면 x가 월드 x에 비례 — 카메라 시선에 x 성분이 없다).
## **보코**(P8-G — BUG-0104 · REQ-BRAND-009 "월드맵에 늘 보임"): 고른 섬 위에 저장된 꾸미기를 입은 보코(MenuBoko)가 서서 아이 쪽을 본다. 다른 섬을 고르면
##   포물선으로 폴짝 뛰어 건너간다(HOP_SEC — 움직임 줄이기면 바로 그 자리에). 잠긴 섬 · 쉬는 섬에는 서지 않는다 — 고르면 서 있던 섬에서 그쪽을 바라본다.
##   처음부터 갈 수 없는 섬이 골라져 있으면 카드 순서로 그 앞의 마지막 갈 수 있는 섬. 설 섬이 이 쪽에 없으면(◀▶로 넘긴 쪽이 모두 잠김 · 갈 수 있는 섬 0)
##   섬 사이 작은 구름(PERCH)을 탄다. 자리(STAND) = 섬 맨 앞 왼쪽 — 뒤의 깃발 천 · 아래 이름표 · 위 막대를 가리지 않는다.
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
## 보코(섬 배율을 곱하기 전 섬 좌표 · 크기)
const BOKO_SIZE: float = 2.3
const STAND := Vector3(-1.0, 0.05, 2.0)      # 맨 앞줄 왼쪽 타일의 윗면(깃발 천은 오른쪽 뒤)
const PERCH_SIZE: float = 1.05               # 타는 구름 크기 · 그 위 발 높이
const PERCH_LIFT: float = 0.42
const PERCH_GAP: float = 3.7                 # 섬 가운데에서 옆 구름까지의 상한(섬 배율을 곱하기 전)
const HOP_SEC: float = 0.55
const HOP_SEC_PER_ISLAND: float = 0.08       # 섬 하나를 더 건널 때마다
const HOP_HEIGHT: float = 1.7
const LOOK_YAW: float = 0.95                 # 옆 섬을 바라보는 · 뛰는 쪽으로 도는 최대 각(라디안 — 얼굴이 보이는 만큼)
const LOOK_SEC: float = 0.25

var _services: AppServices = null
var _camera: Camera3D = null
var _material: StandardMaterial3D = LowPolyPalette.make_vertex_material(Color.WHITE)   # 섬 · 깃발이 함께 쓰는 정점 색 재질
var _islands: Dictionary = {}                # world_id → Node3D(섬 뿌리)
var _entries: Dictionary = {}                # world_id → WorldMapModel.Entry
var _visible: Array[StringName] = []
var _selected: StringName = &""
var _scale: float = 1.0
var _col_w: float = 1.0                      # 섬 칸 폭
var _screen_y: float = SCREEN_Y              # 섬 줄 자리(화면 높이 비율) — 화면이 Compact에서 올린다(set_screen_y — P4-FH CR-I2-6)
var _tweens: Dictionary = {}
var _boko: MenuBoko = null
var _boko_at: StringName = &""               # 보코가 선(뛰는 중이면 닿을) 섬 — 아직 없으면 &""
var _perch: MeshInstance3D = null            # 섬 사이 작은 구름(설 섬이 이 쪽에 없을 때만 보임)
var _hop: Tween = null
var _hop_from := Vector3.ZERO
var _hop_yaw: float = 0.0                    # 뛰기 시작 때 보던 각
var _hop_dir: float = 0.0                    # 뛰는 쪽(−1 왼쪽 · 1 오른쪽)
var _hop_height: float = HOP_HEIGHT
var _look: Tween = null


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
	_perch = MeshInstance3D.new()
	_perch.name = "Perch"
	_perch.mesh = ProceduralAssetLibrary.new().build_mesh(&"cloud")
	_perch.visible = false
	add_child(_perch)
	_boko = MenuBoko.make(services, BOKO_SIZE)
	add_child(_boko)
	if services != null and services.events != null:
		services.events.settings_changed.connect(_on_settings_changed)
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
	_update_boko(false)                                    # 쪽이 바뀐 자리로 바로(뛰지 않는다)


## 섬 줄의 화면 높이 자리(위에서부터 비율, 0.1~0.9) — WorldMapScreen이 레이아웃 모드에 맞춰(Compact = 이름표 줄과 함께 위로) 부른다
func set_screen_y(y: float) -> void:
	_screen_y = clampf(y, 0.1, 0.9)
	_relayout()


func get_screen_y() -> float:
	return _screen_y


## 선택한 섬이 떠오른다(움직임 줄이기면 즉시)
func select(world_id: StringName) -> void:
	var moves: bool = _selected != &"" and not _reduce_motion() and is_inside_tree()   # 처음 고름(지도를 열 때) = 보코는 이미 거기 서 있다
	_selected = world_id
	for k: Variant in _islands.keys():
		var id := StringName(k)
		var island: Node3D = _islands[id]
		var target_y: float = RAISE if id == world_id else 0.0
		if _tweens.has(id):
			(_tweens[id] as Tween).kill()
			_tweens.erase(id)
		if _reduce_motion() or not is_inside_tree():
			_raise_island(target_y, id)
		else:
			var tw: Tween = create_tween()
			tw.tween_method(_raise_island.bind(id), island.position.y, target_y, RAISE_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_tweens[id] = tw
	_update_boko(moves)


func _raise_island(y: float, id: StringName) -> void:
	(_islands[id] as Node3D).position.y = y
	if id == _boko_at and not is_hopping():
		_place_boko()


# ------------------------------------------------------------------------------------------------ 보코
func get_boko() -> MenuBoko:
	return _boko


## 보코가 선 섬(뛰는 중이면 닿을 섬). 갈 수 있는 섬이 없으면 &""
func get_boko_island() -> StringName:
	return _boko_at


func is_hopping() -> bool:
	return _hop != null and _hop.is_valid()


## 구름을 타고 있는가(설 섬이 이 쪽에 보이지 않음)
func is_on_perch() -> bool:
	return not _visible.has(_boko_at)


## 고른 섬 · 보이는 쪽이 바뀐 뒤 보코 자리를 다시 정한다. hop = 서 있던 섬에서 폴짝(둘 다 이 쪽에 보일 때만), 아니면 바로 그 자리
func _update_boko(hop: bool) -> void:
	var from: StringName = _boko_at
	_boko_at = _spot_for(_selected)
	_perch.visible = is_on_perch()
	if hop and is_hopping() and _boko_at == from:
		return                                             # 뛰는 중에 못 가는 섬을 고름 — 닿은 뒤 그쪽을 바라본다(_land_hop)
	if hop and _boko_at != from and _visible.has(from) and _visible.has(_boko_at):
		_start_hop(from)
		return
	_stop_hop()
	_place_boko()
	_turn_boko(_rest_yaw(), hop)


## 고른 섬에 설 수 있으면 그 섬 · 아니면 서 있던 섬 · 처음이면 카드 순서로 고른 섬 앞의 마지막(앞에 없으면 뒤의 첫) 갈 수 있는 섬
func _spot_for(selected: StringName) -> StringName:
	for id: StringName in [selected, _boko_at]:
		if _can_stand(id):
			return id
	var best: StringName = &""
	var passed: bool = selected == &""
	for k: Variant in _entries.keys():
		passed = passed or StringName(k) == selected
		if passed and best != &"":
			break
		if _can_stand(StringName(k)):
			best = StringName(k)
	return best


func _can_stand(id: StringName) -> bool:
	return _entries.has(id) and (_entries[id] as WorldMapModel.Entry).enterable()


## 보코 발 자리: 선 섬의 STAND(섬 높이 · 배율을 따라감) · 구름이면 구름 위
func _stand_point() -> Vector3:
	if is_on_perch():
		return _perch.position + Vector3(0.0, PERCH_LIFT * _scale, 0.0)
	return (_islands[_boko_at] as Node3D).position + STAND * _scale


func _place_boko() -> void:
	if is_on_perch():
		# 섬과 섬 사이 앞(짝수 = 가운데 틈, 홀수 = 가운데 섬 오른쪽 틈) — 이름표 위 · 위 막대 아래
		var x: float = 0.0 if _visible.size() % 2 == 0 else minf(_col_w * 0.5, PERCH_GAP * _scale)
		_perch.position = Vector3(x, 0.0, STAND.z * _scale)
		_perch.scale = Vector3.ONE * PERCH_SIZE * _scale
	_boko.position = _stand_point()
	_boko.scale = Vector3.ONE * BOKO_SIZE * _scale


## 쉴 때 보는 각: 고른 섬에 서 있으면 아이(카메라) 쪽, 다른 섬이 골라졌으면 그 섬 쪽
func _rest_yaw() -> float:
	if _selected != _boko_at and _visible.has(_selected):
		return signf((_islands[_selected] as Node3D).position.x - _boko.position.x) * LOOK_YAW
	return atan2(-_stand_point().x, CAM_EYE.z)


func _turn_boko(yaw: float, smooth: bool) -> void:
	if _look != null and _look.is_valid():
		_look.kill()
	if smooth and is_inside_tree():
		_look = create_tween()
		_look.tween_property(_boko, "rotation:y", yaw, LOOK_SEC).set_trans(Tween.TRANS_SINE)
	else:
		_boko.rotation.y = yaw


func _start_hop(from: StringName) -> void:
	_stop_hop()
	if _look != null and _look.is_valid():
		_look.kill()
	var steps: int = absi(_visible.find(_boko_at) - _visible.find(from))
	var sec: float = HOP_SEC + HOP_SEC_PER_ISLAND * float(maxi(0, steps - 1))
	_hop_from = _boko.position
	_hop_yaw = _boko.rotation.y
	_hop_dir = signf(_stand_point().x - _hop_from.x)
	_hop_height = HOP_HEIGHT * _scale
	_boko.jump(sec)
	_hop = create_tween()
	_hop.tween_method(_hop_step, 0.0, 1.0, sec)
	_hop.tween_callback(_land_hop)


## 뛰는 중 한 틀(t 0 ~ 1): 웅크림(앞 16 %) 뒤 떠서 86 %에 닿는다(리그 jump 동작과 같은 때). 닿을 자리는 지금 섬 높이를 따라간다
func _hop_step(t: float) -> void:
	var air: float = clampf((t - 0.16) / 0.7, 0.0, 1.0)
	var to: Vector3 = _stand_point()
	_boko.position = _hop_from.lerp(to, air) + Vector3(0.0, _hop_height * 4.0 * air * (1.0 - air), 0.0)
	var side: float = _hop_dir * LOOK_YAW
	_boko.rotation.y = lerpf(_hop_yaw, side, clampf(t / 0.2, 0.0, 1.0)) if t < 0.6 \
			else lerpf(side, atan2(-to.x, CAM_EYE.z), clampf((t - 0.6) / 0.3, 0.0, 1.0))


func _land_hop() -> void:
	_hop = null
	_boko.land()
	_place_boko()
	_turn_boko(_rest_yaw(), true)


## 뛰던 것을 끊는다(보코는 지금 자리 — 부른 쪽이 새 자리로 옮기거나 거기서 다시 뛴다)
func _stop_hop() -> void:
	if not is_hopping():
		return
	_hop.kill()
	_hop = null
	_boko.land()


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility" and _reduce_motion() and is_hopping():
		_update_boko(false)                                # 뛰는 중에 움직임 줄이기를 켜면 바로 내려앉는다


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
	_col_w = 2.0 * half_w * BAND / float(n)
	_scale = minf(MAX_ISLAND_SCALE, _col_w * 0.8 / ISLAND_SPAN)
	for i: int in range(_visible.size()):
		var island: Node3D = _islands[_visible[i]]
		var x: float = (-1.0 + 2.0 * (float(i) + 0.5) / float(n)) * half_w * BAND
		island.position = Vector3(x, island.position.y, 0.0)
		island.scale = Vector3.ONE * _scale
	if _boko != null and not is_hopping():
		_place_boko()


func _reduce_motion() -> bool:
	return MenuBoko.reduce_motion(_services)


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


## 섬 하나 — 발판 타일 + 바닥 상자 + 상태 장식(구름 덮개·깃발)
func _island(e: WorldMapModel.Entry) -> Node3D:
	var root := Node3D.new()
	root.name = "Island_" + String(e.world_id)
	var resting: bool = e.state == &"resting"
	var top: Color = RESTING_TINT if resting else e.tile_top
	var side: Color = RESTING_TINT.darkened(0.25) if resting else e.tile_side
	# 타일 25 + 받침 = 메시 하나 · 재질 하나(_material — 보코와 같은 셰이더라 첫 진입 덮개 아래에서 컴파일할 것이 적다, P8-G)
	var b := LowPolyMeshBuilder.new()
	b.color = top
	for x: int in range(TILES):
		for z: int in range(TILES):
			b.add_box(Vector3(TILE * 0.96, 0.4, TILE * 0.96), Vector3((x - 2) * TILE, -0.15 * float((x + z) % 2), (z - 2) * TILE))
	b.color = side
	b.add_box(Vector3(TILE * TILES, 0.8, TILE * TILES), Vector3(0.0, -0.75, 0.0))
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	ground.mesh = b.commit(_material)
	root.add_child(ground)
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


## 완료 깃발(기둥 + 천 — 월드 강조색). 기둥 높이 = 떠오른(고른) 섬에서도 Compact 위 막대 글자에 닿지 않게(P8-G — 전에는 2.4라 별 수를 가로질렀다)
func _flag(color: Color) -> Node3D:
	var b := LowPolyMeshBuilder.new()
	b.color = POLE_COLOR
	b.add_cylinder(0.06, 0.06, 1.7, 8, Vector3(0.0, 0.1, 0.0))
	b.color = color if color != Color() else FLAG_COLOR
	b.add_box(Vector3(1.0, 0.6, 0.05), Vector3(0.5, 1.5, 0.0))
	var f := MeshInstance3D.new()
	f.name = "Flag"
	f.mesh = b.commit(_material)
	return f
