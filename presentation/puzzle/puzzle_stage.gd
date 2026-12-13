class_name PuzzleStage
extends Node3D
## 퍼즐 3D 씬 루트(ARCHITECTURE §7.2 — CodingEditorScreen의 BoardViewport 안, PAUSABLE §7.1). P3-C 단계 2(엔진 연결은 P3-G 단계 3).
## 씬 루트 계약(§4.3·§7.4 S5·§5.14.3 PUZZLE 행): SceneManager가 add_child 전에 setup(services, args)를 부른다.
## args = {session} + 선택 rig(CharacterRig — 시험이 RecordingRig를 넣는다). 4인수 꼴은 없다(Queen D-057 CR-7).
## 트리(§7.2, 코드로 만든다): BoardPresenter(BoardView·Entities·ActorView) · CameraRig(CameraController — 보드 프리셋) ·
## Environment(WorldEnvironment + 주 방향광 — own_world_3d라 메뉴·허브와 섞이지 않음) · Backdrop(모듈 배경 씬 — P4-R, 아래).
## **(P4-R 단계 3)** 월드 표현을 퍼즐에 건다(PHASE4_STEP3_BRIEF §3.3 "모듈 backdrop·테마 팔레트" · P4-W CR-W1):
##   · 테마 팔레트 = world.json theme.palette(DATA_MODEL §8.2.1 — sky·tile·accent·fog) 위에 스테이지 presentation.theme_override.palette(§7.12)를 칸별로
##     덮은 것 → LowPolyPalette.from_theme → 절차 라이브러리(타일·소품 색)·하늘 배경. 월드를 모르면 Core 기본 팔레트(P3와 같다).
##   · NPC 겉모습 = RigFactory.set_npc_looks(RigFactory.npc_looks_from(world.npcs))(CR-W1 — 보드 NPC가 허브와 같은 몸 색·액세서리).
##   · 배경 = presentation.backdrop_scene(모듈의 스크립트 없는 장식 씬 — D-008·D-030, 부팅 검증을 지난 것)을 AssetLoaderPort.resolve(월드 루트)·
##     load_now(&"stage")로 불러 Backdrop 노드 아래 하나. 못 불러오면 WARN 한 번 + 배경 없이(아이에게 오류 없음). W1 스테이지는 모두 null.
##   · 셸 AudioManager(args.audio — SceneManager content_args) = get_audio() — 퍼즐 화면의 편집기 소리(EditorSfx)가 쓴다.
## 리그 = args.rig → RigFactory.from_assets(services.assets).create("core.rig.boko")(§9.2 — 구현 클래스 이름을 모른다).
## 품질 = settings display.quality → QualityPresets.apply(그림자·glow·발밑 그림자 — PERFORMANCE_PLAN §6), display 설정이 바뀌면 다시.
## 퍼즐 그림자 최대 거리 = max(표 값 — medium은 "퍼즐 20 m"(PERFORMANCE_PLAN §5.4 SH-3)·high 50 m, 카메라 → 맞춤 상자의 가장 먼 꼭짓점 + 2 m).
##   첫날 스파이크 실측(메모 §2): 8×8 보드에서 보드 카메라가 보드 가운데에서 23.9 m라 20 m면 보드 전체가 그림자 거리 밖 → medium 그림자 0.
## glow는 퍼즐 SubViewport에서 끈다(스파이크: high glow를 켜면 own_world_3d SubViewport 화소 81 %가 순백 — 하늘이 하얗게 날아가고 보드가 번짐.
##   세기 0.3·부드러운 빛으로 바꿔도 같음). §6 표 "high glow 켬(약하게)"와 다름 — 메모 N-C16, 정본 반영 요청.
## 시작 소개(UI_UX_SPEC §4.7): 처음 트리에 들어오면 카메라가 보코 가까이에서 보드 전체로 1.2 s + 목표·아이템이 차례로 반짝(누르면 건너뜀 — 화면이 skip_intro).
## **엔진 연결(P3-G 단계 3 — N-C14)**: setup에서 어댑터를 만든 뒤 session.bind_presenter(어댑터) 1회(세션이 디스패처·디버거·컨트롤러를 만들고
## prepare — 보드가 처음 자리로 sync_to). _process가 매 프레임 controller.tick(delta)(CE §6.7 — 여기 한 곳에서만). 이 노드는 PAUSABLE이라
## 트리 일시정지 동안 tick·트윈이 함께 멈춘다. 실행 중 게임 상태 변화(CE §6.9): GameManager.overlay_changed(PAUSED) → pause/resume(&"menu")
## (트리는 만지지 않는다 — R-18) · 창 포커스 잃음 → 설정 gameplay.auto_pause_on_focus_loss면 pause/resume(&"focus") · 속도 = 설정
## gameplay.execution_speed(바뀌면 다시 — 다음 트윈부터, LIM-T5). 세션 닫기(close_stage)는 GameManager 몫(GM-4·R-19) — 이 노드는 부르지 않는다.
## teardown()(SceneManager S2 ①): 진행 중 트윈을 죽이고 구독을 끊는다.
## (P3-J 단계 6) 움직임 줄이기(accessibility.reduce_motion — UX-R20 · UI_UX_SPEC §6.15·§7.7 · R-β B6): BoardPresenter가 구름 부풂·흩어짐·상태 튐·
##   반응 튐·수집 떠오름을 즉시 바꿈으로, 소개 반짝임은 크기 튐 없이 같은 시간 동안 고정 테두리 강조(§7.7 — 정본 어긋남 R-β ⑥).
##   그림자 거리는 카메라 맞춤이 바뀔 때마다 다시(board_fit_changed — 위에서 보기·창 크기·90° 돌리기, B23). 소개 중인가 = is_intro_playing()
##   (화면이 BoardFrame을 매 프레임 그리게 — B22). 성능 계측(CR-M1): args.perf_sampler가 있으면 controller.tick 시간 = 스크립트 구간 vm_sim,
##   그 프레임의 실행 기록 수 = set_vm_steps_this_frame(보이는 단계·감지 수 — 보이지 않는 식 단계는 세지 않는 하한, 메모 N-J).
## (P6-AR) ① 타일 무늬: 월드 theme.tile_style → 스테이지 presentation.theme_override.tile_style(문자열일 때만) = 라이브러리 팔레트 tile_style
##   (BoardView가 땅 타일 variant로 — tile_style_of). ② ★★★ 마지막 포즈: StageManager.stage_evaluated(이 세션 스테이지)의 별 수를
##   BoardPresenter.set_outcome_stars로 — 평가가 결과 연출보다 먼저 온다(EC-END1 run_concluded → present_outcome).
## (P6-AR 1b — Queen Q-AR-2 "두리번 시계 = 리그 쉬는 시간 + 컨트롤러가 입력 때 처음부터") 아이 입력 = 퍼즐 보코 reset_idle_timer():
##   이 노드는 보드 SubViewport 안이라 화면 입력을 받지 못한다 → 창(get_window() — SubViewport 위의 창)의 window_input을 구독해 모든 입력을 본다(GUI가 먹은 것 포함 —
##   블록 끌기·단추·키). 입력 = 누름(마우스·터치·키·패드) · 끌기(버튼을 누른 채 움직임 · 터치 끌기). 그냥 마우스를 움직이는 것(호버)은 세지 않는다
##   (손을 얹어만 둬도 8초 두리번이 나오게 — 메모 N-AR11). 리그 구현 이름 대신 has_method(ADR-0010 결정 5).

