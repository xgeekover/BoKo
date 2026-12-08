extends GdUnitTestSuite
## MODULE_SYSTEM §12.3 H군 — JSON 엄격성(MT-100~109, DATA_MODEL R-2·R-6·§1.3, §3.5). P4-K.
## 견본 = tests/fixtures/modules_text/json/(.gdignore — 엔진이 가져오지 않는 텍스트). 단위 = StrictJsonScanner(domain),
## 흐름 = 제품 ModuleValidator(P1 G1 어휘 단계)를 InMemoryModuleSource(Mock — 파일 I/O 없음)로 돌린다.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const JSON_DIR: String = "res://tests/fixtures/modules_text/json"
## 퍼즈 한 벌(200개 + 잘린 파일 + 깊은 배열)의 벽시계 상한(ms) — 개발 머신 실측의 몇 배. 멈춤(무한 반복)만 확실히 잡는다
const FUZZ_BUDGET_MS: int = 20000

var _src: InMemoryModuleSource
var _validator: ModuleValidator


func before_test() -> void:
	_src = InMemoryModuleSource.new()
	_src.add_module("json_mod", {"stages": 1})
	_validator = ModuleValidator.new(null, null, null, null, null, null, null, Support.tracked_logger())


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


## 견본 파일 바이트 → 문자열(BOM 보존 — ResModuleSource.read_text와 같은 규칙)
func _fixture(name: String) -> String:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(JSON_DIR.path_join(name))
	var has_bom: bool = bytes.size() >= 3 and bytes[0] == 0xEF and bytes[1] == 0xBB and bytes[2] == 0xBF
	return (String.chr(0xFEFF) if has_bom else "") + (bytes.slice(3) if has_bom else bytes).get_string_from_utf8()


func _scan(name: String) -> Array[LexIssue]:
	return StrictJsonScanner.scan(_fixture(name).to_utf8_buffer())


func _opts(profile: ValidationOptions.Profile, debug: bool = false) -> ValidationOptions:
	var o := ValidationOptions.new()
	o.profile = profile
	o.is_debug_build = debug
	return o


func _run(opts: ValidationOptions) -> ModuleRecord:
	return _validator.validate_module(_src.root.path_join("json_mod"), _src, opts)


func _issues(rec: ModuleRecord, code: String) -> Array[ModuleIssue]:
	var out: Array[ModuleIssue] = []
	for i: ModuleIssue in rec.issues:
		if String(i.code) == code:
			out.append(i)
	return out


func _listing(rec: ModuleRecord) -> String:
	var parts := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		parts.append("%s %s %s L%d" % [i.code, i.file, i.json_path, i.line])
	return str(parts)


## @test-id MT-100
func test_duplicate_keys_report_first_and_duplicate_lines() -> void:
	# 최상위 · 중첩 · 배열 안 객체 · 이스케이프 키 "g\"h" — 줄 번호는 1부터, 첫 위치 = first_line
	var cases: Dictionary = {
		"dup_key_top.json": [4, 3], "dup_key_nested.json": [5, 3], "dup_key_array_object.json": [6, 5],
		"dup_key_escaped.json": [3, 2], "dup_key_unicode_escape.json": [3, 2],
	}
	for name: String in cases.keys():
		var issues: Array[LexIssue] = _scan(name)
		assert_int(issues.size()).override_failure_message("MT-100 %s: %d issues" % [name, issues.size()]).is_equal(1)
		assert_str(String(issues[0].code)).is_equal("JSON_DUPLICATE_KEY")
		assert_int(issues[0].line).override_failure_message("MT-100 %s dup line" % name).is_equal(int((cases[name] as Array)[0]))
		assert_int(issues[0].first_line).override_failure_message("MT-100 %s first line" % name).is_equal(int((cases[name] as Array)[1]))
	# 흐름: manifest에 module_version 두 번 → 검증기가 같은 코드·줄로 격리(Godot JSON은 뒤 값으로 조용히 덮는다)
	var m: String = _src.files[_src.path_of("json_mod", "manifest.json")]
	_src.put_text("json_mod", "manifest.json", m.replace("\"module_version\": \"1.0.0\"",
			"\"module_version\": \"1.0.0\",\n  \"module_version\": \"9.9.9\""))
	var rec := _run(_opts(ValidationOptions.Profile.FULL))
	var dup: Array[ModuleIssue] = _issues(rec, "JSON_DUPLICATE_KEY")
	assert_int(dup.size()).override_failure_message("MT-100 validator %s" % _listing(rec)).is_equal(1)
	assert_int(dup[0].line).is_greater(0)
	assert_int(int(dup[0].details.get("first_line", 0))).is_greater(0)
	assert_int(rec.state).is_equal(ModuleRecord.State.QUARANTINED)


