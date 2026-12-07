class_name ProgramValidator
extends RefCounted
## [P3 단계 0 스텁 — 구현 P3-A] 실행 전 검사(CODING_ENGINE §4.1). 컨트롤러 prepare()·편집기 실시간 표시·모듈 검증기가 같은 함수를 부른다.

var _registry: BlockRegistry


func _init(registry: BlockRegistry) -> void:
	_registry = registry


## 문제 목록(심각도·코드·node_id·slot·block_id·message_key·message_args). 순서는 결정적(§4.4).
func validate(_program: ProgramModel, _context: ValidationContext) -> Array[ValidationIssue]:
	return []


static func has_errors(_issues: Array[ValidationIssue]) -> bool:
	return false
