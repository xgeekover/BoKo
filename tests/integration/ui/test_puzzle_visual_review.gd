extends GdUnitTestSuite
## (D-193 그림 검토 — 계획 ID 없음) 퍼즐 화면에서 **가려지던 것이 다시 가려지지 않는가**. 검토에서 나온 것마다 하나씩, 실제 화면을 재서 본다:
##   얼굴 = 보코의 3D 초상(늘 정사각) · 새 블록 별이 이름 위에 없음 · 힌트 카드와 실패 패널이 판의 칸을 덮지 않음 · 실패 문장 두 줄이 넘기지 않고 다 보이고 단추는 한 줄 ·
##   코치의 손끝이 대상 아래 가장자리, 손이 글을 덮지 않고 말풍선에 잘리지 않음 · 접힌 다리의 자리와 다리마다 화살 하나 · 새 블록 카드가 한 화면에 듦 ·
##   힌트가 이어질 때 팔레트 타일 간격 ≥ 12 · 힌트 점이 글에 닿지 않음 · 방향 화살표 색.
## 판의 칸 자리는 이 시험이 보드 카메라로 따로 셈한다(비키기 계산 BoardRoom의 값을 쓰지 않는다).
## **실물**: 셸 전부 · 출시 모듈 넷 · CodingEditorScreen · BoardOverlay · PuzzleStage. **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const REGULAR := Vector2i(1900, 920)
const COMPACT := Vector2i(1280, 720)
const TEXTS: Array = [["ko", "normal"], ["en", "normal"], ["ko", "large"], ["en", "large"]]
const HINT_STAGES: Array[StringName] = [&"adventure_island.s03", &"adventure_island.s07", &"adventure_island.s08", &"robo_factory.s04", &"robo_factory.s10",
		&"mystery_forest.s05", &"mystery_forest.s09", &"space_adventure.s03", &"space_adventure.s05", &"space_adventure.s08"]
const TILE_GAP: float = 12.0

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	_p.sh.ui().window_size_override = Vector2i.ZERO
	_p.sh.ui().apply_text_size("normal")
	_p.services().localization.set_locale("ko")
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", false)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

func _open(window: Vector2i) -> void:
	_p = P4Shell.new()
	await _p.open(self, {"window_size": window}, ["res://modules"],
			JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))


func _window(window: Vector2i) -> void:
	_p.sh.ui().window_size_override = window
	_p.sh.ui().recompute_scale()
	await _p.sh.frames(3)


func _text(lang: String, text_size: String) -> void:
	_p.sh.ui().apply_text_size(text_size)
	_p.services().localization.set_locale(lang)
	await _p.sh.frames(4)


func _enter(stage_id: StringName, program: Dictionary = {}) -> void:
	if _p.flow() != GameState.Flow.MAIN_MENU:
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		await _p.idle()
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id, program)).override_failure_message(String(stage_id)).is_true()
	_p.set_speed(3.0)


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


## 판이 비키는 움직임이 끝날 때까지
func _settle() -> void:
	await get_tree().create_timer(BoardRoom.SEC + 0.15).timeout
	await _p.sh.frames(2)


## 칸 하나가 그려지는 자리(오버레이 좌표) — 윗면 네 귀퉁이, 위에 선 것이 있으면 그 머리까지
func _cell_rect(cell: Vector2i, tall: float) -> Rect2:
	var view: BoardView = _p.presenter().get_board_view()
	var cam: Camera3D = _p.stage().get_camera_rig().get_camera()
	var scale_to: Vector2 = _overlay().size / Vector2(_p.screen.board_frame.get_board_viewport().size)
	var top: Vector3 = view.cell_top(cell)
	var out := Rect2()
	for off: Vector3 in [Vector3(-0.5, 0.0, -0.5), Vector3(0.5, 0.0, -0.5), Vector3(0.5, 0.0, 0.5), Vector3(-0.5, 0.0, 0.5), Vector3(0.0, tall, 0.0)]:
		var at: Vector2 = cam.unproject_position(view.to_global(top + off)) * scale_to
		out = Rect2(at, Vector2.ZERO) if not out.has_area() and out.position == Vector2.ZERO else out.expand(at)
	return out


