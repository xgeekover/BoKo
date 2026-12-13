class_name BoardFrame
extends Panel
## 퍼즐 화면의 보드 사각형(ARCHITECTURE v0.9.5 §7.2 — UI_UX_SPEC §4.3·§4.4 표의 BoardFrame 칸, Queen D-056 C-8). P3-C 단계 2.
## BoardTexture(TextureRect) + BoardViewport(SubViewport, own_world_3d) + BoardOverlay를 품고, SubViewport 물리 크기
## (사각형 논리 크기 × 캔버스 최종 배율 × render_scale)·PERFORMANCE_PLAN §5.10 SV-1 픽셀 상한·SV-2 갱신 빈도·100 ms 디바운스를 맡는다.
## `SubViewportContainer(stretch)`는 쓰지 않는다(BRIEF §8 B4). 공개 API = ARCHITECTURE v0.9.6 §7.2(Queen D-057 CR-9) + 보조(아래 N-C).
##
## SV-1: 계산한 w × h가 품질별 상한(low 1.0 · medium 2.1 · high 3.7 MP — 1 MP = 1,000,000 px, QualityPresets 표)을 넘으면
##   render_scale_eff = render_scale × √(상한 ÷ (w × h))로 가로·세로를 같은 비율로 줄이고 내림(상한을 넘지 않게) — TextureRect가 늘려 보여 준다.
## SV-2(C-9 — PERFORMANCE_PLAN이 정본): &"running" = 매 프레임(UPDATE_ALWAYS) · &"editing" = low·medium 30 Hz(60 FPS의 두 프레임에 한 번
##   UPDATE_ONCE, 그 사이 DISABLED) / high 매 프레임 / 움직임 줄이기면 상태가 바뀔 때 한 번(ONCE) · &"suspended"(모달 아래)·트리 일시정지 = DISABLED
##   (마지막 그림 유지). 일시정지는 트리에서 읽기만 한다(쓰기는 Main 하나 — R-18).
## 갱신 시점: resized·루트 size_changed → 100 ms 디바운스(연속 창 끌기), 품질 변경(set_quality) = 바로.
## (P3-V 단계 3) 움직임 줄이기 편집 중 한 번 그리기는 크기가 바뀔 때·퍼즐 씬이 들어올 때·화면이 부를 때(request_redraw)도 다시 건다.
## (P3-J 단계 6 — SV-2 ① · R-β B22) 퍼즐 시작 소개(카메라 이동·목표 반짝임) 동안은 편집 중이어도 매 프레임(set_live — 화면이 PuzzleStage에
##   is_intro_playing()을 물어 켜고 끈다). 30 Hz·움직임 줄이기 ONCE 때문에 소개 반짝임이 빠지지 않게. 모달 아래·트리 일시정지는 그대로 멈춤.

const RENDER_STATES: Array[StringName] = [&"running", &"editing", &"suspended"]
const MIN_PX: int = 64
const DEBOUNCE_SEC: float = 0.1
const PIXELS_PER_MP: float = 1000000.0
const NOMINAL_FPS: float = 60.0            # "두 프레임에 한 번" = 60 FPS 기준 30 Hz

## 시험·개발 보조(UIManager.window_size_override와 같은 종류): 0이 아니면 캔버스 최종 배율 대신 이 값(headless 창은 크기를 흉내 낼 수 없다)
var canvas_scale_override: float = 0.0

var _texture: TextureRect = null
var _viewport: SubViewport = null
var _overlay: BoardOverlay = null
var _timer: Timer = null
var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _render_scale: float = 1.0
var _cap_px: float = 0.0
var _edit_every: int = 2                   # 편집 중 몇 프레임에 한 번(0 = 매 프레임)
var _render_state: StringName = &"editing"
var _reduce_motion: bool = false
var _live: bool = false                    # 소개 중 — 편집 상태여도 매 프레임
var _tree_paused: bool = false
var _frame: int = 0
var _render_size: Vector2i = Vector2i.ZERO
var _services: AppServices = null
var resize_count: int = 0                  # 실제로 SubViewport 크기를 다시 계산한 횟수(디바운스 시험·진단)


