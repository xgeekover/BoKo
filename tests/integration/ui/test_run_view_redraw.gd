extends GdUnitTestSuite
## 실행 표시 반영의 **다시 그리기 범위** — 계획 ID 없음(회귀 시험, P3-J2 · Queen D-067 K-Q3 창 프레임 회귀).
## 측정(docs/release/perf/2026-12-08_M4-DEV_P3_frame_regression.md): 실행 중 명령마다 화면 반영이 블록 머리 300개·레일 점 목록 150개를 모두 다시
## 그려(BlockEditor._apply_marks) 그 프레임이 10 ms를 넘었고, 같은 발자국 길을 받아도 칸 표시(OverlayMarks)를 다시 그렸다. 고친 뒤 규칙:
##   ① 강조가 A → B로 바뀌면 다시 그리는 것 = A·B 머리 + A·B를 담은 레일 점 목록뿐(나머지 0) — 바뀐 것은 **반드시** 다시 그린다(덜 그림도 실패)
##   ② 실행 번호(get_block_run_counts)가 바뀐 블록을 담은 레일 점 목록만 · 같은 내용의 새 사전이면 아무것도 다시 그리지 않음
##   ③ 칸 표시: 같은 길이면 다시 그리지 않고, 길이 바뀌면 다시 그린다
## 다시 그리기 = CanvasItem `draw` 신호 수(headless에서도 NOTIFICATION_DRAW는 돈다). 그리기 결과 데이터(dot_marks)도 함께 본다.
## 실물: BlockEditor·ProgramAreaView·BlockView·RailList·OverlayMarks + 실제 blocks.json(editor_driver.gd — 편집기 시험 도우미를 읽기만). 대역 없음.

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const P := preload("res://tests/support/program_builder.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right", "jump", "repeat_times"]}

var _d: D = null
var _draws: Dictionary = {}          # 이름 → draw 신호 수


func before_test() -> void:
	_d = D.new()
	_draws.clear()


func after_test() -> void:
	if _d.suite != null:                     # ③은 편집기를 열지 않는다
		await _d.close()
	_d = null


func _watch(name: String, ci: CanvasItem) -> void:
	_draws[name] = 0
	ci.draw.connect(func() -> void: _draws[name] = int(_draws[name]) + 1)


func _reset_counts() -> void:
	for k: Variant in _draws.keys():
		_draws[k] = 0


## 그린 것 이름(수 > 0) — 정렬
func _drawn() -> Array:
	var out: Array = []
	for k: Variant in _draws.keys():
		if int(_draws[k]) > 0:
			out.append(String(k))
	out.sort()
	return out


## main [반복 A{앞으로, 점프}, 앞으로, 반복 B{오른쪽, 앞으로}, 점프, 오른쪽] — 머리 9개 · 레일 점 목록 3개(main · A 몸통 · B 몸통)를 지켜본다
func _open_and_watch() -> Dictionary:
	await _d.open(self, PALETTE, P.main([P.repeat(2, [P.move(1), P.jump()]), P.move(1), P.repeat(2, [P.right(), P.move(1)]), P.jump(), P.right()]))
	var prog: ProgramModel = _d.editor.get_program()
	var main: Array = prog.get_main()
	var ids: Dictionary = {"a": main[0].node_id, "a1": main[0].body[0].node_id, "a2": main[0].body[1].node_id, "m": main[1].node_id,
			"b": main[2].node_id, "b1": main[2].body[0].node_id, "b2": main[2].body[1].node_id, "j": main[3].node_id, "r": main[4].node_id}
	await _d.frames(4)
	for k: String in ids.keys():
		var v: BlockView = _d.editor.block_view(String(ids[k]))
		assert_object(v).override_failure_message("no view for %s" % k).is_not_null()
		_watch("head:" + k, v.head)
	_watch("dots:main", _d.editor.program_area.main_list.get_node(^"Dots") as CanvasItem)
	_watch("dots:a", _d.editor.block_view(String(ids["a"])).lists[0].get_node(^"Dots") as CanvasItem)
	_watch("dots:b", _d.editor.block_view(String(ids["b"])).lists[0].get_node(^"Dots") as CanvasItem)
	await _d.frames(2)
	_reset_counts()
	return ids


