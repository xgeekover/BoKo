class_name EntityView
extends Node3D
## 퍼즐 오브젝트 하나(ARCHITECTURE §7.2 Entities — DATA_MODEL §6.4 오브젝트 13종). P3-C 단계 2.
## 상태가 바뀌는 엔티티는 개별 노드(PERFORMANCE_PLAN MM-3). 상태 없는 수집형(gem·coin·key·package·fuel_cell)도 v1은 개별 노드 —
## 엔티티 ≤ 128(§5.1 최악)이라 노드 수 예산 안. 결과는 BoardSimulation이 이미 정했으므로 이 노드는 보여 주기만 한다(D-005).
## 상태 → 모습: switch off/on(손잡이 기울기) · door closed/open(문짝 돌기) · bridge retracted/extended(접힘/펼침) ·
## conveyor on/off·device off/on(등 밝기) · npc idle/served(리그 동작) · timed_platform solid/gone(구름 부풂/흩어짐 0.25 s — UI_UX_SPEC §6.15) ·
## (P4-W) npc 겉모습 = rig_factory.create_npc(params.npc_id) — 팩토리에 건 월드 NPC 겉모습 표(world.json `npcs[]` rig·appearance 몸 색·액세서리 —
##   RigFactory.set_npc_looks)를 따른다. 표가 없거나 그 NPC가 없으면 예전처럼 NPC_RIG_KEY 기본 모습 ·
## 수집형 present → 집으면(collected) 위로 떠오르며 작아져 사라짐.
## 시간: 상태 바꾸기 트윈은 BoardPresenter가 준 Tween 안에 넣는다(한 명령 = Tween 하나, LIM-T6 안 — BoardPresenter 계획표).
## (P3-J — 움직임 줄이기 reduce_motion, UX-R20·UI_UX_SPEC §6.15·§7.7 · R-β B6) 구름 부풂·흩어짐 = 박자 시작에 즉시 바뀜, 상태 튐(1.15배)·
##   등 맥박(1.4배)·반응 튐(1.12배) 없음, 수집 = 떠오르지 않고 박자 끝에 사라짐. 소개 반짝임 = 크기 튐 대신 고정 테두리 강조(tween_highlight).

const COLLECTIBLES: Array[StringName] = [&"gem", &"coin", &"key", &"package", &"fuel_cell"]
const LEVER_OFF_DEG: float = -30.0
const LEVER_ON_DEG: float = 30.0
const DOOR_OPEN_DEG: float = -100.0
const GONE_SCALE: float = 0.05
const NPC_RIG_KEY: String = "core.rig.npc_basic"     # 겉모습 표에 없는 NPC(= RigFactory.NPC_RIG_KEY)
## 오브젝트 13종 — 이 노드가 모습을 만드는 메커닉(DATA_MODEL §6.4). 그 밖 = 자리만 보이는 대체 모습(모듈 메커닉은 v1 없음)
const KNOWN_TYPES: Array[StringName] = [&"gem", &"coin", &"key", &"package", &"switch", &"door", &"bridge", &"npc", &"obstacle",
		&"conveyor", &"device", &"fuel_cell", &"timed_platform"]
## 자산 키 표(core/data/assets/asset_keys.json)의 `core.visual.*` 원천이 이 스크립트인 오브젝트(메시 생성기가 아니라 리그로 그림 — npc) —
## P3-G 단계 3 CR-B3(메모 N-G07)
const SCRIPT_PATH: String = "res://presentation/puzzle/entity_view.gd"

## 움직임 줄이기(BoardPresenter.set_reduce_motion이 넣는다)
var reduce_motion: bool = false
var entity_id: String = ""
var entity_type: StringName = &""
var cell: Vector2i = Vector2i.ZERO
var state: StringName = &""
var collected: bool = false

