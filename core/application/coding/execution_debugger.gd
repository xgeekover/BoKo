class_name ExecutionDebugger
extends RefCounted
## 실행 순서 기록 · 블록별 실행 번호·횟수 · 조건 설명 트리 · 한 단계 정보 · 지나간 길 · 실패·경고·검증 설명 모델
## (CODING_ENGINE §9·§10, ARCHITECTURE §5.11) — P3-E. 컨트롤러가 VM 단계·명령 결과를 넘겨주면(on_step·on_outcome) 만들고,
## 화면(BlockEditor·HUD·보드)은 **읽기만** 한다. 문장을 만들지 않고 키 + 인수만 만든다(AR §5.7). 새 실행·Reset이면 비운다.
## 키 규칙: 조건 설명 reason_key = `core.debug.<CE §9.3 표의 키>`(전체 키 — 화면이 그대로 번역), 실패·경고 = FailureInfo 키,
## 검증 = core.validate.<code>. 머리말(cheer_key)·변형 힌트(tip_key) 규칙은 explain() 주석(메모 N-E03·N-E04).
## C6-1(P3-I 단계 6): 목표 진행(get_goal_status)·한 단계 정보의 박자·보코·다음 박자 구름은 **표현까지 끝난 상태** 기준 — 컨트롤러가
## 명령 표현이 끝났을 때 on_outcome(presented = true)을 부르고, 그때(와 IDLE의 clear)만 월드에서 읽어 둔다(디스패치 때의
## on_outcome(presented = false)은 결과·경고만). 화면은 월드 포트를 받지 않는다(R-α A3).

signal trace_appended(entry: TraceEntry)
signal step_info_changed(info: StepInfo)

const DEBUG_PREFIX: String = "core.debug."
## 종료 실패 머리말 — "아깝다! / 거의 다 왔어! / 괜찮아!" 돌아가며(CE §10.1-4)
const CHEER_KEYS: Array[String] = ["core.fail.cheer.so_close", "core.fail.cheer.almost", "core.fail.cheer.its_ok"]
## 검증 문제 머리말 — "아직 준비가 덜 됐어"(CE §10.5, UI_UX_SPEC §6.7)
const VALIDATE_CHEER_KEY: String = "core.validate.cheer"
## "한 단계씩 실행해 볼까?" 제안(CE §10.2 suggest.try_step) — 따라가 보면 좋은 실패
const TRY_STEP_CODES: Array[StringName] = [&"step_limit", &"command_limit", &"time_limit", &"endless_loop", &"goals_not_met"]
## sense_blocked = 예의 이유(CE §8.3 표) — 그 밖 값(메커닉 데이터가 켠 타일 ID)은 sense.blocked.other
const BLOCKED_REASONS: Array[StringName] = [&"edge", &"wall", &"void", &"water", &"obstacle", &"npc", &"door_closed", &"height"]
const PATH_EVENTS: Array[StringName] = [&"actor_moved", &"actor_jumped", &"actor_conveyed"]
const CLOUD_TYPE: String = "timed_platform"
## 보드 표시(board_marker) — UI_UX_SPEC §6.8·§6.9 아이콘 열
const BOARD_MARKERS: Dictionary = {
	&"fell_void": &"fall", &"fell_water": &"splash", &"out_of_fuel": &"fuel", &"conveyor_loop": &"conveyor_loop",
	&"goals_not_met": &"goal", &"step_limit": &"hourglass", &"command_limit": &"hourglass", &"time_limit": &"hourglass",
	&"call_depth_limit": &"spiral", &"endless_loop": &"repeat", &"value_out_of_range": &"number",
	&"blocked": &"bump", &"too_high": &"bump", &"interacted_nothing": &"question", &"door_locked": &"lock",
}
## 블록 표시(block_marker — CE §10.2 shake | glow | outline). 표에 없는 코드(internal_error) = &""
const BLOCK_MARKERS: Dictionary = {
	&"fell_void": &"shake", &"fell_water": &"shake", &"out_of_fuel": &"shake", &"conveyor_loop": &"shake",
	&"call_depth_limit": &"shake", &"value_out_of_range": &"shake",
	&"step_limit": &"glow", &"command_limit": &"glow", &"time_limit": &"glow", &"endless_loop": &"glow",
	&"goals_not_met": &"outline",
	&"blocked": &"glow", &"too_high": &"glow", &"interacted_nothing": &"glow", &"door_locked": &"glow",
}

