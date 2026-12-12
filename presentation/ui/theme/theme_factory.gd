class_name ThemeFactory
extends RefCounted
## BoKo Theme을 코드로 굽는다(UI_UX_SPEC §7.8 — 화면은 색·크기를 직접 쓰지 않고 타입 변형만 고른다). UIManager가 UIRoot·OverlayRoot
## 최상위 Control에 건다. 옵션(ThemeOptions): 글자 크기 large ×1.2(P3-V — UX-A03 글자 크기 축). 고대비는 P4.
## P3-V 타입 변형(퍼즐 화면 §4.8·§6): ControlBarButton·RunButton(제어 바 — UX-A02 16 px 판정 대상)·IconButton·ChipButton ·
##   ChipPanel·BubblePanel·FailurePanel·WarningPanel·HintPanel·BannerPanel · ChipLabel·NumberLabel. 모든 패널 바탕은 밝은 색
##   (글자 대비 UX-A05 — 주황·노랑·별빛은 테두리로만, 빨강 0 — UX-R22).
## 글꼴(Queen D44-5): 제목·버튼 = Jua → **Pretendard 대체 사슬**(Jua에 `–`·`·`·`…` 없음 — N-C09 실측), 본문·숫자 = Pretendard.
##   시스템 글꼴 대체 끔(OS마다 다른 대체 글꼴을 쓰지 않는다 — 글자 범위는 test_font_coverage.gd가 보증)은 글꼴 `.import`의
##   `allow_system_fallback=false` 한 곳에서 정한다(수정 라운드 F-09 — Godot 표준 위치, 에디터 미리보기도 같음). 여기서 다시 걸지 않는다.
##   글꼴은 `FontVariation`으로 감싼다 — 얕은 `duplicate()` 금지(BRIEF §8 S-5 글리프 깨짐).

const JUA_PATH: String = "res://assets/fonts/Jua-Regular.ttf"
const PRETENDARD_REGULAR_PATH: String = "res://assets/fonts/Pretendard-Regular.otf"
const PRETENDARD_BOLD_PATH: String = "res://assets/fonts/Pretendard-Bold.otf"


## {"title": FontVariation(Jua → Pretendard), "body": FontVariation(Pretendard Regular), "body_bold": FontVariation(Pretendard Bold)}
static func fonts() -> Dictionary:
	var jua: FontFile = load(JUA_PATH) as FontFile
	var regular: FontFile = load(PRETENDARD_REGULAR_PATH) as FontFile
	var bold: FontFile = load(PRETENDARD_BOLD_PATH) as FontFile
	var title := FontVariation.new()
	title.base_font = jua
	title.fallbacks = [regular]
	var body := FontVariation.new()
	body.base_font = regular
	var body_bold := FontVariation.new()
	body_bold.base_font = bold
	return {"title": title, "body": body, "body_bold": body_bold}


