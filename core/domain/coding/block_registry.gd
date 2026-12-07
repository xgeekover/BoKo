class_name BlockRegistry
extends RefCounted
## [P1 스텁 — 의미는 P3, ARCHITECTURE §13.0 "P1은 빈 레지스트리"] 블록 정의 레지스트리(CODING_ENGINE §2).
## P3 단계 0(PHASE3_PLAN "단계 0 계약 목록" 1): CODING_ENGINE §2.2 공개 API 전부를 시그니처로 더했다 — 본문은 빈 값·`not_implemented`.
## 등록·조회 구현 = P3 단계 1(척추), 규칙 검사(REG-01~16)·연결 질의·팔레트 = P3-A(단계 2).

const CATEGORY_ORDER: Array[StringName] = [&"motion", &"action", &"loop", &"condition",
		&"function", &"variable", &"math", &"logic"]

var _core_version: SemVer = null
var _frozen: bool = false


func _init(core_version: SemVer) -> void:
	_core_version = core_version


## 정의 1개 등록. REG-01~REG-14 위반 → Result.failure(code=&"block_def_invalid", args={block_id, rule}),
## 중복 → &"block_duplicate", freeze 뒤 → &"registry_frozen".
func register(_def: BlockDefinition) -> Result:
	return Result.failure_code(&"not_implemented", "BlockRegistry.register is implemented in Phase 3")


## blocks.json 전체(Dictionary). 하나라도 실패하면 아무것도 등록하지 않는다(전부 아니면 전무).
func register_catalog(_catalog: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "BlockRegistry.register_catalog is implemented in Phase 3")


func freeze() -> void:
	_frozen = true


func is_frozen() -> bool:
	return _frozen


func has_block(_block_id: StringName) -> bool:
	return false


## 없으면 null
func get_block(_block_id: StringName) -> BlockDefinition:
	return null


## 카탈로그(파일) 순서
func get_all() -> Array[BlockDefinition]:
	return []


func get_by_category(_category: StringName) -> Array[BlockDefinition]:
	return []


## 학습 가이드·디버그 샌드박스
func get_up_to_level(_level: int) -> Array[BlockDefinition]:
	return []


func counts_as_block(_block_id: StringName) -> bool:
	return false


## CODING_ENGINE §2.4 처리기 키, 예: &"command.move"
func handler_of(_block_id: StringName) -> StringName:
	return &""


## 연결 질의 — 편집기(드롭 대상 계산)와 검증기(wrong_context/type_mismatch/bad_slot)가 함께 쓴다.
## parent_block_id = &"" 이면 루트 목록(slot = &"main" | &"functions").
func can_place(_block_id: StringName, _parent_block_id: StringName, _slot: StringName) -> PlacementCheck:
	return null


func can_place_in_input(_block_id: StringName, _parent_block_id: StringName, _input_name: StringName) -> PlacementCheck:
	return null


## 스테이지 팔레트 → 화면에 보일 항목(CODING_ENGINE §2.6)
func build_palette(_palette: PaletteSpec, _program: ProgramModel, _flags: PaletteFlags) -> Array[PaletteItem]:
	return []
