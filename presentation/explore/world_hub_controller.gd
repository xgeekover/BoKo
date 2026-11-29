class_name WorldHubController
extends Node3D
## 허브 씬 루트(ARCHITECTURE §7.2 `presentation/explore/world_hub.tscn` — ContentRoot 자식, **process_mode = PAUSABLE**: 트리 일시정지 동안
## 플레이어·NPC·카메라가 멈춘다, §7.1). 허브 진입 = setup(services, args) → 지형(HubContent) 인스턴스 → 마커 읽기 →
## 생성 지점(PlayerSpawn)에 플레이어 · NPC 자리(NpcAnchors/*)에 NpcView · 복귀 지점(RecoveryPoints/*)·섬 밖 높이(FallLimit)를 플레이어에 ·
## 카메라 따라가기 · 입력 문맥 EXPLORE 쌓기(owner = 이 노드 — 해제되면 자동으로 빠진다).
## 상호작용은 PlayerController.interacted 하나로 받아 npc_interacted / object_interacted로 나눈다(대사·미션 패널은 P4 MissionService).
## 리그는 주입(set_player_rig·set_npc_rig) — 이 노드도 구체 리그 클래스를 모른다(보코 리그 연결은 P2-D RigFactory).
## args(모두 선택): "input" InputManager(셸의 것 — 없으면 이 허브 전용으로 하나 만든다: F6·시험) · "player_rig" CharacterRig ·
##   "npc_rigs" {npc_id: CharacterRig} · "content_scene" PackedScene(없으면 content_scene 속성) · "world_id"(P4).
## 흐름·저장을 부르지 않는다(R-19). Esc(뒤로 규칙 끝) = 일시정지 요청(GameManager.set_overlay — 트리 정지는 Main이, R-18).

signal npc_interacted(npc_id: StringName)
signal object_interacted(target_id: StringName)
signal player_recovered()

const SPAWN_MARKER: String = "PlayerSpawn"
const NPC_ANCHORS: String = "NpcAnchors"
const RECOVERY_POINTS: String = "RecoveryPoints"
const FALL_LIMIT_MARKER: String = "FallLimit"
const PLAYER_SCENE: String = "res://presentation/explore/player.tscn"

@export var content_scene: PackedScene = null
@export var sky_color: Color = Color("#BDE0FE")
@export var ambient_color: Color = Color("#FFF8E7")

var _services: AppServices = null
var _args: Dictionary = {}
var _setup_called: bool = false
var _input: InputManager = null
var _own_input: InputManager = null
var _context_token: int = 0
var _player: PlayerController = null
var _camera: CameraController = null
var _content: Node3D = null
var _npcs: Dictionary = {}               # npc_id → NpcView
var _spawn_xform: Transform3D = Transform3D.IDENTITY
var _recovery := PackedVector3Array()
var _entered: bool = false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_args = args.duplicate()
	_setup_called = true
	_input = args.get("input", null) as InputManager
	if is_inside_tree() and not _entered:
		_enter()


func _ready() -> void:
	if not _setup_called:
		DevSceneFallback.ensure(self)   # F6 단독 실행(§4.3-3)
	if not _entered:
		_enter()


## SceneManager S2(떠나기) — 입력 문맥을 내려놓는다(해제되면 자동으로도 빠진다)
func teardown() -> void:
	if _input != null and _context_token != 0:
		_input.pop_context(_context_token)
	_context_token = 0


## 뒤로 규칙 끝(UIManager가 처리할 것이 없음) → 일시정지 요청
func handle_back() -> bool:
	if _services != null and _services.game != null:
		_services.game.set_overlay(GameState.Overlay.PAUSED, true)
	return true


func get_player() -> PlayerController:
	return _player


func get_camera_controller() -> CameraController:
	return _camera


func get_input() -> InputManager:
	return _input


func get_content() -> Node3D:
	return _content


func get_npc(npc_id: StringName) -> NpcView:
	return _npcs.get(npc_id, null) as NpcView


func get_npc_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for k: Variant in _npcs.keys():
		out.append(StringName(k))
	return out


func get_spawn_transform() -> Transform3D:
	return _spawn_xform


func get_recovery_points() -> PackedVector3Array:
	return _recovery.duplicate()


func set_player_rig(rig: CharacterRig) -> void:
	if _player != null:
		_player.set_rig(rig)
	else:
		_args["player_rig"] = rig


func set_npc_rig(npc_id: StringName, rig: CharacterRig) -> void:
	var npc: NpcView = get_npc(npc_id)
	if npc != null:
		npc.set_rig(rig)


