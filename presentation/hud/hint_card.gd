class_name HintCard
extends PanelContainer
## 힌트 카드(UI_UX_SPEC §6.10 · WF-08 §1 — P3-V): BoardFrame 안 왼쪽 위(코딩 영역을 가리지 않음), R 520 / C 504(카메라 단추 줄 왼쪽까지) × 보통 200 안쪽.
## (D-193 검토) 안내 얼굴 = 보코의 3D 초상. 점은 제목 옆, [더 큰 힌트]는 글 옆(글이 길어 더 높아지면 글 아래 — fit_width) — 카드가 낮아야 보드가 덜 가린다.
## 카드가 덮는 만큼 보드 그림을 비키는 일은 BoardOverlay(BoardRoom) 몫.
## 안내 얼굴(보코) + "힌트 {n} / {max}" + 단계 점 ●●○(모양으로 구분) + 문장(≤ 50자, 스테이지 hint.<n>) + [더 큰 힌트 ▶](앞 단계를 본 뒤 다음 단계 —
## 마지막 단계에서 사라짐, REQ-PROG-903) + [✕ 닫기](아이콘만 허용 §1.5 — 툴팁·레이블 키). 별·보상 문구 없음(§6.10 셋째 줄).
## (P5-E2 — 함께 풀기 §6.10) set_presenter(npc_name_key, body_color): 머리의 안내 얼굴 대신 **그 NPC의 얼굴(몸 색 원 — NpcBadge) + 이름**(모듈
##   name_key — 색만으로 알리지 않게 이름 글이 함께). 빈 키 = 기본 안내 얼굴. 문장은 그 단계 hint.<n> 그대로(새 문장 없음).

signal more_requested()
signal closed()

const ICON_DIR: String = "res://assets/ui/icons/ui/"
const WIDTH: Dictionary = {"regular": 520, "compact": 504}
const FACE_PX: Dictionary = {"regular": 72.0, "compact": 60.0}

var more_button: Button = null
var close_button: Button = null

var _face: NpcBadge = null            # 안내 얼굴(보코)
var _badge: NpcBadge = null
var _npc_name: LocText = null
var _title: LocText = null
var _text: LocText = null
var _dots: Control = null
var _body: BoxContainer = null         # 글 + [더 큰 힌트](옆 또는 아래)
var _services: AppServices = null
var _level: int = 0
var _max: int = 0
var _mode: String = "regular"
var _presenter_key: String = ""
var speak_slot: SpeakSlot = null      # (P6-ED N-ED-08) 🔊 단추 자리(AX 위젯 — 빔 · 숨음). 읽을 문장 = 지금 힌트 문장


## NPC 얼굴(함께 풀기 — 힌트 카드 머리 · 실패 패널 권유 줄 · 🤝 칩): 몸 색 원 + ink 테두리 + 눈·웃는 입(독자 모양 — 모듈 그림 없이 Core가 그린다).
## 색만으로 알리지 않는다 — 쓰는 곳마다 NPC 이름 글을 곁에 둔다(REQ-UI-801)
class NpcBadge:
	extends Control
	var color: Color = Color.WHITE
	var _npc_id: StringName = &""
	var _portrait: PortraitView = null

	func _init(px: float = 56.0) -> void:
		name = "NpcFace"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(px, px)

	func set_color(c: Color) -> void:
		color = c
		queue_redraw()

	## (D-193) 그 친구의 3D 초상으로 채운다(대화 상자와 같은 PortraitView). npc가 없으면 몸 색 원 + 웃는 얼굴로 돌아간다
	func set_npc(npc: NpcDefinition, services: AppServices) -> void:
		var id: StringName = npc.npc_id if npc != null and services != null else &""
		if id == _npc_id:
			return
		_npc_id = id
		if _portrait != null:
			_portrait.queue_free()
			_portrait = null
		if id != &"":
			_portrait = PortraitView.create(services, npc, minf(custom_minimum_size.x, custom_minimum_size.y), color)
			_portrait.set_anchors_preset(Control.PRESET_FULL_RECT)
			add_child(_portrait)
		queue_redraw()

	## (D-193) 보코의 초상으로 채운다
	func set_boko(services: AppServices) -> void:
		if _npc_id == &"boko" or services == null:
			return
		set_npc(null, null)
		_npc_id = &"boko"
		_portrait = PortraitView.create_boko(services, minf(custom_minimum_size.x, custom_minimum_size.y))
		_portrait.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_portrait)
		queue_redraw()

	func portrait() -> PortraitView:
		return _portrait

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED and _portrait != null:
			_portrait.custom_minimum_size = Vector2.ONE * minf(size.x, size.y)      # 배치가 바뀌어 칸이 작아져도 초상이 밖으로 나가지 않게

	func _draw() -> void:
		var r: float = minf(size.x, size.y) * 0.5 - 2.0
		if r <= 2.0 or _portrait != null:
			return
		var c: Vector2 = size * 0.5
		var ink: Color = BlockView.pal(self, &"ink")                # (P6-ED CR-AX-4) 색 묶음(고대비를 따라감)
		draw_circle(c, r, color)
		draw_arc(c, r, 0.0, TAU, 40, ink, 3.0, true)
		for sx: float in [-1.0, 1.0]:
			draw_circle(c + Vector2(sx * r * 0.32, -r * 0.14), maxf(2.0, r * 0.11), ink)
		draw_arc(c + Vector2(0.0, r * 0.06), r * 0.38, PI * 0.2, PI * 0.8, 14, ink, maxf(2.0, r * 0.08), true)


