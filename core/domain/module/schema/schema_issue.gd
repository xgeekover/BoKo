class_name SchemaIssue
extends RefCounted
## 스키마·의존성 검사 문제 하나 — domain 값 객체(MODULE_SYSTEM §3.4 코드 이름 그대로).
## domain은 application의 ModuleIssue를 모른다(ARCHITECTURE §2.3) → ModuleValidator·ModuleService가 파일 이름을 붙여
## ModuleIssue로 옮긴다(PHASE1_NOTES_D N-D02).

var severity: StringName = &"error"   # &"error" | &"warning"
var code: StringName = &""            # MODULE_SYSTEM §3.4 표의 이름(예: &"MANIFEST_MISSING_FIELD")
var json_path: String = "$"
var line: int = 0                     # 1부터, 모르면 0
var message: String = ""              # 개발자용 영어
var details: Dictionary = {}


static func error(p_code: StringName, p_json_path: String, p_message: String, p_details: Dictionary = {}) -> SchemaIssue:
	return _make(&"error", p_code, p_json_path, p_message, p_details)


static func warning(p_code: StringName, p_json_path: String, p_message: String, p_details: Dictionary = {}) -> SchemaIssue:
	return _make(&"warning", p_code, p_json_path, p_message, p_details)


static func _make(p_severity: StringName, p_code: StringName, p_json_path: String, p_message: String,
		p_details: Dictionary) -> SchemaIssue:
	var i := SchemaIssue.new()
	i.severity = p_severity
	i.code = p_code
	i.json_path = p_json_path
	i.message = p_message
	i.details = p_details.duplicate(true)
	return i


func is_error() -> bool:
	return severity == &"error"


## from_dict()의 Result로 옮길 때 쓴다(args = json_path·severity·details).
func to_boko_error() -> BokoError:
	return BokoError.make(code, message, "", {"json_path": json_path, "severity": String(severity), "line": line,
			"details": details.duplicate(true)})


static func count_errors(issues: Array[SchemaIssue]) -> int:
	var n: int = 0
	for issue: SchemaIssue in issues:
		if issue.is_error():
			n += 1
	return n


## parse(d, issues) 꼴을 DATA_MODEL §14의 from_dict() -> Result 꼴로 바꾼다:
## 오류가 있으면 failure(첫 오류) + 나머지 문제를 경고 목록에, 없으면 success(value) + 경고.
static func to_result(value: Variant, issues: Array[SchemaIssue]) -> Result:
	var first: SchemaIssue = null
	for issue: SchemaIssue in issues:
		if issue.is_error():
			first = issue
			break
	var r: Result
	if first != null or value == null:
		r = Result.failure(first.to_boko_error() if first != null else BokoError.make(&"internal_error", "parse returned null"))
	else:
		r = Result.success(value)
	for issue: SchemaIssue in issues:
		if issue != first:
			r.add_warning(issue.to_boko_error())
	return r