const BOKO_RIG_KEY: String = "core.rig.boko"
## 조명(허브와 같은 값 — P2-A N-A15 실측: Compatibility에서 팔레트 색이 맞게)
const AMBIENT_ENERGY: float = 0.62
const SUN_ENERGY: float = 0.9
const SUN_COLOR: Color = Color("#FFF6E8")
const SUN_DIRECTION: Vector3 = Vector3(0.45, -0.75, 0.55)
const PUZZLE_SHADOW_DISTANCE: float = 20.0
const SHADOW_DISTANCE_MARGIN: float = 2.0

var _services: AppServices = null
var _session: StageSession = null
var _rig_arg: CharacterRig = null
var _built: bool = false
var _intro_done: bool = false
var _library: ProceduralAssetLibrary = null
var _presenter: BoardPresenter = null
var _adapter: BoardPresenterAdapter = null
var _camera: CameraController = null
var _environment: WorldEnvironment = null
var _sun: DirectionalLight3D = null
var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _controller: ExecutionController = null
var _menu_paused: bool = false
var _focus_paused: bool = false
var _perf: PerfSampler = null
var _frame_trace: int = 0                  # 이번 프레임 실행 기록 수(CR-M1 — set_vm_steps_this_frame)
var _audio: AudioManager = null
var _theme_palette: Dictionary = {}        # 이 보드에 건 팔레트 원본(시험·진단)
var _backdrop: Node3D = null


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_session = args.get("session", null) as StageSession
	_rig_arg = args.get("rig", null) as CharacterRig
	_perf = args.get("perf_sampler", null) as PerfSampler
	_audio = args.get("audio", null) as AudioManager
	_build()


