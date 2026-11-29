extends SceneTree
func _init() -> void:
	var s: GDScript = load("res://ports/world_port.gd")
	var inst: Variant = s.new()
	print("LANG dyn new: ", inst, " script=", inst.get_script() if inst else null, " has is_blocked=", inst.has_method("is_blocked") if inst else false)
	quit(0)