## 아이가 보아야 하는 칸 → 위에 선 것의 키: 깃발 · 놓인 것(보석 · 스위치 · 다리 …) · 보코 · 더 준 칸
func _key_cells(more: Array = []) -> Dictionary:
	var out: Dictionary = {}
	for c: Vector2i in more:
		out[c] = 0.0
	var stage: Dictionary = _p.session().stage.to_dict()
	for e: Dictionary in stage.get("entities", []):
		var cell: Vector2i = EntityView.cell_of(e["cell"])
		if not _p.presenter().is_cell_fogged(cell):
			out[cell] = 0.0 if String(e["type"]) in ["bridge", "coin", "conveyor", "timed_platform"] else 0.8
	for g: Vector2i in _p.presenter().get_board_view().get_goal_cells():
		if not _p.presenter().is_cell_fogged(g):
			out[g] = 0.8
	out[EntityView.cell_of(_p.session().get_world().snapshot().actor["cell"])] = 0.8
	return out


## 카드에 닿거나 보드 액자 밖으로 나간 중요한 칸
func _covered(cards: Array[Control], cells: Dictionary) -> Array:
	var out: Array = []
	for c: Vector2i in cells.keys():
		var r: Rect2 = _cell_rect(c, float(cells[c]))
		if not Rect2(Vector2.ZERO, _overlay().size).encloses(r):
			out.append("%s leaves the board %s" % [c, r])
		for card: Control in cards:
			if card.visible and r.intersects(Rect2(card.position, card.size)):
				out.append("%s %s is behind %s %s" % [c, r, card.name, Rect2(card.position, card.size)])
	return out


func _fail(code: StringName, cell: Vector2i) -> FailureExplanation:
	var f := FailureInfo.new()
	f.code = code
	f.terminal = true
	f.message_key = FailureCodes.message_key(code)
	f.hint_key = FailureCodes.hint_key(code)
	f.cell = cell
	var e: FailureExplanation = ExecutionDebugger.new().explain(f)
	e.suggest = {"hint_level": 1, "try_step": true}                  # 단추 셋이 모두 있는 꼴
	return e


## 라벨의 글이 그려지는 자리(전역) — 라벨 칸이 아니라 글
static func _ink_rect(l: Label) -> Rect2:
	var r := Rect2()
	for i: int in range(l.get_total_character_count()):          # 그려지는 글(키가 아니라 번역된 문장)의 글자 수
		var c: Rect2 = l.get_character_bounds(i)
		if c.has_area():
			r = c if not r.has_area() else r.merge(c)
	return Rect2(l.get_global_rect().position + r.position, r.size)


# ------------------------------------------------------------------ 얼굴

func test_boko_speaks_with_the_same_round_portrait_everywhere() -> void:
	await _open(REGULAR)
	await _enter(&"adventure_island.s02")
	var ov: BoardOverlay = _overlay()
	_p.screen.coach.show_step("core.editor.coach.step_first", _p.screen.control_bar.step_button, true)      # [다음]이 있어 말풍선이 높다
	ov.show_hint(1, 3, "adventure_island.stage.s02.hint.1")
	await _p.sh.frames(3)
	var seen: Array = [["coach", _p.screen.coach.face()], ["hint", ov.hint_card.guide_badge()]]
	for row: Array in seen:
		_assert_face(row)
	await _window(COMPACT)                                          # 얼굴 칸이 작아진다
	_assert_face(seen[1])
	await _window(REGULAR)
	_p.screen.coach.hide_coach()
	ov.show_failure(_fail(FailureCodes.FELL_VOID, Vector2i(1, 1)))
	await _p.sh.frames(3)
	_assert_face(["failure", ov.failure_panel.face()])
	ov.clear()
	ov.show_success("core.editor.coach.step_first")
	await _p.sh.frames(3)
	_assert_face(["success", ov.success_bubble.find_child("Boko", true, false)])