var _body: Node3D = null             # 모습 전체(수집·흩어짐 크기 조절)
var _moving: Node3D = null           # 상태로 움직이는 부품(손잡이·문짝·다리)
var _lamp: MeshInstance3D = null     # device·conveyor 등
var _rig: CharacterRig = null        # npc
var _lamp_on: StandardMaterial3D = null
var _lamp_off: StandardMaterial3D = null
var _ring: MeshInstance3D = null     # 고정 테두리 강조(움직임 줄이기 소개 반짝임 — tween_highlight)


## entity = 스냅숏 엔티티 사전 또는 스테이지 배치(id·type·cell·state·params) — cell은 Vector2i 또는 [x, z]
func setup(entity: Dictionary, library: ProceduralAssetLibrary, rig_factory: RigFactory = null) -> void:
	entity_id = String(entity.get("id", ""))
	entity_type = StringName(String(entity.get("type", "")))
	cell = cell_of(entity.get("cell", Vector2i.ZERO))
	name = "Entity_%s" % entity_id.validate_node_name()
	var params: Dictionary = entity.get("params", {}) if entity.get("params", null) is Dictionary else {}
	_body = Node3D.new()
	_body.name = "Body"
	add_child(_body)
	_lamp_on = _flat_material(LowPolyPuzzle.DEVICE_LAMP, true)
	_lamp_off = _flat_material(LowPolyPuzzle.DEVICE_LAMP.darkened(0.6), false)
	var primary: StringName = primary_generator(entity_type, params)
	match entity_type:
		&"gem", &"coin", &"key", &"package", &"fuel_cell":
			_mesh(_body, library, primary)
		&"switch":
			_mesh(_body, library, primary)
			_moving = Node3D.new()
			_moving.position = Vector3(0.0, 0.09, 0.0)
			_body.add_child(_moving)
			_mesh(_moving, library, &"piece_lever")
		&"door":
			_mesh(_body, library, primary)
			_moving = Node3D.new()
			_moving.position = Vector3(-0.35, 0.0, 0.0)
			_body.add_child(_moving)
			_mesh(_moving, library, &"piece_door_panel")
		&"bridge":
			_moving = Node3D.new()
			_body.add_child(_moving)
			_mesh(_moving, library, primary)
			if String(params.get("orientation", "NS")) == "EW":
				_moving.rotation.y = PI * 0.5
		&"npc":
			if rig_factory != null:
				_rig = rig_factory.create_npc(StringName(String(params.get("npc_id", ""))))
				_rig.rotation.y = PI          # 보코 쪽(남쪽 카메라)을 본다
				_body.add_child(_rig)
		&"obstacle":
			if String(params.get("variant", "rock")) == "crate":
				_mesh(_body, library, &"piece_crate")
			else:
				var rock: MeshInstance3D = _mesh(_body, library, primary)
				rock.scale = Vector3(0.42, 0.42, 0.42)
		&"conveyor":
			var belt: MeshInstance3D = _mesh(_body, library, primary)
			belt.rotation.y = ActorView.facing_yaw(String(params.get("dir", "N")))
			_lamp = _mesh(_body, library, &"piece_device_lamp")
			_lamp.position = Vector3(0.38, 0.06, 0.38)
			_lamp.scale = Vector3(0.5, 0.5, 0.5)
		&"device":
			_mesh(_body, library, primary)
			_lamp = _mesh(_body, library, &"piece_device_lamp")
			_lamp.position = Vector3(0.0, 0.56, 0.0)
		&"timed_platform":
			var cloud: MeshInstance3D = _mesh(_body, library, primary)
			cloud.scale = Vector3(0.42, 0.28, 0.42)
			cloud.position = Vector3(0.0, -0.34, 0.0)
		_:
			_mesh(_body, library, &"piece_package")    # 모르는 종류(모듈 메커닉은 v1 없음) — 자리만 보이게
	apply_state(StringName(String(entity.get("state", _default_state()))), bool(entity.get("collected", false)))


