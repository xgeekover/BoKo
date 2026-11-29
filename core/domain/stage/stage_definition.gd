class_name StageDefinition
extends RefCounted
## [P1 스텁, ARCHITECTURE §13.0] 스테이지 정의(`boko.stage`, DATA_MODEL §7).
## P1에서 실제가 될 부분(필드·from_dict — 스테이지 카드·잠금 판정용)은 P1-D가 채운다. 나머지 의미는 P3·P4.


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "StageDefinition.from_dict is not implemented yet")


func to_dict() -> Dictionary:
	return {}
