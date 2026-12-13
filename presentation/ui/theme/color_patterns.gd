class_name ColorPatterns
extends RefCounted
## 색 보조 무늬(UI_UX_SPEC §7.2 마지막 열 "색 구분 도우미" · §8 `accessibility.color_patterns` · REQ-UI-801 — P6-AX). 설정이 켜지면 블록 왼쪽 띠·목표 칩에
## 카테고리 무늬를 그린다(색을 몰라도 묶음을 알아보게 — 색 + 모양 + 아이콘에 하나 더). 무늬는 **모양 자료**(단위 칸 0~1 좌표)로 두어 시험이 그림 없이 잰다.
## 그리는 자리: 블록 = BlockView._draw가 `draw_band(self, 왼쪽 띠 사각형, 색 이름)`을 부른다(그 화면 소유자 몫 — 변경 요청) · 칩 = PatternBand 위젯.
## 띠 = 옆면 색(바탕 × 0.75)으로 채우고 무늬 = 그 띠 위에서 대비가 더 큰 쪽(검정·흰색). 고대비면 띠 바깥 3 px 검정(§7.1 블록 윤곽). 움직임 없음.

## 색 이름(BlockStyles.names — 카테고리 8 + sensor) → 무늬 이름. condition과 감지는 같은 무리라 같은 무늬(§7.2 "◇ 마름모")
const PATTERNS: Dictionary = {
	&"motion": &"arrows", &"action": &"dots", &"loop": &"rings", &"condition": &"diamonds", &"sensor": &"diamonds",
	&"function": &"stars", &"variable": &"squares", &"math": &"plus", &"logic": &"zigzag",
}
## 무늬 이름 → §7.2 표의 글자 모양(설명·진단용 — 그림은 SHAPES)
const SYMBOLS: Dictionary = {
	&"arrows": "›››", &"dots": "•••", &"rings": "↻", &"diamonds": "◇", &"stars": "✦", &"squares": "▪", &"plus": "＋", &"zigzag": "∧",
}
## 블록 왼쪽 띠 너비(논리 px) — 블록 높이 64에 무늬 칸 3~4개
const BAND_WIDTH: float = 14.0
## 칩 무늬 자리(PatternBand 기본 크기)
const CHIP_BAND_SIZE := Vector2(14.0, 48.0)
## 무늬 선 굵기(칸 너비 대비)
const STROKE: float = 0.16

## 무늬 이름 → 단위 칸(0~1) 안의 모양 목록. 모양 꼴: {"kind": "poly"(채운 다각형) | "line"(꺾은선) | "ring"(원 둘레) | "dot"(채운 원), ...}
const SHAPES: Dictionary = {
	&"arrows": [{"kind": "line", "points": [Vector2(0.3, 0.2), Vector2(0.7, 0.5), Vector2(0.3, 0.8)]}],
	&"dots": [{"kind": "dot", "center": Vector2(0.5, 0.5), "radius": 0.22}],
	&"rings": [{"kind": "ring", "center": Vector2(0.5, 0.5), "radius": 0.28}],
	&"diamonds": [{"kind": "poly", "points": [Vector2(0.5, 0.15), Vector2(0.85, 0.5), Vector2(0.5, 0.85), Vector2(0.15, 0.5)]}],
	&"stars": [{"kind": "poly", "points": [
		Vector2(0.5, 0.1), Vector2(0.6, 0.4), Vector2(0.9, 0.5), Vector2(0.6, 0.6),
		Vector2(0.5, 0.9), Vector2(0.4, 0.6), Vector2(0.1, 0.5), Vector2(0.4, 0.4)]}],
	&"squares": [{"kind": "poly", "points": [Vector2(0.25, 0.25), Vector2(0.75, 0.25), Vector2(0.75, 0.75), Vector2(0.25, 0.75)]}],
	&"plus": [
		{"kind": "line", "points": [Vector2(0.5, 0.18), Vector2(0.5, 0.82)]},
		{"kind": "line", "points": [Vector2(0.18, 0.5), Vector2(0.82, 0.5)]}],
	&"zigzag": [{"kind": "line", "points": [Vector2(0.0, 0.75), Vector2(0.5, 0.25), Vector2(1.0, 0.75)]}],
}


