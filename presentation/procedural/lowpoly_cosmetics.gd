class_name LowPolyCosmetics
extends RefCounted
## 꾸미기·NPC 액세서리 메시 생성기(GAME_DESIGN §3.5·§7.6, DATA_MODEL §11.2). 원점 = 붙을 리그 소켓.
## 좌표: 앞 = −Z(Godot 정면, D-025), 위 = +Y. 모자 바닥은 y = −0.075(head 소켓은 몸 꼭대기보다 약간 위 — GAME_DESIGN §3.5 (0, +0.33, 0) — 둥근 몸 위에 얹힌다).
## 규칙(§7.6): 모든 모자는 **앞으로 튀어나온 요소**(챙·바이저·줄기·별)를 하나 이상(방향 단서 D2), 높이 ≤ 0.35 m.
## (그림 다듬기 — D-193) 모두 **매끈하게 만든 작은 물건**(SmoothMeshBuilder): 모자는 머리를 감싸고(안쪽 끝이 몸속 — 틈 없음), 옷은 몸 단면
##   (BokoParts.body_section)을 따라 감기며, 안경 · 망토는 얼굴 · 등 곡면을 따른다. 하나 ≤ 600 · 모자 + 옷 + 장신구 합 ≤ 1,000 삼각형(PERFORMANCE_PLAN §5.2).
## 색은 고정 디자인 색. CosmeticDefinition.visual.color는 **흰 바탕 메시만** 물들인다(리그 — has_own_colors): 색을 스스로 지닌 모자 전체에 곱하면
##   강철 · 청록이 흙빛이 되었다(톱니 헬멧, D-193 검토).
## (P5-WB — GAME_DESIGN §9.8) NPC 액세서리 6(오토 톱니 · 도·레·미 안테나 · 반디 잎 날개 · 포리·소리 버섯 갓 · 노바 헬멧 · 셈 둥근 머리 화면 —
##   원점 = 붙을 NPC 리그 소켓, 크기는 그 NPC 몸 치수 NpcParts.dims에 맞춤) + 월드 모자 3(톱니 헬멧 · 버섯 모자 · 우주 헬멧 — §7.6 규칙 ① 앞 요소 ·
##   ③ 높이 ≤ HAT_MAX_HEIGHT). 우주 헬멧의 반투명 구(α GLASS_ALPHA)는 공유 정점 색 재질 밖의 **두 번째 표면**(GLASS_GENERATORS ·
##   glass_builder — ProceduralAssetLibrary가 붙인다, 재질 = make_glass_material). 부품 도우미 slab · rod · spot_on_dome · gear_xy는 숲·우주 생성기도 쓴다.

const OWN_COLOR_SPREAD: float = 0.45           # 밝기를 뺀 색이 이만큼 벌어지면 "여러 색"(구운 명암의 푸른 그늘은 그 아래)
const OWN_COLOR_SATURATION: float = 0.38       # 이만큼 짙은 꼭짓점이 다섯에 하나 넘으면 "색이 있는 메시"(잎사귀 — 곱하면 시커멓게 된다)
const HAT_BASE_Y: float = -0.075
const HAT_MAX_HEIGHT: float = 0.35             # 모자 높이 상한(GAME_DESIGN §3.5 · §7.6 규칙 ③ — 카메라 가림 방지)
const GLASS_ALPHA: float = 0.35                # 우주 헬멧 구(§7.6 "반투명 구(α 0.35)")
## 반투명 두 번째 표면이 있는 생성기(ProceduralAssetLibrary.build_mesh_sized가 glass_builder 표면을 붙인다)
const GLASS_GENERATORS: Array[StringName] = [&"hat_bubble"]
# NPC 액세서리·월드 모자 고정 디자인 색(공장 · 숲 · 별항구 월드 파일 1.1절 색과 맞춤 — 꾸미기는 월드 팔레트를 따르지 않는다)
const BRASS: Color = Color("#D9A441")
const STEEL: Color = Color("#8FA3B8")
const TEAL: Color = Color("#3DD6C6")
const LEAF: Color = Color("#7CD36B")
const CREAM: Color = Color("#FFF1DA")
const MOON: Color = Color("#D3DCEB")
const STAR_LIGHT: Color = Color("#FFF6C2")
const VISOR: Color = Color("#2E6F8E")
const SCREEN: Color = Color("#355C70")
const SCREEN_DOT: Color = Color("#7CF0C0")
const SEM_HEAD: Color = Color("#A8E6E0")           # 셈 둥근 머리(민트 — 노바 헬멧의 흰빛과 갈리게)
const GLASS_TINT: Color = Color("#BFEFFF")


## 메시가 스스로 색을 지녔나(정점 색 — 밝기는 빼고 견준다: 여러 색이거나 짙은 색). 그런 꾸미기에는 색을 곱하지 않는다
static func has_own_colors(mesh: Mesh) -> bool:
	if mesh == null or mesh.get_surface_count() == 0:
		return false
	var colors: Variant = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	if not colors is PackedColorArray:
		return false
	var lo := Vector3.ONE
	var hi := Vector3.ZERO
	var rich: int = 0
	for c: Color in (colors as PackedColorArray):
		var top: float = maxf(c.r, maxf(c.g, c.b))
		if top > 0.12:
			var tone := Vector3(c.r, c.g, c.b) / top
			lo = lo.min(tone)
			hi = hi.max(tone)
			rich += 1 if 1.0 - minf(tone.x, minf(tone.y, tone.z)) > OWN_COLOR_SATURATION else 0
	var gap: Vector3 = hi - lo
	return maxf(gap.x, maxf(gap.y, gap.z)) > OWN_COLOR_SPREAD or rich * 5 > (colors as PackedColorArray).size()


## 탐험 모자(기본 hat): 둥근 모자통 + 띠 + 앞 배지 + 앞으로 길게 나온 챙(노란 화살촉 — 위에서 봐도 앞이 보인다)
static func hat_explorer() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_HAT
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.070), Vector2(0.095, 0.062), Vector2(0.158, 0.034), Vector2(0.190, -0.018), Vector2(0.196, -0.066),
			Vector2(0.186, HAT_SKIRT_Y)]), 16)
	b.color = LowPolyPalette.BOKO_BRIM.lerp(Color("#9A4B1E"), 0.55)
	b.add_lathe(PackedVector2Array([Vector2(0.194, -0.022), Vector2(0.204, -0.032), Vector2(0.206, -0.066)]), 16)
	b.color = LowPolyPalette.BOKO_BRIM
	cap_brim(b, 0.188, 0.222, 0.352, -0.074, 0.018, 1.45, 0.012, 0.018, 18)
	b.color = LowPolyPalette.BOKO_BRIM
	b.add_ball(Vector3(0.026, 0.016, 0.026), 8, 3, Vector3(0.0, 0.070, 0.0), 0.5)
	b.color = LowPolyPalette.BOKO_FACE
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(8.0)), Vector3(0.0, -0.038, -0.205))
	b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.026, 0.026), 8, 3.5), 0.009, -1.0, PackedFloat32Array([0.8]))
	b.transform = Transform3D.IDENTITY
	return b


## 밀짚 챙모자: 넓게 물결치는 챙(앞이 더 길고 살짝 들림) + 낮은 모자통 + 산호색 띠 + 앞 꽃
static func hat_straw() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#F2D37A")
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.052), Vector2(0.088, 0.047), Vector2(0.150, 0.026), Vector2(0.184, -0.018), Vector2(0.196, HAT_SKIRT_Y)]), 16)
	cap_brim(b, 0.186, 0.318, 0.375, -0.078, 0.014, 1.4, 0.035, 0.034, 22, 0.010)
	b.color = Color("#FF7A59")
	b.add_lathe(PackedVector2Array([Vector2(0.186, -0.026), Vector2(0.200, -0.036), Vector2(0.204, -0.074)]), 16)
	var at := Vector3(-0.075, -0.034, -0.190)                             # 띠 앞에 꽂은 꽃(꽃잎 다섯)
	b.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(21.0)) * Basis(Vector3.RIGHT, deg_to_rad(-14.0)), at)
	b.color = Color("#FFF4E0")
	var petals: int = b.vertex_count()
	b.add_pillow(SmoothMeshBuilder.flower_outline(0.062), 0.012, -1.0, PackedFloat32Array([0.55]))
	b.soften_normals(petals, Vector3.UP, 0.4)
	b.color = LowPolyPalette.BOKO_HAT
	b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.020, 0.020), 7), 0.014, -1.0, PackedFloat32Array(), func(_q: Vector2) -> float: return -0.008)
	b.transform = Transform3D.IDENTITY
	return b


## 선장 모자: 위가 넓게 부푼 크림 모자통 + 남색 띠 + 금줄 + 윤나는 남색 앞챙 + 앞 금별
static func hat_captain() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#FBF3E2")
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.088), Vector2(0.120, 0.084), Vector2(0.205, 0.066), Vector2(0.228, 0.040), Vector2(0.200, 0.004)]), 16)
	b.color = Color("#2F3A66")
	b.add_lathe(PackedVector2Array([Vector2(0.200, 0.008), Vector2(0.203, -0.050), Vector2(0.196, HAT_SKIRT_Y)]), 16)
	b.color = LowPolyPalette.BOKO_HAT
	b.add_lathe(PackedVector2Array([Vector2(0.202, -0.034), Vector2(0.210, -0.041), Vector2(0.203, -0.050)]), 16)
	b.color = Color("#25305A")
	cap_brim(b, 0.192, 0.192, 0.335, -0.076, 0.016, 0.85, 0.0, 0.020, 16)
	b.color = LowPolyPalette.BOKO_HAT
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-6.0)), Vector3(0.0, 0.006, -0.212))
	b.add_pillow(SmoothMeshBuilder.star_outline(0.052), 0.018, -1.0, PackedFloat32Array([0.6]))
	b.transform = Transform3D.IDENTITY
	return b


