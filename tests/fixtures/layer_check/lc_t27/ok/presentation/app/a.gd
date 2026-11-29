extends Node
var services: Object
func f() -> void:
	services.stage_manager.open_stage(&"a.s01")
	services.save.save_now(&"x")
