extends GdUnitTestSuite
## MODULE_SYSTEM §12.3 G·G′군 — 모듈 보안(D-008 ①~⑤ · D-030 · S-1~S-9). P4-K.
## 대상(제품 코드): ScriptSourceScanner · SceneTextScanner(domain, 텍스트) · ResModuleSource.inspect_scene(B·B* — 로드 없음) ·
## GodotModuleProbe(F — 로드 전 관문 + SceneState) · ModuleValidator(P1 G1~G6 — S-1·S-3·S-7·경로 탈출).
## 견본: tests/fixtures/modules_text/(.gdignore — 엔진이 못 읽는 텍스트) · tests/fixtures/modules/{hooks_bad,valid_hooks,scenes_bad,
## scenes_exec,scenes_uid,uid_victim,scenes_glb,external_root}(가져오기 — 시험은 아무것도 인스턴스하지 않는다).
## Mock: InMemoryModuleSource(MT-086·091·094 검증기 흐름). 그 밖은 실물(엔진 로드·SceneState·get_dependencies·ResourceUID).
## 단계 2 범위 밖(PHASE4_NOTES_K §"단계 3에 더할 단언"): 검증기 G0·G9·G10 연결 뒤의 `quarantined` 중계(P4-M) · 런타임
## HOOK_LOAD_FAILED(ModuleScriptLoader — P4-H) · 월드 진입 재확인 R(SceneManager — P4-G).

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const Kit := preload("res://tests/module/module_test_kit.gd")
const Runner := preload("res://tests/module/module_case_runner.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const P4Shell := preload("res://tests/support/p4_shell.gd")
## MT-180 기대 코드 집합(MODULE_SYSTEM §12.3 — R3-E1 원본)
const MT180_CODES: Array[String] = ["SECURITY_SCENE_EXPRESSION", "SECURITY_SCENE_FORBIDDEN_TYPE", "SECURITY_SCENE_METHOD_TRACK",
		"SECURITY_SCENE_PATH_ESCAPE"]
const RawDir := preload("res://tests/support/raw_dir_module_source.gd")
const FX: String = "res://tests/fixtures/modules"
const TXT: String = "res://tests/fixtures/modules_text"
const VICTIM_SCREEN: String = "res://tests/fixtures/modules/uid_victim/victim_screen.tscn"
const BOMB_MARKER: String = "user://boko_k_static_bomb.marker"
const BOMB_CONTROL_MARKER: String = "user://boko_k_static_bomb_control.marker"

var _rules: ModuleScriptRules
var _victim: Node3D


func before() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://core/data/modules/module_script_rules.json"))
	var r: Result = ModuleScriptRules.from_dict(parsed)
	assert_bool(r.ok).override_failure_message("module_script_rules.json must load").is_true()
	_rules = r.value


func before_test() -> void:
	# 공통 표지(MODULE_SYSTEM §12.3 G′ 머리): /root/BokoFixtureVictim 의 meta 가 어느 케이스에서도 생기면 실패
	_victim = Node3D.new()
	_victim.name = "BokoFixtureVictim"
	get_tree().root.add_child(_victim)


func after_test() -> void:
	for key: StringName in [&"pwned_by_method_track", &"pwned_by_expression", &"pwned_by_uid_disguise"]:
		assert_bool(_victim.has_meta(key)).override_failure_message("victim marker %s must never be set" % key).is_false()
	_victim.free()
	_remove_dsstore_files()   # D-088 시험이 단언 도중 끝나도 견본 폴더에 만든 숨김 파일을 남기지 않는다
	Support.assert_no_unexpected_errors(self)


# ------------------------------------------------------------------------------------------------
# 보조
func _text(path: String) -> String:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var has_bom: bool = bytes.size() >= 3 and bytes[0] == 0xEF and bytes[1] == 0xBB and bytes[2] == 0xBF
	return (String.chr(0xFEFF) if has_bom else "") + (bytes.slice(3) if has_bom else bytes).get_string_from_utf8()


## 견본 첫 줄 "# expect: <token> @<line>" | "# expect: ok"
func _expectation(text: String) -> Dictionary:
	var head: String = text.trim_prefix(String.chr(0xFEFF)).get_slice("\n", 0).trim_prefix("# expect: ")
	if head == "ok":
		return {"ok": true}
	return {"ok": false, "token": head.get_slice(" @", 0), "line": head.get_slice(" @", 1).to_int()}


func _assert_script_case(name: String) -> void:
	var text: String = _text(TXT.path_join("scripts").path_join(name))
	var want: Dictionary = _expectation(text)
	var issues: Array[SchemaIssue] = ScriptSourceScanner.scan(text, _rules)
	var listing := PackedStringArray()
	for i: SchemaIssue in issues:
		listing.append("L%d %s %s" % [i.line, i.details.get("token", ""), i.details.get("rule", "")])
	if bool(want["ok"]):
		assert_array(issues).override_failure_message("%s must pass, got %s" % [name, listing]).is_empty()
		return
	assert_int(issues.size()).override_failure_message("%s: exactly one issue, got %s" % [name, listing]).is_equal(1)
	if issues.size() != 1:
		return
	assert_str(String(issues[0].code)).is_equal("SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER")
	assert_str(String(issues[0].details.get("token", ""))).override_failure_message("%s token %s" % [name, listing]) \
			.is_equal(String(want["token"]))
	assert_int(issues[0].line).override_failure_message("%s line %s" % [name, listing]).is_equal(int(want["line"]))


func _script_files(prefix: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f: String in DirAccess.get_files_at(TXT.path_join("scripts")):
		if f.begins_with(prefix) and f.ends_with(".gd"):
			out.append(f)
	out.sort()
	return out


func _codes_of(issues: Array) -> Array:
	var out: Array = []
	for i: Variant in issues:
		out.append(String((i as SchemaIssue).code) if i is SchemaIssue else String((i as ModuleIssue).code))
	out.sort()
	return out


func _scene_expect(sub: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(TXT.path_join(sub).path_join("expect.json")))


func _assert_scene_case(name: String) -> void:
	var want: Array = (_scene_expect("scenes")[name] as Array).duplicate()
	want.sort()
	var got: Array = _codes_of(SceneTextScanner.scan("scenes/" + name, _text(TXT.path_join("scenes").path_join(name)), _rules))
	assert_array(got).override_failure_message("%s codes %s != %s" % [name, got, want]).is_equal(want)


func _source(sub: String, trust: StringName = &"builtin") -> ResModuleSource:
	var s := ResModuleSource.new(FX.path_join(sub), &"builtin" if trust == &"builtin" else &"user", trust)
	s.set_script_rules(_rules)
	return s


func _issue_codes(s: SceneInspection, stage: String = "") -> Array:
	var out: Array = []
	for i: ModuleIssue in s.rule_issues:
		if stage.is_empty() or String(i.details.get("stage", "")) == stage:
			out.append(String(i.code))
	out.sort()
	return out


func _find(issues: Array[ModuleIssue], code: String) -> ModuleIssue:
	for i: ModuleIssue in issues:
		if String(i.code) == code:
			return i
	return null


# ================================================================================================

# ---- 검증기 중계(P4-M G10 — Queen 결정 라운드 뒤) · 런타임 로더(P4-H) · 월드 진입 재확인(P4-G) 보조
## 제품 검증기(실물 Core 데이터 — module_test_kit)로 견본 모듈 하나. profile = "release"·"debug"(BOOT) · "full"
func _validate(sub: String, mid: String, trust: StringName, profile: String) -> ModuleRecord:
	var src := ResModuleSource.new(FX.path_join(sub), &"builtin" if trust == &"builtin" else &"user", trust)
	var o := ValidationOptions.new()
	o.profile = ValidationOptions.Profile.FULL if profile == "full" else ValidationOptions.Profile.BOOT
	o.is_debug_build = profile != "release"
	o.solve = false
	return Kit.validator(null, false).validate_module(FX.path_join(sub).path_join(mid), src, o)


func _record_codes(rec: ModuleRecord) -> Array:
	var out: Array = []
	for i: ModuleIssue in rec.issues:
		if i.is_error() and not out.has(String(i.code)):
			out.append(String(i.code))
	out.sort()
	return out


func _assert_quarantined_with(rec: ModuleRecord, codes: Array) -> void:
	assert_int(rec.state).override_failure_message("%s %s" % [rec.module_id, _record_codes(rec)]).is_equal(ModuleRecord.State.QUARANTINED)
	for c: Variant in codes:
		assert_bool(_record_codes(rec).has(String(c))).override_failure_message("%s needs %s in %s" % [rec.module_id, c,
				_record_codes(rec)]).is_true()


## 릴리스 부팅 + 제품 GodotModuleProbe 로 앱 셸 → 월드 진입 시도 → REF_ENTRY_SCENE_FAILED details(없으면 {}) · 흐름 · 허브 수
func _release_entry(root: String, world_id: StringName) -> Dictionary:
	var plat := FakePlatform.new()
	plat.debug_build = false
	var probe := GodotModuleProbe.new()
	var p := P4Shell.new()
	await p.open(self, {"platform": plat, "module_probe": probe}, [root])
	var s: AppServices = p.services()
	var out: Dictionary = {"boot_status": String(s.modules.get_record(world_id).report_status()), "details": {}}
	var hubs_before: int = p.sh.content_root().find_children("*", "WorldHubController", true, false).size()
	await p.to_world_map()
	s.game.enter_world(world_id)
	await p.idle()
	await p.sh.frames(3)
	out["flow"] = p.flow()
	out["hubs_added"] = p.sh.content_root().find_children("*", "WorldHubController", true, false).size() - hubs_before
	for i: ModuleIssue in s.modules.get_record(world_id).issues:
		if String(i.code) == "REF_ENTRY_SCENE_FAILED":
			out["details"] = i.details.duplicate(true)
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")
	p.sh.mem_log.consume(BokoLog.Level.ERROR, &"module")
	out["unconsumed"] = p.sh.mem_log.unconsumed_errors()
	await p.close()
	probe.dispose()
	return out


## 런타임 훅 생성(제품 HookHost + ModuleScriptLoader — P4-H): hook_demo 를 등록한 서비스
func _hook_services(clock: FakeClock, sink: MemoryLogSink) -> AppServices:
	var services: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true, "clock": clock, "log": sink,
			"config": TestServices.default_config("user://test/k_hooks/"),
			"module_sources": [ResModuleSource.new(FX + "/valid_hooks")]})
	services.localization.load_core_catalogs()
	services.settings.load_or_default()
	services.modules.discover_all()
	services.save.load_or_create()
	return services


