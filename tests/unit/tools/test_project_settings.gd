extends GdUnitTestSuite
## PS — 프로젝트 설정·정적 규칙 (TEST_PLAN §3.10). 설정 값은 get_setting_with_override()로 판정한다(AR3-204 — get_setting()은
## 기능 덮어쓰기 `.pc` 등을 반영하지 않는다). 덮어쓰기 키가 있는지·없는지는 project.godot 텍스트로 본다.
## 단계(Phase)에 따라 요구가 늘어나는 항목(PS-T11·T13)은 환경 변수 BOKO_CI_PHASE(run_ci.sh --phase N, 기본 0)를 따른다.

const PROJECT := "res://project.godot"
## 와일드카드를 써도 되는 단 하나의 `.txt` 포함 항목 — 모듈이 자기 서드파티 라이선스 글을 싣는 자리(PS-T07)
const MODULE_LICENSE_FILTER := "modules/*/licenses/*.txt"


func _project_text() -> String:
	return FileAccess.get_file_as_string(PROJECT)


func _ov(name: String) -> Variant:
	return ProjectSettings.get_setting_with_override(name)


func _phase() -> int:
	var v := OS.get_environment("BOKO_CI_PHASE")
	return v.to_int() if v.is_valid_int() else 0


## project.godot 텍스트에서 [section] 아래 key=value 줄들(정확 일치 확인용)
func _section_lines(section: String) -> PackedStringArray:
	var out := PackedStringArray()
	var on := false
	for raw: String in _project_text().split("\n"):
		var l := raw.strip_edges()
		if l.begins_with("["):
			on = l == "[" + section + "]"
			continue
		if on and l != "" and not l.begins_with(";"):
			out.append(l)
	return out


## @test-id PS-T01
func test_engine_version_pinned() -> void:
	var v: Dictionary = Engine.get_version_info()
	assert_int(int(v["major"])).is_equal(4)
	assert_int(int(v["minor"])).is_equal(7)
	assert_int(int(v["patch"])).is_equal(2)
	assert_str(String(v["status"])).is_equal("stable")
	assert_str(String(v["hash"])).starts_with("ed1daf0bf")


## @test-id PS-T02
func test_renderer_compatibility_everywhere() -> void:
	assert_str(String(_ov("rendering/renderer/rendering_method"))).is_equal("gl_compatibility")
	assert_str(String(_ov("rendering/renderer/rendering_method.mobile"))).is_equal("gl_compatibility")
	assert_str(String(_ov("rendering/gl_compatibility/driver.macos"))).is_equal("opengl3")   # ADR-0001 결정 4
	for l: String in _section_lines("rendering"):
		if l.begins_with("renderer/rendering_method."):
			assert_bool(l.begins_with("renderer/rendering_method.mobile=")).override_failure_message("platform override: " + l).is_true()


## @test-id PS-T03
func test_gdunit_reporting_strict() -> void:
	assert_bool(bool(_ov("gdunit4/report/godot/push_error"))).is_true()
	# TEST_PLAN은 키를 `gdunit4/test/flaky_check_enable`로 적었으나 GdUnit4 6.2.3 실제 키는 settings/ 아래(PHASE1_NOTES N-09)
	assert_bool(bool(_ov("gdunit4/settings/test/flaky_check_enable"))).is_false()
	assert_array(_section_lines("gdunit4")).contains(["report/godot/push_error=true"])


## @test-id PS-T04
func test_typed_warnings_as_errors() -> void:
	for w: String in ["untyped_declaration", "unused_variable", "unused_local_constant", "shadowed_global_identifier"]:
		assert_int(int(_ov("debug/gdscript/warnings/" + w))).override_failure_message(w).is_equal(2)
	var rules: Dictionary = _ov("debug/gdscript/warnings/directory_rules")
	assert_bool(rules.has("res://addons")).is_true()
	assert_int(int(rules["res://addons"])).is_equal(0)


## @test-id PS-T05
func test_core_version_matches_project() -> void:
	assert_str(String(_ov("application/config/version"))).is_equal(CoreInfo.CORE_VERSION)


