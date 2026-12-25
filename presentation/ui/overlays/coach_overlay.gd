class_name CoachOverlay
extends Control
## 코치 마크 `coach`(UI_UX_SPEC §2.1 #16 · §5.12 · WF-08 §3 — 퍼즐 위 오버레이). 구현 P4-R(단계 3).
## **퍼즐 화면이 직접 띄우는 오버레이**(D-075 CR-S5 — UIManager 모달이 아니다): 모달로 쌓으면 퍼즐 화면이 맨 위가 아니게 되어 보드 그리기가
##   멈추고(BoardFrame suspended) 단축키·누름이 막힌다 — 코치 마크는 아이가 **구멍 안의 대상을 직접 누르게** 하는 안내라서 퍼즐 화면 자식으로 둔다.
##   화면 계약 setup(services, args{stage_id})는 그대로 받는다(UIManager 표 등록은 P4-U — 그 길로 열면 단계 없이 빈 오버레이).
## 그림(§5.12): 대상 바깥을 #1E2A3B 60 %로 어둡게(네 조각 — 구멍 안 누름은 아래 화면으로 간다), 대상 = 모서리 16 밝은 구멍 + 2 px 흰 테두리 +
##   숨쉬는 빛(1.2 s 주기 — 움직임 줄이기면 정지) + 손가락 그림(정지). 보코 말풍선(보코의 3D 초상 + ≤ 30자 — 키 문장) 대상 옆 자동 배치(아래 → 위 → 가운데).
##   (D-193 검토) 손끝은 대상의 **아래 가장자리**에 닿고 손은 그 아래에 있다(화면 아래 끝의 단추 = 위에서 아래로 뒤집어). 말풍선은 손까지 비킨다 — 손이 글을 덮거나 말풍선에 잘리지 않게.
##   대상이 없으면(highlight.ui null·모르는 값·화면에 없음) 어둡게 하지 않고 말풍선만(§5.12 "모르는 값 = 강조 없이 말풍선만").
##   오른쪽 위 「⏭ 건너뛰기」(64 높이) 항상 · tap 단계는 말풍선 안 [다음]. 진행 규칙(advance_on)은 TutorialDirector(presentation/editor) 몫.
## 대상 ID 표 TARGETS = DATA_MODEL §7.12 presets.json `tutorial_targets`와 같은 이름 집합(Queen D-076 Q-S10 — 시험이 대조, `*` = 그 자리의 ID).
## **(P4-FP 단계 6)** 키보드(RB-01 — UI_UX_SPEC §8 "키보드만으로"): [다음]·「건너뛰기」는 초점을 받는다. 단계를 보이면 초점 = tap 단계의 [다음] →
##   아니면 구멍 대상의 키보드 자리(띄운 화면이 알려 준다 — 팔레트 타일이면 그 타일을 고른 팔레트, 단추면 그 단추) → 그것도 없고 어둡게 했으면 「건너뛰기」.
##   Tab 정지점은 keyboard_stops()(보이는 [다음]·「건너뛰기」) — 화면 Tab 사슬 맨 앞. Esc(코치 닫기)는 띄운 화면의 뒤로 규칙.
##   대상 다시 찾기(CR-I2-1): show_step에 대상 찾기 함수(finder)를 주면 대상이 사라지거나 숨으면(창 크기·언어·배치가 바뀌어 팔레트 타일을 다시
##   만듦) 프레임마다 다시 찾는다 — 구멍·어둠이 돌아온다. 대상 없는 말풍선 자리(RB-09): 띄운 화면이 준 구역(보드·프로그램 가운데를 가리지 않는 곳)
##   오른쪽 아래 — 구역이 없으면(단독 코치) 전과 같은 화면 가운데 위.

signal skip_pressed()
signal next_pressed()

## presets.json tutorial_targets와 같은 이름(UI_UX_SPEC §5.12) — 이름 해석은 CodingEditorScreen.coach_target
const TARGETS: PackedStringArray = ["palette", "palette_block:*", "program_area", "program_start", "program_end", "insert_cursor",
		"program_node:*", "param_chip:*:*", "block_counter", "undo_button", "trash",
		"run_button", "step_button", "stop_button", "reset_button", "speed_toggle", "hint_button",
		"mission_button", "guide_button", "goal_chips", "pause_button",
		"board", "board_actor", "camera_buttons"]
