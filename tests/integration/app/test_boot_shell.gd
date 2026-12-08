extends GdUnitTestSuite
## 셸 부팅(App.boot — ARCHITECTURE §6.1·§5.8 LK) 통합 시험. **실물**: main.tscn·App·SceneManager·UIManager·화면·CompositionRoot 조립 순서,
## GodotTranslationAdapter + CoreDataLoader(실제 Core 카탈로그), 제품 ResourceManager. **대역**(TestServices): FakePlatform(잠금 결과 주입) ·
## FakeClock · InMemorySaveStorage · MemoryLogSink. FileLogSink만 실제 파일(user://test/sd_t26/ — DT-5).
## SD-T26(P1-B → P1-E, D44-2) · D44-1 불러오기 안내 표시 경로 · 부팅 실패 → BOOT_ERROR.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ROOT: String = "user://test/sd_t26/"

var _shells: Array = []


func after_test() -> void:
	for sh: Variant in _shells:
		await (sh as ShellFixture).close()
		assert_array((sh as ShellFixture).mem_log.unconsumed_errors()) \
				.override_failure_message(str((sh as ShellFixture).mem_log.unconsumed_errors())).is_empty()
	_shells.clear()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))


func _config(sub: String) -> AppConfig:
	var c: AppConfig = TestServices.default_config(ROOT + sub + "/")
	c.enable_file_log = true   # FileLogSink 생성 여부가 판정 대상(LK-5)
	return c


func _boot(platform: FakePlatform, sub: String, extra: Dictionary = {}) -> ShellFixture:
	var sh := ShellFixture.new()
	_shells.append(sh)
	var o: Dictionary = extra.duplicate()
	o["platform"] = platform
	o["config"] = _config(sub)
	await sh.open(self, o)
	return sh


## App은 한 번에 셸 하나만 쥔다 — 다음 경우 전에 닫는다(소비되지 않은 ERROR 확인 포함)
func _close(sh: ShellFixture) -> void:
	_shells.erase(sh)
	await sh.close()
	assert_array(sh.mem_log.unconsumed_errors()).override_failure_message(str(sh.mem_log.unconsumed_errors())).is_empty()


func _log_file(sub: String) -> String:
	return ROOT + sub + "/logs/boko.log"


func _warns(sh: ShellFixture, code: StringName) -> int:
	return sh.mem_log.find(BokoLog.Level.WARN, &"boot", code).size()


