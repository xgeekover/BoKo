class_name HintDefinition
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] 힌트 한 단계(DATA_MODEL §7.8). StageSession.request_hint()의 값.


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "HintDefinition.from_dict is implemented in Phase 3")


func to_dict() -> Dictionary:
	return {}
