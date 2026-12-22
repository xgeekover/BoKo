extends Control
## 시작 오류 `boot_error`(WF-14 §6 · ARCHITECTURE §5.8 LK-5). args: {"error": BokoError}.
## - already_running(두 번째 실행, LK-5): "보코가 이미 켜져 있어!" + 작게 "방금 꺼졌다면 잠깐 뒤에 다시 눌러 줘" + [알겠어] → 종료(T16).
## - 그 밖(Core 데이터·Core 카탈로그 실패 = Core 버그): "앗, 게임을 시작하지 못했어요. 어른에게 알려 주세요." + 작은 글
##   "기록 파일: user://logs/boko.log"(보호자용 — 링크 아님) + [끝내기]. WF-14의 [다시 해 보기]는 P1에 없다 — 부팅을 같은 프로세스에서
##   다시 도는 계약이 정본에 없다(N-E14). 무섭지 않게: 빨간 글·영어 오류 코드 없음.

const ALREADY_RUNNING: StringName = &"already_running"
const LOG_PATH_SHOWN: String = "user://logs/boko.log"
const CARD_WIDTH: float = 880.0

var _services: AppServices = null
var _code: StringName = &""
var _button: Button = null


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	var e: BokoError = args.get("error", null) as BokoError
	_code = e.code if e != null else &""
	var key: String = e.user_message_key if e != null and not e.user_message_key.is_empty() else "core.ui.notice.boot_failed"
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	var card := PanelContainer.new()
	card.theme_type_variation = &"CardPanel"
	card.custom_minimum_size = Vector2(CARD_WIDTH, 0.0)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	card.add_child(box)
	var message: Label = UiBuild.wrap_label(key, &"HeadingLabel", CARD_WIDTH - 2.0 * UiTokens.GAP_XL)
	message.name = "Message"
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(message)
	if _code == ALREADY_RUNNING:
		var hint: Label = UiBuild.wrap_label("core.ui.notice.already_running.hint", &"BodyLabel", CARD_WIDTH - 2.0 * UiTokens.GAP_XL)
		hint.name = "Hint"
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(hint)
		_button = UiBuild.button("core.ui.ok", &"PrimaryButton", Vector2(UiTokens.DIALOG_BUTTON_W, UiTokens.DIALOG_BUTTON_H))
		UiBuild.set_icon(_button, "check", 48)   # (BUG-0113) 「알겠어」는 어디서나 같은 그림
	else:
		var log_hint: LocText = UiBuild.loc_text("core.ui.notice.boot_failed.log_hint", {"path": LOG_PATH_SHOWN})
		log_hint.name = "LogHint"
		log_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(log_hint)
		_button = UiBuild.button("core.ui.menu.quit", &"PrimaryButton", Vector2(UiTokens.DIALOG_BUTTON_W, UiTokens.DIALOG_BUTTON_H))
		UiBuild.set_icon(_button, "power", 48)   # (BUG-0113) 메인 메뉴 「끝내기」와 같은 그림
	_button.name = "Quit"
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.pressed.connect(_on_quit)
	box.add_child(_button)
	add_child(UiBuild.centered(card))


func get_error_code() -> StringName:
	return _code


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_button.grab_focus()


func handle_back() -> bool:
	return true   # 뒤로 갈 곳이 없다 — 버튼으로만 끝낸다


func _on_quit() -> void:
	_services.game.request_quit()
