class_name NpcParts
extends RefCounted
## NPC 부품 생성기(GAME_DESIGN §3.6 — 서로 실루엣이 다르게: 콩 몸·길쭉한 통·넓적한 상자·종·공·거북·구름). ProceduralNpcRig가 쓴다.
## 몸은 정점 색 흰색 바탕(재질 알베도 = appearance.body_color), 눈·입·볼·소품은 정점 색. 앞 = −Z. 원점 = 각 피벗.
## shape 값 = asset_keys `procedural:npc_<shape>`의 <shape>(DM-GD-11: cylinder·box·cone·sphere·turtle + basic + tangly).
## (P5-WB) 월드 NPC 겉모습 = 이 몸 + 액세서리 하나(GAME_DESIGN §9.8 · Q-P5-8 — LowPolyCosmetics.acc_*, 붙일 소켓 = ProceduralAssetLibrary.DEFAULT_ATTACH).
##   NPC_ACCESSORY_RIGS = 액세서리마다 맞춰 만든 몸(크기·소켓 높이 기준 — 시험이 이 짝으로 부착을 본다).
## (그림 다듬기 — D-193) 몸은 매끈한 곡면(SmoothMeshBuilder)이고 얼굴은 그 곡면(face_z)을 따라 붙는다. **성격**(persona)은 액세서리가 정한다 —
##   같은 몸을 쓰는 친구들도 눈 · 눈썹 · 안경 · 콧수염 · 앞치마로 갈린다(루미 = 둥근 안경 · 바우 = 콧수염과 공구 띠 · 솔 할머니 = 웃는 눈 · 흰 곱슬머리 · 앞치마 …).
##   액세서리 표에 없으면 몸 모양의 기본 성격. 몸이 차지하는 폭(충돌 반지름)은 예전과 같다.
const NPC_ACCESSORY_RIGS: Dictionary = {
	&"acc_gear_top": &"cylinder", &"acc_antenna": &"sphere", &"acc_leaf_wings": &"sphere", &"acc_mushroom_cap": &"basic",
	&"acc_round_helmet": &"cone", &"acc_number_screen": &"box",
}

const SHAPES: Array[StringName] = [&"basic", &"cylinder", &"box", &"cone", &"sphere", &"turtle", &"tangly"]

const DEFAULT_COLORS: Dictionary = {
	&"basic": "#7FA7FF", &"cylinder": "#7FA7FF", &"box": "#E8B04A", &"cone": "#F7A8B8",
	&"sphere": "#9FE8FF", &"turtle": "#5DB88A", &"tangly": "#F4F7FB",
}

## 몸 곡면: (가장 넓은 높이 비율, 반폭 x, 반깊이 z, 아래 옆모습 지수, 위 옆모습 지수, 가로 단면 지수) — cone · turtle · tangly는 따로
const GIRTH: Dictionary = {
	&"basic": [0.30, 0.30, 0.30, 3.4, 2.7, 2.15], &"cylinder": [0.40, 0.225, 0.225, 5.5, 4.2, 2.1], &"box": [0.46, 0.39, 0.265, 4.4, 4.0, 4.0],
}
## 종 모양 몸 옆선(높이, 반지름) 위 → 아래
const BELL: Array[Vector2] = [Vector2(0.86, 0.0), Vector2(0.845, 0.075), Vector2(0.79, 0.132), Vector2(0.68, 0.186), Vector2(0.54, 0.246), Vector2(0.38, 0.316),
		Vector2(0.22, 0.385), Vector2(0.09, 0.432), Vector2(0.03, 0.436), Vector2(0.0, 0.405)]
const TURTLE_HEAD: Vector3 = Vector3(0.0, 0.245, -0.559)
const TURTLE_HEAD_R: Vector3 = Vector3(0.165, 0.155, 0.17)
const TANGLY_HEAD: Vector3 = Vector3(0.0, 0.2, 0.0)
const TANGLY_HEAD_R: Vector3 = Vector3(0.262, 0.202, 0.242)
const BROWN: Color = Color("#6B4630")
const SILVER: Color = Color("#F1ECE6")

