class_name MechanicRegistry
extends RefCounted
## [P1 스텁 — 의미는 P3, ARCHITECTURE §13.0 "P1은 빈 레지스트리"] 타일·오브젝트 규칙 표(DATA_MODEL §6, 18종).
## 공개 API = CODING_ENGINE v0.4.1 §8.2(Queen D-057 CR-17 — BlockRegistry와 같은 꼴). 구현 P3-B(단계 2).

var _frozen: bool = false


## boko.mechanics 전체 — 하나라도 실패하면 아무것도 등록하지 않는다(전부 아니면 전무)
func register_catalog(_catalog: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "MechanicRegistry.register_catalog is implemented in Phase 3")


func register(_def: MechanicDefinition) -> Result:
	return Result.failure_code(&"not_implemented", "MechanicRegistry.register is implemented in Phase 3")


func freeze() -> void:
	_frozen = true


func is_frozen() -> bool:
	return _frozen


func has_mechanic(_mechanic_id: StringName) -> bool:
	return false


## 없으면 null
func get_mechanic(_mechanic_id: StringName) -> MechanicDefinition:
	return null


func get_tiles() -> Array[MechanicDefinition]:
	return []


func get_entities() -> Array[MechanicDefinition]:
	return []


## DATA_MODEL §6.1 default_legend(글자 → tile id)
func get_default_legend() -> Dictionary:
	return {}