## (보조 — P3-E) 아직 열지 않은 다음 힌트 단계(0 = 제안 없음) — 세션(StageSession, P3-G)이 넣고 explain()이 suggest.hint_level로 쓴다
var next_hint_level: int = 0

var _generation: int = 0
var _program: ProgramModel = null
var _registry: BlockRegistry = null
var _world: ProgramWorldPort = null
var _cloud_params: Dictionary = {}          # entity_id → CycleSpec 파라미터(period·solid_ticks·phase)
var _cloud_cells: Dictionary = {}           # Vector2i → entity_id (구름 발판 칸 — 실행마다 처음 쓸 때 한 번 만든다)
var _cloud_cells_ready: bool = false
var _trace: Array[TraceEntry] = []
var _truncated: bool = false
var _seq: int = 0
var _visible_index: int = 0
var _counts: Dictionary = {}                # node_id → {count, last_visible_index}
var _path: Array[Vector2i] = []
var _pending_exprs: Array[Dictionary] = []  # 지난 문장 단계 뒤 평가된 식: {node_id, value, sense}
var _conditions: Dictionary = {}            # statement_id → ConditionExplanation(마지막 판단)
var _last_visible: StepResult = null
var _last_condition: ConditionExplanation = null
var _loop_progress: Dictionary = {}         # 반복 node_id → [iteration, iteration_total]
var _innermost_loop: String = ""
var _variables: Dictionary = {}
var _call_stack: PackedStringArray = PackedStringArray()
var _callers: PackedStringArray = PackedStringArray()      # (P8-E) 부른 블록 node_id(바깥부터) — 바뀔 때마다 새 배열(내준 StepInfo 값이 안 바뀐다)
var _last_events: Array[SimulationEvent] = []
var _last_warning: FailureInfo = null
var _command_entries: Dictionary = {}       # command seq → TraceEntry(결과는 on_outcome이 채운다)
var _recorded_seq: int = -1                 # 결과를 기록한 마지막 명령 seq(디스패치 때·표현 완료 때 두 번 와도 한 번만)
var _cheer_index: int = 0
# --- 표현 기준 상태(C6-1) — IDLE(clear)·표현 완료 on_outcome(presented = true) 때만 월드에서 읽어 둔다 ---
var _exploring: bool = false                # 해 보기(즉시 실행) 중 — 목표 진행을 갱신하지 않는다(칩은 실행 전 값, IX-R2)
var _shown_goals: Array[GoalStatus] = []
var _shown_tick: int = 0
var _shown_actor: Dictionary = {}


## 새 실행 — 기록을 비운다. 표현 기준 상태(목표 진행·박자·보코)는 그대로 둔다: 실행은 IDLE(clear가 읽어 둔 처음 보드) 또는
## 해 보기라면 지금 자리에서 시작한다. exploration = 해 보기 실행(목표 진행을 갱신하지 않음 — C6-1)
func begin_run(generation: int, program: ProgramModel, registry: BlockRegistry, exploration: bool = false) -> void:
	_clear_run()
	_generation = generation
	_program = program
	_registry = registry
	_cloud_cells_ready = false
	_exploring = exploration


## (보조 — P3-E) 감지·한 단계 정보가 보는 월드(컨트롤러가 prepare·실행 시작 때 넣는다)
func bind_world(world: ProgramWorldPort) -> void:
	if world != _world:
		_cloud_cells_ready = false
	_world = world


## (보조 — P3-E) 구름 발판 파라미터(entity_id → {period, solid_ticks, phase}) — 한 단계 정보 "다음 박자" 예고(CE §9.4)용.
## BoardSnapshot에는 파라미터가 없어 스테이지를 아는 쪽(StageSession·HeadlessRunner)이 넣는다
func set_cloud_params(params_by_entity: Dictionary) -> void:
	_cloud_params = params_by_entity.duplicate(true)


