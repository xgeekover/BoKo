class_name ProgramNode
extends RefCounted
## [P3 단계 0 스텁 — 필드만. from_dict/to_dict 구현 = P3 단계 1(척추), 편집 = P3-A] AST 노드(DATA_MODEL §5.3 노드 공통 필드).
## 슬롯 필드는 블록 `slots`에 있는 것만 쓴다 — 문장 목록 슬롯은 배열, 식 슬롯은 노드 1개 또는 null.

var node_id: String = ""
var block_id: StringName = &""
var params: Dictionary = {}                 # 값 = 리터럴(int/bool/string) 또는 식 노드(Dictionary 원본 — DATA_MODEL §5.3)
var body: Array[ProgramNode] = []
var then: Array[ProgramNode] = []
var else_branch: Array[ProgramNode] = []    # JSON `else`(GDScript 예약어라 이름을 바꿨다)
var condition: ProgramNode = null
var value: ProgramNode = null
var left: ProgramNode = null
var right: ProgramNode = null
var operand: ProgramNode = null
var locked: bool = false                    # 편집기만 해석(튜토리얼 시작 프로그램)
var ui: Dictionary = {}                     # 편집기 전용 — 인터프리터·검증기는 무시


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "ProgramNode.from_dict is implemented in Phase 3")


func to_dict() -> Dictionary:
	return {}   # P3 단계 1
