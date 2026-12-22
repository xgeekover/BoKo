class_name ExecutionController
extends RefCounted
## Run·Step·Pause·Stop·Reset·Restart·Close·즉시 실행 상태 기계(ARCHITECTURE §5.11, CODING_ENGINE §6) — P3-E.
## 전이 = CE §6.2 표 그대로(EXPLORED 행·열 — D-056 C-3, 즉시 실행 실패 = 보통 실패 길 — D-057 IX-R6). 허용 안 된 호출은
## **무시 + 로그 1줄**(debug `ignored_call`). VM·디스패처·디버거·시계(ClockPort 하나 — LIM-T0)를 묶는다.
## 세대(EC-GEN): 실행 시작·stop·reset·close에서 +1(restart = reset + run = +2) — 어느 상태에서 불러도 그 호출의 몫만큼만 오른다
## (실행 중 reset = 정지(+1) 뒤 처음으로, close = 정지(+1) 뒤 닫기). 올릴 때마다 dispatcher.set_generation(g) → cancel(g − 1).
## 결과 확정(EC-END1): ENDING 진입 = 보고서 → 상태 ENDING → run_concluded(report) 1회 → present_outcome. ENDING을 떠나는
## 모든 길은 run_finished를 정확히 1회(EC-END2·3). 시간(LIM-T): tick() 시작의 경과는 250 ms로 자르고 완료 지점은 자르지 않으며,
## 누적 = Σ 경과 × 속도(1배속 환산). 일시정지 이유가 있으면(PAUSED·이유 있는 WAITING) 세지 않는다. 표현 감시(EC-W1·W2)도 같은 누적.
## P3-I 단계 6(Queen D-065): tick 안 시간 상한 frame_time_cap_ms(C6-4 — 단계 예산과 함께, 0 = 끔) · ENDING 감시(C6-3 — 결과 연출 완료가
## 안 오면 outcome_presentation_timeout) · 디버거의 표현 기준 상태는 표현이 끝났을 때만 갱신(C6-1 — 결과·경고는 디스패치 때) ·
## prepare가 디버거를 지운다(A2).

enum State { IDLE, RUNNING, STEPPING, PAUSED, WAITING_PRESENTATION, ENDING, SUCCEEDED, FAILED, STOPPED, CLOSED, EXPLORED }
signal state_changed(state: State)
signal node_entered(node_id: String, generation: int)
signal run_started(generation: int, started_by: StringName)
## ENDING 진입 즉시 1회 — 결과 확정(StageManager가 평가·보상·저장). 연출은 그 뒤(QD-12).
signal run_concluded(report: RunReport)
## 화면용 끝 알림 — 평가에 쓰지 않는다.
signal run_finished(report: RunReport)
## 즉시 실행이 모든 목표를 이룬 채 끝났을 때 1회 — "길을 찾았어!" 배너(CODING_ENGINE IX-R2). 성공이 아니다.
signal exploration_goals_reached(generation: int)

const LOG_CATEGORY: StringName = &"exec"
const FRAME_CLIP_MS: int = 250            # LIM-T2
const SPEED_MIN: float = 0.5              # LIM-T5
const SPEED_MAX: float = 3.0
const FOREVER_LIMIT_KEY: String = "core.fail.forever_limit"
const REPLAY: StringName = &"replay"       # (P6-ED — OD-15 c) 다시 보여 주기 started_by

## 선택 — 무시한 호출(debug)·늦은 콜백(debug)·seq 불일치·표현 시간 초과(warn) 로그. 생성자 계약(AR §5.11)을 바꾸지 않으려고
## 선택 필드로 둔다(CommandDispatcher.logger와 같은 방식 — 조립하는 쪽이 넣는다)
var logger: BokoLog = null
## (보조 — P3-G 단계 3, 결함 수정 N-G08) 실험 블록(availability.experimental) 검증 허용 = 디버그 빌드(ValidationContext.allow_experimental).
## 팔레트는 디버그 빌드에서 실험 블록을 보이는데(PaletteFlags.debug_build — CE §2.6) 실행 검증은 언제나 거부하던 엇갈림을 막는다.
## 세션(StageSession.attach_engine)이 넣는다 — 기본 false(릴리스와 같음, REG-T14)
var allow_experimental: bool = false

