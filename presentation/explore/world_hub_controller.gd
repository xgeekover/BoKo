class_name WorldHubController
extends Node3D
## 허브 씬 루트(ARCHITECTURE §7.2 `presentation/explore/world_hub.tscn` — ContentRoot 자식, **process_mode = PAUSABLE**: 트리 일시정지 동안
## 플레이어·NPC·카메라가 멈춘다, §7.1). 허브 진입 = setup(services, args) → 지형(HubContent) 인스턴스 → 마커 읽기 →
## 생성 지점(PlayerSpawn)에 플레이어 · NPC 자리(NpcAnchors/*)에 NpcView · 복귀 지점(RecoveryPoints/*)·섬 밖 높이(FallLimit)를 플레이어에 ·
## 카메라 따라가기 · 입력 문맥 EXPLORE 쌓기(owner = 이 노드 — 해제되면 자동으로 빠진다).
## 상호작용은 PlayerController.interacted 하나로 받아 npc_interacted / object_interacted로 나눈다(대사·미션 패널은 P4 MissionService).
## 리그(P2-D 조립): 이 노드는 구체 리그 클래스를 모른다 — **RigFactory**(`core.rig.*` → asset_keys source → 등록된 구현, ADR-0010 결정 5)가
##   만든 CharacterRig를 플레이어·NPC에 꽂는다. 고르는 순서: args "player_rig"/"npc_rigs"(시험 — FakeRig) → args "rig_factory" →
##   services.assets로 만든 RigFactory(from_assets — ResourceManager.resolve) → 없으면 자리 표시 몸. 키 = 플레이어 args "player_rig_key"
##   (기본 core.rig.boko), NPC = 마커 메타 `rig`(기본 core.rig.npc_basic) + 메타 `appearance`(DATA_MODEL §8.3 → loadout_from_appearance).
## 효과음: args "audio"(셸 AudioManager — SceneManager가 넘긴다)가 있으면 ExploreSfx(발소리·점프·착지·상호작용)를 붙인다. 없으면 소리 없음.
## 품질(PERFORMANCE_PLAN §6): services가 있으면 settings display.quality를 이 허브 + 뷰포트에 적용(QualityPresets) — 설정이 바뀌면 다시.
## args(모두 선택): "input" InputManager(셸의 것 — Q-B1. 없으면 이 허브 전용으로 하나 만든다: F6·시험·벤치) · "audio" AudioManager ·
##   "rig_factory" RigFactory · "player_rig" CharacterRig · "player_rig_key" StringName · "npc_rigs" {npc_id: CharacterRig} ·
##   "content_scene" PackedScene(없으면 content_scene 속성) · "world_id"(P4) · "perf_sampler" PerfSampler(디버그 오버레이·벤치 — 플레이어
##   물리 처리 시간을 `player_ms` 계측 구간으로 넘긴다, PERFORMANCE_PLAN §1.2).
## 셰이더 미리 데우기(수정 라운드 N-D16): Compatibility는 재질 변형을 처음 그릴 때 컴파일한다 — 게시판 초점 표시가 처음 켜지는 프레임이
##   75~146 ms(실측). 허브에 들어올 때·그림자 상태가 바뀔 때 **숨은 메시**(초점 표시·리그 효과·구름 퐁·자리 표시 몸)를 카메라 바로 앞에
##   아주 작게(WARMUP_SCALE — 화면에 보이지 않음) WARMUP_FRAMES 동안 그려 미리 컴파일한다(get_warmup_report — 시험·진단).
## 흐름·저장을 부르지 않는다(R-19). Esc(뒤로 규칙 끝) = 일시정지 요청(GameManager.set_overlay — 트리 정지는 Main이, R-18).

signal npc_interacted(npc_id: StringName)
signal object_interacted(target_id: StringName)
signal player_recovered()

