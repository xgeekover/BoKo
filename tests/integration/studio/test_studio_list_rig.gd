extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 스튜디오 목록 · 카드 모달 시험의 공통 틀: 실제 셸(ShellFixture — 실제 모듈 네 섬 · 카탈로그 · 테마) +
## 스테이지 만들기(StudioService 공개 길) · 진짜 키와 마우스(Viewport.push_input) · 실제 퍼즐 화면에서 풀기.
## 대역 = TestServices 기본(FakeClock · InMemorySaveStorage · InMemoryStudioShelf).

const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const Kit := preload("res://tests/support/studio_kit.gd")
const BLOCKS: Array[String] = ["move_forward", "turn_left", "turn_right", "interact"]
const SOLVE_MAX_MS: int = 20000
## 새 판의 풀이: 가장 짧은 것(블록 3) · 둘로 나눈 것(블록 4 · 걸음 같음)
const LONG_PROGRAM: Array = [["move_forward", 2], ["move_forward", 3], ["turn_left"], ["move_forward", 4]]

var sh: ShellFixture = null
var clock: FakeClock = null
var suite: Node = null


## unlocked = 첫 섬의 첫 미션을 끝낸 진행(StudioService.is_unlocked). size = 창 크기(논리 화면)
## extra = 셸에 더 넘길 것(예: 껐다 켜도 같은 save_storage · studio_shelf · clock)
func open(p_suite: Node, unlocked: bool = true, size: Vector2i = Vector2i(1280, 720), extra: Dictionary = {}) -> void:
	suite = p_suite
	clock = extra.get("clock", FakeClock.new()) as FakeClock
	sh = ShellFixture.new()
	var o: Dictionary = {"module_sources": [ResModuleSource.new("res://modules")], "clock": clock}
	o.merge(extra, true)
	await sh.open(suite, o)
	set_size(size)
	for id: String in BLOCKS:
		services().progression.mark_seen(&"block", StringName(id))
	if unlocked:
		unlock()
	services().game.open_world_map()
	await sh.idle()


func close() -> void:
	if sh != null:
		await sh.close()
	sh = null


func services() -> AppServices:
	return sh.services


func studio() -> StudioService:
	return sh.services.studio


func ui() -> UIManager:
	return sh.ui()


func first_mission() -> MissionDefinition:
	return services().worlds.list_missions(services().worlds.list_worlds()[0].module_id)[0]


func unlock() -> void:
	services().save.get_data().missions[String(first_mission().mission_id)] = {"state": "completed"}


func set_size(size: Vector2i) -> void:
	ui().window_size_override = size
	ui().recompute_scale()


func to_studio(args: Dictionary = {}) -> StudioListScreen:
	services().game.open_studio(args)
	await sh.idle(3)
	return ui().get_top_screen() as StudioListScreen


func list() -> StudioListScreen:
	return ui().get_top_screen() as StudioListScreen


func top() -> String:
	return String(ui().top_screen_id())


## 스테이지 하나를 만들어 저장한다(시계를 한 시간 넘긴다 — 나중에 만든 것이 더 새것). words가 있으면 만든 풀이로 완성까지. → id
func add_stage(words: Array = [], stars: int = 3, steps: Array = []) -> String:
	clock.advance(3600 * 1000)
	assert(studio().create().ok)
	var doc: StudioDoc = studio().current
	if not words.is_empty():
		doc.solution = {"program": Kit.fresh_solution() if steps.is_empty() else Kit.program(steps), "blocks": 3 if steps.is_empty() else steps.size(), "commands": 10}
		assert(studio().touch() == StudioService.KEPT)
		doc.best = {"stars": stars, "blocks": 3, "commands": 10}
		assert(studio().finish(words[0], words[1]).ok)
		doc.best = {"stars": stars, "blocks": 3, "commands": 10}
		assert(studio().touch() == StudioService.KEPT and studio().flush() == OK)
	else:
		studio().touch()                                                      # 손댄 판만 파일이 된다
		assert(studio().flush() == OK)
	return doc.studio_id


