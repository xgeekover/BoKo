extends GdUnitTestSuite
## (0.5.0 그림 다듬기 — 두 번째 검토, 계획 ID 없음) 퍼즐 화면에서 **잘리거나 가려지던 것**이 다시 그러지 않는가. 출시 스테이지 44개를 실제 화면으로 열고 재서 본다:
##   목표 칩의 숫자("18/20") · 상단 바의 미션 한 줄 · "따라 넣기" 유령 블록과 프로그램 영역의 단추들 · ⋯ 단추와 세로 막대 · 팔레트 블록 이름의 낱말 ·
##   실패한 자리의 고리(판 밖의 구멍까지) · 보코를 덮는 고리 · 번호 · 박자 구슬.
## 보코가 그려지는 자리는 이 시험이 리그의 꼭짓점을 보드 카메라로 투영해 따로 구한다(제품의 어림 원 BoardOverlay.BOKO_BODY를 쓰지 않는다).
## **실물**: 셸 전부 · 출시 모듈 넷 · CodingEditorScreen · BoardOverlay · PuzzleStage · 실행 엔진 · 스튜디오. **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const REGULAR := Vector2i(1920, 1080)
const COMPACT := Vector2i(1280, 720)
const TEXTS: Array = [["ko", "normal"], ["en", "normal"], ["ko", "large"], ["en", "large"]]
const Shipped = preload("res://tests/support/shipped_worlds.gd")      # 섬을 하나 더 끼워도 셈이 바뀌지 않게(G-3)

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	_p.sh.ui().window_size_override = Vector2i.ZERO
	_p.sh.ui().apply_text_size("normal")
	_p.services().localization.set_locale("ko")
	for key: StringName in [&"reduce_motion", &"high_contrast", &"color_patterns"]:
		_p.services().settings.set_value(&"accessibility", key, false)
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


func _text(t: Array) -> void:
	_p.sh.ui().apply_text_size(t[1])
	_p.services().localization.set_locale(t[0])
	await _p.sh.frames(3)


func _stages() -> Array[StageDefinition]:
	var out: Array[StageDefinition] = []
	for w: RegisteredWorld in _p.services().worlds.list_worlds():
		if Shipped.has(w.module_id):
			out.append_array(_p.services().worlds.list_stages(w.module_id))
	assert_int(out.size()).is_equal(Shipped.STAGES)
	return out


func _enter(stage_id: StringName, program: Dictionary = {}) -> void:
	if _p.flow() != GameState.Flow.MAIN_MENU:
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		await _p.idle()
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id, program)).override_failure_message(String(stage_id)).is_true()
	_p.set_speed(3.0)


## 그 스테이지의 실패 해답(없으면 성공 해답)
static func _program_of(stage: StageDefinition, fail: bool) -> Dictionary:
	for sol: Dictionary in stage.reference_solutions():
		if bool((sol["expect"] as Dictionary).get("success", false)) != fail:
			return (sol["program"] as Dictionary).duplicate(true)
	return {}


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


func _fail(cell: Vector2i) -> FailureExplanation:
	var f := FailureInfo.new()
	f.code = FailureCodes.FELL_VOID
	f.terminal = true
	f.message_key = FailureCodes.message_key(f.code)
	f.hint_key = FailureCodes.hint_key(f.code)
	f.cell = cell
	var e: FailureExplanation = ExecutionDebugger.new().explain(f)
	e.suggest = {"hint_level": 1, "try_step": true}
	return e


