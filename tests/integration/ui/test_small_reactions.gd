extends GdUnitTestSuite
## (P8-M — 계획 ID 없음 · BUG-0119의 규칙 쪽, UI_UX_SPEC §6.14 · §6.11-1 · §7.7) 표의 반응이 **어떻게** 나오는가 — 있는지는 test_reaction_table.gd(BUG-0119)가 본다.
## ① 단추에 마우스를 올림: 화면 순회(screen_tour)의 모든 보이는 단추 — 커진 그림이 이웃 단추를 덮거나 잘리지 않고, 단추의 자리 · 크기 · 누를 곳은 그대로. 못 누르는 단추 ·
##    움직임 줄이기 = 커지지 않음
## ② 목표 칩: 실행 중에 늘 때만 튄다(처음 자리에서 채워지는 연료 목표는 아님). 마지막 목표에서 왼쪽부터 150 ms 간격으로 ✔. 처음 자리로 = 바로 예전 그림. 움직임 줄이기 = 크기 변화 없이 차례로. 움직이는 동안에도 누를 곳 64 px 그대로
## ③ 연기: 보코가 옮겨졌을 때만(처음 실행 · 이미 처음 자리면 없음), 끝나면 다시 그리지 않음 · 코인 반짝: 그 코인의 칸, 멈추면 사라짐 · 둘 다 움직임 줄이기 = 멈춘 그림
## ④ 연료 칸: 1초에 3번 넘게 깜빡이지 않고 켜진 채 끝난다. 움직임 줄이기 = 깜빡이지 않음. 처음 자리로 = 꺼짐
## **실물**: 셸 전부 · 실제 모듈 · 화면 표의 모든 화면 · CodingEditorScreen · 실행 엔진. **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const S09: StringName = &"adventure_island.s09"
const S11: StringName = &"adventure_island.s11"
const W4_S06: StringName = &"space_adventure.s06"

var _p: P4Shell = null
var _sh: ShellFixture = null
var _stall_ms: int = 0              # 칩을 지켜보는 동안 가장 길었던 한 틀 — 컴퓨터가 바쁘면 본 때가 그만큼 어긋난다


func after_test() -> void:
	var sh: ShellFixture = _p.sh if _p != null else _sh
	if sh == null:
		return
	if _p != null:
		_p.set_speed(1.0)
	sh.ui().window_size_override = Vector2i.ZERO
	sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	var errs: Array[Dictionary] = sh.mem_log.unconsumed_errors()
	await sh.close()
	_p = null
	_sh = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _open(reduce_motion: bool = false) -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", reduce_motion)


func _enter(stage_id: StringName, solution_id: String, speed: float) -> void:
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(stage_id)
	var path: PackedStringArray = String(stage_id).split(".")
	var program: Dictionary = {}
	for sol: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/stages/%s.json" % [path[0], path[1]])) as Dictionary)["reference_solutions"]:
		if String(sol["solution_id"]) == solution_id:
			program = sol["program"]
	assert_bool(await _p.enter_stage(stage_id, program)).is_true()
	_p.set_speed(speed)


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


func _ms() -> int:
	return Time.get_ticks_msec()


func _wait_ms(ms: int) -> void:
	var t0: int = _ms()
	while _ms() - t0 < ms:
		await get_tree().process_frame


static func _hover(b: Control, on: bool) -> void:
	b.emit_signal(&"mouse_entered" if on else &"mouse_exited")


# ------------------------------------------------------------------ ①

func test_a_hovered_button_grows_without_touching_its_neighbours() -> void:
	_sh = await ScreenTour.open_shell(self)
	var tour := ScreenTour.new()
	var count: Dictionary = {"grown": 0, "held": 0}
	var problems: Array = []
	for size: Vector2i in ScreenTour.SIZES:
		_sh.ui().window_size_override = size
		_sh.ui().recompute_scale()
		await tour.walk(_sh, func(stop: Dictionary) -> void:
			var root: Node = ScreenTour.root_of(stop)
			var where: String = "%s:%s %d" % [stop["id"], stop["state"], size.x]
			var shown: Array[BaseButton] = []
			for n: Node in root.find_children("*", "BaseButton", true, false) if root != null else []:
				if (n as Control).is_visible_in_tree():
					shown.append(n as BaseButton)
			for b: BaseButton in shown:
				if not b.has_meta(&"hover_grow"):
					problems.append("%s: %s does not react to the mouse" % [where, b.name])
					continue
				if not HoverGrow.can_grow(b):
					count["held"] += 1
					continue
				count["grown"] += 1
				for other: BaseButton in shown:
					if other != b and not b.is_ancestor_of(other) and not other.is_ancestor_of(b) and not b.get_global_rect().intersects(other.get_global_rect()) \
							and HoverGrow.grown_rect(b).intersects(other.get_global_rect()):
						problems.append("%s: %s grows over %s" % [where, b.name, other.name]))
	print("HOVER_GROW %s" % str(count))
	assert_int(int(count["grown"])).is_greater(300)
	assert_array(problems).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(problems.slice(0, 40))]).is_empty()


