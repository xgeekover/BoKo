class_name ModuleScriptRules
extends RefCounted
## 모듈 스크립트·씬 규칙 값 객체(`boko.module_script_rules` — DATA_MODEL §14 domain/common, 값 = MODULE_SYSTEM §6.4·ARCHITECTURE §5.12.3).
## ScriptSourceScanner·SceneTextScanner·ModuleValidator·ModuleScriptLoader·GodotModuleProbe가 같은 값을 읽는다(MODULE_SYSTEM AP-1).
## 읽기는 CoreDataLoader(조립 루트) → from_dict. P4 단계 1(P4-S 척추) = from_dict·to_dict 실제. `scene_rules`(선택 키 — §3.6.2a)는
## 지금 파일에 없다(N-S11 — P4-K가 pre_import_check.py 내장 기본값과 같은 값으로 채운다). 있으면 원본 사전 그대로 담는다(검증 = P4-K).

const FORMAT: String = "boko.module_script_rules"
## hook_bases에 반드시 있어야 하는 훅 종류(ARCHITECTURE §5.12.1 get_hook_kind 값)
const HOOK_KINDS: Array[StringName] = [&"hub_presentation", &"cutscene", &"npc_dialogue"]
const LIMIT_INT_KEYS: Array[String] = ["max_for_nesting", "max_range_constant"]

var hook_bases: Dictionary = {}                                   # StringName 훅 종류 → 기반 스크립트 경로(res://presentation/module_hooks/hooks/…)
var allowed_identifiers: PackedStringArray = PackedStringArray()  # S-4 허용 식별자(ARCHITECTURE §5.12.3)
var forbidden_keywords: PackedStringArray = PackedStringArray()
var limits: Dictionary = {}                                       # {max_for_nesting: int, max_range_constant: int, allow_recursion: bool}
var scene_rules: Dictionary = {}                                  # 선택 키 — 모듈 씬 허용 목록(MODULE_SYSTEM §3.6.2a). 없으면 {}


## 실패 code: &"script_rules_bad_format" | &"script_rules_bad_schema" | &"script_rules_bad_value"(args.field)
static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure(BokoError.make(&"script_rules_bad_format", "format must be \"boko.module_script_rules\""))
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure(BokoError.make(&"script_rules_bad_schema", "unsupported schema_version"))
	var r := ModuleScriptRules.new()
	var hb_v: Variant = d.get("hook_bases", null)
	if typeof(hb_v) != TYPE_DICTIONARY:
		return _bad("hook_bases", "must be an object")
	var hb: Dictionary = hb_v
	for kind: StringName in HOOK_KINDS:
		var path_v: Variant = hb.get(String(kind), null)
		if typeof(path_v) != TYPE_STRING or not (path_v as String).begins_with("res://") or not (path_v as String).ends_with(".gd"):
			return _bad("hook_bases", "%s must be a res:// .gd path" % String(kind))
		r.hook_bases[kind] = String(path_v)
	if hb.size() != HOOK_KINDS.size():
		return _bad("hook_bases", "only the three hook kinds are allowed")
	var ai: Variant = _names(d.get("allowed_identifiers", null))
	if ai == null:
		return _bad("allowed_identifiers", "must be an array of unique non-empty strings")
	r.allowed_identifiers = ai
	var fk: Variant = _names(d.get("forbidden_keywords", null))
	if fk == null:
		return _bad("forbidden_keywords", "must be an array of unique non-empty strings")
	r.forbidden_keywords = fk
	var lim_v: Variant = d.get("limits", null)
	if typeof(lim_v) != TYPE_DICTIONARY:
		return _bad("limits", "must be an object")
	var lim: Dictionary = lim_v
	for key: String in LIMIT_INT_KEYS:
		if not Ids.is_json_int(lim.get(key, null)) or Ids.to_json_int(lim[key]) < 0:
			return _bad("limits", "%s must be an integer >= 0" % key)
		r.limits[key] = Ids.to_json_int(lim[key])
	if typeof(lim.get("allow_recursion", null)) != TYPE_BOOL:
		return _bad("limits", "allow_recursion must be a bool")
	r.limits["allow_recursion"] = bool(lim["allow_recursion"])
	var sr_v: Variant = d.get("scene_rules", null)
	if sr_v != null:
		if typeof(sr_v) != TYPE_DICTIONARY:
			return _bad("scene_rules", "must be an object when present")
		r.scene_rules = (sr_v as Dictionary).duplicate(true)
	return Result.success(r)


func to_dict() -> Dictionary:
	var hb: Dictionary = {}
	for kind: StringName in HOOK_KINDS:
		hb[String(kind)] = hook_bases.get(kind, "")
	var d: Dictionary = {
		"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT), "hook_bases": hb,
		"allowed_identifiers": Array(allowed_identifiers), "forbidden_keywords": Array(forbidden_keywords),
		"limits": limits.duplicate(true),
	}
	if not scene_rules.is_empty():
		d["scene_rules"] = scene_rules.duplicate(true)
	return d


## 공개 보조(정본에 없는 이름 — 단계 1 기록 요청): 훅 종류 → 기반 스크립트 경로(S-5 상속 사슬 비교). 모르는 종류 = ""
func hook_base_path(kind: StringName) -> String:
	return String(hook_bases.get(kind, ""))


## 공개 보조: S-4 허용 식별자인가
func is_allowed_identifier(identifier: String) -> bool:
	return allowed_identifiers.has(identifier)


static func _names(v: Variant) -> Variant:
	if typeof(v) != TYPE_ARRAY:
		return null
	var out := PackedStringArray()
	for item: Variant in (v as Array):
		if typeof(item) != TYPE_STRING or (item as String).is_empty() or out.has(item):
			return null
		out.append(item)
	return out


static func _bad(field: String, message: String) -> Result:
	return Result.failure(BokoError.make(&"script_rules_bad_value", "%s %s" % [field, message], "", {"field": field}))
