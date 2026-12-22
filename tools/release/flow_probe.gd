extends Node
## 릴리스 흐름 하네스(TEST_PLAN 7.2절 AUTO-P8-01 · 02 — Queen D-178): 출시 앱 **사본** 옆 override.cfg의 `[autoload]`로 붙는 빌드 밖 스크립트(smoke_probe.gd와 같은 길 —
## 출시 바이트는 그대로다). 대본 묶음(run_release_flow.sh가 저장소의 tools/development/auto_playcheck/ · ui_check.gd만 담아 만든 pck)을 읽어, 저장소에서 쓰는 것과
## **같은 대본 노드**(p4_driver.gd)를 실제 게임 옆에 붙인다. 입력은 게임 뷰포트 안으로만 넣는다(운영체제 입력을 흉내 내지 않는다).
## 설정: 같은 override.cfg의 `[boko_flow]` — `pack`(대본 묶음) · `args`(대본 인수 --out · --plan) · `mode` = plan(기본) | resume(같은 HOME으로 다시 켠 뒤: 이어하기가 보이고 ·
##   언어를 바꿨다가 되돌리고 · 이어하기로 들어감) | second(이미 켜진 게임이 있을 때 두 번째 실행 — 부팅 결과만 적고 끝냄). 환경 변수 · 명령줄을 읽지 않는 까닭 = 계층 규칙 R-16.
## 표식 줄: `RELEASE_FLOW_PROBE mode=… …`. 판정은 run_release_flow.sh와 analyze_p4_flow.py.

const DRIVER: String = "res://tools/development/auto_playcheck/p4_driver.gd"
const BOOT_WAIT_MS: int = 60000
const CLOSE_WAIT_MS: int = 15000     # 창 닫기를 알린 뒤 이 안에 안 끝나면 멈춘 것이다(종료 코드 9)

var _mode: String = "plan"
var _args: PackedStringArray = PackedStringArray()
var _started: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_started = Time.get_ticks_msec()
	_mode = String(ProjectSettings.get_setting("boko_flow/mode", "plan"))
	_args = PackedStringArray(ProjectSettings.get_setting("boko_flow/args", PackedStringArray()))
	_run.call_deferred()


func _run() -> void:
	var tree: SceneTree = get_tree()
	while (tree.current_scene == null or not tree.current_scene.is_node_ready()) and Time.get_ticks_msec() - _started < BOOT_WAIT_MS:
		await tree.process_frame
	await tree.process_frame
	await tree.process_frame
	print("RELEASE_FLOW_PROBE mode=%s" % _mode)
	if _mode == "second":
		await _second(tree)
		return
	if not ProjectSettings.load_resource_pack(String(ProjectSettings.get_setting("boko_flow/pack", "")), false):
		print("RELEASE_FLOW_PROBE error=pack_not_loaded")
		tree.quit(3)
		return
	var script: GDScript = load(DRIVER) as GDScript
	if script == null or not script.can_instantiate():
		print("RELEASE_FLOW_PROBE error=driver_not_compiled")
		tree.quit(3)
		return
	var driver: Node = script.new() as Node
	driver.name = "ReleaseFlow"
	add_child(driver)                              # root가 아니라 이 노드에: 부팅이 도는 동안 root는 자식을 받지 않고, 그때가 언제 끝나는지는 실행마다 다르다
	if not driver.is_inside_tree():                # 붙지 못한 채 끝까지 기다리지 않는다
		print("RELEASE_FLOW_PROBE error=driver_not_attached")
		tree.quit(3)
		return
	if _mode != "resume":
		driver.set(&"finish", _close)
		driver.call(&"configure", tree.current_scene, _args)
		return
	await _resume(tree, driver)


func _app() -> Node:
	return get_parent().get_node_or_null(^"App")


func _locale() -> String:
	return String(TranslationServer.get_locale()).left(2)


