class_name SceneLook
extends RefCounted
## 3D 장면의 빛과 하늘을 한곳에서(그림 다듬기 — D-193). 허브 · 퍼즐 · 메뉴 · 월드맵 · 스튜디오가 같은 값을 쓴다 — 화면마다 색이 달라지지 않게.
##   · 빛 = 따뜻한 해 하나 + 하늘빛 주변광(그늘이 회색이 아니라 푸르게). 그림자는 여기서 켜지 않는다(QualityPresets — PERFORMANCE_PLAN 5.4절).
##   · 하늘 = **정점 색 돔 메시 하나**(안쪽을 보는 구, 그늘 없는 재질): 하늘 셰이더 · 후처리 · 텍스처를 쓰지 않는다. 천정 → 지평선 → 구름바다 아래까지
##     월드 팔레트 네 색(sky_top · sky_bottom · fog)에서 계산한다. 밤하늘 월드(천정이 어두움)는 별을 함께 넣는다.
##   · 구름바다 = 섬 아래와 둘레에 깔린 큰 구름 덩어리(메시 하나 — draw call 1). 섬이 "하늘에 떠 있음"을 보여 준다.
## 모두 결정적(같은 팔레트 = 같은 메시). 색은 Compatibility에서 맞췄다(GAME_DESIGN 9.3절).

const SUN_COLOR: Color = Color("#FFF0D6")
const SUN_ENERGY: float = 0.86
const SUN_DIRECTION: Vector3 = Vector3(0.52, -0.74, -0.42)     # 카메라(남쪽)에서 볼 때 왼쪽 뒤 위에서 — 보이는 면에 명암이 갈린다
const AMBIENT_ENERGY: float = 0.60
const AMBIENT_SKY: float = 0.42                                 # 주변광에 하늘색을 섞는 비율
const NIGHT_AMBIENT: float = 0.5                                # 밤하늘 월드는 그 비율을 이만큼만
const DOME_RADIUS: float = 170.0
const DOME_RADIAL: int = 32
const NIGHT_LUMINANCE: float = 0.34                             # 천정이 이보다 어두우면 밤하늘(별)
const STARS: int = 150
## 돔 고도(도) → [색 역할 a, 색 역할 b, 섞기]. 아래 → 위
const SKY_STOPS: Array = [[-90.0, &"deep"], [-34.0, &"deep"], [-12.0, &"haze"], [0.0, &"horizon"], [9.0, &"low"], [26.0, &"mid"], [52.0, &"top"], [90.0, &"zenith"]]


static var _clear_backdrop: CanvasItemMaterial = null


## 투명 바탕(transparent_bg) 3D 그림을 화면에 얹는 재질: 그 그림의 색은 이미 알파가 곱해져 있다 — 그냥 얹으면 한 번 더 곱해져 유리(우주 헬멧)가 잿빛 공이 되고
## 다듬은 가장자리가 어두워진다. 엔진의 캔버스 재질 하나를 모두가 함께 쓴다
static func clear_backdrop_material() -> CanvasItemMaterial:
	if _clear_backdrop == null:
		_clear_backdrop = CanvasItemMaterial.new()
		_clear_backdrop.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	return _clear_backdrop


## 팔레트 → 하늘 색 표
static func sky_colors(p: LowPolyPalette) -> Dictionary:
	var night: bool = is_night(p)
	return {
		&"zenith": p.sky_top.darkened(0.16 if not night else 0.42), &"top": p.sky_top.darkened(0.02 if not night else 0.22),
		&"mid": p.sky_top.lerp(p.sky_bottom, 0.34), &"low": p.sky_top.lerp(p.sky_bottom, 0.78),
		&"horizon": p.sky_bottom, &"haze": p.fog.lerp(p.sky_bottom, 0.4), &"deep": p.fog.lerp(p.sky_top, 0.5),
	}


static func is_night(p: LowPolyPalette) -> bool:
	return p.sky_top.get_luminance() < NIGHT_LUMINANCE and p.sky_top.b > p.sky_top.g * 1.6


## 배경 단색(돔이 없는 작은 그림 · 돔 뒤 바탕)
static func flat_sky(p: LowPolyPalette) -> Color:
	return p.sky_top.lerp(p.sky_bottom, 0.5)


## 섬 뿌리 맨 아래에 곱하는 색(하늘빛 그늘 — 아래가 하늘로 스며든다)
static func root_shade(p: LowPolyPalette) -> Color:
	return Color(0.62, 0.66, 0.86).lerp(p.sky_top.lightened(0.2), 0.35)


