class_name PerfSampler
extends RefCounted
## 엔진 안 표본기 T-1(PERFORMANCE_PLAN §2.1·§1.2·§1.3·§7.2) — 실행 1회 = `boko.perf_result` v1 사전 1개.
## 구동: 주인 노드(벤치 실행기·성능 오버레이)가 **매 `_process`마다 `frame()`을 한 번** 부른다. 읽기는 PerfSource만(실물 GodotPerfSource,
## 테스트 FakePerfSource — PB-T08). 이 클래스는 파일을 쓰지 않는다(결과 사전·JSON 글만 만든다 — 쓰는 쪽은 실행기).
##
## 두 가지 일을 한다:
##   ① 측정 실행(start_run): 워밍업(버림 — 최대 프레임 시간만 first_entry_hitch_ms) → 측정 창(모든 프레임 frame_ms·CPU/GPU 원자료,
##      30프레임마다 모니터 표본 samples[], 1 s마다 CPU 시간 표본 samples_1s[]) → 끝(run_finished). build_result()가 §7.2 사전을 만든다.
##   ② 실시간 값(snapshot): 최근 LIVE_FRAMES 프레임의 고리 버퍼 + 지금 모니터 값 — 디버그 오버레이(PB-T09)가 읽는다.
## 지표 뜻(§1.2 정본): frame_ms = 연속한 두 frame() 사이 now_usec 차이 · cpu_render_ms = Σ(등록 뷰포트) 렌더 CPU + frame setup ·
##   gpu_render_ms = Σ(등록 뷰포트) 렌더 GPU — 측정 창 전체가 0이면 gpu_timer_supported = false, 요약 = "미지원"(0으로 적지 않음) ·
##   cpu_script_ms = 이번 프레임 계측 구간(vm_sim·player·editor·hook) 합 — 호출하는 presentation 쪽이 add_script_usec로 넣는다.
## 결과 형식에 더한 것(§7.2 v1의 상위 집합 — PHASE2_NOTES_C): samples_1s[](1 s CPU 표본, 요약의 근거), summary{}(기기에서 계산한 참고 요약 —
##   판정 스크립트는 원자료로 다시 계산한다), measurement_note.

signal run_finished

enum Phase { IDLE, WARMUP, MEASURE, DONE, ABORTED }

const FORMAT: String = "boko.perf_result"
const SCHEMA_VERSION: int = 1
const SAMPLE_EVERY_FRAMES: int = 30
const CPU_SAMPLE_INTERVAL_USEC: int = 1000000
const LIVE_FRAMES: int = 120
const SCRIPT_SEGMENTS: Array[StringName] = [&"vm_sim", &"player", &"editor", &"hook"]
const UNSUPPORTED: String = "미지원"
const TOO_FEW_SAMPLES: String = "표본 부족"
const MIB: float = 1048576.0
## frame_cpu_gpu 배열 이름(§7.2 순서)
const FRAME_SERIES: Array[String] = ["cpu_script_ms", "vm_sim_ms", "player_ms", "editor_ms", "hook_ms", "cpu_render_ms", "gpu_render_ms"]

var _source: PerfSource
var _viewports: Array[Dictionary] = []          # {"name": String, "rid": RID}
var _phase: Phase = Phase.IDLE
var _bench_id: String = ""
var _rep: int = 0
var _warmup_usec: int = 0
var _window_usec: int = 0
var _phase_start_usec: int = -1
var _measure_start_usec: int = -1
var _measure_end_usec: int = -1
var _next_cpu_sample_usec: int = 0
var _last_frame_usec: int = -1
var _hitch_ms: float = 0.0
var _abort_reason: String = ""
var _frames: int = 0
var _frame_ms: Array[float] = []
var _series: Dictionary = {}                     # FRAME_SERIES 이름 → Array[float]
var _samples: Array[Dictionary] = []
var _samples_1s: Array[Dictionary] = []
var _marks: Array[Dictionary] = []
var _segment_usec: Dictionary = {}               # 이번 프레임 계측 구간 합(StringName → int)
var _vm_steps_this_frame: int = 0
# 실시간 고리 버퍼(오버레이)
var _live_frame_ms: Array[float] = []
var _live_gpu_nonzero: int = 0
var _live_last: Dictionary = {}


func _init(source: PerfSource) -> void:
	_source = source
	_reset_segments()
	_live_last = {"cpu_render_ms": 0.0, "gpu_render_ms": 0.0, "cpu_script_ms": 0.0, "vm_sim_ms": 0.0, "player_ms": 0.0,
			"editor_ms": 0.0, "hook_ms": 0.0, "vm_steps": 0}


