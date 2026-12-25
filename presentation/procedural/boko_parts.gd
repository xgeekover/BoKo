class_name BokoParts
extends RefCounted
## 보코 부품 메시 생성기(GAME_DESIGN §3.1 표 — 독자 디자인: 머리와 몸이 한 덩어리인 달걀 몸 + 크림 얼굴판 + 노란 챙 모자 + 청록 블록 주머니·꼬리 깃발).
## (그림 다듬기 — D-193) 각진 통 → **매끈하게 이어지는 둥근 몸**(SmoothMeshBuilder — 이웃 면에서 법선을 섞는다). 삼각형: 리그 합계 ≤ 3,000(PERFORMANCE_PLAN §5.2),
##   보코 동상(LowPolyLandmarks.boko_statue)이 같은 부품을 모으므로 몸 + 부품 + 기본 모자 ≤ 2,300을 지킨다.
## ProceduralBokoRig가 부품마다 MeshInstance3D로 붙여 트윈으로 움직인다. 좌표 = 각 부품 피벗 기준, 앞 = −Z.
## 몸·팔·다리는 정점 색 흰색 바탕(재질 알베도 = body_color — 꾸미기로 바꿈)에 옅은 그늘만 곱하고, 나머지는 정점 색(LowPolyPalette.BOKO_*).
## 얼굴(판 · 눈 · 볼 · 입)은 몸 곡면 함수(body_front_z)를 따라 휜다 — 어느 각도에서도 뜨거나 파묻히지 않는다.

# 치수(m) — GAME_DESIGN §3.1 (키 약 0.9 m)
const BODY_SIZE: Vector3 = Vector3(0.62, 0.57, 0.58)
const BODY_ROUNDNESS: float = 2.45         # 가로 단면 초타원 지수(2 = 원, 4 = 둥근 네모)
const BODY_WIDEST: float = 0.41            # 가장 넓은 높이(0 = 바닥 · 1 = 꼭대기) — 아래가 통통한 달걀
const BODY_BULGE_LO: float = 2.75          # 아래쪽 옆모습 지수(클수록 통통)
const BODY_BULGE_HI: float = 2.4           # 위쪽 옆모습 지수
const BODY_BOTTOM_Y: float = 0.14          # 발바닥(y = 0) 위 몸 바닥 — Body 피벗
const HIP_Y: float = 0.165                 # 다리 피벗(몸 안쪽)
const LEG_X: float = 0.125
const SHOULDER: Vector3 = Vector3(0.294, 0.305, 0.0)    # Body 기준(± x)
const FACE_CENTER_Y: float = 0.318         # 얼굴판 가운데 높이(Body 기준)
const FACE_HALF: Vector2 = Vector2(0.232, 0.166)      # 얼굴판 반폭 · 반높이(아래 끝 = Body y 0.152 — 옷이 그 밑에 온다)
const PLATE_THICK: float = 0.012
const EYE_X: float = 0.098
const EYE_Y: float = 0.34
const EYE_HALF: Vector2 = Vector2(0.044, 0.062)
const MOUTH_Y: float = 0.238
const HEAD_SOCKET: Vector3 = Vector3(0.0, 0.615, 0.0)  # Body 기준 = 몸 중심 + (0, 0.33, 0) (GAME_DESIGN §3.5)
const BACK_SOCKET: Vector3 = Vector3(0.0, 0.335, 0.3)  # 몸 중심 + (0, 0.05, 0.30)
const FACE_SOCKET_Y: float = EYE_Y         # face 소켓 = 눈 높이 얼굴판 앞
const OUTFIT_ANCHOR: Vector3 = Vector3(0.0, 0.12, 0.0)  # 몸 하단 띠(얼굴판 아래 끝 밑 — 얼굴을 가리지 않게)
const POUCH_CENTER: Vector3 = Vector3(0.0, 0.26, 0.345)
const LID_HINGE: Vector3 = Vector3(0.0, 0.39, 0.415)
const FLAG_PIVOT: Vector3 = Vector3(0.0, 0.53, 0.2)
const FLAG_TILT_DEG: float = 45.0
const HAND_TIP: Vector3 = Vector3(0.0, -0.2, -0.01)   # 팔 피벗 기준 손끝(hand_r 소켓)
const SHADE: Color = Color(0.88, 0.84, 0.92)          # 몸 아래쪽 그늘(곱하는 색 — 몸 색과 무관하게 푸른 쪽)


