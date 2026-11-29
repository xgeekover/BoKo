class_name ModuleLoadReport
extends RefCounted
## 모듈 발견·검증 결과(`boko.module_report`, DATA_MODEL §13 · MODULE_SYSTEM §4.1). 만든 순간의 사진(값 객체) — 기록이 바뀌면
## ModuleService가 새 보고를 만든다. 모듈 순서 = 등록 순서(load_order) → 그다음 격리·비활성을 module_id 사전순.
## 문제 순서 = P-6(ModuleRecord.sort_issues), 모듈당 상한 max_issues(넘으면 앞부분만 + issues_truncated).
## 경로는 논리 경로(res://modules/<id>) — OS 절대 경로·사용자 이름을 넣지 않는다(D-011).

const FORMAT: String = "boko.module_report"

var core_version: String = ""
var generated_at: int = 0
var profile: StringName = &"boot"          # &"boot" | &"full"
var mode: StringName = &"set"              # &"single" | &"set"
var sources: Array[Dictionary] = []        # {source_id, root, error|null}
var modules: Array[Dictionary] = []        # DATA_MODEL §13 modules[] 꼴


static func from_records(records: Array[ModuleRecord], p_core_version: SemVer, p_generated_at: int,
		p_sources: Array[Dictionary] = [], p_profile: StringName = &"boot", p_mode: StringName = &"set",
		max_issues: int = 200) -> ModuleLoadReport:
	var rep := ModuleLoadReport.new()
	rep.core_version = str(p_core_version) if p_core_version != null else CoreInfo.CORE_VERSION
	rep.generated_at = p_generated_at
	rep.profile = p_profile
	rep.mode = p_mode
	for s: Dictionary in p_sources:
		rep.sources.append(s.duplicate(true))
	var ordered: Array[ModuleRecord] = records.duplicate()
	ordered.sort_custom(func(a: ModuleRecord, b: ModuleRecord) -> bool:
		var la: bool = a.load_order > 0 and a.is_registered()
		var lb: bool = b.load_order > 0 and b.is_registered()
		if la != lb:
			return la
		if la:
			return a.load_order < b.load_order
		if a.module_id != b.module_id:
			return String(a.module_id) < String(b.module_id)
		return a.root < b.root)
	for r: ModuleRecord in ordered:
		rep.modules.append(_module_entry(r, max_issues))
	return rep


static func _module_entry(r: ModuleRecord, max_issues: int) -> Dictionary:
	r.sort_issues()
	var arr: Array = []
	var limit: int = maxi(max_issues, 0)
	for i: int in range(mini(r.issues.size(), limit)):
		arr.append(r.issues[i].to_dict())
	var version: Variant = null
	if r.manifest != null and r.manifest.module_version != null:
		version = str(r.manifest.module_version)
	var loaded: bool = r.is_registered() and r.load_order > 0
	return {
		"module_id": String(r.module_id),
		"source": String(r.source_id),
		"path": r.root,
		"trust_level": String(r.trust_level),
		"module_version": version,
		"status": String(r.report_status()),
		"load_order": r.load_order if loaded else null,
		"issues_truncated": r.issues.size() > limit,
		"issues": arr,
	}


func module_count() -> int:
	return modules.size()


## status 값(&"loaded" 등)인 모듈 수
func count_status(status: StringName) -> int:
	var n: int = 0
	for m: Dictionary in modules:
		if String(m["status"]) == String(status):
			n += 1
	return n


## 없으면 {}
func get_module(module_id: StringName) -> Dictionary:
	for m: Dictionary in modules:
		if String(m["module_id"]) == String(module_id):
			return m.duplicate(true)
	return {}


## 그 모듈 문제 코드 목록(보고 순서)
func issue_codes(module_id: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	var m: Dictionary = get_module(module_id)
	if m.is_empty():
		return out
	for i: Variant in m["issues"]:
		out.append(String((i as Dictionary)["code"]))
	return out


func to_dict() -> Dictionary:
	var srcs: Array = []
	for s: Dictionary in sources:
		srcs.append(s.duplicate(true))
	var mods: Array = []
	for m: Dictionary in modules:
		mods.append(m.duplicate(true))
	return {
		"format": FORMAT,
		"schema_version": CoreInfo.max_schema(FORMAT),
		"core_version": core_version,
		"generated_at": generated_at,
		"profile": String(profile),
		"mode": String(mode),
		"sources": srcs,
		"modules": mods,
	}
