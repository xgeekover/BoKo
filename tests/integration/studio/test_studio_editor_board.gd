extends GdUnitTestSuite
## 스튜디오 고치기 화면 1쪽 「판」(STUDIO.md 3.2절 · 3.3절 · 4절, 완료 기준 S-2 · S-3) — 실제 입력으로 놓기 · 칠하기 · 거절 · 카드 · 잇기 · 크기.

const Driver := preload("res://tests/integration/studio/studio_editor_driver.gd")

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()


func after_test() -> void:
	await _d.close()
	assert_array(_d.sh.mem_log.unconsumed_errors()).override_failure_message(str(_d.sh.mem_log.unconsumed_errors())).is_empty()


# ------------------------------------------------------------------------------------------------ 놓기

## 17종 + 출발 + 높이기 · 낮추기를 모두 타일을 누르고 칸을 눌러 놓는다. 자리마다 되는 땅이 다르다
func test_every_piece_is_placed_by_pressing() -> void:
	await _d.open(self)
	var b: StudioBoard = _d.board()
	var cell := Vector2i(2, 2)
	for tile: StringName in [&"wall", &"water", &"void", &"goal", &"ground"]:
		await _d.pick_tool(tile)
		await _d.click_cell(cell)
		assert_str(String(b.tile_at(cell))).override_failure_message("tile %s was not placed" % tile).is_equal(String(tile))
		assert_str(_d.status()).is_equal("core.studio.line.paint")
	for piece: StringName in StudioBoard.ITEMS + StudioBoard.MACHINES:
		await _d.pick_tool(StudioPieces.ERASER)
		await _d.click_cell(cell)
		await _d.click_cell(cell)                          # 물건을 지운 다음 땅으로
		if piece == &"bridge" or piece == &"timed_platform":
			await _d.pick_tool(&"void")
			await _d.click_cell(cell)
		await _d.pick_tool(piece)
		await _d.click_cell(cell)
		assert_str(String(b.entity_at(cell).get("type", ""))).override_failure_message("%s was not placed (says %s)" % [piece, _d.status()]).is_equal(String(piece))
		assert_object(_d.canvas().get_scene().get_presenter().get_entity_view(String(b.entity_at(cell)["id"]))).is_not_null()     # 3D에도 있다
	await _d.pick_tool(StudioPieces.ERASER)
	await _d.click_cell(cell)
	await _d.click_cell(cell)
	await _d.pick_tool(StudioPieces.RAISE)
	await _d.click_cell(cell)
	await _d.click_cell(cell, 0.3)
	assert_int(b.height_at(cell)).is_equal(2)
	await _d.pick_tool(StudioPieces.LOWER)
	await _d.click_cell(cell, 0.3)
	assert_int(b.height_at(cell)).is_equal(1)
	await _d.pick_tool(StudioPieces.START)
	await _d.click_cell(Vector2i(4, 3))
	assert_vector(b.get_start()).is_equal(Vector2i(4, 3))