## 그 종류의 대표 메시 생성기(ProceduralAssetLibrary — 모습의 몸통). 리그로 그리는 npc·모르는 종류 = &"".
## 자산 키 `core.visual.<type>`의 source = "procedural:" + 이것(CR-B3 — 시험이 두 표를 대조한다). params는 obstacle variant만 본다(기본 rock)
static func primary_generator(type: StringName, params: Dictionary = {}) -> StringName:
	match type:
		&"gem", &"coin", &"key", &"package", &"fuel_cell", &"switch", &"device", &"conveyor":
			return StringName("piece_" + String(type))
		&"door":
			return &"piece_door_frame"
		&"bridge":
			return &"bridge"
		&"obstacle":
			return &"piece_crate" if String(params.get("variant", "rock")) == "crate" else &"rock_large"
		&"timed_platform":
			return &"cloud"
	return &""


## 즉시 배치(sync_to·처음) — 애니메이션 없음
func apply_state(new_state: StringName, is_collected: bool) -> void:
	state = new_state
	collected = is_collected
	_body.scale = Vector3.ONE
	_body.position = Vector3.ZERO
	visible = true
	if COLLECTIBLES.has(entity_type) and collected:
		visible = false
		return
	match entity_type:
		&"switch":
			_moving.rotation.z = deg_to_rad(LEVER_ON_DEG if state == &"on" else LEVER_OFF_DEG)
		&"door":
			_moving.rotation.y = deg_to_rad(DOOR_OPEN_DEG) if state == &"open" else 0.0
		&"bridge":
			_moving.scale = Vector3.ONE if state == &"extended" else Vector3(1.0, 1.0, GONE_SCALE)
			_moving.visible = state == &"extended"
		&"conveyor":
			_lamp.material_override = _lamp_on if state != &"off" else _lamp_off
		&"device":
			_lamp.material_override = _lamp_on if state == &"on" else _lamp_off
		&"timed_platform":
			_body.scale = Vector3.ONE if state != &"gone" else Vector3.ONE * GONE_SCALE
			_body.visible = state != &"gone"


## 상태 바꾸기 애니메이션을 tw 안(평행 모드)에 delay부터 duration 동안 넣는다. 끝 모습 = apply_state(new_state)와 같다
func tween_state(tw: Tween, delay: float, duration: float, new_state: StringName) -> void:
	var old: StringName = state
	state = new_state
	if reduce_motion and entity_type == &"timed_platform":
		tw.tween_callback(apply_state.bind(new_state, collected)).set_delay(delay)   # 즉시 바뀜(§6.15 — 깜빡임·부풂 없음)
		return
	match entity_type:
		&"switch":
			tw.tween_property(_moving, "rotation:z", deg_to_rad(LEVER_ON_DEG if new_state == &"on" else LEVER_OFF_DEG), duration) \
					.from(_moving.rotation.z).set_delay(delay)
		&"door":
			tw.tween_property(_moving, "rotation:y", deg_to_rad(DOOR_OPEN_DEG) if new_state == &"open" else 0.0, duration) \
					.from(_moving.rotation.y).set_delay(delay)
		&"bridge":
			var ext: bool = new_state == &"extended"
			tw.tween_callback(_set_visible.bind(_moving, true)).set_delay(delay)
			tw.tween_property(_moving, "scale", Vector3.ONE if ext else Vector3(1.0, 1.0, GONE_SCALE), duration) \
					.from(Vector3(1.0, 1.0, GONE_SCALE) if ext else Vector3.ONE).set_delay(delay)
			if not ext:
				tw.tween_callback(_set_visible.bind(_moving, false)).set_delay(delay + duration)
		&"conveyor", &"device":
			var on: bool = new_state == &"on"
			tw.tween_callback(_set_material.bind(_lamp, _lamp_on if on else _lamp_off)).set_delay(delay)
			if not reduce_motion:
				tw.tween_property(_lamp, "scale", _lamp.scale, duration).from(_lamp.scale * 1.4).set_delay(delay)
		&"npc":
			if _rig != null and new_state == &"served":
				tw.tween_callback(_rig.play_state.bind(&"success", {})).set_delay(delay)
		&"timed_platform":
			var solid: bool = new_state != &"gone"
			tw.tween_callback(_set_visible.bind(_body, true)).set_delay(delay)
			tw.tween_property(_body, "scale", Vector3.ONE if solid else Vector3.ONE * GONE_SCALE, duration) \
					.from(Vector3.ONE * GONE_SCALE if solid else Vector3.ONE * 1.15).set_delay(delay)
			if not solid:
				tw.tween_callback(_set_visible.bind(_body, false)).set_delay(delay + duration)
		_:
			if old != new_state and not reduce_motion:
				tw.tween_property(_body, "scale", Vector3.ONE, duration).from(Vector3.ONE * 1.15).set_delay(delay)