## 성격 표: 액세서리 생성기(또는 몸 모양) → 눈(half · kind) · 눈썹 · 볼 · 소품. girth = 몸 폭 배율 · mouth = 입을 더 내리는 길이(콧수염 밑으로 보이게)
const PERSONAS: Dictionary = {
	&"acc_map_roll": {"half": Vector2(0.037, 0.05), "extras": [&"glasses", &"tuft"]},
	&"acc_hardhat": {"half": Vector2(0.03, 0.038), "brows": &"thick", "brow_color": BROWN, "extras": [&"moustache", &"tool_belt"], "girth": 1.06, "mouth": 0.016},
	&"acc_bread_hat": {"half": Vector2(0.034, 0.042), "rest": &"happy", "extras": [&"curls", &"apron"], "cheek": 1.25},
	&"acc_mushroom_cap": {"half": Vector2(0.038, 0.048), "extras": [&"freckles", &"frill", &"tooth"], "cheek": 1.1},
	&"acc_gear_top": {"half": Vector2(0.031, 0.043), "brows": &"thick", "brow_color": Color("#5B3A1E"), "extras": [&"curl_moustache", &"gauge"], "mouth": 0.018},
	&"acc_antenna": {"half": Vector2(0.044, 0.058), "extras": [&"bolts", &"tooth", &"panel"]},
	&"acc_leaf_wings": {"half": Vector2(0.046, 0.06), "extras": [&"lashes", &"glow_belly"], "cheek": 1.15},
	&"acc_round_helmet": {"half": Vector2(0.034, 0.046), "brows": &"thick", "brow_color": Color("#1E2A55"), "extras": [&"coat"]},
	&"acc_number_screen": {"half": Vector2(0.04, 0.046), "kind": &"square", "extras": [&"keys"]},
	&"basic": {"half": Vector2(0.037, 0.05)},
	&"cylinder": {"half": Vector2(0.032, 0.045), "extras": [&"glasses"]},
	&"box": {"half": Vector2(0.036, 0.046), "brows": &"thick", "brow_color": BROWN},
	&"cone": {"half": Vector2(0.034, 0.046), "extras": [&"coat"]},
	&"sphere": {"half": Vector2(0.044, 0.058)},
	&"turtle": {"half": Vector2(0.032, 0.042), "lids": 0.42, "brows": &"bushy", "brow_color": Color("#E9F2D8"), "cheek": 0.8},
	&"tangly": {"half": Vector2(0.05, 0.066), "cheek": 1.1},
}


## shape별 치수(Body 피벗 기준 m): body_y(발 위 몸 바닥), height(몸 높이), front_z(눈 높이 앞면), eye_y·eye_dx, shoulder(± x, y) · arm_deg(팔을 벌린 각 — 없으면 15),
## head(머리 소켓), back(등 소켓), legs(bool), leg_x
static func dims(shape: StringName) -> Dictionary:
	match shape:
		&"cylinder":
			return {"body_y": 0.14, "height": 0.97, "front_z": -0.217, "eye_y": 0.74, "eye_dx": 0.074, "shoulder": Vector2(0.223, 0.5), "arm_deg": 21.0,
					"head": Vector3(0.0, 0.99, 0.0), "back": Vector3(0.0, 0.5, 0.23), "legs": true, "leg_x": 0.09}
		&"box":
			return {"body_y": 0.14, "height": 0.62, "front_z": -0.26, "eye_y": 0.42, "eye_dx": 0.12, "shoulder": Vector2(0.390, 0.34), "arm_deg": 22.0,
					"head": Vector3(0.0, 0.66, 0.0), "back": Vector3(0.0, 0.32, 0.27), "legs": true, "leg_x": 0.2}
		&"cone":
			return {"body_y": 0.1, "height": 0.86, "front_z": -0.263, "eye_y": 0.5, "eye_dx": 0.082, "shoulder": Vector2(0.286, 0.47), "arm_deg": 30.0,
					"head": Vector3(0.0, 0.86, 0.0), "back": Vector3(0.0, 0.3, 0.33), "legs": false, "leg_x": 0.12}
		&"sphere":
			return {"body_y": 0.18, "height": 0.66, "front_z": -0.32, "eye_y": 0.385, "eye_dx": 0.108, "shoulder": Vector2(0.314, 0.30), "arm_deg": 20.5,
					"head": Vector3(0.0, 0.68, 0.0), "back": Vector3(0.0, 0.33, 0.33), "legs": false, "leg_x": 0.12}
		&"turtle":
			return {"body_y": 0.08, "height": 0.34, "front_z": -0.7, "eye_y": 0.285, "eye_dx": 0.068, "shoulder": Vector2(0.33, 0.045),
					"head": Vector3(0.0, 0.38, -0.56), "back": Vector3(0.0, 0.3, 0.2), "legs": false, "leg_x": 0.3}
		&"tangly":
			return {"body_y": 0.45, "height": 0.42, "front_z": -0.24, "eye_y": 0.22, "eye_dx": 0.095, "shoulder": Vector2(0.271, 0.15),
					"head": Vector3(0.0, 0.44, 0.0), "back": Vector3(0.0, 0.2, 0.28), "legs": false, "leg_x": 0.12}
		_:
			return {"body_y": 0.14, "height": 0.84, "front_z": -0.283, "eye_y": 0.55, "eye_dx": 0.092, "shoulder": Vector2(0.294, 0.39), "arm_deg": 20.5,
					"head": Vector3(0.0, 0.86, 0.0), "back": Vector3(0.0, 0.42, 0.3), "legs": true, "leg_x": 0.13}


static func default_color(shape: StringName) -> Color:
	return Color(String(DEFAULT_COLORS.get(shape, DEFAULT_COLORS[&"basic"])))


## 성격(액세서리 생성기가 표에 있으면 그것, 없으면 몸 모양 기본)
static func persona(shape: StringName, accessory: StringName = &"") -> Dictionary:
	if PERSONAS.has(accessory):
		return PERSONAS[accessory]
	return PERSONAS.get(shape, PERSONAS[&"basic"])


