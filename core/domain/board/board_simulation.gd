class_name BoardSimulation
extends ProgramWorldPort
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] ProgramWorldPort 실구현(D-005, CODING_ENGINE §8).
## P1에서는 추상 메서드를 빈 값으로만 채운다 — 퍼즐 실행은 Phase 3.
## P3 단계 0: CODING_ENGINE §8.2 생성 함수 `from_stage` 시그니처를 더했다(구현 P3-B).


## 스테이지 정의(board·entities·actor·goals) + 메커닉 표 → 시뮬레이션. ok → value = BoardSimulation
static func from_stage(_stage: StageDefinition, _mechanics: MechanicRegistry) -> Result:
	return Result.failure_code(&"not_implemented", "BoardSimulation.from_stage is implemented in Phase 3")


func sense(_sensor: StringName) -> SenseResult:
	return null


func apply_command(_command: Command) -> CommandOutcome:
	return null


func evaluate_goals() -> Array[GoalStatus]:
	return []


func snapshot() -> BoardSnapshot:
	return null


func restore(_snapshot: BoardSnapshot) -> void:
	pass


func state_key() -> String:
	return ""
