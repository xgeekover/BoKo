class_name Command
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0 규칙] 인터프리터가 내보내는 단위 동작 요청(DATA_MODEL §10.1).
## ProgramWorldPort(§5.2) 시그니처에 나오므로 P1에 타입만 둔다. 필드 = DATA_MODEL §10.1.

var seq: int = 0                          # 실행 세션 안 명령 순번(1부터)
var command: StringName = &""             # &"move" | &"turn" | &"jump" | &"interact" | &"wait"
var args: Dictionary = {}                 # move: {direction}, turn: {turn}, 그 밖 {}
var node_id: String = ""
var unit_index: int = 0
var unit_count: int = 0
var call_stack: PackedStringArray = PackedStringArray()
var generation: int = 0


func to_dict() -> Dictionary:
	return {}   # P3 (DATA_MODEL §10.1 형식)
