@abstract
class_name StudioModal
extends Control
## 퍼즐 위에 뜨는 스튜디오 모달(이름 카드 · 별 카드)의 공통 틀: 어두운 바탕 + 카드[몸통(길면 넘김) + 단추 줄(늘 보임)] · 다시 풀기/하기 · 떠나기 · 누름 지킴이.
## **누름 지킴이**(보상 화면과 같은 까닭 — BUG-0127 · BUG-0136): 성공 말풍선을 잇달아 누르던 손이 카드를 보기도 전에 단추를 누르지 않게, 처음 그려진 뒤 0.5 s 안의
##   누름과 그 자리에서 이어지는 누름(가장 오래 1.5 s)을 먹는다. 연출이 남아 있으면 첫 누름은 연출만 끝낸다.
## 다시 = 보상 화면의 「다시 하기」와 같다: 모달 닫기 → dismiss_result(T9) → 처음 자리로(프로그램은 그대로). Esc도 같은 길.

const BUTTON_H: float = 72.0
const PRIMARY_H: float = 88.0
const EDGE: int = 8                         # 몸통 안쪽 여백(초점 고리가 넘김 칸 끝에서 잘리지 않게)
const KEY_SPOT := Vector2(-9999.0, -9999.0)

var _services: AppServices = null
var _ui: UIManager = null
var _args: Dictionary = {}
var _reduce: bool = false
var _compact: bool = false
var _card: PanelContainer = null
var _body: ScrollContainer = null
var _content: VBoxContainer = null
var _buttons: HBoxContainer = null
var _opened_at: float = 0.0
var _eaten_at: float = -INF
var _eaten_where: Vector2 = KEY_SPOT
var _mash_from: float = -INF


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_args = args
	_reduce = StudioUi.reduce_motion(services)


func bind_ui(ui: UIManager) -> void:
	_ui = ui


## 이 모달의 화면 ID(UIManager.MODALS)
@abstract func modal_id() -> StringName

## 카드 폭(논리 px — 화면보다 넓으면 화면에 맞춘다)
@abstract func card_width() -> float

## 몸통(_content)과 단추 줄(_buttons)을 채운다
@abstract func _fill() -> void

## 열릴 때 초점
@abstract func _first_focus() -> Control


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):
		return
	_opened_at = _now()
	get_tree().process_frame.connect(_on_first_frame, CONNECT_ONE_SHOT)
	var view: Vector2 = get_viewport_rect().size
	_compact = view.x < UiTokens.PUZZLE_REGULAR_MIN.x or view.y < UiTokens.PUZZLE_REGULAR_MIN.y
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(UiBuild.dim())
	_card = PanelContainer.new()
	_card.name = "Card"
	_card.theme_type_variation = &"ModalPanel"
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	box.name = "Box"
	_card.add_child(box)
	_body = ScrollContainer.new()
	_body.name = "Body"
	_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.follow_focus = true
	box.add_child(_body)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		pad.add_theme_constant_override(side, EDGE)
	_body.add_child(pad)
	_content = UiBuild.vbox(UiTokens.GAP_M)
	_content.name = "Content"
	pad.add_child(_content)
	_buttons = UiBuild.hbox(UiTokens.GAP_M)
	_buttons.name = "Buttons"
	var row := MarginContainer.new()
	row.name = "ButtonRow"
	row.add_theme_constant_override(&"margin_left", EDGE)
	row.add_theme_constant_override(&"margin_right", EDGE)
	row.add_child(_buttons)
	box.add_child(row)
	add_child(UiBuild.centered(_card))
	_fill()
	pad.minimum_size_changed.connect(_clamp, CONNECT_DEFERRED)
	_clamp()
	_clamp.call_deferred()
	_first_focus().grab_focus()


func handle_back() -> bool:
	retry()
	return true


## 다시 풀기 · 다시 하기
func retry() -> void:
	var session: StageSession = _services.stage_manager.get_session() if _services.stage_manager != null else null
	var controller: ExecutionController = session.get_controller() if session != null else null
	if _ui != null:
		_ui.close_modal(modal_id())
	_services.game.dismiss_result()
	if controller != null:
		controller.reset()


## 스튜디오로(GameManager.set_studio_back이 정한 자리). 받아들이지 않으면 그대로 둔다(다시 누를 수 있다)
func leave() -> void:
	if _services.game.leave_stage().ok and _ui != null:
		_ui.close_modal(modal_id())


func inner_width() -> float:
	return _card.custom_minimum_size.x - 2.0 * float(UiTokens.GAP_XL) - 2.0 * float(EDGE)


func _button(node_name: String, key: String, icon_name: String, primary: bool, width: float, action: Callable) -> Button:
	var b: Button = UiBuild.button(key, &"PrimaryButton" if primary else &"SecondaryButton", Vector2(width, PRIMARY_H if primary else BUTTON_H))
	b.name = node_name
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiBuild.set_icon(b, icon_name, 48 if primary else 40)
	b.pressed.connect(action)
	return b


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _card != null and is_inside_tree():
		_clamp.call_deferred()


## 카드 폭과 몸통 높이를 지금 화면에 맞춘다(열 때 · 화면 크기 · 언어 · 글자 크기가 바뀔 때): 다 들어가면 그대로, 아니면 몸통만 넘긴다
func _clamp() -> void:
	if _card == null or not is_inside_tree():
		return
	var view: Vector2 = get_viewport_rect().size
	_card.custom_minimum_size.x = minf(card_width(), view.x - 2.0 * float(UiTokens.GAP_L))
	_relayout()
	var full: float = (_body.get_child(0) as Control).get_combined_minimum_size().y
	var around: float = _card.get_combined_minimum_size().y - _body.custom_minimum_size.y
	_body.custom_minimum_size.y = minf(full, view.y - 2.0 * float(UiTokens.GAP_S) - around)


## 카드 폭이 정해진 뒤 안쪽 것을 다시 맞춘다(글자 맞춤 등)
func _relayout() -> void:
	pass


# ------------------------------------------------------------------------------------------------ 누름 지킴이

func opened_for_sec() -> float:
	return _now() - _opened_at


## 남은 연출이 있나 · 바로 끝내기(별 카드가 덮어쓴다)
func is_animating() -> bool:
	return false


func finish_animation() -> void:
	pass


func _on_first_frame() -> void:
	_opened_at = _now()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or (_ui != null and _ui.get_top_screen() != self):
		return
	var mouse := event as InputEventMouseButton
	var eat: bool = false
	if mouse != null:
		eat = mouse.pressed and mouse.button_index <= MOUSE_BUTTON_MIDDLE and _eats(mouse.global_position)
	elif event is InputEventKey and event.is_action(&"ui_accept", true):
		eat = _eats(KEY_SPOT) if event.is_pressed() else opened_for_sec() < RewardScreen.SKIP_AFTER_SEC
	elif event is InputEventKey and event.is_action(&"ui_back"):
		eat = opened_for_sec() < RewardScreen.SKIP_AFTER_SEC
	if eat:
		get_viewport().set_input_as_handled()


func _eats(at: Vector2) -> bool:
	var fresh: bool = opened_for_sec() < RewardScreen.SKIP_AFTER_SEC
	if not fresh and is_animating():
		finish_animation()
		fresh = true
	if fresh:
		_mash_from = _now()
	elif _now() - _eaten_at >= RewardScreen.SKIP_AFTER_SEC or at.distance_to(_eaten_where) > RewardScreen.SAME_SPOT_PX \
			or _now() - _mash_from >= RewardScreen.MASH_MAX_SEC:
		return false
	_eaten_at = _now()
	_eaten_where = at
	return true


func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0