## 보코의 그림을 감싸는 볼록 다각형(오버레이 좌표) — 리그의 모든 꼭짓점을 보드 카메라로
func _boko_hull() -> PackedVector2Array:
	var cam: Camera3D = _p.stage().get_camera_rig().get_camera()
	var scale_to: Vector2 = _overlay().size / Vector2(_p.screen.board_frame.get_board_viewport().size)
	var pts := PackedVector2Array()
	for n: Node in _p.presenter().get_actor_view().get_rig().find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		for i: int in range(mi.mesh.get_surface_count()):
			for v: Vector3 in (mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				pts.append(cam.unproject_position(mi.global_transform * v) * scale_to)
	assert_int(pts.size()).is_greater(100)
	return Geometry2D.convex_hull(pts)


## 사각형이 다각형 안으로 slack px 넘게 들어갔는가
static func _is_over(r: Rect2, hull: PackedVector2Array, slack: float) -> bool:
	var inner: Rect2 = r.grow(-slack)
	var box := PackedVector2Array([inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)])
	return not Geometry2D.intersect_polygons(box, hull).is_empty()


static func _report(problems: Array) -> String:
	return "%d:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 30)))]


# ------------------------------------------------------------------ 상단 바

## 칩마다 0에서 채울 값까지 숫자를 올려 보며: 숫자가 칸을 넘지 않고(자르는 글자 0) 칸 · 이웃이 그대로다
func _chip_problems(where: String) -> Array:
	var out: Array = []
	var tb: TopBar = _p.screen.top_bar
	var chips: Array[Button] = tb.get_goal_chips()
	var before: Array = chips.map(func(c: Button) -> Rect2: return c.get_global_rect())
	for g: GoalStatus in _p.session().get_world().evaluate_goals():
		for now: int in range(g.required + 1):
			tb.set_goal_progress(g.goal_index, now, g.required)
			for i: int in range(chips.size()):
				var c: Button = chips[i]
				var room: float = c.size.x - AutoFit.chrome_width(c)
				var need: float = AutoFit.text_width(c, c.text, c.get_theme_font_size(&"font_size"))
				if need > room:
					out.append("%s: '%s' needs %.1f px, the chip gives %.1f" % [where, c.text, need, room])
	if chips != tb.get_goal_chips() or before != chips.map(func(c: Button) -> Rect2: return c.get_global_rect()):
		out.append("%s: the chips moved while the numbers grew" % where)
	return out


## @test-id BUG-0147
func test_goal_chips_show_every_digit_they_can_reach(timeout := 600000) -> void:
	await _open(COMPACT)
	var problems: Array = []
	for st: StageDefinition in _stages():
		await _enter(st.stage_id)
		for window: Vector2i in [COMPACT, REGULAR]:
			await _window(window)
			for t: Array in TEXTS:
				await _text(t)
				problems.append_array(_chip_problems("%s %s %s" % [st.stage_id, window, t]))
	assert_array(problems).override_failure_message(_report(problems)).is_empty()


## 스튜디오: 보석 열둘 + 깃발(실제 스튜디오 판을 풀어 보기로 연다)
func test_goal_chips_show_every_digit_in_a_studio_stage() -> void:
	await _open(COMPACT)
	var s: AppServices = _p.services()
	assert_bool(s.game.open_world_map().ok).is_true()
	await _p.idle()
	assert_bool(s.game.open_studio().ok).is_true()
	await _p.idle()
	assert_bool(s.studio.create().ok).is_true()
	var board: StudioBoard = s.studio.current.board
	var gems: int = 0
	for x: int in range(board.get_size().x):
		for z: int in range(1, 3):
			gems += 1 if board.place_entity(Vector2i(x, z), &"gem") == &"" else 0
	assert_int(gems).is_greater_equal(10)
	board.set_goal(&"gem", true)
	assert_bool(s.game.play_studio_stage(s.studio.playable_stage(StudioService.PROVE), s.studio.current.title_args(), {}).ok).is_true()
	await _p.idle()
	_p.screen = _p.sh.ui().get_top_screen() as CodingEditorScreen
	assert_int(_p.screen.top_bar.get_goal_chips().size()).is_equal(2)
	var problems: Array = []
	for window: Vector2i in [COMPACT, REGULAR]:
		await _window(window)
		for t: Array in TEXTS:
			await _text(t)
			problems.append_array(_chip_problems("studio %s %s" % [window, t]))
	assert_array(problems).override_failure_message(_report(problems)).is_empty()


