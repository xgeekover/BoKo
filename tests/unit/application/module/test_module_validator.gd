extends GdUnitTestSuite
## ModuleValidator — Phase 1 manifest·world 수준(MODULE_SYSTEM §3, 코드 이름 §3.4). InMemoryModuleSource 사용(Mock — 파일 I/O 없음).
## 계획 ID 없음(같은 사례의 MT-* 계획 케이스는 P4 모듈 그룹이라 태그하지 않는다).

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
## 900 KB·어휘 문제 10만 개 로케일 하나의 검증 상한(ms). 개발 머신(M4) 실측 약 2.2 s(고치기 전 8.3 s)의 몇 배 — 비율 단언이 본 판정.
const LARGE_VALIDATE_BUDGET_MS: int = 6000

var _src: InMemoryModuleSource
var _validator: ModuleValidator


func before_test() -> void:
	_src = InMemoryModuleSource.new()
	_src.add_module("sky_garden_min", {"stages": 2})
	_validator = ModuleValidator.new(null, null, null, null, null, null, null, Support.tracked_logger())


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(B-09 — 의도한 ERROR는 테스트가 consume으로 먼저 소비)
	Support.assert_no_unexpected_errors(self)


func _opts(profile: ValidationOptions.Profile = ValidationOptions.Profile.FULL, core: String = "") -> ValidationOptions:
	var o := ValidationOptions.new()
	o.profile = profile
	if core != "":
		o.core_version = SemVer.parse(core)
	return o


func _run(opts: ValidationOptions = null, dir: String = "sky_garden_min") -> ModuleRecord:
	return _validator.validate_module(_src.root.path_join(dir), _src, opts if opts != null else _opts())


func _find(rec: ModuleRecord, code: String, file: String = "", json_path: String = "") -> ModuleIssue:
	for i: ModuleIssue in rec.issues:
		if String(i.code) == code and (file == "" or i.file == file) and (json_path == "" or i.json_path == json_path):
			return i
	return null


func _assert_issue(rec: ModuleRecord, code: String, file: String = "", json_path: String = "") -> void:
	var listing := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		listing.append("%s %s %s" % [i.code, i.file, i.json_path])
	assert_object(_find(rec, code, file, json_path)).override_failure_message(
			"expected %s %s %s in %s" % [code, file, json_path, str(listing)]).is_not_null()


func _patch(rel: String, key: String, value: Variant) -> void:
	var d: Dictionary = _src.get_json("sky_garden_min", rel)
	d[key] = value
	_src.put_json("sky_garden_min", rel, d)


func test_valid_module_validates_with_models() -> void:
	var rec := _run()
	assert_array(rec.issues).is_empty()
	assert_int(rec.state).is_equal(ModuleRecord.State.VALIDATED)
	assert_str(String(rec.module_id)).is_equal("sky_garden_min")
	assert_object(rec.manifest).is_not_null()
	assert_object(rec.world).is_not_null()
	assert_int(rec.stages.size()).is_equal(2)
	assert_bool(rec.catalogs.has("ko") and rec.catalogs.has("en")).is_true()
	assert_str(String(rec.report_status())).is_equal("loaded")
	assert_str(String(rec.trust_level)).is_equal("builtin")


func test_manifest_not_found_uses_dir_name() -> void:
	_src.remove("sky_garden_min", "manifest.json")
	var rec := _run()
	_assert_issue(rec, "MANIFEST_NOT_FOUND", "manifest.json")
	assert_str(String(rec.module_id)).is_equal("sky_garden_min")
	assert_int(rec.state).is_equal(ModuleRecord.State.QUARANTINED)


func test_lexical_problems() -> void:
	_src.put_text("sky_garden_min", "manifest.json", '{\n  "format": "boko.manifest",\n  "schema_version": 1\n  "x": 2\n}')
	var rec := _run()
	var e := _find(rec, "JSON_PARSE_ERROR", "manifest.json")
	assert_object(e).is_not_null()
	assert_int(e.line).is_equal(4)
	_src.put_text("sky_garden_min", "manifest.json", String.chr(0xFEFF) + "{}")
	_assert_issue(_run(), "JSON_BOM", "manifest.json")
	_src.put_text("sky_garden_min", "manifest.json", "[1, 2]")
	_assert_issue(_run(), "JSON_NOT_OBJECT", "manifest.json")
	_src.put_text("sky_garden_min", "manifest.json", "{" + " ".repeat(262144) + "}")
	_assert_issue(_run(), "SIZE_FILE_TOO_LARGE", "manifest.json")


