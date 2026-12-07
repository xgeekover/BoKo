class_name ScriptedWorld
extends ProgramWorldPort
## [테스트 대역 — tests/support 전용 · P3 단계 0 API 스텁, 구현 = P3 단계 1(척추)] ProgramWorldPort 대역(CODING_ENGINE v0.4 §13.0):
## 감지 값 순서·명령 결과를 미리 정함, 호출 기록, 스냅숏 = 호출 수, state_key() = 호출 수 문자열,
## **evaluate_goals() 기본 = []**(목표 없음 → 프로그램 끝 = 성공) + 선택적 목표 대본(Queen D-056 C-12).
## 대본을 넣는 필드·메서드 이름은 정본에 없다 → PHASE3_NOTES_S CR-15.

var calls: Array[Dictionary] = []   # {"method": StringName, "args": Array} — FakeRig 관례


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
