extends GdUnitTestSuite
## BUG-0107 — 빈 자리의 안내 글 "여기에 넣어요"를 노란 삽입 띠가 한가운데로 가로질러 지운 글처럼 보였다(새 스테이지에서 아이가 편집기에서 처음 읽는 말).
## 고친 규칙: 빈 목록에서 삽입 띠 · "여기" 꼬리표 = 빈 자리 **위 틈**(블록이 있을 때 첫 블록 앞과 같은 자리), 끄는 중 자리 표시 = 글을 가로지르는 띠 대신 빈 자리 **둘레**.
## 블록이 있는 목록의 틈은 그대로. 실물: BlockEditor · ProgramModel · 실제 blocks.json · 테마 · 실제 번역 — 입력은 실제 GUI 길(editor_driver.gd).

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const P := preload("res://tests/support/program_builder.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right", "repeat_times", "if_else", "sense_blocked"]}
## [compact, locale, large, high_contrast]
const COMBOS: Array = [[true, "ko", false, false], [false, "ko", false, false], [true, "ko", true, true], [false, "en", true, false], [true, "en", false, true],
		[true, "xx", true, false]]

var _d: D = null


func after_test() -> void:
	if _d != null:
		await _d.close()
	_d = null


func _open(combo: Array, program: Dictionary = {}) -> void:
	_d = D.new()
	await _d.open(self, PALETTE, program, combo[1], combo[2], combo[0])
	if bool(combo[3]):
		_d.root.theme = ThemeFactory.build(ThemeOptions.for_settings("large" if combo[2] else "normal", true))
	await _d.frames(6)
	assert_bool(_d.editor.is_compact()).is_equal(bool(combo[0]))


## 빈 자리 조각과 그 글자가 실제로 놓이는 사각형
func _slot(rl: BlockView.RailList) -> Array:
	var part: BlockView.Part = rl.items[0] as BlockView.Part
	assert_str(String(part.style)).is_equal("empty")
	var l: Label = part.find_children("*", "Label", true, false)[0] as Label
	assert_str(l.text).is_equal("core.ui.slot.empty_body")
	var g: Rect2 = l.get_global_rect()
	var w: float = l.get_theme_font(&"font").get_string_size(tr(l.text), HORIZONTAL_ALIGNMENT_LEFT, -1.0, l.get_theme_font_size(&"font_size")).x
	return [part.get_global_rect(), Rect2(g.position.x, g.position.y + 2.0, w, g.size.y - 4.0)]


## 삽입 표시(띠 + 왼쪽 동그라미 + "여기" 꼬리표)가 그 글을 건드리지 않고, 빈 자리 바로 위에 있다
func _check_cursor(rl: BlockView.RailList, where: String) -> void:
	var cur: InsertCursor = _d.editor.program_area.cursor
	assert_bool(cur.is_bar()).override_failure_message(where).is_true()
	var s: Array = _slot(rl)
	var slot: Rect2 = s[0]
	var words: Rect2 = s[1]
	var bar: Rect2 = cur.get_global_rect().grow_individual(6.0, 4.0, 0.0, 4.0)
	var tag: Rect2 = (cur.get_node(^"Tag") as Control).get_global_rect()
	assert_bool(bar.intersects(words)).override_failure_message("%s: the line %s crosses the words %s" % [where, bar, words]).is_false()
	assert_bool(tag.intersects(words)).override_failure_message("%s: the tag %s covers the words %s" % [where, tag, words]).is_false()
	var y: float = cur.get_global_rect().get_center().y
	assert_bool(y < slot.position.y and y > slot.position.y - rl.sep).override_failure_message("%s: line y %.0f, slot %s" % [where, y, slot]).is_true()


## @test-id BUG-0107
func test_the_insert_line_never_strikes_through_the_empty_slot_words() -> void:
	for combo: Array in COMBOS:
		await _open(combo)
		_check_cursor(_d.editor.program_area.main_list, "main %s" % str(combo))
		await _d.close()
		# 반복 몸통 · 만약-아니면 두 몸통(키보드 → 로 들어감 · 누름)
		await _open(combo, P.main([P.repeat(2, []), P.if_else(P.blocked(), [], [])]))
		var ed: BlockEditor = _d.editor
		var rep: String = ed.get_program().get_main()[0].node_id
		var judge: String = ed.get_program().get_main()[1].node_id
		ed.program_area.grab_focus()
		ed._select(rep)
		await _d.key(KEY_RIGHT)
		await _d.frames(4)
		_check_cursor(ed.block_view(rep).lists[0], "repeat body %s" % str(combo))
		for i: int in range(2):
			ed.program_area.ensure_visible(ed.block_view(judge).lists[i].items[0], true)
			await _d.frames(3)
			ed._set_cursor(judge, ed.block_view(judge).lists[i].slot, 0)
			await _d.frames(4)
			_check_cursor(ed.block_view(judge).lists[i], "if-else %d %s" % [i, str(combo)])
		await _d.close()
	_d = null


## 끄는 중: 빈 자리에 놓으려 하면 자리 표시가 글을 가로지르지 않고 빈 자리를 둘러싼다 — 놓으면 그 자리에 들어간다
func test_dragging_over_the_empty_slot_frames_it() -> void:
	await _open([true, "ko", false, false])
	var ed: BlockEditor = _d.editor
	var s: Array = _slot(ed.program_area.main_list)
	var to: Vector2 = _d.main_gap_point(0)
	await _d.drag_hold(await _d.tile_center(&"move_forward"), to)
	var mark: BlockEditor.DropMarker = ed.find_child("DropMarker", true, false) as BlockEditor.DropMarker
	assert_str(String(mark.kind)).is_equal("gap")
	var r := Rect2(mark.get_global_transform() * mark.rect.position, mark.rect.size)
	assert_bool(r.encloses(s[1])).override_failure_message("marker %s, words %s" % [r, s[1]]).is_true()
	assert_bool(r.grow(1.0).encloses(s[0])).is_true()
	_d.release(to)
	await _d.frames(4)
	assert_array(_d.main_ids()).is_equal(["move_forward"])


## 블록이 있는 목록: 삽입 띠와 끄는 중 표시는 예전 그대로 틈 한가운데
func test_gaps_between_blocks_are_unchanged() -> void:
	await _open([false, "ko", false, false], P.main([P.move(1), P.right(), P.move(2)]))
	var ed: BlockEditor = _d.editor
	var rl: BlockView.RailList = ed.program_area.main_list
	for i: int in range(4):
		ed._set_cursor("", &"main", i)
		await _d.frames(3)
		var want: float = (rl.get_global_transform_with_canvas() * Vector2(0.0, rl.gap_y(i))).y
		assert_float(ed.program_area.cursor.get_global_rect().get_center().y).override_failure_message("gap %d" % i).is_equal_approx(want, 0.6)
	await _d.drag_hold(await _d.tile_center(&"move_forward"), _d.main_gap_point(1))
	var mark: BlockEditor.DropMarker = ed.find_child("DropMarker", true, false) as BlockEditor.DropMarker
	assert_float(mark.rect.size.y).is_equal_approx(16.0, 0.1)
	_d.release(_d.main_gap_point(1))
	await _d.frames(4)
	assert_array(_d.main_ids()).is_equal(["move_forward", "move_forward", "turn_right", "move_forward"])
