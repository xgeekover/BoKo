class_name StudioBoardScene
extends Node3D
## 고치기 화면의 3D 판 — 퍼즐과 같은 BoardPresenter(같은 메시 · 같은 색 · 같은 빛) + 편집 카메라(StudioProjection). 캔버스와 조각 그림표가 함께 쓴다.
## 움직이지 않는다: 이 노드와 그 아래는 처리를 끄고(코인 돌기 · 보코 숨쉬기 · 두리번 없음), 그림은 판이 바뀔 때만 부르는 쪽이 한 번 그린다.
## 접힌 다리는 게임에서 그리지 않는다(뜻한 연출) → 여기서는 펴진 모습을 반투명으로 그린다(STUDIO.md 1절).

const GHOST_ALPHA: float = 0.42

var _library: ProceduralAssetLibrary = null
var _factory: RigFactory = null
var _rig: CharacterRig = null
var _presenter: BoardPresenter = null
var _camera: Camera3D = null
var _ghost_material: StandardMaterial3D = null


func setup(services: AppServices) -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	_library = ProceduralAssetLibrary.new(LowPolyPalette.from_theme({}))     # 스튜디오 퍼즐(PuzzleStage — 섬 없음)과 같은 기본 팔레트
	_factory = RigFactory.from_assets(services.assets, _library, services.logger)
	_rig = _factory.create(PuzzleStage.BOKO_RIG_KEY)
	LoadoutResolver.apply(_rig, services.progression)
	_presenter = BoardPresenter.new()
	_presenter.set_reduce_motion(true)
	add_child(_presenter)
	_build_light()
	_camera = Camera3D.new()
	_camera.name = "EditCamera"
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.near = 0.1
	_camera.far = StudioProjection.CAMERA_DISTANCE * 2.0
	add_child(_camera)


## stage = `boko.stage` 사전. 접힌 다리의 상태는 여기서만 펴진 것으로 바꿔 그린다(넘겨받은 사전은 고치지 않는다)
func show_stage(stage: Dictionary) -> void:
	var shown: Dictionary = stage.duplicate()
	var list: Array = []
	var ghosts: PackedStringArray = PackedStringArray()
	for e: Dictionary in stage.get("entities", []):
		if String(e["type"]) == "bridge" and String(e.get("state", "")) == "retracted":
			e = e.duplicate()
			e["state"] = "extended"
			ghosts.append(String(e["id"]))
		list.append(e)
	shown["entities"] = list
	_presenter.build(shown, null, _rig, _library, _factory)
	for id: String in ghosts:
		for mesh: Node in _presenter.get_entity_view(id).find_children("*", "MeshInstance3D", true, false):
			(mesh as MeshInstance3D).material_override = _ghost()


func aim(projection: StudioProjection, view: Rect2) -> void:
	_camera.transform = projection.camera_transform(view)
	_camera.size = projection.camera_size(view)


func get_presenter() -> BoardPresenter:
	return _presenter


func get_camera() -> Camera3D:
	return _camera


## 반투명으로 그린 것인가(시험 · 진단)
func is_ghost(entity_id: String) -> bool:
	var v: EntityView = _presenter.get_entity_view(entity_id)
	for mesh: Node in v.find_children("*", "MeshInstance3D", true, false) if v != null else [] as Array[Node]:
		if (mesh as MeshInstance3D).material_override == _ghost():
			return true
	return false


## 판 뒤의 하늘 — 2D 틀도 같은 색을 칠한다
func sky_color() -> Color:
	return _library.palette.sky_top.lerp(_library.palette.sky_bottom, 0.5)


func _ghost() -> StandardMaterial3D:
	if _ghost_material == null:
		_ghost_material = LowPolyPalette.make_vertex_material(Color(Color.WHITE, GHOST_ALPHA))
		_ghost_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return _ghost_material


## 빛은 퍼즐 화면과 같은 값(그림자는 끔 — 칸이 또렷하게)
func _build_light() -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = sky_color()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE.lerp(_library.palette.sky_bottom, 0.35)
	e.ambient_light_energy = PuzzleStage.AMBIENT_ENERGY
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var world := WorldEnvironment.new()
	world.environment = e
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_color = PuzzleStage.SUN_COLOR
	sun.light_energy = PuzzleStage.SUN_ENERGY
	sun.basis = Basis.looking_at(PuzzleStage.SUN_DIRECTION, Vector3.UP)
	sun.shadow_enabled = false
	add_child(sun)
