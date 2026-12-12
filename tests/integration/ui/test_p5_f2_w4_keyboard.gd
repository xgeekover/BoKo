extends GdUnitTestSuite
## (Core PATCH 0.2.2 — P5-F2, 계획 ID 없음 · R-β RB-01 important) **W4 변수 스테이지를 키 이벤트만으로 ★3** — 실제 셸(main.tscn · App.boot ·
## SceneManager · UIManager · 실제 4월드 모듈)에서 메인 메뉴부터 보상까지 `Viewport.push_input` **키 이벤트만**(마우스 0 · 내부 편집 함수 0).
## R-β `kbd_main.gd` 꼴: 대본은 어느 타일·칩으로 갈지 정할 때 화면 상태(초점 · 고른 타일 · 열린 말풍선의 칩 · 말풍선 값)를 **읽기만** 한다.
## 건너뛴 걸음 = **시작 저장 준비 하나**(앞 월드 셋 ★3 끝 + 같은 월드 앞 스테이지 끝 + 본 블록·안내 기록 — 사람이 이미 놀았던 저장, 키 입력 아님).
##   · s07(프리셋 변수 없음 — 「변수 만들기」를 키보드로: 0.2.1에서는 Tab 정지점이 아니어서 못 풀었다) — 이 PATCH의 판정 시험(s12와 함께)
##   · s05·s06(R-β 대조 실측 — 0.2.2의 칩 수명 결정(D-103 ③) 뒤에도 키보드 ★3이 그대로인지: 말풍선 → Shift+Tab 팔레트 → 값 블록 Enter)
##   · s12(마지막 도전 — 엔딩 스테이지: 「변수 만들기」 + 함수 정의 몸통 + 만약 ◇ = 또는(감지 · 감지) — ◇는 팔레트 Enter가 빈 칸을 차례로 채운다(ED-CUR4)).
##     **(Queen Q-F2-5) 아이가 자연스럽게 하는 차례 = 함수를 먼저 만들고 몸통을 쌓은 뒤 → ↑로 🚩 시작 발판을 골라(커서 = 빈 main 처음) main을 쌓는다** —
##     0.2.2 첫 판까지는 키보드로 빈 main에 돌아갈 길이 없었다(막다른 곳)
## 프로그램 = 그 스테이지 기준 해답(par — reference_solutions)을 키로 쌓는다: 팔레트 ↑↓ Enter(커서 자리) · 프로그램 ↓↑ 선택 · → 몸통 안 ·
##   Enter 첫 칩 · 말풍선 안 Tab 다음 칩 · ←→ 값 · Esc 닫기 · Shift+Tab 팔레트로(칩 대상 그대로) · F5 실행.
## **실물**: 셸 전부·평가 사슬·SaveManager. **대역**: TestServices 기본(InMemory 저장 = 시작 저장 문서 · FakeClock — 실행은 프레임으로 돈다).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const SAVE_BASE: String = "res://tests/fixtures/saves/v1/p4_w1_through_s10.json"
const W4: StringName = &"space_adventure"
const PRIOR_WORLDS: Array[String] = ["adventure_island", "robo_factory", "mystery_forest"]
const WAIT_MS: int = 30000
const RUN_WAIT_MS: int = 90000

var _p: P4Shell = null
var _keys: int = 0
var _log: Array[String] = []


func after_test() -> void:
	if _p != null:
		await _p.close()
		_p = null
	assert_bool(get_tree().paused).is_false()


## (계획 ID 없음) W4 s07 키보드만 ★3 — RB-01
func test_w4_s07_keyboard_only_three_stars(timeout: int = 300000) -> void:
	await _play(&"space_adventure.s07")


## R-β 대조(s05 — 프리셋 변수 · 칩 자리 알약)
func test_w4_s05_keyboard_only_three_stars(timeout: int = 300000) -> void:
	await _play(&"space_adventure.s05")


## R-β 대조(s06 — 계산 알약 안 칩까지)
func test_w4_s06_keyboard_only_three_stars(timeout: int = 300000) -> void:
	await _play(&"space_adventure.s06")


## s12(엔딩 스테이지 — RB-01 "W4 s07 · s12는 키보드만으로 못 푼다"의 둘째)
func test_w4_s12_keyboard_only_three_stars(timeout: int = 300000) -> void:
	await _play(&"space_adventure.s12")


