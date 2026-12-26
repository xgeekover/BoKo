extends Control
## 확인 대화 상자 `confirm`(WF-14 §3) — 720×400, 제목 32 px + 본문 ≤ 2문장 + [취소(기본 포커스 — 안전한 쪽)] [확인] 각 280×88.
## 여는 쪽이 open_modal()이 돌려준 노드의 confirmed 신호에 자기 **메서드**를 연결한다(노드와 함께 끊긴다).
## args: {"title_key", "body_key", "confirm_key", "cancel_key"} (WF-14: core.dialog.<id>.title|body|confirm|cancel) ·
##   (BUG-0113) 선택 {"confirm_icon", "cancel_icon"}(UiBuild.set_icon 이름).
## **(BUG-0113 — REQ-UI-012)** 두 단추의 그림은 **그 상자가 하는 일**을 따른다: 주지 않으면 확인 키의 <id>로 ICONS에서 고른다. 없애는 일(블록 모두 빼기 ·
##   기록 지우기)은 휴지통 — 체크(✓ "잘했어")를 쓰지 않는다. 취소 = ←(뒤로 — 하던 곳으로 돌아감. ✕는 꾸미기 「벗기」의 그림이고 휴지통 옆에서 "지우기"로
##   읽힌다). 끝내기 상자의 취소 「더 놀기」는 이어하기 그림. 표에 없는 상자는 ⚠(조심) — 새 상자는 ICONS에 한 줄 더한다(test_button_icons.gd가 센다).
signal confirmed()
signal cancelled()

const CARD_SIZE := Vector2(720.0, 400.0)
const ICON_PX: int = 48                 # 88 px 단추 → 48(UX-R07)
const ICON_CANCEL: String = "back"
const ICON_UNKNOWN: String = "warn"
## 상자 id(core.dialog.<id>.confirm) → [확인 그림, 취소 그림]. 여는 단추와 같은 그림을 쓴다(끝내기 = 메인 메뉴 「끝내기」, 기본값 = 「기본값으로」, 빼기 = 편집기 「빼기」)
const ICONS: Dictionary = {
	"quit": ["power", "continue"],
	"defaults": ["reset", ICON_CANCEL],
	"clear_all": ["editor/trash", ICON_CANCEL],
	"erase": ["editor/trash", ICON_CANCEL],
	"remove_friend": ["editor/trash", ICON_CANCEL],      # (0.6.0) 보호자 공간의 친구 빼기
	"studio_delete": ["editor/trash", ICON_CANCEL],      # (0.4.0) 내 스튜디오 지우기
	"studio_changed": ["editor/hand", ICON_CANCEL],      # (0.4.0) 옛 풀이가 안 통함 → 고치기
}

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
	var icons: Array = icons_for(args)
	UiBuild.set_icon(_cancel, String(icons[1]), ICON_PX)
	_cancel.pressed.connect(_on_cancel)
	row.add_child(_cancel)
	_confirm = UiBuild.button(String(args.get("confirm_key", "")), &"SecondaryButton", btn_size)
	_confirm.name = "Confirm"
	UiBuild.set_icon(_confirm, String(icons[0]), ICON_PX)
	_confirm.pressed.connect(_on_confirm)
	row.add_child(_confirm)
	add_child(UiBuild.centered(card))


## [확인 그림, 취소 그림] — 인수(confirm_icon·cancel_icon)가 먼저, 없으면 확인 키의 상자 id로 ICONS, 표에도 없으면 [⚠, ←]
static func icons_for(args: Dictionary) -> Array:
	var key: String = String(args.get("confirm_key", ""))
	var id: String = key.trim_prefix("core.dialog.").trim_suffix(".confirm")
	var row: Array = ICONS.get(id, [ICON_UNKNOWN, ICON_CANCEL])
	return [String(args.get("confirm_icon", row[0])), String(args.get("cancel_icon", row[1]))]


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
