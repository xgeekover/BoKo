extends SceneTree

signal done(result: int)

func sum(...values: Array) -> int:  # variadic (4.5+)
	var total := 0
	for v: int in values:
		total += v
	return total

func _slow_add(a: int, b: int) -> int:
	await create_timer(0.05).timeout
	return a + b

func _init() -> void:
	var w := GridWorld.new(Vector2i(3, 3))
	w.walls.append(Vector2i(1, 1))
	var events: Array[String] = []
	w.cell_changed.connect(func(c: Vector2i, t: StringName) -> void: events.append("%s=%s" % [c, t]))
	w.set_tile(Vector2i(2, 2), &"goal")
	print("LANG typed: blocked(1,1)=", w.is_blocked(Vector2i(1, 1)), " tile(2,2)=", w.tile_at(Vector2i(2, 2)), " events=", events)
	print("LANG static: step=", GridWorld.step(Vector2i(0, 0), GridWorld.Dir.E), " created=", GridWorld.created_count)
	var port: WorldPort = w
	print("LANG port: ", port.describe(), " is WorldPort=", w is WorldPort, " is RefCounted=", w is RefCounted)
	var tiles: Dictionary[Vector2i, StringName] = {}
	print("LANG typed dict type: key=", tiles.get_typed_key_builtin(), " value=", tiles.get_typed_value_builtin())
	var arr: Array[int] = [1, 2, 3]
	print("LANG typed array builtin=", arr.get_typed_builtin(), " variadic sum=", sum(1, 2, 3, 4))
	var wp_script: GDScript = load("res://ports/world_port.gd")
	print("LANG abstract: can_instantiate=", wp_script.can_instantiate(), " is_abstract=", wp_script.is_abstract())
	var inst: Variant = wp_script.new()
	print("LANG abstract new() -> ", inst)
	var bad: GDScript = load("res://ports/bad_world.gd")
	print("LANG bad subclass loaded=", bad != null, " can_instantiate=", bad.can_instantiate() if bad else false)
	var r := await _slow_add(2, 3)
	print("LANG await coroutine=", r)
	done.connect(func(x: int) -> void: print("LANG signal done=", x))
	get_root().get_tree().create_timer(0.05).timeout.connect(func() -> void: done.emit(42))
	var got: int = await done
	print("LANG await signal value=", got)
	quit(0)
