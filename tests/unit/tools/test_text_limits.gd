extends GdUnitTestSuite
## 글자 수 상한 범주 표 `tools/development/text_limits.json`(UI_UX_SPEC §9.3 L-3 — Queen D-065 Q10 (a), P3-K 단계 6b) — 계획 표 밖 회귀 시험(ID 없음).
## 표의 꼴(정규식이 컴파일됨 · 상한 = 정수 또는 null · 범주 이름 겹침 없음 · 자리표시자 2자)을 본다. **실물만**(대역 없음).
## (P4-D — CR-J2-1, PLAN 부록 C E-14 ①) UX-A07(`tests/integration/ui/test_puzzle_translation_keys.gd`)이 이 표를 직접 읽게 된 뒤(Queen D-067 CR-K1)
##   남아 있던 "옛 사본 RULES와 같은 내용·순서" 대조 시험을 지웠다(사본도 같은 커밋 묶음에서 지움 — 표 하나만 남는다).

const LIMITS_PATH := "res://tools/development/text_limits.json"
## UI_UX_SPEC §1.3 세는 법 — 자리표시자 {x} 하나 = 2자(숫자 두 자리). 정본 수치 사본(표의 placeholder_chars가 이 값이어야 한다)
const PLACEHOLDER_CHARS_SPEC: int = 2


func _doc() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LIMITS_PATH))
	assert_int(typeof(parsed)).override_failure_message("text_limits.json is not a JSON object").is_equal(TYPE_DICTIONARY)
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}


func test_text_limits_table_shape() -> void:
	var doc := _doc()
	assert_str(String(doc.get("format", ""))).is_equal("boko.text_limits")
	assert_int(int(doc.get("schema_version", 0))).is_equal(1)
	assert_int(int(doc.get("placeholder_chars", 0))).is_equal(PLACEHOLDER_CHARS_SPEC)    # 자리표시자 {x} = 2자(§1.3 세는 법)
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

