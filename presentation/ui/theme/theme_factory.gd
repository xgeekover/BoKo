class_name ThemeFactory
extends RefCounted
## BoKo Theme을 코드로 굽는다(UI_UX_SPEC §7.8 — 화면은 색·크기를 직접 쓰지 않고 타입 변형만 고른다). UIManager가 UIRoot·OverlayRoot
## 최상위 Control에 건다. 옵션(ThemeOptions): 글자 크기 large ×1.2(P3-V — UX-A03 글자 크기 축) · **고대비**(P6-AX — §7.1 고대비 토큰 값).
## **고대비(2D만 — Q-PB-11)**: 글자 모두 검정 · 패널 흰색(크림 없음) · 모든 컨트롤(단추·칩·카드·모달·토스트·말풍선)에 3 px 검정 테두리 · 포커스 링 바깥
##   4 px 검정 · 비활성 = #E6E6E6 + 검정 글자(🔒은 화면 몫) · 실패 카드 = #FFA24C 채움 + #B34700 윤곽선(§7.1 oops.orange 줄) · 경고·힌트·배너 =
##   그 색 채움(노랑·별빛·초록 — §7.1 "그 색 + 3 px 검정 테두리") + 검정 글자. **배치 불변**: 안쪽 여백(content_margin)은 보통과 같은 값을 명시하므로 테두리가 굵어져도 크기가
##   그대로다(Compact·xx·큰 글자 넘침이 고대비 때문에 새로 생기지 않게 — E-5). 3D 장면·안개는 이 테마가 닿지 않는다(UIManager는 2D 호스트에만 건다).
## **색 묶음 `BokoPalette`**(UiTokens.PALETTE_TYPE): §7.1 토큰 이름(`.`→`_`) → 이 선택의 색 + 상수 `high_contrast`(0·1)·`border_px`·`focus_px`.
##   직접 그리는 화면(블록·오버레이·NPC 얼굴…)은 UiTokens 상수 대신 `get_theme_color(&"ink", UiTokens.PALETTE_TYPE)`로 읽으면 고대비를 따라간다.
## P3-V 타입 변형(퍼즐 화면 §4.8·§6): ControlBarButton·RunButton(제어 바 — UX-A02 16 px 판정 대상)·IconButton·ChipButton ·
##   ChipPanel·BubblePanel·FailurePanel·WarningPanel·HintPanel·BannerPanel · ChipLabel·NumberLabel. 모든 패널 바탕은 밝은 색
##   (글자 대비 UX-A05 — 주황·노랑·별빛은 테두리로만, 빨강 0 — UX-R22).
## **그림 다듬기(D-193) 타입 변형**: 단추 NextButton(지금 할 것 · 도전 — 햇살빛 + 금테) · LockedButton(잠긴 것 — 누르면 까닭을 말한다) / 패널 SlimPanel(여백이 작은 카드) ·
##   InsetPanel(카드 안의 옅은 칸) · SunnyPanel(잘한 것을 보이는 칸) · HudPanel(3D 위 정보 칩). 상태마다 다른 단추 꼴 = _button_styles 머리 주석.
## 글꼴(Queen D44-5): 제목·버튼 = Jua → **Pretendard 대체 사슬**(Jua에 `–`·`·`·`…` 없음 — N-C09 실측), 본문·숫자 = Pretendard.
##   시스템 글꼴 대체 끔(OS마다 다른 대체 글꼴을 쓰지 않는다 — 글자 범위는 test_font_coverage.gd가 보증)은 글꼴 `.import`의
##   `allow_system_fallback=false` 한 곳에서 정한다(수정 라운드 F-09 — Godot 표준 위치, 에디터 미리보기도 같음). 여기서 다시 걸지 않는다.
##   글꼴은 `FontVariation`으로 감싼다 — 얕은 `duplicate()` 금지(BRIEF §8 S-5 글리프 깨짐).