## 미션 한 줄: 어느 스테이지 · 언어 · 글자 크기에서도 말줄임 없이 다 보이고, 그러느라 목표 칩을 줄이거나 단추와 겹치지 않는다
func test_the_mission_line_is_complete_in_every_stage(timeout := 600000) -> void:
	await _open(COMPACT)
	var problems: Array = []
	for st: StageDefinition in _stages():
		await _enter(st.stage_id)
		for hc: bool in [false, true]:
			_p.services().settings.set_value(&"accessibility", &"high_contrast", hc)
			for t: Array in TEXTS:
				await _text(t)
				var where: String = "%s %s%s" % [st.stage_id, t, " high contrast" if hc else ""]
				var tb: TopBar = _p.screen.top_bar
				var line: Label = tb.find_child("Briefing", true, false) as Label
				var px: int = line.get_theme_font_size(&"font_size")
				if tb.is_briefing_ellipsized() or AutoFit.text_width(line, AutoFit.shown_text(line), px) > line.size.x + 0.5:
					problems.append("%s: cut: %s" % [where, AutoFit.shown_text(line)])
				if px < UiTokens.FONT_CAPTION:
					problems.append("%s: %d px letters" % [where, px])
				var chips: Array[Button] = tb.get_goal_chips()
				if chips.size() != mini(3, ((st.goals as Dictionary)["list"] as Array).size()):
					problems.append("%s: only %d goal chips" % [where, chips.size()])
				var row: Array = [tb.pause_button, tb.title_block] + chips + [tb.mission_button, tb.guide_button]
				for i: int in range(1, row.size()):
					if (row[i] as Control).get_global_rect().position.x < (row[i - 1] as Control).get_global_rect().end.x + 11.5:
						problems.append("%s: %s is %.0f px from %s" % [where, (row[i] as Control).name,
								(row[i] as Control).get_global_rect().position.x - (row[i - 1] as Control).get_global_rect().end.x, (row[i - 1] as Control).name])
				if not tb.is_layout_ok():
					problems.append("%s: the bar says something does not fit" % where)
	assert_array(problems).override_failure_message(_report(problems)).is_empty()


# ------------------------------------------------------------------ 프로그램 영역

## 힌트 3단계의 유령 블록: 프로그램 영역이 제 폭 그대로라 머리줄 · ⋯ · ◀ ▶가 다 안에 있고, 유령은 다 보이며 글자가 너무 작아지지 않는다
## @test-id BUG-0148
func test_follow_along_blocks_stay_inside_the_program_panel(timeout := 600000) -> void:
	await _open(COMPACT)
	var problems: Array = []
	var seen: int = 0
	for st: StageDefinition in _stages():
		await _enter(st.stage_id, _program_of(st, false))
		for t: Array in TEXTS:
			await _text(t)
			for _level: int in range(3):
				_p.screen.control_bar.hint_button.pressed.emit()
			await _p.sh.frames(3)
			var where: String = "%s %s" % [st.stage_id, t]
			var area: ProgramAreaView = _p.screen.editor.program_area
			var strip: GhostStrip = area.ghost_strip
			seen += strip.slot_count()
			var panel: Rect2 = area.get_global_rect()
			for c: Control in [area.counter, area.undo_button, area.redo_button, area.fold_button, area.record_button, area.scroll_left, area.scroll_right, area.more_button]:
				if c.is_visible_in_tree() and (c.get_global_rect().position.x < panel.position.x or c.get_global_rect().end.x > panel.end.x):
					problems.append("%s: %s %s leaves the panel %s" % [where, c.name, c.get_global_rect(), panel])
			for i: int in range(strip.slot_count()):
				var slot: GhostStrip.Slot = strip.slot(i) as GhostStrip.Slot
				if slot.head_rect().end.x > slot.size.x or slot.get_global_rect().end.x > panel.end.x - 11.5:
					problems.append("%s: ghost %d %s is wider than its place %s" % [where, i, slot.head_rect(), slot.size])
				for l: Node in slot.head.find_children("*", "Label", true, false):
					var px: float = float((l as Label).get_theme_font_size(&"font_size")) * slot.head.scale.x
					if px < float(UiTokens.FONT_CAPTION) * 0.95:
						problems.append("%s: ghost %d draws '%s' at %.1f px" % [where, i, (l as Label).text, px])
			_overlay().hint_card.closed.emit()
	assert_int(seen).is_greater(Shipped.STAGES)
	assert_array(problems).override_failure_message(_report(problems)).is_empty()


