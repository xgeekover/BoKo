class_name ModuleScriptLoader
extends RefCounted
## 훅 스크립트 생성(ARCHITECTURE §5.12.4 — `instantiate` 시그니처 그대로, P4-H 구현). 성공 = expected_hook 종류의 훅 인스턴스, 실패 = null.
## **순서를 바꾸지 않는다**(BRIEF §8 B2 — `load()`만 해도 정적 초기화가 돈다. 텍스트 검사가 먼저다):
##   ① trust_level == builtin(아니면 load()를 부르지 않는다 — S-1·H-1)
##   ② 선언 확인: decl 있음 · decl.hook == expected_hook(종류가 다르면 S-7 위반 — 로드 안 함)
##   ③ 경로: `scripts/` 아래 `.gd`, `..`·절대·`res://`·`user://`·역슬래시 없음, 합친 경로가 module_root 안(S-3)
##   ④ 원본 텍스트를 읽어 ScriptSourceScanner.scan(text, rules)(S-4 — 텍스트만). 위반이 하나라도 있으면 load 안 함
##   ⑤ 그 뒤에만 load() → GDScript · is_abstract() == false · can_instantiate() · get_base_script() 사슬에 rules.hook_bases[종류] 경로(S-5·S-6)
##   ⑥ new() → ModuleScriptHook이고 get_hook_kind() == expected_hook
## 실패 사유는 last_failure()(code = 아래 FAIL_* — HookHost가 HOOK_LOAD_FAILED로 보고하고 그 script_id를 이번 실행 동안 다시 시도하지 않는다).
## 스캐너는 생성자에서 바꿀 수 있다(시험 — 가짜 스캐너 결과로 "거부되면 로드 안 함"을 본다. 기본 = ScriptSourceScanner.scan, P4-K 본문).
## 같은 경로의 스크립트 리소스는 한 번만 검사·로드해 캐시한다(world 범위 — HookHost.release_all이 clear_cache). 인스턴스는 부를 때마다 새로.
## external 모듈은 어느 시점에도 로드하지 않는다(D-008 · MODULE_SYSTEM §6.3).

const TRUST_BUILTIN: StringName = &"builtin"
const SCRIPTS_DIR: String = "scripts/"
const MAX_SOURCE_BYTES: int = 262144
const LOG_CATEGORY: StringName = &"module"
## 실패 사유(last_failure().code)
const FAIL_NOT_BUILTIN: StringName = &"not_builtin"
const FAIL_NO_DECL: StringName = &"no_declaration"
const FAIL_HOOK_MISMATCH: StringName = &"hook_mismatch"
const FAIL_BAD_PATH: StringName = &"bad_path"
const FAIL_NO_SOURCE: StringName = &"source_unreadable"
const FAIL_SCAN: StringName = &"scan_rejected"
const FAIL_NO_RULES: StringName = &"no_script_rules"
const FAIL_LOAD: StringName = &"load_failed"
const FAIL_ABSTRACT: StringName = &"abstract"
const FAIL_NOT_INSTANTIABLE: StringName = &"cannot_instantiate"
const FAIL_BAD_BASE: StringName = &"bad_base"
const FAIL_BAD_INSTANCE: StringName = &"bad_instance"

var _rules: ModuleScriptRules = null
var _logger: BokoLog = null
var _scanner: Callable = Callable()                # (text: String, rules: ModuleScriptRules) -> Array[SchemaIssue]
var _cache: Dictionary = {}                         # res 경로 → GDScript(검사 통과)
var _loaded_paths: PackedStringArray = PackedStringArray()   # load()를 실제로 부른 경로(시험·진단)
var _scanned_paths: PackedStringArray = PackedStringArray()  # 텍스트 검사를 한 경로
var _last_failure: Dictionary = {}


## rules·logger가 없으면 HookHost.setup이 services의 것을 넣는다(set_rules·set_logger). scanner = 빈 Callable이면 ScriptSourceScanner.scan
func _init(rules: ModuleScriptRules = null, logger: BokoLog = null, scanner: Callable = Callable()) -> void:
	_rules = rules
	_logger = logger
	_scanner = scanner


func set_rules(rules: ModuleScriptRules) -> void:
	_rules = rules


func get_rules() -> ModuleScriptRules:
	return _rules


func set_logger(logger: BokoLog) -> void:
	_logger = logger


