class_name PerfOverlay
extends Control
## 개발용 성능 오버레이 T-10(PERFORMANCE_PLAN §1.3·§2.1, REQ-PERF-009 — TEST_PLAN PB-T09). Main의 `DebugRoot`(CanvasLayer 100) 자식.
## **디버그·벤치 빌드만**: create_if_allowed(profile, …)가 release·test 프로필이면 null — 릴리스 빌드에는 만들어지지 않는다.
##   (벤치 실행기는 측정 중 이 오버레이를 만들지 않는다 — 벤치 결과는 파일만, §1.3. 벤치 빌드에서 측정 밖 F3 확인용으로만 허용 — ADR-0026)
## 행(ROW_IDS 순서): FPS · 프레임 ms(p50·최근 최대) · CPU 프로세스 · CPU 물리 · CPU 스크립트(VM·플레이어·편집기·훅) · CPU 렌더 ·
##   GPU 렌더 ms 또는 "GPU 타이머 미지원" · draw call · 메모리(정적·비디오) · 노드 수 · VM 단계/프레임 · OS 수준 안내(엔진 밖 → 벤치 보고서).
## 켜고 끄기: 입력 액션 `debug_overlay`(F3 — project.godot에 이미 배정, ADR-0026 정정 줄: 반응은 디버그·벤치 빌드에서만 = 이 노드가 있을 때만).
##   handle_toggle_input = false로 두면 이 노드는 키를 읽지 않고, 부르는 쪽(InputManager 등)이 toggle()을 부른다(같은 키를 두 번 처리하지 않게).
## 표본기: 주지 않으면 자기 PerfSampler(GodotPerfSource)를 만들고 매 _process에 frame()을 부른다. 받은 표본기는 구동하지 않는다(주인이 구동).
## 보이는 동안만 루트 뷰포트 렌더 시간 측정을 켠다(측정 자체 비용 — BENCH-00). 이 파일의 글은 개발자용이라 번역 키를 쓰지 않는다
## (i18n_check 대상 밖 `presentation/app/debug/**` — ADR-0008 결정 6).

const ALLOWED_PROFILES: Array[StringName] = [&"debug", &"dev_scene", &"bench"]
const ROW_IDS: Array[StringName] = [&"fps", &"frame_ms", &"cpu_process", &"cpu_physics", &"cpu_script", &"cpu_render", &"gpu_render",
		&"draw_calls", &"memory", &"nodes", &"vm_steps", &"os_usage"]
const GPU_UNSUPPORTED_TEXT: String = "GPU 타이머 미지원(이 렌더러·드라이버)"
const TOGGLE_ACTION: StringName = &"debug_overlay"
const REFRESH_SEC: float = 0.25
const FONT_SIZE: int = 18

var handle_toggle_input: bool = true

var _sampler: PerfSampler = null
var _drives_sampler: bool = false
var _labels: Dictionary = {}          # row id → Label
var _since_refresh: float = 0.0
var _root_registered: bool = false


## 프로필이 디버그·벤치일 때만 오버레이를 만든다(그 밖 = null). sampler를 주지 않으면 자기 표본기를 만들어 구동한다.
static func create_if_allowed(profile: StringName, sampler: PerfSampler = null) -> PerfOverlay:
	if not ALLOWED_PROFILES.has(profile):
		return null
	var o := PerfOverlay.new()
	o.setup(sampler)
	return o


func setup(sampler: PerfSampler = null) -> void:
	_drives_sampler = sampler == null
	_sampler = sampler if sampler != null else PerfSampler.new(GodotPerfSource.new())
	name = "PerfOverlay"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build()
	refresh()


func sampler() -> PerfSampler:
	return _sampler


func drives_sampler() -> bool:
	return _drives_sampler


func row_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in ROW_IDS:
		if _labels.has(id):
			out.append(id)
	return out


func row_text(id: StringName) -> String:
	return (_labels[id] as Label).text if _labels.has(id) else ""


func toggle() -> void:
	set_shown(not visible)


