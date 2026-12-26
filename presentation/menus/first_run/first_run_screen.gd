class_name FirstRunScreen
extends Control
## 첫 실행(언어 → 별명) `first_run`(UI_UX_SPEC §2.1 #12 · §2.4 · WF-01 §2 · OD-21) — P4-U 단계 3. 메인 메뉴 위에 push(SceneManager MAIN_MENU
## 행 — `args.first_run`이고 화면 표에 first_run이 있을 때).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3). args = {}.
## ① 언어: 카드 2장(각 언어 자기 이름 — core.settings.language.ko/en). 누르면 **즉시** 바뀐다(SettingsService.set_locale — REQ-L10N-005).
##    처음 선택 = 지금 로케일(부팅이 OS 언어로 고른 값 — DATA_MODEL §12.4). 「다음 ▶」(주 행동).
## ② 별명(선택): 입력 칸(최대 12자 — SaveData.NICKNAME_MAX_LENGTH, D-011) · 추천 칩 4 · "진짜 이름 말고 별명을 써 줘" · 「건너뛰기」가 **주 행동**
##    (Q-14 — 별명 없이 시작) · 「이걸로 할래」. 저장 = **ProgressionService.set_nickname**만(PS-1 — 화면은 저장을 직접 고치지 않는다, R-19).
##    빈 칸으로 「이걸로 할래」 = 건너뛰기와 같다. 실명 유도 문구 없음.
## 끝 = GameManager.finish_first_run()(T4 → 첫 월드 허브 — 오프닝 이야기 흐름은 P4-G·P4-H). 열린 섬이 없으면(no_world) 안내 토스트 후 이 화면을
##   닫는다(메인 메뉴에서 다시 시작할 수 있다). 저장 실패는 토스트 뒤 진행 계속(WF-01 §2 — 별명은 메모리에 남음).
## (그림 다듬기 — D-193) 바탕 = 첫 화면의 3D(MenuBackdrop — 섬 위 보코)를 그대로 비춘다: 왼쪽에 로고 · 섬, 오른쪽에 카드. 3D가 없거나(시험 단독) 카드가 넓어 왼쪽이
##   모자라면 하늘 그라데이션 · 가운데 카드(예전 배치). 언어 단추 = 위아래로 크게, 고른 쪽에 ✓(색만으로 알리지 않는다).
## Esc·←: ②에서는 ①로, ①에서는 이 화면을 닫는다(false → UIManager pop — "언제든 건너뛸 수 있음").

const LOCALES: Array[String] = ["ko", "en"]
const LOCALE_CARD := Vector2(440.0, 116.0)
const LOGO_PX: int = 116
const LOGO_PX_ROOMY: int = 176
const SPLIT: float = 0.56                 # 넓은 창: 왼쪽 칸이 차지하는 폭 비율
const SIDE_MIN_W: float = 400.0           # 왼쪽(로고 · 섬) 칸이 이보다 좁으면 카드만 가운데에
const NEXT_SIZE := Vector2(280.0, 88.0)
const FIELD_SIZE := Vector2(640.0, 80.0)
const CHIP_SIZE := Vector2(136.0, 64.0)
const SUGGEST_KEYS: Array[String] = ["core.ui.first_run.nick_suggest.1", "core.ui.first_run.nick_suggest.2",
		"core.ui.first_run.nick_suggest.3", "core.ui.first_run.nick_suggest.4"]
const ICON_DIR: String = "res://assets/ui/icons/ui/"

signal finished(nickname_saved: bool)

var _services: AppServices = null
var _ui: UIManager = null
var _step: int = 1
var _lang_card: Control = null
var _nick_card: Control = null
var _locale_buttons: Dictionary = {}      # locale → Button
var _next: Button = null
var _field: LineEdit = null
var _skip: Button = null
var _use: Button = null
var _done: bool = false
var _sky: Control = null
var _side: VBoxContainer = null           # 왼쪽 로고 · 섬 자리
var _logo: BrandLogo = null
var _stage_box: Control = null
var _backdrop: MenuBackdrop = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	UiBuild.full_rect(self)
	_sky = UiBuild.sky()
	add_child(_sky)
	_side = UiBuild.vbox(-UiTokens.GAP_S)
	_side.name = "Side"
	_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo = BrandLogo.new()
	_logo.letter_px = LOGO_PX
	_logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_side.add_child(_logo)
	var ribbon := BrandRibbon.new()
	ribbon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_side.add_child(ribbon)
	_stage_box = Control.new()
	_stage_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_side.add_child(_stage_box)
	_side.visible = false
	add_child(_side)
	_lang_card = UiBuild.centered(_build_language())
	_lang_card.name = "LanguageStep"
	add_child(_lang_card)
	_nick_card = UiBuild.centered(_build_nickname())
	_nick_card.name = "NicknameStep"
	add_child(_nick_card)
	services.events.settings_changed.connect(_on_settings_changed)
	_show_step(1)
	_refresh_locale()


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3)
		return
	_focus_step()
	resized.connect(_arrange)
	_stage_box.item_rect_changed.connect(_place_stage)
	_attach_backdrop.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and _next != null:
		_size_locale_text()
		_arrange.call_deferred()
	elif what == NOTIFICATION_TRANSLATION_CHANGED and _next != null:
		_arrange.call_deferred()


