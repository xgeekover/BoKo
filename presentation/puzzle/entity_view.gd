class_name EntityView
extends Node3D
## 퍼즐 오브젝트 하나(ARCHITECTURE §7.2 Entities — DATA_MODEL §6.4 오브젝트 13종). P3-C 단계 2.
## 상태가 바뀌는 엔티티는 개별 노드(PERFORMANCE_PLAN MM-3). 상태 없는 수집형(gem·coin·key·package·fuel_cell)도 v1은 개별 노드 —
## 엔티티 ≤ 128(§5.1 최악)이라 노드 수 예산 안. 결과는 BoardSimulation이 이미 정했으므로 이 노드는 보여 주기만 한다(D-005).
## 상태 → 모습: switch off/on(손잡이 기울기) · door closed/open(문짝 돌기) · bridge retracted/extended(접힘/펼침) ·
## conveyor on/off·device off/on(등 밝기 + **모양** — (P5-I0 CR-C4-7, UI_UX_SPEC §8 색만으로 구분 금지) 켜짐 = 등이 솟고 커지며 둘레 빛 고리,
##   꺼짐 = 등이 몸 속으로 내려앉은 납작한 단추, 고리 없음 — 흑백에서도 갈린다) · npc idle/served(리그 동작) · timed_platform solid/gone(구름 부풂/흩어짐 0.25 s — UI_UX_SPEC §6.15) ·
## (P4-W) npc 겉모습 = rig_factory.create_npc(params.npc_id) — 팩토리에 건 월드 NPC 겉모습 표(world.json `npcs[]` rig·appearance 몸 색·액세서리 —
##   RigFactory.set_npc_looks)를 따른다. 표가 없거나 그 NPC가 없으면 예전처럼 NPC_RIG_KEY 기본 모습 ·
## 수집형 present → 집으면(collected) 위로 떠오르며 작아져 사라짐. **(P4-FP CR-FH-1 — Queen D-088) 보석**은 둥지(덤불·받침대 — P4-FH RB-14 ·
##   GAME_DESIGN R2-013)에 박힌 결정 + 손 말풍선이라, 주우면 **결정과 손 말풍선(들어 올리는 몫 `GemLift`)만** 날아가고 둥지(`piece_gem`)는 칸에 남는다.
##   생성기(LowPolyPuzzle.piece_gem — FH)는 한 메시라 여기서 생성기가 넣은 차례로 나눈다(gem_parts — 날아가는 몫 · 둥지) —
##   나눌 수 없으면(생성기가 바뀜) 예전처럼 통째로(시험 test_fp_gem_collect가 잡는다).
## 시간: 상태 바꾸기 트윈은 BoardPresenter가 준 Tween 안에 넣는다(한 명령 = Tween 하나, LIM-T6 안 — BoardPresenter 계획표).
## (P3-J — 움직임 줄이기 reduce_motion, UX-R20·UI_UX_SPEC §6.15·§7.7 · R-β B6) 구름 부풂·흩어짐 = 박자 시작에 즉시 바뀜, 상태 튐(1.15배)·
##   등 맥박(1.4배)·반응 튐(1.12배) 없음, 수집 = 떠오르지 않고 박자 끝에 사라짐. 소개 반짝임 = 크기 튐 대신 고정 테두리 강조(tween_highlight).
## (P5-P — 안개 UI_UX_SPEC §6.16 · D-096 Q-S4) set_fog_hidden(true) = 안개 칸의 엔티티는 그리지 않는다(이 노드 통째 — 리그·부품·강조 고리까지).
##   상태·수집 값과 따로 든다: 상태 바꾸기·수집은 숨긴 동안에도 그대로 적용되고(보이지 않을 뿐), 안개가 걷히면 그때 상태 그대로 보인다.
##   보임 = 안개 아님 ∧ (수집형이면 아직 안 주움 — 보석은 둥지가 남으므로 늘 참).
## (P6-AR — GAME_DESIGN §4.2.3 CR-FH-5) 코인 = 바닥에 붙은 납작한 원판(LowPolyPuzzle.piece_coin)이 "Spin" 노드 아래에서 y축으로 천천히 돈다
##   (COIN_SPIN_RAD_S — 4초에 한 바퀴쯤, 깜빡임 없음). 움직임 줄이기 = 돌지 않고 제자리(reduce_motion 설정이 각도를 0으로). 줍기 연출은 예전 그대로(_body).
## (P8-H — UI_UX_SPEC §6.15 "곧 사라짐 = 발판이 엷어지고") 구름 발판의 모습 셋 = 두툼한 구름 하나(있음) · **작은 뭉치 셋으로 갈라진 구름**(지금은 있고 다음
##   박자에 없음 — vanish_soon) · 없음(그리지 않음). 엷어짐은 투명 재질이 아니라 **모양**(같은 MeshInstance의 메시만 바꿈 — 정점 수도 같다)이다: 재질 ·
##   셰이더 · draw call이 늘지 않고, 색을 못 봐도 갈린다(후보 그림 비교 = PHASE8_NOTES_H 3절). 언제 갈라지는지는 BoardPresenter가 박자로 정한다.
## (D-193 검토) 접힌 다리 = 다리가 놓일 자리: 점선 테두리 + 비쳐 보이는 널판(BridgeGhost). 전에는 아무것도 그리지 않아 스위치의 연결 표시가 빈 하늘을 가리켰다.
##   비치고 끊긴 선이라 디딜 수 있는 타일 · 구름 발판과 갈린다. 펼치면 사라진다.