func _ready() -> void:
	_build()
	if _services != null and _services.events != null and not _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.connect(_on_settings_changed)
	if _services != null and _services.stage_manager != null and not _services.stage_manager.stage_evaluated.is_connected(_on_stage_evaluated):
		_services.stage_manager.stage_evaluated.connect(_on_stage_evaluated)
	if _services != null and _services.game != null and not _services.game.overlay_changed.is_connected(_on_overlay_changed):
		_services.game.overlay_changed.connect(_on_overlay_changed)
		if _services.game.has_overlay(GameState.Overlay.PAUSED):
			_on_overlay_changed(GameState.Overlay.PAUSED, true)
	var win: Window = get_window()                                                 # 보드 SubViewport 위의 창(트리 루트 직접 접근 금지 — R-3)
	if win != null and not win.window_input.is_connected(note_input):
		win.window_input.connect(note_input)
	_camera.frame_board(_preset(), _presenter.get_board_view().get_board_size())   # 트리 안 = 실제 뷰포트 비율로 다시 맞춤
	_apply_settings_quality()                                                      # 그림자 거리가 카메라 맞춤을 쓴다 — 맞춘 뒤에
	if not _camera.board_fit_changed.is_connected(_on_board_fit_changed):
		_camera.board_fit_changed.connect(_on_board_fit_changed)
	_apply_settings_motion()
	if not _intro_done:
		_intro_done = true
		_camera.play_board_intro(_presenter.get_actor_view().position)
		_presenter.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)       # 움직임 줄이기면 크기 튐 없이 고정 테두리 강조(§7.7)


func _exit_tree() -> void:
	_disconnect_services()


## 매 프레임 실행 엔진 한 박자(CE §6.7 — delta는 시간 판정에 쓰지 않는다, LIM-T0). 트리 일시정지 중에는 불리지 않는다(PAUSABLE)
func _process(delta: float) -> void:
	if _controller == null:
		return
	if _perf == null:
		_controller.tick(delta)
		return
	_frame_trace = 0
	var t0: int = _perf.now_usec()
	_controller.tick(delta)
	_perf.add_script_usec(&"vm_sim", _perf.now_usec() - t0)
	_perf.set_vm_steps_this_frame(_frame_trace)


## (P6-AR) 평가된 실행(실패 포함) — 이 세션 스테이지의 성공이면 별 수를 다음 성공 연출에(★★★ 마지막 포즈)
func _on_stage_evaluated(result: StageResult, _grant: RewardGrant) -> void:
	if result == null or _presenter == null or _session == null or _session.stage == null:
		return
	if result.stage_id != _session.stage.stage_id:
		return
	_presenter.set_outcome_stars(result.stars if result.success else -1)


