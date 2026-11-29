extends SceneTree
func _init() -> void:
	var dep = load("res://broken_dep.gd")
	print("load returned: ", dep)
	quit(0)