const JUA_PATH: String = "res://assets/fonts/Jua-Regular.ttf"
const PRETENDARD_REGULAR_PATH: String = "res://assets/fonts/Pretendard-Regular.otf"
const PRETENDARD_BOLD_PATH: String = "res://assets/fonts/Pretendard-Bold.otf"
const KNOB_PATH: String = "res://assets/ui/icons/ui/slider_knob.svg"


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
	var hc: bool = o.high_contrast
	var p: Dictionary = UiTokens.palette(hc)
	var ink: Color = p[&"ink"]
	var t := Theme.new()
	t.default_font = body
	t.default_font_size = o.font_size(UiTokens.FONT_BODY)
	# --- 색 묶음(P6-AX — 직접 그리는 화면이 읽는다)
	for token: Variant in p.keys():
		t.set_color(StringName(token), UiTokens.PALETTE_TYPE, p[token] as Color)
	t.set_constant(&"high_contrast", UiTokens.PALETTE_TYPE, 1 if hc else 0)
	t.set_constant(&"border_px", UiTokens.PALETTE_TYPE, UiTokens.HC_BORDER if hc else UiTokens.BORDER)
	t.set_constant(&"focus_px", UiTokens.PALETTE_TYPE, UiTokens.HC_FOCUS_OUTER if hc else 3)
	# --- 글자
	t.set_color("font_color", "Label", ink)
	t.set_font("font", "Label", body)
	t.set_font_size("font_size", "Label", o.font_size(UiTokens.FONT_BODY))
	_label_variation(t, "DisplayLabel", title, o.font_size(UiTokens.FONT_DISPLAY), ink)
	_label_variation(t, "TitleLabel", title, o.font_size(UiTokens.FONT_H1), ink)
	_label_variation(t, "HeadingLabel", title, o.font_size(UiTokens.FONT_H2), ink)
	_label_variation(t, "MessageLabel", title, o.font_size(UiTokens.FONT_H3), ink)
	_label_variation(t, "BodyLabel", body, o.font_size(UiTokens.FONT_BODY), ink)
	_label_variation(t, "CaptionLabel", body, o.font_size(UiTokens.FONT_CAPTION), p[&"ink_soft"] as Color)
	_label_variation(t, "ChipLabel", body_bold, o.font_size(UiTokens.FONT_BODY), ink)            # 상태 칩·목표 칩 글(§4.8)
	_label_variation(t, "NumberLabel", body_bold, o.font_size(UiTokens.FONT_H3), ink)            # §7.4 number(칩 28)
	# --- 버튼(기본 = 보조, 주 행동 = PrimaryButton) — 옆면은 border_width_bottom(§7.8)
	var paper: Color = p[&"paper"]
	var green: Color = p[&"go_green"]
	_button_styles(t, "Button", paper, title, o, UiTokens.GAP_L)
	t.set_type_variation("PrimaryButton", "Button")
	_button_styles(t, "PrimaryButton", green, title, o, UiTokens.GAP_L)
	t.set_type_variation("SecondaryButton", "Button")
	_button_styles(t, "SecondaryButton", paper, title, o, UiTokens.GAP_L)
	t.set_type_variation("SelectedButton", "Button")
	_button_styles(t, "SelectedButton", p[&"brand_yellow"] as Color, title, o, UiTokens.GAP_L)
	# (그림 다듬기) 잠긴 것 · 지금 할 것(스테이지 타일): 잠긴 것 = 못 누르는 꼴이지만 누르면 까닭을 말한다 · 지금 할 것 = 햇살빛 바탕 + 굵은 노란 테두리
	t.set_type_variation("LockedButton", "Button")
	_button_styles(t, "LockedButton", paper, title, o, UiTokens.GAP_L)
	var shut: StyleBoxFlat = t.get_stylebox("disabled", "LockedButton").duplicate() as StyleBoxFlat
	if not hc:
		shut.bg_color = UiTokens.LOCKED_BG
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		t.set_stylebox(state, "LockedButton", shut)
	t.set_type_variation("NextButton", "Button")
	_button_styles(t, "NextButton", paper, title, o, UiTokens.GAP_L)
	if not hc:
		for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
			var sunny: StyleBoxFlat = t.get_stylebox(state, "NextButton").duplicate() as StyleBoxFlat
			sunny.bg_color = UiTokens.SUNNY_BG if state == "normal" else UiTokens.SUNNY_BG.darkened(0.04)
			sunny.border_color = UiTokens.LINE_YELLOW
			for side: int in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT]:
				sunny.set_border_width(side, 4)
			t.set_stylebox(state, "NextButton", sunny)
	# 퍼즐 제어 바(§4.8·§7.8): 실행 = 주 행동(go.green), 나머지 = 흰 발판. 좁은 Compact 칸에 아이콘 + 글자가 들어가게 안쪽 여백 12
	t.set_type_variation("RunButton", "Button")
	_button_styles(t, "RunButton", green, title, o, UiTokens.GAP_S + 4)
	t.set_type_variation("ControlBarButton", "Button")
	_button_styles(t, "ControlBarButton", paper, title, o, UiTokens.GAP_S + 4)
	# 아이콘만 허용 목록(§1.5 — ≡·🔍·⟲⟳·✕): 정사각 64, 여백 최소
	t.set_type_variation("IconButton", "Button")
	_button_styles(t, "IconButton", paper, title, o, UiTokens.GAP_S)
	# 목표 칩·"살펴볼 것" 칩(누를 수 있는 칩 — 프로그램 바탕색 알약)
	t.set_type_variation("ChipButton", "Button")
	_button_styles(t, "ChipButton", p[&"program_bg"] as Color, body_bold, o, UiTokens.GAP_S + 4)
	for bar: String in ["RunButton", "ControlBarButton", "IconButton", "ChipButton"]:
		t.set_constant("h_separation", bar, UiTokens.GAP_S)          # 아이콘 ↔ 글자
	# --- 패널(고대비: 흰 바탕 + 3 px 검정 — 실패 = #FFA24C 채움 + #B34700 윤곽선 · 경고·힌트·배너 = 그 색 채움 + 3 px 검정)
	t.set_stylebox("panel", "PanelContainer", _box(paper, UiTokens.RADIUS_L, Color(0, 0, 0, 0), 0))
	t.set_type_variation("CardPanel", "PanelContainer")
	t.set_stylebox("panel", "CardPanel", _panel(p[&"paper_warm"] as Color, p[&"border"] as Color, hc, UiTokens.SHADOW, 8, 4))
	# 여백이 작은 카드(한 화면에 여럿 설 때 — 미션 묶음 · 목록)
	t.set_type_variation("SlimPanel", "PanelContainer")
	var slim: StyleBoxFlat = _panel(p[&"paper_warm"] as Color, p[&"border"] as Color, hc, UiTokens.SHADOW, 8, 4)
	slim.content_margin_left = UiTokens.GAP_M + 4
	slim.content_margin_right = UiTokens.GAP_M + 4
	slim.content_margin_top = UiTokens.GAP_M
	slim.content_margin_bottom = UiTokens.GAP_M + UiTokens.LIP
	t.set_stylebox("panel", "SlimPanel", slim)
	t.set_type_variation("ModalPanel", "PanelContainer")
	t.set_stylebox("panel", "ModalPanel", _panel(p[&"paper_cream"] as Color, p[&"line_warm"] as Color, hc, UiTokens.SHADOW_DEEP, 20, 10))
	t.set_type_variation("ToastPanel", "PanelContainer")
	t.set_stylebox("panel", "ToastPanel", _toast(p, hc))
	# (그림 다듬기) 카드 안의 조용한 칸(목록 줄 · 보상 칸 · 미리 보기 상자) — 옆면 · 그림자 없음, 안쪽 여백 16
	t.set_type_variation("InsetPanel", "PanelContainer")
	t.set_stylebox("panel", "InsetPanel", _inset(p[&"paper_sky"] as Color, p[&"border"] as Color, hc))
	t.set_type_variation("SunnyPanel", "PanelContainer")      # 잘한 것을 보여 주는 칸(보상 화면의 별 무대)
	t.set_stylebox("panel", "SunnyPanel", _inset(p[&"sunny"] as Color, p[&"line_warm"] as Color, hc))
	t.set_type_variation("ChipPanel", "PanelContainer")
	t.set_stylebox("panel", "ChipPanel", _chip(p[&"program_bg"] as Color, hc))
	t.set_type_variation("HudPanel", "PanelContainer")       # (그림 다듬기) 3D 위에 뜨는 정보 칩 · 안내 카드 — 따뜻한 종이 + 그림자(옆면 없음 = 누르는 것이 아님)
	var hud: StyleBoxFlat = _chip(p[&"paper_warm"] as Color, hc)
	if not hc:
		hud.border_color = p[&"line"]
		_shadow(hud, UiTokens.SHADOW, 6, 3)
	t.set_stylebox("panel", "HudPanel", hud)
	t.set_type_variation("BubblePanel", "PanelContainer")
	t.set_type_variation("FailurePanel", "PanelContainer")      # 종료 실패 카드 — 주황 테두리(§6.8, 빨강 0)
	t.set_type_variation("WarningPanel", "PanelContainer")      # 비종료 경고 말풍선 — 노란 테두리(§6.9)
	t.set_type_variation("HintPanel", "PanelContainer")         # 힌트 카드 — 별빛 테두리(§6.10)
	t.set_type_variation("BannerPanel", "PanelContainer")       # 성공·둘러보기 배너 — 초록 테두리(§6.11)
	if hc:
		t.set_stylebox("panel", "BubblePanel", _framed(paper, ink, UiTokens.HC_BORDER, UiTokens.GAP_M))
		t.set_stylebox("panel", "FailurePanel", _framed(UiTokens.HC_OOPS_ORANGE, UiTokens.HC_OOPS_LINE, 4, UiTokens.GAP_M))
		t.set_stylebox("panel", "WarningPanel", _framed(UiTokens.HC_WARN_YELLOW, ink, UiTokens.HC_BORDER, UiTokens.GAP_S))
		t.set_stylebox("panel", "HintPanel", _framed(UiTokens.HC_GLOW_STAR, ink, UiTokens.HC_BORDER, UiTokens.GAP_M))
		t.set_stylebox("panel", "BannerPanel", _framed(UiTokens.HC_GO_GREEN, ink, UiTokens.HC_BORDER, UiTokens.GAP_L))
	else:
		t.set_stylebox("panel", "BubblePanel", _framed(UiTokens.PAPER_CREAM, UiTokens.LINE_WARM, UiTokens.BORDER, UiTokens.GAP_M))
		t.set_stylebox("panel", "FailurePanel", _framed(UiTokens.PAPER_CREAM, UiTokens.OOPS_ORANGE, 4, UiTokens.GAP_M))
		t.set_stylebox("panel", "WarningPanel", _framed(UiTokens.PAPER, UiTokens.WARN_YELLOW, 4, UiTokens.GAP_S))
		t.set_stylebox("panel", "HintPanel", _framed(UiTokens.PAPER, UiTokens.GLOW_STAR, 4, UiTokens.GAP_M))
		t.set_stylebox("panel", "BannerPanel", _framed(UiTokens.PAPER_CREAM, UiTokens.GO_GREEN, 4, UiTokens.GAP_L))
		for lifted: String in ["BubblePanel", "FailurePanel", "WarningPanel", "HintPanel", "BannerPanel"]:   # 3D 그림 위에 뜨는 카드
			_shadow(t.get_stylebox("panel", lifted) as StyleBoxFlat, UiTokens.SHADOW, 8, 4)
	# --- 슬라이더(설정 소리 — WF-11 손잡이 48, 트랙 16). 고대비: 트랙 #E6E6E6 + 2 px 검정 테두리(흰 카드 위에서 보이게) · 채움 #0A3D8F
	#   (그림 다듬기) 손잡이 = 그림 slider_knob 40 px(엔진 기본은 흰 점 하나라 잡을 곳이 안 보였다)
	var knob: Texture2D = load(KNOB_PATH) as Texture2D
	for grabber: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		t.set_icon(grabber, "HSlider", knob)
	var track := _box(p[&"disabled_bg"] as Color, 8, Color(0, 0, 0, 0), 0)
	track.content_margin_top = 8
	track.content_margin_bottom = 8
	if hc:
		track.set_border_width_all(UiTokens.BORDER)
		track.border_color = ink
	t.set_stylebox("slider", "HSlider", track)
	var fill := _box(p[&"brand_blue"] as Color, 8, Color(0, 0, 0, 0), 0)
	fill.content_margin_top = 8
	fill.content_margin_bottom = 8
	t.set_stylebox("grabber_area", "HSlider", fill)
	# (P6-F1 BUG-0074) 강조(초점·마우스 위) = 채움을 진하게 — 전에는 grabber_area와 같은 상자라 초점이 와도 채움이 그대로였다
	var fill_hi: StyleBoxFlat = fill.duplicate() as StyleBoxFlat
	fill_hi.bg_color = (p[&"brand_blue"] as Color).darkened(0.25)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill_hi)
	# --- 진행 막대(0.6.0 — 새 버전 내려받기): 슬라이더와 같은 홈 · 채움. 엔진 기본(회색 위 회색)은 꺼진 것처럼 보였다
	var bar_bg := _box(p[&"disabled_bg"] as Color, UiTokens.RADIUS_M, Color(0, 0, 0, 0), 0)
	if hc:
		bar_bg.set_border_width_all(UiTokens.BORDER)
		bar_bg.border_color = ink
	t.set_stylebox("background", "ProgressBar", bar_bg)
	t.set_stylebox("fill", "ProgressBar", _box(p[&"brand_blue"] as Color, UiTokens.RADIUS_M, Color(0, 0, 0, 0), 0))
	# --- 글 칸(별명 — WF-01 `LineEdit` 640×80 · 30 px)
	_field_styles(t, "LineEdit", p, body, o)
	# --- (P6-F1 BUG-0074 · BUG-0077) 단추 밖 Tab 정지점의 포커스 링(§7.1 `focus` — 단추와 같은 링: 보통 잉크 3 px · 고대비 검정 4 px)
	#   LineEdit(별명 칸 — 엔진 기본은 옅은 회색 2 px) · HSlider(엔진이 Slider에 focus 상자를 그리지 않는다 — UIManager가 FocusRing을 붙여 이 상자를 그린다) ·
	#   ScrollContainer(초점 받는 넘기는 글 영역 — draw_focus_border가 켜진 것만 엔진이 그린다. 안쪽 링: 넘김 영역은 자기 사각형으로 자르므로 밖으로 내지 않는다)
	var ring_px: int = UiTokens.HC_FOCUS_OUTER if hc else 3
	t.set_stylebox("focus", "LineEdit", focus_ring_box(ink, ring_px, true))
	t.set_stylebox("focus", "HSlider", focus_ring_box(ink, ring_px, true))
	t.set_stylebox("focus", "ScrollContainer", focus_ring_box(ink, ring_px, false))
	# --- (Core 0.2.2 — RB-06) 프로그램 영역 넘김 막대(두께 PROGRAM_SCROLLBAR · 손잡이 최소 길이 PROGRAM_SCROLL_GRABBER_MIN — 엔진 기본 8 px 대신)
	#   (그림 다듬기) 보통 테마는 잉크색 굵은 막대가 블록보다 눈에 띄었다 → 푸른 손잡이 + 옅은 홈
	var grab: Color = p[&"ink_soft"] if hc else UiTokens.LINE.darkened(0.14)
	var grab_hi: Color = UiTokens.HC_INK_DISABLED if hc else UiTokens.HOVER_LINE
	for bar: String in ["H", "V"]:
		var vname: String = "Program%sScrollBar" % bar
		t.set_type_variation(vname, "%sScrollBar" % bar)
		var trough: Color = p[&"disabled_bg"] if hc else UiTokens.PROGRAM_GRID
		t.set_stylebox("scroll", vname, _scroll_box(trough, bar == "H", false))
		t.set_stylebox("scroll_focus", vname, _scroll_box(trough, bar == "H", false))
		t.set_stylebox("grabber", vname, _scroll_box(grab, bar == "H", true))
		t.set_stylebox("grabber_highlight", vname, _scroll_box(grab_hi, bar == "H", true))
		t.set_stylebox("grabber_pressed", vname, _scroll_box(ink, bar == "H", true))
	# (그림 다듬기) 보통 넘김 막대: 둥근 옅은 홈 + 푸른 손잡이(엔진 기본 = 진한 회색 줄). 두께는 엔진 기본과 같은 8(배치 불변)
	for bar: String in ["H", "V"]:
		var type_name: String = "%sScrollBar" % bar
		var groove: Color = p[&"disabled_bg"]
		t.set_stylebox("scroll", type_name, _thin_scroll_box(groove if hc else Color(groove, 0.7), bar == "H"))
		t.set_stylebox("scroll_focus", type_name, _thin_scroll_box(groove, bar == "H"))
		t.set_stylebox("grabber", type_name, _thin_scroll_box(ink if hc else UiTokens.LINE.darkened(0.12), bar == "H"))
		t.set_stylebox("grabber_highlight", type_name, _thin_scroll_box(ink if hc else UiTokens.HOVER_LINE, bar == "H"))
		t.set_stylebox("grabber_pressed", type_name, _thin_scroll_box(p[&"brand_blue"] as Color, bar == "H"))
	return t


