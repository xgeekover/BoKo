class_name MenuBackdrop
extends Node3D
## 메인 메뉴 배경 3D(ARCHITECTURE §5.14.3 표 MAIN_MENU 행 — 경로 제안 그대로). ContentRoot(PAUSABLE) 자식.
## WF-02 "떠 있는 섬 위 보코 idle + 구름이 천천히"(P8-G — BUG-0104 · 그림 다듬기 D-193): 하늘 돔 + 꾸민 섬(MenuIsland — 땅 · 소품 · 뿌리) + 그 위 보코(MenuBoko — 저장된
## 꾸미기) + 먼 섬 셋 + 겹겹이 흐르는 구름. 노드를 캐시하지 않는다(SC-2) — 전환마다 새로 만들고 버린다.
## **첫 틀 비용**: 이 장면이 앱에서 처음 그리는 3D다 — 셰이더 하나를 컴파일하는 값이 메시를 만드는 값보다 훨씬 크다(메모 PHASE8_NOTES_G 4절). 그래서 섬 ·
##   구름 · 보코 · **하늘 돔까지** 같은 정점 색 재질 꼴(LowPolyPalette.make_vertex_material) 하나를 쓰고, MultiMesh(셰이더 변형이 따로) · 발광 · 반투명(발밑 그림자)을 쓰지 않는다.
##   돔은 그늘 없는 재질 대신 **하늘 등**(돔 층 DOME_LAYER만 비추는 빛)으로 주변광과 합쳐 꼭 1이 되게 비춘다 — 정점 색이 그대로 보인다. 해는 돔을 비추지 않으므로 해 그림자를
##   켜는 품질에서도 하늘색이 같다.
## **구도**: 섬 + 보코(= 무대)는 메뉴 화면이 알려 주는 빈 칸(set_stage_rect — 슬로건 아래 · 단추 왼쪽)에 꼭 맞게 들어간다. 창 크기 · 글자 크기 ·
##   안내 줄이 바뀌면 칸이 바뀌고 다시 맞춘다. 카메라는 돌리지 않고 렌즈만 옮긴다(PROJECTION_FRUSTUM — 어느 창에서도 섬 · 보코 모양이 같다).
## **구름 · 먼 섬**: 화면 비율 자리(CLOUDS · FAR_ISLETS)에 선다. 섬 · 보코보다 뒤라 가리지 않는다. 구름은 천천히 흐른다(움직임 줄이기 = 멈춤 — UX-R20).
##   틀마다 하는 일 = 구름 노드 CLOUDS.size()개 옮기기뿐(새로 만드는 것 없음). 고대비 = 흰 하늘 + 구름 · 먼 섬 없음(글자 뒤에 얼룩을 두지 않는다).
## (P6-PC — CR-AX-4) 하늘 색 = 색 묶음(`UiTokens.palette(고대비)` — ThemeFactory가 `BokoPalette`로 거는 표와 같은 것). 3D 노드에는 2D 테마가
##   닿지 않으므로 설정 `accessibility.high_contrast`를 직접 읽고, 바뀌면(settings_changed) 다시 칠한다. 고대비 하늘 = 흰색(§7.1 "메뉴 하늘 그라데이션 끔").
##   섬 색(3D 재질)은 그대로 — 고대비는 2D 테마 범위(UI_UX_SPEC §7.1).

