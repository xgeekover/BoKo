extends GdUnitTestSuite
## 실제 계측 어댑터 `presentation/app/perf/godot_perf_source.gd`(PerfSource 실물 — PERFORMANCE_PLAN §1.2 "정의 그대로, 변환 없음") —
## 계획 표 밖 회귀 시험(ID 없음 — Phase 2 수정 라운드 B-06). PB-T08·T09는 계획대로 FakePerfSource만 쓰므로, 실물이 **맞는 엔진 함수**를
## 읽는지는 여기서 본다. **실물만**(대역 없음). headless(C6)에서는 렌더 값이 0이라 ① 같은 프레임 안에서 어댑터 값 = 엔진 함수 값(바뀌지 않는
## 모니터들) ② 렌더 시간 두 함수가 CPU↔GPU를 바꿔 읽지 않는지 소스로(검토 변이 M3) ③ 렌더러 식별 칸을 본다. 실제 창의 렌더 값(CPU > 0,
## GPU = 엔진 GPU 값)과 벤치 실행기 전체는 창 모드 W1 `tests/ui/test_perf_windowed.gd`가 본다.

const SOURCE_PATH := "res://presentation/app/perf/godot_perf_source.gd"


## 메서드 본문(주석 뺀 코드) — 다음 func까지
func _body(source: String, method: String) -> String:
	var lines := source.split("\n")
	var out := ""
	var inside := false
	for l: String in lines:
		if l.begins_with("func ") or l.begins_with("static func "):
			inside = l.begins_with("func %s(" % method)
			continue
		if inside:
			var hash_at := l.find("#")
			out += (l.substr(0, hash_at) if hash_at >= 0 else l) + "\n"
	return out


func test_godot_perf_source_reads_the_engine_functions_it_names() -> void:
	var src := GodotPerfSource.new()
	# ① 같은 프레임 안에서는 바뀌지 않는 모니터: 어댑터 값 = 엔진 값
	assert_float(src.process_time_s()).is_equal(Performance.get_monitor(Performance.TIME_PROCESS))
	assert_float(src.physics_time_s()).is_equal(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
	assert_float(src.engine_fps()).is_equal(Performance.get_monitor(Performance.TIME_FPS))
	assert_int(src.draw_calls()).is_equal(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	assert_int(src.primitives()).is_equal(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	assert_int(src.objects_in_frame()).is_equal(int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
	assert_int(src.video_mem_bytes()).is_equal(int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)))
	assert_int(src.texture_mem_bytes()).is_equal(int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)))
	assert_int(src.buffer_mem_bytes()).is_equal(int(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)))
	assert_int(src.node_count()).is_equal(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	assert_int(src.orphan_node_count()).is_equal(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)))
	assert_int(src.static_mem_max_bytes()).is_greater_equal(src.static_mem_bytes())
	var t0 := src.now_usec()
	OS.delay_usec(2000)
	assert_int(src.now_usec() - t0).is_greater_equal(2000)                       # 단조 마이크로초(Time.get_ticks_usec)
	# 측정을 켠 뷰포트의 렌더 시간 = 엔진 값(headless는 0 — 창 모드 값은 W1), 잘못된 RID = 0
	var rid := get_viewport().get_viewport_rid()
	src.set_measure_render_time(rid, true)
	await get_tree().process_frame
	assert_float(src.viewport_render_cpu_ms(rid)).is_equal(RenderingServer.viewport_get_measured_render_time_cpu(rid))
	assert_float(src.viewport_render_gpu_ms(rid)).is_equal(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	src.set_measure_render_time(rid, false)
	assert_float(src.viewport_render_cpu_ms(RID())).is_equal(0.0)
	assert_float(src.viewport_render_gpu_ms(RID())).is_equal(0.0)
	assert_float(src.frame_setup_cpu_ms()).is_greater_equal(0.0)
	# ③ 렌더러 식별(결과 device·settings 칸)
	var info := src.renderer_info()
	assert_array(info.keys()).contains_exactly_in_any_order(["adapter", "vendor", "api_version", "driver", "method"])
	assert_str(String(info["driver"])).is_equal(RenderingServer.get_current_rendering_driver_name())
	# ② 렌더 시간 두 함수가 CPU↔GPU를 바꿔 읽지 않는다(headless에서는 값이 둘 다 0이라 값으로는 못 가른다 — 검토 변이 M3)
	var text := FileAccess.get_file_as_string(SOURCE_PATH)
	var gpu := _body(text, "viewport_render_gpu_ms")
	var cpu := _body(text, "viewport_render_cpu_ms")
	assert_str(gpu).contains("viewport_get_measured_render_time_gpu(")
	assert_str(gpu).not_contains("viewport_get_measured_render_time_cpu")
	assert_str(cpu).contains("viewport_get_measured_render_time_cpu(")
	assert_str(cpu).not_contains("viewport_get_measured_render_time_gpu")
	assert_str(_body(text, "frame_setup_cpu_ms")).contains("get_frame_setup_time_cpu(")
