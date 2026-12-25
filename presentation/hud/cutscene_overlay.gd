class_name CutsceneOverlay
extends Control
## 컷신 자막·건너뛰기 띠 `cutscene`(UI_UX_SPEC §2.1 #20 · §2.4 · WF-01 §3 — P4-H 구현). **자막과 건너뛰기만** 그린다 — 3D 연출(카메라·배우)은
## HookHost가 부르는 모듈 `cutscene` 훅(CutsceneFacade)이 허브 장면에서 한다. 이 화면은 HookHost.set_cutscene_view로 HookHost와 이어진다.
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3). args = {world_id, script_id, context: CutsceneContext}.
## - 자막 말풍선: 화면 아래 가운데, 최대 너비 960, 글 = message 28 px 가운데 맞춤(LocText — 키·인수, 언어가 바뀌면 다시 그림). 말하는 이가 있으면 왼쪽에
##   그 친구(또는 보코)의 3D 초상(PortraitView — 대화 상자와 같은 얼굴) · 위에 그 친구 색 이름표, 이야기(내레이션)면 글만. 타자 효과 초당 40자, 움직임 줄이기(accessibility.reduce_motion)면 한 번에.
## - **영화 띠**(그림 다듬기 — D-193): 위아래 짙은 남색 띠(BAR — 그라데이션 없음)만 두고 장면은 그대로 보인다 — 전체를 어둡게 덮지 않는다. 어두워지는 것은
##   훅이 부르는 페이드(장면 바꿈)뿐이고, 걷힐 때는 처음이 빠르게(EASE_OUT) — 첫 줄을 읽을 때 이미 섬이 보인다. 고대비 = 띠도 검정.
## - ⏭ 건너뛰기: 오른쪽 위 160×64(아이콘 + 글자), **첫 프레임부터 언제든**, 확인 없음 → skip_requested(HookHost.skip_cutscene). Esc = handle_back()도 같다.
## - 클릭·Space·Enter: 남은 글자를 바로 다 보이기. 이미 다 보였으면 advance_requested(대체 그림 카드만 다음 카드로 — 훅 컷신은 장면 시간을 훅이
##   정하므로 연타해도 건너뛰기가 되지 않는다).
## - 그림 카드(show_card): 훅이 없거나 실패한 컷신의 Core 기본 카드(하늘 + 구름 — Queen D-074 Q-P4-9). 페이드(fade): 검은 막.
## (P6-I0 — CR-AX-4 나머지) 구름 = 테마 색 묶음 `paper`(보통 α 0.85 · 고대비 단색 α 1 — §7.1 "흐림 효과 없음"), 테마가 바뀌면 다시 칠함.
##   검은 막은 #000000 그대로(§7.1 고대비 ink 값과 같다 — 두 모드 같은 색).
## 소리 없이도 이야기를 안다(자막 항상 — REQ-UI-806). 문장은 모두 키(C4).

signal skip_requested()
signal advance_requested()

const BUBBLE_MAX_WIDTH: float = 960.0
const BUBBLE_BOTTOM: float = 48.0
const FACE_SIZE: float = 88.0
const SKIP_SIZE := Vector2(160.0, 64.0)
const SKIP_ICON_PX: int = 28
const EDGE: float = 16.0
const BAR: float = 40.0                      # 영화 띠 높이(위 · 아래)
const BAR_COLOR := Color(0.075, 0.118, 0.215, 0.92)
const LINE_PAD := Vector2(40.0, 20.0)        # 말풍선 안쪽 여백(옆 · 위아래)
const BOKO_SPEAKER: StringName = &"boko"
const CHARS_PER_SEC: float = 40.0
const SKIP_KEY: String = "core.ui.cutscene.skip"
const CLOUD_ALPHA: float = 0.85
const CLOUD_SPOTS: Array[Vector3] = [Vector3(0.16, 0.22, 150.0), Vector3(0.72, 0.16, 190.0), Vector3(0.44, 0.40, 120.0),
		Vector3(0.86, 0.48, 140.0), Vector3(0.08, 0.56, 110.0)]

