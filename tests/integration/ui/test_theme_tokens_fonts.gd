extends GdUnitTestSuite
## UX 자동 검사(A) headless — UI_UX_SPEC §11.2 UX-A04(테마 최소 글자) · UX-A05(토큰 대비 · 블록 9색 색각 모사 ΔE 보고) · UX-A11(글꼴 글자 범위),
## TEST_PLAN §2.1 X10. 판정 몸통 = tools/development/ui_check.gd(S-4 방법: WCAG 2.x 상대 휘도 · CIEDE2000 · Machado 2009 심각도 1.0 — 선형 RGB).
## **값의 출처**: 색 = 코드 정본 `UiTokens`(presentation/ui/theme/ui_tokens.gd — 상수 이름 = 토큰 이름 대문자·`.`→`_`)에 있으면 그 값, 아직 코드에
##   없는 토큰(danger·고대비 — P4가 더한다)은 UI_UX_SPEC §7.1 표의 값(이 파일 사본) — 코드에 생기면 저절로 코드 값을 잰다.
##   블록 9색 = **코드 값** `BlockStyles`(presentation/ui/theme/block_styles.gd — P3-J CR-F2, Queen D-061): 글자 대비·ΔE를 코드 값으로 재고,
##   정본 §7.2 표(SPEC_BLOCKS 사본)와 다르면 실패(정본 ↔ 코드 어긋남을 잡는다). 글자 크기·글꼴 = 실제 테마(ThemeFactory.build/fonts — UIManager가 거는 것과 같은 함수). 카탈로그 = CoreDataPort가 아는
##   모든 로케일·파일 + 의사 로케일 xx(P3 새 카탈로그 coding·editor·puzzle도 생기면 자동 포함) + (P4-I2 — E-9, UX-A11) 모듈 문장 res://modules/*/locales.
## **실물**: ThemeFactory·UiTokens·동봉 글꼴·Core 카탈로그·실제 W1 모듈 문장(ResModuleSource)·셸(UX-A04 화면 순회 — ShellFixture, 대역 TestServices).
##   **대역** 없음(UX-A05·A11).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const TOKENS_SCRIPT := "res://presentation/ui/theme/ui_tokens.gd"
## UI_UX_SPEC §7.1 색 토큰(사본) · 고대비(§7.1 끝)
const SPEC_TOKENS: Dictionary = {
	"ink": "#1E2A3B", "ink.soft": "#4A5A70", "ink.disabled": "#5B6B80", "paper": "#FFFFFF", "paper.cream": "#FFF7E6",
	"program.bg": "#EEF5FF", "sky.top": "#8FD3FF", "sky.bottom": "#EAF7FF", "brand.blue": "#1F6FE0", "brand.yellow": "#FFC83D",
	"go.green": "#3DDC84", "oops.orange": "#FFA24C", "warn.yellow": "#FFD43B", "danger": "#E5484D", "disabled.bg": "#DCE3EB",
	"white": "#FFFFFF", "hc.ink": "#000000", "hc.paper": "#FFFFFF",
}
## §7.1 "대비" 열의 글자–바탕 쌍: [글자, 바탕, 기준(UX-R11), 정본 실측값(S-4)]. 큰 굵은 글만 쓰는 쌍(ink.disabled · danger)은 3.0, 고대비 7.0
const SPEC_PAIRS: Array = [
	["ink", "paper", 4.5, 14.49], ["ink", "paper.cream", 4.5, 13.59], ["ink.soft", "paper", 4.5, 7.03], ["ink.soft", "program.bg", 4.5, 6.41],
	["ink.disabled", "disabled.bg", 3.0, 4.21], ["ink", "program.bg", 4.5, 13.20], ["ink", "sky.top", 4.5, 8.92], ["white", "brand.blue", 4.5, 4.76],
	["ink", "brand.yellow", 4.5, 9.37], ["ink", "go.green", 4.5, 8.12], ["ink", "oops.orange", 4.5, 7.26], ["ink", "warn.yellow", 4.5, 10.16],
	["white", "danger", 3.0, 3.91], ["hc.ink", "hc.paper", 7.0, 21.0],
]
## §7.2 블록 카테고리: [바탕(윗면), 글자, 정본 실측 대비] — 블록 글자는 대비 ≥ 4.5(§7.2 끝 줄)
const SPEC_BLOCKS: Dictionary = {
	"motion": ["#4FA8FF", "ink", 5.78], "action": ["#FFD43B", "ink", 10.16], "loop": ["#7448E0", "white", 5.61],
	"condition": ["#FF6FA8", "ink", 5.58], "sensor": ["#FFB3D0", "ink", 8.70], "function": ["#2FBF71", "ink", 6.08],
	"variable": ["#FF8A3D", "ink", 6.18], "math": ["#9FE8FF", "ink", 10.67], "logic": ["#4F5D75", "white", 6.66],
}
## §7.2 "색 구분도 실측"(S-4) — 블록 9색 최소 CIEDE2000: [값, 쌍] — 이 방법을 GDScript로 옮긴 것이 같은 값을 내는지(옮긴 계산 확인)
const SPEC_MIN_DE: Dictionary = {
	"normal": [14.4, "condition", "sensor"], "protan": [8.7, "function", "variable"], "deutan": [9.9, "condition", "sensor"],
	"tritan": [5.7, "condition", "variable"],
}