# ================================================================================================ 한 판
func _play(stage_id: StringName) -> void:
	_keys = 0
	_log.clear()
	_p = P4Shell.new()
	await _p.open(self, {}, [P4Shell.W1_ROOT], JSON.stringify(_start_save(stage_id)))
	var s: AppServices = _p.services()
	var results: Array = []
	s.stage_manager.stage_evaluated.connect(func(r: StageResult, _g: RewardGrant) -> void: results.append(r))
	var ok: bool = await _menu_to_editor(stage_id) and await _build(stage_id) and await _run(results)
	print("P5F2_KBD %s keys=%d mouse=0 ok=%s stars=%s\n  %s" % [stage_id, _keys, ok,
			str((results[0] as StageResult).stars) if not results.is_empty() else "-", "\n  ".join(_log.slice(maxi(0, _log.size() - 12)))])
	assert_bool(ok).override_failure_message("%s keyboard path stuck: %s" % [stage_id, "\n".join(_log.slice(maxi(0, _log.size() - 8)))]).is_true()
	if not ok:
		return
	assert_int(results.size()).is_greater(0)
	assert_bool((results[0] as StageResult).success).override_failure_message("run failed: %s" % [(results[0] as StageResult).failure_code]).is_true()
	assert_int((results[0] as StageResult).stars).is_equal(3)
	assert_int(s.save.get_progress_view().get_stage_best_stars(stage_id)).is_equal(3)


# ------------------------------------------------------------------ 메뉴 → 편집기(키만)
func _menu_to_editor(stage_id: StringName) -> bool:
	if not await _wait(func() -> bool: return _top() == &"main_menu", "main menu"):
		return false
	if not await _key_until(KEY_DOWN, func() -> bool: return _focus_name() == "WorldMap", 6, "main menu ↓ WorldMap"):
		return false
	await _key(KEY_ENTER)
	if not await _wait(func() -> bool: return _top() == &"world_map" and _focus_name().begins_with("Tag_"), "world map focus on a tag"):
		return false
	var want_tag: String = "Tag_" + String(W4)
	var dir: Key = KEY_RIGHT
	if not await _key_until(dir, func() -> bool: return _focus_name() == want_tag, 6, "world map → %s" % want_tag):
		if not await _key_until(KEY_LEFT, func() -> bool: return _focus_name() == want_tag, 8, "world map ← %s" % want_tag):
			return false
	if not await _key_until(KEY_TAB, func() -> bool: return _focus_name() == "Stages", 6, "world map Tab → Stages"):
		return false
	await _key(KEY_ENTER)
	var tile: String = "Tile_" + String(stage_id).get_slice(".", 1)
	if not await _wait(func() -> bool: return _top() == &"stage_select" and _focus_name().begins_with("Tile_"), "stage list focus on a tile"):
		return false
	_note("stage list first focus = %s" % _focus_name())
	if _focus_name() != tile and not await _key_until(KEY_RIGHT, func() -> bool: return _focus_name() == tile, 14, "stage list → %s" % tile):
		return false
	await _key(KEY_ENTER)
	if not await _wait(func() -> bool: return _focus_name() == "Start", "mission panel 「Start」 focus"):
		return false
	await _key(KEY_ENTER)
	if not await _wait(func() -> bool: return _editor() != null and not _p.game().is_transitioning(), "puzzle editor"):
		return false
	await _p.idle()
	_note("editor open (stage %s)" % stage_id)
	return _editor() != null


# ------------------------------------------------------------------ 프로그램 쌓기(키만) — 기준 해답 par
func _build(stage_id: StringName) -> bool:
	var sol: Dictionary = {}
	for r: Dictionary in _p.services().worlds.get_stage(stage_id).reference_solutions():
		if String(r.get("solution_id", "")) == "par":
			sol = r["program"]
	if sol.is_empty():
		return _stuck("no par solution")
	var ed: BlockEditor = _editor().editor
	# 변수: 프리셋이 없으면 「변수 만들기」(머리줄 도구 — Tab 정지점 · Enter)
	var want_vars: int = (sol.get("variables", []) as Array).size()
	while ed.get_program().get_variables().size() < want_vars:
		var mk: Control = ed.program_area.variables_band.get_node_or_null(^"MakeVariable") as Control
		if mk == null:
			return _stuck("no 「make a variable」 button")
		if not await _tab_to(mk, "Tab → 「make a variable」"):
			return false
		await _key(KEY_ENTER)
		_note("made a variable: %d" % ed.get_program().get_variables().size())
	# 함수 먼저(Q-F2-5 — 아이의 자연스러운 차례): 팔레트 「함수 만들기」 Enter → 그 정의 선택 → →(몸통 안) → 몸통
	var fns: Array = sol.get("functions", []) as Array
	for f: Variant in fns:
		var fid: String = await _insert(&"function_define")
		if fid.is_empty():
			return false
		if not await _select(fid):
			return false
		await _key(KEY_RIGHT)
		if not await _build_list((f as Dictionary).get("body", []) as Array, fid):
			return false
	if not fns.is_empty():
		# 커서는 함수 몸통 안 — ↑로 🚩 시작 발판(커서 = main 처음)
		if not await _tab_to(ed.program_area, "Tab → program area"):
			return false
		if not await _key_until(KEY_UP, func() -> bool: return ed.is_start_picked(), 40, "↑ → 🚩 start"):
			return false
		if _cur() != "/main/0":
			return _stuck("start picked but cursor %s" % _cur())
		_note("🚩 start picked by ↑ (cursor %s)" % _cur())
	return await _build_list(sol.get("main", []) as Array, "")


