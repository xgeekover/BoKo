class_name ExecutionLimits
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] 실행 한도(DATA_MODEL §7.11). 위치 정본 DATA_MODEL §14(domain/coding).


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "ExecutionLimits.from_dict is implemented in Phase 3")


func to_dict() -> Dictionary:
	return {}   # P3