func on_step(result: StepResult, vm: ProgramInterpreter) -> void:
	if result == null or (result.kind != &"advanced" and result.kind != &"command"):
		return
	if vm != null:
		_innermost_loop = vm.get_innermost_loop_id()
		_variables = vm.get_variables()
	_call_stack = result.call_stack
	var depth: int = maxi(0, _call_stack.size() - 1)          # 지금 들어와 있는 함수 수
	if _callers.size() > depth:
		_callers = _callers.slice(0, depth)                    # 함수에서 나왔다
	if result.phase == &"expr":
		_pending_exprs.append({"node_id": result.node_id, "value": result.value, "sense": result.sense})
		if result.sense != null:
			var se := TraceEntry.new()
			se.kind = &"sense"
			se.node_id = result.node_id
			se.sense_value = result.sense.value
			se.visible_index = _visible_index + 1          # 식은 자기 문장의 번호(곧 나올 보이는 단계)
			se.statement_id = result.statement_id
			se.phase = &"expr"
			se.call_stack = result.call_stack
			_append(se)
		return
	_visible_index += 1
	var block_id: StringName = _block_id_of(result.statement_id)
	if block_id == &"function_call" and depth > 0:             # 방금 부르기 — 앞 함수에서 나오면서 바로 다음 함수를 불러도 그 자리를 바꾼다
		var called: PackedStringArray = _callers.slice(0, depth - 1)
		called.append(result.statement_id)
		_callers = called
	# 블록별 실행 번호·횟수(§9.5) — 횟수 = 블록에 들어간 수(명령 = 첫 단위, 반복 = 첫 머리, 그 밖 = 문장마다)
	var c: Dictionary = _counts.get(result.statement_id, {"count": 0, "last_visible_index": 0})
	var entered: bool = true
	if result.phase == &"unit" or result.phase == &"loop_head":
		entered = result.iteration == 1
	if entered:
		c["count"] = int(c["count"]) + 1
	c["last_visible_index"] = _visible_index
	_counts[result.statement_id] = c
	# 조건 설명(§9.3) — if·if_else·repeat_until 머리
	_last_condition = null
	if block_id == &"if" or block_id == &"if_else" or (block_id == &"repeat_until" and result.phase == &"loop_head"):
		_last_condition = _build_condition(result)
		_conditions[result.statement_id] = _last_condition
	_pending_exprs.clear()
	if result.phase == &"loop_head":
		_loop_progress[result.statement_id] = [result.iteration, result.iteration_total]
	var e := TraceEntry.new()
	e.node_id = result.statement_id
	e.visible_index = _visible_index
	e.statement_id = result.statement_id
	e.phase = result.phase
	e.call_stack = result.call_stack
	if result.phase == &"unit":
		e.kind = &"command"
		e.unit_index = result.iteration
		e.unit_count = result.iteration_total
		if result.command != null:
			_command_entries[result.command.seq] = e
	else:
		e.kind = &"enter"
		e.value = result.value
		e.branch = result.branch
		if result.phase == &"loop_head":
			e.iteration = result.iteration
			e.iteration_total = result.iteration_total
	_last_visible = result
	_append(e)
	_notify_step_info()


## 명령 하나의 결과(CE §9.6). presented = true(기본 — 정본 시그니처의 뜻): **표현이 끝났다**(C6-1) — 결과를 아직 안 받았으면 기록하고,
## 표현 기준 상태(박자·보코, 해 보기가 아니면 목표 진행)를 지금 월드에서 읽어 둔다(DBG-G1·G4).
## presented = false(P3-I 단계 6 — 변경 요청): 컨트롤러가 **디스패치 때** 결과만 먼저 넘긴다 — 실행 기록의 결과·지나간 길·방금 일어난 일·
## 경고는 표현이 시작될 때 화면이 같이 보이게(경고 "콩!" 말풍선은 부딪히는 연출과 함께 — UI_UX_SPEC §6.9), 표현 기준 상태는 그대로.
## 같은 명령(seq)의 결과는 한 번만 기록한다(InstantPresenter는 완료가 디스패치 안에서 먼저 온다)
func on_outcome(command: Command, outcome: CommandOutcome, world: ProgramWorldPort, presented: bool = true) -> void:
	if world != null:
		bind_world(world)
	var seq: int = command.seq if command != null else -1
	if outcome != null and (command == null or seq != _recorded_seq):
		_recorded_seq = seq
		if command != null and _command_entries.has(seq):
			var e: TraceEntry = _command_entries[seq]
			e.outcome = outcome.status
			_command_entries.erase(seq)
		for ev: SimulationEvent in outcome.events:
			if ev != null and PATH_EVENTS.has(ev.type) and typeof(ev.data.get("to", null)) == TYPE_VECTOR2I:
				_path.append(ev.data["to"])
		_last_events = outcome.events.duplicate()
		_last_warning = outcome.warning
	if presented:
		_capture_shown(not _exploring)
	_notify_step_info()


func get_trace() -> Array[TraceEntry]:
	return _trace.duplicate()


