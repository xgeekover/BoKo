class_name LowPolyCosmetics
extends RefCounted
## 꾸미기·NPC 액세서리 메시 생성기(GAME_DESIGN §3.5·§7.6, DATA_MODEL §11.2). 원점 = 붙을 리그 소켓.
## 좌표: 앞 = −Z(Godot 정면, D-025), 위 = +Y. 모자 바닥은 y = −0.075(head 소켓은 몸 꼭대기보다 약간 위 — GAME_DESIGN §3.5 (0, +0.33, 0) — 둥근 몸 위에 얹힌다).
## 규칙(§7.6): 모든 모자는 **앞으로 튀어나온 요소**(챙·바이저·줄기·별)를 하나 이상(방향 단서 D2), 높이 ≤ 0.35 m.
## 색은 고정 디자인 색. CosmeticDefinition.visual.color가 있으면 리그가 재질 알베도로 곱해 물들인다.

const HAT_BASE_Y: float = -0.075


## 탐험 모자(기본 hat): 원기둥 + 앞 반원 챙(노란 화살촉 — 위에서 봐도 앞이 보인다)
static func hat_explorer() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_HAT
	b.add_cylinder(0.2, 0.19, 0.1, 8, Vector3(0.0, HAT_BASE_Y, 0.0), true, true, PI / 8.0)
	b.color = LowPolyPalette.BOKO_BRIM
	brim(b, 0.34, 0.14, 0.03, -0.17, HAT_BASE_Y, 4)
	b.color = LowPolyPalette.BOKO_BRIM.darkened(0.1)
	b.add_cylinder(0.205, 0.205, 0.025, 8, Vector3(0.0, HAT_BASE_Y + 0.005, 0.0), false, false, PI / 8.0)
	return b


## 밀짚 챙모자: 넓은 원판 챙(앞쪽이 살짝 들림) + 낮은 원기둥 + 앞 꽃
static func hat_straw() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var straw := Color("#F2D37A")
	b.color = straw
	var tilt := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-8.0)), Vector3(0.0, HAT_BASE_Y + 0.01, 0.0))
	b.transform = tilt
	b.add_cylinder(0.33, 0.33, 0.02, 10, Vector3.ZERO, true, true)
	b.transform = Transform3D.IDENTITY
	b.add_cylinder(0.17, 0.15, 0.1, 8, Vector3(0.0, HAT_BASE_Y, 0.0))
	b.color = Color("#FF7A59")
	b.add_cylinder(0.172, 0.172, 0.03, 8, Vector3(0.0, HAT_BASE_Y + 0.02, 0.0), false, false)
	b.color = Color("#FFF4E0")
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), Vector3(0.0, HAT_BASE_Y + 0.05, -0.18))
	b.add_disc(0.045, 5, Vector3.ZERO, true)
	b.add_disc(0.045, 5, Vector3(0.0, 0.004, 0.0), false)
	b.transform = Transform3D.IDENTITY
	return b


## 선장 모자: 원기둥 + 앞챙 + 앞 별 배지
static func hat_captain() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#2F3A66")
	b.add_cylinder(0.19, 0.22, 0.13, 8, Vector3(0.0, HAT_BASE_Y, 0.0), true, true, PI / 8.0)
	b.color = Color("#1E2A3B")
	brim(b, 0.3, 0.12, 0.025, -0.17, HAT_BASE_Y, 4)
	b.color = Color("#F4F7FB")
	b.add_cylinder(0.225, 0.225, 0.025, 8, Vector3(0.0, HAT_BASE_Y + 0.105, 0.0), false, false, PI / 8.0)
	b.color = LowPolyPalette.BOKO_HAT
	star(b, 0.05, 0.02, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0)), Vector3(0.0, HAT_BASE_Y + 0.07, -0.205)))
	return b