## 수집(item_collected): 위로 떠오르며 작아져 사라진다
func tween_collect(tw: Tween, delay: float, duration: float) -> void:
	collected = true
	if reduce_motion:
		tw.tween_callback(_set_visible.bind(self, false)).set_delay(delay + duration)
		return
	tw.tween_property(_body, "position", Vector3(0.0, 0.5, 0.0), duration).from(Vector3.ZERO).set_delay(delay)
	tw.tween_property(_body, "scale", Vector3.ONE * GONE_SCALE, duration).from(Vector3.ONE).set_delay(delay)
	tw.tween_callback(_set_visible.bind(self, false)).set_delay(delay + duration)


## NPC 말하기·받기 등 반응(리그 interact) — NPC가 아니면 살짝 튐
func tween_react(tw: Tween, delay: float, duration: float) -> void:
	if _rig != null:
		tw.tween_callback(_rig.play_state.bind(&"interact", {})).set_delay(delay)
		return
	if reduce_motion:
		return
	tw.tween_property(_body, "scale", Vector3.ONE, duration).from(Vector3.ONE * 1.12).set_delay(delay)


## 고정 테두리 강조(움직임 줄이기의 소개 반짝임 — §7.7 "크기 튐 없이 같은 시간 동안"): delay부터 duration 동안 발밑 고리를 켠다
func tween_highlight(tw: Tween, delay: float, duration: float) -> void:
	var ring: MeshInstance3D = highlight_ring()
	tw.tween_callback(_set_visible.bind(ring, true)).set_delay(delay)
	tw.tween_callback(_set_visible.bind(ring, false)).set_delay(delay + duration)


## 발밑 강조 고리(처음 부를 때 만든다 — 꺼진 채)
func highlight_ring() -> MeshInstance3D:
	if _ring == null:
		_ring = make_ring()
		add_child(_ring)
	return _ring


## 칸 둘레 고리 메시(빛나는 노랑, 그림자·조명 없음) — 깃발 강조도 같은 모양(BoardPresenter)
static func make_ring() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "HighlightRing"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.40
	torus.outer_radius = 0.48
	torus.rings = 24
	torus.ring_segments = 6
	mi.mesh = torus
	mi.scale = Vector3(1.0, 0.25, 1.0)
	mi.position = Vector3(0.0, 0.04, 0.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("#FFE066")
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	return mi


func get_rig() -> CharacterRig:
	return _rig


func _default_state() -> String:
	match entity_type:
		&"switch", &"device":
			return "off"
		&"door":
			return "closed"
		&"bridge":
			return "retracted"
		&"npc":
			return "idle"
		&"conveyor":
			return "on"
		&"timed_platform":
			return "solid"
	return "present"


func _mesh(parent: Node3D, library: ProceduralAssetLibrary, generator: StringName) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = String(generator)
	mi.mesh = library.build_mesh(generator)
	parent.add_child(mi)
	return mi


static func cell_of(v: Variant) -> Vector2i:
	if v is Vector2i:
		return v
	if v is Array and (v as Array).size() == 2:
		return Vector2i(int((v as Array)[0]), int((v as Array)[1]))
	return Vector2i.ZERO


static func _set_visible(node: Node3D, on: bool) -> void:
	if is_instance_valid(node):
		node.visible = on


static func _set_material(mi: MeshInstance3D, mat: Material) -> void:
	if is_instance_valid(mi):
		mi.material_override = mat


static func _flat_material(color: Color, bright: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if bright else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	return m
