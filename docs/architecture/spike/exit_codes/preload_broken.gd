extends SceneTree
const Dep = preload("res://broken_dep.gd")
func _init() -> void:
	print("preload_broken running")
	quit(0)
