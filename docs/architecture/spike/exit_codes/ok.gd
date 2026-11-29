extends SceneTree
func _init() -> void:
	print("ok: HOME=", OS.get_environment("HOME"), " user://=", OS.get_user_data_dir())
	quit(0)
