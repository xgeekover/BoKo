extends GdUnitTestSuite
## StrictJsonScanner(MODULE_SYSTEM §3.5.3, DATA_MODEL R-2·R-6) — Godot JSON이 통과시키는 것만 잡는가.
## 계획 ID 없음(같은 사례의 계획 케이스는 P4 모듈 그룹 — 태그하지 않는다).


func _scan(text: String) -> Array[LexIssue]:
	return StrictJsonScanner.scan(text.to_utf8_buffer())


func _codes(issues: Array[LexIssue]) -> PackedStringArray:
	var out := PackedStringArray()
	for i: LexIssue in issues:
		out.append(String(i.code))
	return out


func test_godot_json_accepts_what_the_scanner_rejects() -> void:
	# 전제 실측: Godot는 중복 키(뒤 값)·끝 쉼표·앞자리 0을 받아 준다(BRIEF §8 B2)
	var j := JSON.new()
	assert_int(j.parse('{"a": 1, "a": 2,}')).is_equal(OK)
	assert_float(float((j.data as Dictionary)["a"])).is_equal(2.0)
	assert_int(j.parse('{"v": 01}')).is_equal(OK)


func test_duplicate_key_top_level_with_lines() -> void:
	var issues := _scan('{\n  "module_version": "1.0.0",\n  "module_version": "2.0.0"\n}')
	assert_array(_codes(issues)).contains_exactly(["JSON_DUPLICATE_KEY"])
	assert_int(issues[0].line).is_equal(3)
	assert_int(issues[0].first_line).is_equal(2)
	assert_str(issues[0].detail).is_equal("module_version")
	assert_str(issues[0].json_path).is_equal("$.module_version")


func test_duplicate_key_nested_and_inside_array_objects() -> void:
	var issues := _scan('{"x": {"k": 1, "k": 2}, "arr": [{"q": 1}, {"q": 1, "q": 2}]}')
	assert_array(_codes(issues)).contains_exactly(["JSON_DUPLICATE_KEY", "JSON_DUPLICATE_KEY"])
	assert_str(issues[0].json_path).is_equal("$.x.k")
	assert_str(issues[1].json_path).is_equal("$.arr[1].q")


func test_same_key_in_different_objects_is_fine() -> void:
	assert_array(_scan('{"a": {"k": 1}, "b": {"k": 2}, "c": [{"k": 1}, {"k": 2}]}')).is_empty()


func test_escaped_keys_compare_unescaped() -> void:
	assert_array(_codes(_scan('{"a": 1, "\\u0061": 2}'))).contains_exactly(["JSON_DUPLICATE_KEY"])
	assert_array(_codes(_scan('{"g\\"h": 1, "g\\"h": 2}'))).contains_exactly(["JSON_DUPLICATE_KEY"])
	assert_array(_scan('{"g\\"h": 1, "gh": 2}')).is_empty()


func test_trailing_commas_object_and_array() -> void:
	var issues := _scan('{"a": [1, 2,],\n "b": 3,\n}')
	assert_array(_codes(issues)).contains_exactly(["JSON_TRAILING_COMMA", "JSON_TRAILING_COMMA"])
	assert_str(issues[0].detail).is_equal("]")
	assert_str(issues[0].json_path).is_equal("$.a")
	assert_str(issues[1].detail).is_equal("}")
	assert_int(issues[1].line).is_equal(2)


func test_nonstandard_numbers_and_standard_ones() -> void:
	var issues := _scan('{"v": 01, "w": [1, 007]}')
	assert_array(_codes(issues)).contains_exactly(["JSON_NONSTANDARD_NUMBER", "JSON_NONSTANDARD_NUMBER"])
	assert_str(issues[0].detail).is_equal("01")
	assert_str(issues[0].json_path).is_equal("$.v")
	assert_str(issues[1].json_path).is_equal("$.w[1]")
	assert_array(_scan('{"a": 0, "b": -0.5, "c": 1e2, "d": 3.0, "e": -12E-3, "f": true, "g": null}')).is_empty()


func test_depth_limit() -> void:
	var deep65: String = "[".repeat(65) + "]".repeat(65)
	var deep64: String = "[".repeat(64) + "]".repeat(64)
	assert_array(_codes(_scan(deep65))).contains_exactly(["JSON_DEPTH_EXCEEDED"])
	assert_array(_scan(deep64)).is_empty()


func test_tricky_strings_have_no_false_positives() -> void:
	var text: String = '{"s": "},], \\"x\\": 1,", "t": "한글, 쉼표 ]", "u": "\\\\", "v": ["a,", "b"]}'
	var j := JSON.new()
	assert_int(j.parse(text)).is_equal(OK)
	assert_array(_scan(text)).is_empty()
