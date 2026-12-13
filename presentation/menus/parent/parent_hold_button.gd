class_name ParentHoldButton
extends Button
## 꾹 누르기 단추(UI_UX_SPEC 10.2절 · WF-11 2절 · WF-14 3절) — 보호자 공간 입구(2초)와 「진행 처음부터」(3초). 보안이 아니라 **아이가 실수로 누르지 않게** 하는 장치다.
## - 누르고 있는 동안 왼쪽 테두리 원이 채워지고, `hold_ms`를 다 채우면 `held`를 **한 번** 보낸다. 손을 떼면(·마우스가 나가면·포커스를 잃으면·숨거나
##   꺼지면) 0으로 돌아간다. 다 채운 뒤에는 손을 한 번 떼야 다시 셀 수 있다(눌러 둔 채 두 번 일어나지 않게).
## - 마우스 왼쪽 단추와 키보드(포커스가 있을 때 `ui_accept` — Space·Enter를 누르고 있기, WF-14 "키보드는 Space를 3 s 누르기")가 같은 길이다:
##   BaseButton이 둘 다 button_down·button_up으로 알린다(키 반복 입력은 엔진이 거른다). `pressed` 신호(짧게 누름)는 쓰지 않는다 — 짧게 누르면 아무 일도 없다.
## - 시간원 = ClockPort(`services.clock` — 시험은 FakeClock으로 정확히 잰다). 시계가 없으면 프레임 delta를 더한다.
## - 색 = 테마 색 묶음 `BokoPalette`(UiTokens.PALETTE_TYPE — 고대비를 따라간다). `danger = true`면 위험 단추(채움 `danger` + 흰 글자 — §7.1 "보호자 공간
##   위험 버튼만"): 그 테마의 SecondaryButton 상자를 복사해 바탕만 바꾼다(새 테마 변형을 만들지 않는다 — 테마는 다른 작업자 소유).
## - 움직임 줄이기: 채워지는 원은 누르는 동안의 진행 표시(꾸밈 움직임이 아님)라 그대로 둔다 — 맥박·튐 같은 꾸밈은 없다.
signal held()
## 진행 비율(0~1) — 바뀔 때마다(시험·안내 글)
signal progress_changed(ratio: float)

const RING_RADIUS: float = 18.0
const RING_TRACK_WIDTH: float = 4.0
const RING_WIDTH: float = 6.0
const RING_SLOT: int = 48           # 원 자리(아이콘 칸) — 글이 길어도 원과 겹치지 않게 투명 아이콘으로 자리를 잡는다
const RING_POINTS: int = 48

var hold_ms: int = 2000
var danger: bool = false

var _clock: ClockPort = null
var _holding: bool = false
var _start_ms: int = 0
var _acc_ms: float = 0.0
var _ratio: float = 0.0
var _fired: bool = false            # 다 채움 — 손을 뗄 때까지 다시 세지 않음
var _styling: bool = false
static var _slot: ImageTexture = null   # 원 자리 투명 아이콘(모든 꾹 단추가 같이 쓴다)


## key = 단추 글 키 · hold_ms = 꾹 누를 시간 · clock = 시간원(없으면 프레임 delta) · danger = 위험 단추 모양
static func create(key: String, p_hold_ms: int, clock: ClockPort, min_size: Vector2, p_danger: bool = false) -> ParentHoldButton:
	var b := ParentHoldButton.new()
	b.text = key
	b.hold_ms = maxi(1, p_hold_ms)
	b.danger = p_danger
	b._clock = clock
	b.theme_type_variation = &"SecondaryButton"
	b.custom_minimum_size = Vector2(maxf(min_size.x, float(UiTokens.TARGET_MIN)), maxf(min_size.y, float(UiTokens.TARGET_MIN)))
	b.focus_mode = Control.FOCUS_ALL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.icon = _slot_texture()
	b.add_theme_constant_override(&"icon_max_width", RING_SLOT)
	b.tooltip_text = "core.parent.hold.tip"
	return b


func _ready() -> void:
	button_down.connect(_on_down)
	button_up.connect(_on_up)
	mouse_exited.connect(_on_lost.bind(&"mouse"))
	focus_exited.connect(_on_lost.bind(&"focus"))
	visibility_changed.connect(_on_visibility)