# ---------------------------------------------------------------- 몸 곡면(부품 · 꾸미기가 함께 쓰는 식)

## 그 높이(Body 기준 y)의 굵기 비율 0~1 — 가장 넓은 곳 = 1
static func body_girth(y: float) -> float:
	var t: float = clampf(y / BODY_SIZE.y, 0.0, 1.0)
	var v: float = (t - BODY_WIDEST) / (1.0 - BODY_WIDEST) if t > BODY_WIDEST else (BODY_WIDEST - t) / BODY_WIDEST
	var e: float = BODY_BULGE_HI if t > BODY_WIDEST else BODY_BULGE_LO
	return pow(maxf(0.0, 1.0 - pow(v, e)), 1.0 / e)


## 그 높이의 몸 단면(반폭 x · 반깊이 z) — 옷이 몸에 맞춰 감긴다
static func body_section(y: float) -> Vector2:
	return Vector2(BODY_SIZE.x, BODY_SIZE.z) * 0.5 * body_girth(y)


## 몸 앞면(−Z) 곡면의 z(Body 기준 x, y)
static func body_front_z(x: float, y: float) -> float:
	var h: Vector2 = body_section(y)
	if h.x < 0.0001:
		return 0.0
	var t: float = 1.0 - pow(minf(absf(x) / h.x, 1.0), BODY_ROUNDNESS)
	return -h.y * pow(maxf(t, 0.0), 1.0 / BODY_ROUNDNESS)


## 몸 겉면 위 점(Body 기준): 높이 y, 앞(−Z)에서 옆으로 잰 각 a(라디안 — + = 오른쪽), 바깥으로 off만큼 띄움 — 조끼 · 망토가 몸을 따라 감긴다
static func body_point(y: float, a: float, off: float = 0.0) -> Vector3:
	var h: Vector2 = body_section(y) + Vector2(off, off)
	if h.x < 0.0001:
		return Vector3(0.0, y, 0.0)
	var r: float = pow(pow(absf(sin(a)) / h.x, BODY_ROUNDNESS) + pow(absf(cos(a)) / h.y, BODY_ROUNDNESS), -1.0 / BODY_ROUNDNESS)
	return Vector3(sin(a) * r, y, -cos(a) * r)


## 얼굴판 앞면 z — 눈·입·볼·face 소켓이 여기에 붙는다
static func plate_front_z(x: float, y: float) -> float:
	return body_front_z(x, y) - PLATE_THICK


## 달걀 몸(한 덩어리 = 머리 + 몸). 아래로 갈수록 옅은 그늘
static func body(radial: int = 20, rings: int = 11) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var levels: Array[Vector4] = []
	var tint := PackedColorArray()
	for r: int in range(rings + 1):
		var a: float = PI * 0.5 - PI * float(r) / float(rings)            # +90° 꼭대기 → −90° 바닥
		var up: bool = a >= 0.0
		var e: float = 2.0 / (BODY_BULGE_HI if up else BODY_BULGE_LO)
		var v: float = pow(absf(sin(a)), e)
		var g: float = pow(maxf(cos(a), 0.0), e) if absf(a) < PI * 0.5 - 0.0001 else 0.0
		var t: float = BODY_WIDEST + v * (1.0 - BODY_WIDEST) if up else BODY_WIDEST - v * BODY_WIDEST
		levels.append(Vector4(t * BODY_SIZE.y, g * BODY_SIZE.x * 0.5, g * BODY_SIZE.z * 0.5, BODY_ROUNDNESS))
		tint.append(SHADE.lerp(Color.WHITE, smoothstep(0.02, 0.5, t)))
	b.add_loft(levels, radial, Vector3.ZERO, tint)
	b.soften_normals(0, Vector3.UP, 0.10)
	return b


