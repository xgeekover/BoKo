class_name ProgramInterpreter
extends RefCounted
## 명시적 스택 단계 실행 VM(ARCHITECTURE §5.11, CODING_ENGINE §5, D-007, ADR-0005) — P3-E.
## 감지는 ProgramWorldPort.sense(), 명령은 StepResult(kind = command)로 **내보내기만** 한다 — 적용은 컨트롤러 → 디스패처(§5.1).
## **재귀 0 · await 0**(REQ-EXEC-903): 문장·식·반복·호출 모두 프레임 배열(VmFrame)과 값 스택으로 돈다.
## step() 1회 = 세는 단계 정확히 1개(VM-1) 또는 종료 보고. 세는 단계 앞의 정리 동작(목록 넘기기·표식 꺼내기·자식 식 쌓기·
## 반복 블록을 LOOP로 바꾸기)은 같은 호출 안에서 처리한다(방어 상한 CLEANUP_GUARD회 → internal_error).
## 무한 반복 조기 감지(VM-E1): repeat_until·repeat_forever 머리마다 열쇠 = 프레임 서명(VmFrame.signature — VM-E2c) + 변수 표 +
## 값 스택 + world.state_key()(보드 + tick mod L — VM-E2a). 같은 실행에서 같은 열쇠가 다시 나오면 endless_loop.
## 시간·Node·표현·세대 번호·목표 판정 방식은 모른다(§5.1).

enum State { READY, RUNNING, AWAITING_COMMAND, FINISHED, FAULTED }

const CLEANUP_GUARD: int = 10000          # step() 한 번 안의 정리 동작 상한(방어 — §5.4)
const INPUT_VARIANT_KEY: String = "core.fail.value_out_of_range.input"
const FOREVER_LIMIT_KEY: String = "core.fail.forever_limit"

var _registry: BlockRegistry
var _world: ProgramWorldPort = null
var _limits: ExecutionLimits = null
var _state: State = State.READY
var _frames: Array[VmFrame] = []
var _values: Array = []                   # int · bool
var _vars: Dictionary = {}                # variable_id(String) → int (선언 순서)
var _functions: Dictionary = {}           # function_id(String) → ProgramNode(function_define)
var _steps: int = 0
var _commands: int = 0
var _command_seq: int = 0
var _call_depth: int = 0
var _seen_keys: Dictionary = {}           # 무한 반복 열쇠 → true(실행마다 비움 — DET-5)
var _last: StepResult = null              # FINISHED·FAULTED 결과(멱등 — VM-T35)
var _current_node_id: String = ""
var _current_statement_id: String = ""
var _input_limits: Dictionary = {}        # "<block_id>.<input>" → {min, max}(스테이지 palette.input_limits — CE §3.8 ③)
# --- VM-P3(P3-I 단계 6 — 단계마다의 할당·조회 줄이기, 결과·열쇠 불변) ---
## 호출 스택 ["main", f…] — CALL 프레임을 넣고 뺄 때만 **새 배열로 바꾼다**(제자리 수정 없음 → 이미 내준 StepResult·Command의 값이 안 바뀐다)
var _call_stack: PackedStringArray = PackedStringArray(["main"])
## block_id → [kind, op, repeat_input, command, sensor](블록 정의 execution — 레지스트리는 부팅 때 얼어 있어 실행 중 바뀌지 않는다)
var _exec_cache: Dictionary = {}


func _init(registry: BlockRegistry) -> void:
	_registry = registry