var _registry: BlockRegistry
var _dispatcher: CommandDispatcher
var _debugger: ExecutionDebugger
var _clock: ClockPort
var _validator: ProgramValidator
var _state: State = State.IDLE
var _generation: int = 0
# --- prepare가 정하는 세션 값 ---
var _program: ProgramModel = null
var _world: ProgramWorldPort = null
var _limits: ExecutionLimits = ExecutionLimits.core_defaults()
var _palette: PaletteSpec = null
var _options: RunOptions = RunOptions.new()
var _initial: BoardSnapshot = null
var _issues: Array[ValidationIssue] = []
var _prepared: bool = false
# --- 실행 하나 ---
var _vm: ProgramInterpreter = null
var _run_program: ProgramModel = null
var _run_generation: int = 0
var _started_by: StringName = &"run"
var _exploration: bool = false
var _used_run: bool = false
var _used_step: bool = false
var _restart_pending: bool = false
var _mode: State = State.RUNNING          # 진행 모드(RUNNING | STEPPING) — WAITING·PAUSED 뒤 돌아갈 곳
var _pause_reasons: Dictionary = {}       # StringName → true
var _pending_seq: int = -1                # EC-SEQ1 대기 seq
var _pending_command: Command = null
var _pending_outcome: CommandOutcome = null
var _noted_seq: int = -1
var _warnings: Array[FailureInfo] = []
var _last_statement_id: String = ""      # 마지막 보이는 단계(node_entered)의 문장 — goals_not_met의 "여기서 끝났어"(CE §10.3·EC-G2)
var _last_command_seq: int = -1          # 마지막으로 디스패치한 명령 seq(없으면 −1)
var _blocks_used: int = 0
var _last_report: RunReport = null
var _ending_success: bool = false
# --- 시간(LIM-T) ---
var _speed: float = 1.0
var _anchor_ms: int = 0
var _real_ms: int = 0
var _norm_ms: float = 0.0
var _watch_ms: int = 0


func _init(registry: BlockRegistry, dispatcher: CommandDispatcher, debugger: ExecutionDebugger, clock: ClockPort) -> void:
	_registry = registry
	_dispatcher = dispatcher
	_debugger = debugger if debugger != null else ExecutionDebugger.new()
	_clock = clock
	_validator = ProgramValidator.new(registry)
	if _dispatcher != null:
		_dispatcher.command_completed.connect(_on_command_completed)
		_dispatcher.outcome_presented.connect(_on_outcome_presented)


## 세션 준비: 보드를 처음 상태로(restore + sync_to) + **디버거 지움**(IDLE 불변식 — R-α A2: 지난 실행의 발자국·실행 번호·목표 진행이
## 남지 않는다, 목표 진행 = 처음 보드 값 — C6-1) + 검증. 오류가 있으면 run·step이 실행하지 않는다.
## 처음 상태 = 이 world로 처음 prepare할 때의 스냅숏(다른 world가 오면 새로 잡는다).
func prepare(program: ProgramModel, world: ProgramWorldPort, limits: ExecutionLimits, palette: PaletteSpec,
		options: RunOptions = null) -> Array[ValidationIssue]:
	if not [State.IDLE, State.SUCCEEDED, State.FAILED, State.STOPPED, State.EXPLORED].has(_state):
		_ignored("prepare", "run_in_progress")
		return []
	if program == null or world == null:
		_ignored("prepare", "missing_program_or_world")
		return []
	if world != _world or _initial == null:
		_world = world
		_initial = world.snapshot()
	_program = program.duplicate_deep()
	_limits = limits if limits != null else ExecutionLimits.core_defaults()
	_palette = palette
	_options = options if options != null else RunOptions.new()
	_world.restore(_initial)
	_dispatcher.sync_to(_initial)
	_debugger.bind_world(_world)
	_debugger.clear()                                            # A2 — reset(_restore_initial)과 같은 IDLE 불변식
	_issues = _validate(_program, false)
	_prepared = true
	_set_state(State.IDLE)
	return _issues.duplicate()


func run() -> void:
	match _state:
		State.IDLE:
			if not _ready_to_run():
				_ignored("run", "not_prepared_or_invalid")
				return
			_start_run(&"restart" if _restart_pending else &"run", State.RUNNING, _program, false)
		State.STEPPING:
			_used_run = true
			_mode = State.RUNNING
			_set_state(State.RUNNING)
		State.PAUSED:
			_used_run = true
			_mode = State.RUNNING
			_pause_reasons.erase(&"user")
			if _pause_reasons.is_empty():
				_anchor()
				_set_state(State.RUNNING)
			else:                                                # A8 — 다른 이유(menu·focus)가 남아 멈춘 채(REQ-EXEC-004 무시 + 로그)
				_ignored("run", "other_pause_reasons")
		State.WAITING_PRESENTATION:
			_used_run = true                                     # 완료 뒤 RUNNING으로 표시
			_mode = State.RUNNING
			_pause_reasons.erase(&"user")
		State.SUCCEEDED, State.FAILED, State.STOPPED, State.EXPLORED:
			_ignored("run", "run_without_prepare")
		_:
			_ignored("run")


