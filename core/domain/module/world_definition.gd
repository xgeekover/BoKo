class_name WorldDefinition
extends RefCounted
## [시그니처 골격 — 구현 P1-D] `boko.world`(DATA_MODEL §8). ModuleRecord·RegisteredWorld 필드 타입이라 먼저 둔다.


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "WorldDefinition.from_dict is not implemented yet")


func to_dict() -> Dictionary:
	return {}
