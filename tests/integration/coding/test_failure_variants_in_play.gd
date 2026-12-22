extends GdUnitTestSuite
## (P8-N N7 — 계획 ID 없음, 회귀 시험) REQ-EXEC-016: 정본(CODING_ENGINE 10.3 · 10.4절)이 정한 실패 · 경고 **변형마다** ① ko · en 문장이 있고
## ② 그 일이 실제로 일어난 실행이 바로 그 변형을 고르고 ③ 퍼즐 화면이 그 문장을 (빈칸 없이) 보인다. UX-A07은 기본 코드 16개의 글만 본다 —
## 변형 키(`fell_void.bridge_folded` · `goals_not_met.entity_state.keep` …)의 글이 빠지거나 화면이 다른 키를 골라도 아무 시험도 떨어지지 않았다.
## 길: 작은 보드 + 블록 프로그램 → 실제 퍼즐 화면(CodingEditorScreen + PuzzleStage) → 실행 → 실패 패널 · 경고 말풍선에 보이는 글을 글 파일과 견준다.
## 기대 키와 인수는 정본 표에서 손으로 적었다. 새 변형 글이 생기면(글 파일의 키) 표에 넣거나 NOT_FROM_PLAY에 까닭을 적어야 통과한다.
## 실물: 화면 · 엔진 · 보드 · 디버거 · 글 파일. 대역: TestServices(시계 등) · BoardFixtures 보드(뒤 시험은 게임에 든 스테이지 전부).

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const P := preload("res://tests/support/program_builder.gd")
const CANON: String = "res://docs/coding-system/CODING_ENGINE.md"
const LOCALES: Array[String] = ["ko", "en"]
const ALL_BLOCKS: Array[String] = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact", "repeat_times",
		"repeat_until", "repeat_forever", "if", "if_else", "sense_blocked", "sense_item", "sense_goal", "function_define", "function_call",
		"variable_set", "variable_change", "value_number", "value_variable", "op_add", "op_subtract", "op_multiply", "compare_less",
		"compare_equal", "compare_greater", "logic_and", "logic_or", "logic_not"]
const FUEL: Dictionary = {"fuel": {"cost_per_move": 1, "cost_per_jump": 1}}
## 글은 있지만 실행이 고르지 않는 키 → 까닭
const NOT_FROM_PLAY: Dictionary = {
	"core.fail.internal_error": "엔진 내부 문제 — 정상 실행에서는 없음(정본 10.3절). 아래 test_internal_error_has_its_sentence가 따로 본다",
	"core.fail.goals_not_met": "목표 종류를 모를 때의 방어용 기본 글 — 목표 7종은 모두 자기 변형이 있다",
	"core.warn.blocked": "까닭 없는 기본 글 — 막힘은 언제나 까닭 변형",
	"core.warn.door_locked": "까닭 없는 기본 글 — 잠긴 문은 언제나 needs_key · needs_switch",
	"core.warn.interacted_nothing": "까닭 없는 기본 글 — 언제나 까닭 변형",
	"core.warn.interacted_nothing.needs_key": "잠긴 문은 door_locked.needs_key로 알린다(정본 10.4절)",
	"core.warn.interacted_nothing.needs_switch": "잠긴 문은 door_locked.needs_switch로 알린다(정본 10.4절)",
}

var _h: H = null


func after_test() -> void:
	if _h != null:
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


static func _ent(id: String, type: String, cell: Array, params: Dictionary = {}, state: String = "") -> Dictionary:
	var e: Dictionary = {"id": id, "type": type, "cell": cell}
	if not params.is_empty():
		e["params"] = params
	if not state.is_empty():
		e["state"] = state
	return e


## 스위치(켜짐)를 누르면 접히는 펼친 다리(신비의 숲 섬의 덫) — hazard = 다리 아래
static func _trap(hazard: String) -> Array:
	return [["E→ . . %s G" % hazard], [{"type": "reach"}], {"entities": [_ent("sw", "switch", [1, 0], {"links": ["br"]}, "on"),
			_ent("br", "bridge", [3, 0], {}, "extended")]}, P.main([P.move(1), P.interact(), P.move(2)])]


