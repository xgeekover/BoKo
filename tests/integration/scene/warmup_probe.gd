extends Node3D
## [시험 도우미 — class_name 없음] P7-F `make_warmup` 계약 시험(`test_p7_f_warmup_contract.gd`)의 콘텐츠 씬 뿌리 — SceneManager TEST_SCENE 길(S5)로
## ContentRoot에 붙고, S5 다음 틀에 SceneManager가 make_warmup()을 부른다(머리 주석 ③). 무엇을 돌려줄지는 정적 mode(시험이 고름):
## &"fresh" = 새로 만든 · 부모 없는 SubViewport(계약대로 — 재질 하나) · &"has_parent" = 자기 자식(위반) · &"cached" = 처음 만든 노드를 정적으로 쥐고 계속
## 같은 것(두 번째부터는 SceneManager가 이미 해제한 것 — 위반) · &"not_a_node" = 자원(위반) · &"none" = null(미리 그리기 없음).

const WARMUP_NAME: String = "P7FWarmup"
const CHILD_NAME: String = "OwnChild"

static var mode: StringName = &"fresh"
static var cached: Node = null
static var calls: int = 0
static var _cached_id: int = 0

var _child: Node3D = null


func setup(_services: AppServices, _args: Dictionary) -> void:
	_child = Node3D.new()
	_child.name = CHILD_NAME
	add_child(_child)


func get_own_child() -> Node3D:
	return _child


func make_warmup() -> Variant:
	calls += 1
	match mode:
		&"fresh":
			return make_fresh()
		&"has_parent":
			return _child
		&"cached":
			if _cached_id == 0:
				cached = make_fresh()
				_cached_id = cached.get_instance_id()
			return cached
		&"not_a_node":
			return Resource.new()
	return null


## 시험마다 처음 상태로
static func reset(p_mode: StringName) -> void:
	mode = p_mode
	cached = null
	calls = 0
	_cached_id = 0


## 계약대로 새로 만든 미리 그리기(own_world_3d SubViewport · 한 번 그림 · 재질 하나 — ShaderKeeper 키가 생긴다)
static func make_fresh() -> SubViewport:
	var vp := SubViewport.new()
	vp.name = WARMUP_NAME
	vp.size = Vector2i(64, 64)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 0.0, 3.0)
	vp.add_child(cam)
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.9, 0.4, 0.2)
	mat.rim_enabled = true                  # 다른 장면에 잘 없는 키(서명) — 이 시험의 "새 키"
	mat.clearcoat_enabled = true
	mesh.material_override = mat
	vp.add_child(mesh)
	return vp