## (P6-AR 1b — Q-AR-2) 창 입력 하나: 아이 입력이면 퍼즐 보코의 두리번 시계를 처음부터(리그에 그 기능이 있을 때만)
func note_input(event: InputEvent) -> void:
	if not is_child_input(event) or _presenter == null or _presenter.get_actor_view() == null:
		return
	var rig: CharacterRig = _presenter.get_actor_view().get_rig()
	if rig != null and rig.has_method(&"reset_idle_timer"):
		rig.call(&"reset_idle_timer")


## 두리번 시계를 되돌리는 입력인가: 누름(마우스 버튼 · 키 · 터치 · 패드 버튼) · 끌기(버튼 누른 채 마우스 이동 · 터치 끌기). 호버 이동·뗌·키 반복 = 아님
static func is_child_input(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return (event as InputEventMouseButton).pressed
	if event is InputEventMouseMotion:
		return (event as InputEventMouseMotion).button_mask != 0
	if event is InputEventKey:
		return (event as InputEventKey).pressed and not (event as InputEventKey).echo
	if event is InputEventScreenTouch:
		return (event as InputEventScreenTouch).pressed
	if event is InputEventScreenDrag:
		return true
	if event is InputEventJoypadButton:
		return (event as InputEventJoypadButton).pressed
	return false


## 시작 소개(카메라 1.2 s 물러남 또는 목표 반짝임)가 아직 진행 중인가 — 화면이 그동안 BoardFrame을 매 프레임 그린다(SV-2 ① — B22)
func is_intro_playing() -> bool:
	return (_camera != null and _camera.is_intro_playing()) or (_presenter != null and _presenter.is_sparkle_playing())


## 창 포커스(CE §6.9): 설정 auto_pause_on_focus_loss(기본 true)면 잃을 때 pause(&"focus"), 돌아오면 resume(&"focus")
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			if _controller != null and _auto_pause_on_focus_loss() and not _focus_paused:
				_focus_paused = true
				_controller.pause(&"focus")
		NOTIFICATION_APPLICATION_FOCUS_IN:
			if _controller != null and _focus_paused:
				_focus_paused = false
				_controller.resume(&"focus")


## SceneManager S2 ① — 떠나기 전에: 진행 중 트윈을 모두 죽이고(완료 신호 없음) 구독을 끊는다. 세션·컨트롤러 닫기는 GameManager(GM-4)
func teardown() -> void:
	if is_instance_valid(_presenter):
		_presenter.sync_to(null)
	_disconnect_services()


## 셸 AudioManager(args.audio — 없으면 null)
func get_audio() -> AudioManager:
	return _audio


## 이 보드에 건 테마 팔레트 원본(world.json theme.palette + 스테이지 theme_override — 빈 사전 = Core 기본)
func get_theme_palette() -> Dictionary:
	return _theme_palette.duplicate()


## 모듈 배경 씬 인스턴스(없으면 null)
func get_backdrop() -> Node3D:
	return _backdrop


## 이 보드의 실행 컨트롤러(session.bind_presenter의 값 — 세션이 없으면 null)
func get_controller() -> ExecutionController:
	return _controller


## 이 보드의 CommandPresenterPort 실구현(StageSession.bind_presenter에 넘긴다 — ARCHITECTURE §5.3·§5.14.5)
func get_adapter() -> BoardPresenterAdapter:
	return _adapter


## 보드 카메라(§7.2 트리의 CameraRig)
func get_camera_rig() -> CameraController:
	return _camera


func get_presenter() -> BoardPresenter:
	return _presenter


func get_world_environment() -> WorldEnvironment:
	return _environment


func get_sun() -> DirectionalLight3D:
	return _sun


## 품질 적용(PERFORMANCE_PLAN §6 3D 칸 — 퍼즐 SubViewport 크기·갱신은 BoardFrame 몫). 돌려주는 값 = QualityPresets.apply 기록
func apply_quality(quality: StringName) -> Dictionary:
	_quality = QualityPresets.normalize(quality)
	var report: Dictionary = QualityPresets.apply(_quality, self, null)
	if _environment != null and _environment.environment != null:
		_environment.environment.glow_enabled = false                            # 퍼즐 SubViewport glow 끔(위 머리 주석 — N-C16)
		report["puzzle_glow"] = false
	if _sun != null and _sun.shadow_enabled:
		var base: float = PUZZLE_SHADOW_DISTANCE if _sun.directional_shadow_mode == DirectionalLight3D.SHADOW_ORTHOGONAL \
				else _sun.directional_shadow_max_distance
		_sun.directional_shadow_max_distance = maxf(base, ceilf(_board_far_distance() + SHADOW_DISTANCE_MARGIN))
		report["puzzle_shadow_max_distance"] = _sun.directional_shadow_max_distance
	return report


## 보드 카메라 → 맞춤 상자(보드 + 여백 1칸 + 보코 키)의 가장 먼 꼭짓점 거리(m)
func _board_far_distance() -> float:
	if _camera == null:
		return 0.0
	var eye: Vector3 = _camera.get_board_xform().origin
	var far: float = 0.0
	for c: Vector3 in _camera.board_fit_corners():
		far = maxf(far, eye.distance_to(c))
	return far


func get_quality() -> StringName:
	return _quality


func _build() -> void:
	if _built:
		return
	_built = true
	var reg_world: RegisteredWorld = _registered_world()
	_theme_palette = theme_palette_of(reg_world, _session.stage if _session != null else null)
	_library = ProceduralAssetLibrary.new(LowPolyPalette.from_theme(_theme_palette))
	_library.palette.tile_style = tile_style_of(reg_world, _session.stage if _session != null else null)
	var logger: BokoLog = _services.logger if _services != null else null
	var factory: RigFactory = RigFactory.from_assets(_services.assets, _library, logger) if _services != null else null
	if factory != null and reg_world != null and reg_world.world != null:
		factory.set_npc_looks(RigFactory.npc_looks_from(reg_world.world.npcs))      # P4-W CR-W1 — 보드 NPC 겉모습 = world.json
	var rig: CharacterRig = _rig_arg
	if rig == null and factory != null:
		rig = factory.create(BOKO_RIG_KEY)
		LoadoutResolver.apply(rig, _services.progression if _services != null else null)   # (P6-I0 CR-CS-2) 보드 보코 = 지금 장착(허브와 같은 함수)
	var stage: Dictionary = {}
	var snapshot: BoardSnapshot = null
	if _session != null:
		if _session.stage != null:
			stage = _session.stage.to_dict()
		var world: ProgramWorldPort = _session.get_world()
		if world != null:
			snapshot = world.snapshot()
	_presenter = BoardPresenter.new()
	add_child(_presenter)
	_presenter.build(stage, snapshot, rig, _library, factory)
	_adapter = BoardPresenterAdapter.new(_presenter)
	if _session != null:
		_controller = _session.bind_presenter(_adapter)
		_apply_settings_speed()
		if _perf != null and _session.get_debugger() != null:
			_session.get_debugger().trace_appended.connect(_count_trace)
	_build_environment()
	_build_backdrop(reg_world)
	_camera = CameraController.new()
	_camera.name = "CameraRig"
	add_child(_camera)
	_camera.setup(_services, null)
	_camera.set_board_bounds(_presenter.get_board_view().get_board_aabb())
	_camera.frame_board(_preset(), _presenter.get_board_view().get_board_size())


## 이 세션의 월드(WorldRegistry — 없으면 null: 시험 견본·레지스트리 없는 조립)
func _registered_world() -> RegisteredWorld:
	if _services == null or _services.worlds == null or _session == null or _session.world_id == &"":
		return null
	return _services.worlds.get_world(_session.world_id)


## 퍼즐 팔레트 원본(DATA_MODEL §8.2.1·§7.12): 월드 theme.palette → 스테이지 presentation.theme_override.palette가 칸별로 덮는다. 둘 다 없으면 {}
static func theme_palette_of(world: RegisteredWorld, stage: StageDefinition) -> Dictionary:
	var out: Dictionary = {}
	if world != null and world.world != null:
		var wp: Variant = world.world.theme.get("palette", {})
		if wp is Dictionary:
			out = (wp as Dictionary).duplicate()
	if stage != null:
		var over: Variant = stage.presentation().get("theme_override", null)
		if over is Dictionary and (over as Dictionary).get("palette", null) is Dictionary:
			var op: Dictionary = (over as Dictionary)["palette"]
			for k: Variant in op.keys():
				if LowPolyPalette.ROLES.has(StringName(String(k))):
					out[String(k)] = op[k]
	return out


## (P6-AR) 타일 무늬(DATA_MODEL §8.2.1 Theme.tile_style — presets.json tile_style 값): 월드 theme.tile_style → 스테이지
## presentation.theme_override.tile_style가 덮는다. 문자열이 아니거나 모르는 값 = grass(검증기가 이미 막는다 — 여기서는 조용히 기본)
static func tile_style_of(world: RegisteredWorld, stage: StageDefinition) -> StringName:
	var out: StringName = &"grass"
	if world != null and world.world != null:
		var ws: Variant = world.world.theme.get("tile_style", null)
		if ws is String or ws is StringName:
			out = StringName(String(ws))
	if stage != null:
		var over: Variant = stage.presentation().get("theme_override", null)
		if over is Dictionary and ((over as Dictionary).get("tile_style", null) is String or (over as Dictionary).get("tile_style", null) is StringName):
			out = StringName(String((over as Dictionary)["tile_style"]))
	return out if LowPolyPuzzle.TILE_STYLES.has(out) else &"grass"


## 모듈 배경 씬(presentation.backdrop_scene — 스크립트 없는 장식 씬). 못 부르면 WARN 한 번, 배경 없이
func _build_backdrop(world: RegisteredWorld) -> void:
	if _session == null or _session.stage == null or _services == null or _services.assets == null:
		return
	var ref: Variant = _session.stage.presentation().get("backdrop_scene", null)
	if not (ref is String) or String(ref).is_empty():
		return
	var root: String = world.root if world != null else ""
	var path: String = _services.assets.resolve(String(ref), root)
	var packed: PackedScene = _services.assets.load_now(path, &"stage") as PackedScene if not path.is_empty() else null
	var node: Node = packed.instantiate() if packed != null else null
	if not (node is Node3D):
		if node != null:
			node.free()
		if _services.logger != null:
			_services.logger.warn(&"puzzle", "backdrop scene could not be used", {"ref": String(ref), "path": path})
		return
	_backdrop = node as Node3D
	_backdrop.name = "Backdrop"
	add_child(_backdrop)


func _preset() -> StringName:
	if _session == null or _session.stage == null:
		return CameraTuning.BOARD_DEFAULT_PRESET
	var pres: Variant = _session.stage.to_dict().get("presentation", null)
	if pres is Dictionary:
		return StringName(String((pres as Dictionary).get("camera_preset", String(CameraTuning.BOARD_DEFAULT_PRESET))))
	return CameraTuning.BOARD_DEFAULT_PRESET


func _build_environment() -> void:
	var root := Node3D.new()
	root.name = "Environment"
	add_child(root)
	var palette: LowPolyPalette = _library.palette
	_environment = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = palette.sky_top.lerp(palette.sky_bottom, 0.5)      # 테마 팔레트 하늘(월드마다 — P4-R)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE.lerp(palette.sky_bottom, 0.35)
	e.ambient_light_energy = AMBIENT_ENERGY
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_environment.environment = e
	root.add_child(_environment)
	_sun = DirectionalLight3D.new()
	_sun.name = "Sun"
	_sun.light_color = SUN_COLOR
	_sun.light_energy = SUN_ENERGY
	_sun.basis = Basis.looking_at(SUN_DIRECTION, Vector3.UP)
	_sun.shadow_enabled = false    # 저장·생성 기본 = low 정책(SH-1). medium·high는 QualityPresets가 켠다
	_sun.add_to_group(QualityPresets.SUN_GROUP)
	root.add_child(_sun)


func _apply_settings_quality() -> void:
	if _services == null or _services.settings == null or not _services.settings.is_loaded():
		apply_quality(_quality)
		return
	var q: Variant = _services.settings.get_settings().get_value("display", "quality")
	apply_quality(StringName(String(q)) if q != null else QualityPresets.DEFAULT_QUALITY)


func _on_settings_changed(section: StringName) -> void:
	if section == &"display":
		_apply_settings_quality()
	elif section == &"gameplay":
		_apply_settings_speed()
	elif section == &"accessibility":
		_apply_settings_motion()


## 설정 accessibility.reduce_motion → BoardPresenter(B6)
func _apply_settings_motion() -> void:
	if _presenter == null:
		return
	var on: bool = false
	if _services != null and _services.settings != null and _services.settings.is_loaded():
		on = bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))
	_presenter.set_reduce_motion(on)