func _loader_try(sub: String, hook: StringName) -> Dictionary:
	var loader := ModuleScriptLoader.new(_rules)
	var decl: ModuleScriptDecl = ModuleScriptDecl.from_dict({"script_id": "probe", "hook": String(hook), "path": "scripts/hook.gd"}).value
	var made: ModuleScriptHook = loader.instantiate(FX + "/hooks_bad/" + sub, &"builtin", decl, hook)
	return {"made": made != null, "failure": loader.last_failure(), "loaded": Array(loader.get_loaded_paths())}

## 제품 검증기(G0·G9 — P4-M) + 기준 견본 manifest_cases/sky_garden_min 메모리 사본(P4-T 표 꼴, Mock = InMemoryModuleSource)
func _run_case(case_id: String, patch: Array, issues: Array) -> Dictionary:
	var res: Dictionary = Runner.run_case({"case_id": case_id, "patch": patch, "options": {"solve": false},
			"expect": {"status": "quarantined", "issues": issues}})
	assert_str(str(res["error"])).is_empty()
	assert_array(Array(res["problems"])).override_failure_message("%s %s" % [case_id, res["actual"]]).is_empty()
	return res


## @test-id MT-081
func test_undeclared_script_in_scripts_dir_is_rejected() -> void:
	_run_case("MT-081", [{"op": "raw_text", "file": "scripts/extra.gd", "text": "extends RefCounted\n"}],
			[{"code": "SECURITY_UNDECLARED_SCRIPT", "file": "scripts/extra.gd"}])


## @test-id MT-082
func test_script_outside_scripts_dir_is_rejected() -> void:
	_run_case("MT-082", [{"op": "raw_text", "file": "assets/helper.gd", "text": "extends RefCounted\n"}],
			[{"code": "SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR", "file": "assets/helper.gd"}])


## @test-id MT-092
func test_forbidden_file_types_are_rejected() -> void:
	var patch: Array = []
	var issues: Array = []
	for rel: String in ["assets/native.gdextension", "assets/native.dll", "scripts/Logic.cs", "assets/glow.gdshader", "assets/pack.zip"]:
		patch.append({"op": "raw_text", "file": rel, "text": "x"})
		issues.append({"code": "SECURITY_FORBIDDEN_FILE_TYPE", "file": rel})
	var res: Dictionary = _run_case("MT-092", patch, issues)
	var n: int = 0
	for i: ModuleIssue in (res["record"] as ModuleRecord).issues:
		if String(i.code) == "SECURITY_FORBIDDEN_FILE_TYPE":
			n += 1
	assert_int(n).is_equal(5)


## @test-id MT-093
func test_module_locale_cannot_claim_core_keys() -> void:
	var patch: Array = [
		{"op": "add", "file": "locales/ko.json", "path": "/messages/core.ui.run", "value": "모듈이 바꾼 실행"},
		{"op": "add", "file": "locales/en.json", "path": "/messages/core.ui.run", "value": "Module Run"}]
	_run_case("MT-093", patch, [{"code": "LOC_FOREIGN_KEY", "file": "locales/ko.json"}, {"code": "LOC_FOREIGN_KEY", "file": "locales/en.json"}])
	# 등록 경로: 격리된 모듈은 번역을 등록하지 않는다 — core.ui.run 은 그대로(Core 문장 · 여기서는 Core 카탈로그 없이 조립 = 키 그대로)
	var built: Dictionary = Table.build_sources({"case_id": "MT-093", "patch": patch})
	var src: InMemoryModuleSource = ((built["modules"] as Array)[0] as Dictionary)["source"]
	var tr := GodotTranslationAdapter.new(false)
	var loc := LocalizationManager.new(tr, null, null, null, null)
	tr.set_locale("ko")
	var before: String = loc.translate("core.ui.run")
	var sources: Array[ModuleSourcePort] = [src]
	var svc := ModuleService.new(sources, Kit.validator(null, false), WorldRegistry.new(), loc, null, null, null, ModuleServiceOptions.new())
	svc.discover_all()
	assert_str(String(svc.get_record(&"sky_garden_min").report_status())).is_equal("quarantined")
	assert_str(loc.translate("core.ui.run")).is_equal(before)
	assert_str(loc.translate("core.ui.run")).is_not_equal("모듈이 바꾼 실행")
	loc.unregister_source(&"sky_garden_min")


## @test-id MT-083
func test_s4_forbidden_identifiers_each_reported_once() -> void:
	# ARCHITECTURE §5.12.3 표 · MODULE_SYSTEM §6.4 H-3 한 행당 견본 하나(s4_*) — 문제 정확히 1개(코드·토큰·줄)
	var files: PackedStringArray = _script_files("s4_")
	assert_int(files.size()).override_failure_message("S-4 table samples").is_greater_equal(45)
	for f: String in files:
		_assert_script_case(f)
	# 허용 목록만 쓴 파일 = 0(주석·문자열 안 금지 단어 포함)
	for f2: String in _script_files("grammar_ok_") + _script_files("ok_"):
		_assert_script_case(f2)


func test_rejected_script_is_never_loaded_text_check_comes_first() -> void:
	# MT-083 보조 — "텍스트 검사가 로드보다 먼저"(BRIEF §8 B2): hooks_bad/static_bomb/bomb.gd는 로드만 해도 _static_init이 표지 파일을 쓴다.
	# C2(check_scripts)가 다른 프로세스에서 이미 로드했을 수 있으므로 표지를 먼저 지운다.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(BOMB_MARKER))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(BOMB_CONTROL_MARKER))
	var bomb: String = FX + "/hooks_bad/static_bomb/scripts/bomb.gd"
	var issues: Array[SchemaIssue] = ScriptSourceScanner.scan(_text(bomb), _rules)
	var tokens: Array = issues.map(func(i: SchemaIssue) -> String: return String(i.details.get("token", "")))
	assert_bool(tokens.has("static")).override_failure_message("S-4 must reject the static initializer: %s" % [tokens]).is_true()
	# 로드하는 유일한 제품 경로(GodotModuleProbe)도 텍스트 관문에서 멈춘다 — load() 0회
	var probe := GodotModuleProbe.new(_rules)
	var r: HookScriptProbe = probe.probe_hook_script(bomb, _rules.hook_base_path(&"hub_presentation"))
	probe.dispose()
	assert_bool(r.loaded).is_false()
	assert_str(String(r.error.code)).is_equal("SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER")
	assert_array(Array(probe.loaded_paths)).is_empty()
	assert_bool(ResourceLoader.has_cached(bomb)).override_failure_message("rejected script must not be in the resource cache").is_false()
	assert_bool(FileAccess.file_exists(BOMB_MARKER)).override_failure_message("static initializer must not have run").is_false()
	# 대조(표지 장치가 작동함): 같은 내용을 표지 경로만 바꿔 user:// 에 두고 직접 load() → 정적 초기화가 표지를 쓴다
	var copy_path: String = "user://boko_k_static_bomb_copy.gd"
	var f := FileAccess.open(copy_path, FileAccess.WRITE)
	f.store_string(_text(bomb).replace(BOMB_MARKER, BOMB_CONTROL_MARKER))
	f.close()
	var loaded: Resource = ResourceLoader.load(copy_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	assert_object(loaded).is_not_null()
	assert_bool(FileAccess.file_exists(BOMB_CONTROL_MARKER)).override_failure_message("control: load() runs _static_init").is_true()
	assert_bool(FileAccess.file_exists(BOMB_MARKER)).is_false()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(BOMB_CONTROL_MARKER))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(copy_path))


func test_bypass_attempt_scripts_are_each_rejected() -> void:
	# P4-K 우회 시도(문자열 조립 호출 · call/callv/Callable · preload · get_node · OS/FileAccess/ClassDB · 정적 변수 · 내부 클래스 ·
	# 어휘 숨김 · 스코프·첨자 리플렉션 …) — PHASE4_NOTES_K "막은 우회" 표와 같은 파일 이름
	var files: PackedStringArray = _script_files("bypass_")
	assert_int(files.size()).is_greater_equal(70)
	for f: String in files:
		_assert_script_case(f)


func test_grammar_tables_match_core_hook_classes() -> void:
	# 스캐너의 문법 표(파사드 메서드 · 뷰 필드 · 훅 메서드)가 정본 클래스(presentation/module_hooks)와 같은가 — 표가 낡으면 오탐·누락
	var facade_paths: Dictionary = {
		"HubFacade": "res://presentation/module_hooks/facades/hub_facade.gd",
		"CutsceneFacade": "res://presentation/module_hooks/facades/cutscene_facade.gd",
		"DialogueFacade": "res://presentation/module_hooks/facades/dialogue_facade.gd",
	}
	for fname: String in facade_paths.keys():
		var declared: Array = []
		for m: Dictionary in (load(facade_paths[fname]) as Script).get_script_method_list():
			declared.append(String(m["name"]))
		declared.sort()
		var table: Array = (ScriptSourceScanner.FACADE_METHODS[fname] as Dictionary).keys()
		table.sort()
		assert_array(table).override_failure_message("%s methods" % fname).is_equal(declared)
	var view_paths: Dictionary = {
		"HubProgressView": "res://presentation/module_hooks/views/hub_progress_view.gd",
		"CutsceneContext": "res://presentation/module_hooks/views/cutscene_context.gd",
	}
	for vname: String in view_paths.keys():
		var props: Array = []
		for p: Dictionary in (load(view_paths[vname]) as Script).get_script_property_list():
			if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE != 0:
				props.append(String(p["name"]))
		props.sort()
		var fields: Array = (ScriptSourceScanner.VIEW_FIELDS[vname] as Dictionary).keys()
		fields.sort()
		assert_array(fields).override_failure_message("%s fields" % vname).is_equal(props)
	for base: String in ScriptSourceScanner.HOOK_METHODS.keys():
		var path: String = _rules.hook_base_path(StringName({"HubPresentationHook": "hub_presentation", "CutsceneHook": "cutscene",
				"NpcDialogueHook": "npc_dialogue"}[base]))
		var names: Array = []
		for m2: Dictionary in (load(path) as Script).get_script_method_list():
			names.append(String(m2["name"]))
		for hm: String in ScriptSourceScanner.HOOK_METHODS[base]:
			assert_bool(names.has(hm)).override_failure_message("%s.%s" % [base, hm]).is_true()


