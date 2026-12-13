class_name UiBuild
extends RefCounted
## 화면 코드가 쓰는 작은 조립 도우미 — 색·크기 숫자는 UiTokens·Theme 타입 변형에서만 온다(UI_UX_SPEC §7.8).
## 글자는 언제나 **키**를 text에 둔다(자동 번역 — §9.2-1). 인수가 있는 문장은 LocText.
## (P6-AX) dim()·sky()는 테마 색 묶음(UiTokens.PALETTE_TYPE)을 따라간다 — 고대비면 모달 배경 = 검정 α 0.75(단색) · 메뉴 하늘 = 흰색(그라데이션 끔, §7.1).
##   테마가 없는 곳(시험이 홀로 띄운 화면)에서는 보통 토큰 값 그대로.


## 모달 배경(dim 토큰) — 테마가 바뀌면 색을 다시 읽는다
class ThemedDim:
	extends ColorRect

	func _init() -> void:
		color = UiTokens.DIM

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
			if has_theme_color(&"dim", UiTokens.PALETTE_TYPE):
				color = get_theme_color(&"dim", UiTokens.PALETTE_TYPE)


## 메뉴 2D 하늘(sky.top → sky.bottom 세로 그라데이션) — 테마가 바뀌면 두 색을 다시 읽는다
class ThemedSky:
	extends TextureRect

	var _gradient: Gradient = null

	func _init() -> void:
		_gradient = Gradient.new()
		_gradient.set_color(0, UiTokens.SKY_TOP)
		_gradient.set_color(1, UiTokens.SKY_BOTTOM)
		var tex := GradientTexture2D.new()
		tex.gradient = _gradient
		tex.fill_from = Vector2(0.5, 0.0)
		tex.fill_to = Vector2(0.5, 1.0)
		tex.width = 16
		tex.height = 256
		texture = tex

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
			if has_theme_color(&"sky_top", UiTokens.PALETTE_TYPE):
				_gradient.set_color(0, get_theme_color(&"sky_top", UiTokens.PALETTE_TYPE))
				_gradient.set_color(1, get_theme_color(&"sky_bottom", UiTokens.PALETTE_TYPE))

	## 지금 위·아래 색(시험·진단)
	func colors() -> Array[Color]:
		return [_gradient.get_color(0), _gradient.get_color(1)]


static func label(key: String, variation: StringName = &"BodyLabel") -> Label:
	var l := Label.new()
	l.text = key
	l.theme_type_variation = variation
	return l


static func wrap_label(key: String, variation: StringName = &"BodyLabel", width: float = 0.0) -> Label:
	var l: Label = label(key, variation)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if width > 0.0:
		l.custom_minimum_size.x = width
	return l


static func loc_text(key: String, args: Dictionary, variation: StringName = &"CaptionLabel") -> LocText:
	var l := LocText.new()
	l.theme_type_variation = variation
	l.set_key(key, args)
	return l


static func button(key: String, variation: StringName = &"SecondaryButton", min_size: Vector2 = Vector2.ZERO) -> Button:
	var b := Button.new()
	b.text = key
	b.theme_type_variation = variation
	b.custom_minimum_size = Vector2(maxf(min_size.x, float(UiTokens.TARGET_MIN)), maxf(min_size.y, float(UiTokens.TARGET_MIN)))
	b.focus_mode = Control.FOCUS_ALL
	return b


static func vbox(separation: int = UiTokens.GAP_M) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	return v


static func hbox(separation: int = UiTokens.GAP_M) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", separation)
	return h


static func full_rect(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


## 모달 배경 50% 어둡게(UI_UX_SPEC §2.3-2) — 아래 화면 입력을 막는다. 고대비 = 검정 α 0.75(테마 색 묶음).
static func dim() -> ColorRect:
	var r := ThemedDim.new()
	full_rect(r)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r


## 메뉴 2D 하늘 그라데이션(sky.top → sky.bottom, §7.1). 고대비 = 흰색(그라데이션 끔 — 테마 색 묶음)
static func sky() -> TextureRect:
	var r := ThemedSky.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	full_rect(r)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## 가운데 정렬 상자(모달 카드 등)
static func centered(child: Control) -> CenterContainer:
	var c := CenterContainer.new()
	full_rect(c)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(child)
	return c


## (P4-U) 버튼 아이콘(UI_UX_SPEC §1.5 아이콘 + 글 · UX-R07: 64 px 버튼 → 40, 88 px 버튼 → 48). 아이콘 SVG는 svg/scale 2.0(96 px)이라
## icon_max_width로 크기를 묶는다(묶지 않으면 버튼이 96 px 아이콘 높이로 커진다). 없는 아이콘이면 아무것도 하지 않는다. 붙였으면 true
const UI_ICON_DIR: String = "res://assets/ui/icons/ui/"


static func set_icon(b: Button, icon_name: String, max_width: int = 40) -> bool:
	if b == null or icon_name.is_empty():
		return false
	var path: String = UI_ICON_DIR + icon_name + ".svg"
	if not ResourceLoader.exists(path):
		return false
	b.icon = load(path) as Texture2D
	b.add_theme_constant_override("icon_max_width", max_width)
	return true