static func build(options: ThemeOptions = null) -> Theme:
	var o: ThemeOptions = options if options != null else ThemeOptions.new()
	var f: Dictionary = fonts()
	var title: Font = f["title"]
	var body: Font = f["body"]
	var body_bold: Font = f["body_bold"]
	var t := Theme.new()
	t.default_font = body
	t.default_font_size = o.font_size(UiTokens.FONT_BODY)
	# --- 글자
	t.set_color("font_color", "Label", UiTokens.INK)
	t.set_font("font", "Label", body)
	t.set_font_size("font_size", "Label", o.font_size(UiTokens.FONT_BODY))
	_label_variation(t, "DisplayLabel", title, o.font_size(UiTokens.FONT_DISPLAY), UiTokens.INK)
	_label_variation(t, "TitleLabel", title, o.font_size(UiTokens.FONT_H1), UiTokens.INK)
	_label_variation(t, "HeadingLabel", title, o.font_size(UiTokens.FONT_H2), UiTokens.INK)
	_label_variation(t, "MessageLabel", title, o.font_size(UiTokens.FONT_H3), UiTokens.INK)
	_label_variation(t, "BodyLabel", body, o.font_size(UiTokens.FONT_BODY), UiTokens.INK)
	_label_variation(t, "CaptionLabel", body, o.font_size(UiTokens.FONT_CAPTION), UiTokens.INK_SOFT)
	_label_variation(t, "ChipLabel", body_bold, o.font_size(UiTokens.FONT_BODY), UiTokens.INK)            # 상태 칩·목표 칩 글(§4.8)
	_label_variation(t, "NumberLabel", body_bold, o.font_size(UiTokens.FONT_H3), UiTokens.INK)            # §7.4 number(칩 28)
	# --- 버튼(기본 = 보조, 주 행동 = PrimaryButton) — 옆면은 border_width_bottom(§7.8)
	_button_styles(t, "Button", UiTokens.PAPER, title, o, UiTokens.GAP_L)
	t.set_type_variation("PrimaryButton", "Button")
	_button_styles(t, "PrimaryButton", UiTokens.GO_GREEN, title, o, UiTokens.GAP_L)
	t.set_type_variation("SecondaryButton", "Button")
	_button_styles(t, "SecondaryButton", UiTokens.PAPER, title, o, UiTokens.GAP_L)
	t.set_type_variation("SelectedButton", "Button")
	_button_styles(t, "SelectedButton", UiTokens.BRAND_YELLOW, title, o, UiTokens.GAP_L)
	# 퍼즐 제어 바(§4.8·§7.8): 실행 = 주 행동(go.green), 나머지 = 흰 발판. 좁은 Compact 칸에 아이콘 + 글자가 들어가게 안쪽 여백 12
	t.set_type_variation("RunButton", "Button")
	_button_styles(t, "RunButton", UiTokens.GO_GREEN, title, o, UiTokens.GAP_S + 4)
	t.set_type_variation("ControlBarButton", "Button")
	_button_styles(t, "ControlBarButton", UiTokens.PAPER, title, o, UiTokens.GAP_S + 4)
	# 아이콘만 허용 목록(§1.5 — ≡·🔍·⟲⟳·✕): 정사각 64, 여백 최소
	t.set_type_variation("IconButton", "Button")
	_button_styles(t, "IconButton", UiTokens.PAPER, title, o, UiTokens.GAP_S)
	# 목표 칩·"살펴볼 것" 칩(누를 수 있는 칩 — 프로그램 바탕색 알약)
	t.set_type_variation("ChipButton", "Button")
	_button_styles(t, "ChipButton", UiTokens.PROGRAM_BG, body_bold, o, UiTokens.GAP_S + 4)
	for bar: String in ["RunButton", "ControlBarButton", "IconButton", "ChipButton"]:
		t.set_constant("h_separation", bar, UiTokens.GAP_S)          # 아이콘 ↔ 글자
	# --- 패널
	t.set_stylebox("panel", "PanelContainer", _box(UiTokens.PAPER, UiTokens.RADIUS_L, Color(0, 0, 0, 0), 0))
	t.set_type_variation("CardPanel", "PanelContainer")
	t.set_stylebox("panel", "CardPanel", _panel(UiTokens.PAPER))
	t.set_type_variation("ModalPanel", "PanelContainer")
	t.set_stylebox("panel", "ModalPanel", _panel(UiTokens.PAPER_CREAM))
	t.set_type_variation("ToastPanel", "PanelContainer")
	t.set_stylebox("panel", "ToastPanel", _panel(UiTokens.PAPER))
	t.set_type_variation("ChipPanel", "PanelContainer")
	t.set_stylebox("panel", "ChipPanel", _chip(UiTokens.PROGRAM_BG))
	t.set_type_variation("BubblePanel", "PanelContainer")
	t.set_stylebox("panel", "BubblePanel", _framed(UiTokens.PAPER_CREAM, UiTokens.BORDER_SOFT, UiTokens.BORDER, UiTokens.GAP_M))
	t.set_type_variation("FailurePanel", "PanelContainer")      # 종료 실패 카드 — 주황 테두리(§6.8, 빨강 0)
	t.set_stylebox("panel", "FailurePanel", _framed(UiTokens.PAPER_CREAM, UiTokens.OOPS_ORANGE, 4, UiTokens.GAP_M))
	t.set_type_variation("WarningPanel", "PanelContainer")      # 비종료 경고 말풍선 — 노란 테두리(§6.9)
	t.set_stylebox("panel", "WarningPanel", _framed(UiTokens.PAPER, UiTokens.WARN_YELLOW, 4, UiTokens.GAP_S))
	t.set_type_variation("HintPanel", "PanelContainer")         # 힌트 카드 — 별빛 테두리(§6.10)
	t.set_stylebox("panel", "HintPanel", _framed(UiTokens.PAPER, UiTokens.GLOW_STAR, 4, UiTokens.GAP_M))
	t.set_type_variation("BannerPanel", "PanelContainer")       # 성공·둘러보기 배너 — 초록 테두리(§6.11)
	t.set_stylebox("panel", "BannerPanel", _framed(UiTokens.PAPER_CREAM, UiTokens.GO_GREEN, 4, UiTokens.GAP_L))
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
	# --- (Core 0.2.2 — RB-06) 프로그램 영역 넘김 막대(두께 PROGRAM_SCROLLBAR · 손잡이 최소 길이 PROGRAM_SCROLL_GRABBER_MIN — 엔진 기본 8 px 대신)
	for bar: String in ["H", "V"]:
		var vname: String = "Program%sScrollBar" % bar
		t.set_type_variation(vname, "%sScrollBar" % bar)
		t.set_stylebox("scroll", vname, _scroll_box(UiTokens.DISABLED_BG, bar == "H", false))
		t.set_stylebox("scroll_focus", vname, _scroll_box(UiTokens.DISABLED_BG, bar == "H", false))
		t.set_stylebox("grabber", vname, _scroll_box(UiTokens.INK_SOFT, bar == "H", true))
		t.set_stylebox("grabber_highlight", vname, _scroll_box(UiTokens.INK_SOFT.lightened(0.2), bar == "H", true))
		t.set_stylebox("grabber_pressed", vname, _scroll_box(UiTokens.INK, bar == "H", true))
	return t


