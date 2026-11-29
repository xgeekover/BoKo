class_name BlockRegistry
extends RefCounted
## [P1 스텁 — 의미는 P3, ARCHITECTURE §13.0 "P1은 빈 레지스트리"] 블록 정의 레지스트리(CODING_ENGINE §2).
## 시그니처는 CODING_ENGINE §2 중 P1 계약에 필요한 부분만 옮겼다. BlockDefinition·PaletteSpec 관련 메서드는 P3에 더한다.

var _core_version: SemVer = null
var _frozen: bool = false


func _init(core_version: SemVer) -> void:
	_core_version = core_version


## blocks.json 전체(Dictionary). P3 — 전부 아니면 전무.
func register_catalog(_catalog: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "BlockRegistry.register_catalog is implemented in Phase 3")


func freeze() -> void:
	_frozen = true


func is_frozen() -> bool:
	return _frozen


func has_block(_block_id: StringName) -> bool:
	return false
