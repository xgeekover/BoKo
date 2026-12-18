class_name InputManager
extends Node
## InputMap 액션 → 의도(ARCHITECTURE §5.15 — Main 자식, process_mode = ALWAYS). 액션·기본 키 표의 정본 = ADR-0026.
## 게임 코드는 키 코드를 보지 않고 **액션 이름만** 읽는다(결정 1). 화면·탐험 노드는 Input을 직접 읽지 않고 이 노드를 거친다.
## 문맥 스택(결정 2): 맨 위만 입력을 받는다(겹침 차단). 빈 스택 = 메뉴 문맥(ui_back·pause만, 이동·점프 없음).
##   EXPLORE = 이동 벡터·달리기·카메라 회전·jump·interact·guide_toggle / PUZZLE = 이동 없음(REQ-MODE-902), 편집 키는 P3 / UI_MODAL = ui_* 만.
## 읽는 자리(결정 3): GUI가 먼저 먹도록 _unhandled_input에서 눌림 1회 액션을 action_triggered로. 이동·달리기·회전은 매 프레임 질의.
## 텍스트 입력(LineEdit·TextEdit)에 포커스가 가면 UI_MODAL을 쌓는다(결정 8 — 포커스가 떠나면 뺀다).
## 전환 중(S1~S7)에는 잠근다(set_locked) — 잠긴 동안 질의는 0, 눌림 신호 0.
## debug_overlay(F3): 배정은 모든 빌드, 반응은 디버그·벤치 빌드만(ADR-0026 정정 줄 — 릴리스에서 아무 일도 하지 않음).
enum Context { EXPLORE, PUZZLE, UI_MODAL }
signal action_triggered(action: StringName)
signal context_changed(top: Context)

## 모든 문맥(빈 스택 포함)에서 받는 눌림 액션 — 순서가 우선순위(Esc는 ui_back으로 한 번만 — UIManager가 뒤로 규칙 끝에 일시정지)
const MENU_ACTIONS: Array[StringName] = [&"ui_back", &"pause"]
## (P6-F1 BUG-0079) 길 안내 켜기/끄기(탐험 HUD 미션 추적 카드와 같은 일 — 키보드 길). 기본 키 G(Space 점프 · E 말하기와 겹치지 않음).
## 액션 줄(project.godot [input])은 I1이 넣는다(요청 R-F1-1) — 줄이 아직 없으면 process_event가 건너뛴다(오류 줄 없이)
const GUIDE_TOGGLE: StringName = &"guide_toggle"
## EXPLORE가 맨 위일 때만 받는 눌림 액션
const EXPLORE_ACTIONS: Array[StringName] = [&"jump", &"interact", GUIDE_TOGGLE]
const DEBUG_ACTIONS: Array[StringName] = [&"debug_overlay"]
## 이벤트 하나를 볼 때의 순서(위 세 목록을 이 순서로 — 한 이벤트가 여러 액션이면 앞의 것 하나만)
const PRESS_ORDER: Array[StringName] = [&"ui_back", &"pause", &"jump", &"interact", GUIDE_TOGGLE, &"debug_overlay"]
const MOVE_LEFT: StringName = &"walk_left"
const MOVE_RIGHT: StringName = &"walk_right"
const MOVE_FORWARD: StringName = &"walk_forward"
const MOVE_BACK: StringName = &"walk_back"
const RUN: StringName = &"run"
const ORBIT_LEFT: StringName = &"camera_orbit_left"
const ORBIT_RIGHT: StringName = &"camera_orbit_right"
## 오른쪽 드래그 → 회전: 화면 가로 px 하나당 회전 입력(키 1.0 = 1프레임 최대 회전 속도). 휠 한 칸 = 줌 입력 1
const DRAG_ORBIT_PER_PX: float = 0.08
const WHEEL_ZOOM_STEP: float = 1.0

