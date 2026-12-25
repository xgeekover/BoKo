class_name AccentCard
extends PanelContainer
## 고른 섬 카드의 바탕(그림 다듬기 — D-193): 흰 카드 왼쪽에 그 월드의 강조색 띠(UI_UX_SPEC §7.8 "월드맵 섬 카드 띠"), 아래에 옅은 하늘색 단추 칸 —
## 흰 단추가 흰 카드에 묻히지 않는다. 그리기만 한다(배치 · 입력은 PanelContainer 그대로). 고대비 = 띠와 칸 없이 흰 카드 + 검은 테두리(§7.1).

const BAND_W: float = 14.0

var accent: Color = UiTokens.BRAND_YELLOW: set = set_accent
var footer: Control = null                 # 단추 줄 — 이 줄 위쪽부터 아래 끝까지 옅은 칸


func set_accent(c: Color) -> void:
	accent = c
	queue_redraw()


## 단추 줄을 알려 주면 그 자리가 바뀔 때마다 다시 그린다
func watch_footer(c: Control) -> void:
	footer = c
	c.item_rect_changed.connect(queue_redraw)


func _draw() -> void:
	var card: StyleBoxFlat = get_theme_stylebox(&"panel") as StyleBoxFlat
	if card == null or BlockView.is_high_contrast(self):
		return
	var inner := Rect2(Vector2(card.border_width_left, card.border_width_top),
			size - Vector2(card.border_width_left + card.border_width_right, card.border_width_top + card.border_width_bottom))
	if footer != null and footer.is_visible_in_tree():
		var y: float = footer.global_position.y - global_position.y - float(UiTokens.GAP_S)
		if y > inner.position.y + float(UiTokens.RADIUS_L) and y < inner.end.y - float(UiTokens.RADIUS_L):
			var tray := StyleBoxFlat.new()
			tray.bg_color = get_theme_color(&"program_bg", UiTokens.PALETTE_TYPE) if has_theme_color(&"program_bg", UiTokens.PALETTE_TYPE) else UiTokens.PROGRAM_BG
			tray.corner_radius_bottom_left = UiTokens.RADIUS_L - 2
			tray.corner_radius_bottom_right = UiTokens.RADIUS_L - 2
			draw_style_box(tray, Rect2(inner.position.x, y, inner.size.x, inner.end.y - y))
	var band := StyleBoxFlat.new()
	band.bg_color = accent
	band.corner_radius_top_left = UiTokens.RADIUS_L - 2
	band.corner_radius_bottom_left = UiTokens.RADIUS_L - 2
	draw_style_box(band, Rect2(inner.position, Vector2(BAND_W, inner.size.y)))