## 얼굴판(크림 — 몸 앞면을 따라 휜 둥근 판, 옆 벽이 몸속으로 들어가 틈이 없다) + 번지는 볼 2개 — 앞면 식별 1순위(D1)
static func face() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_FACE
	var plate: PackedVector2Array = SmoothMeshBuilder.oval(FACE_HALF, 28, 2.7)
	var rows: Array[PackedVector3Array] = []
	var edge: Color = LowPolyPalette.BOKO_FACE.darkened(0.07)
	# (가운데에서 비율, 몸에서 뜬 높이) — 마지막 = 몸속 벽
	for k: Vector2 in [Vector2(0.0, PLATE_THICK), Vector2(0.52, PLATE_THICK), Vector2(0.88, PLATE_THICK), Vector2(0.975, PLATE_THICK * 0.8),
			Vector2(1.0, PLATE_THICK * 0.35), Vector2(1.0, -0.018)]:
		var row := PackedVector3Array()
		for q: Vector2 in plate:
			var at := Vector2(q.x * k.x, FACE_CENTER_Y + q.y * k.x)
			row.append(Vector3(at.x, at.y, body_front_z(at.x, at.y) - k.y))
		rows.append(row)
	b.add_grid(rows, true, Vector3.FORWARD, PackedColorArray([b.color, b.color, b.color, b.color.lerp(edge, 0.5), edge, edge]))
	b.color = LowPolyPalette.BOKO_CHEEK
	for x: float in [-0.166, 0.166]:
		b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.044, 0.03), 12, 2.0, Vector2(x, 0.26)), 0.001, -1.0, PackedFloat32Array([0.62]), _cheek_base,
				LowPolyPalette.BOKO_FACE.lerp(LowPolyPalette.BOKO_CHEEK, 0.45))
	b.soften_normals(0, Vector3(0.0, 1.0, -0.15), 0.38)                   # 얼굴이 늘 밝게(해가 등 뒤에 있어도 잿빛이 되지 않게)
	return b


static func _cheek_base(q: Vector2) -> float:
	return plate_front_z(q.x, q.y) - 0.002


## 눈 1개 — 원점 = 눈 중심(깜빡임은 y 스케일). 남색 달걀 + 아래쪽 은은한 푸른빛 + 하이라이트 둘(큰 것 위 · 작은 것 아래).
## side = −1 왼쪽 · 1 오른쪽: 얼굴 곡면을 따라 살짝 돌아간다(0 = 평평)
static func eye(side: float = 0.0, half: Vector2 = EYE_HALF) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var turn: float = (plate_front_z(EYE_X + 0.03, EYE_Y) - plate_front_z(EYE_X - 0.03, EYE_Y)) / 0.06 * side
	eye_shape(b, half, turn)
	return b


## 눈 그림(보코 · 친구들 공용): half = 반폭 · 반높이, turn = 옆으로 갈수록 뒤로 가는 기울기(z/x). fine = 자세히(끄면 점 적게 · 하이라이트 하나 — 작은 구름 친구)
static func eye_shape(b: SmoothMeshBuilder, half: Vector2, turn: float = 0.0, fine: bool = true) -> void:
	var from: int = b.vertex_count()
	b.color = LowPolyPalette.BOKO_EYE
	b.add_pillow(SmoothMeshBuilder.oval(half, 16 if fine else 10, 2.2), half.x * 0.32, -1.0,
			PackedFloat32Array([0.6, 0.93]) if fine else PackedFloat32Array([0.8]), func(q: Vector2) -> float: return q.x * turn)
	b.grade_height(from, b.transform.origin.y - half.y, b.transform.origin.y + half.y * 0.25, Color(2.0, 2.1, 2.5), Color.WHITE)
	b.color = LowPolyPalette.WHITE_SOFT
	for spot: Vector3 in [Vector3(0.30, 0.38, 0.36), Vector3(-0.34, -0.40, 0.19)]:
		if not fine and spot.x < 0.0:
			continue
		var at := Vector2(spot.x * half.x, spot.y * half.y)
		b.add_pillow(SmoothMeshBuilder.oval(Vector2(half.x, half.x * 1.12) * spot.z, 9 if fine else 6, 2.0, at), 0.002, -1.0, PackedFloat32Array(),
				func(q: Vector2) -> float: return q.x * turn - half.x * 0.33 - 0.0012)