## 까닭 코드마다 아이 말이 나오고 판은 그대로다(S-3). 화면에 코드가 보이지 않는다. 흔들리는 칸 = 누른 칸
func test_every_refusal_is_said_in_words() -> void:
	await _d.open(self)
	var b: StudioBoard = _d.board()
	b.place_tile(Vector2i(2, 2), &"water")
	b.place_entity(Vector2i(3, 3), &"switch")
	await _d.frames(2)
	var start: Vector2i = b.get_start()
	var cases: Array[Array] = [                               # [도구, 칸, 까닭]
		[&"gem", Vector2i(2, 2), "needs_ground"], [&"timed_platform", Vector2i(1, 1), "needs_void"], [&"bridge", Vector2i(1, 1), "needs_gap"],
		[&"gem", start, "start_here"], [&"wall", start, "start_here"], [StudioPieces.START, Vector2i(2, 2), "start_needs_ground"],
		[StudioPieces.RAISE, Vector2i(2, 2), "height_needs_ground"], [StudioPieces.LOWER, Vector2i(1, 1), "height_end"]]
	for c: Array in cases:
		await _d.pick_tool(c[0])
		var before: StudioBoard = _copy(b)
		var at: Vector2 = _d.at_cell(c[1])
		_d.mouse(at, true)
		assert_str(_d.status()).override_failure_message("%s on %s says %s" % [c[0], c[1], _d.status()]).is_equal("core.studio.no.%s" % c[2])
		assert_dict(_d.canvas().get_flash()).contains_key_value("cell", c[1])
		_d.mouse(at, false)
		await _d.frames(1)
		_assert_words(String(c[2]))
		assert_bool(b.same_as(before)).override_failure_message("a refused press changed the board: %s" % c[2]).is_true()
	# 판 밖
	await _d.pick_tool(&"gem")
	await _d.click(_d.canvas().global_position + Vector2(40.0, 200.0))
	assert_str(_d.status()).is_equal("core.studio.no.outside")
	_assert_words("outside")
	# 잇기 모드에서 이을 수 없는 칸
	await _d.pick_tool(&"switch")
	await _d.click_cell(Vector2i(3, 3))
	await _d.click_cell(Vector2i(1, 1))
	assert_str(_d.status()).is_equal("core.studio.no.link_needs_machine")
	_assert_words("link_needs_machine")
	assert_dict(b.entity_at(Vector2i(1, 1))).is_empty()
	# 판 크기 끝
	await _d.press(_d.ed.size_button)
	for i: int in range(3):
		await _d.press(_d.ed.board_page.card.get_size_button(Vector2i.RIGHT))
	assert_vector(b.get_size()).is_equal(Vector2i(8, 5))
	assert_str(_d.status()).is_equal("core.studio.no.size_end")
	_assert_words("size_end")


func _assert_words(code: String) -> void:
	var t: String = _d.ed.get_status_text()
	assert_str(t).override_failure_message("the child sees no words for %s: '%s'" % [code, t]).is_not_empty()
	assert_bool(t.contains(code) or t.contains("core.") or t.contains("_")).override_failure_message("a code is on the screen: '%s'" % t).is_false()


func _copy(b: StudioBoard) -> StudioBoard:
	var c := StudioBoard.new(_d.s.mechanics)
	c.set(&"_s", (b.get(&"_s") as Dictionary).duplicate(true))
	return c


## 움직임 줄이기: 거절한 칸은 흔들리지 않고 테두리만(UX-R20). 보통은 흔들린다
func test_refused_cell_shakes_only_with_motion() -> void:
	await _d.open(self)
	await _d.pick_tool(&"gem")
	for reduced: bool in [false, true]:
		_d.s.settings.set_value(&"accessibility", &"reduce_motion", reduced)
		_d.mouse(_d.at_cell(_d.board().get_start()), true)
		_d.mouse(_d.at_cell(_d.board().get_start()), false)
		var moved: float = 0.0
		var t0: int = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 200:
			await _d.frames(1)
			moved = maxf(moved, absf(float(_d.canvas().get_flash().get("offset", 0.0))))
		assert_bool(moved > 0.5).override_failure_message("reduced=%s moved %.1f px" % [reduced, moved]).is_equal(not reduced)
		while not _d.canvas().get_flash().is_empty():
			await _d.frames(1)


# ------------------------------------------------------------------------------------------------ 누른 자리 → 칸

