extends RefCounted
func f(v: Variant) -> void:
	var z = JSON.to_native(v)
	var w = JSON.to_native(v, false)
