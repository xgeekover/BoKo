class_name ModuleManifest
extends RefCounted
## [시그니처 골격 — 구현 P1-D] `boko.manifest`(DATA_MODEL §9). ModuleRecord·RegisteredWorld 필드 타입이라 먼저 둔다.


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "ModuleManifest.from_dict is not implemented yet")


func to_dict() -> Dictionary:
	return {}