## 잎사귀 모자: 꼭대기에서 머리를 덮으며 겹겹이 늘어진 넓은 잎 다섯(앞 잎이 가장 길고 챙처럼 나온다 — 앞 요소) + 앞으로 말린 줄기
static func hat_leaf() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	for k: int in range(5):
		var a: float = TAU * float(k) / 5.0
		b.color = [Color("#6CCB55"), Color("#4FAE40"), Color("#5FBF4A"), Color("#56B544"), Color("#4FAE40")][k]
		b.transform = Transform3D(Basis(Vector3.UP, a), Vector3(0.0, [0.010, 0.0, 0.005, -0.002, 0.003][k], 0.0))
		_drape_leaf(b, 0.385 if k == 0 else 0.31, 0.150 if k == 0 else 0.158)
	b.transform = Transform3D.IDENTITY
	b.color = Color("#3E8F34")
	b.add_tube(PackedVector3Array([Vector3(0.0, 0.0, 0.01), Vector3(0.0, 0.062, 0.012), Vector3(0.0, 0.106, -0.022), Vector3(0.0, 0.096, -0.074),
			Vector3(0.0, 0.058, -0.080)]), PackedFloat32Array([0.022, 0.017, 0.014, 0.013, 0.014]), 6)
	return b


## 머리를 덮는 잎 한 장(−Z로 뻗고 끝으로 갈수록 내려온다 — 가운데가 접힌 앞면 + 뒷면)
static func _drape_leaf(b: SmoothMeshBuilder, length: float, half: float) -> void:
	var rows: Array[PackedVector3Array] = []
	var under: Array[PackedVector3Array] = []
	for k: int in range(6):
		var t: float = float(k) / 5.0
		var w: float = half * [0.40, 0.88, 1.0, 0.84, 0.46, 0.0][k]
		var r: float = length * t
		var row := PackedVector3Array()
		for u: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			var out: float = Vector2(u * w, r).length()                    # 머리 곡면(둥근 꼭대기)을 따라 내려온다
			row.append(Vector3(u * w, 0.004 - 1.55 * pow(minf(out, 0.24), 2.0) - maxf(0.0, out - 0.24) * 0.24 + 0.012 * absf(u) * (1.0 - absf(u)) * 4.0 * (1.0 - t), -r))
		rows.append(row)
		under.append(PackedVector3Array([row[0] - Vector3(0.0, 0.007, 0.0), row[2] - Vector3(0.0, 0.007, 0.0), row[4] - Vector3(0.0, 0.007, 0.0)]))
	b.add_grid(rows, false, Vector3.UP)
	var c: Color = b.color
	b.color = c.darkened(0.15)
	b.add_grid(under, false, Vector3.DOWN)
	b.color = c


## 몸을 감싸는 띠: rows = (Body 기준 높이, 몸에서 뜬 두께) 위 → 아래. 몸 단면(BokoParts.body_section)을 그대로 따라 틈이 없다. 소켓 = body
static func body_band(b: SmoothMeshBuilder, rows: Array[Vector2], radial: int) -> void:
	var levels: Array[Vector4] = []
	for q: Vector2 in rows:
		var h: Vector2 = BokoParts.body_section(q.x)
		levels.append(Vector4(q.x - BokoParts.OUTFIT_ANCHOR.y, h.x + q.y, h.y + q.y, BokoParts.BODY_ROUNDNESS))
	b.add_loft(levels, radial)


## 목둘레 길(D-193 검토): 몸이 곧 머리라 목이 없다 — 띠를 수평으로 두르면 허리띠로 보였다. 앞은 얼굴판 바로 밑(턱 아래), 얼굴 옆을 지나 어깨 위로 올라가
## 뒤는 주머니 위 · 깃발 밑. 값 = [앞에서 잰 각(도), Body 기준 높이] — 사이는 부드럽게 잇는다
const NECKLINE: Array[Vector2] = [Vector2(0.0, 0.108), Vector2(26.0, 0.109), Vector2(48.0, 0.112), Vector2(62.0, 0.172), Vector2(77.0, 0.272), Vector2(93.0, 0.356),
		Vector2(128.0, 0.408), Vector2(180.0, 0.424)]


static func neckline_y(a: float) -> float:
	var deg: float = rad_to_deg(absf(wrapf(a, -PI, PI)))
	for k: int in range(1, NECKLINE.size()):
		if deg <= NECKLINE[k].x:
			var p: Vector2 = NECKLINE[k - 1]
			var q: Vector2 = NECKLINE[k]
			var before: float = NECKLINE[maxi(k - 2, 0)].y
			var after: float = NECKLINE[mini(k + 1, NECKLINE.size() - 1)].y
			return cubic_interpolate(p.y, q.y, before, after, (deg - p.x) / (q.x - p.x))
	return NECKLINE[NECKLINE.size() - 1].y


## 목둘레를 도는 줄: thick = 굵기, off = 몸에서 뜬 거리(굵기보다 작으면 몸에 폭 파묻힌다), turns = 앞에서 잰 각(도, 0 → 180 — 반대쪽은 거울). 많이 휘는 얼굴 옆을 촘촘히
static func neck_loop(b: SmoothMeshBuilder, thick: float, off: float, turns: PackedFloat32Array, radial: int) -> void:
	var path := PackedVector3Array()
	for k: int in range(turns.size() * 2 - 2):
		var a: float = deg_to_rad(turns[k] if k < turns.size() else -turns[turns.size() * 2 - 2 - k])
		path.append(BokoParts.body_point(neckline_y(a), a, off) - BokoParts.OUTFIT_ANCHOR)
	b.add_tube(path, PackedFloat32Array([thick]), radial, true, false)


## 노란 목도리(outfit — 얼굴판 바로 밑에서 어깨 위로, 소켓 = body): 목둘레를 도톰하게 감은 줄 + 앞 매듭 + 늘어진 꼬리 둘(끝 = 진한 줄)
static func outfit_scarf() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#FFC83D")
	neck_loop(b, 0.036, 0.012, PackedFloat32Array([0.0, 28.0, 47.0, 63.0, 78.0, 96.0, 132.0, 180.0]), 5)
	var at := Vector3(0.105, -0.022, -0.296)
	b.color = Color("#F2A91E")
	b.add_ball(Vector3(0.044, 0.038, 0.032), 6, 3, at)
	for k: int in range(2):
		b.color = Color("#FFC83D") if k == 0 else Color("#F7B52C")
		b.transform = Transform3D(Basis(Vector3.UP, -0.28) * Basis(Vector3.BACK, 0.16 - 0.42 * float(k)) * Basis(Vector3.RIGHT, -0.24),
				at + Vector3(0.0, -0.012, -0.004 + 0.012 * float(k)))
		var tail := PackedVector2Array([Vector2(0.026, 0.0), Vector2(-0.026, 0.0), Vector2(-0.036, -0.105 + 0.02 * float(k)), Vector2(0.036, -0.105 + 0.02 * float(k))])
		b.add_pillow(tail, 0.012, 0.008, PackedFloat32Array([0.8]))
		b.color = Color("#E8892B")
		b.add_pillow(PackedVector2Array([Vector2(0.036, -0.086 + 0.02 * float(k)), Vector2(-0.036, -0.086 + 0.02 * float(k)),
				Vector2(-0.038, -0.112 + 0.02 * float(k)), Vector2(0.038, -0.112 + 0.02 * float(k))]), 0.016, 0.012, PackedFloat32Array())
	b.transform = Transform3D.IDENTITY
	return b


## 둥근 안경(소켓 = face — DATA_MODEL §11.2 DM-GD-09): 눈을 감싸는 고리 2개(얼굴 곡면을 따라 살짝 돌아감) + 콧대 + 옆 다리 + 알 반짝임
static func outfit_glasses() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#2A3560")
	glasses(b, BokoParts.EYE_X, 0.068, 0.0082, 0.26, 0.045)
	return b


## 안경(원점 = 두 눈 사이, 앞 = −Z — 지금 변환 위에 얹는다): eye_x = 알 가운데, r = 알 반지름, thick = 테 굵기, turn = 바깥으로 돌아간 각(rad),
## arm = 옆 다리 길이, fine = 자세히(끄면 면 적게 — NPC)
static func glasses(b: SmoothMeshBuilder, eye_x: float, r: float, thick: float, turn: float, arm: float, fine: bool = true) -> void:
	var frame: Color = b.color
	var here: Transform3D = b.transform
	var sides: int = 14 if fine else 10
	for sx: float in [-1.0, 1.0]:
		b.color = frame
		var ring := PackedVector3Array()
		for k: int in range(sides):
			var a: float = TAU * float(k) / float(sides)
			ring.append(Vector3(cos(a) * r, sin(a) * r, 0.0))
		b.transform = here * Transform3D(Basis(Vector3.UP, -turn * sx), Vector3(eye_x * sx, 0.0, eye_x * sin(turn) * 0.35))
		b.add_tube(ring, PackedFloat32Array([thick]), 4 if fine else 3, true)
		b.add_tube(PackedVector3Array([Vector3(r * sx, 0.012, 0.0), Vector3((r + 0.018) * sx, 0.014, arm)]), PackedFloat32Array([thick * 0.9]), 4, false, false)
		if fine:
			b.color = Color.WHITE
			b.add_tube(SmoothMeshBuilder.arc(Vector3(0.0, 0.0, -0.002), Vector2(r, r) * 0.80, PI * 0.60, PI * 0.80, 3), PackedFloat32Array([thick * 0.5]), 3, false, false)
	b.transform = here
	b.color = frame
	var gap: float = eye_x - r * cos(turn)
	b.add_tube(PackedVector3Array([Vector3(-gap, 0.008, 0.006), Vector3(0.0, 0.018, -0.004), Vector3(gap, 0.008, 0.006)]), PackedFloat32Array([thick * 0.95]), 4, false, false)