static func ambient_color(p: LowPolyPalette) -> Color:
	var night: float = NIGHT_AMBIENT if is_night(p) else 1.0      # 밤하늘의 짙은 보라를 그대로 섞으면 그늘 · 얼굴 · 바닥 그림자가 모두 라벤더가 된다(7.6절 규칙 ②)
	var base: Color = Color.WHITE.lerp(p.sky_bottom, 0.35 * night)
	return base.lerp(Color(p.sky_top.r, p.sky_top.g, p.sky_top.b).lightened(0.45), AMBIENT_SKY * night)


static func make_environment(p: LowPolyPalette, background: Color) -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = background
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = ambient_color(p)
	e.ambient_light_energy = AMBIENT_ENERGY
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	return e


static func make_sun() -> DirectionalLight3D:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = SUN_COLOR
	sun.light_energy = SUN_ENERGY
	sun.basis = Basis.looking_at(SUN_DIRECTION, Vector3.UP)
	sun.shadow_enabled = false     # 저장 · 생성 기본 = low 정책(PERFORMANCE_PLAN 5.4절 SH-1)
	sun.add_to_group(QualityPresets.SUN_GROUP)
	return sun


## 그늘 없는 정점 색 재질(하늘 돔 · 별). 안쪽 면만 그린다
static func sky_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true
	m.disable_receive_shadows = true
	return m


## 하늘 돔(원점 가운데). radius를 줄이면 가까운 카메라 far에 맞출 수 있다
static func make_dome(p: LowPolyPalette, radius: float = DOME_RADIUS) -> MeshInstance3D:
	var colors: Dictionary = sky_colors(p)
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()
	var rows: int = SKY_STOPS.size()
	for r: int in range(rows):
		var stop: Array = SKY_STOPS[r]
		var lat: float = deg_to_rad(float(stop[0]))
		for i: int in range(DOME_RADIAL):
			var ang: float = TAU * float(i) / float(DOME_RADIAL)
			pos.append(Vector3(cos(lat) * cos(ang), sin(lat), cos(lat) * sin(ang)) * radius)
			col.append(colors[stop[1]])
	for r: int in range(rows - 1):
		for i: int in range(DOME_RADIAL):
			var j: int = (i + 1) % DOME_RADIAL
			var a: int = r * DOME_RADIAL + i
			var b: int = r * DOME_RADIAL + j
			var c: int = (r + 1) * DOME_RADIAL + i
			var d: int = (r + 1) * DOME_RADIAL + j
			idx.append_array(PackedInt32Array([a, c, b, b, c, d]))
	if is_night(p):
		_add_stars(pos, col, idx, radius * 0.985, p)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, sky_material())
	var mi := MeshInstance3D.new()
	mi.name = "SkyDome"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 0.0
	return mi


## 별 = 작은 마름모(고도 8도 위). 크기 · 밝기 셋
static func _add_stars(pos: PackedVector3Array, col: PackedColorArray, idx: PackedInt32Array, radius: float, p: LowPolyPalette) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4177
	for s: int in range(STARS):
		var lat: float = asin(rng.randf_range(0.12, 0.98))
		var ang: float = rng.randf_range(0.0, TAU)
		var dir := Vector3(cos(lat) * cos(ang), sin(lat), cos(lat) * sin(ang))
		var side: Vector3 = Vector3.UP.cross(dir).normalized()
		var up: Vector3 = dir.cross(side)
		var w: float = radius * [0.0022, 0.0034, 0.0056][0 if s % 7 > 2 else (1 if s % 7 > 0 else 2)]
		var c: Color = Color("#FFF6DC") if s % 4 != 0 else p.accent.lightened(0.45)
		var at: int = pos.size()
		for q: Vector3 in [side * w, up * w * 1.3, -side * w, -up * w * 1.3]:
			pos.append(dir * radius + q)
			col.append(c)
		idx.append_array(PackedInt32Array([at, at + 1, at + 2, at, at + 2, at + 3, at, at + 2, at + 1, at, at + 3, at + 2]))


## 구름바다: 안쪽 반지름 inner ~ outer 고리에 큰 구름을 깐다(가운데 y = level). 메시 하나
static func make_cloud_sea(p: LowPolyPalette, inner: float, outer: float, level: float, puffs: int, material: Material) -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9091
	var b := LowPolyMeshBuilder.new()
	for k: int in range(puffs):
		var f: float = (float(k) + 0.5) / float(puffs)
		var ang: float = float(k) * 2.399963 + rng.randf_range(-0.2, 0.2)       # 황금각 — 고르게 흩어진다
		var r: float = sqrt(lerpf(inner * inner, outer * outer, f))
		var size: float = lerpf(5.0, 12.0, f) * rng.randf_range(0.8, 1.25)
		LowPolySky.puff_cluster(b, p, Vector3(cos(ang) * r, level + rng.randf_range(-1.6, 1.6), sin(ang) * r), size, rng, 3)
	var mi := MeshInstance3D.new()
	mi.name = "CloudSea"
	mi.mesh = b.commit(material)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
