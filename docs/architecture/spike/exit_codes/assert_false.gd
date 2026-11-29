extends SceneTree
func _init() -> void:
	print("before assert")
	assert(false, "assert message")
	print("after assert")
	quit(0)
