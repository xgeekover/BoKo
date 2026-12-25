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
## (P6-I0 — CR-CS-1 · CR-EX-2 · Q-PB-15) 플레이어 보코 = 지금 장착(LoadoutResolver.visuals — 퍼즐·보코 상태 미리보기와 같은 함수)을 입고 만들어지고,
##   progress_changed(cosmetic)마다 다시 입는다(LoadoutResolver.apply — 허브 위 보코 상태에서 갈아입으면 닫자마자 보인다). 시험 리그(args "player_rig")는 그대로.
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
##
## **P4(P4-H — 모듈 허브)**: args "world"(WorldDefinition) 또는 "world_id"(레지스트리에서)가 있으면 그 world.json대로 허브를 꾸민다.
## 진입 순서(P4-W CR-W4): 허브 씬 인스턴스 → **배치기**(HubProps — hub.props) → 마커 읽기(hub.player_spawn·RecoveryPoints·FallLimit) →
##   NPC = world.json npcs[].hub_anchor 마커(그룹 무관 — 이름으로 찾음, 리그 = RigFactory.create_npc — 보드와 같은 겉모습 표) →
##   모험 게시판(hub.stage_board_anchor — 상호작용 BOARD_TARGET → 스테이지 선택 `stage_select {world_id}`) · 바람길 정거장(고정 마커 이름
##   GATE_MARKER — GATE_TARGET → GameManager.open_world_map, T5) → 품질 적용 → 허브 변화 state_props(UnlockSpec 충족 = 보임,
##   HubProps.set_subtree_enabled — 충돌 함께) → NPC 머리 위 표시(MissionService.npc_indicator — 기호·색·모양은 여기, WF-04 ! ? …) →
##   HookHost.run_hub_entered(허브 연출 훅) → (다음 프레임) 진입 흐름: ① args "play_cutscene"(다시 보기 — 진행 불변) ② 첫 진입
##   (ProgressionService.mark_world_entered가 참일 때만) = hub.intro_cutscene 컷신(trigger world_intro) → 끝나면 길 안내 5 s + 조작 안내 카드
##   ③ args "outro_mission"(미션 끝 — GameManager T10) = 그 미션 NPC의 outro_keys 대화.
## NPC 상호작용 = 대화 상자(`dialogue` — 새 미션이면 intro_keys → 미션 패널 `mission_panel {offer, mode: offer, stage_id}`, 진행 중이면 바로 미션 패널,
##   그 밖 = 잡담 idle_line_keys). 모달은 탐험 HUD(ExploreHud — 그룹으로 서로 찾는다)가 UIManager로 연다. HUD·UIManager 등록이 없으면
##   대화·컷신 오버레이만 이 허브가 자기 CanvasLayer에 직접 그린다(F6·시험 — 미션 패널·스테이지 선택은 HUD가 있을 때만).
## 클릭 말하기(P4-FH RB-04 — WF-04 "E·Enter·클릭(NPC를 직접 클릭해도 됨) → interacted"): 탐험 중 왼쪽 클릭(GUI가 받지 않은 것) = 카메라 시선의
##   첫 상호작용 대상(NPC 몸 · 상호작용 영역 — 게시판·정거장 포함) → 상호작용 거리 안이면 E와 같은 길(PlayerController.interact_with),
##   멀면 (P6 OD-11) 그리로 걸어가서 닿으면 말 걸기 — 막혀 못 가면 토스트 "가까이 가서 눌러 봐"(GO_CLOSER_KEY). 탐험 HUD 말풍선 클릭도 use_target으로 같은 길.
##   대화·컷신 중(busy)·입력 문맥이 탐험이 아닐 때(모달 — 미션 패널 등)·플레이어 입력이 꺼졌을 때는 무시.
## 더한 args: "world" · "hook_host"(HookHost — 없으면 이 허브가 만든다) · "anchor"(도착 마커 — 그 마커 앞 1.6 m에서 마커를 보고 선다) ·
##   "play_cutscene"(StringName — 다시 보기) · "outro_mission"(StringName — route.args). 모르는 키는 무시.
## **P5-E1(규칙 GM-8 · UI_UX_SPEC §2.4 "월드 완료 흐름 · 엔딩")**: args "world_complete" {script_id, then}(GameManager T10·T11) = 진입 흐름이
##   ① 미션 완료 대사(outro_mission — 있으면) → ② 월드 완료 컷신(script_id가 있으면 — trigger world_complete, 건너뛰기·대체 카드 = 오프닝과 같음:
##   HookHost) → 신호 world_complete_finished(world_id, then) → 탐험 HUD(UI 호스트)가 있으면 then = ending이면 끝 화면 `ending {world_id}`(모달 —
##   HUD의 open_overlay)를 띄우고 그것이 닫히면(closed), then = world_map이면 바로 GameManager.open_world_map()(T5 — 게이트 정거장과 같은 길).
##   HUD가 없으면(F6·시험) 허브에 머문다. 이 허브에 처음 왔으면 첫 진입 기록만 남기고 오프닝은 틀지 않는다(월드맵 🎬로 볼 수 있다 — N-E1-05).
##   args "cutscene_trigger"(다시 보기 — T6c &"world_complete", 없으면 &"world_intro") = play_cutscene을 그 trigger로 튼다(진행 불변, 허브에 머묾).
##   허브 변화 hidden_when(DATA_MODEL §8.2.2 v0.7.11): 보임 = (visible_when이 없거나 충족) ∧ (hidden_when이 없거나 미충족).
## **P6-EX**: 바람방울(HubBells — 그리기·줍기·없는 마커 보고, 줍으면 ExploreSfx.play_wind_bell) · 클릭 이동(OD-11 — 땅 클릭 = 그 자리로 걷기,
##   먼 대상 클릭 = 걸어가서 닿으면 말 걸기, 못 가면 GO_CLOSER 안내 · PlayerController.walk_to) · 길 안내 곡선(GuidePath — 막히면 꺾고 Chaikin) ·
##   미션 컷신(MODULE_SYSTEM §6.2: 수락 직후 = start_mission → intro_cutscene(trigger mission_intro) → 스테이지 · 완료 직후 = 미션 대사 →
##   outro_cutscene(trigger mission_outro) → 월드 완료 흐름) · 허브 리그 움직임 줄이기(set_reduce_motion — CharacterRig 계약, P6-I0).

signal npc_interacted(npc_id: StringName)
signal object_interacted(target_id: StringName)
signal player_recovered()
signal board_used()
signal gate_used()
signal cutscene_started(script_id: StringName)
signal cutscene_ended(script_id: StringName, skipped: bool)
signal dialogue_finished(npc_id: StringName, mission_id: StringName, skipped: bool)
## 미션 패널을 열 차례(HUD가 없어 패널을 못 열었을 때도 — 시험·진단)
signal mission_offer_ready(offer: MissionOffer)
## (P5-E1 — GM-8) 월드 완료 흐름의 허브 몫(미션 대사 → 완료 컷신)이 끝났다. then = &"ending" | &"world_map"
signal world_complete_finished(world_id: StringName, then: StringName)

const HUB_GROUP: StringName = &"boko_world_hub"
## 고정 마커 이름(P4-H N-H — DATA_MODEL §8.2.2 고정 이름에 더하기 요청): 바람길 정거장 = 월드맵으로 가는 길. 없으면 없음
const GATE_MARKER: String = "WindRoadGate"
const BOARD_TARGET: StringName = &"hub_board"
const GATE_TARGET: StringName = &"hub_gate"
## 도착 자리 = 마커 앞 이 거리(m). **상호작용 거리(PlayerTuning.INTERACT_DISTANCE 1.6 m) 안쪽**이어야 도착하자마자 그 NPC에게 말을 걸 수 있다
## (P4-I2 N-I2-01: 1.6이면 거리 = 한계와 같아 부동소수 오차로 대상이 잡히지 않았다 — 미션 끝 → 다음 대화가 막힘). 몸끼리 겹치지 않는 거리
const ANCHOR_STAND_OFF: float = 1.2
const BOARD_SIZE := Vector3(2.0, 1.6, 0.6)
const GATE_SIZE := Vector3(2.4, 2.0, 2.4)
const INDICATOR_RISE: float = 0.3
const INDICATOR_FONT: int = 96
const INDICATOR_PIXEL: float = 0.004
## MissionService.npc_indicator 값 → 머리 위 기호·색(WF-04: ! 새 미션 · ? 진행 중 · … 완료 — 모양이 모두 달라 색만으로 구분하지 않음)
const INDICATOR_GLYPHS: Dictionary = {&"new": "!", &"in_progress": "?", &"done": "…"}
const INDICATOR_COLORS: Dictionary = {&"new": Color("#FFC83D"), &"in_progress": Color("#5AA9FF"), &"done": Color("#C9D3DE")}
const GUIDE_SEC: float = 5.0
const GUIDE_STEP: float = 1.0
const GUIDE_RIM: Color = Color("#3B4272")          # (D-193) 길 안내 점의 짙은 테 — 남색(금빛 동전으로 읽히지 않게)
const GUIDE_MAX_DOTS: int = 48
const LOCAL_OVERLAYS: Dictionary = {&"dialogue": "res://presentation/hud/dialogue_box.tscn",
		&"cutscene": "res://presentation/hud/cutscene_overlay.tscn"}
