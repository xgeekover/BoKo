extends Node3D
## 메인 메뉴 배경 3D(ARCHITECTURE §5.14.3 표 MAIN_MENU 행 — 경로 제안 그대로). ContentRoot(PAUSABLE) 자식.
## **P1 최소**: 하늘색 배경 + 떠 있는 발판 타일 섬(5×5 — 같은 타일은 MultiMesh 하나, BRIEF §8 Compatibility 배칭 없음) + 고정 카메라.
## 보코 idle 리그·구름은 P2(CharacterRig — N-E13). 노드를 캐시하지 않는다(SC-2) — 전환마다 새로 만들고 버린다.

const TILES: int = 5
const TILE: float = 1.0
const TILE_TOP := Color("#7BD389")
const TILE_SIDE := Color("#B98A5A")

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = UiTokens.SKY_TOP
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = UiTokens.SKY_BOTTOM
	e.ambient_light_energy = 0.6
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	add_child(sun)
	var cam := Camera3D.new()
	cam.name = "Camera"
	var eye := Vector3(5.5, 4.5, 6.5)
	cam.transform = Transform3D(Basis.looking_at(Vector3(1.5, -0.5, 0.0) - eye, Vector3.UP), eye)   # 트리 밖에서도(전역 변환 안 씀)
	add_child(cam)
	add_child(_island())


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