## nodes(기준 해답 목록)를 지금 커서 자리부터 차례로. parent_id = 그 목록을 담은 블록("" = main)
func _build_list(nodes: Array, parent_id: String) -> bool:
	for raw: Variant in nodes:
		var want: Dictionary = raw
		var id: String = await _insert(StringName(String(want["block_id"])))
		if id.is_empty():
			return false
		if want.has("condition"):
			# ◇ 칸: 넣은 직후 커서가 빈 ◇에 있다(ED-CUR2) — 앞순서로 팔레트 Enter(채우면 다음 빈 ◇로 — ED-CUR4)
			if not await _fill_condition(want["condition"] as Dictionary):
				return false
		if not await _fill_chips(id, want):
			return false
		var body: Array = (want.get("body", want.get("then", [])) as Array)
		if not body.is_empty():
			# 몸통 안으로: 그 블록 선택(↑↓) → →(빈 몸통 = 커서가 몸통 처음)
			if not await _select(id):
				return false
			await _key(KEY_RIGHT)
			if not await _build_list(body, id):
				return false
		# 다음 문장 = 이 블록 뒤: 선택(커서 = 그 블록 뒤)
		if not await _select(id):
			return false
	return true


## ◇ 식 나무를 앞순서로 팔레트 Enter(초점 = 팔레트 — 커서가 빈 ◇를 차례로 옮겨 간다)
func _fill_condition(node: Dictionary) -> bool:
	var ed: BlockEditor = _editor().editor
	if _focus() != ed.palette_view and not await _tab_to(ed.palette_view, "Tab → palette"):
		return false
	if not await _palette_to(StringName(String(node["block_id"]))):
		return false
	await _key(KEY_ENTER)
	_note("◇ ← %s (cursor %s)" % [node["block_id"], _cur()])
	for slot: String in ["left", "right", "operand", "condition"]:
		if node.has(slot) and node[slot] is Dictionary:
			if not await _fill_condition(node[slot] as Dictionary):
				return false
	return true


## 팔레트에서 그 블록을 Enter — 새로 생긴 문장 node_id
func _insert(block_id: StringName) -> String:
	var ed: BlockEditor = _editor().editor
	var before: Dictionary = _all_ids()
	if not await _tab_to(ed.palette_view, "Tab → palette"):
		return ""
	if not await _palette_to(block_id):
		return ""
	await _key(KEY_ENTER)
	for id: String in _all_ids().keys():
		if not before.has(id) and ed.get_program().address_of(id) != null and ed.get_program().address_of(id).index >= 0:
			_note("inserted %s = %s at %s" % [block_id, id, _cur()])
			return id
	_stuck("palette Enter %s inserted nothing (notice %s)" % [block_id, ed.last_notice_key()])
	return ""


