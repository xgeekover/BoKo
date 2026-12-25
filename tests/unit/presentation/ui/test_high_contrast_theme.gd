extends GdUnitTestSuite
## 고대비 테마(UI_UX_SPEC §7.1 고대비 토큰 값 · UX-A05 "고대비 텍스트 대비 ≥ 7:1" · Queen D-111 Q-PB-11 — P6-AX, 계획 ID 없음).
## ① 코드 토큰(UiTokens.HC_*) = 정본 §7.1 고대비 열(이 파일 사본) ② 고대비 테마의 **모든 글자색 × 그 글자가 놓일 수 있는 바탕** 대비 ≥ 7:1
## (라벨 변형 × 패널 바탕 · 단추 글자 × 단추 상태 바탕 — 비활성 포함) ③ 모든 컨트롤 테두리 3 px 검정 · 포커스 링 바깥 4 px ④ **배치 불변** —
## 보통·고대비 두 테마에서 모든 StyleBox의 최소 크기(안쪽 여백)가 같다(Compact·xx·큰 글자 넘침이 고대비 때문에 새로 생기지 않음) ⑤ 보통 테마 값은
## 그대로(P6 전 값 몇 개 — 회귀) ⑥ 색 묶음 BokoPalette가 토큰 이름 전부를 두 값으로 갖는다.
## **실물**: ThemeFactory · ThemeOptions · UiTokens · 동봉 글꼴. **대역** 없음.

const UiCheck = preload("res://tools/development/ui_check.gd")
## 정본 §7.1 고대비 열(사본 — 코드가 다르면 실패)
const SPEC_HC: Dictionary = {
	"HC_INK": "#000000", "HC_INK_SOFT": "#000000", "HC_INK_DISABLED": "#595959", "HC_PAPER": "#FFFFFF", "HC_PAPER_CREAM": "#FFFFFF",
	"HC_PROGRAM_BG": "#FFFFFF", "HC_PROGRAM_GRID": "#595959", "HC_SKY_TOP": "#FFFFFF", "HC_SKY_BOTTOM": "#FFFFFF", "HC_BRAND_BLUE": "#0A3D8F",
	"HC_BRAND_YELLOW": "#FFD43B", "HC_WARN_YELLOW": "#FFD43B", "HC_GO_GREEN": "#3DDC84", "HC_OOPS_ORANGE": "#FFA24C", "HC_OOPS_LINE": "#B34700",
	"HC_DANGER": "#9E1B1B", "HC_DISABLED_BG": "#E6E6E6", "HC_GLOW_STAR": "#FFE066",
	"HC_PAPER_WARM": "#FFFFFF", "HC_PAPER_SKY": "#FFFFFF", "HC_LINE": "#000000",
}
## §7.1 고대비 대비 실측(정본 괄호 값) — [글자, 바탕, 값]
const SPEC_HC_RATIOS: Array = [
	["#FFFFFF", "#0A3D8F", 10.11], ["#000000", "#FFD43B", 14.73], ["#000000", "#3DDC84", 11.77], ["#000000", "#FFA24C", 10.52],
	["#FFFFFF", "#9E1B1B", 8.0], ["#000000", "#E6E6E6", 16.83], ["#000000", "#FFE066", 16.11],
]
const LABELS: Array[String] = ["Label", "DisplayLabel", "TitleLabel", "HeadingLabel", "MessageLabel", "BodyLabel", "CaptionLabel", "ChipLabel",
		"NumberLabel"]
const BUTTONS: Array[String] = ["Button", "PrimaryButton", "SecondaryButton", "SelectedButton", "NextButton", "RunButton", "ControlBarButton",
		"IconButton", "ChipButton"]
const PANELS: Array[String] = ["PanelContainer", "CardPanel", "SlimPanel", "InsetPanel", "SunnyPanel", "ModalPanel", "ToastPanel", "ChipPanel", "BubblePanel",
		"FailurePanel", "WarningPanel", "HintPanel", "BannerPanel"]
const FRAMED: Array[String] = ["CardPanel", "SlimPanel", "InsetPanel", "SunnyPanel", "ModalPanel", "ToastPanel", "ChipPanel", "BubblePanel", "WarningPanel",
		"HintPanel", "BannerPanel"]
const BUTTON_STATES: Array[String] = ["normal", "hover", "pressed", "hover_pressed", "disabled"]
const FONT_STATES: Array[String] = ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color",
		"font_disabled_color"]


func _theme(hc: bool, text_size: String = "normal") -> Theme:
	return ThemeFactory.build(ThemeOptions.for_settings(text_size, hc))