## 다시 켠 뒤: 대본 몸통(flow)의 걸음만 빌려 쓴다 — 누르기 · 기다리기 · 그림은 plan과 같은 길
func _resume(tree: SceneTree, driver: Node) -> void:
	var args: Dictionary = {}
	for a: String in _args:
		if a.begins_with("--") and a.contains("="):
			args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var out: String = String(args.get("out", ""))
	var flow: RefCounted = driver.get(&"flow")
	flow.set(&"main", tree.current_scene)
	flow.set(&"tree", tree)
	DirAccess.make_dir_recursive_absolute(out.path_join("shots"))
	var rec: Object = flow.get(&"rec")
	if not bool(rec.call(&"open", out)):
		print("AUTO_P4_01 RESULT: FAILED plan=resume reason=no_out_dir")
		tree.quit(2)
		return
	rec.call(&"event", {"type": "start", "plan": "resume", "fault": "", "steps": 10})
	var before: String = ""
	var ok: bool = await flow.call(&"run_plan", [
		{"id": "r_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "Continue"}, "timeout_s": 60.0},
		{"id": "r_shot_menu", "do": "shot", "name": "r_01_menu_continue"},
		{"id": "r_settings", "do": "click", "target": "Menu/Settings", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "r_language_tab", "do": "click", "target": "Tab_language", "expect": {"visible": "Locale_en"}, "timeout_s": 10.0},
	])
	before = _locale()
	var other: String = "en" if before == "ko" else "ko"
	if ok:
		ok = await flow.call(&"run_plan", [
			{"id": "r_to_other", "do": "click", "target": "Locale_" + other, "expect": {"variation": {"target": "Locale_" + other, "is": "SelectedButton"}}, "timeout_s": 10.0},
			{"id": "r_shot_other", "do": "shot", "name": "r_02_language_other"},
		])
	var during: String = _locale()
	if ok:
		ok = await flow.call(&"run_plan", [
			{"id": "r_back_to_first", "do": "click", "target": "Locale_" + before, "expect": {"variation": {"target": "Locale_" + before, "is": "SelectedButton"}}, "timeout_s": 10.0},
			{"id": "r_settings_back", "do": "click", "target": "Back", "expect": {"screen": "main_menu", "visible": "Continue"}, "timeout_s": 20.0},
			{"id": "r_continue", "do": "click", "target": "Menu/Continue", "expect": {"not_visible": "Menu/Continue"}, "timeout_s": 30.0},
			{"id": "r_shot_continue", "do": "shot", "name": "r_03_continued"},
		])
	var after: String = _locale()
	var landed: String = String(flow.call(&"screen_key"))
	var switched: bool = during == other and after == before
	var findings: int = (flow.get(&"findings") as Array).size()
	var good: bool = ok and switched and findings == 0 and landed in ["explore_hud", "coding_editor", "world_map"]
	var meta: Dictionary = flow.call(&"meta")
	meta.merge({"plan": "resume", "steps_total": 10, "ok": good, "locale_before": before, "locale_during": during, "locale_after": after, "landed": landed}, true)
	rec.call(&"write_json", "meta.json", meta)
	rec.call(&"event", {"type": "end", "ok": good, "wall_ms": Time.get_ticks_msec() - _started})
	rec.call(&"close")
	print("RELEASE_FLOW_PROBE mode=resume locale=%s>%s>%s landed=%s" % [before, during, after, landed])
	print("AUTO_P4_01 RESULT: %s plan=resume steps=%d/10 findings=%d fault=none" % ["DONE" if good else "FAILED", int(flow.get(&"steps_done")), findings])
	_close(0 if good else 1)


func _second(tree: SceneTree) -> void:
	var outcome: String = ""
	while Time.get_ticks_msec() - _started < BOOT_WAIT_MS:
		await tree.process_frame
		var app: Node = _app()
		outcome = String(app.call(&"get_boot_outcome")) if app != null and app.has_method(&"get_boot_outcome") else ""
		if outcome in ["held", "failed", "started"]:
			break
	print("RELEASE_FLOW_PROBE mode=second outcome=%s" % (outcome if outcome != "" else "none"))
	if outcome == "started":
		_close(0)
	else:
		tree.quit(0)


## 사람이 창을 닫은 것과 같은 알림으로 끝낸다(저장 · 소리 멈춤 · 잠금 놓기를 지나는 제품의 길 — smoke_probe.gd와 같음). 실패한 실행은 그 코드로 바로 끝낸다.
## 앱을 바로 끝내면 소리가 나는 중이라 엔진이 재생 객체를 못 풀 수 있어(PHASE6_NOTES_SN N-SN-16) 끝날 때 남은 것이 게임 몫인지 점검기 몫인지 가릴 수 없다(BUG-0141 · 0142)
func _close(code: int) -> void:
	var tree: SceneTree = get_tree()
	if code != 0:
		tree.quit(code)
		return
	print("RELEASE_FLOW_PROBE closing=window")
	get_parent().propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	await tree.create_timer(CLOSE_WAIT_MS / 1000.0, true, false, true).timeout
	print("RELEASE_FLOW_PROBE closing=stuck")
	tree.quit(9)