## 웃는 눈(∩ — 감고 웃는 모양) · 원점 = 눈 중심
static func eye_happy(half: Vector2 = EYE_HALF, turn: float = 0.0) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_EYE
	var pts := PackedVector3Array()
	for k: int in range(7):
		var a: float = lerpf(PI * 0.95, PI * 0.05, float(k) / 6.0)
		var x: float = cos(a) * half.x * 1.15
		pts.append(Vector3(x, sin(a) * half.y * 0.72 - half.y * 0.25, x * turn - 0.003))
	b.add_tube(pts, PackedFloat32Array([half.x * 0.2]), 5)
	return b


## 입 모양(GAME_DESIGN §3.1 "표정 4종: 기본·웃음·놀람·갸웃" + 대화 초상의 풀 죽은 입 sad) — 원점 = 입 중심(얼굴판 앞)
static func mouth(expression: StringName) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_EYE
	b.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.004))   # 얼굴 곡면보다 조금 앞(위쪽이 파묻히지 않게)
	match expression:
		&"big":
			var open := PackedVector2Array()
			for k: int in range(5):
				open.append(Vector2(lerpf(0.05, -0.05, float(k) / 4.0), 0.018 - 0.006 * sin(PI * float(k) / 4.0)))
			for k: int in range(1, 8):
				var a: float = PI + PI * float(k) / 8.0
				open.append(Vector2(cos(a) * 0.05, 0.018 + sin(a) * 0.056))
			b.add_pillow(open, 0.002, -1.0, PackedFloat32Array(), Callable(), null, Vector2(0.0, -0.006))
			b.color = Color("#FF7F8E")
			b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.026, 0.0135), 8, 2.0, Vector2(0.0, -0.021)), 0.001, -1.0, PackedFloat32Array(),
					func(_q: Vector2) -> float: return -0.0025)
		&"surprised":
			b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.019, 0.025), 10), 0.002, -1.0, PackedFloat32Array())
			b.color = Color("#FF7F8E")
			b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.011, 0.008), 6, 2.0, Vector2(0.0, -0.011)), 0.001, -1.0, PackedFloat32Array(),
					func(_q: Vector2) -> float: return -0.0025)
		&"puzzled":
			var wave := PackedVector3Array()
			for k: int in range(8):
				var x: float = lerpf(-0.038, 0.038, float(k) / 7.0)
				wave.append(Vector3(x, 0.006 * sin(x * 82.0) + x * 0.12, 0.0))
			b.add_tube(wave, PackedFloat32Array([0.0062]), 4)
		&"sad":
			b.add_tube(SmoothMeshBuilder.arc(Vector3(0.0, -0.03, 0.0), Vector2(0.034, 0.03), PI * 0.86, PI * 0.14, 6), PackedFloat32Array([0.006]), 5)
		_:
			b.add_tube(SmoothMeshBuilder.arc(Vector3(0.0, 0.016, 0.0), Vector2(0.045, 0.029), PI * 1.06, PI * 1.94, 7), PackedFloat32Array([0.0068]), 4)
	return b


# ---------------------------------------------------------------- 등(D3 — 청록 주머니 · 깃발)

## 블록 주머니(둥근 상자 + 앞주머니 + 노란 코딩 블록 무늬 — 위 홈 · 아래 톱니) — Body 기준 POUCH_CENTER
static func pouch() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_POUCH
	b.add_soft_box(Vector3(0.3, 0.25, 0.15), POUCH_CENTER + Vector3(0.0, 0.0, -0.005), 0.045, 1)
	b.grade_height(0, POUCH_CENTER.y - 0.13, POUCH_CENTER.y + 0.05, Color(0.80, 0.84, 0.92), Color.WHITE)
	b.color = LowPolyPalette.BOKO_POUCH.darkened(0.16)
	b.add_soft_box(Vector3(0.215, 0.135, 0.03), POUCH_CENTER + Vector3(0.0, -0.035, 0.07), 0.013, 1)
	b.color = LowPolyPalette.BOKO_PATTERN
	b.add_soft_box(Vector3(0.12, 0.066, 0.026), POUCH_CENTER + Vector3(0.0, -0.022, 0.086), 0.01, 1)
	b.add_box(Vector3(0.036, 0.018, 0.022), POUCH_CENTER + Vector3(-0.024, -0.062, 0.086))
	return b


