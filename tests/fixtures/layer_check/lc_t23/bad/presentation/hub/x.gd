extends Node
func f() -> void:
	var a = get_node("/root/App")
	var b := "/root/Main"
	var c = get_tree().root
	var d = get_tree().get_root()
	var e = Engine.get_main_loop()