## trust_level != &"builtin" 이면 load()를 부르지 않고 null. 성공 시 expected_hook 종류의 훅 인스턴스.
func instantiate(module_root: String, trust_level: StringName, decl: ModuleScriptDecl,
		expected_hook: StringName) -> ModuleScriptHook:
	_last_failure = {}
	var sid: String = String(decl.script_id) if decl != null else ""
	if trust_level != TRUST_BUILTIN:
		return _fail(FAIL_NOT_BUILTIN, sid, "", "module is not builtin (%s) — scripts are never loaded" % String(trust_level))
	if decl == null:
		return _fail(FAIL_NO_DECL, sid, "", "no manifest scripts[] declaration")
	if decl.hook != expected_hook:
		return _fail(FAIL_HOOK_MISMATCH, sid, decl.path, "declared hook %s, expected %s" % [String(decl.hook), String(expected_hook)])
	var path: String = resolve_path(module_root, decl.path)
	if path == "":
		return _fail(FAIL_BAD_PATH, sid, decl.path, "script path must be a .gd file under scripts/ inside the module")
	var script: GDScript = _cache.get(path, null) as GDScript
	if script == null:
		script = _checked_load(path, sid, expected_hook)
		if script == null:
			return null
		_cache[path] = script
	var obj: Variant = script.new()
	var hook: ModuleScriptHook = obj as ModuleScriptHook
	if hook == null or hook.get_hook_kind() != expected_hook:
		return _fail(FAIL_BAD_INSTANCE, sid, decl.path, "instance is not a %s hook" % String(expected_hook))
	return hook


## 마지막 실패 {code, script_id, path, reason} — 성공이면 {}
func last_failure() -> Dictionary:
	return _last_failure.duplicate()


## load()를 실제로 부른 res 경로 목록(시험 — 거부된 스크립트가 여기 없어야 한다)
func get_loaded_paths() -> PackedStringArray:
	return _loaded_paths.duplicate()


func get_scanned_paths() -> PackedStringArray:
	return _scanned_paths.duplicate()


## 월드를 떠날 때(world 범위 캐시 — MODULE_SYSTEM §6.2)
func clear_cache() -> void:
	_cache.clear()


## module_root + 선언 경로 → res 경로. 규칙 밖이면 ""(S-3: scripts/ 아래 .gd, 탈출·절대·스킴·역슬래시 금지)
static func resolve_path(module_root: String, rel: String) -> String:
	if module_root == "" or rel == "" or not rel.begins_with(SCRIPTS_DIR) or not rel.ends_with(".gd"):
		return ""
	if rel.contains("\\") or rel.contains("://") or rel.begins_with("/") or rel.contains(":"):
		return ""
	for part: String in rel.split("/"):
		if part == "" or part == "." or part == "..":
			return ""
	var root: String = module_root.trim_suffix("/")
	var full: String = (root + "/" + rel).simplify_path()
	if not full.begins_with(root + "/"):
		return ""
	return full


# ------------------------------------------------------------------------------------------------ 내부
func _checked_load(path: String, sid: String, expected_hook: StringName) -> GDScript:
	if _rules == null:
		_fail(FAIL_NO_RULES, sid, path, "module_script_rules not available")
		return null
	var base_path: String = _rules.hook_base_path(expected_hook)
	if base_path == "":
		_fail(FAIL_NO_RULES, sid, path, "no hook base for %s" % String(expected_hook))
		return null
	if not FileAccess.file_exists(path):
		_fail(FAIL_NO_SOURCE, sid, path, "script source not found")
		return null
	var text: String = FileAccess.get_file_as_string(path)
	if text == "" or text.length() > MAX_SOURCE_BYTES:
		_fail(FAIL_NO_SOURCE, sid, path, "script source empty or too large")
		return null
	_scanned_paths.append(path)
	var issues: Array[SchemaIssue] = _scan(text)
	if not issues.is_empty():
		var first: SchemaIssue = issues[0]
		_fail(FAIL_SCAN, sid, path, "static check rejected the script (%d issues, first %s line %d)" % [issues.size(),
				String(first.code), first.line])
		return null
	# ⑤ 여기서 처음으로 로드한다(위 ①~④를 모두 통과했다)
	_loaded_paths.append(path)
	var res: Resource = load(path)
	var script: GDScript = res as GDScript
	if script == null:
		_fail(FAIL_LOAD, sid, path, "script could not be loaded")
		return null
	if script.is_abstract():
		_fail(FAIL_ABSTRACT, sid, path, "script is abstract")
		return null
	if not script.can_instantiate():
		_fail(FAIL_NOT_INSTANTIABLE, sid, path, "script cannot be instantiated (parse error?)")
		return null
	if not _has_base(script, base_path):
		_fail(FAIL_BAD_BASE, sid, path, "script does not extend %s" % base_path)
		return null
	return script


func _scan(text: String) -> Array[SchemaIssue]:
	if _scanner.is_valid():
		var v: Variant = _scanner.call(text, _rules)
		var out: Array[SchemaIssue] = []
		if v is Array:
			for item: Variant in v:
				if item is SchemaIssue:
					out.append(item as SchemaIssue)
		return out
	return ScriptSourceScanner.scan(text, _rules)


static func _has_base(script: Script, base_path: String) -> bool:
	var s: Script = script.get_base_script()
	var guard: int = 0
	while s != null and guard < 32:
		if s.resource_path == base_path:
			return true
		s = s.get_base_script()
		guard += 1
	return false


func _fail(code: StringName, sid: String, path: String, reason: String) -> ModuleScriptHook:
	_last_failure = {"code": code, "script_id": sid, "path": path, "reason": reason}
	if _logger != null:
		_logger.warn(LOG_CATEGORY, "hook script not created", {"code": String(code), "script_id": sid, "path": path,
				"reason": reason})
	return null
