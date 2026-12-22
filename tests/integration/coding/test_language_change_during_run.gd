extends GdUnitTestSuite
## (P8-N N8 — 계획 ID 없음, 회귀 시험) REQ-EXEC-022의 상황 가운데 **언어 변경**: 실행 도중 언어를 바꿔도 실행이 멈추거나 처음으로 돌아가지 않고,
## 결과가 같고, 화면 글이 새 언어로 바뀐다(UI_UX_SPEC 6.13절 "실행은 영향 없음" · 9.2절). ES 시험 열다섯에 이 상황만 없었다(R-γ 2차 1절 끝).
## ① 아이의 길: 일시정지 → 설정 → 언어 카드 → 닫기 → 계속하기 ② 멈추지 않고 실행 중에 여러 번 ③ 한 단계 모드의 까닭 말풍선이 열린 채 ④ 실패 패널이 열린 채.
## 결과의 기준 = 같은 프로그램을 화면 없이 돌린 것(HeadlessRunner). 글의 기준 = 글 파일.
## 실물: 셸 · 퍼즐 화면 · 일시정지 메뉴 · 설정 화면 · SettingsService · 번역 서버. 대역: TestServices(시계 · 저장소), 잠금은 개발용 무시(allow_locked).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const Puzzle := preload("res://tests/integration/coding/puzzle_screen_support.gd")
const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const W3: StringName = &"mystery_forest.s08"         # 조건 · 될 때까지 반복 · 친구에게 건네기 — 한 단계의 까닭 글이 많다
const W4: StringName = &"space_adventure.s12"        # 함수 · 변수 · 연료 — 실행 중 꼬리표와 값 띠
const OTHER: Dictionary = {"ko": "en", "en": "ko"}

var _p: P4Shell = null
var _texts: Dictionary = {}          # 로케일 → {키: 글}(Core + 모듈 전부)
var _hangul := RegEx.new()


func before() -> void:
	_hangul.compile("[가-힣]")
	for loc: String in OTHER.keys():
		var all: Dictionary = {}
		for f: String in DirAccess.get_files_at("res://localization/%s" % loc):
			if f.ends_with(".json"):
				all.merge(JSON.parse_string(FileAccess.get_file_as_string("res://localization/%s/%s" % [loc, f]))["messages"])
		for m: String in DirAccess.get_directories_at("res://modules"):
			all.merge(JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/locales/%s.json" % [m, loc]))["messages"])
		_texts[loc] = all


func after_test() -> void:
	if _p != null:
		_p.services().stage_manager.allow_locked = false
		var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()
	assert_bool(get_tree().paused).is_false()


## main_blocks > 0 = 기준 해답의 앞쪽 블록 그만큼만(함수 · 변수는 그대로)
func _open(stage_id: StringName, main_blocks: int = 0) -> void:
	_p = P4Shell.new()
	await _p.open(self)
	_p.services().stage_manager.allow_locked = true
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id)).is_true()
	var program: Dictionary = _p.reference_program(stage_id)
	if main_blocks > 0:
		program["main"].resize(main_blocks)
	var filled: Result = ProgramFill.fill(_p.session().get_program(), program)
	assert_bool(filled.ok).override_failure_message(str(filled.error)).is_true()
	await _p.sh.frames(2)
	assert_str(_locale()).is_equal("ko")


func _locale() -> String:
	return _p.services().localization.get_locale()


func _reference() -> Dictionary:
	var s: StageSession = _p.session()
	return Puzzle.signature(HeadlessRunner.new(_p.services().blocks, _p.services().mechanics).run(s.stage, s.get_program().duplicate_deep(),
			s.get_limits()))


## 퍼즐 화면에 지금 보이는 글 [{shown, key, name_arg}] — 라벨 · 단추 + 블록에 직접 그리는 꼬리표
func _visible() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: Dictionary in ShellFixture.visible_texts(_p.screen):
		var node: Node = get_tree().root.get_node_or_null(NodePath(String(d["path"])))
		var args: Dictionary = (node as LocText).get_args() if node is LocText else {}
		out.append({"shown": d["shown"], "key": d["key"], "args": args})
	for t: Node in _p.screen.find_children("Tag_*", "Control", true, false):
		if (t as Control).is_visible_in_tree():
			out.append({"shown": t.call(&"shown_text"), "key": "", "args": {}})
	return out


