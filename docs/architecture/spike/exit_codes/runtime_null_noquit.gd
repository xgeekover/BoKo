extends SceneTree
# runtime error in _init; quit() is after the error line
func _init() -> void:
	var n: Node = null
	print("before")
	n.get_name()
	print("after error (same function)")
	quit(0)
