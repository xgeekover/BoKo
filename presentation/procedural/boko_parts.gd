class_name BokoParts
extends RefCounted
## 보코 부품 메시 생성기(모델 합계 ≤ 600 삼각형 — GAME_DESIGN §3.1·§9.5 목표, 성능 상한은 PERFORMANCE_PLAN §5.2 3,000)(GAME_DESIGN §3.1 표 — 독자 디자인: 둥근 모서리 한 덩어리 몸 + 크림 얼굴판 + 노란 챙 모자 + 청록 블록 주머니·꼬리 깃발).
## ProceduralBokoRig가 부품마다 MeshInstance3D로 붙여 트윈으로 움직인다. 좌표 = 각 부품 피벗 기준, 앞 = −Z.
## 몸·팔·다리는 정점 색 흰색(재질 알베도 = body_color — 꾸미기로 바꿈), 나머지는 정점 색(LowPolyPalette.BOKO_*).

# 치수(m) — GAME_DESIGN §3.1 (키 약 0.9 m)
const BODY_SIZE: Vector3 = Vector3(0.62, 0.57, 0.58)
const BODY_ROUNDNESS: float = 3.2         # 초타원 지수(2 = 달걀, 4 = 둥근 상자) — 상자 머리 로봇처럼 보이지 않게(§1.3)
const BODY_BOTTOM_Y: float = 0.14          # 발바닥(y = 0) 위 몸 바닥 — Body 피벗
const HIP_Y: float = 0.165                 # 다리 피벗(몸 안쪽)
const LEG_X: float = 0.13
const SHOULDER: Vector3 = Vector3(0.33, 0.29, 0.0)    # Body 기준(± x)
const FACE_CENTER_Y: float = 0.31          # 얼굴판 가운데 높이(Body 기준)
const PLATE_THICK: float = 0.02
const HEAD_SOCKET: Vector3 = Vector3(0.0, 0.615, 0.0)  # Body 기준 = 몸 중심 + (0, 0.33, 0) (GAME_DESIGN §3.5)
const BACK_SOCKET: Vector3 = Vector3(0.0, 0.335, 0.3)  # 몸 중심 + (0, 0.05, 0.30)
const FACE_SOCKET_Y: float = 0.335       # face 소켓 = 눈 높이 얼굴판 앞
const OUTFIT_ANCHOR: Vector3 = Vector3(0.0, 0.12, 0.0)  # 몸 하단 띠(얼굴판 아래 끝 0.15 밑 — 얼굴을 가리지 않게)
const POUCH_CENTER: Vector3 = Vector3(0.0, 0.26, 0.345)
const LID_HINGE: Vector3 = Vector3(0.0, 0.39, 0.415)
const FLAG_PIVOT: Vector3 = Vector3(0.0, 0.53, 0.2)
const FLAG_TILT_DEG: float = 45.0
const HAND_TIP: Vector3 = Vector3(0.0, -0.2, -0.01)   # 팔 피벗 기준 손끝(hand_r 소켓)


static func body() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	b.add_rounded_box(BODY_SIZE, Vector3(0.0, BODY_SIZE.y * 0.5, 0.0), BODY_ROUNDNESS, 12, 6)
	return b


## 얼굴판(크림, 둥근 사각판 — 몸의 둥근 앞면을 따라 휜다) + 볼 2개 — 앞면 식별 1순위(D1)
static func face() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_FACE
	conformed_plate(b, Vector2(0.44, 0.32), 0.12, FACE_CENTER_Y)
	b.color = LowPolyPalette.BOKO_CHEEK
	for x: float in [-0.15, 0.15]:
		b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(x, 0.245, plate_front_z(x, 0.245) - 0.003))
		b.add_disc(0.032, 6, Vector3.ZERO, true)
	b.transform = Transform3D.IDENTITY
	return b


## 몸 앞면(−Z) 해석 곡면의 z(Body 기준 x, y) — 초타원체 |x/a|^n + |y/b|^n + |z/c|^n = 1
static func body_front_z(x: float, y: float) -> float:
	var h: Vector3 = BODY_SIZE * 0.5
	var t: float = 1.0 - pow(absf(x) / h.x, BODY_ROUNDNESS) - pow(absf(y - h.y) / h.y, BODY_ROUNDNESS)
	return -h.z * pow(maxf(t, 0.0), 1.0 / BODY_ROUNDNESS)


## 얼굴판 앞면 z — 눈·입·볼·face 소켓이 여기에 붙는다
static func plate_front_z(x: float, y: float) -> float:
	return body_front_z(x, y) - PLATE_THICK


