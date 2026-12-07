class_name RunReport
extends RefCounted
## 실행 한 번의 결과(DATA_MODEL §10.8). ExecutionController가 만든다(P3-E). to_dict/from_dict = P3 척추(단계 1).
## `exploration`·`started_by = instant` = DATA_MODEL v0.7.4(Queen D-056 C-3).

const ENDED_BY: Array[StringName] = [&"finished", &"failed", &"stopped", &"goals_met"]
const MODES: Array[StringName] = [&"run", &"step", &"mixed"]
const STARTED_BY: Array[StringName] = [&"run", &"step", &"restart", &"instant"]
const TRACE_MAX: int = 2000                # 실행 기록 상한(LIM-2) — 넘으면 앞을 버리고 trace_truncated

var generation: int = 0
var ended_by: StringName = &""            # &"finished" | &"failed" | &"stopped" | &"goals_met"
var failure: FailureInfo = null
var warnings: Array[FailureInfo] = []
var blocks_used: int = 0
var commands_executed: int = 0
var steps_executed: int = 0
var trace: Array[TraceEntry] = []
var trace_truncated: bool = false
var goal_status: Array = []               # [{goal_index, type, satisfied, current, required}] — GoalStatus.to_dict() 꼴
var final_snapshot: BoardSnapshot = null
var duration_ms: int = 0
var mode: StringName = &"run"             # &"run" | &"step" | &"mixed"
var started_by: StringName = &"run"       # &"run" | &"step" | &"restart" | &"instant"
var exploration: bool = false             # 즉시 실행 보고서면 true — 평가·attempts·runs_total에 쓰지 않는다(ARCHITECTURE ST-2)


func to_dict() -> Dictionary:
	var ws: Array = []
	for w: FailureInfo in warnings:
		ws.append(w.to_dict())
	var tr: Array = []
	for t: TraceEntry in trace:
		tr.append(t.to_dict())
	var d: Dictionary = {"generation": generation, "ended_by": String(ended_by), "warnings": ws, "blocks_used": blocks_used,
			"commands_executed": commands_executed, "steps_executed": steps_executed, "trace": tr,
			"trace_truncated": trace_truncated, "goal_status": MsgCodec.to_json_value(goal_status), "duration_ms": duration_ms,
			"mode": String(mode), "started_by": String(started_by), "exploration": exploration}
	if failure != null:
		d["failure"] = failure.to_dict()
	if final_snapshot != null:
		d["final_snapshot"] = final_snapshot.to_dict()
	return d


static func from_dict(d: Dictionary) -> Result:
	var eb: String = MsgCodec.get_str(d, "ended_by")
	var md: String = MsgCodec.get_str(d, "mode", "run")
	var sb: String = MsgCodec.get_str(d, "started_by", "run")
	if not ENDED_BY.has(StringName(eb)) or not MODES.has(StringName(md)) or not STARTED_BY.has(StringName(sb)):
		return Result.failure_code(&"bad_value", "RunReport ended_by/mode/started_by out of range", "",
				{"ended_by": eb, "mode": md, "started_by": sb})
	var r := RunReport.new()
	r.generation = MsgCodec.get_int(d, "generation")
	r.ended_by = StringName(eb)
	r.mode = StringName(md)
	r.started_by = StringName(sb)
	r.exploration = MsgCodec.get_bool(d, "exploration")
	r.blocks_used = MsgCodec.get_int(d, "blocks_used")
	r.commands_executed = MsgCodec.get_int(d, "commands_executed")
	r.steps_executed = MsgCodec.get_int(d, "steps_executed")
	r.trace_truncated = MsgCodec.get_bool(d, "trace_truncated")
	r.duration_ms = MsgCodec.get_int(d, "duration_ms")
	var gs: Variant = d.get("goal_status", [])
	r.goal_status = MsgCodec.from_json_value(gs) if typeof(gs) == TYPE_ARRAY else []
	var fv: Variant = d.get("failure", null)
	if typeof(fv) == TYPE_DICTIONARY:
		var fr: Result = FailureInfo.from_dict(fv)
		if not fr.ok:
			return fr
		r.failure = fr.value
	for item: Variant in (d.get("warnings", []) as Array if typeof(d.get("warnings", null)) == TYPE_ARRAY else []):
		var wr: Result = FailureInfo.from_dict(item if typeof(item) == TYPE_DICTIONARY else {})
		if not wr.ok:
			return wr
		r.warnings.append(wr.value)
	for item: Variant in (d.get("trace", []) as Array if typeof(d.get("trace", null)) == TYPE_ARRAY else []):
		var tr: Result = TraceEntry.from_dict(item if typeof(item) == TYPE_DICTIONARY else {})
		if not tr.ok:
			return tr
		r.trace.append(tr.value)
	var sv: Variant = d.get("final_snapshot", null)
	if typeof(sv) == TYPE_DICTIONARY:
		var sr: Result = BoardSnapshot.from_dict(sv)
		if not sr.ok:
			return sr
		r.final_snapshot = sr.value
	return Result.success(r)
