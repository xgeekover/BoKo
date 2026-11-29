extends SceneTree
func _init() -> void:
	var s: GDScript = load("res://ports/world_port.gd")
	var inst: Variant = s.new()
	var r: Variant = inst.is_blocked(Vector2i.ZERO)
	print("LANG abstract call returned: ", r)
	quit(0)