## 잎사귀 모자: 납작한 타원 잎 2장 + 앞쪽 줄기
static func hat_leaf() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#5FBF4A")
	for side: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(12.0 * side)).scaled(Vector3(1.0, 1.0, 1.6)),
				Vector3(0.09 * side, HAT_BASE_Y + 0.04, 0.02))
		b.add_disc(0.13, 7, Vector3.ZERO, true)
		b.add_disc(0.13, 7, Vector3(0.0, -0.01, 0.0), false)
	b.transform = Transform3D.IDENTITY
	b.color = Color("#3E8F34")
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-70.0)), Vector3(0.0, HAT_BASE_Y + 0.05, -0.12))
	b.add_cylinder(0.018, 0.012, 0.16, 4, Vector3.ZERO, false, true)
	b.transform = Transform3D.IDENTITY
	return b


## 노란 목도리(outfit — 몸 아래쪽 띠, 소켓 = body): 몸 단면(모서리 깎은 상자)을 감싸는 8각 띠 + 옆으로 늘어진 꼬리 2개.
## 얼굴판(아래 끝 y 0.15)을 가리지 않게 몸 바닥 쪽에(GAME_DESIGN §3.5 outfit 규칙)
static func outfit_scarf() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#FFC83D")
	octagon_band(b, Vector2(0.296, 0.276), 0.11, 0.06, 0.04, 0.0)   # 둥근 몸(초타원) 그 높이 단면에 맞춤
	b.color = Color("#F2A91E")
	b.add_box(Vector3(0.03, 0.16, 0.07), Vector3(0.335, -0.08, -0.1))
	b.add_box(Vector3(0.03, 0.12, 0.07), Vector3(0.335, -0.06, -0.18))
	return b


## 둥근 안경(소켓 = face — DATA_MODEL §11.2 DM-GD-09): 고리 2개 + 다리
static func outfit_glasses() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#1E2A3B")
	var up := Basis(Vector3.RIGHT, deg_to_rad(90.0))
	for x: float in [-0.09, 0.09]:
		b.transform = Transform3D(up, Vector3(x, 0.0, -0.015))
		b.add_torus(0.06, 0.011, 8, 3, Vector3.ZERO)
	b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(90.0)), Vector3(-0.03, 0.0, -0.015))
	b.add_cylinder(0.008, 0.008, 0.06, 4, Vector3.ZERO, false, false)
	b.transform = Transform3D.IDENTITY
	return b


## 길잡이 깃발(hand_r): 대 + 삼각 깃발 + 꼭대기 공
static func acc_flag() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	# 손 앞(−Z)으로 조금 내밀어 쥔다 — 팔을 따라 몸 옆에 숨지 않게
	var hold := Vector3(0.02, 0.0, -0.075)
	b.color = Color("#B5835A")
	b.add_cylinder(0.014, 0.014, 0.6, 5, hold + Vector3(0.0, -0.1, 0.0))
	b.color = LowPolyPalette.BOKO_POUCH
	b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(-90.0)), hold + Vector3(0.09, 0.4, 0.0))
	b.add_prism(0.14, 0.17, 0.012, Vector3.ZERO)
	b.transform = Transform3D.IDENTITY
	b.color = LowPolyPalette.BOKO_HAT
	b.add_sphere(Vector3(0.025, 0.025, 0.025), 5, 3, hold + Vector3(0.0, 0.53, 0.0))
	return b


