class_name DialogueBox
extends Control
## NPC 대화 상자 `dialogue`(UI_UX_SPEC §2.1 #15 · WF-04 §2 — P4-H 구현).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {npc_id, line_keys: PackedStringArray, mission_id}(mission_id 없으면 &"" — 잡담). 대사 순서·내용은 데이터(world.json)가 정한다.
## - 아래 띠(1440×248, 가운데, 테두리 = 친구 색): 얼굴 = 그 NPC의 3D 리그 초상(PortraitView — 표정 emote 8종 · 말하는 동안 입을 움직임 · 띠 위로 조금
##   솟는다, D-193) · 이름표(친구 색 알약) · 대사(30 px, 최대 2줄, 타자 효과 초당 40자 — 움직임 줄이기면 한 번에) ·
##   [건너뛰기 ⏭] · [다음 ▶] 176×72 · ● ○ 몇 번째 말풍선(모양 + 채움 — 색만으로 구분하지 않음).
## - 클릭·Space·Enter: 글자가 다 나오기 전이면 전부 보이기, 다 나왔으면 다음 줄. 마지막 줄 다음 = finished(false). 건너뛰기·Esc = finished(true).
## - 줄마다 line_started(i, key) + (bind_host가 있으면) HookHost.run_dialogue_line(대화 연출 훅 — 실사용은 P6, Queen D-074 Q-P4-6). 끝나면
##   HookHost.run_dialogue_finished. 훅은 표정·카메라·동작만 바꾼다(DialogueFacade → set_emote).
## - 끝나면 스스로 닫는다(UIManager가 있으면 close_modal(&"dialogue"), 없으면 queue_free). 미션 패널을 여는 것은 연 쪽(WorldHubController)이다.
## 표정 이름 목록 EMOTES = core/data/presentation/presets.json "emote"(이름 일치 시험 — Queen D-076 Q-S10). sad·worried는 아이 실패 반응에 쓰지 않는다(D-026).

signal line_started(index: int, line_key: String)
signal finished(skipped: bool)
## 상자의 위 변이 옮겨짐(처음 배치 · 글자 크기 · 창 크기) — 허브가 투샷을 상자 위에 다시 맞춘다
signal cover_changed()

const SCREEN_ID: StringName = &"dialogue"
const EMOTES: Array[StringName] = [&"neutral", &"happy", &"excited", &"surprised", &"thinking", &"proud", &"worried", &"sad"]
const ICON_DIR: String = "res://assets/ui/icons/ui/"
const PANEL_SIZE := Vector2(1440.0, 248.0)
const PANEL_BOTTOM: float = 40.0
## 띠 양옆 최소 여백 — 화면이 띠보다 좁으면(Compact 1280 논리 px) 띠를 화면 폭 − 2 × 이 값으로 줄인다(P4-I1 — 화면 밖 단추 0, UX-A01·UX-H13)
const PANEL_SIDE_MIN: float = 16.0
const FACE_SIZE: float = 200.0            # 띠 안에서 차지하는 칸(WF-04)
const PORTRAIT_PX: float = 256.0          # 초상 지름 — 칸보다 커서 띠 위로 솟는다
const PORTRAIT_SLOT_W: float = 236.0      # 초상이 띠 안에서 차지하는 너비(양옆은 띠 여백에 걸친다)
## 「다음」= 주 행동: UX-R08 너비 ≥ 200 · 높이 ≥ 80(WF-04의 176×72는 UX-R08보다 작다 — 기준을 따른다, P4-I1 CR-U6)
const NEXT_SIZE := Vector2(200.0, 80.0)
const SKIP_SIZE := Vector2(176.0, 64.0)
## 단추 아이콘 너비 상한(UX-R07: 64 px 단추 → 40, 88 px 이하 주 행동도 40). UI 아이콘 SVG는 96 px로 가져온다(svg/scale 2.0) — 묶지 않으면
## 단추가 아이콘 높이(118)로 커진다
const BUTTON_ICON_PX: int = 40
const CHARS_PER_SEC: float = 40.0
const LINE_FONT_SIZE: int = 30
const NEXT_KEY: String = "core.ui.dialogue.next"
const SKIP_KEY: String = "core.ui.dialogue.skip"
const DEFAULT_FACE_COLOR := Color("#9FD8A0")

var _services: AppServices = null
var _ui: UIManager = null
var _host: HookHost = null
var _world: WorldDefinition = null
var _npc: NpcDefinition = null
var _npc_id: StringName = &""
var _mission_id: StringName = &""
var _keys: PackedStringArray = PackedStringArray()
var _index: int = -1
var _revealed: float = -1.0
var _emote: StringName = &"neutral"
var _face_color: Color = DEFAULT_FACE_COLOR
var _done: bool = false
var _panel: PanelContainer = null
var _face: PortraitView = null
var _tag: PanelContainer = null
var _name: Label = null
var _text: LocText = null
var _next: Button = null
var _skip: Button = null
var _dots: HBoxContainer = null


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_npc_id = StringName(String(args.get("npc_id", "")))
	_mission_id = StringName(String(args.get("mission_id", "")))
	var lk: Variant = args.get("line_keys", PackedStringArray())
	_keys = PackedStringArray(lk) if (lk is PackedStringArray or lk is Array) else PackedStringArray()
	if services != null and services.worlds != null:
		_npc = services.worlds.get_npc(_npc_id)
	_face_color = PortraitView.color_of(_npc, DEFAULT_FACE_COLOR)
	_build()


