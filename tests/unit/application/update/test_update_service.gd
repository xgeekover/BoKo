extends GdUnitTestSuite
## 새 버전 알리기와 바꾸기의 순서(ADR-0033). **실물**: UpdateService · UpdateDocs · SettingsService(TestServices). **대역**: FakeUpdatePort.

const NEW: String = "99.0.0"

var _port: FakeUpdatePort = null
var _s: AppServices = null
var _u: UpdateService = null
var _restarts: int = 0


func before_test() -> void:
	_port = FakeUpdatePort.new()
	var platform := FakePlatform.new()
	platform.os_family = &"windows"
	_s = TestServices.build({"update_port": _port, "platform": platform})
	_s.settings.load_or_default()
	_u = _s.updates
	_restarts = 0
	_u.restart_requested.connect(func() -> void: _restarts += 1)


func after_test() -> void:
	_s.dispose()


func _offered() -> void:
	_u.check()
	_port.answer_new(NEW)
	assert_int(_u.stage()).is_equal(UpdateService.Stage.OFFER)


func test_no_port_means_no_feature() -> void:
	var s: AppServices = TestServices.build()
	s.settings.load_or_default()
	assert_bool(s.updates.is_supported()).is_false()
	assert_str(String(s.updates.on_started())).is_empty()
	s.updates.check()
	assert_int(s.updates.stage()).is_equal(UpdateService.Stage.IDLE)
	assert_bool(s.updates.should_show_card()).is_false()
	s.dispose()


func test_start_checks_once_and_finds_a_version() -> void:
	_u.on_started()
	assert_array(_port.calls).contains_exactly(["clean_up", "fetch:list"])
	_u.check()                                                                   # 하는 중 — 두 번 묻지 않는다
	assert_int(_port.calls.size()).is_equal(2)
	_port.answer_new(NEW)
	assert_str(_u.offer().version).is_equal(NEW)
	assert_bool(_u.should_show_card()).is_true()
	_u.put_off()
	assert_bool(_u.should_show_card()).is_false()
	assert_int(_u.stage()).is_equal(UpdateService.Stage.OFFER)                   # 보호자 공간에서는 여전히 할 수 있다


func test_turned_off_means_no_internet_at_start() -> void:
	_s.settings.set_value(&"parental", &"check_updates", false)
	_u.on_started()
	assert_array(_port.calls).contains_exactly(["clean_up"])
	_u.check()                                                                   # 「지금 확인하기」는 된다
	assert_array(_port.calls).contains(["fetch:list"])


func test_no_internet_is_quiet() -> void:
	_u.check()
	_port.text_ready.emit("list", false, "")
	assert_int(_u.stage()).is_equal(UpdateService.Stage.NONE)
	assert_str(String(_u.last_error())).is_equal("check_failed")
	assert_bool(_u.should_show_card()).is_false()
	_u.check()                                                                   # 다시 할 수 있다
	assert_int(_u.stage()).is_equal(UpdateService.Stage.CHECKING)


func test_the_newest_version_is_not_an_error() -> void:
	_u.check()
	_port.text_ready.emit("list", true, FakeUpdatePort.list_of("0.0.1"))
	assert_int(_u.stage()).is_equal(UpdateService.Stage.NONE)
	assert_str(String(_u.last_error())).is_empty()


## 우리 열쇠로 서명하지 않은 목록은 없는 것과 같다
func test_an_unsigned_list_is_never_offered() -> void:
	_port.signed = false
	_u.check()
	_port.answer_new(NEW)
	assert_int(_u.stage()).is_equal(UpdateService.Stage.NONE)
	assert_object(_u.offer()).is_null()
	assert_bool(_u.start()).is_false()


func test_download_unpack_restart() -> void:
	_offered()
	assert_bool(_u.start()).is_true()
	assert_bool(_u.start()).is_false()
	_port.bytes = 27500000
	assert_float(_u.progress()).is_equal_approx(0.5, 0.001)
	_port.download_ended.emit(&"")
	assert_int(_u.stage()).is_equal(UpdateService.Stage.UNPACKING)
	assert_int(_restarts).is_equal(0)
	_port.unpack_ended.emit(&"")
	assert_array(_port.calls).contains(["unpack:BoKo-99.0.0-windows-x86_64.zip", "swap:" + CoreInfo.CORE_VERSION])
	assert_int(_u.stage()).is_equal(UpdateService.Stage.RESTARTING)
	assert_int(_restarts).is_equal(1)


## 어디서 안 되든 이 게임은 그대로이고 다시 할 수 있다. 켜지지 않은 새 게임 때문에 꺼지지 않는다
func test_every_failure_leaves_this_game_running() -> void:
	_offered()
	_u.start()
	_port.download_ended.emit(&"download_failed")
	assert_str(String(_u.last_error())).is_equal("download_failed")
	assert_int(_u.stage()).is_equal(UpdateService.Stage.OFFER)
	_u.start()
	assert_str(String(_u.last_error())).is_empty()
	_port.download_ended.emit(&"")
	_port.unpack_ended.emit(&"bad_file")
	assert_str(String(_u.last_error())).is_equal("bad_file")
	_port.swap_error = ERR_CANT_FORK
	_u.start()
	_port.download_ended.emit(&"")
	_port.unpack_ended.emit(&"")
	assert_str(String(_u.last_error())).is_equal("start_failed")
	assert_int(_restarts).is_equal(0)


func test_stopping_the_download() -> void:
	_offered()
	_u.start()
	_u.cancel()
	assert_array(_port.calls).contains(["cancel"])
	assert_int(_u.stage()).is_equal(UpdateService.Stage.OFFER)
	_port.download_ended.emit(&"")                                              # 늦게 온 소식은 버린다
	assert_int(_u.stage()).is_equal(UpdateService.Stage.OFFER)


func test_a_computer_that_cannot_update_is_only_told() -> void:
	_port.block = &"read_only"
	_offered()
	assert_bool(_u.should_show_card()).is_true()
	assert_str(String(_u.block_reason())).is_equal("read_only")
	assert_bool(_u.start()).is_false()


func test_the_setting_belongs_to_the_computer() -> void:
	assert_bool(_u.is_enabled()).is_true()
	assert_array(SettingsService.DEVICE_SECTIONS).contains(["parental"])
