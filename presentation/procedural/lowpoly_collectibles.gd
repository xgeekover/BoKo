class_name LowPolyCollectibles
extends RefCounted
## (P6-AR) 허브 수집품 생성기(GAME_DESIGN §9.9 `core.mesh.wind_bell` — 분류 prop · 예산 행 `hub_rock` 150 · 충돌 없음: 줍기 = 거리).
## 바람방울: Core 허브 배치기가 `hub.collectibles[].marker` 자리(DATA_MODEL §8.2.2)에 붙인다 — **원점 = 고리 가운데**, 몸은 −Y로 매달린다
## (마커 = 거는 높이 — 땅에 둘 때는 배치기가 HANG_DEPTH만큼 올린다). 주운 것은 그리지 않는다(배치기 몫).
## 색은 고정 디자인 색(수집품은 어느 월드 허브에서도 눈에 띄게 — 월드 팔레트를 따르지 않는다). 독자 디자인: 고리 + 종 몸 + 띠 + 추 + 리본 꼬리 2장
## (단순 도형 조합 — 기존 게임의 수집품 모양을 따르지 않는다).

const BELL_BODY: Color = Color("#8FE3F0")
const BELL_RIM: Color = Color("#F2C14E")
const BELL_RING: Color = Color("#D9A441")
const BELL_CLAPPER: Color = Color("#2F3A66")
const RIBBON: Color = Color("#FF7A59")
const RIBBON_TIP: Color = Color("#FFE27A")
## 고리 가운데(원점)에서 리본 끝까지 깊이(m) — 땅 마커에 둘 때 이만큼 + 여유를 올린다
const HANG_DEPTH: float = 0.52
## 종 몸 가운데(원점 기준) — 반짝 효과(core.fx.bell_glint)가 이 둘레에서 난다
const BELL_CENTER: Vector3 = Vector3(0.0, -0.19, 0.0)


static func wind_bell(_p: LowPolyPalette, _variant: int = 0) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	# 고리(세운 토러스 — 앞뒤에서 고리로 보인다)
	b.color = BELL_RING
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
	b.add_torus(0.045, 0.011, 6, 3, Vector3.ZERO)
	b.transform = Transform3D.IDENTITY
	b.add_cylinder(0.014, 0.014, 0.085, 4, Vector3(0.0, -0.125, 0.0), false, false)
	# 종 몸(반구 — 아래가 열린 듯 테 띠) + 테
	b.color = BELL_BODY
	b.add_dome(Vector3(0.12, 0.15, 0.12), 8, 2, Vector3(0.0, -0.265, 0.0), true)
	b.color = BELL_RIM
	b.add_cylinder(0.125, 0.125, 0.026, 8, Vector3(0.0, -0.272, 0.0), false, false)
	# 추(짧은 줄 + 작은 공)
	b.color = BELL_CLAPPER
	b.add_cylinder(0.008, 0.008, 0.06, 3, Vector3(0.0, -0.33, 0.0), false, false)
	b.add_sphere(Vector3(0.026, 0.026, 0.026), 4, 2, Vector3(0.0, -0.345, 0.0))
	# 리본 꼬리 2장(바람에 살짝 엇갈려 — 띠 판 + 끝 노란 조각)
	for k: int in range(2):
		var s: float = -1.0 if k == 0 else 1.0
		b.transform = Transform3D(Basis(Vector3.UP, s * 0.5) * Basis(Vector3.BACK, s * 0.12), Vector3(s * 0.012, -0.37, 0.0))
		b.color = RIBBON
		LowPolyCosmetics.slab(b, PackedVector2Array([Vector2(-0.022, 0.0), Vector2(-0.026, -0.1), Vector2(0.026, -0.1),
				Vector2(0.022, 0.0)]), 0.006)
		b.color = RIBBON_TIP
		LowPolyCosmetics.slab(b, PackedVector2Array([Vector2(-0.026, -0.1), Vector2(0.0, -0.15), Vector2(0.026, -0.1)]), 0.006)
	b.transform = Transform3D.IDENTITY
	return b