func test_hc_tokens_match_the_spec() -> void:
	var consts: Dictionary = (load("res://presentation/ui/theme/ui_tokens.gd") as GDScript).get_script_constant_map()
	for k: String in SPEC_HC.keys():
		assert_bool(consts.has(k)).override_failure_message("UiTokens.%s missing" % k).is_true()
		assert_str((consts[k] as Color).to_html(false).to_upper()).override_failure_message(k).is_equal(String(SPEC_HC[k]).substr(1))
	assert_float((UiTokens.HC_DIM as Color).a).is_equal_approx(0.75, 0.001)
	assert_int(UiTokens.HC_BORDER).is_equal(3)
	assert_int(UiTokens.HC_FOCUS_OUTER).is_equal(4)
	for row: Array in SPEC_HC_RATIOS:
		var got: float = UiCheck.contrast_ratio(Color(String(row[0])), Color(String(row[1])))
		assert_float(got).override_failure_message("%s on %s = %.2f" % [row[0], row[1], got]).is_equal_approx(float(row[2]), 0.06)


## UX-A05 고대비 몫: 글자 ≥ 7:1 — 라벨 변형 글자색 × 모든 패널 바탕, 단추 글자색(상태 6) × 단추 바탕(상태 5)
func test_hc_text_contrast_is_at_least_seven() -> void:
	for text_size: String in ["normal", "large"]:
		var t: Theme = _theme(true, text_size)
		var problems: PackedStringArray = PackedStringArray()
		var backgrounds: Dictionary = {}
		for p: String in PANELS:
			var sb: StyleBoxFlat = t.get_stylebox(&"panel", p) as StyleBoxFlat
			assert_object(sb).override_failure_message("%s panel" % p).is_not_null()
			backgrounds[p] = sb.bg_color
		backgrounds["dim(modal back)"] = Color.WHITE   # 모달 카드는 흰 바탕 위에 — 딤은 글 바탕이 아니다
		for lv: String in LABELS:
			var fg: Color = t.get_color(&"font_color", lv)
			for bg_name: Variant in backgrounds.keys():
				var r: float = UiCheck.contrast_ratio(fg, backgrounds[bg_name] as Color)
				if r < 7.0:
					problems.append("%s %s on %s = %.2f" % [text_size, lv, bg_name, r])
		for bt: String in BUTTONS:
			for fs: String in FONT_STATES:
				var fg2: Color = t.get_color(StringName(fs), bt)
				for st: String in BUTTON_STATES:
					var bg2: Color = (t.get_stylebox(StringName(st), bt) as StyleBoxFlat).bg_color
					var r2: float = UiCheck.contrast_ratio(fg2, bg2)
					if r2 < 7.0:
						problems.append("%s %s.%s on %s = %.2f" % [text_size, bt, fs, st, r2])
		assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()


## 모든 컨트롤 3 px 검정 테두리(단추 상태 · 칩·카드·모달·토스트·말풍선·경고·힌트·배너) · 실패 = #FFA24C 채움 + #B34700 윤곽 · 비활성 = #595959 · 포커스 바깥 4 px 검정
func test_hc_borders_and_focus_ring() -> void:
	var t: Theme = _theme(true)
	for bt: String in BUTTONS:
		for st: String in ["normal", "hover", "pressed"]:
			var sb: StyleBoxFlat = t.get_stylebox(StringName(st), bt) as StyleBoxFlat
			for side: int in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
				assert_int(sb.get_border_width(side)).override_failure_message("%s.%s side %d" % [bt, st, side]).is_greater_equal(3)
			assert_str(sb.border_color.to_html(false)).override_failure_message("%s.%s" % [bt, st]).is_equal("000000")
		var dis: StyleBoxFlat = t.get_stylebox(&"disabled", bt) as StyleBoxFlat
		assert_str(dis.bg_color.to_html(false).to_upper()).is_equal("E6E6E6")
		assert_str(dis.border_color.to_html(false).to_upper()).is_equal("595959")
		assert_int(dis.border_width_left).is_greater_equal(3)
		var focus: StyleBoxFlat = t.get_stylebox(&"focus", bt) as StyleBoxFlat
		assert_int(focus.border_width_top).is_equal(4)
		assert_float(focus.expand_margin_top).is_equal(4.0)
		assert_str(focus.border_color.to_html(false)).is_equal("000000")
	for p: String in FRAMED:
		var sb2: StyleBoxFlat = t.get_stylebox(&"panel", p) as StyleBoxFlat
		assert_int(sb2.border_width_left).override_failure_message(p).is_greater_equal(3)
		assert_str(sb2.border_color.to_html(false)).override_failure_message(p).is_equal("000000")
	var fail: StyleBoxFlat = t.get_stylebox(&"panel", &"FailurePanel") as StyleBoxFlat
	assert_str(fail.border_color.to_html(false).to_upper()).is_equal("B34700")
	assert_str(fail.bg_color.to_html(false).to_upper()).is_equal("FFA24C")
	for p2: String in ["CardPanel", "ModalPanel", "ToastPanel", "ChipPanel", "BubblePanel"]:
		assert_str((t.get_stylebox(&"panel", p2) as StyleBoxFlat).bg_color.to_html(false).to_upper()).override_failure_message(p2).is_equal("FFFFFF")


