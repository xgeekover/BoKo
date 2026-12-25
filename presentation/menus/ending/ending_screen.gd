class_name EndingScreen
extends Control
## 끝 화면 `ending`(UI_UX_SPEC §2.1 #21 · §2.4 "월드 완료 흐름 · 엔딩" — 이야기의 마지막 월드(`completion.finale`)의 월드 완료 컷신 뒤 1회. 모달 O).
## 구현 P5-E1(ARCHITECTURE §7.2 P5 블록: `EndingScreen extends Control`, 신호 closed(), setup(services, args) — args {world_id}).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, §4.3) · bind_ui(ui) · handle_back().
## 그리는 것: 제목 `core.ui.ending.title` · 한 줄 `core.ui.banner.ending_line` · 모은 별 ⭐ n(진행 보기 전체 별 합 — ProgressView.total_stars) ·
##   끝낸 섬 n / 등록된 섬 m(등록 월드 수로 — 섬 수에 고정되지 않음, MODULE_SYSTEM 10.2절) · 단추 하나 「🗺 월드맵」(`core.ui.ending.to_map`, 주 행동 280×88).
## (그림 다듬기 — D-193) 어두운 바탕 대신 무대(EndingStage — 하늘 · 색종이 · 섬 위에서 기뻐하는 보코 · 섬 배지들)를 깔고 카드는 아래쪽에 선다. 별 셋은 카드 위
##   끝에 걸친다(가운데 별이 크고 높다). 카드가 높아지면(긴 말 · 큰 글자) 무대가 그만큼 줄어든다.
## 입력: 보상 화면과 같은 0.5 s 지킴이(RB-10) 뒤 Enter·Space·클릭(어디든)·Esc = 월드맵(모달을 닫고 closed). 지킴이 안의 입력은 아무것도 안 한다.
##   흐름 요청은 이 화면이 하지 않는다 — closed를 받은 쪽(허브 — GM-8)이 GameManager.open_world_map(T5). 받는 쪽이 없으면 모달만 닫힌다.
## 움직임 줄이기(accessibility.reduce_motion — UX-R20) = 멈춘 그림(별 튀어 오름·카드 올라옴 없이 바로 끝 모양).
## module_id나 "마지막 월드"를 코드에 쓰지 않는다(R-8 — 이 화면은 어느 월드에서 열렸는지 world_id 인수로만 안다).
## (Core 0.2.1 — CD-5 기존 결함) 글 폭 상한: 제목·한 줄 = 카드 안쪽 폭에서 줄바꿈 · 숫자 두 줄(별·섬) = 흐름 줄(넘치면 다음 줄로) + 한 줄이 안쪽 폭을
##   넘으면 그 글만 줄바꿈(_fit_stats — 언어·테마(글자 크게)가 바뀌면 다시). 전에는 숫자 두 칸이 한 줄로 늘어나 카드가 1411 px로 화면 밖(xx·큰 글자,
##   창 모드 UX-A03 33건 — UI_UX_SPEC §9.1 말줄임 없이 줄바꿈).

signal closed()

const SCREEN_ID: StringName = &"ending"
const SKIP_AFTER_SEC: float = 0.5
const MODAL_W: Dictionary = {"regular": 960.0, "compact": 840.0}
const STAR_PX: Dictionary = {"regular": 148.0, "compact": 104.0}
const STAR_OVERHANG: float = 0.62            # 별 줄 높이 가운데 카드 위로 나오는 비율
const STAR_SEC: float = 0.25
const BUTTON_SIZE := Vector2(280.0, 88.0)
const ICON_UI: String = "res://assets/ui/icons/ui/"
const KEY_TITLE: String = "core.ui.ending.title"
const KEY_LINE: String = "core.ui.banner.ending_line"
const KEY_STARS: String = "core.ui.banner.ending_stars"
const KEY_WORLDS: String = "core.ui.banner.ending_worlds"
const KEY_TO_MAP: String = "core.ui.ending.to_map"
const PICTURE_STARS: int = 3
const STAT_ICON_PX: float = 48.0