## (P6-I0 — CR-AX-4 나머지) 어둠·구멍 테두리·빛 = 테마 색 묶음 BokoPalette(`dim`·`paper`·`glow_star` — 고대비를 따라감). 코치 어둠은 UI_UX_SPEC §7.1
## `dim` 행 "α 0.6 코치 마크"(모달 0.5보다 짙게) — 고대비면 표 값 그대로(검정 α 0.75 단색)
const DIM_ALPHA: float = 0.6
const HOLE_PAD: float = 8.0
const HOLE_RADIUS: float = 16.0
const HAND_PX: float = 56.0
const HAND_TIP := Vector2(26.8, 6.4)      # 손 그림 안의 손끝 자리(위를 가리킬 때)
const TIP_IN: float = 4.0                 # 손끝이 대상 안으로 들어가는 깊이(단추의 옆면 두께 안 — 글에 닿지 않는다)
const BIG_TARGET: float = 200.0           # 이보다 높은 대상(보드 · 프로그램 영역 · 팔레트)은 손을 그 안 아래쪽에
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
var _face: HintCard.NpcBadge = null
var _target: Control = null
var _hole: Rect2 = Rect2()
var _text_key: String = ""
var _glow: float = 1.0
var _glow_tween: Tween = null
var _reduce: bool = false
var _showing: bool = false
## (P4-I2 결함 D1) 건너뛰기 안전 구역 공급자 — func() -> Array[Rect2](이 노드 좌표, 선호 순). 없으면 전과 같은 오른쪽 위 한 자리
var _skip_zones: Callable = Callable()
## (P4-FP CR-I2-1) 지금 단계 대상 찾기 — func() -> Control(없으면 null). 대상이 사라지거나 숨으면 다시 찾는다
var _finder: Callable = Callable()
## (P4-FP RB-01) 구멍 대상 → 키보드 초점 자리 — func(target: Control) -> Control(없으면 null)
var _focus_for: Callable = Callable()
## (P4-FP RB-09) 대상 없는 말풍선 구역 — func() -> Rect2(이 노드 좌표). 말풍선을 그 오른쪽 아래에 둔다
var _bubble_zone: Callable = Callable()
## (P4-FP) 기다리는 사건을 일으키는 단추(구멍 밖이면 작은 구멍으로 밝히고 누를 수 있게 — W1 s02 t3: 구멍 = 타일, 기다림 = 실행 시작)
var _actions: Array[Control] = []
var _passes: Array[Rect2] = []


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


## (P4-FP RB-01) 구멍 대상의 키보드 초점 자리를 띄운 화면이 준다: provider = func(target: Control) -> Control(없으면 null)
func set_focus_provider(provider: Callable) -> void:
	_focus_for = provider


## (P4-FP RB-09) 대상 없는 말풍선을 둘 구역(이 노드 좌표 — 프레임마다 다시 묻는다): provider = func() -> Rect2. 말풍선 = 구역 오른쪽 아래
func set_bubble_zone(provider: Callable) -> void:
	_bubble_zone = provider


## 단계 하나 보이기: 문장 키 · 대상 컨트롤(null = 말풍선만) · tap 단계면 [다음] · finder(선택 — 대상을 다시 찾는 함수, CR-I2-1) ·
## actions(선택 — 기다리는 사건을 일으키는 단추: 구멍 밖이면 작은 구멍으로 밝히고 누를 수 있게 — 마우스·키보드 모두)
func show_step(text_key: String, target: Control, tap_to_advance: bool, finder: Callable = Callable(), actions: Array[Control] = []) -> void:
	_build()
	_showing = true
	visible = true
	_text_key = text_key
	_text.set_key(text_key)
	_face.set_boko(_services)
	_finder = finder
	_actions = actions.duplicate()
	_target = target if target != null and is_instance_valid(target) and target.is_visible_in_tree() else null
	_next.visible = tap_to_advance
	_skip.visible = true
	_place()
	_restart_glow()
	_focus_step()


