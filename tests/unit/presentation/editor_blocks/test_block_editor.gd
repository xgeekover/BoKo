extends GdUnitTestSuite
## 블록 편집기(BlockEditor) headless 시험 — 계획 ID 없음(P3-F 단위·통합 확인. 계획 ID SCN-03은 창 모드 `tests/ui/test_block_editor_scenarios.gd`).
## 실물: BlockEditor·PaletteView·ProgramAreaView·BlockView·DropResolver·ParamPopover·NamePicker(presentation/editor) + 실제 blocks.json
## 레지스트리 + ProgramModel 편집 모델(P3-A) + ThemeFactory. 입력 = 실제 GUI 길(Viewport.push_input — editor_driver.gd).
## 대역: 없음(문장 카탈로그를 넣지 않아 라벨은 키 — 시험은 키를 본다). 움직임 줄이기 끔(실제 트윈 — 짧게 기다림).

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const P := preload("res://tests/support/program_builder.gd")
const UiCheck := preload("res://tools/development/ui_check.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right", "jump", "repeat_times", "if", "sense_blocked", "function_define",
		"function_call"], "max_functions": 2}

var _d: D = null


func before_test() -> void:
	_d = D.new()


func after_test() -> void:
	await _d.close()
	_d = null


## 탭 추가(§5.2 b): 삽입 커서 자리 → 커서가 그 뒤. ㄷ자면 몸통 안, "만약"이면 ◇ 칸(ED-CUR2), 감지 블록은 그 칸에(ED-CUR3)
func test_tap_adds_at_cursor_and_follows_cursor_rules() -> void:
	await _d.open(self, PALETTE)
	await _d.click(_d.tile(&"move_forward"))
	await _d.click(_d.tile(&"turn_right"))
	assert_array(_d.main_ids()).is_equal(["move_forward", "turn_right"])
	await _d.click(_d.tile(&"repeat_times"))
	var rep: String = _d.editor.get_program().get_main()[2].node_id
	var cur: SlotAddress = _d.editor.get_program().get_cursor()
	assert_str(cur.parent_id).is_equal(rep)
	assert_str(String(cur.slot)).is_equal("body")
	await _d.click(_d.tile(&"jump"))
	assert_array(_d.body_ids(rep)).is_equal(["jump"])
	await _d.click(_d.tile(&"if"))
	var if_id: String = _d.editor.get_program().find_node(rep).body[1].node_id
	cur = _d.editor.get_program().get_cursor()
	assert_str(cur.parent_id).is_equal(if_id)
	assert_str(String(cur.slot)).is_equal("condition")
	await _d.click(_d.tile(&"sense_blocked"))
	var cond: ProgramNode = _d.editor.get_program().find_node(if_id).condition
	assert_object(cond).is_not_null()
	assert_str(String(cond.block_id)).is_equal("sense_blocked")
	assert_int(_d.signals.count("program_changed")).is_equal(6)


## 감지 블록을 탭했는데 맞는 빈칸이 없으면 거절(ED-CUR3 — "이 블록은 빈칸(◇)에 끼워 줘"), 프로그램 그대로
func test_tap_expression_without_slot_is_refused() -> void:
	await _d.open(self, PALETTE)
	await _d.click(_d.tile(&"move_forward"))
	var before: Dictionary = _d.editor.get_program().to_dict()
	await _d.click(_d.tile(&"sense_blocked"))
	assert_dict(_d.editor.get_program().to_dict()).is_equal(before)
	assert_str(_d.editor.last_notice_key()).is_equal("core.editor.tap.need_slot")


