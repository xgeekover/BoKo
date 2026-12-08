extends GdUnitTestSuite
## 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창 1920×1080으로 돌린다, XML = build/ci/<run_id>/gdunit_wnd/).
## SCN-03(REQ-PROC-131 블록 생성 및 연결 성공 — TEST_PLAN §3.14): 팔레트 → 프로그램 끌어 놓기 · 탭 추가(삽입 커서) · 삭제 ·
##   허용 안 된 자리 놓기 → 원위치(UI_UX_SPEC §5.3).
## **실물**: 실제 창·렌더러·GUI 입력 경로(Viewport.push_input — 마우스를 누른 컨트롤이 끌기 동안 움직임·떼기를 받는 엔진 동작 그대로),
##   BlockEditor 전부(PaletteView·ProgramAreaView·BlockView·DropResolver·InsertCursor·BlockCounter), 실제 blocks.json 레지스트리,
##   ProgramModel 편집 모델(P3-A — drop_targets·tap_target·커서·되돌리기), 실제 ko 카탈로그(TestServices real_catalogs)·ThemeFactory.
## **대역**: 없음. 화면 루트(CodingEditorScreen — P3-V)·실행 엔진은 띄우지 않는다(편집기 단독 — 편집 연산만 보는 시나리오).
## 도우미: tests/unit/presentation/editor_blocks/editor_driver.gd(headless 편집기 시험과 같은 입력 흉내).

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right", "jump", "repeat_times", "if", "sense_blocked"]}

var _d: D = null
## (P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보) 창 그리기 지킴이(tests/support/window_draw_guard.gd): 시험마다 창을 되살린 뒤 몇 프레임 안에
## window_can_draw()가 거짓이면 준비를 건너뛰고 시험 몸통 첫 줄에서 "창 실행 대기"로 바로 실패한다(GdUnit 300 s 한도까지 기다리지 않는다).
var _draw: String = ""


func before_test() -> void:
	_draw = await WindowDrawGuard.restore(get_tree())
	if not _draw.is_empty():
		return
	_d = D.new()
	await _d.open(self, PALETTE, {}, "ko")


## 유령이 사라지기를 기다리는 상한(애니메이션 최장 0.25 s의 여러 배 — 부하가 높을 때만 닿는다)
const GHOST_WAIT_MAX_S: float = 5.0


func after_test() -> void:
	if _d != null:
		await _d.close()
	_d = null


func _ghosts() -> int:
	return _d.editor.find_children("*Ghost", "", true, false).size()


## (P3-J — Q-H2, Queen D-063) 고정 벽시계 기다림 대신 "유령이 0이 될 때까지"(상한 GHOST_WAIT_MAX_S — 부하가 높아 프레임이 늦어도
## 흔들리지 않게). 기대는 그대로(유령 0) — 상한을 넘으면 그때의 유령 수로 아래 단언이 실패한다
func _until_no_ghosts() -> void:
	var t0: int = Time.get_ticks_msec()
	while _ghosts() > 0 and Time.get_ticks_msec() - t0 < int(GHOST_WAIT_MAX_S * 1000.0):
		await get_tree().process_frame


func _rect(c: Control) -> Rect2:
	return c.get_global_rect()