static func _thin_scroll_box(bg: Color, horizontal: bool) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(4)
	b.set_content_margin_all(0.0)
	if horizontal:
		b.content_margin_top = 4
		b.content_margin_bottom = 4
	else:
		b.content_margin_left = 4
		b.content_margin_right = 4
	return b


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


## 단추 상태 상자. 고대비(o.high_contrast — §7.1): 글자 모두 검정(비활성도 — #E6E6E6 위 16.83) · 네 변 3 px 검정 테두리 + 아래 옆면 검정 ·
## 비활성 = #E6E6E6 + #595959 테두리 · 포커스 링 바깥 4 px 검정. 안쪽 여백은 보통과 같다(배치 불변).
## (그림 다듬기 — D-193) 상태마다 생김새가 다르다: 보통 = 네 변 테두리 + 옆면 6 · 올림 = 하늘빛 + 파란 테두리(색 단추는 밝아짐) · 누름 = 윗면이 4 내려앉고
## 옆면 2 · 못 누름 = 옆면 없이 내려앉은 채(초록 단추는 옅은 초록). 안쪽 여백의 합은 네 상태가 같다(누를 때 단추 크기가 바뀌지 않는다).
static func _button_styles(t: Theme, type_name: String, bg: Color, font: Font, o: ThemeOptions, side_margin: int) -> void:
	var hc: bool = o.high_contrast
	var ink: Color = UiTokens.HC_INK if hc else UiTokens.INK
	t.set_font("font", type_name, font)
	t.set_font_size("font_size", type_name, o.font_size(UiTokens.FONT_BUTTON))
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(state, type_name, ink)
	t.set_color("font_disabled_color", type_name, UiTokens.HC_INK if hc else UiTokens.INK_DISABLED)
	t.set_color("icon_disabled_color", type_name, Color(1, 1, 1, 0.55))
	var green: bool = bg == UiTokens.GO_GREEN
	var light: bool = bg == UiTokens.PAPER or bg == UiTokens.PROGRAM_BG
	var side: Color = UiTokens.LINE if light else UiTokens.LINE_GREEN if green else UiTokens.LINE_YELLOW
	var hover_side: Color = UiTokens.HOVER_LINE if light else side
	var hover_bg: Color = UiTokens.HOVER_BG if light and not hc else bg.lightened(0.14)
	var pressed_bg: Color = UiTokens.PRESS_BG if light and not hc else bg.darkened(0.06)
	var disabled_bg: Color = UiTokens.GO_GREEN_OFF if green else UiTokens.DISABLED_BG
	var disabled_side: Color = UiTokens.LINE_GREEN_OFF if green else UiTokens.DISABLED_LINE
	if hc:
		side = UiTokens.HC_INK
		hover_side = UiTokens.HC_INK
		disabled_bg = UiTokens.HC_DISABLED_BG
		disabled_side = UiTokens.HC_INK_DISABLED
	var normal := _box(bg, UiTokens.RADIUS_BUTTON, side, UiTokens.LIP, side_margin)
	var hover := _box(hover_bg, UiTokens.RADIUS_BUTTON, hover_side, UiTokens.LIP, side_margin)
	var pressed := _pushed(_box(pressed_bg, UiTokens.RADIUS_BUTTON, hover_side, UiTokens.LIP_PRESSED, side_margin))
	var disabled := _pushed(_box(disabled_bg, UiTokens.RADIUS_BUTTON, disabled_side, UiTokens.LIP_PRESSED, side_margin))
	for b: StyleBoxFlat in [normal, hover, pressed, disabled]:
		if hc:
			_hc_frame(b)
		else:
			_line_frame(b)
	var focus_px: int = UiTokens.HC_FOCUS_OUTER if hc else 3
	var focus: StyleBoxFlat = focus_ring_box(ink, focus_px, true, UiTokens.RADIUS_BUTTON)
	t.set_stylebox("normal", type_name, normal)
	t.set_stylebox("hover", type_name, hover)
	t.set_stylebox("pressed", type_name, pressed)
	t.set_stylebox("hover_pressed", type_name, pressed)
	t.set_stylebox("disabled", type_name, disabled)
	t.set_stylebox("focus", type_name, focus)