func test_unloaded_rules_fall_back_to_canonical_not_deny_all() -> void:
	# D-082: 규칙 없이 만든 검증기(빈 값 객체)·규칙 파일을 못 읽은 조립 — 스캐너는 정본 허용 목록으로 검사한다(평범한 씬·정상 훅 = 문제 0)
	var empty := ModuleScriptRules.new()
	assert_bool(empty.is_loaded()).is_false()
	var hub: String = FileAccess.get_file_as_string("res://tests/fixtures/modules/valid/alpha_world/scenes/hub.tscn")
	assert_array(SceneTextScanner.scan("scenes/hub.tscn", hub, empty)).is_empty()
	assert_array(SceneTextScanner.scan("scenes/hub.tscn", hub, null)).is_empty()
	var mat: String = FileAccess.get_file_as_string("res://tests/fixtures/modules/valid/alpha_world/assets/materials/ground.tres")
	assert_array(SceneTextScanner.scan("assets/materials/ground.tres", mat, empty)).is_empty()
	var ok_hook: String = _text(FX + "/valid_hooks/hook_demo/scripts/hub_fx.gd")
	assert_array(ScriptSourceScanner.scan(ok_hook, empty)).is_empty()
	# 거부는 그대로(정본 규칙)
	assert_array(ScriptSourceScanner.scan(_text(FX + "/hooks_bad/not_a_hook/scripts/hook.gd"), empty)).has_size(1)
	assert_array(_codes_of(SceneTextScanner.scan("scenes/x.tscn", _text(TXT.path_join("scenes/exec_connection.tscn")), null))) \
			.is_equal(["SECURITY_SCENE_CONNECTION"])
	# 읽힌 규칙에 scene_rules 가 없으면 정본 scene_rules 를 더한다(옛 데이터 파일)
	var d: Dictionary = _rules.to_dict()
	d.erase("scene_rules")
	var no_scene: ModuleScriptRules = ModuleScriptRules.from_dict(d).value
	assert_dict(ModuleScriptRules.effective(no_scene).scene_rules).is_equal(_rules.scene_rules)


func test_scene_rules_shape_is_checked_when_present() -> void:
	# CR-K5: scene_rules 가 있으면 키 9개 꼴 — 틀리면 부팅 오류(script_rules_bad_value · field scene_rules)
	var base: Dictionary = _rules.to_dict()
	var cases: Array = [
		func(sr: Dictionary) -> void: sr.erase("allowed_node_types"),
		func(sr: Dictionary) -> void: sr["allowed_node_types"] = "Node3D",
		func(sr: Dictionary) -> void: sr["allowed_track_types"] = ["value", "value"],
		func(sr: Dictionary) -> void: sr["extra_key"] = [],
		func(sr: Dictionary) -> void: (sr["animation_player"] as Dictionary)["allow_as_scene_root"] = "no",
	]
	for mutate: Callable in cases:
		var d: Dictionary = base.duplicate(true)
		mutate.call(d["scene_rules"])
		var r: Result = ModuleScriptRules.from_dict(d)
		assert_bool(r.has_error_code(&"script_rules_bad_value")).override_failure_message(str(d["scene_rules"]).substr(0, 200)).is_true()
	assert_bool(ModuleScriptRules.from_dict(base).ok).is_true()


## @test-id MT-084
func test_hook_must_extend_the_declared_core_base() -> void:
	var hub_base: String = _rules.hook_base_path(&"hub_presentation")
	# ① `extends RefCounted` 훅 — S-4가 먼저 거부(extends 규칙), 제품 프로브는 로드하지 않는다
	var not_hook: String = FX + "/hooks_bad/not_a_hook/scripts/hook.gd"
	var s4: Array[SchemaIssue] = ScriptSourceScanner.scan(_text(not_hook), _rules)
	assert_int(s4.size()).is_equal(1)
	assert_str(String(s4[0].details.get("rule", ""))).is_equal("extends")
	var gated := GodotModuleProbe.new(_rules)
	var g: HookScriptProbe = gated.probe_hook_script(not_hook, hub_base)
	assert_bool(g.loaded).is_false()
	assert_array(Array(gated.loaded_paths)).is_empty()
	gated.dispose()
	# ② S-5 판정 자체(get_base_script() 사슬 — 경로 비교): 관문을 끈 시험 프로브로 같은 견본 → extends_base = false(→ SECURITY_SCRIPT_BAD_BASE)
	var raw := GodotModuleProbe.without_text_gate(_rules)
	var r1: HookScriptProbe = raw.probe_hook_script(not_hook, hub_base)
	assert_bool(r1.loaded).is_true()
	assert_bool(r1.extends_base).is_false()
	raw.dispose()
	# ③ S-4는 통과하지만 선언 종류와 기반이 다름(참조 불일치) — 제품 프로브(관문 켬)로 S-5 실패
	var mismatch: String = FX + "/hooks_bad/mismatch/scripts/hook.gd"
	assert_array(ScriptSourceScanner.scan(_text(mismatch), _rules)).is_empty()
	var probe := GodotModuleProbe.new(_rules)
	var r2: HookScriptProbe = probe.probe_hook_script(mismatch, hub_base)
	assert_bool(r2.loaded).is_true()
	assert_bool(r2.extends_base).override_failure_message("CutsceneHook script declared as hub_presentation").is_false()
	var r3: HookScriptProbe = probe.probe_hook_script(mismatch, _rules.hook_base_path(&"cutscene"))
	assert_bool(r3.extends_base).is_true()
	probe.dispose()
	# 런타임(ModuleScriptLoader — P4-H): ① 은 텍스트 검사에서 멈춤(load 0) ② 는 로드 뒤 기반 사슬 불일치 — 둘 다 훅 없음
	var rt1: Dictionary = _loader_try("not_a_hook", &"hub_presentation")
	assert_bool(rt1["made"]).is_false()
	assert_str(String((rt1["failure"] as Dictionary).get("code", ""))).is_equal("scan_rejected")
	assert_array(rt1["loaded"] as Array).is_empty()
	var rt2: Dictionary = _loader_try("mismatch", &"hub_presentation")
	assert_bool(rt2["made"]).is_false()
	assert_str(String((rt2["failure"] as Dictionary).get("code", ""))).is_equal("bad_base")
	# HookHost: 허브 자리에 컷신 훅을 참조(종류 불일치) → HOOK_LOAD_FAILED · 로드 0 · 그 훅만 꺼짐 · 허브 기본 연출(예외 없이 진행)
	var clock := FakeClock.new()
	var sink := MemoryLogSink.new()
	var services: AppServices = _hook_services(clock, sink)
	var world: WorldDefinition = services.worlds.get_world(&"hook_demo").world
	world.hub_presentation_hook = &"intro"
	var root := Node3D.new()
	add_child(root)
	var host := HookHost.new()
	host.setup(services, null)
	add_child(host)
	host.run_hub_entered(world, root)
	assert_array(Array(host.get_loader().get_loaded_paths())).is_empty()
	assert_bool(host.is_script_disabled(&"hook_demo", &"intro")).is_true()
	assert_array(host.get_call_log()).is_empty()
	assert_int(sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_LOAD_FAILED")).is_equal(1)
	assert_bool(services.modules.get_record(&"hook_demo").issues.any(func(i: ModuleIssue) -> bool:
			return String(i.code) == "HOOK_LOAD_FAILED" and i.phase == &"runtime")).is_true()
	assert_bool(services.modules.is_available(&"hook_demo")).override_failure_message("runtime failure turns off the hook only").is_true()
	sink.consume(BokoLog.Level.WARN, &"module")
	assert_array(sink.unconsumed_errors()).is_empty()
	host.free()
	root.free()
	(services.translation as GodotTranslationAdapter).clear()
	services.dispose()


## @test-id MT-085
func test_abstract_hook_is_rejected() -> void:
	var path: String = FX + "/hooks_bad/abstract_hook/scripts/hook.gd"
	var s4: Array[SchemaIssue] = ScriptSourceScanner.scan(_text(path), _rules)
	assert_int(s4.size()).is_equal(1)
	assert_str(String(s4[0].details.get("token", ""))).is_equal("@abstract")
	var gated := GodotModuleProbe.new(_rules)
	assert_bool(gated.probe_hook_script(path, _rules.hook_base_path(&"hub_presentation")).loaded).is_false()
	gated.dispose()
	# S-6 판정 자체: is_abstract() == true(→ SECURITY_SCRIPT_ABSTRACT)
	var raw := GodotModuleProbe.without_text_gate(_rules)
	var r: HookScriptProbe = raw.probe_hook_script(path, _rules.hook_base_path(&"hub_presentation"))
	raw.dispose()
	assert_bool(r.is_abstract).is_true()
	assert_bool(r.extends_base).is_true()
	# 대조: 정상 훅 3종은 S-4·S-5·S-6 모두 통과(valid_hooks/hook_demo)
	var probe := GodotModuleProbe.new(_rules)
	for pair: Array in [["hub_fx.gd", &"hub_presentation"], ["intro.gd", &"cutscene"], ["lumi_talk.gd", &"npc_dialogue"]]:
		var p2: String = FX + "/valid_hooks/hook_demo/scripts/" + String(pair[0])
		assert_array(ScriptSourceScanner.scan(_text(p2), _rules)).is_empty()
		var ok: HookScriptProbe = probe.probe_hook_script(p2, _rules.hook_base_path(pair[1]))
		assert_bool(ok.loaded and ok.extends_base and ok.can_instantiate and not ok.is_abstract) \
				.override_failure_message("%s must pass S-5/S-6" % pair[0]).is_true()
	probe.dispose()
	# 런타임(ModuleScriptLoader): @abstract 는 텍스트 검사에서 멈춤(load 0 — 로드 뒤 is_abstract 판정까지 가지 않는다)
	var rt: Dictionary = _loader_try("abstract_hook", &"hub_presentation")
	assert_bool(rt["made"]).is_false()
	assert_str(String((rt["failure"] as Dictionary).get("code", ""))).is_equal("scan_rejected")
	assert_array(rt["loaded"] as Array).is_empty()


## @test-id MT-086
func test_world_script_references_must_match_declarations() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("hooked", {"stages": 1})
	var m: Dictionary = src.get_json("hooked", "manifest.json")
	m["scripts"] = [{"script_id": "hub_fx", "hook": "hub_presentation", "path": "scripts/hub_fx.gd"}]
	src.put_json("hooked", "manifest.json", m)
	var validator := ModuleValidator.new(null, null, null, null, _rules, null, null, Support.tracked_logger())
	var opts := ValidationOptions.new()
	opts.profile = ValidationOptions.Profile.FULL
	# hub.intro_cutscene: "nope" → REF_UNKNOWN_SCRIPT_ID
	var w: Dictionary = src.get_json("hooked", "world.json")
	(w["hub"] as Dictionary)["intro_cutscene"] = "nope"
	src.put_json("hooked", "world.json", w)
	var rec := validator.validate_module(src.root.path_join("hooked"), src, opts)
	var unknown: ModuleIssue = _find(rec.issues, "REF_UNKNOWN_SCRIPT_ID")
	assert_object(unknown).is_not_null()
	assert_str(unknown.json_path).is_equal("$.hub.intro_cutscene")
	# hub_presentation 스크립트를 컷신 자리에 → REF_SCRIPT_HOOK_MISMATCH
	(w["hub"] as Dictionary)["intro_cutscene"] = "hub_fx"
	src.put_json("hooked", "world.json", w)
	var rec2 := validator.validate_module(src.root.path_join("hooked"), src, opts)
	assert_object(_find(rec2.issues, "REF_SCRIPT_HOOK_MISMATCH")).is_not_null()
	assert_int(rec2.state).is_equal(ModuleRecord.State.QUARANTINED)
	# 대조: 실제 견본 모듈 hook_demo(훅 3종 선언·참조 일치)는 G1~G6 문제 0
	var res := ResModuleSource.new(FX + "/valid_hooks")
	var ok := validator.validate_module(FX + "/valid_hooks/hook_demo", res, opts)
	assert_array(ok.issues).override_failure_message("hook_demo issues: %s" % str(ok.issues.map(
			func(i: ModuleIssue) -> String: return "%s %s" % [i.code, i.json_path]))).is_empty()
	assert_int(ok.state).is_equal(ModuleRecord.State.VALIDATED)


## @test-id MT-087
func test_external_module_scripts_are_never_loaded() -> void:
	assert_bool(Engine.has_meta(&"boko_fixture_side_effect")).override_failure_message("precondition").is_false()
	var src := _source("external_root", &"external")
	var validator := ModuleValidator.new(null, null, null, null, _rules, null, null, Support.tracked_logger())
	for profile: ValidationOptions.Profile in [ValidationOptions.Profile.BOOT, ValidationOptions.Profile.FULL]:
		var opts := ValidationOptions.new()
		opts.profile = profile
		var rec := validator.validate_module(FX + "/external_root/side_effect_world", src, opts)
		assert_object(_find(rec.issues, "SECURITY_SCRIPT_IN_EXTERNAL")).is_not_null()
		assert_int(rec.state).is_equal(ModuleRecord.State.QUARANTINED)
	# 로드하는 제품 경로(프로브)는 res:// 밖(external = user://)을 거절한다 — 같은 파일을 user:// 로 옮겨 시도
	var copy_path: String = "user://boko_k_external_marker.gd"
	var f := FileAccess.open(copy_path, FileAccess.WRITE)
	f.store_string(_text(FX + "/external_root/side_effect_world/scripts/marker.gd"))
	f.close()
	var probe := GodotModuleProbe.new(_rules)
	var r: HookScriptProbe = probe.probe_hook_script(copy_path, _rules.hook_base_path(&"cutscene"))
	assert_bool(r.loaded).is_false()
	assert_str(String(r.error.code)).is_equal("SECURITY_SCRIPT_IN_EXTERNAL")
	assert_array(Array(probe.loaded_paths)).is_empty()
	probe.dispose()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(copy_path))
	assert_bool(Engine.has_meta(&"boko_fixture_side_effect")).override_failure_message("REQ-MOD-044: no side effect marker").is_false()
	# 부팅(ModuleService) — external 출처: 격리 · 월드 등록 0(진입할 길이 없다) · 표지 0
	var loc := LocalizationManager.new(GodotTranslationAdapter.new(false), null, null, null, null)
	var ext_sources: Array[ModuleSourcePort] = [_source("external_root", &"external")]
	var svc := ModuleService.new(ext_sources, Kit.validator(null, false), WorldRegistry.new(), loc, null, null, null, ModuleServiceOptions.new())
	svc.discover_all()
	assert_str(String(svc.get_record(&"side_effect_world").report_status())).is_equal("quarantined")
	assert_bool(svc.get_record(&"side_effect_world").issues.any(func(i: ModuleIssue) -> bool:
			return String(i.code) == "SECURITY_SCRIPT_IN_EXTERNAL")).is_true()
	assert_bool(Engine.has_meta(&"boko_fixture_side_effect")).is_false()