func bind_ui(ui: UIManager) -> void:
	_ui = ui


## 대화 연출 훅을 부를 HookHost와 그 월드(허브가 연 뒤 부른다 — 없으면 훅 없이 기본 말풍선)
func bind_host(host: HookHost, world: WorldDefinition) -> void:
	_host = host
	_world = world
	if host != null:
		host.set_dialogue_view(self)


func _ready() -> void:
	if _panel == null:
		_build()
	if _index < 0:
		_show(0)


func get_npc_id() -> StringName:
	return _npc_id


func get_mission_id() -> StringName:
	return _mission_id


func get_line_keys() -> PackedStringArray:
	return _keys.duplicate()


func get_line_index() -> int:
	return _index


func get_emote() -> StringName:
	return _emote


func get_next_button() -> Button:
	return _next


func get_skip_button() -> Button:
	return _skip


## 상자가 덮는 곳의 위 끝(화면 높이 비율 0 ~ 1). 아직 화면에 없으면 상수로 짐작
func get_cover_top() -> float:
	if _panel == null or not is_inside_tree():
		return 0.6
	return clampf(_panel.get_global_rect().position.y / maxf(get_viewport_rect().size.y, 1.0), 0.0, 1.0)


func is_line_complete() -> bool:
	return _text == null or _text.visible_characters < 0 or _text.visible_characters >= _text.get_total_character_count()


## 표정(DialogueFacade.set_emote가 부른다 — actor가 이 NPC가 아니면 무시). 모르는 값 = neutral
func set_emote(actor: StringName, emote: StringName) -> void:
	if actor != _npc_id and actor != &"":
		return
	_emote = emote if EMOTES.has(emote) else &"neutral"
	if _face != null:
		_face.set_emote(_emote)


## 클릭·Space·Enter·[다음]과 같다
func advance() -> void:
	if _done:
		return
	if not is_line_complete():
		_reveal_all()
		return
	if _index + 1 >= _keys.size():
		_finish(false)
	else:
		_show(_index + 1)


func skip() -> void:
	_finish(true)


## Esc = 건너뛰기
func handle_back() -> bool:
	skip()
	return true


func _process(delta: float) -> void:
	if _text == null or _revealed < 0.0:
		return
	_revealed += delta * CHARS_PER_SEC
	if int(_revealed) >= _text.get_total_character_count():
		_reveal_all()
	else:
		_text.visible_characters = int(_revealed)


func _gui_input(event: InputEvent) -> void:
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		advance()
		accept_event()


func _unhandled_key_input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if k == null or not k.pressed or k.echo or not is_visible_in_tree():
		return
	if k.keycode == KEY_SPACE or k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
		# (P6-F1 BUG-0078) 뷰포트를 **먼저** 잡는다 — 마지막 줄의 advance()는 _finish → close_modal로 이 노드를 트리에서 떼어 내
		# 그 뒤 get_viewport()가 null이었다(키보드로 대화를 끝낼 때마다 SCRIPT ERROR — R-β RB-05)
		var vp: Viewport = get_viewport()
		advance()
		if vp != null:
			vp.set_input_as_handled()


func _show(index: int) -> void:
	if _keys.is_empty():
		_finish(false)
		return
	_index = clampi(index, 0, _keys.size() - 1)
	var key: String = _keys[_index]
	_text.set_key(key, {})
	if _reduce_motion():
		_reveal_all()
	else:
		_revealed = 0.0
		_text.visible_characters = 0
		_face.set_talking(true)
		_face.nudge()
	_refresh_dots()
	_next.text = NEXT_KEY
	line_started.emit(_index, key)
	if _host != null and is_instance_valid(_host) and _world != null and _npc != null:
		_host.run_dialogue_line(_world, _npc, _index, key)


func _reveal_all() -> void:
	if _text != null:
		_text.visible_characters = -1
	_revealed = -1.0
	if _face != null:
		_face.set_talking(false)


func _finish(skipped: bool) -> void:
	if _done:
		return
	_done = true
	if _host != null and is_instance_valid(_host) and _world != null and _npc != null:
		_host.run_dialogue_finished(_world, _npc)
		_host.set_dialogue_view(null)
	# 먼저 닫고 그다음 알린다(P4-I2 N-I2-02): 받는 쪽(허브)이 finished 안에서 다음 모달(미션 패널)을 열면, 뒤에 부르는
	# close_modal(대화)이 "그 위에 쌓인 것"까지 닫아 미션 패널이 열리자마자 사라졌다(새 미션 수락 대사 → 패널 없음 — 실제 셸에서만).
	if _ui != null:
		_ui.close_modal(SCREEN_ID)
	elif is_inside_tree():
		queue_free()
	finished.emit(skipped)


