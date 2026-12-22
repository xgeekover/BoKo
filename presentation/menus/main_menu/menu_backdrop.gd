class_name MenuBackdrop
extends Node3D
## 메인 메뉴 배경 3D(ARCHITECTURE §5.14.3 표 MAIN_MENU 행 — 경로 제안 그대로). ContentRoot(PAUSABLE) 자식.
## WF-02 "떠 있는 타일 섬 위 보코 idle + 구름이 천천히"(P8-G — BUG-0104): 하늘색 배경 + 떠 있는 발판 타일 섬(메시 하나) + 그 위 보코(MenuBoko — 저장된
## 꾸미기) + 뒤로 흐르는 구름. 노드를 캐시하지 않는다(SC-2) — 전환마다 새로 만들고 버린다.
## **첫 틀 비용**: 이 장면이 앱에서 처음 그리는 3D다 — 셰이더 하나를 컴파일하는 값이 메시를 만드는 값보다 훨씬 크다(메모 PHASE8_NOTES_G 4절). 그래서 섬 ·
##   구름 · 보코가 **같은 정점 색 재질 꼴**(LowPolyPalette.make_vertex_material) 하나를 쓰고, MultiMesh(셰이더 변형이 따로) · 발광 · 반투명(발밑 그림자)을 쓰지 않는다.
## **구도**: 섬 + 보코(= 무대)는 메뉴 화면이 알려 주는 빈 칸(set_stage_rect — 슬로건 아래 · 버전 줄 위 · 단추 왼쪽)에 꼭 맞게 들어간다. 창 크기 · 글자 크기 ·
##   안내 줄이 바뀌면 칸이 바뀌고 다시 맞춘다. 카메라는 돌리지 않고 렌즈만 옮긴다(PROJECTION_FRUSTUM — 어느 창에서도 섬 · 보코 모양이 같다).
## **구름**: 화면 비율 자리(CLOUDS)에 서서 천천히 흐른다. 섬 · 보코보다 뒤라 가리지 않는다. 움직임 줄이기 = 멈춤(UX-R20).
##   틀마다 하는 일 = 구름 노드 CLOUDS.size()개 옮기기뿐(새로 만드는 것 없음). 고대비 = 흰 하늘 + 구름 없음(글자 뒤에 회색 얼룩을 두지 않는다).
## (P6-PC — CR-AX-4) 하늘·주변광 색 = 색 묶음(`UiTokens.palette(고대비)` — ThemeFactory가 `BokoPalette`로 거는 표와 같은 것). 3D 노드에는 2D 테마가
##   닿지 않으므로 설정 `accessibility.high_contrast`를 직접 읽고, 바뀌면(settings_changed) 다시 칠한다. 고대비 하늘 = 흰색(§7.1 "메뉴 하늘 그라데이션 끔").
##   섬 타일 색(3D 재질)은 그대로 — 고대비는 2D 테마 범위(UI_UX_SPEC §7.1).

