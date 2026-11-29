class_name ProgramModel
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] 프로그램 AST(`boko.program`, DATA_MODEL §5).
## P1에서 실제인 것은 초안 왕복용 from_dict()/to_dict()뿐 — 내용을 해석하지 않고 형식 머리만 확인한 뒤
## 깊은 복사로 보관·반환한다(AST 편집·검증·node_id 할당은 P3). 초안 API는 Dictionary(§5.14.7 v0.5).

const FORMAT: String = "boko.program"

var _raw: Dictionary = {}


static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure_code(&"program_bad_format", "format must be \"boko.program\"")
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure_code(&"program_bad_schema", "unsupported boko.program schema_version")
	var m := ProgramModel.new()
	m._raw = d.duplicate(true)
	return Result.success(m)


func to_dict() -> Dictionary:
	return _raw.duplicate(true)
