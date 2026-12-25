extends GdUnitTestSuite
## (그림 다듬기 — D-193, 계획 ID 없음) 로고 글자 BrandLogo · 제품 이름 리본 BrandRibbon — 그림으로 그려도 **글은 진짜 Label**이다(공식 문구 그대로 · 번역 · 읽어 주기).
## 자리: 로고 폭 = 글 폭(두 언어), 폭 상한을 주면 그 안으로 줄어든다. 색 · 모양은 여기서 보지 못한다.

const BRAND: Dictionary = {"ko": "보코", "en": "BoKo"}
const PRODUCT: String = "BoKo – Coding Adventure"

var _host: Control = null
var _locale: String = ""
var _added: Array[Translation] = []


func before_test() -> void:
	_locale = TranslationServer.get_locale()
	for loc: String in BRAND.keys():
		var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/%s/brand.json" % loc))
		var tr_doc := Translation.new()
		tr_doc.locale = loc
		for key: String in (doc["messages"] as Dictionary).keys():
			tr_doc.add_message(key, String(doc["messages"][key]))
		TranslationServer.add_translation(tr_doc)
		_added.append(tr_doc)
	_host = auto_free(Control.new()) as Control
	_host.theme = ThemeFactory.build()
	_host.size = Vector2(1280, 720)
	add_child(_host)


func after_test() -> void:
	for t: Translation in _added:
		TranslationServer.remove_translation(t)
	_added.clear()
	TranslationServer.set_locale(_locale)


func test_the_logo_and_the_ribbon_keep_the_official_texts() -> void:
	var logo := BrandLogo.new()
	_host.add_child(logo)
	var ribbon := BrandRibbon.new()
	_host.add_child(ribbon)
	var product := ribbon.find_child("ProductName", true, false) as Label
	for loc: String in BRAND.keys():
		TranslationServer.set_locale(loc)
		await get_tree().process_frame
		assert_str(logo.atr(logo.text)).is_equal(String(BRAND[loc]))
		assert_str(product.atr(product.text)).is_equal(PRODUCT)
	assert_bool(logo is Label and logo.is_visible_in_tree() and product.is_visible_in_tree()).is_true()


func test_the_logo_is_as_wide_as_its_text_and_respects_the_limit() -> void:
	var logo := BrandLogo.new()
	logo.letter_px = 120
	_host.add_child(logo)
	var widths: Array[float] = []
	for loc: String in BRAND.keys():
		TranslationServer.set_locale(loc)
		await get_tree().process_frame
		logo.max_width = 0.0
		widths.append(logo.custom_minimum_size.x)
		logo.size = logo.custom_minimum_size
		assert_int(logo.shown_px()).is_equal(120)
		logo.max_width = 100.0
		assert_float(logo.custom_minimum_size.x).is_equal(100.0)
		logo.size = Vector2(100.0, logo.size.y)
		assert_int(logo.shown_px()).is_less(120)
	assert_float(widths[1]).override_failure_message("BoKo %.0f is not wider than 보코 %.0f" % [widths[1], widths[0]]).is_greater(widths[0])
