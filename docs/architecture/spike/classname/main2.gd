extends SceneTree
func _init() -> void:
	print("RESULT ", Farewell.new().bye(), " ", Greeter.new().hello("x"))
	quit(0)