## 벽 · 높인 땅 뒤: 보이는 윗면으로 고른다. 솟은 칸의 윗면은 뒤 칸의 자리 위에 있고, 앞면을 누르면 그 칸이다
func test_picking_behind_walls_and_raised_ground() -> void:
	await _d.open(self)
	var b: StudioBoard = _d.board()
	b.place_tile(Vector2i(2, 2), &"wall")
	b.change_height(Vector2i(4, 2), 1)
	b.change_height(Vector2i(4, 2), 1)
	await _d.frames(2)
	var p: StudioProjection = _d.canvas().get_projection()
	var px: float = p.px
	for raised: Vector2i in [Vector2i(2, 2), Vector2i(4, 2)]:
		var behind: Vector2i = raised + Vector2i.UP
		var flat := Rect2(p.origin + Vector2(float(raised.x), float(raised.y) * StudioProjection.SIN) * px - p.cell_px() * 0.5, p.cell_px())    # 솟지 않았을 때의 자리
		var lifted: float = flat.position.y - p.top_rect(raised).position.y
		assert_float(lifted).is_greater(20.0)
		assert_that(p.pick(flat.get_center() - Vector2(0.0, flat.size.y * 0.5 + 4.0))).is_equal(raised)          # 뒤 칸의 아랫부분은 솟은 윗면에 가렸다
		assert_that(p.pick(flat.get_center() - Vector2(0.0, flat.size.y * 0.5 + lifted + 4.0))).is_equal(behind) # 그 위로 보이는 부분은 뒤 칸
		assert_that(p.pick(Vector2(flat.get_center().x, flat.end.y - 3.0))).is_equal(raised)                     # 앞면
		assert_that(p.pick(Vector2(flat.get_center().x, flat.end.y + 3.0))).is_equal(raised + Vector2i.DOWN)
	# 실제 누름: 벽 뒤 칸의 보이는 띠 → 그 칸에 놓인다
	await _d.pick_tool(&"coin")
	await _d.click_cell(Vector2i(2, 1), 0.2)
	assert_str(String(b.entity_at(Vector2i(2, 1)).get("type", ""))).is_equal("coin")
	await _d.pick_tool(&"ground")
	await _d.click_cell(Vector2i(2, 2))                        # 벽의 보이는 윗면(뒤 칸 자리와 겹친다)
	assert_str(String(b.tile_at(Vector2i(2, 2)))).is_equal("ground")
	assert_str(String(b.entity_at(Vector2i(2, 1)).get("type", ""))).is_equal("coin")


## 셈(StudioProjection.pick)이 실제 3D 카메라와 같은가: 판 위 여러 자리에서 카메라의 선을 칸 상자들과 부딪쳐 본 답과 비교한다(SubViewport 화소 ↔ 논리 px 바꿈 포함)
func test_picking_agrees_with_the_real_camera() -> void:
	await _d.open(self)
	await _d.fill_board()
	_d.canvas().settle()
	var p: StudioProjection = _d.canvas().get_projection()
	var cam: Camera3D = _d.canvas().get_scene().get_camera()
	var view: Rect2 = _d.canvas().view_rect()
	var k: Vector2 = Vector2(_d.canvas().get_board_viewport().size) / view.size
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen: Dictionary = {}
	for i: int in range(3000):
		var at := Vector2(rng.randf_range(p.board_rect().position.x - 20.0, p.board_rect().end.x + 20.0), rng.randf_range(p.board_rect().position.y, p.board_rect().end.y))
		var from: Vector3 = cam.project_ray_origin((at - view.position) * k)
		var dir: Vector3 = cam.project_ray_normal((at - view.position) * k)
		var want: Variant = _first_hit(from, dir)
		if want is String:
			continue                                          # 경계 바로 위(반올림 자리)
		assert_that(p.pick(at)).override_failure_message("at %s: picked %s, camera sees %s" % [at, p.pick(at), want]).is_equal(want)
		seen[want] = true
	assert_int(seen.size()).is_equal(65)                      # 64칸 + 판 밖(null)이 모두 나왔다


## 카메라 선이 처음 닿는 칸(없으면 null, 경계 0.01 m 안이면 "edge"). 칸 = 바닥 0에서 윗면까지의 상자(윗면이 0이면 넓이만)
func _first_hit(from: Vector3, dir: Vector3) -> Variant:
	var b: StudioBoard = _d.board()
	var best: float = INF
	var hit: Variant = null
	for y: int in range(b.get_size().y):
		for x: int in range(b.get_size().x):
			var top: float = LowPolyPuzzle.WALL_RISE if b.tile_at(Vector2i(x, y)) == &"wall" else float(b.height_at(Vector2i(x, y))) * BoardView.HEIGHT_STEP
			for grow_: float in [0.01, -0.01]:
				var t: float = _box_hit(from, dir, Vector3(x - 0.5 - grow_, -0.0001, y - 0.5 - grow_), Vector3(x + 0.5 + grow_, top + 0.0001, y + 0.5 + grow_))
				if (t < INF) != (_box_hit(from, dir, Vector3(x - 0.5, -0.0001, y - 0.5), Vector3(x + 0.5, top + 0.0001, y + 0.5)) < INF):
					return "edge"
				if grow_ < 0.0 and t < best:
					best = t
					hit = Vector2i(x, y)
	return hit


