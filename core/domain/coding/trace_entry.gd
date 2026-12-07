class_name TraceEntry
extends RefCounted
## 실행 순서 기록 한 줄(DATA_MODEL §10.8 TraceEntry, CODING_ENGINE §9.2 — 필수 4 + 선택 11). to_dict/from_dict = P3 척추.
## 선택 필드는 값이 있을 때만 나온다: visible_index > 0 · 글자 필드 비지 않음 · value ≠ null · iteration > 0(이면 iteration_total 함께 —
## 모르면 −1) · unit_count > 0(이면 unit_index 함께) · call_stack 비지 않음. sense_value도 null이면 뺀다(§10 null 규칙).

var seq: int = 0
var node_id: String = ""
var kind: StringName = &""             # &"enter" | &"command" | &"sense"
var sense_value: Variant = null        # kind = sense일 때 bool, 그 밖 null
# --- 선택 ---
var visible_index: int = 0             # 0 = 없음(1부터)
var statement_id: String = ""
var phase: StringName = &""            # &"stmt" | &"loop_head" | &"unit" | &"expr"
var value: Variant = null              # int | bool
var branch: StringName = &""           # &"then" | &"else" | &"none" | &"enter" | &"exit"
var iteration: int = 0
var iteration_total: int = 0
var unit_index: int = 0
var unit_count: int = 0
var call_stack: PackedStringArray = PackedStringArray()
var outcome: StringName = &""          # &"ok" | &"blocked" | &"failed"


func to_dict() -> Dictionary:
	var d: Dictionary = {"seq": seq, "node_id": node_id, "kind": String(kind)}
	if sense_value != null:
		d["sense_value"] = sense_value
	if visible_index > 0:
		d["visible_index"] = visible_index
	if not statement_id.is_empty():
		d["statement_id"] = statement_id
	if phase != &"":
		d["phase"] = String(phase)
	if value != null:
		d["value"] = MsgCodec.to_json_value(value)
	if branch != &"":
		d["branch"] = String(branch)
	if iteration > 0:
		d["iteration"] = iteration
		d["iteration_total"] = iteration_total
	if unit_count > 0:
		d["unit_index"] = unit_index
		d["unit_count"] = unit_count
	if not call_stack.is_empty():
		d["call_stack"] = MsgCodec.to_json_value(call_stack)
	if outcome != &"":
		d["outcome"] = String(outcome)
	return d


static func from_dict(d: Dictionary) -> Result:
	var k: String = MsgCodec.get_str(d, "kind")
	if k != "enter" and k != "command" and k != "sense":
		return Result.failure_code(&"bad_value", "TraceEntry.kind must be enter/command/sense", "", {"field": "kind", "value": k})
	var t := TraceEntry.new()
	t.seq = MsgCodec.get_int(d, "seq")
	t.node_id = MsgCodec.get_str(d, "node_id")
	t.kind = StringName(k)
	var sv: Variant = d.get("sense_value", null)
	t.sense_value = sv if typeof(sv) == TYPE_BOOL else null
	t.visible_index = MsgCodec.get_int(d, "visible_index")
	t.statement_id = MsgCodec.get_str(d, "statement_id")
	t.phase = StringName(MsgCodec.get_str(d, "phase"))
	t.value = MsgCodec.from_json_value(d.get("value", null))
	t.branch = StringName(MsgCodec.get_str(d, "branch"))
	t.iteration = MsgCodec.get_int(d, "iteration")
	t.iteration_total = MsgCodec.get_int(d, "iteration_total")
	t.unit_index = MsgCodec.get_int(d, "unit_index")
	t.unit_count = MsgCodec.get_int(d, "unit_count")
	t.call_stack = MsgCodec.get_str_array(d, "call_stack")
	t.outcome = StringName(MsgCodec.get_str(d, "outcome"))
	return Result.success(t)
