class_name CanvasBatch
extends RefCounted
## 2D 그림 묶음(P3-J2 — Queen D-067 K-Q3 창 프레임 회귀): 작은 원·고리·호·선·삼각형을 **삼각형 목록 하나**에 모아 그리기 명령 하나로 그린다.
## Compatibility 렌더러는 다각형 명령(draw_circle·draw_arc·draw_colored_polygon — 엔진이 다각형으로 바꾼다)마다 draw call 하나라서, 발자국·구름 박자
## 구슬·레일 점처럼 작은 모양을 수백 번 그리면 draw call이 수백 개가 된다(측정 기록 2026-12-08_M4-DEV_P3_frame_regression — 실행 중 +475).
## 모양 = 원점 기준 삼각형 **틀**(disc·band·dashed — 반지름·두께·각도별로 한 번 만들어 캐시)을 put()으로 옮겨 붙인다(점마다 GDScript 반복 없이
## Transform2D × PackedVector2Array 엔진 연산). 틀은 반복문 밖에서 한 번 얻어 쓴다(키 문자열 만들기도 반복마다 하지 않게).
## 가장자리 부드럽게(aa) = 엔진 antialiased 선과 같은 방식 — 띠 양쪽에 FEATHER px 동안 투명으로 가는 가장자리.
## 그리는 순서 = 넣은 순서(한 명령 안 삼각형은 넣은 차례대로 겹친다). 글·텍스처는 이 묶음 밖에서 그린다(부르는 쪽이 층 순서를 정함).
## 쓰는 곳: OverlayMarks(발자국 번호·구름 박자 구슬·4상태·힌트 별빛·실패 고리) · BlockView.RailList 레일 점.

const FEATHER: float = 1.0
const CACHE_MAX: int = 256

var points: PackedVector2Array = PackedVector2Array()
var colors: PackedColorArray = PackedColorArray()

static var _tpl: Dictionary = {}       # 틀 키 → 틀 [PackedVector2Array 점, PackedFloat32Array 알파(점마다 0~1), Dictionary 색 → PackedColorArray]


func clear() -> void:
	points.clear()
	colors.clear()


func is_empty() -> bool:
	return points.is_empty()


## 모은 삼각형을 ci의 그리기 명령 하나로(ci._draw() 안에서 부른다) 내고 비운다. 비었으면 아무것도 하지 않는다
func draw_into(ci: CanvasItem) -> void:
	if points.is_empty():
		return
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), PackedInt32Array(), points, colors)
	clear()


## 틀을 c로 옮겨 color로 붙인다(틀 = disc · band · dashed)
func put(tpl: Array, c: Vector2, color: Color) -> void:
	points.append_array(Transform2D(0.0, c) * (tpl[0] as PackedVector2Array))
	var by_color: Dictionary = tpl[2]
	var cols: Variant = by_color.get(color, null)
	if cols == null:
		var alpha: PackedFloat32Array = tpl[1]
		var built := PackedColorArray()
		built.resize(alpha.size())
		for i: int in range(alpha.size()):
			built[i] = Color(color, color.a * alpha[i])
		if by_color.size() > 32:
			by_color.clear()
		by_color[color] = built
		cols = built
	colors.append_array(cols as PackedColorArray)


## 굵은 선분(draw_line(a, b, color, width, aa)와 같은 모양 — 끝은 자름)
func line(a: Vector2, b: Vector2, color: Color, width: float, aa: bool = true) -> void:
	var d: Vector2 = b - a
	if d.length_squared() < 0.0001:
		return
	var n: Vector2 = d.normalized().orthogonal()
	var h: float = width * 0.5
	if not aa:
		_quad(a + n * h, b + n * h, b - n * h, a - n * h, color, color, color, color)
		return
	var clear_c := Color(color, 0.0)
	var f: float = h + FEATHER
	_quad(a + n * f, b + n * f, b + n * h, a + n * h, clear_c, clear_c, color, color)
	_quad(a + n * h, b + n * h, b - n * h, a - n * h, color, color, color, color)
	_quad(a - n * h, b - n * h, b - n * f, a - n * f, color, color, clear_c, clear_c)


## 볼록 다각형·별 모양(center에서 모든 꼭짓점이 보이는 모양) — center에서 부채꼴로(draw_colored_polygon과 같은 채움)
func fan(center: Vector2, outline: PackedVector2Array, color: Color) -> void:
	var n: int = outline.size()
	for i: int in range(n):
		triangle(center, outline[i], outline[(i + 1) % n], color)


## 볼록 다각형을 바깥으로 grow px 키워 채우고 가장자리를 FEATHER px 동안 투명으로 — 꼭짓점을 이웃끼리 나눠 쓰므로 이음매가 없다(테두리 = 큰 것을 먼저, 속을 그 위에)
func soft_fan(center: Vector2, outline: PackedVector2Array, color: Color, grow: float = 0.0) -> void:
	var n: int = outline.size()
	var edge := PackedVector2Array()
	var fade := PackedVector2Array()
	for i: int in range(n):
		var a: Vector2 = (outline[i] - outline[(i + n - 1) % n]).normalized().orthogonal()
		var b: Vector2 = (outline[(i + 1) % n] - outline[i]).normalized().orthogonal()
		var out: Vector2 = (a + b).normalized()
		out *= signf(out.dot(outline[i] - center)) / maxf(out.dot(b), 0.5)
		edge.append(outline[i] + out * grow)
		fade.append(outline[i] + out * (grow + FEATHER))
	var none := Color(color, 0.0)
	for i: int in range(n):
		var j: int = (i + 1) % n
		triangle(center, edge[i], edge[j], color)
		_quad(edge[i], fade[i], fade[j], edge[j], color, none, none, color)


