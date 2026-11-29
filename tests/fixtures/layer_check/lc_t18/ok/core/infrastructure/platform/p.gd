extends RefCounted
func f() -> String:
	return OS.get_name() + str(OS.has_feature("windows"))