## @test-id MT-101
func test_trailing_commas_in_object_and_array() -> void:
	var codes := PackedStringArray()
	for name: String in ["trailing_comma_object.json", "trailing_comma_array.json"]:
		var j := JSON.new()
		assert_int(j.parse(_fixture(name))).override_failure_message("전제: Godot JSON이 %s 를 받아 준다" % name).is_equal(OK)
		for li: LexIssue in _scan(name):
			codes.append(String(li.code))
	assert_array(Array(codes)).contains_exactly(["JSON_TRAILING_COMMA", "JSON_TRAILING_COMMA"])


## @test-id MT-102
func test_integer_fields_reject_fractions_and_overflow() -> void:
	# world.json map.order(정수 필드 — P1 G2가 읽는 필드): 1.5 → *_NOT_INTEGER · 3.0 → 통과 · 1e2 → 통과(100) ·
	# 2147483648 → *_NOT_INTEGER(§1.3 범위 ±2147483647)
	var expect_bad: Dictionary = {"1.5": true, "3.0": false, "1e2": false, "2147483648": true}
	for literal: String in expect_bad.keys():
		before_test()
		var p: String = _src.path_of("json_mod", "world.json")
		var text: String = _src.files[p]
		var re := RegEx.create_from_string("\"order\":\\s*1")
		assert_object(re.search(text)).override_failure_message("견본 전제: map.order = 1").is_not_null()
		_src.files[p] = re.sub(text, "\"order\": %s" % literal)
		var rec := _run(_opts(ValidationOptions.Profile.FULL))
		var not_int: Array[ModuleIssue] = _issues(rec, "WORLD_NOT_INTEGER")
		if bool(expect_bad[literal]):
			assert_int(not_int.size()).override_failure_message("MT-102 %s → WORLD_NOT_INTEGER %s" % [literal, _listing(rec)]).is_equal(1)
			if not_int.size() == 1:
				assert_str(not_int[0].json_path).is_equal("$.map.order")
		else:
			assert_int(not_int.size()).override_failure_message("MT-102 %s must pass %s" % [literal, _listing(rec)]).is_equal(0)
			assert_int(rec.state).override_failure_message("MT-102 %s %s" % [literal, _listing(rec)]).is_equal(ModuleRecord.State.VALIDATED)


## @test-id MT-103
func test_byte_order_mark_is_rejected() -> void:
	var text: String = _fixture("bom.json")
	assert_int(text.unicode_at(0)).override_failure_message("견본 전제: BOM 보존").is_equal(0xFEFF)
	_src.put_text("json_mod", "world.json", String.chr(0xFEFF) + String(_src.files[_src.path_of("json_mod", "world.json")]))
	var rec := _run(_opts(ValidationOptions.Profile.BOOT))
	var bom: Array[ModuleIssue] = _issues(rec, "JSON_BOM")
	assert_int(bom.size()).override_failure_message("MT-103 %s" % _listing(rec)).is_equal(1)
	assert_str(bom[0].file).is_equal("world.json")
	assert_int(rec.state).is_equal(ModuleRecord.State.QUARANTINED)