## program은 실행 전용 복사본. 검증은 이미 통과했다고 가정하지 않고 최소 구조 확인(VM-S1~S5) 후 시작.
## 어기면 Result.failure(vm_bad_program) — 컨트롤러가 internal_error로 보고한다(§5.2).
func start(program: ProgramModel, world: ProgramWorldPort, limits: ExecutionLimits) -> Result:
	_reset_runtime()
	if program == null or world == null or _registry == null:
		return _bad_program("S0", "program, world and registry are required")
	var raw: Dictionary = program.to_dict()
	# VM-S1 형식
	if raw.get("format", null) != ProgramModel.FORMAT:
		return _bad_program("S1", "format must be boko.program")
	for key: String in ["main", "functions", "variables"]:
		if typeof(raw.get(key, null)) != TYPE_ARRAY:
			return _bad_program("S1", "%s must be an array" % key)
		for item: Variant in (raw[key] as Array):
			if typeof(item) != TYPE_DICTIONARY:
				return _bad_program("S1", "%s must hold objects" % key)
	# VM-S5 변수 초기값(원본에서 — ProgramModel은 꼴이 틀린 선언을 버린다)
	var vars: Dictionary = {}
	for item: Variant in (raw["variables"] as Array):
		var vd: Dictionary = item
		var vid: Variant = vd.get("variable_id", null)
		var iv: Variant = vd.get("initial", 0)
		if typeof(vid) != TYPE_STRING or (vid as String).is_empty() or not Ids.is_json_int(iv):
			return _bad_program("S5", "variable needs variable_id and integer initial")
		var init_v: int = Ids.to_json_int(iv)
		if init_v < ExecutionLimits.INT_MIN or init_v > ExecutionLimits.INT_MAX:
			return _bad_program("S5", "variable %s initial %d out of range" % [vid, init_v])
		vars[vid] = init_v
	# VM-S2·S3 노드(명시적 스택 순회)
	var pending: Array[ProgramNode] = []
	pending.append_array(program.get_main())
	pending.append_array(program.get_functions())
	while not pending.is_empty():
		var n: ProgramNode = pending.pop_back()
		if n.node_id.is_empty() or n.block_id == &"":
			return _bad_program("S2", "every node needs node_id and block_id")
		var def: BlockDefinition = _registry.get_block(n.block_id)
		if def == null:
			return _bad_program("S2", "unknown block %s" % n.block_id)
		for s: BlockDefinition.BlockSlotDef in def.slots:
			if s.kind == &"expression" and s.required and n.get_expr(String(s.name)) == null:
				return _bad_program("S3", "node %s needs expression slot %s" % [n.node_id, s.name])
		for pv: Variant in n.params.values():
			if pv is ProgramNode:
				pending.append(pv)
		for slot: String in ProgramNode.EXPR_SLOTS:
			var e: ProgramNode = n.get_expr(slot)
			if e != null:
				pending.append(e)
		for slot: String in ProgramNode.LIST_SLOTS:
			pending.append_array(n.get_list(slot))
	# VM-S4 함수 표
	var fns: Dictionary = {}
	for f: ProgramNode in program.get_functions():
		if f.block_id != &"function_define":
			continue
		var fid: Variant = f.params.get("function_id", null)
		if typeof(fid) != TYPE_STRING or (fid as String).is_empty():
			return _bad_program("S4", "function_define %s needs function_id" % f.node_id)
		if fns.has(fid):
			return _bad_program("S4", "function_id %s is defined twice" % fid)
		fns[fid] = f
	_world = world
	_limits = limits if limits != null else ExecutionLimits.core_defaults()
	_vars = vars
	_functions = fns
	_frames.append(VmFrame.list(program.get_main()))
	_state = State.RUNNING
	return Result.success(self)


## VM 1단계(노드 1개 평가). AWAITING_COMMAND 상태에서는 아무것도 하지 않고 kind=&"waiting".
func step() -> StepResult:
	match _state:
		State.READY:
			var r := StepResult.new()
			r.kind = &"faulted"
			r.failure = FailureInfo.make(FailureCodes.INTERNAL_ERROR)
			r.failure.details = "step() before start()"
			return r
		State.AWAITING_COMMAND:
			var w := StepResult.new()
			w.kind = &"waiting"
			w.node_id = _current_node_id
			w.statement_id = _current_statement_id
			w.call_stack = get_call_stack()
			return w
		State.FINISHED, State.FAULTED:
			return _last
	var guard: int = 0
	while true:
		guard += 1
		if guard > CLEANUP_GUARD:
			return _fault(FailureInfo.make(FailureCodes.INTERNAL_ERROR, _current_node_id), "cleanup guard exceeded")
		if _frames.is_empty():
			return _finish()
		var top: VmFrame = _frames.back()
		match top.kind:
			VmFrame.Kind.LIST:
				if top.index >= top.nodes.size():
					_frames.pop_back()
					continue
				var next_node: ProgramNode = top.nodes[top.index]
				top.index += 1
				_frames.append(VmFrame.of(VmFrame.Kind.STMT, next_node))
			VmFrame.Kind.CALL:
				_frames.pop_back()
				_call_depth -= 1
				_call_stack = _call_stack.slice(0, _call_stack.size() - 1)   # 새 배열(VM-P3)
			VmFrame.Kind.STMT:
				if top.phase == 0:
					top.phase = 1
					_push_statement_exprs(top.node)
					continue
				var sr: StepResult = _exec_statement(top)
				if sr != null:
					return sr
			VmFrame.Kind.EXPR:
				if top.phase == 0:
					top.phase = 1
					_push_expr_children(top.node)
					continue
				return _eval_expr(top)
			VmFrame.Kind.LOOP:
				if top.loop_kind == VmFrame.LoopKind.UNTIL and top.phase == 0:
					top.phase = 1
					_frames.append(VmFrame.of(VmFrame.Kind.EXPR, top.node.condition))
					continue
				return _loop_head(top)
			VmFrame.Kind.UNITS:
				if top.unit_index >= top.unit_count:
					_frames.pop_back()
					continue
				var ug: StepResult = _counted_guard(top.node, true)
				if ug != null:
					return ug
				_steps += 1
				return _emit_unit(top)
	return null