const GROUP: StringName = &"menu_backdrop"
const TILES: int = 3
const TILE: float = 1.0
const TILE_TOP := Color("#7BD389")
const TILE_SIDE := Color("#B98A5A")
const TILE_TOP_Y: float = 0.2                 # 가운데 타일 윗면(보코 발바닥)
const ISLAND_YAW_DEG: float = -32.0           # 섬 모서리가 앞으로 — 옆면이 보여 두께가 읽힌다
const BOKO_SIZE: float = 2.35
const BOKO_YAW_DEG: float = 24.0              # 단추 쪽으로 살짝 — 얼굴은 정면에 가깝게
const BOKO_BOX := Vector3(0.96, 1.0, 0.8)     # 리그가 차지하는 상자(가장 높은 꾸미기 · 숨쉬기까지 — m, BOKO_SIZE 곱하기 전)
## 카메라: 무대 가운데를 CAM_PITCH_DEG 아래로 내려다본다(낮게 — 모자 챙이 눈을 가리지 않는다)
const CAM_PITCH_DEG: float = 17.0
const CAM_DIST: float = 12.0
const CAM_NEAR: float = 0.5
const CAM_FAR: float = 60.0
## 무대가 빈 칸을 채우는 비율 · 화면 높이에 대한 상한(아주 큰 창에서 커지지 않게) · 하한 · 칸을 모를 때(단독 실행)의 자리(화면 비율)
const STAGE_FILL: float = 0.96
const STAGE_MAX_VIEW_H: float = 0.58
const STAGE_MIN_VIEW_H: float = 0.14          # 칸이 거의 없을 때(의사 로캘 + 큰 글자 + 안내 줄)도 보코가 점이 되지 않게
const STAGE_DEFAULT := Rect2(0.04, 0.46, 0.54, 0.42)
## 구름: x · y = 화면 비율 자리, z = 폭(화면 높이 비율), w = 흐르는 빠르기(초당 화면 폭 비율). 멀리(작게) = 느리게
const CLOUDS: Array[Vector4] = [
	Vector4(0.86, 0.17, 0.34, 0.0062), Vector4(0.05, 0.60, 0.24, 0.0046), Vector4(0.57, 0.47, 0.20, 0.0036),
	Vector4(0.50, 0.90, 0.30, 0.0054), Vector4(0.17, 0.84, 0.16, 0.0030),
]
const CLOUD_DIST: float = 24.0                # 섬 뒤
const CLOUD_MESH_W: float = 2.7               # 구름 메시 폭
## 구름 덩어리 [가운데, 반지름] — 둥근 봉우리 셋 + 양 끝 작은 것(화면에 크게 보여 소품 구름 LowPolyProps.cloud보다 면이 잘다)
const CLOUD_PUFFS: Array = [
	[Vector3(-0.15, 0.12, 0.0), Vector3(0.62, 0.52, 0.5)], [Vector3(0.52, 0.02, 0.1), Vector3(0.5, 0.4, 0.42)],
	[Vector3(-0.72, -0.04, 0.08), Vector3(0.44, 0.32, 0.38)], [Vector3(1.02, -0.1, 0.0), Vector3(0.34, 0.23, 0.3)],
	[Vector3(-1.1, -0.14, 0.0), Vector3(0.26, 0.17, 0.24)],
]
const CLOUD_SOFT: float = 0.26                # 구름 면을 해 쪽으로 이만큼 눕힌다(법선 섞기) — 그늘진 아래쪽이 덜 어두워 폭신하게
const SUN_DEG := Vector3(-50.0, 30.0, 0.0)
const CLOUD_MARGIN: float = 0.16              # 화면 밖으로 이만큼 나가면 반대쪽에서 다시

var _services: AppServices = null
var _env: Environment = null
var _camera: Camera3D = null
var _boko: MenuBoko = null
var _clouds: Node3D = null                    # 자식 = 구름 메시들(CLOUDS 순서)
var _cloud_u: PackedFloat32Array = PackedFloat32Array()   # 구름의 지금 화면 x 비율
var _stage := Rect2()                         # 빈 칸(뷰포트 좌표) — 비었으면 STAGE_DEFAULT
var _subject := Rect2()                       # 무대가 차지하는 카메라 면 사각형(CAM_DIST 거리, 위 = +)
var _plane_center := Vector2.ZERO             # 화면 가운데의 카메라 면 좌표
var _plane_size := Vector2.ONE                # 화면 전체의 카메라 면 크기


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	add_to_group(GROUP)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)
	_env = e
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = SUN_DEG
	add_child(sun)
	var material: StandardMaterial3D = LowPolyPalette.make_vertex_material(Color.WHITE)
	var island: MeshInstance3D = _make_island(material)
	add_child(island)
	_boko = MenuBoko.make(services, BOKO_SIZE)
	_boko.position = Vector3(0.0, TILE_TOP_Y, 0.0)
	_boko.rotation_degrees.y = BOKO_YAW_DEG
	_boko.show_shadow(false)                      # 그림자는 섬 메시에 그려 둔다(_make_island) — 반투명 셰이더를 첫 틀에 컴파일하지 않게
	add_child(_boko)
	_camera = Camera3D.new()
	_camera.name = "Camera"
	var look := Basis(Vector3.RIGHT, deg_to_rad(-CAM_PITCH_DEG))
	_camera.transform = Transform3D(look, look * Vector3(0.0, 0.0, CAM_DIST))   # 원점(가운데 타일)을 본다 — 트리 밖에서도
	add_child(_camera)
	_subject = _subject_rect(island)
	_clouds = _make_clouds(material)
	add_child(_clouds)
	_apply_accessibility()
	if services != null and services.events != null:
		services.events.settings_changed.connect(_on_settings_changed)
	_frame()


