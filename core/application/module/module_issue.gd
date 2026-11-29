class_name ModuleIssue
extends RefCounted
## 모듈 검증 문제 하나(MODULE_SYSTEM §5.1, DATA_MODEL §13·§14). [P1 실제 — 값 객체. P1-A가 두고 P1-D가 이어받는다]
var severity: StringName = &"error"   # &"error" | &"warning"
var code: StringName = &""            # MODULE_SYSTEM §3.4
var file: String = ""                 # 모듈 루트 기준, 모듈 수준 문제는 ""
var json_path: String = "$"           # "$..." 또는 "$"
var line: int = 0                     # 1부터, 모르면 0 (보고 JSON에는 null)
var message: String = ""              # 개발자용 영어
var details: Dictionary = {}          # 기계용 값 (DMP-2)
var phase: StringName = &"boot"


static func error(code: StringName, file: String, json_path: String, message: String, details: Dictionary = {}) -> ModuleIssue:
	return _make(&"error", code, file, json_path, message, details)


static func warning(code: StringName, file: String, json_path: String, message: String, details: Dictionary = {}) -> ModuleIssue:
	return _make(&"warning", code, file, json_path, message, details)


static func _make(p_severity: StringName, p_code: StringName, p_file: String, p_json_path: String, p_message: String,
		p_details: Dictionary) -> ModuleIssue:
	var i := ModuleIssue.new()
	i.severity = p_severity
	i.code = p_code
	i.file = p_file
	i.json_path = p_json_path
	i.message = p_message
	i.details = p_details.duplicate(true)
	return i


func is_error() -> bool:
	return severity == &"error"


## DATA_MODEL §13 보고 항목 꼴. line 0 = null.
func to_dict() -> Dictionary:
	var d: Dictionary = {
		"severity": String(severity),
		"code": String(code),
		"file": file,
		"json_path": json_path,
		"line": null,
		"message": message,
		"details": details.duplicate(true),
		"phase": String(phase),
	}
	if line > 0:
		d["line"] = line
	return d
