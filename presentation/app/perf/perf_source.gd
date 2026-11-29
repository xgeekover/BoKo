@abstract
class_name PerfSource
extends RefCounted
## 성능 모니터 읽기 경계(presentation 내부 계측 인터페이스 — TEST_PLAN PB-T08, PERFORMANCE_PLAN §1.2·§1.3).
## `Performance`·`RenderingServer`·`Time` 읽기를 감싼다 → PerfSampler는 이 타입만 알고, 테스트는 FakePerfSource(tests/support)로 값을 고정한다.
## 실물 = GodotPerfSource. application·domain 포트가 아니다(계측은 presentation에만 — DT-1, PERFORMANCE_PLAN §1.2 cpu_script_ms 행).
## 단위: 시간은 이름에 적힌 단위(usec·s·ms), 메모리는 바이트, 개수는 개.

## 단조 증가 마이크로초(Time.get_ticks_usec) — 프레임 간격·측정 창·스크립트 구간 시간의 유일한 시계
@abstract func now_usec() -> int
## Performance.TIME_PROCESS (초) — 약 1초마다 갱신되는 구간 대표값(F4-E3)
@abstract func process_time_s() -> float
## Performance.TIME_PHYSICS_PROCESS (초)
@abstract func physics_time_s() -> float
## Performance.TIME_FPS
@abstract func engine_fps() -> float
## RENDER_TOTAL_DRAW_CALLS_IN_FRAME · …PRIMITIVES… · …OBJECTS… (headless = 0 — B5-E1)
@abstract func draw_calls() -> int
@abstract func primitives() -> int
@abstract func objects_in_frame() -> int
## MEMORY_STATIC · MEMORY_STATIC_MAX (바이트)
@abstract func static_mem_bytes() -> int
@abstract func static_mem_max_bytes() -> int
## RENDER_VIDEO_MEM_USED · RENDER_TEXTURE_MEM_USED · RENDER_BUFFER_MEM_USED (바이트)
@abstract func video_mem_bytes() -> int
@abstract func texture_mem_bytes() -> int
@abstract func buffer_mem_bytes() -> int
## OBJECT_NODE_COUNT · OBJECT_COUNT · OBJECT_RESOURCE_COUNT · OBJECT_ORPHAN_NODE_COUNT
@abstract func node_count() -> int
@abstract func object_count() -> int
@abstract func resource_count() -> int
@abstract func orphan_node_count() -> int
## RenderingServer.viewport_set_measure_render_time(rid, enabled)
@abstract func set_measure_render_time(viewport_rid: RID, enabled: bool) -> void
## RenderingServer.viewport_get_measured_render_time_cpu / _gpu (ms) — 측정을 켠 뷰포트만 값이 있다
@abstract func viewport_render_cpu_ms(viewport_rid: RID) -> float
@abstract func viewport_render_gpu_ms(viewport_rid: RID) -> float
## RenderingServer.get_frame_setup_time_cpu (ms)
@abstract func frame_setup_cpu_ms() -> float
## 렌더러 식별(결과 파일 device·settings 칸): {"adapter", "vendor", "api_version", "driver", "method"}
@abstract func renderer_info() -> Dictionary