## 토큰 이름 → [Color, 출처("UiTokens"|"spec")]
func _token(name: String, consts: Dictionary) -> Array:
	var const_name := name.to_upper().replace(".", "_")
	if consts.has(const_name) and consts[const_name] is Color:
		return [consts[const_name] as Color, "UiTokens"]
	return [Color(String(SPEC_TOKENS[name])), "spec"]


## @test-id UX-A04
## 테마 최소 글자 ≥ 22 px, 본문 ≥ 24(UX-R09 — 버튼 ≥ 26 · 제목 40~56도 함께) — 실제 테마의 모든 글자 크기 항목 + 화면 순회(UIManager 화면 표 ×
## Regular·Compact × ko·en)에서 보이는 글자 컨트롤마다 실제로 쓰는 크기(테마 + 덮어쓰기) ≥ 22.
func test_theme_min_font_sizes() -> void:
	var sh: ShellFixture = await ScreenTour.open_shell(self)
	var theme: Theme = sh.ui().get_theme()
	var checked: Array[String] = []
	var problems: Array = Array(UiCheck.theme_font_problems(theme, checked))
	assert_int(checked.size()).override_failure_message("theme has no font sizes").is_greater_equal(5)
	assert_bool(theme.has_default_font_size()).is_true()
	var tour := ScreenTour.new()
	var count: Array[int] = [0]
	var visit := func(where: String, root: Node, _id: StringName) -> void:
		problems.append_array(Array(UiCheck.control_font_problems(root, where, count)))
	await tour.run(sh, visit)
	await sh.close()
	assert_array(sh.mem_log.unconsumed_errors()).override_failure_message(str(sh.mem_log.unconsumed_errors())).is_empty()
	assert_array(Array(tour.not_visited())).override_failure_message(str(tour.not_visited())).is_empty()
	assert_int(count[0]).override_failure_message("no text control measured").is_greater(0)
	assert_array(problems).override_failure_message("\n".join(problems) + "\nchecked: " + ", ".join(checked)).is_empty()


