class_name BlockDefinition
extends RefCounted
## [P3 단계 0 스텁 — 시그니처·필드만. from_dict/to_dict 구현 = P3 단계 1(척추), 규칙 검사 = P3-A] 블록 정의 값 객체
## (`boko.blocks` 원소, DATA_MODEL §4.3 — 원문 §5.2 속성 10종). 하위 구조 BlockInputParam·BlockSlotDef(DATA_MODEL §4.4)는
## DATA_MODEL §14대로 같은 파일 안 클래스다(밖에서는 `BlockDefinition.BlockInputParam`).
## 필드 이름 = DATA_MODEL 필드 그대로. 점 이름(`placement.contexts` 등)은 `_`로 잇고, 전역 함수와 겹치는 `min`·`max`·`default`는
## `_value`를 붙였다(경고 = 오류 — shadowed_global_identifier). JSON null = Variant null.


## DATA_MODEL §4.4 InputParam
class BlockInputParam:
	extends RefCounted
	var name: StringName = &""
	var type: StringName = &""                 # &"int" | &"bool" | &"enum" | &"text" | &"function_ref" | &"variable_ref"
	var default_value: Variant = null          # JSON `default`
	var min_value: Variant = null              # JSON `min` (int 또는 null)
	var max_value: Variant = null              # JSON `max` (int 또는 null)
	var max_length: int = 0                    # `text`일 때 필수(1~32), 그 밖 0
	var values: Array[String] = []             # `enum`일 때
	var accepts_expression: bool = false
	var expression_type: StringName = &""      # &"number" | &"boolean" | &""
	var label_key: String = ""


## DATA_MODEL §4.4 SlotDef
class BlockSlotDef:
	extends RefCounted
	var name: StringName = &""                 # body·then·else·condition·value·left·right·operand
	var kind: StringName = &""                 # &"statements" | &"expression"
	var expects: StringName = &""              # &"boolean" | &"number" | &""
	var required: bool = false
	var min_items: int = 0
	var max_items: Variant = null              # int 또는 null
	var accepts_block_types: Array[StringName] = []


var block_id: StringName = &""
var name_key: String = ""
var description_key: String = ""
var help_key: String = ""                      # 없으면 ""
var icon: String = ""                          # AssetRef(res://)
var block_type: StringName = &""
var category: StringName = &""
var output: StringName = &""                   # &"none" | &"boolean" | &"number"
var inputs: Array[BlockInputParam] = []
var slots: Array[BlockSlotDef] = []
var placement_contexts: Array[StringName] = [] # `placement.contexts`
var execution: Dictionary = {}                 # ExecutionSpec(DATA_MODEL §4.4) 원본 — kind·op·command·sensor·args·repeat_input
var level: int = 0
var concepts: Array[StringName] = []
var availability_enabled: bool = false         # `availability.enabled`
var availability_since_core: SemVer = null     # `availability.since_core`
var availability_experimental: bool = false    # `availability.experimental`
var counts_as_block: bool = true
var ui_shape: StringName = &""                 # `ui.shape`(편집기 모양 힌트, 없으면 유형별 기본)


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "BlockDefinition.from_dict is implemented in Phase 3")


func to_dict() -> Dictionary:
	return {}   # P3 단계 1
