class_name ProceduralNpcRig
extends ProceduralRig
## NPC 리그(ADR-0010 결정 5, GAME_DESIGN §3.6) — 모양(shape)마다 실루엣이 다르다: basic·cylinder·box·cone·sphere·turtle·tangly.
## 보코와 같은 계약·같은 애니메이션 코드(ProceduralRig) — 상태 8개, 소켓 4개, 꾸미기(appearance.body_color·accessory → loadout).
## 다리가 없는 모양(cone·sphere·turtle·tangly)은 몸이 통째로 걷는 박자에 맞춰 통통 뛴다.

var shape: StringName = &"basic"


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
	var front_z: float = float(dm["front_z"])
	var eye_y: float = float(dm["eye_y"])
	var eye_dx: float = float(dm["eye_dx"])
	var shoulder: Vector2 = dm["shoulder"]
	var vmat: StandardMaterial3D = library.material()
	_body_material = LowPolyPalette.make_vertex_material(NpcParts.default_color(shape))
	_limb_material = LowPolyPalette.make_vertex_material(NpcParts.default_color(shape).darkened(0.09))

	_model = _node(self, "Model")
	_body = _node(_model, "Body", Vector3(0.0, body_y, 0.0))
	_mesh(_body, "BodyMesh", NpcParts.body(shape), _body_material)
	var deco: LowPolyMeshBuilder = NpcParts.decoration(shape)
	if not deco.is_empty():
		_mesh(_body, "Decoration", deco, vmat)
	var face: Node3D = _node(_body, "Face")
	var eye_z: float = front_z - 0.012
	if shape == &"turtle":
		eye_z = -0.71
	_eye_l = _mesh(face, "EyeL", NpcParts.eye(shape), vmat, Vector3(-eye_dx, eye_y, eye_z))
	_eye_r = _mesh(face, "EyeR", NpcParts.eye(shape), vmat, Vector3(eye_dx, eye_y, eye_z))
	for e: StringName in EXPRESSIONS:
		_mouth_meshes[e] = NpcParts.mouth(e).commit()
	_mouth = _mesh(face, "Mouth", NpcParts.mouth(&"smile"), vmat, Vector3(0.0, eye_y - 0.075, eye_z + 0.004))
	_mouth.mesh = _mouth_meshes[&"smile"]
	if shape != &"turtle":
		var cheeks := LowPolyMeshBuilder.new()
		cheeks.color = LowPolyPalette.BOKO_CHEEK
		for x: float in [-eye_dx - 0.045, eye_dx + 0.045]:
			cheeks.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(x, eye_y - 0.06, front_z - 0.004))
			cheeks.add_disc(0.026, 6, Vector3.ZERO, true)
		_mesh(face, "Cheeks", cheeks, vmat)

	_arm_l = _node(_body, "ArmL", Vector3(-shoulder.x, shoulder.y, 0.0))
	_arm_l.rotation = Vector3(0.0, 0.0, deg_to_rad(-15.0))
	_mesh(_arm_l, "ArmMesh", NpcParts.arm(shape), _limb_material)
	_arm_r = _node(_body, "ArmR", Vector3(shoulder.x, shoulder.y, 0.0))
	_arm_r.rotation = Vector3(0.0, 0.0, deg_to_rad(15.0))
	_mesh(_arm_r, "ArmMesh", NpcParts.arm(shape), _limb_material)

	if bool(dm["legs"]):
		var leg_x: float = float(dm["leg_x"])
		_leg_l = _node(_model, "LegL", Vector3(-leg_x, body_y + 0.02, 0.0))
		_mesh(_leg_l, "LegMesh", NpcParts.leg(), vmat)
		_leg_r = _node(_model, "LegR", Vector3(leg_x, body_y + 0.02, 0.0))
		_mesh(_leg_r, "LegMesh", NpcParts.leg(), vmat)

	_sockets[&"head"] = _node(_body, "SocketHead", dm["head"])
	_sockets[&"back"] = _node(_body, "SocketBack", dm["back"])
	_sockets[&"face"] = _node(face, "SocketFace", Vector3(0.0, eye_y, eye_z - 0.02))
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
