extends SceneTree
# runtime error in a callee; caller continues and calls quit(0)
func _bad() -> int:
	var n: Node = null
	n.get_name()
	print("after error (callee)")
	return 5
func _init() -> void:
	var r = _bad()
	print("caller continues, r=", r)
	quit(0)
