class_name BoardSky
extends RefCounted
## (그림 다듬기 — D-193) 퍼즐 판 뒤의 하늘 — 보드 카메라는 **내려다본다**(피치 40 ~ 80°): SceneLook 돔을 그대로 쓰면 화면이 "발아래" 한 색뿐이라,
## 같은 팔레트로 아래쪽에 색이 펼쳐지는 돔을 만든다(화면 위 = 밝은 지평선 빛, 아래로 갈수록 깊은 하늘). 밤하늘 월드는 별이 발아래에도 있다.
## 판 아래 · 둘레에는 큰 구름이 옅게 떠 있다 — 놀이의 구름 발판(희고 작고 판 높이)과 헷갈리지 않게 하늘빛을 많이 섞고 낮고 크게.
## 돔 + 별 + 구름 = 메시 하나 · 그늘 없는 정점 색 재질(SceneLook.sky_material) — draw call 1. 크기 1(판 반지름 = 1 단위)로 만들어 판 크기만큼 늘린다 →
## 같은 월드의 판들이 메시 하나를 함께 쓴다(마지막 팔레트 것만 기억 — 판을 열 때마다 다시 만들지 않는다).

const DOME: float = 26.0                       # 돔 반지름(단위 — 판 반지름의 배수)
const RADIAL: int = 28
const UNIT_MIN: float = 3.4                    # 1 단위의 가장 작은 길이(m) — 아주 작은 판도 구름이 너무 작아지지 않게
## 고도(도) → [위 색(sky_top)에서 지평선 색(sky_bottom)으로 섞는 비율, 밝히기]. 카메라가 보는 곳 = −90 ~ −20
const STOPS: Array = [[-90.0, 0.04, 0.0], [-72.0, 0.10, 0.0], [-58.0, 0.26, 0.03], [-46.0, 0.52, 0.06], [-35.0, 0.80, 0.05], [-22.0, 1.0, 0.0],
		[0.0, 1.0, 0.0], [40.0, 0.3, 0.0], [90.0, 0.0, 0.0]]
const STARS: int = 130
const PUFFS: int = 15
const CLOUD_MIX: float = 0.50                  # 구름에 섞는 하늘빛(낮). 밤 = 더 많이
const CLOUD_MIX_NIGHT: float = 0.72
const CLOUD_MIX_CALM: float = 0.80             # 안개 스테이지 — 옅은 안개 타일과 구름이 섞여 보이지 않게
const LIGHT: Vector3 = Vector3(-0.42, 0.80, 0.42)

static var _mesh: ArrayMesh = null
static var _mesh_key: String = ""


## 판 상자에 맞춘 하늘 노드(그림자 없음). calm = 구름을 아주 옅게(안개 스테이지)
static func make(p: LowPolyPalette, box: AABB, calm: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "BoardSky"
	mi.mesh = mesh_for(p, calm)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	place(mi, box)
	return mi


static func place(mi: MeshInstance3D, box: AABB) -> void:
	var unit: float = maxf(UNIT_MIN, Vector2(box.size.x, box.size.z).length() * 0.5)
	mi.transform = Transform3D(Basis.from_scale(Vector3.ONE * unit), Vector3(box.get_center().x, 0.0, box.get_center().z))


static func mesh_for(p: LowPolyPalette, calm: bool = false) -> ArrayMesh:
	var key: String = "%s%s%s%s%s" % [p.sky_top.to_html(), p.sky_bottom.to_html(), p.accent.to_html(), p.fog.to_html(), calm]
	if _mesh == null or _mesh_key != key:
		_mesh = _build(p, calm)
		_mesh_key = key
	return _mesh


## 그 고도의 하늘색
static func color_at(p: LowPolyPalette, elevation_deg: float) -> Color:
	for i: int in range(1, STOPS.size()):
		if elevation_deg <= float(STOPS[i][0]):
			var t: float = inverse_lerp(float(STOPS[i - 1][0]), float(STOPS[i][0]), elevation_deg)
			return _stop_color(p, STOPS[i - 1]).lerp(_stop_color(p, STOPS[i]), t)
	return _stop_color(p, STOPS[-1])


static func _stop_color(p: LowPolyPalette, stop: Array) -> Color:
	var t: float = stop[1]
	var c: Color = p.sky_top.lerp(p.sky_bottom, t).lightened(float(stop[2]) + 0.30 * t * (1.0 - t))      # 파랑 ↔ 살구가 만나는 곳이 잿빛이 되지 않게 가운데를 밝힌다
	return c.darkened(0.10 * (1.0 - float(stop[1]))) if SceneLook.is_night(p) else c


static func _build(p: LowPolyPalette, calm: bool) -> ArrayMesh:
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	for r: int in range(STOPS.size() - 1):
		var a: float = deg_to_rad(float(STOPS[r][0]))
		var b: float = deg_to_rad(float(STOPS[r + 1][0]))
		var ca: Color = _stop_color(p, STOPS[r])
		var cb: Color = _stop_color(p, STOPS[r + 1])
		for i: int in range(RADIAL):
			var t0: float = TAU * float(i) / float(RADIAL)
			var t1: float = TAU * float(i + 1) / float(RADIAL)
			var a0: Vector3 = _on_dome(a, t0)
			var a1: Vector3 = _on_dome(a, t1)
			var b0: Vector3 = _on_dome(b, t0)
			var b1: Vector3 = _on_dome(b, t1)
			pos.append_array(PackedVector3Array([a0, b0, a1, a1, b0, b1]))
			col.append_array(PackedColorArray([ca, cb, ca, ca, cb, cb]))
	if SceneLook.is_night(p):
		_stars(pos, col, p)
	_clouds(pos, col, p, CLOUD_MIX_CALM if calm else (CLOUD_MIX_NIGHT if SceneLook.is_night(p) else CLOUD_MIX))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_COLOR] = col
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, SceneLook.sky_material())
	return mesh