func _init() -> void:
	name = "BoardFrame"
	clip_contents = true
	_texture = TextureRect.new()
	_texture.name = "BoardTexture"
	_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_texture.stretch_mode = TextureRect.STRETCH_SCALE
	_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_texture)
	_viewport = SubViewport.new()
	_viewport.name = "BoardViewport"
	_viewport.own_world_3d = true
	_viewport.transparent_bg = false
	_viewport.handle_input_locally = false
	_viewport.size = Vector2i(MIN_PX, MIN_PX)
	add_child(_viewport)
	_viewport.child_entered_tree.connect(_on_3d_child_entered)
	_overlay = BoardOverlay.new()
	_overlay.name = "BoardOverlay"
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_overlay)
	_timer = Timer.new()
	_timer.name = "ResizeDebounce"
	_timer.one_shot = true
	_timer.wait_time = DEBOUNCE_SEC
	_timer.timeout.connect(update_render_size)
	add_child(_timer)
	set_quality(QualityPresets.DEFAULT_QUALITY)


func _ready() -> void:
	_texture.texture = _viewport.get_texture()
	resized.connect(_queue_resize)
	var root: Viewport = get_viewport()
	if root != null and not root.size_changed.is_connected(_queue_resize):
		root.size_changed.connect(_queue_resize)
	update_render_size()
	_apply_update_mode()


func _exit_tree() -> void:
	var root: Viewport = get_viewport()
	if root != null and root.size_changed.is_connected(_queue_resize):
		root.size_changed.disconnect(_queue_resize)
	if _services != null and _services.events != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)


# ------------------------------------------------------------------ 정본 API(CR-9)

func get_board_viewport() -> SubViewport:
	return _viewport


func get_overlay() -> BoardOverlay:
	return _overlay


## SV-2 세 경우: &"running"(매 프레임) | &"editing"(low·medium 30 Hz / high 매 프레임) | &"suspended"(모달 아래·트리 일시정지 — 멈춤)
func set_render_state(state: StringName) -> void:
	if not RENDER_STATES.has(state):
		return
	_render_state = state
	_frame = 0
	_apply_update_mode()


## 지금 SubViewport 물리 크기(SV-1 상한 적용 뒤 — TEST_PLAN PB-T10)
func get_render_size() -> Vector2i:
	return _render_size


# ------------------------------------------------------------------ 보조(정본에 없는 이름 — 메모 N-C)

## 설정을 따라가게 묶는다(display.quality·accessibility.reduce_motion, settings_changed에 다시). 화면(P3-V)이 setup에서 부른다
func bind_services(services: AppServices) -> void:
	_services = services
	_overlay.bind_services(services)                     # (P6-ED 1b CR-AX-2) 힌트 카드·실패 패널 🔊
	if services != null and services.events != null and not services.events.settings_changed.is_connected(_on_settings_changed):
		services.events.settings_changed.connect(_on_settings_changed)
	_read_settings()


## 품질(PERFORMANCE_PLAN §6 퍼즐 SubViewport 칸 — render_scale·픽셀 상한·편집 중 갱신 + 3D MSAA). 바로 다시 계산
func set_quality(quality: StringName) -> void:
	_quality = QualityPresets.normalize(quality)
	var v: Dictionary = QualityPresets.values(_quality)
	_render_scale = float(v["puzzle_render_scale"])
	_cap_px = float(v["puzzle_pixel_cap_mp"]) * PIXELS_PER_MP
	var hz: int = int(v["puzzle_edit_update_hz"])
	_edit_every = 0 if hz <= 0 else maxi(1, roundi(NOMINAL_FPS / float(hz)))
	_viewport.msaa_3d = v["msaa_3d"] as Viewport.MSAA
	update_render_size()
	_apply_update_mode()


func get_quality() -> StringName:
	return _quality


## 움직임 줄이기(UX-R20·SV-2 ②): 편집 중에는 상태가 바뀔 때만 다시 그린다
func set_reduce_motion(enabled: bool) -> void:
	_reduce_motion = enabled
	_apply_update_mode()


## (보조 — B22) 퍼즐 시작 소개 동안 매 프레임 그리기(편집 상태 30 Hz·움직임 줄이기 ONCE를 잠시 덮는다)
func set_live(on: bool) -> void:
	if on == _live:
		return
	_live = on
	_apply_update_mode()


func is_live() -> bool:
	return _live


