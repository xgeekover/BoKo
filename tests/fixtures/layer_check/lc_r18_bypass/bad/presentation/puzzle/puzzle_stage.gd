extends Node
func resume_self() -> void:
	var tree := get_tree()
	tree.paused = false