## 변형 키 → [보드 줄, 목표, 추가, 프로그램, 문장 인수(글의 {…}에 들어갈 값 — 이름은 "@키"로 적으면 그 언어의 글)]
static func _cases() -> Dictionary:
	var one: Array = [{"type": "reach"}]
	var gem: String = "@core.mechanic.gem.name"
	return {
		"core.fail.fell_void": [["E→ _ G"], one, {}, P.main([P.move(1)])],
		"core.fail.fell_void.conveyor": [["E→ . _"], [], {"entities": [_ent("c1", "conveyor", [1, 0], {"dir": "E"})]}, P.main([P.move(1)])],
		"core.fail.fell_void.vanish": [["E→ c(4,2,0) ."], [], {}, P.main([P.move(1), P.wait()])],
		"core.fail.fell_void.bridge_folded": _trap("_"),
		"core.fail.fell_water": [["E→ ~ G"], one, {}, P.main([P.move(1)])],
		"core.fail.fell_water.bridge_folded": _trap("~"),
		"core.fail.out_of_fuel": [["E→ . G"], one, {"resources": {"fuel": 1}, "resource_rules": FUEL}, P.main([P.move(2)])],
		"core.fail.conveyor_loop": [["E→ . .", ". . ."], [], {"entities": [_ent("ce", "conveyor", [1, 0], {"dir": "E"}),
				_ent("cs", "conveyor", [2, 0], {"dir": "S"}), _ent("cw", "conveyor", [2, 1], {"dir": "W"}),
				_ent("cn", "conveyor", [1, 1], {"dir": "N"})]}, P.main([P.move(1)])],
		"core.fail.goals_not_met.reach": [["E→ . . G"], one, {}, P.main([P.move(1)]), {"n": 2}],
		"core.fail.goals_not_met.collect_all": [["E→ . ."], [{"type": "collect_all", "entity_type": "gem"}],
				{"entities": [_ent("g1", "gem", [0, 0]), _ent("g2", "gem", [1, 0]), _ent("g3", "gem", [2, 0])]},
				P.main([P.interact()]), {"item": gem, "left": 2}],
		"core.fail.goals_not_met.collect_count": [["E→ . ."], [{"type": "collect_count", "entity_type": "gem", "count": 2}],
				{"entities": [_ent("g1", "gem", [0, 0]), _ent("g2", "gem", [1, 0]), _ent("g3", "gem", [2, 0])]},
				P.main([P.interact()]), {"item": gem, "left": 1}],
		"core.fail.goals_not_met.deliver": [["E→ ."], [{"type": "deliver", "item": "package", "to_entity_id": "npc_pip"}],
				{"inventory": {"package": 1}, "entities": [_ent("npc_pip", "npc", [1, 0], {"accepts": ["package"]})]},
				P.main([P.wait()]), {"item": "@core.mechanic.package.name", "npc": "@core.mechanic.npc.name"}],
		"core.fail.goals_not_met.activate_all": [["E→ . ."], [{"type": "activate_all", "entity_type": "device"}],
				{"entities": [_ent("d1", "device", [0, 0]), _ent("d2", "device", [1, 0]), _ent("d3", "device", [2, 0])]},
				P.main([P.interact()]), {"left": 2}],
		"core.fail.goals_not_met.entity_state": [["E→ ."], [{"type": "entity_state", "entity_id": "d1", "state": "on"}],
				{"entities": [_ent("d1", "device", [1, 0])]}, P.main([P.wait()])],
		"core.fail.goals_not_met.entity_state.keep": [["E→ ."], [{"type": "entity_state", "entity_id": "d1", "state": "off"}],
				{"entities": [_ent("d1", "device", [0, 0])]}, P.main([P.interact()])],
		"core.fail.goals_not_met.resource_at_least": [["E→ ."], [{"type": "resource_at_least", "resource": "fuel", "amount": 3}],
				{"resources": {"fuel": 2}, "resource_rules": FUEL}, P.main([P.wait()]), {"need": 3, "have": 2}],
		"core.fail.step_limit": [["E→ . G"], one, {"execution_limits": {"max_steps": 6}}, P.main([P.repeat(20, [P.wait()])])],
		"core.fail.command_limit": [["E→ . G"], one, {"execution_limits": {"max_commands": 3}}, P.main([P.repeat(20, [P.wait()])])],
		"core.fail.time_limit": [["E→ . G"], one, {"execution_limits": {"max_run_ms": 1000}}, P.main([P.repeat(20, [P.wait()])])],
		"core.fail.forever_limit": [["E→ . G"], one, {"execution_limits": {"max_commands": 3}},
				P.main([P.set_var("v1", 0), P.forever([P.change_var("v1", 1), P.wait()])], [], ["v1"])],
		"core.fail.call_depth_limit": [["E→ . G"], one, {"execution_limits": {"max_call_depth": 1}},
				P.main([P.call_fn("f1")], [P.define("f1", [P.call_fn("f2")]), P.define("f2", [P.wait()])])],
		"core.fail.endless_loop": [["E→ . G"], one, {}, P.main([P.until(P.goal(), [P.right()])])],
		"core.fail.value_out_of_range": [["E→ ."], [], {},
				P.main([P.set_var("v1", P.mul(99, 99)), P.change_var("v1", P.mul(99, 99))], [], ["v1"]), {"value": 19602, "min": -9999, "max": 9999}],
		"core.fail.value_out_of_range.input": [["E→ ."], [], {},
				P.main([P.set_var("v1", 0), P.move(P.var_("v1"))], [], ["v1"]), {"value": 0, "min": 1, "max": 9}],
		"core.warn.blocked.wall": [["E→ #"], [], {}, P.main([P.move(1)])],
		"core.warn.blocked.obstacle": [["E→ ."], [], {"entities": [_ent("o", "obstacle", [1, 0])]}, P.main([P.move(1)])],
		"core.warn.blocked.npc": [["E→ ."], [], {"entities": [_ent("n", "npc", [1, 0])]}, P.main([P.move(1)])],
		"core.warn.blocked.door_closed": [["E→ ."], [], {"entities": [_ent("d", "door", [1, 0])]}, P.main([P.move(1)])],
		"core.warn.blocked.height": [["E→ ."], [], {"heights": ["01"]}, P.main([P.move(1)])],
		"core.warn.too_high": [["E→ ."], [], {"heights": ["02"]}, P.main([P.jump()])],
		"core.warn.interacted_nothing.nothing_here": [["E→ ."], [], {}, P.main([P.interact()])],
		"core.warn.interacted_nothing.already_on": [["E→ ."], [], {"entities": [_ent("d1", "device", [0, 0], {}, "on")]}, P.main([P.interact()])],
		"core.warn.interacted_nothing.already_open": [["E→ ."], [], {"entities": [_ent("d", "door", [1, 0], {}, "open")]}, P.main([P.interact()])],
		"core.warn.interacted_nothing.not_usable": [["E→ ."], [], {"entities": [_ent("o", "obstacle", [1, 0])]}, P.main([P.interact()])],
		"core.warn.door_locked.needs_key": [["E→ ."], [], {"entities": [_ent("d", "door", [1, 0])]}, P.main([P.interact()])],
		"core.warn.door_locked.needs_switch": [["E→ ."], [], {"entities": [_ent("d", "door", [1, 0], {"requires_item": "none"})]},
				P.main([P.interact()])],
	}