func source() -> PerfSource:
	return _source


func now_usec() -> int:
	return _source.now_usec()


## 그려지는 뷰포트를 등록하고 렌더 시간 측정을 켠다(루트·퍼즐 SubViewport 등 — §1.3 측정 방법 1). 같은 이름이면 바꾼다.
func register_viewport(viewport_name: String, viewport_rid: RID) -> void:
	unregister_viewport(viewport_name)
	_source.set_measure_render_time(viewport_rid, true)
	_viewports.append({"name": viewport_name, "rid": viewport_rid})


func unregister_viewport(viewport_name: String) -> void:
	for i: int in range(_viewports.size() - 1, -1, -1):
		if String(_viewports[i]["name"]) == viewport_name:
			_source.set_measure_render_time(_viewports[i]["rid"] as RID, false)
			_viewports.remove_at(i)


func measured_viewport_names() -> Array[String]:
	var out: Array[String] = []
	for v: Dictionary in _viewports:
		out.append(String(v["name"]))
	return out


## 스크립트 계측 구간 시간을 이번 프레임에 더한다. segment ∈ SCRIPT_SEGMENTS(모르는 이름은 무시 — 합에도 넣지 않는다).
func add_script_usec(segment: StringName, usec: int) -> void:
	if _segment_usec.has(segment) and usec > 0:
		_segment_usec[segment] = int(_segment_usec[segment]) + usec


## 퍼즐 화면이 이번 프레임에 돌린 VM 단계 수(오버레이 "VM 단계/프레임" 행 — P3부터 값이 생긴다)
func set_vm_steps_this_frame(steps: int) -> void:
	_vm_steps_this_frame = maxi(steps, 0)


## 측정 실행 시작 — 다음 frame()부터 워밍업. 이전 실행 기록은 지운다.
func start_run(bench_id: String, rep: int, warmup_s: float, window_s: float) -> void:
	_bench_id = bench_id
	_rep = rep
	_warmup_usec = maxi(int(warmup_s * 1000000.0), 0)
	_window_usec = maxi(int(window_s * 1000000.0), 1)
	_phase = Phase.WARMUP
	_phase_start_usec = -1
	_measure_start_usec = -1
	_measure_end_usec = -1
	_hitch_ms = 0.0
	_abort_reason = ""
	_frames = 0
	_frame_ms.clear()
	_series.clear()
	for k: String in FRAME_SERIES:
		var arr: Array[float] = []
		_series[k] = arr
	_samples.clear()
	_samples_1s.clear()
	_marks.clear()


## 대본 오류 등으로 실행을 멈춘다 → result = ABORTED
func abort(reason: String) -> void:
	if _phase == Phase.WARMUP or _phase == Phase.MEASURE:
		_phase = Phase.ABORTED
		_abort_reason = reason
		run_finished.emit()


func is_running() -> bool:
	return _phase == Phase.WARMUP or _phase == Phase.MEASURE


func is_measuring() -> bool:
	return _phase == Phase.MEASURE


func is_finished() -> bool:
	return _phase == Phase.DONE or _phase == Phase.ABORTED


func phase() -> Phase:
	return _phase


## 측정 창 시작 뒤 경과 초(측정 전이면 0) — 결정적 대본(카메라·보코 경로)이 이 값의 함수로 움직인다(§7.1).
func measure_elapsed_s() -> float:
	if _measure_start_usec < 0:
		return 0.0
	var end_usec: int = _measure_end_usec if _measure_end_usec >= 0 else _last_frame_usec
	return maxf(float(end_usec - _measure_start_usec) / 1000000.0, 0.0)


## 표식(§1.2 BOKO_MARK와 같은 이름) — t_ms = 엔진 시계(now_usec ÷ 1000)
func mark(mark_name: String, args: Dictionary = {}) -> void:
	_marks.append({"name": mark_name, "t_ms": int(floor(float(_source.now_usec()) / 1000.0)), "args": args.duplicate()})


