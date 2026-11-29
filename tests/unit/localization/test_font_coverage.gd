extends GdUnitTestSuite
## 동봉 글꼴(OD-03: Jua = 제목·버튼·블록, Pretendard = 본문·숫자)이 Core 카탈로그 ko·en의 **모든 글자**를 그리는가
## (UI_UX_SPEC §7.4 ② · §9.3 L-6 — 그 검사 ID는 UX-A11(Phase 3)이라 여기서는 태그를 달지 않는다, N-C09).
## 기본 글꼴엔 한글이 없다(BRIEF §8) · 글꼴을 얕게 duplicate()하면 글리프가 깨진다(BRIEF §8) → 대체 사슬은 FontVariation을 새로 만든다.
## 실물 글꼴 파일(.ttf/.otf → 가져온 FontFile)과 실제 카탈로그 파일만 쓴다.

const JUA := "res://assets/fonts/Jua-Regular.ttf"
const PRE_REGULAR := "res://assets/fonts/Pretendard-Regular.otf"
const PRE_BOLD := "res://assets/fonts/Pretendard-Bold.otf"


## 코드 포인트 → 처음 나온 "locale:key". 공백·줄바꿈·탭은 글리프가 필요 없어 뺀다.
func _catalog_chars(include_pseudo: bool = false) -> Dictionary:
	var loader := CoreDataLoader.new()
	var out: Dictionary = {}
	var en_messages: Dictionary = {}
	for loc: String in ["ko", "en"]:
		for path: String in loader.list_catalog_files(loc):
			var r := JsonCatalogLoader.parse(loader.read_catalog(path).text, path, loc, "core")
			assert_bool(r.ok).override_failure_message(path).is_true()
			if not r.ok:
				continue
			var msgs: Dictionary = (r.value as Dictionary)["messages"]
			for k: Variant in msgs.keys():
				if loc == "en":
					en_messages[k] = msgs[k]
				_add_chars(out, String(msgs[k]), "%s:%s" % [loc, String(k)])
	if include_pseudo:
		var xx := PseudoLocale.build(en_messages)
		for k: Variant in xx.keys():
			_add_chars(out, String(xx[k]), "xx:%s" % String(k))
	return out


func _add_chars(out: Dictionary, text: String, where: String) -> void:
	for i: int in range(text.length()):
		var c := text.unicode_at(i)
		if c == 32 or c == 10 or c == 9 or c == 13:
			continue
		if not out.has(c):
			out[c] = where


func _missing(font: Font, chars: Dictionary) -> PackedStringArray:
	var miss := PackedStringArray()
	for c: Variant in chars.keys():
		if not font.has_char(int(c)):
			miss.append("U+%04X '%s' (%s)" % [int(c), String.chr(int(c)), String(chars[c])])
	miss.sort()
	return miss


func test_fonts_are_bundled_with_ofl_license() -> void:
	for p: String in [JUA, PRE_REGULAR, PRE_BOLD]:
		var f: FontFile = load(p)
		assert_object(f).override_failure_message(p).is_not_null()
	assert_str((load(JUA) as FontFile).get_font_name()).is_equal("Jua")
	assert_str((load(PRE_REGULAR) as FontFile).get_font_name()).is_equal("Pretendard")
	for lic: String in ["res://assets/fonts/Jua-OFL.txt", "res://assets/fonts/Pretendard-LICENSE.txt"]:
		assert_str(FileAccess.get_file_as_string(lic)).override_failure_message(lic).contains("SIL OPEN FONT LICENSE Version 1.1")
	# 기본 글꼴(엔진 내장)에는 한글이 없다 — 그래서 동봉이 필요하다(BRIEF §8)
	assert_bool(ThemeDB.fallback_font.has_char(0xAC00)).is_false()


func test_pretendard_covers_every_catalog_char() -> void:
	var chars := _catalog_chars(true)
	assert_int(chars.size()).is_greater(50)
	for p: String in [PRE_REGULAR, PRE_BOLD]:
		var miss := _missing(load(p) as Font, chars)
		assert_array(Array(miss)).override_failure_message("%s lacks:\n%s" % [p, "\n".join(miss)]).is_empty()


func test_jua_covers_catalog_hangul_and_ascii() -> void:
	# Jua는 한글 2,367자(KS X 1001 수준)·ASCII만 있다(P1-C 실측) — 카탈로그의 한글·영문은 Jua 자기 글리프로 그려져야 한다
	# (제목·버튼에서 한 낱말 안에 글꼴이 섞이지 않게). 그 밖 기호(– · … 【】 악센트)는 대체 글꼴 Pretendard가 그린다(다음 시험).
	var chars := _catalog_chars(false)
	var core_chars: Dictionary = {}
	for c: Variant in chars.keys():
		var cp := int(c)
		if (cp >= 0xAC00 and cp <= 0xD7A3) or (cp >= 0x21 and cp <= 0x7E):
			core_chars[c] = chars[c]
	assert_int(core_chars.size()).is_greater(30)
	var miss := _missing(load(JUA) as Font, core_chars)
	assert_array(Array(miss)).override_failure_message("Jua lacks (rewrite the text or accept a mixed glyph):\n" + "\n".join(miss)).is_empty()


func test_title_chain_with_pretendard_fallback_covers_everything() -> void:
	# UI_UX_SPEC §7.8 "대체 글꼴 순서: 자기 → Pretendard" — 얕은 duplicate() 대신 새 FontVariation(BRIEF §8)
	var chain := FontVariation.new()
	chain.base_font = load(JUA) as Font
	chain.fallbacks = [load(PRE_REGULAR) as Font]
	var chars := _catalog_chars(true)
	var miss := _missing(chain, chars)
	assert_array(Array(miss)).override_failure_message("\n".join(miss)).is_empty()
	# Jua만으로는 안 되는 글자가 실제로 있다(대체가 필요한 이유 — 제품명의 "–"·핵심 메시지의 "·")
	assert_bool((load(JUA) as Font).has_char(0x2013)).is_false()
	assert_bool(chain.has_char(0x2013)).is_true()
	assert_bool(chain.has_char(0x00B7)).is_true()


# 수정 라운드 F-09(Q-E5): 시스템 글꼴 대체 끔은 글꼴 `.import`(Godot 표준 위치) 한 곳에서 — 에디터 미리보기·모든 사용처가 같은 값,
# 실행 중 코드(ThemeFactory)가 따로 바꾸지 않는다. 계획 표 밖 회귀(ID 없음).
func test_system_font_fallback_off_in_import_settings_only() -> void:
	for path: String in [JUA, PRE_REGULAR, PRE_BOLD]:
		var imp := FileAccess.get_file_as_string(path + ".import")
		assert_str(imp).override_failure_message(path + ".import").contains("\nallow_system_fallback=false\n")
		# 캐시를 거치지 않고 새로 불러온 리소스도 꺼져 있다(실행 중 누가 바꾼 값이 아니라 가져오기 결과)
		var fresh: FontFile = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as FontFile
		assert_bool(fresh.allow_system_fallback).override_failure_message(path).is_false()
	var factory := FileAccess.get_file_as_string("res://presentation/ui/theme/theme_factory.gd")
	assert_str(factory).override_failure_message("ThemeFactory must not set allow_system_fallback at runtime") \
			.not_contains("allow_system_fallback =")
