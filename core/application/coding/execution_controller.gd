class_name ExecutionController
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] Run·Step·Pause·Stop·Reset·Restart·Close 상태 기계(§5.11, CODING_ENGINE §6).
## P3 단계 0: 즉시 실행 추가분(ARCHITECTURE v0.9.5 §5.11 — Queen D-056 C-3) — EXPLORED(맨 뒤, 기존 순번 불변)·
## exploration_goals_reached·instant_run. 구현 P3-E.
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

var _registry: BlockRegistry
var _dispatcher: CommandDispatcher
var _debugger: ExecutionDebugger
var _clock: ClockPort


func _init(registry: BlockRegistry, dispatcher: CommandDispatcher, debugger: ExecutionDebugger, clock: ClockPort) -> void:
	_registry = registry
	_dispatcher = dispatcher
	_debugger = debugger
	_clock = clock


func prepare(_program: ProgramModel, _world: ProgramWorldPort, _limits: ExecutionLimits, _palette: PaletteSpec,
		_options: RunOptions = null) -> Array[ValidationIssue]:
	return []


func run() -> void:
	pass


func step() -> void:
	pass


func pause(_reason: StringName = &"user") -> void:
	pass


func resume(_reason: StringName = &"user") -> void:
	pass


func stop() -> void:
	pass


func reset() -> void:
	pass


func restart() -> void:
	pass


## 즉시 실행(CODING_ENGINE §11) — 검증 오류면 실행하지 않고 그 목록을 돌려준다. 보드·틱을 되돌리지 않는다. 전이 = CE §6.2
func instant_run(_program: ProgramModel) -> Array[ValidationIssue]:
	return []


func close() -> void:
	pass


func tick(_delta: float) -> void:
	pass


func get_generation() -> int:
	return 0


func get_state() -> State:
	return State.IDLE


func get_last_report() -> RunReport:
	return null


func is_editing_locked() -> bool:
	return false


func set_speed(_multiplier: float) -> void:
	pass
