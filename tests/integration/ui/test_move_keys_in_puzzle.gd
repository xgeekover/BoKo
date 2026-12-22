extends GdUnitTestSuite
## (P8-N N4 — 계획 ID 없음, 회귀 시험) REQ-MODE-902 · REQ-PLAY-002: **실제 퍼즐 화면**에서 이동 키를 눌러도 보코가 움직이지 않고 프로그램도 그대로다.
## 전에는 입력 관리자 단위 시험(test_input_contexts.gd — 문맥을 시험이 스스로 쌓음)만 있어, 퍼즐 화면이 그 규칙을 정말 쓰는지는 아무도 보지 않았다.
## 길: 월드맵 → 실제 허브(1탄 섬) → 실제 스테이지 s08(7×6 — 네 방향으로 걸을 자리가 있고 물 · 바위 · 동전이 있음). 허브에서 같은 키가 정말 보코를
## 움직이는지 먼저 본다(대조 — 키가 안 들어가서 통과하는 일이 없게). 키 = 진짜 InputEventKey를 게임 안 입력 길로 넣음(운영체제 입력 아님).
## 실물: 셸 · SceneManager · InputManager · 허브 PlayerController · 퍼즐 화면 · PuzzleStage · 편집기. 대역: TestServices(시계 · 저장소) · 견본 저장(s10까지 깸).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const Puzzle := preload("res://tests/integration/coding/puzzle_screen_support.gd")
const SAVE: String = "res://tests/fixtures/saves/v1/p4_w1_through_s10.json"
const STAGE: StringName = &"adventure_island.s08"
const HOLD_FRAMES: int = 6            # 물리 프레임 — 걷기는 물리 프레임마다 계산된다(한 번 눌러 0.1초)
## 탐험에서 걷는 키 전부(ADR-0026 결정 4 표 — walk_* 네 가지 × 글자 · 화살표)와 그 이름
const MOVE_KEYS: Dictionary = {KEY_W: "W", KEY_A: "A", KEY_S: "S", KEY_D: "D", KEY_UP: "Up", KEY_LEFT: "Left", KEY_DOWN: "Down",
		KEY_RIGHT: "Right"}
## 탐험에서 보코를 움직이는 다른 키(달리기 · 점프 · 말하기 · 카메라) — 퍼즐에서는 보코에게 아무 일도 하지 않는다
const OTHER_KEYS: Dictionary = {KEY_SHIFT: "Shift", KEY_SPACE: "Space", KEY_E: "E", KEY_Q: "Q", KEY_R: "R"}

var _p: P4Shell = null


func after_test() -> void:
	if _p != null:
		var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


func _key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _physics(n: int) -> void:
	for i: int in range(n):
		await get_tree().physics_frame


## 퍼즐에 있는 보코의 모든 것: 판의 상태(칸 · 방향 · 물건) · 3D 자리와 방향 · 리그가 놓인 자리
func _boko() -> Dictionary:
	var a: ActorView = _p.presenter().get_actor_view()
	return {"board": JSON.stringify(_p.session().get_world().snapshot().to_dict(), "", true),
			"at": a.position.snappedf(0.0001), "yaw": snappedf(a.get_yaw(), 0.0001), "rig": a.get_rig().global_position.snappedf(0.0001)}


func _program() -> String:
	return JSON.stringify(_p.session().get_program().to_dict(), "", true)


## 키 하나를 누르고 있는 동안 · 뗀 뒤 매 물리 프레임 보코를 본다 → 달라진 첫 순간("" = 그대로)
func _hold_and_watch(code: Key, key_name: String, start: Dictionary) -> String:
	_key(code, true)
	var moved: String = ""
	for i: int in range(HOLD_FRAMES + 2):
		if i == HOLD_FRAMES:
			_key(code, false)
		await _physics(1)
		await get_tree().process_frame
		if _p.sh.input().get_move_vector() != Vector2.ZERO:
			moved = "%s frame %d: the puzzle still reads a walking vector %s" % [key_name, i, _p.sh.input().get_move_vector()]
		var now: Dictionary = _boko()
		if moved.is_empty() and now != start:
			moved = "%s frame %d: %s → %s" % [key_name, i, start, now]
	return moved


func _open_stage() -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, [P4Shell.W1_ROOT], FileAccess.get_file_as_string(SAVE))
	_p.mark_stage_guides_seen(STAGE)
	assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message("hub did not open").is_true()


