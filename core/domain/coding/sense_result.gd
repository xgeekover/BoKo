class_name SenseResult
extends RefCounted
## [P1 스텁 — 실제 구현 P3] 감지 결과(DATA_MODEL §10.2). ProgramWorldPort.sense()의 반환 타입.

var sensor: StringName = &""              # &"blocked" | &"item" | &"goal"
var value: bool = false
var checked_cell: Variant = null          # Vector2i 또는 null
var reason: StringName = &""
var entity_id: String = ""                # 없으면 ""
var tick: int = 0


func to_dict() -> Dictionary:
	return {}   # P3
