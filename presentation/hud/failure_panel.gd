class_name FailurePanel
extends PanelContainer
## 종료 실패 패널(UI_UX_SPEC §6.8 · WF-08 §2 — P3-V). 자료 = ExecutionDebugger.explain() → FailureExplanation **그대로**(원인을 다시
## 계산하지 않는다): 머리말 cheer_key(32 px) · message_key/args · 💭 tip_key(정답 아님) + 버튼 [💡 힌트 보기](suggest.hint_level > 0) ·
## [▶| 한 단계씩](suggest.try_step) · [✓ 고쳐 볼게](늘 — 칩으로 접기). 같은 실패(같은 code·같은 칸) 2회 = 보코 생각 한 줄
## core.ui.fail.repeat로 짧아지고 힌트·한 단계 버튼 강조, 3회 = 💭 아래 힌트 1단계 문장 한 줄 미리 보기(자동으로 열지 않는다 — REQ-PROG-018).
## 색은 테두리(oops.orange)뿐, 바탕은 밝게(빨강 0 — UX-R22). 버튼 줄은 넘치면 다음 줄로(HFlow — en·xx·큰 글자에서도 BoardFrame 밖으로 안 나감).
## 높이가 모자라면(작은 BoardFrame · 큰 글자 · 긴 문장 — Queen D-059 ②) 머리말과 버튼 줄은 늘 보이고 가운데 문장 몸통만 세로로 넘긴다
## (ScrollContainer — 키보드 포커스로 닿음, 새 실패마다 맨 위로). 오버레이는 content_height()로 다 보일 높이를 묻고 줄 수 있는 만큼 준다.
## (P5-E2 — 함께 풀기 UI_UX_SPEC §6.10) 몸통 **맨 위 줄** = 함께 풀기 줄(TogetherRow: NPC 얼굴(몸 색 원) + 이름 + 한 줄):
##   · show_together(&"offer") = 권유 core.ui.banner.together_offer + 단추 「같이 풀기」·「혼자 할래」(단추 줄 맨 앞 — 늘 보임). 권유 중에는 💡(같은 일 —
##     다음 힌트 열기)를 숨겨 단추를 겹쳐 두지 않는다. §6.8 같은 실패 반복 줄(core.ui.fail.repeat)과 겹치면 한 줄로 합친다(반복 줄 대신 권유 줄).
##   · show_together(&"last") = 마지막 힌트까지 봤음 core.ui.banner.together_last + ▶| 한 단계씩 강조(보이고 고른 모양).
##   · set_together_active(true)(아이가 「같이 풀기」를 고른 뒤 그 세션) = 💡 단추 글 → 「다음 힌트」(core.ui.together.next_hint — 같은 동작).
## (D-193 검토) 낮은 짜임: 얼굴(보코의 3D 초상) 옆에 머리말 + 두 줄(무엇이 · 💭), 그 아래 단추 한 줄이 패널 너비를 다 쓴다(좁으면 그림 · 여백 · 글자를 줄여 한 줄로 —
##   _fit_buttons, 그래도 안 되면 다음 줄). 글은 넘기지 않고 다 보인다(min_body_height) — 보드의 반을 훌쩍 넘을 만큼 길 때만 몸통을 넘긴다.
##   줄 상태는 실패마다 처음으로(show_explanation) — 오버레이가 그 실패 뒤에 다시 부른다. 정답·실패 횟수 숫자는 어디에도 없다(D-026 · F10).

signal content_resized()

signal hint_requested()
signal try_step_requested()
signal folded()
signal together_accepted()
signal together_declined()

const ICON_DIR: String = "res://assets/ui/icons/ui/"
const FACE_PX: Dictionary = {"regular": 88, "compact": 72}
const NPC_PX: Dictionary = {"regular": 48, "compact": 40}
## 단추 한 줄을 만들 때 차례로 써 보는 [그림 크기, 좌우 여백](0 = 테마 그대로)
const BUTTON_STEPS: Array = [[40, 0], [36, 16], [32, 12], [28, 8]]
const TIP_PX: float = 32.0
const HINT_KEY: String = "core.ui.fail.show_hint"
const NEXT_HINT_KEY: String = "core.ui.together.next_hint"
const OFFER_KEY: String = "core.ui.banner.together_offer"
const LAST_KEY: String = "core.ui.banner.together_last"