## 카메라 맞춤이 바뀜(위에서 보기·창 크기·돌리기) → 퍼즐 그림자 거리 다시(맞춤 상자 먼 꼭짓점 + 2 m — R-β B23)
func _on_board_fit_changed() -> void:
	apply_quality(_quality)


func _count_trace(_e: TraceEntry) -> void:
	_frame_trace += 1


## 설정 gameplay.execution_speed → controller.set_speed(0.5~3.0으로 잘림 — LIM-T5, 다음 트윈부터)
func _apply_settings_speed() -> void:
	if _controller == null or _services == null or _services.settings == null or not _services.settings.is_loaded():
		return
	var v: Variant = _services.settings.get_settings().get_value("gameplay", "execution_speed")
	if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
		_controller.set_speed(float(v))


func _auto_pause_on_focus_loss() -> bool:
	if _services == null or _services.settings == null or not _services.settings.is_loaded():
		return true
	var v: Variant = _services.settings.get_settings().get_value("gameplay", "auto_pause_on_focus_loss")
	return bool(v) if typeof(v) == TYPE_BOOL else true


## 일시정지 메뉴(T14) — 퍼즐 화면은 실행만 멈추고 이어 간다(GM-7). 트리 정지·해제는 Main
func _on_overlay_changed(overlay: GameState.Overlay, active: bool) -> void:
	if overlay != GameState.Overlay.PAUSED or _controller == null:
		return
	if active and not _menu_paused:
		_menu_paused = true
		_controller.pause(&"menu")
	elif not active and _menu_paused:
		_menu_paused = false
		_controller.resume(&"menu")


func _disconnect_services() -> void:
	if _session != null and _session.get_debugger() != null and _session.get_debugger().trace_appended.is_connected(_count_trace):
		_session.get_debugger().trace_appended.disconnect(_count_trace)
	var win: Window = get_window() if is_inside_tree() else null
	if win != null and win.window_input.is_connected(note_input):
		win.window_input.disconnect(note_input)
	if _services == null:
		return
	if _services.events != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)
	if _services.game != null and _services.game.overlay_changed.is_connected(_on_overlay_changed):
		_services.game.overlay_changed.disconnect(_on_overlay_changed)
	if _services.stage_manager != null and _services.stage_manager.stage_evaluated.is_connected(_on_stage_evaluated):
		_services.stage_manager.stage_evaluated.disconnect(_on_stage_evaluated)
