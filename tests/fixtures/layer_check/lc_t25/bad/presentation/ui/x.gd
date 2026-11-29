extends Node
func f() -> void:
	var v := OS.get_version()
	var s := DisplayServer.screen_get_size()
	var p := ProjectSettings.globalize_path("user://")