## @test-id MT-088
func test_scenes_with_scripts_are_rejected_without_loading() -> void:
	var src := _source("scenes_bad")
	var base: String = FX + "/scenes_bad/bad_scenes/scenes/"
	# 외부 스크립트 씬: B(get_dependencies — 로드 없음)에서 이미 HAS_SCRIPT(E-4), 텍스트(B*)도
	var ext: SceneInspection = src.inspect_scene(base + "external_script.tscn")
	assert_bool(_issue_codes(ext, "B").has("SECURITY_SCENE_HAS_SCRIPT")).is_true()
	assert_bool(_issue_codes(ext, "B*").has("SECURITY_SCENE_HAS_SCRIPT")).is_true()
	assert_bool(ext.has_script).is_true()
	# 내장 GDScript 씬: 의존 목록에 나오지 않는다(E-4) → 텍스트(B*)가 유일한 방어
	var emb: SceneInspection = src.inspect_scene(base + "embedded_script.tscn")
	assert_array(_issue_codes(emb, "B")).is_empty()
	assert_bool(_issue_codes(emb, "B*").has("SECURITY_SCENE_HAS_SCRIPT")).is_true()
	# 텍스트 전용 견본(.tscn 내장 GDScript · .tres script = 속성)
	_assert_scene_case("embedded_script.tscn")
	_assert_scene_case("script_prop.tres")
	# FULL 프로브도 로드하지 않는다(로드 전 관문 — 스크립트가 들어오면 _static_init이 돈다)
	var probe := GodotModuleProbe.new(_rules)
	for name: String in ["external_script.tscn", "embedded_script.tscn"]:
		var s: SceneInspection = probe.probe_scene(base + name)
		assert_bool(s.ok).is_false()
		assert_str(String(s.error.code)).is_equal("scene_load_unsafe")
		assert_bool(_issue_codes(s).has("SECURITY_SCENE_HAS_SCRIPT")).is_true()
	assert_array(Array(probe.loaded_paths)).is_empty()
	probe.dispose()
	for name2: String in ["external_script.tscn", "embedded_script.tscn"]:
		assert_bool(ResourceLoader.has_cached(base + name2)).is_false()
	assert_bool(Engine.has_meta(&"boko_fixture_scene_script_loaded")).override_failure_message("side effect marker").is_false()
	# 검증기 중계(G10 — FULL): 그 모듈 quarantined · 로드 0
	_assert_quarantined_with(_validate("scenes_bad", "bad_scenes", &"builtin", "full"), ["SECURITY_SCENE_HAS_SCRIPT"])
	for name3: String in ["external_script.tscn", "embedded_script.tscn"]:
		assert_bool(ResourceLoader.has_cached(base + name3)).is_false()
	assert_bool(Engine.has_meta(&"boko_fixture_scene_script_loaded")).is_false()


## @test-id MT-089
func test_external_root_scenes_script_and_binary() -> void:
	var src := _source("external_root", &"external")
	var base: String = FX + "/external_root/side_effect_world/scenes/"
	var scripted: SceneInspection = src.inspect_scene(base + "scripted.tscn")
	assert_bool(_issue_codes(scripted).has("SECURITY_SCENE_HAS_SCRIPT")).is_true()
	var bin: SceneInspection = src.inspect_scene(base + "bin.scn")
	assert_array(_issue_codes(bin)).is_equal(["SECURITY_EXTERNAL_BINARY_RESOURCE"])
	# U-MS-20: 같은 바이너리를 builtin 출처로 읽으면 B 단계 거부 없음(경고·FULL 검사 대상 — 프로브가 유일한 규칙 검사)
	var builtin_src := _source("external_root")
	assert_array(_issue_codes(builtin_src.inspect_scene(base + "bin.scn"))).is_empty()
	for p: String in [base + "scripted.tscn", base + "bin.scn"]:
		assert_bool(ResourceLoader.has_cached(p)).override_failure_message("%s must not be loaded" % p).is_false()
	assert_bool(Engine.has_meta(&"boko_fixture_side_effect")).is_false()
	# 검증기 중계(external FULL): 스크립트 씬·바이너리·.gd 모두 — quarantined, 로드 0
	_assert_quarantined_with(_validate("external_root", "side_effect_world", &"external", "full"),
			["SECURITY_SCENE_HAS_SCRIPT", "SECURITY_EXTERNAL_BINARY_RESOURCE", "SECURITY_SCRIPT_IN_EXTERNAL"])
	assert_bool(ResourceLoader.has_cached(base + "bin.scn")).is_false()
	assert_bool(Engine.has_meta(&"boko_fixture_side_effect")).is_false()