## 넘김 막대 바탕·손잡이: 두께 = 내용 여백 합(가로 막대 = 위아래 · 세로 막대 = 좌우), 손잡이는 긴 방향 최소 길이도 내용 여백으로
static func _scroll_box(bg: Color, horizontal: bool, grabber: bool) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(UiTokens.PROGRAM_SCROLLBAR / 2)
	var half: float = float(UiTokens.PROGRAM_SCROLLBAR) * 0.5
	var along: float = float(UiTokens.PROGRAM_SCROLL_GRABBER_MIN) * 0.5 if grabber else 0.0
	if horizontal:
		b.content_margin_top = half
		b.content_margin_bottom = half
		b.content_margin_left = along
		b.content_margin_right = along
	else:
		b.content_margin_left = half
		b.content_margin_right = half
		b.content_margin_top = along
		b.content_margin_bottom = along
	return b


static func _label_variation(t: Theme, name: String, font: Font, size: int, color: Color) -> void:
	t.set_type_variation(name, "Label")
	t.set_font("font", name, font)
	t.set_font_size("font_size", name, size)
	t.set_color("font_color", name, color)


static func _button_styles(t: Theme, type_name: String, bg: Color, font: Font, o: ThemeOptions, side_margin: int) -> void:
	t.set_font("font", type_name, font)
	t.set_font_size("font_size", type_name, o.font_size(UiTokens.FONT_BUTTON))
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(state, type_name, UiTokens.INK)
	t.set_color("font_disabled_color", type_name, UiTokens.INK_DISABLED)
	var side: Color = Color(bg.r * UiTokens.SIDE_FACTOR, bg.g * UiTokens.SIDE_FACTOR, bg.b * UiTokens.SIDE_FACTOR, 1.0)
	if bg == UiTokens.PAPER:
		side = UiTokens.DISABLED_BG
	var normal := _box(bg, UiTokens.RADIUS_M, side, UiTokens.LIP, side_margin)
	var hover := _box(bg.lightened(0.08), UiTokens.RADIUS_M, side, UiTokens.LIP, side_margin)
	var pressed := _box(bg.darkened(0.04), UiTokens.RADIUS_M, side, UiTokens.LIP - 4, side_margin)
	pressed.content_margin_top += 2   # 누르면 2 px 내려앉는다(§7.5)
	var disabled := _box(UiTokens.DISABLED_BG, UiTokens.RADIUS_M, UiTokens.DISABLED_BG.darkened(0.1), UiTokens.LIP, side_margin)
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


static func _box(bg: Color, radius: int, side: Color, lip: int, side_margin: int = UiTokens.GAP_L) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(radius)
	b.border_width_bottom = lip
	b.border_color = side
	b.content_margin_left = side_margin
	b.content_margin_right = side_margin
	b.content_margin_top = UiTokens.GAP_S
	b.content_margin_bottom = UiTokens.GAP_S + lip
	return b


## 알약 칩(누를 수 없음 — 상태 칩 §4.8): 옅은 테두리, 옆면 없음
static func _chip(bg: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(UiTokens.RADIUS_L)
	b.set_border_width_all(UiTokens.BORDER)
	b.border_color = UiTokens.BORDER_SOFT
	b.content_margin_left = UiTokens.GAP_M
	b.content_margin_right = UiTokens.GAP_M
	b.content_margin_top = 4
	b.content_margin_bottom = 4
	return b


## 테두리 색으로 뜻을 나누는 카드(실패·경고·힌트·배너 — 바탕은 늘 밝게) + 옆면
static func _framed(bg: Color, border: Color, width: int, margin: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(UiTokens.RADIUS_L)
	b.set_border_width_all(width)
	b.border_color = border
	b.border_width_bottom = width + UiTokens.LIP - 2
	b.content_margin_left = margin
	b.content_margin_right = margin
	b.content_margin_top = margin
	b.content_margin_bottom = margin + UiTokens.LIP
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