const OVERLAY_LAYER: int = 50
const STORY_REPLAY_KEY: String = "core.ui.toast.story_replay"
const GO_CLOSER_KEY: String = "core.ui.toast.hub_go_closer"   # (RB-04) 멀리 있는 대상을 클릭했을 때
const GO_CLOSER_COOLDOWN_MSEC: int = 2500                       # 연달아 눌러도 토스트가 쌓이지 않게(토스트 기본 2.5 s)
const CLICK_RAY_LENGTH: float = 200.0
## (P5-E1 — GM-8) 월드 완료 흐름 args 키·값(GameManager와 같은 글자)·끝 화면 ID(UI_UX_SPEC §2.1 #21)
const ARG_WORLD_COMPLETE: String = "world_complete"
const ARG_CUTSCENE_TRIGGER: String = "cutscene_trigger"
const TRIGGER_WORLD_INTRO: StringName = &"world_intro"
const TRIGGER_WORLD_COMPLETE: StringName = &"world_complete"
const TRIGGER_MISSION_INTRO: StringName = &"mission_intro"
const TRIGGER_MISSION_OUTRO: StringName = &"mission_outro"
const ARG_START_MISSION: String = "start_mission"        # (P6-EX) 미션 패널 args — start_mission Callable(CR-EX-1)
const GROUND_TARGET: StringName = &"hub_ground"          # (P6-EX) click_at이 땅을 눌러 걷기 시작했을 때 돌려주는 값
const WALK_TO_TARGET_STOP: float = 1.3                   # 대상까지 걸어갈 때 멈출 수평 거리(상호작용 거리 1.6 안)
const CLICK_MIN_NORMAL_Y: float = 0.69                   # 땅 클릭 = 걸을 수 있는 면(46°)만
const THEN_ENDING: StringName = &"ending"
const THEN_WORLD_MAP: StringName = &"world_map"
const ENDING_SCREEN: StringName = &"ending"

const SPAWN_MARKER: String = "PlayerSpawn"
const NPC_ANCHORS: String = "NpcAnchors"
const RECOVERY_POINTS: String = "RecoveryPoints"
const FALL_LIMIT_MARKER: String = "FallLimit"
const PLAYER_SCENE: String = "res://presentation/explore/player.tscn"
const PLAYER_RIG_KEY: StringName = &"core.rig.boko"
const NPC_RIG_KEY: StringName = &"core.rig.npc_basic"
const META_RIG: StringName = &"rig"
const META_APPEARANCE: StringName = &"appearance"
## 빛 · 하늘 = SceneLook(D-193 — 모든 3D 화면이 같은 값). 구름바다 = 섬(반지름 24 m) 아래와 둘레
const SEA_INNER: float = 34.0
const SEA_OUTER: float = 130.0
const SEA_LEVEL: float = -15.0
const SEA_PUFFS: int = 44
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
# P4
var _world: WorldDefinition = null
var _world_id: StringName = &""
var _hook_host: HookHost = null
var _ui_host: ExploreHud = null
var _board: ExploreObjectView = null
var _gate: ExploreObjectView = null
var _indicators: Dictionary = {}          # npc_id → Label3D
var _state_props: Dictionary = {}        # 노드 이름 → bool(보임)
var _props_report: Dictionary = {}
var _guide: Node3D = null
var _guide_left: float = 0.0
var _guide_target: StringName = &""
var _first_entry: bool = false
var _busy: StringName = &""              # &"" · &"dialogue" · &"cutscene"
var _overlay_layer: CanvasLayer = null
var _dialogue_node: DialogueBox = null
var _cutscene_node: CutsceneOverlay = null
var _cutscene_from_ui: bool = false
var _entry_flow_done: bool = false
var _go_closer_msec: int = -GO_CLOSER_COOLDOWN_MSEC
# P5-E1 — 월드 완료 흐름(GM-8): 단계 &"" · &"outro" · &"cutscene" · &"after"(신호 뒤 — 끝 화면·월드맵) · &"done"
var _wc_stage: StringName = &""
var _wc_script: StringName = &""
var _wc_then: StringName = &""
var _ending_node: Control = null
# P6-EX
var _bells: HubBells = null
var _life: HubLife = null                    # (D-193) 구름 · 깃발 · 풀의 작은 움직임
var _walk_use: Interactable = null       # 클릭 이동이 끝나면 말 걸 대상
var _click_mark: MeshInstance3D = null
var _pending_stage: StringName = &""     # 미션 시작 컷신이 끝나면 들어갈 스테이지
var _cutscene_trigger: StringName = &""
var _cutscene_return := Transform3D.IDENTITY   # 미션 컷신이 끝나면 보코를 이 자리로(시작 지점 아님)
var _outro_mission: StringName = &""
var _outro_cutscene: StringName = &""


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_args = args.duplicate()
	_setup_called = true
	_input = args.get("input", null) as InputManager
	_adopt_given_hook_host()   # setup 안에서 한 번만 붙인다 — SceneManager는 부모가 있으면 다시 붙이지 않는다(P4-G CR-G2 ①)
	if is_inside_tree() and not _entered:
		_enter()


func _ready() -> void:
	if not _setup_called:
		DevSceneFallback.ensure(self)   # F6 단독 실행(§4.3-3)
	if not _entered:
		_enter()


## SceneManager S2(떠나기) — 입력 문맥을 내려놓는다(해제되면 자동으로도 빠진다) · HookHost 정리(허브 훅 on_hub_exiting · 파사드 무효화)
func teardown() -> void:
	if _input != null and _context_token != 0:
		_input.pop_context(_context_token)
	_context_token = 0
	if _input != null and _input.action_triggered.is_connected(_on_input_action):
		_input.action_triggered.disconnect(_on_input_action)
	if _hook_host != null and is_instance_valid(_hook_host):
		if _hook_host.cutscene_finished.is_connected(_on_cutscene_finished):
			_hook_host.cutscene_finished.disconnect(_on_cutscene_finished)
		_hook_host.release_all()
	if _ui_host != null and is_instance_valid(_ui_host):
		_ui_host.detach_hub(self)
	_ui_host = null


func _exit_tree() -> void:
	if _input != null and is_instance_valid(_input) and _input.action_triggered.is_connected(_on_input_action):
		_input.action_triggered.disconnect(_on_input_action)
	if _hook_host != null and is_instance_valid(_hook_host) and _hook_host.get_parent() == self:
		if _hook_host.cutscene_finished.is_connected(_on_cutscene_finished):
			_hook_host.cutscene_finished.disconnect(_on_cutscene_finished)
		_hook_host.release_all()


## 뒤로 규칙 끝(UIManager가 처리할 것이 없음) → 컷신이면 건너뛰기 · 이 허브가 그린 대화면 건너뛰기 · 아니면 일시정지 요청
func handle_back() -> bool:
	if _busy == &"cutscene" and _hook_host != null:
		_hook_host.skip_cutscene()
		return true
	if _busy == &"dialogue" and _dialogue_node != null and is_instance_valid(_dialogue_node):
		_dialogue_node.skip()
		return true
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
	if _bells != null:
		_bells.set_fx_ratio(float(QualityPresets.values(quality).get("particle_ratio", 1.0)))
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