static func _core_messages(loc: String) -> Dictionary:
	var out: Dictionary = {}
	for f: String in DirAccess.get_files_at("res://localization/%s" % loc):
		if f.ends_with(".json"):
			out.merge(JSON.parse_string(FileAccess.get_file_as_string("res://localization/%s/%s" % [loc, f]))["messages"])
	return out


## 글 파일의 문장 + 손으로 적은 인수 → 아이가 보아야 할 글
static func _sentence(messages: Dictionary, key: String, args: Dictionary) -> String:
	var filled: Dictionary = {}
	for k: String in args.keys():
		var v: String = str(args[k])
		filled[k] = String(messages.get(v.substr(1), "?")) if v.begins_with("@") else v
	return String(messages.get(key, "<no text for %s>" % key)).format(filled)


## 그 아래 지금 보이는 글 {키: 글}
static func _shown(root: Control) -> Dictionary:
	var out: Dictionary = {}
	for c: Node in root.find_children("*", "Label", true, false):
		if c is LocText and (c as LocText).is_visible_in_tree() and not (c as LocText).get_key().is_empty():
			out[(c as LocText).get_key()] = (c as LocText).text
	return out


## 화면 하나를 끝까지 돌리며 실패 패널 · 경고 말풍선에 보인 글을 모은다
func _play(case: Array) -> Dictionary:
	var extra: Dictionary = (case[2] as Dictionary).duplicate(true)
	extra["palette"] = {"blocks": ALL_BLOCKS, "max_functions": 4, "max_variables": 4}
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(case[0]), case[1], extra)
	if st == null or _h.session_for(st, case[3]) == null:
		return {"error": "the board could not be built"}
	_h.mount_screen()
	var overlay: BoardOverlay = _h.screen.board_frame.get_overlay()
	if not _h.start(3.0):
		_h.unmount()
		return {"error": "the run did not start"}
	var warned: Dictionary = {}
	for i: int in range(4000):
		if H.END_STATES.has(_h.controller().get_state()):
			break
		_h.frame()
		if overlay.warning_bubble.visible:
			warned.merge(_shown(overlay.warning_bubble))
	var rep: RunReport = _h.controller().get_last_report()
	var out: Dictionary = {"error": "", "warned": warned, "failed": _shown(overlay.failure_panel) if overlay.failure_panel.visible else {},
			"key": rep.failure.message_key if rep != null and rep.failure != null else "",
			"warn_keys": rep.warnings.map(func(w: FailureInfo) -> String: return w.message_key) if rep != null else []}
	_h.unmount()
	return out


