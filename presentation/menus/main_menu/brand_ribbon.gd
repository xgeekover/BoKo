class_name BrandRibbon
extends PanelContainer
## 로고 아래 제품 이름 리본(그림 다듬기 — D-193): 파란 띠 + 양 끝 접힌 꼬리 위에 흰 글 `core.brand.product_name`("BoKo – Coding Adventure" — 대시까지
## 그대로, REQ-BRAND-005). 글은 보통 Label(ProductName). 색 = 테마 색 묶음 `brand_blue`(고대비면 짙은 파랑 — 흰 글자 10.11) · 글 대비 ≥ 4.5.

const TAIL: float = 22.0
const DROP: float = 9.0

var max_width: float = 0.0: set = set_max_width     # 0 = 제한 없음. 글이 이 폭을 넘으면(의사 로캘 · 큰 글자) 두 줄로 — 말줄임 없음
var _label: Label = null


func _init() -> void:
	name = "Ribbon"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = UiBuild.label("core.brand.product_name", &"HeadingLabel")
	_label.name = "ProductName"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_color_override(&"font_color", UiTokens.PAPER)
	add_child(_label)
	var box := StyleBoxEmpty.new()
	box.content_margin_left = TAIL + UiTokens.GAP_M
	box.content_margin_right = TAIL + UiTokens.GAP_M
	box.content_margin_top = 5.0
	box.content_margin_bottom = 9.0
	add_theme_stylebox_override(&"panel", box)


func set_max_width(v: float) -> void:
	max_width = v
	_fit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_POST_ENTER_TREE:
		_fit()
		queue_redraw()


func _fit() -> void:
	if _label == null or not is_inside_tree():
		return
	var room: float = max_width - 2.0 * (TAIL + float(UiTokens.GAP_M))
	var wraps: bool = max_width > 0.0 and AutoFit.text_width(_label, AutoFit.shown_text(_label), _label.get_theme_font_size(&"font_size")) > room
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wraps else TextServer.AUTOWRAP_OFF
	_label.custom_minimum_size.x = room if wraps else 0.0


func _draw() -> void:
	var blue: Color = BlockView.pal(self, &"brand_blue")
	var dark: Color = blue.darkened(0.30)
	var w: float = size.x
	var h: float = size.y
	var b := CanvasBatch.new()
	for s: float in [0.0, 1.0]:                                     # 꼬리(뒤 — 조금 아래)
		var x: float = lerpf(0.0, w, s)
		var d: float = 1.0 - 2.0 * s
		b.fan(Vector2(x + d * TAIL, (h + DROP) * 0.5), PackedVector2Array([Vector2(x, DROP), Vector2(x + d * TAIL * 1.7, DROP), Vector2(x + d * TAIL * 1.7, h), Vector2(x, h),
				Vector2(x + d * TAIL * 0.55, (h + DROP) * 0.5)]), dark)
		b.triangle(Vector2(x + d * TAIL * 0.8, h - DROP), Vector2(x + d * TAIL * 1.7, h - DROP), Vector2(x + d * TAIL * 1.7, h), blue.darkened(0.52))
	var face := Rect2(TAIL * 0.8, 0.0, w - TAIL * 1.6, h - DROP + 4.0)     # 앞면 = 아래쪽 4 px 두께 위의 둥근 네모(꼬리와 한 번에 그린다)
	b.soft_fan(face.get_center(), _rounded(face), blue.darkened(0.18), -0.5)
	face.size.y -= 4.0
	b.soft_fan(face.get_center(), _rounded(face), blue, -0.5)
	b.draw_into(self)


static func _rounded(r: Rect2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var rad := float(UiTokens.RADIUS_S)
	for k: int in range(4):                                          # 오른쪽 아래 → 왼쪽 아래 → 왼쪽 위 → 오른쪽 위
		var corner := Vector2(r.end.x - rad if k == 0 or k == 3 else r.position.x + rad, r.end.y - rad if k < 2 else r.position.y + rad)
		for i: int in range(7):
			out.append(corner + Vector2.from_angle(PI * 0.5 * (float(k) + float(i) / 6.0)) * rad)
	return out