func step() -> void:
	match _state:
		State.IDLE:
			if not _ready_to_run():
				_ignored("step", "not_prepared_or_invalid")
				return
			_start_run(&"restart" if _restart_pending else &"step", State.STEPPING, _program, false)
		State.RUNNING:
			_used_step = true
			_mode = State.STEPPING
			_set_state(State.STEPPING)
		State.PAUSED:
			_used_step = true
			_mode = State.STEPPING
			_pause_reasons.erase(&"user")
			if _pause_reasons.is_empty():
				_anchor()
				_set_state(State.STEPPING)
			else:                                                # A8
				_ignored("step", "other_pause_reasons")
		State.WAITING_PRESENTATION:
			_used_step = true                                    # 완료 뒤 PAUSED로 표시
			_mode = State.STEPPING
		State.SUCCEEDED, State.FAILED, State.STOPPED, State.EXPLORED:
			_ignored("step", "run_without_prepare")
		_:
			_ignored("step")


## 이유 집합 {user, menu, focus} — 이유가 모두 없어질 때만 이어 간다. WAITING 중이면 완료 뒤 PAUSED로 표시 + 감시 멈춤(EC-W2)
func pause(reason: StringName = &"user") -> void:
	match _state:
		State.RUNNING, State.STEPPING:
			_mode = _state
			_pause_reasons[reason] = true
			_set_state(State.PAUSED)
		State.WAITING_PRESENTATION, State.PAUSED:
			_pause_reasons[reason] = true
		_:
			_ignored("pause")


func resume(reason: StringName = &"user") -> void:
	match _state:
		State.PAUSED:
			if not _pause_reasons.erase(reason):                 # A8 — 없는 이유
				_ignored("resume", "reason_not_set")
				return
			if _pause_reasons.is_empty():
				_anchor()                                        # 시간 기준 다시 잡기(LIM-T3)
				_set_state(_mode)
		State.WAITING_PRESENTATION:
			if not _pause_reasons.erase(reason):                 # A8
				_ignored("resume", "reason_not_set")
				return
			if _pause_reasons.is_empty():
				_watch_ms = 0                                    # 감시를 0부터 다시 건다(EC-W2)
				_anchor()
		_:
			_ignored("resume")


func stop() -> void:
	match _state:
		State.RUNNING, State.STEPPING, State.WAITING_PRESENTATION, State.PAUSED:
			_halt()
		State.ENDING:
			var final_state: State = _skip_outcome()             # 연출 건너뛰기 — 결과 유지(EC-END2)
			_set_state(final_state)
			run_finished.emit(_last_report)
		_:
			_ignored("stop")


func reset() -> void:
	match _state:
		State.CLOSED:
			_ignored("reset")
			return
		State.RUNNING, State.STEPPING, State.WAITING_PRESENTATION, State.PAUSED:
			_halt()                                              # 세대 +1(이 호출의 몫)
		State.ENDING:
			_skip_outcome()
			run_finished.emit(_last_report)                      # reset 전에(EC-END2)
			_bump_generation()
		_:
			_bump_generation()
	_restore_initial()


func restart() -> void:
	if _state == State.CLOSED:
		_ignored("restart")
		return
	_restart_pending = true
	reset()
	run()
	_restart_pending = false


## 즉시 실행(CODING_ENGINE §11) — 검증 오류면 실행하지 않고 그 목록을 돌려준다. 보드·틱을 되돌리지 않는다. 전이 = CE §6.2
func instant_run(program: ProgramModel) -> Array[ValidationIssue]:
	match _state:
		State.IDLE, State.STOPPED, State.EXPLORED:
			pass
		State.SUCCEEDED, State.FAILED:
			reset()                                              # 떨어진 보코에서 이어 가지 않게(IX-R1)
		State.CLOSED:
			_ignored("instant_run")
			return []
		_:
			_ignored("instant_run", "run_in_progress")
			return []
	if program == null or _world == null:
		_ignored("instant_run", "missing_program_or_world")
		return []
	var prog: ProgramModel = program.duplicate_deep()
	var issues: Array[ValidationIssue] = _validate(prog, true)
	if _has_errors(issues):
		return issues
	_start_run(&"instant", State.RUNNING, prog, true)
	return issues