func _ready() -> void:
	if _services == null:
		DevSceneFallback.ensure(self)   # F6 단독 실행(§4.3-3 — B-04)
		return
	get_viewport().size_changed.connect(_frame)
	_frame()


## 메뉴 화면이 비워 둔 칸(뷰포트 좌표) — 무대를 그 안에 맞춘다(MainMenuScreen이 배치가 바뀔 때마다 부른다)
func set_stage_rect(rect: Rect2) -> void:
	if rect.is_equal_approx(_stage):
		return
	_stage = rect
	_frame()


func get_boko() -> MenuBoko:
	return _boko


## 지금 하늘·주변광 색 [하늘, 주변광](시험·진단)
func sky_colors() -> Array[Color]:
	if _env == null:
		return []
	return [_env.background_color, _env.ambient_light_color]


## 구름마다 지금 화면 x 비율(시험·진단 — 안 보이면 빈 것)
func cloud_places() -> PackedFloat32Array:
	return _cloud_u.duplicate() if _clouds != null and _clouds.visible else PackedFloat32Array()


func _process(delta: float) -> void:
	for i: int in range(CLOUDS.size()):
		var u: float = _cloud_u[i] + CLOUDS[i].w * delta
		_cloud_u[i] = u if u < 1.0 + CLOUD_MARGIN else -CLOUD_MARGIN
	_place_clouds()


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility":
		_apply_accessibility()


func _apply_accessibility() -> void:
	if _env == null:
		return
	var hc: bool = false
	if _services != null and _services.settings != null:
		hc = bool(_services.settings.get_settings().get_value("accessibility", "high_contrast"))
	var p: Dictionary = UiTokens.palette(hc)
	_env.background_color = p.get(&"sky_top", UiTokens.SKY_TOP)
	_env.ambient_light_color = p.get(&"sky_bottom", UiTokens.SKY_BOTTOM)
	_clouds.visible = not hc
	set_process(not hc and not MenuBoko.reduce_motion(_services))


# ------------------------------------------------------------------------------------------------ 구도
## 무대(_subject)를 빈 칸 가운데에 맞춘다: 화소당 카메라 면 길이를 정하고 렌즈를 그만큼 옮긴다
func _frame() -> void:
	if _camera == null:
		return
	var view := Vector2(1920.0, 1080.0)
	if is_inside_tree():
		view = get_viewport().get_visible_rect().size
	if view.x <= 0.0 or view.y <= 0.0:
		return
	var r: Rect2 = _stage if _stage.size.x > 1.0 and _stage.size.y > 1.0 else Rect2(STAGE_DEFAULT.position * view, STAGE_DEFAULT.size * view)
	var fit_h: float = clampf(r.size.y * STAGE_FILL, view.y * STAGE_MIN_VIEW_H, view.y * STAGE_MAX_VIEW_H)
	var per_px: float = maxf(_subject.size.x / (r.size.x * STAGE_FILL), _subject.size.y / fit_h)
	var off: Vector2 = view * 0.5 - r.get_center()
	_plane_center = _subject.get_center() + Vector2(off.x, -off.y) * per_px
	_plane_size = view * per_px
	var to_near: float = CAM_NEAR / CAM_DIST
	_camera.set_frustum(_plane_size.y * to_near, _plane_center * to_near, CAM_NEAR, CAM_FAR)
	_place_clouds()