## 길잡이 깃발(hand_r): 나무 대 + 바람에 부푼 삼각 깃발(노란 별) + 꼭대기 공
static func acc_flag() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	# 손 앞(−Z)으로 조금 내밀어 쥔다 — 팔을 따라 몸 옆에 숨지 않게
	var hold := Vector3(0.02, 0.0, -0.075)
	b.color = Color("#B5835A")
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.502), Vector2(0.012, 0.5), Vector2(0.015, -0.1), Vector2(0.0, -0.104)]), 7, hold)
	b.color = Color("#8A5A3B")
	b.add_lathe(PackedVector2Array([Vector2(0.015, 0.042), Vector2(0.021, 0.034), Vector2(0.021, -0.034), Vector2(0.015, -0.042)]), 7, hold)
	var cloth := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0, -0.17), Vector2(0.10, -0.137), Vector2(0.196, -0.095), Vector2(0.204, -0.085),
			Vector2(0.196, -0.075), Vector2(0.10, -0.033)])
	b.transform = Transform3D(Basis.IDENTITY, hold + Vector3(0.012, 0.485, 0.0))
	b.color = LowPolyPalette.BOKO_POUCH
	var wave := func(q: Vector2) -> float: return 0.014 * sin(q.x * 30.0)
	b.add_pillow(cloth, 0.008, 0.008, PackedFloat32Array([0.6]), wave, null, Vector2(0.06, -0.085))
	b.color = LowPolyPalette.BOKO_PATTERN
	var badge: PackedVector2Array = SmoothMeshBuilder.star_outline(0.036, 5, 0.55, Vector2(0.062, -0.085))
	b.add_pillow(badge, 0.004, 0.004, PackedFloat32Array(), func(q: Vector2) -> float: return 0.014 * sin(q.x * 30.0) - 0.007)
	b.add_pillow(badge, -1.0, 0.004, PackedFloat32Array(), func(q: Vector2) -> float: return 0.014 * sin(q.x * 30.0) + 0.007)
	b.transform = Transform3D.IDENTITY
	b.color = LowPolyPalette.BOKO_HAT
	b.add_ball(Vector3(0.027, 0.027, 0.027), 8, 5, hold + Vector3(0.0, 0.522, 0.0))
	return b


## (P6-AR) 망토 펄럭임 경첩(등 소켓 기준 — 어깨선 가운데: 리그가 이 점 둘레 x축으로 뒤로 젖힌다)
const CAPE_HINGE: Vector3 = Vector3(0.0, 0.14, -0.075)
const CAPE_OUT: Color = Color("#7448E0")
const CAPE_IN: Color = Color("#B89CFF")
const CAPE_GOLD: Color = Color("#FFD45C")


## 바람 망토(back): 어깨를 감싼 깃 + 주머니(뒤 방향 단서 D3) 양옆으로 물결치며 퍼지는 자락 둘 + 금빛 단(GAME_DESIGN §3.2 D3 규칙 — 주머니를 가리지 않는다)
static func acc_cape() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	for side: float in [-1.0, 1.0]:
		var outer: Array[PackedVector3Array] = []
		var inner: Array[PackedVector3Array] = []
		for r: int in range(6):
			var v: float = [0.0, 0.18, 0.42, 0.68, 0.93, 1.0][r]
			var row := PackedVector3Array()
			var lining := PackedVector3Array()
			for c: int in range(6):
				var u: float = float(c) / 5.0
				row.append(_cape_point(side, u, v, 0.0))
				lining.append(_cape_point(side, u, v, -0.008))
			outer.append(row)
			inner.append(lining)
		b.add_grid(outer, false, Vector3(side * 0.5, 0.0, 1.0), PackedColorArray([CAPE_OUT, CAPE_OUT, CAPE_OUT, CAPE_OUT.darkened(0.06), CAPE_OUT.darkened(0.1), CAPE_GOLD]))
		b.color = CAPE_IN
		b.add_grid(inner, false, Vector3(-side * 0.5, 0.0, -1.0))
	# 어깨 깃(주머니 위 — 두 자락을 잇는다)
	var collar := PackedVector3Array()
	for k: int in range(9):
		collar.append(BokoParts.body_point(0.475, PI + lerpf(-1.18, 1.18, float(k) / 8.0), 0.012) - BokoParts.BACK_SOCKET)
	b.color = CAPE_GOLD
	b.add_tube(collar, PackedFloat32Array([0.021]), 5, false, false)
	return b


## 망토 자락의 점: side = −1 · 1, u = 안쪽(주머니 곁) → 바깥(팔 뒤), v = 어깨 → 밑단. 몸 곡면에서 떠오르며 아래로 퍼진다
static func _cape_point(side: float, u: float, v: float, lift: float) -> Vector3:
	var y: float = lerpf(0.475, 0.055, v) + 0.012 * sin(u * PI * 3.0) * v
	var flare: float = 0.016 + 0.13 * v * v + 0.014 * v * sin(u * TAU * 1.5 + 0.6) + lift
	var from: float = asin(clampf(0.172 / (BokoParts.body_section(y).x + flare), 0.0, 0.9)) if v > 0.1 else 0.34
	var a: float = PI - lerpf(from, lerpf(1.14, 0.98, v), u)                # 앞에서 잰 각(뒤 = PI)
	return BokoParts.body_point(y, side * a, flare) - BokoParts.BACK_SOCKET


## (NPC) 둘둘 만 지도(등 — 루미): 비스듬히 멘 두루마리(말린 끝 · 끈 둘) + 어깨 위로 보이는 깃털 펜
static func acc_map_roll() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.transform = Transform3D(Basis(Vector3.FORWARD, deg_to_rad(78.0)), Vector3(-0.2, 0.02, 0.055))
	b.color = CREAM
	b.add_lathe(PackedVector2Array([Vector2(0.060, 0.4), Vector2(0.060, 0.0)]), 11)
	b.color = Color("#D9B98A")                                            # 말린 끝(안쪽 두루마리)
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.392), Vector2(0.03, 0.408), Vector2(0.060, 0.4)]), 11)
	b.add_lathe(PackedVector2Array([Vector2(0.060, 0.0), Vector2(0.03, -0.008), Vector2(0.0, 0.008)]), 11)
	b.color = Color("#E8664A")
	for y: float in [0.095, 0.305]:
		b.add_lathe(PackedVector2Array([Vector2(0.06, y + 0.018), Vector2(0.068, y), Vector2(0.06, y - 0.018)]), 11, Vector3.ZERO, Vector2.ONE, 80.0)
	# 깃털 펜(오른 어깨 위로)
	b.transform = Transform3D(Basis(Vector3.BACK, -0.34) * Basis(Vector3.RIGHT, -0.10), Vector3(0.175, 0.10, 0.0))
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_pillow(SmoothMeshBuilder.leaf_outline(0.42, 0.062, 6), 0.012, 0.012, PackedFloat32Array([0.6]), func(q: Vector2) -> float: return 0.35 * q.y * q.y)
	b.color = Color("#6B8FE8")
	b.add_tube(PackedVector3Array([Vector3(0.0, -0.05, -0.002), Vector3(0.0, 0.15, 0.0), Vector3(0.0, 0.36, 0.036)]), PackedFloat32Array([0.009, 0.007, 0.004]), 4, false, false)
	b.transform = Transform3D.IDENTITY
	return b


## (NPC) 노란 안전모(머리 — 바우): 둥근 통 + 가운데 볼록 줄 셋 + 테 + 앞챙 + 앞 전등
static func acc_hardhat() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#FFC83D")
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.106), Vector2(0.10, 0.095), Vector2(0.188, 0.046), Vector2(0.238, -0.05), Vector2(0.236, -0.11)]), 16)
	for x: float in [-0.085, 0.0, 0.085]:
		var ridge := PackedVector3Array()
		for k: int in range(7):
			var a: float = lerpf(0.36, PI - 0.36, float(k) / 6.0)
			var side: float = sqrt(1.0 - (x / 0.24) * (x / 0.24))
			ridge.append(Vector3(x, -0.075 + sin(a) * 0.177 * side, -cos(a) * 0.232 * side))
		b.add_tube(ridge, PackedFloat32Array([0.017 if x == 0.0 else 0.011]), 3, false, false)
	b.color = Color("#F2A91E")
	cap_brim(b, 0.232, 0.262, 0.345, -0.082, 0.018, 1.5, 0.0, 0.016, 18)
	b.color = STEEL
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.30), Vector3(0.0, 0.000, -0.226))
	b.add_lathe(PackedVector2Array([Vector2(0.046, 0.05), Vector2(0.050, -0.018), Vector2(0.040, -0.026)]), 10)
	b.color = STAR_LIGHT
	b.add_lathe(PackedVector2Array([Vector2(0.040, -0.024), Vector2(0.0, -0.030)]), 10)
	b.transform = Transform3D.IDENTITY
	return b


