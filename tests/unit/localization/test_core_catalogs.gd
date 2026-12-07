extends GdUnitTestSuite
## L10N — Core 카탈로그(TEST_PLAN §3.10, REQ-L10N-001~003·901). **실물만**: CoreDataLoader(실제 res://localization)·JsonCatalogLoader·
## LocalizationManager.compare_catalogs()·tools/development/i18n_check.gd(같은 프로세스 + CLI 하위 프로세스 1회). 대역 없음.

const I18nCheck = preload("res://tools/development/i18n_check.gd")
const FIX := "res://tests/fixtures/i18n_check/"
const SCAN_ROOTS: Array[String] = ["res://core/", "res://presentation/"]


## locale → messages(파일 병합). 파일마다 해석 실패가 있으면 그 문제를 failures에 모은다.
func _load_core(failures: Array) -> Dictionary:
	var loader := CoreDataLoader.new()
	var out: Dictionary = {}
	for loc: String in loader.list_catalog_locales():
		var merged: Dictionary = {}
		for path: String in loader.list_catalog_files(loc):
			var read := loader.read_catalog(path)
			if read.status != &"ok":
				failures.append("%s: %s" % [path, read.status])
				continue
			var r := JsonCatalogLoader.parse(read.text, path, loc, "core")
			if not r.ok:
				for e: Variant in r.value:
					failures.append("%s %s" % [String((e as BokoError).code), (e as BokoError).message])
				continue
			var msgs: Dictionary = (r.value as Dictionary)["messages"]
			for k: Variant in msgs.keys():
				if merged.has(k):
					failures.append("duplicate across files: %s" % String(k))
				merged[k] = msgs[k]
		out[loc] = merged
	return out


func _issue_codes(issues: Array[BokoError], code: String) -> Array:
	var out: Array = []
	for e: BokoError in issues:
		if String(e.code) == code:
			out.append(e.message)
	return out


## @test-id L10N-T01
func test_core_key_sets_equal() -> void:
	var failures: Array = []
	var cat := _load_core(failures)
	assert_array(failures).override_failure_message("\n".join(PackedStringArray(failures))).is_empty()
	assert_bool(cat.has("ko") and cat.has("en")).is_true()
	var ko: Dictionary = cat["ko"]
	var en: Dictionary = cat["en"]
	assert_int(ko.size()).is_greater(0)
	var diff := _issue_codes(LocalizationManager.compare_catalogs(ko, en, "ko", "en"), "LOC_KEY_SET_MISMATCH")
	assert_array(diff).override_failure_message("\n".join(PackedStringArray(diff))).is_empty()
	assert_array(ko.keys()).contains_exactly_in_any_order(en.keys())
	# 제품명·슬로건(PS-T13·REQ-BRAND-005·008): 원문 그대로
	assert_str(String(ko["core.brand.product_name"])).is_equal("BoKo – Coding Adventure")
	assert_str(String(en["core.brand.product_name"])).is_equal("BoKo – Coding Adventure")
	assert_str(String(ko["core.brand.slogan"])).is_equal("코딩으로 만들고, 모험으로 배우는 세상!")
	assert_str(String(ko["core.brand.message"])).is_equal("CODE · PLAY · EXPLORE")
	assert_str(String(en["core.brand.message"])).is_equal("CODE · PLAY · EXPLORE")


## @test-id L10N-T02
func test_core_placeholders_match() -> void:
	var failures: Array = []
	var cat := _load_core(failures)
	assert_array(failures).is_empty()
	var diff := _issue_codes(LocalizationManager.compare_catalogs(cat["ko"], cat["en"], "ko", "en"), "LOC_PLACEHOLDER_MISMATCH")
	assert_array(diff).override_failure_message("\n".join(PackedStringArray(diff))).is_empty()
	# 자리표시자가 실제로 있는 키가 있어야 이 비교가 뜻이 있다
	var with_ph := 0
	for k: Variant in (cat["en"] as Dictionary).keys():
		if not LocKey.placeholders(String(cat["en"][k])).is_empty():
			with_ph += 1
	assert_int(with_ph).is_greater(0)
	# 비교기 자체가 다른 자리표시자를 잡는지(거짓 통과 방지)
	var probe := LocalizationManager.compare_catalogs({"core.ui.x": "{a}개"}, {"core.ui.x": "{b} items"}, "ko", "en")
	assert_array(_issue_codes(probe, "LOC_PLACEHOLDER_MISMATCH")).has_size(1)