## @test-id UX-A05
## 토큰 대비 — 글자–바탕 ≥ 4.5(큰 굵은 글 ≥ 3.0), 고대비 ≥ 7.0(UX-R11): ① §7.1 쌍(코드 UiTokens 값, 없으면 정본 값) ② 실제 테마의 버튼 글자색 ↔
## 버튼 바탕(보통·올림·누름 ≥ 4.5 · 비활성 ≥ 3.0)과 글자 타입 색 ↔ 테마 패널 바탕(≥ 4.5 — 하늘 바탕 위 글자는 ①의 ink–sky 쌍)
## ③ 블록 9색 글자 ≥ 4.5. ④ 블록 9색 색각 모사 최소 ΔE를
## **보고**(판정 아님 — 출력 `UX_A05_DELTA_E`)하고, 옮긴 계산이 정본 S-4 실측값(대비 0.01·ΔE 0.05 안)을 그대로 내는지 확인한다.
func test_token_contrast_ratios() -> void:
	var consts: Dictionary = (load(TOKENS_SCRIPT) as Script).get_script_constant_map()
	var problems: Array = []
	var from_code := 0
	# ① §7.1 글자–바탕 쌍
	for p: Array in SPEC_PAIRS:
		var fg: Array = _token(String(p[0]), consts)
		var bg: Array = _token(String(p[1]), consts)
		if fg[1] == "UiTokens" or bg[1] == "UiTokens":
			from_code += 1
		var r: float = UiCheck.contrast_ratio(fg[0] as Color, bg[0] as Color)
		if r < float(p[2]):
			problems.append("%s(%s) on %s(%s): %.2f < %.1f" % [p[0], fg[1], p[1], bg[1], r, float(p[2])])
		var spec_r: float = UiCheck.contrast_ratio(Color(String(SPEC_TOKENS[p[0]])), Color(String(SPEC_TOKENS[p[1]])))
		if absf(spec_r - float(p[3])) > 0.01:
			problems.append("S-4 parity: %s on %s computes %.3f, spec says %.2f" % [p[0], p[1], spec_r, float(p[3])])
	assert_int(from_code).override_failure_message("no token pair was read from UiTokens").is_greater_equal(10)
	# ② 실제 테마
	var theme: Theme = ThemeFactory.build()
	var buttons := 0
	for t: String in theme.get_stylebox_type_list():
		if not theme.has_stylebox(&"normal", t) or not theme.has_color(&"font_color", t):
			continue
		buttons += 1
		for state: Array in [[&"normal", &"font_color", 4.5], [&"hover", &"font_hover_color", 4.5], [&"pressed", &"font_pressed_color", 4.5],
				[&"disabled", &"font_disabled_color", 3.0]]:
			var box := theme.get_stylebox(state[0] as StringName, t) as StyleBoxFlat
			if box == null or not theme.has_color(state[1] as StringName, t):
				continue
			var r: float = UiCheck.contrast_ratio(theme.get_color(state[1] as StringName, t), box.bg_color)
			if r < float(state[2]):
				problems.append("theme %s %s text on its background: %.2f < %.1f" % [t, state[0], r, float(state[2])])
	assert_int(buttons).override_failure_message("no button type found in the theme").is_greater_equal(3)
	var backs: Array[Color] = []
	for t: String in theme.get_stylebox_type_list():
		if not theme.has_stylebox(&"panel", t):
			continue
		var panel := theme.get_stylebox(&"panel", t) as StyleBoxFlat
		if panel != null and panel.bg_color.a >= 0.99 and not backs.has(panel.bg_color):
			backs.append(panel.bg_color)
	assert_int(backs.size()).override_failure_message("no opaque panel background in the theme").is_greater_equal(2)
	var labels := 0
	for t: String in theme.get_color_type_list():
		if not theme.has_color(&"font_color", t) or theme.has_stylebox(&"normal", t):
			continue
		labels += 1
		for bgc: Color in backs:
			var r: float = UiCheck.contrast_ratio(theme.get_color(&"font_color", t), bgc)
			if r < 4.5:
				problems.append("theme %s text on panel %s: %.2f < 4.5" % [t, bgc.to_html(false), r])
	assert_int(labels).override_failure_message("no label type found in the theme").is_greater_equal(3)
	# ③ 블록 9색 글자(코드 BlockStyles 값) · ④ 색각 모사 ΔE(보고 + 옮긴 계산 확인)
	var fills: Dictionary = {}
	assert_int(BlockStyles.names().size()).is_equal(SPEC_BLOCKS.size())
	for cat: String in SPEC_BLOCKS.keys():
		var row: Array = SPEC_BLOCKS[cat]
		var fill: Color = BlockStyles.fill_of(StringName(cat))
		fills[cat] = fill
		if fill.to_html(false) != Color(String(row[0])).to_html(false):
			problems.append("block %s fill in BlockStyles %s != spec §7.2 %s" % [cat, fill.to_html(false), String(row[0])])
		var text: Color = BlockStyles.text_of(StringName(cat))
		if text.to_html(false) != (_token(String(row[1]), consts)[0] as Color).to_html(false):
			problems.append("block %s text colour in BlockStyles %s != spec %s" % [cat, text.to_html(false), String(row[1])])
		var r: float = UiCheck.contrast_ratio(text, fill)
		if r < 4.5:
			problems.append("block %s label on %s: %.2f < 4.5" % [cat, fill.to_html(false), r])
		var spec_r: float = UiCheck.contrast_ratio(Color(String(SPEC_TOKENS[row[1]])), fill)
		if absf(spec_r - float(row[2])) > 0.01:
			problems.append("S-4 parity: block %s computes %.3f, spec says %.2f" % [cat, spec_r, float(row[2])])
	for vision: String in UiCheck.VISIONS:
		var best: Dictionary = UiCheck.min_delta_e(fills, vision)
		print("UX_A05_DELTA_E %s min=%.2f %s-%s" % [vision, float(best["value"]), best["a"], best["b"]])
		var want: Array = SPEC_MIN_DE[vision]
		var pair := PackedStringArray([String(want[1]), String(want[2])])
		pair.sort()
		if absf(float(best["value"]) - float(want[0])) > 0.05 or String(best["a"]) != pair[0] or String(best["b"]) != pair[1]:
			problems.append("S-4 parity: %s min ΔE %.2f %s-%s, spec says %.1f %s-%s" % [vision, float(best["value"]), best["a"], best["b"],
					float(want[0]), pair[0], pair[1]])
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


