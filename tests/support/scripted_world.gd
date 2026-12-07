class_name ScriptedWorld
extends ProgramWorldPort
## [테스트 대역 — tests/support 전용] ProgramWorldPort 대역(CODING_ENGINE v0.4.1 §13.0 — Queen D-056 C-12·D-057 CR-15).
## 감지 값·명령 결과를 미리 정한 대본으로 돌려주고 호출을 기록한다. 스냅숏 = 명령 수(tick), state_key() = 명령 수 문자열.
## evaluate_goals(): goal_script가 비면 **[]**(목표 없음 → 프로그램 끝 = 성공), 있으면 호출마다 한 칸씩(각 칸 Array[GoalStatus] —
## 다 쓰면 마지막 칸 반복). 실제 보드 의미가 필요한 시험은 BoardSimulation을 쓴다.

var calls: Array[Dictionary] = []          # {"method": StringName, "args": Array} — FakeRig 관례
var sense_script: Array[bool] = []         # 감지마다 앞에서 하나씩(비면 false)
## (P3-E 단계 2 — 더하기만) 감지 근거 대본: sense_script와 같은 차례로 앞에서 하나씩. 비면 reason = &"scripted"·checked_cell = null
var reason_script: Array[StringName] = []
var checked_cell_script: Array = []        # Vector2i 또는 null
var outcome_script: Array[CommandOutcome] = []   # 명령마다 앞에서 하나씩(비면 ok + actor_waited 이벤트 1개)
var goal_script: Array = []                # 칸 = Array[GoalStatus]
var commands: int = 0                      # 적용한 명령 수(= 스냅숏 tick)
## (P3-E 단계 2 — 더하기만) 스냅숏 actor(DATA_MODEL §10.5 꼴 — 한 단계 정보 "보코" 칸 시험용). 비면 {}
var actor: Dictionary = {}
var _goal_calls: int = 0


func sense(sensor: StringName) -> SenseResult:
	calls.append({"method": &"sense", "args": [sensor]})
	var r := SenseResult.new()
	r.sensor = sensor
	r.value = sense_script.pop_front() if not sense_script.is_empty() else false
	r.reason = reason_script.pop_front() if not reason_script.is_empty() else &"scripted"
	r.checked_cell = checked_cell_script.pop_front() if not checked_cell_script.is_empty() else null
	r.tick = commands
	return r


func apply_command(command: Command) -> CommandOutcome:
	calls.append({"method": &"apply_command", "args": [command]})
	commands += 1
	if not outcome_script.is_empty():
		return outcome_script.pop_front()
	var o := CommandOutcome.new()
	var e := SimulationEvent.new()
	e.seq = commands
	e.type = SimulationEventTypes.ACTOR_WAITED
	e.command_seq = command.seq if command != null else -1
	e.node_id = command.node_id if command != null else ""
	e.data = {"ticks": 1}
	o.events.append(e)
	return o


func evaluate_goals() -> Array[GoalStatus]:
	calls.append({"method": &"evaluate_goals", "args": []})
	var out: Array[GoalStatus] = []
	if goal_script.is_empty():
		return out
	var entry: Variant = goal_script[mini(_goal_calls, goal_script.size() - 1)]
	_goal_calls += 1
	for g: Variant in (entry as Array):
		if g is GoalStatus:
			out.append(g)
	return out


func snapshot() -> BoardSnapshot:
	calls.append({"method": &"snapshot", "args": []})
	var s := BoardSnapshot.new()
	s.tick = commands
	s.actor = actor.duplicate(true)
	return s


func restore(snap: BoardSnapshot) -> void:
	calls.append({"method": &"restore", "args": [snap]})
	commands = snap.tick if snap != null else 0


func state_key() -> String:
	calls.append({"method": &"state_key", "args": []})
	return str(commands)


## 기록에서 한 메서드의 호출 수
func count(method: StringName) -> int:
	var n: int = 0
	for c: Dictionary in calls:
		if c["method"] == method:
			n += 1
	return n
