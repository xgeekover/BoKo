class_name WorldMap3D
extends Node3D
## 월드맵 3D(ARCHITECTURE §5.14.3 WORLD_MAP 행 — 경로 제안 `presentation/menus/world_map/world_map_3d.tscn` 그대로, ContentRoot 자식).
## Queen D-074 Q-P4-8: **3D 절차 섬** + **등록된 월드만**(WorldMapModel.build — 미등록 자리 표시 없음).
## (그림 다듬기 — D-193) 섬 = 그 월드의 작은 모형(IslandDiorama — 월드 데이터 hub.props · theme에서 고름, 월드 이름을 모른다). 잠김 = 옅은 색 + 아래를 감싼 구름
##   (윗모습은 비친다) · 쉬는 중 = 회색 섬 + 구름 · 완료 = 깃발 · 선택 = 살짝 떠오름 + 노란 빛 고리(움직임 줄이기면 즉시 — UX-R20).
##   섬 차례는 점선 바람길(열린 섬으로 가는 길 = 노랑, 잠긴 섬 = 옅은 하늘색). 하늘 돔 · 구름 = SceneLook · LowPolySky(메뉴와 같은 하늘색).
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
const SCREEN_Y: float = 0.47                 # 섬 줄의 화면 높이 자리(위에서부터 비율)
const ISLAND_SPAN: float = IslandDiorama.RADIUS * 2.0    # 섬 지름
const MAX_ISLAND_SCALE: float = 0.9
const TOP_CLEAR: float = 0.155               # 위 막대가 차지하는 화면 높이 — 명소 꼭대기가 닿지 않게 섬을 줄인다
const TALL: float = 2.95                     # 고른 섬의 명소 꼭대기까지(섬 배율 곱하기 전)
const COLUMN_FILL: float = 0.85              # 섬 지름 / 칸 폭
const CAM_EYE := Vector3(0.0, 5.6, 14.2)     # 낮게 — 섬이 떠 있는 옆모습(바위 뿌리)과 명소가 보인다
const CAM_FOV: float = 40.0
const RAISE: float = 0.45                    # 선택한 섬이 떠오르는 높이
const RAISE_SEC: float = 0.25
const PICK_HALF_W: float = 2.9               # 클릭 판정(섬 배율 곱하기 전): 섬 가운데에서 옆 · 위 · 아래로(화면에서)
const PICK_UP: float = 3.0
const PICK_DOWN: float = 1.9
const DOME_RADIUS: float = 90.0
const DOME_TILT_DEG: float = -46.0           # 하늘 돔을 카메라 쪽으로 기울임 — 내려다보는 화면에서도 위 = 짙은 하늘, 아래 = 옅은 하늘
const FAR_ISLETS: Array[Vector4] = [Vector4(-24.5, -1.4, -26.0, 0.50), Vector4(1.0, 0.0, -34.0, 0.50), Vector4(25.5, -1.2, -28.0, 0.54)]        # (x, y, z, 배율)
const HIGH_CLOUDS: Array[Vector4] = [Vector4(-5.6, 1.9, -21.0, 1.5), Vector4(9.0, 1.6, -20.0, 1.3), Vector4(-21.0, 2.6, -27.0, 2.0), Vector4(23.0, 3.6, -29.0, 1.8)]
const ROAD_ARCH: float = 1.15                # 바람길 호의 높이(섬 배율 곱하기 전)
const HAZE := Color(0.78, 0.90, 1.0, IslandDiorama.HAZE_AMOUNT)    # 잠긴 섬을 흐리는 색
const RESTING_TINT := Color("#B7C2CF")
const FLAG_COLOR := Color("#3DDC84")
const POLE_COLOR := Color("#8C5F3C")
## 보코(섬 배율을 곱하기 전 섬 좌표 · 크기)
const BOKO_SIZE: float = 1.8
const STAND := Vector3(IslandDiorama.BOKO_SPOT.x, 0.03, IslandDiorama.BOKO_SPOT.y)      # 모형이 비워 둔 앞 왼쪽 자리(깃발은 앞 오른쪽)
const FLAG_AT := Vector3(1.76, 0.0, 1.44)    # 앞 오른쪽 끝 — 천이 섬 밖으로 날려 명소를 가리지 않는다
const PERCH_SIZE: float = 1.05               # 타는 구름 크기 · 그 위 발 높이
const PERCH_LIFT: float = 0.42
const PERCH_GAP: float = 3.7                 # 섬 가운데에서 옆 구름까지의 상한(섬 배율을 곱하기 전)
const HOP_SEC: float = 0.55
const HOP_SEC_PER_ISLAND: float = 0.08       # 섬 하나를 더 건널 때마다
const HOP_HEIGHT: float = 1.7
const LOOK_YAW: float = 0.95                 # 옆 섬을 바라보는 · 뛰는 쪽으로 도는 최대 각(라디안 — 얼굴이 보이는 만큼)
const LOOK_SEC: float = 0.25