## (P4-I2 — PLAN 부록 C E-9) UX-A11이 열거하는 모듈 루트(출시 모듈 — res://modules/*/locales)
const MODULE_ROOT: String = "res://modules"
const MODULE_LOCALES: Array[String] = ["ko", "en"]


## (P4-I2 — E-9) 모듈 문장 → {"<locale>:<key>": 글}. 모듈 출처의 공개 경로(ResModuleSource 나열·읽기 → JsonCatalogLoader.parse — 부팅·검증기와 같은
## 파서, 로케일 = 파일 이름, 이름공간 = 모듈 ID). pseudo면 그 모듈 en에서 만든 의사 로케일 xx도(Core xx와 같은 PseudoLocale.build — 퍼즐 배치 시험 UX-A08이
## 모듈 문장 xx를 그 방법으로 등록해 그린다). 읽지 못한 파일 = "!<경로>" 키 · ko·en 파일이 없는 모듈 = "!<모듈>:no <locale>" 키(부르는 쪽이 실패로 본다)
static func module_catalog_texts(root: String, pseudo: bool = true) -> Dictionary:
	var src := ResModuleSource.new(root)
	var texts: Dictionary = {}
	for dir: String in src.list_module_dirs():
		var module_id: String = dir.get_file()
		var en_messages: Dictionary = {}
		var seen: Dictionary = {}
		for path: String in src.list_files(dir.path_join("locales"), PackedStringArray(["json"]), false):
			var loc: String = path.get_file().get_basename()
			var read: TextReadResult = src.read_text(path, ModuleValidator.MAX_LOCALE_BYTES)
			var r: Result = JsonCatalogLoader.parse(read.text, path, loc, module_id) if read.status == &"ok" else null
			if r == null or not r.ok:
				texts["!" + path] = ""
				continue
			seen[loc] = true
			var msgs: Dictionary = (r.value as Dictionary)["messages"]
			for k: Variant in msgs.keys():
				texts["%s:%s" % [loc, String(k)]] = String(msgs[k])
				if loc == "en":
					en_messages[k] = msgs[k]
		for need: String in MODULE_LOCALES:
			if not seen.has(need):
				texts["!%s:no %s" % [module_id, need]] = ""
		if pseudo:
			var xx: Dictionary = PseudoLocale.build(en_messages)
			for k2: Variant in xx.keys():
				texts["xx:%s" % String(k2)] = String(xx[k2])
	return texts


