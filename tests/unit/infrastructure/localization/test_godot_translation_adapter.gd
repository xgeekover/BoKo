extends GdUnitTestSuite
## GodotTranslationAdapter — 실물(TranslationServer 메인 도메인, ADR-0008·D-034). 전역 상태라 테스트마다 clear() + 로케일 ko 복원(DT-6).
## 계획 ID 없음 — 대체 순서 계획 시험 IT-LO-05는 tests/integration/localization/test_localization_flow.gd(실제 Core 카탈로그).

var _ad: GodotTranslationAdapter


func before_test() -> void:
	_ad = GodotTranslationAdapter.new()
	TranslationServer.set_locale("ko")


func after_test() -> void:
	_ad.clear()
	TranslationServer.set_locale("ko")


func test_add_registers_in_main_domain_for_auto_translation() -> void:
	_ad.add_catalog(&"core", "ko", {"core.ui.run": "실행"})
	_ad.add_catalog(&"core", "en", {"core.ui.run": "Run"})
	assert_str(TranslationServer.translate("core.ui.run")).is_equal("실행")   # Control 자동 번역이 쓰는 길
	_ad.set_locale("en")
	assert_str(_ad.get_locale()).is_equal("en")
	assert_str(TranslationServer.translate("core.ui.run")).is_equal("Run")
	assert_array(Array(_ad.loaded_locales())).is_equal(["en", "ko"])


func test_fallback_chain_current_en_ko_key() -> void:
	_ad.add_catalog(&"core", "ko", {"core.ui.a": "가", "core.ui.ko_only": "한국어만"})
	_ad.add_catalog(&"core", "en", {"core.ui.a": "A", "core.ui.en_only": "English only"})
	_ad.set_locale("ko")
	assert_str(_ad.translate("core.ui.en_only")).is_equal("English only")     # ko → en
	_ad.set_locale("en")
	assert_str(_ad.translate("core.ui.ko_only")).is_equal("한국어만")          # en → ko
	_ad.set_locale("ja")
	assert_str(_ad.translate("core.ui.a")).is_equal("A")                     # ja → en
	assert_str(_ad.translate("core.ui.missing")).is_equal("core.ui.missing") # → 키 그대로
	_ad.set_locale("en_US")
	assert_str(_ad.translate("core.ui.a")).is_equal("A")                     # 언어 부분


func test_mark_missing_in_debug_and_format_args() -> void:
	var dbg := GodotTranslationAdapter.new(true)
	dbg.add_catalog(&"core", "ko", {"core.ui.count": "보석 {count}개"})
	assert_str(dbg.translate("core.ui.nope")).is_equal("【core.ui.nope】")
	assert_str(dbg.translate("core.ui.count", {"count": 3})).is_equal("보석 3개")
	assert_str(dbg.translate("core.ui.count")).is_equal("보석 {count}개")
	dbg.clear()


func test_sources_are_separate_and_core_wins_on_same_key() -> void:
	_ad.add_catalog(&"core", "en", {"core.ui.run": "Run"})
	_ad.add_catalog(&"sky_garden", "en", {"sky_garden.world.name": "Sky Garden", "core.ui.run": "Overwrite"})
	_ad.set_locale("en")
	assert_str(_ad.translate("core.ui.run")).is_equal("Run")   # 먼저 넣은 Core가 이긴다(MODULE_SYSTEM E-6 — 1차 방어는 LOC_FOREIGN_KEY)
	assert_bool(_ad.has_key("sky_garden.world.name", "en")).is_true()
	_ad.remove_catalogs(&"sky_garden")
	assert_bool(_ad.has_key("sky_garden.world.name", "en")).is_false()
	assert_str(TranslationServer.translate("sky_garden.world.name")).is_equal("sky_garden.world.name")
	assert_bool(_ad.has_key("core.ui.run", "en")).is_true()
	_ad.remove_catalogs(&"not_there")   # 없는 출처 = 아무 일 없음


func test_re_adding_same_source_locale_replaces() -> void:
	_ad.add_catalog(&"core", "ko", {"core.ui.run": "실행"})
	_ad.add_catalog(&"core", "ko", {"core.ui.run": "달리기"})
	assert_str(_ad.translate("core.ui.run")).is_equal("달리기")
	_ad.clear()
	assert_str(TranslationServer.translate("core.ui.run")).is_equal("core.ui.run")
	assert_array(Array(_ad.loaded_locales())).is_empty()