func _assert_face(row: Array) -> void:
	var face: HintCard.NpcBadge = row[1] as HintCard.NpcBadge
	assert_object(face).override_failure_message("%s: no face" % row[0]).is_not_null()
	assert_bool(face.is_visible_in_tree()).override_failure_message("%s: hidden" % row[0]).is_true()
	assert_object(face.portrait()).override_failure_message("%s: still the flat face" % row[0]).is_not_null()
	assert_object(face.portrait().get_rig()).override_failure_message("%s: no 3D Boko" % row[0]).is_not_null()
	assert_bool(face.get_global_rect().grow(1.0).encloses(face.portrait().get_global_rect())).override_failure_message("%s: the portrait %s leaves its place %s" % [row[0], face.portrait().size, face.size]).is_true()
	assert_float(absf(face.size.x - face.size.y)).override_failure_message("%s: the face is stretched %s" % [row[0], face.size]).is_less(1.0)


# ------------------------------------------------------------------ 새 블록 별

func test_the_new_star_never_touches_a_block_name() -> void:
	await _open(COMPACT)
	await _enter(&"space_adventure.s05")
	var pv: PaletteView = _p.screen.editor.palette_view
	var problems: Array = []
	for window: Vector2i in [COMPACT, REGULAR]:
		await _window(window)
		for t: Array in TEXTS:
			await _text(t[0], t[1])
			pv.set_fresh(PackedStringArray(pv.tiles.map(func(p: BlockView.Part) -> String: return String(p.block_id))))
			await _p.sh.frames(2)
			var word: String = String(TranslationServer.translate("core.editor.new_block.ribbon"))
			for tile: BlockView.Part in pv.tiles:
				var star: Control = tile.get_node_or_null(^"NewStar") as Control
				var where: String = "%s/%s %s" % [window, t, tile.name]
				if star == null or not star.is_visible_in_tree():
					problems.append("%s: no star" % where)
					continue
				if star.get_global_rect().intersects((tile.get_node(^"Name") as Control).get_global_rect()):
					problems.append("%s: the star is on the name" % where)
				if not tile.get_global_rect().encloses(star.get_global_rect()):
					problems.append("%s: the star leaves the tile" % where)
				if not tile.tooltip_text.begins_with(word):
					problems.append("%s: the tooltip does not say '%s': %s" % [where, word, tile.tooltip_text])
	pv.set_fresh(PackedStringArray())
	assert_bool(pv.tiles.any(func(p: BlockView.Part) -> bool: return p.has_node(^"NewStar") or p.tooltip_text.contains("·"))).is_false()
	assert_array(problems).override_failure_message("\n".join(PackedStringArray(problems.slice(0, 20)))).is_empty()


# ------------------------------------------------------------------ 힌트 카드 · 실패 패널과 판

## 힌트 단계마다: 카드가 말하는 칸(별빛) · 깃발 · 놓인 것 · 보코가 카드 뒤에 없고 액자 안에 있다. 카드를 닫으면 판은 처음 자리 그대로
func test_the_hint_card_never_hides_what_the_hint_talks_about(timeout := 400000) -> void:
	await _open(COMPACT)
	var problems: Array = []
	for stage_id: StringName in HINT_STAGES:
		await _enter(stage_id)
		for window: Vector2i in [COMPACT, REGULAR]:
			await _window(window)
			await _settle()                                              # 창 크기가 바뀌면 3D 그림도 100 ms 뒤 새 크기로
			var before: Rect2 = _cell_rect(Vector2i.ZERO, 0.0)
			for level: int in range(3):
				_p.screen.control_bar.hint_button.pressed.emit()
				await _settle()
				var cells: Dictionary = _key_cells(_overlay().marks.get_hint_cells())
				for line: String in _covered([_overlay().hint_card], cells):
					problems.append("%s %s hint %d: %s" % [stage_id, window, level + 1, line])
			_overlay().hide_hint()
			await _settle()
			if not _cell_rect(Vector2i.ZERO, 0.0).is_equal_approx(before):
				problems.append("%s %s: the board does not come back (%s, was %s)" % [stage_id, window, _cell_rect(Vector2i.ZERO, 0.0), before])
	assert_array(problems).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 30)))]).is_empty()


