class_name ResolutionPlan
extends RefCounted
## DependencyResolver 결과(MODULE_SYSTEM §5.4). issues의 원소는 domain SchemaIssue(정본은 ModuleIssue — domain이 application
## 타입을 모르므로 ModuleService가 file = "manifest.json"을 붙여 옮긴다, N-D02).
var order: Array[StringName] = []        # 등록 순서(의존 대상 먼저). 상태 ok만
var status: Dictionary = {}              # module_id → &"ok" | &"quarantined" | &"disabled_dependency"
var issues: Dictionary = {}              # module_id → Array[SchemaIssue] (DEP_*)


func issues_of(module_id: StringName) -> Array[SchemaIssue]:
	var out: Array[SchemaIssue] = []
	if issues.has(module_id):
		var arr: Array = issues[module_id]
		for i: Variant in arr:
			out.append(i)
	return out


func status_of(module_id: StringName) -> StringName:
	return status.get(module_id, &"")
