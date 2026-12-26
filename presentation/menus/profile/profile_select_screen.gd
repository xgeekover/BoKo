class_name ProfileSelectScreen
extends Control
## 「누가 놀까?」 `profile_select`(0.6.0 — ADR-0031 · 사용자 요청 2026-12-26): 한 컴퓨터에서 아이마다 자기 기록으로 들어가는 곳. 메인 메뉴 위에 push —
## 켤 때 친구가 둘 이상이면(SceneManager · args {at_start: true}) 또는 메인 메뉴 오른쪽 위 「친구 바꾸기」.
## - 카드 = 그 친구의 보코(입은 옷 · 몸 색 그대로) · 별명 · 별 수. 별명이 없으면 "친구 n". 지금 친구 = 노란 카드 + ✓ + 「지금」(색만으로 알리지 않는다).
##   자리는 늘 같다(ProfileService — 자리 순서). 글을 못 읽어도 자기 보코로 찾는다.
## - 마지막 카드 = 「새 친구」(빈자리가 있을 때만) → 언어 · 별명 묻기부터. 여섯이 다 차면 카드 대신 안내 한 줄.
## - 지금 친구를 고르면 그냥 닫는다. 다른 친구 = GameManager.play_as(메인 메뉴를 그 친구의 것으로 새로 연다). 저장하지 못했으면 바꾸지 않고 토스트.
## - 비밀번호가 없다(사용자 결정). 빼기는 여기 없다 — 보호자 공간(아이가 실수로 지우지 않게).
## - 뒤로 · Esc = 지금 친구 그대로 닫기. 첫 초점 = 지금 친구(Enter 한 번이면 이어진다).

const COLUMNS: int = 3
const CARD := Vector2(344.0, 336.0)
const CARD_COMPACT := Vector2(296.0, 252.0)
const PORTRAIT_PX: float = 184.0
const PORTRAIT_PX_COMPACT: float = 120.0
const BACK_SIZE := Vector2(160.0, 64.0)
const STAR_PX: float = 30.0

var _services: AppServices = null
var _ui: UIManager = null
var _margin: MarginContainer = null
var _back: Button = null
var _grid: GridContainer = null
var _cards: Dictionary = {}               # StringName(자리, &"" = 새 친구) → Button
var _compact: bool = false


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	services.profiles.settle()                      # 방금 만든 친구도 카드로 보이게(저장이 미뤄져 있을 수 있다)
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	_margin = MarginContainer.new()
	_margin.name = "Margin"
	UiBuild.full_rect(_margin)
	add_child(_margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	_margin.add_child(col)
	var header: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	header.name = "Header"
	col.add_child(header)
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", BACK_SIZE)
	_back.name = "Back"
	UiBuild.set_icon(_back, "back", 40)
	_back.pressed.connect(_close)
	header.add_child(_back)
	var title: Label = UiBuild.label("core.ui.profile.title", &"TitleLabel")
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var balance := Control.new()                    # 제목이 화면 가운데에 오게 — 뒤로 단추만큼 비운다
	balance.custom_minimum_size = BACK_SIZE
	balance.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(balance)
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(center)
	_grid = GridContainer.new()
	_grid.name = "Friends"
	_grid.add_theme_constant_override(&"h_separation", UiTokens.GAP_L)
	_grid.add_theme_constant_override(&"v_separation", UiTokens.GAP_L)
	center.add_child(_grid)
	var full: Label = UiBuild.wrap_label("core.ui.profile.full", &"MessageLabel")
	full.name = "Full"
	full.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	full.visible = not services.profiles.can_add()
	col.add_child(full)
	_fill()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3)
		return
	_focus_current()


func handle_back() -> bool:
	return false                                    # UIManager가 닫는다 — 지금 친구 그대로


# ------------------------------------------------------------------------------------------------ 시험 · 진단(공개)
func get_card(profile: StringName) -> Button:
	return _cards.get(profile, null) as Button


func card_profiles() -> Array[StringName]:
	var out: Array[StringName] = []
	for k: StringName in _cards.keys():
		out.append(k)
	return out


# ------------------------------------------------------------------------------------------------ 만들기
func _fill() -> void:
	for c: Node in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	_cards.clear()
	for card: ProfileCard in _services.profiles.list_cards():
		_add(card.profile, _build_card(card))
	if _services.profiles.can_add():
		_add(&"", _build_new())
	_grid.columns = clampi(_cards.size(), 1, COLUMNS)


