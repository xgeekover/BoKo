extends Node
func f() -> bool:
	if get_tree().paused:
		return true
	return get_tree().paused == false
