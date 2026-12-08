class_name CoachOverlay
extends Control
## 코치 마크 `coach`(UI_UX_SPEC §2.1 #16 · §5.12 · WF-08 §3 — 퍼즐 위 오버레이). 구현 P4-R(단계 3).
## **퍼즐 화면이 직접 띄우는 오버레이**(D-075 CR-S5 — UIManager 모달이 아니다): 모달로 쌓으면 퍼즐 화면이 맨 위가 아니게 되어 보드 그리기가
##   멈추고(BoardFrame suspended) 단축키·누름이 막힌다 — 코치 마크는 아이가 **구멍 안의 대상을 직접 누르게** 하는 안내라서 퍼즐 화면 자식으로 둔다.
##   화면 계약 setup(services, args{stage_id})는 그대로 받는다(UIManager 표 등록은 P4-U — 그 길로 열면 단계 없이 빈 오버레이).
## 그림(§5.12): 대상 바깥을 #1E2A3B 60 %로 어둡게(네 조각 — 구멍 안 누름은 아래 화면으로 간다), 대상 = 모서리 16 밝은 구멍 + 2 px 흰 테두리 +
##   숨쉬는 빛(1.2 s 주기 — 움직임 줄이기면 정지) + 손가락 그림(정지). 보코 말풍선(≤ 30자 — 키 문장) 대상 옆 자동 배치(아래 → 위 → 가운데).
##   대상이 없으면(highlight.ui null·모르는 값·화면에 없음) 어둡게 하지 않고 말풍선만(§5.12 "모르는 값 = 강조 없이 말풍선만").
##   오른쪽 위 「⏭ 건너뛰기」(64 높이) 항상 · tap 단계는 말풍선 안 [다음]. 진행 규칙(advance_on)은 TutorialDirector(presentation/editor) 몫.
## 대상 ID 표 TARGETS = DATA_MODEL §7.12 presets.json `tutorial_targets`와 같은 이름 집합(Queen D-076 Q-S10 — 시험이 대조, `*` = 그 자리의 ID).

signal skip_pressed()
signal next_pressed()

## presets.json tutorial_targets와 같은 이름(UI_UX_SPEC §5.12) — 이름 해석은 CodingEditorScreen.coach_target
const TARGETS: PackedStringArray = ["palette", "palette_block:*", "program_area", "program_start", "program_end", "insert_cursor",
		"program_node:*", "param_chip:*:*", "block_counter", "undo_button", "trash",
		"run_button", "step_button", "stop_button", "reset_button", "speed_toggle", "hint_button",
		"mission_button", "guide_button", "goal_chips", "pause_button",
		"board", "board_actor", "camera_buttons"]
const DIM := Color(0.1176, 0.1647, 0.2314, 0.6)
const HOLE_PAD: float = 8.0
const HOLE_RADIUS: float = 16.0
const BUBBLE_MAX_W: float = 560.0
const SKIP_SIZE := Vector2(220.0, 64.0)
const SKIP_TOP: float = 104.0           # 상단 바(Regular 88) 아래 16 — 상단 바 단추를 가리지 않게
## (P4-I2 결함 D1) 건너뛰기 ↔ 구멍(누를 대상)·말풍선 사이 ≥ 12(UX-R06 이웃한 히트 영역 간격)
const SKIP_CLEAR: float = 12.0
const ICON_UI: String = "res://assets/ui/icons/ui/"
const ICON_EDITOR: String = "res://assets/ui/icons/editor/"

var _services: AppServices = null
var _stage_id: StringName = &""
var _dims: Array[ColorRect] = []
var _bubble: PanelContainer = null
var _text: LocText = null
var _next: Button = null
var _skip: Button = null
var _hand: TextureRect = null
var _target: Control = null
var _hole: Rect2 = Rect2()
var _text_key: String = ""
var _glow: float = 1.0
var _glow_tween: Tween = null
var _reduce: bool = false
var _showing: bool = false
## (P4-I2 결함 D1) 건너뛰기 안전 구역 공급자 — func() -> Array[Rect2](이 노드 좌표, 선호 순). 없으면 전과 같은 오른쪽 위 한 자리
var _skip_zones: Callable = Callable()


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_stage_id = StringName(String(args.get("stage_id", "")))
	if services != null and services.settings != null and services.settings.is_loaded():
		_reduce = bool(services.settings.get_settings().get_value("accessibility", "reduce_motion"))
	_build()