func hide_coach() -> void:
	_showing = false
	_target = null
	_finder = Callable()
	_actions.clear()
	_passes.clear()
	_text_key = ""
	visible = false
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()


## (RB-01) Tab 정지점(보이는 [다음] → 「건너뛰기」) — 화면 Tab 사슬 맨 앞
func keyboard_stops() -> Array[Control]:
	var out: Array[Control] = []
	if not _showing:
		return out
	for b: Button in [_next, _skip]:
		if b != null and b.is_visible_in_tree() and not b.disabled:
			out.append(b)
	return out


## 지금 구멍이 있어 바깥을 어둡게 막고 있는가(마우스로는 구멍·[다음]·「건너뛰기」만 누를 수 있다 — 키보드도 같은 규칙)
func is_dimming() -> bool:
	return _showing and _target != null and _hole.has_area()


## 구멍 밖이라 작은 구멍으로 밝힌 사건 단추(이번 프레임 — 키보드 Tab 사슬에도 든다)
func pass_controls() -> Array[Control]:
	var out: Array[Control] = []
	if not is_dimming():
		return out
	for a: Control in _actions:
		if a != null and is_instance_valid(a) and a.is_visible_in_tree() and a != _target and not a.is_ancestor_of(_target) \
				and not _target.is_ancestor_of(a):
			out.append(a)
	return out


## 작은 구멍들(이 노드 좌표 — 시험·진단)
func pass_rects() -> Array[Rect2]:
	return _passes.duplicate()


## 구멍 대상의 키보드 초점 자리(없으면 null)
func target_focus() -> Control:
	if _target == null or not _focus_for.is_valid():
		return null
	var f: Control = _focus_for.call(_target) as Control
	return f if f != null and is_instance_valid(f) and f.is_visible_in_tree() and f.focus_mode != Control.FOCUS_NONE else null


## (RB-01) 단계를 보이면 초점: tap → [다음] · 구멍 대상의 키보드 자리 · (어둡게 했으면) 「건너뛰기」. 말풍선만 단계는 초점을 옮기지 않는다
## (화면을 그대로 쓸 수 있고 — 실행 중 Enter가 코치를 건너뛰지 않게)
func _focus_step() -> void:
	if not is_inside_tree():
		return
	if _next.visible:
		_next.grab_focus()
		return
	var f: Control = target_focus()
	if f != null:
		f.grab_focus()
	elif is_dimming():
		_skip.grab_focus()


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


## 숨쉬는 빛 세기(0.2~1.0 — 그리는 바깥 테두리 알파 = 0.4 + 0.6 × 이 값, _draw). 움직임 줄이기면 1.0 고정(시험·진단)
func glow_level() -> float:
	return _glow


## 빛 트윈이 돌고 있는가(움직임 줄이기면 false — UX-R20)
func is_glow_animating() -> bool:
	return _glow_tween != null and _glow_tween.is_valid() and _glow_tween.is_running()


func _process(_delta: float) -> void:
	if _showing:
		_place()                     # 대상은 배치·스크롤로 움직인다 — 프레임마다 따라간다(누를 것 몇 개뿐)


func _build() -> void:
	if _bubble != null:
		return
	for i: int in range(4):
		_add_dim()
	_hand = TextureRect.new()
	_hand.name = "Hand"
	_hand.texture = load(ICON_EDITOR + "hand.svg") as Texture2D
	_hand.custom_minimum_size = Vector2(HAND_PX, HAND_PX)
	_hand.size = Vector2(HAND_PX, HAND_PX)
	_hand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hand)
	_bubble = PanelContainer.new()
	_bubble.name = "Bubble"
	_bubble.theme_type_variation = &"BubblePanel"
	_bubble.mouse_filter = Control.MOUSE_FILTER_STOP
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	_face = HintCard.NpcBadge.new(72.0)
	_face.name = "Face"
	_face.set_color(LowPolyPalette.BOKO_BODY)
	_face.size_flags_vertical = Control.SIZE_SHRINK_CENTER       # 말풍선이 높아져도 동그란 그대로
	row.add_child(_face)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	_text = UiBuild.loc_text("", {}, &"MessageLabel")
	_text.name = "Text"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = BUBBLE_MAX_W - 72.0 - 3.0 * UiTokens.GAP_M
	col.add_child(_text)
	_next = UiBuild.button("core.editor.coach.next", &"PrimaryButton", Vector2(200.0, 80.0))   # 주 행동 ≥ 200×80(UX-R08)
	_next.name = "Next"
	UiBuild.set_icon(_next, "next", 40)   # (BUG-0113) 「다음」 = 첫 실행 · 배움 노트의 「다음」과 같은 그림 · 자리(글 오른쪽)
	_next.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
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


