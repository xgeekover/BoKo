class_name ProceduralNpcRig
extends ProceduralRig
## NPC 리그(ADR-0010 결정 5, GAME_DESIGN §3.6) — 모양(shape)마다 실루엣이 다르다: basic·cylinder·box·cone·sphere·turtle·tangly.
## 보코와 같은 계약·같은 애니메이션 코드(ProceduralRig) — 상태 8개, 소켓 4개, 꾸미기(appearance.body_color·accessory → loadout).
## 다리가 없는 모양(cone·sphere·turtle·tangly)은 몸이 통째로 걷는 박자에 맞춰 통통 뛴다.
## (그림 다듬기 — D-193) 얼굴 · 소품 = **성격**(NpcParts.persona — 액세서리가 정한다): 꾸미기를 입힐 때(_cosmetics_applied) 눈 · 눈썹 · 눈꺼풀 · 소품을 갈아 끼운다.

var shape: StringName = &"basic"
var _look: Dictionary = {}               # 지금 성격(NpcParts.PERSONAS의 칸)
var _body_mesh: MeshInstance3D = null
var _features: MeshInstance3D = null     # 볼 · 안경 · 콧수염 · 앞치마 …
var _lids: MeshInstance3D = null


func _init(p_shape: StringName = &"basic") -> void:
	shape = p_shape if NpcParts.SHAPES.has(p_shape) else &"basic"


func _default_body_color() -> Color:
	return NpcParts.default_color(shape)


func _default_hat_mesh() -> Mesh:
	return null


func _build_model() -> void:
	name = "NpcRig_%s" % shape if name.is_empty() else name
	var dm: Dictionary = NpcParts.dims(shape)
	var body_y: float = float(dm["body_y"])
	var eye_y: float = float(dm["eye_y"])
	var eye_dx: float = float(dm["eye_dx"])
	var shoulder: Vector2 = dm["shoulder"]
	var vmat: StandardMaterial3D = library.material()
	_body_material = LowPolyPalette.make_vertex_material(NpcParts.default_color(shape))
	_limb_material = LowPolyPalette.make_vertex_material(NpcParts.default_color(shape).darkened(0.09))

	_model = _node(self, "Model")
	_body = _node(_model, "Body", Vector3(0.0, body_y, 0.0))
	_body_mesh = _mesh(_body, "BodyMesh", NpcParts.body(shape), _body_material)
	var deco: LowPolyMeshBuilder = NpcParts.decoration(shape)
	if not deco.is_empty():
		_mesh(_body, "Decoration", deco, vmat)
	var face: Node3D = _node(_body, "Face")
	var eye_z: float = NpcParts.face_z(shape, eye_dx, eye_y) - 0.002
	var none := LowPolyMeshBuilder.new()
	_eye_l = _mesh(face, "EyeL", none, vmat, Vector3(-eye_dx, eye_y, eye_z))
	_eye_r = _mesh(face, "EyeR", none, vmat, Vector3(eye_dx, eye_y, eye_z))
	_brow_l = _mesh(face, "BrowL", none, vmat)
	_brow_r = _mesh(face, "BrowR", none, vmat)
	for e: StringName in EXPRESSIONS:
		_mouth_meshes[e] = NpcParts.mouth(e).commit()
	_mouth = _mesh(face, "Mouth", none, vmat)
	_mouth.mesh = _mouth_meshes[&"smile"]
	_features = _mesh(face, "Features", none, vmat)
	_lids = _mesh(face, "Lids", none, _limb_material)
	_dress(NpcParts.persona(shape))

	_arm_l = _node(_body, "ArmL", Vector3(-shoulder.x, shoulder.y, 0.0))
	var arm_deg: float = dm.get("arm_deg", 15.0)
	_arm_l.rotation = Vector3(0.0, 0.0, deg_to_rad(-arm_deg))
	_mesh(_arm_l, "ArmMesh", NpcParts.arm(shape), _limb_material)
	_arm_r = _node(_body, "ArmR", Vector3(shoulder.x, shoulder.y, 0.0))
	_arm_r.rotation = Vector3(0.0, 0.0, deg_to_rad(arm_deg))
	_mesh(_arm_r, "ArmMesh", NpcParts.arm(shape), _limb_material)

	if bool(dm["legs"]):
		var leg_x: float = float(dm["leg_x"])
		_leg_l = _node(_model, "LegL", Vector3(-leg_x, body_y + 0.02, 0.0))
		_mesh(_leg_l, "LegMesh", NpcParts.leg(), vmat)
		_leg_r = _node(_model, "LegR", Vector3(leg_x, body_y + 0.02, 0.0))
		_mesh(_leg_r, "LegMesh", NpcParts.leg(), vmat)

	_sockets[&"head"] = _node(_body, "SocketHead", dm["head"])
	_sockets[&"back"] = _node(_body, "SocketBack", dm["back"])
	_sockets[&"face"] = _node(face, "SocketFace", Vector3(0.0, eye_y, NpcParts.face_z(shape, 0.0, eye_y) - 0.03))
	_sockets[&"hand_r"] = _node(_arm_r, "SocketHandR", Vector3(0.0, -0.17, 0.0))
	_outfit_anchor = _node(_body, "OutfitAnchor", Vector3(0.0, eye_y - 0.17, 0.0))

	var radius: float = 0.42 if shape == &"turtle" else 0.3
	var shadow: MeshInstance3D = _mesh(self, "BlobShadow", BokoParts.blob_shadow(radius), library.palette.shadow_material(),
			Vector3(0.0, 0.012, 0.0))
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow = shadow
	var top: float = float((dm["head"] as Vector3).y)
	_fx_node(_body, &"stars", BokoParts.fx_stars(), Vector3(0.0, top + 0.15, 0.0))
	_fx_node(_body, &"sparkle", BokoParts.fx_sparkle(), Vector3(0.18, top, -0.1))
	_fx_node(_body, &"question", BokoParts.fx_question(), Vector3(0.25, top + 0.22, 0.0))
	_fx_node(self, &"puff", BokoParts.fx_puff(), Vector3(0.0, 0.05, 0.0))