const MODELS_MAX: int = 16
## 만든 섬 모형(글자 열쇠 → 정점 배열 — 자원이 아니라 값이라 끌 때 남지 않는다). 지도를 열 때마다 다시 만들지 않는다
static var _models: Dictionary = {}
static var _gate_passed: Dictionary = {}     # 섬 씬 경로 → 관문을 지났나(_safe_scene)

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
var _sky: LowPolyPalette = LowPolyPalette.new({"sky_top": UiTokens.SKY_TOP, "sky_bottom": UiTokens.SKY_BOTTOM})   # 메뉴 하늘과 같은 색
var _road: MeshInstance3D = null             # 섬과 섬 사이 점선 바람길(쪽 · 창 크기가 바뀌면 다시 만든다)
var _halo: MeshInstance3D = null             # 고른 섬을 두르는 빛 고리
var _veils: Array[Node3D] = []               # 잠긴 섬 구름 — 천천히 흔들린다(움직임 줄이기면 멈춤)
var _veil_mesh: ArrayMesh = null
var _time: float = 0.0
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
	env.environment = SceneLook.make_environment(_sky, SceneLook.flat_sky(_sky))
	add_child(env)
	add_child(SceneLook.make_sun())
	var dome: MeshInstance3D = SceneLook.make_dome(_sky, DOME_RADIUS)
	dome.rotation_degrees.x = DOME_TILT_DEG
	add_child(dome)
	_camera = Camera3D.new()
	_camera.name = "Camera"
	_camera.fov = CAM_FOV
	_camera.near = 0.5
	_camera.far = DOME_RADIUS * 2.2
	_camera.transform = Transform3D(Basis.looking_at(-CAM_EYE, Vector3.UP), CAM_EYE)   # 원점을 본다(트리 밖에서도)
	add_child(_camera)
	add_child(_cloud_field())
	add_child(_far_islets())
	_road = MeshInstance3D.new()
	_road.name = "WindRoad"
	_road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_road)
	_halo = _make_halo()
	add_child(_halo)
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
	set_process(not _reduce_motion())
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
	_place_halo()
	_update_boko(moves)


func _raise_island(y: float, id: StringName) -> void:
	(_islands[id] as Node3D).position.y = y
	if id == _selected:
		_place_halo()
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
	if section != &"accessibility":
		return
	set_process(not _reduce_motion())
	if _reduce_motion() and is_hopping():
		_update_boko(false)                                # 뛰는 중에 움직임 줄이기를 켜면 바로 내려앉는다


## 잠긴 섬 구름이 천천히 흔들린다(틀마다 하는 일 = 노드 몇 개 옮기기뿐)
func _process(delta: float) -> void:
	_time += delta
	for i: int in range(_veils.size()):
		_veils[i].position.x = 0.10 * sin(_time * 0.7 + float(i) * 1.9)


## 화면 좌표(이 뷰포트) → 그 자리의 섬(없으면 &""). 섬 가운데를 화면에 옮겨 옆 · 위(명소) · 아래(바위 뿌리)로 넉넉한 상자 안이면 그 섬
func island_at(screen_pos: Vector2) -> StringName:
	if _camera == null or not _camera.is_inside_tree():
		return &""
	var best: StringName = &""
	var best_d: float = INF
	for id: StringName in _visible:
		var at: Vector3 = (_islands[id] as Node3D).position
		var mid: Vector2 = _camera.unproject_position(at)
		var unit: float = _camera.unproject_position(at + Vector3.RIGHT).x - mid.x       # 화면 px / 1 m
		var off: Vector2 = (screen_pos - mid) / maxf(unit * _scale, 0.001)
		if absf(off.x) <= PICK_HALF_W and off.y >= -PICK_UP and off.y <= PICK_DOWN and absf(off.x) < best_d:
			best_d = absf(off.x)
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


