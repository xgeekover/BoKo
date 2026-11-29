extends GdUnitTestSuite
## IT-SL-11·12(TEST_PLAN §3.7 — R3 AR3-005, QD-13, ARCHITECTURE §5.8 LK-1~LK-7): 실제 파일·실제 프로세스 단일 인스턴스 잠금.
## **실물 전부**: 실제 게임 프로세스(바깥 하네스 tests/integration/save/instance_harness.sh — main.tscn·App.boot·CompositionRoot·
##   GodotPlatformAdapter·InstanceLock·FileSaveStorage·FileLogSink, 격리 HOME, 외부 시간 제한) / IT-SL-12 ①②④·대조는 같은 프로세스 안의
##   실제 셸(App.boot) + 실물 GodotPlatformAdapter·InstanceLock·SystemClock·FileSaveStorage(user://test/it_sl_12/). 대역은 MemoryLogSink뿐.
## macOS P1 판정 — Windows·Linux 실물 잠금(G-12)은 P8 그 OS 기기(IT-SL-11 마지막 문장).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const HARNESS: String = "tests/integration/save/instance_harness.sh"
const ROOT: String = "user://test/it_sl_12/"
const TOKEN: String = "0123456789abcdef0123456789abcdef"


func after_test() -> void:
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path("user://test/it_sl_11"))
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path("user://test/it_sl_12h"))


func _harness(mode: String, sub: String, timeout_s: int) -> Dictionary:
	var base: String = SubprocessRunner.fresh_dir("test/" + sub)
	var argv := PackedStringArray(["/bin/bash", SubprocessRunner.repo_root() + "/" + HARNESS, mode, "--home", base.path_join("home"),
			"--out", base.path_join("out")])
	var r: Dictionary = SubprocessRunner.run(argv, timeout_s)
	return r


## @test-id IT-SL-11
func test_second_instance_refused() -> void:
	var r: Dictionary = _harness("refuse", "it_sl_11", 240)
	var out: String = String(r["output"])
	var result: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "INSTANCE_HARNESS RESULT:")
	assert_int(result.size()).override_failure_message(out).is_equal(1)
	assert_str(result[0]).override_failure_message(out).starts_with("INSTANCE_HARNESS RESULT: PASS mode=refuse")
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	# 핵심 판정이 실제로 돌았는지(표식이 빠진 거짓 통과 방지)
	for name: String in ["b_boot_error", "b_wrote_nothing", "logs_unchanged", "token_kept", "a_released"]:
		assert_int(SubprocessRunner.lines_with_prefix(out, "INSTANCE_HARNESS CHECK %s PASS" % name).size()) \
				.override_failure_message(out).is_equal(1)


func _seed(sub: String, owner: Variant) -> String:
	var root: String = ROOT + sub + "/"
	var lock_dir: String = ProjectSettings.globalize_path(root + "boko.lock")
	DirAccess.make_dir_recursive_absolute(lock_dir)
	if owner != null:
		var o: Dictionary = owner
		var f := FileAccess.open(lock_dir.path_join("owner.json"), FileAccess.WRITE)
		f.store_string(InstanceLock.owner_text(TOKEN, 4242, int(o["started"]), int(o["refreshed"])))
		f.close()
	return root


## 실제 잠금으로 셸 부팅 → (기대가 acquired_stale이면) 정상 부팅·저장 확인
func _boot_case(root: String, expect: StringName) -> void:
	var sh := ShellFixture.new()
	var clock := SystemClock.new()
	var cfg: AppConfig = TestServices.default_config(root)
	await sh.open(self, {"config": cfg, "clock": clock, "platform": GodotPlatformAdapter.new(clock),
			"save_storage": FileSaveStorage.new(root, SystemClock.delay_msec)})
	assert_str(String(sh.services.instance_lock.status)).override_failure_message(root).is_equal(String(expect))
	if expect == &"acquired_stale":
		assert_int(sh.mem_log.find(BokoLog.Level.WARN, &"boot", &"lock_stale").size()).is_equal(1)
		assert_int(sh.services.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
		var token: String = InstanceLock.parse_owner(FileAccess.get_file_as_string(root + "boko.lock/owner.json")).get("token", "")
		assert_str(token).is_not_equal(TOKEN)   # 회수 — 새 주인
		assert_bool(sh.services.settings.set_value(&"audio", &"master", 0.5).ok).is_true()
		assert_bool(FileAccess.file_exists(root + "settings.json")).is_true()
		assert_int(sh.services.save.save_now(&"it_sl_12")).is_equal(OK)
		assert_bool(FileAccess.file_exists(root + "saves/slot_1.json")).is_true()
	else:
		assert_str(String(sh.ui().top_screen_id())).is_equal("boot_error")
		assert_bool(FileAccess.file_exists(root + "settings.json")).is_false()
		assert_str(String(InstanceLock.parse_owner(FileAccess.get_file_as_string(root + "boko.lock/owner.json")).get("token", ""))) \
				.is_equal(TOKEN)   # 남의 잠금은 건드리지 않는다
		sh.mem_log.consume(BokoLog.Level.ERROR, &"boot")
	sh.services.platform.release_instance_lock()
	await sh.close()
	assert_array(sh.mem_log.unconsumed_errors()).override_failure_message(str(sh.mem_log.unconsumed_errors())).is_empty()


## @test-id IT-SL-12
func test_stale_lock_reclaimed_end_to_end() -> void:
	SubprocessRunner.fresh_dir("test/it_sl_12")
	var now: int = int(Time.get_unix_time_from_system())
	# ① refreshed_unix 40 s 전
	await _boot_case(_seed("c1", {"started": now - 600, "refreshed": now - 40}), &"acquired_stale")
	# ② 디렉터리만 있고 owner.json 없음(만든 쪽이 쓰기 전에 죽음 — 100 ms 재확인 뒤 회수)
	await _boot_case(_seed("c2", null), &"acquired_stale")
	# ④ refreshed_unix가 2분 뒤(시계 되돌림 > 60 s)
	await _boot_case(_seed("c4", {"started": now - 600, "refreshed": now + 120}), &"acquired_stale")
	# 대조: 5 s 전 = 살아 있는 잠금 → held(거부). PID는 판정에 쓰지 않는다(4242는 아무 프로세스나)
	await _boot_case(_seed("c5", {"started": now - 600, "refreshed": now - 5}), &"held")
	# ③ 실제 프로세스 A를 SIGKILL → 35 s 뒤 다시 부팅(바깥 하네스)
	var r: Dictionary = _harness("kill", "it_sl_12h", 240)
	var out: String = String(r["output"])
	var result: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "INSTANCE_HARNESS RESULT:")
	assert_int(result.size()).override_failure_message(out).is_equal(1)
	assert_str(result[0]).override_failure_message(out).starts_with("INSTANCE_HARNESS RESULT: PASS mode=kill")
	for name: String in ["lock_left", "b_stale_warn", "b_main_menu", "b_released"]:
		assert_int(SubprocessRunner.lines_with_prefix(out, "INSTANCE_HARNESS CHECK %s PASS" % name).size()) \
				.override_failure_message(out).is_equal(1)
