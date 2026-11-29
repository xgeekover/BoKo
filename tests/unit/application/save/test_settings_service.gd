extends GdUnitTestSuite
## SettingsService(ARCHITECTURE §5.14.8, DATA_MODEL §12.4·M-8, TEST_PLAN SD-T13).
## 대역: InMemorySaveStorage · FakePlatform(로케일 ko 고정·apply_display 기록) · MemoryLogSink ·
##       StubLocalization(아래 내부 클래스 — LocalizationManager는 P1-C 소유라 대역을 tests/support에 만들지 않는다, BRIEF §2).

const T0 := 1795833600


## LocalizationManager 자리 채움(set_locale·resolve_initial_locale만 흉내 — 실구현은 P1-C).
class StubLocalization:
	extends LocalizationManager
	var current: String = "ko"
	var set_calls: Array = []

	func _init() -> void:
		super(null, null, null, null, null)

	func set_locale(p_locale: String) -> Result:
		set_calls.append(p_locale)
		if p_locale != "ko" and p_locale != "en":
			return Result.failure_code(&"locale_unsupported", "unsupported " + p_locale)
		current = p_locale
		return Result.success(p_locale)

	func get_locale() -> String:
		return current

	func resolve_initial_locale(saved_locale: String) -> String:
		return saved_locale if saved_locale == "ko" or saved_locale == "en" else "en"


var _clock: FakeClock
var _storage: InMemorySaveStorage
var _sink: MemoryLogSink
var _logger: BokoLog
var _events: EventManager
var _platform: FakePlatform
var _loc: StubLocalization
var _changed: Array = []
var _relayed: Array = []


func before_test() -> void:
	_clock = FakeClock.new(T0)
	_storage = InMemorySaveStorage.new(_clock)
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)
	_events = EventManager.new()
	_platform = FakePlatform.new()
	_platform.preferred_locale = "ko"
	_loc = StubLocalization.new()
	_changed = []
	_relayed = []
	_events.settings_changed.connect(func(section: StringName) -> void: _relayed.append(section))


func after_test() -> void:
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())).is_empty()


func _service(migrator: SettingsMigrator = null) -> SettingsService:
	var svc := SettingsService.new(_storage, _loc, _platform, _events, _logger, migrator)
	svc.changed.connect(func(section: StringName) -> void: _changed.append(section))
	return svc


func _saved_settings() -> Dictionary:
	var j := JSON.new()
	if j.parse(_storage.get_text(&"settings")) != OK:
		return {}
	return j.data


static func _save_text(coins: int) -> String:
	var s := SaveData.create_default(T0)
	s.coins = coins
	return JSON.stringify(s.to_dict())


## @test-id SD-T13
func test_settings_corrupt_uses_defaults_slot_untouched() -> void:
	var slot_text := _save_text(7)
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, slot_text)
	_clock.set_unix(T0 + 50)
	_storage.put_text(&"settings", SaveStoragePort.Copy.PRIMARY, "{ \"format\": \"boko.settings\", \"audio\": ")
	var svc := _service()
	var r := svc.load_or_default()
	assert_bool(r.ok).is_true()
	assert_bool(r.warnings.size() >= 1).is_true()
	assert_str(String(r.warnings[0].code)).is_equal("settings_corrupt")
	var s: SettingsData = r.value
	assert_bool(s.to_dict() == SettingsData.create_default("ko").to_dict()).is_true()   # 기본값(OS 로케일 ko)
	assert_object(svc.get_settings()).is_same(s)
	# 손상본 보관(이름 = 그 파일의 수정 시각) — 지우지 않는다
	assert_str(_storage.get_file_text("settings.corrupt-%d.json" % (T0 + 50))).is_equal("{ \"format\": \"boko.settings\", \"audio\": ")
	# 진행 저장 영향 0: 설정 서비스는 slot_1을 읽지도 쓰지도 않는다
	assert_int(_storage.all_ops_for(&"slot_1")).is_equal(0)
	assert_str(_storage.get_text(&"slot_1")).is_equal(slot_text)
	# 진행은 따로 그대로 불러와진다
	var sm := SaveManager.new(_storage, _clock, _events, _logger)
	var lr := sm.load_or_create()
	assert_str(String(lr.status)).is_equal("loaded")
	assert_int(sm.get_data().coins).is_equal(7)
	# 설정은 기본값으로 다시 써져 다음 실행은 정상 파일을 읽는다
	assert_str(String(_saved_settings().get("format", ""))).is_equal("boko.settings")
	# 대조: 파일 없음 = 기본값, 쓰기 0
	before_test()
	var svc2 := _service()
	assert_bool(svc2.load_or_default().ok).is_true()
	assert_str(svc2.get_settings().locale).is_equal("ko")
	assert_int(_storage.write_attempts).is_equal(0)
	assert_int(_storage.all_ops_for(&"slot_1")).is_equal(0)


