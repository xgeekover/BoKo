extends GdUnitTestSuite
## 모듈 검증 CLI(MODULE_SYSTEM §9 · §12.3 M군 MT-160~162 — 요구 Phase는 P5, **P4에 앞당겨 구현**: Queen D-074 E-10) +
## C7 `check_solvability.py` 자기 시험(E-6) + `--list-codes`. 하위 프로세스(외부 시간 제한 tools/ci/to — SubprocessRunner)로 실제 CLI를 돈다.
## MT-194(모듈 폴더 복사 uid — §12.3 G′)는 `tools/development/strip_module_uids.py`(P4-D 소유, 아직 없음)와 제품 ResModuleSource.inspect_scene
## (uid 풀기 — P4-K)에 기대어 그 병합 뒤 더한다(메모 §6 CR-M4).
## 견본 = P4-T 기준 `manifest_cases/sky_garden_min`(실제 파일) · 오류 사본은 user:// 임시 폴더(--source raw).
## 실물: CLI·ModuleService·ModuleValidator·Core 데이터. FULL F1(GodotModuleProbe)·F3 별(StarRater)은 P4-K·P4-A 병합 전이라 여기서는 boot 프로필로
## PASS를 보고, FULL은 표식 줄 꼴(마지막 줄·정확히 1회)만 본다.

const Kit := preload("res://tests/module/module_test_kit.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const CLI: String = "res://tools/module_validator/validate_modules.gd"
const BASE: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const TMP: String = "test_module_cli"
const TIMEOUT_S: int = 120


func _cli(args: PackedStringArray, timeout_s: int = TIMEOUT_S) -> Dictionary:
	var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), "--script", CLI,
			"--"])
	argv.append_array(args)
	return SubprocessRunner.run(argv, timeout_s)


static func _markers(out: String) -> PackedStringArray:
	return SubprocessRunner.lines_with_prefix(out, "MODULE_VALIDATOR RESULT:")


static func _last_line(out: String) -> String:
	var lines: PackedStringArray = out.strip_edges().split("\n")
	return lines[lines.size() - 1].strip_edges() if not lines.is_empty() else ""


## 기준 견본을 user:// 임시 폴더에 복사하고 manifest를 고친다(오류 사본) → 모듈 디렉터리의 절대 경로
func _broken_copy() -> String:
	var root: String = SubprocessRunner.fresh_dir(TMP)
	var dir: String = root.path_join("sky_garden_min")
	SubprocessRunner.copy_tree(BASE, dir)
	var mp: String = dir.path_join("manifest.json")
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(mp))
	m["module_version"] = "1.0"
	m["learning_categories"] = ["sequencing", "flying"]
	var f := FileAccess.open(mp, FileAccess.WRITE)
	f.store_string(JSON.stringify(m, "  "))
	f.close()
	return dir


## 사람용 출력·표식 줄 PASS / --format json --out → boko.module_report
## @test-id MT-160
func test_cli_text_and_json_outputs() -> void:
	var text: Dictionary = _cli(PackedStringArray(["--module", BASE, "--trust", "builtin", "--profile", "boot"]))
	var out: String = text["output"]
	assert_int(int(text["exit"])).override_failure_message(out.right(2000)).is_equal(0)
	assert_str(out).contains("BoKo module validator (Core ")
	assert_str(out).contains("[sky_garden_min]")
	assert_array(Array(_markers(out))).has_size(1)
	assert_str(_last_line(out)).starts_with("MODULE_VALIDATOR RESULT: PASS modules=1 loaded=1 quarantined=0 disabled=0 errors=0")
	var report_path: String = SubprocessRunner.fresh_dir(TMP + "_json").path_join("report.json")
	var js: Dictionary = _cli(PackedStringArray(["--module", BASE, "--trust", "builtin", "--profile", "boot", "--format", "json",
			"--out", report_path]))
	assert_int(int(js["exit"])).is_equal(0)
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(report_path))
	assert_int(typeof(doc)).is_equal(TYPE_DICTIONARY)
	var d: Dictionary = doc
	assert_str(String(d.get("format", ""))).is_equal("boko.module_report")
	assert_str(String((d["validator"] as Dictionary)["name"])).is_equal("boko.module_validator")
	assert_str(String(d["mode"])).is_equal("single")
	assert_int((d["modules"] as Array).size()).is_equal(1)
	# FULL — 표식 줄 꼴만(F1·F3의 남의 미병합 구현 때문에 PASS/FAIL은 여기서 단정하지 않는다)
	var full: Dictionary = _cli(PackedStringArray(["--module", BASE, "--trust", "builtin"]))
	assert_array(Array(_markers(String(full["output"])))).has_size(1)
	assert_str(_last_line(String(full["output"]))).starts_with("MODULE_VALIDATOR RESULT: ")
	assert_str(_last_line(String(full["output"]))).contains("checks=157")
	SubprocessRunner.remove_tree(SubprocessRunner.fresh_dir(TMP + "_json"))