## 언어 이름은 크게(테마의 제목 크기 — 큰 글자 설정을 따라간다)
func _size_locale_text() -> void:
	for b: Variant in _locale_buttons.values():
		(b as Button).add_theme_font_size_override(&"font_size", get_theme_font_size(&"font_size", &"HeadingLabel"))


## 첫 화면 3D(SceneManager가 메인 메뉴 다음에 붙인다)를 찾아 섬을 왼쪽 칸에 세운다
func _attach_backdrop() -> void:
	if is_inside_tree():
		_backdrop = get_tree().get_first_node_in_group(MenuBackdrop.GROUP) as MenuBackdrop
		_arrange()


## 왼쪽 = 로고 · 섬, 오른쪽 = 카드. 3D가 없거나 왼쪽 칸이 모자라면 카드만 가운데
func _arrange() -> void:
	if not is_inside_tree() or _side == null:
		return
	var roomy: bool = size.x >= UiTokens.PUZZLE_REGULAR_MIN.x
	_logo.letter_px = LOGO_PX_ROOMY if roomy else LOGO_PX
	var pad: float = float(UiTokens.GAP_XL if roomy else UiTokens.GAP_L)
	var card_box: Control = _lang_card if _step == 1 else _nick_card
	var card_w: float = (card_box.get_child(0) as Control).get_combined_minimum_size().x
	var split_max: float = size.x - card_w - pad * 2.0                      # 왼쪽 칸의 오른쪽 끝(카드가 들어갈 자리를 남긴다)
	var beside: bool = _backdrop != null and is_instance_valid(_backdrop) and split_max - pad >= maxf(SIDE_MIN_W, _side.get_combined_minimum_size().x)
	var split: float = minf(size.x * SPLIT, split_max)
	_side.visible = beside
	_sky.visible = not beside
	_side.position = Vector2(pad, pad)
	_side.size = Vector2(maxf(split - pad, 0.0), size.y - pad - float(UiTokens.GAP_S))
	for c: Control in [_lang_card, _nick_card]:
		c.offset_left = split if beside else 0.0
	_place_stage()


func _place_stage() -> void:
	if _side.visible and _backdrop != null and is_instance_valid(_backdrop):
		_backdrop.set_stage_rect(_stage_box.get_global_rect())


func handle_back() -> bool:
	if _step == 2:
		_show_step(1)
		return true
	return false


# ------------------------------------------------------------------------------------------------ 시험·진단(공개)
func get_step() -> int:
	return _step


func press_locale(locale: String) -> void:
	_on_locale(locale)


func press_next() -> void:
	_on_next()


func set_nickname_text(text: String) -> void:
	_field.text = text
	_field.text_changed.emit(_field.text)


func get_nickname_text() -> String:
	return _field.text


func press_suggestion(index: int) -> void:
	_on_suggest(SUGGEST_KEYS[index])


func press_skip() -> void:
	_on_skip()


func press_use() -> void:
	_on_use()


func get_field() -> LineEdit:
	return _field


# ------------------------------------------------------------------------------------------------ 만들기
func _build_language() -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "LanguageCard"
	card.theme_type_variation = &"ModalPanel"
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(col)
	var globe := TextureRect.new()
	globe.texture = _tex("globe")
	globe.custom_minimum_size = Vector2(72.0, 72.0)
	globe.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	globe.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	globe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(globe)
	var row: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	col.add_child(row)
	for loc: String in LOCALES:
		var b: Button = UiBuild.button("core.settings.language." + loc, &"SecondaryButton", LOCALE_CARD)
		b.name = "Locale_" + loc
		b.pressed.connect(_on_locale.bind(loc))
		row.add_child(b)
		_locale_buttons[loc] = b
	_next = UiBuild.button("core.ui.next", &"PrimaryButton", NEXT_SIZE)
	_next.name = "Next"
	if UiBuild.set_icon(_next, "next", 48):
		_next.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_next.size_flags_horizontal = Control.SIZE_FILL
	_next.pressed.connect(_on_next)
	col.add_child(_next)
	return card