## 화면의 모든 글이 이 언어인가 → 다른 언어로 남은 글 줄. 이름이 끼워진 문장(item · npc · name)의 **이름**은 다음에 그릴 때 바뀐다(정본 9.2절 2 —
## N-J10이 정한 것)라 그 문장은 이름 앞뒤만 본다
func _leftovers(loc: String) -> PackedStringArray:
	var out := PackedStringArray()
	var mine: Dictionary = _texts[loc]
	var theirs: Dictionary = _texts[OTHER[loc]]
	var seen: int = 0
	for t: Dictionary in _visible():
		var shown: String = t["shown"]
		var key: String = t["key"]
		var args: Dictionary = t["args"]
		var named: bool = args.has("item") or args.has("npc") or args.has("name")
		if mine.has(key):
			seen += 1
			if String(mine[key]).format(args) != shown.replace("\n", " "):
				out.append("%s shows \"%s\", the %s text is \"%s\"" % [key, shown, loc, String(mine[key]).format(args)])
			continue
		if loc == "en" and not named and _hangul.search(shown) != null:
			out.append("\"%s\" is still Korean" % shown)
		elif theirs.values().has(shown) and not mine.values().has(shown):
			out.append("\"%s\" is still in the old language" % shown)
	if seen < 10:
		out.append("only %d sentences with a key were visible — the check saw nothing" % seen)
	return out


func _switch_directly(loc: String) -> void:
	assert_bool(_p.services().settings.set_locale(loc).ok).is_true()
	await _p.sh.frames(2)


## ① 걷는 도중 일시정지 → 설정에서 English → 닫기 → 계속하기: 멈춘 자리에서 이어 가고, 결과 · 끝 자리가 같고, 글은 영어, 성공 말도 영어
func test_child_changes_the_language_from_the_pause_menu_mid_run() -> void:
	await _open(W4)
	var want: Dictionary = _reference()
	assert_str(String(want["ended_by"])).is_equal("finished")
	_p.set_speed(3.0)
	var runs: Array[int] = [0]
	_p.session().run_started.connect(func(_g: int, _by: StringName) -> void: runs[0] += 1)
	_p.press_run()
	assert_bool(await _p.wait_walking()).is_true()
	assert_array(Array(_leftovers("ko"))).is_empty()
	var done: int = _p.session().get_debugger().get_trace().size()
	var menu: Control = await _p.open_pause()
	assert_object(menu).is_not_null()
	(menu.find_child("Settings", true, false) as Button).pressed.emit()
	await _p.sh.frames(2)
	var settings: Control = _p.sh.ui().get_top_screen()
	settings.call(&"select_tab", &"language")
	settings.call(&"press_locale", "en")
	await _p.sh.frames(2)
	assert_str(_locale()).is_equal("en")
	assert_bool(_p.sh.input().trigger(&"ui_back")).is_true()               # 설정 닫기
	await _p.sh.frames(2)
	assert_object(_p.pause_menu()).override_failure_message("settings did not close back to the pause menu").is_not_null()
	assert_int(_p.session().get_debugger().get_trace().size()).override_failure_message("the program moved while paused").is_equal(done)
	(_p.pause_menu().find_child("Resume", true, false) as Button).pressed.emit()
	await _p.sh.frames(2)
	assert_array(Array(_leftovers("en"))).override_failure_message("\n".join(_leftovers("en"))).is_empty()
	assert_bool(await _p.wait_end()).override_failure_message("run did not end (%s)" % _p.state_name()).is_true()
	assert_int(runs[0]).override_failure_message("the run was started again").is_equal(1)
	assert_dict(Puzzle.signature(_p.controller().get_last_report())).is_equal(want)
	var line: String = String(_texts["en"][String(_p.session().stage.stage_id).replace(".", ".stage.") + ".success"])
	assert_array(_visible().map(func(t: Dictionary) -> String: return t["shown"])).override_failure_message(
			"the success line is not in English").contains([line])