## 직전 StepResult.command의 결과를 받고 RUNNING으로(outcome.status == &"failed"면 FAULTED).
## blocked = 지금 블록의 남은 단위를 버린다(VM-R3). AWAITING_COMMAND가 아니면 무시(VM-R4).
func resume(outcome: CommandOutcome) -> void:
	if _state != State.AWAITING_COMMAND:
		return
	var status: StringName = outcome.status if outcome != null else &"ok"
	match status:
		&"failed":
			var f: FailureInfo = outcome.failure
			if f == null:
				f = FailureInfo.make(FailureCodes.INTERNAL_ERROR, _current_node_id)
				f.details = "failed outcome without failure"
			elif f.node_id.is_empty():
				f.node_id = _current_node_id
			_fault(f, "")
		&"blocked":
			if not _frames.is_empty() and _frames.back().kind == VmFrame.Kind.UNITS:
				_frames.pop_back()
			_state = State.RUNNING
		_:
			_state = State.RUNNING


func get_state() -> State:
	return _state


func get_current_node_id() -> String:
	return _current_node_id


## 강조할 문장 블록(식이면 그 식을 품은 문장) — CODING_ENGINE §6.5
func get_current_statement_id() -> String:
	return _current_statement_id


## 스택에 repeat_forever 프레임이 있는가(중간 목표 확인용 — EC-G1)
func is_inside_forever() -> bool:
	for f: VmFrame in _frames:
		if f.kind == VmFrame.Kind.LOOP and f.loop_kind == VmFrame.LoopKind.FOREVER:
			return true
	return false


## variable_id → int (한 단계 정보 — REQ-BLOCK-020). 복사본
func get_variables() -> Dictionary:
	return _vars.duplicate()


## ["main", "f1"] — 스택의 CALL 프레임 순서(VM-P3: 넣고 뺄 때 새로 만든 배열을 그대로 — 받은 쪽은 고치지 않는다)
func get_call_stack() -> PackedStringArray:
	return _call_stack


func get_steps_executed() -> int:
	return _steps


func get_commands_executed() -> int:
	return _commands


## (P8-E — UI_UX_SPEC §6.4 "다음") 다음 **보이는 단계**의 문장 node_id. 프로그램이 끝나거나 확실하지 않으면 ""(틀린 안내 금지):
## 명령 결과를 아직 모름(AWAITING_COMMAND) · 그 단계 앞에서 단계·명령 한도에 걸림. 조건 문장(if·if_else·repeat_until)이면 그 문장까지만 —
## 어느 쪽으로 갈지는 판단 전이라 모른다. 입력 범위·호출 깊이·무한 반복 실패도 그 문장에서 나므로 답은 그대로 맞다.
## **읽기만 한다**: 프레임·값·변수·단계 수를 바꾸지 않고 월드(sense·state_key)를 부르지 않는다. 몇 번을 불러도 실행이 같다.
func peek_next_statement_id() -> String:
	if _state != State.RUNNING:
		return ""
	var before: int = 0                                   # 그 단계 앞에 남은 식 단계 수(세는 단계 — 한도 확인용)
	for i: int in range(_frames.size() - 1, -1, -1):
		var f: VmFrame = _frames[i]
		match f.kind:
			VmFrame.Kind.LIST:
				if f.index < f.nodes.size():
					var n: ProgramNode = f.nodes[f.index]
					return _peek_result(n, _count_exprs(_expr_before_visible(n)))
			VmFrame.Kind.EXPR:
				before += 1 if f.phase == 1 else _count_exprs(f.node)
			VmFrame.Kind.STMT:
				return _peek_result(f.node, before + (0 if f.phase == 1 else _count_exprs(_expr_before_visible(f.node))))
			VmFrame.Kind.LOOP:
				if f.loop_kind == VmFrame.LoopKind.UNTIL and f.phase == 0:
					before += _count_exprs(f.node.condition)
				return _peek_result(f.node, before)
			VmFrame.Kind.UNITS:
				if f.unit_index < f.unit_count:
					return _peek_result(f.node, 0)
	return ""


