extends GdUnitTestSuite
## Save/Load 연동 — 서비스 수준(TEST_PLAN §3.7 IT-SL-05·06). 앱 부팅(App.boot·CompositionRoot — P1-E) 없이
## 부팅 순서의 저장·설정 단계만 실물로 잇는다: 실제 FileSaveStorage(테스트 루트 user://test/it_sl/) + SaveManager + SettingsService +
## EventManager. "재실행" = 서비스를 버리고 같은 루트로 새로 만들어 load_or_default() → load_or_create()(§6.1 순서).
## 대역: FakeClock · FakePlatform(OS 로케일) · MemoryLogSink. LocalizationManager는 쓰지 않는다(null — set_locale 경로 없음).

const ROOT := "user://test/it_sl/"
const T0 := 1795833600

var _clock: FakeClock
var _sink: MemoryLogSink
var _logger: BokoLog


func before_test() -> void:
	_wipe(ROOT)
	_clock = FakeClock.new(T0)
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)


func after_test() -> void:
	if FileAccess.file_exists(ROOT + "settings.json"):
		FileAccess.set_unix_permissions(ROOT + "settings.json", 420)   # 권한을 뺀 테스트가 중간에 끝나도 다음 실행을 막지 않게
	_wipe(ROOT)
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())).is_empty()