## (NPC) 빵 모양 모자(머리 — 솔 할머니): 통통한 둥근 빵 + 칼집 셋 + 앞으로 난 크루아상 귀 + 김처럼 말린 꼭지
static func acc_bread_hat() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var from: int = b.vertex_count()
	b.color = Color("#E3A254")
	b.add_ball(Vector3(0.235, 0.115, 0.185), 15, 7, Vector3(0.0, 0.0, 0.0))
	b.grade_height(from, -0.10, 0.03, Color(1.08, 1.12, 1.2), Color(0.98, 0.93, 0.86))
	b.color = CREAM
	for x: float in [-0.098, 0.0, 0.098]:
		var cut := PackedVector3Array()
		for k: int in range(5):
			var z: float = lerpf(-0.095, 0.095, float(k) / 4.0) * sqrt(1.0 - (x / 0.235) * (x / 0.235))
			var xx: float = x + z * 0.32
			cut.append(Vector3(xx, 0.115 * sqrt(maxf(0.0, 1.0 - pow(xx / 0.235, 2.0) - pow(z / 0.185, 2.0))), z))
		b.add_tube(cut, PackedFloat32Array([0.004, 0.014, 0.016, 0.014, 0.004]), 4, false, false, 0.7)
	b.color = Color("#C9873F")
	cap_brim(b, 0.15, 0.205, 0.27, -0.075, 0.02, 1.8, 0.0, 0.004, 16)
	return b


## (NPC) 목도리(몸 띠 — DATA_MODEL §8.1 예시 키)
static func acc_scarf() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#FF6FA8")
	b.add_lathe(PackedVector2Array([Vector2(0.27, 0.044), Vector2(0.305, 0.034), Vector2(0.322, 0.0), Vector2(0.305, -0.034), Vector2(0.27, -0.044)]), 18)
	b.color = Color("#E85490")
	b.transform = Transform3D(Basis(Vector3.BACK, 0.14), Vector3(0.1, -0.01, -0.305))
	b.add_pillow(PackedVector2Array([Vector2(0.03, 0.02), Vector2(-0.03, 0.02), Vector2(-0.042, -0.16), Vector2(0.042, -0.16)]), 0.016, 0.01, PackedFloat32Array([0.8]))
	b.transform = Transform3D.IDENTITY
	return b


# ---------------------------------------------------------------- (P5-WB) NPC 액세서리 6 — GAME_DESIGN §9.8 · Q-P5-8

## (NPC) 머리 위 톱니(오토 — npc_cylinder head): 받침 + 축 기둥 + 앞을 보고 선 놋쇠 톱니(x-y 평면, 이 8) + 가운데 청록 축통
static func acc_gear_top() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = STEEL.darkened(0.12)
	b.add_lathe(PackedVector2Array([Vector2(0.022, 0.1), Vector2(0.024, 0.026), Vector2(0.06, 0.008), Vector2(0.078, -0.02)]), 10)
	b.color = BRASS
	gear_xy(b, 0.17, 0.135, 8, 0.06, Vector3(0.0, 0.24, 0.0))
	for z: float in [-0.033, 0.033]:                                       # 도드라진 안쪽 테(앞 · 뒤)
		var ring := PackedVector3Array()
		for k: int in range(12):
			var a: float = TAU * float(k) / 12.0
			ring.append(Vector3(cos(a) * 0.1, 0.24 + sin(a) * 0.1, z))
		b.color = BRASS.lightened(0.18)
		b.add_tube(ring, PackedFloat32Array([0.012]), 3, true)
	b.color = TEAL
	b.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.24, 0.0))
	b.add_ball(Vector3(0.05, 0.062, 0.05), 9, 5)
	b.transform = Transform3D.IDENTITY
	return b


## (NPC) 짧은 안테나 + 구슬(도·레·미 — npc_sphere head, 셋이 같은 것을 쓰고 몸 색으로 나눈다): 받침 + 두 번 감긴 용수철 대 + 반짝이는 구슬
static func acc_antenna() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = BRASS
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.024), Vector2(0.036, 0.018), Vector2(0.066, -0.004), Vector2(0.074, -0.03)]), 12)
	b.color = STEEL.darkened(0.25)
	var coil := PackedVector3Array([Vector3(0.0, 0.016, 0.0)])
	for k: int in range(13):
		var a: float = TAU * float(k) / 6.0
		coil.append(Vector3(cos(a) * 0.026, 0.035 + 0.075 * float(k) / 12.0, sin(a) * 0.026))
	coil.append(Vector3(0.0, 0.135, 0.0))
	coil.append(Vector3(0.0, 0.165, 0.0))
	b.add_tube(coil, PackedFloat32Array([0.0085]), 4, false, false)
	b.color = Color("#FF8C42")
	b.add_ball(Vector3(0.052, 0.052, 0.052), 10, 7, Vector3(0.0, 0.203, 0.0))
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_ball(Vector3(0.013, 0.013, 0.007), 6, 3, Vector3(-0.018, 0.224, -0.043))
	return b


## (NPC) 잎 날개 두 장(반디 — npc_sphere back): 등 가운데에서 옆·위·뒤로 펼친 잎(볼록한 앞뒤 + 잎맥) + 작은 아랫잎 — 앞에서 봐도 몸 옆으로 날개 끝이 보인다
static func acc_leaf_wings() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	# 큰 잎: 길이 0.6 · 반폭 0.14 — 구 몸(반지름 0.33) 밖으로 절반 넘게 나와 앞에서 보면 도·레·미(구 + 안테나)와 실루엣이 갈린다
	for sx: float in [-1.0, 1.0]:
		for small: float in [0.0, 1.0]:
			var dir := Vector3(sx * 0.85, 0.52 - 0.62 * small, 0.12).normalized()
			var side: Vector3 = Vector3.BACK.cross(dir).normalized()
			var normal: Vector3 = side.cross(dir).normalized()
			b.transform = Transform3D(Basis(side, dir, normal), Vector3(sx * 0.05, 0.03 - 0.03 * small, 0.012))
			b.color = LEAF if small == 0.0 else LEAF.darkened(0.12)
			var size: float = lerpf(0.6, 0.43, small)
			b.add_pillow(SmoothMeshBuilder.leaf_outline(size, lerpf(0.14, 0.095, small), 6), 0.018, 0.018, PackedFloat32Array([0.62]) if small == 0.0 else PackedFloat32Array())
			b.color = LEAF.darkened(0.28)
			for z: float in ([-0.016, 0.016] if small == 0.0 else []):
				b.add_tube(PackedVector3Array([Vector3(0.0, 0.05, z), Vector3(0.0, size * 0.55, z * 1.12), Vector3(0.0, size * 0.92, z * 0.35)]),
						PackedFloat32Array([0.009, 0.007, 0.003]), 3, false, false)
	b.transform = Transform3D.IDENTITY
	b.color = LEAF.darkened(0.15)
	b.add_ball(Vector3(0.05, 0.05, 0.036), 8, 4, Vector3(0.0, 0.03, 0.01))
	return b


## (NPC) 버섯 갓(포리와 소리 — npc_basic head, 둘이 같은 것을 쓰고 몸 색으로 나눈다): 넓은 이끼 갓 + 라벤더 안개 줄 둘(나이테 꼴) + 보랏빛 흙
## 테 + 꼭대기 반딧불 꼭지 — **숲섬 고유 무늬**(Core 0.2.2 — R-β RB-08 · Queen D-103 ⑤: 0.2.0의 "분홍 갓 + 흰 점"은 알려진 캐릭터와 닮을 위험이
## 중간~높음이라 흰 점을 없애고 색을 숲 팔레트(1.1절 tile_top · tile_side · fog · accent)로 바꿈 — 자산 키·크기·자리 그대로).
## 갓 아래 끝이 머리 둥근 꼭대기에 얹히고 눈(dims eye_y)보다 위 — 얼굴을 가리지 않는다
const CAP_MOSS: Color = Color("#5DB88A")          # 숲 tile_top(이끼) — 갓
const CAP_EARTH: Color = Color("#7A5C8C")         # 숲 tile_side(보랏빛 흙) — 갓 테
const CAP_FOG: Color = Color("#DCD3F7")           # 숲 fog(라벤더 안개) — 갓 줄
const CAP_FIREFLY: Color = Color("#FFE66D")       # 숲 accent(반딧불 등불) — 꼭지
## 갓 줄(나이테 꼴) 자리 — 꼭대기에서 잰 각 비율(0 = 꼭대기 · 1 = 갓 끝)
const CAP_BANDS: Array[float] = [0.42, 0.74]


static func acc_mushroom_cap() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var under: float = -0.12
	var r: float = 0.4
	var h: float = 0.24
	var c := Vector3(0.0, under + 0.035, 0.0)
	b.color = CAP_EARTH                                                    # 도톰하게 말린 테 + 안쪽
	b.add_lathe(PackedVector2Array([Vector2(r * 0.985, 0.0), Vector2(r, -0.018), Vector2(r * 0.93, -0.035), Vector2(r * 0.5, -0.010)]), 18, c, Vector2.ONE, 70.0)
	b.color = CAP_MOSS
	b.add_ball(Vector3(r * 0.99, h, r * 0.99), 18, 5, c, 0.5)
	b.color = CAP_FOG
	for t: float in CAP_BANDS:                       # 갓 겉면을 감는 얇은 고리(반구 위 그 높이의 둘레)
		var phi: float = t * PI * 0.5
		var ring_r: float = sin(phi) * r * 0.99
		var y: float = cos(phi) * h
		b.add_lathe(PackedVector2Array([Vector2(ring_r - 0.022, y + 0.010), Vector2(ring_r + 0.012, y + 0.002), Vector2(ring_r + 0.008, y - 0.024)]), 18, c, Vector2.ONE, 80.0)
	b.color = CAP_FIREFLY
	b.add_ball(Vector3(0.052, 0.044, 0.052), 6, 4, c + Vector3(0.0, h + 0.012, 0.0))
	return b