func test_duplicate_key_is_caught_only_when_strict_applies() -> void:
	var good: String = _src.files[_src.path_of("sky_garden_min", "manifest.json")]
	var dup: String = good.replace('"module_version": "1.0.0"', '"module_version": "1.0.0",\n  "module_version": "9.9.9"')
	assert_str(dup).is_not_equal(good)
	_src.put_text("sky_garden_min", "manifest.json", dup)
	# FULL(CLI·CI)은 언제나 어휘 검사
	var rec := _run(_opts(ValidationOptions.Profile.FULL))
	var e := _find(rec, "JSON_DUPLICATE_KEY", "manifest.json", "$.module_version")
	assert_object(e).is_not_null()
	assert_int(int(e.details["first_line"])).is_less(e.line)
	# 릴리스 빌드의 builtin 부팅은 생략(§3.5.4 — CI가 같은 바이트를 이미 검사)
	var boot := _opts(ValidationOptions.Profile.BOOT)
	boot.is_debug_build = false
	assert_object(_find(_run(boot), "JSON_DUPLICATE_KEY")).is_null()
	# 디버그 빌드 부팅 · external 소스는 언제나
	boot.is_debug_build = true
	assert_object(_find(_run(boot), "JSON_DUPLICATE_KEY")).is_not_null()


func test_identity_error_stops_validation() -> void:
	_patch("manifest.json", "module_id", "Sky-Garden")
	_src.remove("sky_garden_min", "world.json")
	var rec := _run()
	_assert_issue(rec, "ID_BAD_MODULE_ID", "manifest.json", "$.module_id")
	assert_object(_find(rec, "REF_FILE_NOT_FOUND")).is_null()   # 신원 오류 뒤로는 보지 않는다(P-5)
	assert_object(rec.manifest).is_null()


func test_directory_mismatch_and_core_versions() -> void:
	_patch("manifest.json", "module_id", "robo_factory")
	var rec := _run()
	_assert_issue(rec, "MANIFEST_ID_DIR_MISMATCH", "manifest.json", "$.module_id")
	assert_str(String(rec.module_id)).is_equal("robo_factory")
	before_test()
	_patch("manifest.json", "minimum_core_version", "0.2.0")
	_assert_issue(_run(_opts(ValidationOptions.Profile.FULL, "0.1.0")), "VERSION_CORE_TOO_OLD", "manifest.json",
			"$.minimum_core_version")
	for core: String in ["0.2.0", "0.2.1", "0.9.0"]:
		assert_array(_run(_opts(ValidationOptions.Profile.FULL, core)).issues).override_failure_message(core).is_empty()
	_patch("manifest.json", "minimum_core_version", "2.0.0")
	_assert_issue(_run(_opts(ValidationOptions.Profile.FULL, "1.2.0")), "VERSION_CORE_TOO_OLD")
	_patch("manifest.json", "minimum_core_version", "1.4.0")
	_assert_issue(_run(_opts(ValidationOptions.Profile.FULL, "2.0.0")), "VERSION_CORE_MAJOR_MISMATCH")


func test_required_files_and_resources_missing() -> void:
	_src.remove("sky_garden_min", "world.json")
	_assert_issue(_run(), "REF_FILE_NOT_FOUND", "manifest.json", "$.world_file")
	before_test()
	_src.remove("sky_garden_min", "stages/s02.json")
	_assert_issue(_run(), "REF_FILE_NOT_FOUND", "manifest.json", "$.stage_list[1]")
	before_test()
	_src.remove("sky_garden_min", "locales/en.json")
	_assert_issue(_run(), "REF_FILE_NOT_FOUND", "manifest.json", "$.supported_locales[1]")
	before_test()
	_src.remove("sky_garden_min", "assets/ui/thumbnail.png")
	var rec := _run()
	_assert_issue(rec, "REF_RESOURCE_NOT_FOUND", "manifest.json", "$.thumbnail")
	assert_str(_find(rec, "REF_RESOURCE_NOT_FOUND").message).contains("assets/ui/thumbnail.png")
	before_test()
	_src.remove("sky_garden_min", "scenes/hub.tscn")
	_assert_issue(_run(), "REF_RESOURCE_NOT_FOUND", "manifest.json", "$.entry_scene")