## (보조 — P3-E) 스테이지 palette.input_limits(DATA_MODEL §7.6) — 식이 꽂힌 입력의 런타임 값도 좁힌 범위로 확인한다(CE §3.8 ③·VM-V7).
## 키 "<block_id>.<input>" → {min, max}. start() 전후 언제든(다음 입력 확인부터)
func set_input_limits(input_limits: Dictionary) -> void:
	_input_limits = input_limits.duplicate(true)


## (보조 — P3-E) 지금 문장을 품은 가장 안쪽 반복 블록(없으면 지금 문장) — 시간 한도 실패의 node_id(CE §7.2)
func get_innermost_loop_id() -> String:
	for i: int in range(_frames.size() - 1, -1, -1):
		var f: VmFrame = _frames[i]
		if f.kind == VmFrame.Kind.LOOP and f.node != null:
			return f.node.node_id
	return _current_statement_id


# =====================================================================================
# 내부
# =====================================================================================
func _reset_runtime() -> void:
	_world = null
	_limits = null
	_state = State.READY
	_frames.clear()
	_values.clear()
	_vars = {}
	_functions = {}
	_steps = 0
	_commands = 0
	_command_seq = 0
	_call_depth = 0
	_seen_keys = {}
	_last = null
	_current_node_id = ""
	_current_statement_id = ""
	_call_stack = PackedStringArray(["main"])


func _bad_program(rule: String, message: String) -> Result:
	_state = State.READY
	return Result.failure_code(&"vm_bad_program", "VM-%s: %s" % [rule, message], "", {"rule": "VM-" + rule})


func _def_of(node: ProgramNode) -> BlockDefinition:
	return _registry.get_block(node.block_id) if node != null else null


## (VM-P3) 블록 정의 execution을 한 번 풀어 둔 값 [kind, op, repeat_input, command, sensor] — 같은 블록의 다음 단계는 사전 조회 1번
func _exec_of(def: BlockDefinition) -> Array:
	var e: Variant = _exec_cache.get(def.block_id, null)
	if e == null:
		var x: Dictionary = def.execution
		e = [MsgCodec.get_str(x, "kind"), MsgCodec.get_str(x, "op"), MsgCodec.get_str(x, "repeat_input"),
				MsgCodec.get_str(x, "command"), MsgCodec.get_str(x, "sensor")]
		_exec_cache[def.block_id] = e
	return e


## 문장 phase 0: 이 문장의 식 자식을 쌓는다(문장마다 많아야 1개)
func _push_statement_exprs(node: ProgramNode) -> void:
	var expr: ProgramNode = _statement_expr(node)
	if expr != null:
		_frames.append(VmFrame.of(VmFrame.Kind.EXPR, expr))


## 문장에 들어갈 때 먼저 계산할 식(없으면 null). repeat_until의 조건은 여기가 아니라 반복 머리마다 쌓는다
func _statement_expr(node: ProgramNode) -> ProgramNode:
	var def: BlockDefinition = _def_of(node)
	if def == null:
		return null
	var ex: Array = _exec_of(def)
	var kind: String = ex[0]
	var op: String = ex[1]
	match kind:
		"command":
			var input_name: String = ex[2]
			if not input_name.is_empty() and node.params.get(input_name, null) is ProgramNode:
				return node.params[input_name]
		"control":
			if op == "repeat_times" and node.params.get("count", null) is ProgramNode:
				return node.params["count"]
			elif op == "if" or op == "if_else":
				return node.condition
		"variable":
			return node.value
	return null


# --- (P8-E) peek_next_statement_id의 읽기 보조 ---

## 아직 들어가지 않은 문장의 보이는 단계 앞에 계산할 식 — repeat_until은 첫 머리의 조건까지
func _expr_before_visible(node: ProgramNode) -> ProgramNode:
	var def: BlockDefinition = _def_of(node)
	if def != null and String(_exec_of(def)[1]) == "repeat_until":
		return node.condition
	return _statement_expr(node)


## 식 나무의 노드 수(= 세는 식 단계 수 — 단락 평가 없음). 명시적 스택(재귀 0)
func _count_exprs(root: ProgramNode) -> int:
	if root == null:
		return 0
	var n: int = 0
	var stack: Array[ProgramNode] = [root]
	while not stack.is_empty():
		var e: ProgramNode = stack.pop_back()
		n += 1
		for slot: String in ["operand", "right", "left"]:
			var c: ProgramNode = e.get_expr(slot)
			if c != null:
				stack.append(c)
	return n


