class_name ProceduralBokoRig
extends ProceduralRig
## v1 보코 리그(ADR-0010 결정 5, ARCHITECTURE §9.2) — Godot 안에서 만든 로우폴리 독자 캐릭터(GAME_DESIGN §3.1).
## 방향 단서(§3.2): D1 앞면만 크림 얼굴판 · D2 노란 모자 챙(기본 hat) · D3 등의 청록 주머니 + 꼬리 깃발.
## 소켓 4개: head(몸 중심 + 0.33) · back(+0.05, 뒤 0.30) · hand_r(오른손 끝) · face(얼굴판 앞).
## 노드 구조: self(발바닥 = 원점, 제자리) → Model(수직 오프셋) → Body(몸 바닥 피벗) → 부품·소켓 / Model → LegL·LegR / BlobShadow
## 최종 마스코트 GLB로 바꿀 때는 이 파일 대신 다른 CharacterRig 구현을 RigFactory에 등록한다(소비 코드 무변경).

const DEFAULT_HAT: StringName = &"hat_explorer"
const FACE_GAIN := Color(1.14, 1.03, 1.0)      # 얼굴판에 곱하는 값(선형) — 조금 밝고 따뜻하게. 더 올리면 볕에서 크림색이 새하얗게 날아가고 볼의 분홍이 옅어진다


func _default_body_color() -> Color:
	return LowPolyPalette.BOKO_BODY


func _default_hat_mesh() -> Mesh:
	return library.build_mesh(DEFAULT_HAT)


## (P6-AR — GAME_DESIGN §3.3 idle) 보코는 8초 쉬면 한 번 두리번
func _idle_glance_enabled() -> bool:
	return true


## (P6-AR) ★★★ 블록 불꽃 = 주머니 위(덮개가 열린 입)
func _star_burst_origin() -> Vector3:
	return BokoParts.POUCH_CENTER + Vector3(0.0, 0.2, 0.04)


func _make_shut_eyes() -> Array[Mesh]:
	return [BokoParts.eye_happy(BokoParts.EYE_HALF).commit(), BokoParts.eye_happy(BokoParts.EYE_HALF).commit()]


