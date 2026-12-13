extends Control
## 쉬어 가기 카드 `break_reminder`(UI_UX_SPEC 2.1절 "P6 새 화면 4" · WF-14 5절 · OD-17 → BRIEF D-110) — MODALS, args `{minutes:int}`.
## 800×480: 🌙 보코 얼굴 + 「잠깐 쉬어 갈까?」 + 「눈을 감고 다섯까지 세어 봐!」 + [계속하기] 하나(강제 종료 없음). 기본 포커스 = 계속하기,
## 뒤로·Esc = 계속하기(닫기). 닫히면 BreakReminderClock이 tree_exited를 보고 시계를 0부터 다시 잰다.
## 언제 띄울지(미루기 — 퍼즐 실행 중·다른 모달 위)는 이 카드가 아니라 BreakReminderClock이 정한다.
## 닫기: UIManager 스택에 있으면 close_modal(&"break_reminder"), 없으면(등록 전 — 시험이 직접 만든 카드) 스스로 queue_free.
## 움직임 줄이기 = 튀어 오름 대신 페이드 150 ms(UiMotion.pop_in — UI_UX_SPEC 7.7절).
signal continued()

const ID: StringName = &"break_reminder"
const CARD_SIZE := Vector2(800.0, 480.0)
const FACE_SIZE: float = 96.0
const ICON_PATH: String = UiBuild.UI_ICON_DIR + "guide_face.svg"
## 간격을 모를 때(args `{}` — 화면 순회)의 값. 카드 글에는 분을 넣지 않는다(WF-14 5절 문장 그대로) — 시험·진단용으로만 들고 있다
const DEFAULT_MINUTES: int = 0

var _services: AppServices = null
var _ui: UIManager = null
var _card: PanelContainer = null
var _continue: Button = null
var _minutes: int = DEFAULT_MINUTES
var _closed: bool = false


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_minutes = maxi(0, int(args.get("minutes", DEFAULT_MINUTES)))
	UiBuild.full_rect(self)
	add_child(UiBuild.dim())
	_card = PanelContainer.new()
	_card.name = "Card"
	_card.theme_type_variation = &"ModalPanel"
	_card.custom_minimum_size = CARD_SIZE
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	_card.add_child(box)
	var face := TextureRect.new()
	face.name = "Face"
	face.custom_minimum_size = Vector2(FACE_SIZE, FACE_SIZE)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(ICON_PATH):
		face.texture = load(ICON_PATH) as Texture2D
	box.add_child(face)
	var title: Label = UiBuild.label("core.dialog.break_reminder.title", &"HeadingLabel")
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = CARD_SIZE.x - 2.0 * UiTokens.GAP_XL
	box.add_child(title)
	var body: Label = UiBuild.wrap_label("core.dialog.break_reminder.body", &"BodyLabel", CARD_SIZE.x - 2.0 * UiTokens.GAP_XL)
	body.name = "Body"
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(body)
	_continue = UiBuild.button("core.dialog.break_reminder.continue", &"PrimaryButton",
			Vector2(UiTokens.DIALOG_BUTTON_W, UiTokens.DIALOG_BUTTON_H))
	_continue.name = "Continue"
	_continue.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_continue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiBuild.set_icon(_continue, "continue", 48)
	_continue.pressed.connect(_on_continue)
	box.add_child(_continue)
	add_child(UiBuild.centered(_card))


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _continue == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(ARCHITECTURE 4.3절-3)
		return
	_continue.grab_focus()
	UiMotion.pop_in(_card, _reduce_motion())


## 이 카드가 보여 주는 간격(분) — 시험·진단
func get_minutes() -> int:
	return _minutes


func handle_back() -> bool:
	_on_continue()
	return true


func _on_continue() -> void:
	if _closed:
		return
	_closed = true
	continued.emit()
	if _ui != null and _ui.get_stack_ids().has(ID):
		_ui.close_modal(ID)
	else:
		queue_free()


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))