## 매 프레임 한 번(주인 노드의 _process).
func frame() -> void:
	var now: int = _source.now_usec()
	var dt_ms: float = -1.0
	if _last_frame_usec >= 0:
		dt_ms = float(now - _last_frame_usec) / 1000.0
	_last_frame_usec = now
	var cpu_render: float = _source.frame_setup_cpu_ms()
	var gpu_render: float = 0.0
	for v: Dictionary in _viewports:
		cpu_render += _source.viewport_render_cpu_ms(v["rid"] as RID)
		gpu_render += _source.viewport_render_gpu_ms(v["rid"] as RID)
	var seg_ms: Dictionary = {}
	var script_ms: float = 0.0
	for s: StringName in SCRIPT_SEGMENTS:
		var ms: float = float(int(_segment_usec[s])) / 1000.0
		seg_ms[s] = ms
		script_ms += ms
	_live_push(dt_ms, cpu_render, gpu_render, script_ms, seg_ms)
	match _phase:
		Phase.WARMUP:
			if _phase_start_usec < 0:
				_phase_start_usec = now
			elif dt_ms >= 0.0:
				_hitch_ms = maxf(_hitch_ms, dt_ms)
			if now - _phase_start_usec >= _warmup_usec:
				_phase = Phase.MEASURE
				_measure_start_usec = now
				_next_cpu_sample_usec = now
				_take_sample(now)
				_take_cpu_sample(now)
				_next_cpu_sample_usec = now + CPU_SAMPLE_INTERVAL_USEC
		Phase.MEASURE:
			_frames += 1
			_frame_ms.append(_r3(dt_ms))
			(_series["cpu_script_ms"] as Array).append(_r3(script_ms))
			(_series["vm_sim_ms"] as Array).append(_r3(float(seg_ms[&"vm_sim"])))
			(_series["player_ms"] as Array).append(_r3(float(seg_ms[&"player"])))
			(_series["editor_ms"] as Array).append(_r3(float(seg_ms[&"editor"])))
			(_series["hook_ms"] as Array).append(_r3(float(seg_ms[&"hook"])))
			(_series["cpu_render_ms"] as Array).append(_r3(cpu_render))
			(_series["gpu_render_ms"] as Array).append(_r3(gpu_render))
			if _frames % SAMPLE_EVERY_FRAMES == 0:
				_take_sample(now)
			if now >= _next_cpu_sample_usec:
				_take_cpu_sample(now)
				_next_cpu_sample_usec += CPU_SAMPLE_INTERVAL_USEC
			if now - _measure_start_usec >= _window_usec:
				_phase = Phase.DONE
				_measure_end_usec = now
				run_finished.emit()
		_:
			pass
	_reset_segments()


## 측정 창 전체에서 GPU 값이 하나라도 0보다 크면 true(§1.2). 측정 프레임이 없으면 false.
func gpu_timer_supported() -> bool:
	for x: float in (_series.get("gpu_render_ms", []) as Array):
		if x > 0.0:
			return true
	return false


## boko.perf_result v1(§7.2) — meta: {run_id, started_at_unix, build{}, device{}, settings{}, conditions{}} (없는 칸은 빈 값으로 채운다 —
## 필드가 빠진 결과 = 불완전, PB-T08).
func build_result(meta: Dictionary = {}) -> Dictionary:
	var supported: bool = gpu_timer_supported()
	var frame_cpu_gpu: Dictionary = {}
	for k: String in FRAME_SERIES:
		frame_cpu_gpu[k] = (_series.get(k, []) as Array).duplicate()
	frame_cpu_gpu["measured_viewports"] = measured_viewport_names()
	var result: Dictionary = {
		"format": FORMAT,
		"schema_version": SCHEMA_VERSION,
		"run_id": String(meta.get("run_id", "")),
		"bench_id": _bench_id,
		"rep": _rep,
		"started_at_unix": int(meta.get("started_at_unix", 0)),
		"warmup_s": float(_warmup_usec) / 1000000.0,
		"window_s": float(_window_usec) / 1000000.0,
		"build": _merge_defaults(meta.get("build", {}) as Dictionary, {"core_version": "", "git_commit": "", "git_dirty": false,
				"godot_version": "", "build_kind": "", "export_preset": ""}),
		"device": _merge_defaults(meta.get("device", {}) as Dictionary, {"device_id": "", "class": "", "os": "", "cpu": "",
				"threads": 0, "ram_mib": 0, "gpu": "", "gpu_driver": "", "video_api_line": "", "rendering_driver": "", "display": "",
				"os_scale_percent": 0}),
		"settings": _merge_defaults(meta.get("settings", {}) as Dictionary, {"quality": "", "resolution": "", "window_mode": "",
				"vsync": true, "max_fps": 0, "ui_scale": 1.0, "render_scale": 1.0, "measurement": "real_use"}),
		"conditions": _merge_defaults(meta.get("conditions", {}) as Dictionary, {"load_avg_1m_before": -1.0,
				"other_godot_processes": -1, "power": "", "notes": ""}),
		"gpu_timer_supported": supported,
		"frames": _frames,
		"frame_ms": _frame_ms.duplicate(),
		"first_entry_hitch_ms": _r3(_hitch_ms),
		"samples": _samples.duplicate(true),
		"samples_1s": _samples_1s.duplicate(true),
		"frame_cpu_gpu": frame_cpu_gpu,
		"marks": _marks.duplicate(true),
		"summary": summary(),
		"result": "COMPLETED" if _phase == Phase.DONE else "ABORTED",
	}
	if _phase != Phase.DONE:
		result["abort_reason"] = _abort_reason if not _abort_reason.is_empty() else "not_finished"
	if meta.has("measurement_note"):
		result["measurement_note"] = String(meta["measurement_note"])
	return result