## 그 문장의 칩을 기준 해답 값으로: 숫자 = 칩 말풍선 ←→ · 식(변수·계산) = 칩 → Shift+Tab 팔레트 → 그 블록 Enter(계산이면 그 안 칩도 차례로)
func _fill_chips(stmt: String, want: Dictionary) -> bool:
	var ed: BlockEditor = _editor().editor
	for pass_i: int in range(12):
		var todo: Dictionary = _next_chip_todo(stmt, want)
		if todo.is_empty():
			return true
		if not await _select(stmt):
			return false
		await _key(KEY_ENTER)
		var target: String = String(todo["chip_node"])
		var param: StringName = StringName(String(todo["param"]))
		var guard: int = 0
		while not (ed.popover.is_open() and ed.popover.node_id == target and ed.popover.param == param):
			guard += 1
			if guard > 8 or not (ed.popover.is_open() or ed.picker.is_open()):
				return _stuck("chip %s.%s never opened by Enter/Tab (popover %s %s)" % [target, param, ed.popover.is_open(), ed.popover.node_id])
			await _key(KEY_TAB)
		if todo.has("value"):
			var v: int = int(todo["value"])
			var g2: int = 0
			while ed.popover.value != v and g2 < 120:
				await _key(KEY_RIGHT if ed.popover.value < v else KEY_LEFT)
				g2 += 1
			if ed.popover.value != v:
				return _stuck("chip value stays %d (want %d)" % [ed.popover.value, v])
			await _key(KEY_ESCAPE)
			_note("chip %s.%s = %d" % [target, param, v])
		else:
			await _key(KEY_TAB, true)                                        # 말풍선 → 팔레트(칩 대상 그대로)
			if _focus() != ed.palette_view:
				return _stuck("Shift+Tab in the bubble did not reach the palette")
			if not await _palette_to(StringName(String(todo["block"]))):
				return false
			await _key(KEY_ENTER)
			_note("chip %s.%s ← %s (cursor %s)" % [target, param, todo["block"], _cur()])
	return _stuck("chips of %s not done after 12 passes" % stmt)


## 아직 기준 해답과 다른 첫 칩: {chip_node, param, value} 숫자 · {chip_node, param, block} 식 블록을 넣어야 함. 같으면 {}
func _next_chip_todo(stmt: String, want: Dictionary) -> Dictionary:
	var pm: ProgramModel = _editor().editor.get_program()
	var have: ProgramNode = pm.find_node(stmt)
	return _diff_node(have, want) if have != null else {}


func _diff_node(have: ProgramNode, want: Dictionary) -> Dictionary:
	# 입력 파라미터(칩): 숫자 리터럴 · 식
	var wp: Dictionary = want.get("params", {}) as Dictionary
	for k: Variant in wp.keys():
		var key: String = String(k)
		if key == "variable_id" or key == "function_id" or key == "label_key":
			continue                                                         # 이름 칩 — 변수·함수가 하나뿐(자동 = 그것)
		var wv: Variant = wp[k]
		var hv: Variant = have.params.get(key, null)
		if wv is Dictionary:
			if not (hv is ProgramNode) or String((hv as ProgramNode).block_id) != String((wv as Dictionary)["block_id"]):
				return {"chip_node": have.node_id, "param": key, "block": String((wv as Dictionary)["block_id"])}
			var inner: Dictionary = _diff_node(hv as ProgramNode, wv as Dictionary)
			if not inner.is_empty():
				return inner
		elif typeof(wv) == TYPE_INT or typeof(wv) == TYPE_FLOAT:
			if hv is ProgramNode or int(hv) != int(wv):
				return {"chip_node": have.node_id, "param": key, "value": int(wv)}
	# 식 칸(value · left · right): 미리 채운 숫자(value_number 칩)를 바꾸거나 값을 맞춘다
	for slot: String in ["value", "left", "right"]:
		if not want.has(slot):
			continue
		var wn: Dictionary = want[slot]
		var hn: ProgramNode = have.get(slot) as ProgramNode if slot in have else null
		if hn == null:
			return {}
		if String(hn.block_id) != String(wn["block_id"]):
			if String(hn.block_id) == "value_number":
				return {"chip_node": hn.node_id, "param": "value", "block": String(wn["block_id"])}
			return {}
		if String(wn["block_id"]) == "value_number":
			var wv2: int = int((wn.get("params", {}) as Dictionary).get("value", 0))
			if int(hn.params.get("value", 0)) != wv2:
				return {"chip_node": hn.node_id, "param": "value", "value": wv2}
		else:
			var inner2: Dictionary = _diff_node(hn, wn)
			if not inner2.is_empty():
				return inner2
	return {}


# ------------------------------------------------------------------ 실행(F5) → 평가
func _run(results: Array) -> bool:
	await _key(KEY_F5)
	if not await _wait(func() -> bool: return not results.is_empty(), "run evaluated", RUN_WAIT_MS):
		return false
	_note("evaluated: success=%s stars=%d" % [(results[0] as StageResult).success, (results[0] as StageResult).stars])
	return true


# ------------------------------------------------------------------ 키 · 기다림 · 읽기
func _key(code: Key, shift: bool = false) -> void:
	_keys += 1
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.shift_pressed = shift
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame


func _key_until(code: Key, cond: Callable, max_n: int, what: String) -> bool:
	for i: int in range(max_n + 1):
		if bool(cond.call()):
			return true
		if i < max_n:
			await _key(code)
	return _stuck("%s (focus %s)" % [what, _focus_name()])