var _services: AppServices = null
var _ui: UIManager = null
var _world_id: StringName = &""
var _reduce: bool = false
var _compact: bool = false
var _opened_at: float = 0.0
var _animating: bool = false
var _tween: Tween = null
var _pops: Array[Tween] = []                # 별마다 튀어 오름(UiMotion.pop_in — 따로 도는 Tween). finish_animation이 함께 멈춘다(0.2.1 — CD-7)
var _done: bool = false
var _built: bool = false
var _to_map: Button = null
var _picture: Array[TextureRect] = []
var _shown: Dictionary = {}
var _stage: EndingStage = null
var _card: PanelContainer = null
var _stars_row: Control = null
var _inner_w: float = 0.0                # 카드 안쪽 폭(글 폭 상한 — CD-5)
var _values: Array[Label] = []           # 숫자 줄 글(별·섬 — _fit_stats)


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_world_id = StringName(String(args.get("world_id", "")))
	if services != null and services.settings != null and services.settings.is_loaded():
		_reduce = bool(services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3)
		return
	_opened_at = _now()
	var view: Vector2 = get_viewport_rect().size
	_compact = view.x < UiTokens.PUZZLE_REGULAR_MIN.x or view.y < UiTokens.PUZZLE_REGULAR_MIN.y
	_build()
	_play_in()
	if _to_map != null:
		_to_map.grab_focus()


# ------------------------------------------------------------------------------------------------ 시험·진단(공개 읽기)
## 보인 값: world_id · stars · worlds_done · worlds_total · title · line · button(글 키)
func get_shown() -> Dictionary:
	return _shown.duplicate(true)


func get_map_button() -> Button:
	return _to_map


func is_animating() -> bool:
	return _animating


## 열린 지 몇 초(0.5 s 지킴이 판단)
func opened_for_sec() -> float:
	return _now() - _opened_at


## 지킴이가 끝났나(입력을 받는가)
func accepts_input() -> bool:
	return opened_for_sec() >= SKIP_AFTER_SEC


## 그림이 멈춘 모양인가(별이 다 보이고 크기 1 — 움직임 줄이기 확인용)
func is_picture_settled() -> bool:
	for t: TextureRect in _picture:
		if not t.scale.is_equal_approx(Vector2.ONE) or t.modulate.a < 1.0:
			return false
	return true


## 남은 연출을 바로 끝낸다
func finish_animation() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	for tw: Tween in _pops:                  # (0.2.1 — CD-7 기존 결함) 마지막 별의 튀어 오름이 한 박자 늦게 끝나 끝난 뒤 크기를 1 너머로 되돌렸다
		if tw != null and tw.is_valid():
			tw.kill()
	_pops.clear()
	for t: TextureRect in _picture:
		t.scale = Vector2.ONE
		t.modulate.a = 1.0
	_animating = false


## Esc(UIManager 뒤로): 지킴이 안 = 아무것도 안 함(삼킨다) · 그 뒤 = 월드맵
func handle_back() -> bool:
	if accepts_input():
		_close()
	return true


# ------------------------------------------------------------------------------------------------ 입력
## Enter·Space(ui_accept) — 초점 단추보다 먼저(_input). 맨 위 화면일 때만. 지킴이 안 = 삼킴, 그 뒤 = 월드맵
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.is_action(&"ui_accept", true) or not is_visible_in_tree():
		return
	if _ui != null and _ui.get_top_screen() != self:
		return
	get_viewport().set_input_as_handled()
	if event.is_pressed() and not event.is_echo() and accepts_input():
		_close()


## 바탕(어둠·카드) 클릭 = 월드맵(지킴이 뒤)
func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if accepts_input():
		_close()


func _on_to_map_pressed() -> void:
	if accepts_input():
		_close()


## 한 번만: 모달 닫기 → closed(받는 쪽이 월드맵을 요청한다)
func _close() -> void:
	if _done:
		return
	_done = true
	finish_animation()
	if _ui != null:
		_ui.close_modal(SCREEN_ID)
	elif is_inside_tree():
		queue_free()
	closed.emit()


