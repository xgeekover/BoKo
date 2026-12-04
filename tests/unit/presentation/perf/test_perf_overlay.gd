extends GdUnitTestSuite
## PB — 개발용 성능 오버레이 `presentation/app/debug/perf_overlay.gd`(TEST_PLAN §3.13 PB-T09, PERFORMANCE_PLAN §1.3·T-10).
## **대역 사용**: FakePerfSource(모니터 값 고정). PerfOverlay·PerfSampler는 실물. headless로 만들어 행 목록·글을 본다(렌더 없음).
## PB-T09 "릴리스 프로필에서는 오버레이가 만들어지지 않음"은 **App 조립 경로**로도 본다(수정 라운드 B-04 · Queen E-6): 실제 셸(main.tscn +
## Autoload App.boot)을 release·test·bench 프로필로 부팅해 App이 붙인 오버레이와 InputManager.debug_reactions(디버그 키 반응)를 확인한다.
## 셸 **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink) — ShellFixture와 같은 길, 프로필만 App.boot 인수로.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ROOT: String = "user://test/perf_overlay_shell/"
const ROWS: Array[StringName] = [&"fps", &"frame_ms", &"cpu_process", &"cpu_physics", &"cpu_script", &"cpu_render", &"gpu_render",
		&"draw_calls", &"memory", &"nodes", &"vm_steps", &"os_usage"]

var _shells: Array = []


func after_test() -> void:
	for sh: Variant in _shells:
		var fx := sh as ShellFixture
		await fx.close()
		# DT-12: 셸 부팅·해제에서 예상 밖 BokoLog ERROR가 남으면 실패
		assert_array(fx.mem_log.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(
				fx.mem_log.unconsumed_errors())).is_empty()
	_shells.clear()


## 실제 셸을 그 프로필로 부팅(ShellFixture.open과 같은 순서 — 프로필 인수만 더함). release면 FakePlatform도 릴리스 빌드로.
func _boot_shell(profile: StringName) -> ShellFixture:
	var sh := ShellFixture.new()
	_shells.append(sh)
	var platform := FakePlatform.new()
	platform.debug_build = profile != &"release" and profile != &"bench"
	if profile == &"bench":
		platform.build_features = PackedStringArray(["bench"])
	sh.suite = self
	sh.app = get_tree().root.get_node(^"App")
	sh.mem_log = MemoryLogSink.new()
	sh.services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": sh.mem_log, "platform": platform,
			"config": TestServices.default_config(ROOT)})
	sh.main = (load(ShellFixture.MAIN_SCENE) as PackedScene).instantiate()
	sh.main.set(&"auto_boot", false)
	add_child(sh.main)
	(sh.main.call(&"scene_manager") as SceneManager).transition_time_scale = 0.0
	sh.app.call(&"boot", sh.main, sh.services, profile)
	await sh.idle()
	return sh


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
	# App 조립 경로(B-04 · E-6): release·test 프로필로 부팅한 셸 = 오버레이 없음 · 디버그 키 반응 꺼짐 · 허브에 표본기 안 넘김
	for profile: StringName in [&"release", &"test"]:
		var sh: ShellFixture = await _boot_shell(profile)
		assert_str(String(sh.app.call(&"get_boot_outcome"))).is_equal("started")
		assert_object(sh.app.call(&"get_debug_overlay")).override_failure_message("%s profile got an overlay" % profile).is_null()
		assert_int((sh.main.call(&"debug_root") as CanvasLayer).find_children("*", "PerfOverlay", true, false).size()).is_equal(0)
		assert_bool(sh.input().debug_reactions).override_failure_message("%s profile reacts to debug keys" % profile).is_false()
		assert_bool(sh.input().accepts(&"debug_overlay")).is_false()
		assert_object(sh.scenes().content_args(Route.main_menu()).get("perf_sampler")).is_null()
		await sh.close()
		_shells.erase(sh)
		assert_array(sh.mem_log.unconsumed_errors()).is_empty()
	# 대조군: bench 프로필(벤치 빌드 = 릴리스 템플릿 + bench 태그) = 오버레이 하나(DebugRoot 자식, 숨김) · 디버그 키 반응 켜짐 · 표본기 넘김
	var bench: ShellFixture = await _boot_shell(&"bench")
	var ov := bench.app.call(&"get_debug_overlay") as PerfOverlay
	assert_object(ov).is_not_null()
	assert_object(ov.get_parent()).is_same(bench.main.call(&"debug_root"))
	assert_bool(ov.visible).is_false()
	assert_bool(bench.input().debug_reactions).is_true()
	assert_object(bench.scenes().content_args(Route.main_menu()).get("perf_sampler")).is_same(ov.sampler())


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