## ① 강조 바뀜 = 그 두 머리 + 그 목록만
func test_highlight_change_redraws_only_the_two_heads_and_their_rails() -> void:
	var ids: Dictionary = await _open_and_watch()
	_d.editor.highlight(String(ids["a1"]))
	await _d.frames(2)
	assert_array(_drawn()).is_equal(["dots:a", "head:a1"])
	_reset_counts()
	_d.editor.highlight(String(ids["b2"]))
	await _d.frames(2)
	assert_array(_drawn()).is_equal(["dots:a", "dots:b", "head:a1", "head:b2"])
	assert_bool(_d.editor.block_view(String(ids["a1"])).head.highlight).is_false()
	assert_bool(_d.editor.block_view(String(ids["b2"])).head.highlight).is_true()
	var b_marks: Array = _d.editor.block_view(String(ids["b"])).lists[0].dot_marks()
	assert_str(String(b_marks[1]["kind"])).is_equal("current")
	_reset_counts()
	_d.editor.highlight(String(ids["b2"]))                      # 같은 강조 — 아무것도
	await _d.frames(2)
	assert_array(_drawn()).is_empty()
	_d.editor.highlight("")                                     # 지움 — 그 머리·목록만
	await _d.frames(2)
	assert_array(_drawn()).is_equal(["dots:b", "head:b2"])


## ② 실행 번호 바뀜 = 그 블록을 담은 목록만 · 같은 내용(새 사전)이면 아무것도
func test_run_count_change_redraws_only_the_rails_that_hold_changed_blocks() -> void:
	var ids: Dictionary = await _open_and_watch()
	var counts: Dictionary = {String(ids["a"]): {"count": 1, "last_visible_index": 1}, String(ids["a1"]): {"count": 1, "last_visible_index": 2}}
	_d.editor.show_run_counts(counts)
	await _d.frames(2)
	assert_array(_drawn()).is_equal(["dots:a", "dots:main"])
	assert_str(String(_d.editor.program_area.main_list.dot_marks()[0]["number"])).is_equal("1")
	_reset_counts()
	_d.editor.show_run_counts(counts.duplicate(true))           # 같은 내용 — 아무것도
	await _d.frames(2)
	assert_array(_drawn()).is_empty()
	counts[String(ids["b2"])] = {"count": 1, "last_visible_index": 3}
	counts[String(ids["a1"])] = {"count": 2, "last_visible_index": 4}
	_d.editor.show_run_counts(counts)
	await _d.frames(2)
	assert_array(_drawn()).is_equal(["dots:a", "dots:b"])
	var a_marks: Array = _d.editor.block_view(String(ids["a"])).lists[0].dot_marks()
	assert_str(String(a_marks[0]["badge"])).is_equal("×2")
	_reset_counts()
	_d.editor.show_run_counts({})                               # 비움(새 실행·처음 자리로) — 번호가 있던 목록 셋
	await _d.frames(2)
	assert_array(_drawn()).is_equal(["dots:a", "dots:b", "dots:main"])


## ③ 칸 표시: 같은 길 = 다시 그리지 않음 · 바뀐 길 = 다시 그림 · 지우기 뒤 같은 길 = 다시 그림
func test_board_marks_redraw_only_when_the_path_changes() -> void:
	var marks := OverlayMarks.new()
	marks.size = Vector2(400.0, 300.0)
	add_child(marks)
	await get_tree().process_frame
	await get_tree().process_frame
	_watch("marks", marks)
	var path: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)]
	marks.set_path(path)
	await get_tree().process_frame
	assert_int(int(_draws["marks"])).is_equal(1)
	var same: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)]
	marks.set_path(same)
	await get_tree().process_frame
	assert_int(int(_draws["marks"])).is_equal(1)
	assert_dict(marks.get_path_numbers()).is_equal({Vector2i(0, 0): 1, Vector2i(1, 0): 2, Vector2i(1, 1): 3})
	var longer: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 0)]
	marks.set_path(longer)
	await get_tree().process_frame
	assert_int(int(_draws["marks"])).is_equal(2)
	assert_dict(marks.get_path_numbers()).is_equal({Vector2i(0, 0): 1, Vector2i(1, 0): 4, Vector2i(1, 1): 3})
	marks.clear_marks()
	await get_tree().process_frame
	marks.set_path(longer)
	await get_tree().process_frame
	assert_int(int(_draws["marks"])).is_equal(4)
	assert_dict(marks.get_path_numbers()).is_equal({Vector2i(0, 0): 1, Vector2i(1, 0): 4, Vector2i(1, 1): 3})
	marks.queue_free()
	await get_tree().process_frame