## (NPC) 둥근 헬멧(노바 선장 — npc_cone head): 원뿔 꼭대기를 감싸는 둥근 헬멧(달빛 흰색) + 깃 고리(남색 · 금줄) + 앞(−Z) 넓은 창(짙은 청록) + 창 빛 + 옆 귀마개
static func acc_round_helmet() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = MOON.lerp(LowPolyPalette.WHITE_SOFT, 0.4)
	b.add_ball(Vector3(0.205, 0.195, 0.205), 15, 8, Vector3(0.0, 0.1, 0.0))
	b.color = Color("#2F3A66")
	b.add_lathe(PackedVector2Array([Vector2(0.15, -0.032), Vector2(0.186, -0.052), Vector2(0.168, -0.088)]), 14, Vector3.ZERO, Vector2.ONE, 90.0)
	b.color = LowPolyPalette.BOKO_HAT
	b.add_lathe(PackedVector2Array([Vector2(0.187, -0.050), Vector2(0.186, -0.064)]), 14)
	var dome := func(q: Vector2) -> float:
		return -0.205 * sqrt(maxf(0.0, 1.0 - pow(q.x / 0.205, 2.0) - pow((q.y - 0.1) / 0.195, 2.0)))
	b.color = Color("#2F3A66")
	b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.152, 0.098), 15, 2.6, Vector2(0.0, 0.118)), 0.010, -1.0, PackedFloat32Array([0.94]), func(q: Vector2) -> float: return float(dome.call(q)) - 0.007)
	b.color = VISOR
	b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.132, 0.080), 15, 2.6, Vector2(0.0, 0.118)), 0.018, -1.0, PackedFloat32Array([0.7]), func(q: Vector2) -> float: return float(dome.call(q)) - 0.010)
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.026, 0.014), 8, 2.0, Vector2(-0.066, 0.152)), 0.002, -1.0, PackedFloat32Array(),
			func(q: Vector2) -> float: return float(dome.call(q)) - 0.026)
	b.color = STEEL
	for sx: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.FORWARD, sx * PI * 0.5), Vector3(sx * 0.192, 0.1, 0.0))
		b.add_lathe(PackedVector2Array([Vector2(0.0, 0.026), Vector2(0.032, 0.02), Vector2(0.045, -0.01)]), 8)
	b.transform = Transform3D.IDENTITY
	return b


## (NPC) 둥근 머리 + 숫자 화면(셈 — npc_box head): 상자 몸 위에 **둥근** 머리(상자 머리 로봇이 아니게 — GAME_DESIGN 1.3절) + 목 +
## 앞(−Z) 둥근 모서리 화면(숫자 대신 점 셋 — 글자 없음) + 양옆 귀 나사
static func acc_number_screen() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = STEEL.darkened(0.15)
	b.add_lathe(PackedVector2Array([Vector2(0.09, 0.05), Vector2(0.108, 0.004), Vector2(0.14, -0.05)]), 12)
	b.color = SEM_HEAD
	var head: Array[Vector4] = []
	for k: int in range(8):
		var a: float = PI * 0.5 - PI * float(k) / 7.0
		var g: float = pow(maxf(cos(a), 0.0), 0.78) if k > 0 and k < 7 else 0.0
		head.append(Vector4(0.21 * signf(sin(a)) * pow(absf(sin(a)), 0.78), 0.25 * g, 0.21 * g, 2.7))
	b.add_loft(head, 16, Vector3(0.0, 0.2, 0.0))
	b.color = SEM_HEAD.darkened(0.28)
	b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.192, 0.136), 16, 3.4, Vector2(0.0, 0.2)), 0.012, -1.0, PackedFloat32Array([0.92]), _sem_face)
	b.color = SCREEN
	b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.17, 0.115), 16, 3.4, Vector2(0.0, 0.2)), 0.020, -1.0, PackedFloat32Array([0.8]), _sem_face)
	b.color = SCREEN_DOT
	for d: Vector2 in [Vector2(-0.09, 0.255), Vector2(0.0, 0.2), Vector2(0.09, 0.145)]:
		b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.03, 0.03), 9, 2.4, d), 0.003, -1.0, PackedFloat32Array(),
				func(q: Vector2) -> float: return _sem_face(q) - 0.0205)
	b.color = BRASS
	for sx: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.FORWARD, sx * PI * 0.5), Vector3(sx * 0.24, 0.2, 0.0))
		b.add_lathe(PackedVector2Array([Vector2(0.0, 0.052), Vector2(0.034, 0.046), Vector2(0.046, 0.0)]), 8)
	b.transform = Transform3D.IDENTITY
	return b


static func _sem_face(q: Vector2) -> float:
	return -0.205 * pow(maxf(0.0, 1.0 - pow(absf(q.x) / 0.27, 2.7) - pow(absf(q.y - 0.2) / 0.25, 2.7)), 1.0 / 2.7)


# ---------------------------------------------------------------- (P5-WB) 월드 모자 3 — GAME_DESIGN §7.6 · §9.8 · Q-P5-15

## 톱니 헬멧(robo_factory.cos_hat_gear): 둥근 강철 통 + 놋쇠 톱니 고리(이 10) + 앞 청록 바이저(앞 요소 — D2) + 이마 고글 알 둘 + 꼭대기 축 꼭지
static func hat_gear() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = STEEL
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.094), Vector2(0.11, 0.074), Vector2(0.194, 0.008), Vector2(0.212, HAT_SKIRT_Y)]), 14)
	b.color = BRASS
	b.add_lathe(PackedVector2Array([Vector2(0.208, -0.022), Vector2(0.246, -0.028), Vector2(0.250, -0.062), Vector2(0.21, -0.07)]), 16)
	for k: int in range(10):
		var a: float = TAU * (float(k) + 0.5) / 10.0
		b.transform = Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.255, -0.045, sin(a) * 0.255))
		b.add_box(Vector3(0.05, 0.034, 0.05))
	b.transform = Transform3D.IDENTITY
	b.color = TEAL
	cap_brim(b, 0.19, 0.19, 0.372, -0.082, 0.018, 0.75, 0.014, 0.012, 14)
	b.color = BRASS.darkened(0.15)
	b.add_ball(Vector3(0.034, 0.034, 0.034), 7, 4, Vector3(0.0, 0.102, 0.0))
	return b


## 버섯 모자(W3 완료 보상 꾸미기 — 자산 키 core.mesh.hat_mushroom): 포리·소리 갓과 **같은 숲섬 고유 무늬**(Core 0.2.2 — Queen Q-F2-4 · R-β RB-08:
## 0.2.0의 "분홍 갓 + 흰 점"은 알려진 캐릭터와 닮을 위험이라 흰 점을 없앰) — 이끼 반구 갓 + 보랏빛 흙 테 + 라벤더 안개 줄 하나 + 반딧불 꼭지 +
## 앞 짧은 챙(크림 — 앞 요소 §7.6 ①). NPC 버섯 갓보다 작고 챙이 있다. 크기·자리 0.2.0 그대로
static func hat_mushroom() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var r: float = 0.27
	var h: float = 0.19
	var c := Vector3(0.0, HAT_BASE_Y + 0.03, 0.0)
	b.color = CAP_EARTH
	b.add_lathe(PackedVector2Array([Vector2(r * 0.985, 0.0), Vector2(r, -0.014), Vector2(r * 0.95, -0.03), Vector2(r * 0.62, -0.024)]), 16, c)
	b.color = CAP_MOSS
	b.add_ball(Vector3(r * 0.99, h, r * 0.99), 16, 5, c, 0.5)
	b.color = CAP_FOG
	var phi: float = HAT_BAND * PI * 0.5
	var ring_r: float = sin(phi) * r * 0.99
	var y: float = cos(phi) * h
	b.add_lathe(PackedVector2Array([Vector2(ring_r - 0.012, y + 0.010), Vector2(ring_r + 0.010, y - 0.004), Vector2(ring_r + 0.004, y - 0.022)]), 16, c)
	b.color = CAP_FIREFLY
	b.add_ball(Vector3(0.036, 0.03, 0.036), 8, 4, c + Vector3(0.0, h + 0.008, 0.0))
	b.color = CREAM
	cap_brim(b, 0.19, 0.19, 0.368, HAT_BASE_Y - 0.012, 0.018, 0.75, 0.010, 0.010, 14)
	return b


## 버섯 모자 안개 줄 자리(꼭대기에서 잰 각 비율)
const HAT_BAND: float = 0.6


## 우주 헬멧 구 가운데 · 반지름(머리 소켓 기준 — 구 아래쪽은 몸 둥근 꼭대기 속에 묻힌다)
const HAT_BUBBLE_CENTER: Vector3 = Vector3(0.0, 0.045, 0.0)
const HAT_BUBBLE_RADIUS: float = 0.17