static func _box_hit(from: Vector3, dir: Vector3, lo: Vector3, hi: Vector3) -> float:
	var t0: float = -INF
	var t1: float = INF
	for a: int in range(3):
		if absf(dir[a]) < 0.000001:
			if from[a] < lo[a] or from[a] > hi[a]:
				return INF
			continue
		t0 = maxf(t0, minf((lo[a] - from[a]) / dir[a], (hi[a] - from[a]) / dir[a]))
		t1 = minf(t1, maxf((lo[a] - from[a]) / dir[a], (hi[a] - from[a]) / dir[a]))
	return t0 if t0 <= t1 else INF


# ------------------------------------------------------------------------------------------------ 칠하기 · 되돌리기

## 끌어 칠하기 = 되돌리기 한 번. 빨리 끌어 칸을 건너뛰어도 사이 칸까지 칠한다. 물건은 끌어도 하나만
func test_a_stroke_is_one_undo() -> void:
	await _d.open(self)
	var b: StudioBoard = _d.board()
	var before: StudioBoard = _copy(b)
	await _d.pick_tool(&"wall")
	_d.mouse(_d.at_cell(Vector2i(1, 1)), true)
	_d.move(_d.at_cell(Vector2i(4, 1)), true)                 # 세 칸을 한 번에
	await _d.frames(2)
	_d.move(_d.at_cell(Vector2i(4, 1)) + Vector2(3.0, 2.0), true)
	_d.move(_d.canvas().global_position + _frozen_center(Vector2i(4, 3)), true)
	_d.mouse(_d.canvas().global_position + _frozen_center(Vector2i(4, 3)), false)
	await _d.frames(2)
	for c: Vector2i in [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(4, 2), Vector2i(4, 3)]:
		assert_str(String(b.tile_at(c))).override_failure_message("%s was skipped" % c).is_equal("wall")
	assert_int(b.count_tiles(&"wall")).is_equal(6)
	assert_bool(_d.ed.undo_button.disabled).is_false()
	await _d.press(_d.ed.undo_button)
	assert_bool(b.same_as(before)).override_failure_message("one press of undo did not take the whole stroke back").is_true()
	assert_bool(_d.ed.undo_button.disabled).is_true()
	await _d.key(KEY_Z, true, true)                            # 다시하기 · 되돌리기 단축키
	assert_int(b.count_tiles(&"wall")).is_equal(6)
	await _d.key(KEY_Z, true)
	assert_bool(b.same_as(before)).is_true()
	await _d.press(_d.ed.redo_button)
	assert_int(b.count_tiles(&"wall")).is_equal(6)
	await _d.pick_tool(&"coin")
	_d.mouse(_d.at_cell(Vector2i(1, 3)), true)
	_d.move(_d.at_cell(Vector2i(3, 3)), true)
	_d.mouse(_d.at_cell(Vector2i(3, 3)), false)
	await _d.frames(2)
	assert_int(b.count_of(&"coin")).is_equal(1)


## 끌기를 시작한 순간의 칸 한가운데(벽이 솟기 전 — 끄는 동안 고르는 자리는 이 모습 그대로)
func _frozen_center(cell: Vector2i) -> Vector2:
	var p: StudioProjection = _d.canvas().get_projection()
	return p.origin + Vector2(float(cell.x), float(cell.y) * StudioProjection.SIN) * p.px


