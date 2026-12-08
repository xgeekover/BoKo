extends GdUnitTestSuite
## 모듈 검증 CLI(MODULE_SYSTEM §9 · §12.3 M군 MT-160~162 — 요구 Phase는 P5, **P4에 앞당겨 구현**: Queen D-074 E-10) +
## C7 `check_solvability.py` 자기 시험(E-6) + `--list-codes`. 하위 프로세스(외부 시간 제한 tools/ci/to — SubprocessRunner)로 실제 CLI를 돈다.
## MT-194(모듈 폴더 복사 uid — §12.3 G′ · E-15) = 임시 프로젝트(Core·로케일·CLI·계층 검사만 복사)에서 `--import`·CLI·layer_check·
## `tools/development/strip_module_uids.py`(§10.1 1-b — P4-M, Queen CR-M4)를 하위 프로세스로.
## 견본 = P4-T 기준 `manifest_cases/sky_garden_min`(실제 파일) · 오류 사본은 user:// 임시 폴더(--source raw).
## 실물: CLI·ModuleService·ModuleValidator·Core 데이터·GodotModuleProbe·ResModuleSource.inspect_scene(uid 풀기 — P4-K).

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


const HUB_UID: String = "uid://dmt2a4hubaaa"
const PROP_UID: String = "uid://dmt2a4propaa"


## 모듈 폴더 복사(E-15 재현): 머리 uid가 있는 씬 2개(허브 + 인스턴스 소품)를 가진 모듈을 cp -R + 경로·id만 바꿔 sky_copy를 만들고 --import →
## UID duplicate 경고 · 정확히 한 모듈에만 SECURITY_SCENE_UID_MISMATCH · layer_check uid-duplicate = 겹친 파일 × 2(이 견본 = 씬 2 + 가져온 썸네일 1 →
## 6 — 정본 견본은 씬 2만이라 4) /
## strip_module_uids.py로 끊고 다시 --import → 경고 0 · 두 모듈 문제 0·loaded · 원본 uid가 원본 파일로 풀림
## @test-id MT-194
func test_copied_module_uids_are_caught_and_strip_fixes_them(timeout := 900000) -> void:
	var proj: String = SubprocessRunner.fresh_dir(TMP + "_mt194")
	for d: String in ["core", "localization", "tools/module_validator"]:
		SubprocessRunner.copy_tree(ProjectSettings.globalize_path("res://" + d), proj.path_join(d))
	DirAccess.make_dir_recursive_absolute(proj.path_join("tools/development"))
	for f: String in ["layer_check.gd", "layer_check_core.gd", "layer_rules.json", "gdscript_globals_4_7.json"]:
		DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tools/development/" + f), proj.path_join("tools/development/" + f))
	var pf := FileAccess.open(proj.path_join("project.godot"), FileAccess.WRITE)
	pf.store_string("config_version=5\n\n[application]\n\nconfig/name=\"mt194\"\n")
	pf.close()
	var orig: String = proj.path_join("modules/sky_garden_min")
	SubprocessRunner.copy_tree(ProjectSettings.globalize_path(BASE), orig)
	_write(orig.path_join("scenes/prop.tscn"), "[gd_scene format=3 uid=\"%s\"]\n\n[node name=\"Prop\" type=\"Node3D\"]\n" % PROP_UID)
	var hub_path: String = orig.path_join("scenes/hub.tscn")
	var hub: String = FileAccess.get_file_as_string(hub_path)
	hub = hub.replace("[gd_scene load_steps=3 format=3]", ("[gd_scene load_steps=4 format=3 uid=\"%s\"]\n\n[ext_resource type=\"PackedScene\" "
			+ "uid=\"%s\" path=\"res://modules/sky_garden_min/scenes/prop.tscn\" id=\"1_prop\"]") % [HUB_UID, PROP_UID])
	_write(hub_path, hub + "\n[node name=\"Prop\" parent=\".\" instance=ExtResource(\"1_prop\")]\n")
	var copy: String = proj.path_join("modules/sky_copy")
	SubprocessRunner.copy_tree(orig, copy)
	_replace_in_tree(copy, "sky_garden_min", "sky_copy")   # 경로·id만 바꾼 복사(uid= 는 그대로 — E-15)
	var imp: Dictionary = _godot(proj, PackedStringArray(["--import"]), 300)
	assert_int(String(imp["output"]).count("UID duplicate detected")).override_failure_message(String(imp["output"]).right(1500)) \
			.is_greater_equal(1)
	var rep1: Dictionary = _check_modules(proj)
	var mismatched := PackedStringArray()
	for m: Dictionary in rep1["modules"]:
		for i: Dictionary in m["issues"]:
			if String(i["code"]) == "SECURITY_SCENE_UID_MISMATCH" and not mismatched.has(String(m["module_id"])):
				mismatched.append(String(m["module_id"]))
	assert_int(mismatched.size()).override_failure_message(JSON.stringify(rep1)).is_equal(1)
	print("MT-194 uid mismatch in module %s (scan order decides which — recorded only)" % mismatched[0])
	assert_int(_uid_duplicates(proj)).is_equal(6)
	var strip: Dictionary = SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root()
			+ "/tools/development/strip_module_uids.py", copy, "--rename-from", "sky_garden_min"]), 60)
	assert_int(int(strip["exit"])).override_failure_message(String(strip["output"])).is_equal(0)
	assert_str(String(strip["output"])).contains("STRIP_MODULE_UIDS RESULT: OK dir=sky_copy")
	# 끊은 뒤 첫 --import는 이미 가져온 썸네일에 대해 편집기 파일 캐시의 옛 uid로 경고를 한 번 더 내고 다시 가져온다(실측 — 메모 N-M16) →
	# 그다음 --import가 정본의 "경고 0" 확인
	_godot(proj, PackedStringArray(["--import"]), 300)
	var imp2: Dictionary = _godot(proj, PackedStringArray(["--import"]), 300)
	assert_int(String(imp2["output"]).count("UID duplicate detected")).override_failure_message(String(imp2["output"]).right(1500)) \
			.is_equal(0)
	var rep2: Dictionary = _check_modules(proj)
	for m2: Dictionary in rep2["modules"]:
		assert_str(String(m2["status"])).override_failure_message(JSON.stringify(m2)).is_equal("loaded")
		assert_int((m2["issues"] as Array).filter(func(x: Variant) -> bool: return String((x as Dictionary)["severity"]) == "error")
				.size()).is_equal(0)
	assert_int((rep2["modules"] as Array).size()).is_equal(2)
	assert_int(_uid_duplicates(proj)).is_equal(0)
	_write(proj.path_join("uid_probe.gd"), ("extends SceneTree\nfunc _initialize() -> void:\n\tprint(\"UID_PROBE \" + "
			+ "ResourceUID.get_id_path(ResourceUID.text_to_id(\"%s\")))\n\tquit(0)\n") % HUB_UID)
	var probe: Dictionary = _godot(proj, PackedStringArray(["--script", "res://uid_probe.gd"]), 60)
	assert_str(String(probe["output"])).contains("UID_PROBE res://modules/sky_garden_min/scenes/hub.tscn")
	SubprocessRunner.remove_tree(proj)