## 힌트를 연 채 달리는 동안 판은 움직이지 않는다
func test_the_board_stays_put_while_boko_runs_with_a_hint_open() -> void:
	await _open(COMPACT)
	await _enter(&"adventure_island.s03", {"format": "boko.program", "schema_version": 1, "next_node_seq": 3, "variables": [], "functions": [],
			"main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}}, {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}}]})
	_p.screen.control_bar.hint_button.pressed.emit()
	await _settle()
	var at: Rect2 = _cell_rect(Vector2i.ZERO, 0.0)
	assert_vector(_overlay().get_board_room()).override_failure_message("the card needs no room here — pick another stage").is_not_equal(BoardRoom.NONE)
	_p.press_run()
	var moved: Array = []
	var ended: bool = await _p.wait_until(func() -> bool:
		if not _cell_rect(Vector2i.ZERO, 0.0).is_equal_approx(at) and not _overlay().failure_panel.visible:
			moved.append(_cell_rect(Vector2i.ZERO, 0.0))
		return _overlay().failure_panel.visible)
	assert_bool(ended).is_true()
	assert_array(moved).is_empty()


## 실패하면: 두 문장이 넘기지 않고 다 보이고 · 단추는 한 줄 · 판의 중요한 칸과 지나온 길이 패널 뒤에 없다
func test_the_failure_panel_is_low_and_shows_both_lines(timeout := 400000) -> void:
	await _open(COMPACT)
	var problems: Array = []
	for stage_id: StringName in [&"adventure_island.s02", &"mystery_forest.s09", &"space_adventure.s05"]:
		await _enter(stage_id)
		for window: Vector2i in [COMPACT, REGULAR]:
			await _window(window)
			for t: Array in TEXTS:
				await _text(t[0], t[1])
				for code: StringName in [FailureCodes.FELL_VOID, FailureCodes.ENDLESS_LOOP, FailureCodes.OUT_OF_FUEL]:
					var where: String = "%s %s %s %s" % [stage_id, window, t, code]
					_overlay().clear()
					_overlay().reset_failure_streak()
					var boko: Vector2i = EntityView.cell_of(_p.session().get_world().snapshot().actor["cell"])
					_overlay().show_failure(_fail(code, boko))
					await _settle()
					problems.append_array(_panel_problems(where))
					for line: String in _covered([_overlay().failure_panel], _key_cells([boko])):
						problems.append("%s: %s" % [where, line])
			await _text("ko", "normal")
	assert_array(problems).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 30)))]).is_empty()


## 글이 아주 길어 몸통을 넘길 때도 배치가 가라앉는다(두 너비를 번갈아 재면 한 프레임 안에서 배치가 배치를 끝없이 불러 엔진이 죽었다 — BUG-0096와 같은 꼴)
func test_overlong_failure_text_settles() -> void:
	await _open(COMPACT)
	await _enter(&"adventure_island.s02")
	var fp: FailurePanel = _overlay().failure_panel
	for words: int in [10, 40, 60, 80, 100, 200]:
		var e: FailureExplanation = _fail(FailureCodes.FELL_VOID, Vector2i(1, 1))
		e.tip_key = "far too many words ".repeat(words)
		_overlay().clear()
		_overlay().reset_failure_streak()
		_overlay().show_failure(e)
		await _settle()
		var again: Array[int] = [0]
		var count := func() -> void: again[0] += 1
		fp.content_resized.connect(count)
		var at: Rect2 = Rect2(fp.position, fp.size)
		await _p.sh.frames(10)
		fp.content_resized.disconnect(count)
		assert_int(again[0]).override_failure_message("%d words: the panel keeps laying itself out" % (words * 4)).is_equal(0)
		assert_bool(at.is_equal_approx(Rect2(fp.position, fp.size))).is_true()
		assert_bool(fp.is_body_scrolling()).override_failure_message("%d words: scrolls=%s, panel %s" % [words * 4, fp.is_body_scrolling(), fp.size]).is_equal(fp.content_height() > fp.size.y + 0.5)
		assert_float(fp.size.y).is_less_equal(_overlay().size.y * 0.7)