func _process(delta: float) -> void:
	_update_npc_culling()
	if _guide != null and _guide_left > 0.0:
		_guide_left -= delta
		if _guide_left <= 0.0:
			hide_guide()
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
	_resolve_world()
	_build_environment()
	_content = _instance_content()
	_apply_props()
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
	if _rig_factory != null and _world != null:
		_rig_factory.set_npc_looks(RigFactory.npc_looks_from(_world.npcs))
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
	if not _player.walk_finished.is_connected(_on_walk_finished):
		_player.walk_finished.connect(_on_walk_finished)
	_spawn_npcs()
	_spawn_hub_objects()
	_attach_bells()
	_apply_rig_motion()
	_attach_sfx()
	if _args.get("perf_sampler", null) != null:
		set_perf_sampler(_args["perf_sampler"] as PerfSampler)
	_place_player_at_arrival()
	_camera.follow(_player)
	_context_token = _input.push_context(InputManager.Context.EXPLORE, self)
	if not _input.action_triggered.is_connected(_on_input_action):
		_input.action_triggered.connect(_on_input_action)
	_apply_settings_quality()
	_apply_state_props()
	_refresh_indicators()
	_warm_if_needed()
	if _services != null and _services.events != null and not _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.connect(_on_settings_changed)
	if _services != null and _services.events != null and not _services.events.progress_changed.is_connected(_on_progress_changed):
		_services.events.progress_changed.connect(_on_progress_changed)
	add_to_group(HUB_GROUP)
	_attach_hook_host()
	if _world != null and _hook_host != null:
		_hook_host.run_hub_entered(_world, self)
	var hud: ExploreHud = get_tree().get_first_node_in_group(ExploreHud.HUD_GROUP) as ExploreHud if is_inside_tree() else null
	if hud != null:
		bind_ui_host(hud)
	if _world != null:
		_start_entry_flow.call_deferred()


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
	var progression: ProgressionService = _services.progression if _services != null else null
	return _rig_factory.create(StringName(_args.get("player_rig_key", PLAYER_RIG_KEY)), LoadoutResolver.visuals(progression))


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
	apply_quality(QualityPresets.from_settings(_services.settings.get_settings()))


func _on_settings_changed(section: StringName) -> void:
	if section == &"display":
		_apply_settings_quality()
	elif section == &"accessibility":
		_apply_rig_motion()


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
	var spawn_name: String = _world.hub_player_spawn if _world != null and _world.hub_player_spawn != "" else SPAWN_MARKER
	var spawn: Node3D = _find(spawn_name)
	_spawn_xform = spawn.global_transform if spawn != null else Transform3D.IDENTITY
	_recovery = PackedVector3Array()
	var group: Node = _find(RECOVERY_POINTS)
	if group != null:
		for c: Node in group.get_children():
			var m := c as Node3D
			if m != null:
				_recovery.append(m.global_position)


func _spawn_npcs() -> void:
	if _world != null and not _world.npcs.is_empty():
		_spawn_world_npcs()
		return
	var anchors: Node = _find(NPC_ANCHORS)
	if anchors == null:
		return
	var holder: Node3D = _npc_holder()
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


func _npc_holder() -> Node3D:
	var holder: Node3D = get_node_or_null(^"Npcs") as Node3D
	if holder == null:
		holder = Node3D.new()
		holder.name = "Npcs"
		add_child(holder)
	return holder


## P4: world.json npcs[] — 자리 = hub_anchor 마커(이름으로 찾음 — 그룹 무관, DATA_MODEL §8.2.2), 리그 = args npc_rigs → RigFactory.create_npc
## (world.json rig·appearance — 보드 NPC와 같은 겉모습 표, P4-W CR-W1). 마커가 없으면 경고 후 그 NPC만 건너뛴다(모듈 검증이 먼저 잡는다)
func _spawn_world_npcs() -> void:
	var holder: Node3D = _npc_holder()
	var rigs: Dictionary = _args.get("npc_rigs", {}) as Dictionary
	for def: NpcDefinition in _world.npcs:
		var marker: Node3D = _find(def.hub_anchor)
		if marker == null:
			_warn("npc anchor marker missing", {"npc_id": String(def.npc_id), "marker": def.hub_anchor})
			continue
		var npc := NpcView.new()
		npc.name = "Npc_" + def.hub_anchor
		npc.npc_id = def.npc_id
		holder.add_child(npc)
		npc.set_npc_id(def.npc_id)
		npc.global_transform = Transform3D(marker.global_basis.orthonormalized(), marker.global_position)
		var rig: CharacterRig = rigs.get(def.npc_id, null) as CharacterRig
		if rig == null and _rig_factory != null:
			rig = _rig_factory.create_npc(def.npc_id)
		npc.set_rig(rig)
		_npcs[def.npc_id] = npc


func _build_environment() -> void:
	if get_node_or_null(^"Environment") != null:
		return
	var root := Node3D.new()
	root.name = "Environment"
	add_child(root)
	var look: LowPolyPalette = LowPolyPalette.from_theme(_world.theme.get("palette", {}) as Dictionary if _world != null else {})
	var env := WorldEnvironment.new()
	env.environment = SceneLook.make_environment(look, sky_color)
	root.add_child(env)
	root.add_child(SceneLook.make_sun())
	root.add_child(SceneLook.make_dome(look))
	root.add_child(SceneLook.make_cloud_sea(look, SEA_INNER, SEA_OUTER, SEA_LEVEL, SEA_PUFFS, look.vertex_material()))


func _find(node_name: String) -> Node3D:
	if _content == null:
		return null
	return _content.find_child(node_name, true, false) as Node3D


func _on_player_interacted(target_id: StringName) -> void:
	if _busy != &"":
		return
	if _npcs.has(target_id):
		npc_interacted.emit(target_id)
		if _world != null:
			talk_to(target_id)
	elif target_id == BOARD_TARGET and _board != null:
		board_used.emit()
		open_stage_select()
	elif target_id == GATE_TARGET and _gate != null:
		gate_used.emit()
		if _services != null and _services.game != null:
			_services.game.open_world_map()
	else:
		object_interacted.emit(target_id)


func _on_player_recovered() -> void:
	player_recovered.emit()


# ------------------------------------------------------------------------------------------------ 클릭 말하기(P4-FH RB-04)
func _unhandled_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed or mb.double_click:
		return
	if click_at(mb.position) != &"":
		get_viewport().set_input_as_handled()


## 화면 좌표(이 뷰포트)를 클릭: 그 자리의 상호작용 대상 id. 대상이 있으면 use_target과 같은 판정(가까우면 말 걸기 · 멀면 걸어가서 말 걸기 — P6).
## (P6-EX OD-11) 대상이 없고 걸을 수 있는 땅이면 그 자리로 걷기 = GROUND_TARGET. 둘 다 아니면 &""(아무 일 없음)
func click_at(screen_pos: Vector2) -> StringName:
	if not _clicks_allowed():
		return &""
	var it: Interactable = interactable_at(screen_pos)
	if it == null:
		return GROUND_TARGET if _walk_to_ground(screen_pos) else &""
	_use(it)
	return it.target_id


## 화면 좌표 → 카메라 시선의 첫 상호작용 대상(NPC 몸 LAYER_NPC · 상호작용 영역 LAYER_INTERACT). 지형·소품(LAYER_WORLD)은 보지 않는다
func interactable_at(screen_pos: Vector2) -> Interactable:
	if not is_inside_tree():
		return null
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return null
	var from: Vector3 = cam.project_ray_origin(screen_pos)
	var q := PhysicsRayQueryParameters3D.create(from, from + cam.project_ray_normal(screen_pos) * CLICK_RAY_LENGTH)
	q.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_NPC) | PlayerTuning.bit(PlayerTuning.LAYER_INTERACT)
	q.collide_with_areas = true
	q.collide_with_bodies = true
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return null
	var collider: Object = hit.get("collider", null)
	var it := collider as Interactable
	if it == null and collider is Node and (collider as Node).get_parent() is NpcView:
		it = ((collider as Node).get_parent() as NpcView).get_interactable()
	if it == null or it.target_id == &"" or not it.is_visible_in_tree():
		return null
	return it


## 그 대상(NPC id · BOARD_TARGET · GATE_TARGET)과 상호작용 — 탐험 HUD 말풍선 클릭. 상호작용 거리 밖이면 안내 토스트. 했으면 true
func use_target(target_id: StringName) -> bool:
	if not _clicks_allowed():
		return false
	return _use(_interactable_of(target_id))


func _use(it: Interactable) -> bool:
	if it == null or _player == null:
		return false
	if not _player.can_reach(it):
		_walk_toward(it)                  # (P6 OD-11) 걸어가서 닿으면 말 걸기(_on_walk_finished) — 못 가면 안내
		return false
	_walk_use = null
	_player.cancel_walk()
	return _player.interact_with(it, true)


func _clicks_allowed() -> bool:
	if _busy != &"" or _player == null or not _player.is_input_enabled() or not is_inside_tree():
		return false
	return _input == null or _input.is_explore_active()