## 끌어다 놓기(§5.2 a)와 탭은 같은 연산 — 같은 순서로 넣으면 같은 프로그램(REQ-BLOCK-002 수용 기준)
func test_drag_and_tap_build_the_same_program() -> void:
	await _d.open(self, PALETTE)
	await _d.drag(await _d.tile_center(&"move_forward"), _d.main_gap_point(0))
	assert_array(_d.main_ids()).is_equal(["move_forward"])
	await _d.drag(await _d.tile_center(&"repeat_times"), _d.main_gap_point(1))
	var rep: String = _d.editor.get_program().get_main()[1].node_id
	await _d.drag(await _d.tile_center(&"jump"), _d.list_gap_point(rep, &"body", 0))
	await _d.drag(await _d.tile_center(&"turn_right"), _d.main_gap_point(0))
	var dragged: Dictionary = _d.editor.get_program().to_dict()
	assert_array(_d.main_ids()).is_equal(["turn_right", "move_forward", "repeat_times"])
	assert_array(_d.body_ids(rep)).is_equal(["jump"])
	await _d.close()
	# 같은 결과를 탭으로: 커서를 옮겨 가며
	_d = D.new()
	await _d.open(self, PALETTE)
	await _d.click(_d.tile(&"move_forward"))
	await _d.click(_d.tile(&"repeat_times"))
	await _d.click(_d.tile(&"jump"))
	await _d.click(_d.editor.program_area.start_tile)
	await _d.click(_d.tile(&"turn_right"))
	var tapped: Dictionary = _d.editor.get_program().to_dict()
	assert_array((tapped["main"] as Array).map(func(n: Dictionary) -> String: return String(n["block_id"]))).is_equal(
			(dragged["main"] as Array).map(func(n: Dictionary) -> String: return String(n["block_id"])))
	assert_int(_d.editor.block_count()).is_equal(4)


## 놓을 수 없는 자리(식 블록을 문장 틈에) → 연산 없음, 이유 = core.editor.drop.wrong_context, 유령은 돌아가 사라진다(ED-R2)
func test_invalid_drop_returns_without_edit() -> void:
	await _d.open(self, PALETTE, P.main([P.move(1)]))
	var before: Dictionary = _d.editor.get_program().to_dict()
	await _d.drag_hold(await _d.tile_center(&"sense_blocked"), _d.main_gap_point(1))
	assert_bool(_d.editor.is_dragging()).is_true()
	assert_str(_d.editor.last_notice_key()).is_equal("core.editor.drop.wrong_context")
	_d.release(_d.main_gap_point(1))
	await _d.seconds(BlockEditor.RETURN_SEC + 0.15)
	assert_bool(_d.editor.is_dragging()).is_false()
	assert_dict(_d.editor.get_program().to_dict()).is_equal(before)
	assert_int(_d.editor.find_children("Ghost", "", true, false).size()).is_equal(0)


## 프로그램 블록을 자기 안으로 옮기기 → into_itself, 그대로(원위치 — 지워지지 않음)
func test_move_into_itself_is_refused() -> void:
	await _d.open(self, PALETTE, P.main([P.repeat(2, [P.move(1)]), P.jump()]))
	var before: Dictionary = _d.editor.get_program().to_dict()
	var h: Control = _d.head("n1")
	await _d.drag(_d.point_in(h, Vector2(60.0, 30.0)), _d.list_gap_point("n1", &"body", 1) + Vector2(36.0, 0.0))
	await _d.seconds(BlockEditor.RETURN_SEC + 0.1)
	assert_dict(_d.editor.get_program().to_dict()).is_equal(before)
	assert_str(_d.editor.last_notice_key()).is_equal("core.editor.drop.into_itself")
	assert_float(_d.editor.block_view("n1").modulate.a).is_equal(1.0)


## 프로그램 블록 옮기기(같은 node_id) — 맨 뒤 블록을 맨 앞으로
func test_drag_moves_program_block_keeping_id() -> void:
	await _d.open(self, PALETTE, P.main([P.move(1), P.right(), P.jump()]))
	var h: Control = _d.head("n3")
	await _d.drag(_d.point_in(h, Vector2(60.0, 30.0)), _d.main_gap_point(0) + Vector2(36.0, 0.0))
	assert_array(_d.main_ids()).is_equal(["jump", "move_forward", "turn_right"])
	assert_str(_d.editor.get_program().get_main()[0].node_id).is_equal("n3")