# ------------------------------------------------------------------------------------------------ 조립
func _build() -> void:
	if _built:
		return
	_built = true
	name = "EndingScreen"
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var mode: String = "compact" if _compact else "regular"
	_stage = EndingStage.make(_services, _reduce, _compact)   # 누름은 받지 않는다 — 바탕 누름은 이 화면 _gui_input으로(아래 화면은 루트가 막는다)
	add_child(_stage)
	var card := PanelContainer.new()
	card.name = "Card"
	card.theme_type_variation = &"ModalPanel"
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	var view: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(float(MODAL_W[mode]) + 64.0, 1080.0)
	var card_w: float = minf(float(MODAL_W[mode]), view.x - 2.0 * UiTokens.GAP_L)
	card.custom_minimum_size = Vector2(card_w, 0.0)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S + 4 if _compact else UiTokens.GAP_M)
	box.name = "Box"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	card.add_child(box)
	var inner_w: float = card_w - 2.0 * UiTokens.GAP_XL
	_inner_w = inner_w
	var star_px: float = float(STAR_PX[mode])
	var gap := Control.new()                                  # 별이 카드 위로 걸치는 만큼 뺀 자리
	gap.custom_minimum_size = Vector2(0.0, star_px * (1.0 - STAR_OVERHANG) - float(UiTokens.GAP_L))
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(gap)
	var title: Label = UiBuild.wrap_label(KEY_TITLE, &"TitleLabel", inner_w)
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var line: Label = UiBuild.wrap_label(KEY_LINE, &"BodyLabel", inner_w)
	line.name = "Line"
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(line)
	box.add_child(_stats_row())
	_to_map = UiBuild.button(KEY_TO_MAP, &"PrimaryButton", BUTTON_SIZE)
	_to_map.name = "ToMap"
	_to_map.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiBuild.set_icon(_to_map, "map", 48)
	_to_map.pressed.connect(_on_to_map_pressed)
	box.add_child(_to_map)
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 1.0
	card.anchor_bottom = 1.0
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	card.offset_bottom = -float(UiTokens.GAP_L if _compact else UiTokens.GAP_XL)
	add_child(card)
	_card = card
	_stars_row = _picture_row(star_px)
	add_child(_stars_row)
	card.item_rect_changed.connect(_place_stage)
	resized.connect(_place_stage)
	_place_stage()
	_fit_stats()
	_shown["world_id"] = String(_world_id)
	_shown["title"] = KEY_TITLE
	_shown["line"] = KEY_LINE
	_shown["button"] = KEY_TO_MAP


## 카드가 자리를 잡으면: 별 줄 = 카드 위 끝에 걸침 · 무대 = 그 위 칸
func _place_stage() -> void:
	if _card == null or _stars_row == null:
		return
	var sz: Vector2 = _stars_row.get_combined_minimum_size()
	_stars_row.size = sz
	_stars_row.position = Vector2(_card.position.x + (_card.size.x - sz.x) * 0.5, _card.position.y - sz.y * STAR_OVERHANG)
	_stage.set_floor(_card.position.y)


## 멈춘 그림 = 별 셋(가운데가 크다 — 양옆은 조금 낮게). 연출 = 차례로 튀어 오름
func _picture_row(px: float) -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	row.name = "Picture"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i: int in range(PICTURE_STARS):
		var t := TextureRect.new()
		t.name = "Star%d" % (i + 1)
		var s: float = px if i == 1 else px * 0.75
		t.custom_minimum_size = Vector2(s, s)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER if i == 1 else Control.SIZE_SHRINK_END
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.texture = _tex("banner_star")
		row.add_child(t)
		_picture.append(t)
	return row


