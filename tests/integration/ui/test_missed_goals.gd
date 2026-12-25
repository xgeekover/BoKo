extends GdUnitTestSuite
## (P8-M — BUG-0132 · UI_UX_SPEC §6.8 표 `goals_not_met` 줄 "못 이룬 목표 대상 반짝 + 목표 칩 흔들림") 목표를 다 이루지 못하고 끝나면 **무엇이 남았는지**(칩이 흔들림)와 **어디에 있는지**(보드의
## 그 칸이 반짝)를 알려 준다. 고치기 전에는 실패 패널의 글뿐이었다.
## ① 실제 실행(「실행」 클릭) — 출시 스테이지가 쓰는 목표 종류 여섯 전부(도착 · 모으기 · 건네기 · 켜기 · 그대로 두기 · 연료 남기기) + 섞인 것: 못 이룬 목표의 칸만 · 못 이룬 목표의 칩만.
##    이룬 목표의 칩은 그대로(그림 · 자리). 자리가 없는 목표(연료) = 칩만. 차례 = 패널이 먼저, 그다음 반짝 · 흔들림
## ② 1280×720 — 패널이 뜨면 판이 비켜(D-193 검토, BoardRoom) 못 이룬 칸이 패널이 열린 채로 반짝인다. 힌트 카드까지 함께 떠서 다 비킬 수 없으면 그 칸은 반짝이지 않고(반쯤 가린 고리
##    없음) 칩이 알린다 → 패널이 접힐 때(「고쳐 볼게」 · 첫 고치기) **그 칸들만 한 번** 반짝인다. 목표를 남기고 끝나는
##    출시 해답 전부(등록 데이터에서 셈)가 두 때 가운데 한 번은 보인다. 힌트 카드 · 처음 자리로 · 다음 실행이 먼저면 없음 ③ 움직임 줄이기 = 흔들지 않고 같은 시간 동안 멈춘 테두리 ④ 1초에 3번 넘게 깜빡이지 않음
## ⑤ 다른 실패 · 튜토리얼이 실패를 숨긴 실행 · 반짝이기 전에 「처음 자리로」 = 없음
## 기대값은 이 시험이 따로 센다: 못 이룬 목표 = 끝난 보드의 스냅숏과 스테이지 원본에서, 칸 = 그 엔티티 · 깃발의 자리.
## **실물**: 셸 전부 · 실제 모듈 4 · CodingEditorScreen · BoardOverlay · OverlayMarks · TopBar · 실행 엔진 · 평가 사슬. **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P := preload("res://tests/support/program_builder.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const REGULAR := Vector2i(1920, 1080)
const COMPACT := Vector2i(1280, 720)
const WATCH_MS: int = 3200                      # 실패 뒤 지켜보는 시간(반짝이 끝날 때까지)
const MOVED_PX: float = 2.0

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	_p.set_speed(1.0)
	_p.sh.ui().window_size_override = Vector2i.ZERO
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", false)
	_p.sh.ui().apply_text_size("normal")
	_p.services().localization.set_locale("ko")
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

