class_name ProgramInterpreter
extends RefCounted
## [P3 단계 0 스텁 — 구현 P3-E] 명시적 스택 VM(ARCHITECTURE §5.11, CODING_ENGINE §5, D-007). 감지는 ProgramWorldPort.sense(),
## 명령은 StepResult로 내보내기만 한다.

enum State { READY, RUNNING, AWAITING_COMMAND, FINISHED, FAULTED }

var _registry: BlockRegistry


func _init(registry: BlockRegistry) -> void:
	_registry = registry


## program은 실행 전용 복사본. 검증은 이미 통과했다고 가정하지 않고 최소 구조 확인 후 시작.
func start(_program: ProgramModel, _world: ProgramWorldPort, _limits: ExecutionLimits) -> Result:
	return Result.failure_code(&"not_implemented", "ProgramInterpreter.start is implemented in Phase 3")


## VM 1단계(노드 1개 평가). AWAITING_COMMAND 상태에서는 아무것도 하지 않고 kind=&"waiting".
func step() -> StepResult:
	return null


## 직전 StepResult.command의 결과를 받고 RUNNING으로(outcome.status == &"failed"면 FAULTED).
func resume(_outcome: CommandOutcome) -> void:
	pass


func get_state() -> State:
	return State.READY


func get_current_node_id() -> String:
	return ""


## 강조할 문장 블록(식이면 그 식을 품은 문장) — CODING_ENGINE §6.5
func get_current_statement_id() -> String:
	return ""


## 스택에 repeat_forever 프레임이 있는가(중간 목표 확인용)
func is_inside_forever() -> bool:
	return false


## variable_id → int (한 단계 정보 — REQ-BLOCK-020)
func get_variables() -> Dictionary:
	return {}


## ["main", "f1"]
func get_call_stack() -> PackedStringArray:
	return PackedStringArray()


func get_steps_executed() -> int:
	return 0


func get_commands_executed() -> int:
	return 0
