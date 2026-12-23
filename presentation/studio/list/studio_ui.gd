class_name StudioUi
extends RefCounted
## 스튜디오 목록 · 카드 모달이 함께 쓰는 것: 고른 것의 모양(ST-1 · ST-6 — 파란 테두리 + 옅은 파란 바탕), 실패 코드 → 아이 말, 작은 그림.
## 색은 테마 색 묶음(UiTokens.PALETTE_TYPE)에서 읽는다 — 고대비를 따라간다. 테마가 바뀌면 부르는 쪽이 다시 부른다.

const SELECT_PX: int = 4
const SELECT_PX_HC: int = 7                 # 고대비는 모든 것에 3 px 검정 테두리가 있어 더 굵게
const CHIP_MARGIN: int = 12
const ICON_ROOT: String = "res://assets/ui/icons/"

## StudioService 실패 코드 → 토스트. 표에 없는 코드 = 지금은 못 씀(코드를 화면에 보이지 않는다)
const FAIL_KEYS: Dictionary = {
	&"studio_full": "core.ui.toast.studio_full",
	&"studio_unreadable": "core.ui.toast.studio_unreadable",
	&"studio_write_failed": "core.ui.toast.studio_write_failed",
	&"studio_not_solved": "core.ui.toast.studio_not_solved",
}
const SAVE_FAILED_KEY: String = "core.ui.toast.save_failed"
const FAIL_DEFAULT: String = "core.ui.toast.studio_unavailable"


static func fail_key(r: Result) -> String:
	return String(FAIL_KEYS.get(r.error.code if r != null and r.error != null else &"", FAIL_DEFAULT))


## 실패를 아이 말 토스트로(같은 말이 떠 있으면 쌓지 않는다 — 저장 실패는 고치기 화면 · 진행 저장이 이미 말했으면 그것으로 충분하다)
static func tell(ui: UIManager, key: String, args: Dictionary = {}) -> void:
	if ui == null or (key == String(FAIL_KEYS[&"studio_write_failed"]) and ui.get_toast_keys().has(SAVE_FAILED_KEY)):
		return
	if not ui.get_toast_keys().has(key):
		ui.show_toast(key, args)


## 스테이지 이름이 든 문장({title}) — 확인 상자 · 토스트는 자리표시자 안의 글 키를 풀지 못하므로 지금 언어의 문장으로 만들어 준다(잠깐 떠 있는 글에만 쓴다)
static func titled(c: Node, key: String, title_key: String, title_args: Dictionary) -> String:
	return c.tr(key).format({"title": title_text(c, title_key, title_args)})


static func title_text(c: Node, title_key: String, title_args: Dictionary) -> String:
	var words: Dictionary = {}
	for k: Variant in title_args.keys():
		words[k] = c.tr(String(title_args[k]))
	return c.tr(title_key).format(words)


static func reduce_motion(services: AppServices) -> bool:
	return services != null and services.settings != null and services.settings.is_loaded() \
			and bool(services.settings.get_settings().get_value("accessibility", "reduce_motion"))


static func color(c: Control, token: StringName) -> Color:
	if c.has_theme_color(token, UiTokens.PALETTE_TYPE):
		return c.get_theme_color(token, UiTokens.PALETTE_TYPE)
	return UiTokens.palette(false)[token] as Color


static func is_high_contrast(c: Control) -> bool:
	return c.has_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) and c.get_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) == 1


static func select_px(c: Control) -> int:
	return SELECT_PX_HC if is_high_contrast(c) else SELECT_PX


## 고른 것의 바탕(흰 바탕에 파랑을 조금)
static func select_fill(c: Control) -> Color:
	return color(c, &"paper").lerp(color(c, &"brand_blue"), 0.14)


## 카드 상자(목록 카드): 고른 카드 = 파란 테두리. 안쪽 여백은 0 — 내용 자리는 카드가 정한다
static func card_box(c: Control, selected: bool, lift: float = 0.0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color(c, &"paper").lerp(color(c, &"brand_blue"), lift)
	b.set_corner_radius_all(UiTokens.RADIUS_L)
	b.set_border_width_all(select_px(c) if selected else (UiTokens.HC_BORDER if is_high_contrast(c) else UiTokens.BORDER))
	b.border_color = color(c, &"brand_blue") if selected else color(c, &"border")
	return b


static func focus_box(c: Control, radius: int) -> StyleBoxFlat:
	var px: int = UiTokens.HC_FOCUS_OUTER if is_high_contrast(c) else 3
	var b: StyleBoxFlat = ThemeFactory.focus_ring_box(color(c, &"ink"), px, true)
	b.set_corner_radius_all(radius + px)
	return b


## 낱말 카드(이름 짓기): 테마의 보통 단추 상자를 그대로 쓰되 좌우 여백만 줄이고, 고른 것은 파란 테두리 + 옅은 파란 바탕
static func style_chip(b: Button, selected: bool) -> void:
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		b.remove_theme_stylebox_override(state)
		var base: StyleBoxFlat = b.get_theme_stylebox(state) as StyleBoxFlat
		if base == null:
			continue
		var box: StyleBoxFlat = base.duplicate() as StyleBoxFlat
		box.content_margin_left = CHIP_MARGIN
		box.content_margin_right = CHIP_MARGIN
		if selected:
			box.bg_color = select_fill(b)
			box.border_color = color(b, &"brand_blue")
			box.set_border_width_all(select_px(b))
		b.add_theme_stylebox_override(state, box)


## 지금 고른 이름을 보이는 판(ST-6)
static func plate_box(c: Control) -> StyleBoxFlat:
	var b: StyleBoxFlat = card_box(c, false)
	b.border_color = color(c, &"brand_blue")
	b.set_border_width_all(3)
	b.content_margin_left = UiTokens.GAP_L
	b.content_margin_right = UiTokens.GAP_L
	b.content_margin_top = 2
	b.content_margin_bottom = 2
	return b


static func icon(name_: String, px: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = texture(name_)
	r.custom_minimum_size = Vector2(px, px)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## `ui/star` · `editor/hand` 꼴 이름
static func texture(name_: String) -> Texture2D:
	return load(ICON_ROOT + name_ + ".svg") as Texture2D


static func set_title(l: LocText, key: String, args: Dictionary) -> void:
	l.set_key(key, args, PackedStringArray(args.keys()))