func _open(window: Vector2i, reduce_motion: bool = false) -> void:
	_p = P4Shell.new()
	await _p.open(self, {"window_size": window}, ["res://modules"],
			JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", reduce_motion)


## 출시 섬 넷 — 이 시험의 저장(worlds_done_data 4)이 여는 섬(끼운 섬은 잠겨 있어 들어갈 수 없다)
func _shipped() -> Array:
	return _p.services().worlds.list_worlds().filter(func(w: RegisteredWorld) -> bool: return Shipped.has(w.module_id))


func _enter(stage_id: StringName, program: Dictionary, guides_seen: bool = true) -> void:
	if _p.flow() != GameState.Flow.MAIN_MENU:
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		await _p.idle()
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	if guides_seen:
		_p.mark_stage_guides_seen(stage_id)
	else:
		(_p.services().save.get_data().ui_state["seen_tips"] as Array).erase(String(TutorialDirector.seen_id(stage_id)))
	assert_bool(await _p.enter_stage(stage_id)).is_true()
	assert_bool(ProgramFill.fill(_p.session().get_program(), program).ok).is_true()
	await _p.sh.frames(2)
	_p.set_speed(3.0)


func _solution(stage_id: StringName, solution_id: String) -> Dictionary:
	var path: PackedStringArray = String(stage_id).split(".")
	for sol: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/stages/%s.json" % [path[0], path[1]])) as Dictionary)["reference_solutions"]:
		if String(sol["solution_id"]) == solution_id:
			return sol["program"]
	return {}


## W4 s06 기준 해답에서 「손」을 맨 뒤로: 첫 연료 전지를 지나쳐 깃발에는 닿지만 연료가 1만 남는다(목표 = 2 남기기) — 자리가 없는 목표
func _low_on_fuel() -> Dictionary:
	var program: Dictionary = _solution(&"space_adventure.s06", "par").duplicate(true)
	var body: Array = (program["main"] as Array)[0]["body"]
	body.append(body.pop_front())
	return program


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


func _click(c: Control) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = c.get_global_rect().get_center()
		ev.global_position = ev.position
		get_viewport().push_input(ev, true)
	await _p.sh.frames(1)


## 끝난 보드에서 못 이룬 목표들 {번호: [칸…]}(제품의 목표 판정을 쓰지 않는다 — 스냅숏과 스테이지 원본만)
func _missed() -> Dictionary:
	var stage: Dictionary = _p.session().stage.to_dict()
	var snap: BoardSnapshot = _p.session().get_world().snapshot()
	var goals: Array = (stage["goals"] as Dictionary)["list"]
	var out: Dictionary = {}
	for i: int in range(goals.size()):
		var g: Dictionary = goals[i]
		var cells: Array = []
		var met: bool = false
		match String(g["type"]):
			"reach":
				cells = [EntityView.cell_of(g["cell"])]
				met = snap.actor["cell"] == cells[0]
			"resource_at_least":
				met = int((snap.actor["resources"] as Dictionary).get("fuel", 0)) >= int(g["amount"])
			_:
				for e: Dictionary in snap.entities:
					var left: bool = false
					match String(g["type"]):
						"collect_all":
							left = e["type"] == g["entity_type"] and not bool(e["collected"])
						"activate_all":
							left = e["type"] == g["entity_type"] and String(e["state"]) != "on"
						"deliver":
							left = e["id"] == g["to_entity_id"] and String(e["state"]) != "served"
						"entity_state":
							left = e["id"] == g["entity_id"] and String(e["state"]) != String(g["state"])
					if left:
						cells.append(e["cell"])
				met = cells.is_empty()
		if not met:
			out[i] = cells
	return out


## 실행하고 끝까지 지켜본다: {panel, glint(처음 보인 때 ms, 없으면 −1), cells(반짝인 칸), moved(칩 → 가장 멀리 움직인 px), chip(처음 움직인 때), scales(고리 크기 열), hidden(패널에 가린 반짝 칸)}
func _run_and_watch(watch_ms: int = WATCH_MS) -> Dictionary:
	var ov: BoardOverlay = _overlay()
	var chips: Array[Button] = _p.screen.top_bar.get_goal_chips()
	var out: Dictionary = {"panel": -1, "glint": -1, "chip": -1, "end": -1, "cells": [], "moved": {}, "scales": [], "hidden": []}
	await _click(_p.screen.control_bar.run_button)
	assert_bool(await _p.wait_until(func() -> bool: return _p.controller().get_state() == ExecutionController.State.ENDING or _p.controller().get_state() == ExecutionController.State.FAILED)) \
			.override_failure_message(_p.state_name()).is_true()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < watch_ms:
		var now: int = Time.get_ticks_msec() - t0
		if ov.failure_panel.visible and int(out["panel"]) < 0:
			out["panel"] = now
		var cells: Array[Vector2i] = ov.marks.get_goal_cells()
		if not cells.is_empty():
			if int(out["glint"]) < 0:
				out["glint"] = now
			out["end"] = now
			(out["scales"] as Array).append(ov.marks.goal_ring_scale())
			for c: Vector2i in cells:
				if not (out["cells"] as Array).has(c):
					(out["cells"] as Array).append(c)
				var r: float = ov.marks.cell_px(c) * OverlayMarks.RING_RATIO
				var ring := Rect2((ov.marks.cell_point(c) as Vector2) - Vector2(r, r), Vector2(r, r) * 2.0)
				if ov.failure_panel.visible and ring.intersects(Rect2(ov.failure_panel.position, ov.failure_panel.size)):
					(out["hidden"] as Array).append(c)
		for i: int in range(chips.size()):
			var px: float = absf(chips[i].offset_transform_position.x) if chips[i].offset_transform_enabled else 0.0
			if px > MOVED_PX and int(out["chip"]) < 0:
				out["chip"] = now
			(out["moved"] as Dictionary)[i] = maxf(float((out["moved"] as Dictionary).get(i, 0.0)), px)
		await get_tree().process_frame
	return out


func _shaken(seen: Dictionary) -> Array:
	return (seen["moved"] as Dictionary).keys().filter(func(i: int) -> bool: return float(seen["moved"][i]) > MOVED_PX)


static func _sorted(cells: Array) -> Array:
	var out: Array = cells.duplicate()
	out.sort()
	return out


# ------------------------------------------------------------------ ①

## @test-id BUG-0132
func test_what_is_missing_shakes_and_where_it_is_glints(timeout := 700000) -> void:   # 실측 125 s × 5(기본 한도 300 s로는 여유가 적다 — D-182)
	await _open(REGULAR)
	var kinds: Dictionary = {}
	for row: Array in [
			[&"adventure_island.s01", _solution(&"adventure_island.s01", "fail_short"), [0]],                  # 도착
			[&"adventure_island.s03", _solution(&"adventure_island.s03", "fail_forgot_pickup"), [0]],         # 모으기
			[&"adventure_island.s09", _solution(&"adventure_island.s09", "fail_empty_hands"), [0]],           # 건네기
			[&"robo_factory.s01", _solution(&"robo_factory.s01", "fail_count_short"), [0]],                   # 켜기(넷 가운데 셋은 켰다)
			[&"space_adventure.s11", _solution(&"space_adventure.s11", "fail_hand_always"), [1, 2]],          # 그대로 두기 둘(모으기 · 도착은 이뤘다)
			[&"space_adventure.s06", _low_on_fuel(), [1]],                                                    # 연료 남기기(도착은 이뤘다)
			[&"mystery_forest.s08", _solution(&"mystery_forest.s08", "fail_no_pickup"), [0]],                 # 건네기만(도착은 이뤘다)
			[&"adventure_island.s11", _solution(&"adventure_island.s11", "fail_walk_hill"), [0, 1]]]:         # 둘 다
		var tag: String = String(row[0])
		await _enter(row[0], row[1])
		var icons: Array = _p.screen.top_bar.get_goal_chips().map(func(c: Button) -> String: return c.icon.resource_path)
		var seen: Dictionary = await _run_and_watch()
		var missed: Dictionary = _missed()
		assert_array(missed.keys()).override_failure_message("%s: this program no longer misses goals %s (%s)" % [tag, row[2], missed]).is_equal(row[2])
		var goals: Array = (_p.session().stage.to_dict()["goals"] as Dictionary)["list"]
		var want: Array = []
		for i: int in missed.keys():
			kinds[String(goals[i]["type"])] = true
			for c: Vector2i in missed[i]:
				if not _p.presenter().is_cell_fogged(c):
					want.append(c)
		assert_array(_sorted(seen["cells"])).override_failure_message("%s: glints at %s, missing are %s" % [tag, seen["cells"], want]).is_equal(_sorted(want))
		assert_array(_shaken(seen)).override_failure_message("%s: chips that shook %s, missing goals %s (%s)" % [tag, _shaken(seen), row[2], seen["moved"]]).is_equal(row[2])
		assert_array(_p.screen.top_bar.get_goal_chips().map(func(c: Button) -> String: return c.icon.resource_path)).is_equal(icons)
		assert_array(seen["hidden"]).override_failure_message("%s: a ring is half behind the panel" % tag).is_empty()
		assert_int(int(seen["chip"]) - int(seen["panel"])).override_failure_message("%s: the panel comes first, then the rest: %s" % [tag, seen]).is_between(400, 900)
		if not want.is_empty():
			assert_int(absi(int(seen["glint"]) - int(seen["chip"]))).override_failure_message("%s: %s" % [tag, seen]).is_less(120)
	var used: Dictionary = {}
	for w: RegisteredWorld in _shipped():
		for st: StageDefinition in _p.services().worlds.list_stages(w.module_id):
			for g: Dictionary in (st.to_dict()["goals"] as Dictionary)["list"]:
				used[String(g["type"])] = true
	assert_array(_sorted(kinds.keys())).override_failure_message("goal types of the shipped stages that this test does not miss").is_equal(_sorted(used.keys()))
	await _p.close()
	await _every_missed_tile_glints_once_on_a_small_screen()


## 1280×720 · 목표를 남기고 끝나는 출시 해답 전부: 패널이 열려 있을 때 반짝인 칸 + 「고쳐 볼게」 뒤에 반짝인 칸 = 못 이룬 목표의 칸 전부, 같은 칸이 두 번은 없음
func _every_missed_tile_glints_once_on_a_small_screen() -> void:
	await _open(COMPACT)
	var ended: int = 0
	var shown: int = 0
	for w: RegisteredWorld in _shipped():
		for st: StageDefinition in _p.services().worlds.list_stages(w.module_id):
			for sol: Dictionary in st.reference_solutions():
				if String((sol["expect"] as Dictionary).get("failure_code", "")) != "goals_not_met":
					continue
				ended += 1
				var tag: String = "%s %s" % [st.stage_id, sol["solution_id"]]
				await _enter(st.stage_id, sol["program"])
				var early: Array = (await _run_and_watch(1000))["cells"]
				await _wait_for_the_early_glint_to_end()
				await _click(_overlay().failure_panel.fold_button)
				assert_bool(_overlay().failure_panel.visible).is_false()
				var late: Array = await _glints_within(500)
				var want: Array = []
				var missed: Dictionary = _missed()
				for i: int in missed.keys():
					want.append_array((missed[i] as Array).filter(func(c: Vector2i) -> bool: return not _p.presenter().is_cell_fogged(c)))
				assert_array(late.filter(func(c: Vector2i) -> bool: return early.has(c))).override_failure_message("%s: glints twice" % tag).is_empty()
				assert_array(_sorted(early + late)).override_failure_message("%s: with the panel %s, after folding %s, missing are %s" % [tag, early, late, want]).is_equal(_sorted(want))
				shown += 1 if not want.is_empty() and (early + late).size() == want.size() else 0
	print("MISSED_GOALS_1280 ended=%d shown=%d" % [ended, shown])
	assert_int(ended).is_greater(0)
	assert_int(shown).is_equal(ended)


func _wait_for_the_early_glint_to_end() -> void:
	await _p.wait_until(func() -> bool: return _overlay().marks.get_goal_cells().is_empty(), 3000)


## ms 동안 반짝인 칸들
func _glints_within(ms: int) -> Array:
	var out: Array = []
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		for c: Vector2i in _overlay().marks.get_goal_cells():
			if not out.has(c):
				out.append(c)
		await get_tree().process_frame
	return out


# ------------------------------------------------------------------ ② · ③ · ④ · ⑤

## ② 1280×720 · W3 s08: 판이 비켜 반디(받을 친구)가 패널 위로 나온다 → 패널이 열린 채로 반짝이고 칩도 흔들린다(전에는 패널이 반디를 덮어 칩만 알렸다)
func test_a_target_glints_beside_the_open_panel() -> void:
	await _open(COMPACT)
	await _enter(&"mystery_forest.s08", _solution(&"mystery_forest.s08", "fail_no_pickup"))
	var seen: Dictionary = await _run_and_watch()
	var ov: BoardOverlay = _overlay()
	assert_str(ov.get_layout_mode()).is_equal("compact")
	assert_bool(ov.failure_panel.visible).is_true()
	var npc: Vector2 = ov.marks.cell_point((_missed()[0] as Array)[0]) as Vector2
	assert_bool(Rect2(ov.failure_panel.position, ov.failure_panel.size).has_point(npc)).override_failure_message("the panel covers the target").is_false()
	assert_array(_sorted(seen["cells"])).is_equal(_sorted(_missed()[0]))
	assert_array(seen["hidden"]).is_empty()
	assert_array(_shaken(seen)).is_equal([0])


## ② 1280×720 · en · 큰 글자 · W3 s08 · 힌트 카드도 열려 있다: 둘을 다 비킬 자리가 없어 반디가 가린다 → 보드는 반짝이지 않고 칩이 알린다
func test_a_target_behind_the_cards_is_told_by_the_chip_alone() -> void:
	await _open(COMPACT)
	await _big_words()
	await _enter(&"mystery_forest.s08", _solution(&"mystery_forest.s08", "fail_no_pickup"))
	await _click(_p.screen.control_bar.hint_button)
	var seen: Dictionary = await _run_and_watch()
	var ov: BoardOverlay = _overlay()
	assert_str(ov.get_layout_mode()).is_equal("compact")
	assert_bool(ov.hint_card.visible).is_true()
	assert_bool(_is_covered((_missed()[0] as Array)[0])).override_failure_message("the cards no longer cover the target — pick another stage").is_true()
	assert_array(seen["cells"]).is_empty()
	assert_array(_shaken(seen)).is_equal([0])


## 카드와 패널이 가장 높은 꼴(en · 큰 글자) — 둘이 함께 뜨면 판이 비켜도 다 보이지 못한다
func _big_words() -> void:
	_p.sh.ui().apply_text_size("large")
	_p.services().localization.set_locale("en")
	await _p.sh.frames(2)


## 그 칸의 반짝 고리가 카드나 패널에 걸리는가(제품의 판정을 쓰지 않는다)
func _is_covered(cell: Vector2i) -> bool:
	var ov: BoardOverlay = _overlay()
	var r: float = ov.marks.goal_mark_reach(cell)
	var ring := Rect2((ov.marks.cell_point(cell) as Vector2) - Vector2(r, r), Vector2(r, r) * 2.0)
	return [ov.hint_card, ov.failure_panel].any(func(c: Control) -> bool: return c.visible and ring.intersects(Rect2(c.position, c.size)))


## ② 첫 고치기로 접혀도 한 번 · 다시 펼쳤다 접으면 없음 · "⚠" 말풍선이 바로 뒤따르면 그쪽이 먼저(다음에 접을 때) · 힌트 카드나 처음 자리로가 먼저면 없음
func test_the_hidden_tiles_glint_once_when_the_panel_folds() -> void:
	await _open(COMPACT)
	await _big_words()
	var stage: StringName = &"mystery_forest.s08"
	var empty_hands: Dictionary = _solution(stage, "fail_no_pickup")
	var friend := Vector2i(4, 2)
	var ov: BoardOverlay = null
	for how: String in ["edit", "warning", "hint", "reset"]:
		await _enter(stage, empty_hands)
		await _click(_p.screen.control_bar.hint_button)                                     # 카드와 패널이 함께 떠서 반디가 가린다(패널만이면 판이 비켜 가리지 않는다)
		ov = _overlay()
		assert_array((await _run_and_watch(1000))["cells"]).is_empty()
		match how:
			"edit":
				assert_bool(_p.session().get_program().apply(EditOp.remove_node(_p.session().get_program().get_main()[0].node_id)).ok).is_true()
				assert_array(await _glints_within(500)).override_failure_message("the first edit folds the panel but the friend does not glint").is_equal([friend])
				await _wait_for_the_early_glint_to_end()
				await _click(ov.failure_chip)                                              # 다시 펼쳤다
				assert_bool(ov.failure_panel.visible).is_true()
				await _click(ov.failure_panel.fold_button)                                 # 다시 접는다
				assert_array(await _glints_within(500)).override_failure_message("glints again").is_empty()
			"warning":
				var bump := FailureExplanation.new()
				bump.message_key = "core.warn.blocked.wall"
				bump.mark_cells = [Vector2i(0, 2)]
				ov.fold_failure()
				ov.show_warning(bump)
				assert_array(await _glints_within(500)).override_failure_message("two marks at once").is_empty()
				ov.unfold_failure()
				ov.fold_failure()
				assert_array(await _glints_within(500)).is_equal([friend])
			"hint":
				await _click(_p.screen.control_bar.hint_button)
				assert_bool(ov.hint_card.visible).is_true()
				assert_array(await _glints_within(500)).is_empty()
				ov.hide_hint()
				ov.unfold_failure()
				ov.fold_failure()
				assert_array(await _glints_within(500)).override_failure_message("the hint came first").is_empty()
			"reset":
				await _click(_p.screen.control_bar.reset_button)
				assert_array(await _glints_within(500)).is_empty()


## ③ 흔들지 않고, 보드의 고리와 같은 시간 동안 멈춘 테두리 — 못 이룬 목표의 칩에만
func test_without_motion_the_chip_gets_a_steady_outline() -> void:
	await _open(REGULAR, true)
	await _enter(&"space_adventure.s11", _solution(&"space_adventure.s11", "fail_hand_always"))
	var bar: TopBar = _p.screen.top_bar
	var span: Dictionary = {}                                              # 칩 → [처음, 마지막] ms
	var watch := func() -> void:
		var t0: int = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 12000 and (span.is_empty() or range(4).any(func(i: int) -> bool: return bar.is_chip_outlined(i))):
			for i: int in range(4):
				if bar.is_chip_outlined(i):
					if not span.has(i):
						span[i] = [Time.get_ticks_msec(), 0]
					span[i][1] = Time.get_ticks_msec()
			await get_tree().process_frame
	watch.call()
	var seen: Dictionary = await _run_and_watch()
	assert_array(_shaken(seen)).override_failure_message("reduced motion must not shake").is_empty()
	assert_array(_sorted(span.keys())).is_equal([1, 2])
	for i: int in span.keys():
		assert_int(int(span[i][1]) - int(span[i][0])).is_between(int(OverlayMarks.GOAL_SEC * 1000.0) - 100, int(OverlayMarks.GOAL_SEC * 1000.0) + 150)
	assert_array(_sorted(seen["cells"])).is_equal([Vector2i(4, 1), Vector2i(9, 1)])
	assert_float((seen["scales"] as Array).max()).is_equal(1.0)
	assert_float((seen["scales"] as Array).min()).is_equal(1.0)


## ④ 고리가 커지는 횟수(1초 3번 안) · 끝나면 사라짐
func test_the_glint_is_gentle_and_goes_away() -> void:
	await _open(REGULAR)
	await _enter(&"adventure_island.s01", _solution(&"adventure_island.s01", "fail_short"))
	var seen: Dictionary = await _run_and_watch()
	var peaks: int = 0
	var scales: Array = seen["scales"]
	for i: int in range(1, scales.size()):
		peaks += 1 if float(scales[i - 1]) <= 1.1 and float(scales[i]) > 1.1 else 0
	var sec: float = float(int(seen["end"]) - int(seen["glint"])) / 1000.0
	assert_float(sec).is_between(1.5, 2.1)
	assert_int(peaks).is_equal(2)
	assert_float(float(peaks) / sec).is_less(3.0)
	assert_array(_overlay().marks.get_goal_cells()).is_empty()


## ⑤
func test_nothing_glints_for_other_endings() -> void:
	await _open(REGULAR)
	await _enter(&"adventure_island.s02", _solution(&"adventure_island.s02", "fail_wrong_turn"))              # 떨어짐
	var seen: Dictionary = await _run_and_watch(1600)
	assert_int(int(seen["panel"])).is_greater_equal(0)
	assert_array(seen["cells"]).is_empty()
	assert_array(_shaken(seen)).is_empty()
	await _enter(&"adventure_island.s02", P.main([P.move(1)]), false)                                         # 튜토리얼이 실패를 숨긴 실행
	assert_bool(_p.screen.tutorial.is_active() and _p.screen.tutorial.suppresses_failure()).is_true()
	seen = await _run_and_watch(1600)
	assert_array(_missed().keys()).is_equal([0])
	assert_int(int(seen["panel"])).override_failure_message("the tutorial no longer hides this failure").is_equal(-1)
	assert_array(seen["cells"]).is_empty()
	assert_array(_shaken(seen)).is_empty()
	await _enter(&"adventure_island.s01", _solution(&"adventure_island.s01", "fail_short"))                   # 반짝이기 전에 처음 자리로
	seen = await _run_and_watch(250)
	assert_int(int(seen["panel"])).is_greater_equal(0)
	await _click(_p.screen.control_bar.reset_button)
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 900:
		assert_array(_overlay().marks.get_goal_cells()).is_empty()
		assert_float(absf(_p.screen.top_bar.get_goal_chips()[0].offset_transform_position.x)).is_equal(0.0)
		await get_tree().process_frame