## 숨김 파일까지 지운다(DirAccess.get_files_at은 숨김 파일을 뺀다 — 남은 파일이 다음 실행을 오염시키지 않게).
static func _wipe(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var d := DirAccess.open(path)
	d.include_hidden = true
	for f: String in d.get_files():
		DirAccess.remove_absolute(path.path_join(f))
	for sub: String in d.get_directories():
		_wipe(path.path_join(sub))
	DirAccess.remove_absolute(path)


## 한 번의 "실행" — 부팅 순서의 저장·설정 단계(§6.1: 설정 load_or_default → 진행 load_or_create).
class Run:
	var events := EventManager.new()
	var storage: FileSaveStorage
	var settings: SettingsService
	var save: SaveManager
	var settings_result: Result
	var save_result: SaveLoadResult
	var toasts: Array = []
	var save_failed: Array = []

	func _init(root: String, clock: FakeClock, logger: BokoLog) -> void:
		storage = FileSaveStorage.new(root, clock.sleep_ms)
		var platform := FakePlatform.new()
		platform.preferred_locale = "ko"
		settings = SettingsService.new(storage, null, platform, events, logger)
		save = SaveManager.new(storage, clock, events, logger)
		# 메서드 Callable로 구독(람다가 self를 붙잡으면 events ↔ Run 순환 참조로 해제되지 않는다 — §4.4 구독 규칙과 같은 이유)
		events.toast_requested.connect(_on_toast)
		events.save_failed.connect(_on_save_failed)

	func _on_toast(key: String, _args: Dictionary) -> void:
		toasts.append(key)

	func _on_save_failed(e: BokoError) -> void:
		save_failed.append(e)

	func boot() -> Run:
		settings_result = settings.load_or_default()
		save_result = save.load_or_create()
		return self


static func _coins_on_disk(rel: String) -> int:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(ROOT + rel)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return -1
	return int(((j.data as Dictionary)["wallet"] as Dictionary)["coins"])


## @test-id IT-SL-05
func test_corrupt_primary_recovered_end_to_end() -> void:
	# 첫 실행: 진행 두 번 저장 → slot_1.json(코인 20) + slot_1.json.bak(코인 10)
	var first := Run.new(ROOT, _clock, _logger).boot()
	assert_str(String(first.save_result.status)).is_equal("created_new")
	first.save.get_data().coins = 10
	first.save.get_data().stages["adventure_island.s01"] = {"completed": true, "best_stars": 2}
	assert_int(first.save.save_now(&"stage_success")).is_equal(OK)
	_clock.advance_sec(60)
	first.save.get_data().coins = 20
	assert_int(first.save.save_now(&"stage_success")).is_equal(OK)
	assert_int(_coins_on_disk("saves/slot_1.json.bak")).is_equal(10)
	# 디스크의 slot_1.json을 깨뜨림(전원 차단·디스크 오류 흉내)
	var garbage := "{\"format\": \"boko.save\", \"schema_version\": 1, \"wallet\": {\"coi"
	var f := FileAccess.open(ROOT + "saves/slot_1.json", FileAccess.WRITE)
	f.store_string(garbage)
	f.close()
	# 재실행(같은 루트, 새 서비스)
	_clock.advance_sec(3600)
	var t_boot := _clock.unix_now()
	var second := Run.new(ROOT, _clock, _logger).boot()
	# bak 사용
	assert_str(String(second.save_result.status)).is_equal("recovered_backup")
	assert_int(second.save.get_data().coins).is_equal(10)
	assert_bool(second.save.get_progress_view().is_stage_completed(&"adventure_island.s01")).is_true()
	# 보호자용 안내 = 결과 객체의 안내 키 하나(D44-1 — SaveManager는 toast_requested를 보내지 않고, 메인 메뉴가 열린 뒤 셸이
	# 이 키를 한 번 보여 준다: tests/integration/app/test_boot_shell.gd) — 오류 코드·경로 없음
	assert_str(second.save_result.notice_key).is_equal("core.ui.notice.recovered_backup")
	assert_array(second.toasts).is_empty()
	assert_array(second.save_failed).is_empty()
	# 손상본 보관(바이트 그대로, 이름만 결과에 — 경로 아님)
	var name := "slot_1.corrupt-%d.json" % t_boot
	assert_array(Array(second.save_result.preserved)).is_equal([name])
	assert_str(FileAccess.get_file_as_string(ROOT + "saves/" + name)).is_equal(garbage)
	# 끝까지 복구: PRIMARY가 되살아났고, 저장이 정상으로 이어지며, 그다음 실행은 평소대로 불러온다
	assert_int(_coins_on_disk("saves/slot_1.json")).is_equal(10)
	assert_bool(second.save.has_conflict()).is_false()
	second.save.get_data().coins = 11
	assert_int(second.save.save_now(&"stage_success")).is_equal(OK)
	var third := Run.new(ROOT, _clock, _logger).boot()
	assert_str(String(third.save_result.status)).is_equal("loaded")
	assert_int(third.save.get_data().coins).is_equal(11)
	assert_array(third.toasts).is_empty()
	assert_str(FileAccess.get_file_as_string(ROOT + "saves/" + name)).is_equal(garbage)   # 보관본은 그대로 남는다
	# 설정은 이 일과 무관
	assert_bool(second.settings_result.ok).is_true()
	assert_array(second.settings_result.warnings).is_empty()


## @test-id IT-SL-06
func test_settings_corrupt_progress_intact() -> void:
	# 첫 실행: 설정을 바꾸고 진행을 저장
	var first := Run.new(ROOT, _clock, _logger).boot()
	assert_bool(first.settings.set_value(&"audio", &"master", 0.3).ok).is_true()
	assert_bool(first.settings.set_value(&"gameplay", &"execution_speed", 2.0).ok).is_true()
	first.save.get_data().coins = 42
	first.save.get_data().xp_total = 120
	assert_int(first.save.save_now(&"stage_success")).is_equal(OK)
	var slot_files := {}
	for rel: String in ["saves/slot_1.json", "saves/slot_1.json.bak"]:
		if FileAccess.file_exists(ROOT + rel):
			slot_files[rel] = FileAccess.get_file_as_bytes(ROOT + rel)
	# settings.json을 깨뜨림
	var f := FileAccess.open(ROOT + "settings.json", FileAccess.WRITE)
	f.store_string("{ \"format\": \"boko.settings\", \"audio\": { \"master\": 0.3, ")
	f.close()
	_clock.advance_sec(600)
	var second := Run.new(ROOT, _clock, _logger).boot()
	# 설정 = 기본값(OS 로케일 ko), 손상본 보관
	assert_bool(second.settings_result.ok).is_true()
	assert_str(String(second.settings_result.warnings[0].code)).is_equal("settings_corrupt")
	var s := second.settings.get_settings()
	assert_bool(s.to_dict() == SettingsData.create_default("ko").to_dict()).is_true()
	assert_float(float(s.get_value("audio", "master"))).is_equal(0.8)
	var corrupt_copies := 0
	for name: String in DirAccess.get_files_at(ROOT.trim_suffix("/")):
		if name.begins_with("settings.corrupt-") and name.ends_with(".json"):
			corrupt_copies += 1
	assert_int(corrupt_copies).is_equal(1)
	# 진행 그대로 — 상태 loaded, 안내 없음, 값 동일, 진행 파일 바이트 불변
	assert_str(String(second.save_result.status)).is_equal("loaded")
	assert_str(second.save_result.notice_key).is_equal("")
	assert_int(second.save.get_data().coins).is_equal(42)
	assert_int(second.save.get_data().xp_total).is_equal(120)
	assert_array(second.toasts).is_empty()
	for rel: String in slot_files.keys():
		assert_bool(FileAccess.get_file_as_bytes(ROOT + rel) == slot_files[rel]).override_failure_message(rel).is_true()
	# 설정은 기본값으로 다시 써져 다음 실행은 정상 파일을 읽는다(경고 없음)
	var third := Run.new(ROOT, _clock, _logger).boot()
	assert_array(third.settings_result.warnings).is_empty()
	assert_int(third.save.get_data().coins).is_equal(42)


## 수정 라운드 FX-1 회귀(검토 A-06 — C-2) 실물: settings.json이 열리지 않음(권한 0 — 부팅 순간 백신이 잡은 것과 같은 결과) →
## 기본값으로 시작하되 이번 실행엔 설정 파일을 쓰지 않는다. 고치기 전: 기본값으로 다시 써서 원래 파일이 settings.json.bak으로 밀려남.
func test_settings_unopenable_never_overwritten() -> void:
	var first := Run.new(ROOT, _clock, _logger).boot()
	assert_bool(first.settings.set_value(&"audio", &"master", 0.3).ok).is_true()
	assert_bool(first.settings.set_value(&"parental", &"break_reminder_min", 30).ok).is_true()
	var path := ROOT + "settings.json"
	var original := FileAccess.get_file_as_bytes(path)
	var names_before := Array(DirAccess.get_files_at(ROOT.trim_suffix("/")))
	assert_int(FileAccess.set_unix_permissions(path, 0)).is_equal(OK)
	if FileAccess.open(path, FileAccess.READ) != null:
		FileAccess.set_unix_permissions(path, 420)
		fail("this file system ignores permissions — cannot make settings.json unreadable here")
		return
	_clock.advance_sec(60)
	var second := Run.new(ROOT, _clock, _logger).boot()
	assert_bool(second.settings_result.ok).is_true()
	assert_float(float(second.settings.get_settings().get_value("audio", "master"))).is_equal(0.8)   # 기본값(메모리)
	assert_bool(second.settings.set_value(&"audio", &"master", 0.5).ok).is_true()                    # 메모리에서만
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"settings_unavailable")).is_equal(1)
	FileAccess.set_unix_permissions(path, 420)
	assert_bool(FileAccess.get_file_as_bytes(path) == original).override_failure_message("settings.json was overwritten while it could not be opened") \
			.is_true()
	assert_array(Array(DirAccess.get_files_at(ROOT.trim_suffix("/")))).override_failure_message("new files: %s" % str(DirAccess.get_files_at(ROOT.trim_suffix("/")))) \
			.is_equal(names_before)
	# 다음 실행(다시 열림) = 보호자가 맞춘 값 그대로
	var third := Run.new(ROOT, _clock, _logger).boot()
	assert_array(third.settings_result.warnings).is_empty()
	assert_float(float(third.settings.get_settings().get_value("audio", "master"))).is_equal(0.3)
	assert_int(int(third.settings.get_settings().get_value("parental", "break_reminder_min"))).is_equal(30)