## @test-id MT-104
func test_line_comment_is_a_parse_error() -> void:
	var j := JSON.new()
	assert_int(j.parse(_fixture("comment.json"))).override_failure_message("전제(E-7): Godot JSON은 // 주석을 거부").is_not_equal(OK)
	_src.put_text("json_mod", "world.json", "{\n  // comment\n" + String(_src.files[_src.path_of("json_mod", "world.json")]).substr(1))
	var rec := _run(_opts(ValidationOptions.Profile.BOOT))
	var pe: Array[ModuleIssue] = _issues(rec, "JSON_PARSE_ERROR")
	assert_int(pe.size()).override_failure_message("MT-104 %s" % _listing(rec)).is_equal(1)
	assert_int(pe[0].line).is_equal(2)


## @test-id MT-105
func test_tricky_strings_are_not_false_positives() -> void:
	var j := JSON.new()
	assert_int(j.parse(_fixture("tricky_strings.json"))).is_equal(OK)
	assert_array(_scan("tricky_strings.json")).is_empty()
	# 흐름: 문자열 안 },] 와 따옴표·역슬래시·한글이 든 로케일 문장 — 문제 0
	var loc: Dictionary = _src.get_json("json_mod", "locales/ko.json")
	(loc["messages"] as Dictionary)["json_mod.world.name"] = "괄호 },] 와 \"따옴표\" 그리고 \\ 역슬래시"
	_src.put_json("json_mod", "locales/ko.json", loc)
	var rec := _run(_opts(ValidationOptions.Profile.FULL))
	assert_array(rec.issues).override_failure_message("MT-105 %s" % _listing(rec)).is_empty()


## @test-id MT-106
func test_depth_limit_and_leading_zero() -> void:
	var deep: Array[LexIssue] = _scan("deep_65.json")
	assert_int(deep.size()).is_equal(1)
	assert_str(String(deep[0].code)).is_equal("JSON_DEPTH_EXCEEDED")
	assert_array(_scan("deep_64.json")).override_failure_message("깊이 64는 한도 안").is_empty()
	var j := JSON.new()
	assert_int(j.parse(_fixture("leading_zero.json"))).override_failure_message("전제: Godot는 01을 받아 준다").is_equal(OK)
	var lz: Array[LexIssue] = _scan("leading_zero.json")
	assert_int(lz.size()).is_equal(1)
	assert_str(String(lz[0].code)).is_equal("JSON_NONSTANDARD_NUMBER")
	assert_int(lz[0].line).is_equal(2)


## @test-id MT-107
func test_oversized_stage_is_not_parsed() -> void:
	# 513 KiB 스테이지 — 크기 확인이 먼저(§3.5.2 ①): 가짜 소스가 too_large를 돌려 텍스트가 검증기에 오지 않는다 = 파서 호출 0
	var p: String = _src.path_of("json_mod", "stages/s01.json")
	var big: String = String(_src.files[p]).trim_suffix("\n").trim_suffix("}") + ", \"x_pad\": \"" + "a".repeat(513 * 1024) + "\"}"
	_src.files[p] = big
	assert_int(big.to_utf8_buffer().size()).is_greater(ModuleValidator.MAX_STAGE_BYTES)
	var rec := _run(_opts(ValidationOptions.Profile.FULL))
	var size: Array[ModuleIssue] = _issues(rec, "SIZE_FILE_TOO_LARGE")
	assert_int(size.size()).override_failure_message("MT-107 %s" % _listing(rec)).is_equal(1)
	assert_str(size[0].file).is_equal("stages/s01.json")
	assert_array(_issues(rec, "JSON_PARSE_ERROR")).is_empty()
	assert_bool(rec.stages.has(&"json_mod.s01")).override_failure_message("파싱되지 않았으므로 스테이지 모델 없음").is_false()