var hint_button: Button = null
var step_button: Button = null
var fold_button: Button = null
var accept_button: Button = null      # (P5-E2) 「🤝 같이 풀기」
var decline_button: Button = null     # (P5-E2) 「혼자 할래」

var _face: HintCard.NpcBadge = null       # 보코
var _cheer: LocText = null
var _message: LocText = null
var _tip_row: HBoxContainer = null
var _tip: LocText = null
var _repeat: LocText = null
var _preview: LocText = null
var _explanation: FailureExplanation = null
var _col: VBoxContainer = null
var _scroll: ScrollContainer = null
var _body: VBoxContainer = null
var _buttons: HFlowContainer = null
var _repeat_count: int = 1
var _together_row: HBoxContainer = null
var _together_face: HintCard.NpcBadge = null
var _together_name: LocText = null
var _together_line: LocText = null
var _together_state: StringName = &""     # "" · offer · last — 이 실패의 함께 풀기 줄
var _together_active: bool = false        # 아이가 「같이 풀기」를 고름(그 세션) — 💡 = 「다음 힌트」
var _mode: String = "regular"
var _services: AppServices = null
var _fitted: Array = []                   # 단추 줄을 맞춘 조건(너비 · 단추 글 — _fit_buttons)
var speak_slot: SpeakSlot = null      # (P6-ED N-ED-08) 🔊 단추 자리(AX 위젯 — 빔 · 숨음). 읽을 문장 = 응원 + 실패 문장 + 도움말(보이는 것)


func _init() -> void:
	name = "FailurePanel"
	theme_type_variation = &"FailurePanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var all := VBoxContainer.new()
	all.name = "All"
	all.add_theme_constant_override("separation", UiTokens.GAP_S + 4)      # 글 ↔ 버튼 줄 ≥ 12(UX-R06)
	add_child(all)
	var row := HBoxContainer.new()
	row.name = "Row"
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", UiTokens.GAP_M)
	all.add_child(row)
	_face = HintCard.NpcBadge.new(float(FACE_PX["regular"]))
	_face.name = "Face"
	_face.set_color(LowPolyPalette.BOKO_BODY)
	_face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(_face)
	_col = VBoxContainer.new()
	_col.name = "Column"
	_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col.add_theme_constant_override("separation", 2)
	row.add_child(_col)
	var col: VBoxContainer = _col
	_cheer = _wrap(UiBuild.loc_text("", {}, &"HeadingLabel"), "Cheer")
	col.add_child(_cheer)
	speak_slot = SpeakSlot.new(func() -> String: return SpeakSlot.join_drawn([_cheer, _message, _tip]))
	row.add_child(speak_slot)                                              # 오른쪽 위(얼굴 · 글 열 다음) — 숨은 동안 자리 없음
	_scroll = ScrollContainer.new()
	_scroll.name = "Body"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER      # 넘칠 때만 켠다(set_body_fits)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.follow_focus = true
	_scroll.draw_focus_border = true               # (P6-F1 BUG-0077) 넘칠 때 Tab 정지점(set_body_fits) — 초점을 받으면 포커스 링(테마 ScrollContainer focus)
	col.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.name = "BodyColumn"
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 4)
	_body.minimum_size_changed.connect(content_resized.emit)
	_scroll.add_child(_body)
	col = _body
	_together_row = HBoxContainer.new()
	_together_row.name = "TogetherRow"
	_together_row.add_theme_constant_override("separation", UiTokens.GAP_S)
	_together_row.visible = false
	col.add_child(_together_row)
	_together_face = HintCard.NpcBadge.new(float(NPC_PX["regular"]))
	_together_face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_together_row.add_child(_together_face)
	var tcol := VBoxContainer.new()
	tcol.name = "TogetherText"
	tcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tcol.add_theme_constant_override("separation", 0)
	_together_row.add_child(tcol)
	_together_name = _wrap(UiBuild.loc_text("", {}, &"CaptionLabel"), "TogetherName")
	tcol.add_child(_together_name)
	_together_line = _wrap(UiBuild.loc_text("", {}, &"BodyLabel"), "TogetherLine")
	tcol.add_child(_together_line)
	_message = _wrap(UiBuild.loc_text("", {}, &"BodyLabel"), "Message")
	col.add_child(_message)
	_repeat = _wrap(UiBuild.loc_text("core.ui.fail.repeat", {}, &"BodyLabel"), "Repeat")
	_repeat.visible = false
	col.add_child(_repeat)
	_tip_row = HBoxContainer.new()
	_tip_row.add_theme_constant_override("separation", UiTokens.GAP_S)
	col.add_child(_tip_row)
	var tip_icon := TextureRect.new()
	tip_icon.texture = load(ICON_DIR + "tip.svg") as Texture2D
	tip_icon.custom_minimum_size = Vector2(TIP_PX, TIP_PX)
	tip_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tip_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tip_icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_tip_row.add_child(tip_icon)
	_tip = _wrap(UiBuild.loc_text("", {}, &"BodyLabel"), "Tip")
	_tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tip_row.add_child(_tip)
	_preview = _wrap(UiBuild.loc_text("", {}, &"CaptionLabel"), "HintPreview")
	_preview.visible = false
	col.add_child(_preview)
	var buttons := HFlowContainer.new()
	buttons.name = "Buttons"
	buttons.add_theme_constant_override("h_separation", UiTokens.GAP_S + 4)
	buttons.add_theme_constant_override("v_separation", UiTokens.GAP_S + 4)
	buttons.alignment = FlowContainer.ALIGNMENT_END
	_buttons = buttons
	all.add_child(buttons)
	accept_button = _button("TogetherAccept", "core.ui.together.accept", "hint")
	accept_button.theme_type_variation = &"SelectedButton"
	accept_button.visible = false
	accept_button.pressed.connect(together_accepted.emit)
	buttons.add_child(accept_button)
	decline_button = _button("TogetherDecline", "core.ui.together.decline", "check")
	decline_button.visible = false
	decline_button.pressed.connect(together_declined.emit)
	buttons.add_child(decline_button)
	hint_button = _button("HintButton", HINT_KEY, "hint")
	hint_button.pressed.connect(hint_requested.emit)
	buttons.add_child(hint_button)
	step_button = _button("StepButton", "core.ui.fail.try_step", "step")
	step_button.pressed.connect(try_step_requested.emit)
	buttons.add_child(step_button)
	fold_button = _button("FoldButton", "core.ui.fail.fold", "fold")
	fold_button.pressed.connect(folded.emit)
	buttons.add_child(fold_button)


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		_fitted = []                               # 글자 크기 · 고대비가 바뀌면 다시 맞춘다