## world.json appearance.body_color 글(#RRGGBB) → 색(없거나 틀리면 fallback)
static func body_color_of(v: Variant, fallback: Color = UiTokens.PAPER_CREAM) -> Color:
	if typeof(v) != TYPE_STRING or String(v).is_empty():
		return fallback
	return Color.from_string(String(v), fallback)


func _init() -> void:
	name = "HintCard"
	theme_type_variation = &"HintPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", UiTokens.GAP_S + 4)      # 닫기 ↔ 더 큰 힌트 ≥ 12(UX-R06)
	add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", UiTokens.GAP_S + 4)
	col.add_child(head)
	_face = NpcBadge.new(float(FACE_PX["regular"]))
	_face.name = "Guide"
	_face.set_color(LowPolyPalette.BOKO_BODY)
	_face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_face)
	_badge = NpcBadge.new(float(FACE_PX["regular"]))
	_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_badge.visible = false
	head.add_child(_badge)
	var titles := VBoxContainer.new()
	titles.name = "Titles"
	titles.add_theme_constant_override("separation", 0)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(titles)
	_npc_name = UiBuild.loc_text("", {}, &"HeadingLabel")
	_npc_name.name = "NpcName"
	_npc_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_npc_name.visible = false
	titles.add_child(_npc_name)
	_title = UiBuild.loc_text("core.ui.hint.title", {"n": 1, "max": 1}, &"HeadingLabel")
	_title.name = "Title"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", UiTokens.GAP_S)
	titles.add_child(line)
	line.add_child(_title)
	_dots = Control.new()
	_dots.name = "Dots"
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.custom_minimum_size = Vector2(64, 24)
	_dots.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_dots.draw.connect(_draw_dots)
	line.add_child(_dots)
	speak_slot = SpeakSlot.new(func() -> String: return SpeakSlot.join_drawn([_text]))
	head.add_child(speak_slot)
	close_button = UiBuild.button("", &"IconButton")
	close_button.name = "Close"
	close_button.icon = load(ICON_DIR + "close.svg") as Texture2D
	close_button.tooltip_text = "core.ui.close"
	close_button.add_theme_constant_override("icon_max_width", 40)
	close_button.pressed.connect(closed.emit)
	head.add_child(close_button)
	_text = UiBuild.loc_text("", {}, &"BodyLabel")
	_text.name = "Text"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_body = BoxContainer.new()
	_body.name = "Body"
	_body.add_theme_constant_override("separation", UiTokens.GAP_S + 4)
	col.add_child(_body)
	_body.add_child(_text)
	more_button = UiBuild.button("core.ui.hint.more", &"SecondaryButton")
	more_button.name = "More"
	more_button.icon = load(ICON_DIR + "more.svg") as Texture2D
	more_button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	more_button.add_theme_constant_override("icon_max_width", 40)
	more_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	more_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	more_button.pressed.connect(more_requested.emit)
	_body.add_child(more_button)


## 키보드 정지점(화면 루트 Tab 사슬 — B1): (P6-ED 1b) 🔊 → 더 큰 힌트 → 닫기
func focus_order() -> Array[Control]:
	return [speak_slot.button(), more_button, close_button]


