class_name RegisteredWorld
extends RefCounted
## [P1 실제(값 객체), ARCHITECTURE §13.0] 등록된 월드 하나(MODULE_SYSTEM §5.3).
## `stages`는 P1-D 보충(N-D04): WorldRegistry.register(entry) 하나로 스테이지 색인(get_stage·list_stages)을 채우려면
## 검증된 StageDefinition을 함께 넘겨야 한다(§5.3 시그니처에 다른 통로가 없다). manifest.stage_list 순서.

var module_id: StringName = &""
var manifest: ModuleManifest = null
var world: WorldDefinition = null
var root: String = ""
var source_id: StringName = &""
var trust_level: StringName = &""
var load_order: int = -1
var stages: Array[StageDefinition] = []