const COLLECTIBLES: Array[StringName] = [&"gem", &"coin", &"key", &"package", &"fuel_cell"]
const LEVER_OFF_DEG: float = -30.0
const LEVER_ON_DEG: float = 30.0
## (D-193) 발밑 그늘 반지름(BoardPresenter가 MultiMesh 하나로 그린다)
const BLOBS: Dictionary = {&"gem": 0.42, &"coin": 0.27, &"key": 0.27, &"package": 0.33, &"fuel_cell": 0.25, &"switch": 0.38, &"door": 0.48,
		&"obstacle": 0.48, &"device": 0.44}
const DOOR_OPEN_DEG: float = -100.0
const GONE_SCALE: float = 0.05
## (P8-H) 곧 사라질 구름: 구름 메시의 봉우리 수(LowPolyProps.cloud — LowPolySky.puff_cluster) · 갈라진 뭉치 하나의 폭(구름 폭에 대해 — 셋이 떨어지려면 < 1/3)
const CLOUD_BLOBS: int = 4
const CLOUD_THIN_PUFF: float = 0.295
## (D-193) 구름 발판의 크기와 자리: 칸을 거의 채우고 봉우리가 살짝 솟는다(보코 발이 폭신하게 묻힌다)
const CLOUD_SCALE: Vector3 = Vector3(0.53, 0.46, 1.0)
const CLOUD_AT: Vector3 = Vector3(0.0, -0.15, 0.0)
## (P5-I0 CR-C4-7) 장치·컨베이어 등 모양: 종류 → {on: [자리, 크기], off: [자리, 크기], ring: 빛 고리 바깥 반지름}. 자리·크기 = 등 노드(_lamp)
const LAMP_SHAPES: Dictionary = {
	&"device": {"on": [Vector3(0.0, 0.56, 0.0), Vector3(1.4, 1.4, 1.4)], "off": [Vector3(0.0, 0.55, 0.0), Vector3(1.0, 0.35, 1.0)],
			"ring": 0.25},
	&"conveyor": {"on": [Vector3(0.38, 0.06, 0.38), Vector3(0.65, 0.65, 0.65)], "off": [Vector3(0.38, 0.03, 0.38), Vector3(0.5, 0.2, 0.5)],
			"ring": 0.13},
}
const NPC_RIG_KEY: String = "core.rig.npc_basic"     # 겉모습 표에 없는 NPC(= RigFactory.NPC_RIG_KEY)
## 오브젝트 13종 — 이 노드가 모습을 만드는 메커닉(DATA_MODEL §6.4). 그 밖 = 자리만 보이는 대체 모습(모듈 메커닉은 v1 없음)
const KNOWN_TYPES: Array[StringName] = [&"gem", &"coin", &"key", &"package", &"switch", &"door", &"bridge", &"npc", &"obstacle",
		&"conveyor", &"device", &"fuel_cell", &"timed_platform"]
## 자산 키 표(core/data/assets/asset_keys.json)의 `core.visual.*` 원천이 이 스크립트인 오브젝트(메시 생성기가 아니라 리그로 그림 — npc) —
## P3-G 단계 3 CR-B3(메모 N-G07)
const SCRIPT_PATH: String = "res://presentation/puzzle/entity_view.gd"
## (P6-AR) 코인 원판 회전(rad/s)과 돌림 노드 이름
const COIN_SPIN_RAD_S: float = 1.6
const COIN_SPIN_NODE: String = "Spin"