func _interactable_of(target_id: StringName) -> Interactable:
	if target_id == &"":
		return null
	if _player != null and _player.get_focus_target_id() == target_id:
		return _player.get_interaction_area().get_target()
	var npc: NpcView = get_npc(target_id)
	if npc != null:
		return npc.get_interactable()
	if target_id == BOARD_TARGET and _board != null:
		return _board.get_interactable()
	if target_id == GATE_TARGET and _gate != null:
		return _gate.get_interactable()
	return null


func _say_go_closer() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _go_closer_msec < GO_CLOSER_COOLDOWN_MSEC:
		return
	_go_closer_msec = now
	if _ui_host != null and is_instance_valid(_ui_host):
		_ui_host.show_toast(GO_CLOSER_KEY)
	elif _services != null and _services.events != null:
		_services.events.toast_requested.emit(GO_CLOSER_KEY, {})


func _on_progress_changed(change: ProgressChange) -> void:
	_refresh_indicators()
	if _bells != null:
		_bells.refresh()
	if change != null and change.kind == &"cosmetic" and _player != null and _player.get_rig() != null and _services != null:
		LoadoutResolver.apply(_player.get_rig(), _services.progression)   # (P6-I0 CR-CS-1) 갈아입음 = 허브 보코에 바로


func _warn(message: String, data: Dictionary) -> void:
	if _services != null and _services.logger != null:
		_services.logger.warn(&"scene", message, data)


# ================================================================================================ P4 — 모듈 허브(P4-H)
func get_world_definition() -> WorldDefinition:
	return _world


func get_world_id() -> StringName:
	return _world_id


func get_hook_host() -> HookHost:
	return _hook_host


func get_audio() -> AudioManager:
	return _args.get("audio", null) as AudioManager


func get_ui_host() -> ExploreHud:
	return _ui_host


func get_board() -> ExploreObjectView:
	return _board


func get_gate() -> ExploreObjectView:
	return _gate


## 배치기 결과(HubProps.apply — {placed, skipped, instances, colliders, triangles, particles, warnings})
func get_props_report() -> Dictionary:
	return _props_report.duplicate()


## 허브 변화 결과 {노드 이름: 보임}
func get_state_props() -> Dictionary:
	return _state_props.duplicate()


## NPC 머리 위 표시 값(MissionService.npc_indicator — &"new"·&"in_progress"·&"done"·&"")
func get_npc_indicator(npc_id: StringName) -> StringName:
	var l: Label3D = _indicators.get(npc_id, null) as Label3D
	if l == null or not l.visible:
		return &""
	return StringName(String(l.get_meta(&"boko_indicator", "")))


func get_indicator_label(npc_id: StringName) -> Label3D:
	return _indicators.get(npc_id, null) as Label3D


func get_busy() -> StringName:
	return _busy


func is_first_entry() -> bool:
	return _first_entry


## 대상(NPC·게시판·정거장) 머리 위 자리 — HUD 상호작용 말풍선·길 안내
func get_target_bubble_position(target_id: StringName) -> Vector3:
	var npc: NpcView = get_npc(target_id)
	if npc != null:
		return npc.get_bubble_position()
	var obj: ExploreObjectView = _board if target_id == BOARD_TARGET else (_gate if target_id == GATE_TARGET else null)
	if obj != null and obj.is_inside_tree():
		return obj.global_position + Vector3.UP * (obj.size.y + 0.6)
	return global_position


## 탐험 HUD와 서로 잇는다(HUD._ready 또는 허브 진입 때 — 먼저 붙은 쪽이 나중 쪽을 그룹으로 찾는다)
func bind_ui_host(hud: ExploreHud) -> void:
	if hud == null or _ui_host == hud:
		return
	if _ui_host != null and is_instance_valid(_ui_host):
		_ui_host.detach_hub(self)
	_ui_host = hud
	hud.attach_hub(self)
	if _busy == &"cutscene":
		hud.set_hud_visible(false)


func unbind_ui_host(hud: ExploreHud) -> void:
	if _ui_host == hud:
		_ui_host = null


## 컷신 재생(첫 진입·다시 보기·미션 — trigger = CutsceneContext.trigger). 이미 재생 중이거나 월드·HookHost가 없으면 false
func play_cutscene(script_id: StringName, trigger: StringName = &"world_intro", mission_id: StringName = &"") -> bool:
	if _world == null or _hook_host == null or script_id == &"" or _busy == &"cutscene":
		return false
	if _busy == &"dialogue" and _dialogue_node != null and is_instance_valid(_dialogue_node):
		_dialogue_node.skip()
	var ctx := CutsceneContext.new()
	ctx.cutscene_id = script_id
	ctx.trigger = trigger
	ctx.mission_id = mission_id
	_cutscene_trigger = trigger
	if _player != null and _player.is_inside_tree():
		_cutscene_return = Transform3D(Basis.looking_at(_player.get_facing()), _player.global_position)
	var args: Dictionary = {"world_id": _world_id, "script_id": script_id, "context": ctx}
	var node: Control = _ui_host.open_overlay(&"cutscene", args) if _ui_host != null else null
	_cutscene_from_ui = node != null
	if node == null:
		node = _open_local_overlay(&"cutscene", args)
	_cutscene_node = node as CutsceneOverlay
	_hook_host.set_cutscene_view(_cutscene_node)
	_set_busy(&"cutscene")
	if _ui_host != null:
		_ui_host.set_hud_visible(false)
	_set_indicators_visible(false)   # 컷신 동안 머리 위 표시 숨김 — 끝나면 _refresh_indicators가 다시
	cutscene_started.emit(script_id)
	_hook_host.run_cutscene(_world, script_id, ctx)
	return true


## NPC에게 말 걸기: 새 미션 = intro_keys → 미션 패널 · 진행 중 = 바로 미션 패널 · 그 밖 = 잡담(idle_line_keys). 대화 상자를 돌려준다(없으면 null)
func talk_to(npc_id: StringName) -> DialogueBox:
	if _world == null or _busy != &"" or get_npc(npc_id) == null:
		return null
	var spec: Dictionary = dialogue_for(npc_id)
	var keys: PackedStringArray = spec["line_keys"]
	var mission_id: StringName = spec["mission_id"]
	if keys.is_empty():
		if mission_id != &"":
			_open_mission_panel(npc_id)
		return null
	return _open_dialogue(npc_id, keys, mission_id)


## {line_keys: PackedStringArray, mission_id: StringName, state: StringName} — NPC 대사 고르기(MissionService.get_offer)
func dialogue_for(npc_id: StringName) -> Dictionary:
	var out: Dictionary = {"line_keys": PackedStringArray(), "mission_id": &"", "state": &"none"}
	var def: NpcDefinition = _world.find_npc(npc_id) if _world != null else null
	var offer: MissionOffer = _services.missions.get_offer(npc_id) if _services != null and _services.missions != null else null
	var state: StringName = offer.state if offer != null else &"none"
	out["state"] = state
	if offer != null and offer.mission != null and state == &"available":
		out["line_keys"] = PackedStringArray(offer.mission.intro_keys)
		out["mission_id"] = offer.mission.mission_id
	elif offer != null and offer.mission != null and state == &"accepted":
		out["mission_id"] = offer.mission.mission_id
	elif def != null:
		out["line_keys"] = PackedStringArray(def.idle_line_keys)
	return out


## 모험 게시판 → 스테이지 선택(`stage_select {world_id}` — HUD·UIManager가 있을 때만)
func open_stage_select() -> Control:
	if _ui_host == null:
		return null
	return _ui_host.open_overlay(&"stage_select", {"world_id": _world_id})


## (P6-F1 BUG-0079) 길 안내 키(InputManager.GUIDE_TOGGLE — 기본 G, EXPLORE 맨 위일 때만 옴) = 미션 추적 카드 누름과 같은 길.
## 대화 · 컷신 중에는 하지 않는다(추적 카드도 그때 HUD와 함께 가려짐)
func _on_input_action(action: StringName) -> void:
	if action == InputManager.GUIDE_TOGGLE and _busy == &"":
		toggle_guide()


## 길 안내(바닥 반짝이 길)를 켜고 끈다 — 미션 추적 카드 · 길 안내 키
func toggle_guide() -> void:
	if _guide != null:
		hide_guide()
	else:
		show_guide(0.0)