var _services: AppServices = null
var _stack: Array[Dictionary] = []       # {token, context, owner_id}
var _next_token: int = 1
var _locks: Dictionary = {}              # reason → true
var _text_focus_token: int = 0           # 텍스트 입력 포커스로 쌓은 UI_MODAL(0 = 없음)
var _text_focus_owner_id: int = 0
var _drag_orbit: float = 0.0             # 질의 전까지 모은 오른쪽 드래그(회전 입력 단위)
var _zoom: float = 0.0                   # 질의 전까지 모은 휠(+ = 멀리)
var _right_dragging: bool = false
var debug_reactions: bool = OS.is_debug_build()   # debug_overlay를 action_triggered로 낼지(시험은 바꿀 수 있다)


func setup(services: AppServices) -> void:
	_services = services


func _ready() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and not vp.gui_focus_changed.is_connected(_on_gui_focus_changed):
		vp.gui_focus_changed.connect(_on_gui_focus_changed)


# ------------------------------------------------------------------------------------------------ 문맥 스택
func push_context(context: Context, owner: Object) -> int:
	var token: int = _next_token
	_next_token += 1
	_stack.append({"token": token, "context": context, "owner_id": owner.get_instance_id() if owner != null else 0})
	_reset_accumulated()
	context_changed.emit(context)
	return token


func pop_context(token: int) -> void:
	for i: int in range(_stack.size() - 1, -1, -1):
		if int(_stack[i]["token"]) == token:
			_stack.remove_at(i)
			break
	_prune()
	_reset_accumulated()
	if not _stack.is_empty():
		context_changed.emit(top_context())


## 빈 스택이면 UI_MODAL을 돌려준다(메뉴 문맥 = ui_* 만 — has_context()로 구별)
func top_context() -> Context:
	_prune()
	if _stack.is_empty():
		return Context.UI_MODAL
	return _stack[_stack.size() - 1]["context"]


func has_context() -> bool:
	_prune()
	return not _stack.is_empty()


## 탐험 조작을 받는가: 맨 위 = EXPLORE이고 잠기지 않음
func is_explore_active() -> bool:
	return has_context() and top_context() == Context.EXPLORE and not is_locked()


## 전환 중 잠금(SceneManager §7.4 S1·S7). 이유마다 따로 — 모든 이유가 풀려야 입력을 받는다.
func set_locked(locked: bool, reason: StringName) -> void:
	if locked:
		_locks[reason] = true
		_reset_accumulated()
	else:
		_locks.erase(reason)


func is_locked() -> bool:
	return not _locks.is_empty()


# ------------------------------------------------------------------------------------------------ 매 프레임 질의 (EXPLORE만)
## 카메라 기준 이동 입력. x = 오른쪽 +, y = 뒤 +(Input.get_vector 규약 — 앞 = -y), 길이 ≤ 1(입력 세기, 액션 데드존 적용).
## 맨 위가 EXPLORE가 아니면 Vector2.ZERO(퍼즐 중 이동 키는 보코를 못 움직인다 — REQ-MODE-902)
func get_move_vector() -> Vector2:
	if not is_explore_active():
		return Vector2.ZERO
	return Input.get_vector(MOVE_LEFT, MOVE_RIGHT, MOVE_FORWARD, MOVE_BACK)


## EXPLORE 달리기(누르는 동안)
func is_run_held() -> bool:
	return is_explore_active() and Input.is_action_pressed(RUN)


## -1..1, 키(Q = -1 왼쪽 · R = +1 오른쪽) + 지난 질의 뒤 모은 오른쪽 드래그의 합(EXPLORE만). 드래그 몫은 읽으면 비워진다.
## 부호: + = 카메라가 대상 둘레를 시계 방향(위에서 볼 때)으로 — 화면이 왼쪽으로 흐른다
func get_camera_orbit() -> float:
	if not is_explore_active():
		_reset_accumulated()
		return 0.0
	var keys: float = Input.get_action_strength(ORBIT_RIGHT) - Input.get_action_strength(ORBIT_LEFT)
	var drag: float = _drag_orbit
	_drag_orbit = 0.0
	return clampf(keys + drag, -1.0, 1.0)


## 지난 질의 뒤 모은 휠 줌(+ = 멀리, 칸 수). EXPLORE만, 읽으면 비워진다
func get_camera_zoom() -> float:
	if not is_explore_active():
		_reset_accumulated()
		return 0.0
	var z: float = _zoom
	_zoom = 0.0
	return z


