class_name BlockRegistry
extends RefCounted
## 블록 정의 레지스트리(CODING_ENGINE §2 — 공개 API §2.2). 부팅 때 CompositionRoot가 core/data/blocks/blocks.json을 register_catalog → freeze.
## **P3 척추(단계 1) 실제**: register·register_catalog(형식 머리 + BlockDefinition 꼴 + 중복, 전부 아니면 전무)·freeze·조회
##   (has_block·get_block·get_all·get_by_category·get_up_to_level·counts_as_block·handler_of).
## **P3-A(단계 2)**: 등록 규칙 REG-01~REG-16(값·조합·키·아이콘 검사 — register 안에 더한다)·can_place·can_place_in_input·build_palette.

const FORMAT: String = "boko.blocks"
const CATEGORY_ORDER: Array[StringName] = [&"motion", &"action", &"loop", &"condition",
		&"function", &"variable", &"math", &"logic"]

var _core_version: SemVer = null
var _frozen: bool = false
var _by_id: Dictionary = {}                     # StringName → BlockDefinition
var _order: Array[BlockDefinition] = []         # 카탈로그(파일) 순서


func _init(core_version: SemVer) -> void:
	_core_version = core_version


## 정의 1개 등록. REG-01~REG-14 위반 → Result.failure(code=&"block_def_invalid", args={block_id, rule})(규칙 = P3-A),
## 중복 → &"block_duplicate", freeze 뒤 → &"registry_frozen".
func register(def: BlockDefinition) -> Result:
	if _frozen:
		return Result.failure_code(&"registry_frozen", "block registry is frozen")
	if def == null or def.block_id == &"":
		return Result.failure_code(&"block_def_invalid", "block definition is missing a block_id", "", {"rule": "shape"})
	if _by_id.has(def.block_id):
		return Result.failure_code(&"block_duplicate", "block %s is already registered" % def.block_id, "",
				{"block_id": String(def.block_id)})
	_by_id[def.block_id] = def
	_order.append(def)
	return Result.success(def)


## blocks.json 전체(Dictionary). 하나라도 실패하면 아무것도 등록하지 않는다(전부 아니면 전무).
func register_catalog(catalog: Dictionary) -> Result:
	if _frozen:
		return Result.failure_code(&"registry_frozen", "block registry is frozen")
	if catalog.get("format", null) != FORMAT:
		return Result.failure_code(&"catalog_bad_format", "format must be \"boko.blocks\"")
	var sv: Variant = catalog.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure_code(&"catalog_bad_format", "unsupported boko.blocks schema_version")
	var bv: Variant = catalog.get("blocks", null)
	if typeof(bv) != TYPE_ARRAY:
		return Result.failure_code(&"catalog_bad_format", "blocks must be an array")
	var parsed: Array[BlockDefinition] = []
	var seen: Dictionary = {}
	for item: Variant in (bv as Array):
		if typeof(item) != TYPE_DICTIONARY:
			return Result.failure_code(&"block_def_invalid", "blocks must hold objects", "", {"rule": "shape"})
		var r: Result = BlockDefinition.from_dict(item)
		if not r.ok:
			return r
		var def: BlockDefinition = r.value
		if seen.has(def.block_id) or _by_id.has(def.block_id):
			return Result.failure_code(&"block_duplicate", "block %s appears twice" % def.block_id, "",
					{"block_id": String(def.block_id)})
		seen[def.block_id] = true
		parsed.append(def)
	for def: BlockDefinition in parsed:
		_by_id[def.block_id] = def
		_order.append(def)
	return Result.success(parsed.size())


func freeze() -> void:
	_frozen = true


func is_frozen() -> bool:
	return _frozen


func has_block(block_id: StringName) -> bool:
	return _by_id.has(block_id)


## 없으면 null
func get_block(block_id: StringName) -> BlockDefinition:
	return _by_id.get(block_id, null)


## 카탈로그(파일) 순서
func get_all() -> Array[BlockDefinition]:
	return _order.duplicate()


func get_by_category(category: StringName) -> Array[BlockDefinition]:
	var out: Array[BlockDefinition] = []
	for def: BlockDefinition in _order:
		if def.category == category:
			out.append(def)
	return out


## 학습 가이드·디버그 샌드박스
func get_up_to_level(level: int) -> Array[BlockDefinition]:
	var out: Array[BlockDefinition] = []
	for def: BlockDefinition in _order:
		if def.level <= level:
			out.append(def)
	return out


## 모르는 블록 = false(DATA_MODEL §5.6 — 모르는 블록은 검증 오류 unknown_block이 따로 잡는다)
func counts_as_block(block_id: StringName) -> bool:
	var def: BlockDefinition = _by_id.get(block_id, null)
	return def != null and def.counts_as_block


## CODING_ENGINE §2.4 처리기 키, 예: &"command.move". 모르는 블록 = &""
func handler_of(block_id: StringName) -> StringName:
	var def: BlockDefinition = _by_id.get(block_id, null)
	return def.handler_key() if def != null else &""


## 연결 질의 — 편집기(드롭 대상 계산)와 검증기(wrong_context/type_mismatch/bad_slot)가 함께 쓴다. P3-A
## parent_block_id = &"" 이면 루트 목록(slot = &"main" | &"functions").
func can_place(_block_id: StringName, _parent_block_id: StringName, _slot: StringName) -> PlacementCheck:
	return null


func can_place_in_input(_block_id: StringName, _parent_block_id: StringName, _input_name: StringName) -> PlacementCheck:
	return null


## 스테이지 팔레트 → 화면에 보일 항목(CODING_ENGINE §2.6). P3-A
func build_palette(_palette: PaletteSpec, _program: ProgramModel, _flags: PaletteFlags) -> Array[PaletteItem]:
	return []