## before = 보이는 단계 앞의 식 단계 수. 그 단계까지 단계 한도(VM-L1) · 명령 한도(VM-C2)에 걸리지 않으면 node_id, 걸리면 ""
func _peek_result(node: ProgramNode, before: int) -> String:
	var def: BlockDefinition = _def_of(node)
	if def == null or _steps + before >= _limits.max_steps:
		return ""
	if String(_exec_of(def)[0]) == "command" and _commands >= _limits.max_commands:
		return ""
	return node.node_id


## 식 phase 0: 자식을 오른쪽부터 쌓는다(왼쪽이 먼저 계산되도록 — DET-3)
func _push_expr_children(node: ProgramNode) -> void:
	for slot: String in ["operand", "right", "left"]:
		var e: ProgramNode = node.get_expr(slot)
		if e != null:
			_frames.append(VmFrame.of(VmFrame.Kind.EXPR, e))


## 세는 단계 직전 검사: 단계 한도(VM-L1) → (명령이면) 명령 한도(VM-C2). 실패면 StepResult, 아니면 null
func _counted_guard(node: ProgramNode, is_command: bool) -> StepResult:
	var nid: String = node.node_id if node != null else ""
	if _steps >= _limits.max_steps:
		return _limit_fault(FailureCodes.STEP_LIMIT, nid)
	if is_command and _commands >= _limits.max_commands:
		return _limit_fault(FailureCodes.COMMAND_LIMIT, nid)
	return null


func _limit_fault(code: StringName, node_id: String) -> StepResult:
	var target: String = node_id
	for i: int in range(_frames.size() - 1, -1, -1):
		var f: VmFrame = _frames[i]
		if f.kind == VmFrame.Kind.LOOP and f.node != null:
			target = f.node.node_id
			break
	var info: FailureInfo = FailureInfo.make(code, target)
	if is_inside_forever():
		info.message_key = FOREVER_LIMIT_KEY                     # CE §7.2 — code는 그대로
	info.details = "steps=%d commands=%d node=%s" % [_steps, _commands, node_id]
	return _fault(info, "")


func _value_fault(node: ProgramNode, value: int, lo: int, hi: int, input_name: String) -> StepResult:
	var info: FailureInfo = FailureInfo.make(FailureCodes.VALUE_OUT_OF_RANGE, node.node_id)
	info.message_args = {"value": value, "min": lo, "max": hi}
	if not input_name.is_empty():
		info.message_args["input"] = input_name
		info.message_key = INPUT_VARIANT_KEY
	return _fault(info, "")


func _internal(node: ProgramNode, why: String) -> StepResult:
	return _fault(FailureInfo.make(FailureCodes.INTERNAL_ERROR, node.node_id if node != null else _current_node_id), why)


func _fault(info: FailureInfo, details: String) -> StepResult:
	if not details.is_empty():
		info.details = details
	_state = State.FAULTED
	var r := StepResult.new()
	r.kind = &"faulted"
	r.failure = info
	r.node_id = info.node_id if not info.node_id.is_empty() else _current_node_id
	r.statement_id = _current_statement_id
	r.call_stack = get_call_stack()
	_last = r
	return r


func _finish() -> StepResult:
	_state = State.FINISHED
	var r := StepResult.new()
	r.kind = &"finished"
	r.node_id = _current_node_id
	r.statement_id = _current_statement_id
	r.call_stack = get_call_stack()
	_last = r
	return r


func _result(kind: StringName, node: ProgramNode, phase: StringName, statement_id: String) -> StepResult:
	var r := StepResult.new()
	r.kind = kind
	r.node_id = node.node_id
	r.phase = phase
	r.statement_id = statement_id
	r.visible = phase != &"expr"
	_current_node_id = node.node_id
	_current_statement_id = statement_id
	return r


## 지금 식(맨 위 EXPR)을 품은 문장 — 아래로 내려가며 첫 STMT·LOOP
func _enclosing_statement() -> String:
	for i: int in range(_frames.size() - 2, -1, -1):
		var f: VmFrame = _frames[i]
		if (f.kind == VmFrame.Kind.STMT or f.kind == VmFrame.Kind.LOOP) and f.node != null:
			return f.node.node_id
	return _current_statement_id


