class_name StageResult
extends RefCounted
## [P1 스텁 — 실제 구현 P3(Queen D-056 C-6 — StageEvaluator와 함께, 구현 P3-B. 별 계산 StarRater = P4), ARCHITECTURE §13.0]
## 평가 결과(DATA_MODEL §10.9 — StageEvaluator·StarRater).

var stage_id: StringName = &""
var attempt_id: String = ""
var success: bool = false
var stars: int = 0
var blocks_used: int = 0
var commands_executed: int = 0
var steps_executed: int = 0
var attempt_index: int = 0
var hints_used_max_level: int = 0
var step_mode_used: bool = false
var fixed_after_failure: bool = false
var coins_collected: PackedStringArray = PackedStringArray()
var failure_code: StringName = &""
var goal_status: Array = []


func to_dict() -> Dictionary:
	return {}   # P3(P3-B)