## 패널 내용. repeat = 같은 실패가 몇 번째인가(1·2·3+), hint_preview_key = 힌트 1단계 문장 키(3회부터 한 줄 — 없으면 빈 문자열)
func show_explanation(e: FailureExplanation, repeat: int = 1, hint_preview_key: String = "") -> void:
	_explanation = e
	_repeat_count = maxi(1, repeat)
	_together_state = &""                          # (P5-E2) 함께 풀기 줄은 실패마다 처음으로 — 오버레이가 이 실패 뒤에 다시 연다
	_cheer.set_key(e.cheer_key if not e.cheer_key.is_empty() else "core.ui.status.failed", {})
	_message.set_key(e.message_key, e.message_args)
	_tip.set_key(e.tip_key, e.message_args)
	_preview.set_key(hint_preview_key, {})
	_face.set_boko(_services)
	_apply()
	_scroll.scroll_vertical = 0                    # 새 실패마다 맨 위부터
	_scroll.focus_mode = Control.FOCUS_NONE        # 넘칠 때만 키보드로 닿게(content_fits)


## 보이기 규칙 한 곳(같은 실패 반복 · 함께 풀기 줄 — P3-V 규칙 그대로 + P5-E2 줄)
func _apply() -> void:
	var e: FailureExplanation = _explanation
	if e == null:
		return
	var again: bool = _repeat_count >= 2
	var together: bool = _together_state != &""
	_message.visible = not again and not e.message_key.is_empty()
	_tip_row.visible = not again and not e.tip_key.is_empty()
	_repeat.visible = again and not together       # 함께 풀기 줄과 겹치면 한 줄로(권유·마지막 줄이 그 자리 — §6.10)
	_preview.visible = _repeat_count >= 3 and not _preview.get_key().is_empty()
	_together_row.visible = together
	accept_button.visible = _together_state == &"offer"
	decline_button.visible = _together_state == &"offer"
	var last: bool = _together_state == &"last"
	hint_button.set_text(NEXT_HINT_KEY if _together_active else HINT_KEY)
	hint_button.visible = (int(e.suggest.get("hint_level", 0)) > 0 or (again and not _together_active)) and _together_state != &"offer" and not last
	step_button.visible = bool(e.suggest.get("try_step", false)) or again or last
	for b: Button in [hint_button, step_button]:
		b.theme_type_variation = &"SelectedButton" if again else &"SecondaryButton"
	if last:
		step_button.theme_type_variation = &"SelectedButton"   # 「힌트는 여기까지야. 한 단계씩 같이 볼까?」 + ▶| 강조