func is_trace_truncated() -> bool:
	return _truncated


func get_step_info() -> StepInfo:
	var info := StepInfo.new()
	if _last_visible != null:
		info.statement_id = _last_visible.statement_id
		info.block_id = _block_id_of(_last_visible.statement_id)
		info.branch = _last_visible.branch
		if _last_visible.phase == &"unit":
			info.unit_index = _last_visible.iteration
			info.unit_count = _last_visible.iteration_total
		elif _last_visible.phase == &"loop_head":
			info.iteration = _last_visible.iteration
			info.iteration_total = _last_visible.iteration_total
	info.visible_index = _visible_index
	if info.iteration == 0 and _loop_progress.has(_innermost_loop):
		var lp: Array = _loop_progress[_innermost_loop]
		info.iteration = lp[0]
		info.iteration_total = lp[1]
	info.condition = _last_condition
	info.call_stack = _call_stack
	info.callers = _callers
	info.variables = _variables.duplicate()
	# 박자·보코·다음 박자 구름 = 표현 기준(C6-1): 명령을 적용했지만 아직 표현 중이면 그 앞 값(시뮬레이션이 한 명령 앞선 값을 보이지 않게)
	info.tick = _shown_tick
	info.actor = _shown_actor.duplicate(true)
	for id: Variant in _cloud_params.keys():
		info.tick_cloud[id] = TimedPlatformRule.is_solid(_cloud_params[id], _shown_tick)
		info.next_tick_cloud[id] = TimedPlatformRule.is_solid(_cloud_params[id], _shown_tick + 1)
	info.last_events = _last_events.duplicate()
	info.last_warning = _last_warning
	return info


## C6-1: 표현까지 끝난 상태 기준의 목표 진행(마지막 on_outcome 때 평가 — 사본). prepare·처음 자리로(IDLE) 뒤 = 그 보드의 처음 상태 값.
## 해 보기(둘러보기) 실행은 갱신하지 않는다(칩은 실행 전 값 — IX-R2 "시도로 세지 않음"과 같은 뜻). 화면의 목표 칩은 이것만 쓴다(R-α A3)
func get_goal_status() -> Array[GoalStatus]:
	var out: Array[GoalStatus] = []
	for g: GoalStatus in _shown_goals:
		if g == null:
			continue
		var c := GoalStatus.new()
		c.goal_index = g.goal_index
		c.type = g.type
		c.satisfied = g.satisfied
		c.current = g.current
		c.required = g.required
		c.message_args = g.message_args.duplicate(true)
		out.append(c)
	return out


## 그 문장의 마지막 판단(§9.3 조건 설명 트리). 없으면 null
func get_condition_explanation(statement_id: String) -> ConditionExplanation:
	return _conditions.get(statement_id, null)


## node_id → {count, last_visible_index}
func get_block_run_counts() -> Dictionary:
	return _counts.duplicate(true)


func get_path_cells() -> Array[Vector2i]:
	return _path.duplicate()


## 종료 실패·비종료 경고 → 화면 모델(§10.2). 머리말(cheer_key)은 종료 실패만, 세 키를 돌아가며.
## tip_key: 변형 메시지 키(core.fail.<code>.<variant>·core.fail.forever_limit)면 그 키 + ".hint"(변형마다 다른 한 줄 —
## CE §10.3 표), 아니면 FailureInfo.hint_key(없으면 core.fail.<code>.hint). 경고는 tip 없음(§10.4).
func explain(failure: FailureInfo) -> FailureExplanation:
	var e := FailureExplanation.new()
	if failure == null:
		return e
	e.code = failure.code
	e.terminal = failure.terminal
	e.message_key = failure.message_key if not failure.message_key.is_empty() else FailureCodes.message_key(failure.code)
	e.message_args = failure.message_args.duplicate(true)
	e.node_id = failure.node_id
	if typeof(failure.cell) == TYPE_VECTOR2I:
		e.mark_cells.append(failure.cell)
	e.board_marker = BOARD_MARKERS.get(failure.code, &"")
	if failure.code == &"fell_void" and e.message_key.ends_with(".vanish"):
		e.board_marker = &"cloud_vanish"
	elif failure.code == &"fell_void" and e.message_key.ends_with(".conveyor"):
		e.board_marker = &"conveyor"
	e.block_marker = BLOCK_MARKERS.get(failure.code, &"")
	if failure.terminal:
		e.cheer_key = CHEER_KEYS[_cheer_index % CHEER_KEYS.size()]
		_cheer_index += 1
		var base_key: String = "core.fail." + String(failure.code)
		if e.message_key.begins_with("core.fail.") and e.message_key != base_key:
			e.tip_key = e.message_key + ".hint"
		elif not failure.hint_key.is_empty():
			e.tip_key = failure.hint_key
		else:
			e.tip_key = FailureCodes.hint_key(failure.code)
		e.suggest = {"try_step": TRY_STEP_CODES.has(failure.code), "hint_level": maxi(0, next_hint_level)}
	else:
		e.suggest = {"try_step": false, "hint_level": 0}
	return e