# ---------------------------------------------------------------- 몸 곡면

## 그 높이(Body 기준)의 단면 반폭 x · 반깊이 z(얼굴이 붙는 덩어리 기준)
static func section(shape: StringName, y: float) -> Vector2:
	match shape:
		&"cone":
			for k: int in range(BELL.size() - 1):
				if y <= BELL[k].x and y >= BELL[k + 1].x:
					var r: float = lerpf(BELL[k].y, BELL[k + 1].y, (BELL[k].x - y) / (BELL[k].x - BELL[k + 1].x))
					return Vector2(r, r)
			return Vector2(0.405, 0.405) if y < 0.0 else Vector2.ZERO
		&"sphere":
			var s: float = sqrt(maxf(0.0, 1.0 - pow((y - 0.33) / 0.33, 2.0))) * 0.33
			return Vector2(s, s)
		&"turtle":
			var t: float = sqrt(maxf(0.0, 1.0 - pow((y - TURTLE_HEAD.y) / TURTLE_HEAD_R.y, 2.0)))
			return Vector2(TURTLE_HEAD_R.x, TURTLE_HEAD_R.z) * t
		&"tangly":
			var u: float = sqrt(maxf(0.0, 1.0 - pow((y - TANGLY_HEAD.y) / TANGLY_HEAD_R.y, 2.0)))
			return Vector2(TANGLY_HEAD_R.x, TANGLY_HEAD_R.z) * u
	var g: Array = GIRTH[shape]
	var c: float = g[0]
	var at: float = clampf(y / float(dims(shape)["height"]), 0.0, 1.0)
	var v: float = (at - c) / (1.0 - c) if at > c else (c - at) / c
	var e: float = g[4] if at > c else g[3]
	return Vector2(float(g[1]), float(g[2])) * pow(maxf(0.0, 1.0 - pow(v, e)), 1.0 / e)


## 앞면(−Z) 곡면의 z — 눈 · 입 · 볼 · 안경이 여기에 붙는다
static func face_z(shape: StringName, x: float, y: float) -> float:
	var h: Vector2 = section(shape, y)
	if h.x < 0.0001:
		return 0.0
	var n: float = float(GIRTH[shape][5]) if GIRTH.has(shape) else 2.0
	var z: float = -h.y * pow(maxf(0.0, 1.0 - pow(minf(absf(x) / h.x, 1.0), n)), 1.0 / n)
	return z + (TURTLE_HEAD.z if shape == &"turtle" else 0.0)


## 몸(흰 정점 색 + 아래쪽 옅은 그늘) — 원점 = 몸 바닥 가운데
static func body(shape: StringName) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color.WHITE
	match shape:
		&"cone":
			var line := PackedVector2Array()
			for q: Vector2 in BELL:
				line.append(Vector2(q.y, q.x))
			line.append(Vector2(0.0, 0.0))
			b.add_lathe(line, 22, Vector3.ZERO, Vector2.ONE, 75.0)
			b.grade_height(0, 0.0, 0.4, BokoParts.SHADE, Color.WHITE)
		&"sphere":
			b.add_ball(Vector3(0.33, 0.33, 0.33), 20, 12, Vector3(0.0, 0.33, 0.0))
			b.grade_height(0, 0.0, 0.34, BokoParts.SHADE, Color.WHITE)
		&"turtle":
			_turtle_body(b)
		&"tangly":
			tangly_cloud(b, 14, 9)
			b.grade_height(0, 0.0, 0.26, Color(0.80, 0.84, 0.97), Color.WHITE)
		_:
			_bean(b, shape, 24 if shape == &"box" else 20, 12)
			b.grade_height(0, 0.0, float(dims(shape)["height"]) * 0.5, BokoParts.SHADE, Color.WHITE)
	b.soften_normals(0, Vector3.UP, 0.10)
	return b


static func _bean(b: SmoothMeshBuilder, shape: StringName, radial: int, rings: int) -> void:
	var g: Array = GIRTH[shape]
	var height: float = dims(shape)["height"]
	var levels: Array[Vector4] = []
	for r: int in range(rings + 1):
		var a: float = PI * 0.5 - PI * float(r) / float(rings)
		var up: bool = a >= 0.0
		var e: float = 2.0 / float(g[4] if up else g[3])
		var v: float = pow(absf(sin(a)), e)
		var w: float = pow(maxf(cos(a), 0.0), e) if r > 0 and r < rings else 0.0
		var c: float = g[0]
		levels.append(Vector4((c + v * (1.0 - c) if up else c - v * c) * height, w * float(g[1]), w * float(g[2]), float(g[5])))
	b.add_loft(levels, radial)


