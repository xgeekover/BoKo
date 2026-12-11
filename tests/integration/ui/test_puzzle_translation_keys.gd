extends GdUnitTestSuite
## UX 자동 검사 UX-A07(UI_UX_SPEC §11.2 · §1.3 글자 수 상한 · UX-R13 문장 규칙 · §9.3 L-2·L-3 — P3-V, headless C6).
## 판정 = Core 카탈로그 전체(localization/<locale>/*.json 병합 — 퍼즐 화면 puzzle.json뿐 아니라 모든 Core 문구)
##   **+ 모듈 문장(P4-I2 — PLAN 부록 C E-9 · Queen D-074 E-9·D-085: 같은 ID — 요구 확장)**: `res://modules/*/locales/<locale>.json`(지금 실제 W1
##   adventure_island)을 모듈 출처의 공개 경로(ResModuleSource 나열·읽기 → JsonCatalogLoader.parse — 부팅·검증기와 같은 파서)로 열거해 같은 판정:
##   ① ko·en 키 집합이 같고 값이 비지 않음(L-2) ② 키 접두 → 범주 → §1.3 상한(ko/en 글자 수 — 자리표시자 {name}은 2자로 셈 = 숫자 두 자리)
##   ③ 아이에게 하는 말 범주(실패·검증·경고·디버거 설명·블록 한 줄 설명·상태 칩 줄·대사·목표 요약 · 모듈 말풍선·힌트·소개): 한 말풍선 ≤ 2문장,
##      ko 한 문장 ≤ 30자(UX-R13)
##   ④ 모든 core.fail.<종료 코드>(+ .hint)·core.warn.<경고 코드>·core.validate.<코드> 문구가 ko·en에 있음(REQ-EXEC-016 — CE DBG-T06과 같은 목록)
##   ⑤ 범주 표에 없는 접두의 키 = 실패(새 접두가 조용히 검사 밖으로 빠지지 않게 — 그 접두를 text_limits.json에 근거와 함께 더한다). 모듈 키도 같다
##      (§1.3 모듈 행 — P4-I1 스테이지 제목·briefing·NPC 말풍선·힌트 + P4-I2 D-085 Q-I1-1 섬 이름·소개·미션 제목·성공·새 블록·튜토리얼·컷신·NPC·꾸미기·
##      업적·학습 목표).
## 범주 표 = **`tools/development/text_limits.json`을 직접 읽는다**(UI_UX_SPEC §9.3 L-3 "UX-A07과 P4 모듈 검사가 같은 표를 읽는다" — Queen D-067
##   CR-K1, P3-J2). 그 파일 = 정본 §1.3을 키 접두로 옮긴 기계용 사본(rules — 위에서부터 처음 맞는 규칙, placeholder_chars).
## 견본 W2(`res://tests/fixtures/modules/p4_w2` sample_w2 — P4 변형 견본, P5-T: 옛 id robo_factory)는 계획 ID 없는 보조 시험이 같은 판정으로 본다(출시 모듈이 아님).
## **실물만**: CoreDataLoader(실제 res://localization)·ResModuleSource(실제 res://modules)·JsonCatalogLoader·FailureCodes·ValidationCodes·
##   text_limits.json. 대역 없음.

const LIMITS_PATH: String = "res://tools/development/text_limits.json"
## (P4-D — CR-J2-1 ②단계) 판정에 쓰지 않던 대조용 사본 RULES·PLACEHOLDER_CHARS를 지웠다 — 그것을 읽던 도구 시험의 대조 함수를 먼저 지웠다
##   (tests/unit/tools/test_text_limits.gd). 범주 표는 text_limits.json 하나뿐이다.
const LOCALES: Array[String] = ["ko", "en"]
## (P4-I2 — E-9) UX-A07이 열거하는 모듈 루트(출시 모듈 — res://modules/*/locales)
const MODULE_ROOT: String = "res://modules"
## 계획 ID 없는 보조: 견본 W2(P4 변형 견본 sample_w2)
const SAMPLE_W2_ROOT: String = "res://tests/fixtures/modules/p4_w2"
## 모듈 문장에서 반드시 잰 것이 있어야 하는 범주(모든 월드 모듈이 가진 요소 — 표가 모듈 키에 실제로 쓰였는지)
const MODULE_MUST: Array[String] = ["stage_title", "summary", "hint", "npc_line", "module_title", "module_bubble"]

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