## @test-id PS-T06
func test_only_app_autoload() -> void:
	var autoloads := PackedStringArray()
	for p: Dictionary in ProjectSettings.get_property_list():
		var n: String = p["name"]
		if n.begins_with("autoload/"):
			autoloads.append(n)
	assert_array(autoloads).contains_exactly(["autoload/App"])
	assert_str(String(_ov("autoload/App"))).is_equal("*res://presentation/app/app.gd")
	assert_array(_section_lines("autoload")).contains_exactly(["App=\"*res://presentation/app/app.gd\""])


## @test-id PS-T07
## 넓은 `.txt` 꼴 금지(TECH_SPIKE_REPORT 필터 함정 — `*.txt`가 뿌리의 로그까지 PCK에 넣음). 와일드카드가 든 `.txt` 항목은 모듈 라이선스 글
## 자리 하나(MODULE_LICENSE_FILTER — Q-I1-3)만 정확히 그 글로 허용한다. 이름을 다 적은 라이선스 글은 그대로 된다.
func test_export_filters() -> void:
	for broad: String in ["*.txt", "assets/*.txt", "modules/*/*.txt", "modules/*/licenses/**/*.txt", "*.txt*", "assets/?.TXT"]:
		assert_array(Array(_broad_txt_entries("core/data/*/*.json, %s, %s" % [MODULE_LICENSE_FILTER, broad]))).override_failure_message(
				"broad .txt filter not caught: " + broad).contains_exactly([broad])
	assert_array(Array(_broad_txt_entries("modules/*/*.json, assets/fonts/Jua-OFL.txt, " + MODULE_LICENSE_FILTER))).is_empty()
	var cfg := ConfigFile.new()
	assert_int(cfg.load("res://export_presets.cfg")).is_equal(OK)
	var names := PackedStringArray()
	var json_paths := ["modules/*/*.json", "modules/*/stages/*.json", "modules/*/locales/*.json", "localization/*/*.json", "core/data/*/*.json"]
	for section: String in cfg.get_sections():
		if section.ends_with(".options"):
			continue
		var name: String = cfg.get_value(section, "name", "")
		names.append(name)
		var inc: String = cfg.get_value(section, "include_filter", "")
		var exc: String = cfg.get_value(section, "exclude_filter", "")
		for p: String in json_paths:
			assert_str(inc).override_failure_message("%s include %s" % [name, p]).contains(p)
		var broad_txt: PackedStringArray = _broad_txt_entries(inc)
		assert_array(Array(broad_txt)).override_failure_message("%s broad .txt filter: %s" % [name, ", ".join(broad_txt)]).is_empty()
		assert_str(exc).contains("tools/*")
		assert_str(exc).contains("addons/gdUnit4/*")
		if name.begins_with("bench_"):
			assert_str(String(cfg.get_value(section, "custom_features", ""))).is_equal("bench")
			assert_str(inc).contains("tests/performance/*")
			assert_bool(exc.contains("tests/*") or exc.contains("tests/performance")).override_failure_message(name).is_false()
			assert_str(exc).contains("tests/unit/*")
		else:
			assert_str(exc).contains("tests/*")
	assert_array(names).contains_exactly_in_any_order(["windows", "linux", "macos", "bench_windows", "bench_linux", "bench_macos"])


## 포함 목록(쉼표로 나눔)에서 와일드카드가 든 `.txt` 항목들 — 허용한 하나(MODULE_LICENSE_FILTER)는 뺀다. 엔진 필터처럼 대소문자를 가리지 않는다
static func _broad_txt_entries(filters: String) -> PackedStringArray:
	var out := PackedStringArray()
	for raw: String in filters.split(","):
		var entry := raw.strip_edges()
		if entry.to_lower().contains(".txt") and (entry.contains("*") or entry.contains("?")) and entry != MODULE_LICENSE_FILTER:
			out.append(entry)
	return out


