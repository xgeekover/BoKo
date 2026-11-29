class_name ModuleDependency
extends RefCounted
## manifest `dependencies[]` 항목(DATA_MODEL §9.2 Dependency, 클래스 위치 §14). 선언 검사(DEP_SELF·DEP_DUPLICATE·DEP_BAD_RANGE)는
## DependencyResolver 1단계가 한다(MODULE_SYSTEM §5.4) — 여기서는 필드 형식만.

const KNOWN_KEYS: Array[String] = ["module_id", "min_version", "max_version_exclusive", "optional"]

var module_id: StringName = &""
var min_version: SemVer = null
var max_version_exclusive: SemVer = null   # null = 상한 없음
var optional: bool = false
var _source: Dictionary = {}


## path = "$.dependencies[i]". 형식 오류가 하나라도 있으면 null.
static func parse(d: Dictionary, path: String, reader: SchemaReader) -> ModuleDependency:
	var before: int = SchemaIssue.count_errors(reader.issues)
	var dep := ModuleDependency.new()
	dep._source = d.duplicate(true)
	var mid: Variant = reader.read_string(d, "module_id", path, true)
	if mid != null:
		if Ids.is_module_id(mid):
			dep.module_id = StringName(mid)
		else:
			reader.bad_value(SchemaReader.key_path(path, "module_id"), "module_id ^[a-z][a-z0-9_]{2,31}$ (not reserved)", mid)
	dep.min_version = _read_semver(d, "min_version", path, reader, true)
	dep.max_version_exclusive = _read_semver(d, "max_version_exclusive", path, reader, false)
	var opt: Variant = reader.read_bool(d, "optional", path, false, false)
	if opt != null:
		dep.optional = opt
	reader.warn_unknown(d, KNOWN_KEYS, path)
	if SchemaIssue.count_errors(reader.issues) > before:
		return null
	return dep


static func _read_semver(d: Dictionary, key: String, path: String, reader: SchemaReader, required: bool) -> SemVer:
	var v: Variant = reader.read_string(d, key, path, required, null, not required)
	if v == null:
		return null
	var s: SemVer = SemVer.parse(v)
	if s == null:
		reader.add_error(&"VERSION_BAD_SEMVER", SchemaReader.key_path(path, key), "\"%s\" is not MAJOR.MINOR.PATCH" % str(v),
				{"value": v})
	return s


static func from_dict(d: Dictionary) -> Result:
	var issues: Array[SchemaIssue] = []
	var dep: ModuleDependency = parse(d, "$", SchemaReader.new("MANIFEST", issues))
	return SchemaIssue.to_result(dep, issues)


func to_dict() -> Dictionary:
	return _source.duplicate(true)