func set_shown(shown: bool) -> void:
	visible = shown
	_sync_root_measure()
	if shown:
		refresh()


## 행 글을 지금 값으로 다시 쓴다(보이는 동안 REFRESH_SEC마다 자동).
func refresh() -> void:
	if _sampler == null:
		return
	var s: Dictionary = _sampler.snapshot()
	_set_row(&"fps", "FPS %.1f" % float(s["fps"]))
	_set_row(&"frame_ms", "프레임 ms  p50 %.2f · 최근 최대 %.2f" % [float(s["frame_ms_p50"]), float(s["frame_ms_recent_max"])])
	_set_row(&"cpu_process", "CPU 프로세스 %.2f ms (1초 구간)" % float(s["cpu_process_ms"]))
	_set_row(&"cpu_physics", "CPU 물리 %.2f ms (1초 구간)" % float(s["cpu_physics_ms"]))
	_set_row(&"cpu_script", "CPU 스크립트 %.2f ms  (VM %.2f · 플레이어 %.2f · 편집기 %.2f · 훅 %.2f)" % [float(s["cpu_script_ms"]),
			float(s["vm_sim_ms"]), float(s["player_ms"]), float(s["editor_ms"]), float(s["hook_ms"])])
	_set_row(&"cpu_render", "CPU 렌더 %.2f ms" % float(s["cpu_render_ms"]))
	if bool(s["gpu_timer_supported"]):
		_set_row(&"gpu_render", "GPU 렌더 %.2f ms" % float(s["gpu_render_ms"]))
	else:
		_set_row(&"gpu_render", GPU_UNSUPPORTED_TEXT)
	_set_row(&"draw_calls", "draw call %d · 프리미티브 %d" % [int(s["draw_calls"]), int(s["primitives"])])
	_set_row(&"memory", "메모리 정적 %.1f MiB · 비디오 %.1f MiB" % [float(s["static_mib"]), float(s["video_mib"])])
	_set_row(&"nodes", "노드 %d" % int(s["nodes"]))
	_set_row(&"vm_steps", "VM 단계/프레임 %d" % int(s["vm_steps"]))
	_set_row(&"os_usage", "OS CPU %·GPU 사용률 = 게임 밖에서 잰다(벤치 보고서)")


func _ready() -> void:
	_sync_root_measure()


func _exit_tree() -> void:
	if _root_registered and _sampler != null:
		_sampler.unregister_viewport("root")
		_root_registered = false


func _process(delta: float) -> void:
	if _drives_sampler and _sampler != null:
		_sampler.frame()
	if not visible:
		return
	_since_refresh += delta
	if _since_refresh >= REFRESH_SEC:
		_since_refresh = 0.0
		refresh()


func _unhandled_input(event: InputEvent) -> void:
	if handle_toggle_input and event.is_action_pressed(TOGGLE_ACTION):
		toggle()
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------------------------------------
func _build() -> void:
	if not _labels.is_empty():
		return
	var t := Theme.new()
	t.default_font = ThemeFactory.fonts()["body"] as Font   # 기본 글꼴에는 한글이 없다(BRIEF §8)
	t.default_font_size = FONT_SIZE
	theme = t
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.0, 0.0, 0.0, 0.6)
	bg.set_content_margin_all(8.0)
	panel.add_theme_stylebox_override(&"panel", bg)
	add_child(panel)
	var col := VBoxContainer.new()
	col.name = "Rows"
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(col)
	for id: StringName in ROW_IDS:
		var l := Label.new()
		l.name = String(id)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_color_override(&"font_color", Color.WHITE)
		col.add_child(l)
		_labels[id] = l


func _set_row(id: StringName, text: String) -> void:
	if _labels.has(id):
		(_labels[id] as Label).text = text


func _sync_root_measure() -> void:
	if not _drives_sampler or _sampler == null or not is_inside_tree():
		return
	if visible and not _root_registered:
		_sampler.register_viewport("root", get_viewport().get_viewport_rid())
		_root_registered = true
	elif not visible and _root_registered:
		_sampler.unregister_viewport("root")
		_root_registered = false