## 지우기 ① 휴지통에 놓기 ② 팔레트 위에 놓기 ③ 선택 + Delete ④ 도구 띠 [빼기] — 되돌리기 한 번이면 같은 ID로 돌아온다(ED-R1)
func test_remove_by_trash_palette_key_and_tool() -> void:
	await _d.open(self, PALETTE, P.main([P.move(1), P.right(), P.jump(), P.move(2)]))
	await _d.drag_hold(_d.point_in(_d.head("n1"), Vector2(60.0, 30.0)), _d.center_of(_d.editor.trash_area()))
	assert_bool(_d.editor.trash_area().visible).is_true()
	_d.release(_d.center_of(_d.editor.trash_area()))
	await _d.frames(3)
	assert_array(_d.main_ids()).is_equal(["turn_right", "jump", "move_forward"])
	await _d.drag(_d.point_in(_d.head("n2"), Vector2(60.0, 30.0)), _d.center_of(_d.editor.palette_view))
	assert_array(_d.main_ids()).is_equal(["jump", "move_forward"])
	await _d.click(_d.head("n3"))
	assert_str(_d.editor.selected_node_id()).is_equal("n3")
	await _d.key(KEY_DELETE)
	assert_array(_d.main_ids()).is_equal(["move_forward"])
	await _d.click(_d.head("n4"))
	await _d.frames(2)
	var tool: Control = _d.editor.selection_tool(&"remove")
	assert_bool(tool.is_visible_in_tree()).is_true()
	await _d.click(tool)
	assert_array(_d.main_ids()).is_empty()
	assert_bool(_d.editor.get_program().undo()).is_true()
	assert_str(_d.editor.get_program().get_main()[0].node_id).is_equal("n4")


## 숫자 칩 → 말풍선(§5.5): ＋ 누를 때마다 바로 바뀌고, 범위 끝에서 멈춤, 연 동안 바꾼 것 = 되돌리기 1칸
func test_param_popover_steps_and_merges_undo() -> void:
	await _d.open(self, PALETTE, P.main([P.move(8)]))
	var chip: Control = _d.head("n1").find_child("Chip_steps", true, false) as Control
	await _d.click(chip)
	assert_bool(_d.editor.popover.is_open()).is_true()
	var plus: Control = _d.editor.popover.step_button(1)
	await _d.click(plus)
	assert_int(int(_d.editor.get_program().find_node("n1").params["steps"])).is_equal(9)
	await _d.click(plus)                        # move_forward.steps 최대 9 — 그대로
	assert_int(int(_d.editor.get_program().find_node("n1").params["steps"])).is_equal(9)
	await _d.click(_d.editor.popover.step_button(-1))
	await _d.click(_d.editor.popover.step_button(-1))
	await _d.click(_d.editor.popover.step_button(-1))
	assert_int(int(_d.editor.get_program().find_node("n1").params["steps"])).is_equal(6)
	assert_bool(_d.editor.popover.step_button(-10).visible).is_false()    # 범위 1~9 — ±10 없음
	await _d.key(KEY_ESCAPE)
	assert_bool(_d.editor.popover.is_open()).is_false()
	assert_bool(_d.editor.get_program().undo()).is_true()                 # 한 번에 연 때의 값(8)으로 — 9·8·7·6 네 칸이 아니다
	assert_int(int(_d.editor.get_program().find_node("n1").params["steps"])).is_equal(8)
	assert_bool(_d.editor.get_program().can_undo()).is_false()


## 실행 중 잠금(§6.6): 탭·끌기·칩·되돌리기 → 편집 없음 + "멈추고 고쳐 볼까?" + [멈추기] = stop_requested. 풀면 다시 된다
func test_locked_editor_refuses_edits_and_offers_stop() -> void:
	await _d.open(self, PALETTE, P.main([P.move(1)]))
	_d.editor.set_locked(true)
	await _d.frames(2)
	var before: Dictionary = _d.editor.get_program().to_dict()
	await _d.click(_d.tile(&"jump"))
	assert_dict(_d.editor.get_program().to_dict()).is_equal(before)
	assert_str(_d.editor.last_notice_key()).is_equal("core.editor.drop.edit_locked")
	await _d.drag(_d.point_in(_d.head("n1"), Vector2(60.0, 30.0)), _d.center_of(_d.editor.trash_area()) + Vector2(0.0, -200.0))
	assert_dict(_d.editor.get_program().to_dict()).is_equal(before)
	var stop: Button = _d.editor.find_child("BubbleAction", true, false) as Button
	assert_bool(stop.is_visible_in_tree()).is_true()
	await _d.click(stop)
	assert_array(_d.signals).contains(["stop_requested"])
	_d.editor.set_locked(false)
	await _d.frames(2)
	await _d.click(_d.tile(&"jump"))
	assert_array(_d.main_ids()).is_equal(["move_forward", "jump"])