## (P6-ED 1b CR-AX-2) 🔊 자리에 AX 단추(SpeakButton)를 끼운다 — 원천 = 지금 힌트 문장 라벨(화면 글). 서비스가 없으면 자리는 빈 채
func bind_speech(services: AppServices) -> void:
	_services = services
	if services == null or speak_slot == null:
		return
	var src: Array[Control] = [_text]
	speak_slot.mount(SpeakButton.create(services, src))


## 힌트 단계 level(1~max)의 문장 키를 보인다
func show_hint(level: int, max_level: int, text_key: String) -> void:
	_level = level
	_max = max_level
	_title.set_key("core.ui.hint.title", {"n": level, "max": max_level})
	_text.set_key(text_key, {})
	more_button.visible = level < max_level
	_dots.queue_redraw()
	if _presenter_key.is_empty():
		_face.set_boko(_services)


func get_level() -> int:
	return _level


## (P5-E2) 머리 = 그 NPC(얼굴 원 = 몸 색 + 이름). 빈 키 = 기본 안내 얼굴
func set_presenter(npc_name_key: String, body_color: Color) -> void:
	_presenter_key = npc_name_key
	var npc: bool = not npc_name_key.is_empty()
	_face.visible = not npc
	if not npc and visible:
		_face.set_boko(_services)
	_badge.visible = npc
	_badge.set_color(body_color)
	_npc_name.visible = npc
	_npc_name.set_key(npc_name_key, {})


## 안내 얼굴(보코 — 시험·진단)
func guide_badge() -> NpcBadge:
	return _face


## (D-193) 머리 얼굴 = 그 친구의 3D 초상(없으면 몸 색 원)
func badge() -> NpcBadge:
	return _badge


## 지금 머리의 NPC 이름 키("" = 기본 안내 얼굴 — 시험·진단)
func presenter_key() -> String:
	return _presenter_key


## 머리 NPC 얼굴(그려지는 색 — 시험·진단)
func presenter_badge() -> NpcBadge:
	return _badge


## 머리 NPC 이름 글(시험·진단)
func presenter_label() -> LocText:
	return _npc_name


func set_layout_mode(mode: String) -> void:
	_mode = "compact" if mode == "compact" else "regular"
	var px: float = float(FACE_PX[_mode])
	_face.custom_minimum_size = Vector2(px, px)
	_badge.custom_minimum_size = Vector2(px, px)


func card_width() -> float:
	return float(WIDTH[_mode])


## 카드 너비가 w일 때의 짜임: [더 큰 힌트]를 글 옆과 아래 가운데 카드가 더 낮은 쪽에. 글 너비도 여기서 정한다(배치를 기다리지 않고 바로 맞는 높이가 나오게)
func fit_width(w: float) -> void:
	var box: StyleBox = get_theme_stylebox(&"panel")
	var room: float = w - (box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT) if box != null else 0.0)
	var text_w: float = room
	if more_button.visible:
		var gap: float = float(_body.get_theme_constant(&"separation"))
		var more: Vector2 = more_button.get_combined_minimum_size()
		var side_w: float = room - gap - more.x
		var below: bool = side_w < room * 0.4 or maxf(_text_height(side_w), more.y) > _text_height(room) + gap + more.y
		if _body.vertical != below:
			_body.vertical = below
		if not _body.vertical:
			text_w = side_w
	text_w = floorf(text_w)
	if absf(_text.custom_minimum_size.x - text_w) >= 0.5:
		_text.custom_minimum_size = Vector2(text_w, 0.0)
		_text.size = Vector2(text_w, _text.size.y)
		_text.update_minimum_size()


func _text_height(w: float) -> float:
	return AutoFit.label_height(_text, AutoFit.wrapped_lines(_text, AutoFit.shown_text(_text), _text.get_theme_font_size(&"font_size"), w))


func _draw_dots() -> void:
	var ink: Color = BlockView.pal(_dots, &"ink")                    # (P6-ED CR-AX-4) 색 묶음
	for i: int in range(_max):
		var c := Vector2(10.0 + 22.0 * float(i), _dots.size.y * 0.5)
		if i < _level:
			_dots.draw_circle(c, 7.0, ink)
		else:
			_dots.draw_arc(c, 6.0, 0.0, TAU, 20, ink, 2.0, true)