func _process(delta: float) -> void:
	if _holding:
		if _clock == null:
			_acc_ms += delta * 1000.0
		poll()


## 지금 진행을 다시 잰다(프레임마다 — 시험은 FakeClock을 옮긴 뒤 직접 불러도 된다). 다 채웠으면 held 한 번
func poll() -> void:
	if not _holding or _fired:
		return
	if disabled or not is_visible_in_tree():
		cancel()
		return
	var elapsed: float = float(_clock.now_msec() - _start_ms) if _clock != null else _acc_ms
	_set_ratio(clampf(elapsed / float(hold_ms), 0.0, 1.0))
	if _ratio >= 1.0:
		_fired = true
		_holding = false
		held.emit()


## 누르기를 거둔다(진행 0)
func cancel() -> void:
	_holding = false
	_set_ratio(0.0)


func is_holding() -> bool:
	return _holding


func get_progress() -> float:
	return _ratio


func set_clock(clock: ClockPort) -> void:
	_clock = clock


func _on_down() -> void:
	if disabled:
		return
	_fired = false
	_holding = true
	_acc_ms = 0.0
	_start_ms = _clock.now_msec() if _clock != null else 0
	_set_ratio(0.0)


func _on_up() -> void:
	_fired = false
	cancel()


func _on_lost(_why: StringName) -> void:
	if _holding:
		cancel()


func _on_visibility() -> void:
	if not is_visible_in_tree():
		_fired = false
		cancel()


func _set_ratio(r: float) -> void:
	if is_equal_approx(r, _ratio):
		return
	_ratio = r
	progress_changed.emit(r)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
		_apply_danger_style()


## 위험 단추: 지금 테마의 SecondaryButton 상자를 복사해 바탕 = danger, 글자 = paper(흰색). 고대비면 테두리 그대로(3 px 검정)
func _apply_danger_style() -> void:
	if not danger or _styling:
		return
	_styling = true
	var fill: Color = _palette(&"danger", UiTokens.DANGER)
	var ink: Color = _palette(&"paper", UiTokens.PAPER)
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		remove_theme_stylebox_override(state)
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		var base: StyleBox = get_theme_stylebox(state)
		if base is StyleBoxFlat:
			var sb: StyleBoxFlat = (base as StyleBoxFlat).duplicate() as StyleBoxFlat
			sb.bg_color = fill.darkened(0.12) if state == &"pressed" else (fill.lightened(0.06) if state == &"hover" else fill)
			add_theme_stylebox_override(state, sb)
	for c: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color", &"font_hover_pressed_color"]:
		add_theme_color_override(c, ink)
	_styling = false


func _palette(token: StringName, fallback: Color) -> Color:
	return get_theme_color(token, UiTokens.PALETTE_TYPE) if has_theme_color(token, UiTokens.PALETTE_TYPE) else fallback


## 테두리 원(자리 = 아이콘 칸 가운데): 바탕 고리 + 진행 호(12시에서 시계 방향)
func _draw() -> void:
	var sb: StyleBox = get_theme_stylebox(&"normal")
	var left: float = sb.get_margin(SIDE_LEFT) if sb != null else 12.0
	var center := Vector2(left + float(RING_SLOT) * 0.5, size.y * 0.5)
	var track: Color
	var fill: Color
	if danger:
		track = _palette(&"paper", UiTokens.PAPER)
		track.a = 0.45
		fill = _palette(&"paper", UiTokens.PAPER)
	else:
		track = _palette(&"ink_disabled", UiTokens.INK_DISABLED)
		fill = _palette(&"brand_blue", UiTokens.BRAND_BLUE)
	draw_arc(center, RING_RADIUS, 0.0, TAU, RING_POINTS, track, RING_TRACK_WIDTH, true)
	if _ratio > 0.0:
		draw_arc(center, RING_RADIUS, -PI * 0.5, -PI * 0.5 + TAU * _ratio, RING_POINTS, fill, RING_WIDTH, true)


## 원 자리용 투명 아이콘(단추 배치가 원 칸을 비워 두게) — 한 번 만들어 같이 쓴다
static func _slot_texture() -> ImageTexture:
	if _slot == null:
		var img := Image.create(RING_SLOT, RING_SLOT, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.0, 0.0, 0.0, 0.0))
		_slot = ImageTexture.create_from_image(img)
	return _slot