## @test-id MT-090
func test_scene_dependency_outside_module_is_rejected() -> void:
	var src := _source("scenes_bad")
	var base: String = FX + "/scenes_bad/bad_scenes/scenes/"
	for name: String in ["outside_dependency.tscn", "core_dependency.tscn"]:
		var s: SceneInspection = src.inspect_scene(base + name)
		assert_array(_issue_codes(s, "B")).override_failure_message(name).is_equal(["SECURITY_SCENE_EXTERNAL_DEPENDENCY"])
	# 대조: asset_keys `module_scene_dependency: true`(공개 Core 경로)로 허용하면 통과
	src.set_public_scene_dependencies(PackedStringArray(["res://assets/ui/icons/blocks/function_define.svg"]))
	assert_array(_issue_codes(src.inspect_scene(base + "core_dependency.tscn"), "B")).is_empty()
	# 검증기 중계(FULL, 공개 Core 경로 표 = asset_keys — 이 둘은 공개 경로가 아님)
	_assert_quarantined_with(_validate("scenes_bad", "bad_scenes", &"builtin", "full"), ["SECURITY_SCENE_EXTERNAL_DEPENDENCY"])


## @test-id MT-091
func test_asset_refs_cannot_escape_the_module() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("escaper", {"stages": 1})
	var m: Dictionary = src.get_json("escaper", "manifest.json")
	m["thumbnail"] = "res://core/x.png"
	m["entry_scene"] = "/abs.tscn"
	src.put_json("escaper", "manifest.json", m)
	var w: Dictionary = src.get_json("escaper", "world.json")
	(w["map"] as Dictionary)["icon"] = "a\\b.png"
	(w["theme"] as Dictionary)["music"] = "user://x.ogg"
	src.put_json("escaper", "world.json", w)
	var validator := ModuleValidator.new(null, null, null, null, _rules, null, null, Support.tracked_logger())
	var opts := ValidationOptions.new()
	opts.profile = ValidationOptions.Profile.FULL
	var rec := validator.validate_module(src.root.path_join("escaper"), src, opts)
	var paths := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		if String(i.code) == "SECURITY_PATH_ESCAPE":
			paths.append(i.json_path)
	paths.sort()
	assert_array(Array(paths)).override_failure_message(str(rec.issues.map(func(i: ModuleIssue) -> String: return "%s %s" % [i.code, i.json_path]))) \
			.is_equal(["$.entry_scene", "$.map.icon", "$.theme.music", "$.thumbnail"])


## @test-id MT-094
func test_code_like_strings_in_data_are_only_text() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("wordy", {"stages": 1})
	var evil: Array[String] = ["OS.execute(\"rm\", [\"-rf\", \"/\"])", "${HOME}", "res://core/", "load(\"res://x.gd\")", "%s %d {0}"]
	for loc: String in ["ko", "en"]:
		var d: Dictionary = src.get_json("wordy", "locales/%s.json" % loc)
		(d["messages"] as Dictionary)["wordy.world.name"] = evil[0]
		(d["messages"] as Dictionary)["wordy.npc.npc_pip.name"] = evil[1]
		src.put_json("wordy", "locales/%s.json" % loc, d)
	var w: Dictionary = src.get_json("wordy", "world.json")
	w["x_note"] = evil[2]
	w["x_cmd"] = evil[3]
	src.put_json("wordy", "world.json", w)
	var st: Dictionary = src.get_json("wordy", "stages/s01.json")
	st["x_note"] = evil[4]
	src.put_json("wordy", "stages/s01.json", st)
	var validator := ModuleValidator.new(null, null, null, null, _rules, null, null, Support.tracked_logger())
	var opts := ValidationOptions.new()
	opts.profile = ValidationOptions.Profile.FULL
	var rec := validator.validate_module(src.root.path_join("wordy"), src, opts)
	assert_int(rec.state).override_failure_message(str(rec.issues.map(func(i: ModuleIssue) -> String: return "%s %s" % [i.code, i.json_path]))) \
			.is_equal(ModuleRecord.State.VALIDATED)
	assert_str(String((rec.catalogs["en"] as Dictionary)["wordy.world.name"])).is_equal(evil[0])
	assert_str(String((rec.catalogs["ko"] as Dictionary)["wordy.npc.npc_pip.name"])).is_equal(evil[1])
	assert_bool(FileAccess.file_exists("res://x.gd")).is_false()


## @test-id MT-097
func test_import_settings_that_run_scripts_are_rejected() -> void:
	var want: Dictionary = _scene_expect("imports")
	var hits: int = 0
	for name: String in want.keys():
		var got: Array = _codes_of(SceneTextScanner.scan("assets/" + name, _text(TXT.path_join("imports").path_join(name)), _rules))
		var expected: Array = (want[name] as Array).duplicate()
		expected.sort()
		assert_array(got).override_failure_message("%s %s != %s" % [name, got, expected]).is_equal(expected)
		if name in ["import_script.import", "root_script.import"]:
			hits += got.count("SECURITY_IMPORT_SCRIPT")
	assert_int(hits).override_failure_message("import_script · root_script").is_equal(2)


## @test-id MT-180
func test_r3_e1_exec_scene_is_rejected_from_text_without_loading() -> void:
	var name: String = "exec_method_track.tscn"
	var got: Array = _codes_of(SceneTextScanner.scan("scenes/hub.tscn", _text(TXT.path_join("scenes").path_join(name)), _rules))
	for code: String in ["SECURITY_SCENE_METHOD_TRACK", "SECURITY_SCENE_PATH_ESCAPE", "SECURITY_SCENE_EXPRESSION",
			"SECURITY_SCENE_FORBIDDEN_TYPE"]:
		assert_bool(got.has(code)).override_failure_message("MT-180 needs %s in %s" % [code, got]).is_true()
	# builtin 디버그 부팅 경로(inspect_scene B*)도 같은 코드 — 로드 0(견본은 가져오지 않는 폴더라 엔진은 읽을 수조차 없다)
	var src: ResModuleSource = RawDir.new(TXT, &"raw", &"builtin")
	src.set_script_rules(_rules)
	var s: SceneInspection = src.inspect_scene(TXT.path_join("scenes").path_join(name))
	assert_array(_issue_codes(s, "B*")).is_equal(got)
	assert_bool(ResourceLoader.has_cached(TXT.path_join("scenes").path_join(name))).is_false()
	# 검증기 중계(디버그 부팅 — B*): 같은 내용을 진입 씬으로 가진 견본 모듈 scenes_exec/exec_world → quarantined, 코드 = MT-180 집합, 로드 0
	var rec := _validate("scenes_exec", "exec_world", &"builtin", "debug")
	_assert_quarantined_with(rec, MT180_CODES)
	assert_array(_record_codes(rec)).is_equal(MT180_CODES)
	assert_bool(ResourceLoader.has_cached(FX + "/scenes_exec/exec_world/scenes/hub.tscn")).is_false()


## @test-id MT-181
func test_same_exec_scene_from_external_root_is_rejected_the_same_way() -> void:
	var name: String = "exec_method_track.tscn"
	var text_codes: Array = _codes_of(SceneTextScanner.scan("scenes/hub.tscn", _text(TXT.path_join("scenes").path_join(name)), _rules))
	var src: ResModuleSource = RawDir.new(TXT, &"user", &"external")
	src.set_script_rules(_rules)
	var s: SceneInspection = src.inspect_scene(TXT.path_join("scenes").path_join(name))
	assert_array(_issue_codes(s, "B*")).is_equal(text_codes)
	# external 은 프로브가 어떤 경로로도 로드하지 않는다(user://)
	var copy_path: String = "user://boko_k_exec_copy.tscn"
	var f := FileAccess.open(copy_path, FileAccess.WRITE)
	f.store_string(_text(TXT.path_join("scenes").path_join(name)))
	f.close()
	var probe := GodotModuleProbe.new(_rules)
	var r: SceneInspection = probe.probe_scene(copy_path)
	assert_bool(r.ok).is_false()
	assert_array(Array(probe.loaded_paths)).is_empty()
	probe.dispose()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(copy_path))
	# 검증기 중계(external 출처 · FULL — 부팅은 먼저 신뢰 상승에서 멈춘다): 같은 모듈이 quarantined(코드 ⊇ MT-180 집합) · 로드 0
	_assert_quarantined_with(_validate("scenes_exec", "exec_world", &"external", "full"), MT180_CODES)
	assert_bool(ResourceLoader.has_cached(FX + "/scenes_exec/exec_world/scenes/hub.tscn")).is_false()


## @test-id MT-182
func test_signal_connection_is_rejected() -> void:
	_assert_scene_case("exec_connection.tscn")


## @test-id MT-183
func test_node_paths_leaving_the_scene_are_rejected() -> void:
	_assert_scene_case("exec_paths.tscn")
	_assert_scene_case("ok_paths.tscn")


## @test-id MT-184
func test_types_outside_the_allow_list_are_rejected() -> void:
	_assert_scene_case("exec_types.tscn")


## @test-id MT-185
func test_forbidden_track_properties_and_node_header_keys() -> void:
	_assert_scene_case("exec_props.tscn")


## @test-id MT-186
func test_full_allow_list_has_no_false_positives() -> void:
	_assert_scene_case("ok_full_allowlist.tscn")
	# 견본이 표의 허용 항목을 정말 하나씩 모두 쓰는가(표·JSON 어긋남이 오탐으로 드러나게 — MODULE_SYSTEM §6.4)
	var text: String = _text(TXT.path_join("scenes").path_join("ok_full_allowlist.tscn"))
	var sr: Dictionary = _rules.scene_rules
	for t: String in sr["allowed_node_types"]:
		assert_bool(text.contains("type=\"%s\"" % t)).override_failure_message("node type %s unused" % t).is_true()
	for r: String in sr["allowed_resource_types"]:
		assert_bool(text.contains("type=\"%s\"" % r)).override_failure_message("resource type %s unused" % r).is_true()
	for tt: String in sr["allowed_track_types"]:
		assert_bool(text.contains("/type = \"%s\"" % tt)).override_failure_message("track type %s unused" % tt).is_true()
	for p: String in sr["allowed_track_properties"]:
		assert_bool(text.contains(":%s\")" % p)).override_failure_message("track property %s unused" % p).is_true()