## (P6-ED — OD-15 c "다시 보여 주기") 즉시 실행의 **평가 없는 길**(exploration)로 지금 프로그램을 **처음 보드에서** 다시 움직인다.
## 즉시 실행과 다른 점: 언제나 처음 보드로 되돌린 뒤(reset — 세대 +1) · 검증 = 보통 실행과 같음(max_blocks 포함) · started_by = REPLAY.
## 같은 점: run_started 없음(runs_total·시도 안 셈 — ST-2) · 목표 충족 끝 = EXPLORED + exploration_goals_reached + run_finished(run_concluded·평가·보상 없음 —
## IX-4) · 실패 끝 = run_concluded(exploration — StageEvaluator가 null을 돌려 평가 없음, StageSession이 시도를 안 셈) 뒤 보통 실패 연출.
## 허용: IDLE · STOPPED · EXPLORED · SUCCEEDED · FAILED(실행·연출 중 · CLOSED = 무시 + 로그). 검증 오류면 실행하지 않고 그 목록
func replay(program: ProgramModel) -> Array[ValidationIssue]:
	match _state:
		State.IDLE, State.STOPPED, State.EXPLORED, State.SUCCEEDED, State.FAILED:
			pass
		State.CLOSED:
			_ignored("replay")
			return []
		_:
			_ignored("replay", "run_in_progress")
			return []
	if program == null or _world == null:
		_ignored("replay", "missing_program_or_world")
		return []
	var prog: ProgramModel = program.duplicate_deep()
	var issues: Array[ValidationIssue] = _validate(prog, false)
	if _has_errors(issues):
		return issues
	reset()                                                      # 처음 보드에서(끝난 자리에서 이어 가지 않게)
	_start_run(REPLAY, State.RUNNING, prog, true)
	return issues


func close() -> void:
	match _state:
		State.CLOSED:
			_ignored("close")
			return
		State.RUNNING, State.STEPPING, State.WAITING_PRESENTATION, State.PAUSED:
			_halt()                                              # stop 보고서 1개(세대 +1 = 이 호출의 몫)
		State.ENDING:
			_skip_outcome()
			run_finished.emit(_last_report)                      # CLOSED 전에(EC-END2)
			_bump_generation()
		_:
			_bump_generation()
	_vm = null
	_set_state(State.CLOSED)


## 퍼즐 씬 _process가 매 프레임 부른다. delta는 시간 판정에 쓰지 않는다(LIM-T0 — 시간원 = ClockPort 하나)
func tick(_delta: float) -> void:
	if _state == State.ENDING:
		_tick_ending()
		return
	if _state != State.RUNNING and _state != State.STEPPING and _state != State.WAITING_PRESENTATION:
		return
	var now: int = _clock.now_msec()
	var dt: int = clampi(now - _anchor_ms, 0, FRAME_CLIP_MS)
	_anchor_ms = now
	var counting: bool = _state != State.WAITING_PRESENTATION or _pause_reasons.is_empty()
	if counting:
		_accumulate(dt)
	if _norm_ms > float(_limits.max_run_ms):
		if _state == State.WAITING_PRESENTATION:
			_settle_pending_presentation()                       # A7 — 결과 연출 전에 진행 중 명령 표현을 멈추고 보드를 맞춘다
		_fail_time_limit()
		return
	if _state == State.WAITING_PRESENTATION:
		if _pause_reasons.is_empty():
			_watch_ms += dt
			var threshold: float = max(float(ExecutionLimits.WATCHDOG_MIN_MS), ExecutionLimits.WATCHDOG_MIN_MS / _speed)
			if float(_watch_ms) > threshold:
				_on_watchdog()
		return
	var budget: int = _limits.frame_step_budget
	var cap_ms: float = _limits.frame_time_cap_ms                    # C6-4 — 0 = 끔(CE §6.7)
	var t0: int = _clock.now_msec() if cap_ms > 0.0 else 0
	while budget > 0 and (_state == State.RUNNING or _state == State.STEPPING):
		if cap_ms > 0.0 and float(_clock.now_msec() - t0) >= cap_ms:
			break                                                    # tick 안 시간 상한(이상 — 1 ms 해상도) — 다음 프레임에 이어 간다(DET-4)
		budget -= 1
		var r: StepResult = _vm.step()
		_debugger.on_step(r, _vm)
		match r.kind:
			&"advanced":
				if r.visible:
					_last_statement_id = r.statement_id
					node_entered.emit(r.statement_id, _generation)
				if r.phase == &"loop_head" and _is_forever(r.node_id) and _check_goals():
					break
				if _state == State.STEPPING and r.visible:
					_pause_reasons[&"user"] = true
					_mode = State.STEPPING
					_set_state(State.PAUSED)
					break
			&"command":
				_last_statement_id = r.statement_id
				node_entered.emit(r.statement_id, _generation)
				_dispatch(r.command)
			&"finished":
				_on_vm_finished()
				break
			&"faulted":
				_conclude(&"failed", r.failure, false)
				break
			_:
				break