const GROUP: StringName = &"menu_backdrop"
const BOKO_SIZE: float = 2.35
const BOKO_YAW_DEG: float = 16.0              # 단추 쪽으로 살짝 — 얼굴은 정면에 가깝게
const BOKO_BOX := Vector3(0.96, 1.0, 0.8)     # 리그가 차지하는 상자(가장 높은 꾸미기 · 숨쉬기까지 — m, BOKO_SIZE 곱하기 전)
## 카메라: 무대 가운데를 CAM_PITCH_DEG 아래로 내려다본다(낮게 — 모자 챙이 눈을 가리지 않는다)
const CAM_PITCH_DEG: float = 15.0
const CAM_DIST: float = 12.0
const CAM_NEAR: float = 0.5
const CAM_FAR: float = 90.0
## 무대가 빈 칸을 채우는 비율 · 화면 높이에 대한 상한(아주 큰 창에서 커지지 않게) · 하한 · 칸을 모를 때(단독 실행)의 자리(화면 비율)
const STAGE_FILL: float = 0.97
const STAGE_MAX_VIEW_H: float = 0.62
const STAGE_MIN_VIEW_H: float = 0.14          # 칸이 거의 없을 때(의사 로캘 + 큰 글자 + 안내 줄)도 보코가 점이 되지 않게
const STAGE_DEFAULT := Rect2(0.04, 0.46, 0.54, 0.42)
## 구름: x · y = 화면 비율 자리, z = 폭(화면 높이 비율), w = 흐르는 빠르기(초당 화면 폭 비율). 멀리(작게) = 느리게
const CLOUDS: Array[Vector4] = [
	Vector4(0.12, 1.03, 0.74, 0.0014), Vector4(0.52, 1.07, 0.86, 0.0014), Vector4(0.92, 1.02, 0.78, 0.0014),
	Vector4(0.70, 0.84, 0.30, 0.0040), Vector4(0.03, 0.70, 0.25, 0.0034), Vector4(0.60, 0.52, 0.17, 0.0026),
	Vector4(0.90, 0.10, 0.30, 0.0050), Vector4(0.42, 0.05, 0.20, 0.0036), Vector4(0.02, 0.33, 0.15, 0.0024),
]
const CLOUD_DIST: float = 26.0                # 섬 뒤(먼 섬보다 앞)
const CLOUD_BACK: float = 0.6                 # 구름마다 이만큼씩 더 뒤로 — 서로 파고들지 않게(CLOUDS 뒤쪽 = 멀리)
const CLOUD_SHAPES: int = 3
const CLOUD_HAZE: Array[float] = [0.14, 0.05, 0.10]    # 모양마다 하늘빛을 섞는 정도(아래에 깔린 큰 구름이 가장 옅다)
## 먼 섬: x · y = 화면 비율 자리(윗면 가운데), z = 폭(화면 높이 비율)
const FAR_ISLETS: Array[Vector3] = [Vector3(0.577, 0.66, 0.100), Vector3(0.545, 0.20, 0.060), Vector3(0.970, 0.95, 0.13)]
const FAR_DIST: float = 46.0
const DOME_RADIUS: float = 60.0
const DOME_TILT_DEG: float = 40.0             # 내려다보는 화면에서도 위 = 짙은 하늘, 아래 = 옅은 하늘
const DOME_LAYER: int = 2                     # 돔만 있는 그리기 층(비트) — 하늘 등은 이 층만, 해는 나머지만 비춘다
const CLOUD_MARGIN: float = 0.16              # 화면 밖으로 이만큼 나가면 반대쪽에서 다시

var _services: AppServices = null
var _env: Environment = null
var _sky: LowPolyPalette = LowPolyPalette.new({"sky_top": UiTokens.SKY_TOP, "sky_bottom": UiTokens.SKY_BOTTOM})
var _dome: MeshInstance3D = null
var _islets: Node3D = null                    # 자식 = 먼 섬들(FAR_ISLETS 순서)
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
	_env = SceneLook.make_environment(_sky, UiTokens.SKY_TOP)
	env.environment = _env
	add_child(env)
	var sun: DirectionalLight3D = SceneLook.make_sun()
	sun.light_cull_mask = ~DOME_LAYER
	add_child(sun)
	var material: StandardMaterial3D = LowPolyPalette.make_vertex_material(Color.WHITE)
	_dome = _make_dome(material)
	add_child(_dome)
	add_child(_make_sky_lamp())
	var parts: Array[ArrayMesh] = MenuIsland.build(LowPolyPalette.new({"sky_top": UiTokens.SKY_TOP}), material, 0.275 * BOKO_SIZE)
	var island := MeshInstance3D.new()
	island.name = "Island"
	island.mesh = parts[0]
	for i: int in range(1, parts.size()):
		var part := MeshInstance3D.new()
		part.name = ["", "Props", "Root"][i]
		part.mesh = parts[i]
		island.add_child(part)
	add_child(island)
	_boko = MenuBoko.make(services, BOKO_SIZE)
	_boko.rotation_degrees.y = BOKO_YAW_DEG
	_boko.show_shadow(false)                      # 그림자는 섬 메시에 그려 둔다(MenuIsland) — 반투명 셰이더를 첫 틀에 컴파일하지 않게
	add_child(_boko)
	_camera = Camera3D.new()
	_camera.name = "Camera"
	var look := Basis(Vector3.RIGHT, deg_to_rad(-CAM_PITCH_DEG))
	_camera.transform = Transform3D(look, look * Vector3(0.0, 0.0, CAM_DIST))   # 원점(보코 발밑)을 본다 — 트리 밖에서도
	add_child(_camera)
	_subject = _subject_rect(island)
	_clouds = _make_clouds(material)
	add_child(_clouds)
	_islets = _make_far_islets(material)
	add_child(_islets)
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


