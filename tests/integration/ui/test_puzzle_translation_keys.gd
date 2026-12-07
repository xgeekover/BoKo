extends GdUnitTestSuite
## UX 자동 검사 UX-A07(UI_UX_SPEC §11.2 · §1.3 글자 수 상한 · UX-R13 문장 규칙 · §9.3 L-2·L-3 — P3-V, headless C6).
## 판정 = Core 카탈로그 전체(localization/<locale>/*.json 병합 — 퍼즐 화면 puzzle.json뿐 아니라 모든 Core 문구):
##   ① ko·en 키 집합이 같고 값이 비지 않음(L-2) ② 키 접두 → 범주 → §1.3 상한(ko/en 글자 수 — 자리표시자 {name}은 2자로 셈 = 숫자 두 자리)
##   ③ 아이에게 하는 말 범주(실패·검증·경고·디버거 설명·블록 한 줄 설명·상태 칩 줄·대사·목표 요약): 한 말풍선 ≤ 2문장, ko 한 문장 ≤ 30자(UX-R13)
##   ④ 모든 core.fail.<종료 코드>(+ .hint)·core.warn.<경고 코드>·core.validate.<코드> 문구가 ko·en에 있음(REQ-EXEC-016 — CE DBG-T06과 같은 목록)
##   ⑤ 범주 표에 없는 접두의 키 = 실패(새 접두가 조용히 검사 밖으로 빠지지 않게 — 그 접두를 text_limits.json에 근거와 함께 더한다).
## 범주 표 = **`tools/development/text_limits.json`을 직접 읽는다**(UI_UX_SPEC §9.3 L-3 "UX-A07과 P4 모듈 검사가 같은 표를 읽는다" — Queen D-067
##   CR-K1, P3-J2). 그 파일 = 정본 §1.3을 키 접두로 옮긴 기계용 사본(rules — 위에서부터 처음 맞는 규칙, placeholder_chars).
## **실물만**: CoreDataLoader(실제 res://localization)·JsonCatalogLoader·FailureCodes·ValidationCodes·text_limits.json. 대역 없음.

const LIMITS_PATH: String = "res://tools/development/text_limits.json"
## (판정에 쓰지 않는 대조용 사본) 옛 RULES·PLACEHOLDER_CHARS — 도구 시험 tests/unit/tools/test_text_limits.gd가 이 두 이름을 preload로 읽어 json과
## 대조한다(소유 밖 — 그 대조 부분을 지우면 이 사본도 지운다, P3-J2 메모 변경 요청). 지우면 그 시험 파일이 적재되지 않는다.
## [키 정규식, 범주, ko 상한, en 상한, 아이에게 하는 말(문장 규칙)]
const RULES: Array = [
	["^core\\.brand\\.", "brand(PS-T13 원문)", null, null, false],
	["^core\\.ui\\.toast\\.", "toast", 24, 52, false],
	["^core\\.(ui\\.notice|parent|module)\\.|^core\\.settings\\..*\\.desc$", "guardian", 80, 170, false],
	["^core\\.block\\.[a-z_]+\\.name$|^core\\.(func|var)\\.|^core\\.mechanic\\.[a-z_]+\\.name$", "block_name", 8, 18, false],
	["^core\\.block\\.[a-z_]+\\.input\\.", "chip", 5, 12, false],
	["^core\\.block\\.[a-z_]+\\.desc$", "block_desc", 30, 64, true],
	["^core\\.block\\.[a-z_]+\\.help$|^core\\.learn\\.", "long", 120, 260, false],
	["^core\\.(fail|validate|warn|debug|editor)\\.|^core\\.ui\\.fail\\.", "explain", 30, 64, true],
	["^core\\.(goal|mechanic)\\.", "summary", 30, 64, true],
	["^core\\.(dialog|ui)\\.([a-z_]+\\.)*title$|^core\\.settings\\.", "title", 10, 24, false],
	["^core\\.dialog\\.[a-z_]+\\.body$", "dialog", 40, 90, true],
	# 한 줄 안내(상태 칩·한 단계·사건·박자·배너·시험 씬·로딩 + 편집기 안 안내 줄: 빈 칸 안내·커서·블록 수 칩·다 쓴 블록 — WF-06 §5 글 그대로)
	["^core\\.ui\\.(status|step|event|rhythm|banner|test_scene|loading|slot|cursor)\\.|^core\\.ui\\.(block_count|palette\\.limit_reached)$", "line", 30, 64, true],
	["^core\\.(ui|dialog)\\.", "button", 6, 14, false],
]
const PLACEHOLDER_CHARS: String = "00"
const LOCALES: Array[String] = ["ko", "en"]