## (P4-I2 — E-9) 모듈 루트의 모든 모듈 → {module_id: {locale: {key → text}}}. 모듈 출처의 공개 경로: ResModuleSource.list_module_dirs →
## list_files(<모듈>/locales, json) → read_text(ModuleValidator.MAX_LOCALE_BYTES) → JsonCatalogLoader.parse(text, 경로, 로케일 = 파일 이름, 이름공간 = 모듈 ID).
## ko·en 파일이 없거나 읽지·풀지 못하면 problems에(조용히 빠지지 않게)
static func load_modules(root: String, problems: Array) -> Dictionary:
	var src := ResModuleSource.new(root)
	var out: Dictionary = {}
	for dir: String in src.list_module_dirs():
		var module_id: String = dir.get_file()
		var cats: Dictionary = {}
		for path: String in src.list_files(dir.path_join("locales"), PackedStringArray(["json"]), false):
			var loc: String = path.get_file().get_basename()
			var read: TextReadResult = src.read_text(path, ModuleValidator.MAX_LOCALE_BYTES)
			if read.status != &"ok":
				problems.append("%s: %s" % [path, read.status])
				continue
			var r := JsonCatalogLoader.parse(read.text, path, loc, module_id)
			if not r.ok:
				problems.append("%s: parse failed (%s)" % [path, String(r.error.code) if r.error != null else "?"])
				continue
			var msgs: Dictionary = {}
			var raw: Dictionary = (r.value as Dictionary)["messages"]
			for k: Variant in raw.keys():
				msgs[String(k)] = String(raw[k])
			cats[loc] = msgs
		for loc2: String in LOCALES:
			if not cats.has(loc2):
				problems.append("%s: no %s catalog in %s" % [module_id, loc2, dir.path_join("locales")])
				cats[loc2] = {}
		out[module_id] = cats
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


## 판정 ①②③⑤ — cat = {locale: {key → text}}(ko·en). where = 줄 앞머리(모듈이면 "<module_id> "). counted = 범주 → 잰 수(더해 간다)
func judge(cat: Dictionary, where: String, problems: Array, counted: Dictionary) -> void:
	var ko: Dictionary = cat.get("ko", {})
	var en: Dictionary = cat.get("en", {})
	# ① 완전성
	for k: Variant in ko.keys():
		if not en.has(k):
			problems.append("%smissing in en: %s" % [where, String(k)])
	for k: Variant in en.keys():
		if not ko.has(k):
			problems.append("%smissing in ko: %s" % [where, String(k)])
	for loc: String in LOCALES:
		var msgs: Dictionary = cat.get(loc, {})
		for k: Variant in msgs.keys():
			var key := String(k)
			var text := String(msgs[k])
			if text.strip_edges().is_empty():
				problems.append("%s%s %s: empty text" % [where, loc, key])
				continue
			var c: Array = category_of(key)
			if c.is_empty():
				problems.append("%s%s: no text-limit category for this key prefix (add it to text_limits.json)" % [where, key])
				continue
			counted[c[0]] = int(counted.get(c[0], 0)) + 1
			# ② 글자 수 상한
			var limit: Variant = c[1] if loc == "ko" else c[2]
			if limit != null and _measure(text) > int(limit):
				problems.append("%s%s %s [%s] %d chars > %d: %s" % [where, loc, key, c[0], _measure(text), int(limit), text])
			# ③ 문장 규칙(아이에게 하는 말)
			if bool(c[3]):
				var ss: PackedStringArray = sentences(text)
				if ss.size() > 2:
					problems.append("%s%s %s: %d sentences in one bubble (max 2 — UX-R13): %s" % [where, loc, key, ss.size(), text])
				if loc == "ko":
					for s: String in ss:
						if _measure(s) > 30:
							problems.append("%sko %s: one sentence %d chars > 30 (UX-R13): %s" % [where, key, _measure(s), s])


## 모듈 루트 하나를 판정 → {modules, keys, counted}(문제는 problems에)
func judge_modules(root: String, problems: Array) -> Dictionary:
	var mods: Dictionary = load_modules(root, problems)
	var counted: Dictionary = {}
	var keys: int = 0
	var ids: Array = mods.keys()
	ids.sort()
	for id: Variant in ids:
		var cat: Dictionary = mods[id]
		keys += (cat.get("ko", {}) as Dictionary).size()
		judge(cat, "%s " % String(id), problems, counted)
	return {"modules": ids, "keys": keys, "counted": counted}