## 다음 목표(새 미션 NPC → 진행 중 NPC → 게시판)까지 바닥에 점 길. seconds > 0이면 그 뒤 저절로 사라짐(첫 진입 5 s)
func show_guide(seconds: float) -> bool:
	hide_guide()
	_guide_target = guide_target()
	if _guide_target == &"" or _player == null:
		return false
	var to: Vector3 = get_target_bubble_position(_guide_target)
	var from: Vector3 = _player.global_position if _player.is_inside_tree() else _player.position
	var flat := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var dist: float = flat.length()
	if dist < GUIDE_STEP * 2.0:
		return false
	var spots: PackedVector3Array = _guide_spots(from, to, dist)
	if spots.is_empty():
		return false
	_guide = Node3D.new()
	_guide.name = "GuidePath"
	add_child(_guide)
	# 점 = 밝은 원판 + 짙은 테(밝은 돌길 · 광장 위에서도 또렷하게 — D-193). 메시 하나
	var shape := LowPolyMeshBuilder.new()
	shape.color = GUIDE_RIM
	shape.add_cylinder(0.185, 0.165, 0.018, 12, Vector3(0.0, -0.015, 0.0), false, true)
	shape.color = _palette_color(&"glow_star")
	shape.add_cylinder(0.14, 0.135, 0.012, 12, Vector3(0.0, 0.003, 0.0), false, true)
	var mat: StandardMaterial3D = LowPolyPalette.make_vertex_material(Color.WHITE)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mesh: ArrayMesh = shape.commit(mat)
	for i: int in range(spots.size()):
		var dot := MeshInstance3D.new()
		dot.name = "Dot%d" % (i + 1)
		dot.mesh = mesh
		dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_guide.add_child(dot)
		dot.global_position = spots[i] + Vector3.UP * 0.04
	_guide_left = seconds
	return true


## (P6-EX RB-12) 길 안내 점 자리: GuidePath(막히면 꺾고 → Chaikin → 같은 간격). 물리가 아직 아무것도 못 보면(첫 프레임·땅 없음) 옛 직선
func _guide_spots(from: Vector3, to: Vector3, dist: float) -> PackedVector3Array:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state if is_inside_tree() else null
	var probe: Callable = func(a: Vector3, b: Vector3) -> Dictionary: return GuidePath.physics_probe(space, a, b)
	var line: PackedVector3Array = GuidePath.plan(from, to, GUIDE_STEP, GUIDE_STEP, GUIDE_MAX_DOTS * 2, probe)
	if line.size() >= 3:
		return GuidePath.resample(GuidePath.smooth(line), GUIDE_STEP, GUIDE_MAX_DOTS)
	var out := PackedVector3Array()
	var dir: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z) / dist
	for i: int in range(1, mini(int(dist / GUIDE_STEP), GUIDE_MAX_DOTS)):
		var p: Vector3 = from + dir * (float(i) * GUIDE_STEP)
		out.append(Vector3(p.x, _ground_y(p), p.z))
	return out


func hide_guide() -> void:
	if _guide != null and is_instance_valid(_guide):
		_guide.queue_free()
	_guide = null
	_guide_left = 0.0


func is_guide_visible() -> bool:
	return _guide != null


func get_guide_target() -> StringName:
	return _guide_target if _guide != null else &""


func get_guide_dot_count() -> int:
	return _guide.get_child_count() if _guide != null else 0


## 길 안내 목표: 새 미션 NPC → 진행 중 NPC → 모험 게시판
func guide_target() -> StringName:
	var wants: Array[StringName] = [&"new", &"in_progress"]
	for want: StringName in wants:
		if _world != null:
			for def: NpcDefinition in _world.npcs:
				if _npcs.has(def.npc_id) and _indicator_value(def.npc_id) == want:
					return def.npc_id
	return BOARD_TARGET if _board != null else &""


## 리그 상태를 쉬기로(HookHost — 컷신이 끝난 뒤)
func reset_actor_rigs() -> void:
	if _player != null and _player.get_rig() != null:
		_player.get_rig().play_state(&"idle", {})
	for k: Variant in _npcs.keys():
		var npc: NpcView = _npcs[k] as NpcView
		if npc != null and npc.get_rig() != null:
			npc.get_rig().play_state(&"idle", {})


# ------------------------------------------------------------------------------------------------ P4 내부
func _resolve_world() -> void:
	_world = _args.get("world", null) as WorldDefinition
	_world_id = StringName(String(_args.get("world_id", "")))
	if _world == null and _world_id != &"" and _services != null and _services.worlds != null:
		var rw: RegisteredWorld = _services.worlds.get_world(_world_id)
		_world = rw.world if rw != null else null
	if _world != null:
		_world_id = _world.world_id
		var pal: Dictionary = _world.theme.get("palette", {}) as Dictionary
		var top: Variant = pal.get("sky_top", null)
		if top is String and Color.html_is_valid(top):
			sky_color = Color.html(top)


## (D-193) 길이 닿을 자리: 게시판 · 정거장 · NPC · 부딪히는 명소(광장에서 갈 만한 곳)
func _path_stops(placer: HubProps) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var names: Array[String] = [_world.hub_stage_board_anchor, GATE_MARKER]
	for def: NpcDefinition in _world.npcs:
		names.append(def.hub_anchor)
	for n: String in names:
		var marker: Node3D = _content.find_child(n, true, false) as Node3D if not n.is_empty() else null
		if marker != null:
			out.append({"at": HubProps._to_ancestor(marker, _content).origin, "radius": 0.3})
	for it: Dictionary in placer.get_placed():
		if bool(it.get("later", false)):                      # 나중에야 보이는 것(허브 변화)으로는 길을 내지 않는다 — 빈 풀밭에서 끊긴 길이 된다
			continue
		if it["generator"] == &"house_small":                  # 집은 문 앞까지(앞 = −Z)
			for xf: Transform3D in (it["spots"] as Array[Transform3D]):
				out.append({"at": xf * Vector3(0.0, 0.0, (it["mesh"] as Mesh).get_aabb().position.z - 0.15), "radius": 0.36})
		if bool(it["collide"]) and ProceduralAssetLibrary.category_of(it["generator"]) == &"landmark":
			for xf: Transform3D in (it["spots"] as Array[Transform3D]):
				out.append({"at": xf.origin, "radius": clampf((it["mesh"] as Mesh).get_aabb().size.x * 0.5, 0.8, 3.0)})
	return out


## 허브 변화(state_props)에 걸린 소품에 표시(D-193): later = **나중에 나타난다**(visible_when — 길 · 밑동 풀을 미리 만들지 않게) ·
## changes = 보였다 숨었다 한다(제 접지 그림자를 따로 가진다 — 나머지는 한 메시로 모음)
func _mark_later_props(placer: HubProps) -> void:
	var later: Dictionary = {}
	var changes: Dictionary = {}
	for sp: Variant in _world.state_props:
		var node_name: String = String((sp as Dictionary).get("node", ""))
		changes[node_name] = true
		if (sp as Dictionary).get("visible_when", null) is Dictionary:
			later[node_name] = true
	for it: Dictionary in placer.get_placed():
		it["later"] = later.has(String((it["holder"] as Node).get_parent().name))
		var up: Node = (it["holder"] as Node).get_parent()
		while up != null and up != _content and not bool(it.get("changes", false)):
			it["changes"] = changes.has(String(up.name))
			up = up.get_parent()


## 배치기(P4-W CR-W4): 허브 씬 인스턴스 직후, 마커 읽기 전에
func _apply_props() -> void:
	_props_report = {}
	if _world == null or _content == null or _world.hub_props.is_empty():
		return
	if _services == null or _services.assets == null:
		return
	var placer: HubProps = HubProps.from_assets(_services.assets, HubProps.library_for(_world), _services.logger)
	_props_report = placer.apply_world(_world, _content)
	_mark_later_props(placer)
	var decor: Node3D = HubDecor.build(placer.library(), StringName(String(_world.theme.get("tile_style", "grass"))), placer.get_placed(), _path_stops(placer))
	_content.add_child(decor)
	_life = decor.get_node_or_null(HubDecor.LIFE_NAME) as HubLife
	if _life != null:
		_life.add(get_node_or_null(^"Environment/CloudSea") as Node3D, HubLife.SPIN, 0.0022)


## 게시판(hub.stage_board_anchor)·바람길 정거장(GATE_MARKER) 상호작용 — 모양·충돌은 허브 소품(hub.props)이 이미 그렸다
func _spawn_hub_objects() -> void:
	if _world == null:
		return
	if _world.hub_stage_board_anchor != "":
		_board = _object_at(_world.hub_stage_board_anchor, BOARD_TARGET, BOARD_SIZE, 1.3)
	_gate = _object_at(GATE_MARKER, GATE_TARGET, GATE_SIZE, 1.6)