## 벽의 윗면을 눌러 땅으로 바꾸면 그 자리에는 뒤 칸이 나타난다 — 손이 조금 떨려도 뒤 칸까지 칠하지 않는다
func test_a_shaky_press_does_not_paint_the_cell_behind() -> void:
	await _d.open(self)
	var b: StudioBoard = _d.board()
	b.place_tile(Vector2i(2, 2), &"wall")
	b.place_tile(Vector2i(2, 1), &"water")
	await _d.frames(2)
	await _d.pick_tool(&"ground")
	var at: Vector2 = _d.at_cell(Vector2i(2, 2), 0.1)
	_d.mouse(at, true)
	await _d.frames(2)
	_d.move(at + Vector2(2.0, 1.0), true)
	_d.mouse(at + Vector2(2.0, 1.0), false)
	await _d.frames(2)
	assert_str(String(b.tile_at(Vector2i(2, 2)))).is_equal("ground")
	assert_str(String(b.tile_at(Vector2i(2, 1)))).is_equal("water")


# ------------------------------------------------------------------------------------------------ 카드 · 잇기

## 놓은 것을 같은 도구로 다시 누르면(또는 도구 없이 · 오른쪽 누름) 카드가 열리고, 단추가 그것을 바꾼다. 카드는 고른 칸을 가리지 않는다
func test_pressing_a_piece_opens_its_card() -> void:
	await _d.open(self)
	await _d.fill_board()
	var b: StudioBoard = _d.board()
	var page: StudioBoardPage = _d.ed.board_page
	for cell: Vector2i in b.entity_cells() + ([b.get_start()] as Array[Vector2i]):
		var type: StringName = StringName(String(b.entity_at(cell).get("type", "start")))
		await _d.pick_tool(type)
		await _d.click_cell(cell)
		assert_bool(page.has_card()).override_failure_message("no card for %s" % type).is_true()
		assert_that(page.get_selected()).is_equal(cell)
		assert_str(page.card.get_title_key()).is_equal(StudioPieces.name_key(type))
		_d.canvas().settle()
		var hole: Rect2 = _d.canvas().get_projection().top_rect(cell)
		assert_bool(Rect2(page.card.position, page.card.size).intersects(hole)).override_failure_message("the card covers %s" % type).is_false()
		var action: StringName = b.options(cell)[0] if not b.options(cell).is_empty() else &""
		assert_bool(page.card.act_button.visible).is_equal(action != &"")
		if action != &"" and action != StudioBoard.ACT_LINK:
			var before: StudioBoard = _copy(b)
			await _d.press(page.card.act_button)
			assert_bool(b.same_as(before)).override_failure_message("%s: the card button changed nothing" % type).is_false()
			assert_bool(page.has_card()).is_true()
		await _d.key(KEY_ESCAPE)                              # Esc = 카드만 닫는다
		assert_bool(page.has_card()).is_false()
		assert_str(String(_d.sh.ui().top_screen_id())).is_equal("studio_editor")
	# 도구를 내려놓으면(같은 타일 다시) 누르기 = 보기, 다른 도구를 든 채 오른쪽 누름도 보기
	await _d.press(page.tools.get_tile(page.get_tool()))
	assert_str(String(page.get_tool())).is_equal("")
	await _d.click_cell(Vector2i(2, 6))
	assert_str(page.card.get_title_key()).is_equal("core.mechanic.gem.name")
	await _d.pick_tool(&"wall")
	await _d.click(_d.at_cell(Vector2i(3, 6)), MOUSE_BUTTON_RIGHT)
	assert_str(page.card.get_title_key()).is_equal("core.mechanic.coin.name")
	await _d.press(page.card.erase_button)
	assert_dict(b.entity_at(Vector2i(3, 6))).is_empty()
	assert_bool(page.has_card()).is_false()


