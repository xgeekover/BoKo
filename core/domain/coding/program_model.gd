class_name ProgramModel
extends RefCounted
## [P1 스텁 — 실제 구현 P3, ARCHITECTURE §13.0] 프로그램 AST(`boko.program`, DATA_MODEL §5).
## P1에서 실제인 것은 초안 왕복용 from_dict()/to_dict()뿐 — 내용을 해석하지 않고 형식 머리만 확인한 뒤
## 깊은 복사로 보관·반환한다(AST 편집·검증·node_id 할당은 P3). 초안 API는 Dictionary(§5.14.7 v0.5).
## P3 단계 0(PHASE3_PLAN "단계 0 계약 목록" 1): CODING_ENGINE §3.9 편집 API 시그니처를 더했다 — 본문은 빈 값·`not_implemented`.
## 읽기 API(empty·duplicate_deep·find_node·address_of·count_blocks·node_count·max_depth) = P3 단계 1(척추),
## 편집 연산·되돌리기·drop_targets·커서 = P3-A(단계 2).

## 연산 1개마다 1회 (ProgramChange: op 종류, 영향받은 node_id들 — CODING_ENGINE §3.9)
signal changed(change: ProgramChange)

const FORMAT: String = "boko.program"

var _raw: Dictionary = {}


## DATA_MODEL §5. 초안 복구(ED-L1) 포함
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


static func empty(_preset_variables: Array[VariableDecl] = []) -> ProgramModel:
	return null   # P3 단계 1


## 실행용 복사본(ARCHITECTURE §3.2)
func duplicate_deep() -> ProgramModel:
	return null   # P3 단계 1


## CODING_ENGINE §3.2. 실패 코드 = §3.4 표 / edit_locked
func apply(_op: EditOp) -> Result:
	return Result.failure_code(&"not_implemented", "ProgramModel.apply is implemented in Phase 3")


## 적용 없이 판정만(드롭 미리 보기)
func can_apply(_op: EditOp) -> Result:
	return Result.failure_code(&"not_implemented", "ProgramModel.can_apply is implemented in Phase 3")


func drop_targets(_source: DragSource, _registry: BlockRegistry, _palette: PaletteSpec, _limits: ExecutionLimits) -> Array[DropTarget]:
	return []


func undo() -> bool:
	return false


func redo() -> bool:
	return false


func can_undo() -> bool:
	return false


func can_redo() -> bool:
	return false


func set_read_only(_locked: bool) -> void:
	pass


func find_node(_node_id: String) -> ProgramNode:
	return null


func address_of(_node_id: String) -> SlotAddress:
	return null


## DATA_MODEL §5.6 — 유일한 블록 수 계산
func count_blocks(_registry: BlockRegistry) -> int:
	return 0


func count_block(_block_id: StringName) -> int:
	return 0


func max_depth() -> int:
	return 0


func node_count() -> int:
	return 0


## ED-CUR
func get_cursor() -> SlotAddress:
	return null


func set_cursor(_at: SlotAddress) -> void:
	pass