## 플레이어를 생성 지점으로(허브 진입·이어하기 기본)
func respawn() -> void:
	if _player != null:
		_player.place_at(_spawn_xform.origin, -_spawn_xform.basis.z)


# ------------------------------------------------------------------------------------------------ 진입
func _enter() -> void:
	_entered = true
	if _input == null:
		_own_input = InputManager.new()
		_own_input.name = "HubInput"
		add_child(_own_input)
		_own_input.setup(_services)
		_input = _own_input
	_build_environment()
	_content = _instance_content()
	_read_markers()
	_camera = get_node_or_null(^"CameraRig") as CameraController
	if _camera == null:
		_camera = CameraController.new()
		_camera.name = "CameraRig"
		add_child(_camera)
	_camera.setup(_services, _input)
	_player = get_node_or_null(^"Player") as PlayerController
	if _player == null:
		_player = (load(PLAYER_SCENE) as PackedScene).instantiate() as PlayerController
		_player.name = "Player"
		add_child(_player)
	_player.setup(_services, _input, _args.get("player_rig", null) as CharacterRig, _camera)
	_player.set_spawn(_spawn_xform.origin)
	_player.set_recovery_points(_recovery)
	var limit: Node3D = _find(FALL_LIMIT_MARKER)
	if limit != null:
		_player.set_fall_limit(limit.global_position.y)
	if not _player.interacted.is_connected(_on_player_interacted):
		_player.interacted.connect(_on_player_interacted)
	if not _player.fell_and_recovered.is_connected(_on_player_recovered):
		_player.fell_and_recovered.connect(_on_player_recovered)
	_spawn_npcs()
	_player.place_at(_spawn_xform.origin, -_spawn_xform.basis.z)
	_camera.follow(_player)
	_context_token = _input.push_context(InputManager.Context.EXPLORE, self)


func _instance_content() -> Node3D:
	var holder: Node3D = get_node_or_null(^"HubContent") as Node3D
	if holder == null:
		holder = Node3D.new()
		holder.name = "HubContent"
		add_child(holder)
	if holder.get_child_count() > 0:
		return holder.get_child(0) as Node3D
	var scene: PackedScene = _args.get("content_scene", content_scene) as PackedScene
	if scene == null:
		return null
	var node: Node3D = scene.instantiate() as Node3D
	holder.add_child(node)
	return node


func _read_markers() -> void:
	var spawn: Node3D = _find(SPAWN_MARKER)
	_spawn_xform = spawn.global_transform if spawn != null else Transform3D.IDENTITY
	_recovery = PackedVector3Array()
	var group: Node = _find(RECOVERY_POINTS)
	if group != null:
		for c: Node in group.get_children():
			var m := c as Node3D
			if m != null:
				_recovery.append(m.global_position)


func _spawn_npcs() -> void:
	var anchors: Node = _find(NPC_ANCHORS)
	if anchors == null:
		return
	var holder: Node3D = get_node_or_null(^"Npcs") as Node3D
	if holder == null:
		holder = Node3D.new()
		holder.name = "Npcs"
		add_child(holder)
	var rigs: Dictionary = _args.get("npc_rigs", {}) as Dictionary
	for c: Node in anchors.get_children():
		var marker := c as Node3D
		if marker == null:
			continue
		var npc_id := StringName(String(marker.name).to_snake_case())
		var npc := NpcView.new()
		npc.name = String(marker.name)
		npc.npc_id = npc_id
		holder.add_child(npc)
		npc.set_npc_id(npc_id)
		npc.global_transform = marker.global_transform
		npc.set_rig(rigs.get(npc_id, null) as CharacterRig)
		_npcs[npc_id] = npc


func _build_environment() -> void:
	if get_node_or_null(^"Environment") != null:
		return
	var root := Node3D.new()
	root.name = "Environment"
	add_child(root)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = sky_color
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = ambient_color
	e.ambient_light_energy = 0.55
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-55.0, 35.0, 0.0)
	sun.shadow_enabled = false     # 기본 품질 low = 그림자 0(PERFORMANCE_PLAN §5.4 SH-1) — 품질 적용은 P2-C
	root.add_child(sun)


func _find(node_name: String) -> Node3D:
	if _content == null:
		return null
	return _content.find_child(node_name, true, false) as Node3D


func _on_player_interacted(target_id: StringName) -> void:
	if _npcs.has(target_id):
		npc_interacted.emit(target_id)
	else:
		object_interacted.emit(target_id)


func _on_player_recovered() -> void:
	player_recovered.emit()