## 몸 곡면을 따라 휜 둥근 사각판: 바깥 12점 + 안쪽 고리 + 가운데(앞면 36 + 뒷면 12 + 옆 24 삼각형)
static func conformed_plate(b: LowPolyMeshBuilder, size: Vector2, corner: float, center_y: float) -> void:
	var outline: PackedVector2Array = _rounded_rect(size, corner)
	var inner := PackedVector2Array()
	for q: Vector2 in outline:
		inner.append(q * 0.55)
	var front_out := PackedVector3Array()
	var back_out := PackedVector3Array()
	var front_in := PackedVector3Array()
	for i: int in range(outline.size()):
		var o: Vector2 = outline[i] + Vector2(0.0, center_y)
		var n: Vector2 = inner[i] + Vector2(0.0, center_y)
		front_out.append(Vector3(o.x, o.y, plate_front_z(o.x, o.y)))
		back_out.append(Vector3(o.x, o.y, body_front_z(o.x, o.y) + 0.015))
		front_in.append(Vector3(n.x, n.y, plate_front_z(n.x, n.y)))
	var c := Vector3(0.0, center_y, plate_front_z(0.0, center_y))
	var cnt: int = outline.size()
	for i: int in range(cnt):
		var j: int = (i + 1) % cnt
		b.add_triangle_facing(c, front_in[i], front_in[j], Vector3.FORWARD)
		b.add_quad_facing([front_in[i], front_out[i], front_out[j], front_in[j]], Vector3.FORWARD)
		var mid: Vector2 = (outline[i] + outline[j]) * 0.5
		b.add_quad_facing([front_out[i], front_out[j], back_out[j], back_out[i]], Vector3(mid.x, mid.y, 0.0))
	b.add_fan_facing(back_out, Vector3.BACK)


static func _rounded_rect(size: Vector2, corner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var hx: float = size.x * 0.5 - corner
	var hy: float = size.y * 0.5 - corner
	var centers: Array[Vector2] = [Vector2(hx, hy), Vector2(-hx, hy), Vector2(-hx, -hy), Vector2(hx, -hy)]
	for k: int in range(4):
		for s: int in range(3):
			var a: float = PI * 0.5 * float(k) + PI * 0.5 * float(s) / 2.0
			pts.append(centers[k] + Vector2(cos(a), sin(a)) * corner)
	return pts


## 눈 1개(남색 세로 타원 + 흰 하이라이트) — 원점 = 눈 중심(깜빡임은 y 스케일)
static func eye() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_EYE
	b.add_sphere(Vector3(0.036, 0.052, 0.018), 6, 4, Vector3.ZERO)
	b.color = LowPolyPalette.WHITE_SOFT
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(0.012, 0.02, -0.016))
	b.add_disc(0.012, 5, Vector3.ZERO, true)
	b.transform = Transform3D.IDENTITY
	return b


## 입 모양 4종(GAME_DESIGN §3.1 "표정 4종: 기본·웃음·놀람·갸웃") — 원점 = 입 중심(얼굴판 앞)
static func mouth(expression: StringName) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_EYE
	match expression:
		&"big":
			var pts := PackedVector3Array()
			for i: int in range(7):
				var a: float = PI * float(i) / 6.0
				pts.append(Vector3(cos(a) * 0.05, -sin(a) * 0.045 + 0.012, 0.0))
			b.add_fan_facing(pts, Vector3.FORWARD)
			b.color = LowPolyPalette.BOKO_CHEEK
			b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)), Vector3(0.0, -0.016, -0.002))
			b.add_disc(0.018, 5, Vector3.ZERO, true)
			b.transform = Transform3D.IDENTITY
		&"surprised":
			b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)).scaled(Vector3(1.0, 1.0, 1.25)), Vector3.ZERO)
			b.add_disc(0.022, 7, Vector3.ZERO, true)
			b.transform = Transform3D.IDENTITY
		&"puzzled":
			b.add_strip(PackedVector2Array([Vector2(-0.035, -0.006), Vector2(-0.01, 0.004), Vector2(0.015, -0.004),
					Vector2(0.038, 0.008)]), 0.012, 0.006)
		_:
			b.add_strip(PackedVector2Array([Vector2(-0.042, 0.012), Vector2(-0.022, -0.006), Vector2(0.0, -0.012),
					Vector2(0.022, -0.006), Vector2(0.042, 0.012)]), 0.013, 0.006)
	return b


## 블록 주머니(청록 둥근 상자 + 노란 블록 무늬) — Body 기준 POUCH_CENTER
static func pouch() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_POUCH
	b.add_box(Vector3(0.3, 0.26, 0.14), POUCH_CENTER, 0.035)
	b.color = LowPolyPalette.BOKO_PATTERN
	b.add_box(Vector3(0.07, 0.07, 0.02), POUCH_CENTER + Vector3(-0.045, -0.02, 0.075))
	b.add_box(Vector3(0.07, 0.07, 0.02), POUCH_CENTER + Vector3(0.045, -0.02, 0.075))
	return b


## 주머니 덮개 — 원점 = 경첩(주머니 뒤 위 모서리), 덮개는 몸 쪽(−Z)으로 뻗는다. 회전 x +70° = 열림
static func pouch_lid() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_POUCH.darkened(0.12)
	b.add_box(Vector3(0.31, 0.04, 0.15), Vector3(0.0, 0.0, -0.075))
	return b


