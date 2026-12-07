class_name CommandOutcome
extends RefCounted
## ProgramWorldPort.apply_command()의 반환(DATA_MODEL §10.4). to_dict/from_dict = P3 척추(단계 1).

const STATUSES: Array[StringName] = [&"ok", &"blocked", &"failed"]

var status: StringName = &"ok"   # &"ok" | &"blocked" | &"failed"
var events: Array[SimulationEvent] = []
var failure: FailureInfo = null
var warning: FailureInfo = null


func to_dict() -> Dictionary:
	var evs: Array = []
	for e: SimulationEvent in events:
		evs.append(e.to_dict())
	var d: Dictionary = {"status": String(status), "events": evs}
	if failure != null:
		d["failure"] = failure.to_dict()
	if warning != null:
		d["warning"] = warning.to_dict()
	return d


static func from_dict(d: Dictionary) -> Result:
	var st: String = MsgCodec.get_str(d, "status")
	if not STATUSES.has(StringName(st)):
		return Result.failure_code(&"bad_value", "CommandOutcome.status must be ok/blocked/failed", "", {"field": "status", "value": st})
	var o := CommandOutcome.new()
	o.status = StringName(st)
	var evs: Variant = d.get("events", [])
	if typeof(evs) == TYPE_ARRAY:
		for item: Variant in (evs as Array):
			if typeof(item) != TYPE_DICTIONARY:
				return Result.failure_code(&"bad_value", "CommandOutcome.events must hold objects", "", {"field": "events"})
			var r: Result = SimulationEvent.from_dict(item)
			if not r.ok:
				return r
			o.events.append(r.value)
	for key: String in ["failure", "warning"]:
		var fv: Variant = d.get(key, null)
		if typeof(fv) == TYPE_DICTIONARY:
			var fr: Result = FailureInfo.from_dict(fv)
			if not fr.ok:
				return fr
			if key == "failure":
				o.failure = fr.value
			else:
				o.warning = fr.value
	return Result.success(o)