## @test-id UX-A11
## 글꼴 글자 범위 ⊇ 카탈로그 전체 글자(UI_UX_SPEC §7.4 ② · REQ-UI-903): CoreDataPort의 모든 로케일·카탈로그 + 의사 로케일 xx의 글자를 실제 테마가
## 쓰는 글꼴(ThemeFactory.fonts() — 제목 Jua → Pretendard 대체 사슬 · 본문 · 본문 굵게 + 테마에 걸린 모든 글꼴 항목)이 하나도 빠짐없이 그린다.
## 시스템 글꼴 대체는 꺼져 있으므로(.import) has_char = 실제로 그려지는 글자.
## **(P4-I2 — PLAN 부록 C E-9 · Queen D-074: 같은 ID — 요구 확장)** P4부터 **모듈 문장**(`res://modules/*/locales` — 지금 실제 W1 adventure_island
## ko·en + 그 en의 의사 로케일 xx)도 같은 글꼴로 그려야 한다(module_catalog_texts — 모듈 출처 공개 경로).
func test_fonts_cover_catalog_glyphs() -> void:
	var texts: Dictionary = UiCheck.core_catalog_texts(true)
	var module_texts: Dictionary = module_catalog_texts(MODULE_ROOT, true)
	var module_keys: int = 0
	for mk: Variant in module_texts.keys():
		if not String(mk).begins_with("!"):
			module_keys += 1
	assert_int(module_keys).override_failure_message("no module text under %s" % MODULE_ROOT).is_greater(0)
	var core_chars: int = UiCheck.text_codepoints(texts).size()
	texts.merge(module_texts)                                     # 키 = "<로케일>:<키>" — 모듈 키는 <module_id>.… 라 Core 키와 겹치지 않는다
	var unreadable: Array = []
	for k: Variant in texts.keys():
		if String(k).begins_with("!"):
			unreadable.append(String(k))
	assert_array(unreadable).override_failure_message("catalogs that did not parse: %s" % str(unreadable)).is_empty()
	var chars: Dictionary = UiCheck.text_codepoints(texts)
	assert_int(chars.size()).override_failure_message("too few catalog glyphs: %d" % chars.size()).is_greater(200)
	print("UX_A11_GLYPHS core_chars=%d with_modules=%d module_texts=%d root=%s" % [core_chars, chars.size(), module_keys, MODULE_ROOT])
	var locales: Dictionary = {}
	for k: Variant in texts.keys():
		locales[String(k).get_slice(":", 0)] = true
	assert_array(locales.keys()).contains(["ko", "en", "xx"])
	var fonts: Dictionary = {}
	var f: Dictionary = ThemeFactory.fonts()
	for k: Variant in f.keys():
		fonts["fonts().%s" % String(k)] = f[k]
	var theme: Theme = ThemeFactory.build()
	fonts["theme.default_font"] = theme.default_font
	for t: String in theme.get_font_type_list():
		for item: String in theme.get_font_list(t):
			fonts["theme.%s.%s" % [t, item]] = theme.get_font(item, t)
	assert_int(fonts.size()).is_greater_equal(4)
	var problems: Array = []
	for font_key: Variant in fonts.keys():
		var miss: PackedStringArray = UiCheck.missing_glyphs(fonts[font_key] as Font, chars)
		if not miss.is_empty():
			problems.append("%s lacks %d glyph(s):\n  %s" % [String(font_key), miss.size(), "\n  ".join(miss.slice(0, 20))])
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