var _ph := RegEx.new()
var _rules: Array = []                   # [RegEx, 범주, ko 상한(int | null), en 상한(int | null), 문장 규칙] — text_limits.json rules 차례 그대로
var _ph_chars: String = ""               # 자리표시자 {x} 하나를 셀 글(json placeholder_chars자)


func before_test() -> void:
	_ph.compile("\\{[a-z_]+\\}")
	_rules.clear()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LIMITS_PATH))
	assert_int(typeof(parsed)).override_failure_message("%s is not a JSON object" % LIMITS_PATH).is_equal(TYPE_DICTIONARY)
	var doc: Dictionary = parsed if typeof(parsed) == TYPE_DICTIONARY else {}
	assert_str(String(doc.get("format", ""))).is_equal("boko.text_limits")
	assert_int(int(doc.get("schema_version", 0))).is_equal(1)
	_ph_chars = "0".repeat(maxi(0, int(doc.get("placeholder_chars", 0))))
	for r: Variant in (doc.get("rules", []) as Array):
		var d: Dictionary = r
		var re := RegEx.new()
		assert_int(re.compile(String(d["key_regex"]))).override_failure_message(String(d["key_regex"])).is_equal(OK)
		_rules.append([re, String(d["category"]), _limit(d["ko"]), _limit(d["en"]), bool(d["sentence_rule"])])
	assert_int(_rules.size()).override_failure_message("text_limits.json has no rules").is_greater(0)


## json 상한(숫자 = 글자 수 · null = 길이 검사 없음)
static func _limit(v: Variant) -> Variant:
	return null if v == null else int(v)


## locale → {key → text}(파일 병합 — 같은 키가 두 파일에 있으면 실패 목록에)
func _load(problems: Array) -> Dictionary:
	var loader := CoreDataLoader.new()
	var out: Dictionary = {}
	for loc: String in LOCALES:
		var merged: Dictionary = {}
		for path: String in loader.list_catalog_files(loc):
			var read := loader.read_catalog(path)
			if read.status != &"ok":
				problems.append("%s: %s" % [path, read.status])
				continue
			var r := JsonCatalogLoader.parse(read.text, path, loc, "core")
			if not r.ok:
				problems.append("%s: parse failed" % path)
				continue
			var msgs: Dictionary = (r.value as Dictionary)["messages"]
			for k: Variant in msgs.keys():
				if merged.has(k):
					problems.append("duplicate key across files: %s" % String(k))
				merged[k] = String(msgs[k])
		out[loc] = merged
	return out


## 화면에서 셀 글자 수(자리표시자 = 두 자리 숫자 정도로)
func _measure(text: String) -> int:
	return _ph.sub(text, _ph_chars, true).length()