## 지금 하늘 색 [위, 아래](시험·진단) — 색 묶음 sky_top · sky_bottom. 고대비면 돔을 끄고 배경 단색(흰색)
func sky_colors() -> Array[Color]:
	if _env == null:
		return []
	return [_env.background_color, _sky.sky_bottom if _dome.visible else _env.background_color]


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
	_dome.visible = not hc
	_clouds.visible = not hc
	_islets.visible = not hc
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
	_place_islets()


## 섬(땅 · 소품 · 뿌리) + 보코 상자의 꼭짓점을 카메라 면(CAM_DIST 거리)에 옮긴 사각형 — 보코가 가운데에 서게 좌우는 넓은 쪽에 맞춘다
func _subject_rect(island: MeshInstance3D) -> Rect2:
	var to_cam: Transform3D = _camera.transform.affine_inverse()
	var points: Array[Vector3] = []
	var boko_box := AABB(Vector3(-BOKO_BOX.x * 0.5, 0.0, -BOKO_BOX.z * 0.5), BOKO_BOX)
	for k: int in range(8):
		points.append(_boko.transform * boko_box.get_endpoint(k))
		points.append(island.get_aabb().get_endpoint(k))
		for part: Node in island.get_children():
			points.append((part as MeshInstance3D).get_aabb().get_endpoint(k))
	var out := Rect2()
	for i: int in range(points.size()):
		var p: Vector3 = to_cam * points[i]
		var s := Vector2(p.x, p.y) * (CAM_DIST / -p.z)
		out = Rect2(s, Vector2.ZERO) if i == 0 else out.expand(s)
	return out


# ------------------------------------------------------------------------------------------------ 하늘 · 구름 · 먼 섬
## 하늘 돔: SceneLook 돔의 색 띠를 카메라 쪽으로 기울여 구워 넣고, 법선은 모두 하늘 등 쪽(+Z)으로 — 어디나 고르게 비친다
func _make_dome(material: Material) -> MeshInstance3D:
	var dome: MeshInstance3D = SceneLook.make_dome(_sky, DOME_RADIUS)
	var arrays: Array = dome.mesh.surface_get_arrays(0)
	var turn := Basis(Vector3.RIGHT, deg_to_rad(-DOME_TILT_DEG))
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals := PackedVector3Array()
	normals.resize(pos.size())
	normals.fill(Vector3.BACK)
	for i: int in range(pos.size()):
		pos[i] = turn * pos[i]
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	dome.mesh = mesh
	dome.layers = DOME_LAYER
	return dome


## 돔 층만 비추는 빛: 주변광(선형) + 이 빛 = 1 → 돔은 정점 색 그대로 보인다. 그림자 · 반짝임 없음
func _make_sky_lamp() -> DirectionalLight3D:
	var amb: Color = _env.ambient_light_color.srgb_to_linear()
	var rest := Color(1.0 - amb.r * _env.ambient_light_energy, 1.0 - amb.g * _env.ambient_light_energy, 1.0 - amb.b * _env.ambient_light_energy)
	var lamp := DirectionalLight3D.new()                      # 방향 = −Z(기본) — 법선 +Z인 돔 면이 정면으로 받는다
	lamp.name = "SkyLamp"
	lamp.light_color = rest.linear_to_srgb()
	lamp.light_energy = 1.0
	lamp.light_specular = 0.0
	lamp.light_cull_mask = DOME_LAYER
	return lamp


