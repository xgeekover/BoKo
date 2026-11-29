extends GdUnitTestSuite
## LocalizationManager(ARCHITECTURE §5.14.8, LC-1~LC-4) 단위 시험 — **대역 사용**: FakeTranslation(TranslationPort),
## InMemoryCoreData(CoreDataPort), MemoryLogSink(로그), 이 파일 안 StubPlatform(PlatformPort — P1-B의 FakePlatform을 만들지 않기 위해
## class_name 없는 내부 클래스). 실물 어댑터·실제 파일 경로는 tests/integration/localization/test_localization_flow.gd.
## 계획 ID 없음(P1-E의 IT-LO-01·03·04가 이 클래스를 바로 쓸 수 있게 검증해 둔다).


class StubPlatform:
	extends PlatformPort
	var preferred: String = "ko"

	func get_os_family() -> StringName: return &"other"
	func get_preferred_locale() -> String: return preferred
	func is_debug_build() -> bool: return true
	func has_build_feature(_tag: StringName) -> bool: return false
	func get_user_args() -> PackedStringArray: return PackedStringArray()
	func apply_display(_window_mode: StringName, _vsync: bool, _max_fps: int) -> void: pass
	func get_user_data_dir_display() -> String: return "user://"
	func get_screen_scale() -> float: return 1.0
	func get_memory_usage_bytes() -> int: return 0
	func request_quit(_exit_code: int) -> void: pass
	func acquire_instance_lock(_root: String) -> InstanceLockResult: return InstanceLockResult.new()
	func refresh_instance_lock() -> bool: return true
	func release_instance_lock() -> void: pass


var _sink: MemoryLogSink
var _tr: FakeTranslation
var _data: InMemoryCoreData
var _platform: StubPlatform
var _events: EventManager
var _lm: LocalizationManager


func before_test() -> void:
	_sink = MemoryLogSink.new()
	_tr = FakeTranslation.new()
	_data = InMemoryCoreData.new()
	_platform = StubPlatform.new()
	_events = EventManager.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_lm = LocalizationManager.new(_tr, _data, _platform, _events, BokoLog.new(sinks, BokoLog.Level.DEBUG))


func after_test() -> void:
	# DT-12: 단언으로 소비되지 않은 ERROR가 남으면 실패
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())).is_empty()
	_events.dispose()


func _put_pair(ko: Dictionary, en: Dictionary) -> void:
	_data.put_catalog("ko", "ui.json", ko)
	_data.put_catalog("en", "ui.json", en)


func _codes(r: Result) -> Array:
	var out: Array = []
	if not r.ok and typeof(r.value) == TYPE_ARRAY:
		for e: Variant in r.value:
			out.append(String((e as BokoError).code))
	return out


func test_load_core_catalogs_registers_ko_en() -> void:
	_data.put_catalog("ko", "a.json", {"core.ui.run": "실행"})
	_data.put_catalog("ko", "b.json", {"core.ui.stop": "멈춤"})
	_data.put_catalog("en", "a.json", {"core.ui.run": "Run"})
	_data.put_catalog("en", "b.json", {"core.ui.stop": "Stop"})
	var r := _lm.load_core_catalogs()
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	assert_array(Array(r.value as PackedStringArray)).contains_exactly_in_any_order(["ko", "en"])
	assert_int(_tr.count_calls(&"add_catalog")).is_equal(2)
	assert_bool(_tr.has_key("core.ui.stop", "en")).is_true()
	assert_array(Array(_lm.get_supported_locales())).is_equal(["ko", "en"])
	assert_int(_sink.count(BokoLog.Level.INFO, &"i18n")).is_equal(1)


func test_missing_required_locale_fails() -> void:
	_data.put_catalog("ko", "ui.json", {"core.ui.run": "실행"})
	var r := _lm.load_core_catalogs()
	assert_bool(r.ok).is_false()
	assert_str(String(r.error.code)).is_equal("core_catalog_invalid")
	assert_str(r.error.user_message_key).is_equal("core.ui.notice.boot_failed")
	assert_array(_codes(r)).contains(["LOC_REQUIRED_LOCALE_MISSING"])
	# ko는 LC-1을 통과했으므로 등록된다(시작 오류 화면용 — N-C03)
	assert_bool(_tr.has_key("core.ui.run", "ko")).is_true()
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"i18n", &"LOC_REQUIRED_LOCALE_MISSING")).is_equal(1)


func test_duplicate_key_across_files_fails_that_locale() -> void:
	_data.put_catalog("ko", "a.json", {"core.ui.run": "실행"})
	_data.put_catalog("ko", "b.json", {"core.ui.run": "달리기"})
	_data.put_catalog("en", "a.json", {"core.ui.run": "Run"})
	var r := _lm.load_core_catalogs()
	assert_array(_codes(r)).contains(["LOC_DUPLICATE_KEY"])
	assert_bool(_tr.has_key("core.ui.run", "ko")).is_false()
	assert_bool(_tr.has_key("core.ui.run", "en")).is_true()
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"i18n", &"LOC_DUPLICATE_KEY")).is_equal(1)