## 변형 36개 × ko · en: 실행이 그 변형을 고르고, 화면이 그 언어의 문장(과 실패면 도움 한 줄)을 그대로 보인다
func test_every_variant_is_chosen_by_a_run_and_shown() -> void:
	_h = H.new(self)
	var cases: Dictionary = _cases()
	for loc: String in LOCALES:
		assert_bool(_h.services.settings.set_locale(loc).ok).is_true()
		var messages: Dictionary = _core_messages(loc)
		for key: String in cases.keys():
			var case: Array = cases[key]
			var args: Dictionary = case[4] if case.size() > 4 else {}
			var got: Dictionary = _play(case)
			var tag: String = "%s %s → %s" % [loc, key, got]
			assert_str(String(got["error"])).override_failure_message(tag).is_empty()
			if not String(got["error"]).is_empty():
				continue
			var want: String = _sentence(messages, key, args)
			if key.begins_with("core.warn."):
				assert_array(got["warn_keys"]).override_failure_message(tag).is_equal([key])
				assert_dict(got["warned"]).override_failure_message(tag).is_equal({key: want})
				continue
			assert_str(String(got["key"])).override_failure_message(tag).is_equal(key)
			var shown: Dictionary = got["failed"]
			assert_str(String(shown.get(key, "<not shown>"))).override_failure_message(tag).is_equal(want)
			assert_str(String(shown.get(key + ".hint", "<not shown>"))).override_failure_message(tag).is_equal(_sentence(messages, key + ".hint", args))
			for line: String in shown.values():
				assert_str(line).override_failure_message(tag).not_contains("{")


## 한도 · 시간이 「계속 반복」 안에서 끝나면 셋 다 forever_limit 글(정본 7.2절 · 10.3절 "위 둘 · time_limit이 repeat_forever 안에서")
func test_every_limit_inside_forever_says_forever() -> void:
	var blocks := BlockRegistry.new(CoreInfo.core_version())
	blocks.register_catalog(JSON.parse_string(FileAccess.get_file_as_string("res://core/data/blocks/blocks.json")))
	blocks.freeze()
	var runner := HeadlessRunner.new(blocks, BoardFixtures.core_mechanics())
	var loop: ProgramModel = P.program(P.main([P.set_var("v1", 0), P.forever([P.change_var("v1", 1), P.wait()])], [], ["v1"]))
	for limit: Array in [["step_limit", {"max_steps": 9}], ["command_limit", {"max_commands": 4}], ["time_limit", {"max_run_ms": 1000}]]:
		var st: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . G"]), [{"type": "reach"}], {"palette": {"blocks": ALL_BLOCKS, "max_variables": 2}})
		var rep: RunReport = runner.run(st, loop, ExecutionLimits.merge(null, limit[1]).value)
		assert_str(String(rep.failure.code)).override_failure_message(str(limit)).is_equal(limit[0])
		assert_str(rep.failure.message_key).override_failure_message(str(limit)).is_equal("core.fail.forever_limit")


func test_internal_error_has_its_sentence() -> void:
	var blocks := BlockRegistry.new(CoreInfo.core_version())
	var rep: RunReport = HeadlessRunner.new(blocks, BoardFixtures.core_mechanics()).run(null, null, null)
	assert_str(rep.failure.message_key).is_equal("core.fail.internal_error")
	for loc: String in LOCALES:
		var messages: Dictionary = _core_messages(loc)
		for key: String in ["core.fail.internal_error", ExecutionDebugger.new().explain(rep.failure).tip_key]:
			assert_bool(messages.has(key)).override_failure_message("%s %s" % [loc, key]).is_true()


