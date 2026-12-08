extends GdUnitTestSuite
## C0b 가져오기 전 텍스트 검사(tools/ci/pre_import_check.py — 엔진 없음, python -I) — MODULE_SYSTEM §3.6.2 ③·§9.5, AR3-010. P4-K.
## 하위 프로세스(실물): 임시 모듈 루트(user://)에 견본을 복사해 돌린다. 파이프라인이 C0b 실패에서 --import 전에 멈추는지는 SELF-14가 본다.

const TXT: String = "res://tests/fixtures/modules_text"
const SCRIPT: String = "tools/ci/pre_import_check.py"


func _run(root_abs: String) -> Dictionary:
	return SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/" + SCRIPT, "--root", root_abs]), 60)


func _copy(src_res: String, dst_abs: String) -> void:
	DirAccess.make_dir_recursive_absolute(dst_abs.get_base_dir())
	assert_int(DirAccess.copy_absolute(ProjectSettings.globalize_path(src_res), dst_abs)).is_equal(OK)


func _write(dst_abs: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(dst_abs.get_base_dir())
	var f := FileAccess.open(dst_abs, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## PRE_IMPORT_VIOLATION <path>:<line> <code> … → {path: [code…]}
func _violations(out: String) -> Dictionary:
	var by_file: Dictionary = {}
	for line: String in SubprocessRunner.lines_with_prefix(out, "PRE_IMPORT_VIOLATION "):
		var parts: PackedStringArray = line.split(" ")
		var loc: String = parts[1]
		var file: String = loc.substr(0, loc.rfind(":"))
		if not by_file.has(file):
			by_file[file] = []
		(by_file[file] as Array).append(parts[2])
	return by_file


func _rules() -> ModuleScriptRules:
	return ModuleScriptRules.from_dict(JSON.parse_string(FileAccess.get_file_as_string("res://core/data/modules/module_script_rules.json"))).value


## @test-id MT-189
func test_pre_import_check_fails_unsafe_roots_and_matches_scene_scanner() -> void:
	# ① 위험한 루트: 실행 가능한 데이터 씬(exec_*) · 가져오기 스크립트(.import) · @tool/static .gd → FAIL(종료 1 = 파이프라인이 --import 전에 멈춘다)
	var root: String = SubprocessRunner.fresh_dir("boko_k_pre_import/unsafe")
	var mod: String = root.path_join("modules/unsafe_world")
	var expect: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TXT.path_join("scenes/expect.json")))
	var expect_imp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TXT.path_join("imports/expect.json")))
	var scene_files: Array = []
	for name: String in expect.keys():
		if name.begins_with("exec_") or name.begins_with("ok_") or name.begins_with("bypass_"):
			_copy(TXT.path_join("scenes").path_join(name), mod.path_join("scenes").path_join(name))
			scene_files.append(name)
	for name2: String in expect_imp.keys():
		_copy(TXT.path_join("imports").path_join(name2), mod.path_join("assets").path_join(name2))
	_write(mod.path_join("manifest.json"), '{"scripts": [{"script_id": "a", "hook": "cutscene", "path": "scripts/tool.gd"},'
			+ ' {"script_id": "b", "hook": "cutscene", "path": "scripts/static.gd"}]}')
	_write(mod.path_join("scripts/tool.gd"), "@tool\nextends CutsceneHook\n")
	_write(mod.path_join("scripts/static.gd"), "extends CutsceneHook\nstatic var boom: int = 1\n")
	# 규칙 = 저장소의 같은 데이터 파일(부팅·FULL·C0b 공통 — MODULE_SYSTEM §3.6.2a)
	_copy("res://core/data/modules/module_script_rules.json", root.path_join("core/data/modules/module_script_rules.json"))
	var res: Dictionary = _run(root)
	var out: String = String(res["output"])
	assert_int(int(res["exit"])).override_failure_message(out).is_equal(1)
	assert_array(Array(SubprocessRunner.lines_with_prefix(out, "PRE_IMPORT_CHECK RESULT: FAIL"))).has_size(1)
	assert_str(out).contains("rules=core/data/modules/module_script_rules.json")
	var got: Dictionary = _violations(out)
	assert_array(got.get("modules/unsafe_world/scripts/tool.gd", [])).contains(["GD_TOOL"])
	assert_array(got.get("modules/unsafe_world/scripts/static.gd", [])).contains(["GD_STATIC"])
	# 코드 집합 = SceneTextScanner(같은 scene_rules 파일 — `SECURITY_` 를 뗀 이름)
	var rules := _rules()
	for name3: String in scene_files:
		var text: String = FileAccess.get_file_as_string(TXT.path_join("scenes").path_join(name3))
		var gd: Array = []
		for si: SchemaIssue in SceneTextScanner.scan("scenes/" + name3, text, rules):
			gd.append(String(si.code).trim_prefix("SECURITY_"))
		gd.sort()
		var py: Array = (got.get("modules/unsafe_world/scenes/" + name3, []) as Array).duplicate()
		py.sort()
		assert_array(py).override_failure_message("parity %s: python %s vs gdscript %s" % [name3, py, gd]).is_equal(gd)
	for name4: String in expect_imp.keys():
		var gd2: Array = []
		for si2: SchemaIssue in SceneTextScanner.scan("assets/" + name4, FileAccess.get_file_as_string(TXT.path_join("imports").path_join(name4)), rules):
			gd2.append(String(si2.code).trim_prefix("SECURITY_"))
		gd2.sort()
		var py2: Array = (got.get("modules/unsafe_world/assets/" + name4, []) as Array).duplicate()
		py2.sort()
		assert_array(py2).override_failure_message("parity %s" % name4).is_equal(gd2)
	# ② 정상 루트(훅 3종 견본 모듈 — 텍스트 씬·선언된 스크립트만) → PASS
	var ok_root: String = SubprocessRunner.fresh_dir("boko_k_pre_import/ok")
	SubprocessRunner.copy_tree(ProjectSettings.globalize_path("res://tests/fixtures/modules/valid_hooks/hook_demo"),
			ok_root.path_join("modules/hook_demo"))
	var ok_res: Dictionary = _run(ok_root)
	assert_int(int(ok_res["exit"])).override_failure_message(String(ok_res["output"])).is_equal(0)
	assert_str(String(ok_res["output"])).contains("PRE_IMPORT_CHECK RESULT: PASS violations=0")
	SubprocessRunner.remove_tree(root)
	SubprocessRunner.remove_tree(ok_root)


