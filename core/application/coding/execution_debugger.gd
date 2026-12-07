class_name ExecutionDebugger
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] 실행 순서 추적·실패 설명 모델(§3.2, CODING_ENGINE §9).
## P3 단계 0: CODING_ENGINE §9.6 공개 API 시그니처를 더했다 — 구현 P3-E. 문장을 만들지 않고 키 + 인수만 만든다(AR §5.7).
## 화면(BlockEditor·HUD·보드)은 이것을 읽기만 한다. 실행 세대가 바뀌면(새 실행·Reset) 기록을 비운다.

signal trace_appended(entry: TraceEntry)
signal step_info_changed(info: StepInfo)


func begin_run(_generation: int, _program: ProgramModel, _registry: BlockRegistry) -> void:
	pass


func on_step(_result: StepResult, _vm: ProgramInterpreter) -> void:
	pass


func on_outcome(_command: Command, _outcome: CommandOutcome, _world: ProgramWorldPort) -> void:
	pass


func get_trace() -> Array[TraceEntry]:
	return []


func is_trace_truncated() -> bool:
	return false


func get_step_info() -> StepInfo:
	return null


## 그 문장의 마지막 판단(§9.3 조건 설명 트리)
func get_condition_explanation(_statement_id: String) -> ConditionExplanation:
	return null


## node_id → {count, last_visible_index}
func get_block_run_counts() -> Dictionary:
	return {}


func get_path_cells() -> Array[Vector2i]:
	return []


## §10
func explain(_failure: FailureInfo) -> FailureExplanation:
	return null


func explain_validation(_issue: ValidationIssue) -> FailureExplanation:
	return null


func clear() -> void:
	pass