func _object_at(marker_name: String, target: StringName, box: Vector3, radius: float) -> ExploreObjectView:
	var marker: Node3D = _find(marker_name)
	if marker == null:
		return null
	var obj := ExploreObjectView.new()
	obj.name = "Use_" + marker_name
	obj.target_id = target
	obj.size = box
	obj.with_body = false
	obj.interact_radius = radius
	add_child(obj)
	obj.global_transform = Transform3D(marker.global_basis.orthonormalized(), marker.global_position)
	return obj


## 도착 자리: args anchor(그 마커 앞 ANCHOR_STAND_OFF m에서 마커 쪽을 보고) → 생성 지점
func _place_player_at_arrival() -> void:
	var anchor: String = String(_args.get("anchor", ""))
	var marker: Node3D = _find(anchor) if anchor != "" and SchemaReader.is_marker_name(anchor) else null
	var spawn_name: String = _world.hub_player_spawn if _world != null and _world.hub_player_spawn != "" else SPAWN_MARKER
	if marker == null or anchor == spawn_name:
		_player.place_at(_spawn_xform.origin, -_spawn_xform.basis.z)   # 비었거나 생성 지점이면 그 자리 그대로
		return
	var fwd: Vector3 = -marker.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 1e-6 else Vector3.FORWARD
	var at: Vector3 = marker.global_position + fwd * ANCHOR_STAND_OFF
	_player.place_at(at, -fwd)


## 허브 변화(hub.state_props): 보임 = (visible_when이 없거나 충족) ∧ (hidden_when이 없거나 미충족)(P5 — DATA_MODEL §8.2.2 v0.7.11) —
## 충돌 함께(HubProps.set_subtree_enabled)
func _apply_state_props() -> void:
	_state_props = {}
	if _world == null or _content == null:
		return
	var view: ProgressView = _services.save.get_progress_view() if _services != null and _services.save != null else ProgressView.new()
	var reg: WorldRegistry = _services.worlds if _services != null else null
	var ctx: UnlockContext = UnlockEvaluator.make_context(view, reg)
	for sp: Variant in _world.state_props:
		var d: Dictionary = sp as Dictionary
		var node_name: String = String(d.get("node", ""))
		var node: Node3D = _find(node_name) if SchemaReader.is_marker_name(node_name) else null
		if node == null:
			_warn("state prop node missing", {"node": node_name})
			continue
		var on: bool = state_prop_visible(d, ctx)
		HubProps.set_subtree_enabled(node, on)
		_state_props[node_name] = on


## 허브 변화 하나의 보임(공개 보조 — 시험·진단): visible_when(없거나 null = 참) 충족 ∧ hidden_when(없거나 null = 거짓) 미충족.
## 조건 꼴은 부팅 검증(WorldDefinition — WORLD_*)이 이미 보았다. 읽을 수 없는 조건 = UnlockEvaluator 빈 상태(미충족)
static func state_prop_visible(prop: Dictionary, ctx: UnlockContext) -> bool:
	var vis_spec: Variant = prop.get("visible_when", null)
	var hid_spec: Variant = prop.get("hidden_when", null)
	var shown: bool = true
	if vis_spec is Dictionary:
		shown = UnlockEvaluator.evaluate_dict(vis_spec as Dictionary, ctx).unlocked
	var hidden: bool = false
	if hid_spec is Dictionary:
		hidden = UnlockEvaluator.evaluate_dict(hid_spec as Dictionary, ctx).unlocked
	return shown and not hidden


func _refresh_indicators() -> void:
	if _world == null:
		return
	for k: Variant in _npcs.keys():
		var npc_id: StringName = StringName(k)
		var npc: NpcView = _npcs[k] as NpcView
		var value: StringName = &""
		if _services != null and _services.missions != null:
			value = _services.missions.npc_indicator(npc_id)
		var label: Label3D = _indicators.get(npc_id, null) as Label3D
		if label == null:
			label = _make_indicator()
			npc.add_child(label)
			label.position = Vector3.UP * (NpcView.BUBBLE_HEIGHT + INDICATOR_RISE)
			_indicators[npc_id] = label
		label.set_meta(&"boko_indicator", String(value))
		label.visible = INDICATOR_GLYPHS.has(value)
		if label.visible:
			label.text = String(INDICATOR_GLYPHS[value])
			label.modulate = INDICATOR_COLORS[value]


func _set_indicators_visible(on: bool) -> void:
	for k: Variant in _indicators.keys():
		var l: Label3D = _indicators[k] as Label3D
		if l != null:
			l.visible = on and INDICATOR_GLYPHS.has(StringName(String(l.get_meta(&"boko_indicator", ""))))


func _indicator_value(npc_id: StringName) -> StringName:
	var l: Label3D = _indicators.get(npc_id, null) as Label3D
	return StringName(String(l.get_meta(&"boko_indicator", ""))) if l != null else &""


func _make_indicator() -> Label3D:
	var l := Label3D.new()
	l.name = "Indicator"
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = INDICATOR_FONT
	l.pixel_size = INDICATOR_PIXEL
	l.outline_size = 24
	l.outline_modulate = _palette_color(&"ink")
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var fonts: Dictionary = ThemeFactory.fonts()
	var f: Font = fonts.get("title", null) as Font
	if f != null:
		l.font = f
	return l


## args hook_host(SceneManager가 허브마다 만든 것)를 setup 안에서 이 허브 자식 `HookHost`로 — 이미 부모가 있으면 그대로(두 번 붙이지 않음)
func _adopt_given_hook_host() -> void:
	var given: HookHost = _args.get("hook_host", null) as HookHost
	if given == null:
		return
	_hook_host = given
	if given.get_parent() == null:
		given.name = "HookHost"
		add_child(given)


## 화면 밖 NPC는 처리를 멈춘다(PERFORMANCE_PLAN OFF-2 · LK-T07): 카메라 시야(절두체) 밖 발 위치 = process_mode DISABLED, 안 = INHERIT.
## 충돌·상호작용 영역은 NpcView가 DISABLE_MODE_KEEP_ACTIVE로 남긴다(보코가 등 뒤 NPC를 지나가지 않게). 컷신 동안은 모두 돈다(배우 이동 트윈)
func _update_npc_culling() -> void:
	if _npcs.is_empty() or _camera == null:
		return
	var cam: Camera3D = _camera.get_camera()
	if cam == null or not cam.is_inside_tree():
		return
	var keep_all: bool = _busy == &"cutscene"
	for k: Variant in _npcs.keys():
		var npc: NpcView = _npcs[k] as NpcView
		if npc == null or not npc.is_inside_tree():
			continue
		var on: bool = keep_all or cam.is_position_in_frustum(npc.global_position)
		var mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		if npc.process_mode != mode:
			npc.process_mode = mode


func _attach_hook_host() -> void:
	var given: HookHost = _args.get("hook_host", null) as HookHost
	if given != null:
		_hook_host = given
	elif _hook_host == null and _world != null:
		_hook_host = HookHost.new()
		var rules: ModuleScriptRules = _services.script_rules if _services != null else null
		var logger: BokoLog = _services.logger if _services != null else null
		_hook_host.setup(_services, ModuleScriptLoader.new(rules, logger))
	if _hook_host == null:
		return
	if _hook_host.get_parent() == null:
		_hook_host.name = "HookHost"
		add_child(_hook_host)
	if not _hook_host.cutscene_finished.is_connected(_on_cutscene_finished):
		_hook_host.cutscene_finished.connect(_on_cutscene_finished)


## 진입 흐름(한 프레임 뒤 — 같은 프레임에 SceneManager가 탐험 HUD를 붙이면 컷신·대화를 UIManager로 연다)
func _start_entry_flow() -> void:
	if _entry_flow_done or not is_inside_tree() or _world == null:
		return
	_entry_flow_done = true
	var replay: StringName = StringName(String(_args.get("play_cutscene", "")))
	if replay != &"":
		var trigger: StringName = StringName(String(_args.get(ARG_CUTSCENE_TRIGGER, "")))
		play_cutscene(replay, trigger if trigger != &"" else TRIGGER_WORLD_INTRO)
		return
	var wc: Variant = _args.get(ARG_WORLD_COMPLETE, null)
	if wc is Dictionary:
		if _services != null and _services.progression != null:
			_services.progression.mark_world_entered(_world_id)   # 처음 왔어도 기록만(오프닝은 다시 보기로 — N-E1-05)
		_begin_world_complete(wc as Dictionary)
		return
	if _services != null and _services.progression != null and _services.progression.mark_world_entered(_world_id):
		_first_entry = true
		if _world.hub_intro_cutscene != &"" and play_cutscene(_world.hub_intro_cutscene, &"world_intro"):
			return
		_after_intro()
		return
	var outro: StringName = StringName(String(_args.get("outro_mission", "")))
	if outro != &"":
		_play_outro(outro)


