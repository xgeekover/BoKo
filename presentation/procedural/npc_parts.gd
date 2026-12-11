class_name NpcParts
extends RefCounted
## NPC 부품 생성기(GAME_DESIGN §3.6 — 서로 실루엣이 다르게: 원기둥·넓적 상자·원뿔·구·거북·구름). ProceduralNpcRig가 쓴다.
## 몸은 정점 색 흰색(재질 알베도 = appearance.body_color), 눈·입·볼은 정점 색. 앞 = −Z. 원점 = 각 피벗.
## shape 값 = asset_keys `procedural:npc_<shape>`의 <shape>(DM-GD-11: cylinder·box·cone·sphere·turtle + basic + tangly).
## (P5-WB) 월드 NPC 겉모습 = 이 몸 + 액세서리 하나(GAME_DESIGN §9.8 · Q-P5-8 — LowPolyCosmetics.acc_*, 붙일 소켓 = ProceduralAssetLibrary.DEFAULT_ATTACH).
##   NPC_ACCESSORY_RIGS = 액세서리마다 맞춰 만든 몸(크기·소켓 높이 기준 — 시험이 이 짝으로 부착을 본다).
const NPC_ACCESSORY_RIGS: Dictionary = {
	&"acc_gear_top": &"cylinder", &"acc_antenna": &"sphere", &"acc_leaf_wings": &"sphere", &"acc_mushroom_cap": &"basic",
	&"acc_round_helmet": &"cone", &"acc_number_screen": &"box",
}

const SHAPES: Array[StringName] = [&"basic", &"cylinder", &"box", &"cone", &"sphere", &"turtle", &"tangly"]

const DEFAULT_COLORS: Dictionary = {
	&"basic": "#7FA7FF", &"cylinder": "#7FA7FF", &"box": "#E8B04A", &"cone": "#F7A8B8",
	&"sphere": "#9FE8FF", &"turtle": "#5DB88A", &"tangly": "#F4F7FB",
}


## shape별 치수(Body 피벗 기준 m): body_y(발 위 몸 바닥), height(몸 높이), front_z(눈 붙는 앞면), eye_y·eye_dx, shoulder(± x, y),
## head(머리 소켓), back(등 소켓), legs(bool), leg_x
static func dims(shape: StringName) -> Dictionary:
	match shape:
		&"cylinder":
			return {"body_y": 0.14, "height": 0.97, "front_z": -0.225, "eye_y": 0.74, "eye_dx": 0.075, "shoulder": Vector2(0.25, 0.52),
					"head": Vector3(0.0, 0.99, 0.0), "back": Vector3(0.0, 0.5, 0.23), "legs": true, "leg_x": 0.09}
		&"box":
			return {"body_y": 0.14, "height": 0.62, "front_z": -0.27, "eye_y": 0.42, "eye_dx": 0.13, "shoulder": Vector2(0.42, 0.34),
					"head": Vector3(0.0, 0.66, 0.0), "back": Vector3(0.0, 0.32, 0.27), "legs": true, "leg_x": 0.2}
		&"cone":
			return {"body_y": 0.1, "height": 0.86, "front_z": -0.27, "eye_y": 0.5, "eye_dx": 0.08, "shoulder": Vector2(0.3, 0.38),
					"head": Vector3(0.0, 0.86, 0.0), "back": Vector3(0.0, 0.3, 0.33), "legs": false, "leg_x": 0.12}
		&"sphere":
			return {"body_y": 0.18, "height": 0.66, "front_z": -0.32, "eye_y": 0.4, "eye_dx": 0.1, "shoulder": Vector2(0.34, 0.3),
					"head": Vector3(0.0, 0.68, 0.0), "back": Vector3(0.0, 0.33, 0.33), "legs": false, "leg_x": 0.12}
		&"turtle":
			return {"body_y": 0.08, "height": 0.34, "front_z": -0.7, "eye_y": 0.27, "eye_dx": 0.06, "shoulder": Vector2(0.34, 0.06),
					"head": Vector3(0.0, 0.38, -0.56), "back": Vector3(0.0, 0.3, 0.2), "legs": false, "leg_x": 0.3}
		&"tangly":
			return {"body_y": 0.45, "height": 0.42, "front_z": -0.27, "eye_y": 0.22, "eye_dx": 0.09, "shoulder": Vector2(0.3, 0.16),
					"head": Vector3(0.0, 0.44, 0.0), "back": Vector3(0.0, 0.2, 0.28), "legs": false, "leg_x": 0.12}
		_:
			return {"body_y": 0.14, "height": 0.84, "front_z": -0.3, "eye_y": 0.56, "eye_dx": 0.095, "shoulder": Vector2(0.32, 0.4),
					"head": Vector3(0.0, 0.86, 0.0), "back": Vector3(0.0, 0.42, 0.3), "legs": true, "leg_x": 0.13}


static func default_color(shape: StringName) -> Color:
	return Color(String(DEFAULT_COLORS.get(shape, DEFAULT_COLORS[&"basic"])))


