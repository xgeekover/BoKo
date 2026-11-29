extends SceneTree
func _init() -> void:
	push_error("this is push_error")
	printerr("this is printerr")
	print("after push_error")
	quit(0)