const SPAWN_MARKER: String = "PlayerSpawn"
const NPC_ANCHORS: String = "NpcAnchors"
const RECOVERY_POINTS: String = "RecoveryPoints"
const FALL_LIMIT_MARKER: String = "FallLimit"
const PLAYER_SCENE: String = "res://presentation/explore/player.tscn"
const PLAYER_RIG_KEY: StringName = &"core.rig.boko"
const NPC_RIG_KEY: StringName = &"core.rig.npc_basic"
const META_RIG: StringName = &"rig"
const META_APPEARANCE: StringName = &"appearance"
## 조명(P2-A N-A15 실측 — Compatibility에서 팔레트 색이 맞게): 환경광 = 흰색 → 하늘 아래 색 35 %, 0.62 · 햇빛 크림색 0.9, 앞 위에서
const AMBIENT_ENERGY: float = 0.62
const SUN_ENERGY: float = 0.9
const SUN_COLOR: Color = Color("#FFF6E8")
const SUN_DIRECTION: Vector3 = Vector3(0.45, -0.75, 0.55)
const WARMUP_FRAMES: int = 2
const WARMUP_SCALE: float = 0.001
const WARMUP_DISTANCE: float = 1.0

@export var content_scene: PackedScene = null
@export var sky_color: Color = Color("#BDE0FE")
@export var ambient_color: Color = Color("#E9F7FF")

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
var _rig_factory: RigFactory = null
var _sfx: ExploreSfx = null
var _quality_report: Dictionary = {}
var _warmup: Node3D = null
var _warmup_left: int = 0
var _warm_shadow_state: int = -1         # 마지막으로 데운 때 주 방향광 그림자(0 끔 · 1 켬, -1 아직)
var _warmups: int = 0
var _last_warmed: Array[Mesh] = []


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


## 리그를 만든 팩토리(없으면 null — 시험이 리그를 직접 넣었고 services도 없을 때)
func get_rig_factory() -> RigFactory:
	return _rig_factory


func get_sfx() -> ExploreSfx:
	return _sfx


## 마지막으로 적용한 품질 기록(QualityPresets.apply 반환 — 없으면 빈 사전)
func get_quality_report() -> Dictionary:
	return _quality_report.duplicate()


## 플레이어 물리 처리 시간을 이 표본기의 `player` 계측 구간으로(PERFORMANCE_PLAN §1.2 cpu_script_ms). null = 재지 않음
func set_perf_sampler(sampler: PerfSampler) -> void:
	_args["perf_sampler"] = sampler
	if _player == null:
		return
	if sampler == null:
		_player.script_timer = Callable()
	else:
		_player.script_timer = func(usec: int) -> void: sampler.add_script_usec(&"player", usec)


## 품질 프리셋을 이 허브(+ 루트 뷰포트)에 적용한다 — 설정 화면·벤치가 부른다(PERFORMANCE_PLAN §6)
func apply_quality(quality: StringName) -> Dictionary:
	_quality_report = QualityPresets.apply(quality, self, get_viewport() if is_inside_tree() else null)
	_warm_if_needed()
	return _quality_report.duplicate()


## 셰이더 미리 데우기 기록(N-D16): {warmups: 데운 횟수, meshes: 마지막에 데운 메시 수, active: 지금 데우는 중}
func get_warmup_report() -> Dictionary:
	return {"warmups": _warmups, "meshes": _last_warmed.size(), "active": _warmup != null}


func get_last_warmed_meshes() -> Array[Mesh]:
	return _last_warmed.duplicate()


## 주 방향광 그림자 상태가 마지막으로 데운 때와 다르면(처음 포함) 다시 데운다 — 벤치처럼 바깥에서 QualityPresets.apply를 불러도 _process가 본다
func _warm_if_needed() -> void:
	if not is_inside_tree() or _camera == null:
		return
	var sun: DirectionalLight3D = get_node_or_null(^"Environment/Sun") as DirectionalLight3D
	var state: int = 1 if sun != null and sun.shadow_enabled else 0
	if state == _warm_shadow_state:
		return
	_warm_shadow_state = state
	_warm_hidden_meshes()