func test_field_level_problems_reset_only_that_field() -> void:
	var raw := SettingsData.create_default("en").to_dict()
	raw["locale"] = "fr"
	(raw["audio"] as Dictionary)["music"] = 0.25
	(raw["audio"] as Dictionary)["master"] = "loud"
	(raw["display"] as Dictionary)["ui_scale"] = 0.75     # v0.2 이전 값 → 1.0으로 자름(§12.4)
	(raw["gameplay"] as Dictionary)["execution_speed"] = 9.0
	_storage.put_text(&"settings", SaveStoragePort.Copy.PRIMARY, JSON.stringify(raw))
	var r := _service().load_or_default()
	var s: SettingsData = r.value
	assert_str(s.locale).is_equal("ko")                                    # 미지원 → OS 기본
	assert_float(float(s.get_value("audio", "music"))).is_equal(0.25)      # 맞는 값은 그대로
	assert_float(float(s.get_value("audio", "master"))).is_equal(0.8)      # 틀린 값만 기본값
	assert_float(float(s.get_value("display", "ui_scale"))).is_equal(1.0)
	assert_float(float(s.get_value("gameplay", "execution_speed"))).is_equal(1.0)
	var codes: Array = []
	for w: BokoError in r.warnings:
		codes.append(String(w.code))
	assert_int(codes.count("setting_reset")).is_equal(3)
	assert_int(codes.count("setting_clamped")).is_equal(1)
	(raw["display"] as Dictionary)["ui_scale"] = 2.0
	assert_float(float((SettingsData.from_dict(raw).value as SettingsData).get_value("display", "ui_scale"))).is_equal(1.5)


func test_set_value_validates_saves_and_signals() -> void:
	var svc := _service()
	svc.load_or_default()
	var r := svc.set_value(&"audio", &"master", 0.5)
	assert_bool(r.ok).is_true()
	assert_float(float(((_saved_settings()["audio"]) as Dictionary)["master"])).is_equal(0.5)
	assert_array(_changed).is_equal([&"audio"])
	assert_array(_relayed).is_equal([&"audio"])
	var writes := _storage.count_ops("write:settings")
	# 같은 값 = 쓰기·신호 없음
	assert_bool(svc.set_value(&"audio", &"master", 0.5).ok).is_true()
	assert_int(_storage.count_ops("write:settings")).is_equal(writes)
	assert_array(_changed).is_equal([&"audio"])
	# 범위 밖 · 모르는 키 = 실패, 쓰기 0
	assert_bool(svc.set_value(&"audio", &"master", 1.01).has_error_code(&"setting_out_of_range")).is_true()
	assert_bool(svc.set_value(&"display", &"window_mode", "maximized").has_error_code(&"setting_out_of_range")).is_true()
	assert_bool(svc.set_value(&"display", &"vsync", 1).has_error_code(&"setting_out_of_range")).is_true()
	assert_bool(svc.set_value(&"display", &"zoom", 1).has_error_code(&"setting_unknown")).is_true()
	assert_bool(svc.set_value(&"secret", &"x", 1).has_error_code(&"setting_unknown")).is_true()
	assert_int(_storage.count_ops("write:settings")).is_equal(writes)
	# 정수 필드는 정수로 저장(120.0 → 120)
	assert_bool(svc.set_value(&"display", &"max_fps", 120.0).ok).is_true()
	assert_int(typeof(svc.get_settings().get_value("display", "max_fps"))).is_equal(TYPE_INT)
	assert_int(int(((_saved_settings()["display"]) as Dictionary)["max_fps"])).is_equal(120)
	# 쓰기 실패 = 값은 적용, ok + 경고, 신호는 나감(진행 저장 실패와 달리 ERROR 아님 — 설정은 다음 변경 때 다시 쓴다)
	_storage.fail_next_write()
	var rf := svc.set_value(&"gameplay", &"show_trail", false)
	assert_bool(rf.ok).is_true()
	assert_str(String(rf.warnings[0].code)).is_equal("settings_write_failed")
	assert_bool(svc.get_settings().get_value("gameplay", "show_trail")).is_false()
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"settings_write_failed")).is_equal(1)
	# 설정 쓰기는 대조 생략(FP_UNCHECKED)이라 다른 쪽이 파일을 바꿨어도 쓴다(설정은 잠금만 — SM-7)
	_storage.put_text(&"settings", SaveStoragePort.Copy.PRIMARY, JSON.stringify(SettingsData.create_default("en").to_dict()))
	assert_bool(svc.set_value(&"audio", &"sfx", 0.1).ok).is_true()
	assert_float(float(((_saved_settings()["audio"]) as Dictionary)["sfx"])).is_equal(0.1)
	assert_int(_storage.all_ops_for(&"slot_1")).is_equal(0)