## 읽을 수 없는 파일을 선반에 둔다
func add_broken(studio_id: String = "st_000000ff") -> String:
	(services().save_storage as InMemorySaveStorage).put_text(StringName(studio_id), SaveStoragePort.Copy.PRIMARY, "{ broken")
	return studio_id


func focus() -> Control:
	return suite.get_viewport().gui_get_focus_owner()


func focus_name() -> String:
	return String(focus().name) if focus() != null else "<none>"


func key(code: Key, times: int = 1, ctrl: bool = false) -> void:
	for i: int in range(times):
		for down: bool in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = code
			ev.physical_keycode = code
			ev.ctrl_pressed = ctrl and not OS.has_feature("macos")           # edit_undo = Ctrl+Z, 맥에서는 ⌘Z
			ev.meta_pressed = ctrl and OS.has_feature("macos")
			ev.pressed = down
			suite.get_viewport().push_input(ev)
			await suite.get_tree().process_frame
	await suite.get_tree().process_frame


## 컨트롤 한가운데를 마우스로 한 번(논리 좌표 — 화면 크기 덮어쓰기에서도 그 자리)
func click(c: Control) -> void:
	for down: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = c.get_global_rect().get_center()
		ev.global_position = ev.position
		suite.get_viewport().push_input(ev, true)
		await suite.get_tree().process_frame
	await suite.get_tree().process_frame


func wheel(c: Control, button: MouseButton, times: int) -> void:
	for i: int in range(times):
		var ev := InputEventMouseButton.new()
		ev.button_index = button
		ev.pressed = true
		ev.factor = 1.0
		ev.position = c.get_global_rect().get_center()
		ev.global_position = ev.position
		suite.get_viewport().push_input(ev, true)
	await sh.frames(2)


func node(node_name: String) -> Control:
	return ui().get_top_screen().find_child(node_name, true, false) as Control


## 새 판 만들기 — 목록이 비었으면 큰 카드(아래 단추 없음 — D-193 검토), 아니면 아래 단추
func press_new() -> void:
	if (node("New") as Button).visible:
		await press("New")
	else:
		await click((ui().get_top_screen() as StudioListScreen).get_card(StudioCard.NEW_ID))


func press(node_name: String) -> void:
	(node(node_name) as Button).pressed.emit()
	await sh.frames(2)


## 지금 열린 스튜디오 퍼즐에 블록을 넣고 실제로 실행한다 → 스튜디오 카드가 뜰 때까지(배너 뒤)
func solve(steps: Array = []) -> void:
	var session: StageSession = services().stage_manager.get_session()
	clear_program()
	var i: int = 0
	for n: Dictionary in (Kit.fresh_solution() if steps.is_empty() else Kit.program(steps))["main"]:
		var at := SlotAddress.new()
		at.parent_id = ""
		at.slot = &"main"
		at.index = i
		assert(session.get_program().apply(EditOp.insert_node(n, at)).ok)
		i += 1
	await run_again()


## 하던 블록을 비운다(나갔다 와도 블록이 남는다 — STUDIO.md 3.5절)
func clear_program() -> void:
	var pm: ProgramModel = services().stage_manager.get_session().get_program()
	for n: ProgramNode in pm.get_main():
		pm.apply(EditOp.remove_node(n.node_id))


func run_again() -> void:
	var screen := ui().get_top_screen() as CodingEditorScreen
	screen.control_bar.speed_changed.emit(3.0)
	screen.control_bar.run_button.pressed.emit()
	await until(func() -> bool: return services().game.get_state() == GameState.Flow.RESULT)
	screen.skip_to_reward()
	await until(func() -> bool: return ui().get_top_screen() is StudioModal)
	await sh.frames(2)


func until(cond: Callable) -> void:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > SOLVE_MAX_MS:
			push_error("studio rig: condition did not come (top %s)" % top())
			return
		await suite.get_tree().process_frame


func flow() -> String:
	return String(GameState.flow_name(services().game.get_state()))