func test_the_more_button_is_beside_the_scroll_bar() -> void:
	await _open(COMPACT)
	var problems: Array = []
	var bars: int = 0
	for stage_id: StringName in [&"mystery_forest.s10", &"space_adventure.s12", &"robo_factory.s10", &"adventure_island.s01"]:
		await _enter(stage_id, _p.reference_program(stage_id))
		for window: Vector2i in [COMPACT, REGULAR]:
			await _window(window)
			for t: Array in TEXTS:
				await _text(t)
				var area: ProgramAreaView = _p.screen.editor.program_area
				area.get_scroll().scroll_vertical = 0
				area.get_scroll().scroll_horizontal = 0
				await _p.sh.frames(2)
				var bar: VScrollBar = area.get_scroll().get_v_scroll_bar()
				bars += 1 if bar.is_visible_in_tree() else 0
				var edge: float = bar.get_global_rect().position.x if bar.is_visible_in_tree() else area.get_scroll().get_global_rect().end.x
				var across: HScrollBar = area.get_scroll().get_h_scroll_bar()
				var corner: Control = area.find_child("BarCorner", true, false) as Control
				if corner.visible != (bar.visible and across.visible) or (corner.visible and not Rect2(bar.get_global_rect().position.x, across.get_global_rect().position.y,
						bar.size.x, across.size.y).is_equal_approx(corner.get_global_rect())):
					problems.append("%s %s %s: blocks show through the corner between the bars %s" % [stage_id, window, t, corner.get_global_rect()])
				if area.more_button.get_global_rect().end.x > edge:
					problems.append("%s %s %s: the button ends at %.0f, the bar starts at %.0f" % [stage_id, window, t, area.more_button.get_global_rect().end.x, edge])
	assert_int(bars).override_failure_message("no stage had a scroll bar").is_greater(8)
	assert_array(problems).override_failure_message(_report(problems)).is_empty()


# ------------------------------------------------------------------ 팔레트

## 블록 이름은 띄어쓰기에서만 줄이 바뀐다 — 무늬 띠 · 남은 개수 · 자물쇠가 함께 있는 가장 좁은 타일에서도
## @test-id BUG-0149
func test_palette_names_never_break_inside_a_word(timeout := 600000) -> void:
	await _open(COMPACT)
	var problems: Array = []
	var tight: int = 0
	for st: StageDefinition in _stages():
		await _enter(st.stage_id, _program_of(st, false))
		for hard: bool in [false, true]:
			for key: StringName in [&"high_contrast", &"color_patterns"]:
				_p.services().settings.set_value(&"accessibility", key, hard)
			for window: Vector2i in [COMPACT, REGULAR]:
				await _window(window)
				for t: Array in TEXTS:
					await _text(t)
					for tile: BlockView.Part in _p.screen.editor.palette_view.tiles:
						var l: BlockView.FitLabel = tile.get_node(^"Name") as BlockView.FitLabel
						var where: String = "%s %s %s%s %s '%s'" % [st.stage_id, window, t, " patterns" if hard else "", tile.name, l.text]
						if l.autowrap_mode != TextServer.AUTOWRAP_OFF or l.shown_width() > l.size.x + 0.5:
							problems.append("%s: breaks anywhere (%.0f px for %.0f)" % [where, l.size.x, l.shown_width()])
						if l.text.replace("\n", " ") != String(TranslationServer.translate(l.get_key())):
							problems.append("%s: not the whole name" % where)
						for badge: String in ["Lock", "Remaining"]:
							var b: Control = tile.find_child(badge, true, false) as Control
							if b == null:
								continue
							tight += 1
							if b.get_global_rect().grow(-0.5).intersects(l.get_global_rect()) or not tile.get_global_rect().encloses(b.get_global_rect()):
								problems.append("%s: %s %s against the name %s in %s" % [where, badge, b.get_global_rect(), l.get_global_rect(), tile.get_global_rect()])
	assert_int(tight).override_failure_message("no tile had a badge").is_greater(20)
	assert_array(problems).override_failure_message(_report(problems)).is_empty()


