extends RefCounted
func f(t: String) -> Variant:
	var r: Resource = null
	return JSON.parse_string(t) if r == null else absi(3)