## 보이는 섬 i → 화면 너비 BAND 안 n등분 칸 i의 가운데(같은 깊이라 x가 화면 x에 비례). 섬 배율 = 칸 폭 · 위 막대까지의 높이에 맞춤(최대 MAX_ISLAND_SCALE)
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
	_scale = minf(MAX_ISLAND_SCALE, minf(_col_w * COLUMN_FILL / ISLAND_SPAN, maxf(_screen_y - TOP_CLEAR, 0.12) * 2.0 * half_h / TALL))
	for i: int in range(_visible.size()):
		var island: Node3D = _islands[_visible[i]]
		var x: float = (-1.0 + 2.0 * (float(i) + 0.5) / float(n)) * half_w * BAND
		island.position = Vector3(x, island.position.y, 0.0)
		island.scale = Vector3.ONE * _scale
	_lay_road()
	_place_halo()
	if _boko != null and not is_hopping():
		_place_boko()


func _reduce_motion() -> bool:
	return MenuBoko.reduce_motion(_services)


# ------------------------------------------------------------------------------------------------ 섬
## 섬 하나 — 월드 모형(IslandDiorama) + 상태 장식(구름 · 깃발)
func _island(e: WorldMapModel.Entry) -> Node3D:
	var root := Node3D.new()
	root.name = "Island_" + String(e.world_id)
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	ground.mesh = _diorama(e)
	root.add_child(ground)
	if e.state == &"locked" or e.state == &"resting":
		root.add_child(_clouds())
	elif e.state == &"completed":
		root.add_child(_flag(e.accent))
	return root


func _diorama(e: WorldMapModel.Entry) -> ArrayMesh:
	var w: RegisteredWorld = _services.worlds.get_world(e.world_id) if _services != null and _services.worlds != null else null
	var salt: int = String(e.world_id).hash()
	if w == null or w.world == null:
		return IslandDiorama.build_bare(LowPolyPalette.new({"tile_top": RESTING_TINT, "tile_side": RESTING_TINT.darkened(0.25),
				"sky_top": _sky.sky_top}), salt, _material)
	var colors: Variant = w.world.theme.get("palette", {})
	var p: LowPolyPalette = LowPolyPalette.from_theme(colors if colors is Dictionary else {})
	p.tile_style = StringName(String(w.world.theme.get("tile_style", "grass")))
	p.sky_top = _sky.sky_top                                   # 뿌리 그늘 · 흐림은 이 지도의 하늘빛으로
	var resolve := func(key: String) -> String: return _services.assets.resolve(key, "") if _services.assets != null else ""
	var scene: String = ""
	if _services.world_manager != null and e.state != &"resting":        # 쉬는 섬(이번 실행에 못 쓰게 된 섬)의 씬은 보지도 않는다
		scene = _safe_scene(_services.world_manager.get_entry_scene_path(e.world_id))
	var locked: bool = e.state == &"locked"
	var key: String = "%s|%s|%d" % [e.world_id, locked, hash([w.world.theme, w.world.hub_props, w.world.state_props, scene])]
	if not _models.has(key):
		var built: ArrayMesh = IslandDiorama.build(p, IslandDiorama.plan(w.world, resolve, scene), salt, _material, HAZE if locked else Color(0, 0, 0, 0))
		if _models.size() >= MODELS_MAX:
			_models.clear()
		_models[key] = built.surface_get_arrays(0)
		return built
	return IslandDiorama.hazed(_models[key], Color(0, 0, 0, 0), _material)


## 섬 씬에서 자리를 읽어도 되는가 — **허브에 들어갈 때와 같은 관문**(SceneManager.check_hub_entry_before_load: 로드 전에 글로 보고, 지난 것만 로드)을
## 여기서도 먼저 지난다. 지도는 잠긴 섬의 씬까지 여는 자리라 관문이 없으면 들어가지도 않은 섬의 코드가 돌 수 있다(BUG-0143). 못 지나면 "" =
## 자리 없이 꾸민다. 답은 실행 동안 기억한다(글자 → 참거짓 — 지도를 열 때마다 다시 보지 않게)
func _safe_scene(path: String) -> String:
	if path.is_empty():
		return ""
	if not _gate_passed.has(path):
		_gate_passed[path] = SceneManager.check_hub_entry_before_load(path, _services.module_probe) == null
	return path if bool(_gate_passed[path]) else ""