func get_generation() -> int:
	return _generation


func get_state() -> State:
	return _state


func get_last_report() -> RunReport:
	return _last_report


func is_editing_locked() -> bool:
	return [State.RUNNING, State.STEPPING, State.WAITING_PRESENTATION, State.PAUSED, State.ENDING].has(_state)


## (P8-E — UI_UX_SPEC §6.4) 멈춰 있는 동안(PAUSED) 다음에 실행할 문장 node_id. 그 밖 상태 · 프로그램 끝 · 확실하지 않으면 "".
## VM을 읽기만 한다(ProgramInterpreter.peek_next_statement_id — 부작용 0)
func get_next_statement_id() -> String:
	return _vm.peek_next_statement_id() if _state == State.PAUSED and _vm != null else ""


## 0.5~3.0으로 잘라 디스패처에 전달(다음 트윈부터 — LIM-T5). 시간 누적·감시 문턱에도 쓴다
func set_speed(multiplier: float) -> void:
	_speed = clamp(multiplier, SPEED_MIN, SPEED_MAX)
	_dispatcher.set_speed(_speed)


## (보조 — P3-E) 지금 실행의 1배속 환산 누적 시간(ms, LIM-T4 — max_run_ms와 비교하는 값). 진단·시험용
func get_normalized_run_ms() -> float:
	return _norm_ms


# =====================================================================================
# 내부
# =====================================================================================
func _ready_to_run() -> bool:
	return _prepared and _program != null and _world != null and not _has_errors(_issues)


static func _has_errors(issues: Array[ValidationIssue]) -> bool:
	for i: ValidationIssue in issues:
		if i != null and i.severity == &"error":
			return true
	return false


## 검증 — 스테이지 팔레트·한도. 즉시 실행은 max_blocks를 적용하지 않는다(IX-2 — 블록 1개)
func _validate(program: ProgramModel, instant: bool) -> Array[ValidationIssue]:
	var ctx := ValidationContext.new()
	ctx.limits = _limits
	ctx.palette = _palette
	ctx.allow_experimental = allow_experimental
	if instant and _palette != null and _palette.max_blocks != null:
		var p := PaletteSpec.new()
		p.blocks = _palette.blocks.duplicate()
		p.block_limits = _palette.block_limits.duplicate()
		p.max_functions = _palette.max_functions
		p.max_variables = _palette.max_variables
		p.preset_variables = _palette.preset_variables.duplicate()
		p.input_limits = _palette.input_limits.duplicate(true)
		p.max_blocks = null
		ctx.palette = p
	return _validator.validate(program, ctx)


func _start_run(started_by: StringName, mode: State, program: ProgramModel, exploration: bool) -> void:
	_restart_pending = false
	_bump_generation()
	_run_generation = _generation
	_started_by = started_by
	_exploration = exploration
	_used_run = mode == State.RUNNING
	_used_step = mode == State.STEPPING
	_mode = mode
	_warnings.clear()
	_pause_reasons.clear()
	_pending_seq = -1
	_pending_command = null
	_pending_outcome = null
	_noted_seq = -1
	_last_statement_id = ""
	_last_command_seq = -1
	_real_ms = 0
	_norm_ms = 0.0
	_watch_ms = 0
	_last_report = null
	_run_program = program
	_blocks_used = program.count_blocks(_registry)
	_debugger.begin_run(_generation, program, _registry, exploration)   # 해 보기면 목표 진행을 갱신하지 않는다(C6-1)
	_debugger.bind_world(_world)
	_vm = ProgramInterpreter.new(_registry)
	if _palette != null:
		_vm.set_input_limits(_palette.input_limits)
	var started: Result = _vm.start(program, _world, _limits)
	_anchor()
	_set_state(mode)
	if not exploration:
		run_started.emit(_generation, started_by)            # 즉시 실행은 runs_total에 세지 않는다(CE §12.3)
	if not started.ok:
		var f: FailureInfo = FailureInfo.make(FailureCodes.INTERNAL_ERROR)
		f.details = started.error.message if started.error != null else "vm start failed"
		_conclude(&"failed", f, false)


## 정지(§6.3): 보고서(stopped) → 세대 +1·cancel(이전) → sync_to(지금 스냅숏) → VM 버림 → STOPPED → run_finished.
## 표현 중이던 명령은 sync_to로 그 결과 자리가 보이므로 디버거에는 "표현됨"으로 넘긴다(C6-1 — 표현 기준 = 지금 보드)
func _halt() -> void:
	if _pending_command != null:
		_debugger.on_outcome(_pending_command, _pending_outcome, _world)
	var report: RunReport = _build_report(&"stopped", null)
	_last_report = report
	_bump_generation()
	if _world != null:
		_dispatcher.sync_to(_world.snapshot())
	_vm = null
	_pending_seq = -1
	_pending_command = null
	_pending_outcome = null
	_pause_reasons.clear()
	_set_state(State.STOPPED)
	run_finished.emit(report)


