extends SceneTree
# set OS.exit_code then quit() without arg
func _init() -> void:
	OS.exit_code = 3
	quit()