## @test-id L10N-T03
## 참조 키 = 씬(.tscn·.tres)의 표시 속성 값 중 키 모양 + 코드의 `core.*` 키 모양 문자열 리터럴(자산 키 접두 제외, tr() 인수 포함)
##   + Core 데이터 JSON(core/data/**)의 `*_key`·`*_keys` 값 중 `core.*` — 모두 ko·en 카탈로그에 있어야 한다.
func test_referenced_keys_exist() -> void:
	var failures: Array = []
	var cat := _load_core(failures)
	assert_array(failures).is_empty()
	var refs: Dictionary = {}   # key → 처음 나온 곳
	for root: String in SCAN_ROOTS:
		_collect_refs(root, refs)
	_collect_data_refs("res://core/data/", refs)
	var missing: PackedStringArray = PackedStringArray()
	for key: Variant in refs.keys():
		for loc: String in ["ko", "en"]:
			if not (cat[loc] as Dictionary).has(key):
				missing.append("%s (%s) ← %s" % [String(key), loc, String(refs[key])])
	assert_array(Array(missing)).override_failure_message("\n".join(missing)).is_empty()
	# 코드에서 실제로 참조하는 키가 하나 이상 있다(시작 오류 화면 키 — LocalizationManager)
	assert_bool(refs.has("core.ui.notice.boot_failed")).is_true()


func _collect_refs(dir: String, refs: Dictionary) -> void:
	for f: String in DirAccess.get_files_at(dir):
		var path := dir.path_join(f)
		var ext := f.get_extension()
		if ext == "gd":
			for lit: Dictionary in I18nCheck.string_literals(FileAccess.get_file_as_string(path)):
				var v := String(lit["value"])
				if LocKey.is_valid(v) and LocKey.namespace_of(v) == "core" and not LocKey.is_asset_key(v) and not refs.has(v):
					refs[v] = "%s:%d" % [path, int(lit["line"])]
		elif ext == "tscn" or ext == "tres":
			for line: String in FileAccess.get_file_as_string(path).split("\n"):
				var eq := line.find(" = \"")
				if eq <= 0 or not I18nCheck.SCENE_PROPERTIES.has(line.substr(0, eq).strip_edges()):
					continue
				var v := line.substr(eq + 4).trim_suffix("\"")
				if LocKey.is_valid(v) and not refs.has(v):
					refs[v] = path
	for d: String in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and not FileAccess.file_exists(dir.path_join(d).path_join(".gdignore")):
			_collect_refs(dir.path_join(d), refs)


func _collect_data_refs(dir: String, refs: Dictionary) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f: String in DirAccess.get_files_at(dir):
		if f.get_extension() == "json":
			var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f)))
			_walk_data(data, dir.path_join(f), refs)
	for d: String in DirAccess.get_directories_at(dir):
		_collect_data_refs(dir.path_join(d), refs)


func _walk_data(v: Variant, where: String, refs: Dictionary) -> void:
	if typeof(v) == TYPE_DICTIONARY:
		var d: Dictionary = v
		for k: Variant in d.keys():
			var field := String(k)
			var item: Variant = d[k]
			# 자산 키(core.visual.* 등 — DATA_MODEL §3.2 "번역 키가 아님")는 코드 리터럴 쪽과 같이 뺀다(P3-B mechanics.json visual_key — CR-B2)
			if field.ends_with("_key") and typeof(item) == TYPE_STRING and String(item).begins_with("core.") \
					and not LocKey.is_asset_key(String(item)):
				refs[String(item)] = where
			elif field.ends_with("_keys") and typeof(item) == TYPE_ARRAY:
				for s: Variant in item:
					if typeof(s) == TYPE_STRING and String(s).begins_with("core.") and not LocKey.is_asset_key(String(s)):
						refs[String(s)] = where
			_walk_data(item, where, refs)
	elif typeof(v) == TYPE_ARRAY:
		for item: Variant in v:
			_walk_data(item, where, refs)