func test_stage_file_identity() -> void:
	var d: Dictionary = _src.get_json("sky_garden_min", "stages/s02.json")
	d["stage_id"] = "sky_garden_min.s01"
	_src.put_json("sky_garden_min", "stages/s02.json", d)
	var rec := _run()
	_assert_issue(rec, "ID_STAGE_FILE_MISMATCH", "stages/s02.json", "$.stage_id")
	_assert_issue(rec, "ID_DUPLICATE_STAGE", "stages/s02.json", "$.stage_id")
	before_test()
	var s1: Dictionary = _src.get_json("sky_garden_min", "stages/s01.json")
	s1["schema_version"] = 2
	_src.put_json("sky_garden_min", "stages/s01.json", s1)
	_assert_issue(_run(), "VERSION_SCHEMA_UNSUPPORTED", "stages/s01.json", "$.schema_version")


func test_trust_rules_for_external_source() -> void:
	var ext := InMemoryModuleSource.new(&"user", &"external", "mem://user_modules")
	ext.add_module("sky_garden_min")
	var m: Dictionary = ext.get_json("sky_garden_min", "manifest.json")
	m["trust_level"] = "builtin"
	m["scripts"] = [{"script_id": "hub_birds", "hook": "hub_presentation", "path": "scripts/hub_birds.gd"}]
	ext.put_json("sky_garden_min", "manifest.json", m)
	var rec: ModuleRecord = _validator.validate_module(ext.root.path_join("sky_garden_min"), ext, _opts())
	_assert_issue(rec, "SECURITY_TRUST_ESCALATION", "manifest.json", "$.trust_level")
	_assert_issue(rec, "SECURITY_SCRIPT_IN_EXTERNAL", "manifest.json", "$.scripts")
	assert_str(String(rec.trust_level)).is_equal("external")


func test_world_consistency_and_references() -> void:
	var w: Dictionary = _src.get_json("sky_garden_min", "world.json")
	# NPC와 미션이 같은 NsId → ID_DUPLICATE
	((w["missions"] as Array)[0] as Dictionary)["mission_id"] = "sky_garden_min.npc_pip"
	_src.put_json("sky_garden_min", "world.json", w)
	_assert_issue(_run(), "ID_DUPLICATE", "world.json", "$.missions[0].mission_id")
	before_test()
	w = _src.get_json("sky_garden_min", "world.json")
	((w["missions"] as Array)[0] as Dictionary)["npc_id"] = "sky_garden_min.npc_nobody"
	((w["missions"] as Array)[0] as Dictionary)["stage_ids"] = ["sky_garden_min.s01", "sky_garden_min.s09"]
	_src.put_json("sky_garden_min", "world.json", w)
	var rec := _run()
	_assert_issue(rec, "REF_UNKNOWN_ID", "world.json", "$.missions[0].npc_id")
	_assert_issue(rec, "REF_UNKNOWN_ID", "world.json", "$.missions[0].stage_ids[1]")
	_assert_issue(rec, "WORLD_MISSION_STAGE_MISMATCH", "stages/s02.json", "$.mission_id")


func test_stage_in_two_missions() -> void:
	var w: Dictionary = _src.get_json("sky_garden_min", "world.json")
	var m2: Dictionary = ((w["missions"] as Array)[0] as Dictionary).duplicate(true)
	m2["mission_id"] = "sky_garden_min.m02"
	m2["stage_ids"] = ["sky_garden_min.s02"]
	(w["missions"] as Array).append(m2)
	_src.put_json("sky_garden_min", "world.json", w)
	_assert_issue(_run(), "WORLD_STAGE_IN_MULTIPLE_MISSIONS", "world.json", "$.missions")


func test_script_references_s7() -> void:
	var m: Dictionary = _src.get_json("sky_garden_min", "manifest.json")
	m["scripts"] = [{"script_id": "hub_birds", "hook": "hub_presentation", "path": "scripts/hub_birds.gd"},
			{"script_id": "unused_one", "hook": "cutscene", "path": "scripts/unused_one.gd"}]
	_src.put_json("sky_garden_min", "manifest.json", m)
	var w: Dictionary = _src.get_json("sky_garden_min", "world.json")
	(w["hub"] as Dictionary)["intro_cutscene"] = "hub_birds"
	(w["hub"] as Dictionary)["presentation_hook"] = "nope"
	_src.put_json("sky_garden_min", "world.json", w)
	var rec := _run()
	_assert_issue(rec, "REF_SCRIPT_HOOK_MISMATCH", "world.json", "$.hub.intro_cutscene")
	_assert_issue(rec, "REF_UNKNOWN_SCRIPT_ID", "world.json", "$.hub.presentation_hook")
	var unused := _find(rec, "REF_UNUSED_SCRIPT", "manifest.json", "$.scripts[1]")
	assert_object(unused).is_not_null()
	assert_bool(unused.is_error()).is_false()


