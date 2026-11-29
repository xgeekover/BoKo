class_name ThemeFactory
extends RefCounted
## BoKo Theme을 코드로 굽는다(UI_UX_SPEC §7.8 — 화면은 색·크기를 직접 쓰지 않고 타입 변형만 고른다). UIManager가 UIRoot·OverlayRoot
## 최상위 Control에 건다. 접근성 옵션(text_size·high_contrast)은 P4(ThemeOptions) — P1은 기본값 하나.
## 글꼴(Queen D44-5): 제목·버튼 = Jua → **Pretendard 대체 사슬**(Jua에 `–`·`·`·`…` 없음 — N-C09 실측), 본문·숫자 = Pretendard.
##   `allow_system_fallback = false` — OS마다 다른 대체 글꼴을 쓰지 않는다(글자 범위는 test_font_coverage.gd가 보증).
##   글꼴은 `FontVariation`으로 감싼다 — 얕은 `duplicate()` 금지(BRIEF §8 S-5 글리프 깨짐).
##   allow_system_fallback은 FontFile 속성이라 불러온(캐시된) FontFile에 직접 건다 — 모든 사용처에서 같은 값이어야 하므로 문제없다(N-E07).

const JUA_PATH: String = "res://assets/fonts/Jua-Regular.ttf"
const PRETENDARD_REGULAR_PATH: String = "res://assets/fonts/Pretendard-Regular.otf"
const PRETENDARD_BOLD_PATH: String = "res://assets/fonts/Pretendard-Bold.otf"


## {"title": FontVariation(Jua → Pretendard), "body": FontVariation(Pretendard Regular), "body_bold": FontVariation(Pretendard Bold)}
static func fonts() -> Dictionary:
	var jua: FontFile = load(JUA_PATH) as FontFile
	var regular: FontFile = load(PRETENDARD_REGULAR_PATH) as FontFile
	var bold: FontFile = load(PRETENDARD_BOLD_PATH) as FontFile
	for f: FontFile in [jua, regular, bold]:
		if f != null and f.allow_system_fallback:
			f.allow_system_fallback = false
	var title := FontVariation.new()
	title.base_font = jua
	title.fallbacks = [regular]
	var body := FontVariation.new()
	body.base_font = regular
	var body_bold := FontVariation.new()
	body_bold.base_font = bold
	return {"title": title, "body": body, "body_bold": body_bold}


static func build() -> Theme:
	var f: Dictionary = fonts()
	var title: Font = f["title"]
	var body: Font = f["body"]
	var t := Theme.new()
	t.default_font = body
	t.default_font_size = UiTokens.FONT_BODY
	# --- 글자
	t.set_color("font_color", "Label", UiTokens.INK)
	t.set_font("font", "Label", body)
	t.set_font_size("font_size", "Label", UiTokens.FONT_BODY)
	_label_variation(t, "DisplayLabel", title, UiTokens.FONT_DISPLAY, UiTokens.INK)
	_label_variation(t, "TitleLabel", title, UiTokens.FONT_H1, UiTokens.INK)
	_label_variation(t, "HeadingLabel", title, UiTokens.FONT_H2, UiTokens.INK)
	_label_variation(t, "MessageLabel", title, UiTokens.FONT_H3, UiTokens.INK)
	_label_variation(t, "BodyLabel", body, UiTokens.FONT_BODY, UiTokens.INK)
	_label_variation(t, "CaptionLabel", body, UiTokens.FONT_CAPTION, UiTokens.INK_SOFT)
	# --- 버튼(기본 = 보조, 주 행동 = PrimaryButton) — 옆면은 border_width_bottom(§7.8)
	_button_styles(t, "Button", UiTokens.PAPER, title)
	t.set_type_variation("PrimaryButton", "Button")
	_button_styles(t, "PrimaryButton", UiTokens.GO_GREEN, title)
	t.set_type_variation("SecondaryButton", "Button")
	_button_styles(t, "SecondaryButton", UiTokens.PAPER, title)
	t.set_type_variation("SelectedButton", "Button")
	_button_styles(t, "SelectedButton", UiTokens.BRAND_YELLOW, title)
	# --- 패널
	t.set_stylebox("panel", "PanelContainer", _box(UiTokens.PAPER, UiTokens.RADIUS_L, Color(0, 0, 0, 0), 0))
	t.set_type_variation("CardPanel", "PanelContainer")
	t.set_stylebox("panel", "CardPanel", _panel(UiTokens.PAPER))
	t.set_type_variation("ModalPanel", "PanelContainer")
	t.set_stylebox("panel", "ModalPanel", _panel(UiTokens.PAPER_CREAM))
	t.set_type_variation("ToastPanel", "PanelContainer")
	t.set_stylebox("panel", "ToastPanel", _panel(UiTokens.PAPER))
	# --- 슬라이더(설정 소리 — WF-11 손잡이 48, 트랙 16)
	var track := _box(UiTokens.DISABLED_BG, 8, Color(0, 0, 0, 0), 0)
	track.content_margin_top = 8
	track.content_margin_bottom = 8
	t.set_stylebox("slider", "HSlider", track)
	var fill := _box(UiTokens.BRAND_BLUE, 8, Color(0, 0, 0, 0), 0)
	fill.content_margin_top = 8
	fill.content_margin_bottom = 8
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	return t