## ENDING 연출 끊기: cancel(g) + sync_to(final_snapshot). 결과·세대 그대로 — 끝 상태를 돌려준다
func _skip_outcome() -> State:
	_dispatcher.cancel(_generation)
	if _last_report != null and _last_report.final_snapshot != null:
		_dispatcher.sync_to(_last_report.final_snapshot)
	_vm = null
	return State.SUCCEEDED if _ending_success else State.FAILED


func _restore_initial() -> void:
	_vm = null
	_pending_seq = -1
	_pending_command = null
	_pending_outcome = null
	_pause_reasons.clear()
	if _world != null and _initial != null:
		_world.restore(_initial)
		_dispatcher.sync_to(_initial)
	_debugger.clear()
	_set_state(State.IDLE)


func _bump_generation() -> void:
	_generation += 1
	_dispatcher.set_generation(_generation)
	_dispatcher.cancel(_generation - 1)


func _set_state(s: State) -> void:
	if s == _state:
		return
	_state = s
	state_changed.emit(s)


func _anchor() -> void:
	_anchor_ms = _clock.now_msec()


func _accumulate(dt: int) -> void:
	_real_ms += dt
	_norm_ms += float(dt) * _speed


## VM 명령 → 상태 WAITING 먼저 → 디스패치(InstantPresenter면 같은 호출 안에서 완료되어 상태가 이미 돌아와 있다 — 재귀 아님)
func _dispatch(command: Command) -> void:
	command.generation = _generation
	_last_command_seq = command.seq
	_pending_seq = command.seq
	_pending_command = command
	_pending_outcome = null
	_watch_ms = 0
	_set_state(State.WAITING_PRESENTATION)
	var outcome: CommandOutcome = _dispatcher.dispatch(command, _world)
	if _pending_seq == command.seq:
		_pending_outcome = outcome                               # 아직 대기 중 — 감시 시간 초과 때 이 결과로 완료(EC-W1)
	_note_outcome(command, outcome)


## 명령 결과 기록(경고·디버거의 결과 몫) — 디스패치가 돌려준 때와 완료 통지 중 먼저 오는 쪽에서 한 번(표현 중 stop해도 보고서에 남는다).
## 디버거에는 결과만 먼저 넘긴다(presented = false — 경고 말풍선·방금 일어난 일이 연출과 함께). **표현 기준 상태**(목표 진행·박자·보코 —
## C6-1)는 표현이 끝났을 때의 on_outcome(presented = true)만 바꾼다: 완료 통지 · 감시 시간 초과(EC-W1) · 정지(_halt) · 표현 대기 중
## 시간 한도(A7) — 뒤의 셋은 sync_to로 보드를 시뮬레이션 자리로 맞춘 뒤
func _note_outcome(command: Command, outcome: CommandOutcome) -> void:
	if command == null or _noted_seq == command.seq:
		return
	_noted_seq = command.seq
	if outcome != null and outcome.warning != null:
		_warnings.append(outcome.warning)
	_debugger.on_outcome(command, outcome, _world, false)


func _on_command_completed(generation: int, command_seq: int, outcome: CommandOutcome) -> void:
	if generation != _generation:                                # EC-GEN3·4 — 오류 아님
		_log(BokoLog.Level.DEBUG, "late_callback_dropped", {"g": generation, "seq": command_seq})
		return
	if _state != State.WAITING_PRESENTATION or command_seq != _pending_seq:     # EC-SEQ1
		_log(BokoLog.Level.WARN, "completion_seq_mismatch", {"g": generation, "seq": command_seq, "pending": _pending_seq})
		return
	var command: Command = _pending_command
	_pending_seq = -1
	_pending_command = null
	_pending_outcome = null
	var now: int = _clock.now_msec()                             # LIM-T7 ② — 자르지 않은 경과
	var dt: int = maxi(0, now - _anchor_ms)
	_anchor_ms = now
	if _pause_reasons.is_empty():
		_accumulate(dt)
	_note_outcome(command, outcome)
	_debugger.on_outcome(command, outcome, _world)               # 표현 완료(C6-1)
	if _norm_ms > float(_limits.max_run_ms):
		_fail_time_limit()
		return
	_vm.resume(outcome)
	if _vm.get_state() == ProgramInterpreter.State.FAULTED:     # EC-G3 — 실패한 명령에서는 목표 확인 없음
		_conclude(&"failed", _vm.step().failure, false)
		return
	if (_vm.is_inside_forever() or _options.goal_evaluate == &"on_goals_met") and _check_goals():
		return
	if _mode == State.STEPPING:                                  # 명령 단계 = 보이는 단계 — 표현이 끝난 뒤 PAUSED.
		_pause_reasons[&"user"] = true                           # 다른 이유(focus·menu)가 있어도 user를 넣는다(R-α A1 — 이유가 풀려도
	if not _pause_reasons.is_empty():                            # 누르지 않은 한 단계를 더 가지 않게)
		_set_state(State.PAUSED)
	else:
		_set_state(State.RUNNING)


