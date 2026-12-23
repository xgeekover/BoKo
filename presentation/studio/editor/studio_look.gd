class_name StudioLook
extends RefCounted
## 고치기 화면의 그림 도우미: 아이콘 · 테마 색 묶음에서 만든 상자. 색 숫자는 여기에도 없다 — UiTokens.PALETTE_TYPE에서 읽어 고대비를 따라간다.

const BY_KEY: StringName = &"studio_by_key"
## 꺼진 것의 그림 투명도 — 줄 바탕과 3 : 1보다 또렷하게(UX-R11 그림 몫)
const DIM: float = 0.6


static func icon(icon_name: String, px: float) -> TextureRect:
	var r := TextureRect.new()
	r.custom_minimum_size = Vector2(px, px)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture = texture(icon_name)
	return r


## UiBuild.set_icon과 같은 이름 규칙(`editor/up` = assets/ui/icons/editor/up.svg, 폴더가 없으면 ui/)
static func texture(icon_name: String) -> Texture2D:
	var path: String = (UiBuild.ICON_ROOT if icon_name.contains("/") else UiBuild.UI_ICON_DIR) + icon_name + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


static func color(c: Control, token: StringName) -> Color:
	return BlockView.pal(c, token)


## 네 변 테두리 상자. fill의 투명도가 0이면 테두리만
static func box(fill: Color, border: Color, px: int, radius: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.draw_center = fill.a > 0.0
	b.border_color = border
	b.set_border_width_all(px)
	b.set_corner_radius_all(radius)
	return b


## 고른 것 표시: 파란 굵은 테두리(ST-2). tint = 안쪽을 옅은 파랑으로(탭)
static func picked_box(c: Control, tint: bool) -> StyleBoxFlat:
	var blue: Color = color(c, &"brand_blue")
	return box(Color(blue, 0.12 if tint else 0.0), blue, 4, UiTokens.RADIUS_M + 2)


## 단추를 주어진 크기에 맞춘다: 들어가는 가장 큰 글자(AutoFit — 85 %까지). clip_text = 단추가 큰 글자의 폭을 최소 크기로 고집하지 않게 하는 것일 뿐,
## 글은 언제나 다 들어간다(부르는 쪽이 AutoFit.min_width보다 넓은 자리를 준다). 다 들어가면 true
static func fit_button(b: Button, wanted: Vector2) -> bool:
	b.clip_text = true
	b.size = wanted
	return AutoFit.fit_button(b)


## 단추를 마지막으로 누른 것이 키보드였나를 적어 둔다(pressed 신호는 알려 주지 않는다)
static func track_keys(b: Button) -> void:
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventKey or e is InputEventMouseButton:
			b.set_meta(BY_KEY, e is InputEventKey))


static func was_key(b: Button) -> bool:
	return bool(b.get_meta(BY_KEY, false))


## 고르지 않은 타일의 옅은 테두리(흰 칸 위의 흰 타일이 묻히지 않게)
static func edge_box(c: Control) -> StyleBoxFlat:
	var px: int = c.get_theme_constant(&"border_px", UiTokens.PALETTE_TYPE)
	return box(Color(1, 1, 1, 0), color(c, &"disabled_bg") if not BlockView.is_high_contrast(c) else color(c, &"ink"), px, UiTokens.RADIUS_M)


## 마우스 · 키보드를 받지 않는 겹침 상자(테두리 그림용)
static func overlay_panel(node_name: String) -> Panel:
	var p := Panel.new()
	p.name = node_name
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiBuild.full_rect(p)
	return p
