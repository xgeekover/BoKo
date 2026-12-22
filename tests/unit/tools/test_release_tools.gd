extends GdUnitTestSuite
## 릴리스 도구 자체 시험(P8-P — TEST_PLAN 6.2절 REQ-PROC-181 ③ ⑥ ⑦ · 182 ⓐ, ADR-0027 결정 6 · 8). 계획 표 밖 회귀 시험(ID 없음).
## 몸통 = tests/fixtures/release/release_checks.py(파이썬 표준 라이브러리) — 묶음마다 멀쩡한 견본은 통과하고 **일부러 깨뜨린 견본은 떨어지는지** 본다.
## 이 suite는 묶음 이름을 나눠 부르고, 한 건도 돌지 않았거나 건너뛰었으면 실패로 본다(macOS 밖에서만 dmg 한 건 건너뜀 허용).
## **실물**: 도구 · git · hdiutil. **대역**: 작은 저장소 · 손으로 쓴 PCK · 가짜 템플릿 묶음 · 짧은 글이 든 패키지. 실제 내보내기 · 실제 앱 켜기는 여기서 하지 않는다
##   (tools/ci/package_release.sh · tools/release/smoke_release.sh — CI 밖, 기록 PHASE8_NOTES_P).

const CHECKS := "tests/fixtures/release/release_checks.py"
const ROOT_REL := "test/release_tools"
const SMOKE_PS1 := "res://tools/release/smoke_release.ps1"

var _root := ""


func before_test() -> void:
	_wipe(ProjectSettings.globalize_path("user://" + ROOT_REL))
	_root = SubprocessRunner.fresh_dir(ROOT_REL)


func after_test() -> void:
	_wipe(_root)


func _wipe(dir_path: String) -> void:   # 견본 git 저장소의 숨은 폴더까지(ROOT_REL 밑만)
	if dir_path.contains(ROOT_REL):
		OS.execute("/bin/rm", PackedStringArray(["-rf", dir_path]))


## 묶음 하나를 돌리고 끝 줄이 `PASS ran=<expected> failed=0`인지 본다
func _group(group: String, expected: int, skipped: int = 0) -> void:
	var r := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(CHECKS), _root, group]), 180)
	var out := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	assert_str(out).contains("RELEASE_CHECKS RESULT: PASS ran=%d failed=0 skipped=%d" % [expected, skipped])


func test_pck_check_catches_broken_packs() -> void:
	_group("PckCheck", 10)


func test_packager_refuses_dirty_tree_and_counts_every_error_line() -> void:
	_group("Tree", 5)


func test_packing_is_repeatable_and_compared_by_content() -> void:
	_group("Packing", 5, 0 if OS.get_name() == "macOS" else 1)


func test_release_records_are_rechecked() -> void:
	_group("Records", 4)


func test_notices_fail_on_gaps() -> void:
	_group("Notices", 2)


func test_smoke_judge_catches_broken_runs() -> void:
	_group("Smoke", 2)


func test_templates_are_verified_and_installed_only_into_given_home() -> void:
	_group("Templates", 2)


## 실제 엔진이 내놓는 고지 정보로 실제 저장소 대장의 고지 글이 빠짐없이 만들어진다(대장 · 자산이 바뀌면 여기서 먼저 드러난다)
func test_notices_from_this_engine_and_ledger() -> void:
	var info := {"format": "boko.engine_notices", "engine": Engine.get_version_info()["string"], "license_text": Engine.get_license_text(),
			"copyright_info": Engine.get_copyright_info(), "license_info": Engine.get_license_info()}
	var engine_json := _root.path_join("engine.json")
	var f := FileAccess.open(engine_json, FileAccess.WRITE)
	f.store_string(JSON.stringify(info))
	f.close()
	var out_dir := _root.path_join("notices")
	var r := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join("tools/release/make_notices.py"),
			"--src", SubprocessRunner.repo_root(), "--engine", engine_json, "--out", out_dir, "--copyright", "© 2026 BoKo. All rights reserved."]), 60)
	assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	var text := FileAccess.get_file_as_string(out_dir.path_join("THIRD_PARTY.txt"))
	for word: String in ["Godot Engine", "The FreeType Project", "Jua", "Pretendard", "Kenney Impact Sounds"]:
		assert_str(text).contains(word)
	assert_str(FileAccess.get_file_as_string(out_dir.path_join("licenses/font-Jua-OFL.txt"))) \
			.is_equal(FileAccess.get_file_as_string("res://assets/fonts/Jua-OFL.txt"))


## Windows 초안은 "돌려 보지 않음"을 스스로 밝히고(파일 머리 · 결과 줄), PowerShell 5.1이 한국어를 읽도록 BOM이 있다
func test_windows_draft_says_it_was_never_run() -> void:
	var bytes := FileAccess.get_file_as_bytes(SMOKE_PS1)
	assert_array(Array(bytes.slice(0, 3))).is_equal([0xEF, 0xBB, 0xBF])
	var text := bytes.get_string_from_utf8()
	assert_str(text).contains("한 번도 돌려 보지 않았다")
	assert_str(text).contains("draft=never_verified")