## (P5-E2) 이 실패의 함께 풀기 줄: state = &"offer"(권유 + 「같이 풀기」·「혼자 할래」) | &"last"(마지막 힌트까지 봤음 + ▶| 강조) | &""(없음).
## npc_name_key = 그 NPC 이름(모듈 키), body_color = 얼굴 원 색
func show_together(state: StringName, npc_name_key: String = "", body_color: Color = Color.WHITE) -> void:
	_together_state = state if state == &"offer" or state == &"last" else &""
	_together_face.set_color(body_color)
	_together_name.set_key(npc_name_key, {})
	_together_line.set_key(OFFER_KEY if _together_state == &"offer" else (LAST_KEY if _together_state == &"last" else ""), {})
	_apply()
	_scroll.scroll_vertical = 0


## (P5-E2) 아이가 「같이 풀기」를 고른 세션: 💡 단추 글 = 「다음 힌트」(같은 동작 — 다음 단계 열기). false = 원래 글
func set_together_active(on: bool) -> void:
	_together_active = on
	if not on and _together_state == &"last":
		_together_state = &""
	_apply()


## 지금 이 실패의 함께 풀기 줄 상태(&"" · &"offer" · &"last" — 그려지는 값의 근거)
func get_together_state() -> StringName:
	return _together_state


func is_together_active() -> bool:
	return _together_active


## 함께 풀기 줄의 NPC 얼굴·이름·한 줄(시험·진단)
func together_face() -> HintCard.NpcBadge:
	return _together_face


func together_name_label() -> LocText:
	return _together_name


func together_line_label() -> LocText:
	return _together_line


## 패널 너비가 w일 때의 짜임: 단추 줄을 한 줄로 맞추고, 글 너비를 정한다(배치를 기다리지 않고 바로 맞는 높이가 나오게). bar = 몸통이 넘쳐 넘김 막대 자리가 필요함
func fit_width(w: float, bar: bool = false) -> void:
	var room: float = w - _frame().x
	_fit_buttons(room)
	if absf(_buttons.size.x - room) > 0.5 or _buttons.size.y < 1.0:
		_buttons.size.x = room
	_buttons.notification(Container.NOTIFICATION_SORT_CHILDREN)      # 줄 흐름은 줄을 놓아 봐야 제 높이를 안다 — 배치를 기다리지 않고 지금
	_buttons.update_minimum_size()
	var text_w: float = room - _face.custom_minimum_size.x - float(UiTokens.GAP_M)
	if speak_slot.visible:
		text_w -= speak_slot.get_combined_minimum_size().x + float(UiTokens.GAP_M)
	_wrap_to(_cheer, text_w)
	if bar:
		text_w -= float(UiTokens.GAP_L)
	for l: LocText in [_message, _repeat, _preview]:
		_wrap_to(l, text_w)
	_wrap_to(_tip, text_w - TIP_PX - float(UiTokens.GAP_S))
	for l2: LocText in [_together_name, _together_line]:
		_wrap_to(l2, text_w - _together_face.custom_minimum_size.x - float(UiTokens.GAP_S))