## 꼬리 깃발 대 — 원점 = 피벗(몸 꼭대기 뒤), 대는 +Y로(피벗이 뒤로 45° 기울인다)
static func flag_pole() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_SHOE
	b.add_cylinder(0.012, 0.01, 0.24, 5, Vector3.ZERO, false, true)
	return b


## 깃발 천(청록 삼각, 뒤 방향 단서 D3) — 원점 = 대 꼭대기 쪽 펄럭임 축
static func flag_cloth() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_POUCH
	b.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)) * Basis(Vector3.FORWARD, deg_to_rad(-90.0)),
			Vector3(0.0, -0.05, 0.08))
	b.add_prism(0.1, 0.16, 0.01, Vector3.ZERO)
	b.transform = Transform3D.IDENTITY
	return b


## 팔 1개(짧은 팔 + 벙어리장갑 손) — 원점 = 어깨, 아래(−Y)로 매달림. 정점 색 흰색(팔 재질 = 몸색보다 9 % 진하게)
static func arm() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	b.add_sphere(Vector3(0.05, 0.1, 0.05), 6, 4, Vector3(0.0, -0.08, 0.0))
	b.add_sphere(Vector3(0.068, 0.066, 0.064), 6, 3, Vector3(0.0, -0.18, -0.008))
	return b


## 다리 1개(짧은 원기둥, 흰 정점 색) — 원점 = 엉덩이
static func leg() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	b.add_cylinder(0.046, 0.046, 0.14, 6, Vector3(0.0, -0.13, 0.0), false, false)
	return b


## 둥근 신발(남색, 앞으로 조금 길게) — 원점 = 엉덩이
static func shoe() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_SHOE
	b.add_sphere(Vector3(0.07, 0.045, 0.085), 6, 3, Vector3(0.0, -HIP_Y + 0.045, -0.018))
	return b


## 블롭 그림자(반투명 원판 Ø0.55 — 그림자 재질 따로)
static func blob_shadow(radius: float = 0.275) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	b.add_disc(radius, 8, Vector3.ZERO, true)
	return b


# ---------------------------------------------------------------- 효과(평소 숨김 — 상태 연출에서만 보인다)

## 부딪힘 별 3개(머리 위 고리)
static func fx_stars() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_PATTERN
	for i: int in range(3):
		var a: float = TAU * float(i) / 3.0
		LowPolyCosmetics.star(b, 0.075, 0.025, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-90.0)),
				Vector3(cos(a) * 0.22, 0.0, sin(a) * 0.22)))
	return b


## 반짝임(노란 마름모)
static func fx_sparkle() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_PATTERN
	b.add_sphere(Vector3(0.035, 0.06, 0.035), 4, 2, Vector3.ZERO)
	b.add_sphere(Vector3(0.025, 0.04, 0.025), 4, 2, Vector3(0.08, 0.05, 0.0))
	return b


## "?" 구름(할 것 없음 — 웃긴 톤): 흰 구름 + 노란 물음표
static func fx_question() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_sphere(Vector3(0.17, 0.13, 0.08), 6, 3, Vector3.ZERO)
	b.add_sphere(Vector3(0.11, 0.1, 0.07), 6, 3, Vector3(0.15, -0.03, 0.0))
	b.color = Color("#F2A91E")
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), Vector3(0.0, 0.04, -0.085))
	b.add_torus(0.045, 0.013, 6, 3, Vector3.ZERO, PI * 1.4)
	b.transform = Transform3D.IDENTITY
	b.add_box(Vector3(0.026, 0.045, 0.026), Vector3(0.018, -0.02, -0.09))
	b.add_box(Vector3(0.026, 0.026, 0.026), Vector3(0.018, -0.075, -0.09))
	return b


## 구름 퐁(떨어짐 연출 — 보코를 받쳐 튕겨 주는 작은 구름)
static func fx_puff() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.WHITE_SOFT
	for i: int in range(4):
		var a: float = TAU * float(i) / 4.0 + 0.4
		b.add_sphere(Vector3(0.16, 0.1, 0.16), 6, 3, Vector3(cos(a) * 0.17, 0.0, sin(a) * 0.17))
	return b


## 물방울 왕관(물 실패)
static func fx_droplets() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#8FD3FF")
	for i: int in range(5):
		var a: float = TAU * float(i) / 5.0
		b.add_sphere(Vector3(0.03, 0.045, 0.03), 4, 3, Vector3(cos(a) * 0.15, 0.0, sin(a) * 0.15))
	return b


## 연기 푸시식(연료 부족)
static func fx_smoke() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#C9D1DB")
	for i: int in range(3):
		b.add_sphere(Vector3(0.08, 0.07, 0.08) * (1.0 + 0.3 * float(i)), 6, 3, Vector3(0.0, 0.12 * float(i), 0.06 * float(i)))
	return b
