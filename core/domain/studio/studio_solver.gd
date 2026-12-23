class_name StudioSolver
extends RefCounted
## 이 판을 풀 길이 있나 — 진짜 보드 규칙(BoardSimulation)으로 갈 수 있는 모든 상태를 넓게 훑는다(STUDIO.md 4절 "풀 수 없는 판"). 규칙을 다시 만들지 않는다.
## 프로그램이 낼 수 있는 것은 팔레트 블록의 단위 명령(한 칸 가기 · 돌기 · 점프 · 기다리기 · 상호작용)뿐이고, 숫자와 반복은 그것을 늘어놓을 뿐이다 → 단위 명령으로
## 갈 수 있는 상태를 다 봤는데 목표가 모두 이뤄진 상태가 없으면 어떤 프로그램으로도 풀 수 없다(NO는 확실하다). 상태가 너무 많으면 UNKNOWN(막지 않는다).
## 한 번에 다 하지 않고 step(n)으로 나눠 한다 — 화면이 멈추지 않게.

const YES: StringName = &"yes"
const NO: StringName = &"no"
const UNKNOWN: StringName = &"unknown"
const LOOKING: StringName = &"looking"
const MAX_STATES: int = 6000

## 블록 → 단위 명령
const COMMANDS: Dictionary = {
	"move_forward": [&"move", {"direction": "forward"}], "move_backward": [&"move", {"direction": "backward"}],
	"turn_left": [&"turn", {"turn": "left"}], "turn_right": [&"turn", {"turn": "right"}],
	"jump": [&"jump", {}], "wait": [&"wait", {}], "interact": [&"interact", {}]}

var answer: StringName = LOOKING
var states: int = 0

var _sim: BoardSimulation = null
var _acts: Array[Command] = []
var _open: Array[BoardSnapshot] = []
var _head: int = 0
var _seen: Dictionary = {}


func _init(stage: StageDefinition, palette: Array[String], mechanics: MechanicRegistry) -> void:
	var r: Result = BoardSimulation.from_stage(stage, mechanics)
	if not r.ok or r.value == null:
		answer = UNKNOWN
		return
	_sim = r.value
	for id: String in palette:
		if COMMANDS.has(id):
			var c := Command.new()
			c.command = (COMMANDS[id] as Array)[0]
			c.args = (COMMANDS[id] as Array)[1]
			_acts.append(c)
	_add(_sim.snapshot())


## 상태를 n개까지 더 본다 → answer
func step(n: int) -> StringName:
	var left: int = n
	while answer == LOOKING and left > 0:
		left -= 1
		if _head >= _open.size():
			answer = NO
			break
		if states >= MAX_STATES:
			answer = UNKNOWN
			break
		var from: BoardSnapshot = _open[_head]
		_open[_head] = null
		_head += 1
		for act: Command in _acts:
			_sim.restore(from)
			var out: CommandOutcome = _sim.apply_command(act)
			if out.status == &"failed":
				continue                                   # 떨어짐 · 물 — 실행이 끝난다
			if _won():
				answer = YES
				break
			_add(_sim.snapshot())
	if answer != LOOKING:
		_open.clear()
		_seen.clear()
	return answer


func _won() -> bool:
	for g: GoalStatus in _sim.evaluate_goals():
		if g == null or not g.satisfied:
			return false
	return true


func _add(s: BoardSnapshot) -> void:
	var key: String = _sim.state_key()
	if _seen.has(key):
		return
	_seen[key] = true
	_open.append(s)
	states += 1