func test_unknown_core_asset_key_with_table() -> void:
	var keys: Result = AssetKeyTable.from_dict({"format": "boko.asset_keys", "schema_version": 1,
			"keys": [{"key": "core.rig.boko", "kind": "rig", "source": "procedural:boko"}]})
	assert_bool(keys.ok).is_true()
	_validator = ModuleValidator.new(null, null, keys.value, null, null, null, null, Support.tracked_logger())
	_assert_issue(_run(), "REF_UNKNOWN_CORE_ASSET_KEY", "world.json", "$.npcs[0].rig")


## (P6-I0 — BUG-0065 짝: 결함 ID 태그는 스키마 읽기 시험 test_world_definition 하나에 — R2 중복 금지) theme.music Core 음악 키: 표에 있으면 통과(파일 존재 검사 아님 — REF_RESOURCE_NOT_FOUND 없음), 없으면 REF_UNKNOWN_CORE_ASSET_KEY
func test_theme_music_core_key_is_checked_against_the_asset_table() -> void:
	var keys: Result = AssetKeyTable.from_dict({"format": "boko.asset_keys", "schema_version": 1,
			"keys": [{"key": "core.rig.boko", "kind": "rig", "source": "procedural:boko"},
				{"key": "core.rig.npc_basic", "kind": "rig", "source": "procedural:npc_basic"},
				{"key": "core.music.island", "kind": "music", "source": "res://assets/audio/music/island.ogg"}]})
	assert_bool(keys.ok).override_failure_message(str(keys.error)).is_true()
	_validator = ModuleValidator.new(null, null, keys.value, null, null, null, null, Support.tracked_logger())
	var w: Dictionary = _src.get_json("sky_garden_min", "world.json")
	(w["theme"] as Dictionary)["music"] = "core.music.island"
	_src.put_json("sky_garden_min", "world.json", w)
	var rec := _run()
	assert_object(_find(rec, "WORLD_BAD_VALUE", "world.json", "$.theme.music")).is_null()
	assert_object(_find(rec, "REF_RESOURCE_NOT_FOUND", "world.json", "$.theme.music")).is_null()
	assert_object(_find(rec, "REF_UNKNOWN_CORE_ASSET_KEY", "world.json", "$.theme.music")).is_null()
	(w["theme"] as Dictionary)["music"] = "core.music.no_such_song"
	_src.put_json("sky_garden_min", "world.json", w)
	_assert_issue(_run(), "REF_UNKNOWN_CORE_ASSET_KEY", "world.json", "$.theme.music")


func test_boot_stops_after_failing_group_full_collects_more() -> void:
	_patch("manifest.json", "display_name", "not a key")
	_src.remove("sky_garden_min", "stages/s02.json")
	var boot := _run(_opts(ValidationOptions.Profile.BOOT))
	_assert_issue(boot, "MANIFEST_BAD_VALUE", "manifest.json", "$.display_name")
	assert_object(_find(boot, "REF_FILE_NOT_FOUND")).is_null()
	assert_str(String(boot.issues[0].phase)).is_equal("boot")
	var full := _run(_opts(ValidationOptions.Profile.FULL))
	_assert_issue(full, "MANIFEST_BAD_VALUE")
	_assert_issue(full, "REF_FILE_NOT_FOUND", "manifest.json", "$.stage_list[1]")
	assert_str(String(full.issues[0].phase)).is_equal("ci")