## 기기에서 계산한 참고 요약(§1.2 정의 — 백분위는 최근접 순위법). GPU 타이머 미지원이면 gpu_render_ms = "미지원".
func summary() -> Dictionary:
	var elapsed_s: float = measure_elapsed_s()
	var out: Dictionary = {
		"fps_avg": _r3(float(_frames) / elapsed_s) if elapsed_s > 0.0 else 0.0,
		"frame_ms_p50": _r3(percentile(_frame_ms, 0.50)),
		"frame_ms_p95": _r3(percentile(_frame_ms, 0.95)),
		"frame_ms_p99": _r3(percentile(_frame_ms, 0.99)),
		"frame_ms_max": _r3(_max_of(_frame_ms)),
		"low1_fps": low1_fps(_frame_ms),
		"hitches_50ms": _count_over(_frame_ms, 50.0),
		"draw_calls_med": _median_field(_samples, "draw_calls"),
		"primitives_med": _median_field(_samples, "primitives"),
		"objects_med": _median_field(_samples, "objects"),
		"static_mem_peak_mib": _r3(float(_source.static_mem_max_bytes()) / MIB),
		"video_mem_peak_mib": _max_field(_samples, "video_mib"),
		"texture_mem_mib": _max_field(_samples, "texture_mib"),
		"buffer_mem_mib": _max_field(_samples, "buffer_mib"),
		"cpu_process_ms_1s": _stats(_field_values(_samples_1s, "cpu_process_ms_1s")),
		"cpu_physics_ms_1s": _stats(_field_values(_samples_1s, "cpu_physics_ms_1s")),
	}
	for k: String in FRAME_SERIES:
		if k == "gpu_render_ms":
			continue
		out[k] = _stats(_series.get(k, []) as Array)
	out["gpu_render_ms"] = _stats(_series.get("gpu_render_ms", []) as Array) if gpu_timer_supported() else UNSUPPORTED
	return out


## 오버레이용 지금 값(PB-T09 행의 원천). frame_ms_p50·recent_max = 최근 LIVE_FRAMES 프레임.
func snapshot() -> Dictionary:
	var fps: float = _source.engine_fps()
	return {
		"fps": _r3(fps),
		"frame_ms_p50": _r3(percentile(_live_frame_ms, 0.50)),
		"frame_ms_recent_max": _r3(_max_of(_live_frame_ms)),
		"cpu_process_ms": _r3(_source.process_time_s() * 1000.0),
		"cpu_physics_ms": _r3(_source.physics_time_s() * 1000.0),
		"cpu_script_ms": float(_live_last["cpu_script_ms"]),
		"vm_sim_ms": float(_live_last["vm_sim_ms"]),
		"player_ms": float(_live_last["player_ms"]),
		"editor_ms": float(_live_last["editor_ms"]),
		"hook_ms": float(_live_last["hook_ms"]),
		"cpu_render_ms": float(_live_last["cpu_render_ms"]),
		"gpu_render_ms": float(_live_last["gpu_render_ms"]),
		"gpu_timer_supported": _live_gpu_nonzero > 0,
		"draw_calls": _source.draw_calls(),
		"primitives": _source.primitives(),
		"static_mib": _r3(float(_source.static_mem_bytes()) / MIB),
		"video_mib": _r3(float(_source.video_mem_bytes()) / MIB),
		"nodes": _source.node_count(),
		"vm_steps": int(_live_last["vm_steps"]),
		"measured_viewports": measured_viewport_names(),
	}


## JSON 글(한 줄). 파일 쓰기는 호출자(실행기) 몫.
static func to_json_text(result: Dictionary) -> String:
	return JSON.stringify(result)


## 최근접 순위법: 정렬 후 ceil(p × n)번째(1부터). 비었으면 0.
static func percentile(values: Array, p: float) -> float:
	if values.is_empty():
		return 0.0
	var sorted: Array = values.duplicate()
	sorted.sort()
	var idx: int = clampi(int(ceil(p * float(sorted.size()))) - 1, 0, sorted.size() - 1)
	return float(sorted[idx])


