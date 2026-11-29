class_name MechanicRegistry
extends RefCounted
## [P1 스텁 — 의미는 P3, ARCHITECTURE §13.0 "P1은 빈 레지스트리"] 타일·오브젝트 규칙 표(DATA_MODEL §6, 18종).
## 공개 API는 Phase 3(CODING_ENGINE §8)에서 정한다. P1은 AppServices 필드 타입으로만 쓴다.

var _frozen: bool = false


func freeze() -> void:
	_frozen = true


func is_frozen() -> bool:
	return _frozen