## 보드 너비를 2 px씩 바꿔 가며: 실패 패널의 배치가 언제나 한 번에 가라앉는다(영어 · 보드 654 px에서 넘김 막대가 글을 좁혀 한 줄 늘리고 그 글이 다시 막대를 불러 끝없이 돌았다)
func test_the_failure_panel_settles_at_every_width() -> void:
	await _open(COMPACT)
	var problems: Array = []
	for t: Array in TEXTS:
		await _text(t[0], t[1])
		var holder: Control = auto_free(Control.new())
		holder.theme = _p.sh.ui().get_theme()
		add_child(holder)
		var ov := BoardOverlay.new()
		holder.add_child(ov)
		ov.set_layout_mode("compact")
		var again: Array[int] = [0]
		ov.failure_panel.minimum_size_changed.connect(func() -> void: again[0] += 1)
		ov.failure_panel.content_resized.connect(func() -> void: again[0] += 1)
		for w: int in range(596, 760, 2):
			ov.size = Vector2(float(w), 560.0)
			ov.reset_failure_streak()
			ov.show_failure(_fail([FailureCodes.FELL_VOID, FailureCodes.ENDLESS_LOOP, FailureCodes.OUT_OF_FUEL][(w / 2) % 3], Vector2i(1, 1)))
			await _p.sh.frames(3)
			again[0] = 0
			await _p.sh.frames(2)
			if again[0] > 0:
				problems.append("%s %d px: still laying out" % [t, w])
			if ov.failure_panel.size.x > float(w) - 23.5:
				problems.append("%s %d px: the panel is %.0f px wide" % [t, w, ov.failure_panel.size.x])
		holder.queue_free()
		await _p.sh.frames(1)
	assert_array(problems).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]).is_empty()


func _panel_problems(where: String) -> Array:
	var out: Array = []
	var fp: FailurePanel = _overlay().failure_panel
	var room: Rect2 = fp.body_scroll().get_global_rect().grow(0.5)
	for l: LocText in [fp.message_label(), fp.tip_label()]:
		if not l.is_visible_in_tree() or l.text.is_empty():
			out.append("%s: %s is not shown" % [where, l.name])
		elif not room.encloses(_ink_rect(l)):
			out.append("%s: %s %s is cut by its box %s" % [where, l.name, _ink_rect(l), room])
	if fp.body_scroll().get_v_scroll_bar().visible:
		out.append("%s: the text scrolls" % where)
	var ys: Dictionary = {}
	for b: Button in [fp.hint_button, fp.step_button, fp.fold_button]:
		ys[roundi(b.get_global_rect().position.y)] = true
		if b.size.x < AutoFit.needed_width(b, b.get_theme_font_size(&"font_size")) - 0.5:
			out.append("%s: %s cuts its text" % [where, b.name])
	if ys.size() != 1:
		out.append("%s: the buttons are on %d rows" % [where, ys.size()])
	if fp.size.x > _overlay().size.x - 2.0 * 12.0 + 0.5:
		out.append("%s: the panel is %.0f px wide in a %.0f px board" % [where, fp.size.x, _overlay().size.x])
	return out


# ------------------------------------------------------------------ 코치의 손