## 입력 값 결정: 식이면 값 스택에서, 리터럴이면 그대로, 없으면 기본값 → 정수·범위 확인(입력 범위 ∩ input_limits — VM-V7)
## 반환 [ok: bool, value_or_fault]
func _resolve_input(node: ProgramNode, def: BlockDefinition, input_name: String) -> Array:
	var pv: Variant = node.params.get(input_name, null)
	var spec: BlockDefinition.BlockInputParam = null
	for p: BlockDefinition.BlockInputParam in def.inputs:
		if String(p.name) == input_name:
			spec = p
	var v: Variant
	if pv is ProgramNode:
		v = _values.pop_back() if not _values.is_empty() else null
	elif pv == null:
		v = spec.default_value if spec != null else 1
	else:
		v = pv
	if typeof(v) != TYPE_INT:
		return [false, _internal(node, "input %s is not an integer" % input_name)]
	var lo: int = int(spec.min_value) if spec != null and spec.min_value != null else ExecutionLimits.INT_MIN
	var hi: int = int(spec.max_value) if spec != null and spec.max_value != null else ExecutionLimits.INT_MAX
	var lim: Variant = _input_limits.get("%s.%s" % [node.block_id, input_name], null)
	if typeof(lim) == TYPE_DICTIONARY:
		lo = maxi(lo, MsgCodec.get_int(lim, "min", lo))
		hi = mini(hi, MsgCodec.get_int(lim, "max", hi))
	var n: int = v
	if n < lo or n > hi:
		return [false, _value_fault(node, n, lo, hi, input_name)]
	return [true, n]


## 문장 phase 1. 반복 블록은 LOOP로 바꾸기만 하고 null(정리 — 세는 단계는 머리에서). 그 밖은 세는 단계 1개
func _exec_statement(frame: VmFrame) -> StepResult:
	var node: ProgramNode = frame.node
	var def: BlockDefinition = _def_of(node)
	if def == null:
		return _internal(node, "unknown block at run time")
	var ex: Array = _exec_of(def)
	var kind: String = ex[0]
	var op: String = ex[1]
	match kind:
		"command":
			var g: StepResult = _counted_guard(node, false)
			if g != null:
				return g
			var count: int = 1
			var input_name: String = ex[2]
			if not input_name.is_empty():
				var res: Array = _resolve_input(node, def, input_name)
				if not res[0]:
					return res[1]
				count = res[1]
			var cg: StepResult = _counted_guard(node, true)
			if cg != null:
				return cg
			frame.kind = VmFrame.Kind.UNITS
			frame.command = StringName(String(ex[3]))
			var a: Variant = def.execution.get("args", {})
			frame.args = (a as Dictionary).duplicate(true) if typeof(a) == TYPE_DICTIONARY else {}
			frame.unit_count = count
			frame.unit_index = 0
			_steps += 1
			return _emit_unit(frame)
		"control":
			match op:
				"repeat_times":
					var res: Array = _resolve_input(node, def, "count")
					if not res[0]:
						return res[1]
					frame.kind = VmFrame.Kind.LOOP
					frame.loop_kind = VmFrame.LoopKind.TIMES
					frame.total = res[1]
					frame.iteration = 0
					frame.phase = 0
					return null
				"repeat_until":
					frame.kind = VmFrame.Kind.LOOP
					frame.loop_kind = VmFrame.LoopKind.UNTIL
					frame.phase = 0
					return null
				"repeat_forever":
					frame.kind = VmFrame.Kind.LOOP
					frame.loop_kind = VmFrame.LoopKind.FOREVER
					frame.phase = 0
					return null
				"if", "if_else":
					return _exec_if(frame, op == "if_else")
		"variable":
			return _exec_variable(frame, op)
		"function":
			if op == "call":
				return _exec_call(frame)
			return _internal(node, "function_define reached as a statement")
	return _internal(node, "block %s cannot run as a statement" % node.block_id)


func _exec_if(frame: VmFrame, has_else: bool) -> StepResult:
	var node: ProgramNode = frame.node
	var g: StepResult = _counted_guard(node, false)
	if g != null:
		return g
	var cond: Variant = _values.pop_back() if not _values.is_empty() else null
	if typeof(cond) != TYPE_BOOL:
		return _internal(node, "condition is not a boolean")
	_steps += 1
	_frames.pop_back()
	var branch: StringName = &"none"
	if cond:
		branch = &"then"
		_frames.append(VmFrame.list(node.then))
	elif has_else:
		branch = &"else"
		_frames.append(VmFrame.list(node.else_branch))
	var r: StepResult = _result(&"advanced", node, &"stmt", node.node_id)
	r.value = cond
	r.branch = branch
	r.call_stack = get_call_stack()
	return r