## EC-W1: 감시 시간 초과 — 경고 로그 → sync_to(지금 스냅숏) → 저장해 둔 결과로 완료 처리
func _on_watchdog() -> void:
	_log(BokoLog.Level.WARN, "presentation_timeout", {"g": _generation, "seq": _pending_seq})
	_dispatcher.sync_to(_world.snapshot())
	_on_command_completed(_generation, _pending_seq, _pending_outcome)


## R-α A7: 명령 표현을 기다리는 중에 시간 한도로 끝낼 때 — 결과 연출 전에 진행 중 표현을 멈추고 보드를 시뮬레이션 자리로(sync_to —
## 완료 신호 없이 멈추고 즉시 배치, EC-W1과 같은 길) · 대기를 비우고 디버거에 "표현됨"으로 넘긴다. 같은 세대 cancel(g)는 쓰지 않는다 —
## 어댑터가 g 이하의 뒤이은 present_outcome(g)까지 버려 ENDING에 머물게 된다(메모 N-I)
func _settle_pending_presentation() -> void:
	if _pending_command == null:
		return
	var command: Command = _pending_command
	var outcome: CommandOutcome = _pending_outcome
	_pending_seq = -1
	_pending_command = null
	_pending_outcome = null
	if _world != null:
		_dispatcher.sync_to(_world.snapshot())
	_note_outcome(command, outcome)
	_debugger.on_outcome(command, outcome, _world)


func _on_outcome_presented(generation: int) -> void:
	if generation != _generation or _state != State.ENDING:
		_log(BokoLog.Level.DEBUG, "late_callback_dropped", {"g": generation, "seq": -1})
		return
	_set_state(State.SUCCEEDED if _ending_success else State.FAILED)
	run_finished.emit(_last_report)


## C6-3 ENDING 감시(R-β B12): 결과 연출 완료 신호를 EC-W1과 같은 감시 시간(잘린 dt 누적, 일시정지 이유가 있으면 세지 않음 — 시간 한도는
## 세지 않는다, LIM-T3) 동안 기다리고, 넘으면 경고 로그 outcome_presentation_timeout → outcome_presented(g)와 같은 처리
func _tick_ending() -> void:
	var now: int = _clock.now_msec()
	var dt: int = clampi(now - _anchor_ms, 0, FRAME_CLIP_MS)
	_anchor_ms = now
	if not _pause_reasons.is_empty():
		return
	_watch_ms += dt
	var threshold: float = max(float(ExecutionLimits.WATCHDOG_MIN_MS), ExecutionLimits.WATCHDOG_MIN_MS / _speed)
	if float(_watch_ms) > threshold:
		_log(BokoLog.Level.WARN, "outcome_presentation_timeout", {"g": _generation, "seq": -1})
		_on_outcome_presented(_generation)


func _is_forever(node_id: String) -> bool:
	var n: ProgramNode = _run_program.find_node(node_id) if _run_program != null else null
	return n != null and n.block_id == &"repeat_forever"


## EC-G1 중간 목표 확인: 목표가 있고 모두 충족이면 끝(goals_met) — true
func _check_goals() -> bool:
	var goals: Array[GoalStatus] = _world.evaluate_goals()
	if not _all_met(goals, false):
		return false
	if _exploration:
		_finish_exploration(&"goals_met", goals)
	else:
		_conclude(&"goals_met", null, true)
	return true


static func _all_met(goals: Array[GoalStatus], allow_empty: bool) -> bool:
	if goals.is_empty():
		return allow_empty
	for g: GoalStatus in goals:
		if g == null or not g.satisfied:
			return false
	return true


