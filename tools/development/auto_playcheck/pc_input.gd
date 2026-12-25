extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] **사람과 같은 입력 길**(PHASE2_AUTO_CHECK_BRIEF §1): 키·마우스를
## `Input.parse_input_event`(InputEventKey 물리 키 · InputEventMouseButton · InputEventMouseMotion)로만 넣는다 — InputMap → 셸
## InputManager → PlayerController·CameraController가 사람 손과 같은 처리를 한다. 액션을 직접 누르거나(Input.action_press) 컨트롤러
## 함수를 부르지 않는다.
## 방향 잡기(steer): 원하는 세계 방향을 **8방향 키 조합**(W·WD·D·SD·S·SA·A·WA)으로 바꾼다. 게임은 같은 이동 키를 누르는 동안 이동 기준
## 카메라 yaw를 고정한다(GAME_DESIGN §4.1.3 — 키를 새로 누르면 그때 카메라로 다시 잡음) → 이 모듈도 키를 바꾼 순간의 카메라 yaw를 기억해
## 지금 키가 실제로 보내는 방향을 계산하고, 원하는 방향과 30° 넘게 어긋날 때만 키를 바꾼다(떨림 방지).
## 창이 포커스를 잃으면 엔진이 눌린 키를 놓는다 → guard()가 매 틱 눌려 있어야 할 키를 다시 누른다(reasserts로 센다 — 기록에 남긴다).
## (P5-RF) 넣는 입력마다 표식 메타(OWN_INPUT_META)를 단다 — AUTO-P4-01 점검 노드(p4_driver.gd)는 표식 없는 입력(창에 들어온 사람·다른 창의
##   입력)을 먹는다. 키는 같은 이벤트가 그대로 닿아 표식이 남는다(마우스는 엔진이 뷰포트 좌표로 바꾸며 새 이벤트를 만들어 표식이 빠진다 — p4 대본은
##   마우스를 Viewport.push_input(p4_flow._push)으로만 넣는다).

const KEYS: Dictionary = {"W": KEY_W, "A": KEY_A, "S": KEY_S, "D": KEY_D, "SHIFT": KEY_SHIFT, "SPACE": KEY_SPACE, "E": KEY_E,
		"Q": KEY_Q, "R": KEY_R, "ESC": KEY_ESCAPE, "ENTER": KEY_ENTER, "DOWN": KEY_DOWN, "UP": KEY_UP, "TAB": KEY_TAB}
## (P5-RF) 대본이 넣은 입력 표식(InputEvent 메타 이름 — p4_flow.gd OWN_INPUT_META가 같은 값을 쓴다)
const OWN_INPUT_META: StringName = &"boko_playcheck_input"
const MOVE_KEYS: Array[String] = ["W", "A", "S", "D"]
## 0° = 앞(W), 시계 방향 45°마다. 칸 k의 세계 yaw = 기준 yaw − k·45°(ExploreLocomotion: D = 오른쪽 = yaw −90°)
const SECTORS: Array[String] = ["W", "WD", "D", "SD", "S", "SA", "A", "WA"]
const KEEP_DEG: float = 30.0
const OPPOSITE: Dictionary = {"W": "S", "S": "W", "A": "D", "D": "A"}

var held: Dictionary = {}          # 키 이름 → true
var reasserts: int = 0
var emit_event: Callable = Callable()   # func(rec: Dictionary) — 기록(pc_log.event)
var mouse_pos: Vector2 = Vector2(640.0, 360.0)
var mouse_mask: int = 0
var _sector: int = -1
var _latch_yaw: float = 0.0


# ------------------------------------------------------------------------------------------------ 키
func key(key_name: String, down: bool) -> void:
	var code: Key = KEYS[key_name]
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = down
	ev.set_meta(OWN_INPUT_META, true)
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	if down:
		held[key_name] = true
	else:
		held.erase(key_name)
	if emit_event.is_valid():
		emit_event.call({"type": "key", "key": key_name, "down": down})


func is_held(key_name: String) -> bool:
	return held.has(key_name)


## 이동 키를 이 조합으로(예: "WD", "" = 모두 놓기). 달리기 = Shift. 바뀐 키만 이벤트를 보낸다
func set_move(combo: String, run: bool) -> void:
	for k: String in MOVE_KEYS:
		var want: bool = combo.contains(k)
		if want and not held.has(k):
			key(k, true)
		elif not want and held.has(k):
			key(k, false)
	var want_run: bool = run and combo != ""
	if want_run and not held.has("SHIFT"):
		key("SHIFT", true)
	elif not want_run and held.has("SHIFT"):
		key("SHIFT", false)


func move_combo() -> String:
	var out: String = ""
	for k: String in MOVE_KEYS:
		if held.has(k):
			out += k
	return out


func stop() -> void:
	set_move("", false)
	_sector = -1