## @test-id MT-187
func test_binary_scene_probe_matches_text_scanner_codes() -> void:
	var text_codes: Array = _codes_of(SceneTextScanner.scan("scenes/hub.tscn",
			_text(TXT.path_join("scenes").path_join("exec_method_track.tscn")), _rules))
	var probe := GodotModuleProbe.new(_rules)
	var bin: String = FX + "/scenes_exec/binary/exec_method_track.scn"
	var s: SceneInspection = probe.probe_scene(bin)
	probe.dispose()
	assert_bool(s.ok).is_true()
	assert_array(_issue_codes(s)).override_failure_message("parity text %s vs SceneState %s" % [text_codes, _issue_codes(s)]) \
			.is_equal(text_codes)
	# 로드는 했지만(바이너리 builtin = FULL 이 유일한 규칙 검사) 인스턴스화는 0 — 트랙·식이 돌지 않았다(E-13, after_test 표지 확인)
	assert_array(Array(probe.loaded_paths)).is_equal([bin])


## @test-id MT-190
func test_s4_grammar_sample_pairs() -> void:
	var ok_files: PackedStringArray = _script_files("grammar_ok_")
	var bad_files: PackedStringArray = _script_files("grammar_bad_")
	assert_int(ok_files.size()).is_greater_equal(3)
	assert_int(bad_files.size()).is_greater_equal(11)
	for f: String in ok_files + bad_files:
		_assert_script_case(f)


## @test-id MT-191
func test_uid_disguise_points_to_a_core_scene() -> void:
	var src := _source("scenes_uid")
	# release·debug 부팅 둘 다 — uid 판정은 B(B* 아님)
	var bad: SceneInspection = src.inspect_scene(FX + "/scenes_uid/uid_disguise/scenes/hub.tscn")
	assert_array(_issue_codes(bad, "B")).is_equal(["SECURITY_SCENE_EXTERNAL_DEPENDENCY", "SECURITY_SCENE_UID_MISMATCH"])
	var mm: ModuleIssue = _find(bad.rule_issues, "SECURITY_SCENE_UID_MISMATCH")
	assert_str(String(mm.details.get("how", ""))).is_equal("points to \"%s\"" % VICTIM_SCREEN)
	assert_array(_issue_codes(bad, "B*")).is_empty()
	# 대조: uid = 자기 prop.tscn → 문제 0
	assert_array(_issue_codes(src.inspect_scene(FX + "/scenes_uid/uid_ok/scenes/hub.tscn"))).is_empty()
	assert_bool(ResourceLoader.has_cached(FX + "/scenes_uid/uid_disguise/scenes/hub.tscn")).is_false()
	# 검증기 중계: release·debug 부팅 둘 다 quarantined(uid 판정은 B) / 대조 uid_ok 는 문제 0 · loaded
	for prof: String in ["release", "debug"]:
		_assert_quarantined_with(_validate("scenes_uid", "uid_disguise", &"builtin", prof),
				["SECURITY_SCENE_UID_MISMATCH", "SECURITY_SCENE_EXTERNAL_DEPENDENCY"])
		var ok_rec := _validate("scenes_uid", "uid_ok", &"builtin", prof)
		assert_array(ok_rec.issues).override_failure_message("uid_ok %s %s" % [prof, _record_codes(ok_rec)]).is_empty()
		assert_int(ok_rec.state).is_equal(ModuleRecord.State.VALIDATED)


## @test-id MT-193
func test_imported_models_are_checked_inside() -> void:
	var probe := GodotModuleProbe.new(_rules)
	var assets: String = FX + "/scenes_glb/glb_world/assets/"
	var rig: SceneInspection = probe.probe_scene(assets + "rigged.glb")
	assert_bool(rig.ok).is_true()
	assert_array(_issue_codes(rig)).override_failure_message("rigged.glb: bone-name tracks are not properties").is_empty()
	assert_bool(Array(rig.node_types).has("Skeleton3D")).is_true()
	var cam: SceneInspection = probe.probe_scene(assets + "camera_light.glb")
	assert_array(_issue_codes(cam)).is_equal(["SECURITY_SCENE_FORBIDDEN_TYPE", "SECURITY_SCENE_FORBIDDEN_TYPE"])
	var names := PackedStringArray()
	for i: ModuleIssue in cam.rule_issues:
		names.append(String(i.details.get("name", "")))
	names.sort()
	assert_array(Array(names)).is_equal(["Camera3D", "DirectionalLight3D"])
	# 허브 재귀(F): 같은 위반이 instance_path 와 함께
	var hub: SceneInspection = probe.probe_scene(FX + "/scenes_glb/glb_world/scenes/hub.tscn")
	probe.dispose()
	assert_array(_issue_codes(hub)).is_equal(["SECURITY_SCENE_FORBIDDEN_TYPE", "SECURITY_SCENE_FORBIDDEN_TYPE"])
	for i2: ModuleIssue in hub.rule_issues:
		assert_str(String(i2.details.get("instance_path", ""))).is_equal("CameraLight")
	# B·B* 는 가져온 모델 속을 못 본다(E-16 — get_dependencies 가 비고 텍스트가 아니다): 문제 0
	var src := _source("scenes_glb")
	assert_array(ResourceLoader.get_dependencies(assets + "camera_light.glb")).is_empty()
	assert_array(_issue_codes(src.inspect_scene(FX + "/scenes_glb/glb_world/scenes/hub.tscn"))).is_empty()
	# R(월드 진입 재확인 — 릴리스 부팅 통과 뒤): 허브가 인스턴스한 camera_light.glb 속 Camera3D·DirectionalLight3D → 인스턴스 전 거부
	var o: Dictionary = await _release_entry(FX + "/scenes_glb", &"glb_world")
	assert_str(String(o["boot_status"])).is_equal("loaded")
	assert_int(int(o["flow"])).is_equal(GameState.Flow.WORLD_MAP)
	assert_int(int(o["hubs_added"])).is_equal(0)
	assert_str(String((o["details"] as Dictionary).get("reason", ""))).is_equal("scene_rules")
	assert_bool(((o["details"] as Dictionary).get("codes", []) as Array).has("SECURITY_SCENE_FORBIDDEN_TYPE")).is_true()
	assert_array(o["unconsumed"] as Array).is_empty()


## @test-id MT-195
func test_ext_resource_text_variants_use_engine_output() -> void:
	var src := _source("scenes_uid")
	var dir: String = FX + "/scenes_uid/text_variants/scenes/"
	var both: Array = ["SECURITY_SCENE_EXTERNAL_DEPENDENCY", "SECURITY_SCENE_UID_MISMATCH"]
	var ext_only: Array = ["SECURITY_SCENE_EXTERNAL_DEPENDENCY"]
	var want: Dictionary = {"v1_path_uid.tscn": both, "v2_relative.tscn": ext_only, "v3_spaces.tscn": both,
			"v4_multiline.tscn": both, "v5_two_uids.tscn": both, "v6_two_paths.tscn": ext_only}
	for name: String in want.keys():
		var s: SceneInspection = src.inspect_scene(dir + name)
		assert_array(_issue_codes(s)).override_failure_message("%s %s" % [name, _issue_codes(s)]).is_equal(want[name])
		assert_bool(Array(s.dependencies).has(VICTIM_SCREEN)).override_failure_message("%s target = victim" % name).is_true()
	# 한 조각 꼴(path 칸 uid)은 언제나 UID_MISMATCH(풀린 대상과 함께)
	var v1: ModuleIssue = _find(src.inspect_scene(dir + "v1_path_uid.tscn").rule_issues, "SECURITY_SCENE_UID_MISMATCH")
	assert_str(String(v1.details.get("form", ""))).is_equal("path uid")
	# FULL 재귀: 실제로 인스턴스될 파일(instance_of)도 victim — 엔진이 푼 결과
	var probe := GodotModuleProbe.new(_rules)
	var full: SceneInspection = probe.probe_scene(dir + "v3_spaces.tscn")
	probe.dispose()
	var via: ModuleIssue = _find(full.rule_issues, "SECURITY_SCENE_EXTERNAL_DEPENDENCY")
	assert_object(via).is_not_null()
	assert_str(String(via.details.get("instance_of", ""))).is_equal(VICTIM_SCREEN)
	# 대조: 같은 ②~⑥ 꼴이 자기 prop.tscn을 가리키면 문제 0(뒤 값·정규화는 엔진이 처리 — 오탐 0)
	var okdir: String = FX + "/scenes_uid/text_variants_ok/scenes/"
	for f: String in DirAccess.get_files_at(okdir):
		if f.begins_with("v") and f.ends_with(".tscn"):
			assert_array(_issue_codes(src.inspect_scene(okdir + f))).override_failure_message("ok %s" % f).is_empty()
	# 검증기 중계: release·debug 부팅 둘 다 quarantined / 대조 text_variants_ok = 문제 0 · loaded
	for prof: String in ["release", "debug"]:
		_assert_quarantined_with(_validate("scenes_uid", "text_variants", &"builtin", prof),
				["SECURITY_SCENE_UID_MISMATCH", "SECURITY_SCENE_EXTERNAL_DEPENDENCY"])
		var ok_rec := _validate("scenes_uid", "text_variants_ok", &"builtin", prof)
		assert_array(ok_rec.issues).override_failure_message("text_variants_ok %s %s" % [prof, _record_codes(ok_rec)]).is_empty()


