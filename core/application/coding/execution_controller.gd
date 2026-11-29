class_name ExecutionController
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] Run·Step·Pause·Stop·Reset·Restart·Close 상태 기계(§5.11, CODING_ENGINE §6).
enum State { IDLE, RUNNING, STEPPING, PAUSED, WAITING_PRESENTATION, ENDING, SUCCEEDED, FAILED, STOPPED, CLOSED }
signal state_changed(state: State)
signal node_entered(node_id: String, generation: int)
signal run_started(generation: int, started_by: StringName)
## ENDING 진입 즉시 1회 — 결과 확정(StageManager가 평가·보상·저장). 연출은 그 뒤(QD-12).
signal run_concluded(report: RunReport)
## 화면용 끝 알림 — 평가에 쓰지 않는다.
signal run_finished(report: RunReport)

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