var _services: AppServices = null
var _ui: UIManager = null
var _world_id: StringName = &""
var _script_id: StringName = &""
var _context: CutsceneContext = null
var _card: Control = null
var _fade: ColorRect = null
var _bubble: PanelContainer = null
var _face: Control = null                    # 초상 자리(말하는 이마다 하나 — 다시 말하면 다시 쓴다)
var _portraits: Dictionary = {}              # 말하는 이 → PortraitView
var _speaker: StringName = &""
var _name: Label = null
var _name_tag: PanelContainer = null
var _bars: Array[ColorRect] = []
var _text: LocText = null
var _skip: Button = null
var _line_key: String = ""
var _revealed: float = 0.0
var _fade_tween: Tween = null


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_world_id = StringName(String(args.get("world_id", "")))
	_script_id = StringName(String(args.get("script_id", "")))
	_context = args.get("context", null) as CutsceneContext
	_build()


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _skip == null:
		_build()


func get_world_id() -> StringName:
	return _world_id


func get_script_id() -> StringName:
	return _script_id


func get_context() -> CutsceneContext:
	return _context


func get_skip_button() -> Button:
	return _skip


func get_line_key() -> String:
	return _line_key


func is_card_visible() -> bool:
	return _card != null and _card.visible


func is_line_complete() -> bool:
	return _text == null or _text.visible_characters < 0 or _text.visible_characters >= _text.get_total_character_count()


## 자막 한 줄(name_key = 말하는 이 이름 키 — 빈 문자열이면 이야기(내레이션), 얼굴·이름 숨김 · speaker = &"boko" 또는 npc_id — 얼굴과 이름표 색)
func show_line(name_key: String, loc_key: String, args: Dictionary = {}, speaker: StringName = &"") -> void:
	if _text == null:
		_build()
	_line_key = loc_key
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if name_key.is_empty() else HORIZONTAL_ALIGNMENT_LEFT
	_name.text = name_key
	_name.visible = name_key != ""
	_name_tag.visible = name_key != ""
	_face.visible = name_key != ""
	_show_speaker(speaker if name_key != "" else &"")
	_text.set_key(loc_key, args)
	_bubble.visible = loc_key != ""
	var face: PortraitView = get_portrait()
	if face != null and _bubble.visible:
		face.nudge()
	if _reduce_motion():
		_text.visible_characters = -1
		_revealed = -1.0
	else:
		_revealed = 0.0
		_text.visible_characters = 0
		if face != null:
			face.set_talking(true)


## 지금 말하는 이의 초상(이야기면 null)
func get_portrait() -> PortraitView:
	return _portraits.get(_speaker, null) as PortraitView


func get_speaker() -> StringName:
	return _speaker


## 자막 말풍선이 차지하는 자리(이 화면 기준) — 장면이 가려지지 않는지 재는 시험 · 도구
func get_bubble_rect() -> Rect2:
	return Rect2(_bubble.position, _bubble.size) if _bubble != null and _bubble.visible else Rect2()


## 말하는 이가 바뀜: 그 친구의 초상만 보이고 이름표가 그 친구 색이 된다
func _show_speaker(speaker: StringName) -> void:
	var before: PortraitView = get_portrait()
	if before != null:
		before.set_talking(false)
	_speaker = speaker
	if speaker != &"" and not _portraits.has(speaker):
		var npc: NpcDefinition = _services.worlds.get_npc(speaker) if _services != null and _services.worlds != null else null
		var v: PortraitView = PortraitView.create_boko(_services, FACE_SIZE) if speaker == BOKO_SPEAKER \
				else PortraitView.create(_services, npc, FACE_SIZE)
		v.name = "Portrait%d" % _portraits.size()
		_portraits[speaker] = v
		_face.add_child(v)
		UiBuild.full_rect(v)
	for k: Variant in _portraits.keys():
		(_portraits[k] as PortraitView).visible = k == speaker
	_paint_tag()


func clear_line() -> void:
	_line_key = ""
	if _bubble != null:
		_bubble.visible = false