static var _ghost_mesh: ArrayMesh = null       # 접힌 다리의 자리(모두 한 메시를 쓴다)

## 움직임 줄이기(BoardPresenter.set_reduce_motion이 넣는다) — (P6-AR) 코인 회전도 멈춘다
var reduce_motion: bool = false:
	set = _set_reduce_motion
## (P5-P) 안개 칸에 있어 그리지 않는 중(BoardPresenter가 set_fog_hidden으로 넣는다)
var fog_hidden: bool = false
var entity_id: String = ""
var entity_type: StringName = &""
var cell: Vector2i = Vector2i.ZERO
var npc_id: StringName = &""         # (P8-M) npc만: 배치 params.npc_id — 보드 위 말풍선이 이름 · 얼굴을 찾는다
var state: StringName = &""
var collected: bool = false
## (P8-H) 구름 발판: 지금은 있고 다음 박자에 없다(BoardPresenter가 박자마다 넣는다 — 다른 종류는 언제나 false)
var vanish_soon: bool = false

var _body: Node3D = null             # 모습 전체(수집·흩어짐 크기 조절)
var _moving: Node3D = null           # 상태로 움직이는 부품(손잡이·문짝·다리)
var _lamp: MeshInstance3D = null     # device·conveyor 등
var _rig: CharacterRig = null        # npc
var _lamp_on: StandardMaterial3D = null
var _lamp_off: StandardMaterial3D = null
var _lamp_ring: MeshInstance3D = null  # (P5-I0 CR-C4-7) 켜짐 빛 고리(장치·컨베이어) — 꺼짐이면 숨김
var _ring: MeshInstance3D = null     # 고정 테두리 강조(움직임 줄이기 소개 반짝임 — tween_highlight)
var _lift: Node3D = null             # (CR-FH-1) 보석의 들어 올리는 몫(결정 + 손 말풍선) — 주우면 이것만 날아간다. 없으면 통째
var _spin: Node3D = null             # (P6-AR) 코인 원판 돌림 노드(코인만)
var _ghost: MeshInstance3D = null    # (D-193 검토) 접힌 다리의 자리(다리만)
var _cloud: MeshInstance3D = null    # (P8-H) 구름 발판 메시(두툼 ↔ 갈라짐을 바꿔 끼운다)
var _cloud_thick: ArrayMesh = null
var _cloud_thin: ArrayMesh = null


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
	_lamp_on = _flat_material(Color.WHITE, true)
	_lamp_on.vertex_color_use_as_albedo = true                      # 빛깔은 등 메시의 정점 색(밑 주황 → 꼭대기 흰빛)
	_lamp_on.vertex_color_is_srgb = true
	_lamp_off = _flat_material(LowPolyPuzzle.DEVICE_LAMP_OFF, false)
	var primary: StringName = primary_generator(entity_type, params)
	match entity_type:
		&"gem":
			_build_gem(library, primary)
		&"coin":
			_spin = Node3D.new()
			_spin.name = COIN_SPIN_NODE
			_body.add_child(_spin)
			_mesh(_spin, library, primary)
			set_process(not reduce_motion)
		&"key", &"package", &"fuel_cell":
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
			_ghost = make_bridge_ghost()
			_body.add_child(_ghost)
			if String(params.get("orientation", "NS")) == "EW":
				_moving.rotation.y = PI * 0.5
				_ghost.rotation.y = PI * 0.5
		&"npc":
			npc_id = StringName(String(params.get("npc_id", "")))
			if rig_factory != null:
				_rig = rig_factory.create_npc(npc_id)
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
			_lamp_ring = _make_lamp_ring(float((LAMP_SHAPES[&"conveyor"] as Dictionary)["ring"]))
			_body.add_child(_lamp_ring)
		&"device":
			_mesh(_body, library, primary)
			_lamp = _mesh(_body, library, &"piece_device_lamp")
			_lamp_ring = _make_lamp_ring(float((LAMP_SHAPES[&"device"] as Dictionary)["ring"]))
			_body.add_child(_lamp_ring)
		&"timed_platform":
			_cloud = _mesh(_body, library, primary)
			_cloud.scale = CLOUD_SCALE
			_cloud.position = CLOUD_AT
			_cloud_thick = _cloud.mesh as ArrayMesh
			_cloud_thin = thin_cloud_mesh(_cloud_thick)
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
	visible = not fog_hidden
	if _lift != null:                                       # (CR-FH-1) 보석: 둥지는 늘 · 결정·말풍선은 줍기 전에만
		_lift.position = Vector3.ZERO
		_lift.scale = Vector3.ONE
		_lift.visible = not collected
		return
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
			_ghost.visible = not _moving.visible
		&"conveyor":
			_set_lamp(state != &"off")
		&"device":
			_set_lamp(state == &"on")
		&"timed_platform":
			_body.scale = Vector3.ONE if state != &"gone" else Vector3.ONE * GONE_SCALE
			_body.visible = state != &"gone"
			_show_cloud(vanish_soon)