func test_only_the_picture_grows() -> void:
	await _open()
	await _enter(S09, "par", 1.0)
	var bar: ControlBar = _p.screen.control_bar
	var before: Rect2 = bar.step_button.get_global_rect()
	_hover(bar.step_button, true)
	await _wait_ms(180)
	assert_float(HoverGrow.shown_scale(bar.step_button)).is_equal_approx(1.03, 0.001)
	assert_that(bar.step_button.get_global_rect()).is_equal(before)
	assert_bool(bar.step_button.offset_transform_visual_only).is_true()
	_hover(bar.step_button, false)
	await _wait_ms(180)
	assert_float(HoverGrow.shown_scale(bar.step_button)).is_equal_approx(1.0, 0.001)
	_hover(bar.reset_button, true)                                                   # 처음 자리 = 못 누름
	await _wait_ms(120)
	assert_float(HoverGrow.shown_scale(bar.reset_button)).is_equal(1.0)
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", true)
	_hover(bar.step_button, true)
	await _wait_ms(120)
	assert_float(HoverGrow.shown_scale(bar.step_button)).override_failure_message("reduced motion must not grow buttons").is_equal(1.0)


# ------------------------------------------------------------------ ②

## 칩마다 [✔가 된 때(ms), 가장 크게 튄 배율, 가장 좁아진 배율]
func _run_and_watch_chips() -> Array:
	var bar: TopBar = _p.screen.top_bar
	var chips: Array[Button] = bar.get_goal_chips()
	var out: Array = []
	for c: Button in chips:
		out.append([-1, 1.0, 1.0])
	_p.press_run()
	var t0: int = _ms()
	var last: int = t0
	_stall_ms = 0
	while _ms() - t0 < 20000 and not (out as Array).all(func(r: Array) -> bool: return int(r[0]) >= 0 and _ms() - int(r[0]) > 300):
		for i: int in range(chips.size()):
			var k: float = chips[i].offset_transform_scale.x if chips[i].offset_transform_enabled else 1.0
			out[i][1] = maxf(out[i][1], k)
			out[i][2] = minf(out[i][2], k)
			if int(out[i][0]) < 0 and chips[i].icon.resource_path.ends_with("/check.svg"):
				out[i][0] = _ms()
			assert_vector(chips[i].get_global_rect().size).is_equal(chips[i].size)          # 뒤집히는 동안에도 누를 곳은 그대로
		await get_tree().process_frame
		_stall_ms = maxi(_stall_ms, _ms() - last)
		last = _ms()
	return out


## 칩과 칩 사이 = 150 ms(§6.11-1) — 가장 길었던 틀만큼은 봐준다. 차례는 언제나 왼쪽부터
func _assert_one_by_one(seen: Array) -> void:
	var gap: int = int(seen[1][0]) - int(seen[0][0])
	assert_int(int(seen[0][0])).is_greater(0)
	assert_int(gap).override_failure_message("%s, longest frame %d ms" % [str(seen), _stall_ms]).is_between(maxi(0, 130 - _stall_ms), 180 + _stall_ms)


func test_goal_chips_jump_and_turn_into_checks_one_by_one() -> void:
	await _open()
	await _enter(S11, "par", 3.0)                                                          # 목표 둘: 도시락 전하기 · 보석
	var icons: Array = _p.screen.top_bar.get_goal_chips().map(func(c: Button) -> String: return c.icon.resource_path)
	var seen: Array = await _run_and_watch_chips()
	assert_int(seen.size()).is_equal(2)
	for r: Array in seen:
		assert_float(float(r[1])).override_failure_message(str(seen)).is_between(1.05, 1.17)
		assert_float(float(r[2])).override_failure_message("the chip did not turn over: %s" % str(seen)).is_less(0.6)
	_assert_one_by_one(seen)
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	_p.screen.control_bar.reset_pressed.emit()
	await _p.sh.frames(2)
	assert_array(_p.screen.top_bar.get_goal_chips().map(func(c: Button) -> String: return c.icon.resource_path)).is_equal(icons)
	assert_bool(_p.screen.top_bar.is_chip_done(0)).is_false()


