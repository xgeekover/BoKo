class_name WorldFilter
extends RefCounted
## WorldRegistry.list_worlds() 거르개(MODULE_SYSTEM §5.3). 빈 값 = 전부.
var learning_category: StringName = &""
var trust_level: StringName = &""


func accepts(entry: RegisteredWorld) -> bool:
	if trust_level != &"" and entry.trust_level != trust_level:
		return false
	if learning_category != &"":
		if entry.manifest == null or not entry.manifest.learning_categories.has(String(learning_category)):
			return false
	return true