## 블록 수 칩 = count_blocks(§5.8) — 한도 도달이면 주황(reached)·팔레트 꺼짐, 탭하면 거절(이유 max_blocks)
func test_counter_and_max_blocks() -> void:
	var pal: Dictionary = PALETTE.duplicate(true)
	pal["max_blocks"] = 2
	await _d.open(self, pal, P.main([P.move(1)]))
	assert_int(_d.editor.program_area.counter.used).is_equal(1)
	await _d.click(_d.tile(&"jump"))
	assert_int(_d.editor.program_area.counter.used).is_equal(2)
	assert_str(String(_d.editor.program_area.counter.state())).is_equal("reached")
	var before: Dictionary = _d.editor.get_program().to_dict()
	await _d.click(_d.tile(&"turn_right"))
	assert_dict(_d.editor.get_program().to_dict()).is_equal(before)
	assert_str(_d.editor.last_notice_key()).is_equal("core.editor.palette.max_blocks")


## 이름 고르기(§5.10): 함수 만들기 → 이름 칩 → 그림 이름 8개 중 고르기(set_param label_key) — 타이핑 없음
func test_function_name_picker() -> void:
	await _d.open(self, PALETTE)
	await _d.click(_d.tile(&"function_define"))
	var fns: Array[ProgramNode] = _d.editor.get_program().get_functions()
	assert_int(fns.size()).is_equal(1)
	var fid: String = fns[0].node_id
	assert_str(str(fns[0].params["label_key"])).is_equal("core.func.preset_a")
	await _d.frames(2)
	assert_object(_d.tile(&"function_call", "f1")).is_not_null()       # 팔레트 "내 함수"에 부르기 타일
	var chip: Control = _d.head(fid).find_child("Name_label_key", true, false) as Control
	await _d.click(chip)
	assert_bool(_d.editor.picker.is_open()).is_true()
	assert_int(_d.editor.picker.cells().size()).is_equal(8)
	await _d.click(_d.editor.picker.cells()[3])
	assert_str(str(_d.editor.get_program().find_node(fid).params["label_key"])).is_equal("core.func.preset_d")


## 키보드만으로(§5.11): 팔레트 ↓·Enter = 넣기 · 프로그램 ↑↓ = 선택 · Alt+↑ = 옮기기 · Ctrl+D = 복사 · Ctrl+Z = 되돌리기
func test_keyboard_only_editing() -> void:
	await _d.open(self, PALETTE)
	_d.editor.palette_view.grab_focus()
	await _d.frames(1)
	await _d.key(KEY_ENTER)                        # 첫 타일 = move_forward
	await _d.key(KEY_DOWN)
	await _d.key(KEY_ENTER)                        # turn_right
	assert_array(_d.main_ids()).is_equal(["move_forward", "turn_right"])
	_d.editor.program_area.grab_focus()
	await _d.frames(1)
	await _d.key(KEY_DOWN)
	assert_str(_d.editor.selected_node_id()).is_equal("n1")
	await _d.key(KEY_DOWN)
	assert_str(_d.editor.selected_node_id()).is_equal("n2")
	await _d.key(KEY_UP, false, false, true)       # Alt+↑
	assert_array(_d.main_ids()).is_equal(["turn_right", "move_forward"])
	await _d.key(KEY_D, true)                      # Ctrl/Cmd+D
	assert_array(_d.main_ids()).is_equal(["turn_right", "turn_right", "move_forward"])
	await _d.key(KEY_Z, true)
	assert_array(_d.main_ids()).is_equal(["turn_right", "move_forward"])
	# (P3-J — R-β R23) Ctrl/Cmd+Shift+Z = 다시하기(되돌리기가 아니다) — 진짜 키 이벤트
	await _d.key(KEY_Z, true, true)
	assert_array(_d.main_ids()).is_equal(["turn_right", "turn_right", "move_forward"])
	await _d.key(KEY_Z, true)
	assert_array(_d.main_ids()).is_equal(["turn_right", "move_forward"])