# ------------------------------------------------------------------ 실패한 자리

## 걸어서 닿을 수 있는 칸과 그 바깥의 구멍(판 밖 포함) 어디서 실패해도: 고리와 그 옆 그림이 액자 안에 있고 실패 패널 · 카메라 단추에 가리지 않는다
func test_the_failure_ring_is_whole_wherever_boko_can_fail(timeout := 900000) -> void:
	await _check_failure_rings(["en", "normal"])


## 글자가 크면 실패 패널도 높다 — 그때도
func test_the_failure_ring_is_whole_above_the_tallest_panel(timeout := 900000) -> void:
	await _check_failure_rings(["en", "large"])


func _check_failure_rings(text: Array) -> void:
	await _open(COMPACT)
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", true)                # 판이 미끄러지지 않고 바로 비킨다
	await _text(text)
	var problems: Array = []
	var seen: int = 0
	for st: StageDefinition in _stages():
		await _enter(st.stage_id)
		var view: BoardView = _p.presenter().get_board_view()
		var size: Vector2i = view.get_board_size()
		for z: int in range(-1, size.y + 1):
			for x: int in range(-1, size.x + 1):
				var cell := Vector2i(x, z)
				if not _is_reachable(view, cell):
					continue
				seen += 1
				_overlay().clear()
				_overlay().reset_failure_streak()
				_overlay().show_failure(_fail(cell))
				await _p.sh.frames(1)
				var r: float = maxf(16.0, _overlay().marks.cell_px(cell) * 0.45) + 6.0
				var at: Vector2 = _overlay().marks.cell_point(cell) as Vector2
				for box: Rect2 in [Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), _overlay().marks.ring_icon_rect(cell)]:
					if not Rect2(Vector2.ZERO, _overlay().size).encloses(box):
						problems.append("%s %s: %s leaves the board %s" % [st.stage_id, cell, box, _overlay().size])
					for card: Control in [_overlay().failure_panel, _overlay().camera_top_button]:
						if box.intersects(Rect2(card.position, card.size)):
							problems.append("%s %s: %s is behind %s %s" % [st.stage_id, cell, box, card.name, Rect2(card.position, card.size)])
	assert_int(seen).is_greater(Shipped.STAGES * 8)
	assert_array(problems).override_failure_message("of %d, %s" % [seen, _report(problems)]).is_empty()


## 보코가 실패할 수 있는 칸: 설 수 있는 칸, 또는 그 옆의 빈칸 · 물 · 판 밖
static func _is_reachable(view: BoardView, cell: Vector2i) -> bool:
	var inside := Rect2i(Vector2i.ZERO, view.get_board_size())
	var stands := func(c: Vector2i) -> bool: return inside.has_point(c) and view.get_tile(c) != BoardView.VOID_TILE and view.get_tile(c) != &"wall"
	if stands.call(cell):
		return true
	if inside.has_point(cell) and view.get_tile(cell) == &"wall":
		return false
	for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if stands.call(cell + d):
			return true
	return false


