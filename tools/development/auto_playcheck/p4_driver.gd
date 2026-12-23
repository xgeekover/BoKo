extends Node
## [AUTO-P4-01 — class_name 없음] 실행 하나를 맡는 노드(p4_main.gd가 셸 Main 옆에 붙인다 — process_mode ALWAYS).
## 사용자 인수(`--` 뒤): --out=<절대 폴더>(필수) · --plan=<대본, 기본 p3_shell> · --fault=<고장> · --fault-step=<걸음 id> ·
## (P6-D) --release-worlds=<id,id…>(출시 월드 표 — 런처가 tests/module/content_rules.json에서): 대본이 데이터로 연 월드와 대조해 사건 release_worlds +
##   표에 없는 월드·없는 출시 월드마다 `AUTO_P4_01 WARN …` 줄(판정 아님 — 브리프 §1 "표에 없는 월드 = 경고").
## 끝: meta.json + 표준 출력 마지막 줄 `AUTO_P4_01 RESULT: DONE|FAILED plan=… steps=<n>/<m> findings=<k> fault=<f>` → 종료 코드 0 | 1.
## (P5-RF) **대본 밖 입력 막음**: 이 노드는 루트의 마지막 자식이라 `_input`을 가장 먼저 받는다(SceneTree는 _input을 트리 역순으로 부른다 — GUI·
##   _unhandled_input보다 앞). 대본 표식이 없는 입력(창에 들어온 사람·다른 창의 클릭·키·마우스 움직임)은 먹어서 게임에 닿지 않게 하고
##   p4_flow.on_external_input이 `external_input` 사건으로 남긴다. 앱·창 포커스 알림은 `focus` 사건으로(p4_flow.on_focus). 창 실행 all_worlds
##   1/2 실패(w1_s06_run ⑥ — 포커스가 나갔다 들어오며 들어온 입력이 보상 모달을 닫음, 메모 PHASE5_NOTES_RF)의 대책.

const P4Flow = preload("res://tools/development/auto_playcheck/p4_flow.gd")
const P4Plans = preload("res://tools/development/auto_playcheck/p4_plans.gd")
const P4Worlds = preload("res://tools/development/auto_playcheck/p4_worlds.gd")

var flow := P4Flow.new()
var finish: Callable = Callable()   # 끝내는 길을 바꿀 때만(릴리스 흐름 점검 — 창 닫기와 같은 길로). 비어 있으면 앱을 바로 끝낸다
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


## (P5-RF) 대본 밖 입력은 먹는다(설정된 뒤부터 — 점검 중 게임에 닿는 입력은 대본 것뿐)
func _input(event: InputEvent) -> void:
	if flow.main != null and flow.on_external_input(event):
		get_viewport().set_input_as_handled()


## (P5-RF) 앱·창 포커스 잃음·되찾음 기록(SceneTree가 앱 알림을, 루트 창이 창 알림을 모든 노드에 퍼뜨린다)
func _notification(what: int) -> void:
	if flow.main != null:
		flow.on_focus(what)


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
	release_check(String(_args.get("release-worlds", "")))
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
	var code: int = 0 if ok and flow.findings.is_empty() else 1
	flow.p6.release()
	if finish.is_valid():
		finish.call(code)
		return
	if code == 0 and plan_name.begins_with("st_"):         # (0.4.0) 껐다 켜는 대본(스튜디오): 창 닫기 단추와 같은 길 — 끝낼 때의 저장 · 잠금 풀기까지 제품 코드로
		get_window().propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
		return
	get_tree().quit(code)


## (P6-D) 출시 월드 표와 데이터 월드 대조(머리 주석) — 판정 아님, 경고만
func release_check(listed_csv: String) -> void:
	if listed_csv == "":
		return
	var listed: PackedStringArray = listed_csv.split(",", false)
	var found := PackedStringArray()
	for w: Dictionary in P4Worlds.worlds():
		found.append(String(w["id"]))
	var unlisted := PackedStringArray()
	for f: String in found:
		if not listed.has(f):
			unlisted.append(f)
			print("AUTO_P4_01 WARN unlisted_world %s (not in release_worlds — warning only)" % f)
	var missing := PackedStringArray()
	for l: String in listed:
		if not found.has(l):
			missing.append(l)
			print("AUTO_P4_01 WARN missing_release_world %s (listed but not found in the module root)" % l)
	flow.rec.event({"type": "release_worlds", "listed": Array(listed), "found": Array(found), "unlisted": Array(unlisted),
		"missing": Array(missing)})