## @test-id UX-A07
## 번역 키 ko·en 완전성(빈 값 0) · §1.3 글자 수 상한 · UX-R13 문장 규칙 · 모든 실패·경고·검증 코드에 문구 · 범주 없는 접두 0
## — Core 카탈로그 + (P4부터 — E-9) res://modules/*/locales 모듈 문장
func test_translation_keys_complete_and_short() -> void:
	var problems: Array = []
	var cat: Dictionary = _load(problems)
	var ko: Dictionary = cat["ko"]
	var counted: Dictionary = {}
	judge(cat, "", problems, counted)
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
	# (P4-I2 — E-9) 모듈 문장 — 같은 표·같은 판정
	var m: Dictionary = judge_modules(MODULE_ROOT, problems)
	var mc: Dictionary = m["counted"]
	for must2: String in MODULE_MUST:
		if int(mc.get(must2, 0)) == 0:
			problems.append("module category %s measured nothing under %s" % [must2, MODULE_ROOT])
	print("UX_A07_MODULES root=%s modules=%s keys=%d categories=%s" % [MODULE_ROOT, str(m["modules"]), int(m["keys"]), str(mc)])
	assert_array(m["modules"] as Array).override_failure_message("no module under %s" % MODULE_ROOT).is_not_empty()
	assert_array(problems).override_failure_message("\n".join(PackedStringArray(problems))).is_empty()


# (계획 ID 없음 — P4-I2 보조) 견본 W2(p4_w2 sample_w2 — P4 변형 견본, 출시 모듈 아님)도 같은 표·같은 판정으로 상한 안인지
func test_sample_w2_module_texts_within_limits() -> void:
	var problems: Array = []
	var m: Dictionary = judge_modules(SAMPLE_W2_ROOT, problems)
	print("UX_A07_SAMPLE_W2 root=%s modules=%s keys=%d categories=%s" % [SAMPLE_W2_ROOT, str(m["modules"]), int(m["keys"]), str(m["counted"])])
	assert_array(m["modules"] as Array).contains([String(TestModuleRoots.SAMPLE_W2)])   # 견본 id sample_w2(P5-T — 옛 robo_factory)
	assert_int(int(m["keys"])).is_greater(0)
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
	# (P4-I2 — E-9 · D-085) 모듈 키 → §1.3 모듈 행(키 예 그대로). core.로 시작하는 같은 꼴은 모듈 행에 들지 않는다
	var mod: Dictionary = {
		"w.stage.s01.title": "stage_title", "w.stage.s01.briefing": "summary", "w.stage.s01.hint.2": "hint",
		"w.mission.m01.intro.1": "npc_line", "w.mission.m01.outro.2": "npc_line", "w.npc.lumi.idle.1": "npc_line", "w.npc.lumi.board_line": "npc_line",
		"w.world.name": "module_title", "w.mission.m01.title": "module_title", "w.ach.world_complete.name": "module_title",
		"w.world.description": "module_summary", "w.world.tagline": "module_summary", "w.obj.obj_move.title": "module_summary",
		"w.obj.obj_move.desc": "module_summary", "w.ach.world_complete.desc": "module_summary", "w.cos.hat_leaf.desc": "module_summary",
		"w.stage.s01.success": "module_bubble", "w.stage.s01.new_block": "module_bubble", "w.tutorial.s01.1": "module_bubble",
		"w.cutscene.opening.3": "module_bubble", "w.npc.lumi.name": "module_name", "w.cos.hat_leaf.name": "module_name",
	}
	for k: Variant in mod.keys():
		var c: Array = category_of(String(k))
		assert_array(c).override_failure_message("%s has no category" % k).is_not_empty()
		assert_str(String(c[0]) if not c.is_empty() else "").override_failure_message(String(k)).is_equal(String(mod[k]))
	assert_array(category_of("w.npc.lumi.title")).is_empty()            # §1.3에 없는 꼴은 여전히 범주 밖(= UX-A07 실패)
	assert_array(category_of("w.stage.s01.flavor")).is_empty()
	var core_like: Array = category_of("core.world.name")
	assert_bool(core_like.is_empty() or String(core_like[0]) != "module_title").is_true()