func _add(profile: StringName, b: Button) -> void:
	b.pressed.connect(_on_card.bind(profile))
	_grid.add_child(b)
	_cards[profile] = b


func _build_card(card: ProfileCard) -> Button:
	var b: Button = _shell(&"SelectedButton" if card.is_current else &"SecondaryButton")
	b.name = "Friend_" + String(card.profile)
	var col: VBoxContainer = b.get_node(^"Inner") as VBoxContainer
	var face: PortraitView = PortraitView.create_boko_wearing(_services, _services.progression.loadout_of(card.loadout), _face_px())
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(face)
	col.add_child(name_label(card, &"HeadingLabel"))
	var line: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	line.name = "Line"
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(line)
	if card.is_current:
		line.add_child(_icon("check"))
		var now: Label = UiBuild.label("core.ui.profile.now", &"ChipLabel")
		now.name = "Now"
		now.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(now)
		var gap := Control.new()                    # 「지금」과 별 수는 다른 이야기 — 한 덩어리로 읽히지 않게
		gap.custom_minimum_size.x = UiTokens.GAP_S
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(gap)
	line.add_child(_icon("star"))
	var stars: LocText = UiBuild.loc_text("core.ui.profile.stars", {"stars": card.stars}, &"ChipLabel")
	stars.name = "Stars"
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(stars)
	return b


func _build_new() -> Button:
	var b: Button = _shell(&"SecondaryButton")
	b.name = "NewFriend"
	var col: VBoxContainer = b.get_node(^"Inner") as VBoxContainer
	var badge: RoundBadge = RoundBadge.with_icon(load(UiBuild.UI_ICON_DIR + "boko.svg") as Texture2D, _face_px() * 0.72, &"sunny", &"line_yellow", 0.62)
	badge.name = "NewBadge"
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(badge)
	var words: Label = UiBuild.label("core.ui.profile.new", &"HeadingLabel")
	words.name = "Name"
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(words)
	return b


## 별명 그대로(번역하지 않는다 — 아이가 쓴 글이 번역 키로 읽히지 않게). 없으면 "친구 n". 보호자 공간 · 메인 메뉴도 같은 이름을 쓴다
static func name_label(card: ProfileCard, variation: StringName) -> Label:
	var l: Label = null
	if card.nickname == "":
		l = UiBuild.loc_text("core.ui.profile.unnamed", {"n": card.number()}, variation)
	else:
		l = Label.new()
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.theme_type_variation = variation
		l.text = card.nickname
	l.name = "Name"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _shell(variation: StringName) -> Button:
	var b := Button.new()
	b.theme_type_variation = variation
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = CARD_COMPACT if _compact else CARD
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.name = "Inner"
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_left = UiTokens.GAP_M
	col.offset_right = -UiTokens.GAP_M
	col.offset_bottom = -UiTokens.LIP
	b.add_child(col)
	return b


func _icon(icon_name: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(UiBuild.UI_ICON_DIR + icon_name + ".svg") as Texture2D
	t.custom_minimum_size = Vector2(STAR_PX, STAR_PX)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _face_px() -> float:
	return PORTRAIT_PX_COMPACT if _compact else PORTRAIT_PX


# ------------------------------------------------------------------------------------------------ 동작
func _on_card(profile: StringName) -> void:
	if profile != &"" and profile == _services.profiles.current():
		_close()
		return
	var r: Result = _services.game.play_as(profile)
	if not r.ok and not r.has_error_code(&"transition_busy"):
		_services.events.toast_requested.emit("core.ui.toast.profile_failed", {})


func _close() -> void:
	if _ui != null:
		_ui.pop()


func _focus_current() -> void:
	var b: Button = get_card(_services.profiles.current())
	if b == null and not _cards.is_empty():
		b = _cards.values()[0] as Button
	(b if b != null else _back).grab_focus()


func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	var compact: bool = mode != UIManager.LayoutMode.REGULAR
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		_margin.add_theme_constant_override(side, UiTokens.GAP_L if compact else UiTokens.GAP_XL)
	if compact == _compact:
		return
	_compact = compact
	var had: bool = is_inside_tree() and _grid.is_ancestor_of(get_viewport().gui_get_focus_owner()) if is_inside_tree() and get_viewport().gui_get_focus_owner() != null else false
	_fill()
	if had:
		_focus_current()