func test_the_coach_hand_points_at_the_edge_and_covers_no_words() -> void:
	await _open(COMPACT)
	await _enter(&"robo_factory.s01")
	var coach: CoachOverlay = _p.screen.coach
	var problems: Array = []
	for window: Vector2i in [COMPACT, REGULAR]:
		await _window(window)
		for t: Array in TEXTS:
			await _text(t[0], t[1])
			for target: String in ["palette_block:repeat_times", "palette_block:move_forward", "run_button", "step_button", "hint_button", "mission_button", "program_area"]:
				for tap: bool in [false, true]:
					var c: Control = _p.screen.coach_target(target)
					coach.show_step("core.editor.coach.step_first", c, tap, _p.screen.coach_target.bind(target))
					await _p.sh.frames(3)
					var where: String = "%s %s %s%s" % [window, t, target, " + next" if tap else ""]
					var hand: Rect2 = coach.hand().get_global_rect()
					var box: Rect2 = c.get_global_rect()
					if hand.intersects(coach.bubble().get_global_rect()):
						problems.append("%s: the bubble cuts the hand" % where)
					if coach.bubble().get_global_rect().intersects(box):
						problems.append("%s: the bubble covers the target" % where)
					if not get_viewport().get_visible_rect().grow(0.5).encloses(hand):
						problems.append("%s: the hand leaves the screen %s" % [where, hand])
					if box.size.y > CoachOverlay.BIG_TARGET:
						continue
					var tip: Vector2 = coach.get_global_rect().position + coach.hand_tip()
					hand = Rect2(Vector2(hand.position.x, tip.y), Vector2(hand.size.x, hand.end.y - tip.y)) if tip.y < hand.get_center().y \
							else Rect2(hand.position, Vector2(hand.size.x, tip.y - hand.position.y))          # 그림이 있는 쪽만(손끝 너머는 빈 자리)
					var off: float = minf(absf(tip.y - box.end.y), absf(tip.y - box.position.y))
					if off > 8.0 or tip.x < box.position.x or tip.x > box.end.x:
						problems.append("%s: the finger tip %s is not at the edge of %s" % [where, tip, box])
					if c is Button and hand.intersects(_button_words(c as Button)):
						problems.append("%s: the hand covers the words" % where)
					elif c is BlockView.Part and hand.intersects((c.get_node(^"Name") as Control).get_global_rect()):
						problems.append("%s: the hand covers the block name" % where)
	coach.hide_coach()
	assert_array(problems).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 30)))]).is_empty()


## 단추 글이 그려지는 자리(그림 오른쪽 칸의 가운데 — 글 높이만큼)
static func _button_words(b: Button) -> Rect2:
	var box: StyleBox = b.get_theme_stylebox(&"normal")
	var fs: int = b.get_theme_font_size(&"font_size")
	var w: float = AutoFit.text_width(b, AutoFit.shown_text(b), fs)
	var h: float = b.get_theme_font(&"font").get_height(fs)
	var left: float = box.get_margin(SIDE_LEFT) + float(AutoFit.icon_width(b)) + float(b.get_theme_constant(&"h_separation"))
	var room: float = b.size.x - left - box.get_margin(SIDE_RIGHT)
	var mid: float = (b.size.y - box.get_margin(SIDE_BOTTOM) + box.get_margin(SIDE_TOP)) * 0.5
	return Rect2(b.get_global_rect().position + Vector2(left + (room - w) * 0.5, mid - h * 0.5), Vector2(w, h))


# ------------------------------------------------------------------ 접힌 다리