## 코치 어둠 색(위 DIM_ALPHA 주석)
func _dim_color() -> Color:
	var d: Color = BlockView.pal(self, &"dim")
	return d if BlockView.is_high_contrast(self) else Color(d, DIM_ALPHA)


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		for d: ColorRect in _dims:
			d.color = _dim_color()
		queue_redraw()


## 어둠 조각 하나 더(구멍이 여럿이면 조각이 늘어난다 — 말풍선·손·건너뛰기보다 아래에 그린다)
func _add_dim() -> void:
	var d := ColorRect.new()
	d.name = "Dim%d" % _dims.size()
	d.color = _dim_color()
	d.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(d)
	if _hand != null:
		move_child(d, _dims.size())                           # 앞선 어둠 조각 바로 뒤(손·말풍선·건너뛰기 아래)
	_dims.append(d)


## 어둠 조각 = view에서 holes(구멍들)를 뺀 나머지를 가로 띠로 나눈 사각형들(구멍 하나면 위·왼쪽·오른쪽·아래 넷 — 전과 같은 꼴)
static func dim_rects(view: Rect2, holes: Array[Rect2]) -> Array[Rect2]:
	var xs: Array[float] = [view.position.x, view.end.x]
	var ys: Array[float] = [view.position.y, view.end.y]
	for h: Rect2 in holes:
		for x: float in [h.position.x, h.end.x]:
			if not xs.has(x):
				xs.append(x)
		for y: float in [h.position.y, h.end.y]:
			if not ys.has(y):
				ys.append(y)
	xs.sort()
	ys.sort()
	var out: Array[Rect2] = []
	for j: int in range(ys.size() - 1):
		var y0: float = ys[j]
		var y1: float = ys[j + 1]
		if y1 - y0 <= 0.0:
			continue
		var run_x: float = -1.0
		var run_end: float = -1.0
		for i: int in range(xs.size() - 1):
			var cell := Rect2(xs[i], y0, xs[i + 1] - xs[i], y1 - y0)
			if cell.size.x <= 0.0:
				continue
			var covered: bool = false
			for h: Rect2 in holes:
				if h.has_point(cell.get_center()):
					covered = true
					break
			if covered:
				if run_x >= 0.0:
					out.append(Rect2(run_x, y0, run_end - run_x, y1 - y0))
				run_x = -1.0
			else:
				if run_x < 0.0:
					run_x = cell.position.x
				run_end = cell.end.x
		if run_x >= 0.0:
			out.append(Rect2(run_x, y0, run_end - run_x, y1 - y0))
	return out