static func _label_variation(t: Theme, name: String, font: Font, size: int, color: Color) -> void:
	t.set_type_variation(name, "Label")
	t.set_font("font", name, font)
	t.set_font_size("font_size", name, size)
	t.set_color("font_color", name, color)


static func _button_styles(t: Theme, type_name: String, bg: Color, font: Font) -> void:
	t.set_font("font", type_name, font)
	t.set_font_size("font_size", type_name, UiTokens.FONT_BUTTON)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(state, type_name, UiTokens.INK)
	t.set_color("font_disabled_color", type_name, UiTokens.INK_DISABLED)
	var side: Color = Color(bg.r * UiTokens.SIDE_FACTOR, bg.g * UiTokens.SIDE_FACTOR, bg.b * UiTokens.SIDE_FACTOR, 1.0)
	if bg == UiTokens.PAPER:
		side = UiTokens.DISABLED_BG
	var normal := _box(bg, UiTokens.RADIUS_M, side, UiTokens.LIP)
	var hover := _box(bg.lightened(0.08), UiTokens.RADIUS_M, side, UiTokens.LIP)
	var pressed := _box(bg.darkened(0.04), UiTokens.RADIUS_M, side, UiTokens.LIP - 4)
	pressed.content_margin_top += 2   # 누르면 2 px 내려앉는다(§7.5)
	var disabled := _box(UiTokens.DISABLED_BG, UiTokens.RADIUS_M, UiTokens.DISABLED_BG.darkened(0.1), UiTokens.LIP)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(3)
	focus.border_color = UiTokens.INK
	focus.set_corner_radius_all(UiTokens.RADIUS_M + 3)
	focus.set_expand_margin_all(3)
	t.set_stylebox("normal", type_name, normal)
	t.set_stylebox("hover", type_name, hover)
	t.set_stylebox("pressed", type_name, pressed)
	t.set_stylebox("hover_pressed", type_name, pressed)
	t.set_stylebox("disabled", type_name, disabled)
	t.set_stylebox("focus", type_name, focus)


static func _box(bg: Color, radius: int, side: Color, lip: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(radius)
	b.border_width_bottom = lip
	b.border_color = side
	b.content_margin_left = UiTokens.GAP_L
	b.content_margin_right = UiTokens.GAP_L
	b.content_margin_top = UiTokens.GAP_S
	b.content_margin_bottom = UiTokens.GAP_S + lip
	return b


static func _panel(bg: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(UiTokens.RADIUS_L)
	b.set_border_width_all(UiTokens.BORDER)
	b.border_color = UiTokens.BORDER_SOFT
	b.border_width_bottom = UiTokens.LIP
	b.content_margin_left = UiTokens.GAP_XL
	b.content_margin_right = UiTokens.GAP_XL
	b.content_margin_top = UiTokens.GAP_L
	b.content_margin_bottom = UiTokens.GAP_L + UiTokens.LIP
	return b