## 색 이름의 무늬 이름(모르는 이름 = &"" — 무늬 없음)
static func pattern_of(style_name: StringName) -> StringName:
	return PATTERNS.get(style_name, &"") as StringName


## 무늬 모양 목록(단위 칸 좌표 — 없으면 빈 목록)
static func shapes_of(pattern: StringName) -> Array:
	return (SHAPES.get(pattern, []) as Array).duplicate(true)


## 무늬 칸 사각형들: 띠 너비 = 칸 한 변, 세로로 꽉 차게 이어 놓고 남는 높이는 위아래 똑같이 나눈다
static func cells(rect: Rect2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var side: float = minf(rect.size.x, rect.size.y)
	if side <= 1.0:
		return out
	var n: int = maxi(1, floori(rect.size.y / side))
	var top: float = rect.position.y + (rect.size.y - side * float(n)) * 0.5
	var left: float = rect.position.x + (rect.size.x - side) * 0.5
	for i: int in range(n):
		out.append(Rect2(Vector2(left, top + side * float(i)), Vector2(side, side)))
	return out


## 무늬 글자색 — 바탕 위에서 대비가 더 큰 쪽(검정·흰색)
static func ink_on(bg: Color) -> Color:
	return Color.BLACK if contrast_ratio(Color.BLACK, bg) >= contrast_ratio(Color.WHITE, bg) else Color.WHITE


## WCAG 2.x 대비율(불투명 색 기준)
static func contrast_ratio(a: Color, b: Color) -> float:
	var la: float = _luminance(a)
	var lb: float = _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## 띠 하나(블록 왼쪽 띠·칩 무늬 자리)를 그린다. style_name = BlockStyles 색 이름. 무늬가 없는 이름이면 띠만
static func draw_band(ci: CanvasItem, rect: Rect2, style_name: StringName, high_contrast: bool = false) -> void:
	if ci == null or rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var bg: Color = BlockStyles.side_of(style_name)
	ci.draw_rect(rect, bg, true)
	var ink: Color = ink_on(bg)
	var pattern: StringName = pattern_of(style_name)
	for cell: Rect2 in cells(rect):
		_draw_cell(ci, cell, pattern, ink)
	if high_contrast:
		ci.draw_rect(rect.grow(-float(UiTokens.HC_BORDER) * 0.5), UiTokens.HC_INK, false, float(UiTokens.HC_BORDER))


static func _draw_cell(ci: CanvasItem, cell: Rect2, pattern: StringName, ink: Color) -> void:
	var w: float = maxf(1.5, cell.size.x * STROKE)
	for shape: Variant in SHAPES.get(pattern, []):
		var d: Dictionary = shape
		match String(d.get("kind", "")):
			"poly":
				ci.draw_colored_polygon(_to_cell(d["points"] as Array, cell), ink)
			"line":
				ci.draw_polyline(_to_cell(d["points"] as Array, cell), ink, w, true)
			"ring":
				ci.draw_arc(cell.position + (d["center"] as Vector2) * cell.size, float(d["radius"]) * cell.size.x, 0.0, TAU, 16, ink, w, true)
			"dot":
				ci.draw_circle(cell.position + (d["center"] as Vector2) * cell.size, float(d["radius"]) * cell.size.x, ink)


static func _to_cell(points: Array, cell: Rect2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Variant in points:
		out.append(cell.position + (p as Vector2) * cell.size)
	return out


static func _luminance(c: Color) -> float:
	var ch: Array[float] = [c.r, c.g, c.b]
	var lin: Array[float] = []
	for v: float in ch:
		lin.append(v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]
