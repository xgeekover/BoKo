class_name LexIssue
extends RefCounted
## StrictJsonScanner 문제 하나(MODULE_SYSTEM §3.5.3). json_path는 P1-D 보충(N-D03) — ModuleIssue.json_path로 그대로 옮긴다.
var code: StringName = &""    # &"JSON_DUPLICATE_KEY" | &"JSON_TRAILING_COMMA" | &"JSON_NONSTANDARD_NUMBER" | &"JSON_DEPTH_EXCEEDED"
var offset: int = 0           # 바이트 위치
var line: int = 0             # 1부터
var first_line: int = 0       # 중복 키의 첫 위치(그 밖에는 0)
var detail: String = ""       # 키·문자·숫자 글자
var json_path: String = "$"


static func make(p_code: StringName, p_offset: int, p_line: int, p_detail: String, p_json_path: String,
		p_first_line: int = 0) -> LexIssue:
	var i := LexIssue.new()
	i.code = p_code
	i.offset = p_offset
	i.line = p_line
	i.detail = p_detail
	i.json_path = p_json_path
	i.first_line = p_first_line
	return i