func test_issues_are_sorted_deterministically() -> void:
	_src.remove("sky_garden_min", "assets/ui/thumbnail.png")
	_src.remove("sky_garden_min", "scenes/hub.tscn")
	var w: Dictionary = _src.get_json("sky_garden_min", "world.json")
	((w["missions"] as Array)[0] as Dictionary)["npc_id"] = "sky_garden_min.npc_nobody"
	_src.put_json("sky_garden_min", "world.json", w)
	var a := _run()
	var b := _run()
	var keys_a := PackedStringArray()
	var keys_b := PackedStringArray()
	for i: ModuleIssue in a.issues:
		keys_a.append("%s|%d|%s|%s" % [i.file, i.line, i.json_path, i.code])
	for i: ModuleIssue in b.issues:
		keys_b.append("%s|%d|%s|%s" % [i.file, i.line, i.json_path, i.code])
	assert_array(keys_a).contains_exactly(keys_b)
	assert_int(keys_a.size()).is_equal(3)
	assert_str(a.issues[0].file).is_equal("manifest.json")
	assert_str(a.issues[2].file).is_equal("world.json")


func test_validator_fault_is_quarantined_as_core_bug() -> void:
	var sink := Support.new_sink()
	var log_: BokoLog = Support.logger(sink)
	var counter: Array[int] = [0]
	log_.set_engine_error_counter(func() -> int:
		counter[0] += 1
		return counter[0])   # 호출마다 늘어난다 = 검증 중 엔진 오류가 생긴 것처럼
	_validator = ModuleValidator.new(null, null, null, null, null, null, null, log_)
	var rec := _run()
	_assert_issue(rec, "CORE_VALIDATOR_FAULT")
	assert_int(rec.state).is_equal(ModuleRecord.State.QUARANTINED)
	assert_int(sink.consume(BokoLog.Level.ERROR, &"module", &"CORE_VALIDATOR_FAULT")).is_equal(1)   # 의도한 Core 버그 신호


## 로케일 문장 안의 날 줄바꿈(편집기에서 Enter) — Godot는 받아 주지만 표준 JSON은 거부: 어휘 검사(B*)가 JSON_PARSE_ERROR로 잡는다
func test_raw_newline_in_locale_message_is_a_lexical_error() -> void:
	var path: String = _src.path_of("sky_garden_min", "locales/ko.json")
	var text: String = _src.files[path]
	var broken: String = text.replace(' (ko)"', ' (ko)\n둘째 줄"')
	assert_str(broken).is_not_equal(text)
	_src.put_text("sky_garden_min", "locales/ko.json", broken)
	var rec := _run()
	var e := _find(rec, "JSON_PARSE_ERROR", "locales/ko.json")
	assert_object(e).override_failure_message(str(rec.issues.map(func(i: ModuleIssue) -> String: return String(i.code)))).is_not_null()
	if e != null:
		assert_str(e.message).contains("U+000A")
		assert_str(String(e.details.get("detail", ""))).is_equal("U+000A")
		assert_int(e.line).is_greater(1)


## 크기 한도 안의 문제 많은 로케일(같은 키 10만 번, 900 KB)도 검증 한 번이 바이트 수에 비례(MODULE_SYSTEM §4.2 I-8 — 검토 A-10)
func test_validation_time_grows_linearly_with_lexical_issues() -> void:
	var small_ms: int = _time_dup_locale(25000)
	var big_ms: int = _time_dup_locale(100000)
	assert_int(big_ms).override_failure_message("900 KB locale validated in %d ms (budget %d)" % [big_ms, LARGE_VALIDATE_BUDGET_MS]) \
			.is_less_equal(LARGE_VALIDATE_BUDGET_MS)
	assert_int(big_ms).override_failure_message("4x issues took %d ms vs %d ms (not linear)" % [big_ms, small_ms]) \
			.is_less_equal(8 * maxi(small_ms, 50))


func _time_dup_locale(n: int) -> int:
	before_test()
	var parts := PackedStringArray()
	parts.resize(n)
	parts.fill('"k":"x"')
	var text: String = ('{"format":"boko.locale","schema_version":1,"locale":"ko","namespace":"sky_garden_min","messages":{\n'
			+ ",\n".join(parts) + "\n}}")
	_src.put_text("sky_garden_min", "locales/ko.json", text)
	var t0: int = Time.get_ticks_msec()
	var rec := _run()
	var ms: int = Time.get_ticks_msec() - t0
	# P4(U-MS-19 — Queen D-074 Q-P4-13): 파일당 처음 200개 + "나머지 n개 생략" 경고 1줄. 검사 자체는 끝까지 돈다(시간은 그대로 선형)
	var dups: int = 0
	var omitted: int = -1
	for i: ModuleIssue in rec.issues:
		if i.code == &"JSON_DUPLICATE_KEY":
			if i.is_error():
				dups += 1
			else:
				omitted = int(i.details.get("omitted", -1))
	assert_int(dups).is_equal(ModuleValidator.MAX_LEX_ISSUES_PER_FILE)
	assert_int(omitted).is_equal(n - 1 - ModuleValidator.MAX_LEX_ISSUES_PER_FILE)
	return ms