## 우주 헬멧(space_adventure.cos_hat_bubble) — 불투명 부분(표면 0): 머리에 얹히는 깃 고리(달빛) + 앞 안테나 + 끝 별(별빛 — 앞 요소).
## 반투명 구(α GLASS_ALPHA)는 hat_bubble_glass(두 번째 표면)
static func hat_bubble() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = MOON
	b.add_lathe(PackedVector2Array([Vector2(0.15, -0.024), Vector2(0.178, -0.030), Vector2(0.192, -0.052), Vector2(0.184, -0.078), Vector2(0.16, HAT_SKIRT_Y)]), 15)
	b.color = Color("#5B7BE8")
	b.add_lathe(PackedVector2Array([Vector2(0.188, -0.044), Vector2(0.198, -0.053), Vector2(0.188, -0.064)]), 15, Vector3.ZERO, Vector2.ONE, 100.0)
	b.color = STEEL.darkened(0.1)
	b.add_tube(PackedVector3Array([Vector3(0.0, -0.045, -0.185), Vector3(0.0, 0.03, -0.235), Vector3(0.0, 0.09, -0.245), Vector3(0.0, 0.14, -0.272)]),
			PackedFloat32Array([0.013, 0.010, 0.009, 0.008]), 4, false, false)
	b.color = STAR_LIGHT
	b.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.162, -0.285))
	b.add_pillow(SmoothMeshBuilder.star_outline(0.056), 0.02, 0.02, PackedFloat32Array([0.6]))
	b.transform = Transform3D.IDENTITY
	return b


## 우주 헬멧의 반투명 구(두 번째 표면 — 정점 색 = 옅은 하늘빛, 재질 알파 = GLASS_ALPHA)
static func hat_bubble_glass() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = GLASS_TINT
	b.add_ball(Vector3.ONE * HAT_BUBBLE_RADIUS, 12, 6, HAT_BUBBLE_CENTER)
	return b


## 반투명 두 번째 표면 빌더(GLASS_GENERATORS 밖 = null)
static func glass_builder(generator: StringName) -> LowPolyMeshBuilder:
	match generator:
		&"hat_bubble":
			return hat_bubble_glass()
	return null


## 반투명 재질(정점 색 × 알파 GLASS_ALPHA — 공유 정점 색 재질 밖의 재질 하나, 그리기 비용은 성능 예산 시험이 잰다)
static func make_glass_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 1.0, 1.0, GLASS_ALPHA)
	m.roughness = 0.25
	m.metallic_specular = 0.6
	return m


# ---------------------------------------------------------------- (P6-AR) Core 0.3.0 꾸미기 7 — GAME_DESIGN §7.5 표 · §9.9 표

## 나비넥타이 · 별무늬 조끼 · 바람개비 · 랜턴 · 연 날개 · 왕관 · 탱글이 고정 디자인 색(꾸미기는 월드 팔레트를 따르지 않는다)
const BOW_BLUE: Color = Color("#3B5BDB")
const BOW_KNOT: Color = Color("#2B44A8")
const VEST_INDIGO: Color = Color("#5B4BC4")
const VEST_TRIM: Color = Color("#F4F7FB")
const VEST_STAR: Color = Color("#FFD45C")
const PINWHEEL_BLADES: Array[Color] = [Color("#FFD45C"), Color("#5CC8FF"), Color("#FF8FB1"), Color("#7EE0B0")]
const PINWHEEL_STICK: Color = Color("#B5835A")
const LANTERN_FRAME: Color = Color("#2F3A66")
const LANTERN_ROOF: Color = Color("#3E8F5E")
const LANTERN_GLOW: Color = Color("#FFE98A")       # 반딧불 빛(두 번째 표면 — 그늘 없는 재질 make_glow_material)
const KITE_SKIN: Color = Color("#FF6F91")
const KITE_PANEL: Color = Color("#FFE27A")
const KITE_SPAR: Color = Color("#8A5A3B")
const CROWN_BAND: Color = Color("#F2C14E")
const CROWN_GEM: Color = Color("#5AD7E8")
## 왕관 블록 5개 = 블록 카테고리 색(BlockStyles.CATEGORY_FILL — 동작 · 행동 · 반복 · 함수 · 변수) — "블록바람" 왕관이 코딩 블록으로 보이게
const CROWN_BLOCKS: Array[StringName] = [&"motion", &"action", &"loop", &"function", &"variable"]
## 바람개비 회전축(등 소켓 기준 — 날개 4장 = variant 1의 원점, 리그가 이 자리에 돌림 노드를 둔다). 주머니 오른쪽 위 · 깃발(x = 0)과 떨어짐
const PINWHEEL_HUB: Vector3 = Vector3(0.2, 0.265, 0.1)
const PINWHEEL_RADIUS: float = 0.12
## 탱글이 구름 친구 크기(core.rig.tangly 몸 × 이 배율)와 떠 있는 자리(등 소켓 기준 — 왼 어깨 위, 모자 둘레 밖)
const TANGLY_SCALE: float = 0.42
const TANGLY_FLOAT: Vector3 = Vector3(-0.42, 0.38, -0.22)
## 랜턴: 손에 쥔 짧은 막대 끝에 매달린다(손 소켓 기준 — 손 앞 −Z · 위) — 걸을 때 바닥에 닿지 않게
const LANTERN_HANG: Vector3 = Vector3(0.0, 0.1, -0.2)
## 그늘 없는 두 번째 표면이 있는 생성기(약한 발광 — ProceduralAssetLibrary가 glow_builder 표면을 붙인다, 재질 = make_glow_material)
const GLOW_GENERATORS: Array[StringName] = [&"acc_lantern"]


## 나비넥타이(outfit — 소켓 = body): 목둘레를 도는 얇은 깃(neck_loop — 턱 밑에서 어깨 위로) + 앞 가운데 통통한 날개 2장(가운데로 모인 주름) + 매듭. 얼굴판(아래 끝 Body y 0.15) 밑
static func outfit_bowtie() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.WHITE_SOFT
	neck_loop(b, 0.015, 0.006, PackedFloat32Array([0.0, 20.0, 38.0, 50.0, 61.0, 72.0, 84.0, 97.0, 114.0, 134.0, 156.0, 180.0]), 3)
	var y: float = -0.020
	for side: float in [-1.0, 1.0]:
		b.transform = Transform3D(Basis(Vector3.UP, -0.22 * side), Vector3(0.012 * side, y, -0.294))
		b.color = BOW_BLUE
		var wing := PackedVector2Array([Vector2(0.0, 0.017), Vector2(0.05, 0.036), Vector2(0.095, 0.05), Vector2(0.112, 0.04), Vector2(0.114, 0.0),
				Vector2(0.112, -0.04), Vector2(0.095, -0.05), Vector2(0.05, -0.036), Vector2(0.0, -0.017)])
		for i: int in range(wing.size()):
			wing[i].x *= side
		b.add_pillow(wing, 0.026, 0.012, PackedFloat32Array([0.6]), Callable(), null, Vector2(0.068 * side, 0.0))
	b.transform = Transform3D.IDENTITY
	b.color = BOW_KNOT
	b.add_soft_box(Vector3(0.044, 0.05, 0.05), Vector3(0.0, y, -0.303), 0.016, 1)
	return b


## 별무늬 조끼(outfit — 소켓 = body): 몸 아랫부분을 감싼 조끼(몸 단면을 따라감) + 크림 단 + 앞 여밈 단추 + 앞 별 2개.
## 앞 위 끝 = Body y 0.148(얼굴판 아래 끝 0.152 밑), 옆판은 얼굴판 바깥(몸 옆)으로만 올라간다 — 얼굴을 가리지 않는다
const VEST_LO: float = 0.032                          # Body 기준
const VEST_HI: float = 0.148
const VEST_THICK: float = 0.02


static func outfit_star_vest() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = VEST_INDIGO
	body_band(b, [Vector2(VEST_HI, -0.004), Vector2(VEST_HI - 0.008, VEST_THICK), Vector2(VEST_LO + 0.014, VEST_THICK), Vector2(VEST_LO, 0.0)], 16)
	for side: float in [-1.0, 1.0]:                                        # 옆판: 얼굴판 옆을 지나 어깨까지(얼굴 · 주머니는 비운다)
		var panel: Array[PackedVector3Array] = []
		for y: float in [0.43, 0.38, 0.26, 0.14]:
			var row := PackedVector3Array()
			for k: int in range(4):
				var a: float = lerpf(1.06 if y < 0.4 else 1.25, 2.3 if y < 0.4 else 2.05, float(k) / 3.0)   # 앞(0)에서 잰 각
				row.append(BokoParts.body_point(y, side * a, VEST_THICK) - BokoParts.OUTFIT_ANCHOR)
			panel.append(row)
		b.add_grid(panel, false, Vector3(side, 0.1, 0.0))
		b.color = VEST_TRIM
		b.add_tube(PackedVector3Array([panel[0][3], panel[0][1], panel[0][0], panel[1][0], panel[2][0], panel[3][0]]), PackedFloat32Array([0.010]), 3, false, false)
		b.color = VEST_INDIGO
	b.color = VEST_TRIM
	body_band(b, [Vector2(0.058, VEST_THICK), Vector2(0.046, VEST_THICK + 0.006), Vector2(0.034, VEST_THICK - 0.004)], 16)
	b.add_tube(PackedVector3Array([_vest_at(0.0, 0.142, 0.002), _vest_at(0.0, 0.1, 0.002), _vest_at(0.0, 0.056, 0.002)]), PackedFloat32Array([0.011]), 3, false, false)
	b.color = VEST_STAR
	for s: Vector3 in [Vector3(0.115, 0.102, 0.046), Vector3(-0.112, 0.094, 0.034)]:
		b.transform = Transform3D(Basis(Vector3.UP, -s.x * 2.2) * Basis(Vector3.RIGHT, -0.42), _vest_at(s.x, s.y, 0.002))
		b.add_pillow(SmoothMeshBuilder.star_outline(s.z), 0.012, -1.0, PackedFloat32Array())
	b.transform = Transform3D.IDENTITY
	return b


