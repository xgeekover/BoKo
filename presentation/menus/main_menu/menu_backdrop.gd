extends Node3D
## 메인 메뉴 배경 3D(ARCHITECTURE §5.14.3 표 MAIN_MENU 행 — 경로 제안 그대로). ContentRoot(PAUSABLE) 자식.
## **P1 최소**: 하늘색 배경 + 떠 있는 발판 타일 섬(5×5 — 같은 타일은 MultiMesh 하나, BRIEF §8 Compatibility 배칭 없음) + 고정 카메라.
## 보코 idle 리그·구름은 P2(CharacterRig — N-E13). 노드를 캐시하지 않는다(SC-2) — 전환마다 새로 만들고 버린다.
## (P6-PC — CR-AX-4) 하늘·주변광 색 = 색 묶음(`UiTokens.palette(고대비)` — ThemeFactory가 `BokoPalette`로 거는 표와 같은 것). 3D 노드에는 2D 테마가
##   닿지 않으므로 설정 `accessibility.high_contrast`를 직접 읽고, 바뀌면(settings_changed) 다시 칠한다. 고대비 하늘 = 흰색(§7.1 "메뉴 하늘 그라데이션 끔").
##   섬 타일 색(3D 재질)은 그대로 — 고대비는 2D 테마 범위(UI_UX_SPEC §7.1).

const TILES: int = 5
const TILE: float = 1.0
const TILE_TOP := Color("#7BD389")
const TILE_SIDE := Color("#B98A5A")
## 카메라 화면 면 이동(월드 단위): +x = 섬이 왼쪽으로, +y = 섬이 아래로(F-08) · 섬 크기 배율(빈 곳 위아래에 여유 — 1280×720에서 슬로건·버전 줄과 약 50 px)
const ISLAND_SHIFT := Vector2(3.2, 2.3)
const ISLAND_SCALE: float = 0.8

var _services: AppServices = null
var _env: Environment = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)
	_env = e
	_apply_palette()
	if services != null and services.events != null:
		services.events.settings_changed.connect(_on_settings_changed)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	add_child(sun)
	var cam := Camera3D.new()
	cam.name = "Camera"
	var eye := Vector3(5.5, 4.5, 6.5)
	cam.transform = Transform3D(Basis.looking_at(Vector3(1.5, -0.5, 0.0) - eye, Vector3.UP), eye)   # 트리 밖에서도(전역 변환 안 씀)
	# 섬을 화면 왼쪽 아래 빈 곳(슬로건 아래·메뉴 단추 왼쪽)으로 — 수정 라운드 F-08: 1280×720(UI 배율 1.5)에서 슬로건 줄과 겹쳤다.
	# 카메라를 화면 면 안에서만 옮긴다(시선 방향 그대로 — 원근 모양 불변). 16:9 두 해상도에서 같은 비율 자리(test_main_menu_layout.gd·W1이 잰다)
	cam.h_offset = ISLAND_SHIFT.x
	cam.v_offset = ISLAND_SHIFT.y
	add_child(cam)
	add_child(_island())


func _ready() -> void:
	if _services == null:
		DevSceneFallback.ensure(self)   # F6 단독 실행(§4.3-3 — B-04)


## 지금 하늘·주변광 색 [하늘, 주변광](시험·진단)
func sky_colors() -> Array[Color]:
	if _env == null:
		return []
	return [_env.background_color, _env.ambient_light_color]


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility":
		_apply_palette()


func _apply_palette() -> void:
	if _env == null:
		return
	var hc: bool = false
	if _services != null and _services.settings != null:
		hc = bool(_services.settings.get_settings().get_value("accessibility", "high_contrast"))
	var p: Dictionary = UiTokens.palette(hc)
	_env.background_color = p.get(&"sky_top", UiTokens.SKY_TOP)
	_env.ambient_light_color = p.get(&"sky_bottom", UiTokens.SKY_BOTTOM)


func _island() -> MultiMeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(TILE * 0.96, 0.4, TILE * 0.96)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = TILE_TOP
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = TILES * TILES
	var i: int = 0
	for x: int in range(TILES):
		for z: int in range(TILES):
			var y: float = -0.15 * float((x + z) % 2)
			mm.set_instance_transform(i, Transform3D(Basis(), Vector3((x - 2) * TILE, y, (z - 2) * TILE)))
			i += 1
	var inst := MultiMeshInstance3D.new()
	inst.name = "Island"
	inst.multimesh = mm
	inst.scale = Vector3.ONE * ISLAND_SCALE
	var base := MeshInstance3D.new()
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(TILE * TILES, 0.8, TILE * TILES)
	var base_mat := StandardMaterial3D.new()
	base_mat.albedo_color = TILE_SIDE
	base_mesh.material = base_mat
	base.mesh = base_mesh
	base.position = Vector3(0.0, -0.75, 0.0)
	inst.add_child(base)
	return inst
