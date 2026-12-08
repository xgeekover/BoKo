extends GdUnitTestSuite
## 의사 로케일 xx(UI_UX_SPEC §9.3 L-4 — 디버그 빌드·시험 도구: UX-A03·IT-LO-08·UX-A08이 이 로케일로 길이 대응을 잰다)가 **모듈 문장도** 만드는가 —
## P4-I2 변경 요청 CR-I2-2(Queen D-086 → P4-FT). 계획 표 밖 회귀 시험(ID 없음).
## 결함(고치기 전): `LocalizationManager.register_pseudo_locale()`이 Core 카탈로그만 xx로 만들어, xx 화면의 모듈 문장(섬·NPC 이름 · 대사 · 미션 ·
##   튜토리얼)은 en으로 대체되었다 — 길이 대응 검사가 모듈 문장을 늘린 글로 재지 못했고, 시험마다 모듈 xx를 손으로 등록했다(test_puzzle_layout
##   register_module_pseudo · N-w1ui-02). 고침 = 제품 LocalizationManager(최소): 의사 로케일을 등록할 때 이미 등록된 모듈 출처의 en으로 xx를 만들고,
##   그 뒤 등록되는 모듈(register_module_catalogs)도 같게.
## ① 단위: FakeTranslation·InMemoryCoreData·FakePlatform·MemoryLogSink(대역) + 실물 LocalizationManager·PseudoLocale · 모듈 레코드는 시험 안 값.
## ② 실제 W1: 실제 셸(ShellFixture — App.boot · 실물 GodotTranslationAdapter(TranslationServer) · 실제 W1 모듈 문장 등록) — W1 en 키 **모두**가 xx에서
##   의사 글(【…~】)로 보이고 en보다 짧지 않다.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W1_ROOT: String = "res://modules"
const W1_EN: String = "res://modules/adventure_island/locales/en.json"

var _sink: MemoryLogSink
var _tr: FakeTranslation
var _data: InMemoryCoreData
var _lm: LocalizationManager
var _events: EventManager


func before_test() -> void:
	_sink = MemoryLogSink.new()
	_tr = FakeTranslation.new()
	_data = InMemoryCoreData.new()
	_events = EventManager.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_lm = LocalizationManager.new(_tr, _data, FakePlatform.new(), _events, BokoLog.new(sinks, BokoLog.Level.DEBUG))
	_data.put_catalog("ko", "ui.json", {"core.ui.run": "실행"})
	_data.put_catalog("en", "ui.json", {"core.ui.run": "Run"})
	assert_bool(_lm.load_core_catalogs().ok).is_true()


func after_test() -> void:
	assert_array(_sink.unconsumed_errors()).override_failure_message(str(_sink.unconsumed_errors())).is_empty()
	_events.dispose()


func _module(id: String, en_name: String) -> ModuleRecord:
	var rec := ModuleRecord.new()
	rec.module_id = StringName(id)
	rec.catalogs = {"ko": {"%s.world.name" % id: "섬 %s" % id}, "en": {"%s.world.name" % id: en_name}}
	return rec


func _xx_value(source_id: StringName, key: String) -> String:
	var by_locale: Dictionary = _tr.catalogs.get(source_id, {})
	return String((by_locale.get("xx", {}) as Dictionary).get(key, ""))


## 모듈이 먼저 등록되고 그 뒤 의사 로케일 → 그 모듈의 xx도 생긴다 · 의사 로케일 뒤에 등록되는 모듈도 · 출처를 지우면 그 xx도 함께
func test_pseudo_locale_builds_module_texts_in_both_orders() -> void:
	assert_bool(_lm.register_module_catalogs(_module("sky_garden", "Sky Garden")).ok).is_true()
	assert_bool(_tr.has_key("sky_garden.world.name", "xx")).is_false()                     # 아직 의사 로케일 없음
	assert_bool(_lm.register_pseudo_locale().ok).is_true()
	assert_bool(_tr.has_key("sky_garden.world.name", "xx")).override_failure_message("module text has no xx (CR-I2-2)").is_true()
	var v: String = _xx_value(&"sky_garden", "sky_garden.world.name")
	assert_bool(PseudoLocale.is_pseudo(v)).override_failure_message(v).is_true()
	assert_str(v).is_equal(PseudoLocale.expand("Sky Garden"))                                # Core xx와 같은 방법(en에서)
	# 의사 로케일이 이미 있을 때 등록되는 모듈
	assert_bool(_lm.register_module_catalogs(_module("robo_bay", "Robo Bay")).ok).is_true()
	assert_str(_xx_value(&"robo_bay", "robo_bay.world.name")).is_equal(PseudoLocale.expand("Robo Bay"))
	# 지원 로케일 목록·Core는 그대로(의사 로케일은 목록에 없다)
	assert_array(Array(_lm.get_supported_locales())).is_equal(["ko", "en"])
	assert_bool(_tr.has_key("core.ui.run", "xx")).is_true()
	_lm.unregister_source(&"sky_garden")
	assert_bool(_tr.has_key("sky_garden.world.name", "xx")).is_false()
	assert_bool(_tr.has_key("robo_bay.world.name", "xx")).is_true()


## 실제 W1: 실제 셸 부팅(모듈 문장 등록) → 의사 로케일 → xx로 바꾸면 W1 en 키 모두가 의사 글(en이 아닌 늘린 글)로 보인다
func test_real_w1_texts_are_pseudo_in_xx() -> void:
	var sh := ShellFixture.new()
	await sh.open(self, {"module_sources": [ResModuleSource.new(W1_ROOT)]})
	var lm: LocalizationManager = sh.services.localization
	assert_bool(sh.services.worlds.has_world(&"adventure_island")).is_true()
	assert_bool(lm.register_pseudo_locale().ok).is_true()
	assert_bool(sh.services.settings.set_locale("xx").ok).is_true()
	await sh.frames(2)
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(W1_EN))
	var en: Dictionary = doc["messages"]
	var bad: PackedStringArray = PackedStringArray()
	for k: Variant in en.keys():
		var shown: String = lm.translate(String(k))
		if not PseudoLocale.is_pseudo(shown) or shown.length() < String(en[k]).length():
			bad.append("%s = %s" % [k, shown.left(60)])
	assert_int(en.size()).is_greater(100)
	assert_array(Array(bad)).override_failure_message("%d W1 keys are not pseudo in xx:\n%s" % [bad.size(),
			"\n".join(bad.slice(0, 10))]).is_empty()
	sh.services.settings.set_locale("ko")
	await sh.frames(1)
	await sh.close()
	assert_array(sh.mem_log.unconsumed_errors()).override_failure_message(str(sh.mem_log.unconsumed_errors())).is_empty()