## 1000 / (가장 느린 1 %의 평균). 프레임 100개 미만이면 "표본 부족"(§1.2).
static func low1_fps(frame_ms: Array) -> Variant:
	if frame_ms.size() < 100:
		return TOO_FEW_SAMPLES
	var sorted: Array = frame_ms.duplicate()
	sorted.sort()
	var k: int = maxi(int(ceil(float(sorted.size()) / 100.0)), 1)
	var total: float = 0.0
	for i: int in range(sorted.size() - k, sorted.size()):
		total += float(sorted[i])
	var mean_ms: float = total / float(k)
	return _r3(1000.0 / mean_ms) if mean_ms > 0.0 else 0.0


# ------------------------------------------------------------------------------------------------
func _take_sample(now: int) -> void:
	_samples.append({
		"t_s": _r3(float(now - _measure_start_usec) / 1000000.0),
		"draw_calls": _source.draw_calls(),
		"primitives": _source.primitives(),
		"objects": _source.objects_in_frame(),
		"static_mib": _r3(float(_source.static_mem_bytes()) / MIB),
		"video_mib": _r3(float(_source.video_mem_bytes()) / MIB),
		"texture_mib": _r3(float(_source.texture_mem_bytes()) / MIB),
		"buffer_mib": _r3(float(_source.buffer_mem_bytes()) / MIB),
		"nodes": _source.node_count(),
		"objects_total": _source.object_count(),
		"resources": _source.resource_count(),
		"orphans": _source.orphan_node_count(),
		"cpu_process_ms_1s": _r3(_source.process_time_s() * 1000.0),
		"cpu_physics_ms_1s": _r3(_source.physics_time_s() * 1000.0),
	})


func _take_cpu_sample(now: int) -> void:
	_samples_1s.append({
		"t_s": _r3(float(now - _measure_start_usec) / 1000000.0),
		"cpu_process_ms_1s": _r3(_source.process_time_s() * 1000.0),
		"cpu_physics_ms_1s": _r3(_source.physics_time_s() * 1000.0),
	})


func _live_push(dt_ms: float, cpu_render: float, gpu_render: float, script_ms: float, seg_ms: Dictionary) -> void:
	if dt_ms >= 0.0:
		_live_frame_ms.append(dt_ms)
		if _live_frame_ms.size() > LIVE_FRAMES:
			_live_frame_ms.pop_front()
	if gpu_render > 0.0:
		_live_gpu_nonzero = LIVE_FRAMES
	elif _live_gpu_nonzero > 0:
		_live_gpu_nonzero -= 1
	_live_last = {"cpu_render_ms": _r3(cpu_render), "gpu_render_ms": _r3(gpu_render), "cpu_script_ms": _r3(script_ms),
			"vm_sim_ms": _r3(float(seg_ms[&"vm_sim"])), "player_ms": _r3(float(seg_ms[&"player"])),
			"editor_ms": _r3(float(seg_ms[&"editor"])), "hook_ms": _r3(float(seg_ms[&"hook"])), "vm_steps": _vm_steps_this_frame}


func _reset_segments() -> void:
	for s: StringName in SCRIPT_SEGMENTS:
		_segment_usec[s] = 0
	_vm_steps_this_frame = 0


static func _merge_defaults(given: Dictionary, defaults: Dictionary) -> Dictionary:
	var out: Dictionary = defaults.duplicate(true)
	for k: Variant in given.keys():
		out[k] = given[k]
	return out


static func _stats(values: Array) -> Dictionary:
	return {"median": _r3(percentile(values, 0.50)), "p95": _r3(percentile(values, 0.95)), "max": _r3(_max_of(values)),
			"n": values.size()}


static func _field_values(rows: Array, key: String) -> Array:
	var out: Array = []
	for r: Variant in rows:
		out.append(float((r as Dictionary).get(key, 0.0)))
	return out


static func _median_field(rows: Array, key: String) -> float:
	return _r3(percentile(_field_values(rows, key), 0.50))


static func _max_field(rows: Array, key: String) -> float:
	return _r3(_max_of(_field_values(rows, key)))


static func _max_of(values: Array) -> float:
	var m: float = 0.0
	for x: Variant in values:
		m = maxf(m, float(x))
	return m


static func _count_over(values: Array, limit: float) -> int:
	var n: int = 0
	for x: Variant in values:
		if float(x) > limit:
			n += 1
	return n


static func _r3(x: float) -> float:
	return snappedf(x, 0.001)
