class_name StarBar
extends Control
## 섬 카드의 별 진행 막대(그림 다듬기 — D-193): 둥근 홈 + 모은 만큼 노란 채움. 숫자(⭐ n/m)와 늘 함께 보인다 — 막대만으로 알리지 않는다.
## 색 = 테마 색 묶음(BokoPalette — 고대비면 채움 · 홈에 검은 테두리). 움직임 없음.

const BAR := Vector2(200.0, 14.0)

var _ratio: float = 0.0


func _init() -> void:
	custom_minimum_size = BAR
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_ratio(r: float) -> void:
	_ratio = clampf(r, 0.0, 1.0)
	queue_redraw()


func get_ratio() -> float:
	return _ratio


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()


func _draw() -> void:
	var hc: bool = BlockView.is_high_contrast(self)
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(int(size.y * 0.5))
	box.bg_color = BlockView.pal(self, &"disabled_bg")
	if hc:
		box.set_border_width_all(UiTokens.BORDER)
		box.border_color = BlockView.pal(self, &"ink")
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	if _ratio <= 0.0:
		return
	var fill := box.duplicate() as StyleBoxFlat
	fill.bg_color = BlockView.pal(self, &"brand_yellow")
	draw_style_box(fill, Rect2(Vector2.ZERO, Vector2(maxf(size.y, size.x * _ratio), size.y)))
