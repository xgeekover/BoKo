class_name ProgramBuilder
extends RefCounted
## [테스트 도우미 — tests/support 전용 · P3 단계 0 API 스텁, 구현 = P3 단계 1(척추)] AST 빌더(CODING_ENGINE §13.0 —
## `P.main([P.move(2), P.repeat(3, [P.move(1)])])`, 쓰는 쪽은 `const P := ProgramBuilder`). 정본이 보여 준 세 함수만 둔다 —
## 반환 모양(노드·프로그램 Dictionary)·node_id 발급·나머지 블록 함수는 PHASE3_NOTES_S CR-12.


## 문장 노드 목록 → `boko.program` 프로그램(DATA_MODEL §5)
static func main(_statements: Array) -> Dictionary:
	return {}


## move_forward(steps) 노드
static func move(_steps: int) -> Dictionary:
	return {}


## repeat_times(count) { body } 노드
static func repeat(_count: int, _body: Array) -> Dictionary:
	return {}
