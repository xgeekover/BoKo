class_name GodotPerfSource
extends PerfSource
## PerfSource 실물 — 엔진 `Performance`·`RenderingServer`·`Time`을 그대로 읽는다(PERFORMANCE_PLAN §1.2 정의 그대로, 변환 없음).
## headless에서는 렌더 모니터·뷰포트 렌더 시간이 0이다(B5-E1·F4-E7) — 값의 뜻은 PerfSampler·보고서가 판단한다.


func now_usec() -> int:
	return Time.get_ticks_usec()


func process_time_s() -> float:
	return Performance.get_monitor(Performance.TIME_PROCESS)


func physics_time_s() -> float:
	return Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)


func engine_fps() -> float:
	return Performance.get_monitor(Performance.TIME_FPS)


func draw_calls() -> int:
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))


func primitives() -> int:
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))


func objects_in_frame() -> int:
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))


func static_mem_bytes() -> int:
	return int(Performance.get_monitor(Performance.MEMORY_STATIC))


func static_mem_max_bytes() -> int:
	return int(Performance.get_monitor(Performance.MEMORY_STATIC_MAX))


func video_mem_bytes() -> int:
	return int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))


func texture_mem_bytes() -> int:
	return int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))


func buffer_mem_bytes() -> int:
	return int(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED))


func node_count() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))


func object_count() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_COUNT))


func resource_count() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))


func orphan_node_count() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


func set_measure_render_time(viewport_rid: RID, enabled: bool) -> void:
	if viewport_rid.is_valid():
		RenderingServer.viewport_set_measure_render_time(viewport_rid, enabled)


func viewport_render_cpu_ms(viewport_rid: RID) -> float:
	return RenderingServer.viewport_get_measured_render_time_cpu(viewport_rid) if viewport_rid.is_valid() else 0.0


func viewport_render_gpu_ms(viewport_rid: RID) -> float:
	return RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid) if viewport_rid.is_valid() else 0.0


func frame_setup_cpu_ms() -> float:
	return RenderingServer.get_frame_setup_time_cpu()


func renderer_info() -> Dictionary:
	return {"adapter": RenderingServer.get_video_adapter_name(), "vendor": RenderingServer.get_video_adapter_vendor(),
			"api_version": RenderingServer.get_video_adapter_api_version(),
			"driver": RenderingServer.get_current_rendering_driver_name(), "method": RenderingServer.get_current_rendering_method()}