## 성격을 입힌다: 눈 · 눈썹 · 눈꺼풀 · 입 자리 · 소품(같은 성격이면 그대로)
func _dress(look: Dictionary) -> void:
	if look == _look:
		return
	_look = look
	var dm: Dictionary = NpcParts.dims(shape)
	var ex: float = dm["eye_dx"]
	var ey: float = dm["eye_y"]
	var half: Vector2 = look["half"]
	_eye_open = [NpcParts.eye(shape, look, -1.0).commit(), NpcParts.eye(shape, look, 1.0).commit()]
	_eye_shut = []
	_brow_rest.clear()
	_rest_shut = StringName(look.get("rest", &"")) == &"happy"
	_body_mesh.scale.x = float(look.get("girth", 1.0))
	var mouth_y: float = ey - half.y - 0.026 - float(look.get("mouth", 0.0))
	_mouth.position = Vector3(0.0, mouth_y, NpcParts.face_z(shape, 0.0, mouth_y) + 0.001)
	_has_brows = look.has("brows")
	var brow_y: float = ey + half.y + 0.022
	_brow_l.mesh = NpcParts.brow(shape, look, -1.0).commit() if _has_brows else null      # 눈썹 없는 성격 = 표정에서 처음 필요할 때(_make_brows)
	_brow_r.mesh = NpcParts.brow(shape, look, 1.0).commit() if _has_brows else null
	var brow_z: float = NpcParts.face_z(shape, ex, brow_y) - 0.007
	_brow_l.position = Vector3(-ex, brow_y, brow_z)
	_brow_r.position = Vector3(ex, brow_y, brow_z)
	_features.mesh = NpcParts.features(shape, look).commit()
	_lids.mesh = NpcParts.lids(shape, look).commit()
	set_emote(&"neutral")


func _cosmetics_applied(generators: Dictionary) -> void:
	_dress(NpcParts.persona(shape, StringName(generators.get(&"accessory", &""))))


func _make_shut_eyes() -> Array[Mesh]:
	return [NpcParts.eye_happy(shape, _look, -1.0).commit(), NpcParts.eye_happy(shape, _look, 1.0).commit()]


func _make_brows() -> void:
	if _brow_l.mesh == null:
		_brow_l.mesh = NpcParts.brow(shape, _look, -1.0).commit()
		_brow_r.mesh = NpcParts.brow(shape, _look, 1.0).commit()


func _show_lids(on: bool) -> void:
	_lids.visible = on