## 허브에서 W를 누르면 걷고(대조), 퍼즐에서는 걷는 키 여덟 개를 하나씩 눌러도 · 어디에 초점이 있어도 보코와 프로그램이 그대로다
func test_walking_keys_move_boko_in_the_hub_but_never_in_the_puzzle() -> void:
	await _open_stage()
	await _physics(10)
	var from: Vector3 = _p.hub().get_player().global_position
	_key(KEY_W, true)
	await _physics(20)
	_key(KEY_W, false)
	await _physics(5)
	var walked: float = Vector2(from.x, from.z).distance_to(Vector2(_p.hub().get_player().global_position.x,
			_p.hub().get_player().global_position.z))
	assert_float(walked).override_failure_message("control: W did not walk in the hub (%.3f m)" % walked).is_greater(0.2)

	var program: Dictionary = _p.reference_program(STAGE)
	program["main"].resize(3)          # 다 짜지 않은 프로그램 — 고를 블록이 있고 아직 풀리지 않음
	assert_bool(await _p.enter_stage(STAGE, program)).is_true()
	await _p.sh.frames(3)
	var boko: Dictionary = _boko()
	var blocks: String = _program()
	var c: ExecutionController = _p.controller()
	assert_int(c.get_state()).is_equal(ExecutionController.State.IDLE)
	var focus: Dictionary = {"as opened": null, "program area": _p.screen.editor.program_area, "palette": _p.screen.editor.palette_view,
			"run button": _p.screen.control_bar.run_button}
	for where: String in focus.keys():
		if focus[where] != null:
			(focus[where] as Control).grab_focus()
			await _p.sh.frames(1)
		if where == "program area":      # 가운데 블록을 골라 둔다 — 고른 것이 없으면 화살표가 블록을 옮기는 고장이 드러나지 않는다
			for i: int in range(2):
				_key(KEY_DOWN, true)
				_key(KEY_DOWN, false)
				await _p.sh.frames(1)
			assert_str(_p.screen.editor.selected_node_id()).override_failure_message("no block was selected").is_not_empty()
		for code: Key in MOVE_KEYS.keys():
			assert_str(await _hold_and_watch(code, "%s (%s)" % [MOVE_KEYS[code], where], boko)).is_empty()
			assert_str(_program()).override_failure_message("%s with focus %s changed the program" % [MOVE_KEYS[code], where]).is_equal(blocks)
		assert_int(c.get_state()).override_failure_message("a key started something (%s)" % where).is_equal(ExecutionController.State.IDLE)
	# 달리기 · 점프 · 말하기 · 카메라 키: 보코는 그대로(Space · Enter는 초점이 있는 단추를 누르는 키이기도 해서 초점을 놓고 본다)
	get_viewport().gui_release_focus()
	for code: Key in OTHER_KEYS.keys():
		assert_str(await _hold_and_watch(code, OTHER_KEYS[code], boko)).is_empty()
	assert_str(_program()).is_equal(blocks)
	assert_int(c.get_state()).is_equal(ExecutionController.State.IDLE)
	# 목표도 그대로 0 — 직접 움직여서 푼 것이 없다(REQ-PLAY-002)
	for g: GoalStatus in _p.session().get_world().evaluate_goals():
		assert_bool(g.satisfied).is_false()


## 실행하는 동안 걷는 키를 계속 누르고 있어도 결과는 화면 없이 돌린 것과 같다(명령마다 결과 · 끝난 자리)
func test_walking_keys_during_a_run_change_nothing() -> void:
	await _open_stage()
	assert_bool(await _p.enter_stage(STAGE, _p.reference_program(STAGE))).is_true()
	var s: StageSession = _p.session()
	var ref: RunReport = HeadlessRunner.new(_p.services().blocks, _p.services().mechanics).run(s.stage, s.get_program().duplicate_deep(),
			s.get_limits())
	assert_str(String(ref.ended_by)).is_equal("finished")
	var blocks: String = _program()
	_p.set_speed(3.0)
	_p.press_run()
	assert_bool(await _p.wait_walking()).is_true()
	for code: Key in [KEY_D, KEY_DOWN, KEY_SHIFT]:       # 가야 할 길(북쪽 · 동쪽)과 다른 쪽도 함께
		_key(code, true)
	assert_bool(await _p.wait_end()).override_failure_message("run did not end (%s)" % _p.state_name()).is_true()
	for code: Key in [KEY_D, KEY_DOWN, KEY_SHIFT]:
		_key(code, false)
	await _p.sh.frames(1)
	assert_dict(Puzzle.signature(_p.controller().get_last_report())).is_equal(Puzzle.signature(ref))
	assert_str(_program()).is_equal(blocks)
	var snap: BoardSnapshot = s.get_world().snapshot()
	assert_vector(Vector2i(snap.actor["cell"])).is_equal(Vector2i(6, 0))      # s08의 깃발 칸(스테이지 파일의 goals)
	var want: Vector3 = BoardView.cell_to_local(Vector2i(6, 0), int(snap.actor["h"]))
	assert_float(_p.presenter().get_actor_view().position.distance_to(want)).is_less(0.01)