func _locale_doc(locale: String, namespace_value: Variant) -> Dictionary:
	var d: Dictionary = {"format": "boko.locale", "schema_version": 1, "locale": locale,
			"messages": {"sky_garden_min.world.name": "sky (" + locale + ")"}}
	if namespace_value != null:
		d["namespace"] = namespace_value
	return d


## DATA_MODEL §3.3 `boko.locale` — `namespace` 필수(모듈 파일은 자기 module_id만). 정본 형식은 경고 0, 빠지면 LOC_MISSING_FIELD,
## 남의 네임스페이스면 LOC_NAMESPACE_MISMATCH(MODULE_SYSTEM §3.4.8) — 검토 A-07
func test_locale_namespace_is_required_and_must_be_the_module_id() -> void:
	for loc: String in ["ko", "en"]:
		_src.put_json("sky_garden_min", "locales/%s.json" % loc, _locale_doc(loc, "sky_garden_min"))
	var clean := _run()
	assert_array(clean.issues.map(func(i: ModuleIssue) -> String: return "%s %s %s" % [i.code, i.file, i.json_path])).is_empty()
	_src.put_json("sky_garden_min", "locales/ko.json", _locale_doc("ko", null))
	var missing := _run()
	_assert_issue(missing, "LOC_MISSING_FIELD", "locales/ko.json", "$.namespace")
	assert_int(missing.state).is_equal(ModuleRecord.State.QUARANTINED)
	_src.put_json("sky_garden_min", "locales/ko.json", _locale_doc("ko", "core"))
	var wrong := _run()
	_assert_issue(wrong, "LOC_NAMESPACE_MISMATCH", "locales/ko.json", "$.namespace")
	var mismatch := _find(wrong, "LOC_NAMESPACE_MISMATCH")
	if mismatch != null:
		assert_str(mismatch.message).is_equal("namespace must be \"sky_garden_min\"")
	assert_object(_find(wrong, "LOC_UNKNOWN_FIELD")).is_null()
	_src.put_json("sky_garden_min", "locales/ko.json", _locale_doc("ko", 7))
	_assert_issue(_run(), "LOC_WRONG_TYPE", "locales/ko.json", "$.namespace")


func _codes_at(rec: ModuleRecord) -> PackedStringArray:
	var out := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		out.append("%s %s %s" % [i.code, i.file, i.json_path])
	return out


## 잠금 해제 조건의 자기 모듈 대상은 반드시 있어야 한다(DATA_MODEL §8.4 "없으면 검증 오류 REF_UNKNOWN_ID", MODULE_SYSTEM §3.4.4) —
## world.unlock·미션 unlock·허브 state_props visible_when·스테이지 unlock. 다른 모듈 대상은 "충족 간주" 규칙이라 의존 선언도 존재 확인도 없다.
## (검토 A-08: 자기 모듈 오타가 그대로 통과 → 그 월드·스테이지가 영영 열리지 않음)
func test_own_module_unlock_targets_must_exist() -> void:
	var w: Dictionary = _src.get_json("sky_garden_min", "world.json")
	w["unlock"] = {"mode": "any", "requires": [
		{"type": "stage_completed", "stage_id": "sky_garden_min.s99"},
		{"type": "world_completed", "world_id": "other_world"},
		{"type": "stage_completed", "stage_id": "other_world.s01"},
		{"type": "mission_completed", "mission_id": "other_world.m07"}]}
	((w["missions"] as Array)[0] as Dictionary)["unlock"] = {"requires": [
		{"type": "stage_stars_at_least", "stage_id": "sky_garden_min.s1", "stars": 2},
		{"type": "stage_completed", "stage_id": "sky_garden_min.s02"}]}
	(w["hub"] as Dictionary)["state_props"] = [{"node": "Bridge", "visible_when": {"requires": [
		{"type": "mission_completed", "mission_id": "sky_garden_min.m99"}]}}]
	_src.put_json("sky_garden_min", "world.json", w)
	var s2: Dictionary = _src.get_json("sky_garden_min", "stages/s02.json")
	s2["unlock"] = {"requires": [{"type": "mission_completed", "mission_id": "sky_garden_min.m01"},
			{"type": "stage_completed", "stage_id": "sky_garden_min.s03"}]}
	_src.put_json("sky_garden_min", "stages/s02.json", s2)
	var rec := _run()
	assert_array(_codes_at(rec)).contains_exactly_in_any_order([
		"REF_UNKNOWN_ID world.json $.unlock.requires[0].stage_id",
		"REF_UNKNOWN_ID world.json $.missions[0].unlock.requires[0].stage_id",
		"REF_UNKNOWN_ID world.json $.hub.state_props[0].visible_when.requires[0].mission_id",
		"REF_UNKNOWN_ID stages/s02.json $.unlock.requires[1].stage_id"])
	var e := _find(rec, "REF_UNKNOWN_ID", "world.json", "$.unlock.requires[0].stage_id")
	if e != null:
		assert_str(e.message).is_equal("stage \"sky_garden_min.s99\" is not defined in this module")
		assert_str(String(e.details.get("kind", ""))).is_equal("stage")