## 바람 망토(back): 주머니(뒤 방향 단서 D3)를 가리지 않게 주머니 양옆으로 늘어진 얇은 판 2장(GAME_DESIGN §3.2 D3 규칙)
static func acc_cape() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	for side: float in [-1.0, 1.0]:
		var x0: float = 0.17 * side
		var x1: float = 0.31 * side
		var x2: float = 0.36 * side
		var t := Vector3(0.0, 0.0, 0.012)
		var p0 := Vector3(x0, 0.2, 0.02)
		var p1 := Vector3(x1, 0.2, 0.02)
		var p2 := Vector3(x2, -0.3, 0.1)
		var p3 := Vector3(x0 + 0.02 * side, -0.3, 0.16)
		b.color = Color("#7448E0")
		b.add_quad_facing([p0, p1, p2, p3], Vector3(0.0, 0.2, -1.0))
		b.add_quad_facing([p0 + t, p1 + t, p2 + t, p3 + t], Vector3(0.0, -0.2, 1.0))
		b.color = Color("#5736A8")
		b.add_quad_facing([p3, p2, p2 + t, p3 + t], Vector3.DOWN)
	return b


## (NPC) 둘둘 만 지도(등 — 루미): 가로 원기둥 + 끈
static func acc_map_roll() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#FFF1DA")
	b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(90.0)), Vector3(-0.2, 0.05, 0.06))
	b.add_cylinder(0.06, 0.06, 0.4, 7, Vector3.ZERO)
	b.color = Color("#B5835A")
	b.add_cylinder(0.063, 0.063, 0.03, 7, Vector3(0.0, 0.08, 0.0), false, false)
	b.add_cylinder(0.063, 0.063, 0.03, 7, Vector3(0.0, 0.29, 0.0), false, false)
	b.transform = Transform3D.IDENTITY
	return b


## (NPC) 노란 안전모(머리 — 바우): 반구 + 챙 고리 + 앞 바이저
static func acc_hardhat() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#FFC83D")
	b.add_dome(Vector3(0.24, 0.17, 0.24), 8, 3, Vector3(0.0, HAT_BASE_Y, 0.0), true)
	b.color = Color("#F2A91E")
	b.add_cylinder(0.27, 0.27, 0.025, 8, Vector3(0.0, HAT_BASE_Y, 0.0), true, true)
	brim(b, 0.3, 0.09, 0.025, -0.24, HAT_BASE_Y, 4)
	b.add_box(Vector3(0.04, 0.03, 0.36), Vector3(0.0, HAT_BASE_Y + 0.16, 0.0))
	return b


## (NPC) 빵 모양 모자(머리 — 솔 할머니): 눌린 덩어리 + 칼집 3줄
static func acc_bread_hat() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#E0A45A")
	b.add_sphere(Vector3(0.22, 0.11, 0.17), 8, 4, Vector3(0.0, HAT_BASE_Y + 0.07, 0.0))
	b.color = Color("#FFF1DA")
	for x: float in [-0.08, 0.0, 0.08]:
		b.add_box(Vector3(0.02, 0.012, 0.2), Vector3(x, HAT_BASE_Y + 0.178, 0.0))
	b.color = Color("#C9873F")
	brim(b, 0.18, 0.06, 0.02, -0.15, HAT_BASE_Y + 0.02, 3)
	return b


## (NPC) 목도리(몸 띠 — DATA_MODEL §8.1 예시 키)
static func acc_scarf() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color("#FF6FA8")
	b.add_torus(0.27, 0.04, 10, 4, Vector3.ZERO)
	b.add_box(Vector3(0.07, 0.16, 0.03), Vector3(0.1, -0.09, -0.27))
	return b


# ---------------------------------------------------------------- 부품 도우미(리그 부품 생성기도 쓴다)

## 앞으로 튀어나온 반원 챙: 폭 width, 앞으로 depth, 두께 thick, 챙 뿌리 z = z_back(보통 모자 앞면), 바닥 y0
static func brim(b: LowPolyMeshBuilder, width: float, depth: float, thick: float, z_back: float, y0: float, segments: int) -> void:
	var arc := PackedVector3Array()
	var n: int = maxi(segments, 2)
	for i: int in range(n + 1):
		var a: float = PI * float(i) / float(n)
		arc.append(Vector3(cos(a) * width * 0.5, y0, z_back - sin(a) * depth))
	var up := Vector3(0.0, thick, 0.0)
	var top := PackedVector3Array()
	for q: Vector3 in arc:
		top.append(q + up)
	b.add_fan_facing(top, Vector3.UP)
	b.add_fan_facing(arc, Vector3.DOWN)
	for i: int in range(n):
		var out: Vector3 = (arc[i] + arc[i + 1]) * 0.5 - Vector3(0.0, y0, z_back)
		b.add_quad_facing([arc[i], arc[i + 1], top[i + 1], top[i]], out)
	b.add_quad_facing([arc[n], arc[0], top[0], top[n]], Vector3.BACK)