func _init() -> void:
	name = "CoachOverlay"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## (P4-I2 결함 D1) 「⏭ 건너뛰기」를 둘 안전 구역(다른 누를 것이 없는 곳)을 띄운 화면이 준다: provider = func() -> Array[Rect2]
## (이 노드 좌표, 선호 순 — 프레임마다 다시 묻는다, 배치가 바뀌므로). 코치는 구역마다 오른쪽 위부터 구멍에서 ≥ SKIP_CLEAR 떨어진 첫 자리를
## 고르고, 폭은 구역 폭까지 줄인다(SKIP_SIZE.x 한도 · 글이 들어가는 폭 이상 · 높이 64 그대로). 어느 구역에도 없으면 첫 구역 오른쪽 위.
## 주지 않으면(단독 코치) 전과 같이 (w − 폭 − 24, SKIP_TOP)
func set_skip_zones(provider: Callable) -> void:
	_skip_zones = provider


func set_reduce_motion(on: bool) -> void:
	_reduce = on
	_restart_glow()


## 단계 하나 보이기: 문장 키 · 대상 컨트롤(null = 말풍선만) · tap 단계면 [다음]
func show_step(text_key: String, target: Control, tap_to_advance: bool) -> void:
	_build()
	_showing = true
	visible = true
	_text_key = text_key
	_text.set_key(text_key)
	_target = target if target != null and is_instance_valid(target) and target.is_visible_in_tree() else null
	_next.visible = tap_to_advance
	_skip.visible = true
	_place()
	_restart_glow()


func hide_coach() -> void:
	_showing = false
	_target = null
	_text_key = ""
	visible = false
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()


func is_showing() -> bool:
	return _showing


func current_text_key() -> String:
	return _text_key


## 지금 구멍(이 노드 좌표 — 대상이 없으면 빈 사각형)
func hole_rect() -> Rect2:
	return _hole if _target != null else Rect2()


func current_target() -> Control:
	return _target


func bubble() -> Control:
	return _bubble


func next_button() -> Button:
	return _next


func skip_button() -> Button:
	return _skip


func _process(_delta: float) -> void:
	if _showing:
		_place()                     # 대상은 배치·스크롤로 움직인다 — 프레임마다 따라간다(누를 것 몇 개뿐)


func _build() -> void:
	if _bubble != null:
		return
	for i: int in range(4):
		var d := ColorRect.new()
		d.name = "Dim%d" % i
		d.color = DIM
		d.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(d)
		_dims.append(d)
	_hand = TextureRect.new()
	_hand.name = "Hand"
	_hand.texture = load(ICON_EDITOR + "hand.svg") as Texture2D
	_hand.custom_minimum_size = Vector2(56.0, 56.0)
	_hand.size = Vector2(56.0, 56.0)
	_hand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hand)
	_bubble = PanelContainer.new()
	_bubble.name = "Bubble"
	_bubble.theme_type_variation = &"BubblePanel"
	_bubble.mouse_filter = Control.MOUSE_FILTER_STOP
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	var face := TextureRect.new()
	face.texture = load(ICON_UI + "face.svg") as Texture2D
	face.custom_minimum_size = Vector2(72.0, 72.0)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(face)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	_text = UiBuild.loc_text("", {}, &"MessageLabel")
	_text.name = "Text"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = BUBBLE_MAX_W - 72.0 - 3.0 * UiTokens.GAP_M
	col.add_child(_text)
	_next = UiBuild.button("core.editor.coach.next", &"PrimaryButton", Vector2(200.0, 80.0))   # 주 행동 ≥ 200×80(UX-R08)
	_next.name = "Next"
	_next.size_flags_horizontal = Control.SIZE_SHRINK_END
	_next.pressed.connect(next_pressed.emit)
	col.add_child(_next)
	row.add_child(col)
	_bubble.add_child(row)
	add_child(_bubble)
	_skip = UiBuild.button("core.ui.skip", &"SecondaryButton", SKIP_SIZE)
	_skip.name = "Skip"
	_skip.icon = load(ICON_UI + "skip.svg") as Texture2D
	_skip.add_theme_constant_override(&"icon_max_width", 32)
	_skip.pressed.connect(skip_pressed.emit)
	add_child(_skip)
	visible = false