## 구멍·어둠 조각·말풍선·건너뛰기 자리(이 노드 좌표)
func _place() -> void:
	var view := Rect2(Vector2.ZERO, size)
	if _target != null and (not is_instance_valid(_target) or not _target.is_visible_in_tree()):
		_target = null
	if _target == null and _finder.is_valid():                  # (CR-I2-1) 대상을 다시 만들었으면(창 크기·언어·배치) 새 것을 찾는다
		var found: Control = _finder.call() as Control
		if found != null and is_instance_valid(found) and found.is_visible_in_tree():
			_target = found
	if _target != null:
		var tr: Rect2 = hole_source_rect(_target)               # (0.2.1 — CD-3) 보이는 부분만 · 넘김 밖이면 그 넘김 칸(▲▼·휠로 찾아오게)
		var origin: Vector2 = get_global_rect().position
		_hole = Rect2(tr.position - origin, tr.size).grow(HOLE_PAD).intersection(view) if tr.has_area() else Rect2()
	else:
		_hole = Rect2()
	var has_hole: bool = _target != null and _hole.has_area()
	_passes.clear()
	if has_hole:                                                # (P4-FP) 기다리는 사건의 단추(구멍 밖)도 밝게·누를 수 있게 — 작은 구멍
		var origin: Vector2 = get_global_rect().position
		for a: Control in _actions:
			if a == null or not is_instance_valid(a) or not a.is_visible_in_tree() or a == _target or a.is_ancestor_of(_target) \
					or _target.is_ancestor_of(a):
				continue
			var ar: Rect2 = Rect2(a.get_global_rect().position - origin, a.get_global_rect().size).grow(HOLE_PAD).intersection(view)
			if ar.has_area() and not _hole.encloses(ar):
				_passes.append(ar)
	var holes: Array[Rect2] = [_hole]
	holes.append_array(_passes)
	var parts: Array[Rect2] = dim_rects(view, holes) if has_hole else ([] as Array[Rect2])
	while _dims.size() < parts.size():
		_add_dim()
	for i: int in range(_dims.size()):
		var d: ColorRect = _dims[i]
		d.visible = i < parts.size()
		if d.visible:
			d.position = parts[i].position
			d.size = Vector2(maxf(0.0, parts[i].size.x), maxf(0.0, parts[i].size.y))
	_hand.visible = has_hole
	var keep: Rect2 = _hole.merge(_place_hand(view)) if has_hole else _hole      # 말풍선이 비킬 곳 = 구멍 + 손
	var skip_rect: Rect2 = _place_skip(has_hole)                # (D1) 건너뛰기 먼저 — 말풍선이 그 자리를 비켜 간다
	var bs: Vector2 = _bubble.get_combined_minimum_size()
	_bubble.size = bs
	var pos: Vector2
	if has_hole:
		var gap: float = float(UiTokens.GAP_M if keep.is_equal_approx(_hole) else UiTokens.GAP_S)
		var below := Vector2(_hole.get_center().x - bs.x * 0.5, keep.end.y + gap)
		var above := Vector2(below.x, keep.position.y - gap - bs.y)
		pos = below if below.y + bs.y <= size.y - UiTokens.GAP_M else above
		if pos.y < UiTokens.GAP_M:                                  # 위아래 모두 자리가 없으면 대상 옆(왼쪽 → 오른쪽)
			pos = Vector2(_hole.position.x - UiTokens.GAP_M - bs.x, _hole.get_center().y - bs.y * 0.5)
			if pos.x < UiTokens.GAP_M:
				pos.x = _hole.end.x + UiTokens.GAP_M
	elif _bubble_zone.is_valid():                              # (RB-09) 대상 없음: 화면이 준 구역 오른쪽 아래(보드·프로그램 가운데를 가리지 않는 곳)
		var zone: Rect2 = _bubble_zone.call()
		pos = zone.end - bs
	else:
		pos = Vector2((size.x - bs.x) * 0.5, size.y * 0.5 - bs.y)
	pos = _clamp_bubble(pos, bs)
	if Rect2(pos, bs).intersects(skip_rect.grow(SKIP_CLEAR)):    # (D1) 말풍선([다음])이 건너뛰기에 닿으면 그 왼쪽 → 아래로(구멍은 덮지 않게)
		for p: Vector2 in [Vector2(skip_rect.position.x - SKIP_CLEAR - bs.x, pos.y), Vector2(pos.x, skip_rect.end.y + SKIP_CLEAR)]:
			var q: Vector2 = _clamp_bubble(p, bs)
			if not Rect2(q, bs).intersects(skip_rect.grow(SKIP_CLEAR)) and not (has_hole and Rect2(q, bs).intersects(keep)):
				pos = q
				break
	_bubble.position = pos
	queue_redraw()