## 배치 불변: 보통·고대비 테마의 같은 자리 StyleBox 최소 크기(= 안쪽 여백)가 같다 — 포커스 링(겹쳐 그림)은 제외 · 글자 크기 두 값 모두
func test_hc_does_not_change_layout() -> void:
	for text_size: String in ["normal", "large"]:
		var a: Theme = _theme(false, text_size)
		var b: Theme = _theme(true, text_size)
		var checked: int = 0
		for type_name: String in a.get_stylebox_type_list():
			for sb_name: String in a.get_stylebox_list(type_name):
				if sb_name == "focus":
					continue
				assert_bool(b.has_stylebox(sb_name, type_name)).override_failure_message("%s.%s missing in hc" % [type_name, sb_name]).is_true()
				var ma: Vector2 = a.get_stylebox(sb_name, type_name).get_minimum_size()
				var mb: Vector2 = b.get_stylebox(sb_name, type_name).get_minimum_size()
				assert_vector(mb).override_failure_message("%s %s.%s %s -> %s" % [text_size, type_name, sb_name, ma, mb]).is_equal(ma)
				checked += 1
			for fs: String in a.get_font_size_list(type_name):
				assert_int(b.get_font_size(fs, type_name)).is_equal(a.get_font_size(fs, type_name))
		assert_int(checked).is_greater(40)
		assert_array(Array(b.get_stylebox_type_list())).contains_exactly_in_any_order(Array(a.get_stylebox_type_list()))


## 보통 테마 값(회귀 — 고대비 분기가 보통 값을 바꾸지 않았다). (그림 다듬기 D-193) 흰 단추 = 네 변 테두리 + 옆면(line), 카드 = 따뜻한 종이 —
## 전에는 옆면뿐이라 흰 카드 위 흰 단추가 아래 줄만 보였다
func test_normal_theme_is_unchanged() -> void:
	var t: Theme = _theme(false)
	assert_object(t.get_color(&"font_color", &"BodyLabel")).is_equal(UiTokens.INK)
	assert_object(t.get_color(&"font_color", &"CaptionLabel")).is_equal(UiTokens.INK_SOFT)
	assert_object(t.get_color(&"font_disabled_color", &"Button")).is_equal(UiTokens.INK_DISABLED)
	var n: StyleBoxFlat = t.get_stylebox(&"normal", &"Button") as StyleBoxFlat
	assert_object(n.bg_color).is_equal(UiTokens.PAPER)
	assert_int(n.border_width_left).is_equal(UiTokens.BORDER)
	assert_int(n.border_width_top).is_equal(UiTokens.BORDER)
	assert_int(n.border_width_bottom).is_equal(UiTokens.LIP)
	assert_object(n.border_color).is_equal(UiTokens.LINE)
	# 상태마다 다른 꼴: 누름 = 윗면이 내려앉고 옆면이 얇다 · 못 누름 = 옆면 없이 눌린 채. 네 상태의 최소 크기는 같다(누를 때 단추가 커지지 않는다)
	for bt: String in BUTTONS:
		var rest: StyleBoxFlat = t.get_stylebox(&"normal", bt) as StyleBoxFlat
		for st: String in ["hover", "pressed", "disabled"]:
			var sb: StyleBoxFlat = t.get_stylebox(StringName(st), bt) as StyleBoxFlat
			assert_vector(sb.get_minimum_size()).override_failure_message("%s.%s size" % [bt, st]).is_equal(rest.get_minimum_size())
			assert_bool(sb.bg_color == rest.bg_color and sb.border_width_bottom == rest.border_width_bottom) \
					.override_failure_message("%s.%s looks like normal" % [bt, st]).is_false()
		assert_int((t.get_stylebox(&"pressed", bt) as StyleBoxFlat).border_width_bottom).is_equal(UiTokens.LIP_PRESSED)
	var focus: StyleBoxFlat = t.get_stylebox(&"focus", &"Button") as StyleBoxFlat
	assert_int(focus.border_width_top).is_equal(3)
	assert_float(focus.expand_margin_top).is_equal(3.0)
	var card: StyleBoxFlat = t.get_stylebox(&"panel", &"CardPanel") as StyleBoxFlat
	assert_int(card.border_width_left).is_equal(UiTokens.BORDER)
	assert_object(card.border_color).is_equal(UiTokens.BORDER_SOFT)
	assert_object(card.bg_color).is_equal(UiTokens.PAPER_WARM)
	var fail: StyleBoxFlat = t.get_stylebox(&"panel", &"FailurePanel") as StyleBoxFlat
	assert_object(fail.border_color).is_equal(UiTokens.OOPS_ORANGE)
	assert_object(fail.bg_color).is_equal(UiTokens.PAPER_CREAM)
	assert_object((t.get_stylebox(&"panel", &"ModalPanel") as StyleBoxFlat).bg_color).is_equal(UiTokens.PAPER_CREAM)
	assert_object((t.get_stylebox(&"grabber_area", &"HSlider") as StyleBoxFlat).bg_color).is_equal(UiTokens.BRAND_BLUE)
	assert_int((t.get_stylebox(&"slider", &"HSlider") as StyleBoxFlat).border_width_left).is_equal(0)


