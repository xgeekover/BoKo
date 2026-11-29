extends SceneTree
# error inside _process; quit afterwards in same frame
var frames := 0
func _process(_delta: float) -> bool:
	frames += 1
	if frames == 3:
		var d: Dictionary = {}
		var x: int = d["missing"]  # runtime error: key not found
		print("after missing key x=", x)
	if frames == 5:
		print("quit at frame 5")
		quit(0)
	return false