## 거북: 낮고 넓은 등딱지 밑 몸 + 목 + 둥근 머리 + 네 발(발가락 쪽이 둥근 통) + 꼬리
static func _turtle_body(b: SmoothMeshBuilder) -> void:
	b.add_lathe(PackedVector2Array([Vector2(0.44, 0.115), Vector2(0.47, 0.06), Vector2(0.44, 0.0), Vector2(0.0, -0.012)]), 22, Vector3.ZERO, Vector2(1.0, 1.08), 75.0)
	b.add_tube(PackedVector3Array([Vector3(0.0, 0.09, -0.36), Vector3(0.0, 0.15, -0.46), Vector3(0.0, 0.23, -0.55)]), PackedFloat32Array([0.11, 0.092, 0.07]), 8, false, false)
	b.add_ball(TURTLE_HEAD_R, 16, 10, TURTLE_HEAD)
	for corner: Vector2 in [Vector2(-0.33, -0.3), Vector2(0.33, -0.3), Vector2(-0.32, 0.31), Vector2(0.32, 0.31)]:
		var levels: Array[Vector4] = [Vector4(0.06, 0.075, 0.085, 2.0), Vector4(-0.03, 0.085, 0.098, 2.2), Vector4(-0.072, 0.082, 0.096, 2.2), Vector4(-0.08, 0.0, 0.0, 2.2)]
		b.add_loft(levels, 8, Vector3(corner.x, 0.0, corner.y))
	b.add_tube(PackedVector3Array([Vector3(0.0, 0.05, 0.45), Vector3(0.0, 0.045, 0.5)]), PackedFloat32Array([0.05, 0.028]), 7)
	b.grade_height(0, -0.08, 0.2, BokoParts.SHADE, Color.WHITE)


## 탱글이 구름 덩어리(둥근 공 여섯 + 꼭대기 말린 꼬리) — 꾸미기 acc_tangly도 같은 구름을 쓴다
static func tangly_cloud(b: SmoothMeshBuilder, radial: int, rings: int) -> void:
	b.add_ball(TANGLY_HEAD_R, radial, rings, TANGLY_HEAD)
	var small: int = maxi(radial - 4, 6)
	var low: int = maxi(rings - 3, 3)
	b.add_ball(Vector3(0.155, 0.135, 0.15), small, low, Vector3(0.206, 0.135, 0.05))
	b.add_ball(Vector3(0.15, 0.13, 0.145), small, low, Vector3(-0.205, 0.14, 0.055))
	b.add_ball(Vector3(0.15, 0.12, 0.13), small, low, Vector3(0.0, 0.10, 0.13))
	b.add_ball(Vector3(0.135, 0.12, 0.125), small, low, Vector3(0.07, 0.345, 0.05))
	b.add_tube(PackedVector3Array([Vector3(0.05, 0.42, 0.05), Vector3(-0.015, 0.462, 0.045), Vector3(-0.072, 0.452, 0.04), Vector3(-0.082, 0.408, 0.036)]),
			PackedFloat32Array([0.075, 0.056, 0.042, 0.026]), maxi(small - 2, 4))


## shape 고유 장식(정점 색) — 거북 등딱지(볼록한 돔 + 육각 무늬 + 테), 상자 몸 허리띠, 종 몸 밑단. 없으면 빈 빌더
static func decoration(shape: StringName) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	match shape:
		&"turtle":
			b.color = Color("#3E8F5E")
			b.add_lathe(PackedVector2Array([Vector2(0.0, 0.36), Vector2(0.17, 0.342), Vector2(0.32, 0.285), Vector2(0.43, 0.2), Vector2(0.49, 0.115)]), 18, Vector3.ZERO,
					Vector2(1.0, 1.08))
			b.grade_height(0, 0.1, 0.36, Color(0.86, 0.88, 0.94), Color(1.06, 1.06, 1.0))
			b.color = Color("#A8C97F")
			b.add_lathe(PackedVector2Array([Vector2(0.475, 0.135), Vector2(0.508, 0.118), Vector2(0.505, 0.09), Vector2(0.45, 0.075)]), 18, Vector3.ZERO, Vector2(1.0, 1.06))
			b.color = Color("#6FBF73")
			for k: int in range(7):
				var a: float = TAU * float(k - 1) / 6.0 + PI / 6.0
				var d: float = 0.0 if k == 0 else 0.62
				var n := Vector3(sin(a) * d, sqrt(1.0 - d * d), cos(a) * d)
				var at := Vector3(n.x * 0.47, 0.055 + n.y * 0.315, n.z * 0.505)
				var up := Vector3(n.x / 0.47, n.y / 0.315, n.z / 0.505).normalized()
				var side: Vector3 = Vector3.BACK.cross(up).normalized()
				b.transform = Transform3D(Basis(side, up.cross(side), -up).orthonormalized(), at)
				b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.115, 0.108) if k == 0 else Vector2(0.092, 0.086), 6, 2.0), 0.020, -1.0, PackedFloat32Array())
			b.transform = Transform3D.IDENTITY
		&"box":
			b.color = Color("#B5835A")
			var rows: Array[Vector4] = []
			for q: Vector2 in [Vector2(0.196, -0.004), Vector2(0.19, 0.014), Vector2(0.138, 0.014), Vector2(0.132, -0.004)]:
				var h: Vector2 = section(&"box", q.x)
				rows.append(Vector4(q.x, h.x + q.y, h.y + q.y, 4.0))
			b.add_loft(rows, 24)
			b.color = LowPolyPalette.BOKO_PATTERN
			b.add_soft_box(Vector3(0.085, 0.074, 0.026), Vector3(0.0, 0.165, face_z(&"box", 0.0, 0.165) - 0.016), 0.012, 1)
		&"cone":
			b.color = Color("#FFF1DA")
			b.add_lathe(PackedVector2Array([Vector2(0.424, 0.108), Vector2(0.437, 0.094), Vector2(0.44, 0.045), Vector2(0.43, 0.03)]), 22)
	return b


