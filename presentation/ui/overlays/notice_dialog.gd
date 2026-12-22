extends Control
## 알림 `notice`(WF-14 §4) — 보호자를 향한 안내 한 줄(해요체) + [알겠어]. 불러오기 안내(D44-1: SaveLoadResult.notice_key — 복구·새로 시작·
## 읽기 전용)를 메인 메뉴가 처음 열린 뒤 셸이 한 번 띄운다. 오류 코드·파일 경로·영어 기술 용어 없음.
## args: {"key": String}

const CARD_WIDTH: float = 720.0

var _ui: UIManager = null
var _key: String = ""
var _ok: Button = null


func setup(_services: AppServices, args: Dictionary) -> void:
	_key = String(args.get("key", ""))
	UiBuild.full_rect(self)
	add_child(UiBuild.dim())
	var card := PanelContainer.new()
	card.theme_type_variation = &"ModalPanel"
	card.custom_minimum_size = Vector2(CARD_WIDTH, 0.0)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	card.add_child(box)
	var body: Label = UiBuild.wrap_label(_key, &"BodyLabel", CARD_WIDTH - 2.0 * UiTokens.GAP_XL)
	body.name = "Body"
	box.add_child(body)
	_ok = UiBuild.button("core.ui.ok", &"PrimaryButton", Vector2(UiTokens.DIALOG_BUTTON_W, UiTokens.DIALOG_BUTTON_H))
	_ok.name = "Ok"
	UiBuild.set_icon(_ok, "check", 48)   # (BUG-0113) 「알겠어」 = 새 블록 카드 「알겠어」와 같은 그림
	_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ok.pressed.connect(_on_ok)
	box.add_child(_ok)
	add_child(UiBuild.centered(card))


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func get_key() -> String:
	return _key


func _ready() -> void:
	if _ok == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_ok.grab_focus()


func handle_back() -> bool:
	_on_ok()
	return true


func _on_ok() -> void:
	if _ui != null:
		_ui.close_modal(&"notice")