## 색 묶음(UiTokens.PALETTE_TYPE): 토큰 이름 전부 · 두 값 · 상수 high_contrast·border_px·focus_px
func test_palette_type_carries_both_modes() -> void:
	var normal: Theme = _theme(false)
	var hc: Theme = _theme(true)
	var names: Array = UiTokens.palette(false).keys()
	assert_array(names).contains_exactly_in_any_order(UiTokens.palette(true).keys())
	assert_int(names.size()).is_greater_equal(20)
	for token: Variant in names:
		assert_bool(normal.has_color(StringName(token), UiTokens.PALETTE_TYPE)).override_failure_message(str(token)).is_true()
		assert_object(normal.get_color(StringName(token), UiTokens.PALETTE_TYPE)).is_equal(UiTokens.palette(false)[token])
		assert_object(hc.get_color(StringName(token), UiTokens.PALETTE_TYPE)).is_equal(UiTokens.palette(true)[token])
	assert_object(hc.get_color(&"ink", UiTokens.PALETTE_TYPE)).is_equal(Color("#000000"))
	assert_object(hc.get_color(&"paper_cream", UiTokens.PALETTE_TYPE)).is_equal(Color("#FFFFFF"))
	assert_object(normal.get_color(&"ink", UiTokens.PALETTE_TYPE)).is_equal(UiTokens.INK)
	assert_int(normal.get_constant(&"high_contrast", UiTokens.PALETTE_TYPE)).is_equal(0)
	assert_int(hc.get_constant(&"high_contrast", UiTokens.PALETTE_TYPE)).is_equal(1)
	assert_int(hc.get_constant(&"border_px", UiTokens.PALETTE_TYPE)).is_equal(3)
	assert_int(hc.get_constant(&"focus_px", UiTokens.PALETTE_TYPE)).is_equal(4)
	var o: ThemeOptions = ThemeOptions.for_settings("large", true)
	assert_object(o.color(&"brand_blue")).is_equal(UiTokens.HC_BRAND_BLUE)
	assert_bool(o.same_as(ThemeOptions.for_settings("large", true))).is_true()
	assert_bool(o.same_as(ThemeOptions.for_settings("large", false))).is_false()
	assert_int(o.font_size(UiTokens.FONT_BODY)).is_equal(ThemeOptions.for_text_size("large").font_size(UiTokens.FONT_BODY))


## dim()·sky()는 테마 색 묶음을 따른다(고대비 = 검정 α 0.75 · 흰 하늘) — 테마 없는 곳에서는 보통 토큰
func test_dim_and_sky_follow_the_palette() -> void:
	var host := Control.new()
	add_child(host)
	var dim: ColorRect = UiBuild.dim()
	var sky: TextureRect = UiBuild.sky()
	host.add_child(dim)
	host.add_child(sky)
	assert_object(dim.color).is_equal(UiTokens.DIM)
	assert_array((sky as UiBuild.ThemedSky).colors()).is_equal([UiTokens.SKY_TOP, UiTokens.SKY_BOTTOM])
	host.theme = _theme(true)
	await get_tree().process_frame
	assert_object(dim.color).is_equal(UiTokens.HC_DIM)
	assert_array((sky as UiBuild.ThemedSky).colors()).is_equal([UiTokens.HC_SKY_TOP, UiTokens.HC_SKY_BOTTOM])
	host.theme = _theme(false)
	await get_tree().process_frame
	assert_object(dim.color).is_equal(UiTokens.DIM)
	assert_array((sky as UiBuild.ThemedSky).colors()).is_equal([UiTokens.SKY_TOP, UiTokens.SKY_BOTTOM])
	host.queue_free()