## 손 자리: 손끝 = 대상 아래 가장자리 가운데(손은 그 아래). 아래에 자리가 없으면(제어 바) 위 가장자리에 뒤집어. 큰 대상이면 그 안 아래쪽. 손이 덮는 사각형을 돌려준다
func _place_hand(view: Rect2) -> Rect2:
	var t: Rect2 = _hole.grow(-HOLE_PAD)
	var x: float = t.get_center().x - HAND_TIP.x
	var y: float = t.end.y - TIP_IN - HAND_TIP.y
	var down: bool = false
	if t.size.y > BIG_TARGET:
		y = t.end.y - HAND_PX - float(UiTokens.GAP_L)
	elif y + HAND_PX > view.end.y:
		down = true
		y = t.position.y + TIP_IN - (HAND_PX - HAND_TIP.y)
	_hand.flip_v = down                                             # 한 번만 넣는다 — 프레임마다 불린다
	_hand.position = Vector2(x, y).clamp(Vector2.ZERO, (view.size - _hand.size).max(Vector2.ZERO))
	return Rect2(_hand.position, _hand.size)


## 손끝이 가리키는 점(이 노드 좌표 — 시험·진단)
func hand_tip() -> Vector2:
	return _hand.position + Vector2(HAND_TIP.x, HAND_PX - HAND_TIP.y if _hand.flip_v else HAND_TIP.y)


func hand() -> Control:
	return _hand


func face() -> HintCard.NpcBadge:
	return _face


## (Core 0.2.1 — CD-3 기존 결함) 컨트롤의 **보이는** 사각형(전역): 자기 사각형에서 내용을 자르는 조상(clip_contents — 넘김 영역 ScrollContainer·팔레트)
## 밖을 뺀 것. 다 가려졌으면 빈 사각형. 전에는 get_global_rect 그대로라 팔레트 넘김 밖 타일의 구멍이 팔레트 아래(제어 바 위)에 뚫렸다(W2 s01 t3)
static func visible_rect_of(c: Control) -> Rect2:
	var r: Rect2 = c.get_global_rect()
	var p: Node = c.get_parent()
	while p != null:
		if p is Control and (p as Control).clip_contents:
			r = r.intersection((p as Control).get_global_rect())
			if not r.has_area():
				return Rect2()
		p = p.get_parent()
	return r


## (0.2.1 — CD-3) 구멍을 낼 사각형(전역): 대상이 다 보이면 그 사각형. 넘김 영역에 일부·전부 가려졌으면(아이가 넘겼거나 넘김 밖) 가장 가까운 넘김
## 영역을 담은 칸(팔레트 = 제목·타일·▲▼) — 어둠이 ▲▼·휠을 막지 않고 거기서 찾아오게 한다(자동으로 다시 넘기지 않는다 — 아이 손을 거스르지 않게).
## 넘김 영역이 아닌 조상에 잘렸으면 보이는 부분 · 다 가려졌으면 빈 사각형
static func hole_source_rect(c: Control) -> Rect2:
	var r: Rect2 = visible_rect_of(c)
	var full: Rect2 = c.get_global_rect()
	if r.has_area() and r.size.is_equal_approx(full.size):
		return r
	var p: Node = c.get_parent()
	while p != null and not (p is ScrollContainer):
		p = p.get_parent()
	if p == null:
		return r
	var holder: Control = (p as ScrollContainer).get_parent_control()
	return visible_rect_of(holder if holder != null else p as Control)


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
	sb.border_color = BlockView.pal(self, &"paper")
	draw_style_box(sb, _hole)
	var glow := StyleBoxFlat.new()
	glow.bg_color = Color(1, 1, 1, 0)
	glow.set_corner_radius_all(int(HOLE_RADIUS + 4.0))
	glow.set_border_width_all(4)
	glow.border_color = Color(BlockView.pal(self, &"glow_star"), 0.4 + 0.6 * _glow)
	draw_style_box(glow, _hole.grow(4.0))
	for p: Rect2 in _passes:                                   # 작은 구멍 = 흰 테두리만(빛은 주 대상에만)
		draw_style_box(sb, p)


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