## 조끼 겉면(앞) 위의 점: x · y(Body 기준)에서 lift만큼 앞 — OutfitAnchor 기준으로 돌려준다
static func _vest_at(x: float, y: float, lift: float) -> Vector3:
	return Vector3(x, y - BokoParts.OUTFIT_ANCHOR.y, BokoParts.body_front_z(x, y) - VEST_THICK - lift)


## 바람개비 가방(back): variant 0 = 주머니 오른쪽에 붙은 통 + 위로 선 막대 + 축 받침(움직이지 않음),
## variant 1 = 프리즘 날개 4장 + 가운데 마개(원점 = 회전축 PINWHEEL_HUB — 리그가 걸을 때 z축으로 돌린다). 주머니(D3)를 가리지 않는다
static func acc_pinwheel(variant: int = 0) -> LowPolyMeshBuilder:
	if variant == 1:
		return pinwheel_blades()
	var b := SmoothMeshBuilder.new()
	b.color = PINWHEEL_STICK.darkened(0.1)
	b.add_lathe(PackedVector2Array([Vector2(0.03, 0.062), Vector2(0.046, 0.056), Vector2(0.044, -0.06), Vector2(0.0, -0.072)]), 9, Vector3(0.198, 0.0, 0.02))
	b.color = CREAM
	b.add_lathe(PackedVector2Array([Vector2(0.044, 0.02), Vector2(0.050, 0.0), Vector2(0.043, -0.02)]), 9, Vector3(0.198, 0.0, 0.02))
	b.color = PINWHEEL_STICK.lightened(0.15)
	b.add_tube(PackedVector3Array([Vector3(0.2, 0.03, 0.02), PINWHEEL_HUB + Vector3(0.0, 0.0, -0.034)]), PackedFloat32Array([0.0095]), 5, false, false)
	b.color = LANTERN_FRAME
	b.add_tube(PackedVector3Array([PINWHEEL_HUB + Vector3(0.0, 0.0, -0.036), PINWHEEL_HUB + Vector3(0.0, 0.0, -0.004)]), PackedFloat32Array([0.011]), 5)
	return b


## 바람개비 날개 4장(x-y 평면 — 뒤 +Z에서 보인다, 원점 = 회전축). 날개마다 한쪽으로 접힌 볼록한 꼴(도는 방향이 보이게) + 가운데 단추
static func pinwheel_blades() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var r: float = PINWHEEL_RADIUS
	var blade := PackedVector2Array([Vector2(0.004, -0.004), Vector2(r * 0.55, -0.010), Vector2(r * 0.97, 0.004), Vector2(r * 0.94, r * 0.24), Vector2(r * 0.76, r * 0.56),
			Vector2(r * 0.42, r * 0.36)])
	for k: int in range(4):
		b.color = PINWHEEL_BLADES[k]
		b.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5 * float(k)), Vector3.ZERO)
		b.add_pillow(blade, 0.006, 0.012, PackedFloat32Array(), func(q: Vector2) -> float: return q.y * 0.28)
	b.transform = Transform3D.IDENTITY
	b.color = LowPolyPalette.WHITE_SOFT
	b.add_ball(Vector3(0.023, 0.023, 0.02), 7, 4, Vector3(0.0, 0.0, 0.016))
	return b


## 반딧불 랜턴(hand_r): 손에 쥔 구부러진 막대 + 끝에 매달린 둥근 등(지붕 · 바닥 · 기둥 넷 · 손잡이 고리) — 가운데 약한 발광 구는 두 번째 표면(lantern_glow)
static func acc_lantern() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var hold := Vector3(0.02, 0.0, -0.06)
	var top: Vector3 = LANTERN_HANG
	b.color = PINWHEEL_STICK
	b.add_tube(PackedVector3Array([hold + Vector3(0.0, -0.05, 0.04), hold + Vector3(-0.004, 0.06, -0.03), top + Vector3(0.0, 0.055, 0.04), top + Vector3(0.0, 0.045, 0.0)]),
			PackedFloat32Array([0.012, 0.011, 0.010, 0.009]), 5)
	b.color = LANTERN_FRAME
	b.add_tube(PackedVector3Array([top + Vector3(0.0, 0.04, 0.0), top + Vector3(0.0, -0.004, 0.0)]), PackedFloat32Array([0.006]), 4, false, false)
	b.color = LANTERN_ROOF
	b.add_lathe(PackedVector2Array([Vector2(0.0, 0.012), Vector2(0.018, 0.006), Vector2(0.036, -0.016), Vector2(0.078, -0.036), Vector2(0.076, -0.046)]), 10, top)
	b.color = LANTERN_FRAME
	b.add_lathe(PackedVector2Array([Vector2(0.066, -0.136), Vector2(0.072, -0.142), Vector2(0.07, -0.166), Vector2(0.0, -0.172)]), 10, top)
	for k: int in range(4):
		var a: float = TAU * (float(k) + 0.5) / 4.0
		var c := Vector3(cos(a) * 0.063, 0.0, sin(a) * 0.063)
		b.add_tube(PackedVector3Array([top + c + Vector3(0.0, -0.036, 0.0), top + c * 1.06 + Vector3(0.0, -0.09, 0.0), top + c + Vector3(0.0, -0.145, 0.0)]),
				PackedFloat32Array([0.0055]), 4, false, false)
	return b


## 랜턴 가운데 약한 발광 구(두 번째 표면 — 그늘 없는 재질이라 어두운 곳에서도 밝게 보인다)
static func lantern_glow() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LANTERN_GLOW
	b.add_ball(Vector3(0.045, 0.05, 0.045), 8, 4, LANTERN_HANG + Vector3(0.0, -0.092, 0.0))
	return b


## 연 날개(back): 주머니 위 등 양쪽에서 옆 · 위 · 뒤로 펼친 마름모(연 꼴) 천 2장 + 안쪽 노란 마름모 + 살 2개 + 끝 리본. 주머니(D3)·꼬리 깃발(x = 0)을 가리지 않는다
static func acc_kite() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var outer := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.066, 0.085), Vector2(0.125, 0.165), Vector2(0.066, 0.32), Vector2(0.0, 0.46),
			Vector2(-0.066, 0.32), Vector2(-0.125, 0.165), Vector2(-0.066, 0.085)])
	var inner := PackedVector2Array([Vector2(0.0, 0.07), Vector2(0.074, 0.17), Vector2(0.0, 0.34), Vector2(-0.074, 0.17)])
	for sx: float in [-1.0, 1.0]:
		var dir := Vector3(sx * 0.8, 0.55, 0.22).normalized()
		var side: Vector3 = Vector3.BACK.cross(dir).normalized()
		var normal: Vector3 = side.cross(dir).normalized()
		b.transform = Transform3D(Basis(side, dir, normal), Vector3(sx * 0.07, 0.09, -0.01))
		b.color = KITE_SKIN
		b.add_pillow(outer, 0.013, 0.013, PackedFloat32Array([0.6]), Callable(), null, Vector2(0.0, 0.19))
		b.color = KITE_PANEL
		b.add_pillow(inner, 0.004, -1.0, PackedFloat32Array(), func(_q: Vector2) -> float: return -0.012, null, Vector2(0.0, 0.19))
		b.add_pillow(inner, -1.0, 0.004, PackedFloat32Array(), func(_q: Vector2) -> float: return 0.012, null, Vector2(0.0, 0.19))
		b.color = KITE_SPAR
		b.add_tube(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.19, 0.012), Vector3(0.0, 0.47, 0.0)]), PackedFloat32Array([0.0085]), 4, false, false)
		b.add_tube(PackedVector3Array([Vector3(-0.128, 0.165, 0.0), Vector3(0.0, 0.175, 0.012), Vector3(0.128, 0.165, 0.0)]), PackedFloat32Array([0.0075]), 4, false, false)
	b.transform = Transform3D.IDENTITY
	b.color = KITE_SPAR
	b.add_tube(PackedVector3Array([Vector3(-0.11, 0.105, -0.02), Vector3(0.0, 0.085, -0.03), Vector3(0.11, 0.105, -0.02)]), PackedFloat32Array([0.018]), 5)
	return b


## 블록바람 왕관(hat): 금빛 띠 + 띠 위에 마름모로 세운 작은 블록 5개(코딩 블록 색) + 앞 −Z로 튀어나온 보석(§7.6 ① 앞 요소 — D2).
## 블록은 앞 가운데를 비워 보석이 보이게(앞 = 각 −90°에서 36°씩 비킨 자리). 높이 ≈ 0.19 m(③)
static func hat_crown() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color("#7A4FD6")                                             # 속 벨벳(위에서 봐도 비어 보이지 않게)
	b.add_ball(Vector3(0.184, 0.075, 0.184), 12, 3, Vector3(0.0, -0.045, 0.0), 0.5)
	b.color = CROWN_BAND
	b.add_lathe(PackedVector2Array([Vector2(0.180, 0.004), Vector2(0.196, 0.004), Vector2(0.200, -0.02), Vector2(0.188, HAT_SKIRT_Y)]), 15)
	b.color = CROWN_BAND.lightened(0.25)
	b.add_lathe(PackedVector2Array([Vector2(0.197, -0.048), Vector2(0.209, -0.058), Vector2(0.197, -0.07)]), 15, Vector3.ZERO, Vector2.ONE, 100.0)
	for k: int in range(5):
		var a: float = -PI * 0.5 + deg_to_rad(36.0) + TAU * float(k) / 5.0
		b.color = BlockStyles.fill_of(CROWN_BLOCKS[k])
		var at := Vector3(cos(a) * 0.178, HAT_BASE_Y + 0.118, sin(a) * 0.178)
		b.transform = Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, PI * 0.25), at)
		b.add_box(Vector3(0.07, 0.078, 0.078), Vector3.ZERO, 0.012)
	b.transform = Transform3D.IDENTITY
	b.color = CROWN_BAND.darkened(0.12)
	b.transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, -0.022, -0.2))
	b.add_lathe(PackedVector2Array([Vector2(0.040, 0.034), Vector2(0.060, 0.010)]), 9)
	b.color = CROWN_GEM
	b.add_cylinder(0.044, 0.0, 0.062, 6, Vector3(0.0, 0.028, 0.0), false, false)
	b.transform = Transform3D.IDENTITY
	return b


