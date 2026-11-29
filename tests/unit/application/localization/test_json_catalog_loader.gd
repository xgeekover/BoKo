extends GdUnitTestSuite
## JsonCatalogLoader — `boko.locale` 해석·어휘 검사(DATA_MODEL §1.2 R-2·R-6, §3.3, BRIEF §8 B2). 계획 ID 없음(P1-C 보충).
## Godot JSON이 그냥 받아 주는 것(끝 쉼표·중복 키·앞자리 0)을 실제로 받아 준다는 것도 함께 고정한다(검사가 왜 필요한지의 근거).

const F := "res://localization/ko/ui.json"


func _doc(messages_json: String, locale: String = "ko", ns: String = "core") -> String:
	return '{"format": "boko.locale", "schema_version": 1, "locale": "%s", "namespace": "%s", "messages": %s}' % [locale, ns, messages_json]


func _codes(r: Result) -> Array:
	var out: Array = []
	if not r.ok and typeof(r.value) == TYPE_ARRAY:
		for e: Variant in r.value:
			out.append(String((e as BokoError).code))
	return out


func test_valid_document() -> void:
	var r := JsonCatalogLoader.parse(_doc('{"core.ui.run": "실행", "core.ui.stop": "멈춤"}'), F, "ko", "core")
	assert_bool(r.ok).is_true()
	var v: Dictionary = r.value
	assert_str(String(v["locale"])).is_equal("ko")
	assert_str(String(v["namespace"])).is_equal("core")
	assert_dict(v["messages"]).is_equal({"core.ui.run": "실행", "core.ui.stop": "멈춤"})
	assert_array(r.warnings).is_empty()


func test_godot_json_accepts_what_we_reject() -> void:
	# 근거 고정(F-4·F-5): Godot JSON은 중복 키를 뒤 값으로 덮고 끝 쉼표를 받아 준다
	var j := JSON.new()
	assert_int(j.parse('{"a": 1, "a": 2}')).is_equal(OK)
	assert_int(int((j.data as Dictionary)["a"])).is_equal(2)
	assert_int(j.parse('{"a": [1, 2,],}')).is_equal(OK)


func test_duplicate_key_rejected_even_when_escaped() -> void:
	var r := JsonCatalogLoader.parse(_doc('{"core.ui.run": "실행",\n "core.ui.run": "달려"}'), F, "ko", "core")
	assert_bool(r.ok).is_false()
	assert_array(_codes(r)).contains(["JSON_DUPLICATE_KEY"])
	var first: BokoError = (r.value as Array)[0]
	assert_int(int(first.args["line"])).is_equal(2)
	assert_str(String(first.args["key"])).is_equal("core.ui.run")
	# 이스케이프를 풀면 같은 키("r" = "r")
	var r2 := JsonCatalogLoader.parse(_doc('{"core.ui.run": "a", "core.ui.\\u0072un": "b"}'), F, "ko", "core")
	assert_array(_codes(r2)).contains(["JSON_DUPLICATE_KEY"])
	# 다른 객체의 같은 키는 중복이 아니다
	var lex := JsonCatalogLoader.lexical_issues('{"a": {"k": 1}, "b": {"k": 2}}', F)
	assert_array(lex).is_empty()


func test_trailing_comma_and_leading_zero_rejected() -> void:
	var r := JsonCatalogLoader.parse(_doc('{"core.ui.run": "실행",}'), F, "ko", "core")
	assert_array(_codes(r)).contains(["JSON_TRAILING_COMMA"])
	var lex := JsonCatalogLoader.lexical_issues('{"a": [1, 2, ], "b": 007, "c": -01, "d": 0.5, "e": 10, "f": "007"}', F)
	var codes: Array = []
	for e: BokoError in lex:
		codes.append(String(e.code))
	assert_array(codes).contains_exactly_in_any_order(["JSON_TRAILING_COMMA", "JSON_NONSTANDARD_NUMBER", "JSON_NONSTANDARD_NUMBER"])


func test_strict_lexical_can_be_skipped() -> void:
	# 릴리스 builtin 부팅 생략 경로(D-034) — Core는 언제나 strict로 부른다
	var r := JsonCatalogLoader.parse(_doc('{"core.ui.run": "실행",}'), F, "ko", "core", false)
	assert_bool(r.ok).is_true()


func test_bom_parse_error_not_object() -> void:
	var bom := JsonCatalogLoader.parse(String.chr(0xFEFF) + _doc('{"core.ui.run": "x"}'), F, "ko", "core")
	assert_array(_codes(bom)).is_equal(["JSON_BOM"])
	var broken := JsonCatalogLoader.parse('{"format": "boko.locale",\n "messages": {', F, "ko", "core")
	assert_array(_codes(broken)).is_equal(["JSON_PARSE_ERROR"])
	assert_int(int(((broken.value as Array)[0] as BokoError).args["line"])).is_greater(0)
	assert_array(_codes(JsonCatalogLoader.parse('["a"]', F, "ko", "core"))).is_equal(["JSON_NOT_OBJECT"])