func _tab_to(want: Control, what: String) -> bool:
	return await _key_until(KEY_TAB, func() -> bool: return _focus() == want, 40, what)


func _palette_to(block_id: StringName) -> bool:
	var pv: PaletteView = _editor().editor.palette_view
	var want: Control = _editor().editor.palette_tile(block_id)
	if want == null:
		return _stuck("no palette tile %s" % block_id)
	for i: int in range(pv.tiles.size() * 2):
		if pv.keyboard_tile() == want:
			return true
		await _key(KEY_DOWN if pv.keyboard_index < pv.tiles.find(want as BlockView.Part) else KEY_UP)
	return pv.keyboard_tile() == want or _stuck("palette ↑↓ never reached %s" % block_id)


## 프로그램 영역 ↓↑로 그 문장 선택(초점을 프로그램 영역에 — Tab)
func _select(node_id: String) -> bool:
	var ed: BlockEditor = _editor().editor
	if not await _tab_to(ed.program_area, "Tab → program area"):
		return false
	var order: PackedStringArray = ed._statement_order()
	for i: int in range(order.size() * 2 + 2):
		if ed.selected_node_id() == node_id:
			return true
		var at: int = order.find(ed.selected_node_id())
		await _key(KEY_DOWN if at < order.find(node_id) else KEY_UP)
	return ed.selected_node_id() == node_id or _stuck("↑↓ never selected %s" % node_id)


func _wait(cond: Callable, what: String, max_ms: int = WAIT_MS) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > max_ms:
			return _stuck("timeout: %s (top %s · focus %s)" % [what, _top(), _focus_name()])
		await get_tree().process_frame
	return true


func _stuck(why: String) -> bool:
	_log.append("STUCK " + why)
	return false


func _note(line: String) -> void:
	_log.append(line)


func _top() -> StringName:
	return _p.sh.ui().top_screen_id() if _p != null and _p.sh != null else &""


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _focus_name() -> String:
	var f: Control = _focus()
	return String(f.name) if f != null else ""


func _editor() -> CodingEditorScreen:
	return _p.sh.ui().get_top_screen() as CodingEditorScreen if _p != null and _p.sh != null else null


func _all_ids() -> Dictionary:
	var out: Dictionary = {}
	for id: String in _editor().editor._statement_order():
		out[id] = true
	return out


func _cur() -> String:
	var c: SlotAddress = _editor().editor.get_program().get_cursor()
	return "%s/%s/%d" % [c.parent_id, String(c.slot), c.index]


# ------------------------------------------------------------------ 시작 저장(키 입력 아님 — 이미 놀았던 아이)
func _start_save(stage_id: StringName) -> Dictionary:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE_BASE))
	var stages: Dictionary = (doc["progress"] as Dictionary)["stages"]
	var proto: Dictionary = (stages.values()[0] as Dictionary).duplicate(true)
	var n: int = 0
	var order: Array = []
	for w: String in PRIOR_WORLDS:
		order.append_array(_stage_list(w))
	for sid: Variant in _stage_list(String(W4)):
		if String(sid) == String(stage_id):
			break
		order.append(sid)
	for sid: Variant in order:
		if not stages.has(String(sid)):
			var rec: Dictionary = proto.duplicate(true)
			n += 1
			rec["first_cleared_at"] = int(rec.get("first_cleared_at", 0)) + 100 * n
			stages[String(sid)] = rec
	var all: Array = []
	var blocks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://core/data/blocks/blocks.json"))
	for b: Variant in blocks["blocks"]:
		all.append(String((b as Dictionary)["block_id"]))
	var ui: Dictionary = doc.get("ui_state", {}) as Dictionary
	ui["seen_blocks"] = all
	ui["seen_tips"] = ["tutorial:" + String(stage_id), "step_mode"]
	doc["ui_state"] = ui
	return _ints(doc)


func _stage_list(module_id: String) -> Array:
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/manifest.json" % module_id))
	return m.get("stage_list", []) as Array


static func _ints(v: Variant) -> Variant:
	if v is Dictionary:
		var o: Dictionary = {}
		for k: Variant in (v as Dictionary).keys():
			o[k] = _ints((v as Dictionary)[k])
		return o
	if v is Array:
		var a: Array = []
		for x: Variant in (v as Array):
			a.append(_ints(x))
		return a
	if typeof(v) == TYPE_FLOAT and float(v) == floorf(float(v)) and absf(float(v)) < 1e15:
		return int(v)
	return v
