class_name FakePerfSource
extends PerfSource
## [테스트 대역 — tests/support 전용] PerfSource 대역(TEST_PLAN §1.4 (나) `FakePerfSource`, PB-T08·T09). 모니터 값을 고정하고
## 시계는 advance_usec()로만 흐른다(실제로 기다리지 않는다 — DT-2와 같은 방식). 렌더 시간은 뷰포트 RID별로 정한다.
## 측정 켜기 호출은 measure_calls에 기록한다({"rid", "enabled"}).

var usec: int = 1000000
var process_s: float = 0.0039
var physics_s: float = 0.0008
var fps: float = 60.0
var draws: int = 118
var prims: int = 71000
var objs: int = 260
var static_bytes: int = 99_719_987        # 약 95.1 MiB
var static_max_bytes: int = 104_857_600    # 100 MiB
var video_bytes: int = 63_963_136          # 61 MiB
var texture_bytes: int = 23_488_102
var buffer_bytes: int = 10_276_044
var nodes: int = 812
var objects_total: int = 4100
var resources: int = 351
var orphans: int = 0
var frame_setup_ms: float = 0.05
var cpu_ms_by_rid: Dictionary = {}         # RID → float
var gpu_ms_by_rid: Dictionary = {}         # RID → float
var info: Dictionary = {"adapter": "Fake GPU", "vendor": "Fake", "api_version": "3.3", "driver": "opengl3",
		"method": "gl_compatibility"}
var measure_calls: Array[Dictionary] = []


func advance_usec(d: int) -> void:
	usec += d


func now_usec() -> int:
	return usec


func process_time_s() -> float:
	return process_s


func physics_time_s() -> float:
	return physics_s


func engine_fps() -> float:
	return fps


func draw_calls() -> int:
	return draws


func primitives() -> int:
	return prims


func objects_in_frame() -> int:
	return objs


func static_mem_bytes() -> int:
	return static_bytes


func static_mem_max_bytes() -> int:
	return static_max_bytes


func video_mem_bytes() -> int:
	return video_bytes


func texture_mem_bytes() -> int:
	return texture_bytes


func buffer_mem_bytes() -> int:
	return buffer_bytes


func node_count() -> int:
	return nodes


func object_count() -> int:
	return objects_total


func resource_count() -> int:
	return resources


func orphan_node_count() -> int:
	return orphans


func set_measure_render_time(viewport_rid: RID, enabled: bool) -> void:
	measure_calls.append({"rid": viewport_rid, "enabled": enabled})


func viewport_render_cpu_ms(viewport_rid: RID) -> float:
	return float(cpu_ms_by_rid.get(viewport_rid, 0.0))


func viewport_render_gpu_ms(viewport_rid: RID) -> float:
	return float(gpu_ms_by_rid.get(viewport_rid, 0.0))


func frame_setup_cpu_ms() -> float:
	return frame_setup_ms


func renderer_info() -> Dictionary:
	return info.duplicate()