func test_a_folded_bridge_shows_its_place_with_one_arrow() -> void:
	await _open(COMPACT)
	await _enter(&"adventure_island.s07")
	var ids: Array[String] = ["br_1", "br_2"]                                          # 두 칸짜리 다리(스위치 하나가 둘 다 편다)
	for id: String in ids:
		var b: EntityView = _p.presenter().get_entity_view(id)
		assert_bool(b.is_bridge_ghost_shown()).override_failure_message("%s: nothing marks the folded bridge" % id).is_true()
		assert_bool((b.find_child("bridge", true, false) as Node3D).is_visible_in_tree()).override_failure_message("%s: the solid bridge is drawn while folded" % id).is_false()
	var links: Array[Dictionary] = _overlay().marks.link_marks()
	assert_int(links.size()).override_failure_message("one arrow per bridge: %s" % [links]).is_equal(1)
	assert_vector(links[0]["to_cell"] as Vector2i).is_equal(Vector2i(3, 1))              # 스위치 (2, 2)에 가까운 칸
	var snap: BoardSnapshot = _p.session().get_world().snapshot()
	for e: Dictionary in snap.entities:
		if ids.has(String(e["id"])):
			e["state"] = "extended"
	_p.presenter().sync_to(snap)
	for id2: String in ids:
		assert_bool(_p.presenter().get_entity_view(id2).is_bridge_ghost_shown()).override_failure_message("%s: the mark stays under the open bridge" % id2).is_false()


## 떨어져 있는 두 다리 · 다리가 아닌 것은 화살이 하나씩
func test_separate_targets_keep_their_own_arrows() -> void:
	var m: OverlayMarks = auto_free(OverlayMarks.new())
	var sw := Vector2i(0, 0)
	var rows: Array[Dictionary] = []
	for r: Array in [["b1", Vector2i(3, 0), "bridge"], ["b2", Vector2i(4, 0), "bridge"], ["b3", Vector2i(0, 4), "bridge"], ["d1", Vector2i(5, 2), "device"], ["d2", Vector2i(5, 3), "device"]]:
		rows.append({"from_id": "sw", "from_cell": sw, "to_id": r[0], "to_cell": r[1], "to_type": r[2]})
	m.set_links(rows)
	assert_array(m.link_marks().map(func(l: Dictionary) -> String: return String(l["to_id"]))).is_equal(["b1", "b3", "d1", "d2"])


# ------------------------------------------------------------------ 새 블록 카드

## 출시 스테이지마다 처음 만나는 블록 묶음 전부: 카드 몸통을 넘기지 않고 다 보인다 · 빈 칸의 "?"가 칸 가운데
func test_every_shipped_group_of_new_blocks_fits_the_card(timeout := 400000) -> void:
	await _open(COMPACT)
	await _enter(&"mystery_forest.s01")
	var problems: Array = []
	var groups: int = 0
	for t: Array in TEXTS:
		await _text(t[0], t[1])
		var seen: Dictionary = {}
		for w: RegisteredWorld in _p.services().worlds.list_worlds():
			for st: StageDefinition in _p.services().worlds.list_stages(w.module_id):
				var fresh: Array = []
				for b: Variant in (st.palette["blocks"] as Array):
					if not seen.has(String(b)):
						seen[String(b)] = true
						fresh.append(String(b))
				if fresh.is_empty():
					continue
				groups += 1
				var card := NewBlockCard.new()
				card.setup(_p.services(), {"block_ids": fresh, "stage_id": st.stage_id})
				card.theme = _p.sh.ui().get_theme()
				_p.screen.add_child(card)                                    # 제품처럼 퍼즐 화면의 자식
				await _p.sh.frames(5)
				var where: String = "%s %s %s" % [t, st.stage_id, fresh]
				var body: ScrollContainer = card.find_child("Body", true, false) as ScrollContainer
				if body.get_v_scroll_bar().visible:
					problems.append("%s: the card scrolls" % where)
				if card.ok_button().get_global_rect().end.y > card.get_viewport_rect().end.y:
					problems.append("%s: the button is off the screen" % where)
				# 문장 칸은 글 너비만큼만 — 빈 칸까지 차지하면 업적 알림이 그곳을 피하느라 블록 그림 위로 온다
				for n: Node in card.find_children("Sentence", "Label", true, false):
					var words: Label = n as Label
					if words.get_line_count() == 1 and words.size.x > _ink_rect(words).size.x + 12.0:
						problems.append("%s: the sentence box is %.0f px for %.0f px of text" % [where, words.size.x, _ink_rect(words).size.x])
				for q: Node in card.find_children("Socket_*", "", true, false):
					var mark: Label = null
					for c: Node in q.get_children():
						mark = c as Label if c is Label else mark
					if mark != null and absf(_ink_rect(mark).get_center().x - (q as Control).get_global_rect().get_center().x) > 40.0:
						problems.append("%s: the ? is not in the middle of its slot" % where)
				card.queue_free()
				await _p.sh.frames(1)
	assert_int(groups).is_greater(4 * 15)
	assert_array(problems).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 30)))]).is_empty()


