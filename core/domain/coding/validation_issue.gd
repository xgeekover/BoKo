class_name ValidationIssue
extends RefCounted
## [P1 스텁 — 실제 구현 P3] 프로그램 검증 결과(DATA_MODEL §10.7). ExecutionController.prepare() 시그니처에 나온다.

var severity: StringName = &"error"       # &"error" | &"warning"
var code: StringName = &""
var node_id: String = ""
var slot: String = ""
var block_id: String = ""
var message_key: String = ""
var message_args: Dictionary = {}


func to_dict() -> Dictionary:
	return {}   # P3