func reveal_all() -> void:
	if _text != null:
		_text.visible_characters = -1
	_revealed = -1.0
	var face: PortraitView = get_portrait()
	if face != null:
		face.set_talking(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_THEME_CHANGED:
		_paint_clouds()
		_paint_skin()


## 말풍선 · 이름표 · 띠 · 건너뛰기 단추의 색(테마 색 묶음 — 고대비면 흰 바탕 + 검은 테두리, 띠는 검정)
func _paint_skin() -> void:
	if _bubble == null or not is_inside_tree():
		return
	var hc: bool = BlockView.is_high_contrast(self)
	for bar: ColorRect in _bars:
		bar.color = Color.BLACK if hc else BAR_COLOR
	var sb := StyleBoxFlat.new()                                 # 말풍선(BubblePanel과 같은 색 · 테두리, 안쪽 여백만 넉넉히)
	sb.bg_color = BlockView.pal(self, &"paper_cream")
	sb.set_corner_radius_all(UiTokens.RADIUS_L)
	sb.set_border_width_all(UiTokens.HC_BORDER if hc else UiTokens.BORDER)
	sb.border_color = BlockView.pal(self, &"border")
	sb.border_width_bottom = UiTokens.LIP
	sb.content_margin_left = LINE_PAD.x
	sb.content_margin_right = LINE_PAD.x
	sb.content_margin_top = LINE_PAD.y
	sb.content_margin_bottom = LINE_PAD.y + float(UiTokens.LIP)
	_bubble.add_theme_stylebox_override(&"panel", sb)
	_paint_tag()


## 이름표 = 말하는 친구의 색(대화 상자 · 미션 패널과 같은 꼴)
func _paint_tag() -> void:
	if _name_tag == null or not is_inside_tree():
		return
	var v: PortraitView = get_portrait()
	_name_tag.add_theme_stylebox_override(&"panel", PortraitView.tag_box(v.get_color() if v != null else UiTokens.BRAND_YELLOW,
			BlockView.is_high_contrast(self)))


## 그림 카드 구름 색 = 색 묶음 paper(고대비면 단색)
func _paint_clouds() -> void:
	if _card == null:
		return
	var paper: Color = BlockView.pal(self, &"paper")
	var c: Color = paper if BlockView.is_high_contrast(self) else Color(paper, CLOUD_ALPHA)
	for i: int in range(CLOUD_SPOTS.size()):
		var p: Panel = _card.get_node_or_null(NodePath("Cloud%d" % i)) as Panel
		var sb: StyleBoxFlat = p.get_theme_stylebox(&"panel") as StyleBoxFlat if p != null else null
		if sb != null:
			sb.bg_color = c


## 검은 막(to_black = 덮기). duration 0 = 즉시
func fade(to_black: bool, duration_sec: float) -> void:
	if _fade == null:
		_build()
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	var target: float = 1.0 if to_black else 0.0
	if duration_sec <= 0.0 or not is_inside_tree():
		_fade.color.a = target
		return
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, ^"color:a", target, duration_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if to_black else Tween.EASE_OUT)


func get_fade_alpha() -> float:
	return _fade.color.a if _fade != null else 0.0


## Core 기본 그림 카드(훅 없음·실패 — Q-P4-9)
func show_card(on: bool) -> void:
	if _card == null:
		_build()
	_card.visible = on


## Esc(뒤로 규칙 — UIManager가 먼저 이 화면에 묻는다) = 건너뛰기
func handle_back() -> bool:
	skip_requested.emit()
	return true


func _process(delta: float) -> void:
	if _text == null or _revealed < 0.0:
		return
	_revealed += delta * CHARS_PER_SEC
	var total: int = _text.get_total_character_count()
	if int(_revealed) >= total:
		reveal_all()
	else:
		_text.visible_characters = int(_revealed)


func _gui_input(event: InputEvent) -> void:
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		_advance()
		accept_event()


func _unhandled_key_input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if k == null or not k.pressed or k.echo or not is_visible_in_tree():
		return
	if k.keycode == KEY_SPACE or k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
		_advance()
		get_viewport().set_input_as_handled()


