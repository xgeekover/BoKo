extends GdUnitTestSuite
## (P8-M — BUG-0119 · UI_UX_SPEC §6.14 · UX-R16 · REQ-UI-015 · REQ-UI-806) **상호작용 피드백 표를 한 줄씩 걷는다.** 표에 적힌 시각 반응이 실제 제품에 있는가 — 소리만 있고 그림이 없는 줄
## (목표 칩 · 처음 자리로 · 단추 올림 · 연료 · 코인이 그랬다)이 다시는 조용히 빠지지 않게.
## ① 정본의 표를 읽어 줄 이름을 이 시험의 표(ROWS)와 견준다 — 정본에 줄이 생기면 여기에도 증거를 적어야 통과한다.
## ② 줄마다 반응 조각 하나에 **제품 신호**(무엇이 그것을 일으키는가)와 증거(화면에서 실제로 본 것)를 적는다. 증거의 종류:
##    LIVE = 이 시험이 실제 셸 · 실제 모듈 · 실제 입력으로 그 자리에서 본다(움직이는 것은 틀마다 표본) · SUITE = 다른 시험이 이미 실제 화면으로 본다(그 시험이 있는지 확인) ·
## ③ 끝에 표를 찍는다(REACTION …). 증거 없는 줄은 하나도 허락하지 않는다.
## **실물**: 셸 전부 · 실제 모듈 4 · CodingEditorScreen · BoardPresenter · 절차 리그 · 보상 화면 · 월드맵 · 꾸미기 화면 · BlockEditor. **대역**: TestServices · (편집기 줄) EditorDriver.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const EditorDriver = preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const P := preload("res://tests/support/program_builder.gd")
const CANON: String = "res://docs/game-design/UI_UX_SPEC.md"
const SECTION: String = "### 6.14 "

