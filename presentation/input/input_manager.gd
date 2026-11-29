class_name InputManager
extends Node
## InputMap 액션 → 의도(ARCHITECTURE §5.15 — Main 자식, process_mode = ALWAYS). 액션·기본 키 표의 정본 = ADR-0026.
## **P1 = 메뉴 액션만**: `pause`·`ui_back`(Esc·Backspace) → action_triggered. 이동·점프·카메라(get_move_vector 등)는 P2.
## 문맥 스택 맨 위만 입력을 받는다(겹침 차단). 빈 스택 = 메뉴 문맥. 전환 중(S1~S7)에는 잠근다(set_locked).
enum Context { EXPLORE, PUZZLE, UI_MODAL }
signal action_triggered(action: StringName)
signal context_changed(top: Context)

const MENU_ACTIONS: Array[StringName] = [&"ui_back", &"pause"]

var _services: AppServices = null
var _stack: Array[Dictionary] = []       # {token, context, owner_id}
var _next_token: int = 1
var _locks: Dictionary = {}              # reason → true


func setup(services: AppServices) -> void:
	_services = services


func push_context(context: Context, owner: Object) -> int:
	var token: int = _next_token
	_next_token += 1
	_stack.append({"token": token, "context": context, "owner_id": owner.get_instance_id() if owner != null else 0})
	context_changed.emit(context)
	return token


func pop_context(token: int) -> void:
	for i: int in range(_stack.size() - 1, -1, -1):
		if int(_stack[i]["token"]) == token:
			_stack.remove_at(i)
			break
	_prune()
	if not _stack.is_empty():
		context_changed.emit(top_context())


func top_context() -> Context:
	_prune()
	if _stack.is_empty():
		return Context.UI_MODAL
	return _stack[_stack.size() - 1]["context"]


func has_context() -> bool:
	_prune()
	return not _stack.is_empty()


## 전환 중 잠금(SceneManager §7.4 S1·S7). 이유마다 따로 — 모든 이유가 풀려야 입력을 받는다.
func set_locked(locked: bool, reason: StringName) -> void:
	if locked:
		_locks[reason] = true
	else:
		_locks.erase(reason)


func is_locked() -> bool:
	return not _locks.is_empty()


## 테스트·디버그 런처도 같은 길로 액션을 보낸다(실제 키 입력과 같은 처리 — 잠금 포함).
func trigger(action: StringName) -> bool:
	if is_locked():
		return false
	action_triggered.emit(action)
	return true


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	for action: StringName in MENU_ACTIONS:
		if event.is_action_pressed(action):
			if trigger(action):
				get_viewport().set_input_as_handled()
			return


## owner가 해제된 문맥은 자동 pop(누수 방지)
func _prune() -> void:
	for i: int in range(_stack.size() - 1, -1, -1):
		var oid: int = int(_stack[i]["owner_id"])
		if oid != 0 and not is_instance_id_valid(oid):
			_stack.remove_at(i)