## 섬 + 보코 상자의 꼭짓점을 카메라 면(CAM_DIST 거리)에 옮긴 사각형
func _subject_rect(island: MeshInstance3D) -> Rect2:
	var to_cam: Transform3D = _camera.transform.affine_inverse()
	var points: Array[Vector3] = []
	var boko_box := AABB(Vector3(-BOKO_BOX.x * 0.5, 0.0, -BOKO_BOX.z * 0.5), BOKO_BOX)
	for k: int in range(8):
		points.append(island.transform * island.get_aabb().get_endpoint(k))
		points.append(_boko.transform * boko_box.get_endpoint(k))
	var out := Rect2()
	for i: int in range(points.size()):
		var p: Vector3 = to_cam * points[i]
		var s := Vector2(p.x, p.y) * (CAM_DIST / -p.z)
		out = Rect2(s, Vector2.ZERO) if i == 0 else out.expand(s)
	return out


# ------------------------------------------------------------------------------------------------ 섬 · 구름
## 발판 타일 섬(윗면 높낮이 무늬는 월드맵 섬과 같다) + 흙 판 + 아래로 좁아지는 밑동(떠 있는 느낌)
func _make_island(material: Material) -> MeshInstance3D:
	var b := LowPolyMeshBuilder.new()
	b.color = TILE_TOP
	var mid: int = TILES / 2
	for x: int in range(TILES):
		for z: int in range(TILES):
			b.add_box(Vector3(TILE * 0.96, 0.4, TILE * 0.96), Vector3((x - mid) * TILE, -0.15 * float((x + z) % 2), (z - mid) * TILE))
	b.color = TILE_TOP.darkened(0.25)             # 보코 발밑 그림자(리그 BlobShadow와 같은 크기 · 짙기)
	b.add_disc(0.275 * BOKO_SIZE, 10, Vector3(0.0, TILE_TOP_Y + 0.012, 0.0))
	b.color = TILE_SIDE
	b.add_box(Vector3(TILE * TILES, 0.3, TILE * TILES), Vector3(0.0, -0.35, 0.0))
	var top: float = TILE * TILES * 0.37
	var foot: float = TILE * TILES * 0.17
	for k: int in range(4):
		var turn := Basis(Vector3.UP, PI * 0.5 * float(k))
		b.add_quad_facing([turn * Vector3(-top, -0.5, top), turn * Vector3(top, -0.5, top), turn * Vector3(foot, -1.02, foot),
				turn * Vector3(-foot, -1.02, foot)], turn * Vector3.BACK)
	var inst := MeshInstance3D.new()
	inst.name = "Island"
	inst.mesh = b.commit(material)
	inst.rotation_degrees.y = ISLAND_YAW_DEG
	return inst


func _make_clouds(material: Material) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.WHITE_SOFT
	for p: Array in CLOUD_PUFFS:
		b.add_blob(p[1], 9, 5, p[0], 0.05, rng)
	var arrays: Array = b.commit().surface_get_arrays(0)
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var to_sun: Vector3 = Basis.from_euler(SUN_DEG * (PI / 180.0)) * Vector3.BACK
	for i: int in range(normals.size()):
		normals[i] = normals[i].lerp(to_sun, CLOUD_SOFT).normalized()
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	var root := Node3D.new()
	root.name = "Clouds"
	for c: Vector4 in CLOUDS:
		_cloud_u.append(c.x)
		var puff := MeshInstance3D.new()
		puff.mesh = mesh
		root.add_child(puff)
	return root


## 구름을 지금 화면 비율 자리에(카메라 면 → CLOUD_DIST 거리)
func _place_clouds() -> void:
	if _clouds == null:
		return
	var far: float = CLOUD_DIST / CAM_DIST
	for i: int in range(CLOUDS.size()):
		var c: Vector4 = CLOUDS[i]
		var at := Vector3((_plane_center.x + (_cloud_u[i] - 0.5) * _plane_size.x) * far, (_plane_center.y + (0.5 - c.y) * _plane_size.y) * far, -CLOUD_DIST)
		var size: float = c.z * _plane_size.y * far / CLOUD_MESH_W
		(_clouds.get_child(i) as Node3D).transform = _camera.transform * Transform3D(Basis.from_scale(Vector3.ONE * size), at)
