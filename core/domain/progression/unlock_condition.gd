class_name UnlockCondition
extends RefCounted
## [P1 스텁 — 실제 구현 P4] 잠금 해제 조건 하나(DATA_MODEL §8.4). UnlockStatus.unmet·assumed의 원소.

var type: StringName = &""       # DATA_MODEL §8.4 조건 종류
var params: Dictionary = {}


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "UnlockCondition.from_dict is implemented in Phase 4")


func to_dict() -> Dictionary:
	return {}