## 구멍·어둠 네 조각·말풍선·건너뛰기 자리(이 노드 좌표)
func _place() -> void:
	var view := Rect2(Vector2.ZERO, size)
	if _target != null and (not is_instance_valid(_target) or not _target.is_visible_in_tree()):
		_target = null
	if _target != null:
		var tr: Rect2 = _target.get_global_rect()
		var origin: Vector2 = get_global_rect().position
		_hole = Rect2(tr.position - origin, tr.size).grow(HOLE_PAD).intersection(view)
	else:
		_hole = Rect2()
	var has_hole: bool = _target != null and _hole.has_area()
	var parts: Array[Rect2] = []
	if has_hole:
		parts = [Rect2(0.0, 0.0, size.x, _hole.position.y),
				Rect2(0.0, _hole.end.y, size.x, size.y - _hole.end.y),
				Rect2(0.0, _hole.position.y, _hole.position.x, _hole.size.y),
				Rect2(_hole.end.x, _hole.position.y, size.x - _hole.end.x, _hole.size.y)]
	for i: int in range(_dims.size()):
		var d: ColorRect = _dims[i]
		d.visible = has_hole
		if has_hole:
			d.position = parts[i].position
			d.size = Vector2(maxf(0.0, parts[i].size.x), maxf(0.0, parts[i].size.y))
	_hand.visible = has_hole
	if has_hole:
		_hand.position = (_hole.get_center() + Vector2(8.0, 8.0)).clamp(Vector2.ZERO, size - _hand.size)
	var skip_rect: Rect2 = _place_skip(has_hole)                # (D1) 건너뛰기 먼저 — 말풍선이 그 자리를 비켜 간다
	var bs: Vector2 = _bubble.get_combined_minimum_size()
	_bubble.size = bs
	var pos: Vector2
	if has_hole:
		var below := Vector2(_hole.get_center().x - bs.x * 0.5, _hole.end.y + UiTokens.GAP_M)
		var above := Vector2(below.x, _hole.position.y - UiTokens.GAP_M - bs.y)
		pos = below if below.y + bs.y <= size.y - UiTokens.GAP_M else above
		if pos.y < UiTokens.GAP_M:                                  # 위아래 모두 자리가 없으면 대상 옆(왼쪽 → 오른쪽)
			pos = Vector2(_hole.position.x - UiTokens.GAP_M - bs.x, _hole.get_center().y - bs.y * 0.5)
			if pos.x < UiTokens.GAP_M:
				pos.x = _hole.end.x + UiTokens.GAP_M
	else:
		pos = Vector2((size.x - bs.x) * 0.5, size.y * 0.5 - bs.y)
	pos = _clamp_bubble(pos, bs)
	if Rect2(pos, bs).intersects(skip_rect.grow(SKIP_CLEAR)):    # (D1) 말풍선([다음])이 건너뛰기에 닿으면 그 왼쪽 → 아래로(구멍은 덮지 않게)
		for p: Vector2 in [Vector2(skip_rect.position.x - SKIP_CLEAR - bs.x, pos.y), Vector2(pos.x, skip_rect.end.y + SKIP_CLEAR)]:
			var q: Vector2 = _clamp_bubble(p, bs)
			if not Rect2(q, bs).intersects(skip_rect.grow(SKIP_CLEAR)) and not (has_hole and Rect2(q, bs).intersects(_hole)):
				pos = q
				break
	_bubble.position = pos
	queue_redraw()


func _clamp_bubble(pos: Vector2, bs: Vector2) -> Vector2:
	return Vector2(clampf(pos.x, UiTokens.GAP_M, maxf(UiTokens.GAP_M, size.x - bs.x - UiTokens.GAP_M)),
			clampf(pos.y, UiTokens.GAP_M, maxf(UiTokens.GAP_M, size.y - bs.y - UiTokens.GAP_M)))