# ---------------------------------------------------------------- 얼굴

## 눈 1개(원점 = 눈 중심). side = −1 왼쪽 · 1 오른쪽 — 몸 곡면을 따라 살짝 돌아간다. kind = 성격 표 "kind"(square = 네모 눈)
static func eye(shape: StringName, look: Dictionary = {}, side: float = 0.0) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var p: Dictionary = look if not look.is_empty() else persona(shape)
	var half: Vector2 = p["half"]
	var turn: float = _eye_turn(shape) * side
	if StringName(p.get("kind", &"")) == &"square":
		b.color = LowPolyPalette.BOKO_EYE
		b.add_pillow(SmoothMeshBuilder.oval(half, 16, 4.0), half.x * 0.28, -1.0, PackedFloat32Array([0.7, 0.94]), func(q: Vector2) -> float: return q.x * turn)
		b.color = Color("#7CF0C0")
		b.add_pillow(SmoothMeshBuilder.oval(Vector2(half.x * 0.62, half.y * 0.15), 8, 3.5, Vector2(0.0, -half.y * 0.45)), 0.001, -1.0, PackedFloat32Array(),
				func(q: Vector2) -> float: return q.x * turn - half.x * 0.29)
		b.color = LowPolyPalette.WHITE_SOFT
		b.add_pillow(SmoothMeshBuilder.oval(Vector2(half.x * 0.30, half.y * 0.30), 8, 3.0, Vector2(half.x * 0.28, half.y * 0.36)), 0.001, -1.0, PackedFloat32Array(),
				func(q: Vector2) -> float: return q.x * turn - half.x * 0.29)
	else:
		BokoParts.eye_shape(b, half, turn)
	return b


static func eye_happy(shape: StringName, look: Dictionary, side: float) -> LowPolyMeshBuilder:
	return BokoParts.eye_happy(look["half"], _eye_turn(shape) * side)


## 눈 자리에서 옆으로 갈수록 뒤로 가는 기울기(z/x)
static func _eye_turn(shape: StringName) -> float:
	var d: Dictionary = dims(shape)
	var x: float = d["eye_dx"]
	var y: float = d["eye_y"]
	return (face_z(shape, x + 0.02, y) - face_z(shape, x - 0.02, y)) / 0.04


static func mouth(expression: StringName) -> LowPolyMeshBuilder:
	return BokoParts.mouth(expression)


## 눈썹 1개(원점 = 눈썹 가운데) — thick 통통 · soft 가는 활 · bushy 북슬한 뭉치
static func brow(shape: StringName, look: Dictionary, side: float) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = look.get("brow_color", LowPolyPalette.BOKO_EYE)
	var half: Vector2 = look["half"]
	var turn: float = _eye_turn(shape) * side
	var kind: StringName = look.get("brows", &"soft")
	var pts := PackedVector3Array()
	var radii := PackedFloat32Array()
	for k: int in range(5):
		var u: float = lerpf(-1.0, 1.0, float(k) / 4.0)
		var x: float = u * half.x * (1.15 if kind != &"bushy" else 1.35)
		pts.append(Vector3(x, (1.0 - u * u) * 0.011 - 0.005 * u * side, x * turn))
		var fat: float = {&"thick": 0.0115, &"soft": 0.0062, &"bushy": 0.017}.get(kind, 0.0062)
		radii.append(fat * (1.0 - 0.35 * u * u))
	b.add_tube(pts, radii, 4)
	return b


## 눈꺼풀 둘(몸 색 조금 진하게 — 리그가 팔 재질로 그린다): cover = 눈 위쪽을 덮는 비율(차분한 노바 · 졸린 모스). 없으면 빈 빌더
static func lids(shape: StringName, look: Dictionary) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var cover: float = look.get("lids", 0.0)
	if cover <= 0.0:
		return b
	b.color = Color.WHITE
	var half: Vector2 = look["half"]
	var d: Dictionary = dims(shape)
	for sx: float in [-1.0, 1.0]:
		var at := Vector2(float(d["eye_dx"]) * sx, float(d["eye_y"]))
		var turn: float = _eye_turn(shape) * sx
		var edge: float = half.y * (1.0 - 2.0 * cover)
		var out := PackedVector2Array()
		for k: int in range(9):
			var a: float = PI * float(k) / 8.0
			out.append(at + Vector2(cos(a) * half.x * 1.22, edge + sin(a) * (half.y * 1.22 - edge)))
		var base: float = face_z(shape, at.x, at.y)
		b.add_pillow(out, half.x * 0.42, -1.0, PackedFloat32Array([0.6, 0.92]), func(q: Vector2) -> float: return base + (q.x - at.x) * turn - 0.004)
	return b