# ------------------------------------------------------------------ 팔레트 간격 · 힌트 점 · 화살표

## 2단계의 통통이 끝나기 전에 3단계를 열어도(그리고 움직이는 동안 언제나) 타일 사이 12 이상
func test_palette_tiles_keep_their_gaps_when_hints_follow_each_other() -> void:
	await _open(COMPACT)
	await _enter(&"robo_factory.s04")
	var pv: PaletteView = _p.screen.editor.palette_view
	var problems: Array = []
	for level: int in range(3):
		_p.screen.control_bar.hint_button.pressed.emit()
		for i: int in range(8 if level < 2 else 40):
			await get_tree().process_frame
			for k: int in range(1, pv.tiles.size()):
				var gap: float = pv.tiles[k].get_global_rect().position.y - pv.tiles[k - 1].get_global_rect().end.y
				if gap < TILE_GAP - 0.01:
					problems.append("hint %d, frame %d: %s and %s are %.1f px apart" % [level + 1, i, pv.tiles[k - 1].name, pv.tiles[k].name, gap])
	for t: BlockView.Part in pv.tiles:
		if t.offset_transform_enabled and not t.offset_transform_position.is_zero_approx():
			problems.append("%s stays lifted %s" % [t.name, t.offset_transform_position])
	assert_array(problems).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]).is_empty()


func test_the_hint_dots_stay_clear_of_the_word() -> void:
	await _open(COMPACT)
	await _enter(&"adventure_island.s03")
	var bar: ControlBar = _p.screen.control_bar
	var dots: Control = bar.hint_button.get_node(^"HintDots") as Control
	var problems: Array = []
	for window: Vector2i in [COMPACT, REGULAR]:
		await _window(window)
		for t: Array in TEXTS:
			await _text(t[0], t[1])
			var words: Rect2 = _button_words(bar.hint_button)
			if dots.get_global_rect().grow(2.0).intersects(words):
				problems.append("%s %s: dots %s on the word %s" % [window, t, dots.get_global_rect(), words])
			if not bar.hint_button.get_global_rect().encloses(dots.get_global_rect()):
				problems.append("%s %s: dots leave the button" % [window, t])
	assert_array(problems).override_failure_message("\n".join(PackedStringArray(problems))).is_empty()


## 화살표 = 흰 속 + 짙은 테: 모자 · 코인의 노랑, 네 섬의 강조색과 갈린다
func test_the_facing_arrow_does_not_borrow_the_hat_colour() -> void:
	var actor: ActorView = auto_free(ActorView.new())
	actor.build_markers(ProceduralAssetLibrary.new(), Color("#FFC93C"))
	var fill: Color = (actor.get_arrow().material_override as StandardMaterial3D).albedo_color
	for other: Color in [LowPolyPalette.BOKO_HAT, Color("#FFC93C"), Color("#FF8C42"), Color("#FFE66D"), Color("#4DF0FF")]:
		assert_float(Vector3(fill.r - other.r, fill.g - other.g, fill.b - other.b).length()).override_failure_message("arrow %s ~ %s" % [fill, other]).is_greater(0.45)
	var colors: PackedColorArray = actor.get_arrow().mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_bool(Array(colors).any(func(c: Color) -> bool: return c.get_luminance() < 0.2 and c.a > 0.9)).override_failure_message("no strong dark edge").is_true()
