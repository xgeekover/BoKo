extends GdUnitTestSuite
## (P7-O3 — BUG-0088) 모듈 최상위 허용 파일 이름(MODULE_SYSTEM §2.1 · G0 인벤토리 `ModuleValidator.TOP_FILES`)이 파일 이름 규칙
## `^[a-z0-9_][a-z0-9_.-]*$`(FILE_BAD_NAME — 오류)과 맞는지: 소문자 `readme.md` · `credits.md` · `license.txt` · `third_party.md`는 아무 문제 없이
## 불러오고, 대문자 `README.md` · `CREDITS.md` · `LICENSE.txt`는 지금처럼 이름 규칙 오류다(새 코드 없음 — M6 수 157 그대로).
## 구동 = tests/module/module_case_runner.gd(기준 manifest_cases/sky_garden_min + raw_text로 파일 하나 더함 → 제품 ModuleValidator · 실물 Core 데이터).
## Mock: InMemoryModuleSource · FakeModuleProbe. 실물: ModuleValidator G0 인벤토리 · 이름 규칙.

const Runner := preload("res://tests/module/module_case_runner.gd")
const LOWER: Array[String] = ["readme.md", "credits.md", "license.txt", "third_party.md"]
const UPPER: Array[String] = ["README.md", "CREDITS.md", "LICENSE.txt"]


func _case(files: Array[String], external: bool, profile: String) -> Dictionary:
	var patch: Array = []
	for f: String in files:
		patch.append({"op": "raw_text", "file": f, "text": "제작 메모 — 로더가 읽지 않는다\n"})
	var c: Dictionary = {"case_id": "BUG-0088", "label": ",".join(files), "options": {"solve": false, "profile": profile},
			"patch": patch, "expect": {}}
	if external:
		c["sources"] = [{"name": "user", "trust": "external"}]
	return c


static func _lines(rec: ModuleRecord) -> PackedStringArray:
	var out := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		out.append("%s %s %s" % [i.code, i.file, i.json_path])
	out.sort()
	return out


static func _about(rec: ModuleRecord, file: String) -> Array[ModuleIssue]:
	var out: Array[ModuleIssue] = []
	for i: ModuleIssue in rec.issues:
		if i.file == file:
			out.append(i)
	return out


## @test-id BUG-0088
## 문서가 허용한다던 최상위 파일을 문서 이름 그대로 두면 이름 규칙 오류로 격리되던 결함: 허용 목록을 소문자 이름으로 바꿨다.
## 소문자 허용 파일 넷 → 경고 · 오류 0(파일을 넣지 않은 기준과 문제 목록이 같다) · 로드됨 — builtin · external × FULL · BOOT.
## 대문자 `README.md` · `CREDITS.md` · `LICENSE.txt` → 그 파일에 FILE_BAD_NAME(오류) → 격리(지금처럼).
## 고치기 전 코드(허용 목록 = 대문자)면 소문자 파일마다 FILE_UNEXPECTED(경고)가 붙어 첫 묶음이 실패한다.
func test_lowercase_top_files_load_and_uppercase_names_stay_errors() -> void:
	for external: bool in [false, true]:
		for profile: String in ["full", "boot"]:
			var tag: String = "%s %s" % ["external" if external else "builtin", profile]
			var base: Dictionary = Runner.run_case(_case([], external, profile))
			assert_str(str(base["error"])).override_failure_message(tag).is_empty()
			var brec: ModuleRecord = base["record"]
			assert_bool(brec.has_errors()).override_failure_message("%s base → %s" % [tag, base["actual"]]).is_false()
			var all: Dictionary = Runner.run_case(_case(LOWER, external, profile))
			assert_str(str(all["error"])).override_failure_message(tag).is_empty()
			var rec: ModuleRecord = all["record"]
			for f: String in LOWER:
				assert_array(_about(rec, f)).override_failure_message("%s %s → %s" % [tag, f, all["actual"]]).is_empty()
			assert_array(Array(_lines(rec))).override_failure_message("%s → %s" % [tag, all["actual"]]).is_equal(Array(_lines(brec)))
			assert_bool(rec.has_errors()).override_failure_message("%s → %s" % [tag, all["actual"]]).is_false()
			assert_str(String(rec.report_status())).override_failure_message(tag).is_equal("loaded")
			for up: String in UPPER:
				var one: Array[String] = [up]
				var r: Dictionary = Runner.run_case(_case(one, external, profile))
				assert_str(str(r["error"])).override_failure_message(tag).is_empty()
				var urec: ModuleRecord = r["record"]
				var bad: Array[ModuleIssue] = []
				for i: ModuleIssue in _about(urec, up):
					if i.code == &"FILE_BAD_NAME":
						bad.append(i)
				assert_int(bad.size()).override_failure_message("%s %s → %s" % [tag, up, r["actual"]]).is_equal(1)
				if bad.size() == 1:
					assert_bool(bad[0].is_error()).is_true()
				assert_str(String(urec.report_status())).override_failure_message("%s %s → %s" % [tag, up, r["actual"]]).is_equal("quarantined")