## 주머니 덮개 — 원점 = 경첩(주머니 뒤 위 모서리), 덮개는 몸 쪽(−Z)으로 뻗는다. 회전 x +70° = 열림
static func pouch_lid() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_POUCH.lightened(0.10)
	b.add_soft_box(Vector3(0.326, 0.05, 0.172), Vector3(0.0, 0.0, -0.07), 0.022, 1)
	b.color = LowPolyPalette.BOKO_PATTERN
	b.add_soft_box(Vector3(0.062, 0.036, 0.018), Vector3(0.0, -0.008, 0.017), 0.008, 1)
	return b


## 꼬리 깃발 대 — 원점 = 피벗(몸 꼭대기 뒤), 대는 +Y로(피벗이 뒤로 45° 기울인다). 끝에 노란 구슬
static func flag_pole() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_SHOE
	b.add_lathe(PackedVector2Array([Vector2(0.0095, 0.23), Vector2(0.012, 0.0)]), 6)
	b.color = LowPolyPalette.BOKO_PATTERN
	b.add_ball(Vector3(0.02, 0.02, 0.02), 7, 4, Vector3(0.0, 0.238, 0.0))
	return b


## 깃발 천(청록 삼각 — 살짝 부푼 앞뒤, 뒤 방향 단서 D3) — 원점 = 대 꼭대기 쪽 펄럭임 축
static func flag_cloth() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_POUCH
	var cloth := PackedVector2Array([Vector2(0.0, 0.002), Vector2(-0.075, -0.026), Vector2(-0.158, -0.047), Vector2(-0.165, -0.054),
			Vector2(-0.158, -0.061), Vector2(-0.075, -0.082), Vector2(0.0, -0.106)])
	b.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), Vector3.ZERO)
	b.add_pillow(cloth, 0.009, 0.009, PackedFloat32Array([0.6]), func(q: Vector2) -> float: return 0.012 * sin(q.x * 34.0), null, Vector2(-0.055, -0.053))
	b.transform = Transform3D.IDENTITY
	return b


# ---------------------------------------------------------------- 팔 · 다리

## 팔 1개(짧은 팔 + 엄지가 앞으로 난 벙어리장갑 손) — 원점 = 어깨, 아래(−Y)로 매달림. 정점 색 흰색(팔 재질 = 몸색보다 9 % 진하게)
static func arm() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color.WHITE
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.040), Vector2(0.038, 0.022), Vector2(0.049, -0.025), Vector2(0.044, -0.085), Vector2(0.036, -0.13)]), 9)
	b.add_ball(Vector3(0.068, 0.068, 0.064), 10, 6, Vector3(0.0, -0.172, -0.004))
	b.add_ball(Vector3(0.024, 0.034, 0.025), 6, 4, Vector3(0.0, -0.150, -0.064))
	b.grade_height(0, -0.14, -0.10, Color.WHITE, Color(0.95, 0.94, 0.97))
	return b


## 다리 1개(짧은 원기둥, 흰 정점 색) — 원점 = 엉덩이
static func leg() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = SHADE
	b.add_lathe(PackedVector2Array([Vector2(0.044, 0.085), Vector2(0.056, 0.03), Vector2(0.05, -0.11)]), 8)      # 위 끝은 몸속(걸을 때 뜨지 않게)
	return b


## 둥근 신발(남색 — 동그란 앞코가 앞으로, 크림 밑창) — 원점 = 엉덩이
static func shoe() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var c := Vector3(0.0, -HIP_Y, -0.022)
	b.color = LowPolyPalette.BOKO_SHOE
	var upper: Array[Vector4] = [Vector4(0.092, 0.0, 0.0, 2.0), Vector4(0.084, 0.04, 0.048, 2.0), Vector4(0.058, 0.068, 0.084, 2.1),
			Vector4(0.022, 0.076, 0.098, 2.2)]
	b.add_loft(upper, 12, c, PackedColorArray([Color("#46548C"), Color("#414E86"), LowPolyPalette.BOKO_SHOE, LowPolyPalette.BOKO_SHOE.darkened(0.15)]))
	b.color = LowPolyPalette.BOKO_FACE.darkened(0.08)
	var sole: Array[Vector4] = [Vector4(0.023, 0.074, 0.096, 2.2), Vector4(0.016, 0.083, 0.105, 2.2), Vector4(0.0, 0.08, 0.102, 2.2)]
	b.add_loft(sole, 12, c)
	return b


