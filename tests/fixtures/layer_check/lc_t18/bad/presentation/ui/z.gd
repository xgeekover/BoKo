extends Node
func f() -> void:
	get_tree().change_scene_to_file("res://x.tscn")
	get_tree().reload_current_scene()
