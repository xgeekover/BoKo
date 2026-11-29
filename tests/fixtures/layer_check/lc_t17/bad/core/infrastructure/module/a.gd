extends RefCounted
func f(s: String, b: PackedByteArray, v: Variant) -> void:
	var e := Expression.new()
	var x = str_to_var(s)
	var y = bytes_to_var_with_objects(b)
	var z = JSON.to_native(v, true)