## 보이는 단추가 room 안 한 줄에 들어가는 첫 단계(그림 크기 · 여백)를 쓴다. 글자는 85 %까지(AutoFit과 같은 규칙). 어느 단계로도 안 되면 가장 작은 꼴로 줄을 바꾼다
func _fit_buttons(room: float) -> void:
	var shown: Array[Button] = []
	for c: Node in _buttons.get_children():
		if (c as Button).visible:
			shown.append(c as Button)
	var key: Array = [room]
	for b0: Button in shown:
		key.append_array([b0.name, AutoFit.shown_text(b0), b0.theme_type_variation])
	if key == _fitted:
		return                                     # 같은 단추 · 같은 너비면 건드리지 않는다(꾸밈을 바꾸면 배치가 다시 불린다)
	_fitted = key
	var gaps: float = float(_buttons.get_theme_constant(&"h_separation")) * float(maxi(0, shown.size() - 1))
	for step: Array in BUTTON_STEPS:
		var full: float = gaps
		var least: float = gaps
		for b: Button in shown:
			_dress(b, int(step[0]), int(step[1]))
			b.remove_theme_font_size_override(&"font_size")
			full += AutoFit.needed_width(b, AutoFit.base_size(b))
			least += AutoFit.min_width(b)
		if full <= room:
			return
		if least <= room:
			for b2: Button in shown:
				b2.add_theme_font_size_override(&"font_size", _font_between(b2, shown, room - gaps))
			return
	for b3: Button in shown:                       # 한 줄이 안 된다 — 글자를 85 %로 해서 줄 수라도 적게
		b3.add_theme_font_size_override(&"font_size", AutoFit.min_size(AutoFit.base_size(b3)))


## 모두 함께 쓸 가장 큰 글자 크기(85 % 이상 · 합이 room 안)
static func _font_between(b: Button, shown: Array[Button], room: float) -> int:
	var fs: int = AutoFit.base_size(b)
	var lo: int = AutoFit.min_size(fs)
	while fs > lo:
		var sum: float = 0.0
		for o: Button in shown:
			sum += AutoFit.needed_width(o, fs)
		if sum <= room:
			break
		fs -= 1
	return fs


static func _dress(b: Button, icon_px: int, margin: int) -> void:
	b.add_theme_constant_override("icon_max_width", icon_px)
	for st: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		b.remove_theme_stylebox_override(st)
		var box: StyleBox = b.get_theme_stylebox(st) if margin > 0 else null
		if box == null:
			continue
		var tight: StyleBox = box.duplicate() as StyleBox
		tight.content_margin_left = float(margin)
		tight.content_margin_right = float(margin)
		b.add_theme_stylebox_override(st, tight)


static func _wrap_to(l: Label, width: float) -> void:
	var w: float = floorf(maxf(32.0, width))
	if absf(l.custom_minimum_size.x - w) < 0.5:
		return                                     # 같으면 건드리지 않는다(최소 크기 알림 → 다시 배치 고리가 생기지 않게)
	l.custom_minimum_size = Vector2(w, 0.0)
	l.size = Vector2(w, l.size.y)
	l.update_minimum_size()


## 패널 테두리 · 안쪽 여백의 합(가로, 세로)
func _frame() -> Vector2:
	var box: StyleBox = get_theme_stylebox(&"panel")
	return box.get_minimum_size() if box != null else Vector2.ZERO


## 다 보일 때의 높이(넘기지 않고) — 먼저 fit_width로 너비를 정한다
func content_height() -> float:
	return height_with(ceilf(_body.get_combined_minimum_size().y) + 1.0)     # + 1 = 반올림 끝에 넘김 막대가 나타나지 않게


## 몸통이 body_h일 때의 패널 높이
func height_with(body_h: float) -> float:
	var text: float = _cheer.get_combined_minimum_size().y + float(_col.get_theme_constant(&"separation")) + body_h
	var row: float = maxf(text, maxf(_face.custom_minimum_size.y, speak_slot.get_combined_minimum_size().y if speak_slot.visible else 0.0))
	return _frame().y + row + float(UiTokens.GAP_S + 4) + _buttons.get_combined_minimum_size().y


## 머리말 + 버튼 줄(넘기지 않는 부분)이 들어가는 최소 높이 — 이보다 작으면 넘침(오버레이 layout_problems)
func fixed_height() -> float:
	return maxf(get_combined_minimum_size().y, height_with(0.0))


