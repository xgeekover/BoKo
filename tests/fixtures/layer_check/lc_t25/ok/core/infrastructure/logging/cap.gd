extends RefCounted
func f(l: Logger) -> void:
	OS.add_logger(l)
	OS.remove_logger(l)
