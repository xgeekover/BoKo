class_name SaveData
extends RefCounted
## [시그니처 골격 — 구현 P1-B] 진행 저장 v1(`boko.save`, DATA_MODEL §12.2·§12.3). SaveManager.get_data()의 반환 타입.


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "SaveData.from_dict is not implemented yet")


func to_dict() -> Dictionary:
	return {}