## (P8-H) 구름 발판의 "곧 사라짐"을 즉시 넣는다(처음 자리·sync_to — 애니메이션 없음). 구름이 아니면 아무것도 안 함
func set_vanish_soon(on: bool) -> void:
	if entity_type != &"timed_platform":
		return
	vanish_soon = on
	_show_cloud(on)


## (P8-H) 있던 구름이 갈라진다(또는 도로 뭉친다) — tw 안에서 delay부터 duration 동안: 앞 반 = 줄어듦, 가운데 = 메시 바꿈, 뒤 반 = 제 크기로.
## 움직임 줄이기 = delay에 즉시. 이 명령에서 막 생기는 구름에는 부르지 않는다(tween_state가 vanish_soon대로 끼운다)
func tween_vanish_soon(tw: Tween, delay: float, duration: float, on: bool) -> void:
	if entity_type != &"timed_platform" or state == &"gone":
		return
	vanish_soon = on
	if reduce_motion:
		tw.tween_callback(_show_cloud.bind(on)).set_delay(delay)
		return
	var half: float = duration * 0.5
	tw.tween_property(_body, "scale", Vector3.ONE * 0.8, half).from(Vector3.ONE).set_delay(delay)
	tw.tween_callback(_show_cloud.bind(on)).set_delay(delay + half)
	tw.tween_property(_body, "scale", Vector3.ONE, half).from(Vector3.ONE * 0.85).set_delay(delay + half)


## (P8-H — 시험·진단) 지금 그려진 구름 모습: &"thick" | &"thin" | &"none"(구름 발판이 아니면 &"")
func cloud_drawn() -> StringName:
	if _cloud == null:
		return &""
	if not _body.visible:
		return &"none"
	return &"thin" if _cloud.mesh == _cloud_thin else &"thick"


func _show_cloud(thin: bool) -> void:
	_cloud.mesh = _cloud_thin if thin else _cloud_thick


## (P8-H) 갈라진 구름 = 구름 메시의 봉우리(CLOUD_BLOBS개, x를 따라 늘어선다)를 줄여 **서로 떨어진 뭉치 셋**으로 모은 것(가운데 둘은 한 뭉치 — 같은 재질 ·
## 같은 정점 수). 봉우리로 나눌 수 없으면(생성기가 바뀜) 통째로 줄인다. 같은 메시(라이브러리 캐시)는 한 번만 만든다(메시 메타 — gem_parts와 같은 꼴)
static func thin_cloud_mesh(mesh: ArrayMesh) -> ArrayMesh:
	if mesh == null or mesh.get_surface_count() != 1:
		return mesh
	if mesh.has_meta(&"cloud_thin"):
		return mesh.get_meta(&"cloud_thin")
	var arrays: Array = mesh.surface_get_arrays(0)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var split: bool = arrays[Mesh.ARRAY_INDEX] == null and pos.size() % (CLOUD_BLOBS * 3) == 0
	var blobs: int = CLOUD_BLOBS if split else 1
	var n: int = int(float(pos.size()) / float(blobs))
	var box: AABB = mesh.get_aabb()
	var puff: float = box.size.x * 0.5 * CLOUD_THIN_PUFF                               # 뭉치 하나의 반폭
	for b: int in range(blobs):
		var center := Vector3.ZERO
		var half: float = 0.01
		for i: int in range(n):
			center += pos[b * n + i]
		center /= float(maxi(1, n))
		for i: int in range(n):
			half = maxf(half, absf(pos[b * n + i].x - center.x))
		var shrink := Vector3(minf(1.0, puff / half), 0.66, 0.80)                      # 옆으로만 많이 줄인다 — 셋으로 갈라져도 디딜 만한 크기
		var group: float = 0.0 if b == 1 or b == 2 or blobs == 1 else (-1.0 if b == 0 else 1.0)
		var at := Vector3(box.get_center().x + group * box.size.x * 0.5 * (1.0 - CLOUD_THIN_PUFF), center.y, center.z)
		for i: int in range(n):
			pos[b * n + i] = at + (pos[b * n + i] - center) * shrink
	arrays[Mesh.ARRAY_VERTEX] = pos
	var thin := ArrayMesh.new()
	thin.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	thin.surface_set_material(0, mesh.surface_get_material(0))
	mesh.set_meta(&"cloud_thin", thin)
	return thin