## @test-id PS-T08
## TEST_PLAN v0.7.7(Queen D-056 C-13 — Q-2): `addons/**`·`assets/**`의 모든 파일(`.import`·`.uid`·`.gitkeep`·숨김 파일 제외)이 대장
## `assets/THIRD_PARTY.md`의 **서드파티 표 행**(첫 칸 경로 — `/`로 끝나면 그 폴더 아래 전부) 또는 **"자체 제작" 목록**(첫 칸 = 경로 접두어)에 있다.
## 대장의 두 표를 머리 글로 나눠 읽는다("## 자체 제작" 앞 = 서드파티, 그 절 = 자체 제작, 다음 "## " 절(변경 이력)은 보지 않는다).
func test_third_party_ledger_complete() -> void:
	var ledger := _ledger_paths(FileAccess.get_file_as_string("res://assets/THIRD_PARTY.md"))
	var third: PackedStringArray = ledger["third_party"]
	var own: PackedStringArray = ledger["self_made"]
	assert_int(third.size()).override_failure_message("no third-party rows parsed").is_greater(0)
	assert_int(own.size()).override_failure_message("no self-made rows parsed").is_greater(0)
	var files := PackedStringArray()
	for top: String in ["addons", "assets"]:
		_ledger_files("res://" + top, top, files)
	assert_int(files.size()).override_failure_message("no files under addons/·assets/").is_greater(20)
	var missing := PackedStringArray()
	for f: String in files:
		if not _ledger_covers(f, third, own):
			missing.append(f)
	assert_array(Array(missing)).override_failure_message("not in assets/THIRD_PARTY.md (third-party row or self-made prefix):\n" +
			"\n".join(missing)).is_empty()
	# 서드파티 행은 실제 파일·폴더를 가리킨다(지운 파일의 줄이 남아 있지 않게)
	for p: String in third:
		var exists: bool = DirAccess.dir_exists_absolute("res://" + p) if p.ends_with("/") else FileAccess.file_exists("res://" + p)
		assert_bool(exists).override_failure_message("THIRD_PARTY.md row points at nothing: " + p).is_true()


## 대장 → {"third_party": 첫 칸 경로들, "self_made": 첫 칸 접두어들}. 표 줄 = "| `경로` | …".
static func _ledger_paths(text: String) -> Dictionary:
	var third := PackedStringArray()
	var own := PackedStringArray()
	var section := "third_party"
	for raw: String in text.split("\n"):
		var l := raw.strip_edges()
		if l.begins_with("## "):
			section = "self_made" if l.begins_with("## 자체 제작") else "other"
			continue
		if not l.begins_with("| `"):
			continue
		var cell := l.substr(3, l.find("`", 3) - 3)
		if section == "third_party":
			third.append(cell)
		elif section == "self_made":
			own.append(cell)
	return {"third_party": third, "self_made": own}


