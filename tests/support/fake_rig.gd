class_name FakeRig
extends CharacterRig
## [테스트 대역 — tests/support 전용] CharacterRig(ARCHITECTURE §9.1) 기록 대역. 모양이 없고, 부른 것을 그대로 적는다.
## 탐험(PlayerController·NpcView)과 퍼즐(ActorView, P3)이 리그를 **주입받는다**는 계약을 이 대역으로 시험한다 — 소비 코드가
## 구체 리그 클래스를 몰라야 이 대역으로 바꿔 끼울 수 있다(§13 P2 "리그 교체 시험").
## 기록: calls(메서드·인수 순서대로) · state_history(지금 상태가 바뀔 때마다 — set_locomotion의 혼합 값을 idle/walk/run으로 읽은 것 +
##   play_state의 한 번 재생 상태). auto_finish = true면 한 번 재생 상태가 그 길이(DURATIONS) 뒤에 끝났다고(state_finished) 알린다
##   (물리 시간 타이머 — 트리 일시정지 때 멈춤).

## GAME_DESIGN §3.3 길이(1.0배속, 추정)
const DURATIONS: Dictionary = {&"idle": 1.6, &"walk": 0.45, &"run": 0.30, &"turn": 0.30, &"jump": 0.50,
		&"interact": 0.50, &"success": 1.2, &"fail": 1.1}
const ONE_SHOT: Array[StringName] = [&"turn", &"jump", &"interact", &"success", &"fail"]
const SOCKETS: Array[StringName] = [&"head", &"back", &"hand_r", &"face"]

var calls: Array[Dictionary] = []          # {"method": StringName, "args": Array}
var state_history: Array[StringName] = []
var current_state: StringName = &"idle"
var locomotion: float = 0.0
var playback_speed: float = 1.0
var cosmetics: Dictionary = {}
var auto_finish: bool = true
var unknown_states: Array[StringName] = []  # STATES 밖 값으로 부른 것(계약 위반 감시)
var _sockets: Dictionary = {}


func _init() -> void:
	for s: StringName in SOCKETS:
		var n := Node3D.new()
		n.name = String(s)
		add_child(n)
		_sockets[s] = n


func play_state(state: StringName, params: Dictionary = {}) -> void:
	calls.append({"method": &"play_state", "args": [state, params.duplicate(true)]})
	if not STATES.has(state):
		unknown_states.append(state)
	_enter(state)
	if auto_finish and ONE_SHOT.has(state):
		# 실제 리그처럼 그 상태 길이(1.0배속 표 ÷ 재생 속도)가 지나면 끝났다고 알린다. 트리 밖이면 다음 유휴 시점에
		if is_inside_tree():
			var t: SceneTreeTimer = get_tree().create_timer(get_state_duration(state) / maxf(playback_speed, 0.01), false, true)
			t.timeout.connect(_finish.bind(state))
		else:
			call_deferred(&"_finish", state)


func get_state_duration(state: StringName) -> float:
	return float(DURATIONS.get(state, 0.0))


func set_locomotion(speed_ratio: float) -> void:
	calls.append({"method": &"set_locomotion", "args": [speed_ratio]})
	locomotion = speed_ratio
	_enter(locomotion_state(speed_ratio))


func set_playback_speed(multiplier: float) -> void:
	calls.append({"method": &"set_playback_speed", "args": [multiplier]})
	playback_speed = multiplier


func apply_cosmetics(loadout: Dictionary) -> void:
	calls.append({"method": &"apply_cosmetics", "args": [loadout.duplicate(true)]})
	cosmetics = loadout.duplicate(true)


func get_socket(socket: StringName) -> Node3D:
	return _sockets.get(socket, null) as Node3D


## 혼합 값 → 이동 상태(계약: 0 = idle, 0~1 = walk, 1~2 = run)
static func locomotion_state(speed_ratio: float) -> StringName:
	if speed_ratio <= 0.0:
		return &"idle"
	if speed_ratio <= 1.0:
		return &"walk"
	return &"run"


func count(method: StringName) -> int:
	var n: int = 0
	for c: Dictionary in calls:
		if c["method"] == method:
			n += 1
	return n


## play_state(state)로 부른 횟수
func played(state: StringName) -> int:
	var n: int = 0
	for c: Dictionary in calls:
		if c["method"] == &"play_state" and (c["args"] as Array)[0] == state:
			n += 1
	return n


## 마지막 play_state(state)의 params(없으면 {})
func last_params(state: StringName) -> Dictionary:
	for i: int in range(calls.size() - 1, -1, -1):
		var c: Dictionary = calls[i]
		if c["method"] == &"play_state" and (c["args"] as Array)[0] == state:
			return (c["args"] as Array)[1]
	return {}


func has_seen(state: StringName) -> bool:
	return state_history.has(state)


func max_locomotion() -> float:
	var m: float = 0.0
	for c: Dictionary in calls:
		if c["method"] == &"set_locomotion":
			m = maxf(m, float((c["args"] as Array)[0]))
	return m


func clear_record() -> void:
	calls.clear()
	state_history.clear()
	unknown_states.clear()


func _enter(state: StringName) -> void:
	if state == current_state and not state_history.is_empty():
		return
	current_state = state
	state_history.append(state)


func _finish(state: StringName) -> void:
	state_finished.emit(state)