## (P5-P) 안개로 숨기기·드러내기 — 즉시(경계의 0.2 s 엷어짐은 타일 몫 — BoardPresenter). 상태·수집 값은 그대로
func set_fog_hidden(on: bool) -> void:
	fog_hidden = on
	visible = not on and not (COLLECTIBLES.has(entity_type) and collected and _lift == null)


## (D-193) 지금 그릴 발밑 그늘의 반지름(m — 0 = 없음): 안개에 숨었거나 주웠으면 없다. 구름 · 다리는 구멍 위에 떠 있고, NPC는 리그가 제 그늘을 가진다
func blob_radius() -> float:
	if not visible:
		return 0.0
	return float(BLOBS.get(entity_type, 0.0))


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
			tw.tween_callback(_set_visible.bind(_ghost, not ext)).set_delay(delay if ext else delay + duration)
			tw.tween_property(_moving, "scale", Vector3.ONE if ext else Vector3(1.0, 1.0, GONE_SCALE), duration) \
					.from(Vector3(1.0, 1.0, GONE_SCALE) if ext else Vector3.ONE).set_delay(delay)
			if not ext:
				tw.tween_callback(_set_visible.bind(_moving, false)).set_delay(delay + duration)
		&"conveyor", &"device":
			var on: bool = new_state != &"off" if entity_type == &"conveyor" else new_state == &"on"
			var shape: Array = lamp_shape(entity_type, on)
			tw.tween_callback(_set_material.bind(_lamp, _lamp_on if on else _lamp_off)).set_delay(delay)
			tw.tween_callback(_set_visible.bind(_lamp_ring, on)).set_delay(delay)
			if reduce_motion:
				tw.tween_callback(_place_lamp.bind(shape)).set_delay(delay)        # 즉시 끝 모양(맥박·움직임 없음)
			else:
				tw.tween_property(_lamp, "position", shape[0] as Vector3, duration).from(_lamp.position).set_delay(delay)
				tw.tween_property(_lamp, "scale", shape[1] as Vector3, duration).from((shape[1] as Vector3) * 1.4 if on else _lamp.scale) \
						.set_delay(delay)
		&"npc":
			if _rig != null and new_state == &"served":
				tw.tween_callback(_rig.play_state.bind(&"success", {})).set_delay(delay)
		&"timed_platform":
			var solid: bool = new_state != &"gone"
			tw.tween_callback(_set_visible.bind(_body, true)).set_delay(delay)
			if solid:
				tw.tween_callback(_show_cloud.bind(vanish_soon)).set_delay(delay)                  # (P8-H) 한 박자만 있는 구름은 갈라진 채로 생긴다
			tw.tween_property(_body, "scale", Vector3.ONE if solid else Vector3.ONE * GONE_SCALE, duration) \
					.from(Vector3.ONE * GONE_SCALE if solid else Vector3.ONE * 1.15).set_delay(delay)
			if not solid:
				tw.tween_callback(_set_visible.bind(_body, false)).set_delay(delay + duration)
		_:
			if old != new_state and not reduce_motion:
				tw.tween_property(_body, "scale", Vector3.ONE, duration).from(Vector3.ONE * 1.15).set_delay(delay)


## (P6-AR) 코인 원판 회전(움직임 줄이기면 불리지 않는다)
func _process(delta: float) -> void:
	if _spin == null or reduce_motion:
		set_process(false)
		return
	_spin.rotation.y = fposmod(_spin.rotation.y + delta * COIN_SPIN_RAD_S, TAU)


