extends RefCounted
func f(cb: Callable) -> void:
	var o = ClassDB.instantiate("Node")
	var s = ProjectSettings.get_setting("x")
	var t = WorkerThreadPool.add_task(cb)
