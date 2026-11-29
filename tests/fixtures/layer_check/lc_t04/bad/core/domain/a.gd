extends RefCounted
func f() -> void:
	var t := Time.get_ticks_msec()
	var r := randi()
	print(t, r)
