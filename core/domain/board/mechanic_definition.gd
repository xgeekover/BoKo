class_name MechanicDefinition
extends RefCounted
## [P3 단계 0 스텁 — 필드만, 구현 P3-B] 메커닉 정의(`boko.mechanics` 원소, DATA_MODEL §6.2). CycleSpec(§6.2 D-031)은
## DATA_MODEL §14대로 같은 파일 안 클래스다(밖에서는 `MechanicDefinition.CycleSpec`).
## 하위 구조(MechanicProps·Interaction·OnEnter·Collect·Link)는 정본에 클래스 이름이 없어 원본 Dictionary로 둔다.


## DATA_MODEL §6.2 CycleSpec — 틱 t의 상태 = ((t + phase) mod period) < on 이면 state_on, 아니면 state_off
class CycleSpec:
	extends RefCounted
	var period_param: String = ""
	var on_param: String = ""
	var phase_param: String = ""
	var state_on: StringName = &""
	var state_off: StringName = &""


var mechanic_id: StringName = &""
var kind: StringName = &""                     # &"tile" | &"entity"
var name_key: String = ""
var since_core: SemVer = null
var properties: Dictionary = {}                # MechanicProps
var states: Array[StringName] = []
var default_state: StringName = &""
var properties_by_state: Dictionary = {}       # state → MechanicProps
var params: Array = []                         # InputParam 형식(DATA_MODEL §4.4, accepts_expression 없음) 원본
var interaction: Variant = null                # Interaction 원본(Dictionary) 또는 null
var on_enter: Variant = null                   # OnEnter 원본 또는 null
var collect: Variant = null                    # Collect 원본 또는 null
var link: Variant = null                       # Link 원본 또는 null
var cycle: CycleSpec = null
var allowed_tiles: Array[StringName] = []
var counts_for_goals: Array[StringName] = []
var visual_key: String = ""


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "MechanicDefinition.from_dict is implemented in Phase 3")


func to_dict() -> Dictionary:
	return {}   # P3