## 모은 별 ⭐ n · 끝낸 섬 n / m(등록 월드 수). (0.2.1 — CD-5) 흐름 줄 — 둘이 안쪽 폭을 넘으면 둘째가 다음 줄로(가운데 맞춤)
func _stats_row() -> Control:
	var row := HFlowContainer.new()
	row.name = "Stats"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"h_separation", UiTokens.GAP_XL)
	row.add_theme_constant_override(&"v_separation", UiTokens.GAP_S)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var counts: Dictionary = totals(_services)
	_shown["stars"] = int(counts["stars"])
	_shown["worlds_done"] = int(counts["worlds_done"])
	_shown["worlds_total"] = int(counts["worlds_total"])
	row.add_child(_stat("Stars", "star", KEY_STARS, {"n": int(counts["stars"])}))
	row.add_child(_stat("Worlds", "island", KEY_WORLDS, {"done": int(counts["worlds_done"]), "total": int(counts["worlds_total"])}))
	return row


## 끝 화면 숫자(공개 보조 — 시험이 같은 원천과 대조): {stars: 진행 전체 별 합, worlds_done: 등록 월드 중 완료 수, worlds_total: 등록 월드 수}
static func totals(services: AppServices) -> Dictionary:
	var out: Dictionary = {"stars": 0, "worlds_done": 0, "worlds_total": 0}
	if services == null:
		return out
	var view: ProgressView = services.save.get_progress_view() if services.save != null else ProgressView.new()
	out["stars"] = view.total_stars()
	if services.worlds != null:
		var worlds: Array[RegisteredWorld] = services.worlds.list_worlds()
		out["worlds_total"] = worlds.size()
		var done: int = 0
		for w: RegisteredWorld in worlds:
			if view.is_world_completed(w.module_id):
				done += 1
		out["worlds_done"] = done
	return out


func _stat(node_name: String, icon: String, key: String, args: Dictionary) -> Control:
	var h: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	h.name = node_name
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := TextureRect.new()
	t.texture = _tex(icon)
	t.custom_minimum_size = Vector2(STAT_ICON_PX, STAT_ICON_PX)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(t)
	var l: LocText = UiBuild.loc_text(key, args, &"HeadingLabel")
	l.name = "Value"
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(l)
	_values.append(l)
	return h


## (0.2.1 — CD-5) 숫자 줄 글 하나가 안쪽 폭(아이콘·간격 뺌)을 넘으면 그 글만 그 폭에서 줄바꿈 — 아니면 한 줄 그대로(가운데 두 칸 꼴 유지).
## 언어·글자 크기(테마)가 바뀌면 다시 잰다(_notification). 트리 밖이면 하지 않는다(글꼴을 모름)
func _fit_stats() -> void:
	if not is_inside_tree() or _inner_w <= 0.0:
		return
	var max_w: float = maxf(1.0, _inner_w - STAT_ICON_PX - float(UiTokens.GAP_S))
	for l: Label in _values:
		if not is_instance_valid(l):
			continue
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.custom_minimum_size.x = 0.0
		var w: float = AutoFit.text_width(l, l.text, l.get_theme_font_size(&"font_size"))
		if w > max_w:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = max_w


func _notification(what: int) -> void:
	if (what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_THEME_CHANGED) and _built:
		_fit_stats.call_deferred()                  # 글(LocText)·테마가 먼저 바뀐 뒤


# ------------------------------------------------------------------------------------------------ 연출
func _play_in() -> void:
	if _reduce or _picture.is_empty():
		finish_animation()
		return
	_animating = true
	for t: TextureRect in _picture:
		t.modulate.a = 0.0
	_tween = create_tween()
	for i: int in range(_picture.size()):
		_tween.tween_interval(STAR_SEC)
		_tween.tween_callback(_pop.bind(i))
	_tween.tween_interval(UiTokens.POP_SEC)
	_tween.tween_callback(finish_animation)


func _pop(i: int) -> void:
	if i < 0 or i >= _picture.size():
		return
	_picture[i].modulate.a = 1.0
	var tw: Tween = UiMotion.pop_in(_picture[i], _reduce)
	if tw != null:
		_pops.append(tw)


static func _tex(icon: String) -> Texture2D:
	var path: String = ICON_UI + icon + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0