## 문장 나누기: 마침표·물음표·느낌표(와 그 뒤 공백)에서
static func sentences(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	var cur: String = ""
	for i: int in range(text.length()):
		var ch: String = text[i]
		cur += ch
		var end: bool = ch == "." or ch == "?" or ch == "!"
		var next_is_space: bool = i + 1 >= text.length() or text[i + 1] == " "
		if end and next_is_space:
			if not cur.strip_edges().is_empty():
				out.append(cur.strip_edges())
			cur = ""
	if not cur.strip_edges().is_empty():
		out.append(cur.strip_edges())
	return out


## 키의 범주 [이름, ko 상한, en 상한, 문장 규칙] — 없으면 []
func category_of(key: String) -> Array:
	for r: Array in _rules:
		if (r[0] as RegEx).search(key) != null:
			return [r[1], r[2], r[3], r[4]]
	return []


## @test-id UX-A07
## 번역 키 ko·en 완전성(빈 값 0) · §1.3 글자 수 상한 · UX-R13 문장 규칙 · 모든 실패·경고·검증 코드에 문구 · 범주 없는 접두 0
func test_translation_keys_complete_and_short() -> void:
	var problems: Array = []
	var cat: Dictionary = _load(problems)
	var ko: Dictionary = cat["ko"]
	var en: Dictionary = cat["en"]
	# ① 완전성
	for k: Variant in ko.keys():
		if not en.has(k):
			problems.append("missing in en: %s" % String(k))
	for k: Variant in en.keys():
		if not ko.has(k):
			problems.append("missing in ko: %s" % String(k))
	var counted: Dictionary = {}
	for loc: String in LOCALES:
		var msgs: Dictionary = cat[loc]
		for k: Variant in msgs.keys():
			var key := String(k)
			var text := String(msgs[k])
			if text.strip_edges().is_empty():
				problems.append("%s %s: empty text" % [loc, key])
				continue
			var c: Array = category_of(key)
			if c.is_empty():
				problems.append("%s: no text-limit category for this key prefix (add it to text_limits.json)" % key)
				continue
			counted[c[0]] = int(counted.get(c[0], 0)) + 1
			# ② 글자 수 상한
			var limit: Variant = c[1] if loc == "ko" else c[2]
			if limit != null and _measure(text) > int(limit):
				problems.append("%s %s [%s] %d chars > %d: %s" % [loc, key, c[0], _measure(text), int(limit), text])
			# ③ 문장 규칙(아이에게 하는 말)
			if bool(c[3]):
				var ss: PackedStringArray = sentences(text)
				if ss.size() > 2:
					problems.append("%s %s: %d sentences in one bubble (max 2 — UX-R13): %s" % [loc, key, ss.size(), text])
				if loc == "ko":
					for s: String in ss:
						if _measure(s) > 30:
							problems.append("ko %s: one sentence %d chars > 30 (UX-R13): %s" % [key, _measure(s), s])
	# ④ 코드마다 문구
	for code: StringName in FailureCodes.TERMINAL:
		for key: String in [FailureCodes.message_key(code), FailureCodes.hint_key(code)]:
			for loc: String in LOCALES:
				if not (cat[loc] as Dictionary).has(key):
					problems.append("%s: no text for terminal failure %s (%s)" % [loc, String(code), key])
	for code: StringName in FailureCodes.WARNINGS:
		for loc: String in LOCALES:
			if not (cat[loc] as Dictionary).has(FailureCodes.message_key(code)):
				problems.append("%s: no text for warning %s" % [loc, String(code)])
	for code: StringName in ValidationCodes.all():
		for loc: String in LOCALES:
			if not (cat[loc] as Dictionary).has(ValidationCodes.message_key(code)):
				problems.append("%s: no text for validation code %s" % [loc, String(code)])
	# 잰 것이 있었다(범주마다 — 표가 실제로 쓰였는지): 버튼·실패 설명·블록 이름은 반드시
	for must: String in ["button", "explain", "block_name", "line"]:
		if int(counted.get(must, 0)) == 0:
			problems.append("category %s measured nothing" % must)
	assert_int(ko.size()).is_greater(200)
	assert_array(problems).override_failure_message("\n".join(PackedStringArray(problems))).is_empty()


# 범주 표 자체의 경계(계획 ID 없음 — 판정 몸통이 맞게 세는지)
func test_limits_counting_rules() -> void:
	assert_int(_measure("깃발까지 {n}칸 남았어!")).is_equal(13)
	assert_array(Array(sentences("여기가 어려운 곳이구나! 한 단계씩 같이 볼까?"))).has_size(2)
	assert_array(Array(sentences("1.5칸"))).has_size(1)            # 소수점은 문장 끝이 아님
	assert_str(String(category_of("core.ui.run")[0])).is_equal("button")
	assert_str(String(category_of("core.ui.toast.save_failed")[0])).is_equal("toast")
	assert_str(String(category_of("core.fail.fell_void.hint")[0])).is_equal("explain")
	assert_str(String(category_of("core.ui.hint.title")[0])).is_equal("title")
	assert_str(String(category_of("core.ui.status.running")[0])).is_equal("line")
	assert_str(String(category_of("core.ui.block_count")[0])).is_equal("line")
	assert_str(String(category_of("core.ui.program.title")[0])).is_equal("title")
	assert_str(String(category_of("core.ui.instant.try")[0])).is_equal("button")
	assert_array(category_of("unknown.ns.key")).is_empty()