## 정본 줄 이름 → [[조각, 종류, 제품 신호, 증거 이름(LIVE = _seen의 키 · SUITE = 파일::시험)]…]
const ROWS: Dictionary = {
	"버튼 마우스 올림 / 누름": [
		["올림: 그림 1.03배", "LIVE", "BaseButton.mouse_entered → HoverGrow", "hover grows"],
		["올림: 밝게", "LIVE", "테마 hover 상자", "hover brighter"],
		["누름: 옆면이 얇아짐", "LIVE", "BaseButton DRAW_PRESSED · 테마 pressed 상자", "press lip"]],
	"블록 집기": [["그림자 · 손 모양", "SUITE", "BlockEditor.sfx_cue(pick)", "res://tests/unit/presentation/editor_blocks/test_pick_and_snap.gd::test_a_picked_block_is_lifted_and_its_new_place_sparkles"]],
	"놓을 자리 미리 보기": [["점선 윤곽(겹쳐 그림 — §5.2)", "LIVE", "BlockEditor 끌기 → DropMarker", "drop marker"]],
	"블록 끼움": [["레일 점 반짝", "SUITE", "BlockEditor.sfx_cue(snap)", "res://tests/unit/presentation/editor_blocks/test_pick_and_snap.gd::test_a_tapped_block_sparkles_where_it_lands"]],
	"놓을 수 없음": [
		["주황 윤곽 + 까닭", "LIVE", "DropMarker.ok = false · last_notice_key", "refused marker"],
		["제자리 귀환", "LIVE", "BlockEditor.sfx_cue(reject) → Ghost 트윈", "ghost flies back"]],
	"블록 빼기": [["작아짐", "LIVE", "BlockEditor.sfx_cue(delete) → Ghost 크기", "ghost shrinks"]],
	"되돌리기": [["바뀐 블록 반짝", "LIVE", "BlockEditor.sfx_cue(undo) → BlockView 밝기", "undo flash"]],
	"한도 도달": [["블록 수 칩 흔들림 + 자물쇠", "LIVE", "BlockCounter.shake() · state() = reached", "limit shake"]],
	"실행 시작": [
		["실행 단추 눌림 유지", "LIVE", "ExecutionController RUNNING → ControlBar.run_pressed_look", "run stays pressed"],
		["첫 블록 강조", "LIVE", "ExecutionController.node_entered → 화면 강조", "first block lit"]],
	"한 단계": [["다음 꼬리표가 옮겨 감", "LIVE", "ExecutionController PAUSED → BlockEditor.show_next_step", "next tag moves"]],
	"멈춤 / 처음 자리로": [
		["멈춤: 상태 칩 변경", "LIVE", "ExecutionController STOPPED → ControlBar 상태 칩", "stopped chip"],
		["처음 자리로: 시작 칸으로 순간 이동", "LIVE", "ExecutionController.reset() → BoardPresenter.sync_to", "back at start"],
		["처음 자리로: 작은 연기", "LIVE", "BoardPresenter.returned_to_start → OverlayMarks.puff", "puff"]],
	"보코 한 칸 걷기": [["걷기 동작", "LIVE", "actor_moved → 리그 walk", "rig walk"]],
	"회전 / 점프": [["돌기", "LIVE", "actor_turned → 리그 turn", "rig turn"], ["뛰기", "LIVE", "actor_jumped → 리그 jump", "rig jump"]],
	"경고(부딪힘 등)": [
		["보코 콩(앞 칸 쪽으로 갔다 돌아옴)", "LIVE", "actor_blocked → 보코 자리 트윈", "bump"],
		["짧은 말풍선", "LIVE", "StepInfo.last_warning → BoardOverlay.show_warning", "warning bubble"],
		["앞 칸 노란 테두리(§6.9)", "LIVE", "BoardOverlay.show_warning → OverlayMarks.show_warning_cells", "warned cell border"],
		["블록 노란 !", "SUITE", "FailureExplanation(비종료)", "res://tests/integration/coding/test_problem_blocks.gd::test_a_warned_block_keeps_a_small_yellow_mark"]],
	"떨어짐": [["실패 동작", "LIVE", "actor_fell → 리그 fail + 아래로", "rig fall"]],
	"컨베이어에 실려 감": [["미끄러짐", "LIVE", "actor_conveyed → 리그 idle인 채 자리 트윈", "slide"]],
	"줍기": [
		["코인: 짧은 반짝", "LIVE", "item_collected(coin) → OverlayMarks.glint", "coin glint"],
		["그 밖: 손 동작", "LIVE", "item_collected → 리그 interact", "hand picks up"]],
	"전달": [["손 동작 + NPC 반응", "LIVE", "item_delivered → 리그 interact · entity_state_changed(served) → NPC 리그 success", "npc served"]],
	"오브젝트 상태 바뀜": [
		["스위치", "LIVE", "entity_state_changed → EntityView", "moves switch"], ["다리", "LIVE", "〃", "moves bridge"],
		["문", "LIVE", "〃", "moves door"], ["장치", "LIVE", "〃", "moves device"], ["구름", "LIVE", "〃(cause: tick)", "moves timed_platform"]],
	"빈손 상호작용": [["갸웃", "LIVE", "interacted_nothing → 리그 interact(kind nothing)", "hand finds nothing"]],
	"NPC 한마디": [["말풍선", "LIVE", "npc_spoke → BoardOverlay.show_npc_line", "npc words"]],
	"목표 진행": [
		["목표 칩 숫자 튀어 오름", "LIVE", "goal_progress → TopBar.set_goal_progress", "goal chip jumps"],
		["다 이루면 ✔로 뒤집힘(§6.11-1)", "LIVE", "모든 목표 이룸 → TopBar 칩 그림", "goal chips turn into checks"]],
	"소리 없는 사건": [
		["연료 칸 깜빡", "LIVE", "out_of_fuel → BoardOverlay 연료 칸 테두리", "fuel blinks"],
		["1박자 쉼", "LIVE", "actor_waited → 한 박자 동안 제자리", "waits a beat"],
		["HUD 숫자(resource_changed)", "LIVE", "StepInfo.actor.resources → 보코 상태 칩", "fuel number"],
		["HUD 숫자(item_used)", "LIVE", "StepInfo.actor.inventory → 보코 상태 칩", "key number"]],
	"성공": [["성공 말풍선 + 색종이", "LIVE", "run_concluded(성공) → BoardOverlay.show_success", "success bubble"]],
	"실패": [
		["실패 패널", "LIVE", "run_concluded(실패) → BoardOverlay.show_failure", "failure panel"],
		["못 이룬 목표: 그 칸 반짝(§6.8 goals_not_met)", "LIVE", "RunReport.goal_status → BoardOverlay → OverlayMarks.show_goal_cells", "missed goal glints"],
		["못 이룬 목표: 그 칩 흔들림(§6.8 goals_not_met)", "LIVE", "BoardOverlay.goals_missed → TopBar.shake_goals", "missed goal chip shakes"],
		["실패한 블록 표시(§6.8-2)", "SUITE", "FailureExplanation.node_id · block_marker", "res://tests/integration/coding/test_problem_blocks.gd::test_every_failure_marks_the_block_that_caused_it"]],
	"별 채움 / 코인 카운트": [["별 튀어 오름", "LIVE", "RewardScreen._fill_star", "star pops"], ["숫자 굴러감", "LIVE", "RewardScreen 카운트업", "coins count up"]],
	"업적": [["토스트(배지 그림)", "LIVE", "events.achievement_unlocked → UIManager 토스트", "badge toast"]],
	"레벨 업 · 새 섬 열림 · 꾸미기 입기 · 힌트 열기 · 바람방울 줍기": [
		["레벨 업: 보상 화면 줄", "SUITE", "RewardGrant.level_after", "res://tests/integration/ui/test_reward_screen.gd::test_level_up_banner_and_sounds_in_order"],
		["새 섬: 월드맵 카드", "SUITE", "WorldMapModel.Entry.is_new", "res://tests/integration/ui/test_world_map_screen.gd::test_new_island_banner_only_when_the_next_world_is_registered"],
		["꾸미기 입기: 미리보기 반짝", "LIVE", "CharacterStatusScreen._sparkle", "equip sparkle"],
		["힌트 열기: 힌트 카드", "LIVE", "ControlBar.hint_pressed → BoardOverlay.show_hint", "hint card"],
		["바람방울 줍기: 허브에서 사라짐", "SUITE", "HubBells.bell_picked", "res://tests/integration/explore/test_hub_bells.gd::test_bell_pickup_saved_and_counted"]],
}

