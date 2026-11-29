extends SceneTree
# no static reference: look up global class at runtime
func _init() -> void:
	var list := ProjectSettings.get_global_class_list()
	print("global classes: ", list.map(func(d): return d["class"]))
	quit(0)