func test_not_loaded_refuses_writes() -> void:
	var svc := _service()
	assert_bool(svc.is_loaded()).is_false()
	assert_str(svc.get_settings().locale).is_equal("ko")   # 기본값 보기 — I/O 없음
	assert_bool(svc.set_value(&"audio", &"master", 0.1).has_error_code(&"not_loaded")).is_true()
	assert_bool(svc.set_locale("en").has_error_code(&"not_loaded")).is_true()
	assert_int(_storage.ops.size()).is_equal(0)
	assert_array(_loc.set_calls).is_empty()
	assert_array(_changed).is_empty()


func test_set_locale_after_localization_success() -> void:
	var svc := _service()
	svc.load_or_default()
	assert_bool(svc.set_locale("en").ok).is_true()
	assert_array(_loc.set_calls).is_equal(["en"])
	assert_str(String(_saved_settings()["locale"])).is_equal("en")
	assert_array(_changed).is_equal([&"locale"])
	var writes := _storage.count_ops("write:settings")
	var r := svc.set_locale("fr")   # LocalizationManager가 거부 → 저장하지 않음
	assert_bool(r.has_error_code(&"locale_unsupported")).is_true()
	assert_int(_storage.count_ops("write:settings")).is_equal(writes)
	assert_str(svc.get_settings().locale).is_equal("en")


func test_apply_all_applies_locale_and_display() -> void:
	var raw := SettingsData.create_default("en").to_dict()
	raw["locale"] = "en"
	(raw["display"] as Dictionary)["window_mode"] = "fullscreen"
	(raw["display"] as Dictionary)["vsync"] = false
	(raw["display"] as Dictionary)["max_fps"] = 120
	_storage.put_text(&"settings", SaveStoragePort.Copy.PRIMARY, JSON.stringify(raw))
	var svc := _service()
	svc.load_or_default()
	svc.apply_all()
	assert_array(_loc.set_calls).is_equal(["en"])
	assert_int(_platform.apply_display_calls.size()).is_equal(1)
	var c: Dictionary = _platform.apply_display_calls[0]
	assert_str(String(c["window_mode"])).is_equal("fullscreen")
	assert_bool(c["vsync"]).is_false()
	assert_int(c["max_fps"]).is_equal(120)
	assert_int(_storage.write_attempts).is_equal(0)   # 적용은 쓰지 않는다


func test_newer_settings_read_only_and_temp_recovery() -> void:
	var raw := SettingsData.create_default("en").to_dict()
	raw["schema_version"] = 7
	(raw["audio"] as Dictionary)["music"] = 0.2
	var text := JSON.stringify(raw)
	_storage.put_text(&"settings", SaveStoragePort.Copy.PRIMARY, text)
	var svc := _service()
	svc.load_or_default()
	assert_bool(svc.is_read_only()).is_true()
	assert_float(float(svc.get_settings().get_value("audio", "music"))).is_equal(0.2)
	assert_bool(svc.set_value(&"audio", &"music", 0.3).ok).is_true()   # 메모리에서만
	assert_int(_storage.write_attempts).is_equal(0)
	assert_str(_storage.get_text(&"settings")).is_equal(text)
	# PRIMARY가 없고 TEMP만(5단계 중단 흔적) → TEMP를 읽고 PRIMARY로 되살린다
	before_test()
	var tmp_raw := SettingsData.create_default("en").to_dict()
	(tmp_raw["audio"] as Dictionary)["voice"] = 0.4
	_storage.put_text(&"settings", SaveStoragePort.Copy.TEMP, JSON.stringify(tmp_raw))
	var svc2 := _service()
	svc2.load_or_default()
	assert_float(float(svc2.get_settings().get_value("audio", "voice"))).is_equal(0.4)
	assert_float(float((_saved_settings()["audio"] as Dictionary)["voice"])).is_equal(0.4)
	# 설정 마이그레이션(테스트 전용 v1 → v2): 보관 뒤 다시 씀
	before_test()
	_storage.put_text(&"settings", SaveStoragePort.Copy.PRIMARY, JSON.stringify(SettingsData.create_default("ko").to_dict()))
	var svc3 := _service(SettingsMigrator.new(2, {1: func(d: Dictionary, _t: int) -> Dictionary: return d}))
	svc3.load_or_default()
	assert_bool(_storage.has_file("settings.v1.premigrate.bak")).is_true()
	assert_int(int(_saved_settings()["schema_version"])).is_equal(2)


