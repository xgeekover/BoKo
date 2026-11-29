extends GdUnitTestSuite
## LG-T01(TEST_PLAN §3.10, ADR-0028 결정 5, REQ-SAFE-001·902·905): 로그·보고서에 개인정보 0. (LG-T02 = P1-C 검사기 자기 검증 — 다른 파일)
## 경로: 실제 셸(App.boot) + TestServices(닉네임 "테스트보코닉"이 든 저장, 테스트 루트 user://test/lg_t01/) + **실제 FileLogSink**
##   (AppConfig.enable_file_log — CompositionRoot가 잠금이 held가 아니면 만든다) + 실제 EngineErrorCapture(install_engine_capture) +
##   실제 FileModuleReportSink → 부팅 → 저장 → 저장 실패 주입(InMemorySaveStorage.fail_next_write) → 모듈 격리(깨진 InMemoryModuleSource 견본)
##   → boot_error 경로(Core 카탈로그 실패로 다시 부팅 — 같은 로그 폴더) 뒤, 만들어진 로그 파일·module_report.json·BokoError.to_dict()를
##   tools/development/privacy_scan.gd로 검사: ① 닉네임 0 ② OS 절대 경로 0(+ globalize_path("user://") 결과) ③ OS 사용자 이름 0.
## 대역: FakeClock·FakePlatform·InMemorySaveStorage·InMemoryModuleSource·MemoryLogSink. RunReport.to_dict()(실행 보고 — P3)·perf 표식 줄
##   (--perf-marks — P2 PerfSampler)은 아직 만들어지지 않아 검사 대상에 없다(P1 변형 아님 — 대상이 생기면 이 시험에 더한다, N-E16).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const PrivacyScan = preload("res://tools/development/privacy_scan.gd")
const ROOT: String = "user://test/lg_t01/"
const NICK: String = "테스트보코닉"

var _errors: Array[BokoError] = []


func before_test() -> void:
	SubprocessRunner.fresh_dir("test/lg_t01")


func after_test() -> void:
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))


func _config() -> AppConfig:
	var c: AppConfig = TestServices.default_config(ROOT)
	c.enable_file_log = true
	return c


func _on_save_failed(e: BokoError) -> void:
	_errors.append(e)


## @test-id LG-T01
func test_logs_and_reports_have_no_personal_data() -> void:
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	var data: SaveData = SaveData.create_default(clock.unix_now())
	data.nickname = NICK
	storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, JSON.stringify(data.to_dict(), "  "))
	var modules := InMemoryModuleSource.new(&"memory", &"builtin")
	modules.add_module("broken_isle")
	modules.put_text("broken_isle", "manifest.json", "{ \"format\": \"boko.manifest\", \"module_id\": ")   # 깨진 JSON → 격리
	var mem := MemoryLogSink.new()
	# --- 부팅(닉네임이 든 저장을 읽음) → 저장 → 저장 실패
	var sh := ShellFixture.new()
	await sh.open(self, {"clock": clock, "save_storage": storage, "module_sources": [modules], "config": _config(), "log": mem,
			"install_engine_capture": true, "report_sink": FileModuleReportSink.new(ROOT + "logs/module_report.json")})
	assert_str(sh.services.save.get_data().nickname).is_equal(NICK)
	assert_int(sh.services.modules.get_report().count_status(&"quarantined")).is_equal(1)
	sh.services.events.save_failed.connect(_on_save_failed)
	assert_int(sh.services.save.save_now(&"lg_t01")).is_equal(OK)
	storage.fail_next_write()
	assert_int(sh.services.save.save_now(&"lg_t01")).is_not_equal(OK)
	await sh.frames(2)
	assert_int(_errors.size()).is_equal(1)
	assert_int(mem.consume(BokoLog.Level.ERROR, &"save", &"save_write_failed")).is_equal(1)
	await sh.close()
	assert_array(mem.unconsumed_errors()).override_failure_message(str(mem.unconsumed_errors())).is_empty()
	# --- boot_error 경로(같은 로그 폴더로 다시 부팅 — Core 카탈로그 실패)
	var broken := InMemoryCoreData.new()
	broken.put_catalog("ko", "ui.json", {"core.ui.menu.quit": "끝내기"})
	var mem2 := MemoryLogSink.new()
	var sh2 := ShellFixture.new()
	await sh2.open(self, {"clock": clock, "save_storage": storage, "core_data": broken, "config": _config(), "log": mem2})
	assert_str(String(sh2.ui().top_screen_id())).is_equal("boot_error")
	var boot_route: Route = sh2.scenes().get_current_route()
	assert_object(boot_route).is_not_null()
	_errors.append(boot_route.error)
	await sh2.close()
	# 의도된 ERROR만 하나씩 소비(B-09): 카탈로그 en 없음 · 부팅 실패 보고 — 나머지가 있으면 실패
	assert_int(mem2.consume(BokoLog.Level.ERROR, &"i18n", &"LOC_REQUIRED_LOCALE_MISSING")).is_equal(1)
	assert_int(mem2.consume(BokoLog.Level.ERROR, &"boot", &"core_catalog_invalid")).is_equal(1)
	assert_array(mem2.unconsumed_errors()).override_failure_message(str(mem2.unconsumed_errors())).is_empty()
	# --- 검사
	var terms: Dictionary = {"nicknames": [NICK], "absolute_paths": [ProjectSettings.globalize_path("user://"),
			ProjectSettings.globalize_path("res://")], "usernames": []}
	for env_name: String in ["USER", "USERNAME", "LOGNAME"]:
		var u: String = OS.get_environment(env_name)
		if u.length() >= 3:
			(terms["usernames"] as Array).append(u)
	var scanned: Array[String] = []
	var findings: Array[Dictionary] = []
	var logs_dir: String = ProjectSettings.globalize_path(ROOT + "logs")
	for f: String in DirAccess.get_files_at(logs_dir):
		var path: String = logs_dir.path_join(f)
		scanned.append(f)
		for hit: Dictionary in PrivacyScan.scan_file(path, terms):
			hit["file"] = f
			findings.append(hit)
	assert_array(scanned).contains(["boko.log", "module_report.json"])
	var log_text: String = FileAccess.get_file_as_string(logs_dir.path_join("boko.log"))
	assert_str(log_text).contains("save_write_failed")      # 검사한 파일에 실제로 그 경로의 기록이 있다(빈 파일 통과 방지)
	assert_str(log_text).contains("boot failure")
	assert_str(FileAccess.get_file_as_string(logs_dir.path_join("module_report.json"))).contains("broken_isle")
	for e: BokoError in _errors:
		findings.append_array(PrivacyScan.scan_text(JSON.stringify(e.to_dict()), terms))
	assert_array(findings).override_failure_message(PrivacyScan.describe(findings)).is_empty()