func test_key_set_and_placeholder_mismatch_lc2() -> void:
	_put_pair({"core.ui.run": "실행", "core.ui.count": "{n}개", "core.ui.only_ko": "한"},
			{"core.ui.run": "Run", "core.ui.count": "{count} items"})
	var r := _lm.load_core_catalogs()
	assert_bool(r.ok).is_false()
	assert_array(_codes(r)).contains_exactly_in_any_order(["LOC_KEY_SET_MISMATCH", "LOC_PLACEHOLDER_MISMATCH"])
	assert_int(_sink.consume_all_errors()).is_equal(2)


func test_bad_files_fail_with_module_codes() -> void:
	_data.put_text("res://localization/ko/ui.json", '{"format": "boko.locale", "schema_version": 1, "locale": "ko", "namespace": "core", ' +
			'"messages": {"core.ui.run": "실행", "core.ui.run": "또"}}')
	_data.put_catalog("en", "ui.json", {"core.ui.run": "Run", "core.sfx.bell": "ding"})
	_data.put_catalog("en", "ok.json", {"core.ui.stop": "Stop"})
	_data.fail_read("res://localization/en/ok.json", &"io_error")
	var r := _lm.load_core_catalogs()
	assert_array(_codes(r)).contains(["JSON_DUPLICATE_KEY", "LOC_ASSET_KEY", "LOC_READ_FAILED"])
	assert_int(_tr.count_calls(&"add_catalog")).is_equal(0)
	assert_int(_sink.consume_all_errors()).is_equal(3)


func test_locale_folder_rules() -> void:
	_put_pair({"core.ui.run": "실행"}, {"core.ui.run": "Run"})
	_data.put_catalog("Japanese", "ui.json", {"core.ui.run": "x"})
	_data.put_text("res://localization/fr/readme.txt", "not json")
	var r := _lm.load_core_catalogs()
	assert_array(_codes(r)).contains_exactly_in_any_order(["LOC_BAD_LOCALE", "LOC_NO_FILES"])
	assert_int(_sink.consume_all_errors()).is_equal(2)


func test_register_catalog_validates_and_rejects_all_or_nothing() -> void:
	var bad := _lm.register_catalog(&"core", "ko", {"core.ui.run": "실행", "core.ui": "x"})
	assert_bool(bad.ok).is_false()
	assert_str(String(bad.error.code)).is_equal("catalog_invalid")
	assert_int(_tr.count_calls(&"add_catalog")).is_equal(0)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"i18n", &"LOC_BAD_KEY")).is_equal(1)
	assert_bool(_lm.register_catalog(&"core", "Korean", {"core.ui.run": "x"}).has_error_code(&"catalog_invalid")).is_true()
	assert_bool(_lm.register_catalog(&"Bad-Id", "ko", {"core.ui.run": "x"}).has_error_code(&"catalog_invalid")).is_true()
	var ok := _lm.register_catalog(&"core", "ko", {"core.ui.run": "실행"})
	assert_bool(ok.ok).is_true()
	assert_int(int(ok.value)).is_equal(1)


func test_module_catalogs_own_namespace_and_rollback() -> void:
	var rec := ModuleRecord.new()
	rec.module_id = &"sky_garden"
	rec.catalogs = {"ko": {"sky_garden.world.name": "하늘 정원"}, "en": {"sky_garden.world.name": "Sky Garden"}}
	var r := _lm.register_module_catalogs(rec)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	assert_bool(_tr.has_key("sky_garden.world.name", "en")).is_true()
	# 다른 모듈이 Core 키를 정의하면(LOC_FOREIGN_KEY) 그 모듈은 하나도 등록되지 않는다
	var evil := ModuleRecord.new()
	evil.module_id = &"evil_isle"
	evil.catalogs = {"en": {"evil_isle.world.name": "Evil"}, "ko": {"evil_isle.world.name": "악", "core.ui.run": "덮어쓰기"}}
	var r2 := _lm.register_module_catalogs(evil)
	assert_bool(r2.ok).is_false()
	assert_bool(_tr.has_key("evil_isle.world.name", "en")).is_false()
	assert_int(_tr.count_calls(&"remove_catalogs")).is_greater_equal(1)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"i18n", &"LOC_FOREIGN_KEY")).is_equal(1)
	# ko·en 둘 다 필요(REQ-MOD-035)
	var half := ModuleRecord.new()
	half.module_id = &"half_isle"
	half.catalogs = {"ko": {"half_isle.world.name": "반"}}
	assert_bool(_lm.register_module_catalogs(half).ok).is_false()
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"i18n", &"LOC_REQUIRED_LOCALE_MISSING")).is_equal(1)
	# 예약 이름 core는 모듈 id가 아니다
	var core_rec := ModuleRecord.new()
	core_rec.module_id = &"core"
	core_rec.catalogs = {"ko": {"core.ui.run": "x"}, "en": {"core.ui.run": "x"}}
	assert_bool(_lm.register_module_catalogs(core_rec).ok).is_false()
	# 출처 제거 = 그 출처만
	_lm.unregister_source(&"sky_garden")
	assert_bool(_tr.has_key("sky_garden.world.name", "en")).is_false()