## 눌린 꼴: 윗면이 옆면이 줄어든 만큼(4) 내려앉는다 — 그림만 내려가고 단추 사각형 · 글자가 들어갈 크기는 그대로
static func _pushed(b: StyleBoxFlat) -> StyleBoxFlat:
	var drop: float = float(UiTokens.LIP - UiTokens.LIP_PRESSED)
	b.expand_margin_top = -drop
	b.content_margin_top += drop
	return b


## 보통 테마의 단추 테두리: 네 변 2 px(아래는 옆면 그대로)
static func _line_frame(b: StyleBoxFlat) -> void:
	var bottom: int = maxi(b.border_width_bottom, UiTokens.BORDER)
	b.set_border_width_all(UiTokens.BORDER)
	b.border_width_bottom = bottom


## (BUG-0115) 글 칸: 밝은 칸 + 잉크 글자 · 둥근 모서리 · 굵은 커서 · 파랑 고르기. 전에는 포커스 링만 걸고 나머지는 엔진 기본(60 % 검정 칸 + 회색 글)이라
## 아이가 처음 글을 쓰는 칸이 꺼진 것처럼 어둡고 글도 흐렸다. 자리 글(placeholder)은 쓴 글과 헷갈리지 않게 한 단계 옅게: 보통 `ink.soft`(흰 칸 7.03) ·
## 고대비 `ink.disabled`(7.0 — 고대비의 `ink.soft`는 글자와 같은 검정이라 이미 쓴 글로 보인다). 고대비 = 3 px 검정 테두리, 안쪽 여백은 같음(배치 불변).
## 포커스 링은 build()의 `focus` 상자 그대로 — 칸 테두리 바깥에 그려진다. 글자 30 = WF-01(토큰 단계 28과 32 사이)
static func _field_styles(t: Theme, type_name: String, p: Dictionary, font: Font, o: ThemeOptions) -> void:
	var hc: bool = o.high_contrast
	var ink: Color = p[&"ink"]
	t.set_font("font", type_name, font)
	t.set_font_size("font_size", type_name, o.font_size(UiTokens.FONT_H3 + 2))
	t.set_color("font_color", type_name, ink)
	t.set_color("font_placeholder_color", type_name, p[&"ink_disabled"] if hc else p[&"ink_soft"])
	t.set_color("font_uneditable_color", type_name, p[&"ink_soft"])
	t.set_color("caret_color", type_name, ink)
	t.set_constant("caret_width", type_name, 3)                        # 엔진 기본 1 px은 큰 글자 옆에서 안 보인다
	t.set_color("selection_color", type_name, p[&"brand_blue"])        # §7.1 brand.blue = 선택(흰 글자)
	t.set_color("font_selected_color", type_name, p[&"paper"])
	for state: String in ["normal", "read_only"]:
		var b := _box(p[&"paper"] if state == "normal" else p[&"disabled_bg"], UiTokens.RADIUS_M, p[&"ink_disabled"], 0, UiTokens.GAP_L)
		b.set_border_width_all(UiTokens.HC_BORDER if hc else UiTokens.BORDER)
		if hc:
			b.border_color = ink
		t.set_stylebox(state, type_name, b)


