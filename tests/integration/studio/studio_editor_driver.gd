extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 실제 셸에서 스튜디오 고치기 화면을 열고 **실제 입력 길**(Viewport.push_input — 마우스 누름 · 끌기 · 뗌 · 키)로 다룬다.
## 실물 = 셸 · 화면 · 테마 · 글꼴 · 카탈로그 · StudioService · StudioBoard · 3D 노드. 대역 = TestServices 기본(메모리 저장소 · FakeClock …).
## 목록 화면이 하는 일(판을 열고 studio_editor를 push)은 open_editor()가 대신한다 — 목록은 다른 작업.

const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const ALL_BLOCKS: Array[String] = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact", "repeat_times", "repeat_until",
		"repeat_forever", "if", "if_else", "sense_blocked", "sense_item", "sense_goal"]
## 함수 · 변수 · 계산까지 모두(블록 묶음 줄이 가장 길 때)
const EVERY_BLOCK: Array[String] = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact", "repeat_times", "repeat_until",
		"repeat_forever", "if", "if_else", "sense_blocked", "sense_item", "sense_goal", "function_define", "function_call", "variable_set", "variable_change",
		"value_variable", "value_number", "op_add", "op_subtract", "op_multiply", "compare_less", "compare_equal", "compare_greater", "logic_and", "logic_or", "logic_not"]

var suite: Node = null
var sh: ShellFixture = null
var s: AppServices = null
var ed: StudioEditorScreen = null


## seen = 만나 본 블록. size = 창 크기(headless는 UIManager.window_size_override)
func open(p_suite: Node, seen: Array[String] = ALL_BLOCKS, size: Vector2i = Vector2i(1280, 720)) -> void:
	suite = p_suite
	sh = ShellFixture.new()
	await sh.open(suite, {"module_sources": [ResModuleSource.new("res://modules")], "window_size": size})
	s = sh.services
	for id: String in seen:
		s.progression.mark_seen(&"block", StringName(id))
	assert(s.game.open_world_map().ok)
	await sh.idle()
	assert(s.game.open_studio().ok)
	await sh.idle()
	assert(s.studio.create().ok)
	await open_editor()


func open_editor() -> void:
	ed = sh.ui().push(&"studio_editor") as StudioEditorScreen
	await frames(3)


func close() -> void:
	if sh != null:
		await sh.close()


func frames(n: int = 1) -> void:
	for i: int in range(n):
		await suite.get_tree().process_frame


func board() -> StudioBoard:
	return s.studio.current.board


func canvas() -> StudioCanvas:
	return ed.board_page.canvas


func use_locale(locale: String, text_size: String = "normal", high_contrast: bool = false) -> void:
	s.settings.set_locale(locale)
	s.settings.set_value(&"accessibility", &"text_size", text_size)
	s.settings.set_value(&"accessibility", &"high_contrast", high_contrast)
	await frames(3)


# ------------------------------------------------------------------------------------------------ 마우스 · 키

func mouse(at: Vector2, pressed: bool, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = pressed
	ev.button_mask = (MOUSE_BUTTON_MASK_LEFT if button == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT) if pressed else 0
	ev.position = at
	ev.global_position = at
	suite.get_viewport().push_input(ev, true)


func move(at: Vector2, held: bool) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = at
	ev.global_position = at
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	suite.get_viewport().push_input(ev, true)


func click(at: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	move(at, false)
	mouse(at, true, button)
	mouse(at, false, button)
	await frames(2)


## 쪽을 바꾼 바로 뒤에는 막대 단추가 쉰다(두 번 누르기 막기) — 아이가 다음 단추를 찾는 시간만큼 기다린다
func rested() -> void:
	while is_instance_valid(ed) and ed.is_resting():
		await suite.get_tree().process_frame


func press(c: Control) -> void:
	await rested()
	await click(c.get_global_rect().get_center())


func key(code: Key, ctrl: bool = false, shift: bool = false) -> void:
	await rested()
	await key_now(code, ctrl, shift)


func key_now(code: Key, ctrl: bool = false, shift: bool = false) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		ev.shift_pressed = shift
		if ctrl:
			ev.command_or_control_autoremap = true
		suite.get_viewport().push_input(ev, true)
	await frames(2)


# ------------------------------------------------------------------------------------------------ 칸 · 도구

## 칸 윗면의 자리(전역 논리 px). up = 윗면 안에서 위쪽으로 치우친 비율(0.5 = 한가운데) — 남쪽 칸이 솟아 아래를 가릴 때
func at_cell(cell: Vector2i, up: float = 0.5) -> Vector2:
	canvas().settle()
	var r: Rect2 = canvas().get_projection().top_rect(cell)
	return canvas().global_position + r.position + Vector2(r.size.x * 0.5, r.size.y * up)


func click_cell(cell: Vector2i, up: float = 0.5) -> void:
	await click(at_cell(cell, up))


## 도구 타일을 실제로 누른다(탭도 누른다). 이미 고른 도구면 그대로
func pick_tool(piece: StringName) -> void:
	if ed.board_page.get_tool() == piece:
		return
	if piece == StudioPieces.ERASER:
		await press(ed.eraser_button)
		return
	var tab: StringName = StudioPieces.tab_of(piece)
	if ed.board_page.tools.get_tab() != tab:
		await press(ed.board_page.tools.get_tab_button(tab))
	await press(ed.board_page.tools.get_tile(piece))


## 서비스가 이 판을 풀 길을 다 찾아볼 때까지(Main의 poll) + 화면이 그 답을 말할 때까지
func way_is_known() -> StringName:
	await frames(2)
	while s.studio.way() == StudioSolver.LOOKING:
		await suite.get_tree().process_frame
	await frames(2)
	return s.studio.way()


## 읽는 말이 머무는 시간을 보낸다
func wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await suite.get_tree().process_frame


func status() -> String:
	return ed.get_status_key()


## 8×8에 모든 조각이 하나씩 있는 판(이음 · 높이 포함) — 배치 · 그림 · 속도 시험용
func fill_board() -> void:
	var b: StudioBoard = board()
	b.resize(Vector2i(8, 8))
	b.set_start(Vector2i(0, 7))
	b.place_tile(Vector2i(5, 0), &"ground")
	b.place_tile(Vector2i(7, 7), &"goal")
	for c: Vector2i in [Vector2i(1, 1), Vector2i(1, 2), Vector2i(5, 5)]:
		b.place_tile(c, &"wall")
	for c2: Vector2i in [Vector2i(6, 1), Vector2i(6, 2), Vector2i(2, 4), Vector2i(2, 5)]:
		b.place_tile(c2, &"water")
	b.place_tile(Vector2i(4, 2), &"void")
	b.place_tile(Vector2i(5, 3), &"void")
	b.change_height(Vector2i(4, 6), 1)
	b.change_height(Vector2i(5, 6), 1)
	b.change_height(Vector2i(5, 6), 1)
	var put: Dictionary = {&"conveyor": Vector2i(3, 0), &"npc": Vector2i(7, 0), &"device": Vector2i(2, 2), &"bridge": Vector2i(6, 2), &"timed_platform": Vector2i(4, 2),
			&"door": Vector2i(3, 3), &"switch": Vector2i(4, 4), &"package": Vector2i(1, 4), &"key": Vector2i(0, 5), &"gem": Vector2i(2, 6), &"coin": Vector2i(3, 6),
			&"obstacle": Vector2i(6, 6)}
	for type: StringName in put.keys():
		assert(b.place_entity(put[type], type) == &"")
	b.toggle_link(Vector2i(4, 4), Vector2i(6, 2))
	await frames(2)