func test_set_locale_rules_and_relay() -> void:
	_put_pair({"core.ui.run": "실행"}, {"core.ui.run": "Run"})
	assert_bool(_lm.load_core_catalogs().ok).is_true()
	_tr.locale = "ko"
	var own: Array[String] = []
	var relayed: Array[String] = []
	var on_own := func(l: String) -> void: own.append(l)
	var on_relay := func(l: String) -> void: relayed.append(l)
	_lm.locale_changed.connect(on_own)
	_events.locale_changed.connect(on_relay)
	assert_bool(_lm.set_locale("ja").has_error_code(&"locale_unsupported")).is_true()
	assert_bool(_lm.set_locale("xx").has_error_code(&"locale_unsupported")).is_true()
	assert_bool(_lm.set_locale("ko").ok).is_true()          # 같은 값 = 신호 없음
	assert_array(own).is_empty()
	assert_bool(_lm.set_locale("en").ok).is_true()
	assert_array(own).is_equal(["en"])
	assert_array(relayed).is_equal(["en"])                  # EV-1: 같은 사실을 중계 신호로 한 번
	assert_str(_lm.get_locale()).is_equal("en")
	assert_int(_tr.count_calls(&"set_locale")).is_equal(1)
	_lm.locale_changed.disconnect(on_own)
	_events.locale_changed.disconnect(on_relay)


func test_resolve_initial_locale() -> void:
	_put_pair({"core.ui.run": "실행"}, {"core.ui.run": "Run"})
	assert_bool(_lm.load_core_catalogs().ok).is_true()
	assert_str(_lm.resolve_initial_locale("en")).is_equal("en")
	_platform.preferred = "ko"
	assert_str(_lm.resolve_initial_locale("")).is_equal("ko")
	assert_str(_lm.resolve_initial_locale("ja")).is_equal("ko")
	_platform.preferred = "en"
	assert_str(_lm.resolve_initial_locale("")).is_equal("en")
	_platform.preferred = "fr"
	assert_str(_lm.resolve_initial_locale("")).is_equal("en")
	assert_str(_lm.resolve_initial_locale("xx")).is_equal("en")   # 의사 로케일은 저장 값으로 받지 않는다


func test_translate_warns_once_for_unknown_key_and_missing_keys() -> void:
	_put_pair({"core.ui.run": "실행"}, {"core.ui.run": "Run"})
	assert_bool(_lm.load_core_catalogs().ok).is_true()
	assert_str(_lm.translate("core.ui.nope")).is_equal("core.ui.nope")   # FakeTranslation = 키 그대로
	_lm.translate("core.ui.nope")
	assert_int(_sink.count(BokoLog.Level.WARN, &"i18n")).is_equal(1)
	_lm.translate("core.ui.run")
	assert_int(_sink.count(BokoLog.Level.WARN, &"i18n")).is_equal(1)
	assert_array(Array(_lm.missing_keys(PackedStringArray(["core.ui.run", "core.ui.nope", "core.ui.zzz"]), "en"))) \
			.is_equal(["core.ui.nope", "core.ui.zzz"])
	assert_bool(_lm.has_key("core.ui.run", "ko")).is_true()


func test_pseudo_locale_registration() -> void:
	assert_bool(_lm.register_pseudo_locale().ok).is_false()     # en이 먼저 있어야 한다
	_put_pair({"core.ui.run": "실행", "core.ui.count": "{n}개"}, {"core.ui.run": "Run", "core.ui.count": "{n} items"})
	assert_bool(_lm.load_core_catalogs().ok).is_true()
	var r := _lm.register_pseudo_locale()
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	assert_bool(_lm.is_pseudo_locale_registered()).is_true()
	assert_bool(_tr.has_key("core.ui.count", "xx")).is_true()
	var xx: Dictionary = _lm.core_messages("xx")
	assert_bool(PseudoLocale.is_pseudo(String(xx["core.ui.run"]))).is_true()
	assert_str(String(xx["core.ui.count"])).contains("{n}")
	assert_array(Array(_lm.get_supported_locales())).is_equal(["ko", "en"])
	_tr.locale = "ko"
	assert_bool(_lm.set_locale("xx").ok).is_true()
	_lm.unregister_source(&"core")
	assert_bool(_lm.is_pseudo_locale_registered()).is_false()
	assert_array(Array(_lm.get_supported_locales())).is_empty()