## 오류 모듈 → 종료 1·FAIL 표식 / 외부 시간 제한에 걸린 실행 → 종료 124·PASS 표식 없음(감싸기 판정 M1·M3 FAIL)
## @test-id MT-161
func test_cli_failure_and_timeout() -> void:
	var dir: String = _broken_copy()
	var r: Dictionary = _cli(PackedStringArray(["--module", dir, "--source", "raw", "--trust", "builtin", "--profile", "boot"]))
	var out: String = r["output"]
	assert_int(int(r["exit"])).override_failure_message(out.right(2000)).is_equal(1)
	assert_str(_last_line(out)).starts_with("MODULE_VALIDATOR RESULT: FAIL")
	assert_str(out).contains("VERSION_BAD_SEMVER")
	var slow: Dictionary = SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root() + "/tools/ci/check_modules.sh",
			"--timeout", "1", "--module", BASE, "--trust", "builtin"]), 60)
	assert_int(int(slow["exit"])).override_failure_message(String(slow["output"]).right(1000)).is_equal(124)
	assert_array(Array(SubprocessRunner.lines_with_prefix(String(slow["output"]), "MODULE_VALIDATOR RESULT: PASS"))).is_empty()
	var usage: Dictionary = _cli(PackedStringArray(["--frobnicate"]))
	assert_int(int(usage["exit"])).is_equal(2)
	assert_str(_last_line(String(usage["output"]))).is_equal("MODULE_VALIDATOR RESULT: ERROR reason=usage")
	SubprocessRunner.remove_tree(SubprocessRunner.fresh_dir(TMP))


## 같은 견본을 부팅(BOOT — ModuleService·검증기 제품 코드, 이 프로세스)과 CLI --profile boot로 → 문제 목록 동일(P-1)
## @test-id MT-162
func test_boot_and_cli_boot_profile_report_the_same_issues() -> void:
	var dir: String = _broken_copy()
	var report_path: String = dir.get_base_dir().path_join("cli_report.json")
	var r: Dictionary = _cli(PackedStringArray(["--module", dir, "--source", "raw", "--trust", "builtin", "--profile", "boot",
			"--strict-lexical", "auto", "--out", report_path]))
	assert_int(int(r["exit"])).is_equal(1)
	var cli_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(report_path))
	var src := RawDirModuleSource.new(dir.get_base_dir(), &"builtin", &"builtin")
	var opts := ModuleServiceOptions.new()
	opts.validation = Kit.opts(false)
	opts.validation.is_debug_build = true
	opts.module_filter = PackedStringArray(["sky_garden_min"])
	var sources: Array[ModuleSourcePort] = [src]
	var svc := ModuleService.new(sources, Kit.validator(null, false), WorldRegistry.new(), null, null, null, null, opts)
	var boot_doc: Dictionary = svc.discover_all().to_dict()
	var a: Array = ((cli_doc["modules"] as Array)[0] as Dictionary)["issues"]
	var b: Array = ((boot_doc["modules"] as Array)[0] as Dictionary)["issues"]
	assert_int(a.size()).is_greater(1)
	assert_str(JSON.stringify(a, "", true)).is_equal(JSON.stringify(b, "", true))
	SubprocessRunner.remove_tree(SubprocessRunner.fresh_dir(TMP))


## C7 풀이 가능성 셈(E-6)의 자기 시험 — 견본 5사례(셈·FAIL·누락·해당 없음·0) — 계획 ID 없음
func test_check_solvability_selftest() -> void:
	var r: Dictionary = SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/check_solvability.py",
			"--selftest", SubprocessRunner.repo_root() + "/tests/fixtures/modules/solvability/selftest"]), 60)
	var out: String = r["output"]
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	assert_str(out).contains("SOLVABILITY SELFTEST RESULT: PASS cases=5 failed=0")


## --list-codes: 검증 코드 157 + 런타임 5 = 162줄 + 표식 줄(MT-164는 P5 — 여기서는 ID 없이 도구 동작만)
func test_list_codes() -> void:
	var r: Dictionary = _cli(PackedStringArray(["--list-codes"]))
	var out: String = r["output"]
	assert_int(int(r["exit"])).is_equal(0)
	var n: int = 0
	for l: String in out.split("\n"):
		var t: String = l.strip_edges()
		if t.contains("\t") and (t.ends_with("\tB") or t.ends_with("\tB*") or t.ends_with("\tF") or t.ends_with("\tR")):
			n += 1
	assert_int(n).is_equal(162)
	assert_str(_last_line(out)).contains("checks=157")