## 검증 문제 → 화면 모델(§10.5): 머리말 = core.validate.cheer, 주황 테두리(outline), 보드 표시 없음, tip 없음
func explain_validation(issue: ValidationIssue) -> FailureExplanation:
	var e := FailureExplanation.new()
	if issue == null:
		return e
	e.code = issue.code
	e.terminal = issue.severity == &"error"
	e.cheer_key = VALIDATE_CHEER_KEY
	e.message_key = issue.message_key if not issue.message_key.is_empty() else ValidationCodes.message_key(issue.code)
	e.message_args = issue.message_args.duplicate(true)
	e.node_id = issue.node_id
	e.block_marker = &"outline"
	e.suggest = {"try_step": false, "hint_level": 0}
	return e


## IDLE 불변식(prepare·reset — R-α A2): 실행 기록을 모두 비우고, 표현 기준 상태(목표 진행·박자·보코)를 지금 월드(= 처음 보드)에서
## 다시 읽는다. 해 보기 표시도 끈다
func clear() -> void:
	_clear_run()
	_exploring = false
	_capture_shown(true)


func _clear_run() -> void:
	_trace.clear()
	_truncated = false
	_seq = 0
	_visible_index = 0
	_counts = {}
	_path.clear()
	_pending_exprs.clear()
	_conditions = {}
	_last_visible = null
	_last_condition = null
	_loop_progress = {}
	_innermost_loop = ""
	_variables = {}
	_call_stack = PackedStringArray()
	_callers = PackedStringArray()
	_last_events.clear()
	_last_warning = null
	_command_entries = {}
	_recorded_seq = -1


# =====================================================================================
# 내부
# =====================================================================================
func _append(e: TraceEntry) -> void:
	_seq += 1
	e.seq = _seq
	_trace.append(e)
	if _trace.size() > RunReport.TRACE_MAX:                 # 앞에서부터 버린다(DM §10.8) — 블록별 횟수는 그대로
		_trace.pop_front()
		_truncated = true
	trace_appended.emit(e)


## 표현 기준 상태를 지금 월드에서 읽는다(컨트롤러가 표현이 끝났거나 보드를 맞춘 뒤에만 부르는 자리 — C6-1). goals = 목표 진행도
func _capture_shown(goals: bool) -> void:
	var snap: BoardSnapshot = _world.snapshot() if _world != null else null
	_shown_tick = snap.tick if snap != null else 0
	_shown_actor = snap.actor.duplicate(true) if snap != null else {}
	if goals:
		_shown_goals.clear()
		if _world != null:
			_shown_goals = _world.evaluate_goals()


func _notify_step_info() -> void:
	if not step_info_changed.get_connections().is_empty():
		step_info_changed.emit(get_step_info())


func _block_id_of(node_id: String) -> StringName:
	if _program == null:
		return &""
	var n: ProgramNode = _program.find_node(node_id)
	return n.block_id if n != null else &""


## 조건 설명 트리 — 그 단계 직전에 평가된 식 노드들을 조건 식의 앞순서(위에서 아래)로
func _build_condition(result: StepResult) -> ConditionExplanation:
	var ce := ConditionExplanation.new()
	ce.statement_id = result.statement_id
	ce.value = result.value == true
	ce.branch = result.branch
	var by_id: Dictionary = {}
	for rec: Dictionary in _pending_exprs:
		by_id[rec["node_id"]] = rec
	var stmt: ProgramNode = _program.find_node(result.statement_id) if _program != null else null
	if stmt == null or stmt.condition == null:
		return ce
	var stack: Array[ProgramNode] = [stmt.condition]
	while not stack.is_empty():
		var n: ProgramNode = stack.pop_back()
		var rec: Dictionary = by_id.get(n.node_id, {})
		ce.nodes.append(_explain_node(n, rec, by_id))
		for slot: String in ["right", "left", "operand"]:        # 앞순서: 왼쪽(또는 operand)이 먼저 나오도록 오른쪽부터 쌓는다
			var child: ProgramNode = n.get_expr(slot)
			if child != null:
				stack.append(child)
	return ce