func test_scene_rules_data_equals_builtin_defaults() -> void:
	# D-075 N-S11: core/data/modules/module_script_rules.json `scene_rules` = pre_import_check.py 내장 기본값(같은 값)
	var res: Dictionary = SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/" + SCRIPT,
			"--print-default-rules"]), 30)
	assert_int(int(res["exit"])).is_equal(0)
	var defaults: Variant = JSON.parse_string(String(res["output"]).strip_edges())
	assert_int(typeof(defaults)).is_equal(TYPE_DICTIONARY)
	var data: Dictionary = _rules().scene_rules
	assert_array((defaults as Dictionary).keys().duplicate()).contains_exactly_in_any_order(data.keys())
	for key: Variant in data.keys():
		assert_str(JSON.stringify(data[key], "", true)).override_failure_message("scene_rules.%s differs" % key) \
				.is_equal(JSON.stringify((defaults as Dictionary)[key], "", true))
	# 세 번째 사본 — ModuleScriptRules.CANONICAL(규칙을 못 읽었을 때 스캐너가 쓰는 정본 기본값, D-082) = 데이터 파일 전체
	assert_str(JSON.stringify(ModuleScriptRules.canonical().to_dict(), "", true)) \
			.override_failure_message("ModuleScriptRules.CANONICAL must equal module_script_rules.json") \
			.is_equal(JSON.stringify(_rules().to_dict(), "", true))


