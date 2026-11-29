class_name BoardSnapshot
extends RefCounted
## [P1 스텁 — 실제 구현 P3] 보드 상태 사진(DATA_MODEL §10.5). ProgramWorldPort·CommandPresenterPort 시그니처에 나온다.
## 완전성 계약: 다음 동작을 정하는 보드 상태를 빠짐없이 담는다(AR3-020).

var actor: Dictionary = {}       # cell, h, facing, inventory, resources
var entities: Array = []         # [{id, type, cell, state, collected, received}]
var tick: int = 0


func to_dict() -> Dictionary:
	return {}   # P3