func _lines(report: Dictionary) -> Array:
	var out: Array = []
	for v: Dictionary in report["violations"]:
		out.append(I18nCheck.format_violation(v))
	out.sort()
	return out


func _expected(path: String) -> Array:
	var out: Array = []
	for l: String in FileAccess.get_file_as_string(path).split("\n"):
		if not l.strip_edges().is_empty():
			out.append(l)
	out.sort()
	return out


## @test-id L10N-T04
func test_hardcoded_text_detector() -> void:
	# ① 위반 견본: 기대 목록과 정확히 같다(표시 지점 .gd 18종·.tscn 속성·파사드·tr 인수·이어 붙인 조각·여러 줄 식 /
	#    대상 밖: 주석·로그 문장·ID·&""·presentation/app/debug/**·tools/**)
	var bad := I18nCheck.run(FIX + "bad/")
	assert_array(_lines(bad)).is_equal(_expected(FIX + "expected_bad.txt"))
	assert_int(int(bad["files"])).is_equal(5)
	# ② 통과 견본: 키·빈 문자열·숫자·기호·서식·자리표시자만, 비교(==)·지역 변수는 표시 지점이 아님
	var ok := I18nCheck.run(FIX + "ok/")
	assert_array(_lines(ok)).override_failure_message(str(_lines(ok))).is_empty()
	assert_int(int(ok["files"])).is_equal(3)
	# ③ 실제 프로젝트 위반 0
	var real := I18nCheck.run("res://", I18nCheck.load_exceptions(I18nCheck.DEFAULT_RULES))
	assert_array(_lines(real)).override_failure_message("\n".join(PackedStringArray(_lines(real)))).is_empty()
	assert_int(int(real["files"])).is_greater(0)
	# ④ 예외는 설정 파일로만, approved_by가 있어야 효과(ADR-0008 결정 6)
	var ex_ok: Array = [{"file": "presentation/menus/bad_menu.gd", "line_text": "run_button.text = \"Run\"", "reason": "selftest",
			"approved_by": "selftest"}]
	assert_int((I18nCheck.run(FIX + "bad/", ex_ok)["violations"] as Array).size()).is_equal(27)
	var ex_no: Array = [{"file": "presentation/menus/bad_menu.gd", "line_text": "run_button.text = \"Run\"", "reason": "selftest",
			"approved_by": ""}]
	assert_int((I18nCheck.run(FIX + "bad/", ex_no)["violations"] as Array).size()).is_equal(28)
	# ⑤ CLI(C4와 같은 실행): 표식 줄 한 번 + 종료 코드
	var cli := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(),
			"--script", "res://tools/development/i18n_check.gd", "--", "--root", FIX + "bad/"]), 120)
	var out := String(cli["output"])
	assert_int(int(cli["exit"])).override_failure_message(out).is_equal(1)
	assert_str(out).contains("I18N_CHECK RESULT: FAIL violations=28 files=5")
	assert_int(out.count("I18N_CHECK RESULT:")).is_equal(1)


# 토스트 글 길이(수정 라운드 F-05 — WF-14 §2 "글 24(≤ 24자)", en은 52자 상한 F-14). 계획 표 밖 회귀(ID 없음).
func test_toast_texts_fit_wf14_limits() -> void:
	var failures: Array = []
	var cat := _load_core(failures)
	assert_array(failures).is_empty()
	var limits: Dictionary = {"ko": 24, "en": 52}
	var over: Array[String] = []
	for loc: String in limits.keys():
		var msgs: Dictionary = cat[loc]
		for k: Variant in msgs.keys():
			if String(k).begins_with("core.ui.toast.") and String(msgs[k]).length() > int(limits[loc]):
				over.append("%s %s = %d > %d: %s" % [loc, String(k), String(msgs[k]).length(), int(limits[loc]), String(msgs[k])])
	assert_array(over).override_failure_message("\n".join(over)).is_empty()
	assert_str(String((cat["ko"] as Dictionary)["core.ui.toast.save_failed"])).is_equal("저장이 잘 안 됐어요. 어른께 알려 주세요.")
