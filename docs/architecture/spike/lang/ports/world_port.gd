@abstract
class_name WorldPort
extends RefCounted
## Port (interface) the interpreter uses to look at the board. Abstract: cannot be instantiated.

signal cell_changed(cell: Vector2i, tile: StringName)

@abstract func is_blocked(cell: Vector2i) -> bool
@abstract func tile_at(cell: Vector2i) -> StringName

func describe() -> String:  # concrete helper on abstract class
	return "WorldPort(%s)" % get_script().get_global_name()
