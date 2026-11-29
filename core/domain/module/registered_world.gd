class_name RegisteredWorld
extends RefCounted
## [P1 실제(값 객체 — 필드만), ARCHITECTURE §13.0] 등록된 월드 하나(MODULE_SYSTEM §5.3).

var module_id: StringName = &""
var manifest: ModuleManifest = null
var world: WorldDefinition = null
var root: String = ""
var source_id: StringName = &""
var trust_level: StringName = &""
var load_order: int = -1
