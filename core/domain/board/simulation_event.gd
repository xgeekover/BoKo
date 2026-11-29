class_name SimulationEvent
extends RefCounted
## [P1 스텁 — 실제 구현 P3] 명령을 보드에 적용한 결과(DATA_MODEL §10.3 — 16종). CommandPresenterPort.present() 인수.

var seq: int = 0
var type: StringName = &""
var command_seq: int = -1        # 없으면 -1 (DATA_MODEL: int|null)
var node_id: String = ""
var actor_id: String = "boko"
var data: Dictionary = {}        # 종류별 필드(P3에서 정한다)


func to_dict() -> Dictionary:
	return {}   # P3