## 얼굴과 몸의 움직이지 않는 소품(볼 · 안경 · 콧수염 · 앞치마 … — 성격 표 extras). 모두 몸 곡면에 붙는다
static func features(shape: StringName, look: Dictionary) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var d: Dictionary = dims(shape)
	var half: Vector2 = look["half"]
	var ex: float = d["eye_dx"]
	var ey: float = d["eye_y"]
	var fz := func(q: Vector2) -> float: return face_z(shape, q.x, q.y) - 0.002
	var cheek: float = look.get("cheek", 1.0)
	b.color = LowPolyPalette.BOKO_CHEEK
	for sx: float in [-1.0, 1.0]:
		var c := Vector2(sx * (ex + half.x * 0.95 + 0.012), ey - half.y - 0.022)
		b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.030, 0.020) * cheek, 10, 2.0, c), 0.002, -1.0, PackedFloat32Array([0.6]), fz)
	b.soften_normals(0, Vector3.UP, 0.3)
	for e: StringName in look.get("extras", []):
		_extra(b, e, shape, half, ex, ey, fz)
	b.transform = Transform3D.IDENTITY
	return b


static func _extra(b: SmoothMeshBuilder, kind: StringName, shape: StringName, half: Vector2, ex: float, ey: float, fz: Callable) -> void:
	match kind:
		&"glasses":
			b.color = Color("#FFD45C")
			b.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, ey, face_z(shape, 0.0, ey) - 0.022))
			LowPolyCosmetics.glasses(b, ex, half.y * 1.28, 0.0072, 0.30, 0.055, false)
			b.transform = Transform3D.IDENTITY
		&"moustache":
			b.color = BROWN
			for sx: float in [-1.0, 1.0]:
				var lobe := PackedVector2Array([Vector2(0.0, 0.016), Vector2(0.034, 0.020), Vector2(0.066, 0.006), Vector2(0.088, -0.016), Vector2(0.082, -0.028),
						Vector2(0.05, -0.022), Vector2(0.018, -0.012), Vector2(0.0, -0.006)])
				for i: int in range(lobe.size()):
					lobe[i] = Vector2(lobe[i].x * sx, lobe[i].y + ey - 0.064)
				b.add_pillow(lobe, 0.022, -1.0, PackedFloat32Array([0.65]), fz, null, Vector2(0.042 * sx, ey - 0.064))
		&"curl_moustache":
			b.color = Color("#5B3A1E")
			for sx: float in [-1.0, 1.0]:
				var pts := PackedVector3Array()
				for q: Vector2 in [Vector2(0.004, -0.060), Vector2(0.034, -0.066), Vector2(0.062, -0.060), Vector2(0.082, -0.042), Vector2(0.078, -0.026)]:
					pts.append(Vector3(q.x * sx, ey + q.y, face_z(shape, q.x, ey + q.y) - 0.008))
				b.add_tube(pts, PackedFloat32Array([0.013, 0.014, 0.011, 0.007, 0.0045]), 4)
		&"tooth":
			b.color = LowPolyPalette.WHITE_SOFT
			var ty: float = ey - half.y - 0.044
			b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.0095, 0.0105), 7, 3.5, Vector2(0.017, ty)), 0.004, -1.0, PackedFloat32Array(), func(q: Vector2) -> float: return float(fz.call(q)) - 0.004)
		&"freckles":
			b.color = LowPolyPalette.BOKO_CHEEK.darkened(0.28)
			for sx: float in [-1.0, 1.0]:
				for q: Vector2 in [Vector2(-0.014, 0.004), Vector2(0.002, -0.008), Vector2(0.016, 0.004)]:
					b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.0048, 0.0048), 5, 2.0, Vector2(sx * (ex + half.x * 0.95 + 0.012) + q.x, ey - half.y - 0.022 + q.y)), 0.001, -1.0,
							PackedFloat32Array(), func(p: Vector2) -> float: return float(fz.call(p)) - 0.003)
		&"lashes":
			b.color = LowPolyPalette.BOKO_EYE
			for sx: float in [-1.0, 1.0]:
				for k: int in range(2):
					var a: float = [0.62, 0.22][k]
					var from := Vector2(cos(a) * half.x * 0.96, sin(a) * half.y * 0.96)
					var to: Vector2 = from + Vector2(cos(a) + 0.35, sin(a) + 0.25).normalized() * 0.024
					b.add_tube(PackedVector3Array([_on(shape, sx * (ex + from.x), ey + from.y, 0.006), _on(shape, sx * (ex + to.x), ey + to.y, 0.007)]),
							PackedFloat32Array([0.0055, 0.003]), 4)
		&"tuft":
			b.color = Color("#5F86E6")
			for k: int in range(3):
				var lean: float = [-0.55, 0.0, 0.55][k]
				b.add_tube(PackedVector3Array([Vector3(lean * 0.05, 0.815, -0.03), Vector3(lean * 0.10, 0.885, -0.055), Vector3(lean * 0.17, 0.915 - 0.012 * absf(lean), -0.105)]),
						PackedFloat32Array([0.034, 0.024, 0.009]), 6)
		&"curls":
			b.color = SILVER
			for sx: float in [-1.0, 1.0]:
				for q: Vector3 in [Vector3(0.212, 0.725, 0.0), Vector3(0.252, 0.625, 0.02)]:
					b.add_ball(Vector3(0.064, 0.062, 0.07), 8, 5, Vector3(q.x * sx, q.y, q.z))
		&"apron":
			b.color = Color("#FFF6E6")
			var bib: PackedVector2Array = SmoothMeshBuilder.oval(Vector2(0.185, 0.155), 16, 3.2, Vector2(0.0, 0.235))
			b.add_pillow(bib, 0.012, -1.0, PackedFloat32Array([0.6, 0.94]), fz)
			b.color = Color("#E8664A")
			for sx: float in [-1.0, 1.0]:
				b.add_tube(PackedVector3Array([_on(shape, 0.135 * sx, 0.365, 0.010), _on(shape, 0.2 * sx, 0.44, 0.006), _on(shape, 0.262 * sx, 0.50, 0.002)]), PackedFloat32Array([0.011]), 4, false, false)
			var heart := PackedVector2Array([Vector2(0.0, 0.020), Vector2(0.018, 0.036), Vector2(0.040, 0.030), Vector2(0.044, 0.008), Vector2(0.024, -0.020), Vector2(0.0, -0.040),
					Vector2(-0.024, -0.020), Vector2(-0.044, 0.008), Vector2(-0.040, 0.030), Vector2(-0.018, 0.036)])
			for i: int in range(heart.size()):
				heart[i] += Vector2(0.0, 0.225)
			b.add_pillow(heart, 0.010, -1.0, PackedFloat32Array([0.65]), func(q: Vector2) -> float: return float(fz.call(q)) - 0.012, null, Vector2(0.0, 0.225))
		&"tool_belt":
			b.color = Color("#8A5A3B")
			_ring(b, shape, [Vector2(0.232, -0.004), Vector2(0.226, 0.016), Vector2(0.176, 0.016), Vector2(0.17, -0.004)], 20, 1.06)
			b.color = Color("#FFD45C")
			b.add_soft_box(Vector3(0.062, 0.062, 0.02), Vector3(0.0, 0.201, face_z(shape, 0.0, 0.2) - 0.022), 0.009, 1)
			b.color = Color("#6E4730")
			b.add_soft_box(Vector3(0.10, 0.095, 0.05), _on(shape, 0.165, 0.165, 0.02), 0.016, 1)
			b.color = Color("#FF8C42")
			b.add_tube(PackedVector3Array([_on(shape, 0.15, 0.19, 0.02), _on(shape, 0.146, 0.262, 0.028)]), PackedFloat32Array([0.011]), 5)
			b.color = LowPolyCosmetics.STEEL
			b.add_tube(PackedVector3Array([_on(shape, 0.186, 0.19, 0.018), _on(shape, 0.19, 0.245, 0.026)]), PackedFloat32Array([0.013]), 5)
		&"frill":
			b.color = Color("#FFF1DA")
			var top := PackedVector3Array()
			var edge := PackedVector3Array()
			var low := PackedVector3Array()
			for i: int in range(24):
				var a: float = TAU * float(i) / 24.0
				var h: float = section(shape, 0.30).x
				var flute: float = 0.010 * cos(a * 12.0)
				top.append(Vector3(cos(a) * (h - 0.006), 0.335, sin(a) * (h - 0.006)))
				edge.append(Vector3(cos(a) * (h + 0.062 + flute), 0.262 + flute * 0.6, sin(a) * (h + 0.062 + flute)))
				low.append(Vector3(cos(a) * (h - 0.004), 0.262, sin(a) * (h - 0.004)))
			b.add_grid([top, edge, low], true)
		&"gauge":
			b.color = LowPolyCosmetics.STEEL
			_ring(b, shape, [Vector2(0.27, -0.004), Vector2(0.262, 0.014), Vector2(0.222, 0.014), Vector2(0.214, -0.004)], 18, 1.0)
			b.color = Color("#5B6C80")
			b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.072, 0.072), 14, 2.0, Vector2(0.0, 0.42)), 0.012, -1.0, PackedFloat32Array([0.92]), fz)
			b.color = Color("#FFF6E6")
			b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.056, 0.056), 14, 2.0, Vector2(0.0, 0.42)), 0.004, -1.0, PackedFloat32Array(), func(q: Vector2) -> float: return float(fz.call(q)) - 0.012)
			b.color = Color("#E8664A")
			b.add_tube(PackedVector3Array([_on(shape, 0.0, 0.415, 0.018), _on(shape, 0.027, 0.448, 0.019)]), PackedFloat32Array([0.0055, 0.003]), 4)
		&"bolts":
			b.color = LowPolyCosmetics.STEEL
			for sx: float in [-1.0, 1.0]:
				b.transform = Transform3D(Basis(Vector3.FORWARD, sx * (PI * 0.5 - 0.42)), Vector3(sx * 0.292, 0.462, 0.0))
				b.add_lathe(PackedVector2Array([Vector2(0.0, 0.046), Vector2(0.03, 0.040), Vector2(0.044, 0.014), Vector2(0.05, -0.012)]), 10)
			b.transform = Transform3D.IDENTITY
		&"panel":
			b.color = Color("#FFF6E6")
			b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.112, 0.062), 14, 3.2, Vector2(0.0, 0.158)), 0.008, -1.0, PackedFloat32Array([0.9]), fz)
			for k: int in range(3):
				b.color = [Color("#FF8C42"), Color("#FFD45C"), Color("#5CC8FF")][k]
				b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.017, 0.017), 8, 2.0, Vector2(-0.056 + 0.056 * float(k), 0.158)), 0.010, -1.0, PackedFloat32Array(),
						func(q: Vector2) -> float: return float(fz.call(q)) - 0.006)
		&"glow_belly":
			b.color = Color("#FFFBE0")
			var belly: int = b.vertex_count()
			b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.150, 0.098), 16, 2.0, Vector2(0.0, 0.160)), 0.004, -1.0, PackedFloat32Array([0.5, 0.8]), fz, Color("#FFEFA0"))
			b.soften_normals(belly, Vector3(0.0, 1.0, -0.6).normalized(), 0.6)
		&"coat":
			b.color = LowPolyPalette.BOKO_HAT
			b.add_tube(PackedVector3Array([_on(shape, 0.0, 0.372, 0.002), _on(shape, 0.0, 0.24, 0.002), _on(shape, 0.0, 0.10, 0.002)]), PackedFloat32Array([0.007]), 4, false, false)
			for sx: float in [-1.0, 1.0]:
				for y: float in [0.33, 0.235, 0.14]:
					b.add_ball(Vector3(0.019, 0.019, 0.012), 8, 4, _on(shape, 0.068 * sx, y, 0.004))
			b.transform = Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.38), _on(shape, 0.165, 0.33, 0.008))
			b.add_pillow(SmoothMeshBuilder.star_outline(0.036), 0.012, -1.0, PackedFloat32Array([0.6]))
			b.transform = Transform3D.IDENTITY
		&"keys":
			for k: int in range(6):
				b.color = [Color("#FFF6E6"), Color("#7CF0C0"), Color("#FFF6E6"), Color("#5CC8FF"), Color("#FFF6E6"), Color("#FF8FB1")][k]
				var x: float = (-0.27 + 0.054 * float(k)) if k < 3 else (0.162 + 0.054 * float(k - 3))
				b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.021, 0.021), 8, 4.0, Vector2(x, 0.255)), 0.006, -1.0, PackedFloat32Array([0.86]), fz)


