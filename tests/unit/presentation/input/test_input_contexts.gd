extends GdUnitTestSuite
## InputManager 문맥 스택·액션 읽기(ADR-0026 결정 2·3·4·8, ARCHITECTURE §5.15). 실물 InputManager + 실제 InputMap(project.godot)·Input 싱글턴.
## 맨 위 문맥만 입력을 받는다: EXPLORE만 이동·달리기·카메라 회전·jump·interact / PUZZLE·모달·빈 스택(메뉴)에서는 이동 0(REQ-MODE-902) /
## ui_back·pause는 모든 문맥 / 잠금(전환 중) = 전부 0 / 텍스트 입력 포커스 = UI_MODAL.

var _im: InputManager = null
var _got: Array[StringName] = []


func before_test() -> void:
	_im = auto_free(InputManager.new()) as InputManager
	add_child(_im)
	_im.action_triggered.connect(_on_action)
	_got.clear()


func after_test() -> void:
	for a: StringName in [&"walk_forward", &"walk_back", &"walk_left", &"walk_right", &"run", &"camera_orbit_left", &"camera_orbit_right"]:
		Input.action_release(a)


func _on_action(action: StringName) -> void:
	_got.append(action)


func _key(code: Key, pressed: bool = true) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	return ev


func test_empty_stack_is_menu_context_without_movement() -> void:
	Input.action_press(&"walk_forward")
	Input.action_press(&"run")
	assert_bool(_im.has_context()).is_false()
	assert_vector(_im.get_move_vector()).is_equal(Vector2.ZERO)
	assert_bool(_im.is_run_held()).is_false()
	assert_bool(_im.is_explore_active()).is_false()


func test_explore_gives_camera_relative_move_vector_and_run() -> void:
	_im.push_context(InputManager.Context.EXPLORE, self)
	Input.action_press(&"walk_forward")
	assert_vector(_im.get_move_vector()).is_equal_approx(Vector2(0.0, -1.0), Vector2.ONE * 0.001)
	Input.action_release(&"walk_forward")
	Input.action_press(&"walk_right")
	assert_vector(_im.get_move_vector()).is_equal_approx(Vector2(1.0, 0.0), Vector2.ONE * 0.001)
	assert_bool(_im.is_run_held()).is_false()
	Input.action_press(&"run")
	assert_bool(_im.is_run_held()).is_true()


func test_modal_on_top_blocks_movement_until_popped() -> void:
	_im.push_context(InputManager.Context.EXPLORE, self)
	Input.action_press(&"walk_forward")
	var modal: int = _im.push_context(InputManager.Context.UI_MODAL, self)
	assert_vector(_im.get_move_vector()).is_equal(Vector2.ZERO)
	_im.pop_context(modal)
	assert_vector(_im.get_move_vector()).is_not_equal(Vector2.ZERO)


func test_puzzle_context_never_moves_the_character() -> void:
	_im.push_context(InputManager.Context.PUZZLE, self)
	Input.action_press(&"walk_forward")
	Input.action_press(&"camera_orbit_right")
	assert_vector(_im.get_move_vector()).is_equal(Vector2.ZERO)
	assert_float(_im.get_camera_orbit()).is_equal(0.0)
	assert_bool(_im.process_event(_key(KEY_SPACE))).is_false()     # 점프 없음
	assert_array(_got).is_empty()


func test_freed_owner_pops_its_context() -> void:
	var owner: Node = Node.new()
	add_child(owner)
	_im.push_context(InputManager.Context.EXPLORE, owner)
	assert_bool(_im.is_explore_active()).is_true()
	owner.free()
	assert_bool(_im.has_context()).is_false()
	Input.action_press(&"walk_forward")
	assert_vector(_im.get_move_vector()).is_equal(Vector2.ZERO)


func test_lock_blocks_everything_until_all_reasons_clear() -> void:
	_im.push_context(InputManager.Context.EXPLORE, self)
	Input.action_press(&"walk_forward")
	_im.set_locked(true, &"transition")
	_im.set_locked(true, &"other")
	assert_vector(_im.get_move_vector()).is_equal(Vector2.ZERO)
	assert_bool(_im.trigger(&"jump")).is_false()
	assert_bool(_im.trigger(&"ui_back")).is_false()
	_im.set_locked(false, &"transition")
	assert_vector(_im.get_move_vector()).is_equal(Vector2.ZERO)
	_im.set_locked(false, &"other")
	assert_vector(_im.get_move_vector()).is_not_equal(Vector2.ZERO)
	assert_bool(_im.trigger(&"jump")).is_true()


