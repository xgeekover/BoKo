class_name TraceEntry
extends RefCounted
## [P3 단계 0 스텁 — 필드만. to_dict/from_dict 구현 = P3 단계 1(척추)] 실행 순서 기록 한 줄(DATA_MODEL §10.8 TraceEntry,
## CODING_ENGINE §9.2 — 필수 4 + 선택 11). 선택 필드는 값이 있을 때만 to_dict()에 나온다(정수 기본값은 "없음" 표시).

var seq: int = 0
var node_id: String = ""
var kind: StringName = &""             # &"enter" | &"command" | &"sense"
var sense_value: Variant = null        # kind = sense일 때 bool, 그 밖 null
# --- 선택 ---
var visible_index: int = 0             # 0 = 없음(1부터)
var statement_id: String = ""
var phase: StringName = &""            # &"stmt" | &"loop_head" | &"unit" | &"expr"
var value: Variant = null              # int | bool
var branch: StringName = &""           # &"then" | &"else" | &"none" | &"enter" | &"exit"
var iteration: int = 0
var iteration_total: int = 0
var unit_index: int = 0
var unit_count: int = 0
var call_stack: PackedStringArray = PackedStringArray()
var outcome: StringName = &""          # &"ok" | &"blocked" | &"failed"


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "TraceEntry.from_dict is implemented in Phase 3")


func to_dict() -> Dictionary:
	return {}   # P3 단계 1