static func _on_dome(lat: float, ang: float) -> Vector3:
	return Vector3(cos(lat) * cos(ang), sin(lat), cos(lat) * sin(ang)) * DOME


## 별: 발아래까지 흩어진 작은 마름모(크기 셋) — 앞뒤 두 면
static func _stars(pos: PackedVector3Array, col: PackedColorArray, p: LowPolyPalette) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7331
	for s: int in range(STARS):
		var lat: float = asin(rng.randf_range(-1.0, -0.2))
		var dir: Vector3 = _on_dome(lat, rng.randf() * TAU) / DOME
		var side: Vector3 = (Vector3.RIGHT if absf(dir.y) > 0.95 else Vector3.UP.cross(dir)).normalized()
		var up: Vector3 = dir.cross(side)
		var w: float = DOME * 0.97 * [0.0020, 0.0032, 0.0056][0 if s % 7 > 2 else (1 if s % 7 > 0 else 2)]
		var c: Color = Color("#FFF6DC") if s % 4 != 0 else p.accent.lightened(0.45)
		c = c.lerp(color_at(p, rad_to_deg(lat)), 0.25)
		var at: Vector3 = dir * DOME * 0.97
		var q: Array[Vector3] = [at + side * w, at + up * w * 1.35, at - side * w, at - up * w * 1.35]
		pos.append_array(PackedVector3Array([q[0], q[1], q[2], q[0], q[2], q[3], q[0], q[2], q[1], q[0], q[3], q[2]]))
		for _k: int in range(12):
			col.append(c)


## 구름: 판 아래 두 겹으로 흩어진 뭉치 — 위에서 보는 것이라 봉우리(위 반쪽)만 만든다. 명암은 색에 굽고 하늘빛을 섞는다
static func _clouds(pos: PackedVector3Array, col: PackedColorArray, p: LowPolyPalette, mix: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5150
	for k: int in range(PUFFS):
		var f: float = (float(k) + 0.5) / float(PUFFS)
		var ang: float = float(k) * 2.399963 + 0.6
		var r: float = sqrt(lerpf(0.10, 4.6, f))
		var level: float = -1.75 - 0.75 * rng.randf()
		var size: float = lerpf(0.42, 0.78, rng.randf()) * (0.75 + 0.2 * r)
		var center := Vector3(cos(ang) * r, level, sin(ang) * r)
		var turn: float = rng.randf_range(-0.5, 0.5)
		var sky: Color = color_at(p, -62.0).lerp(p.sky_bottom, 0.35 if mix < CLOUD_MIX_CALM else 0.16)
		for lobe: int in range(4):
			var u: float = float(lobe) / 3.0 * 2.0 - 1.0
			var hump: float = 1.0 - u * u * 0.42
			var rad: float = size * 0.56 * hump * rng.randf_range(0.86, 1.12)
			var at: Vector3 = center + Vector3(u * size * 0.66, 0.0, rng.randf_range(-0.16, 0.16) * size).rotated(Vector3.UP, turn)
			_dome_lobe(pos, col, at, Vector3(rad * 1.1, rad * 0.62, rad * 0.95), p.cloud(), sky, mix, rng)


static func _dome_lobe(pos: PackedVector3Array, col: PackedColorArray, at: Vector3, radii: Vector3, white: Color, sky: Color, mix: float,
		rng: RandomNumberGenerator) -> void:
	const N: int = 9
	var rows: Array[PackedVector3Array] = []
	for r: int in range(3):
		var phi: float = [0.42, 0.98, PI * 0.5][r]
		var row := PackedVector3Array()
		for i: int in range(N):
			var t: float = TAU * (float(i) + 0.5 * float(r % 2)) / float(N)
			var k: float = 1.0 + rng.randf_range(-0.05, 0.05)
			row.append(at + Vector3(sin(phi) * cos(t) * radii.x * k, cos(phi) * radii.y, sin(phi) * sin(t) * radii.z * k))
		rows.append(row)
	var top: Vector3 = at + Vector3(0.0, radii.y, 0.0)
	var light: Vector3 = LIGHT.normalized()
	for i: int in range(N):
		var j: int = (i + 1) % N
		var tris: Array = [[top, rows[0][i], rows[0][j]], [rows[0][i], rows[1][i], rows[0][j]], [rows[0][j], rows[1][i], rows[1][j]],
				[rows[1][i], rows[2][i], rows[1][j]], [rows[1][j], rows[2][i], rows[2][j]]]
		for q: Array in tris:
			var n: Vector3 = ((q[2] as Vector3) - (q[0] as Vector3)).cross((q[1] as Vector3) - (q[0] as Vector3)).normalized()
			if n.y < 0.0:
				n = -n
			var lit: Color = white.lerp(sky, clampf(0.62 - 0.62 * n.dot(light), 0.0, 1.0))
			for v: Vector3 in (q as Array):
				var low: float = 1.0 - clampf((v.y - at.y) / radii.y, 0.0, 1.0)              # 밑동으로 갈수록 하늘에 스며든다
				pos.append(v)
				col.append(lit.lerp(sky, clampf(mix + low * low * (1.0 - mix), 0.0, 1.0)))