# ================================================================================================ P4-FS(단계 6 — R-α RA-01 · RA-09)
const REMAP_ROOT: String = TXT + "/remap_repo/modules"
## RA-01 숨김 payload의 정적 초기화가 쓰는 표지 파일 — 어느 검사 경로에서도 한 번도 생기면 안 된다
const RA01_MARKERS: Array[String] = ["user://boko_fs_ra01_script.marker", "user://boko_fs_ra01_scene.marker"]
const RA01_PAYLOADS: Array[String] = [REMAP_ROOT + "/remap_script/scripts/.payload.gd", REMAP_ROOT + "/remap_scene/scenes/.evil.tscn"]


func _assert_ra01_never_ran(where: String) -> void:
	for m: String in RA01_MARKERS:
		assert_bool(FileAccess.file_exists(m)).override_failure_message("%s: payload static init ran (%s)" % [where, m]).is_false()
	for p: String in RA01_PAYLOADS:
		assert_bool(ResourceLoader.has_cached(p)).override_failure_message("%s: payload %s was loaded" % [where, p]).is_false()


## 제품 검증기로 REMAP_ROOT 의 모듈 하나(profile = "release"·"debug" 부팅 · "full" — FULL은 제품 GodotModuleProbe를 단다)
func _validate_remap(mid: String, profile: String) -> ModuleRecord:
	var src := ResModuleSource.new(REMAP_ROOT, &"builtin", &"builtin")
	src.set_script_rules(_rules)
	var o := ValidationOptions.new()
	o.profile = ValidationOptions.Profile.FULL if profile == "full" else ValidationOptions.Profile.BOOT
	o.is_debug_build = profile != "release"
	o.solve = false
	var probe: GodotModuleProbe = GodotModuleProbe.new(_rules) if profile == "full" else null
	var rec: ModuleRecord = Kit.validator(probe, false).validate_module(REMAP_ROOT.path_join(mid), src, o)
	if probe != null:
		probe.dispose()
	return rec


## RA-01 · RA-09(P4-FS — Queen D-086): 텍스트 검사가 읽는 파일(무해한 intro.gd · 깨끗한 hub.tscn)과 엔진이 로드하는 파일(`<path>.remap`의
## path → 숨김 .payload.gd · .evil.tscn)이 달라지는 우회 — R-α 재현 그대로의 통과·거부 견본 쌍(tests/fixtures/modules_text/remap_repo).
## 검증기 G0(부팅 B — 릴리스·디버그 · FULL) · 런타임 훅 로더 · 프로브(F2 스크립트 · F1/입구 씬) · 실제 앱 부팅이 모두 막고, 정적 초기화 표지가 한 번도
## 생기지 않는다. C0b = tests/unit/tools/test_pre_import_check.gd · SceneManager 입구(로드 전) = test_scene_security_flow.gd(RA-06).
func test_remap_side_files_and_hidden_payloads_never_load() -> void:
	_assert_ra01_never_ran("before")
	# ① 대조(통과 견본 remap_ok — hook_demo 사본): 부팅·FULL 모두 오류 0
	for prof: String in ["release", "debug", "full"]:
		var ok_rec: ModuleRecord = _validate_remap("remap_ok", prof)
		assert_array(_record_codes(ok_rec)).override_failure_message("remap_ok %s %s" % [prof, Kit.listing(ok_rec)]).is_empty()
		assert_int(ok_rec.state).is_not_equal(ModuleRecord.State.QUARANTINED)
	# ② 거부 견본: G0 인벤토리 — `.remap` = SECURITY_FORBIDDEN_FILE_TYPE · 숨김 이름 = FILE_BAD_NAME(B — 릴리스 부팅에서도)
	var want: Dictionary = {
		"remap_script": {"SECURITY_FORBIDDEN_FILE_TYPE": "scripts/intro.gd.remap", "FILE_BAD_NAME": "scripts/.payload.gd"},
		"remap_scene": {"SECURITY_FORBIDDEN_FILE_TYPE": "scenes/hub.tscn.remap", "FILE_BAD_NAME": "scenes/.evil.tscn"},
		# RA-09: 엔진 표지(.gdignore)도 모듈 안에서는 숨김 파일 — 예전 G0는 경고도 없이 건너뛰었다
		"hidden_marker": {"FILE_BAD_NAME": "scenes/.gdignore"},
	}
	for mid: String in want.keys():
		for prof2: String in ["release", "debug", "full"]:
			var rec: ModuleRecord = _validate_remap(mid, prof2)
			_assert_quarantined_with(rec, (want[mid] as Dictionary).keys())
			for code: String in (want[mid] as Dictionary).keys():
				var file: String = (want[mid] as Dictionary)[code]
				assert_bool(Kit.has_issue(rec.issues, code, file)).override_failure_message("%s %s: %s on %s — %s" % [mid, prof2, code,
						file, Kit.listing(rec)]).is_true()
	_assert_ra01_never_ran("validator")
	# ③ 런타임 훅 로더(HookHost가 쓰는 제품 ModuleScriptLoader): 검사한 글 ≠ 로드할 글 → load() 전에 거부
	var loader := ModuleScriptLoader.new(_rules)
	var decl: ModuleScriptDecl = ModuleScriptDecl.from_dict({"script_id": "intro", "hook": "cutscene", "path": "scripts/intro.gd"}).value
	assert_object(loader.instantiate(REMAP_ROOT + "/remap_script", &"builtin", decl, &"cutscene")).is_null()
	assert_str(String(loader.last_failure().get("code", ""))).is_equal("remapped")
	assert_array(Array(loader.get_loaded_paths())).is_empty()
	# 숨김 경로를 직접 선언해도 거부(경로 규칙 — 로드 0)
	var hidden_decl: ModuleScriptDecl = ModuleScriptDecl.from_dict({"script_id": "intro", "hook": "cutscene",
			"path": "scripts/.payload.gd"}).value
	assert_object(loader.instantiate(REMAP_ROOT + "/remap_script", &"builtin", hidden_decl, &"cutscene")).is_null()
	assert_str(String(loader.last_failure().get("code", ""))).is_equal("bad_path")
	assert_array(Array(loader.get_loaded_paths())).is_empty()
	# ④ 프로브(FULL F2 훅 스크립트 · F1/허브 입구 씬): 로드 전 관문이 옆 `.remap` 을 보고 멈춘다 — load 0
	var probe := GodotModuleProbe.new(_rules)
	var hp: HookScriptProbe = probe.probe_hook_script(REMAP_ROOT + "/remap_script/scripts/intro.gd", _rules.hook_base_path(&"cutscene"))
	assert_bool(hp.loaded).is_false()
	assert_str(String(hp.error.code) if hp.error != null else "").is_equal("SECURITY_FORBIDDEN_FILE_TYPE")
	var sc: SceneInspection = probe.probe_scene(REMAP_ROOT + "/remap_scene/scenes/hub.tscn")
	assert_bool(sc.ok).is_false()
	assert_bool(_issue_codes(sc).has("SECURITY_FORBIDDEN_FILE_TYPE")).override_failure_message("probe %s" % [_issue_codes(sc)]).is_true()
	assert_array(Array(probe.loaded_paths)).is_empty()
	probe.dispose()
	_assert_ra01_never_ran("loader/probe")
	# ⑤ 실제 앱 부팅(릴리스 — B만 · 디버그 — B+B*) + 제품 프로브: remap_* 격리 · remap_ok 등록, 격리된 월드는 진입 요청이 거부된다
	for debug: bool in [false, true]:
		var plat := FakePlatform.new()
		plat.debug_build = debug
		var boot_probe := GodotModuleProbe.new()
		var p := P4Shell.new()
		await p.open(self, {"platform": plat, "module_probe": boot_probe}, [REMAP_ROOT])
		var s: AppServices = p.services()
		assert_str(String(s.modules.get_record(&"remap_ok").report_status())).override_failure_message("debug=%s" % debug).is_equal("loaded")
		for mid2: StringName in [&"remap_script", &"remap_scene", &"hidden_marker"]:
			assert_str(String(s.modules.get_record(mid2).report_status())).override_failure_message("%s debug=%s" % [mid2, debug]) \
					.is_equal("quarantined")
			assert_bool(s.modules.is_available(mid2)).is_false()
			assert_bool(s.game.enter_world(mid2).ok).is_false()
		await p.idle()
		p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
		p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")
		p.sh.mem_log.consume(BokoLog.Level.ERROR, &"module")
		p.sh.mem_log.consume(BokoLog.Level.WARN, &"game")
		p.sh.mem_log.consume(BokoLog.Level.ERROR, &"game")
		await p.close()
		boot_probe.dispose()
	_assert_ra01_never_ran("boot")