## ▶ 해 보기(CE IX-1): 팔레트 블록 = main [그 블록](임시 ID), 프로그램 블록 = 같은 node_id. ● 기록하기 켜면 커서 자리에도 넣는다(§11.4)
func test_instant_try_and_record() -> void:
	await _d.open(self, PALETTE, P.main([P.repeat(2, [P.move(1)])]))
	var p1: ProgramModel = _d.editor.instant_program_for_node("n1")
	assert_int(p1.get_main().size()).is_equal(1)
	assert_str(p1.get_main()[0].node_id).is_equal("n1")
	assert_str(String(p1.get_main()[0].body[0].block_id)).is_equal("move_forward")
	# 마우스를 올리면 "해 보기" 단추가 나오고, 누르면 instant_requested
	_d.move(await _d.tile_center(&"jump"), false)
	await _d.frames(2)
	assert_bool(_d.editor.try_button().visible).is_true()
	await _d.click(_d.editor.try_button())
	assert_int(_d.instant_programs.size()).is_equal(1)
	assert_str(String(_d.instant_programs[0].get_main()[0].block_id)).is_equal("jump")
	assert_array(_d.main_ids()).is_equal(["repeat_times"])        # 기록 꺼짐 — 프로그램은 그대로
	await _d.click(_d.editor.program_area.record_button)
	assert_bool(_d.editor.is_recording()).is_true()
	assert_array(_d.signals).contains(["record_toggled:true"])
	_d.move(await _d.tile_center(&"jump"), false)
	await _d.frames(2)
	await _d.click(_d.editor.try_button())
	assert_int(_d.instant_programs.size()).is_equal(2)
	assert_int(_d.editor.get_program().count_block(&"jump")).is_equal(1)
	# (P3-J — R-α A6) 기록 중 해 보기 = **넣은 블록 그대로**(같은 node_id — 화면이 그 블록을 강조), 따로 만든 임시 블록이 아니다
	var jump_id: String = ""
	for n: ProgramNode in _d.editor.get_program().get_main():
		if n.block_id == &"jump":
			jump_id = n.node_id
	assert_str(jump_id).is_not_empty()
	assert_str(_d.instant_programs[1].get_main()[0].node_id).is_equal(jump_id)
	# 실행 중(잠금)에는 단추가 없다(IX-R1)
	_d.editor.set_locked(true)
	_d.move(await _d.tile_center(&"jump"), false)
	await _d.frames(2)
	assert_bool(_d.editor.try_button().visible).is_false()


## 실행 강조(§6.2)·실행 번호(§6.3) — 화면 루트가 넘긴 node_id·counts를 블록 머리·레일 점에
func test_highlight_and_run_counts_marks() -> void:
	await _d.open(self, PALETTE, P.main([P.move(1), P.repeat(2, [P.jump()])]))
	_d.editor.highlight("n3")
	_d.editor.show_run_counts({"n1": {"count": 1, "last_visible_index": 1}, "n3": {"count": 2, "last_visible_index": 4}})
	await _d.frames(1)
	assert_bool((_d.head("n3") as BlockView.Part).highlight).is_true()
	assert_bool((_d.head("n1") as BlockView.Part).highlight).is_false()
	var inner: BlockView.RailList = _d.editor.block_view("n2").lists[0]
	assert_str(inner.highlight_id).is_equal("n3")
	assert_int(int((inner.run_counts["n3"] as Dictionary)["count"])).is_equal(2)
	_d.editor.highlight("")
	await _d.frames(1)
	assert_bool((_d.head("n3") as BlockView.Part).highlight).is_false()


## UX-R05·R06 자기 확인(ui_check 몸통 — UX-A01·A02와 같은 함수): 누를 수 있는 것 ≥ 64(보조 ≥ 48 — ui_aux_target), 서로 ≥ 12, 겹침 없음.
## 실제 en 카탈로그(글자가 더 긴 쪽 — §9.1 레이아웃은 en 기준)
func test_hit_areas_and_spacing_follow_ux_rules() -> void:
	# 팔레트가 스크롤 없이 들어가는 크기(스크롤로 가려진 타일은 검사기가 아래 단추와 "겹침"으로 센다 — 메모 도구 변경 요청)
	var small: Dictionary = {"blocks": ["move_forward", "turn_right", "jump", "repeat_times", "if", "sense_blocked"]}
	await _d.open(self, small, P.main([P.move(2), P.repeat(3, [P.if_(P.blocked(), [P.jump()])])], [P.define("f1", [P.right()])]), "en")
	await _d.frames(3)
	var hits: Array[Control] = UiCheck.hit_controls(_d.editor)
	assert_int(hits.size()).is_greater(10)
	assert_array(Array(UiCheck.min_size_problems(hits, _d.editor, "editor"))).is_empty()
	assert_array(Array(UiCheck.spacing_problems(hits, _d.editor, "editor"))).is_empty()
	var chip: Control = _d.head("n1").find_child("Chip_steps", true, false) as Control
	assert_bool(chip.is_in_group(&"ui_aux_target")).is_true()