func _make_clouds(material: Material) -> Node3D:
	var meshes: Array[ArrayMesh] = []
	for s: int in range(CLOUD_SHAPES):
		var rng := RandomNumberGenerator.new()
		rng.seed = 11 + s * 17
		var b := LowPolyMeshBuilder.new()
		if s == 0:                                        # 아래에 깔린 뭉게구름: 큰 덩어리 뒤로 작은 봉우리들을 겹친다
			for q: Vector4 in [Vector4(0.0, 0.0, 0.0, 0.62), Vector4(-0.55, -0.02, 0.10, 0.46), Vector4(0.52, -0.03, 0.12, 0.50), Vector4(-0.20, 0.10, -0.25, 0.50),
					Vector4(0.30, 0.08, -0.30, 0.44), Vector4(-0.95, -0.05, 0.05, 0.28), Vector4(0.95, -0.05, 0.05, 0.30)]:
				LowPolySky.puff_cluster(b, _sky, Vector3(q.x, q.y, q.z), q.w, rng, 5)
		else:
			LowPolySky.puff_cluster(b, _sky, Vector3.ZERO, 1.0, rng, 7 - s)
		b.soften_normals(0, Vector3.UP, 0.22)
		b.grade_height(0, -9.0, 9.0, Color.WHITE.lerp(_sky.sky_top, CLOUD_HAZE[s]), Color.WHITE.lerp(_sky.sky_top, CLOUD_HAZE[s]))
		meshes.append(b.commit(material))
	var root := Node3D.new()
	root.name = "Clouds"
	for i: int in range(CLOUDS.size()):
		_cloud_u.append(CLOUDS[i].x)
		var puff := MeshInstance3D.new()
		puff.mesh = meshes[0 if i < 3 else 1 + i % 2]
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(puff)
	return root


func _make_far_islets(material: Material) -> Node3D:
	var root := Node3D.new()
	root.name = "FarIslets"
	var p := LowPolyPalette.new()
	for k: int in range(FAR_ISLETS.size()):
		var b := LowPolyMeshBuilder.new()
		b.append_builder(LowPolyTerrain.island_chunk(p, k + 3))
		for j: int in range(3):
			var tree: LowPolyMeshBuilder = LowPolyProps.tree_pine(p, j) if (j + k) % 2 == 0 else LowPolyProps.tree_round(p, j)
			b.append_transformed(tree, Transform3D(Basis.IDENTITY, Vector3(1.5 * float(j) - 1.5, 0.0, 0.6 - 0.6 * float(j % 2))))
		var mi := MeshInstance3D.new()
		mi.mesh = IslandDiorama.hazed(b.bake_light(0.0, 0.8).commit().surface_get_arrays(0), Color(_sky.sky_top.lerp(_sky.sky_bottom, 0.4), 0.48), material)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	return root


## 구름을 지금 화면 비율 자리에(카메라 면 → CLOUD_DIST 거리)
func _place_clouds() -> void:
	if _clouds == null:
		return
	for i: int in range(CLOUDS.size()):
		var c: Vector4 = CLOUDS[i]
		var dist: float = CLOUD_DIST + CLOUD_BACK * float(i)
		(_clouds.get_child(i) as Node3D).transform = _on_screen(Vector2(_cloud_u[i], c.y), dist, c.z * _plane_size.y * dist / CAM_DIST / 2.0)


func _place_islets() -> void:
	if _islets == null:
		return
	for k: int in range(FAR_ISLETS.size()):
		var f: Vector3 = FAR_ISLETS[k]
		(_islets.get_child(k) as Node3D).transform = _on_screen(Vector2(f.x, f.y), FAR_DIST + 2.0 * float(k), f.z * _plane_size.y * FAR_DIST / CAM_DIST / 5.8)


## 화면 비율 자리 uv · 카메라에서 dist · 배율 size인 변환(카메라를 바라보지 않고 세상 위쪽 그대로 선다)
func _on_screen(uv: Vector2, dist: float, size: float) -> Transform3D:
	var far: float = dist / CAM_DIST
	var at := Vector3((_plane_center.x + (uv.x - 0.5) * _plane_size.x) * far, (_plane_center.y + (0.5 - uv.y) * _plane_size.y) * far, -dist)
	return Transform3D(Basis.from_scale(Vector3.ONE * size), _camera.transform * at)