func release_all() -> void:
	for k: Variant in held.keys():
		key(String(k), false)
	if (mouse_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
		mouse_button(MOUSE_BUTTON_RIGHT, false, mouse_pos)
	_sector = -1


## 눌려 있어야 할 키가 엔진에서 놓였으면(포커스 잃음) 다시 누른다
func guard() -> void:
	for k: Variant in held.keys():
		var code: Key = KEYS[String(k)]
		if not Input.is_physical_key_pressed(code):
			var ev := InputEventKey.new()
			ev.physical_keycode = code
			ev.keycode = code
			ev.pressed = true
			ev.set_meta(OWN_INPUT_META, true)
			Input.parse_input_event(ev)
			reasserts += 1
	Input.flush_buffered_events()


# ------------------------------------------------------------------------------------------------ 방향 잡기
## 세계 수평 방향 → 8방향 키. cam_yaw = 지금 카메라 기준 yaw(CameraController.get_view_yaw), hand_turning = 손으로 카메라를 돌리는 중
## (게임이 이동 기준을 매 틱 카메라에 다시 맞춘다 — 그대로 따라 간다)
func steer(world_dir: Vector3, run: bool, cam_yaw: float, hand_turning: bool = false) -> void:
	var flat := Vector3(world_dir.x, 0.0, world_dir.z)
	if flat.length_squared() < 1e-6:
		stop()
		return
	var want_yaw: float = atan2(-flat.x, -flat.z)
	if hand_turning:
		_latch_yaw = cam_yaw
	if _sector >= 0 and move_combo() == SECTORS[_sector]:
		var now_yaw: float = _latch_yaw - float(_sector) * PI * 0.25
		if absf(rad_to_deg(angle_difference(now_yaw, want_yaw))) <= KEEP_DEG:
			set_move(SECTORS[_sector], run)
			return
	var d: float = wrapf(cam_yaw - want_yaw, -PI, PI)
	var next: int = posmod(roundi(d / (PI * 0.25)), 8)
	if not hand_turning and move_combo() == SECTORS[next]:
		stop()                                  # 같은 키로 다른 쪽에 가려면 한 틱 뗐다가 다시 누른다 — 게임은 누른 키가 바뀔 때만 기준 yaw를 새로 잡는다(A-02 _input_view_yaw).
		return                                  # 떼지 않으면 도구만 새 기준으로 셈해 옛 방향으로 계속 걷는다(2026-12-26 — 다리 옆으로 떨어짐)
	_sector = next
	_latch_yaw = cam_yaw
	set_move(SECTORS[_sector], run)


## 지금 누른 이동 키가 보내는 세계 yaw(키를 바꾼 순간의 카메라 yaw 기준). 키가 없으면 NAN
func current_move_yaw() -> float:
	if _sector < 0 or move_combo() != SECTORS[_sector]:
		return NAN
	return _latch_yaw - float(_sector) * PI * 0.25


## 이동 키 조합을 직접 정할 때(봇의 무작위 키) — 그 조합의 칸을 기억해 둔다
func press_combo(combo: String, run: bool, cam_yaw: float) -> void:
	_sector = SECTORS.find(combo)
	_latch_yaw = cam_yaw
	set_move(combo, run)


## 반대 키(W↔S, A↔D)
static func opposite(combo: String) -> String:
	var out: String = ""
	for c: String in ["W", "A", "S", "D"]:
		if combo.contains(c):
			out += String(OPPOSITE[c])
	var ordered: String = ""
	for c: String in ["W", "S"]:
		if out.contains(c):
			ordered += c
	for c: String in ["D", "A"]:
		if out.contains(c):
			ordered += c
	return ordered


# ------------------------------------------------------------------------------------------------ 마우스
func mouse_move(to: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = to
	ev.global_position = to
	ev.relative = to - mouse_pos
	ev.button_mask = mouse_mask
	mouse_pos = to
	ev.set_meta(OWN_INPUT_META, true)
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func mouse_button(button: MouseButton, down: bool, at: Vector2) -> void:
	if at != mouse_pos:
		mouse_move(at)
	var bit: int = 1 << (int(button) - 1)
	if down:
		mouse_mask |= bit
	else:
		mouse_mask &= ~bit
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = down
	ev.position = at
	ev.global_position = at
	ev.button_mask = mouse_mask
	ev.factor = 1.0
	ev.set_meta(OWN_INPUT_META, true)
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	if emit_event.is_valid():
		emit_event.call({"type": "mouse", "button": int(button), "down": down, "x": snappedf(at.x, 0.1), "y": snappedf(at.y, 0.1)})


## 휠 한 칸(up = 가까이). 눌림·뗌 한 쌍
func wheel(up: bool) -> void:
	var b: MouseButton = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	mouse_button(b, true, mouse_pos)
	mouse_button(b, false, mouse_pos)


## 오른쪽 단추를 누른 채 dx px 끌기(한 틱 몫) — 누름은 drag_begin, 뗌은 drag_end
func drag_begin(at: Vector2) -> void:
	mouse_button(MOUSE_BUTTON_RIGHT, true, at)


func drag_step(dx: float) -> void:
	mouse_move(mouse_pos + Vector2(dx, 0.0))


func drag_end() -> void:
	mouse_button(MOUSE_BUTTON_RIGHT, false, mouse_pos)