static func _ledger_files(dir: String, rel: String, out: PackedStringArray) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.begins_with(".") or f.ends_with(".import") or f.ends_with(".uid") or f == ".gitkeep":
			continue
		out.append(rel.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		if not d.begins_with("."):
			_ledger_files(dir.path_join(d), rel.path_join(d), out)


static func _ledger_covers(file: String, third: PackedStringArray, own: PackedStringArray) -> bool:
	for p: String in third:
		if file == p or (p.ends_with("/") and file.begins_with(p)):
			return true
	for p: String in own:
		if file.begins_with(p):
			return true
	return false


## @test-id PS-T09
func test_custom_user_dir() -> void:
	assert_bool(bool(_ov("application/config/use_custom_user_dir"))).is_true()
	assert_str(String(_ov("application/config/custom_user_dir_name"))).is_equal("BoKo")


## @test-id PS-T10
func test_import_etc2_astc_enabled() -> void:
	assert_bool(bool(_ov("rendering/textures/vram_compression/import_etc2_astc"))).is_true()


## @test-id PS-T11
func test_test_directories_exist() -> void:
	# 폴더 = 원문 §12 4종(REQ-TEST-025). suite ≥ 1은 그 폴더의 첫 Phase부터(TEST_PLAN §2.1 — unit P1, integration P1, performance P2, module P4)
	var start := {"unit": 1, "integration": 1, "performance": 2, "module": 4}
	for d: String in start.keys():
		assert_bool(DirAccess.dir_exists_absolute("res://tests/" + d)).override_failure_message("tests/" + d).is_true()
		if _phase() >= int(start[d]):
			assert_int(_count_suites("res://tests/" + d)).override_failure_message("no suite in tests/%s (phase %d)" % [d, _phase()]).is_greater(0)
	assert_int(_count_suites("res://tests/unit")).is_greater(0)


func _count_suites(dir: String) -> int:
	var n := 0
	for f: String in DirAccess.get_files_at(dir):
		if f.begins_with("test_") and f.ends_with(".gd"):
			n += 1
	for d: String in DirAccess.get_directories_at(dir):
		n += _count_suites(dir.path_join(d))
	return n


## @test-id PS-T12
func test_no_provisional_project_name() -> void:
	var script := SubprocessRunner.repo_root() + "/tools/ci/check_brand.sh"
	# 고정 견본: 위반 3줄(코드·데이터·표시 없는 문서 줄)을 찾고 허용 줄(원문·REQ-BRAND-002 표시 줄)은 넘긴다
	var fx := SubprocessRunner.run(PackedStringArray(["/bin/bash", script, "--root",
		ProjectSettings.globalize_path("res://tests/fixtures/brand_check")]), 60)
	var hits := SubprocessRunner.lines_with_prefix(String(fx["output"]), "BRAND_HIT ")
	var expected := PackedStringArray()
	for l: String in FileAccess.get_file_as_string("res://tests/fixtures/brand_check/expected_hits.txt").split("\n"):
		if l.strip_edges() != "":
			expected.append(l.strip_edges())
	assert_array(hits).contains_exactly_in_any_order(expected)
	assert_str(String(fx["output"])).contains("BRAND_CHECK RESULT: FAIL hits=3")
	# 실제 저장소 위반 0
	var real := SubprocessRunner.run(PackedStringArray(["/bin/bash", script]), 120)
	assert_int(int(real["exit"])).override_failure_message(String(real["output"])).is_equal(0)
	assert_str(String(real["output"])).contains("BRAND_CHECK RESULT: PASS hits=0")


## @test-id PS-T13
func test_product_name_and_hidpi() -> void:
	assert_str(String(_ov("application/config/name"))).is_equal("BoKo – Coding Adventure")
	assert_bool(Array(_ov("application/config/features")).has("4.7")).is_true()
	assert_bool(bool(_ov("display/window/dpi/allow_hidpi"))).is_true()
	assert_array(_section_lines("display")).contains(["window/dpi/allow_hidpi=true"])
	# 제품 이름 = Core 카탈로그 core.brand.product_name(카탈로그는 P1-C — 있으면 언제나 같아야 하고, Phase 1부터는 있어야 한다)
	var found := 0
	if DirAccess.dir_exists_absolute("res://localization"):
		for loc: String in DirAccess.get_directories_at("res://localization"):
			for f: String in DirAccess.get_files_at("res://localization/" + loc):
				if not f.ends_with(".json"):
					continue
				var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://localization/%s/%s" % [loc, f]))
				if typeof(d) == TYPE_DICTIONARY and (d as Dictionary).get("messages", {}).has("core.brand.product_name"):
					found += 1
					assert_str(String((d as Dictionary)["messages"]["core.brand.product_name"])).override_failure_message(loc + "/" + f) \
						.is_equal("BoKo – Coding Adventure")
	if _phase() >= 1:
		assert_int(found).override_failure_message("core.brand.product_name missing in Core catalogs (ko·en)").is_greater_equal(2)


## @test-id PS-T14
func test_input_map_matches_adr() -> void:
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/unit/tools/expected_input_actions.json"))
	var actual := InputMap.get_actions()
	var custom := PackedStringArray()
	for a: StringName in actual:
		var s := String(a)
		if not s.begins_with("ui_") or s == "ui_back":
			custom.append(s)
	assert_array(custom).contains_exactly_in_any_order(spec["actions"])
	for a: String in spec["required_ui_defaults"]:
		assert_bool(InputMap.has_action(a)).override_failure_message(a).is_true()
	for a: String in spec["pending_od17"]:
		assert_bool(InputMap.has_action(a)).override_failure_message(a + " assigned before OD-17").is_false()
	var joypad := 0
	for a: StringName in actual:
		var evs := InputMap.action_get_events(a)
		if not String(a).begins_with("ui_") or String(a) == "ui_back":
			assert_int(evs.size()).override_failure_message(String(a) + " has no event").is_greater(0)
		for e: InputEvent in evs:
			if e is InputEventJoypadButton or e is InputEventJoypadMotion:
				joypad += 1
	assert_int(joypad).override_failure_message("gamepad events must be 0 (ADR-0026 decision 7)").is_equal(0)


## PS-T15 판정기: project.godot 텍스트 두 줄 + 하위 프로세스 실행 뒤 격리 HOME 아래 godot.log 없음. 문제 목록(없으면 빈 배열).
func _file_logging_problems(project_text: String, run_dir: String, run_args: PackedStringArray, home: String) -> PackedStringArray:
	var problems := PackedStringArray()
	if not project_text.contains("file_logging/enable_file_logging=false"):
		problems.append("missing enable_file_logging=false")
	if not project_text.contains("file_logging/enable_file_logging.pc=false"):
		problems.append("missing enable_file_logging.pc=false (.pc override — desktop default true wins, G-16)")
	var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", run_dir])
	argv.append_array(run_args)
	var res := SubprocessRunner.run(argv, 60, {"HOME": home, "XDG_DATA_HOME": home.path_join(".local/share")})
	if int(res["exit"]) == 124:
		problems.append("subprocess timeout")
	var logs := _find_named(home, "godot.log")
	if not logs.is_empty():
		problems.append("engine wrote " + logs[0].trim_prefix(home))
	return problems


func _find_named(dir: String, name: String) -> PackedStringArray:
	var out := PackedStringArray()
	if not DirAccess.dir_exists_absolute(dir):
		return out
	for f: String in DirAccess.get_files_at(dir):
		if f == name:
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		out.append_array(_find_named(dir.path_join(d), name))
	return out


## @test-id PS-T15
func test_engine_file_logging_off() -> void:
	assert_array(_section_lines("debug")).contains(["file_logging/enable_file_logging=false", "file_logging/enable_file_logging.pc=false"])
	assert_bool(bool(_ov("debug/file_logging/enable_file_logging"))).override_failure_message("override value").is_false()
	# 실제 프로젝트를 격리 HOME 하위 프로세스로 한 번 실행 → godot.log 없음
	var home_ok := SubprocessRunner.fresh_dir("test/ps_t15/home_real")
	var ok := _file_logging_problems(_project_text(), SubprocessRunner.repo_root(), PackedStringArray(["--quit-after", "3"]), home_ok)
	assert_array(ok).override_failure_message("real project: " + str(ok)).is_empty()
	# 고장 견본(.pc 키 없음)으로 만든 임시 프로젝트 → 엔진이 godot.log를 쓰고, 이 판정기가 실패를 낸다
	var proj := SubprocessRunner.fresh_dir("test/ps_t15/broken_project")
	var broken := FileAccess.get_file_as_string("res://tests/fixtures/project_settings/file_logging_pc_missing.godot")
	var pf := FileAccess.open(proj.path_join("project.godot"), FileAccess.WRITE)
	pf.store_string(broken)
	pf.close()
	var qf := FileAccess.open(proj.path_join("quit.gd"), FileAccess.WRITE)
	qf.store_string("extends SceneTree\nfunc _init() -> void:\n\tquit(0)\n")
	qf.close()
	var home_bad := SubprocessRunner.fresh_dir("test/ps_t15/home_broken")
	var bad := _file_logging_problems(broken, proj, PackedStringArray(["--script", "res://quit.gd"]), home_bad)
	assert_bool(bad.size() >= 2).override_failure_message("broken fixture not detected: " + str(bad)).is_true()
	var joined := " | ".join(bad)
	assert_str(joined).contains(".pc override")
	assert_str(joined).contains("engine wrote")