## 실행 전 검증 문제(§6.7): 첫 오류에만 말풍선(core.validate.<code>), 오류 자리는 주황 테두리 — 빈 ◇ 칸은 그 칸이. 경고는 표시 안 함
func test_show_issues_flags_first_error_only_bubble() -> void:
	await _d.open(self, PALETTE, P.main([{"block_id": "if", "then": [P.jump()]}, P.repeat(0, [])]))   # n1 만약(◇ 빈칸) · n2 점프 · n3 반복
	await _d.frames(2)
	var empty_slot := ValidationIssue.new()
	empty_slot.code = &"empty_slot"
	empty_slot.node_id = "n1"
	empty_slot.slot = "condition"
	empty_slot.message_key = "core.validate.empty_slot"
	var loop_body := ValidationIssue.new()
	loop_body.code = &"loop_body_required"
	loop_body.node_id = "n3"
	loop_body.message_key = "core.validate.loop_body_required"
	var warn := ValidationIssue.new()
	warn.severity = &"warning"
	warn.code = &"repeat_zero_times"
	warn.node_id = "n2"
	warn.message_key = "core.validate.repeat_zero_times"
	var issues: Array[ValidationIssue] = [empty_slot, loop_body, warn]
	_d.editor.show_issues(issues)
	await _d.frames(1)
	var socket: BlockView.Part = _d.head("n1").find_child("Socket_condition", true, false) as BlockView.Part
	assert_bool(socket.flagged).is_true()
	assert_bool((_d.head("n3") as BlockView.Part).flagged).is_true()
	assert_bool((_d.head("n2") as BlockView.Part).flagged).is_false()
	assert_str(_d.editor.last_notice_key()).is_equal("core.validate.empty_slot")
	var none: Array[ValidationIssue] = []
	_d.editor.show_issues(none)
	assert_bool(socket.flagged).is_false()


## 연산이 거절되면(ED-FN 부르는 블록이 있는 함수 지우기 — function_in_use) 편집 없이 그 이유 문장(없는 키를 보이지 않는다)
func test_refused_operation_shows_reason_key() -> void:
	await _d.open(self, PALETTE, P.main([P.call_fn("f1")], [P.define("f1", [P.jump()])]))
	var fid: String = _d.editor.get_program().get_functions()[0].node_id
	var before: Dictionary = _d.editor.get_program().to_dict()
	var at: Vector2 = _d.point_in(_d.head(fid), Vector2(30.0, 30.0))   # 아이콘 자리(가운데는 이름 칩 — 누르면 이름 고르기)
	_d.press(at)
	await _d.frames(1)
	_d.release(at)
	await _d.frames(2)
	assert_str(_d.editor.selected_node_id()).is_equal(fid)
	await _d.key(KEY_DELETE)
	assert_dict(_d.editor.get_program().to_dict()).is_equal(before)
	assert_str(_d.editor.last_notice_key()).is_equal("core.editor.refuse.function_in_use")


## (P3-J — R-β B11·R20) 움직임 줄이기: 눌러서 넣기가 날아가는 유령 없이 자리만 반짝(§7.7) — 끄면 유령이 날아간다
func test_reduce_motion_tap_add_has_no_flying_ghost() -> void:
	await _d.open(self, PALETTE)
	_d.editor.set_reduce_motion(true)
	await _d.click(_d.tile(&"move_forward"))
	assert_object(_d.editor.find_child("FlyGhost", true, false)).is_null()
	assert_array(_d.main_ids()).is_equal(["move_forward"])
	_d.editor.set_reduce_motion(false)
	var ghosts: Array[int] = [0]
	_d.press(_d.center_of(_d.tile(&"turn_right")))
	_d.release(_d.center_of(_d.tile(&"turn_right")))
	for i: int in range(4):
		await _d.frames(1)
		if _d.editor.find_child("FlyGhost", true, false) != null:
			ghosts[0] += 1
	assert_int(ghosts[0]).override_failure_message("no flying ghost without reduce motion").is_greater(0)