## ② 실행하는 동안 멈추지 않고 언어를 몇 번이고 바꾼다 — 바꿀 때마다 화면 글 전부가 그 언어, 실행은 한 번도 멈추지 않음
func test_switching_back_and_forth_while_it_runs() -> void:
	await _open(W4)
	var want: Dictionary = _reference()
	var c: ExecutionController = _p.controller()
	_p.set_speed(3.0)
	_p.press_run()
	assert_bool(await _p.wait_walking()).is_true()
	var switches: int = 0
	var stopped: PackedStringArray = PackedStringArray()
	while not P4Shell.END_STATES.has(c.get_state()) and switches < 40:
		var next: String = OTHER[_locale()]
		await _switch_directly(next)
		switches += 1
		if c.get_state() == ExecutionController.State.PAUSED or c.get_state() == ExecutionController.State.IDLE:
			stopped.append("%d: %s" % [switches, _p.state_name()])
		if switches <= 6 and not P4Shell.END_STATES.has(c.get_state()):
			assert_array(Array(_leftovers(next))).override_failure_message("switch %d\n%s" % [switches, "\n".join(_leftovers(next))]).is_empty()
		await _p.sh.frames(10)
	assert_int(switches).is_greater(5)
	assert_array(Array(stopped)).is_empty()
	assert_bool(await _p.wait_end()).is_true()
	assert_dict(Puzzle.signature(c.get_last_report())).is_equal(want)


## ③ 한 단계 모드로 까닭 말풍선이 떠 있을 때 바꾼다 — 열린 채로 새 언어가 되고, 저절로 한 단계 더 가지 않고, 다음 단계는 그대로 이어진다
func test_switching_with_the_reason_bubble_open() -> void:
	await _open(W3)
	var want: Dictionary = _reference()
	_p.set_speed(3.0)
	var c: ExecutionController = _p.controller()
	var reasons: int = 0
	for i: int in range(200):
		if P4Shell.END_STATES.has(c.get_state()):
			break
		_p.press_step()
		assert_bool(await _p.wait_until(func() -> bool: return c.get_state() == ExecutionController.State.PAUSED or P4Shell.END_STATES.has(c.get_state()))) \
				.override_failure_message("step %d hangs in %s" % [i, _p.state_name()]).is_true()
		if P4Shell.END_STATES.has(c.get_state()):
			break
		if _p.session().get_debugger().get_step_info().condition == null or reasons >= 4:
			continue
		reasons += 1                                    # 조건을 판단한 단계 — 까닭 글이 떠 있다
		var steps: int = _p.session().get_debugger().get_trace().size()
		var next: String = OTHER[_locale()]
		await _switch_directly(next)
		assert_array(Array(_leftovers(next))).override_failure_message("step %d\n%s" % [i, "\n".join(_leftovers(next))]).is_empty()
		assert_int(_p.session().get_debugger().get_trace().size()).override_failure_message("a step ran by itself").is_equal(steps)
	assert_int(reasons).is_equal(4)
	assert_dict(Puzzle.signature(c.get_last_report())).is_equal(want)


## ④ 실패 패널이 열린 채 바꾸면 패널도 새 언어(정본 9.2절 4)
func test_switching_with_the_failure_panel_open() -> void:
	await _open(W4, 1)
	_p.set_speed(3.0)
	_p.press_run()
	assert_bool(await _p.wait_end()).is_true()
	assert_int(_p.controller().get_state()).is_equal(ExecutionController.State.FAILED)
	var panel: Control = _p.screen.board_frame.get_overlay().failure_panel
	assert_bool(panel.visible).is_true()
	for loc: String in ["en", "ko"]:
		await _switch_directly(loc)
		assert_bool(panel.visible).is_true()
		assert_array(Array(_leftovers(loc))).override_failure_message("\n".join(_leftovers(loc))).is_empty()
