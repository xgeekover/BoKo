extends RefCounted
func f(cb: Callable) -> void:
	var l = Engine.get_main_loop()
	var o = ClassDB.instantiate("Node")
	var s = ProjectSettings.get_setting("x")
	var g = RenderingServer.get_video_adapter_name()
	var t = WorkerThreadPool.add_task(cb)