# ---------------------------------------------------------------- 수정 라운드 FX-1 회귀(검토 A-06 — 계약 변경 C-2)

## C-2: 설정 파일이 **열리지 않으면**(io_error — 손상이 아니다) 기본값을 메모리에서만 쓰고 이번 실행엔 설정 파일을 쓰지 않는다(WARN 1회).
## 고치기 전: 손상과 같은 길 — 보관 복사 실패 WARN → 기본값으로 다시 쓰기(원래 파일은 .bak으로 밀려 다음 쓰기에 사라짐).
func test_settings_unopenable_defaults_in_memory_only() -> void:
	var custom := SettingsData.create_default("en")
	custom.set_value_checked("audio", "master", 0.3)
	var text := JSON.stringify(custom.to_dict())
	_storage.put_text(&"settings", SaveStoragePort.Copy.PRIMARY, text)
	_storage.set_unreadable(&"settings")
	var svc := _service()
	var r := svc.load_or_default()
	assert_bool(r.ok).is_true()
	var codes: Array = []
	for w: BokoError in r.warnings:
		codes.append(String(w.code))
	assert_array(codes).is_equal(["settings_unavailable"])
	assert_bool(svc.get_settings().to_dict() == SettingsData.create_default("ko").to_dict()).is_true()   # 기본값(OS 로케일)
	assert_int(_storage.write_attempts).override_failure_message("settings writes while the file cannot be opened: %s" % str(_storage.ops)) \
			.is_equal(0)
	# 바꾼 값은 메모리에만(적용·신호는 그대로), 쓰기 실패 경고도 없다 — 이번 실행엔 쓰지 않기로 했으므로
	var sv := svc.set_value(&"audio", &"master", 0.5)
	assert_bool(sv.ok).is_true()
	assert_array(sv.warnings).is_empty()
	assert_float(float(svc.get_settings().get_value("audio", "master"))).is_equal(0.5)
	assert_array(_changed).is_equal([&"audio"])
	assert_bool(svc.set_locale("en").ok).is_true()
	assert_int(_storage.write_attempts).is_equal(0)
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"settings_unavailable")).is_equal(1)
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"settings_preserve_failed")).is_equal(0)
	# 다음 실행에 파일이 다시 열리면 원래 설정 그대로
	_storage.set_unreadable(&"settings", SaveStoragePort.Copy.PRIMARY, false)
	assert_str(_storage.get_text(&"settings")).is_equal(text)
	var svc2 := _service()
	svc2.load_or_default()
	assert_float(float(svc2.get_settings().get_value("audio", "master"))).is_equal(0.3)
	assert_str(svc2.get_settings().locale).is_equal("en")
	# PRIMARY 없음 + TEMP(5단계 중단 흔적)가 열리지 않음도 같다 — TEMP를 다음 쓰기가 덮지 않게
	before_test()
	_storage.put_text(&"settings", SaveStoragePort.Copy.TEMP, text)
	_storage.set_unreadable(&"settings", SaveStoragePort.Copy.TEMP)
	var svc3 := _service()
	var r3 := svc3.load_or_default()
	assert_int(r3.warnings.size()).is_equal(1)
	if r3.warnings.size() == 1:
		assert_str(String(r3.warnings[0].code)).is_equal("settings_unavailable")
	assert_bool(svc3.set_value(&"audio", &"master", 0.6).ok).is_true()
	assert_int(_storage.write_attempts).is_equal(0)
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"settings_unavailable")).is_equal(1)