## RA-03(P4-FS — Queen D-086 · MODULE_SYSTEM §3.6.1 그대로): 내보낸(템플릿) 빌드 판정 표. 내보낸 빌드에는 모듈 스크립트 원문이 없다(`.gdc` +
## 내보내기 `.remap` — 실측) → 원문이 없으면 런타임 S-4를 건너뛰고 CI 보증에 기댄다(원문이 있으면 검사 · S-5·S-6 그대로). `.remap` 은 원본 트리에서
## 언제나 거부, 내보낸 빌드에서는 내보내기 도구가 쓴 꼴만. 실제 내보낸 릴리스 빌드에서 오프닝 훅이 도는 실측 = tools/module_validator/
## check_export_hooks.sh(PHASE4_NOTES_FS — 고치기 전 FAIL fallback_card · 고친 뒤 PASS hook_played).
func test_exported_build_remap_and_source_policy() -> void:
	var gd: String = "res://modules/w/scripts/opening.gd"
	var gdc_remap: String = "[remap]\n\npath=\"res://modules/w/scripts/opening.gdc\"\n"
	var tscn: String = "res://modules/w/scenes/hub.tscn"
	var scn_remap: String = "[remap]\n\npath=\"res://.godot/exported/133200997/export-2e6015bc535a6deb8155b4540a3e8736-hub.scn\"\n"
	# 원본 트리: 꼴과 무관하게 언제나 문제(검사한 글 ≠ 로드할 글)
	assert_str(ModuleRemapRules.problem(gd, gdc_remap, false)).is_not_empty()
	assert_str(ModuleRemapRules.problem(tscn, scn_remap, false)).is_not_empty()
	# 내보낸 빌드: 내보내기 꼴만 통과
	assert_str(ModuleRemapRules.problem(gd, gdc_remap, true)).is_empty()
	assert_str(ModuleRemapRules.problem(tscn, scn_remap, true)).is_empty()
	assert_str(ModuleRemapRules.problem("res://modules/w/assets/m.tres",
			"[remap]\n\npath=\"res://.godot/exported/1/export-0123456789abcdef0123456789abcdef-m.res\"\n", true)).is_empty()
	var bad: Dictionary = {
		"hidden payload": [gd, "[remap]\n\npath=\"res://modules/w/scripts/.payload.gd\"\n"],
		"other gdc": [gd, "[remap]\n\npath=\"res://modules/w/scripts/other.gdc\"\n"],
		"two paths (engine uses the first)": [gd, "[remap]\n\npath=\"res://evil.gd\"\npath=\"res://modules/w/scripts/opening.gdc\"\n"],
		"extra key": [gd, "[remap]\n\nimporter=\"x\"\npath=\"res://modules/w/scripts/opening.gdc\"\n"],
		"scene other name": [tscn, "[remap]\n\npath=\"res://.godot/exported/1/export-2e6015bc535a6deb8155b4540a3e8736-evil.scn\"\n"],
		"scene outside exported": [tscn, "[remap]\n\npath=\"res://modules/w/scenes/.evil.tscn\"\n"],
		"scene short digest": [tscn, "[remap]\n\npath=\"res://.godot/exported/1/export-2e6015-hub.scn\"\n"],
		"scene as res": [tscn, "[remap]\n\npath=\"res://.godot/exported/1/export-2e6015bc535a6deb8155b4540a3e8736-hub.res\"\n"],
		"non-numeric folder": [tscn, "[remap]\n\npath=\"res://.godot/exported/x/export-2e6015bc535a6deb8155b4540a3e8736-hub.scn\"\n"],
		"png remap": ["res://modules/w/assets/t.png", "[remap]\n\npath=\"res://modules/w/assets/.e.tres\"\n"],
	}
	for k: String in bad.keys():
		var pair: Array = bad[k]
		assert_str(ModuleRemapRules.problem(String(pair[0]), String(pair[1]), true)).override_failure_message("exported must reject: %s" % k) \
				.is_not_empty()
	# 원문 정책: 있으면 검사 · 내보낸 빌드 + 원문 없음 + 내보내기 remap = CI 보증 · 그 밖 거부(원본 트리에서 원문 없음 = 언제나 거부)
	assert_str(String(ModuleScriptLoader.source_policy(true, false, false))).is_equal("scan")
	assert_str(String(ModuleScriptLoader.source_policy(true, true, true))).is_equal("scan")
	assert_str(String(ModuleScriptLoader.source_policy(false, true, true))).is_equal("ci_trusted")
	assert_str(String(ModuleScriptLoader.source_policy(false, false, true))).is_equal("reject")
	assert_str(String(ModuleScriptLoader.source_policy(false, true, false))).is_equal("reject")
	# 이 시험 실행 = 원본 트리(편집기 실행 파일 + 프로젝트 폴더)
	assert_bool(ModuleScriptLoader.is_exported_build()).is_false()
	assert_bool(ResModuleSource.is_source_tree()).is_true()


const DSSTORE_MARKER: String = "user://boko_fs_dsstore.marker"


## 시험이 만드는 숨김 파일(.DS_Store 는 .gitignore 대상이고 macOS 기본 FS는 대소문자를 무시해 커밋할 수 없다 — 만들고 지운다)
func _dsstore_files() -> Dictionary:
	return {
		"ignored": [REMAP_ROOT + "/remap_ok/.DS_Store", REMAP_ROOT + "/remap_ok/scenes/.DS_Store", REMAP_ROOT + "/remap_ok/scripts/.DS_Store"],
		"rejected": {REMAP_ROOT + "/hidden_marker/scripts/.DS_store": "scripts/.DS_store",
				REMAP_ROOT + "/hidden_marker/scenes/._hub.tscn": "scenes/._hub.tscn"},
	}


func _remove_dsstore_files() -> void:
	var f: Dictionary = _dsstore_files()
	for p: String in (f["ignored"] as Array) + (f["rejected"] as Dictionary).keys():
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


## Q-FS1 → Queen D-088: 모듈 안 숨김 이름 가운데 **정확히 `.DS_Store`**(macOS Finder 폴더 메타데이터)만 조용히 건너뛴다 — 엔진에 그 이름을 불러올
## 로더가 없어(확장자 미인식) payload가 될 수 없다. 대소문자 변형(`.DS_store`)·AppleDouble(`._hub.tscn`)·`.gdignore`는 그대로 거부, `.remap`도 그대로.
## 한 줄 규칙 = ModuleRemapRules.IGNORED_OS_FILE · has_hidden_segment(검증기 G0 · 원본 트리 나열 · 로더 · 프로브 공유, C0b는 같은 상수 — 대조 시험).
## ① `.DS_Store`가 있어도 remap_ok = loaded · 그 파일에 대한 문제 0 ② `.DS_store`·`._hub.tscn` = FILE_BAD_NAME ③ `.DS_Store` 안에 GDScript 글을 넣어도
## 어떤 경로에서도 실행되지 않는다(표지 0 — 검증기 FULL 프로브 · 실제 앱 부팅 · 허브 진입 · 엔진은 그 이름을 리소스로 알아보지 못함)
func test_ds_store_is_the_only_ignored_hidden_name() -> void:
	var gd_text: String = ("extends Node\n# D-088 시험이 만든 파일 — 이 글이 실행되면 표지가 생긴다\nstatic var _p: int = _m()\n\n\nstatic func _m() -> int:\n"
			+ "\tvar f: FileAccess = FileAccess.open(\"%s\", FileAccess.WRITE)\n\tif f != null:\n\t\tf.store_string(\"x\")\n\t\tf.close()\n\treturn 1\n") \
			% DSSTORE_MARKER
	assert_bool(FileAccess.file_exists(DSSTORE_MARKER)).override_failure_message("marker left from an earlier run").is_false()
	_remove_dsstore_files()
	var files: Dictionary = _dsstore_files()
	for p: String in (files["ignored"] as Array) + (files["rejected"] as Dictionary).keys():
		var w: FileAccess = FileAccess.open(p, FileAccess.WRITE)
		assert_object(w).override_failure_message("cannot write %s" % p).is_not_null()
		if w != null:
			w.store_string(gd_text)
			w.close()
	# 한 줄 규칙(공유)
	assert_str(ModuleRemapRules.IGNORED_OS_FILE).is_equal(".DS_Store")
	for rel: String in [".DS_Store", "scenes/.DS_Store", "assets/ui/.DS_Store"]:
		assert_bool(ModuleRemapRules.has_hidden_segment(rel)).override_failure_message("ignored: %s" % rel).is_false()
	for rel2: String in [".DS_store", ".ds_store", "scenes/._hub.tscn", "._.DS_Store", ".DS_Store/x.gd", "a/.DS_Store.gd", ".DS_StoreX",
			"scenes/.gdignore", ".payload.gd", "scripts/.cache/p.gd"]:
		assert_bool(ModuleRemapRules.has_hidden_segment(rel2)).override_failure_message("still hidden: %s" % rel2).is_true()
	# ① 통과: 부팅(릴리스·디버그)·FULL(제품 프로브) — 오류 0, .DS_Store 에 대한 문제(경고 포함) 0
	for prof: String in ["release", "debug", "full"]:
		var ok_rec: ModuleRecord = _validate_remap("remap_ok", prof)
		assert_array(_record_codes(ok_rec)).override_failure_message("remap_ok %s %s" % [prof, Kit.listing(ok_rec)]).is_empty()
		for i: ModuleIssue in ok_rec.issues:
			assert_bool(i.file.contains("DS_Store")).override_failure_message("%s: issue about .DS_Store %s" % [prof, i.file]).is_false()
	# ② 거부: 대소문자 변형 · AppleDouble
	for prof2: String in ["release", "debug", "full"]:
		var rec: ModuleRecord = _validate_remap("hidden_marker", prof2)
		for rel3: String in (files["rejected"] as Dictionary).values():
			assert_bool(Kit.has_issue(rec.issues, "FILE_BAD_NAME", rel3)).override_failure_message("%s %s — %s" % [prof2, rel3,
					Kit.listing(rec)]).is_true()
	# ③ 실행되지 않음: 엔진은 그 이름을 리소스로 알아보지 못한다(타입 힌트를 줘도) · 실제 앱 부팅(릴리스·디버그) + remap_ok 허브 진입
	var ds: String = REMAP_ROOT + "/remap_ok/scripts/.DS_Store"
	assert_bool(ResourceLoader.exists(ds)).is_false()
	assert_bool(ResourceLoader.exists(ds, "GDScript")).is_false()
	for debug: bool in [false, true]:
		var plat := FakePlatform.new()
		plat.debug_build = debug
		var boot_probe := GodotModuleProbe.new()
		var p := P4Shell.new()
		await p.open(self, {"platform": plat, "module_probe": boot_probe}, [REMAP_ROOT])
		var s: AppServices = p.services()
		assert_str(String(s.modules.get_record(&"remap_ok").report_status())).override_failure_message("debug=%s" % debug).is_equal("loaded")
		assert_str(String(s.modules.get_record(&"hidden_marker").report_status())).is_equal("quarantined")
		assert_bool(s.progression.mark_world_entered(&"remap_ok")).is_true()   # 오프닝 컷신은 이 시험 대상이 아님
		assert_bool(await p.enter_world(&"remap_ok")).override_failure_message("remap_ok hub (debug=%s)" % debug).is_true()
		p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
		p.sh.mem_log.consume(BokoLog.Level.WARN, &"module")
		p.sh.mem_log.consume(BokoLog.Level.ERROR, &"module")
		p.sh.mem_log.consume(BokoLog.Level.WARN, &"game")
		await p.close()
		boot_probe.dispose()
	assert_bool(FileAccess.file_exists(DSSTORE_MARKER)).override_failure_message("GDScript text inside .DS_Store ran").is_false()
	_remove_dsstore_files()