func _advance() -> void:
	if not is_line_complete():
		reveal_all()
	else:
		advance_requested.emit()


func _build() -> void:
	if _skip != null:
		return
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_card = UiBuild.full_rect(Control.new())
	_card.name = "Card"
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(UiBuild.sky())
	for i: int in range(CLOUD_SPOTS.size()):
		_card.add_child(_cloud(i, CLOUD_SPOTS[i]))
	_card.visible = false
	add_child(_card)
	if is_inside_tree():
		_paint_clouds()
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(0.0, 0.0, 0.0, 0.0)
	UiBuild.full_rect(_fade)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	for top: bool in [true, false]:
		var bar := ColorRect.new()
		bar.name = "BarTop" if top else "BarBottom"
		bar.color = BAR_COLOR
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.set_anchors_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		bar.offset_top = 0.0 if top else -BAR
		bar.offset_bottom = BAR if top else 0.0
		add_child(bar)
		_bars.append(bar)
	_bubble = PanelContainer.new()
	_bubble.name = "Subtitle"
	_bubble.theme_type_variation = &"BubblePanel"
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.anchor_left = 0.5
	_bubble.anchor_right = 0.5
	_bubble.anchor_top = 1.0
	_bubble.anchor_bottom = 1.0
	_bubble.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_bubble.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_bubble.offset_left = -BUBBLE_MAX_WIDTH * 0.5
	_bubble.offset_right = BUBBLE_MAX_WIDTH * 0.5
	_bubble.offset_bottom = -BUBBLE_BOTTOM
	_bubble.offset_top = -BUBBLE_BOTTOM - FACE_SIZE - 2.0 * LINE_PAD.y
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face = Control.new()
	_face.name = "Face"
	_face.custom_minimum_size = Vector2(FACE_SIZE, FACE_SIZE)
	_face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_face)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_tag = PanelContainer.new()
	_name_tag.name = "NameTag"
	_name_tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_name_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name = UiBuild.label("", &"ChipLabel")
	_name.name = "Speaker"
	_name_tag.add_child(_name)
	_name_tag.visible = false
	col.add_child(_name_tag)
	_text = UiBuild.loc_text("", {}, &"MessageLabel")
	_text.name = "Line"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING       # 글자가 나타나는 동안 줄 자리가 흔들리지 않게
	col.add_child(_text)
	row.add_child(col)
	_bubble.add_child(row)
	_bubble.visible = false
	add_child(_bubble)
	_skip = UiBuild.button(SKIP_KEY, &"SecondaryButton", SKIP_SIZE)
	_skip.name = "Skip"
	UiBuild.set_icon(_skip, "skip", SKIP_ICON_PX)
	_skip.anchor_left = 1.0
	_skip.anchor_right = 1.0
	_skip.offset_left = -EDGE - SKIP_SIZE.x
	_skip.offset_right = -EDGE
	_skip.offset_top = EDGE
	_skip.offset_bottom = EDGE + SKIP_SIZE.y
	_skip.grow_horizontal = Control.GROW_DIRECTION_BEGIN   # 글자가 길어지면 왼쪽으로(화면 밖으로 잘리지 않게)
	_skip.pressed.connect(_on_skip_pressed)
	add_child(_skip)


func _cloud(index: int, spot: Vector3) -> Panel:
	var p := Panel.new()
	p.name = "Cloud%d" % index
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiTokens.PAPER, CLOUD_ALPHA)   # 트리에 들어오면 색 묶음 값(_paint_clouds)
	sb.set_corner_radius_all(int(spot.z * 0.5))
	p.add_theme_stylebox_override("panel", sb)
	p.anchor_left = spot.x
	p.anchor_right = spot.x
	p.anchor_top = spot.y
	p.anchor_bottom = spot.y
	p.offset_right = spot.z * 1.8
	p.offset_bottom = spot.z * 0.7
	return p


func _on_skip_pressed() -> void:
	skip_requested.emit()


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))