## @test-id MT-108
func test_lexical_checks_by_profile_matrix() -> void:
	# MT-056 견본(manifest module_version 두 번): 릴리스 builtin 부팅 = 생략 · 디버그 builtin = 수행 · external = 수행 · CLI(FULL) = 수행
	var rows: Array = [
		["release builtin", &"builtin", ValidationOptions.Profile.BOOT, false, 0],
		["debug builtin", &"builtin", ValidationOptions.Profile.BOOT, true, 1],
		["external", &"external", ValidationOptions.Profile.BOOT, false, 1],
		["cli full", &"builtin", ValidationOptions.Profile.FULL, false, 1],
	]
	for row: Array in rows:
		_src = InMemoryModuleSource.new(&"memory", row[1])
		_src.add_module("json_mod", {"stages": 1})
		var m: String = _src.files[_src.path_of("json_mod", "manifest.json")]
		_src.put_text("json_mod", "manifest.json", m.replace("\"module_version\": \"1.0.0\"",
				"\"module_version\": \"1.0.0\",\n  \"module_version\": \"1.0.0\""))
		var rec := _run(_opts(row[2], row[3]))
		assert_int(_issues(rec, "JSON_DUPLICATE_KEY").size()).override_failure_message("MT-108 %s %s" % [row[0], _listing(rec)]) \
				.is_equal(int(row[4]))


## @test-id MT-109
func test_fuzzed_files_never_hang_and_stay_isolated() -> void:
	# 무작위 바이트 200개 · 잘린 파일 · 깊은 배열 — 검증기가 멈추지 않고 그 모듈만 격리, 다음 모듈은 정상(I-8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261208
	var base_manifest: String = _src.files[_src.path_of("json_mod", "manifest.json")]
	var docs: Array[String] = []
	# 무작위 "바이트" = JSON 문법 글자 + 제어 문자 + 한글·이모지 코드 포인트(올바른 UTF-8 — 깨진 UTF-8 해독은 엔진 오류 로그를 남긴다)
	var alphabet: String = "{}[],:\"0123456789.-+eEtrufalsn \t\n\\/abc"
	for k: int in range(200):
		var n: int = rng.randi_range(1, 400)
		var text: String = ""
		for b: int in range(n):
			var roll: int = rng.randi_range(0, 19)
			if roll == 0:
				text += String.chr(rng.randi_range(1, 31))
			elif roll == 1:
				text += String.chr(rng.randi_range(0xAC00, 0xD7A3))
			elif roll == 2:
				text += String.chr(rng.randi_range(0x1F300, 0x1F5FF))
			else:
				text += alphabet[rng.randi_range(0, alphabet.length() - 1)]
		docs.append(text)
	docs.append(base_manifest.substr(0, base_manifest.length() / 2))
	docs.append("{\"a\": " + "[".repeat(5000) + "1" + "]".repeat(5000) + "}")
	docs.append("[".repeat(3000))
	var t0: int = Time.get_ticks_msec()
	for text: String in docs:
		var src := InMemoryModuleSource.new()
		src.add_module("fuzzed", {"stages": 1})
		src.add_module("healthy", {"stages": 1})
		src.put_text("fuzzed", "manifest.json", text)
		var bad := _validator.validate_module(src.root.path_join("fuzzed"), src, _opts(ValidationOptions.Profile.FULL))
		assert_int(bad.state).override_failure_message("MT-109 fuzzed manifest must be quarantined: %s" % _listing(bad)) \
				.is_equal(ModuleRecord.State.QUARANTINED)
		assert_array(_issues(bad, "CORE_VALIDATOR_FAULT")).is_empty()
		var good := _validator.validate_module(src.root.path_join("healthy"), src, _opts(ValidationOptions.Profile.FULL))
		assert_int(good.state).override_failure_message("MT-109 healthy %s" % _listing(good)).is_equal(ModuleRecord.State.VALIDATED)
	var elapsed: int = Time.get_ticks_msec() - t0
	assert_int(elapsed).override_failure_message("MT-109 fuzz took %d ms" % elapsed).is_less(FUZZ_BUDGET_MS)