## 몸 앞 곡면 위 점(lift만큼 앞)
static func _on(shape: StringName, x: float, y: float, lift: float) -> Vector3:
	return Vector3(x, y, face_z(shape, x, y) - lift)


## 몸을 감는 띠: rows = (높이, 몸에서 뜬 두께) 위 → 아래
static func _ring(b: SmoothMeshBuilder, shape: StringName, rows: Array[Vector2], radial: int, girth: float) -> void:
	var levels: Array[Vector4] = []
	var n: float = float(GIRTH[shape][5]) if GIRTH.has(shape) else 2.0
	for q: Vector2 in rows:
		var h: Vector2 = section(shape, q.x)
		levels.append(Vector4(q.x, h.x * girth + q.y, h.y + q.y, n))
	b.add_loft(levels, radial)


## 짧은 팔(벙어리장갑 손 + 엄지) — 원점 = 어깨
static func arm(shape: StringName) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color.WHITE
	if shape == &"turtle":
		b.add_ball(Vector3(0.05, 0.045, 0.06), 8, 5, Vector3(0.0, -0.02, 0.0))
		return b
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.022), Vector2(0.030, 0.008), Vector2(0.036, -0.04), Vector2(0.030, -0.105)]), 7)
	b.add_ball(Vector3(0.044, 0.046, 0.043), 8, 5, Vector3(0.0, -0.128, -0.002))
	b.add_ball(Vector3(0.016, 0.022, 0.017), 5, 3, Vector3(0.0, -0.112, -0.042))
	return b


## 짧은 다리 + 둥근 신발 — 원점 = 엉덩이(body_y + 0.02)
static func leg() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_SHOE.lightened(0.08)
	b.add_lathe(PackedVector2Array([Vector2(0.044, 0.08), Vector2(0.046, -0.1)]), 8)
	b.color = LowPolyPalette.BOKO_SHOE
	var shoe: Array[Vector4] = [Vector4(0.078, 0.0, 0.0, 2.0), Vector4(0.068, 0.036, 0.045, 2.0), Vector4(0.042, 0.060, 0.078, 2.0), Vector4(0.0, 0.064, 0.086, 2.2)]
	b.add_loft(shoe, 10, Vector3(0.0, -0.16, -0.02))
	return b
