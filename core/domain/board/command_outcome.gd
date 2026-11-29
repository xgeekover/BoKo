class_name CommandOutcome
extends RefCounted
## [P1 스텁 — 실제 구현 P3] ProgramWorldPort.apply_command()의 반환(DATA_MODEL §10.4).

var status: StringName = &"ok"   # &"ok" | &"blocked" | &"failed"
var events: Array[SimulationEvent] = []
var failure: FailureInfo = null
var warning: FailureInfo = null


func to_dict() -> Dictionary:
	return {}   # P3
