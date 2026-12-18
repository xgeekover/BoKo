extends GdUnitTestSuite
## LocKey(DATA_MODEL §3.1·§3.2 키 규칙)·PseudoLocale(UI_UX_SPEC §9.3 L-4) 단위 시험. 계획 ID 없음(P1-C 보충 — 실물 domain 코드).


func test_key_regex_minimum_three_segments() -> void:
	for ok: String in ["core.ui.run", "adventure_island.stage.s01.title", "core.a.b", "a0_.b_1.c2"]:
		assert_bool(LocKey.is_valid(ok)).override_failure_message(ok).is_true()
	for bad: String in ["", "core.ui", "core..run", ".core.ui.run", "core.ui.run.", "Core.ui.run", "core.ui.run-x", "core.ui. run",
			"코어.ui.run", "core/ui/run"]:
		assert_bool(LocKey.is_valid(bad)).override_failure_message(bad).is_false()


func test_namespace_and_asset_prefix() -> void:
	assert_str(LocKey.namespace_of("core.ui.run")).is_equal("core")
	assert_str(LocKey.namespace_of("sky_garden.world.name")).is_equal("sky_garden")
	for k: String in ["core.sfx.wind_bell", "core.mesh.tree", "core.mat.grass", "core.tex.sky", "core.music.title", "core.fx.pop",
			"core.rig.boko", "core.visual.cloud"]:
		assert_bool(LocKey.is_asset_key(k)).override_failure_message(k).is_true()
	assert_bool(LocKey.is_asset_key("core.ui.sfx_volume")).is_false()


func test_placeholders_sorted_unique_named_only() -> void:
	assert_array(Array(LocKey.placeholders("{b} 그리고 {a}, 다시 {b}"))).is_equal(["a", "b"])
	assert_array(Array(LocKey.placeholders("{used}/{max}"))).is_equal(["max", "used"])
	assert_array(Array(LocKey.placeholders("값 {0} {Name} {}"))).is_empty()
	assert_bool(LocKey.has_numeric_placeholder("값 {0}")).is_true()
	assert_bool(LocKey.has_numeric_placeholder("값 {count}")).is_false()


func test_check_entry_codes() -> void:
	assert_array(Array(LocKey.check_entry("core.ui.run", "실행", "core"))).is_empty()
	assert_array(Array(LocKey.check_entry("core.ui", "x", "core"))).contains(["key_invalid"])
	assert_array(Array(LocKey.check_entry("other.ui.run", "x", "core"))).contains(["namespace_mismatch"])
	assert_array(Array(LocKey.check_entry("core.ui.run", "x", "sky_garden"))).contains(["namespace_mismatch"])
	assert_array(Array(LocKey.check_entry("core.sfx.bell", "x", "core"))).contains(["asset_key"])
	assert_array(Array(LocKey.check_entry("core.ui.run", "   ", "core"))).contains(["value_empty"])
	assert_array(Array(LocKey.check_entry("core.ui.run", 3, "core"))).contains(["value_not_string"])
	assert_array(Array(LocKey.check_entry("core.ui.run", "x".repeat(2001), "core"))).contains(["value_too_long"])
	assert_array(Array(LocKey.check_entry("core.ui.run", "x".repeat(2000), "core"))).is_empty()
	assert_array(Array(LocKey.check_entry("core.ui.run", "{0}개", "core"))).contains(["numeric_placeholder"])


func test_url_marker() -> void:
	assert_bool(LocKey.has_url("보러 가기 https://example.org")).is_true()
	assert_bool(LocKey.has_url("WWW.example")).is_true()
	assert_bool(LocKey.has_url("보코가 웃어요")).is_false()


## (P6-F2 BUG-0083 보조 — 회귀 표지는 읽어 주기 어댑터 쪽) 글 안 태그 꼴 · 제어 문자 찾기(모듈 검증기 LOC_BAD_VALUE의 근거)
func test_markup_and_control_char_markers() -> void:
	for t: String in ["<b>굵게</b>", "a</i>", "<silence msec=\"9\"/>", "<!-- x -->", "<?xml v?>", "x<volume level=\"1\">"]:
		assert_bool(LocKey.has_markup(t)).override_failure_message(t).is_true()
	for t2: String in ["작다(<)", "크기 > 4", "a < b > c", "<3", "<", "x <b", "1<2>", "Island Tour & Treasure Quest", "&lt;b&gt;"]:
		assert_bool(LocKey.has_markup(t2)).override_failure_message(t2).is_false()
	for t3: String in ["a\nb", "a\tb", "a\u0001", "a\u007F", "a\u0085", "a\u202Eb", "a\u2069"]:
		assert_bool(LocKey.has_control_char(t3)).override_failure_message(t3.c_escape()).is_true()
	for t4: String in ["보코가 웃어요", "작다(<)", "{name} 안녕!", "가\u00A0나"]:
		assert_bool(LocKey.has_control_char(t4)).override_failure_message(t4).is_false()


func test_pseudo_expand_accents_length_and_brackets() -> void:
	var src := "Run again"
	var p := PseudoLocale.expand(src)
	assert_bool(PseudoLocale.is_pseudo(p)).is_true()
	assert_str(p).starts_with(PseudoLocale.OPEN).ends_with(PseudoLocale.CLOSE)
	var body := p.trim_prefix(PseudoLocale.OPEN).trim_suffix(PseudoLocale.CLOSE)
	assert_int(body.length()).is_greater_equal(ceili(src.length() * PseudoLocale.EXPAND_RATIO))
	assert_str(body).starts_with("Rúñ ágáíñ")
	# 악센트 뒤에는 ASCII 소문자 a e i o u n c가 남지 않는다(꾸밈 글자만)
	for ch: String in ["a", "e", "i", "o", "u", "n", "c"]:
		assert_bool(body.contains(ch)).override_failure_message(ch).is_false()


func test_pseudo_keeps_placeholders_formattable() -> void:
	var p := PseudoLocale.expand("Stars {count} of {max}")
	assert_str(p).contains("{count}").contains("{max}")
	assert_array(Array(LocKey.placeholders(p))).is_equal(["count", "max"])
	assert_str(p.format({"count": 2, "max": 3})).contains("2").contains("3").not_contains("{count}")


func test_pseudo_build_maps_every_key() -> void:
	var src := {"core.ui.run": "Run", "core.ui.stop": "Stop"}
	var out := PseudoLocale.build(src)
	assert_array(out.keys()).contains_exactly_in_any_order(["core.ui.run", "core.ui.stop"])
	assert_str(String(out["core.ui.run"])).is_equal(PseudoLocale.expand("Run"))
	assert_str(PseudoLocale.expand("")).is_equal(PseudoLocale.OPEN + PseudoLocale.PAD + PseudoLocale.CLOSE)