## 진짜로 떨어뜨려 본다: 구멍에 빠진 보코도(세 칸 아래) 액자 안 · 패널 위에 다 보인다
func test_fallen_boko_is_not_behind_the_failure_panel() -> void:
	await _open(COMPACT)
	await _text(["en", "normal"])
	var st: StageDefinition = _p.services().worlds.get_stage(&"adventure_island.s07")
	await _enter(st.stage_id, _program_of(st, true))
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.FAILED)).is_true()
	assert_float(_p.presenter().get_actor_view().position.y).override_failure_message("Boko did not fall — pick another stage").is_less(-1.0)
	await get_tree().create_timer(BoardRoom.SEC + 0.3).timeout
	await _p.sh.frames(2)
	var panel: Control = _overlay().failure_panel
	assert_bool(panel.visible).is_true()
	for v: Vector2 in _boko_hull():
		assert_bool(Rect2(Vector2.ZERO, _overlay().size).has_point(v)).override_failure_message("%s leaves the board" % v).is_true()
		assert_float(v.y).override_failure_message("%s is behind the panel %s" % [v, panel.position]).is_less(panel.position.y)


# ------------------------------------------------------------------ 보코를 덮지 않는 표시

## 실패한 칸에 보코가 서 있을 때(네 방향으로): 고리는 보코의 발 앞으로만 지나가고(그래도 3분의 1 넘게 남는다), 번호와 까닭 그림은 보코 옆에 있다
func test_the_failure_marks_leave_boko_readable() -> void:
	await _open(COMPACT)
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", true)
	var problems: Array = []
	for stage_id: StringName in [&"adventure_island.s03", &"adventure_island.s08", &"robo_factory.s10", &"mystery_forest.s10", &"space_adventure.s12"]:
		await _enter(stage_id)
		var boko: Vector2i = EntityView.cell_of(_p.session().get_world().snapshot().actor["cell"])
		for window: Vector2i in [COMPACT, REGULAR]:
			await _window(window)
			await get_tree().create_timer(0.2).timeout                                   # 3D 그림도 100 ms 뒤 새 크기로
			for facing: String in ["N", "E", "S", "W"]:
				_p.presenter().get_actor_view().get_body().rotation.y = ActorView.facing_yaw(facing)
				_overlay().clear()
				_overlay().reset_failure_streak()
				_overlay().show_path([Vector2i(-9, -9), boko] as Array[Vector2i])
				_overlay().show_failure(_fail(boko))
				await _p.sh.frames(4)
				problems.append_array(_failure_mark_problems("%s %s %s" % [stage_id, window, facing], boko))
	assert_array(problems).override_failure_message(_report(problems)).is_empty()


func _failure_mark_problems(where: String, boko: Vector2i) -> Array:
	var out: Array = []
	var hull: PackedVector2Array = _boko_hull()
	var marks: OverlayMarks = _overlay().marks
	var rings: Array[Dictionary] = marks.drawn_marks(&"ring")
	assert_int(rings.size()).is_equal(1)
	var points: PackedVector2Array = rings[0]["points"]
	if points.size() < 16:
		out.append("%s: only %d of 48 parts of the ring are left" % [where, points.size()])
	for v: Vector2 in points:
		if _is_over(Rect2(v, Vector2.ZERO).grow(4.0), hull, 3.0):
			out.append("%s: the ring crosses Boko at %s" % [where, v])
	var own: Array = marks.drawn_marks(&"number").filter(func(d: Dictionary) -> bool: return d["cell"] == boko)
	assert_int(own.size()).is_equal(1)
	for d: Dictionary in own + marks.drawn_marks(&"ring_icon"):
		if _is_over(d["rect"], hull, 2.0):
			out.append("%s: the %s %s is on Boko" % [where, d["kind"], d["rect"]])
		if (d["rect"] as Rect2).get_center().distance_to(marks.cell_point(boko) as Vector2) > marks.cell_px(boko) * 1.6 + 30.0:
			out.append("%s: the %s is too far from its cell" % [where, d["kind"]])
	return out