## 탱글이 구름 친구(back — 원점 = 등 소켓, 모양은 왼 어깨 위 TANGLY_FLOAT에 떠 있다 · 둥실 움직임은 리그):
## core.rig.tangly 몸과 **같은 구름**(NpcParts.body("tangly") 덩어리 4개 · 같은 씨앗) × TANGLY_SCALE + 앞 눈 2
static func acc_tangly() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var s: float = TANGLY_SCALE
	var base: Vector3 = TANGLY_FLOAT - Vector3(0.0, 0.2 * s, 0.0)    # 구름 몸 원점(바닥) — 가운데 덩어리 중심이 TANGLY_FLOAT
	var cloud := SmoothMeshBuilder.new()
	cloud.color = NpcParts.default_color(&"tangly")
	NpcParts.tangly_cloud(cloud, 8, 5)
	for sx: float in [-1.0, 1.0]:
		var at := Vector3(sx * float(NpcParts.dims(&"tangly")["eye_dx"]), float(NpcParts.dims(&"tangly")["eye_y"]), 0.0)
		cloud.transform = Transform3D(Basis.IDENTITY, Vector3(at.x, at.y, NpcParts.face_z(&"tangly", at.x, at.y) - 0.004))
		BokoParts.eye_shape(cloud, Vector2(0.052, 0.068), 0.0, false)
	cloud.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.145, NpcParts.face_z(&"tangly", 0.0, 0.145) - 0.004))
	cloud.color = LowPolyPalette.BOKO_EYE
	cloud.add_tube(SmoothMeshBuilder.arc(Vector3(0.0, 0.016, 0.0), Vector2(0.036, 0.026), PI * 1.1, PI * 1.9, 4), PackedFloat32Array([0.009]), 3, false, false)
	b.append_transformed(cloud, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), base))
	return b


## 그늘 없는 두 번째 표면 빌더(GLOW_GENERATORS 밖 = null)
static func glow_builder(generator: StringName) -> LowPolyMeshBuilder:
	match generator:
		&"acc_lantern":
			return lantern_glow()
	return null


## 약한 발광 재질(정점 색, 그늘 없음 — 빛 계산 없이 제 색 그대로 = 어두운 별항구에서도 빛나 보인다. 공유 정점 색 재질 밖의 재질 하나)
static func make_glow_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


# ---------------------------------------------------------------- (P5-WB) 부품 도우미 — 숲·우주 생성기 · 액세서리가 쓴다

## 볼록 다각형 판(x-y 평면 점 — 반시계)을 z 두께로: 앞(−Z)·뒤(+Z) 면 + 옆 띠. 현재 변환·색 적용
static func slab(b: LowPolyMeshBuilder, pts: PackedVector2Array, thickness: float) -> void:
	var h: float = thickness * 0.5
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	for q: Vector2 in pts:
		front.append(Vector3(q.x, q.y, -h))
		back.append(Vector3(q.x, q.y, h))
	b.add_fan_facing(front, Vector3.FORWARD)
	b.add_fan_facing(back, Vector3.BACK)
	for i: int in range(pts.size()):
		var j: int = (i + 1) % pts.size()
		var e: Vector2 = pts[j] - pts[i]
		b.add_quad_facing([front[i], front[j], back[j], back[i]], Vector3(e.y, -e.x, 0.0))


## a → c를 잇는 네모 막대(굵기 thick) — 줄·살·다리. 현재 변환 위에 얹는다
static func rod(b: LowPolyMeshBuilder, a: Vector3, c: Vector3, thick: float) -> void:
	var d: Vector3 = c - a
	var length: float = d.length()
	if length < 0.0001:
		return
	var z: Vector3 = d / length
	var up: Vector3 = Vector3.UP if absf(z.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x: Vector3 = up.cross(z).normalized()
	var y: Vector3 = z.cross(x)
	var prev: Transform3D = b.transform
	b.transform = prev * Transform3D(Basis(x, y, z), (a + c) * 0.5)
	b.add_box(Vector3(thick, thick, length))
	b.transform = prev


## 반구(radii, 가운데 c) 표면의 점(꼭대기에서 φ 비율 0~1 · 둘레 각 θ)에 작은 납작한 점(반지름 s)을 표면 법선 쪽으로 붙인다 — 버섯 점
static func spot_on_dome(b: LowPolyMeshBuilder, radii: Vector3, c: Vector3, phi_ratio: float, theta: float, s: float) -> void:
	var phi: float = phi_ratio * PI * 0.5
	var q := Vector3(sin(phi) * cos(theta) * radii.x, cos(phi) * radii.y, sin(phi) * sin(theta) * radii.z)
	var n := Vector3(q.x / (radii.x * radii.x), q.y / (radii.y * radii.y), q.z / (radii.z * radii.z)).normalized()
	var saved: Transform3D = b.transform
	b.transform = saved * Transform3D(Basis(Quaternion(Vector3.UP, n)), c + q - n * 0.008)
	b.add_dome(Vector3(s, s * 0.4, s), 5, 1, Vector3.ZERO, false)
	b.transform = saved


## x-y 평면 톱니바퀴(앞 −Z를 본다): 이 끝 반지름 tip, 뿌리 root, 이 teeth, 두께 thick, 가운데 center(이 하나가 위를 본다). 현재 변환·색 적용
static func gear_xy(b: LowPolyMeshBuilder, tip: float, root: float, teeth: int, thick: float, center: Vector3) -> void:
	var profile := PackedVector2Array()
	var pitch: float = TAU / float(teeth)
	for t: int in range(teeth):
		var a: float = pitch * float(t) + PI * 0.5
		profile.append(Vector2(cos(a - pitch * 0.3), sin(a - pitch * 0.3)) * root)
		profile.append(Vector2(cos(a - pitch * 0.16), sin(a - pitch * 0.16)) * tip)
		profile.append(Vector2(cos(a + pitch * 0.16), sin(a + pitch * 0.16)) * tip)
		profile.append(Vector2(cos(a + pitch * 0.3), sin(a + pitch * 0.3)) * root)
	var hz: float = thick * 0.5
	var n: int = profile.size()
	for i: int in range(n):
		var j: int = (i + 1) % n
		var pa := center + Vector3(profile[i].x, profile[i].y, 0.0)
		var pc := center + Vector3(profile[j].x, profile[j].y, 0.0)
		b.add_triangle_facing(center + Vector3(0.0, 0.0, -hz), pa + Vector3(0.0, 0.0, -hz), pc + Vector3(0.0, 0.0, -hz), Vector3.FORWARD)
		b.add_triangle_facing(center + Vector3(0.0, 0.0, hz), pa + Vector3(0.0, 0.0, hz), pc + Vector3(0.0, 0.0, hz), Vector3.BACK)
		var e: Vector2 = profile[j] - profile[i]
		b.add_quad_facing([pa + Vector3(0.0, 0.0, -hz), pc + Vector3(0.0, 0.0, -hz), pc + Vector3(0.0, 0.0, hz), pa + Vector3(0.0, 0.0, hz)],
				Vector3(e.y, -e.x, 0.0))


# ---------------------------------------------------------------- 부품 도우미(리그 부품 생성기도 쓴다)

## (D-193) 모자 안쪽 끝 높이(머리 소켓 기준) — 몸 꼭대기 속으로 들어가 모자와 머리 사이에 틈이 보이지 않는다
const HAT_SKIRT_Y: float = -0.108


## 매끈한 챙(원점 = 모자 가운데): inner = 안쪽 반지름, side = 옆 · 뒤 반지름, front = 앞(−Z) 반지름. sweep = 앞이 좁게 모이는 정도(클수록 뾰족),
## lift = 앞 끝을 들어 올리는 높이, droop = 가장자리가 내려오는 높이, wave = 옆 물결. 윗면 · 가장자리 · 아랫면을 한 격자로
static func cap_brim(b: SmoothMeshBuilder, inner: float, side: float, front: float, y: float, thick: float, sweep: float, lift: float, droop: float,
		radial: int, wave: float = 0.0) -> void:
	var rows: Array[PackedVector3Array] = []
	for step: Vector2 in [Vector2(0.0, 1.0), Vector2(0.62, 1.0), Vector2(1.0, 0.55), Vector2(0.97, 0.0), Vector2(0.0, 0.0)]:
		var row := PackedVector3Array()
		for i: int in range(radial):
			var a: float = TAU * float(i) / float(radial)                  # 0 = 앞
			var ahead: float = pow(maxf(cos(a), 0.0), sweep)
			var r: float = lerpf(inner, lerpf(side, front, ahead), step.x)
			var h: float = y + thick * step.y - droop * step.x * step.x + lift * ahead * step.x * step.x + wave * sin(a * 4.0) * step.x
			row.append(Vector3(sin(a) * r, h, -cos(a) * r))
		rows.append(row)
	b.add_grid(rows, true, Vector3.ZERO)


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
