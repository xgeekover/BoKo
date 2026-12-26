class_name BrandMessage
extends Label
## 로고 아래 한 줄 `core.brand.message`("CODE · PLAY · EXPLORE") — **글은 진짜 Label이다**(문장 · 크기 재기 · 읽어 주기 · 시험), 그리는 차례만 바꾼다(0.6.0).
## 까닭: 가운뎃점이 제목 글꼴(Jua)에 없어 다른 글꼴에서 온다. 엔진은 낱말 · 점 · 낱말 · 점 · 낱말을 번갈아 그리고 테두리까지 두 바퀴라 이 한 줄에 그리기를 10번 부른다
## (메뉴 한도 80 — PERFORMANCE_PLAN §5.1). 여기서는 낱말 테두리 → 점 → 낱말 속의 세 번이다. 두 줄로 접히면(좁은 창 · 큰 글자) 엔진이 그대로 그린다.

const DOT: String = "·"
const DOT_R: float = 0.055          # 글자 크기 비율
const DOT_UP: float = 0.30          # 바닥줄에서 점 가운데까지


func _init() -> void:
	text = "core.brand.message"
	name = "Message"
	theme_type_variation = &"MessageLabel"
	visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING      # 글을 감춰도 배치는 그대로


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAW:
		_choose()


func _draw() -> void:
	if visible_characters != 0:
		return
	var font: Font = get_theme_font(&"font")
	var px: int = get_theme_font_size(&"font_size")
	var rim: int = get_theme_constant(&"outline_size")
	var ink: Color = get_theme_color(&"font_color")
	var halo: Color = get_theme_color(&"font_outline_color")
	var line := TextLine.new()
	line.add_string(atr(text), font, px)
	var x: float = (size.x - line.get_line_width()) * 0.5 if horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else 0.0
	var base: float = line.get_line_ascent()
	var words: Array[Array] = []                                         # [글, 왼쪽]
	var dots := CanvasBatch.new()
	var dot_w: float = font.get_string_size(DOT, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	for part: String in atr(text).split(DOT):
		if not words.is_empty():
			var at := Vector2(x + dot_w * 0.5, base - float(px) * DOT_UP)
			if rim > 0:
				dots.put(CanvasBatch.disc(float(px) * DOT_R + float(rim) * 0.25, 24, true), at, halo)
			dots.put(CanvasBatch.disc(float(px) * DOT_R, 20, true), at, ink)
			x += dot_w
		words.append([part, x])
		x += font.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if rim > 0:
		for w: Array in words:
			draw_string_outline(font, Vector2(float(w[1]), base), String(w[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, px, rim, halo)
	dots.draw_into(self)
	for w: Array in words:
		draw_string(font, Vector2(float(w[1]), base), String(w[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)


## 한 줄이면 우리가, 두 줄이면 엔진이 그린다
func _choose() -> void:
	var ours: int = 0 if get_line_count() <= 1 else -1
	if visible_characters != ours:
		visible_characters = ours