func _exec_variable(frame: VmFrame, op: String) -> StepResult:
	var node: ProgramNode = frame.node
	var g: StepResult = _counted_guard(node, false)
	if g != null:
		return g
	var vid: Variant = node.params.get("variable_id", null)
	if typeof(vid) != TYPE_STRING or not _vars.has(vid):
		return _internal(node, "unknown variable")
	var v: Variant = _values.pop_back() if not _values.is_empty() else null
	if typeof(v) != TYPE_INT:
		return _internal(node, "variable value is not an integer")
	var new_v: int = v
	if op == "change":
		new_v = int(_vars[vid]) + int(v)
	elif op != "set":
		return _internal(node, "unknown variable op %s" % op)
	if new_v < ExecutionLimits.INT_MIN or new_v > ExecutionLimits.INT_MAX:
		return _value_fault(node, new_v, ExecutionLimits.INT_MIN, ExecutionLimits.INT_MAX, "")
	_steps += 1
	_vars[vid] = new_v
	_frames.pop_back()
	var r: StepResult = _result(&"advanced", node, &"stmt", node.node_id)
	r.value = new_v
	r.call_stack = get_call_stack()
	return r


func _exec_call(frame: VmFrame) -> StepResult:
	var node: ProgramNode = frame.node
	var g: StepResult = _counted_guard(node, false)
	if g != null:
		return g
	var fid: Variant = node.params.get("function_id", null)
	if typeof(fid) != TYPE_STRING or not _functions.has(fid):
		return _internal(node, "call to an unknown function")
	if _call_depth + 1 > _limits.max_call_depth:                         # VM-F1
		var info: FailureInfo = FailureInfo.make(FailureCodes.CALL_DEPTH_LIMIT, node.node_id)
		info.details = "depth=%d" % _call_depth
		return _fault(info, "")
	_steps += 1
	_call_depth += 1
	_frames.pop_back()
	var call := VmFrame.new()
	call.kind = VmFrame.Kind.CALL
	call.function_id = fid
	_frames.append(call)
	var cs: PackedStringArray = _call_stack.duplicate()                # 새 배열(VM-P3)
	cs.append(String(fid))
	_call_stack = cs
	var def_node: ProgramNode = _functions[fid]
	_frames.append(VmFrame.list(def_node.body))
	var r: StepResult = _result(&"advanced", node, &"stmt", node.node_id)
	r.call_stack = get_call_stack()
	return r


## 단위 명령 1개 발행 — 세는 단계(호출자가 한도 확인·_steps 증가를 끝냈다)
func _emit_unit(frame: VmFrame) -> StepResult:
	frame.unit_index += 1
	_commands += 1
	_command_seq += 1
	var c := Command.new()
	c.seq = _command_seq
	c.command = frame.command
	c.args = frame.args.duplicate(true)
	c.node_id = frame.node.node_id
	c.unit_index = frame.unit_index
	c.unit_count = frame.unit_count
	c.call_stack = get_call_stack()
	_state = State.AWAITING_COMMAND
	var r: StepResult = _result(&"command", frame.node, &"unit", frame.node.node_id)
	r.command = c
	r.iteration = frame.unit_index
	r.iteration_total = frame.unit_count
	r.call_stack = c.call_stack
	return r


## 반복 머리 방문 — 세는 단계(§5.6). UNTIL은 조건 값이 이미 값 스택에 있다
func _loop_head(frame: VmFrame) -> StepResult:
	var node: ProgramNode = frame.node
	var g: StepResult = _counted_guard(node, false)
	if g != null:
		return g
	var enter: bool = true
	var value: Variant = null
	match frame.loop_kind:
		VmFrame.LoopKind.TIMES:
			enter = frame.iteration + 1 <= frame.total
		VmFrame.LoopKind.UNTIL:
			var cond: Variant = _values.pop_back() if not _values.is_empty() else null
			if typeof(cond) != TYPE_BOOL:
				return _internal(node, "until condition is not a boolean")
			value = cond
			enter = not cond
			frame.phase = 0
	if enter and frame.loop_kind != VmFrame.LoopKind.TIMES:
		var key: String = _state_key()                                    # VM-E1
		if _seen_keys.has(key):
			var info: FailureInfo = FailureInfo.make(FailureCodes.ENDLESS_LOOP, node.node_id)
			info.details = "repeated state at head %d" % (frame.iteration + 1)
			return _fault(info, "")
		_seen_keys[key] = true
	_steps += 1
	frame.iteration += 1
	var r: StepResult = _result(&"advanced", node, &"loop_head", node.node_id)
	r.value = value
	r.iteration = frame.iteration
	r.iteration_total = frame.total if frame.loop_kind == VmFrame.LoopKind.TIMES else -1
	if enter:
		r.branch = &"enter"
		_frames.append(VmFrame.list(node.body))
	else:
		r.branch = &"exit"
		_frames.pop_back()                                                # 머리 방문 때 LOOP가 맨 위
	r.call_stack = get_call_stack()
	return r


