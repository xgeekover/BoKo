class_name PuzzleStage
extends Node3D
## 퍼즐 3D 씬 루트(ARCHITECTURE §7.2 — CodingEditorScreen의 BoardViewport 안, PAUSABLE §7.1). P3-C 단계 2(엔진 연결은 P3-G 단계 3).
## 씬 루트 계약(§4.3·§7.4 S5·§5.14.3 PUZZLE 행): SceneManager가 add_child 전에 setup(services, args)를 부른다.
## args = {session} + 선택 rig(CharacterRig — 시험이 RecordingRig를 넣는다). 4인수 꼴은 없다(Queen D-057 CR-7).
## 트리(§7.2, 코드로 만든다): BoardPresenter(BoardView·Entities·ActorView) · CameraRig(CameraController — 보드 프리셋) ·
## Environment(WorldEnvironment + 주 방향광 — own_world_3d라 메뉴·허브와 섞이지 않음). Backdrop(모듈 배경 씬)은 P4(모듈 자산과 함께).
## 리그 = args.rig → RigFactory.from_assets(services.assets).create("core.rig.boko")(§9.2 — 구현 클래스 이름을 모른다).
## 품질 = settings display.quality → QualityPresets.apply(그림자·glow·발밑 그림자 — PERFORMANCE_PLAN §6), display 설정이 바뀌면 다시.
## 퍼즐 그림자 최대 거리 = max(표 값 — medium은 "퍼즐 20 m"(PERFORMANCE_PLAN §5.4 SH-3)·high 50 m, 카메라 → 맞춤 상자의 가장 먼 꼭짓점 + 2 m).
##   첫날 스파이크 실측(메모 §2): 8×8 보드에서 보드 카메라가 보드 가운데에서 23.9 m라 20 m면 보드 전체가 그림자 거리 밖 → medium 그림자 0.
## glow는 퍼즐 SubViewport에서 끈다(스파이크: high glow를 켜면 own_world_3d SubViewport 화소 81 %가 순백 — 하늘이 하얗게 날아가고 보드가 번짐.
##   세기 0.3·부드러운 빛으로 바꿔도 같음). §6 표 "high glow 켬(약하게)"와 다름 — 메모 N-C16, 정본 반영 요청.
## 시작 소개(UI_UX_SPEC §4.7): 처음 트리에 들어오면 카메라가 보코 가까이에서 보드 전체로 1.2 s + 목표·아이템이 차례로 반짝(누르면 건너뜀 — 화면이 skip_intro).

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


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_session = args.get("session", null) as StageSession
	_rig_arg = args.get("rig", null) as CharacterRig
	_build()


func _ready() -> void:
	_build()
	if _services != null and _services.events != null and not _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.connect(_on_settings_changed)
	_camera.frame_board(_preset(), _presenter.get_board_view().get_board_size())   # 트리 안 = 실제 뷰포트 비율로 다시 맞춤
	_apply_settings_quality()                                                      # 그림자 거리가 카메라 맞춤을 쓴다 — 맞춘 뒤에
	if not _intro_done:
		_intro_done = true
		_camera.play_board_intro(_presenter.get_actor_view().position)
		_presenter.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)       # 움직임 줄이기여도 반짝임은 한다(§4.7)


func _exit_tree() -> void:
	if _services != null and _services.events != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)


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
	_library = ProceduralAssetLibrary.new(LowPolyPalette.new())
	var logger: BokoLog = _services.logger if _services != null else null
	var factory: RigFactory = RigFactory.from_assets(_services.assets, _library, logger) if _services != null else null
	var rig: CharacterRig = _rig_arg
	if rig == null and factory != null:
		rig = factory.create(BOKO_RIG_KEY)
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
	_build_environment()
	_camera = CameraController.new()
	_camera.name = "CameraRig"
	add_child(_camera)
	_camera.setup(_services, null)
	_camera.set_board_bounds(_presenter.get_board_view().get_board_aabb())
	_camera.frame_board(_preset(), _presenter.get_board_view().get_board_size())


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
	e.background_color = palette.sky_top.lerp(palette.sky_bottom, 0.5)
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
