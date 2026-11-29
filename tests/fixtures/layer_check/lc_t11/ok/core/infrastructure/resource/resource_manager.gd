extends RefCounted
func f(x: String) -> Resource:
	return load("res://" + x)