func _after_intro() -> void:
	if not _first_entry:
		return
	show_guide(GUIDE_SEC)
	if _ui_host != null:
		_ui_host.show_controls_card()


## 미션 끝: ① 완료 대사(outro_keys) → ② (P6-EX — MODULE_SYSTEM §6.2 "미션 완료 직후") 그 미션 outro_cutscene(trigger mission_outro).
## 무엇이든 시작했으면 true(대사·컷신 둘 다 없음 = false)
func _play_outro(mission_id: StringName) -> bool:
	var m: MissionDefinition = _world.find_mission(mission_id)
	if m == null:
		return false
	_outro_mission = mission_id
	_outro_cutscene = m.outro_cutscene
	if not m.outro_keys.is_empty() and get_npc(m.npc_id) != null \
			and _open_dialogue(m.npc_id, PackedStringArray(m.outro_keys), &"") != null:
		return true
	return _play_outro_cutscene()


func _play_outro_cutscene() -> bool:
	var script_id: StringName = _outro_cutscene
	_outro_cutscene = &""
	return script_id != &"" and play_cutscene(script_id, TRIGGER_MISSION_OUTRO, _outro_mission)


# ------------------------------------------------------------------------------------------------ P5-E1 월드 완료 흐름(GM-8)
## 월드 완료 흐름의 지금 단계(&"" 없음 · &"outro" 미션 대사 · &"cutscene" 완료 컷신 · &"after" 끝 화면·월드맵 차례 · &"done") — 시험·진단
func get_world_complete_stage() -> StringName:
	return _wc_stage


## 지금 컷신을 그리는 오버레이(UIManager 모달 또는 이 허브가 그린 것 — 재생 중이 아니면 null) — 시험·진단(trigger = get_context())
func get_cutscene_view() -> CutsceneOverlay:
	return _cutscene_node if _cutscene_node != null and is_instance_valid(_cutscene_node) else null


## 흐름 끝에 띄운 끝 화면(없으면 null) — 시험·진단
func get_ending_screen() -> Control:
	return _ending_node if _ending_node != null and is_instance_valid(_ending_node) else null


## args.world_complete {script_id, then} → ① 미션 대사(outro_mission — 있으면) → ② 완료 컷신 → 끝
func _begin_world_complete(spec: Dictionary) -> void:
	_wc_script = StringName(String(spec.get("script_id", "")))
	var then: StringName = StringName(String(spec.get("then", "")))
	_wc_then = then if then == THEN_ENDING else THEN_WORLD_MAP
	var outro: StringName = StringName(String(_args.get("outro_mission", "")))
	if outro != &"":
		_wc_stage = &"outro"
		if _play_outro(outro):
			return
	_wc_play_cutscene()


## ② trigger world_complete로 completion.cutscene(선언이 없으면 건너뛴다 — finale만 있는 월드). 훅이 없으면 HookHost 대체 카드
func _wc_play_cutscene() -> void:
	_wc_stage = &"cutscene"
	if _wc_script != &"" and play_cutscene(_wc_script, TRIGGER_WORLD_COMPLETE):
		return
	_wc_finish()


## 허브 몫 끝 → 신호 → UI 호스트(탐험 HUD)가 있으면 끝 화면(finale) 또는 월드맵(T5). 없으면 허브에 머문다(F6·시험)
func _wc_finish() -> void:
	if _wc_stage == &"after" or _wc_stage == &"done":
		return
	_wc_stage = &"after"
	world_complete_finished.emit(_world_id, _wc_then)
	if _ui_host == null or not is_instance_valid(_ui_host):
		_wc_stage = &"done"
		return
	if _wc_then == THEN_ENDING:
		var node: Control = _ui_host.open_overlay(ENDING_SCREEN, {"world_id": _world_id})
		if node != null and node.has_signal(&"closed"):
			_ending_node = node
			node.connect(&"closed", _on_ending_closed, CONNECT_ONE_SHOT)
			return
		_warn("ending screen could not be opened — going to the world map", {"world_id": String(_world_id)})
	_wc_to_world_map()


func _on_ending_closed() -> void:
	_ending_node = null
	_wc_to_world_map()


## ④ 월드맵(GameManager T5 — 화면은 흐름 요청만, R-19)
func _wc_to_world_map() -> void:
	_wc_stage = &"done"
	if _services != null and _services.game != null:
		_services.game.open_world_map()


func _open_dialogue(npc_id: StringName, keys: PackedStringArray, mission_id: StringName) -> DialogueBox:
	var args: Dictionary = {"npc_id": npc_id, "line_keys": keys, "mission_id": mission_id}
	var node: Control = _ui_host.open_overlay(&"dialogue", args) if _ui_host != null else null
	if node == null:
		node = _open_local_overlay(&"dialogue", args)
	var box: DialogueBox = node as DialogueBox
	if box == null:
		return null
	box.bind_host(_hook_host, _world)
	box.finished.connect(_on_dialogue_finished.bind(npc_id, mission_id), CONNECT_ONE_SHOT)
	_dialogue_node = box
	_set_busy(&"dialogue")
	var npc: NpcView = get_npc(npc_id)
	if npc != null and _player != null and _player.is_inside_tree():
		npc.face_toward(_player.global_position)
		if _camera != null:
			_camera.frame_two_shot(_player, npc, 0.4)
	return box


func _on_dialogue_finished(skipped: bool, npc_id: StringName, mission_id: StringName) -> void:
	_dialogue_node = null
	_set_busy(&"")
	if _camera != null:
		_camera.set_mode(CameraController.Mode.EXPLORE_FOLLOW)
	if mission_id != &"" and _services != null and _services.missions != null:
		_services.missions.mark_intro_seen(mission_id)
	dialogue_finished.emit(npc_id, mission_id, skipped)
	if mission_id != &"":
		_open_mission_panel(npc_id)
	elif _play_outro_cutscene():
		return                               # (P6) 미션 대사 → 미션 끝 컷신 → (월드 완료 흐름이면) 완료 컷신
	elif _wc_stage == &"outro":
		_wc_play_cutscene()                  # GM-8: 미션 대사 → 완료 컷신


func _open_mission_panel(npc_id: StringName) -> void:
	var offer: MissionOffer = _services.missions.get_offer(npc_id) if _services != null and _services.missions != null else null
	if offer == null or offer.mission == null:
		return
	mission_offer_ready.emit(offer)
	if _ui_host != null:
		_ui_host.open_overlay(&"mission_panel", {"offer": offer, "mode": &"offer", "stage_id": offer.next_stage_id,
				ARG_START_MISSION: start_mission})


func _on_cutscene_finished(script_id: StringName, skipped: bool) -> void:
	if _busy != &"cutscene":
		return
	if _hook_host != null:
		_hook_host.set_cutscene_view(null)
	if _cutscene_node != null and is_instance_valid(_cutscene_node):
		if _cutscene_from_ui and _ui_host != null:
			_ui_host.close_overlay(&"cutscene")
		else:
			_cutscene_node.queue_free()
	_cutscene_node = null
	_set_busy(&"")
	var trigger: StringName = _cutscene_trigger
	_cutscene_trigger = &""
	var back: Transform3D = _spawn_xform
	if trigger == TRIGGER_MISSION_INTRO or trigger == TRIGGER_MISSION_OUTRO:
		back = _cutscene_return                                   # 미션 컷신은 보코를 컷신 전 자리(NPC 앞)로 — 시작 지점 아님
	if _player != null and _player.is_inside_tree():
		_player.place_at(back.origin, -back.basis.z)
	if _camera != null:
		_camera.snap(true)
	if _ui_host != null:
		_ui_host.set_hud_visible(true)
		if skipped:
			_ui_host.show_toast(STORY_REPLAY_KEY)
	_refresh_indicators()
	cutscene_ended.emit(script_id, skipped)
	if _wc_stage == &"cutscene":
		_wc_finish()                         # GM-8: 완료 컷신(건너뛰기·대체 카드·시간 초과 모두) → 끝 화면 또는 월드맵
		return
	if trigger == TRIGGER_MISSION_INTRO:
		_enter_pending_stage()               # (P6) 미션 시작 컷신 → 스테이지
		return
	if trigger == TRIGGER_MISSION_OUTRO:
		if _wc_stage == &"outro":
			_wc_play_cutscene()              # (P6) 미션 끝 컷신 → 월드 완료 컷신
		return
	_after_intro()