func test_key_events_become_actions_by_context() -> void:
	# 빈 스택(메뉴): Esc = ui_back만, Space·E는 아무것도 아님
	assert_bool(_im.process_event(_key(KEY_ESCAPE))).is_true()
	assert_bool(_im.process_event(_key(KEY_SPACE))).is_false()
	assert_bool(_im.process_event(_key(KEY_E))).is_false()
	assert_array(_got).is_equal([&"ui_back"])
	_got.clear()
	_im.push_context(InputManager.Context.EXPLORE, self)
	assert_bool(_im.process_event(_key(KEY_SPACE))).is_true()
	assert_bool(_im.process_event(_key(KEY_E))).is_true()
	assert_bool(_im.process_event(_key(KEY_ENTER))).is_true()     # 상호작용 = E · Enter
	assert_bool(_im.process_event(_key(KEY_SPACE, false))).is_false()   # 뗌은 무시
	var echo: InputEventKey = _key(KEY_SPACE)
	echo.echo = true
	assert_bool(_im.process_event(echo)).is_false()                 # 누르고 있는 반복은 무시
	assert_array(_got).is_equal([&"jump", &"interact", &"interact"])
	_got.clear()
	_im.push_context(InputManager.Context.UI_MODAL, self)
	assert_bool(_im.process_event(_key(KEY_SPACE))).is_false()
	assert_bool(_im.process_event(_key(KEY_ESCAPE))).is_true()
	assert_array(_got).is_equal([&"ui_back"])


func test_debug_overlay_reacts_only_when_allowed() -> void:
	_im.debug_reactions = false
	assert_bool(_im.process_event(_key(KEY_F3))).is_false()
	_im.debug_reactions = true
	assert_bool(_im.process_event(_key(KEY_F3))).is_true()
	assert_array(_got).is_equal([&"debug_overlay"])


func test_camera_orbit_keys_and_right_drag_in_explore_only() -> void:
	_im.push_context(InputManager.Context.EXPLORE, self)
	Input.action_press(&"camera_orbit_left")
	assert_float(_im.get_camera_orbit()).is_equal_approx(-1.0, 0.001)    # Q = 왼쪽
	Input.action_release(&"camera_orbit_left")
	Input.action_press(&"camera_orbit_right")
	assert_float(_im.get_camera_orbit()).is_equal_approx(1.0, 0.001)     # R = 오른쪽
	Input.action_release(&"camera_orbit_right")
	# 오른쪽 버튼 끌기: 오른쪽으로 끌면 + (읽으면 비워짐)
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_RIGHT
	down.pressed = true
	assert_bool(_im.process_event(down)).is_true()
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_RIGHT
	drag.relative = Vector2(5.0, 0.0)
	assert_bool(_im.process_event(drag)).is_true()
	assert_float(_im.get_camera_orbit()).is_greater(0.0)
	assert_float(_im.get_camera_orbit()).is_equal(0.0)
	# 왼쪽 버튼 끌기는 회전이 아니다
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_RIGHT
	up.pressed = false
	_im.process_event(up)
	var plain := InputEventMouseMotion.new()
	plain.button_mask = MOUSE_BUTTON_MASK_LEFT
	plain.relative = Vector2(20.0, 0.0)
	assert_bool(_im.process_event(plain)).is_false()
	assert_float(_im.get_camera_orbit()).is_equal(0.0)
	# 모달 위에서는 0
	_im.push_context(InputManager.Context.UI_MODAL, self)
	Input.action_press(&"camera_orbit_right")
	assert_float(_im.get_camera_orbit()).is_equal(0.0)


func test_wheel_zoom_accumulates_and_is_consumed() -> void:
	_im.push_context(InputManager.Context.EXPLORE, self)
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.factor = 1.0
	_im.process_event(wheel)
	_im.process_event(wheel)
	assert_float(_im.get_camera_zoom()).is_equal_approx(2.0, 0.001)     # 아래로 = 멀리
	assert_float(_im.get_camera_zoom()).is_equal(0.0)
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	_im.process_event(wheel)
	assert_float(_im.get_camera_zoom()).is_equal_approx(-1.0, 0.001)


func test_text_field_focus_pushes_modal_and_leaving_pops_it() -> void:
	_im.push_context(InputManager.Context.EXPLORE, self)
	var field := LineEdit.new()
	add_child(field)
	var button := Button.new()
	add_child(button)
	field.grab_focus()
	assert_int(_im.top_context()).is_equal(InputManager.Context.UI_MODAL)
	Input.action_press(&"walk_forward")
	assert_vector(_im.get_move_vector()).is_equal(Vector2.ZERO)      # W가 별명 칸에 들어가고 보코는 안 움직인다
	button.grab_focus()
	assert_int(_im.top_context()).is_equal(InputManager.Context.EXPLORE)
	field.grab_focus()
	assert_int(_im.top_context()).is_equal(InputManager.Context.UI_MODAL)
	field.release_focus()
	assert_int(_im.top_context()).is_equal(InputManager.Context.EXPLORE)
	field.grab_focus()
	field.free()
	assert_int(_im.top_context()).is_equal(InputManager.Context.EXPLORE)
	button.free()