func _godot(proj: String, args: PackedStringArray, timeout_s: int) -> Dictionary:
	var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", proj])
	argv.append_array(args)
	return SubprocessRunner.run(argv, timeout_s)


## CLI --all FULL(임시 프로젝트) → 보고서 사전
func _check_modules(proj: String) -> Dictionary:
	var out_path: String = proj.path_join("report.json")
	var r: Dictionary = _godot(proj, PackedStringArray(["--script", CLI, "--", "--all", "--trust", "builtin", "--out", out_path]), TIMEOUT_S)
	assert_array(Array(_markers(String(r["output"])))).override_failure_message(String(r["output"]).right(1500)).has_size(1)
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(out_path))
	return doc if typeof(doc) == TYPE_DICTIONARY else {"modules": []}


## 임시 프로젝트의 layer_check R-1 uid-duplicate 줄 수
func _uid_duplicates(proj: String) -> int:
	var r: Dictionary = _godot(proj, PackedStringArray(["--script", "res://tools/development/layer_check.gd", "--", "--rules",
			"res://tools/development/layer_rules.json"]), 180)
	var n: int = 0
	for l: String in SubprocessRunner.lines_with_prefix(String(r["output"]), "LAYER_VIOLATION "):
		if l.ends_with("uid-duplicate"):
			n += 1
	return n


static func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## 폴더 아래 텍스트 파일(.json·.tscn·.tres·.import)의 글자 바꾸기
static func _replace_in_tree(dir: String, find: String, repl: String) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.get_extension() in ["json", "tscn", "tres", "import"]:
			var p: String = dir.path_join(f)
			_write(p, FileAccess.get_file_as_string(p).replace(find, repl))
	for d: String in DirAccess.get_directories_at(dir):
		_replace_in_tree(dir.path_join(d), find, repl)