func _refresh_dots() -> void:
	for c: Node in _dots.get_children():
		c.queue_free()
	if _keys.size() <= 1:
		return
	for i: int in range(_keys.size()):
		var d := Label.new()
		d.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		d.text = "●" if i <= _index else "○"
		d.theme_type_variation = &"CaptionLabel"
		_dots.add_child(d)


func _build() -> void:
	if _panel != null:
		return
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.theme_type_variation = &"BubblePanel"
	# 가로 = 화면 폭에 붙이고 양옆 여백으로 폭을 정한다(_fit_panel — 넓으면 1440 가운데, 좁으면 화면 폭 − 2 × 16)
	_panel.anchor_left = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_top = -PANEL_BOTTOM - PANEL_SIZE.y
	_panel.offset_bottom = -PANEL_BOTTOM
	_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	var slot := Control.new()
	slot.name = "FaceSlot"
	slot.custom_minimum_size = Vector2(PORTRAIT_SLOT_W, FACE_SIZE)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face = PortraitView.create(_services, _npc, PORTRAIT_PX, DEFAULT_FACE_COLOR)
	_face.name = "Face"
	_face.set_reduce_motion(_reduce_motion())
	slot.add_child(_face)
	_face.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)               # 아래를 맞추고 위로 솟는다
	_face.offset_left = -PORTRAIT_PX * 0.5
	_face.offset_right = PORTRAIT_PX * 0.5
	_face.offset_top = -PORTRAIT_PX + UiTokens.GAP_S + 2
	_face.offset_bottom = UiTokens.GAP_S + 2
	row.add_child(slot)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var head: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	_tag = PanelContainer.new()
	_tag.name = "NameTag"
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_tag.visible = _npc != null and not _npc.name_key.is_empty()
	_name = UiBuild.label(_npc.name_key if _npc != null else "", &"MessageLabel")
	_name.name = "Name"
	_tag.add_child(_name)
	head.add_child(_tag)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(gap)
	_skip = UiBuild.button(SKIP_KEY, &"SecondaryButton", SKIP_SIZE)
	_skip.name = "Skip"
	_skip.icon = load(ICON_DIR + "skip.svg") as Texture2D
	_skip.expand_icon = false
	_skip.add_theme_constant_override(&"icon_max_width", BUTTON_ICON_PX)
	_skip.pressed.connect(skip)
	head.add_child(_skip)
	col.add_child(head)
	_text = UiBuild.loc_text("", {}, &"BodyLabel")
	_text.name = "Line"
	_text.add_theme_font_size_override("font_size", LINE_FONT_SIZE)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.max_lines_visible = 2
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_text)
	var foot: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	_dots = UiBuild.hbox(UiTokens.GAP_S)
	_dots.name = "Dots"
	_dots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dots.alignment = BoxContainer.ALIGNMENT_END
	foot.add_child(_dots)
	_next = UiBuild.button(NEXT_KEY, &"PrimaryButton", NEXT_SIZE)
	_next.name = "Next"
	_next.icon = load(ICON_DIR + "continue.svg") as Texture2D
	_next.expand_icon = false
	_next.add_theme_constant_override(&"icon_max_width", BUTTON_ICON_PX)
	_next.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_next.pressed.connect(advance)
	foot.add_child(_next)
	col.add_child(foot)
	row.add_child(col)
	_panel.add_child(row)
	_panel.item_rect_changed.connect(cover_changed.emit)
	add_child(_panel)
	_fit_panel()
	_paint()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit_panel()
	elif what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
		_paint()


## 띠 테두리 · 이름표 = 친구 색(고대비 = 테마의 검정 테두리 그대로)
func _paint() -> void:
	if _panel == null or _tag == null:
		return
	var hc: bool = BlockView.is_high_contrast(self)
	_tag.add_theme_stylebox_override(&"panel", PortraitView.tag_box(_face_color, hc))
	var frame := get_theme_stylebox(&"panel", &"BubblePanel") as StyleBoxFlat
	if hc or frame == null:
		_panel.remove_theme_stylebox_override(&"panel")
		return
	frame = frame.duplicate() as StyleBoxFlat
	frame.border_color = _face_color.darkened(0.06)
	frame.set_border_width_all(4)
	frame.border_width_bottom = 4 + UiTokens.LIP - 2
	_panel.add_theme_stylebox_override(&"panel", frame)


## 띠 폭 = min(1440, 화면 폭 − 2 × PANEL_SIDE_MIN), 가운데
func _fit_panel() -> void:
	if _panel == null:
		return
	var side: float = maxf(PANEL_SIDE_MIN, (size.x - PANEL_SIZE.x) * 0.5)
	_panel.offset_left = side
	_panel.offset_right = -side


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))