## 한 번 더 그리기(P3-V): 움직임 줄이기 + 편집 중은 "상태가 바뀔 때 한 번(ONCE)"이라 크기·3D 내용(퍼즐 씬이 들어옴)·카메라가 바뀌어도
## 다시 그리지 않으면 옛 그림(또는 빈 회색)이 남는다 → 그때 ONCE를 다시 건다. 다른 경우는 이미 계속 그리므로 아무것도 하지 않는다
func request_redraw() -> void:
	if _render_state == &"editing" and _reduce_motion and not _tree_paused and not _live:
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


## 지금 SubViewport 갱신 모드(시험·진단)
func get_update_mode() -> SubViewport.UpdateMode:
	return _viewport.render_target_update_mode


## 한 프레임 진행(_process 본체 — 시험은 트리 프레임 없이 이것을 부른다): 편집 중 30 Hz의 ONCE/DISABLED 교대, 트리 일시정지 읽기
func step_frame() -> void:
	if is_inside_tree():
		var paused_now: bool = get_tree().paused
		if paused_now != _tree_paused:
			_tree_paused = paused_now
			_apply_update_mode()
	if _render_state != &"editing" or _tree_paused or _reduce_motion or _edit_every <= 1 or _live:
		return
	_frame += 1
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE if _frame % _edit_every == 0 else SubViewport.UPDATE_DISABLED


## SubViewport 물리 크기 다시 계산(디바운스 끝·품질 변경·처음)
func update_render_size() -> void:
	var cs: Vector2 = Vector2.ONE * canvas_scale_override
	if canvas_scale_override <= 0.0:
		cs = get_viewport().get_final_transform().get_scale() if is_inside_tree() else Vector2.ONE
	_render_size = capped_size(size * cs * _render_scale, _cap_px)
	_viewport.size = _render_size
	resize_count += 1
	request_redraw()


## SV-1: 물리 픽셀 크기 px(w, h)가 cap_px(0 = 상한 없음)를 넘으면 같은 비율로 줄여 내림, 아니면 반올림. 한 변 ≥ MIN_PX
static func capped_size(px: Vector2, cap_px: float) -> Vector2i:
	var w: float = maxf(px.x, 0.0)
	var h: float = maxf(px.y, 0.0)
	if cap_px > 0.0 and w * h > cap_px:
		var f: float = sqrt(cap_px / (w * h))
		return Vector2i(maxi(MIN_PX, floori(w * f)), maxi(MIN_PX, floori(h * f)))
	return Vector2i(maxi(MIN_PX, roundi(w)), maxi(MIN_PX, roundi(h)))


# ------------------------------------------------------------------

func _process(_delta: float) -> void:
	step_frame()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_tree_paused = true
		_apply_update_mode()
	elif what == NOTIFICATION_UNPAUSED:
		_tree_paused = false
		_apply_update_mode()


func _on_3d_child_entered(_node: Node) -> void:
	request_redraw()


func _queue_resize() -> void:
	if _timer.is_inside_tree():
		_timer.start(DEBOUNCE_SEC)
	else:
		update_render_size()


func _apply_update_mode() -> void:
	var mode: SubViewport.UpdateMode = SubViewport.UPDATE_ALWAYS
	if _tree_paused or _render_state == &"suspended":
		mode = SubViewport.UPDATE_DISABLED
	elif _render_state == &"editing":
		if _live:
			mode = SubViewport.UPDATE_ALWAYS         # 소개 중(카메라 이동·반짝임 — SV-2 ①)
		elif _reduce_motion:
			mode = SubViewport.UPDATE_ONCE          # 상태가 바뀐 이번 한 번만
		elif _edit_every > 1:
			mode = SubViewport.UPDATE_ONCE          # 30 Hz: 이번 프레임 그리고 step_frame이 교대
		else:
			mode = SubViewport.UPDATE_ALWAYS        # high: 편집 중에도 매 프레임
	_viewport.render_target_update_mode = mode


func _read_settings() -> void:
	if _services == null or _services.settings == null or not _services.settings.is_loaded():
		return
	var s: SettingsData = _services.settings.get_settings()
	var q: Variant = s.get_value("display", "quality")
	_reduce_motion = bool(s.get_value("accessibility", "reduce_motion"))
	set_quality(StringName(String(q)) if q != null else QualityPresets.DEFAULT_QUALITY)


func _on_settings_changed(section: StringName) -> void:
	if section == &"display" or section == &"accessibility":
		_read_settings()
