class_name ModuleScriptRules
extends RefCounted
## [P4 단계 0 스텁 — from_dict 구현 = 단계 1 P4-S(값 = core/data/modules/module_script_rules.json — MODULE_SYSTEM §6.4·§3.6.2a)]
## 모듈 스크립트·씬 규칙 값 객체(DATA_MODEL §14 — `boko.module_script_rules`). ScriptSourceScanner·SceneTextScanner·ModuleValidator·
## ModuleScriptLoader·GodotModuleProbe가 같은 값을 읽는다(MODULE_SYSTEM AP-1). 읽기는 CoreDataLoader(infrastructure) → from_dict.

var hook_bases: Dictionary = {}                                   # 훅 종류(StringName) → 기반 스크립트 경로(res://presentation/module_hooks/hooks/…)
var allowed_identifiers: PackedStringArray = PackedStringArray()  # S-4 허용 식별자(ARCHITECTURE §5.12.3)
var forbidden_keywords: PackedStringArray = PackedStringArray()
var limits: Dictionary = {}                                       # {max_for_nesting, max_range_constant, allow_recursion}
var scene_rules: Dictionary = {}                                  # 선택 키 — 모듈 씬 허용 목록(MODULE_SYSTEM §3.6.2a). 없으면 {}


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "ModuleScriptRules.from_dict is implemented in Phase 4 step 1")


func to_dict() -> Dictionary:
	return {}