## 스테이지 learning.objectives는 world.json learning_objectives에 있어야 한다(DATA_MODEL §7.3, MODULE_SYSTEM §3.4.4) — 검토 A-08
func test_stage_learning_objectives_must_be_defined() -> void:
	var s1: Dictionary = _src.get_json("sky_garden_min", "stages/s01.json")
	(s1["learning"] as Dictionary)["objectives"] = ["sky_garden_min.obj_sequence", "sky_garden_min.obj_typo"]
	_src.put_json("sky_garden_min", "stages/s01.json", s1)
	var rec := _run()
	assert_array(_codes_at(rec)).contains_exactly(["REF_UNKNOWN_ID stages/s01.json $.learning.objectives[1]"])
	var e := _find(rec, "REF_UNKNOWN_ID")
	if e != null:
		assert_str(e.message).is_equal("objective \"sky_garden_min.obj_typo\" is not defined in this module")


## 보상 items(꾸미기 NsId — DATA_MODEL §7.10·§11.2): 자기 모듈 것은 world.json cosmetics에 있어야 하고(REF_UNKNOWN_ID), 다른 모듈 것은
## 그 모듈을 dependencies에 선언해야 한다(REF_UNDECLARED_DEPENDENCY — 잠금 해제 조건 밖 참조, §2.3). core.* 꾸미기는 Core 소유(P4 대조).
func test_reward_items_own_and_foreign_references() -> void:
	var m: Dictionary = _src.get_json("sky_garden_min", "manifest.json")
	m["dependencies"] = [{"module_id": "declared_world", "min_version": "1.0.0", "optional": true}]
	_src.put_json("sky_garden_min", "manifest.json", m)
	var w: Dictionary = _src.get_json("sky_garden_min", "world.json")
	w["cosmetics"] = [{"cosmetic_id": "sky_garden_min.cos_hat"}]
	w["rewards"] = {"world_complete": {"coins": 10, "xp": 5, "items": ["sky_garden_min.cos_hat", "other_world.cos_cape"]}}
	((w["missions"] as Array)[0] as Dictionary)["rewards"] = {"coins": 1, "items": ["sky_garden_min.cos_nope", "core.cos_star"]}
	_src.put_json("sky_garden_min", "world.json", w)
	var s1: Dictionary = _src.get_json("sky_garden_min", "stages/s01.json")
	s1["rewards"] = {"first_clear": {"coins": 3, "items": ["declared_world.cos_scarf", "bad id"]}}
	_src.put_json("sky_garden_min", "stages/s01.json", s1)
	var rec := _run()
	assert_array(_codes_at(rec)).contains_exactly_in_any_order([
		"REF_UNDECLARED_DEPENDENCY world.json $.rewards.world_complete.items[1]",
		"REF_UNKNOWN_ID world.json $.missions[0].rewards.items[0]",
		"ID_BAD_NSID stages/s01.json $.rewards.first_clear.items[1]"])
	var e := _find(rec, "REF_UNDECLARED_DEPENDENCY")
	if e != null:
		assert_str(e.message).is_equal("references \"other_world.cos_cape\" of module \"other_world\" without declaring a dependency")
		assert_str(String(e.details.get("module_id", ""))).is_equal("other_world")