func test_gd_lexing_is_fail_closed_against_hidden_static() -> void:
	# E-K2(P4-K 실측): 여러 줄 삼중 따옴표 문자열 · 문자열 안 줄 이음 뒤의 `static var` 를 엔진은 실행한다 — 줄 단위 검사기는 못 봤다
	var root: String = SubprocessRunner.fresh_dir("boko_k_pre_import/lexical")
	var mod: String = root.path_join("modules/sneaky")
	_write(mod.path_join("manifest.json"), '{"scripts": [{"script_id": "a", "hook": "cutscene", "path": "scripts/a.gd"},'
			+ ' {"script_id": "b", "hook": "cutscene", "path": "scripts/b.gd"}, {"script_id": "c", "hook": "cutscene", "path": "scripts/c.gd"}]}')
	_write(mod.path_join("scripts/a.gd"), "extends CutsceneHook\nvar s := \"\"\"abc\ndef\"\"\" + \"x\"; static var y: int = 1\n")
	_write(mod.path_join("scripts/b.gd"), "extends CutsceneHook\nconst Q := \"a\\\nb\"; static var y: int = 1\n")
	_write(mod.path_join("scripts/c.gd"), "extends CutsceneHook\n# 주석의 static 은 실행되지 않는다\nvar s: String = \"static\"\n")
	var out: String = String(_run(root)["output"])
	var got: Dictionary = _violations(out)
	assert_array(got.get("modules/sneaky/scripts/a.gd", [])).contains(["GD_LEXICAL"])
	assert_array(got.get("modules/sneaky/scripts/b.gd", [])).contains(["GD_LEXICAL"])
	assert_bool(got.has("modules/sneaky/scripts/c.gd")).override_failure_message("comment/string words are not tokens").is_false()
	SubprocessRunner.remove_tree(root)


