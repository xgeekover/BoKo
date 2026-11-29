class_name FailureInfo
extends RefCounted
## [P1 스텁 — 실제 구현 P3] 실패·경고 설명 "어디서·왜"(DATA_MODEL §10.6). CommandPresenterPort 시그니처에 나온다.

var code: StringName = &""
var terminal: bool = true
var node_id: String = ""
var command_seq: int = -1
var cell: Variant = null                  # Vector2i 또는 null
var h: int = 0
var facing: StringName = &""              # "N"|"E"|"S"|"W" 또는 &""
var entity_id: String = ""
var message_key: String = ""
var message_args: Dictionary = {}
var hint_key: String = ""
var details: String = ""


func to_dict() -> Dictionary:
	return {}   # P3
