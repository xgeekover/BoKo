class_name VariableDecl
extends RefCounted
## [P3 단계 0 스텁 — 필드만. from_dict/to_dict 구현 = P3 단계 1(척추)] 변수 선언(DATA_MODEL §5.2 VariableDecl).

var variable_id: String = ""
var label: String = ""          # 아이가 붙인 이름(표시 전용, 1~12자). 없으면 ""
var label_key: String = ""      # 프리셋 이름 키(예: core.var.fuel). 없으면 ""
var initial: int = 0            # 실행 시작 시 값(−9999~9999)


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "VariableDecl.from_dict is implemented in Phase 3")


func to_dict() -> Dictionary:
	return {}   # P3 단계 1