## (P6-AR) 코인 돌림 노드(코인이 아니면 null — 시험·진단)
func get_spin_node() -> Node3D:
	return _spin


func _set_reduce_motion(on: bool) -> void:
	reduce_motion = on
	if _spin != null:
		if on:
			_spin.rotation = Vector3.ZERO
		set_process(not on)


## 수집(item_collected): 위로 떠오르며 작아져 사라진다
func tween_collect(tw: Tween, delay: float, duration: float) -> void:
	collected = true
	var part: Node3D = _lift if _lift != null else _body     # (CR-FH-1) 보석 = 결정·말풍선만, 둥지는 남는다
	var gone: Node3D = _lift if _lift != null else self
	if reduce_motion:
		tw.tween_callback(_set_visible.bind(gone, false)).set_delay(delay + duration)
		return
	tw.tween_property(part, "position", Vector3(0.0, 0.5, 0.0), duration).from(Vector3.ZERO).set_delay(delay)
	tw.tween_property(part, "scale", Vector3.ONE * GONE_SCALE, duration).from(Vector3.ONE).set_delay(delay)
	tw.tween_callback(_set_visible.bind(gone, false)).set_delay(delay + duration)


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


## (D-193 검토) 접힌 다리의 자리 그림(칸 윗면에 납작하게): 비치는 널판 넷 + 점선 테두리(흰 줄 · 잉크 테 — 낮 하늘 · 밤하늘 어디서나 읽힌다)
static func make_bridge_ghost() -> MeshInstance3D:
	if _ghost_mesh == null:
		var b := LowPolyMeshBuilder.new()
		b.color = Color(LowPolyPalette.new().wood(), 0.46)
		for i: int in range(4):
			_flat_quad(b, Vector2(0.0, -0.375 + 0.25 * float(i)), Vector2(0.78, 0.17), 0.0)
		for layer: int in range(2):
			b.color = Color("#1E2A3B", 0.85) if layer == 0 else Color(1.0, 1.0, 1.0, 0.95)
			var wide: float = 0.10 if layer == 0 else 0.05
			var more: float = 0.05 if layer == 0 else 0.0
			for s: float in [-1.0, 1.0]:
				for k: float in [-0.35, 0.0, 0.35]:
					_flat_quad(b, Vector2(0.44 * s, k), Vector2(wide, 0.18 + more), 0.002 + 0.002 * float(layer))
				for k2: float in [-0.22, 0.22]:
					_flat_quad(b, Vector2(k2, 0.46 * s), Vector2(0.18 + more, wide), 0.002 + 0.002 * float(layer))
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		_ghost_mesh = b.commit(m)
	var mi := MeshInstance3D.new()
	mi.name = "BridgeGhost"
	mi.mesh = _ghost_mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


static func _flat_quad(b: LowPolyMeshBuilder, at: Vector2, size: Vector2, y: float) -> void:
	var h: Vector2 = size * 0.5
	b.add_quad_facing([Vector3(at.x - h.x, y, at.y - h.y), Vector3(at.x + h.x, y, at.y - h.y), Vector3(at.x + h.x, y, at.y + h.y),
			Vector3(at.x - h.x, y, at.y + h.y)], Vector3.UP)


## 접힌 다리의 자리가 보이는가(다리가 아니면 false — 시험·진단)
func is_bridge_ghost_shown() -> bool:
	return _ghost != null and _ghost.visible


func get_rig() -> CharacterRig:
	return _rig


## (P5-I0 CR-C4-7) 장치·컨베이어 등 끝 모양 [자리, 크기] — 표 밖 종류 = [ZERO, ONE]
static func lamp_shape(type: StringName, on: bool) -> Array:
	var row: Variant = LAMP_SHAPES.get(type, null)
	if not (row is Dictionary):
		return [Vector3.ZERO, Vector3.ONE]
	return ((row as Dictionary)["on" if on else "off"] as Array).duplicate()


## 시험·진단: 지금 그린 등 모습 {position, scale, ring, lit}(등 없는 종류 = {})
func lamp_drawn() -> Dictionary:
	if _lamp == null:
		return {}
	return {"position": _lamp.position, "scale": _lamp.scale, "ring": _lamp_ring != null and _lamp_ring.visible,
			"lit": _lamp.material_override == _lamp_on}