## 연료 목표는 처음부터 값이 있다 — 스테이지를 열 때 · 처음 자리로 돌아올 때 칩이 튀지 않는다
func test_a_goal_that_starts_filled_does_not_jump_at_the_start() -> void:
	await _open()
	await _enter(W4_S06, "fail_no_refuel", 3.0)
	var chips: Array[Button] = _p.screen.top_bar.get_goal_chips()
	var jumped: Array[float] = [1.0]
	var watch := func(ms: int) -> void:
		var t0: int = _ms()
		while _ms() - t0 < ms:
			for c: Button in chips:
				jumped[0] = maxf(jumped[0], c.offset_transform_scale.x if c.offset_transform_enabled else 1.0)
			await get_tree().process_frame
	await watch.call(300)
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.FAILED)).is_true()
	_p.screen.control_bar.reset_pressed.emit()
	await watch.call(300)
	assert_float(jumped[0]).is_equal(1.0)


func test_goal_chips_without_motion() -> void:
	await _open(true)
	await _enter(S11, "par", 3.0)
	var seen: Array = await _run_and_watch_chips()
	for r: Array in seen:
		assert_float(float(r[1])).is_equal(1.0)
		assert_float(float(r[2])).is_equal(1.0)
	_assert_one_by_one(seen)


# ------------------------------------------------------------------ ③

func test_the_puff_shows_only_when_boko_was_moved_back() -> void:
	for reduce: bool in [false, true]:
		await _open(reduce)
		await _enter(S09, "par", 1.0)
		var marks: OverlayMarks = _overlay().marks
		_p.press_run()
		assert_bool(await _p.wait_walking()).is_true()
		assert_array(marks.burst_cells(&"puff")).override_failure_message("a first run starts where Boko already stands").is_empty()
		await _wait_ms(300)
		_p.screen.control_bar.reset_pressed.emit()
		await _p.sh.frames(1)
		assert_array(marks.burst_cells(&"puff")).contains_exactly([Vector2i(0, 3)])
		var shapes: Dictionary = {}
		var t0: int = _ms()
		while not marks.burst_cells(&"puff").is_empty() and _ms() - t0 < 2000:
			shapes[snappedf(float(((marks.get("_bursts") as Array)[0] as OverlayMarks.Burst).t), 0.01)] = true
			await get_tree().process_frame
		assert_int(_ms() - t0).is_between(450, 700)
		if reduce:
			assert_int(shapes.size()).override_failure_message("the puff moves although motion is reduced").is_equal(1)
		else:
			assert_int(shapes.size()).is_greater(5)
		_p.screen.control_bar.reset_pressed.emit()                                         # 이미 처음 자리
		await _p.sh.frames(1)
		assert_array(marks.burst_cells(&"puff")).is_empty()
		await after_test()


func test_the_coin_glints_where_it_lay() -> void:
	await _open()
	await _enter(S11, "par", 1.0)
	var marks: OverlayMarks = _overlay().marks
	_p.press_run()
	assert_bool(await _p.wait_until(func() -> bool: return not marks.burst_cells(&"glint").is_empty())).is_true()
	assert_array(marks.burst_cells(&"glint")).contains_exactly([Vector2i(0, 4)])
	assert_bool(_p.presenter().get_entity_view("coin_1").collected).is_true()
	_p.screen.control_bar.stop_pressed.emit(&"stop")
	_p.screen.control_bar.reset_pressed.emit()
	await _p.sh.frames(1)
	assert_array(marks.burst_cells(&"glint")).is_empty()


# ------------------------------------------------------------------ ④

func test_the_empty_fuel_gauge_blinks_gently() -> void:
	for reduce: bool in [false, true]:
		await _open(reduce)
		await _enter(W4_S06, "fail_no_refuel", 1.0)
		var ov: BoardOverlay = _overlay()
		_p.press_run()
		assert_bool(await _p.wait_until(func() -> bool: return ov.is_fuel_lit())).is_true()
		assert_bool(ov.actor_chip.is_visible_in_tree()).is_true()
		var on_at: Array[int] = [_ms()]
		var lit: bool = true
		var t0: int = _ms()
		while _ms() - t0 < 2000:
			if ov.is_fuel_lit() != lit:
				lit = not lit
				if lit:
					on_at.append(_ms())
			await get_tree().process_frame
		assert_int(on_at.size()).override_failure_message(str(on_at)).is_equal(1 if reduce else BoardOverlay.FUEL_BLINKS)
		for i: int in range(1, on_at.size()):
			assert_int(on_at[i] - on_at[i - 1]).override_failure_message("faster than 3 a second: %s" % str(on_at)).is_greater(334)
		assert_bool(ov.is_fuel_lit()).override_failure_message("the gauge must stay marked").is_true()
		_p.screen.control_bar.reset_pressed.emit()
		await _p.sh.frames(1)
		assert_bool(ov.is_fuel_lit()).is_false()
		await after_test()
