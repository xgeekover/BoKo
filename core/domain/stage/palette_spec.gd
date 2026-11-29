class_name PaletteSpec
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] 스테이지 팔레트(DATA_MODEL §7.6).


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "PaletteSpec.from_dict is implemented in Phase 3")


func to_dict() -> Dictionary:
	return {}