## 포커스 링 상자(§7.1 `focus`): 채움 없음 · 네 변 px · 색. outside = 컨트롤 밖으로(expand_margin — 단추·글 칸·슬라이더), 아니면 안쪽(자기 사각형으로
## 자르는 넘김 영역)
static func focus_ring_box(color: Color, px: int, outside: bool, radius: int = UiTokens.RADIUS_M) -> StyleBoxFlat:
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(px)
	focus.border_color = color
	if outside:
		focus.set_corner_radius_all(radius + px)
		focus.set_expand_margin_all(px)
	else:
		focus.set_corner_radius_all(radius)
	return focus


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


## 고대비 테두리(§7.1 "모든 컨트롤 3 px #000000"): 네 변 ≥ 3 px(아래 옆면이 더 굵으면 그대로) — 색은 이미 정한 옆면 색(보통 단추 = 검정 · 비활성 = #595959)
static func _hc_frame(b: StyleBoxFlat) -> void:
	var bottom: int = maxi(b.border_width_bottom, UiTokens.HC_BORDER)
	b.set_border_width_all(UiTokens.HC_BORDER)
	b.border_width_bottom = bottom


## 알약 칩(누를 수 없음 — 상태 칩 §4.8): 옅은 테두리, 옆면 없음(고대비 = 3 px 검정)
static func _chip(bg: Color, hc: bool = false) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(UiTokens.RADIUS_L)
	b.set_border_width_all(UiTokens.HC_BORDER if hc else UiTokens.BORDER)
	b.border_color = UiTokens.HC_INK if hc else UiTokens.BORDER_SOFT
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