var _p: P4Shell = null
var _d: EditorDriver = null
var _seen: Dictionary = {}              # 증거 이름 → 본 것(처음 본 것 하나)
var _events: Array[StringName] = []     # 지금 명령의 사건들
var _drawn: Dictionary = {}             # 엔티티 id → 처음 그려진 모습
var _last_pos: Vector3 = Vector3.INF
var _waited_since: int = -1
var _numbers: Dictionary = {}           # 보코 상태 칩의 종류 → 앞 틀의 숫자


func after_test() -> void:
	if _d != null:
		await _d.close()
		_d = null
	if _p == null:
		return
	_p.set_speed(1.0)
	_p.sh.ui().window_size_override = Vector2i.ZERO
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## @test-id BUG-0119
func test_every_row_of_the_reaction_table_is_seen_on_the_screen() -> void:
	assert_array(_canon_rows()).override_failure_message("the table of UI_UX_SPEC 6.14 and this test's table differ:\n%s\n%s" % [str(_canon_rows()), str(ROWS.keys())]) \
			.is_equal(ROWS.keys())
	await _walk_the_editor_rows()
	_p = P4Shell.new()                                                 # 넓은 화면 — 1280×720에서는 실패 패널이 못 이룬 목표의 칸을 덮어 칩만 흔들린다(test_missed_goals.gd)
	await _p.open(self, {"window_size": Vector2i(1920, 1080)}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	await _walk_the_control_rows()
	await _walk_the_board_rows()
	await _walk_the_shop_row()
	var missing: Array = []
	for row: String in ROWS.keys():
		for part: Array in ROWS[row]:
			var key: String = part[3]
			var state: String = "missing"
			match String(part[1]):
				"LIVE":
					state = "seen: %s" % _seen[key] if _seen.has(key) else "missing"
				"SUITE":
					state = "seen by %s" % key if _suite_has(key) else "missing"
			print("REACTION %s | %s | %s | %s" % [row, part[0], part[2], state])
			if state == "missing":
				missing.append("%s — %s (signal: %s, proof: %s)" % [row, part[0], part[2], key])
	assert_array(missing).override_failure_message("reactions of UI_UX_SPEC 6.14 that nobody sees on the screen:\n%s" % "\n".join(missing)).is_empty()


# ------------------------------------------------------------------ 표

## 정본 6.14절 표의 첫 칸(머리줄 · 구분줄 뺌)
func _canon_rows() -> Array:
	var out: Array = []
	var inside: bool = false
	for line: String in FileAccess.get_file_as_string(CANON).split("\n"):
		if line.begins_with("### "):
			inside = line.begins_with(SECTION)
		elif inside and line.begins_with("| ") and not line.begins_with("| 상호작용 |"):
			out.append(line.get_slice("|", 1).strip_edges())
	return out


func _suite_has(ref: String) -> bool:
	return FileAccess.get_file_as_string(ref.get_slice("::", 0)).contains("func %s(" % ref.get_slice("::", 1))


func _see(key: String, what: Variant = "yes") -> void:
	if not _seen.has(key):
		_seen[key] = str(what)


## 있으면 부르고 없으면 null(고치기 전 코드에서는 "missing"으로 떨어지게)
static func _ask(o: Object, method: StringName, args: Array = []) -> Variant:
	return o.callv(method, args) if o != null and o.has_method(method) else null


# ------------------------------------------------------------------ 편집기 줄(EditorDriver — 실제 BlockEditor · 실제 마우스 길)

func _walk_the_editor_rows() -> void:
	_d = EditorDriver.new()
	await _d.open(self, {"blocks": ["move_forward", "turn_left", "turn_right", "jump", "sense_blocked"], "max_blocks": 3}, P.main([P.move(1)]))
	var ed: BlockEditor = _d.editor
	var marker: Control = ed.get("_marker")
	await _d.drag_hold(await _d.tile_center(&"jump"), _d.main_gap_point(1))
	if marker.visible and String(marker.get("kind")) == "gap" and bool(marker.get("ok")):
		_see("drop marker", marker.get("rect"))
	_d.release(_d.main_gap_point(1))
	await _d.seconds(0.3)
	await _d.drag_hold(await _d.tile_center(&"sense_blocked"), _d.main_gap_point(1))
	if marker.visible and not bool(marker.get("ok")) and not ed.last_notice_key().is_empty():
		_see("refused marker", ed.last_notice_key())
	var ghost: Control = ed.find_children("Ghost", "", true, false)[0] as Control
	_d.release(_d.main_gap_point(1))
	await _d.frames(1)
	var from: Vector2 = ghost.position if is_instance_valid(ghost) else Vector2.ZERO
	await _d.seconds(0.08)
	if is_instance_valid(ghost) and ghost.position.distance_to(from) > 4.0:
		_see("ghost flies back", "%s → %s" % [from, ghost.position])
	await _d.seconds(0.4)
	var ids: Array = ed.get_program().get_main().map(func(n: ProgramNode) -> String: return n.node_id)
	await _d.drag_hold(_d.center_of(_d.head(ids[1])), _d.center_of(ed.palette_view))
	ghost = ed.find_children("Ghost", "", true, false)[0] as Control
	_d.release(_d.center_of(ed.palette_view))
	await _d.seconds(0.1)
	if is_instance_valid(ghost) and ghost.scale.x < 0.98 or ghost.scale.x > 1.02:
		_see("ghost shrinks", ghost.scale)
	await _d.seconds(0.4)
	await _d.key(KEY_Z, true)
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 400:
		for id: String in ids:
			var v: BlockView = ed.block_view(id)
			if v != null and v.modulate.r > 1.05:
				_see("undo flash", id)
		await get_tree().process_frame
	await _d.click(_d.tile(&"turn_right"))
	await _d.seconds(0.3)
	var counter: Control = ed.program_area.counter
	var home: float = counter.position.x
	await _d.click(_d.tile(&"turn_right"))
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 300:
		if absf(counter.position.x - home) > 2.0 and String(_ask(counter, &"state")) == "reached":
			_see("limit shake", "%.0f px" % absf(counter.position.x - home))
		await get_tree().process_frame
	await _d.close()
	_d = null


# ------------------------------------------------------------------ 단추 · 제어 바 줄

func _enter(stage_id: StringName, program: Dictionary, speed: float = 3.0) -> void:
	if _p.flow() != GameState.Flow.MAIN_MENU:
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		_p.sh.ui().close_modal(&"reward")
		await _p.idle()
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(stage_id)
	assert_bool(await _p.enter_stage(stage_id, program)).is_true()
	_p.set_speed(speed)
	_last_pos = Vector3.INF
	_drawn.clear()
	_numbers.clear()
	_events.clear()
	_waited_since = -1
	_p.presenter().command_started.connect(_on_command)


func _on_command(events: Array[SimulationEvent], _g: int, _s: int) -> void:
	_events.clear()
	for e: SimulationEvent in events:
		_events.append(e.type)
	_waited_since = Time.get_ticks_msec() if _events.has(&"actor_waited") else -1


func _solution(stage_id: StringName, solution_id: String) -> Dictionary:
	var path: PackedStringArray = String(stage_id).split(".")
	for sol: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/stages/%s.json" % [path[0], path[1]])) as Dictionary)["reference_solutions"]:
		if String(sol["solution_id"]) == solution_id:
			return sol["program"]
	return {}


func _mouse(at: Vector2, button: bool, pressed: bool) -> void:
	var ev: InputEventMouse = InputEventMouseButton.new() if button else InputEventMouseMotion.new()
	if button:
		(ev as InputEventMouseButton).button_index = MOUSE_BUTTON_LEFT
		(ev as InputEventMouseButton).pressed = pressed
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	ev.position = at
	ev.global_position = at
	get_viewport().push_input(ev, true)


func _click(c: Control) -> void:
	_mouse(c.get_global_rect().get_center(), true, true)
	_mouse(c.get_global_rect().get_center(), true, false)
	await _p.sh.frames(1)


func _wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame


func _walk_the_control_rows() -> void:
	await _enter(&"adventure_island.s11", _p.reference_program(&"adventure_island.s11"), 1.0)
	var bar: ControlBar = _p.screen.control_bar
	var b: Button = bar.step_button
	var at: Vector2 = b.get_global_rect().get_center()
	_mouse(at, false, false)
	await _wait_ms(200)
	if b.offset_transform_enabled and absf(b.offset_transform_scale.x - 1.03) < 0.002:
		_see("hover grows", b.offset_transform_scale)
	var normal := bar.run_button.get_theme_stylebox(&"normal") as StyleBoxFlat
	if (bar.run_button.get_theme_stylebox(&"hover") as StyleBoxFlat).bg_color.get_luminance() > normal.bg_color.get_luminance():
		_see("hover brighter", normal.bg_color)
	_mouse(at, true, true)
	await _p.sh.frames(1)
	if b.get_draw_mode() == BaseButton.DRAW_HOVER_PRESSED or b.get_draw_mode() == BaseButton.DRAW_PRESSED:
		var lip: int = (b.get_theme_stylebox(&"normal") as StyleBoxFlat).border_width_bottom
		if (b.get_theme_stylebox(&"pressed") as StyleBoxFlat).border_width_bottom < lip:
			_see("press lip", "%d → %d px" % [lip, (b.get_theme_stylebox(&"pressed") as StyleBoxFlat).border_width_bottom])
	_mouse(Vector2(2.0, 2.0), false, true)                       # 단추 밖에서 뗀다(누른 것이 아니게)
	_mouse(Vector2(2.0, 2.0), true, false)
	await _p.sh.frames(2)
	# 실행 시작 → 멈춤 → 처음 자리로
	await _click(bar.run_button)
	await _p.sh.frames(2)
	if bar.run_button.button_pressed and bar.run_button.disabled:
		_see("run stays pressed")
	var first: String = _p.session().get_program().get_main()[0].node_id
	if _p.screen.get_highlighted_node() == first:
		_see("first block lit", first)
	assert_bool(await _p.wait_walking()).is_true()
	await _wait_ms(250)
	await _click(bar.stop_button)
	await _p.sh.frames(2)
	if bar.get_status_key() == "core.ui.status.stopped":
		_see("stopped chip", bar.get_status_key())
	var start: Vector2i = EntityView.cell_of(((_p.session().stage.to_dict()["actor"] as Dictionary)["start"] as Dictionary)["cell"])
	var away: Vector3 = _p.presenter().get_actor_view().position
	await _click(bar.reset_button)
	var home: Vector3 = _p.presenter().get_actor_view().position
	if away.distance_to(home) > 0.1 and Vector2i(roundi(home.x / BoardView.CELL_SIZE), roundi(home.z / BoardView.CELL_SIZE)) == start:
		_see("back at start", start)
	var puffs: Variant = _ask(_overlay().marks, &"burst_cells", [&"puff"])
	if puffs is Array and (puffs as Array).has(start):
		_see("puff", start)
	# 한 단계: 다음 꼬리표가 다른 블록으로
	var tagged: Array[String] = []
	for i: int in range(4):
		await _click(bar.step_button)
		await _p.wait_state(ExecutionController.State.PAUSED)
		await _p.sh.frames(3)
		for n: ProgramNode in _p.session().get_program().get_main():
			if String(_p.screen.editor.run_aids_of(n.node_id).get("next", "")) == "next" and not tagged.has(n.node_id):
				tagged.append(n.node_id)
	if tagged.size() >= 2:
		_see("next tag moves", tagged)
	await _click(bar.reset_button)
	await _click(bar.hint_button)
	await _p.sh.frames(2)
	if _overlay().hint_card.is_visible_in_tree():
		_see("hint card")


func _overlay() -> BoardOverlay:
	return _p.screen.board_frame.get_overlay()


# ------------------------------------------------------------------ 보드 줄 — 실제 실행을 틀마다 표본

func _walk_the_board_rows() -> void:
	for row: Array in [[&"adventure_island.s11", "par"], [&"adventure_island.s11", "fail_walk_hill"], [&"adventure_island.s10", "par"],
			[&"robo_factory.s10", "par"], [&"space_adventure.s11", "par"], [&"space_adventure.s06", "par"], [&"space_adventure.s06", "fail_no_refuel"],
			[&"adventure_island.s02", "fail_wrong_turn"]]:
		await _enter(row[0], _solution(row[0], row[1]))
		await _watch_a_run()
	await _enter(&"adventure_island.s03", P.main([{"node_id": "n1", "block_id": "interact"}]))
	await _watch_a_run()


func _watch_a_run() -> void:
	await _click(_p.screen.control_bar.run_button)
	var t0: int = Time.get_ticks_msec()
	var end: ExecutionController.State = ExecutionController.State.RUNNING
	while Time.get_ticks_msec() - t0 < 30000:
		_sample()
		await get_tree().process_frame
		end = _p.controller().get_state()
		if end == ExecutionController.State.FAILED:
			t0 = Time.get_ticks_msec()
			while Time.get_ticks_msec() - t0 < 1200:                      # 패널 다음에 오는 것까지(못 이룬 목표)
				_sample()
				await get_tree().process_frame
			return
		if end == ExecutionController.State.SUCCEEDED and _p.sh.ui().top_screen_id() == &"reward":
			await _sample_the_reward()
			return
	assert_bool(false).override_failure_message("%s never ended (%s)" % [_p.session().stage.stage_id, _p.state_name()]).is_true()


func _sample() -> void:
	var ov: BoardOverlay = _overlay()
	var actor: ActorView = _p.presenter().get_actor_view()
	var rig: String = String(actor.get_rig().call(&"get_current_state"))
	var moved: float = actor.position.distance_to(_last_pos) if _last_pos != Vector3.INF else 0.0
	_last_pos = actor.position
	if _events.has(&"actor_moved") and rig == "walk" and moved > 0.0:
		_see("rig walk")
	if _events.has(&"actor_turned") and rig == "turn":
		_see("rig turn")
	if _events.has(&"actor_jumped") and rig == "jump":
		_see("rig jump")
	if _events.has(&"actor_blocked") and moved > 0.0:
		_see("bump")
	if _events.has(&"actor_fell") and rig == "fail" and actor.position.y < -0.2:
		_see("rig fall", "y %.1f" % actor.position.y)
	if _events.has(&"actor_conveyed") and rig == "idle" and moved > 0.0:
		_see("slide")
	if rig == "interact":
		if _events.has(&"item_collected"):
			_see("hand picks up")
		if _events.has(&"interacted_nothing"):
			_see("hand finds nothing")
	if _waited_since >= 0 and moved == 0.0 and Time.get_ticks_msec() - _waited_since > int(BoardPresenter.WALK_SEC / 3.0 * 1000.0) - 60:
		_see("waits a beat", "%d ms at 3x" % (Time.get_ticks_msec() - _waited_since))
	if ov.warning_bubble.is_visible_in_tree():
		_see("warning bubble")
	var bordered: Variant = _ask(ov.marks, &"get_warning_cells")
	if bordered is Array and not (bordered as Array).is_empty():
		_see("warned cell border", bordered)
	var npc: Control = ov.get("npc_bubble")
	if npc != null and npc.is_visible_in_tree():
		_see("npc words", _ask(npc, &"line_key"))
	var glints: Variant = _ask(ov.marks, &"burst_cells", [&"glint"])
	if glints is Array and not (glints as Array).is_empty():
		_see("coin glint", glints)
	if ov.is_success_shown() and ov.is_confetti_playing():
		_see("success bubble")
	if ov.failure_panel.is_visible_in_tree():
		_see("failure panel")
		if not ov.marks.get_goal_cells().is_empty():
			_see("missed goal glints", ov.marks.get_goal_cells())
	if _ask(ov, &"is_fuel_lit") == true:
		_see("fuel blinks")
	var chips: Array[Button] = _p.screen.top_bar.get_goal_chips()
	for c: Button in chips:
		if c.offset_transform_enabled and c.offset_transform_scale.x > 1.02:
			_see("goal chip jumps", c.text)
		if c.offset_transform_enabled and absf(c.offset_transform_position.x) > 2.0:
			_see("missed goal chip shakes", c.text)
	if chips.all(func(c: Button) -> bool: return c.icon != null and c.icon.resource_path.ends_with("/check.svg")):
		_see("goal chips turn into checks", chips.size())
	_sample_entities()
	var now: Dictionary = {}                                          # 보코 상태 칩에 그려진 숫자(다 쓴 것은 칩에서 빠진다 = 0)
	var row: Array[Node] = ov.actor_chip.get_child(0).get_children()
	for i: int in range(0, row.size() - 1, 2):
		now[(row[i] as TextureRect).texture.resource_path.get_file().get_basename()] = (row[i + 1] as Label).text
	for kind: String in _numbers.keys():
		if now.get(kind, "0") != _numbers[kind]:
			_see("%s number" % kind, "%s → %s" % [_numbers[kind], now.get(kind, "0")])
	_numbers = now
	var toast: Control = _p.sh.ui().get_toast_node()
	if toast != null and String(toast.get_meta(&"toast_kind", &"")) == "achievement" and (toast.get("_icon") as TextureRect) != null:
		_see("badge toast", (toast.get("_text") as Label).text)


## 엔티티마다 그려진 모습이 처음과 달라졌는가(상태 값이 아니라 그려진 부품)
func _sample_entities() -> void:
	for e: Dictionary in _p.session().stage.to_dict().get("entities", []):
		var ev: EntityView = _p.presenter().get_entity_view(String(e["id"]))
		var part: Node3D = ev.get("_moving")
		var look: String = ""
		match String(ev.entity_type):
			"switch", "door", "bridge":
				look = "%s %s" % [part.rotation.snappedf(0.05), part.scale.snappedf(0.05)]
			"device":
				look = str(ev.lamp_drawn().get("lit"))
			"timed_platform":
				look = String(ev.cloud_drawn())
			"npc":
				if ev.state == &"served" and String(ev.get_rig().call(&"get_current_state")) == "success":
					_see("npc served", ev.entity_id)
				continue
			_:
				continue
		if not _drawn.has(ev.entity_id):
			_drawn[ev.entity_id] = look
		elif String(_drawn[ev.entity_id]) != look:
			_see("moves %s" % ev.entity_type, "%s → %s" % [_drawn[ev.entity_id], look])


func _sample_the_reward() -> void:
	var reward := _p.sh.ui().get_top_screen() as RewardScreen
	var card: Node = reward.find_child("Coins", true, false)
	var coins: Label = card.find_child("Value", true, false) as Label if card != null else null
	var seen_text: Dictionary = {}
	var t0: int = Time.get_ticks_msec()
	while reward.is_animating() and Time.get_ticks_msec() - t0 < 6000:
		for i: int in range(3):
			var star := reward.find_child("Star%d" % (i + 1), true, false).get_node(^"Icon") as TextureRect
			if bool(star.get_meta(&"filled", false)) and absf(star.scale.x - 1.0) > 0.02:
				_see("star pops", "%.2f" % star.scale.x)
		if coins != null:
			seen_text[coins.text] = true
			if seen_text.size() > 2:
				_see("coins count up", seen_text.keys())
		await get_tree().process_frame


# ------------------------------------------------------------------ 꾸미기

func _walk_the_shop_row() -> void:
	_p.game().leave_stage(Route.Kind.MAIN_MENU)
	_p.sh.ui().close_modal(&"reward")
	await _p.idle()
	var owned: Array = _p.services().save.get_data().cosmetics_owned
	if not owned.has("core.cos_acc_flag"):
		owned.append("core.cos_acc_flag")
	var cs := _p.sh.ui().push(&"character_status", {"tab": &"wardrobe"}) as CharacterStatusScreen
	await _p.sh.frames(3)
	cs.select_slot(&"accessory")
	await _p.sh.frames(2)
	await _click(cs.get_tile(&"core.cos_acc_flag"))
	await _p.sh.frames(1)
	if not cs.find_children("Fx_equip_twinkle*", "", true, false).is_empty():
		_see("equip sparkle")
	_p.sh.ui().pop()
	await _p.sh.frames(1)