## 몸통에서 늘 보이는 높이 = 보이는 글 모두(원인 문장 · 💭 · 같은 실패의 짧은 한 줄 · 힌트 미리 보기 · 함께 풀기 줄). 아이가 넘기지 않고 읽는다
func min_body_height() -> float:
	var h: float = 0.0
	for c: Control in [_together_row, _message, _repeat, _tip_row, _preview]:
		if c.visible:
			h += c.get_combined_minimum_size().y + (float(_body.get_theme_constant(&"separation")) if h > 0.0 else 0.0)
	return ceilf(h) + 1.0


## 몸통을 넘길 때도 남기는 높이 = 문장 한 줄(함께 풀기 줄이 있으면 그 줄)
func first_line_height() -> float:
	if _together_row.visible:
		return _together_row.get_combined_minimum_size().y + 4.0
	return float((_message if _message.visible else _repeat).get_line_height()) + 4.0


## 키보드 정지점(화면 루트 Tab 사슬 — B1): 넘친 몸통(넘칠 때만 초점을 받음 — R-β R18) → (P5-E2 권유 중) 같이 풀기 → 혼자 할래 → 힌트 →
## 한 단계씩 → 고쳐 볼게(보이는 것 거르기는 화면 몫)
func focus_order() -> Array[Control]:
	return [speak_slot.button(), _scroll, accept_button, decline_button, hint_button, step_button, fold_button]


## (P6-ED 1b CR-AX-2) 🔊 자리에 AX 단추(SpeakButton)를 끼운다 — 원천 = 응원 + 실패 문장 + 도움말(보이는 것 · 화면 글). 서비스가 없으면 자리는 빈 채
func bind_speech(services: AppServices) -> void:
	_services = services
	if services == null or speak_slot == null:
		return
	var src: Array[Control] = [_cheer, _message, _tip]
	speak_slot.mount(SpeakButton.create(services, src))


## 보코 얼굴(시험·진단)
func face() -> HintCard.NpcBadge:
	return _face


## 늘 보여야 하는 두 줄 — 무엇이 일어났나 · 💭(시험·진단)
func message_label() -> LocText:
	return _message


func tip_label() -> LocText:
	return _tip


## 넘기는 몸통(시험·진단)
func body_scroll() -> ScrollContainer:
	return _scroll


## 몸통이 다 보이는가(아니면 세로로 넘긴다 — 그때만 키보드 포커스를 받는다)
func set_body_fits(fits: bool) -> void:
	_scroll.focus_mode = Control.FOCUS_NONE if fits else Control.FOCUS_ALL
	_scroll.draw_focus_border = not fits           # 초점 고리 자리(위아래 6 px)도 넘칠 때만 — 아니면 딱 맞는 글에 넘김 막대가 생긴다
	# 넘김 막대는 스스로 나타나지 않는다: 막대가 글을 좁혀 한 줄 늘리고, 늘어난 글이 다시 막대를 부르면 배치가 가라앉지 않는다
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER if fits else ScrollContainer.SCROLL_MODE_SHOW_ALWAYS


func is_body_scrolling() -> bool:
	return _scroll.focus_mode != Control.FOCUS_NONE


func get_explanation() -> FailureExplanation:
	return _explanation


func get_repeat_count() -> int:
	return _repeat_count


## 같은 실패 2회째의 짧은 한 줄(core.ui.fail.repeat)이 보이는가
func is_repeat_line_shown() -> bool:
	return _repeat.visible


## 3회째의 힌트 1단계 미리 보기가 보이는가
func is_hint_preview_shown() -> bool:
	return _preview.visible


func set_layout_mode(mode: String) -> void:
	_mode = "compact" if mode == "compact" else "regular"
	var px: float = float(FACE_PX[_mode])
	_face.custom_minimum_size = Vector2(px, px)
	var npx: float = float(NPC_PX[_mode])
	_together_face.custom_minimum_size = Vector2(npx, npx)


func _wrap(l: LocText, node_name: String) -> LocText:
	l.name = node_name
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _button(node_name: String, key: String, icon_name: String) -> Button:
	var b: Button = UiBuild.button(key, &"SecondaryButton")
	b.name = node_name
	b.icon = load(ICON_DIR + icon_name + ".svg") as Texture2D
	b.add_theme_constant_override("icon_max_width", 40)
	return b