func test_depth_limit() -> void:
	var deep := "[".repeat(70) + "]".repeat(70)
	var lex := JsonCatalogLoader.lexical_issues(deep, F)
	assert_int(lex.size()).is_equal(1)
	assert_str(String(lex[0].code)).is_equal("JSON_DEPTH_EXCEEDED")


func test_header_fields() -> void:
	var r := JsonCatalogLoader.parse('{"format": "boko.world", "schema_version": 2, "locale": "en", "namespace": "sky", "messages": []}', F, "ko",
			"core")
	assert_array(_codes(r)).contains_exactly_in_any_order(["F_BAD_FORMAT", "VERSION_SCHEMA_UNSUPPORTED", "LOC_LOCALE_FILE_MISMATCH",
			"LOC_NAMESPACE_MISMATCH", "F_WRONG_TYPE"])
	var missing := JsonCatalogLoader.parse('{}', F, "ko", "core")
	assert_int(_codes(missing).count("F_MISSING_FIELD")).is_equal(5)
	var not_int := JsonCatalogLoader.parse('{"format": "boko.locale", "schema_version": 1.5, "locale": "ko", "namespace": "core", "messages": {}}',
			F, "ko", "core")
	assert_array(_codes(not_int)).is_equal(["F_NOT_INTEGER"])
	# 1.0은 정수로 받는다(§1.3)
	var one := JsonCatalogLoader.parse('{"format": "boko.locale", "schema_version": 1.0, "locale": "ko", "namespace": "core", "messages": {}}',
			F, "ko", "core")
	assert_bool(one.ok).is_true()


func test_message_rules_map_to_module_codes() -> void:
	var r := JsonCatalogLoader.parse(_doc('{"core.ui": "a", "sky.ui.run": "b", "core.sfx.bell": "c", "core.ui.empty": "", ' +
			'"core.ui.num": "{0}개", "core.ui.n": 3}'), F, "ko", "core")
	assert_array(_codes(r)).contains_exactly_in_any_order(["LOC_BAD_KEY", "LOC_FOREIGN_KEY", "LOC_ASSET_KEY", "LOC_EMPTY_MESSAGE",
			"LOC_BAD_PLACEHOLDER", "F_WRONG_TYPE"])
	var long_msg := JsonCatalogLoader.parse(_doc('{"core.ui.long": "%s"}' % "가".repeat(2001)), F, "ko", "core")
	assert_array(_codes(long_msg)).is_equal(["LOC_MESSAGE_TOO_LONG"])


func test_warnings_url_and_unknown_field_do_not_fail() -> void:
	var text := '{"format": "boko.locale", "schema_version": 1, "locale": "ko", "namespace": "core", "x_memo": 1, "note": "n", "extra": 2, ' + \
			'"messages": {"core.ui.link": "보러 가기 https://example.org"}}'
	var r := JsonCatalogLoader.parse(text, F, "ko", "core")
	assert_bool(r.ok).is_true()
	var codes: Array = []
	for w: BokoError in r.warnings:
		codes.append(String(w.code))
	assert_array(codes).contains_exactly_in_any_order(["F_UNKNOWN_FIELD", "LOC_URL_IN_TEXT"])


# 수정 라운드 F-07(D-044 정리 — "같은 함정 검사를 두 벌 두지 않는다"): 카탈로그 어휘 검사 = domain StrictJsonScanner 결과를
# 문제 코드·줄·키만 옮긴 것. 두 벌이던 때는 깊이 초과 뒤 문제를 놓치는 등 결과가 달랐다(깊이 초과에서 바로 멈춤).
func test_lexical_check_is_the_domain_scanner() -> void:
	var corpus: Array[String] = [
		'{"a": 1, "a": 2}',
		'{"a": {"k": 1}, "b": {"k": 2}}',
		'{"core.ui.run": "a", "core.ui.\\u0072un": "b"}',
		'{"a": [1, 2, ], "b": 007, "c": -01, "d": 0.5, "e": 10, "f": "007"}',
		'{"q": "say \\"hi\\"", "q": "x"}',
		'{\n "a": 1,\n "b": [\n  1,\n ],\n}',
		"[".repeat(66) + "1," + "]".repeat(66),
		'{"ok": [true, false, null, -0, 1e05, 2.5E-3]}',
	]
	for text: String in corpus:
		var want: Array = []
		for li: LexIssue in StrictJsonScanner.scan(text.to_utf8_buffer()):
			want.append("%s@%d" % [String(li.code), li.line])
		var got: Array = []
		for e: BokoError in JsonCatalogLoader.lexical_issues(text, F):
			got.append("%s@%d" % [String(e.code), int(e.args.get("line", 0))])
		assert_array(got).override_failure_message("%s\nloader %s\nscanner %s" % [text.substr(0, 80), str(got), str(want)]) \
				.contains_exactly(want)


func test_failure_shape() -> void:
	var r := JsonCatalogLoader.parse(_doc('{"core.ui": "a"}'), F, "ko", "core")
	assert_bool(r.ok).is_false()
	assert_str(String(r.error.code)).is_equal("catalog_invalid")
	assert_object(r.error.cause).is_not_null()
	assert_str(String(r.error.cause.code)).is_equal("LOC_BAD_KEY")
	assert_str(String(r.error.cause.args["file"])).is_equal(F)