## 잠긴 섬을 감싼 구름(메시 하나를 함께 쓴다): 아래 · 양옆은 두껍게, 위로는 옅게 — 높은 명소의 윗모습은 보인다
func _clouds() -> Node3D:
	if _veil_mesh == null:
		var rng := RandomNumberGenerator.new()
		rng.seed = 23
		var b := LowPolyMeshBuilder.new()
		for c: Vector4 in [Vector4(-1.45, -0.42, 1.75, 1.45), Vector4(1.30, -0.50, 1.95, 1.60), Vector4(0.05, 0.02, 1.35, 1.15), Vector4(2.25, 0.18, 0.35, 1.05),
				Vector4(-2.25, 0.30, 0.10, 1.10), Vector4(-0.55, 1.15, 0.35, 0.72), Vector4(1.15, 0.75, 0.95, 0.80)]:
			LowPolySky.puff_cluster(b, _sky, Vector3(c.x, c.y, c.z), c.w, rng, 4)
		_veil_mesh = b.commit(_material)
	var c := Node3D.new()
	c.name = "Clouds"
	var m := MeshInstance3D.new()
	m.mesh = _veil_mesh
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(m)
	_veils.append(m)
	return c


## 완료 깃발(기둥 + 물결 천 — 월드 강조색). 앞 오른쪽에 서서 보코 · 명소를 가리지 않고, 고른 섬이 떠올라도 위 막대에 닿지 않는 높이
func _flag(color: Color) -> Node3D:
	var b := LowPolyMeshBuilder.new()
	b.color = POLE_COLOR
	b.add_cylinder(0.055, 0.045, 1.55, 7, FLAG_AT)
	b.color = Color("#FFF1DA")
	b.add_sphere(Vector3.ONE * 0.09, 7, 5, FLAG_AT + Vector3(0.0, 1.6, 0.0))
	var cloth: Color = color if color != Color() else FLAG_COLOR
	var pts: Array[Vector2] = []
	for k: int in range(5):
		pts.append(Vector2(0.05 + 0.17 * float(k), 0.055 * sin(float(k) * 1.7)))
	for k: int in range(4):
		b.color = cloth if k % 2 == 0 else cloth.lightened(0.14)
		var a := FLAG_AT + Vector3(pts[k].x, 1.50 - pts[k].y, pts[k].y)
		var z := FLAG_AT + Vector3(pts[k + 1].x, 1.50 - pts[k + 1].y, pts[k + 1].y)
		var drop := Vector3(0.0, -0.52 + 0.03 * float(k), 0.0)
		var end_drop := Vector3(0.0, -0.52 + 0.03 * float(k + 1), 0.0)
		b.add_quad_facing([a, z, z + end_drop, a + drop], Vector3.BACK)
		b.add_quad_facing([a, z, z + end_drop, a + drop], Vector3.FORWARD)
	var f := MeshInstance3D.new()
	f.name = "Flag"
	f.mesh = b.commit(_material)
	return f


# ------------------------------------------------------------------------------------------------ 하늘 · 길 · 빛 고리
## 섬 아래 · 뒤에 깔린 구름(메시 하나). 뒤 = 크고 옅게, 앞 아래 = 이름표 · 카드 뒤
func _cloud_field() -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var b := LowPolyMeshBuilder.new()
	# [앞뒤 z, 높이, 수, 크기, 옆 반폭, 하늘빛 섞기] — 멀수록 크고 하늘에 잠긴다
	for row: Array in [[-22.0, -7.6, 8, 4.6, 36.0, 0.55], [-13.0, -6.6, 7, 3.0, 25.0, 0.38], [-4.5, -6.0, 5, 2.1, 16.0, 0.20], [3.5, -5.0, 4, 1.35, 10.0, 0.08]]:
		var n: int = row[2]
		var from: int = b.vertex_count()
		for k: int in range(n):
			var x: float = (float(k) + 0.5 + rng.randf_range(-0.30, 0.30)) / float(n) * 2.0 - 1.0
			LowPolySky.puff_cluster(b, _sky, Vector3(x * float(row[4]), float(row[1]) + rng.randf_range(-0.6, 0.6), float(row[0]) + rng.randf_range(-1.2, 1.2)),
					float(row[3]) * rng.randf_range(0.75, 1.3), rng, 4)
		b.soften_normals(from, Vector3.UP, 0.45)
		b.grade_height(from, -90.0, 90.0, Color.WHITE.lerp(_sky.sky_top, float(row[5])), Color.WHITE.lerp(_sky.sky_top, float(row[5])))
	var mi := MeshInstance3D.new()
	mi.name = "Sea"
	mi.mesh = b.commit(_material)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## 멀리 떠 있는 작은 섬 셋 + 높은 조각구름(하늘에 잠긴 옅은 색 — 위 막대와 섬 줄 사이 빈 하늘을 채운다). 메시 하나
