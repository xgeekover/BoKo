class_name BrandLogo
extends Label
## BoKo 로고 글자(그림 다듬기 — D-193): 제품 이름 글(`core.brand.name` — ko 「보코」 · en 「BoKo」)을 장난감 블록처럼 두껍게 그린다 —
## 글자마다 다른 브랜드 색 · 살짝 기울임 · 남색 테두리와 아래쪽 두께 · 흰 안쪽 테 · 윗면 볕. 첫 글자에는 보코의 노란 탐험 모자.
## **글은 진짜 Label이다**: 문장 · 번역 · 크기 재기는 Label이 하고(읽어 주기 · 시험은 그대로 글을 본다), 원래 글자만 투명하게 두고 그 위에 덧그린다.
## 글꼴 = 테마 제목 글꼴(Jua). 그림 파일 없음. 폭이 모자라면 글자를 줄인다(긴 의사 로캘). 고대비 = 테두리를 검정으로.

const NAVY := Color("#1B2C5C")
const NAVY_SIDE := Color("#2C4488")
const SHADOW := Color(0.07, 0.16, 0.34, 0.20)
const COLORS: Array[Color] = [LowPolyPalette.BOKO_BODY, Color("#FFC83D"), Color("#4FA8FF"), Color("#3DDC84")]
const TILTS: Array[float] = [-0.075, 0.055, -0.045, 0.070]
const LIFTS: Array[float] = [0.0, 0.055, -0.015, 0.040]     # 글자 크기 비율(+ = 위로)
const TRACK: float = 0.035                                  # 글자 사이(글자 크기 비율)
const PAD: float = 0.16                                     # 테두리 · 두께가 넘치는 몫(글자 크기 비율)
const DEPTH: float = 0.105                                  # 아래쪽 두께
const GLYPH_KEEP_BELOW: int = 96                             # 이보다 작은 글자 그림은 다른 화면도 쓴다
const HAT_ROOM: float = 0.20                                # 모자가 서는 위쪽 자리

var letter_px: int = 132: set = set_letter_px
var max_width: float = 0.0: set = set_max_width           # 0 = 제한 없음. 글이 더 길면(의사 로캘) 이 폭에 맞춰 글자를 줄인다
var _shine: Control = null


func _init() -> void:
	text = "core.brand.name"
	name = "BrandName"
	theme_type_variation = &"DisplayLabel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_color_override(&"font_color", Color(1.0, 1.0, 1.0, 0.0))
	add_theme_font_size_override(&"font_size", 22)               # 숨긴 원래 글 — 배치 크기는 아래 _measure가 정한다
	_shine = Control.new()
	_shine.name = "Shine"
	_shine.clip_contents = true
	_shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shine.draw.connect(_draw_shine)
	add_child(_shine)


func set_letter_px(v: int) -> void:
	letter_px = maxi(24, v)
	_measure()


func set_max_width(v: float) -> void:
	max_width = v
	_measure()


## 지금 폭에 맞춘 글자 크기(화면 폭이 좁거나 글이 길면 letter_px보다 작다)
func shown_px() -> int:
	var want: float = _run_width(letter_px) + letter_px * PAD * 2.0
	return letter_px if want <= size.x + 1.0 or size.x <= 0.0 else maxi(24, int(float(letter_px) * size.x / want))


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
		_measure()
	elif what == NOTIFICATION_RESIZED:
		_place_shine()
	elif what == NOTIFICATION_EXIT_TREE:
		_forget_glyphs()


## 큰 글자 그림(테두리 굵기마다 한 장, 장마다 수 MB)을 글꼴에서 지운다 — 로고가 화면을 떠나면 다시 쓰이지 않는다
func _forget_glyphs() -> void:
	var f: Font = _font()
	while f is FontVariation:
		f = (f as FontVariation).base_font
	var file: FontFile = f as FontFile
	if file == null:
		return
	for used: Vector2i in file.get_size_cache_list(0):
		if used.x >= GLYPH_KEEP_BELOW:
			file.remove_size_cache(0, used)


func _measure() -> void:
	if not is_inside_tree():
		return
	var want: float = ceilf(_run_width(letter_px) + float(letter_px) * PAD * 2.0)
	custom_minimum_size = Vector2(minf(want, max_width) if max_width > 0.0 else want, ceilf(float(letter_px) * (1.0 + HAT_ROOM + DEPTH)))
	_place_shine()
	queue_redraw()


func _shown() -> String:
	return atr(text)


func _font() -> Font:
	return get_theme_font(&"font")


func _run_width(px: int) -> float:
	var f: Font = _font()
	var w: float = 0.0
	var s: String = _shown()
	for i: int in range(s.length()):
		w += f.get_char_size(s.unicode_at(i), px).x + float(px) * TRACK
	return w - float(px) * TRACK


## 글자마다 {글자 코드, 바닥줄 왼쪽 자리(글자 가운데 기준 회전), 기울기, 색}
func _letters() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var f: Font = _font()
	var s: String = _shown()
	var px: int = shown_px()
	var x: float = (size.x - _run_width(px)) * 0.5
	var base: float = float(px) * (HAT_ROOM + 0.86)
	for i: int in range(s.length()):
		var w: float = f.get_char_size(s.unicode_at(i), px).x
		out.append({"c": s.unicode_at(i), "at": Vector2(x + w * 0.5, base - LIFTS[i % LIFTS.size()] * float(px) * 0.6), "w": w, "tilt": TILTS[i % TILTS.size()],
				"color": COLORS[i % COLORS.size()]})
		x += w + float(px) * TRACK
	return out