# ------------------------------------------------------------------------------------------------ 눌림 1회 액션
## 이 문맥에서 그 액션을 받는가(눌림 1회 액션 — action_triggered 대상)
func accepts(action: StringName) -> bool:
	if is_locked():
		return false
	if MENU_ACTIONS.has(action):
		return true
	if DEBUG_ACTIONS.has(action):
		return debug_reactions
	if EXPLORE_ACTIONS.has(action):
		return is_explore_active()
	return false


## 테스트·디버그 런처도 같은 길로 액션을 보낸다(실제 키 입력과 같은 처리 — 잠금·문맥 포함).
func trigger(action: StringName) -> bool:
	if not accepts(action):
		return false
	action_triggered.emit(action)
	return true


func _unhandled_input(event: InputEvent) -> void:
	if process_event(event):
		get_viewport().set_input_as_handled()


## 이벤트 하나를 의도로 바꾼다(_unhandled_input의 본체 — 단위 테스트가 직접 부른다). 처리했으면 true
func process_event(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return _on_mouse_button(event as InputEventMouseButton)
	if event is InputEventMouseMotion:
		return _on_mouse_motion(event as InputEventMouseMotion)
	if not event.is_pressed() or event.is_echo():
		return false
	for action: StringName in PRESS_ORDER:
		if InputMap.has_action(action) and event.is_action_pressed(action):
			return trigger(action)
	return false


func _on_mouse_button(mb: InputEventMouseButton) -> bool:
	if mb.button_index == MOUSE_BUTTON_RIGHT:
		_right_dragging = mb.pressed and is_explore_active()
		return is_explore_active()
	if not mb.pressed or not is_explore_active():
		return false
	if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
		_zoom -= WHEEL_ZOOM_STEP * maxf(mb.factor, 1.0)
		return true
	if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_zoom += WHEEL_ZOOM_STEP * maxf(mb.factor, 1.0)
		return true
	return false


func _on_mouse_motion(mm: InputEventMouseMotion) -> bool:
	if not _right_dragging or not is_explore_active():
		return false
	if (mm.button_mask & MOUSE_BUTTON_MASK_RIGHT) == 0:
		_right_dragging = false
		return false
	_drag_orbit += mm.relative.x * DRAG_ORBIT_PER_PX   # 오른쪽으로 끌면 화면도 오른쪽으로 돈다(+ = 시계 방향)
	return true


func _reset_accumulated() -> void:
	_drag_orbit = 0.0
	_zoom = 0.0
	_right_dragging = false


# ------------------------------------------------------------------------------------------------ 텍스트 입력 포커스(결정 8)
func _on_gui_focus_changed(control: Control) -> void:
	var is_text: bool = control is LineEdit or control is TextEdit
	if is_text and _text_focus_owner_id == control.get_instance_id() and _text_focus_token != 0:
		return
	_drop_text_focus()
	if is_text:
		_text_focus_owner_id = control.get_instance_id()
		_text_focus_token = push_context(Context.UI_MODAL, control)
		if not control.focus_exited.is_connected(_on_text_focus_exited):
			control.focus_exited.connect(_on_text_focus_exited)


func _on_text_focus_exited() -> void:
	_drop_text_focus()


func _drop_text_focus() -> void:
	if _text_focus_token == 0:
		return
	var t: int = _text_focus_token
	var c := instance_from_id(_text_focus_owner_id) as Control
	_text_focus_token = 0
	_text_focus_owner_id = 0
	if c != null and c.focus_exited.is_connected(_on_text_focus_exited):
		c.focus_exited.disconnect(_on_text_focus_exited)
	pop_context(t)


## owner가 해제된 문맥은 자동 pop(누수 방지)
func _prune() -> void:
	for i: int in range(_stack.size() - 1, -1, -1):
		var oid: int = int(_stack[i]["owner_id"])
		if oid != 0 and not is_instance_id_valid(oid):
			if int(_stack[i]["token"]) == _text_focus_token:
				_text_focus_token = 0
				_text_focus_owner_id = 0
			_stack.remove_at(i)