## 블롭 그림자(반투명 원판 Ø0.55 — 그림자 재질 따로)
static func blob_shadow(radius: float = 0.275) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	b.add_disc(radius, 20, Vector3.ZERO, true)
	return b


# ---------------------------------------------------------------- 효과(평소 숨김 — 상태 연출에서만 보인다)

## 부딪힘 별 3개(머리 위 고리) — 통통한 별
static func fx_stars() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_PATTERN
	for i: int in range(3):
		var a: float = TAU * float(i) / 3.0
		b.transform = Transform3D(Basis(Vector3.UP, 0.5 * float(i)), Vector3(cos(a) * 0.22, 0.0, sin(a) * 0.22))
		b.add_pillow(SmoothMeshBuilder.star_outline(0.078, 5, 0.6), 0.024, 0.024, PackedFloat32Array())
	return b


## 반짝임(노란 네 갈래 별 둘)
static func fx_sparkle() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_PATTERN
	var glint := func(r: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		for k: int in range(8):
			var a: float = TAU * float(k) / 8.0
			out.append(Vector2(sin(a), cos(a)) * (r if k % 2 == 0 else r * 0.34))
		return out
	b.add_pillow(glint.call(0.066) as PackedVector2Array, 0.016, 0.016, PackedFloat32Array())
	b.transform = Transform3D(Basis.IDENTITY, Vector3(0.082, 0.055, 0.0))
	b.add_pillow(glint.call(0.042) as PackedVector2Array, 0.012, 0.012, PackedFloat32Array())
	return b


## "?" 구름(할 것 없음 — 웃긴 톤): 뭉게구름 + 노란 물음표
static func fx_question() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_ball(Vector3(0.15, 0.13, 0.08), 8, 4, Vector3(-0.01, 0.0, 0.0))
	b.add_ball(Vector3(0.10, 0.085, 0.07), 6, 3, Vector3(0.13, -0.035, 0.0))
	b.add_ball(Vector3(0.09, 0.075, 0.065), 6, 3, Vector3(-0.14, -0.04, 0.0))
	b.color = Color("#F2A91E")
	var hook := SmoothMeshBuilder.arc(Vector3(0.0, 0.034, -0.088), Vector2(-0.040, 0.038), PI * 0.98, -PI * 0.30, 5)
	hook.append(Vector3(0.0, -0.028, -0.090))
	b.add_tube(hook, PackedFloat32Array([0.0125]), 4, false, false)
	b.add_box(Vector3(0.026, 0.026, 0.024), Vector3(0.0, -0.068, -0.086))
	return b


## 구름 퐁(떨어짐 연출 — 보코를 받쳐 튕겨 주는 뭉게구름)
static func fx_puff() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.WHITE_SOFT
	for i: int in range(3):
		var a: float = TAU * float(i) / 3.0 + 0.4
		b.add_ball(Vector3(0.20, 0.115, 0.20), 7, 4, Vector3(cos(a) * 0.15, 0.0, sin(a) * 0.15))
	return b


## 물방울 왕관(물 실패) — 위가 뾰족한 방울 다섯
static func fx_droplets() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#7CCBFF")
	for i: int in range(5):
		var a: float = TAU * float(i) / 5.0
		b.add_lathe(PackedVector2Array([Vector2(0.0, 0.062), Vector2(0.016, 0.026), Vector2(0.031, -0.008), Vector2(0.0, -0.040)]), 5,
				Vector3(cos(a) * 0.15, 0.0, sin(a) * 0.15), Vector2.ONE, 120.0)
	return b


## 연기 푸시식(연료 부족)
static func fx_smoke() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#D5DCE6")
	for i: int in range(3):
		b.add_ball(Vector3(0.08, 0.07, 0.08) * (1.0 + 0.3 * float(i)), 6, 4, Vector3(0.0, 0.12 * float(i), 0.06 * float(i)))
	return b
