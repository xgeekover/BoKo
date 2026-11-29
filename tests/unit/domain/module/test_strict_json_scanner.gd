extends GdUnitTestSuite
## StrictJsonScanner(MODULE_SYSTEM §3.5.3, DATA_MODEL R-2·R-6) — Godot JSON이 통과시키는 것만 잡는가.
## 계획 ID 없음(같은 사례의 계획 케이스는 P4 모듈 그룹 — 태그하지 않는다).

## 980 KB·문제 14만 개 파일 한 번 훑기의 상한(ms). 개발 머신(M4) 실측의 몇 배 — 이차 시간(약 11 s)만 확실히 잡는다.
const LARGE_SCAN_BUDGET_MS: int = 3000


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


## 서로게이트 쌍 이스케이프 키는 Godot처럼 글자 하나로 풀어 비교한다 — Godot는 두 키를 같게 보고 뒤 값으로 덮는다
## (MODULE_SYSTEM §3.5.3 "이스케이프를 풀어 비교", §3.4.2 JSON_DUPLICATE_KEY). 반쪽 서로게이트를 만들며 엔진 오류를 찍지도 않는다.
func test_surrogate_pair_escape_key_duplicates_literal_key() -> void:
	var text: String = '{"\\ud83d\\ude00": 1, "😀": 2, "\\uD83D\\uDE01": 3, "😁x": 4}'
	var j := JSON.new()
	assert_int(j.parse(text)).is_equal(OK)
	assert_int((j.data as Dictionary).size()).is_equal(3)   # 전제 실측: Godot는 앞의 두 키를 하나로 합친다
	var capture := EngineErrorCapture.new()
	capture.install()
	var issues := _scan(text)
	capture.uninstall()
	assert_int(capture.error_count()).override_failure_message("scanner printed engine errors").is_equal(0)
	assert_array(_codes(issues)).contains_exactly(["JSON_DUPLICATE_KEY"])
	if issues.size() == 1:
		assert_str(issues[0].detail).is_equal("😀")
		assert_str(issues[0].json_path).is_equal("$.😀")


## 문자열 안의 날 제어 문자(U+0000–U+001F)와 문자열 밖의 공백 아닌 제어 문자 — Godot는 받아 주지만 표준 JSON(RFC 8259 §7·§2)은
## 거부한다(MODULE_SYSTEM §3.5.1 이식성). 이스케이프한 \n·\t, 문자열 밖 공백(스페이스·탭·LF·CR)은 문제가 아니다.
func test_raw_control_characters_are_rejected() -> void:
	var cases: Dictionary = {
		'{"a": "x\ny"}': ["$.a", 1, "U+000A"],
		'{"a": "x\u0001y"}': ["$.a", 1, "U+0001"],
		'{"a\tb": 1}': ["$.a\tb", 1, "U+0009"],
		'{"k": [1, "\r"]}': ["$.k[1]", 1, "U+000D"],
		'{"a": 1}\u0001': ["$", 1, "U+0001"],
		'{\n"a"\u000b: 1}': ["$", 2, "U+000B"],
	}
	var j := JSON.new()
	for text: String in cases.keys():
		var want: Array = cases[text]
		assert_int(j.parse(text)).override_failure_message("Godot parse %s" % text.c_escape()).is_equal(OK)
		var issues := _scan(text)
		assert_array(_codes(issues)).override_failure_message(text.c_escape()).contains_exactly(["JSON_PARSE_ERROR"])
		if issues.size() == 1:
			assert_str(issues[0].json_path).override_failure_message(text.c_escape()).is_equal(String(want[0]))
			assert_int(issues[0].line).override_failure_message(text.c_escape()).is_equal(int(want[1]))
			assert_str(issues[0].detail).override_failure_message(text.c_escape()).is_equal(String(want[2]))
	# 한 문자열에 여러 개여도 그 문자열당 하나
	assert_int(_scan('{"a": "1\n2\n3\t4"}').size()).is_equal(1)
	# 끝 쉼표(닫을 때 뒤늦게 쌓임)와 그 뒤 제어 문자 — 결과는 위치 순
	var mixed := _scan('{"a": [1,' + String.chr(1) + ']}')
	assert_array(_codes(mixed)).contains_exactly(["JSON_TRAILING_COMMA", "JSON_PARSE_ERROR"])
	# 이스케이프한 제어 문자·문자열 밖 공백·탭 들여쓰기·CRLF는 깨끗하다
	assert_array(_scan('{\r\n\t"a": "x\\ny\\t\\u0001",\r\n\t"b": [ 1 ,\t2 ]\r\n}')).is_empty()


func _dup_keys(n: int) -> PackedByteArray:
	var parts := PackedStringArray()
	parts.resize(n)
	parts.fill('"k":1')
	return ("{\n" + ",\n".join(parts) + "\n}").to_utf8_buffer()


## 문제가 많은 큰 파일도 바이트 수에 비례하는 시간(MODULE_SYSTEM §4.2 I-8 "어떤 입력에도 멈추지 않는다", §3.5.3 "한 번 훑는다").
## 같은 키 14만 번 = 980,002바이트(로케일 한도 1 MiB 안, 검토 A의 재현 크기) — 고치기 전 약 11 s. 4배 입력이 4배 남짓이어야 한다.
func test_many_issues_in_a_large_file_scan_in_linear_time() -> void:
	var big: PackedByteArray = _dup_keys(140000)
	assert_int(big.size()).is_equal(980002)
	var small: PackedByteArray = _dup_keys(35000)
	var t0: int = Time.get_ticks_msec()
	var small_issues := StrictJsonScanner.scan(small)
	var small_ms: int = Time.get_ticks_msec() - t0
	t0 = Time.get_ticks_msec()
	var issues := StrictJsonScanner.scan(big)
	var big_ms: int = Time.get_ticks_msec() - t0
	assert_int(small_issues.size()).is_equal(34999)
	assert_int(issues.size()).is_equal(139999)
	if issues.size() == 139999:
		assert_int(issues[139998].line).is_equal(140001)        # 마지막 문제의 줄 번호도 맞다
		assert_int(issues[139998].first_line).is_equal(2)
	assert_int(big_ms).override_failure_message("980 KB scan took %d ms (budget %d)" % [big_ms, LARGE_SCAN_BUDGET_MS]) \
			.is_less_equal(LARGE_SCAN_BUDGET_MS)
	assert_int(big_ms).override_failure_message("4x input took %d ms vs %d ms (not linear)" % [big_ms, small_ms]) \
			.is_less_equal(8 * maxi(small_ms, 25))
