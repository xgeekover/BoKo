extends GdUnitTestSuite
## PB — 개발용 성능 오버레이 `presentation/app/debug/perf_overlay.gd`(TEST_PLAN §3.13 PB-T09, PERFORMANCE_PLAN §1.3·T-10).
## **대역 사용**: FakePerfSource(모니터 값 고정). PerfOverlay·PerfSampler는 실물. headless로 만들어 행 목록·글을 본다(렌더 없음).

const ROWS: Array[StringName] = [&"fps", &"frame_ms", &"cpu_process", &"cpu_physics", &"cpu_script", &"cpu_render", &"gpu_render",
		&"draw_calls", &"memory", &"nodes", &"vm_steps", &"os_usage"]


func _overlay(src: FakePerfSource, profile: StringName = &"debug") -> PerfOverlay:
	var sampler := PerfSampler.new(src)
	var o := PerfOverlay.create_if_allowed(profile, sampler)
	if o != null:
		auto_free(o)
	return o


## @test-id PB-T09
func test_perf_overlay_lists_cpu_gpu() -> void:
	var src := FakePerfSource.new()
	var o := _overlay(src)
	assert_object(o).is_not_null()
	# 행 목록: FPS·프레임 ms·CPU(프로세스·물리·스크립트·렌더)·GPU·draw call·메모리·노드 수·VM 단계/프레임(+ OS 수준 안내)
	assert_array(o.row_ids()).is_equal(ROWS)
	assert_str(o.row_text(&"fps")).is_equal("FPS 60.0")
	assert_str(o.row_text(&"frame_ms")).starts_with("프레임 ms")
	assert_str(o.row_text(&"cpu_process")).is_equal("CPU 프로세스 3.90 ms (1초 구간)")
	assert_str(o.row_text(&"cpu_physics")).is_equal("CPU 물리 0.80 ms (1초 구간)")
	assert_str(o.row_text(&"cpu_script")).starts_with("CPU 스크립트")
	for part: String in ["VM", "플레이어", "편집기", "훅"]:
		assert_str(o.row_text(&"cpu_script")).contains(part)
	assert_str(o.row_text(&"cpu_render")).starts_with("CPU 렌더")
	assert_str(o.row_text(&"draw_calls")).is_equal("draw call 118 · 프리미티브 71000")
	assert_str(o.row_text(&"memory")).is_equal("메모리 정적 95.1 MiB · 비디오 61.0 MiB")
	assert_str(o.row_text(&"nodes")).is_equal("노드 812")
	assert_str(o.row_text(&"vm_steps")).is_equal("VM 단계/프레임 0")
	assert_str(o.row_text(&"os_usage")).contains("벤치 보고서")
	# GPU: 값이 0뿐이면 "GPU 타이머 미지원"(0 ms로 적지 않음)
	assert_str(o.row_text(&"gpu_render")).starts_with("GPU 타이머 미지원")
	# 프레임을 돌려 계측 구간·뷰포트 렌더 시간이 행에 오른다(오버레이는 받은 표본기를 구동하지 않는다 — 주인이 구동)
	assert_bool(o.drives_sampler()).is_false()
	var vp: SubViewport = auto_free(SubViewport.new())
	add_child(vp)
	var rid := vp.get_viewport_rid()
	src.cpu_ms_by_rid = {rid: 4.0}
	src.gpu_ms_by_rid = {rid: 2.25}
	var sampler := o.sampler()
	sampler.register_viewport("root", rid)
	for i: int in range(3):
		sampler.add_script_usec(&"player", 1500)
		sampler.add_script_usec(&"hook", 250)
		sampler.set_vm_steps_this_frame(120)
		src.advance_usec(16667)
		sampler.frame()
	o.refresh()
	assert_str(o.row_text(&"cpu_script")).is_equal("CPU 스크립트 1.75 ms  (VM 0.00 · 플레이어 1.50 · 편집기 0.00 · 훅 0.25)")
	assert_str(o.row_text(&"cpu_render")).is_equal("CPU 렌더 4.05 ms")
	assert_str(o.row_text(&"gpu_render")).is_equal("GPU 렌더 2.25 ms")
	assert_str(o.row_text(&"vm_steps")).is_equal("VM 단계/프레임 120")
	assert_str(o.row_text(&"frame_ms")).is_equal("프레임 ms  p50 16.67 · 최근 최대 16.67")
	# 디버그·벤치 프로필만 만들어진다 — 릴리스(AppConfig.profile = release)·test 프로필 = null
	assert_object(PerfOverlay.create_if_allowed(&"release")).is_null()
	assert_object(PerfOverlay.create_if_allowed(&"test")).is_null()
	assert_object(_overlay(FakePerfSource.new(), &"bench")).is_not_null()
	assert_object(_overlay(FakePerfSource.new(), &"dev_scene")).is_not_null()


# F3(`debug_overlay`) 켜고 끄기 · 처음엔 숨김 · 자기 표본기 구동(계획 표 밖 — ID 없음)
func test_perf_overlay_toggle_and_own_sampler() -> void:
	var o: PerfOverlay = auto_free(PerfOverlay.create_if_allowed(&"debug"))
	assert_bool(o.drives_sampler()).is_true()
	assert_bool(o.visible).is_false()
	add_child(o)
	var ev := InputEventAction.new()
	ev.action = &"debug_overlay"
	ev.pressed = true
	o._unhandled_input(ev)
	assert_bool(o.visible).is_true()
	assert_array(o.sampler().measured_viewport_names()).is_equal(["root"])   # 보이는 동안만 루트 렌더 시간 측정
	o.handle_toggle_input = false
	o._unhandled_input(ev)
	assert_bool(o.visible).is_true()                                          # 키를 읽지 않음 — 부르는 쪽이 toggle()
	o.toggle()
	assert_bool(o.visible).is_false()
	assert_array(o.sampler().measured_viewport_names()).is_empty()
	assert_int(InputMap.action_get_events(&"debug_overlay").size()).is_greater(0)   # F3 배정은 project.godot에 있다(ADR-0026)