## ⑤ 프로그램 영역 점 격자(§7.1)는 열 정렬이 끝난 **지금 스크롤 사각형**으로 그려진다 — 전에는 첫 그리기가 정렬 전 사각형으로 끝나 격자가 안 보이다가,
## 화면을 숨겼다 다시 보이면 그제야 그려져 draw call이 ≈ +530 늘었다(측정 기록 2절 관찰). 사각형이 바뀌면(변수 띠가 나타남) 다시 만든다
func test_program_grid_follows_the_scroll_rect() -> void:
	await _d.open(self, PALETTE, P.main([P.move(1), P.jump()]))
	await _d.frames(3)
	var pav: ProgramAreaView = _d.editor.program_area
	var sr: Rect2 = pav.scroll_rect_local()
	assert_bool(sr.has_area()).is_true()
	assert_object(pav.grid_rect()).is_equal(sr)
	assert_int(pav.grid_dot_count()).is_equal(_dots_in(sr))
	pav.variables_band.visible = true                          # 머리줄 아래 띠가 생기면 스크롤 사각형이 줄어든다
	pav.variables_band.custom_minimum_size = Vector2(0.0, 48.0)
	await _d.frames(3)
	var sr2: Rect2 = pav.scroll_rect_local()
	assert_bool(sr2.size.y < sr.size.y).is_true()
	assert_object(pav.grid_rect()).is_equal(sr2)
	assert_int(pav.grid_dot_count()).is_equal(_dots_in(sr2))


## ⑥ 제어 바가 같은 "실행 중"을 거듭 받으면 다시 배치하지 않지만, 명령 수 "n번째"가 바뀌어 상태 칩 글 폭이 달라지면 맞춤을 다시 한다 —
## 첫 창 CI(UX-A03)가 잡은 회귀: 맞춤 판정(AutoFit)은 "맞음"으로 남았는데 글이 길어져 칩 밖으로 잘림(192 > 188 px, en Compact)
func test_control_bar_refits_status_text_when_the_counter_grows() -> void:
	await _d.open(self, PALETTE, {}, "en", false, true)
	var bar := ControlBar.new()
	_d.root.add_child(bar)
	bar.apply_layout("compact", 1280.0)
	bar.show_state(ControlBar.UiState.RUNNING)
	bar.set_counter(1)
	await _d.frames(2)
	var status: Label = bar.find_child("StatusText", true, false) as Label
	assert_object(status).is_not_null()
	for n: int in [1, 88, 8888, 888888]:
		bar.show_state(ControlBar.UiState.RUNNING)               # 실행 중에는 명령마다 같은 상태를 거듭 받는다
		bar.set_counter(n)
		await _d.frames(2)
		var w: float = AutoFit.text_width(status, AutoFit.shown_text(status), status.get_theme_font_size(&"font_size"))
		assert_bool(not AutoFit.is_fit(status) or w <= status.size.x + 0.5) \
			.override_failure_message("n=%d: fitted text %s is %.0f px in a %.0f px label (stale fit)" % [n, status.text, w, status.size.x]).is_true()
	bar.queue_free()


static func _dots_in(sr: Rect2) -> int:
	var n: int = 0
	var y: float = sr.position.y + ProgramAreaView.GRID_STEP * 0.5
	while y < sr.end.y:
		var x: float = sr.position.x + ProgramAreaView.GRID_STEP * 0.5
		while x < sr.end.x:
			n += 1
			x += ProgramAreaView.GRID_STEP
		y += ProgramAreaView.GRID_STEP
	return n


## ④ 제어 바: 같은 상태를 거듭 받으면 다시 배치하지 않지만(P3-J2) — 잠깐 바꾼 상태 칩 글(검증 실패 "아직 준비가 덜 됐어")은 다음 show_state가
## 같은 상태여도 되돌리고, 실행 중 둘째 줄(한 단계 정보)은 같은 "실행 중"을 다시 받아도 지운다
func test_control_bar_same_state_still_restores_status_and_clears_detail() -> void:
	var bar := ControlBar.new()
	bar.size = Vector2(1920.0, 112.0)
	add_child(bar)
	await get_tree().process_frame
	bar.show_state(ControlBar.UiState.READY)
	var ready_key: String = bar.get_status_key()
	assert_str(ready_key).is_not_empty()
	bar.show_status_key("core.validate.cheer")
	assert_str(bar.get_status_key()).is_equal("core.validate.cheer")
	bar.show_state(ControlBar.UiState.READY)
	assert_str(bar.get_status_key()).is_equal(ready_key)
	var detail: Label = bar.find_child("StatusDetail", true, false) as Label
	assert_object(detail).is_not_null()
	bar.show_state(ControlBar.UiState.RUNNING)
	bar.set_detail("core.ui.step.in_function")
	assert_bool(detail.visible).is_true()
	bar.show_state(ControlBar.UiState.RUNNING)
	assert_bool(detail.visible).is_false()
	bar.queue_free()
	await get_tree().process_frame