## 카드 · 모달 패널: 바탕 + 네 변 테두리 + 옆면 + 부드러운 그림자(고대비 = 3 px 검정 테두리 + 검정 옆면, 그림자 없음)
static func _panel(bg: Color, line: Color, hc: bool, shadow: Color, shadow_px: int, shadow_y: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(UiTokens.RADIUS_L)
	b.set_border_width_all(UiTokens.HC_BORDER if hc else UiTokens.BORDER)
	b.border_color = line
	b.border_width_bottom = UiTokens.LIP
	b.content_margin_left = UiTokens.GAP_XL
	b.content_margin_right = UiTokens.GAP_XL
	b.content_margin_top = UiTokens.GAP_L
	b.content_margin_bottom = UiTokens.GAP_L + UiTokens.LIP
	if not hc:
		_shadow(b, shadow, shadow_px, shadow_y)
	return b


## 알림(토스트): 작은 크림 알약 — 카드보다 여백이 작고 그림자가 깊다(무엇 위에 떠도 또렷하게)
static func _toast(p: Dictionary, hc: bool) -> StyleBoxFlat:
	var b: StyleBoxFlat = _panel(p[&"paper_cream"] as Color, p[&"line_warm"] as Color, hc, UiTokens.SHADOW_DEEP, 12, 6)
	b.border_width_bottom = 4
	b.content_margin_left = UiTokens.GAP_L
	b.content_margin_right = UiTokens.GAP_L
	b.content_margin_top = UiTokens.GAP_S
	b.content_margin_bottom = UiTokens.GAP_S + 4
	return b


## 카드 안의 조용한 칸: 옅은 하늘 바탕 + 얇은 테두리(옆면 없음)
static func _inset(bg: Color, line: Color, hc: bool) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(UiTokens.RADIUS_BUTTON)
	b.set_border_width_all(UiTokens.HC_BORDER if hc else UiTokens.BORDER)
	b.border_color = line
	b.set_content_margin_all(UiTokens.GAP_M)
	return b


static func _shadow(b: StyleBoxFlat, color: Color, px: int, y: int) -> void:
	b.shadow_color = color
	b.shadow_size = px
	b.shadow_offset = Vector2(0.0, float(y))