func _build_nickname() -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "NicknameCard"
	card.theme_type_variation = &"ModalPanel"
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	card.add_child(col)
	var title: Label = UiBuild.label("core.dialog.nickname.title", &"TitleLabel")
	title.name = "Title"
	col.add_child(title)
	_field = LineEdit.new()
	_field.name = "Nickname"
	_field.max_length = SaveData.NICKNAME_MAX_LENGTH
	_field.custom_minimum_size = FIELD_SIZE
	_field.placeholder_text = "core.ui.first_run.nick_placeholder"
	_field.focus_mode = Control.FOCUS_ALL
	_field.context_menu_enabled = false          # 엔진 기본 오른쪽 클릭 메뉴(어두운 영어 창)를 띄우지 않는다 — 복사 · 붙여 넣기는 키보드로 된다(BUG-0115)
	_field.text_submitted.connect(_on_submitted)
	col.add_child(_field)
	var chips: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	chips.name = "Suggestions"
	col.add_child(chips)
	for i: int in range(SUGGEST_KEYS.size()):
		var chip: Button = UiBuild.button(SUGGEST_KEYS[i], &"ChipButton", CHIP_SIZE)
		chip.name = "Suggest%d" % (i + 1)
		chip.pressed.connect(_on_suggest.bind(SUGGEST_KEYS[i]))
		chips.add_child(chip)
	var hint: Label = UiBuild.wrap_label("core.dialog.nickname.body", &"CaptionLabel", FIELD_SIZE.x)
	hint.name = "Hint"
	col.add_child(hint)
	var buttons: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	buttons.name = "Buttons"
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(buttons)
	_skip = UiBuild.button("core.ui.skip", &"PrimaryButton", NEXT_SIZE)
	_skip.name = "Skip"
	UiBuild.set_icon(_skip, "skip", 48)   # (BUG-0113) 대화 · 컷신 · 안내의 「건너뛰기」와 같은 그림
	_skip.pressed.connect(_on_skip)
	buttons.add_child(_skip)
	_use = UiBuild.button("core.ui.first_run.use_nick", &"SecondaryButton", NEXT_SIZE)
	_use.name = "Use"
	UiBuild.set_icon(_use, "check", 48)
	_use.pressed.connect(_on_use)
	buttons.add_child(_use)
	return card


func _show_step(step: int) -> void:
	_step = step
	_lang_card.visible = step == 1
	_nick_card.visible = step == 2
	if is_inside_tree():
		_focus_step()
		_arrange()


func _focus_step() -> void:
	if _step == 1:
		_next.grab_focus()
	else:
		_skip.grab_focus()   # 「건너뛰기」 기본 강조(Q-14)


func _refresh_locale() -> void:
	var current: String = _services.localization.get_locale() if _services.localization != null else ""
	for loc: String in LOCALES:
		var b: Button = _locale_buttons[loc]
		b.theme_type_variation = &"SelectedButton" if loc == current else &"SecondaryButton"
		if loc == current:
			UiBuild.set_icon(b, "check", 48)
		else:
			b.icon = null


# ------------------------------------------------------------------------------------------------ 입력
func _on_locale(locale: String) -> void:
	if _services.localization != null and _services.localization.get_locale() == locale:
		return
	var r: Result = _services.settings.set_locale(locale)
	_toast_on_write_failure(r)
	_refresh_locale()


func _on_settings_changed(section: StringName) -> void:
	if section == SettingsService.LOCALE_SECTION:
		_refresh_locale()


func _on_next() -> void:
	_show_step(2)


func _on_suggest(key: String) -> void:
	_field.text = tr(key).left(SaveData.NICKNAME_MAX_LENGTH)
	_field.caret_column = _field.text.length()


func _on_submitted(_text: String) -> void:
	_on_use()


func _on_skip() -> void:
	_finish(false)


## 「이걸로 할래」: 별명 저장(ProgressionService) → 끝. 빈 칸 = 건너뛰기. 저장 실패(불러오기 전 등) = 토스트 후 진행 계속
func _on_use() -> void:
	var nick: String = _field.text.strip_edges()
	if nick.is_empty():
		_finish(false)
		return
	var saved: bool = false
	if _services.progression != null:
		var r: Result = _services.progression.set_nickname(nick)
		saved = r.ok
		if not r.ok and r.has_error_code(&"save_unavailable"):
			_services.events.toast_requested.emit("core.ui.toast.save_failed", {})
	_finish(saved)


func _finish(saved: bool) -> void:
	if _done:
		return
	_done = true
	_services.settings.keep()
	finished.emit(saved)
	var r: Result = _services.game.finish_first_run()
	if r.ok:
		return
	_done = false
	if r.has_error_code(&"no_world"):
		_services.events.toast_requested.emit("core.ui.notice.no_world", {})
		if _ui != null:
			_ui.pop()


func _toast_on_write_failure(r: Result) -> void:
	if r == null:
		return
	for w: BokoError in r.warnings:
		if w != null and w.code == &"settings_write_failed":
			_services.events.toast_requested.emit("core.ui.toast.save_failed", {})
			return


static func _tex(icon: String) -> Texture2D:
	var path: String = ICON_DIR + icon + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