func test_builtin_binary_is_a_warning_unless_it_carries_a_script() -> void:
	# U-MS-20: builtin 바이너리 = 경고(텍스트 검사 불가) · 스크립트 흔적이 있으면 위반
	var root: String = SubprocessRunner.fresh_dir("boko_k_pre_import/binary")
	var mod: String = root.path_join("modules/bin_world")
	_copy("res://tests/fixtures/modules/scenes_exec/binary/exec_method_track.scn", mod.path_join("scenes/plain.scn"))
	var bytes := PackedByteArray([0x52, 0x53, 0x52, 0x43])   # "RSRC"
	bytes.append_array("....GDScript....".to_ascii_buffer())
	DirAccess.make_dir_recursive_absolute(mod.path_join("scenes"))
	var f := FileAccess.open(mod.path_join("scenes/scripted.res"), FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()
	var out: String = String(_run(root)["output"])
	assert_array(Array(SubprocessRunner.lines_with_prefix(out, "PRE_IMPORT_WARNING modules/bin_world/scenes/plain.scn"))).has_size(1)
	assert_array(_violations(out).get("modules/bin_world/scenes/scripted.res", [])).is_equal(["BINARY_SCRIPT"])
	assert_bool(_violations(out).has("modules/bin_world/scenes/plain.scn")).is_false()
	SubprocessRunner.remove_tree(root)


## RA-01 · RA-09(P4-FS — Queen D-086): 이 검사가 읽은 글과 엔진이 로드하는 글이 달라지는 파일 — `*.remap`(엔진은 load(p) 때 p.remap 의 path 를
## 로드) · 숨김 이름(예전엔 조용히 건너뜀) · 심볼릭 링크(os.walk 는 링크 폴더를 따라가지 않는데 엔진·C2 는 따라간다)는 원본 트리에서 언제나 위반.
## ① R-α 재현 그대로의 통과·거부 견본 쌍(tests/fixtures/modules_text/remap_repo — remap_ok 대조 · remap_script · remap_scene)
## ② R-α가 안 해 본 변형: 대소문자 `.REMAP`(macOS 기본 파일 시스템은 대소문자 무시 — 엔진이 따른다) · 숨김 폴더 · 엔진 표지 `.gdignore` ·
##    링크 폴더(그 안 `static` 을 예전 C0b가 못 봤다 — 실측) · 링크 파일 / 모듈 밖 자리 표시 `modules/.gitkeep` 은 위반 아님
func test_remap_hidden_and_linked_files_are_rejected_before_import() -> void:
	var res: Dictionary = _run(ProjectSettings.globalize_path("res://tests/fixtures/modules_text/remap_repo"))
	var out: String = String(res["output"])
	assert_int(int(res["exit"])).override_failure_message(out).is_equal(1)
	var got: Dictionary = _violations(out)
	var want: Dictionary = {
		"modules/remap_script/scripts/intro.gd.remap": ["REMAP_FILE"],
		"modules/remap_script/scripts/.payload.gd": ["HIDDEN_FILE"],
		"modules/remap_scene/scenes/hub.tscn.remap": ["REMAP_FILE"],
		"modules/remap_scene/scenes/.evil.tscn": ["HIDDEN_FILE"],
		"modules/hidden_marker/scenes/.gdignore": ["HIDDEN_FILE"],   # RA-09 — 엔진 표지도 모듈 안에선 금지
	}
	assert_dict(got).override_failure_message(out).is_equal(want)
	# ② 변형 — 임시 루트(user://)
	var root: String = SubprocessRunner.fresh_dir("boko_fs_pre_import/variants")
	var mod: String = root.path_join("modules/var_world")
	_write(root.path_join("modules/.gitkeep"), "")
	_write(mod.path_join("manifest.json"), '{"scripts": [{"script_id": "a", "hook": "cutscene", "path": "scripts/a.gd"}]}')
	_write(mod.path_join("scripts/a.gd"), "extends CutsceneHook\n")
	_write(mod.path_join("scripts/a.gd.REMAP"), "[remap]\n\npath=\"res://elsewhere.gd\"\n")
	_write(mod.path_join("scripts/.cache/p.gd"), "extends CutsceneHook\nstatic var y: int = 1\n")
	_write(mod.path_join("scenes/.gdignore"), "")
	var outside: String = root.path_join("outside")
	_write(outside.path_join("a.gd"), "extends CutsceneHook\nstatic var y: int = 1\n")
	_write(outside.path_join("world.json"), "{}")
	var linked: String = root.path_join("modules/link_world")
	_write(linked.path_join("manifest.json"), '{"scripts": [{"script_id": "a", "hook": "cutscene", "path": "scripts/a.gd"}]}')
	var da: DirAccess = DirAccess.open(root)
	assert_int(da.create_link(outside, linked.path_join("scripts"))).is_equal(OK)
	assert_int(da.create_link(outside.path_join("world.json"), linked.path_join("world.json"))).is_equal(OK)
	var out2: String = String(_run(root)["output"])
	var got2: Dictionary = _violations(out2)
	var want2: Dictionary = {
		"modules/var_world/scripts/a.gd.REMAP": ["REMAP_FILE"],
		"modules/var_world/scripts/.cache": ["HIDDEN_FILE"],
		"modules/var_world/scenes/.gdignore": ["HIDDEN_FILE"],
		"modules/link_world/scripts": ["SYMLINK"],
		"modules/link_world/world.json": ["SYMLINK"],
	}
	assert_dict(got2).override_failure_message(out2).is_equal(want2)
	# 정리: 링크를 먼저 지운다(링크 대상 폴더를 따라 지우지 않게) — 대상이 그대로인지 확인
	assert_int(DirAccess.remove_absolute(linked.path_join("scripts"))).is_equal(OK)
	assert_int(DirAccess.remove_absolute(linked.path_join("world.json"))).is_equal(OK)
	assert_bool(FileAccess.file_exists(outside.path_join("a.gd"))).is_true()
	for hidden: String in [mod.path_join("scripts/.cache/p.gd"), mod.path_join("scenes/.gdignore"), root.path_join("modules/.gitkeep")]:
		DirAccess.remove_absolute(hidden)
	DirAccess.remove_absolute(mod.path_join("scripts/.cache"))
	SubprocessRunner.remove_tree(root)
	assert_bool(DirAccess.dir_exists_absolute(root)).override_failure_message("temp root left behind").is_false()


## Queen D-088(Q-FS1): 숨김 이름의 유일한 예외 = **정확히 `.DS_Store`인 파일**(macOS Finder 메타데이터 — 엔진에 불러올 로더가 없다) — 조용히 건너뜀
## (위반·경고 0). 대소문자 변형 `.DS_store` · AppleDouble `._hub.tscn` · 그 이름의 폴더 `.DS_Store/` 는 그대로 HIDDEN_FILE. 상수는 제품 규칙과 같다.
func test_ds_store_file_is_the_only_hidden_name_skipped() -> void:
	var src: String = FileAccess.get_file_as_string("res://" + SCRIPT)
	assert_bool(src.contains("IGNORED_OS_FILE = \"%s\"" % ModuleRemapRules.IGNORED_OS_FILE)) \
			.override_failure_message("C0b constant must equal ModuleRemapRules.IGNORED_OS_FILE").is_true()
	var gd_text: String = "extends Node\nstatic var _p: int = 1\n"   # 글 내용과 무관하게 건너뛴다(로드되지 않는 이름)
	# ① 통과 루트: 모듈 루트·하위 폴더·modules/ 루트의 .DS_Store → PASS · 위반 0 · 경고 0
	var ok_root: String = SubprocessRunner.fresh_dir("boko_fs_pre_import/ds_ok")
	var ok_mod: String = ok_root.path_join("modules/ds_world")
	_write(ok_mod.path_join("manifest.json"), "{\"scripts\": []}")
	_write(ok_mod.path_join("scenes/hub.tscn"), "[gd_scene format=3]\n\n[node name=\"Hub\" type=\"Node3D\"]\n")
	var ok_hidden: Array[String] = [ok_root.path_join("modules/.DS_Store"), ok_mod.path_join(".DS_Store"), ok_mod.path_join("scenes/.DS_Store")]
	for p: String in ok_hidden:
		_write(p, gd_text)
	var ok_res: Dictionary = _run(ok_root)
	assert_int(int(ok_res["exit"])).override_failure_message(String(ok_res["output"])).is_equal(0)
	assert_str(String(ok_res["output"])).contains("PRE_IMPORT_CHECK RESULT: PASS violations=0")
	assert_str(String(ok_res["output"])).contains("warnings=0")
	# ② 거부 루트: 대소문자 변형 · AppleDouble · 그 이름의 폴더
	var bad_root: String = SubprocessRunner.fresh_dir("boko_fs_pre_import/ds_bad")
	var bad_mod: String = bad_root.path_join("modules/apple_world")
	_write(bad_mod.path_join("manifest.json"), "{\"scripts\": []}")
	var bad_hidden: Array[String] = [bad_mod.path_join("scripts/.DS_store"), bad_mod.path_join("scenes/._hub.tscn"),
			bad_mod.path_join(".DS_Store/x.json")]
	for p2: String in bad_hidden:
		_write(p2, gd_text)
	var out: String = String(_run(bad_root)["output"])
	assert_dict(_violations(out)).override_failure_message(out).is_equal({
		"modules/apple_world/scripts/.DS_store": ["HIDDEN_FILE"],
		"modules/apple_world/scenes/._hub.tscn": ["HIDDEN_FILE"],
		"modules/apple_world/.DS_Store": ["HIDDEN_FILE"],
	})
	for p3: String in ok_hidden + bad_hidden:
		DirAccess.remove_absolute(p3)
	DirAccess.remove_absolute(bad_mod.path_join(".DS_Store"))
	SubprocessRunner.remove_tree(ok_root)
	SubprocessRunner.remove_tree(bad_root)
	assert_bool(DirAccess.dir_exists_absolute(ok_root) or DirAccess.dir_exists_absolute(bad_root)).is_false()