func _set_lamp(on: bool) -> void:
	_lamp.material_override = _lamp_on if on else _lamp_off
	_place_lamp(lamp_shape(entity_type, on))
	if _lamp_ring != null:
		_lamp_ring.visible = on


func _place_lamp(shape: Array) -> void:
	_lamp.position = shape[0] as Vector3
	_lamp.scale = shape[1] as Vector3


## 켜짐 빛 고리(등 둘레 납작한 고리 — 등 위치 기준 그대로 둔다: 장치 윗면 · 컨베이어 등 자리)
func _make_lamp_ring(outer: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "LampRing"
	var torus := TorusMesh.new()
	torus.inner_radius = outer * 0.72
	torus.outer_radius = outer
	torus.rings = 16
	torus.ring_segments = 4
	mi.mesh = torus
	mi.scale = Vector3(1.0, 0.35, 1.0)
	var on_shape: Array = lamp_shape(entity_type, true)
	mi.position = (on_shape[0] as Vector3) + Vector3(0.0, 0.01, 0.0)       # 등 밑동 둘레(몸 윗면 바로 위)
	mi.material_override = _flat_material(LowPolyPuzzle.DEVICE_LAMP, true)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	return mi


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


## (CR-FH-1) 보석 = 둥지 메시(이름 = 생성기 `piece_gem`) + GemLift(결정 + 손 말풍선 — 메시 하나). 나눌 수 없으면 통째 한 메시(예전)
func _build_gem(library: ProceduralAssetLibrary, generator: StringName) -> void:
	var parts: Dictionary = gem_parts(library.build_mesh(generator))
	if parts.is_empty():
		_mesh(_body, library, generator)
		return
	var nest := MeshInstance3D.new()
	nest.name = String(generator)
	nest.mesh = parts["nest"]
	_body.add_child(nest)
	_lift = Node3D.new()
	_lift.name = "GemLift"
	_body.add_child(_lift)
	var mi := MeshInstance3D.new()
	mi.name = "GemSign"
	mi.mesh = parts["lift"]
	_lift.add_child(mi)


## 보석 메시(LowPolyPuzzle.piece_gem — 한 표면, 색인 없는 삼각형)를 둘로: {lift(결정 + 손 말풍선 — 주우면 날아가는 몫), nest(둥지)}(ArrayMesh — 같은 재질).
## 생성기가 넣은 차례(앞 = 결정 · 뒤 = 말풍선 · 사이 = 둥지)로 나눈다 — (D-193) 구운 빛이 정점 색을 바꾸므로 색으로는 나누지 않는다. 날아가는 몫은 표지라 굽지 않은
## 제 색으로 다시 만들고, 메시 하나로 묶는다(draw call 하나). 앞 · 뒤 정점 자리가 그 부품과 다르면(생성기가 바뀜) {}(나누지 않음).
## 같은 메시(라이브러리 캐시)는 한 번만 나눈다(메시 메타에 둔다)
static func gem_parts(mesh: ArrayMesh) -> Dictionary:
	if mesh == null or mesh.get_surface_count() != 1:
		return {}
	if mesh.has_meta(&"gem_parts"):
		return mesh.get_meta(&"gem_parts")
	var arrays: Array = mesh.surface_get_arrays(0)
	var idx: Variant = arrays[Mesh.ARRAY_INDEX]
	if idx is PackedInt32Array and not (idx as PackedInt32Array).is_empty():
		return {}
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var top: LowPolyMeshBuilder = LowPolyPuzzle.gem_crystal()
	var from: int = top.vertex_count()
	top.append_builder(LowPolyPuzzle.gem_cue())
	var to: int = pos.size() - (top.vertex_count() - from)
	var lift: ArrayMesh = top.commit(mesh.surface_get_material(0))
	var ends: PackedVector3Array = lift.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	if to <= from or pos.slice(0, from) != ends.slice(0, from) or pos.slice(to) != ends.slice(from):
		return {}
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = pos.slice(from, to)
	a[Mesh.ARRAY_NORMAL] = (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).slice(from, to)
	a[Mesh.ARRAY_COLOR] = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).slice(from, to)
	var nest := ArrayMesh.new()
	nest.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	nest.surface_set_material(0, mesh.surface_get_material(0))
	var parts: Dictionary = {"lift": lift, "nest": nest}
	mesh.set_meta(&"gem_parts", parts)
	return parts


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