## 구름 위의 보코(모험섬 10): 박자마다 — 구슬이 모두 그려지고(있음 · 없음 · 지금 · 다음) 서로 · 번호와 겹치지 않으며 보코의 몸에 닿지 않는다
func test_the_beats_stay_off_boko_on_a_cloud() -> void:
	await _open(COMPACT)
	var stage_id: StringName = &"adventure_island.s10"
	await _enter(stage_id, _p.reference_program(stage_id))
	var marks: OverlayMarks = _overlay().marks
	var clouds: Array[Dictionary] = marks.cloud_marks()
	var problems: Array = []
	var stood: int = 0
	for tick: int in range(1, 40):
		_p.press_step()
		assert_bool(await _p.wait_until(func() -> bool: return marks.get_tick() == tick or _p.controller().get_state() == ExecutionController.State.SUCCEEDED)).is_true()
		if _p.controller().get_state() == ExecutionController.State.SUCCEEDED:
			break
		await _p.sh.frames(2)
		var boko: Vector2i = EntityView.cell_of(_p.session().get_world().snapshot().actor["cell"])
		stood += 1 if clouds.any(func(c: Dictionary) -> bool: return c["cell"] == boko) else 0
		var hull: PackedVector2Array = _boko_hull()
		var marked: Array[Dictionary] = marks.drawn_marks(&"bead") + marks.drawn_marks(&"number") + marks.drawn_marks(&"hourglass")
		var beads: int = 0
		for c: Dictionary in clouds:
			beads += (c["beads"] as Array).size()
		if marks.drawn_marks(&"bead").size() != beads:
			problems.append("beat %d: %d of %d beads" % [tick, marks.drawn_marks(&"bead").size(), beads])
		for i: int in range(marked.size()):
			if _is_over(marked[i]["rect"], hull, 3.0):
				problems.append("beat %d: %s %s of %s is on Boko" % [tick, marked[i]["kind"], marked[i]["rect"], marked[i]["cell"]])
			for j: int in range(i):
				if marked[i]["cell"] == marked[j]["cell"] and (marked[i]["rect"] as Rect2).grow(-3.0).intersects((marked[j]["rect"] as Rect2).grow(-3.0)):
					problems.append("beat %d: %s and %s of %s overlap" % [tick, marked[i]["kind"], marked[j]["kind"], marked[i]["cell"]])
	assert_int(stood).override_failure_message("Boko never stood on a cloud").is_greater(0)
	assert_array(problems).override_failure_message(_report(problems)).is_empty()


## 걷는 동안에도 틀마다: 번호 · 구슬이 보코의 몸 한가운데로 들어오지 않는다(따라 비킨다)
func test_the_marks_step_aside_while_boko_walks() -> void:
	await _open(REGULAR)
	var stage_id: StringName = &"adventure_island.s10"
	await _enter(stage_id, _p.reference_program(stage_id))
	_p.set_speed(1.0)
	var marks: OverlayMarks = _overlay().marks
	var problems: Array = []
	var frames: int = 0
	_p.press_run()
	while not _p.controller().get_state() in [ExecutionController.State.SUCCEEDED, ExecutionController.State.ENDING] and frames < 2000:
		await get_tree().process_frame
		frames += 1
		var hull: PackedVector2Array = _boko_hull()
		for d: Dictionary in marks.drawn_marks(&"bead") + marks.drawn_marks(&"number"):
			if _is_over((d["rect"] as Rect2), hull, 9.0 if d["kind"] == &"bead" else 7.0):
				problems.append("frame %d: %s %s of %s is on Boko %s" % [frames, d["kind"], d["rect"], d["cell"], _p.presenter().get_actor_view().position])
	assert_int(frames).is_greater(60)
	assert_array(problems).override_failure_message(_report(problems)).is_empty()
