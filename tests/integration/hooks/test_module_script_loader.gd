extends GdUnitTestSuite
## ModuleScriptLoader 순서·거부 경로(P4-H — 계획 ID 없음, ARCHITECTURE §5.12.4 · MODULE_SYSTEM §6.3 · BRIEF §8 B2).
## 핵심: **텍스트 검사(ScriptSourceScanner) 통과 뒤에만 load()** — 거부된 스크립트는 로드되지 않는다(정적 초기화 표지 0).
## **실물**: 제품 ModuleScriptLoader · 실제 규칙 파일(core/data/modules/module_script_rules.json) · 훅 기반 클래스 · 실제 W1 오프닝 스크립트.
## **대역**: 스캐너 결과 = 시험이 넣는 Callable(가짜 — P4-K 본문이 병합되기 전이라 ScriptSourceScanner.scan은 스텁(빈 목록). K 병합 뒤 Queen이
##   실제 스캐너로 다시 돌린다 — 마지막 시험이 기본 스캐너 경로를 쓴다). 견본 훅 = tests/integration/hooks/fixtures/hook_mod/scripts/*.gd
##   (.gdignore 폴더 — GdUnit 찾기·가져오기가 로드하지 않고 이 로더만 로드한다).

const FIXTURE_ROOT: String = "res://tests/integration/hooks/fixtures/hook_mod"
const RULES_FILE: String = "res://core/data/modules/module_script_rules.json"
const SIDE_EFFECT_META: StringName = &"boko_h_fixture_side_effect"
const W1_ROOT: String = "res://modules/adventure_island"

var _rules: ModuleScriptRules = null
var _scan_calls: Array[Dictionary] = []


func before_test() -> void:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(RULES_FILE))
	_rules = ModuleScriptRules.from_dict(j.data).value
	_scan_calls.clear()
	if Engine.has_meta(SIDE_EFFECT_META):
		Engine.remove_meta(SIDE_EFFECT_META)


func after_test() -> void:
	if Engine.has_meta(SIDE_EFFECT_META):
		Engine.remove_meta(SIDE_EFFECT_META)


func _decl(script_id: String, hook: String, path: String) -> ModuleScriptDecl:
	var d := ModuleScriptDecl.new()
	d.script_id = StringName(script_id)
	d.hook = StringName(hook)
	d.path = path
	return d


## 가짜 스캐너: 부를 때의 상태(표지·캐시)를 적고, 파일 이름에 "side_effect"가 있으면 위반 하나
func _reject_side_effect(text: String, _r: ModuleScriptRules) -> Array[SchemaIssue]:
	_scan_calls.append({"meta": Engine.has_meta(SIDE_EFFECT_META), "static": text.contains("_static_init")})
	var out: Array[SchemaIssue] = []
	if text.contains("_static_init"):
		var i := SchemaIssue.error(&"SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER", "$", "static is forbidden")
		i.line = 4
		out.append(i)
	return out


func _accept_all(text: String, _r: ModuleScriptRules) -> Array[SchemaIssue]:
	_scan_calls.append({"meta": Engine.has_meta(SIDE_EFFECT_META), "static": text.contains("_static_init")})
	var out: Array[SchemaIssue] = []
	return out


func test_script_rejected_by_text_scan_is_never_loaded() -> void:
	var loader := ModuleScriptLoader.new(_rules, null, _reject_side_effect)
	var hook: ModuleScriptHook = loader.instantiate(FIXTURE_ROOT, &"builtin", _decl("side_effect", "cutscene",
			"scripts/side_effect.gd"), &"cutscene")
	assert_object(hook).is_null()
	assert_str(String(loader.last_failure()["code"])).is_equal(String(ModuleScriptLoader.FAIL_SCAN))
	assert_array(loader.get_scanned_paths()).is_equal(PackedStringArray([FIXTURE_ROOT + "/scripts/side_effect.gd"]))
	assert_array(loader.get_loaded_paths()).is_empty()                         # load()를 부르지 않았다
	assert_bool(Engine.has_meta(SIDE_EFFECT_META)).is_false()                 # 정적 초기화 표지 0
	assert_int(_scan_calls.size()).is_equal(1)


## 양성 대조: 같은 견본이 검사를 통과하면 그때 처음 로드된다(표지가 생김) — 검사는 로드보다 먼저(검사 때 표지 없음)
func test_scan_happens_before_load_positive_control() -> void:
	var loader := ModuleScriptLoader.new(_rules, null, _accept_all)
	var hook: ModuleScriptHook = loader.instantiate(FIXTURE_ROOT, &"builtin", _decl("side_effect", "cutscene",
			"scripts/side_effect.gd"), &"cutscene")
	assert_object(hook).is_not_null()
	assert_bool(hook is CutsceneHook).is_true()
	assert_int(_scan_calls.size()).is_equal(1)
	assert_bool(bool(_scan_calls[0]["meta"])).is_false()   # 검사하는 동안에는 아직 로드 전
	assert_bool(Engine.has_meta(SIDE_EFFECT_META)).is_true()   # 로드(정적 초기화)는 검사 뒤
	assert_array(loader.get_loaded_paths()).is_equal(PackedStringArray([FIXTURE_ROOT + "/scripts/side_effect.gd"]))


func test_external_module_is_never_scanned_or_loaded() -> void:
	var loader := ModuleScriptLoader.new(_rules, null, _accept_all)
	var hook: ModuleScriptHook = loader.instantiate(FIXTURE_ROOT, &"external", _decl("good", "cutscene", "scripts/good_cutscene.gd"),
			&"cutscene")
	assert_object(hook).is_null()
	assert_str(String(loader.last_failure()["code"])).is_equal(String(ModuleScriptLoader.FAIL_NOT_BUILTIN))
	assert_array(loader.get_scanned_paths()).is_empty()
	assert_array(loader.get_loaded_paths()).is_empty()