## (P4-I2 결함 D1) 건너뛰기 자리(이 노드 좌표): 안전 구역마다(선호 순) 오른쪽 위 → 구멍 아래 → 구멍 위 → 구멍 왼쪽 중 구역 안이고
## 구멍에서 ≥ SKIP_CLEAR 떨어진 첫 자리. 폭 = 구역 폭까지 줄인 SKIP_SIZE.x(글·아이콘이 들어가는 폭 이상). 구역을 받지 않았으면 전과 같은
## 오른쪽 위 한 자리(w − 폭 − 24, SKIP_TOP). 고른 사각형을 돌려준다
func _place_skip(has_hole: bool) -> Rect2:
	var zones: Array[Rect2] = []
	if _skip_zones.is_valid():
		zones.assign(_skip_zones.call())
	zones.append(Rect2(0.0, SKIP_TOP, maxf(0.0, size.x - UiTokens.GAP_L), maxf(0.0, size.y - SKIP_TOP)))   # 전과 같은 자리(마지막)
	var content: Vector2 = _skip.get_minimum_size()               # 아이콘·글·테두리가 요구하는 크기(custom_minimum_size 빼고)
	var keep: Rect2 = _hole.grow(SKIP_CLEAR)
	var chosen := Rect2()
	for zone: Rect2 in zones:
		var ss := Vector2(maxf(content.x, minf(SKIP_SIZE.x, zone.size.x)), maxf(content.y, SKIP_SIZE.y))
		if ss.x > zone.size.x + 0.5 or ss.y > zone.size.y + 0.5:
			continue
		var top_right := Vector2(zone.end.x - ss.x, zone.position.y)
		if not chosen.has_area():
			chosen = Rect2(top_right, ss)                          # 어느 구역에도 구멍을 비킬 자리가 없으면 첫 구역 오른쪽 위
		var found: bool = false
		for p: Vector2 in [top_right, Vector2(top_right.x, keep.end.y), Vector2(top_right.x, keep.position.y - ss.y),
				Vector2(keep.position.x - ss.x, top_right.y)]:
			var r := Rect2(p, ss)
			if zone.grow(0.5).encloses(r) and not (has_hole and r.intersects(keep)):
				chosen = r
				found = true
				break
		if found:
			break
	if not chosen.has_area():
		chosen = Rect2(Vector2(size.x - SKIP_SIZE.x - UiTokens.GAP_L, SKIP_TOP), SKIP_SIZE)
	_skip.custom_minimum_size = Vector2(chosen.size.x, SKIP_SIZE.y)
	_skip.size = chosen.size
	_skip.position = chosen.position
	return Rect2(_skip.position, _skip.size)


func _draw() -> void:
	if not _showing or _target == null or not _hole.has_area():
		return
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0)
	sb.set_corner_radius_all(int(HOLE_RADIUS))
	sb.set_border_width_all(2)
	sb.border_color = UiTokens.PAPER
	draw_style_box(sb, _hole)
	var glow := StyleBoxFlat.new()
	glow.bg_color = Color(1, 1, 1, 0)
	glow.set_corner_radius_all(int(HOLE_RADIUS + 4.0))
	glow.set_border_width_all(4)
	glow.border_color = Color(UiTokens.GLOW_STAR, 0.4 + 0.6 * _glow)
	draw_style_box(glow, _hole.grow(4.0))


## 숨쉬는 빛(1.2 s 주기) — 움직임 줄이기면 정지(밝은 테두리 그대로)
func _restart_glow() -> void:
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()
	_glow = 1.0
	if _reduce or not _showing or not is_inside_tree():
		queue_redraw()
		return
	_glow_tween = create_tween().set_loops()
	var half: float = UiTokens.PULSE_PERIOD_SEC * 0.5
	_glow_tween.tween_method(_set_glow, 1.0, 0.2, half).set_trans(Tween.TRANS_SINE)
	_glow_tween.tween_method(_set_glow, 0.2, 1.0, half).set_trans(Tween.TRANS_SINE)


func _set_glow(v: float) -> void:
	_glow = v
	queue_redraw()