func _far_islets() -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var p := LowPolyPalette.new()
	var b := LowPolyMeshBuilder.new()
	for k: int in range(FAR_ISLETS.size()):
		var at: Vector4 = FAR_ISLETS[k]
		var one := LowPolyMeshBuilder.new()
		one.append_builder(LowPolyTerrain.island_chunk(p, k + 3))
		for j: int in range(3):
			var tree: LowPolyMeshBuilder = LowPolyProps.tree_pine(p, j) if (j + k) % 2 == 0 else LowPolyProps.tree_round(p, j)
			one.append_transformed(tree, Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.8, 1.2)), Vector3(1.5 * float(j) - 1.5, 0.0, rng.randf_range(-0.9, 0.9))))
		b.append_transformed(one.bake_light(0.0, 0.8), Transform3D(Basis(Vector3.UP, float(k) * 1.3).scaled(Vector3.ONE * at.w), Vector3(at.x, at.y, at.z)))
	for c: Vector4 in HIGH_CLOUDS:
		LowPolySky.puff_cluster(b, _sky, Vector3(c.x, c.y, c.z), c.w, rng, 4)
	var mi := MeshInstance3D.new()
	mi.name = "FarIslets"
	mi.mesh = IslandDiorama.hazed(b.commit().surface_get_arrays(0), Color(_sky.sky_top.lerp(_sky.sky_bottom, 0.55), 0.60), _material)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## 보이는 섬들을 차례로 잇는 점선 바람길: 섬 뒤에서 솟아 다음 섬 뒤로 내려앉는 호(명소에 가려지므로 섬 사이 하늘에만 또렷하다)
func _lay_road() -> void:
	if _road == null:
		return
	var b := LowPolyMeshBuilder.new()
	for i: int in range(_visible.size() - 1):
		var a: Vector3 = (_islands[_visible[i]] as Node3D).position
		var z: Vector3 = (_islands[_visible[i + 1]] as Node3D).position
		var from := Vector3(a.x + 1.15 * _scale, 0.7 * _scale, -1.9 * _scale)
		var to := Vector3(z.x - 1.15 * _scale, 0.7 * _scale, -1.9 * _scale)
		var open: bool = (_entries[_visible[i + 1]] as WorldMapModel.Entry).enterable()
		var n: int = clampi(roundi(from.distance_to(to) / (0.36 * maxf(_scale, 0.4))), 5, 14)
		for k: int in range(n + 1):
			var t: float = float(k) / float(n)
			var at: Vector3 = from.lerp(to, t) + Vector3(0.0, ROAD_ARCH * _scale * 4.0 * t * (1.0 - t), 0.0)
			var r: float = _scale * 0.115
			b.color = UiTokens.PAPER_CREAM if k % 2 == 1 else (UiTokens.BRAND_YELLOW if open else Color("#BBDDF7"))
			b.add_sphere(Vector3(r, r, r), 7, 4, at)
	_road.mesh = b.commit(_material)


## 고른 섬을 두르는 노란 고리(섬 옆면 높이 — 색만이 아니라 떠오름 · 이름표 테두리와 함께 알린다)
func _make_halo() -> MeshInstance3D:
	var b := LowPolyMeshBuilder.new()
	b.color = UiTokens.GLOW_STAR
	b.add_torus(IslandDiorama.RADIUS * 1.10, 0.07, 32, 5)
	b.soften_normals(0, Vector3.UP, 0.7)
	var mi := MeshInstance3D.new()
	mi.name = "Halo"
	mi.mesh = b.commit(_material)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	return mi


func _place_halo() -> void:
	if _halo == null:
		return
	_halo.visible = _visible.has(_selected)
	if _halo.visible:
		_halo.position = (_islands[_selected] as Node3D).position + Vector3(0.0, -0.34 * _scale, 0.0)
		_halo.scale = Vector3.ONE * _scale