func _explain_node(n: ProgramNode, rec: Dictionary, by_id: Dictionary) -> Dictionary:
	var value: Variant = rec.get("value", null)
	var sense: SenseResult = rec.get("sense", null)
	var args: Dictionary = {}
	var key: String = ""
	match String(n.block_id):
		"sense_blocked":
			key = _blocked_key(value == true, sense, args)
		"sense_item":
			key = "sense.item.item_here" if value == true else "sense.item.no_item"
			_sense_args(sense, args)
		"sense_goal":
			if value == true:
				key = "sense.goal.goals_met" if sense != null and sense.reason == &"goals_met" else "sense.goal.on_goal"
			else:
				key = "sense.goal.not_goal"
			_sense_args(sense, args)
		"compare_less", "compare_equal", "compare_greater":
			key = "compare." + String(n.block_id).trim_prefix("compare_")
			args = {"left": _child_value(n, "left", by_id), "right": _child_value(n, "right", by_id)}
		"op_add", "op_subtract", "op_multiply":
			key = "op." + String(n.block_id).trim_prefix("op_")
			args = {"left": _child_value(n, "left", by_id), "right": _child_value(n, "right", by_id), "value": value}
		"logic_and", "logic_or":
			key = "logic." + String(n.block_id).trim_prefix("logic_")
			args = {"l": _child_value(n, "left", by_id), "r": _child_value(n, "right", by_id)}
		"logic_not":
			key = "logic.not"
			args = {"v": value}
		"value_variable":
			key = "value.variable"
			args = {"name": String(n.params.get("variable_id", "")), "value": value}
		"value_number":
			key = "value.number"
			args = {"value": value}
	return {"node_id": n.node_id, "block_id": n.block_id, "value": value,
			"reason_key": DEBUG_PREFIX + key if not key.is_empty() else "", "args": args}


func _blocked_key(yes: bool, sense: SenseResult, args: Dictionary) -> String:
	_sense_args(sense, args)
	var reason: StringName = sense.reason if sense != null else &""
	var cloud_id: String = _cloud_at(sense)
	if not cloud_id.is_empty():
		args["entity_id"] = cloud_id
	if yes:
		if reason == &"void" and not cloud_id.is_empty():
			return "sense.blocked.void.cloud"
		return "sense.blocked." + (String(reason) if BLOCKED_REASONS.has(reason) else "other")
	return "sense.blocked.clear.cloud" if not cloud_id.is_empty() else "sense.blocked.clear"


func _sense_args(sense: SenseResult, args: Dictionary) -> void:
	if sense == null:
		return
	args["tick"] = sense.tick
	if typeof(sense.checked_cell) == TYPE_VECTOR2I:
		var c: Vector2i = sense.checked_cell
		args["x"] = c.x
		args["z"] = c.y


func _child_value(n: ProgramNode, slot: String, by_id: Dictionary) -> Variant:
	var child: ProgramNode = n.get_expr(slot)
	if child == null:
		return null
	return (by_id.get(child.node_id, {}) as Dictionary).get("value", null)


## 감지가 본 칸(또는 감지가 짚은 엔티티)이 구름 발판이면 그 entity_id, 아니면 ""
func _cloud_at(sense: SenseResult) -> String:
	if sense == null or _world == null:
		return ""
	if not _cloud_cells_ready:
		_cloud_cells = {}
		var snap: BoardSnapshot = _world.snapshot()
		if snap != null:
			for ent: Variant in snap.entities:
				if typeof(ent) == TYPE_DICTIONARY and String((ent as Dictionary).get("type", "")) == CLOUD_TYPE:
					var cell: Variant = (ent as Dictionary).get("cell", null)
					if typeof(cell) == TYPE_VECTOR2I:
						_cloud_cells[cell] = String((ent as Dictionary).get("id", ""))
		_cloud_cells_ready = true
	if not sense.entity_id.is_empty() and _cloud_cells.values().has(sense.entity_id):
		return sense.entity_id
	if typeof(sense.checked_cell) == TYPE_VECTOR2I and _cloud_cells.has(sense.checked_cell):
		return _cloud_cells[sense.checked_cell]
	return ""