## 스위치 카드 = 잇기 모드: 다리 · 문 · 컨베이어를 누르면 이어지고 다시 누르면 끊긴다. 그 밖의 칸은 까닭을 말한다. 열쇠 문은 스위치 문이 된다
func test_link_mode() -> void:
	await _d.open(self)
	await _d.fill_board()
	var b: StudioBoard = _d.board()
	var page: StudioBoardPage = _d.ed.board_page
	var sw := Vector2i(4, 4)
	await _d.pick_tool(&"switch")
	await _d.click_cell(sw)
	assert_bool(page.is_linking()).is_true()
	assert_str(_d.status()).is_equal("core.studio.line.link")
	for target: Vector2i in [Vector2i(3, 3), Vector2i(3, 0)]:
		await _d.click_cell(target)
		assert_array(b.links_of(sw)).contains([target])
		assert_str(_d.status()).is_equal("core.studio.line.linked")
	assert_str(String((b.entity_at(Vector2i(3, 3))["params"] as Dictionary)["requires_item"])).is_equal("none")
	assert_dict(page.card.get_sub().get_args()).contains_key_value("n", 3)
	await _d.click_cell(Vector2i(6, 2))                       # 이어져 있던 다리 → 끊김
	assert_array(b.links_of(sw)).contains_exactly_in_any_order([Vector2i(3, 3), Vector2i(3, 0)])
	assert_str(_d.status()).is_equal("core.studio.line.unlinked")
	await _d.press(page.card.act_button)                      # 「잇는 중」을 끄면 다시 보통 누르기
	assert_bool(page.is_linking()).is_false()
	await _d.pick_tool(&"door")
	await _d.click_cell(Vector2i(3, 3))
	assert_str(page.card.get_title_key()).is_equal("core.mechanic.door.name")
	assert_int(b.links_of(sw).size()).is_equal(2)


## 접힌 다리는 게임에서 안 보인다 → 고치기 화면에서는 반투명으로 펴서 그리고, 펴 두면 보통으로 그린다
func test_a_folded_bridge_is_drawn_as_a_ghost() -> void:
	await _d.open(self)
	await _d.fill_board()
	var b: StudioBoard = _d.board()
	var id: String = String(b.entity_at(Vector2i(6, 2))["id"])
	var view: EntityView = _d.canvas().get_scene().get_presenter().get_entity_view(id)
	assert_str(String(view.state)).is_equal("extended")
	assert_bool(_d.canvas().get_scene().is_ghost(id)).is_true()
	assert_str(String(b.entity_at(Vector2i(6, 2))["state"])).is_equal("retracted")                # 판은 접힌 그대로
	b.act(Vector2i(6, 2), StudioBoard.ACT_OPEN)
	await _d.frames(2)
	assert_bool(_d.canvas().get_scene().is_ghost(id)).is_false()


# ------------------------------------------------------------------------------------------------ 잠금 · 크기

## 아직 못 만난 블록이 있어야 하는 조각: 보이지만 자물쇠, 누르면 어느 섬에서 만나는지 말한다. 도구는 바뀌지 않는다
func test_a_locked_piece_says_where_to_meet_it() -> void:
	await _d.open(self, ["move_forward", "turn_left"] as Array[String])
	var page: StudioBoardPage = _d.ed.board_page
	for piece: StringName in [&"gem", &"switch", &"raise", &"lower"]:
		var tab: StringName = StudioPieces.tab_of(piece)
		if page.tools.get_tab() != tab:
			await _d.press(page.tools.get_tab_button(tab))
		var tile: StudioTile = page.tools.get_tile(piece)
		assert_bool(tile.is_visible_in_tree() and tile.is_locked()).override_failure_message("%s is not shown as locked" % piece).is_true()
		await _d.press(tile)
		assert_str(_d.status()).is_equal("core.studio.line.meet")
		var world: String = tr(_d.s.studio.meet_world_key(StudioPieces.lock_of(piece)))
		assert_str(_d.ed.get_status_text()).contains(world)
		assert_str(String(page.get_tool())).is_equal("wall")
	assert_bool(page.tools.get_tile(&"coin").is_locked()).is_false()