## @test-id SD-T26
func test_single_instance_lock_rules() -> void:
	# --- acquired: 정상 부팅(메인 메뉴), 하트비트 켬, 잠금 경고 0, FileLogSink 있음(대조군)
	var p_ok := FakePlatform.with_lock(&"acquired")
	var ok: ShellFixture = await _boot(p_ok, "acquired")
	assert_array(p_ok.acquire_calls).is_equal([ROOT + "acquired/"])
	assert_int(ok.services.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_str(String(ok.ui().top_screen_id())).is_equal("main_menu")
	assert_bool(ok.main.call(&"is_lock_heartbeat_active")).is_true()
	assert_int(_warns(ok, &"lock_stale") + _warns(ok, &"lock_unavailable")).is_equal(0)
	assert_bool(FileAccess.file_exists(_log_file("acquired"))).is_true()
	# 정상 종료(T16): release_instance_lock 1회 → request_quit(0)
	ok.services.game.request_quit()
	assert_int(p_ok.release_calls).is_equal(1)
	assert_array(p_ok.quit_calls).is_equal([0])
	await _close(ok)

	# --- held(두 번째 실행 — LK-5): 저장·설정 파일 읽기·쓰기 0, FileLogSink 없음, BOOT_ERROR(already_running) → [알겠어] → 종료
	var p_held := FakePlatform.with_lock(&"held")
	p_held.lock_holder_started_unix = 1795833000
	var storage := InMemorySaveStorage.new()
	var held: ShellFixture = await _boot(p_held, "held", {"save_storage": storage})
	assert_array(storage.ops).override_failure_message(str(storage.ops)).is_empty()
	assert_bool(held.services.save.is_loaded()).is_false()
	assert_bool(held.services.settings.is_loaded()).is_false()
	assert_bool(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(ROOT + "held/logs"))).is_false()
	assert_str(String(held.app.call(&"get_boot_outcome"))).is_equal("held")
	assert_int(held.services.game.get_state()).is_equal(GameState.Flow.BOOT)
	assert_str(String(held.ui().top_screen_id())).is_equal("boot_error")
	var screen: Control = held.ui().get_top_screen()
	assert_str(String(screen.call(&"get_error_code"))).is_equal("already_running")
	var shown: Array = ShellFixture.visible_texts(screen).map(func(d: Dictionary) -> String: return String(d["shown"]))
	assert_array(shown).contains([TranslationServer.translate("core.ui.notice.already_running")])
	assert_int(held.mem_log.consume(BokoLog.Level.ERROR, &"boot", &"")).is_equal(1)   # report_boot_failure ERROR 1(의도된 경로)
	(screen.find_child("Quit", true, false) as Button).pressed.emit()
	assert_array(p_held.quit_calls).is_equal([0])
	assert_int(p_held.release_calls).is_equal(1)
	assert_array(storage.ops).is_empty()   # 종료(T16 flush)도 읽지 않은 상태라 쓰기 0(SM-10)
	await _close(held)

	# --- acquired_stale: WARN 1 + 정상
	var stale: ShellFixture = await _boot(FakePlatform.with_lock(&"acquired_stale"), "stale")
	assert_int(_warns(stale, &"lock_stale")).is_equal(1)
	assert_int(stale.services.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_bool(stale.main.call(&"is_lock_heartbeat_active")).is_true()
	await _close(stale)

	# --- unavailable: WARN 1 + 잠금 없이 진행(LK-6), 하트비트 없음
	var p_un := FakePlatform.with_lock(&"unavailable")
	var un: ShellFixture = await _boot(p_un, "unavailable")
	assert_int(_warns(un, &"lock_unavailable")).is_equal(1)
	assert_int(un.services.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_bool(un.main.call(&"is_lock_heartbeat_active")).is_false()
	var clock_un: FakeClock = un.services.clock as FakeClock
	clock_un.advance(5000)
	await un.frames(2)
	assert_int(p_un.refresh_calls).is_equal(0)
	await _close(un)

	# --- 실행 중 잠금 잃음(LK-7): WARN 1, 갱신 중지, 게임 계속
	var p_lost := FakePlatform.with_lock(&"acquired")
	var lost: ShellFixture = await _boot(p_lost, "lost")
	var clock: FakeClock = lost.services.clock as FakeClock
	clock.advance(4999)
	await lost.frames(2)
	assert_int(p_lost.refresh_calls).is_equal(0)          # 5 s 전
	clock.advance(1)
	await lost.frames(2)
	assert_int(p_lost.refresh_calls).is_equal(1)          # 5 s마다
	p_lost.fail_next_refresh()
	clock.advance(5000)
	await lost.frames(2)
	assert_int(p_lost.refresh_calls).is_equal(2)
	assert_int(_warns(lost, &"lock_lost")).is_equal(1)
	clock.advance(15000)
	await lost.frames(3)
	assert_int(p_lost.refresh_calls).is_equal(2)          # 갱신 중지
	assert_int(_warns(lost, &"lock_lost")).is_equal(1)
	assert_int(lost.services.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_bool(lost.main.call(&"is_lock_heartbeat_active")).is_false()


## D44-1: 불러오기 안내는 SaveLoadResult.notice_key로만 오고(toast 0), 메인 메뉴가 처음 열린 뒤 셸이 한 번 notice로 보여 준다.
func test_load_notice_shown_once_after_main_menu() -> void:
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, "{ broken")
	var sh := ShellFixture.new()
	_shells.append(sh)
	var toasts: Array[String] = []
	await sh.open(self, {"clock": clock, "save_storage": storage, "config": TestServices.default_config(ROOT + "notice/")}, false)
	sh.services.events.toast_requested.connect(func(k: String, _a: Dictionary) -> void: toasts.append(k))
	await sh.idle()
	# (P4-I1 — Queen D-084 묶음 A) 손상 저장만 있고 되살릴 사본이 없으면 새 저장 = 진행 없음 ∧ tutorial_done 없음 → 제품은 첫 실행 화면을
	# 메인 메뉴 위에 띄운다(OD-21·WF-01 — 셸 기본 "첫 실행을 마친 저장"이 이 시험에는 없다: 넘긴 저장소에 손상 문서가 있으니 손대지 않음).
	# 판정은 그대로 — 안내는 토스트가 아니라 notice 모달 하나로, 메인 메뉴가 처음 열린 뒤 맨 위에 한 번
	assert_array(Array(sh.ui().get_stack_ids())).is_equal(["main_menu", "first_run", "notice"])
	var notice: Control = sh.ui().get_top_screen()
	assert_str(String(notice.call(&"get_key"))).is_equal("core.ui.notice.created_after_corrupt")
	assert_array(toasts).is_empty()
	sh.input().trigger(&"ui_back")   # 닫기(Esc)
	await sh.frames(2)
	assert_array(Array(sh.ui().get_stack_ids())).is_equal(["main_menu", "first_run"])
	# 시험 씬에 갔다 와도 다시 뜨지 않는다(한 번)
	assert_bool(sh.services.game.open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await sh.idle()
	assert_bool(sh.services.game.back_to_main_menu().ok).is_true()
	await sh.idle()
	assert_array(Array(sh.ui().get_stack_ids())).is_equal(["main_menu"])
	# (B-09: 이 경로는 ERROR 0 — 예전의 consume_all_errors() 전부 소비를 지웠다. after_test가 예상 밖 ERROR를 잡는다)


## Core 카탈로그 실패(Core 버그) → BOOT_ERROR(core.ui.notice.boot_failed) — 저장은 읽지 않는다(SM-10), 모듈 발견 없음
func test_core_catalog_failure_shows_boot_error() -> void:
	var data := InMemoryCoreData.new()
	data.put_catalog("ko", "ui.json", {"core.ui.menu.quit": "끝내기"})   # en 없음 → LOC_REQUIRED_LOCALE_MISSING
	var storage := InMemorySaveStorage.new()
	var sh := ShellFixture.new()
	_shells.append(sh)
	await sh.open(self, {"core_data": data, "save_storage": storage, "config": TestServices.default_config(ROOT + "catalog/")})
	assert_str(String(sh.app.call(&"get_boot_outcome"))).is_equal("failed")
	assert_str(String(sh.ui().top_screen_id())).is_equal("boot_error")
	assert_bool(sh.services.save.is_loaded()).is_false()
	assert_int(storage.write_ops_for(&"slot_1")).is_equal(0)
	# 의도된 ERROR만 하나씩 소비(B-09 — 전부 소비하면 같은 경로의 예상 밖 ERROR를 놓친다): 카탈로그 en 없음 · 부팅 실패 보고
	assert_int(sh.mem_log.consume(BokoLog.Level.ERROR, &"i18n", &"LOC_REQUIRED_LOCALE_MISSING")).is_equal(1)
	assert_int(sh.mem_log.consume(BokoLog.Level.ERROR, &"boot", &"core_catalog_invalid")).is_equal(1)