func test_declaration_kind_and_path_rules_reject_before_reading() -> void:
	var loader := ModuleScriptLoader.new(_rules, null, _accept_all)
	# 선언 없음 · 훅 종류가 다름
	assert_object(loader.instantiate(FIXTURE_ROOT, &"builtin", null, &"cutscene")).is_null()
	assert_str(String(loader.last_failure()["code"])).is_equal(String(ModuleScriptLoader.FAIL_NO_DECL))
	assert_object(loader.instantiate(FIXTURE_ROOT, &"builtin", _decl("good", "cutscene", "scripts/good_cutscene.gd"),
			&"hub_presentation")).is_null()
	assert_str(String(loader.last_failure()["code"])).is_equal(String(ModuleScriptLoader.FAIL_HOOK_MISMATCH))
	# 경로: scripts/ 밖 · 탈출 · 절대 · 스킴 · 역슬래시 · .gd 아님
	for bad: String in ["assets/good_cutscene.gd", "scripts/../scripts/good_cutscene.gd", "/scripts/x.gd", "res://scripts/x.gd",
			"scripts\\good_cutscene.gd", "scripts/good_cutscene.txt", "scripts//x.gd"]:
		assert_object(loader.instantiate(FIXTURE_ROOT, &"builtin", _decl("good", "cutscene", bad), &"cutscene")) \
				.override_failure_message("path %s should be rejected" % bad).is_null()
		assert_str(String(loader.last_failure()["code"])).is_equal(String(ModuleScriptLoader.FAIL_BAD_PATH))
	assert_array(loader.get_scanned_paths()).is_empty()
	assert_array(loader.get_loaded_paths()).is_empty()
	assert_str(ModuleScriptLoader.resolve_path(FIXTURE_ROOT + "/", "scripts/good_cutscene.gd")) \
			.is_equal(FIXTURE_ROOT + "/scripts/good_cutscene.gd")


func test_bad_base_and_abstract_scripts_fail_after_load_checks() -> void:
	var loader := ModuleScriptLoader.new(_rules, null, _accept_all)
	assert_object(loader.instantiate(FIXTURE_ROOT, &"builtin", _decl("bad", "cutscene", "scripts/bad_base.gd"), &"cutscene")).is_null()
	assert_str(String(loader.last_failure()["code"])).is_equal(String(ModuleScriptLoader.FAIL_BAD_BASE))
	assert_object(loader.instantiate(FIXTURE_ROOT, &"builtin", _decl("abs", "cutscene", "scripts/abstract_hook.gd"), &"cutscene")).is_null()
	assert_str(String(loader.last_failure()["code"])).is_equal(String(ModuleScriptLoader.FAIL_ABSTRACT))
	# 규칙 파일이 없으면 로드 전에 멈춘다
	var no_rules := ModuleScriptLoader.new(null, null, _accept_all)
	assert_object(no_rules.instantiate(FIXTURE_ROOT, &"builtin", _decl("good", "cutscene", "scripts/good_cutscene.gd"),
			&"cutscene")).is_null()
	assert_str(String(no_rules.last_failure()["code"])).is_equal(String(ModuleScriptLoader.FAIL_NO_RULES))
	assert_array(no_rules.get_loaded_paths()).is_empty()


func test_checked_script_is_cached_and_each_call_gets_a_new_instance() -> void:
	var loader := ModuleScriptLoader.new(_rules, null, _accept_all)
	var d: ModuleScriptDecl = _decl("good", "cutscene", "scripts/good_cutscene.gd")
	var a: ModuleScriptHook = loader.instantiate(FIXTURE_ROOT, &"builtin", d, &"cutscene")
	var b: ModuleScriptHook = loader.instantiate(FIXTURE_ROOT, &"builtin", d, &"cutscene")
	assert_object(a).is_not_null()
	assert_object(b).is_not_null()
	assert_bool(a == b).is_false()
	assert_int(loader.get_loaded_paths().size()).is_equal(1)
	assert_int(_scan_calls.size()).is_equal(1)
	assert_str(String(a.get_hook_kind())).is_equal("cutscene")


## 실제 W1 오프닝 스크립트 — 기본 스캐너 경로(지금 P4-K 스텁 = 빈 목록. K 병합 뒤 실제 S-4 검사로 같은 시험이 다시 돈다)
func test_real_w1_opening_script_loads_through_the_default_scanner() -> void:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(W1_ROOT + "/manifest.json"))
	var manifest: ModuleManifest = ModuleManifest.from_dict(j.data).value
	var decl: ModuleScriptDecl = manifest.find_script(&"opening")
	assert_object(decl).is_not_null()
	assert_str(String(decl.hook)).is_equal("cutscene")
	var loader := ModuleScriptLoader.new(_rules, null)
	var hook: ModuleScriptHook = loader.instantiate(W1_ROOT, &"builtin", decl, &"cutscene")
	assert_object(hook).override_failure_message(str(loader.last_failure())).is_not_null()
	assert_bool(hook is CutsceneHook).is_true()
	assert_array(loader.get_scanned_paths()).is_equal(PackedStringArray([W1_ROOT + "/scripts/opening_cutscene.gd"]))
	# 기본 스캐너가 직접 본 결과(스텁이면 빈 목록 — 메모에 "스텁" 표시)
	var direct: Array[SchemaIssue] = ScriptSourceScanner.scan(FileAccess.get_file_as_string(W1_ROOT + "/scripts/opening_cutscene.gd"),
			_rules)
	assert_array(direct).is_empty()