func _set_busy(what: StringName) -> void:
	_busy = what
	if _player != null:
		_player.set_input_enabled(what == &"")


## HUD·UIManager 등록이 없을 때(F6·시험) 대화·컷신 오버레이를 이 허브의 CanvasLayer에 직접
func _open_local_overlay(screen_id: StringName, args: Dictionary) -> Control:
	if not LOCAL_OVERLAYS.has(screen_id):
		return null
	if _overlay_layer == null:
		_overlay_layer = CanvasLayer.new()
		_overlay_layer.name = "HubOverlays"
		_overlay_layer.layer = OVERLAY_LAYER
		add_child(_overlay_layer)
	var packed: PackedScene = load(String(LOCAL_OVERLAYS[screen_id])) as PackedScene
	var node: Control = packed.instantiate() as Control if packed != null else null
	if node == null:
		return null
	if node.has_method("setup"):
		node.call("setup", _services, args)
	node.theme = ThemeFactory.build(ThemeOptions.for_text_size(_text_size()))   # UIManager 밖이라 테마를 직접(같은 Theme 공장)
	_overlay_layer.add_child(node)
	return node


func _text_size() -> String:
	if _services == null or _services.settings == null:
		return "normal"
	var v: Variant = _services.settings.get_settings().get_value("accessibility", "text_size")
	return String(v) if v != null else "normal"


func _ground_y(p: Vector3) -> float:
	if not is_inside_tree():
		return p.y
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 4.0, p + Vector3.DOWN * 6.0)
	q.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	var hit: Dictionary = space.intersect_ray(q)
	return (hit["position"] as Vector3).y if not hit.is_empty() else p.y


# ================================================================================================ P6-EX
## 바람방울(HubBells) — 없으면 null
func get_bells() -> HubBells:
	return _bells


## (P6-EX — MODULE_SYSTEM §6.2 "미션 수락 직후") 미션 시작: 수락(MissionService.accept — 저장·알림은 서비스) → 이번에 처음 받은 미션이고
## intro_cutscene이 있으면 미션 패널을 닫고 컷신(trigger mission_intro) → 끝나면(건너뛰어도) 스테이지(GameManager.enter_stage). 컷신이 없으면 바로
## 스테이지. 미션 패널이 args "start_mission"으로 받아 「시작!」에서 부른다(CR-EX-1 — 패널 = P6-ED 소유). 수락·입장 실패 = false
func start_mission(mission_id: StringName, stage_id: StringName) -> bool:
	if _services == null or _services.missions == null or _services.game == null or stage_id == &"":
		return false
	var first: bool = _services.missions.mission_state(mission_id) == &"available"
	if not _services.missions.accept(mission_id).ok:
		return false
	var m: MissionDefinition = _world.find_mission(mission_id) if _world != null else null
	if first and m != null and m.intro_cutscene != &"":
		_pending_stage = stage_id
		if _ui_host != null:
			_ui_host.close_overlay(&"mission_panel")
		if play_cutscene(m.intro_cutscene, TRIGGER_MISSION_INTRO, mission_id):
			return true
		_pending_stage = &""
	return _services.game.enter_stage(stage_id).ok


func get_pending_stage() -> StringName:
	return _pending_stage


func _enter_pending_stage() -> void:
	var sid: StringName = _pending_stage
	_pending_stage = &""
	if sid != &"" and _services != null and _services.game != null:
		var r: Result = _services.game.enter_stage(sid)
		if not r.ok:
			_warn("stage could not be entered after the mission cutscene", {"stage_id": String(sid),
					"code": String(r.error.code) if r.error != null else ""})


func _attach_bells() -> void:
	if _world == null or _content == null or _world.hub_collectibles.is_empty() or _bells != null:
		return
	_bells = HubBells.new()
	_bells.name = "WindBells"
	add_child(_bells)
	_bells.setup(_services, _world_id, _content, HubProps.library_for(_world).palette, _reduce_motion())
	_bells.set_player(_player)
	_bells.bell_picked.connect(_on_bell_picked)


## 소리 짝(CR-SN-2): 방울이 사라지고 HUD 수가 오른다 + 바람방울 소리
func _on_bell_picked(_collectible_id: StringName, _value: Dictionary) -> void:
	if _sfx != null:
		_sfx.play_wind_bell()


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


## 허브 리그(보코·NPC)에 움직임 줄이기 — set_reduce_motion = CharacterRig 계약 메서드(P6-I0 — ARCHITECTURE v0.9.18 §9.1, 기본 = 아무것도 안 함)
func _apply_rig_motion() -> void:
	var on: bool = _reduce_motion()
	var rigs: Array[CharacterRig] = [_player.get_rig() if _player != null else null]
	for k: Variant in _npcs.keys():
		var npc: NpcView = _npcs[k] as NpcView
		rigs.append(npc.get_rig() if npc != null else null)
	for rig: CharacterRig in rigs:
		if rig != null:
			rig.set_reduce_motion(on)
	if _bells != null:
		_bells.set_reduce_motion(on)
	if _life != null:
		_life.set_reduce_motion(on)


## 직접 그리는 3D 색(머리 위 표시 윤곽·길 안내 점) — UiTokens.palette(고대비 설정 — CR-AX-4)
func _palette_color(name_key: StringName) -> Color:
	var hc: bool = false
	if _services != null and _services.settings != null:
		hc = bool(_services.settings.get_settings().get_value("accessibility", "high_contrast"))
	return UiTokens.palette(hc).get(name_key, UiTokens.INK) as Color


## (OD-11) 땅 클릭: 카메라 시선이 처음 닿는 지형(LAYER_WORLD)이 걸을 수 있는 면이면 그 자리로 걷기 + 자리 표시
func _walk_to_ground(screen_pos: Vector2) -> bool:
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null or _player == null:
		return false
	var from: Vector3 = cam.project_ray_origin(screen_pos)
	var q := PhysicsRayQueryParameters3D.create(from, from + cam.project_ray_normal(screen_pos) * CLICK_RAY_LENGTH)
	q.collision_mask = PlayerTuning.bit(PlayerTuning.LAYER_WORLD)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or (hit["normal"] as Vector3).y < CLICK_MIN_NORMAL_Y:
		return false
	var point: Vector3 = hit["position"] as Vector3
	if not _player.walk_to(point):
		return false
	_walk_use = null
	_show_click_mark(point)
	return true


## (OD-11) 먼 대상: 그 대상 앞(WALK_TO_TARGET_STOP)까지 걸어가서 닿으면 말 걸기
func _walk_toward(it: Interactable) -> void:
	if it == null or not it.is_inside_tree() or not _player.walk_to(it.global_position, WALK_TO_TARGET_STOP):
		_say_go_closer()
		return
	_walk_use = it
	_hide_click_mark()


func _on_walk_finished(reason: StringName) -> void:
	_hide_click_mark()
	var it: Interactable = _walk_use
	_walk_use = null
	if it == null or not is_instance_valid(it):
		return
	if reason == &"arrived" and _clicks_allowed() and _player.can_reach(it):
		_player.interact_with(it, true)
	elif reason != &"cancelled":
		_say_go_closer()                     # 막힘·끼임·시간 초과 — 가까이 가서 눌러 봐


func get_click_mark() -> MeshInstance3D:
	return _click_mark if _click_mark != null and _click_mark.visible else null


func _show_click_mark(point: Vector3) -> void:
	if _click_mark == null:
		_click_mark = MeshInstance3D.new()
		_click_mark.name = "ClickMark"
		var ring := TorusMesh.new()
		ring.inner_radius = 0.18
		ring.outer_radius = 0.28
		ring.rings = 16
		ring.ring_segments = 6
		var mat := StandardMaterial3D.new()
		mat.albedo_color = _palette_color(&"glow_star")
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material = mat
		_click_mark.mesh = ring
		_click_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_click_mark)
	_click_mark.visible = true
	_click_mark.global_position = point + Vector3.UP * 0.04


func _hide_click_mark() -> void:
	if _click_mark != null:
		_click_mark.visible = false
