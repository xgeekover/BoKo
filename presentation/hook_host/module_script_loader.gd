class_name ModuleScriptLoader
extends RefCounted
## 훅 스크립트 생성(ARCHITECTURE §5.12.4 — `instantiate` 시그니처 그대로, P4-H 구현). 성공 = expected_hook 종류의 훅 인스턴스, 실패 = null.
## **순서를 바꾸지 않는다**(BRIEF §8 B2 — `load()`만 해도 정적 초기화가 돈다. 텍스트 검사가 먼저다):
##   ① trust_level == builtin(아니면 load()를 부르지 않는다 — S-1·H-1)
##   ② 선언 확인: decl 있음 · decl.hook == expected_hook(종류가 다르면 S-7 위반 — 로드 안 함)
##   ③ 경로: `scripts/` 아래 `.gd`, `..`·절대·`res://`·`user://`·역슬래시·**숨김(점으로 시작) 마디** 없음, 합친 경로가 module_root 안(S-3)
##   ③-1 (P4-FS — RA-01) `<path>.remap` 이 있으면: 원본 트리 = 거부(엔진은 그 path 의 **다른 파일**을 로드한다 — 검사한 글 ≠ 로드할 글) ·
##        내보낸 빌드 = 내보내기 도구의 꼴(`x.gdc`)일 때만(ModuleRemapRules)
##   ④ 원본 텍스트를 읽어 ScriptSourceScanner.scan(text, rules)(S-4 — 텍스트만). 위반이 하나라도 있으면 load 안 함.
##      (P4-FS — RA-03, MODULE_SYSTEM §3.6.1 그대로) **내보낸 빌드**에서 원문이 없으면(`.gd` 대신 `.gdc` + 내보내기 `.remap`) 런타임 S-4를
##      건너뛰고 CI 보증(C0b·C5 FULL)에 기댄다 — 원문이 있으면 검사한다. 원본 트리에서 원문이 없으면 거부(source_unreadable)
##   ⑤ 그 뒤에만 load() → GDScript · is_abstract() == false · can_instantiate() · get_base_script() 사슬에 rules.hook_bases[종류] 경로(S-5·S-6 —
##      내보낸 빌드도 그대로)
##   ⑥ new() → ModuleScriptHook이고 get_hook_kind() == expected_hook
## 내보낸 빌드 판별 = res://project.godot 없음(PCK에는 project.binary 만 — 실측). ⑤·⑥(멤버 초기화식이 도는 new() 포함)은 HookHost가
## 시간·오류 계측(_guard) 안에서 부른다(RA-02).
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
const FAIL_REMAPPED: StringName = &"remapped"
const FAIL_NO_SOURCE: StringName = &"source_unreadable"
const PROJECT_FILE: String = "res://project.godot"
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
var _ci_trusted_paths: PackedStringArray = PackedStringArray()   # 내보낸 빌드에서 원문이 없어 런타임 S-4를 건너뛴 경로(RA-03)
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


## 내보낸 빌드에서 원문 없이(CI 보증) 로드한 경로 — 원본 트리에서는 늘 비어 있다
func get_ci_trusted_paths() -> PackedStringArray:
	return _ci_trusted_paths.duplicate()


## 내보낸 빌드(PCK)인가 — res://project.godot 가 없다(원본 트리·편집기·CI는 있다). OS.has_feature 는 계층 규칙상 platform 밖에서 쓰지 않는다
static func is_exported_build() -> bool:
	return not FileAccess.file_exists(PROJECT_FILE)


## 원문 정책(P4-FS — RA-03, MODULE_SYSTEM §3.6.1): &"scan" = 원문을 S-4로 검사 · &"ci_trusted" = 내보낸 빌드 + 원문 없음 + 내보내기
## remap 있음(런타임 S-4 생략 — CI 보증) · &"reject" = 그 밖(원본 트리에서 원문이 없으면 언제나)
static func source_policy(source_exists: bool, exported_build: bool, exporter_remap: bool) -> StringName:
	if source_exists:
		return &"scan"
	if exported_build and exporter_remap:
		return &"ci_trusted"
	return &"reject"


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
	if ModuleRemapRules.has_hidden_segment(rel):   # 숨김 이름(RA-09 — 공유 한 줄 규칙, `.DS_Store` 파일만 예외 D-088 — 어차피 `.gd`가 아니다)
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
	# ③-1 옆 `.remap`(RA-01): 원본 트리 = 거부 · 내보낸 빌드 = 내보내기 꼴만
	var exported: bool = is_exported_build()
	var remap_path: String = path + ".remap"
	var has_remap: bool = FileAccess.file_exists(remap_path)
	if has_remap:
		var why: String = ModuleRemapRules.problem(path, FileAccess.get_file_as_string(remap_path), exported)
		if not why.is_empty():
			_fail(FAIL_REMAPPED, sid, path, why)
			return null
	# ④ 원문 정책(RA-03 — MODULE_SYSTEM §3.6.1): 있으면 S-4 · 내보낸 빌드에서 없으면 CI 보증 · 그 밖 거부
	match source_policy(FileAccess.file_exists(path), exported, has_remap):
		&"scan":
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
		&"ci_trusted":
			_ci_trusted_paths.append(path)
			if _logger != null:
				_logger.info(LOG_CATEGORY, "exported build: script source not shipped — runtime S-4 skipped (CI guarantee)",
						{"script_id": sid, "path": path})
		_:
			_fail(FAIL_NO_SOURCE, sid, path, "script source not found")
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
