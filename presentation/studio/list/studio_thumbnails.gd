class_name StudioThumbnails
extends Node
## 카드 그림(STUDIO.md 3.1절): 퍼즐 화면과 같은 판(BoardPresenter) · 같은 카메라 각도(CameraController 보드 프리셋) · 같은 빛으로 작은 SubViewport에 **한 번에 하나씩**
## 그려 그림으로 남긴다. 목록이 뜬 뒤에 일한다: 한 틀에 판을 놓고 → 그 틀이 그려진 뒤 다음 틀에 그림을 꺼낸다(그림 하나 = 두 틀). 다 끝나면 3D 장면을 버린다.
## 기억: 스튜디오 id + 고친 때(updated_at) → 그림. 서비스에 달아 둔다(화면을 오가도 남고, 앱이 끝나면 함께 사라진다).
## 그리지 않는 실행(headless — 그린 틀이 0)은 아무것도 만들지 않는다: 카드는 작은 지도를 그대로 보인다.

signal picture_ready(studio_id: String, picture: Texture2D)

const PICTURE_SIZE := Vector2i(480, 260)
const CACHE_META: StringName = &"studio_thumbnails"

## 시험 보조: 그린 틀 수(-> int) · 그림 꺼내기(-> Image). 비면 엔진 값
var frames_drawn_source: Callable = Callable()
var grab_source: Callable = Callable()

var _services: AppServices = null
var _queue: Array[StudioEntry] = []
var _job: StudioEntry = null
var _drawn_mark: int = 0
var _viewport: SubViewport = null
var _presenter: BoardPresenter = null
var _camera: CameraController = null
var _library: ProceduralAssetLibrary = null
var _factory: RigFactory = null
var _rig: CharacterRig = null


func _init() -> void:
	name = "Thumbnails"
	set_process(false)


func setup(services: AppServices) -> void:
	_services = services


## 기억해 둔 그림(없거나 그 뒤에 고쳤으면 null)
func picture_of(e: StudioEntry) -> Texture2D:
	var had: Dictionary = _cache().get(e.studio_id, {})
	return had["picture"] as Texture2D if not had.is_empty() and int(had["at"]) == e.updated_at else null


## 이 카드들의 그림을 차례로 만든다(기다리던 것은 새 목록으로 바꾼다). 목록에 없는 스테이지의 그림은 잊는다
func request(entries: Array[StudioEntry]) -> void:
	_queue = []
	var ids: Dictionary = {}
	for e: StudioEntry in entries:
		ids[e.studio_id] = true
		if e.readable and picture_of(e) == null and not (_job != null and _job.studio_id == e.studio_id and _job.updated_at == e.updated_at):
			_queue.append(e)
	var cache: Dictionary = _cache()
	for id: Variant in cache.keys():
		if not ids.has(id):
			cache.erase(id)
	set_process(is_busy())


func is_busy() -> bool:
	return _job != null or not _queue.is_empty()


func has_scene() -> bool:
	return _viewport != null


func _process(_delta: float) -> void:
	if _frames_drawn() == 0:                       # 그리지 않는 실행
		_queue = []
		_job = null
	elif _job != null:
		if _frames_drawn() <= _drawn_mark:
			return
		_take_picture()
		return
	if _queue.is_empty():
		_drop_scene()
		set_process(false)
		return
	_place(_queue.pop_front() as StudioEntry)


func _exit_tree() -> void:
	_queue = []
	_job = null
	_drop_scene()


func _place(e: StudioEntry) -> void:
	_job = e
	_ensure_scene()
	_presenter.build(e.stage, null, _rig, _library, _factory)
	var box: AABB = _presenter.get_board_view().get_board_aabb()
	var m: float = CameraTuning.BOARD_MARGIN_CELLS * BoardView.CELL_SIZE         # 작은 그림에는 카메라가 더하는 둘레 한 칸 · 보코 키가 아깝다 → 미리 뺀다
	_camera.set_board_bounds(AABB(box.position + Vector3(m, 0.0, m), box.size - Vector3(2.0 * m, CameraTuning.BOARD_ACTOR_HEIGHT, 2.0 * m)))
	_camera.frame_board(StringName(String((e.stage.get("presentation", {}) as Dictionary).get("camera_preset", ""))), _presenter.get_board_view().get_board_size())
	_drawn_mark = _frames_drawn()
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func _take_picture() -> void:
	var e: StudioEntry = _job
	_job = null
	_keep_shaders()
	var img: Image = grab_source.call() as Image if grab_source.is_valid() else _viewport.get_texture().get_image()
	if img == null or img.is_empty():
		return
	img.convert(Image.FORMAT_RGB8)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_cache()[e.studio_id] = {"at": e.updated_at, "picture": tex}
	picture_ready.emit(e.studio_id, tex)


func _ensure_scene() -> void:
	if _viewport != null:
		return
	_viewport = SubViewport.new()
	_viewport.name = "Viewport"
	_viewport.own_world_3d = true
	_viewport.size = PICTURE_SIZE
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	_library = ProceduralAssetLibrary.new(LowPolyPalette.from_theme({}))
	_factory = RigFactory.from_assets(_services.assets, _library, _services.logger) if _services.assets != null else null
	_rig = _factory.create(PuzzleStage.BOKO_RIG_KEY) if _factory != null else null
	LoadoutResolver.apply(_rig, _services.progression)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = _library.palette.sky_top.lerp(_library.palette.sky_bottom, 0.5)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE.lerp(_library.palette.sky_bottom, 0.35)
	e.ambient_light_energy = PuzzleStage.AMBIENT_ENERGY
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.environment = e
	_viewport.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_color = PuzzleStage.SUN_COLOR
	sun.light_energy = PuzzleStage.SUN_ENERGY
	sun.basis = Basis.looking_at(PuzzleStage.SUN_DIRECTION, Vector3.UP)
	_viewport.add_child(sun)
	_presenter = BoardPresenter.new()
	_presenter.set_reduce_motion(true)
	_viewport.add_child(_presenter)
	_camera = CameraController.new()
	_viewport.add_child(_camera)
	_camera.setup(_services, null)


## 다음 판을 놓으면 이 판의 재질이 모두 풀리고, 그러면 엔진이 셰이더를 지웠다가 다음 그림에서 다시 컴파일한다(실측: 그림마다 약 90 ms — BUG-0094와 같은 까닭)
## → 앱 수명 ShaderKeeper에 키를 남긴다(없으면 = 시험 단독 · 아무 일 없음)
func _keep_shaders() -> void:
	var sm: SceneManager = get_tree().get_first_node_in_group(SceneManager.GROUP) as SceneManager
	if sm != null:
		sm.keep_shaders_from(_viewport)


func _drop_scene() -> void:
	if _viewport == null:
		return
	remove_child(_viewport)
	_viewport.queue_free()
	_viewport = null
	_presenter = null
	_camera = null
	_rig = null
	_factory = null
	_library = null


func _frames_drawn() -> int:
	return int(frames_drawn_source.call()) if frames_drawn_source.is_valid() else Engine.get_frames_drawn()


func _cache() -> Dictionary:
	if not _services.studio.has_meta(CACHE_META):
		_services.studio.set_meta(CACHE_META, {})
	return _services.studio.get_meta(CACHE_META)