## EC-G2: 프로그램 끝 — 목표 모두 충족(목표 없음 포함 — C-12) = 성공, 아니면 goals_not_met.
## FailureInfo는 StageEvaluator.goals_not_met_failure(P3-B — 첫 미달 목표의 변형 키·인수·끝 칸)가 만들고, 그 함수가 비워 둔
## "어느 블록·몇 번째 명령"을 여기서 채운다: node_id = 마지막 보이는 단계의 문장(CE §10.3 "마지막 블록 옆 '여기서 끝났어'"),
## command_seq = 마지막 명령(없으면 −1). (P3-E의 임시 대체 경로는 P3-G 단계 3에서 걷어 냈다.)
func _on_vm_finished() -> void:
	var goals: Array[GoalStatus] = _world.evaluate_goals()
	if _exploration:
		_finish_exploration(&"finished", goals)
		return
	if _all_met(goals, true):
		_conclude(&"finished", null, true)
		return
	var f: FailureInfo = StageEvaluator.goals_not_met_failure(goals, _world.snapshot())
	if f == null:                                                # 미달인데 null = 목표 목록에 null 칸(방어) — 코드만
		f = FailureInfo.make(FailureCodes.GOALS_NOT_MET)
	f.node_id = _last_statement_id
	f.command_seq = _last_command_seq
	_conclude(&"finished", f, false)


## 결과 확정(EC-END1): 보고서 → ENDING → run_concluded 1회 → present_outcome
func _conclude(ended_by: StringName, failure: FailureInfo, success: bool) -> void:
	var report: RunReport = _build_report(ended_by, failure)
	_last_report = report
	_ending_success = success
	_pending_seq = -1
	_pending_command = null
	_pending_outcome = null
	_pause_reasons.clear()                                       # 끝난 실행의 이유 — ENDING에서는 pause·resume이 무시라 남으면 감시가 못 센다
	_watch_ms = 0                                                # C6-3 ENDING 감시를 0부터
	_anchor()
	var g: int = _generation
	_set_state(State.ENDING)
	run_concluded.emit(report)
	if _state != State.ENDING or _generation != g:               # 구독자가 같은 호출 안에서 떠났다(stop·close 등)
		return
	_dispatcher.present_outcome(success, failure, g)


## 즉시 실행이 실패 없이 끝남: 보고서(exploration) → EXPLORED → (모든 목표) 배너 → run_finished. run_concluded·연출 없음(IX-4)
func _finish_exploration(ended_by: StringName, goals: Array[GoalStatus]) -> void:
	var report: RunReport = _build_report(ended_by, null)
	_last_report = report
	_vm = null
	_set_state(State.EXPLORED)
	if _all_met(goals, false):
		exploration_goals_reached.emit(_generation)
	run_finished.emit(report)


func _fail_time_limit() -> void:
	var node_id: String = _vm.get_innermost_loop_id() if _vm != null else ""
	var f: FailureInfo = FailureInfo.make(FailureCodes.TIME_LIMIT, node_id)
	if _vm != null and _vm.is_inside_forever():
		f.message_key = FOREVER_LIMIT_KEY
	f.details = "normalized_ms=%d limit=%d" % [roundi(_norm_ms), _limits.max_run_ms]
	_conclude(&"failed", f, false)


func _build_report(ended_by: StringName, failure: FailureInfo) -> RunReport:
	var rep := RunReport.new()
	rep.generation = _run_generation
	rep.ended_by = ended_by
	rep.failure = failure
	rep.warnings = _warnings.duplicate()
	rep.blocks_used = _blocks_used
	if _vm != null:
		rep.commands_executed = _vm.get_commands_executed()
		rep.steps_executed = _vm.get_steps_executed()
	rep.trace = _debugger.get_trace()
	rep.trace_truncated = _debugger.is_trace_truncated()
	if _world != null:
		for g: GoalStatus in _world.evaluate_goals():
			if g != null:
				rep.goal_status.append(g.to_dict())
		rep.final_snapshot = _world.snapshot()
	rep.duration_ms = _real_ms
	rep.mode = &"mixed" if (_used_run and _used_step) else (&"step" if _used_step else &"run")
	rep.started_by = _started_by
	rep.exploration = _exploration
	return rep


func _ignored(call_name: String, reason: String = "") -> void:
	_log(BokoLog.Level.DEBUG, "ignored_call", {"call": call_name, "state": State.keys()[_state], "reason": reason})


func _log(level: BokoLog.Level, code: String, data: Dictionary) -> void:
	if logger == null:
		return
	var d: Dictionary = data.duplicate()
	d["code"] = StringName(code)
	match level:
		BokoLog.Level.DEBUG:
			logger.debug(LOG_CATEGORY, code, d)
		BokoLog.Level.WARN:
			logger.warn(LOG_CATEGORY, code, d)
		_:
			logger.info(LOG_CATEGORY, code, d)
