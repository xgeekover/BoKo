extends Node
## [AUTO-P4-01 — class_name 없음] 실행 하나를 맡는 노드(p4_main.gd가 셸 Main 옆에 붙인다 — process_mode ALWAYS).
## 사용자 인수(`--` 뒤): --out=<절대 폴더>(필수) · --plan=<대본, 기본 p3_shell> · --fault=<고장> · --fault-step=<걸음 id>.
## 끝: meta.json + 표준 출력 마지막 줄 `AUTO_P4_01 RESULT: DONE|FAILED plan=… steps=<n>/<m> findings=<k> fault=<f>` → 종료 코드 0 | 1.

const P4Flow = preload("res://tools/development/auto_playcheck/p4_flow.gd")
const P4Plans = preload("res://tools/development/auto_playcheck/p4_plans.gd")

var flow := P4Flow.new()
var _args: Dictionary = {}


func configure(game_main: Node, user_args: PackedStringArray) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_args = parse_args(user_args)
	flow.main = game_main
	flow.fault = String(_args.get("fault", ""))
	flow.fault_step = String(_args.get("fault-step", ""))
	if is_inside_tree():
		_ready()


func _ready() -> void:
	if flow.tree != null or flow.main == null:
		return
	flow.tree = get_tree()
	_run.call_deferred()


static func parse_args(user_args: PackedStringArray) -> Dictionary:
	var out: Dictionary = {"plan": "p3_shell", "fault": "", "fault-step": "", "out": ""}
	for a: String in user_args:
		if a.begins_with("--") and a.contains("="):
			out[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	return out


func _run() -> void:
	var out_dir: String = String(_args.get("out", ""))
	var plan_name: String = String(_args.get("plan", "p3_shell"))
	if out_dir == "" or not flow.rec.open(out_dir):
		print("AUTO_P4_01 RESULT: FAILED plan=%s reason=no_out_dir" % plan_name)
		get_tree().quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("shots"))
	var steps: Array = P4Plans.plan(plan_name)
	if not P4Flow.FAULTS.has(flow.fault) or steps.is_empty():
		flow.rec.event({"type": "fatal", "reason": "bad_args", "plan": plan_name, "fault": flow.fault})
		flow.rec.close()
		print("AUTO_P4_01 RESULT: FAILED plan=%s reason=bad_args fault=%s" % [plan_name, flow.fault])
		get_tree().quit(2)
		return
	var started: int = Time.get_ticks_msec()
	flow.rec.event({"type": "start", "plan": plan_name, "fault": flow.fault, "steps": steps.size()})
	var ok: bool = await flow.run_plan(steps)
	var meta: Dictionary = flow.meta()
	meta["plan"] = plan_name
	meta["steps_total"] = steps.size()
	meta["ok"] = ok
	meta["wall_ms"] = Time.get_ticks_msec() - started
	flow.rec.write_json("meta.json", meta)
	flow.rec.event({"type": "end", "ok": ok, "wall_ms": meta["wall_ms"]})
	flow.rec.close()
	print("AUTO_P4_01 RESULT: %s plan=%s steps=%d/%d findings=%d fault=%s" % ["DONE" if ok and flow.findings.is_empty() else "FAILED",
			plan_name, flow.steps_done, steps.size(), flow.findings.size(), flow.fault if flow.fault != "" else "none"])
	get_tree().quit(0 if ok and flow.findings.is_empty() else 1)