## 판 크기 카드: 3 ~ 8칸. 줄여서 사라진 것은 되돌리기로 돌아온다
func test_board_size_card() -> void:
	await _d.open(self)
	var b: StudioBoard = _d.board()
	b.place_entity(Vector2i(5, 3), &"coin")
	await _d.frames(1)
	await _d.press(_d.ed.size_button)
	var card: StudioPieceCard = _d.ed.board_page.card
	assert_bool(card.is_size_card()).is_true()
	await _d.press(card.get_size_button(Vector2i.LEFT))
	assert_vector(b.get_size()).is_equal(Vector2i(5, 5))
	assert_int(b.count_of(&"coin")).is_equal(0)
	assert_str(_d.ed.size_button.text).contains("5")
	await _d.press(_d.ed.undo_button)
	assert_vector(b.get_size()).is_equal(Vector2i(6, 5))
	assert_int(b.count_of(&"coin")).is_equal(1)
	for i: int in range(4):
		await _d.press(card.get_size_button(Vector2i.UP))
	assert_vector(b.get_size()).is_equal(Vector2i(6, 3))
	assert_str(_d.status()).is_equal("core.studio.no.size_end")
	await _d.press(_d.ed.size_button)
	assert_bool(_d.ed.board_page.has_card()).is_false()


# ------------------------------------------------------------------------------------------------ 말 · 저장 · 그리기

## 깃발을 지우면 목표가 꺼졌다고, 풀이가 있던 판을 고치면 다시 풀자고 말한다
func test_dropped_goal_and_stale_solution_are_said() -> void:
	await _d.open(self)
	const Kit := preload("res://tests/support/studio_kit.gd")
	_d.s.studio.current.solution = {"program": Kit.fresh_solution(), "blocks": 3, "commands": 11}
	await _d.pick_tool(&"wall")
	await _d.click_cell(Vector2i(1, 1))                        # 길 밖 — 풀이가 그대로 통한다
	assert_dict(_d.s.studio.current.solution).is_not_empty()
	assert_str(_d.status()).is_equal("core.studio.line.paint")
	await _d.click_cell(Vector2i(5, 2))                        # 길 위
	assert_dict(_d.s.studio.current.solution).is_empty()
	assert_str(_d.status()).is_equal("core.studio.line.board_changed")
	await _d.pick_tool(StudioPieces.ERASER)
	await _d.click_cell(Vector2i(5, 0))
	assert_bool(_d.board().is_goal_on(&"flag")).is_false()
	assert_str(_d.status()).is_equal("core.studio.dropped.flag")


## 저장이 안 되면 토스트 한 번(계속 안 되는 동안 다시 띄우지 않는다). 다시 됐다가 또 안 되면 또 한 번
func test_save_failure_shows_one_toast() -> void:
	await _d.open(self)
	var storage := _d.s.save_storage as InMemorySaveStorage
	var toasts: Array[int] = []
	for fails: bool in [true, true, false, true]:
		if fails:
			storage.fail_next_write()
		_d.board().place_tile(Vector2i(1 + toasts.size(), 1), &"wall")
		await _d.frames(2)
		_d.s.studio.flush()
		await _d.frames(1)
		assert_bool(_d.s.studio.has_save_failed()).is_equal(fails)
		toasts.append(Array(_d.sh.ui().get_toast_keys()).count("core.ui.toast.save_failed"))
	assert_array(toasts).is_equal([1, 1, 1, 2])
	_d.sh.mem_log.clear()


## 가만히 있으면 3D를 다시 그리지 않고(필요할 때만), 고치면 그 프레임에 한 번 다시 만든다. 가득 찬 8×8 판의 반응 시간은 재서 적는다(S-9 — 판정은 창 모드 측정)
func test_the_board_is_drawn_only_when_it_changes() -> void:
	await _d.open(self)
	await _d.fill_board()
	_d.canvas().settle()
	await _d.frames(3)
	var n: int = _d.canvas().get_render_count()
	await _d.frames(30)
	assert_int(_d.canvas().get_render_count()).is_equal(n)
	for i: int in range(5):
		_d.board().place_tile(Vector2i(i, 3) if i != 3 else Vector2i(7, 3), &"wall")          # 한 프레임에 여러 번 고쳐도
	var t0: int = Time.get_ticks_usec()
	_d.ed.commit()
	var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0
	await _d.frames(3)
	assert_int(_d.canvas().get_render_count() - n).is_less_equal(2)
	print("STUDIO_EDITOR commit on a full 8x8 board: %.1f ms" % ms)
	assert_float(ms).is_less(1000.0)                            # 느슨한 상한 — 시험 기계가 바쁠 수 있다