func _draw() -> void:
	var f: Font = _font()
	if f == null or _shown().is_empty():
		return
	var ci: RID = get_canvas_item()
	var px: int = shown_px()
	var u: float = float(px)
	var list: Array[Dictionary] = _letters()
	var navy: Color = Color.BLACK if BlockView.is_high_contrast(self) else NAVY
	var rim: int = maxi(4, int(u * 0.20))
	var steps: int = maxi(3, int(u * DEPTH / 2.0))
	for l: Dictionary in list:                                         # 그림자
		_glyph(ci, f, px, l, Vector2(0.0, u * (DEPTH + 0.07)), SHADOW, rim)
	for k: int in range(steps, -1, -1):                                # 남색 테 + 두께
		for l: Dictionary in list:
			_glyph(ci, f, px, l, Vector2(0.0, u * DEPTH * float(k) / float(steps)), navy, rim)
	for k: int in range(steps, 0, -1):                                 # 옆면(글자 색을 어둡게)
		for l: Dictionary in list:
			_glyph(ci, f, px, l, Vector2(0.0, u * DEPTH * 0.72 * float(k) / float(steps)), (l["color"] as Color).darkened(0.34), maxi(2, int(u * 0.075)))
	for l: Dictionary in list:
		_glyph(ci, f, px, l, Vector2.ZERO, UiTokens.PAPER, maxi(2, int(u * 0.075)))
	for l: Dictionary in list:
		_glyph(ci, f, px, l, Vector2.ZERO, l["color"], maxi(1, int(u * 0.022)))
	draw_set_transform(Vector2.ZERO)
	_draw_hat(list, u, navy)
	_shine.queue_redraw()


## 글자 하나(테두리 outline px 포함) — 제 가운데를 축으로 기울인다
func _glyph(ci: RID, f: Font, px: int, l: Dictionary, shift: Vector2, color: Color, outline: int, on: CanvasItem = self) -> void:
	on.draw_set_transform((l["at"] as Vector2) + shift, float(l["tilt"]))
	var at := Vector2(-float(l["w"]) * 0.5, 0.0)
	if outline > 0:
		f.draw_char_outline(ci, at, int(l["c"]), px, outline, color)
	f.draw_char(ci, at, int(l["c"]), px, color)


## 윗면 볕 = 글자 위쪽 절반만 밝은 색으로 한 번 더(자르는 칸 _shine 안)
func _place_shine() -> void:
	if _shine == null:
		return
	var u: float = float(shown_px()) if is_inside_tree() else float(letter_px)
	_shine.position = Vector2.ZERO
	_shine.size = Vector2(size.x, u * (HAT_ROOM + 0.44))
	_shine.queue_redraw()


func _draw_shine() -> void:
	var f: Font = _font()
	if f == null or not is_inside_tree():
		return
	for l: Dictionary in _letters():
		_glyph(_shine.get_canvas_item(), f, shown_px(), l, Vector2.ZERO, (l["color"] as Color).lerp(Color.WHITE, 0.30), 0, _shine)
	_shine.draw_set_transform(Vector2.ZERO)


## 보코의 노란 모자 — 첫 글자 왼쪽 위에 비스듬히
func _draw_hat(list: Array[Dictionary], u: float, navy: Color) -> void:
	if list.is_empty():
		return
	var first: Dictionary = list[0]
	draw_set_transform((first["at"] as Vector2) + Vector2(-float(first["w"]) * 0.27, -u * 0.735), -0.20, Vector2.ONE * u * 0.01)
	var brim: PackedVector2Array = _ellipse(Vector2(0.0, 0.0), Vector2(25.0, 6.2))
	var dome := PackedVector2Array()
	for k: int in range(17):
		var a: float = PI + PI * float(k) / 16.0
		dome.append(Vector2(cos(a) * 15.5, sin(a) * 15.0 - 1.5))
	_blob(dome, LowPolyPalette.BOKO_HAT, navy, 4.2)
	_blob(brim, LowPolyPalette.BOKO_BRIM, navy, 4.2)
	draw_colored_polygon(brim, LowPolyPalette.BOKO_BRIM)
	draw_colored_polygon(dome, LowPolyPalette.BOKO_HAT)
	draw_colored_polygon(_ellipse(Vector2(-5.0, -10.5), Vector2(5.0, 2.6)), Color(1.0, 1.0, 1.0, 0.55))
	draw_line(Vector2(0.0, -16.5), Vector2(2.5, -24.0), navy, 2.6, true)
	draw_circle(Vector2(3.0, -26.0), 4.6, navy)
	draw_circle(Vector2(3.0, -26.0), 2.7, LowPolyPalette.BOKO_BODY)
	draw_set_transform(Vector2.ZERO)


func _blob(pts: PackedVector2Array, fill: Color, line: Color, width: float) -> void:
	var ring: PackedVector2Array = pts.duplicate()
	ring.append(pts[0])
	draw_polyline(ring, line, width, true)
	draw_colored_polygon(pts, fill)


static func _ellipse(c: Vector2, r: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k: int in range(24):
		var a: float = TAU * float(k) / 24.0
		out.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return out
