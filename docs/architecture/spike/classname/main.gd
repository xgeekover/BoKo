extends SceneTree
func _init() -> void:
	var g := Greeter.new()
	print("RESULT ", g.hello("boko"))
	quit(0)