func _build_model() -> void:
	name = "BokoRig" if name.is_empty() else name
	var vmat: StandardMaterial3D = library.material()
	_body_material = LowPolyPalette.make_vertex_material(LowPolyPalette.BOKO_BODY)
	_limb_material = LowPolyPalette.make_vertex_material(LowPolyPalette.BOKO_LIMB)

	_model = _node(self, "Model")
	_body = _node(_model, "Body", Vector3(0.0, BokoParts.BODY_BOTTOM_Y, 0.0))
	_mesh(_body, "BodyMesh", BokoParts.body(26, 15), _body_material)      # 화면 가까이 보는 리그는 동상보다 촘촘하게
	var face: Node3D = _node(_body, "Face")
	# 얼굴판은 조금 더 밝고 따뜻하게: 모자챙 그늘에 든 흰 얼굴이 그늘진 흰 바닥과 갈라져 보이게(GAME_DESIGN 7.6절 규칙 ②). 값만 다른 같은 재질이라 셰이더는 늘지 않는다(test_menu_boko)
	var face_mat: StandardMaterial3D = LowPolyPalette.make_vertex_material(FACE_GAIN)
	_mesh(face, "FacePlate", BokoParts.face(), face_mat)
	var eye_at := Vector3(BokoParts.EYE_X, BokoParts.EYE_Y, BokoParts.plate_front_z(BokoParts.EYE_X, BokoParts.EYE_Y) - 0.001)
	_eye_l = _mesh(face, "EyeL", BokoParts.eye(-1.0), vmat, eye_at * Vector3(-1.0, 1.0, 1.0))
	_eye_r = _mesh(face, "EyeR", BokoParts.eye(1.0), vmat, eye_at)
	_eye_open = [(_eye_l as MeshInstance3D).mesh, (_eye_r as MeshInstance3D).mesh]
	for e: StringName in EXPRESSIONS:
		_mouth_meshes[e] = BokoParts.mouth(e).commit()
	_mouth = _mesh(face, "Mouth", BokoParts.mouth(&"smile"), vmat, Vector3(0.0, BokoParts.MOUTH_Y, BokoParts.plate_front_z(0.0, BokoParts.MOUTH_Y) + 0.002))
	_mouth.mesh = _mouth_meshes[&"smile"]

	_mesh(_body, "Pouch", BokoParts.pouch(), vmat)
	_lid = _node(_body, "PouchLid", BokoParts.LID_HINGE)
	_mesh(_lid, "LidMesh", BokoParts.pouch_lid(), vmat)

	_flag_pole = _node(_body, "FlagPole", BokoParts.FLAG_PIVOT)
	_flag_pole.rotation = Vector3(deg_to_rad(BokoParts.FLAG_TILT_DEG), 0.0, 0.0)
	_mesh(_flag_pole, "PoleMesh", BokoParts.flag_pole(), vmat)
	_flag = _node(_flag_pole, "FlagCloth", Vector3(0.0, 0.22, 0.0))
	_mesh(_flag, "ClothMesh", BokoParts.flag_cloth(), vmat)

	_arm_l = _node(_body, "ArmL", Vector3(-BokoParts.SHOULDER.x, BokoParts.SHOULDER.y, 0.0))
	_arm_l.rotation = Vector3(0.0, 0.0, deg_to_rad(-20.0))
	_mesh(_arm_l, "ArmMesh", BokoParts.arm(), _limb_material)
	_arm_r = _node(_body, "ArmR", Vector3(BokoParts.SHOULDER.x, BokoParts.SHOULDER.y, 0.0))
	_arm_r.rotation = Vector3(0.0, 0.0, deg_to_rad(20.0))
	_mesh(_arm_r, "ArmMesh", BokoParts.arm(), _limb_material)

	for side: float in [-1.0, 1.0]:
		var leg: Node3D = _node(_model, "LegL" if side < 0.0 else "LegR", Vector3(BokoParts.LEG_X * side, BokoParts.HIP_Y, 0.0))
		_mesh(leg, "LegMesh", BokoParts.leg(), _limb_material)
		_mesh(leg, "Shoe", BokoParts.shoe(), vmat)
		if side < 0.0:
			_leg_l = leg
		else:
			_leg_r = leg

	_sockets[&"head"] = _node(_body, "SocketHead", BokoParts.HEAD_SOCKET)
	_sockets[&"back"] = _node(_body, "SocketBack", BokoParts.BACK_SOCKET)
	_sockets[&"face"] = _node(face, "SocketFace", Vector3(0.0, BokoParts.FACE_SOCKET_Y,
			BokoParts.plate_front_z(0.0, BokoParts.FACE_SOCKET_Y) - 0.02))
	_sockets[&"hand_r"] = _node(_arm_r, "SocketHandR", BokoParts.HAND_TIP)
	_outfit_anchor = _node(_body, "OutfitAnchor", BokoParts.OUTFIT_ANCHOR)

	var shadow: MeshInstance3D = _mesh(self, "BlobShadow", BokoParts.blob_shadow(), library.palette.shadow_material(),
			Vector3(0.0, 0.012, 0.0))
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow = shadow

	_fx_node(_body, &"stars", BokoParts.fx_stars(), Vector3(0.0, 0.78, 0.0))
	_fx_node(_body, &"sparkle", BokoParts.fx_sparkle(), BokoParts.POUCH_CENTER + Vector3(0.0, 0.26, 0.05))
	_fx_node(_body, &"question", BokoParts.fx_question(), Vector3(0.22, 0.86, 0.0))
	_fx_node(self, &"puff", BokoParts.fx_puff(), Vector3(0.0, 0.05, 0.0))
	_fx_node(_body, &"droplets", BokoParts.fx_droplets(), Vector3(0.0, 0.74, 0.0))
	_fx_node(_body, &"smoke", BokoParts.fx_smoke(), Vector3(0.0, 0.1, 0.42))