## 식 phase 1 — 세는 단계: 값 계산 → 값 스택(§5.5). 산술은 정수 범위 확인(VM-V4), 단락 평가 없음
func _eval_expr(frame: VmFrame) -> StepResult:
	var node: ProgramNode = frame.node
	var g: StepResult = _counted_guard(node, false)
	if g != null:
		return g
	var def: BlockDefinition = _def_of(node)
	if def == null:
		return _internal(node, "unknown expression block")
	var ex: Array = _exec_of(def)
	var kind: String = ex[0]
	var op: String = ex[1]
	var value: Variant = null
	var sense: SenseResult = null
	if kind == "sensor":
		sense = _world.sense(StringName(String(ex[4])))
		if sense == null:
			return _internal(node, "sense returned null")
		value = sense.value
	elif kind == "expression":
		match op:
			"literal":
				value = node.params.get("value", 0)
				if typeof(value) != TYPE_INT:
					return _internal(node, "literal is not an integer")
				if int(value) < ExecutionLimits.INT_MIN or int(value) > ExecutionLimits.INT_MAX:   # R-α A12 — 검증 안 거친 초안도
					return _value_fault(node, value, ExecutionLimits.INT_MIN, ExecutionLimits.INT_MAX, "")  # (VM-V5 넘침 없음의 전제)
			"variable":
				var vid: Variant = node.params.get("variable_id", null)
				if typeof(vid) != TYPE_STRING or not _vars.has(vid):
					return _internal(node, "unknown variable")
				value = _vars[vid]
			"add", "subtract", "multiply", "less", "equal", "greater":
				var rv: Variant = _values.pop_back() if not _values.is_empty() else null
				var lv: Variant = _values.pop_back() if not _values.is_empty() else null
				if typeof(lv) != TYPE_INT or typeof(rv) != TYPE_INT:
					return _internal(node, "number operands expected")
				var l: int = lv
				var rr: int = rv
				match op:
					"add":
						value = l + rr
					"subtract":
						value = l - rr
					"multiply":
						value = l * rr
					"less":
						value = l < rr
					"equal":
						value = l == rr
					"greater":
						value = l > rr
				if typeof(value) == TYPE_INT and (int(value) < ExecutionLimits.INT_MIN or int(value) > ExecutionLimits.INT_MAX):
					return _value_fault(node, value, ExecutionLimits.INT_MIN, ExecutionLimits.INT_MAX, "")
			"and", "or":
				var rb: Variant = _values.pop_back() if not _values.is_empty() else null
				var lb: Variant = _values.pop_back() if not _values.is_empty() else null
				if typeof(lb) != TYPE_BOOL or typeof(rb) != TYPE_BOOL:
					return _internal(node, "boolean operands expected")
				value = (lb and rb) if op == "and" else (lb or rb)
			"not":
				var ob: Variant = _values.pop_back() if not _values.is_empty() else null
				if typeof(ob) != TYPE_BOOL:
					return _internal(node, "boolean operand expected")
				value = not ob
			_:
				return _internal(node, "unknown expression op %s" % op)
	else:
		return _internal(node, "block %s cannot run as an expression" % node.block_id)
	var statement_id: String = _enclosing_statement()
	_steps += 1
	_frames.pop_back()
	_values.append(value)
	var r: StepResult = _result(&"advanced", node, &"expr", statement_id)
	r.value = value
	r.sense = sense
	r.call_stack = get_call_stack()
	return r


## 무한 반복 열쇠(VM-E1·E2): 프레임 서명 + 변수 표 + 값 스택 + 보드(world.state_key — tick mod L 포함)
func _state_key() -> String:
	var parts := PackedStringArray()
	for f: VmFrame in _frames:
		parts.append(f.signature())
	var vs := PackedStringArray()
	for k: Variant in _vars.keys():
		vs.append("%s=%d" % [k, _vars[k]])
	return "|".join(parts) + "#" + ",".join(vs) + "#" + str(_values) + "#" + _world.state_key()
