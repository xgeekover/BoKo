class_name RunReport
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] 실행 한 번의 결과(DATA_MODEL §10.8). ExecutionController가 만든다.

var generation: int = 0
var ended_by: StringName = &""            # &"finished" | &"failed" | &"stopped" | &"goals_met"
var failure: FailureInfo = null
var warnings: Array[FailureInfo] = []
var blocks_used: int = 0
var commands_executed: int = 0
var steps_executed: int = 0
var trace: Array = []                     # Array[TraceEntry] — TraceEntry는 P3
var trace_truncated: bool = false
var goal_status: Array = []               # [{goal_index, type, satisfied, current, required}]
var final_snapshot: BoardSnapshot = null
var duration_ms: int = 0
var mode: StringName = &"run"             # &"run" | &"step" | &"mixed"
var started_by: StringName = &"run"       # &"run" | &"step" | &"restart"


func to_dict() -> Dictionary:
	return {}   # P3