## 숨은 MeshInstance3D마다 같은 메시·재질 복사본을 카메라 앞 WARMUP_DISTANCE에 WARMUP_SCALE 크기로(그림자 설정도 같게) — 메시당 하나
func _warm_hidden_meshes() -> void:
	if _warmup != null and is_instance_valid(_warmup):
		_warmup.queue_free()
	_warmup = null
	_last_warmed.clear()
	var cam: Camera3D = _camera.get_camera()
	if cam == null or not cam.is_inside_tree():
		return
	var holder := Node3D.new()
	holder.name = "ShaderWarmup"
	var seen: Dictionary = {}
	for n: Node in find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.is_visible_in_tree() or seen.has(mi.mesh):
			continue
		seen[mi.mesh] = true
		var d := MeshInstance3D.new()
		d.mesh = mi.mesh
		d.material_override = mi.material_override
		for i: int in range(mi.get_surface_override_material_count()):
			d.set_surface_override_material(i, mi.get_surface_override_material(i))
		d.cast_shadow = mi.cast_shadow
		d.scale = Vector3.ONE * WARMUP_SCALE
		d.position = Vector3(0.0, 0.0, -WARMUP_DISTANCE)
		holder.add_child(d)
		_last_warmed.append(mi.mesh)
	cam.add_child(holder)
	_warmup = holder
	_warmup_left = WARMUP_FRAMES
	_warmups += 1


func _process(_delta: float) -> void:
	if _warmup != null:
		_warmup_left -= 1
		if _warmup_left < 0:
			_warmup.queue_free()
			_warmup = null
	elif _entered:
		_warm_if_needed()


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
	_rig_factory = _make_rig_factory()
	_player.setup(_services, _input, _player_rig(), _camera)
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
	_attach_sfx()
	if _args.get("perf_sampler", null) != null:
		set_perf_sampler(_args["perf_sampler"] as PerfSampler)
	_player.place_at(_spawn_xform.origin, -_spawn_xform.basis.z)
	_camera.follow(_player)
	_context_token = _input.push_context(InputManager.Context.EXPLORE, self)
	_apply_settings_quality()
	_warm_if_needed()
	if _services != null and _services.events != null and not _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.connect(_on_settings_changed)


## 리그 팩토리: args → services.assets(ResourceManager — Core 자산 키 표) → 없음(null)
func _make_rig_factory() -> RigFactory:
	var given: RigFactory = _args.get("rig_factory", null) as RigFactory
	if given != null:
		return given
	if _services != null and _services.assets != null:
		return RigFactory.from_assets(_services.assets, null, _services.logger)
	return null


func _player_rig() -> CharacterRig:
	var rig: CharacterRig = _args.get("player_rig", null) as CharacterRig
	if rig != null or _rig_factory == null:
		return rig
	return _rig_factory.create(StringName(_args.get("player_rig_key", PLAYER_RIG_KEY)), {})


func _npc_rig(npc_id: StringName, marker: Node3D) -> CharacterRig:
	var rigs: Dictionary = _args.get("npc_rigs", {}) as Dictionary
	if rigs.has(npc_id):
		return rigs[npc_id] as CharacterRig
	if _rig_factory == null:
		return null
	var key := StringName(String(marker.get_meta(META_RIG, NPC_RIG_KEY)))
	var appearance: Dictionary = marker.get_meta(META_APPEARANCE, {}) as Dictionary
	return _rig_factory.create(key, RigFactory.loadout_from_appearance(appearance))


func _attach_sfx() -> void:
	var audio: AudioManager = _args.get("audio", null) as AudioManager
	if audio == null or _sfx != null:
		return
	_sfx = ExploreSfx.new()
	_sfx.bind(_player, audio)
	add_child(_sfx)


func _apply_settings_quality() -> void:
	if _services == null or _services.settings == null or not is_inside_tree():
		return
	var q: Variant = _services.settings.get_settings().get_value("display", "quality")
	apply_quality(StringName(String(q)) if q != null else QualityPresets.DEFAULT_QUALITY)


func _on_settings_changed(section: StringName) -> void:
	if section == &"display":
		_apply_settings_quality()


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
		npc.set_rig(_npc_rig(npc_id, marker))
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
	e.ambient_light_color = Color.WHITE.lerp(ambient_color, 0.35)
	e.ambient_light_energy = AMBIENT_ENERGY
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = SUN_COLOR
	sun.light_energy = SUN_ENERGY
	sun.basis = Basis.looking_at(SUN_DIRECTION, Vector3.UP)
	sun.shadow_enabled = false     # 저장·생성 기본 = low 정책(그림자 0 — PERFORMANCE_PLAN §5.4 SH-1). medium·high는 QualityPresets가 켠다
	sun.add_to_group(QualityPresets.SUN_GROUP)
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