## 표가 빠짐없는가: 글 파일의 실패 · 경고 키 전부와 정본 두 절에 온전히 적힌 키 전부가 위 표에 있거나 까닭이 있다
func test_no_variant_is_left_out_of_the_table() -> void:
	var known: Array = _cases().keys() + NOT_FROM_PLAY.keys()
	var seen: Dictionary = {}
	for loc: String in LOCALES:
		for key: String in _core_messages(loc).keys():
			if (key.begins_with("core.fail.") or key.begins_with("core.warn.")) and not key.ends_with(".hint") and not key.begins_with("core.fail.cheer."):
				seen[key] = true
	var text: String = FileAccess.get_file_as_string(CANON)
	var from: int = text.find("### 10.3 ")
	var to: int = text.find("### 10.5 ")
	assert_bool(from > 0 and to > from).override_failure_message("CODING_ENGINE 10.3 · 10.4 moved").is_true()
	var re := RegEx.new()
	re.compile("`(core\\.(fail|warn)\\.[a-z_.]*[a-z])`")
	var in_canon: int = 0
	for m: RegExMatch in re.search_all(text.substr(from, to - from)):
		in_canon += 1
		seen[m.get_string(1)] = true
	assert_int(in_canon).is_greater(10)
	for key: String in seen.keys():
		assert_array(known).override_failure_message("%s has no run in this suite" % key).contains([key])
	for key: String in known:
		assert_bool(seen.has(key)).override_failure_message("%s is in the table but in no catalog" % key).is_true()


## 게임에 든 스테이지 전부: 일부러 실패하게 적은 기준 해답(expect.success = false)을 돌리면 고른 문장이 ko · en에 있고 {…}가 모두 채워진다
func test_failing_reference_solutions_of_the_shipped_stages() -> void:
	var blocks := BlockRegistry.new(CoreInfo.core_version())
	blocks.register_catalog(JSON.parse_string(FileAccess.get_file_as_string("res://core/data/blocks/blocks.json")))
	blocks.freeze()
	var runner := HeadlessRunner.new(blocks, BoardFixtures.core_mechanics())
	var texts: Dictionary = {}
	for loc: String in LOCALES:
		texts[loc] = _core_messages(loc)
	var hole := RegEx.new()
	hole.compile("\\{([a-z_]+)\\}")
	var chosen: Dictionary = {}
	var runs: int = 0
	for world: String in DirAccess.get_directories_at("res://modules"):
		for f: String in DirAccess.get_files_at("res://modules/%s/stages" % world):
			var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/stages/%s" % [world, f]))
			var st: StageDefinition = StageDefinition.from_dict(doc).value
			for sol: Dictionary in doc["reference_solutions"]:
				if bool(sol["expect"]["success"]):
					continue
				var limits: ExecutionLimits = ExecutionLimits.merge(null, doc.get("execution_limits", {})).value
				var rep: RunReport = runner.run(st, P.program(sol["program"]), limits)
				var tag: String = "%s/%s %s" % [world, f, sol["solution_id"]]
				runs += 1
				assert_str(String(rep.failure.code) if rep.failure != null else "none").override_failure_message(tag).is_equal(sol["expect"]["failure_code"])
				var infos: Array[FailureInfo] = rep.warnings.duplicate()
				if rep.failure != null:
					infos.append(rep.failure)
				for info: FailureInfo in infos:
					var e: FailureExplanation = ExecutionDebugger.new().explain(info)
					chosen[e.message_key] = int(chosen.get(e.message_key, 0)) + 1
					for loc: String in LOCALES:
						for key: String in [e.message_key, e.tip_key]:
							if key.is_empty():
								continue
							assert_bool((texts[loc] as Dictionary).has(key)).override_failure_message("%s: no %s text for %s" % [tag, loc, key]).is_true()
							for m: RegExMatch in hole.search_all(String((texts[loc] as Dictionary).get(key, ""))):
								assert_bool(e.message_args.has(m.get_string(1))).override_failure_message(
										"%s: %s %s leaves {%s} empty (%s)" % [tag, loc, key, m.get_string(1), e.message_args]).is_true()
	print("P8N_N7 runs=%d chosen=%s" % [runs, chosen])
	# 이야기의 덫 셋은 실제 스테이지에서도 자기 까닭을 말해야 한다(신비의 숲 섬 · 우주 섬 — 기본 글이면 아이가 까닭을 모른다)
	for key: String in ["core.fail.fell_water.bridge_folded", "core.fail.fell_void.bridge_folded", "core.fail.goals_not_met.entity_state.keep"]:
		assert_bool(chosen.has(key)).override_failure_message("no shipped stage ends with %s any more (%s)" % [key, chosen.keys()]).is_true()
