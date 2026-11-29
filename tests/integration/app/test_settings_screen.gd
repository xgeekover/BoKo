extends GdUnitTestSuite
## 설정 화면 회귀(수정 라운드 B-03 — WF-11 §1 "모든 변경은 즉시 반영 + 500 ms 디바운스 저장 · 저장 실패 → 토스트(보호자용)").
## 계획 표 밖 회귀 시험이라 ID 태그가 없다. **실물**: 셸 전부(App.boot·UIManager·설정 화면·AudioManager·SettingsService).
## **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage(실패 주입 fail_next_write)·MemoryLogSink).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)


func after_test() -> void:
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func _open_settings() -> Control:
	assert_bool(_sh.services.game.set_overlay(GameState.Overlay.SETTINGS, true).ok).is_true()
	await _sh.idle(2)
	assert_str(String(_sh.ui().top_screen_id())).is_equal("settings")
	return _sh.ui().get_top_screen()


func _slider(screen: Control, key: String) -> HSlider:
	return screen.find_child("Slider_" + key, true, false) as HSlider


func _stored_master() -> float:
	var storage: InMemorySaveStorage = _sh.services.save_storage as InMemorySaveStorage
	var text: String = storage.get_text(&"settings")
	if text.is_empty():
		return -1.0   # 아직 한 번도 저장하지 않음
	var doc: Variant = JSON.parse_string(text)
	if not (doc is Dictionary):
		return -1.0
	return float(((doc as Dictionary).get("audio", {}) as Dictionary).get("master", -1.0))


func _audio() -> AudioManager:
	return _sh.main.call(&"audio_manager")


func test_volume_applies_immediately_and_saves_after_debounce() -> void:
	var screen: Control = await _open_settings()
	var before: float = float(_sh.services.settings.get_settings().get_value("audio", "master"))
	_slider(screen, "master").value = 30.0
	# 즉시 반영(미리 듣기): 손잡이를 움직인 그 프레임에 버스에 걸린다 — 저장(디스크·SettingsData)은 아직
	assert_float(_audio().get_applied_master()).is_equal_approx(0.30, 0.001)
	assert_float(db_to_linear(AudioServer.get_bus_volume_db(AudioManager.MASTER_BUS))).is_equal_approx(0.30, 0.001)
	assert_float(float(_sh.services.settings.get_settings().get_value("audio", "master"))).is_equal_approx(before, 0.001)
	# 끄는 동안 다시 움직여도 매번 바로 반영
	_slider(screen, "master").value = 45.0
	assert_float(_audio().get_applied_master()).is_equal_approx(0.45, 0.001)
	# 500 ms 디바운스 뒤 저장(마지막 값 하나)
	await get_tree().create_timer(0.7).timeout
	assert_float(float(_sh.services.settings.get_settings().get_value("audio", "master"))).is_equal_approx(0.45, 0.001)
	assert_float(_stored_master()).is_equal_approx(0.45, 0.001)
	assert_float(_audio().get_applied_master()).is_equal_approx(0.45, 0.001)


func test_settings_write_failure_shows_guardian_toast() -> void:
	var storage: InMemorySaveStorage = _sh.services.save_storage as InMemorySaveStorage
	var screen: Control = await _open_settings()
	screen.call(&"select_tab", &"language")
	storage.fail_next_write()
	screen.call(&"press_locale", "en")
	# 값은 메모리에 적용(언어는 바뀜) + 저장 실패 안내(보호자용)가 토스트 큐에
	assert_str(_sh.services.localization.get_locale()).is_equal("en")
	assert_array(Array(_sh.ui().get_toast_keys())).contains(["core.ui.toast.save_failed"])
	_sh.services.settings.set_locale("ko")


func test_volume_write_failure_shows_toast_once_per_visit() -> void:
	var storage: InMemorySaveStorage = _sh.services.save_storage as InMemorySaveStorage
	var screen: Control = await _open_settings()
	storage.fail_next_write()
	_slider(screen, "master").value = 20.0
	screen.call(&"flush_pending")
	storage.fail_next_write()
	_slider(screen, "master").value = 25.0
	screen.call(&"flush_pending")
	var keys: Array = Array(_sh.ui().get_toast_keys())
	assert_int(keys.count("core.ui.toast.save_failed")).is_equal(1)


func test_pending_volume_is_saved_before_window_close_quit() -> void:
	var screen: Control = await _open_settings()
	_slider(screen, "master").value = 40.0
	assert_bool(absf(_stored_master() - 0.40) > 0.001).override_failure_message("saved before debounce").is_true()   # 아직 디바운스 중
	# 창 닫기 → App이 T16 전에 열린 화면의 대기 저장을 끝낸다 → request_quit(잠금 해제·종료 요청)
	_sh.app.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_float(_stored_master()).is_equal_approx(0.40, 0.001)
	var p: FakePlatform = _sh.services.platform as FakePlatform
	assert_array(p.quit_calls).is_equal([0])
	assert_int(p.release_calls).is_equal(1)