## 몸(흰 정점 색) — 원점 = 몸 바닥 가운데
static func body(shape: StringName) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	match shape:
		&"cylinder":
			b.add_cylinder(0.23, 0.21, 0.85, 8, Vector3.ZERO, true, false, PI / 8.0)
			b.add_dome(Vector3(0.21, 0.12, 0.21), 8, 2, Vector3(0.0, 0.85, 0.0), false)
		&"box":
			b.add_box(Vector3(0.78, 0.62, 0.52), Vector3(0.0, 0.31, 0.0), 0.07)
		&"cone":
			b.add_cylinder(0.44, 0.13, 0.78, 10, Vector3.ZERO, true, false)
			b.add_dome(Vector3(0.13, 0.08, 0.13), 10, 2, Vector3(0.0, 0.78, 0.0), false)
		&"sphere":
			b.add_sphere(Vector3(0.33, 0.33, 0.33), 10, 6, Vector3(0.0, 0.33, 0.0))
		&"turtle":
			b.add_dome(Vector3(0.52, 0.34, 0.56), 10, 3, Vector3.ZERO, true)
			b.add_sphere(Vector3(0.15, 0.14, 0.16), 7, 4, Vector3(0.0, 0.22, -0.58))
			for corner: Vector2 in [Vector2(-0.32, -0.3), Vector2(0.32, -0.3), Vector2(-0.32, 0.3), Vector2(0.32, 0.3)]:
				b.add_cylinder(0.08, 0.07, 0.12, 6, Vector3(corner.x, -0.08, corner.y), true, false)
		&"tangly":
			b.add_blob(Vector3(0.26, 0.2, 0.24), 8, 4, Vector3(0.0, 0.2, 0.0), 0.06, rng)
			b.add_blob(Vector3(0.16, 0.14, 0.15), 6, 3, Vector3(0.22, 0.14, 0.04), 0.06, rng)
			b.add_blob(Vector3(0.15, 0.13, 0.14), 6, 3, Vector3(-0.21, 0.15, 0.05), 0.06, rng)
			b.add_blob(Vector3(0.13, 0.12, 0.12), 6, 3, Vector3(0.05, 0.36, 0.06), 0.06, rng)
		_:
			b.add_cylinder(0.3, 0.3, 0.62, 10, Vector3.ZERO, true, false)
			b.add_dome(Vector3(0.3, 0.22, 0.3), 10, 3, Vector3(0.0, 0.62, 0.0), false)
	return b


## shape 고유 장식(정점 색) — 거북 등딱지 무늬, 구름 소용돌이 등. 없으면 빈 빌더
static func decoration(shape: StringName) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	match shape:
		&"turtle":
			b.color = Color("#3E8F5E")
			for k: Vector2 in [Vector2(0.0, 0.0), Vector2(0.22, 0.12), Vector2(-0.22, 0.12), Vector2(0.18, -0.2), Vector2(-0.18, -0.2)]:
				var y: float = 0.34 * sqrt(maxf(0.0, 1.0 - (k.x * k.x) / 0.27 - (k.y * k.y) / 0.31))
				b.add_cylinder(0.08, 0.06, 0.03, 6, Vector3(k.x, y - 0.012, k.y), false, true)
		# (P5-WB) 구 몸의 머리 안테나는 액세서리 core.mesh.acc_antenna로 옮겼다(GAME_DESIGN §9.8 — 도·레·미 = 구 + 안테나, 반디 = 구 + 잎 날개:
		# 몸에 붙은 안테나가 남으면 반디도 꼬마 로봇처럼 보인다) — 구 몸은 장식 없음
		&"box":
			b.color = Color("#B5835A")
			b.add_box(Vector3(0.8, 0.06, 0.54), Vector3(0.0, 0.16, 0.0))
		&"cone":
			b.color = Color("#FFF1DA")
			b.add_cylinder(0.3, 0.29, 0.22, 10, Vector3(0.0, 0.08, -0.04), false, false)
	return b


## 눈 1개(보코보다 작고 둥근 점눈 — NPC는 얼굴판이 없다)
static func eye(shape: StringName) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var big: float = 1.5 if shape == &"tangly" else 1.0
	b.color = LowPolyPalette.BOKO_EYE
	b.add_sphere(Vector3(0.03, 0.04, 0.016) * big, 6, 4, Vector3.ZERO)
	b.color = LowPolyPalette.WHITE_SOFT
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(0.01, 0.015, -0.015) * big)
	b.add_disc(0.009 * big, 5, Vector3.ZERO, true)
	b.transform = Transform3D.IDENTITY
	return b


static func mouth(expression: StringName) -> LowPolyMeshBuilder:
	return BokoParts.mouth(expression)


## 짧은 팔(작은 벙어리장갑) — 원점 = 어깨
static func arm(shape: StringName) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	if shape == &"turtle":
		b.add_sphere(Vector3(0.06, 0.05, 0.07), 6, 3, Vector3(0.0, -0.03, 0.0))
	else:
		b.add_sphere(Vector3(0.045, 0.085, 0.045), 6, 4, Vector3(0.0, -0.08, 0.0))
	return b


static func leg() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_SHOE
	b.add_cylinder(0.05, 0.045, 0.13, 6, Vector3(0.0, -0.14, 0.0), true, false)
	return b