## 모서리 깎은 직사각형(반폭 half.x·반깊이 half.y, 깎기 chamfer)을 감싸는 띠: 높이 height, 두께 thick, 중심 높이 y.
## 바깥 벽·윗면·아랫면(안쪽 벽은 몸에 가려 생략) = 삼각형 48
static func octagon_band(b: LowPolyMeshBuilder, half: Vector2, chamfer: float, height: float, thick: float, y: float) -> void:
	var inner := _octagon(half, chamfer)
	var outer := _octagon(half + Vector2(thick, thick), chamfer + thick * 0.4)
	var lo: float = y - height * 0.5
	var hi: float = y + height * 0.5
	for i: int in range(8):
		var j: int = (i + 1) % 8
		var out := Vector3((outer[i].x + outer[j].x) * 0.5, 0.0, (outer[i].y + outer[j].y) * 0.5)
		var oi_lo := Vector3(outer[i].x, lo, outer[i].y)
		var oj_lo := Vector3(outer[j].x, lo, outer[j].y)
		var oi_hi := Vector3(outer[i].x, hi, outer[i].y)
		var oj_hi := Vector3(outer[j].x, hi, outer[j].y)
		var ii_lo := Vector3(inner[i].x, lo, inner[i].y)
		var ij_lo := Vector3(inner[j].x, lo, inner[j].y)
		var ii_hi := Vector3(inner[i].x, hi, inner[i].y)
		var ij_hi := Vector3(inner[j].x, hi, inner[j].y)
		b.add_quad_facing([oi_lo, oj_lo, oj_hi, oi_hi], out)
		b.add_quad_facing([ii_hi, ij_hi, oj_hi, oi_hi], Vector3.UP)
		b.add_quad_facing([ii_lo, oi_lo, oj_lo, ij_lo], Vector3.DOWN)


static func _octagon(half: Vector2, c: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(half.x, -half.y + c), Vector2(half.x, half.y - c), Vector2(half.x - c, half.y),
			Vector2(-half.x + c, half.y), Vector2(-half.x, half.y - c), Vector2(-half.x, -half.y + c),
			Vector2(-half.x + c, -half.y), Vector2(half.x - c, -half.y)])


## 다섯 꼭지 별(납작한 판, 두께 depth) — 배지·반짝임. xf로 놓는다(기본 평면 x-z, 법선 +Y)
static func star(b: LowPolyMeshBuilder, radius: float, depth: float, xf: Transform3D) -> void:
	var saved: Transform3D = b.transform
	b.transform = xf
	var pts := PackedVector3Array()
	for i: int in range(10):
		var a: float = TAU * float(i) / 10.0 - PI * 0.5
		var r: float = radius if i % 2 == 0 else radius * 0.45
		pts.append(Vector3(cos(a) * r, 0.0, sin(a) * r))
	var c_top := Vector3(0.0, depth * 0.5, 0.0)
	var c_bot := Vector3(0.0, -depth * 0.5, 0.0)
	for i: int in range(10):
		var j: int = (i + 1) % 10
		b.add_triangle_facing(c_top, pts[i], pts[j], Vector3.UP + (pts[i] + pts[j]) * 0.5)
		b.add_triangle_facing(c_bot, pts[j], pts[i], Vector3.DOWN + (pts[i] + pts[j]) * 0.5)
	b.transform = saved