## 닫힌 꺾은선(draw_polyline(닫힌 점들, color, width, aa)와 같은 테두리 — 이음매는 선분 끝을 맞댄다)
func closed_outline(outline: PackedVector2Array, color: Color, width: float, aa: bool = true) -> void:
	var n: int = outline.size()
	for i: int in range(n):
		line(outline[i], outline[(i + 1) % n], color, width, aa)


## 삼각형 하나
func triangle(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	points.append_array(PackedVector2Array([a, b, c]))
	colors.append_array(PackedColorArray([color, color, color]))


# ------------------------------------------------------------------ 틀(원점 기준 — 캐시)

## 꽉 찬 원(draw_circle과 같은 모양)
static func disc(r: float, segments: int = 32, aa: bool = false) -> Array:
	var key: String = "c|%.2f|%d|%s" % [r, segments, aa]
	var t: Variant = _tpl.get(key, null)
	if t == null:
		t = _remember(key, _make_disc(r, segments, aa))
	return t


## 호 띠(draw_arc(c, r, a0, a1, point_count, color, width, aa)와 같은 모양 — 반지름 r 가운데, 두께 width). point_count = 점 수(구간 = 점 − 1)
static func band(r: float, a0: float, a1: float, point_count: int, width: float, aa: bool = true) -> Array:
	var key: String = "a|%.2f|%.4f|%.4f|%d|%.2f|%s" % [r, a0, a1, point_count, width, aa]
	var t: Variant = _tpl.get(key, null)
	if t == null:
		t = _remember(key, _make_band(r, a0, a1, point_count, width, aa))
	return t


## 점선 원(한 바퀴를 parts칸으로 나눠 짝수 칸만 — 칸마다 draw_arc(…, point_count, …)와 같은 호)
static func dashed(r: float, parts: int, point_count: int, width: float, aa: bool = true) -> Array:
	var key: String = "d|%.2f|%d|%d|%.2f|%s" % [r, parts, point_count, width, aa]
	var t: Variant = _tpl.get(key, null)
	if t == null:
		var pts := PackedVector2Array()
		var al := PackedFloat32Array()
		for i: int in range(parts):
			if i % 2 == 0:
				var one: Array = _make_band(r, TAU * float(i) / float(parts), TAU * float(i + 1) / float(parts), point_count, width, aa)
				pts.append_array(one[0] as PackedVector2Array)
				al.append_array(one[1] as PackedFloat32Array)
		t = _remember(key, [pts, al])
	return t


# ------------------------------------------------------------------ 내부

static func _remember(key: String, geo: Array) -> Array:
	if _tpl.size() > CACHE_MAX:
		_tpl.clear()
	var t: Array = [geo[0], geo[1], {}]
	_tpl[key] = t
	return t


func _quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, ca: Color, cb: Color, cc: Color, cd: Color) -> void:
	points.append_array(PackedVector2Array([a, b, c, a, c, d]))
	colors.append_array(PackedColorArray([ca, cb, cc, ca, cc, cd]))


static func _make_disc(r: float, segments: int, aa: bool) -> Array:
	var pts := PackedVector2Array()
	var al := PackedFloat32Array()
	var n: int = maxi(3, segments)
	for i: int in range(n):
		var u: Vector2 = Vector2.from_angle(TAU * float(i) / float(n))
		var v: Vector2 = Vector2.from_angle(TAU * float(i + 1) / float(n))
		pts.append_array(PackedVector2Array([Vector2.ZERO, u * r, v * r]))
		al.append_array(PackedFloat32Array([1.0, 1.0, 1.0]))
		if aa:
			var f: float = r + FEATHER
			pts.append_array(PackedVector2Array([u * r, u * f, v * f, u * r, v * f, v * r]))
			al.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0, 0.0, 1.0]))
	return [pts, al]


static func _make_band(r: float, a0: float, a1: float, point_count: int, width: float, aa: bool) -> Array:
	var pts := PackedVector2Array()
	var al := PackedFloat32Array()
	var n: int = maxi(1, point_count - 1)
	var h: float = width * 0.5
	var radii: PackedFloat32Array = PackedFloat32Array([r - h - FEATHER, r - h, r + h, r + h + FEATHER]) if aa \
			else PackedFloat32Array([r - h, r + h])
	var alphas: PackedFloat32Array = PackedFloat32Array([0.0, 1.0, 1.0, 0.0]) if aa else PackedFloat32Array([1.0, 1.0])
	for i: int in range(n):
		var u: Vector2 = Vector2.from_angle(lerpf(a0, a1, float(i) / float(n)))
		var v: Vector2 = Vector2.from_angle(lerpf(a0, a1, float(i + 1) / float(n)))
		for k: int in range(radii.size() - 1):
			var ri: float = maxf(0.0, radii[k])
			var ro: float = maxf(0.0, radii[k + 1])
			pts.append_array(PackedVector2Array([u * ri, u * ro, v * ro, u * ri, v * ro, v * ri]))
			al.append_array(PackedFloat32Array([alphas[k], alphas[k + 1], alphas[k + 1], alphas[k], alphas[k + 1], alphas[k]]))
	return [pts, al]
