extends Control
## 확인 대화 상자 `confirm`(WF-14 §3) — 720×400, 제목 32 px + 본문 ≤ 2문장 + [취소(기본 포커스 — 안전한 쪽)] [확인] 각 280×88.
## 여는 쪽이 open_modal()이 돌려준 노드의 confirmed 신호에 자기 **메서드**를 연결한다(노드와 함께 끊긴다).
## args: {"title_key", "body_key", "confirm_key", "cancel_key"} (WF-14: core.dialog.<id>.title|body|confirm|cancel)
signal confirmed()
signal cancelled()

const CARD_SIZE := Vector2(720.0, 400.0)

var _ui: UIManager = null
var _cancel: Button = null
var _confirm: Button = null


func setup(_services: AppServices, args: Dictionary) -> void:
	UiBuild.full_rect(self)
	add_child(UiBuild.dim())
	var card := PanelContainer.new()
	card.theme_type_variation = &"ModalPanel"
	card.custom_minimum_size = CARD_SIZE
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	var title: Label = UiBuild.label(String(args.get("title_key", "")), &"HeadingLabel")
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var body: Label = UiBuild.wrap_label(String(args.get("body_key", "")), &"BodyLabel", CARD_SIZE.x - 2.0 * UiTokens.GAP_XL)
	body.name = "Body"
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(body)
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	var btn_size := Vector2(UiTokens.DIALOG_BUTTON_W, UiTokens.DIALOG_BUTTON_H)
	_cancel = UiBuild.button(String(args.get("cancel_key", "")), &"PrimaryButton", btn_size)
	_cancel.name = "Cancel"
	_cancel.pressed.connect(_on_cancel)
	row.add_child(_cancel)
	_confirm = UiBuild.button(String(args.get("confirm_key", "")), &"SecondaryButton", btn_size)
	_confirm.name = "Confirm"
	_confirm.pressed.connect(_on_confirm)
	row.add_child(_confirm)
	add_child(UiBuild.centered(card))


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _cancel == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_cancel.grab_focus()   # 기본 포커스 = 안전한 쪽(Enter로 위험 동작이 실행되지 않게)


func handle_back() -> bool:
	_on_cancel()
	return true


func _on_cancel() -> void:
	cancelled.emit()
	_close()


func _on_confirm() -> void:
	_close()
	confirmed.emit()


func _close() -> void:
	if _ui != null:
		_ui.close_modal(&"confirm")
