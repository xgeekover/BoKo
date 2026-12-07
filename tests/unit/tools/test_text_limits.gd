extends GdUnitTestSuite
## 글자 수 상한 범주 표 `tools/development/text_limits.json`(UI_UX_SPEC §9.3 L-3 — Queen D-065 Q10 (a), P3-K 단계 6b) — 계획 표 밖 회귀 시험(ID 없음).
## 표의 꼴(정규식이 컴파일됨 · 상한 = 정수 또는 null · 범주 이름 겹침 없음)과, 지금 UX-A07(`tests/integration/ui/test_puzzle_translation_keys.gd`)이
## 쓰는 `RULES`와 **같은 내용·같은 순서**인지 본다(위에서부터 처음 맞는 규칙이라 순서가 뜻이다). 둘 중 하나만 바뀌면 실패 — 시험이 json을 직접 읽게
## 바꾸기 전까지 두 사본이 어긋나지 않게(P3-K 메모 변경 요청). **실물만**(대역 없음).

const LIMITS_PATH := "res://tools/development/text_limits.json"
const A07 := preload("res://tests/integration/ui/test_puzzle_translation_keys.gd")


func _doc() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LIMITS_PATH))
	assert_int(typeof(parsed)).override_failure_message("text_limits.json is not a JSON object").is_equal(TYPE_DICTIONARY)
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}


func test_text_limits_table_shape() -> void:
	var doc := _doc()
	assert_str(String(doc.get("format", ""))).is_equal("boko.text_limits")
	assert_int(int(doc.get("schema_version", 0))).is_equal(1)
	assert_int(int(doc.get("placeholder_chars", 0))).is_equal(A07.PLACEHOLDER_CHARS.length())    # 자리표시자 {x} = 2자(§1.3 세는 법)
	var rules: Array = doc.get("rules", [])
	assert_int(rules.size()).is_greater(0)
	var seen: Dictionary = {}
	for r: Variant in rules:
		var d: Dictionary = r
		var re := RegEx.new()
		assert_int(re.compile(String(d["key_regex"]))).override_failure_message(String(d["key_regex"])).is_equal(OK)
		assert_bool(seen.has(String(d["category"]))).override_failure_message("duplicate category " + String(d["category"])).is_false()
		seen[String(d["category"])] = true
		for loc: String in ["ko", "en"]:
			var v: Variant = d[loc]
			assert_bool(v == null or (typeof(v) == TYPE_FLOAT and float(v) == floorf(float(v)) and float(v) > 0.0)) \
				.override_failure_message("%s %s limit %s" % [d["category"], loc, str(v)]).is_true()
		assert_int(typeof(d["sentence_rule"])).is_equal(TYPE_BOOL)
	# 길이 검사 없는 범주는 제품명·슬로건 하나(§1.3 세는 법 — PS-T13)
	var unlimited: Array = rules.filter(func(x: Variant) -> bool: return (x as Dictionary)["ko"] == null)
	assert_int(unlimited.size()).is_equal(1)
	assert_str(String((unlimited[0] as Dictionary)["key_regex"])).is_equal("^core\\.brand\\.")


func test_text_limits_match_the_ux_a07_rules() -> void:
	var rules: Array = _doc().get("rules", [])
	var want: Array = A07.RULES
	assert_int(rules.size()).override_failure_message("rule count json %d vs UX-A07 %d" % [rules.size(), want.size()]).is_equal(want.size())
	for i: int in range(mini(rules.size(), want.size())):
		var d: Dictionary = rules[i]
		var w: Array = want[i]
		var got: Array = [String(d["key_regex"]), String(d["category"]), d["ko"], d["en"], bool(d["sentence_rule"])]
		var want_row: Array = [String(w[0]), String(w[1]), w[2], w[3], bool(w[4])]
		for k: int in range(want_row.size()):
			var same: bool = (got[k] == null and want_row[k] == null) or (got[k] != null and want_row[k] != null and str(got[k]) == str(want_row[k])) \
					or (got[k] != null and want_row[k] != null and typeof(want_row[k]) == TYPE_INT and float(got[k]) == float(want_row[k]))
			assert_bool(same).override_failure_message("rule %d field %d: json %s vs UX-A07 %s" % [i, k, str(got[k]), str(want_row[k])]).is_true()