## @test-id SCN-03
func test_block_editor_drag_and_tap() -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("SCN-03 must run with a real window (W1)").is_true()
	var ed: BlockEditor = _d.editor
	var area: Rect2 = _rect(ed.program_area)
	# ---------------------------------------------------------------- ① 팔레트 → 프로그램 끌어 놓기
	var from: Vector2 = await _d.tile_center(&"move_forward")
	_d.press(from)
	await _d.frames(2)
	_d.move(from + Vector2(-5.0, 0.0))                      # 8 px 안 — 아직 끌기 아님(탭 후보)
	await _d.frames(2)
	assert_bool(ed.is_dragging()).is_false()
	for i: int in range(1, 13):
		_d.move(from.lerp(_d.main_gap_point(0), float(i) / 12.0))
		await _d.frames(1)
	assert_bool(ed.is_dragging()).is_true()
	assert_int(_ghosts()).is_equal(1)                         # 끄는 블록이 포인터를 따라온다
	_d.release(_d.main_gap_point(0))
	await _d.frames(4)
	assert_bool(ed.is_dragging()).is_false()
	assert_array(_d.main_ids()).is_equal(["move_forward"])
	assert_array(_d.signals).contains(["program_changed"])
	var mf: String = ed.get_program().get_main()[0].node_id
	assert_bool(area.encloses(_rect(_d.head(mf)))).override_failure_message("dropped block must be drawn inside ProgramArea").is_true()
	assert_int(ed.program_area.counter.used).is_equal(1)
	# ---------------------------------------------------------------- ② 탭 추가 — 삽입 커서 자리, 커서가 따라간다
	await _d.click(_d.tile(&"repeat_times"))                  # 커서 = main 끝 → 반복이 뒤에, 커서는 반복 몸통 안(ED-CUR2)
	assert_array(_d.main_ids()).is_equal(["move_forward", "repeat_times"])
	var rep: String = ed.get_program().get_main()[1].node_id
	await _d.frames(3)
	var cur: InsertCursor = ed.program_area.cursor
	assert_bool(cur.is_bar()).is_true()
	var body: BlockView.RailList = ed.block_view(rep).lists[0]
	assert_bool(_rect(body).grow(4.0).has_point(cur.get_global_rect().position)).override_failure_message(
			"cursor bar %s should sit in the repeat body %s" % [cur.get_global_rect(), _rect(body)]).is_true()
	await _d.click(_d.tile(&"turn_right"))                    # 커서 자리 = 반복 몸통
	assert_array(_d.body_ids(rep)).is_equal(["turn_right"])
	await _d.click(ed.program_area.start_tile)                # "시작" → 커서 맨 앞
	await _d.click(_d.tile(&"jump"))
	assert_array(_d.main_ids()).is_equal(["jump", "move_forward", "repeat_times"])
	await _until_no_ghosts()              # 날아가는 궤적(250 ms)이 끝나면 유령 없음
	assert_int(_ghosts()).is_equal(0)
	assert_int(ed.program_area.counter.used).is_equal(4)
	# ---------------------------------------------------------------- ③ 허용 안 된 자리 — 팔레트 블록: 감지(◇) 블록을 문장 틈에
	var before: Dictionary = ed.get_program().to_dict()
	await _d.drag_hold(await _d.tile_center(&"sense_blocked"), _d.main_gap_point(1))
	assert_bool(ed.is_dragging()).is_true()
	assert_str(ed.last_notice_key()).is_equal("core.editor.drop.wrong_context")   # 놓기 전에 이유 꼬리표
	_d.release(_d.main_gap_point(1))
	await _until_no_ghosts()
	assert_dict(ed.get_program().to_dict()).is_equal(before)
	assert_int(_ghosts()).is_equal(0)                         # 팔레트로 돌아가 사라짐 — 떠 있는 블록 없음(ED-R2)
	# ---------------------------------------------------------------- ④ 허용 안 된 자리 — 프로그램 블록: 반복을 자기 몸통 안으로 → 원위치
	var rep_head: Control = _d.head(rep)
	var home: Rect2 = _rect(rep_head)
	var into: Vector2 = _d.list_gap_point(rep, &"body", 1) + Vector2(36.0, 0.0)
	await _d.drag_hold(_d.point_in(rep_head, Vector2(60.0, 30.0)), into)
	assert_float(ed.block_view(rep).modulate.a).is_less(1.0)  # 끄는 동안 제자리는 흐리게 남는다
	_d.release(into)
	await _until_no_ghosts()
	assert_dict(ed.get_program().to_dict()).is_equal(before)
	assert_str(ed.last_notice_key()).is_equal("core.editor.drop.into_itself")
	assert_int(_ghosts()).is_equal(0)
	assert_float(ed.block_view(rep).modulate.a).is_equal(1.0)
	assert_vector(_rect(_d.head(rep)).position).is_equal_approx(home.position, Vector2(0.5, 0.5))
	# 놓을 곳이 없는 데(편집기 위쪽 바깥)에 놓아도 원위치 — 지워지지 않는다
	await _d.drag(_d.point_in(_d.head(mf), Vector2(60.0, 30.0)), Vector2(area.get_center().x, area.position.y - 80.0))
	await _until_no_ghosts()
	assert_dict(ed.get_program().to_dict()).is_equal(before)
	assert_int(_ghosts()).is_equal(0)
	# ---------------------------------------------------------------- ⑤ 삭제 — 휴지통에 끌어 놓기 · 도구 띠 [빼기] · 되돌리기
	var jump_id: String = ed.get_program().get_main()[0].node_id
	await _d.drag_hold(_d.point_in(_d.head(jump_id), Vector2(60.0, 30.0)), _d.center_of(ed.trash_area()))
	assert_bool(ed.trash_area().is_visible_in_tree()).is_true()  # 끄는 동안만 나타나는 휴지통(96×96)
	_d.release(_d.center_of(ed.trash_area()))
	await _d.frames(3)
	assert_array(_d.main_ids()).is_equal(["move_forward", "repeat_times"])
	assert_bool(ed.trash_area().visible).is_false()
	await _d.click(_d.head(rep))
	await _d.frames(3)
	var remove_tool: Control = ed.selection_tool(&"remove")
	assert_bool(remove_tool.is_visible_in_tree()).is_true()
	await _d.click(remove_tool)                               # 반복 + 안쪽 = 블록 2개 → "블록 2개를 뺐어 · 되돌리기"
	assert_array(_d.main_ids()).is_equal(["move_forward"])
	assert_str(ed.last_notice_key()).is_equal("core.ui.toast.removed")
	assert_int(ed.program_area.counter.used).is_equal(1)
	await _d.click(ed.program_area.undo_button)               # ↶ — 같은 ID로 돌아온다(ED-R1)
	assert_array(_d.main_ids()).is_equal(["move_forward", "repeat_times"])
	assert_str(ed.get_program().get_main()[1].node_id).is_equal(rep)
	await _until_no_ghosts()
	assert_int(_ghosts()).is_equal(0)
