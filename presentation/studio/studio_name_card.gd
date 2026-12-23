class_name StudioNameCard
extends StudioModal
## 이름 짓기 `studio_name`(STUDIO.md 3.6절 ST-6) — 만든 사람이 풀어 보기에 성공하면 뜬다. 낱말 카드 두 장(꾸미는 말 10 · 장소 10)을 골라 완성한다.
## 처음 고른 것 = 지금 이름, 없으면 아무 짝. 「완성!」 = finish → 돌아갈 자리를 목록으로 → 떠나기. 「고치기」 = 그대로 떠나기(고치기 화면으로). 「다시 풀기」 · Esc = 한 번 더.
## 키보드: 낱말은 화살표로 칸을 옮기고 Enter로 고른다. Tab = 꾸미는 말 → 장소 → 단추(낱말 스무 장을 하나씩 지나지 않는다). 첫 초점 = 고른 꾸미는 말.

const COLUMNS: int = 5
const CHIP_GAP: int = 12
const CARD_W: float = 1232.0
const CARD_W_REGULAR: float = 1200.0
const STAR_PX: float = 32.0
const SPLIT: StringName = &"Split"

var _look: StringName = &""
var _place: StringName = &""
var _looks: Dictionary = {}                 # 낱말 → Button
var _places: Dictionary = {}
var _rows: Array[Array] = []                # 화면의 줄 → 단추 5개
var _plate: PanelContainer = null
var _preview: LocText = null
var _heading: Label = null
var _finish: Button = null
var _again: Button = null
var _fix: Button = null


func setup(services: AppServices, args: Dictionary) -> void:
	super.setup(services, args)
	var doc: StudioDoc = services.studio.current
	if doc != null and StudioWords.is_title(doc.look, doc.place):
		_look = doc.look
		_place = doc.place
	else:
		_look = StudioWords.LOOKS.pick_random()
		_place = StudioWords.PLACES.pick_random()


func modal_id() -> StringName:
	return &"studio_name"


func card_width() -> float:
	return CARD_W if _compact else CARD_W_REGULAR


## 지금 고른 짝 [꾸미는 말, 장소]
func get_words() -> Array[StringName]:
	return [_look, _place]


func get_word_button(word: StringName) -> Button:
	return _looks.get(word, _places.get(word, null)) as Button


func _fill() -> void:
	_content.add_theme_constant_override(&"separation", CHIP_GAP)
	_heading = UiBuild.wrap_label("core.studio.line.pick_name", &"HeadingLabel")
	_heading.name = "Heading"
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(_heading)
	_plate = PanelContainer.new()
	_plate.name = "Preview"
	_plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_preview = LocText.new()
	_preview.name = "Title"
	_preview.theme_type_variation = &"TitleLabel"
	_preview.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_plate.add_child(_preview)
	_content.add_child(_plate)
	_content.add_child(_word_grid("Looks", StudioWords.LOOKS, "core.studio.look.", _looks, _pick_look))
	var split := ColorRect.new()
	split.name = String(SPLIT)
	split.custom_minimum_size.y = 2.0
	split.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(split)
	_content.add_child(_word_grid("Places", StudioWords.PLACES, "core.studio.place.", _places, _pick_place))
	var par: Control = _par_line()
	if par != null:
		_content.add_child(par)
	_again = _button("Again", "core.studio.btn.solve_again", "editor/retry", false, 208.0, retry)
	_fix = _button("Fix", "core.studio.btn.edit", "editor/hand", false, 176.0, leave)
	_finish = _button("Finish", "core.studio.btn.finish", "check", true, 280.0, _on_finish)
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c: Control in [_again, _fix, space, _finish]:
		_buttons.add_child(c)
	_paint()


## 별 셋의 기준 = 만든 사람의 풀이(StudioService.current.solution). 풀이가 없으면(진단으로 연 화면) 줄 없음
func _par_line() -> Control:
	var doc: StudioDoc = _services.studio.current
	if doc == null or doc.solution.is_empty():
		return null
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	row.name = "Par"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i: int in range(3):
		row.add_child(StudioUi.icon("ui/star", STAR_PX))
	var l: LocText = UiBuild.loc_text("core.studio.line.par", {"n": int(doc.solution["blocks"]), "m": int(doc.solution["commands"])}, &"BodyLabel")
	l.name = "Text"
	row.add_child(l)
	return row


func _word_grid(node_name: String, words: Array[StringName], prefix: String, into: Dictionary, pick: Callable) -> GridContainer:
	var g := GridContainer.new()
	g.name = node_name
	g.columns = COLUMNS
	g.add_theme_constant_override(&"h_separation", CHIP_GAP)
	g.add_theme_constant_override(&"v_separation", CHIP_GAP)
	for i: int in range(words.size()):
		var b: Button = UiBuild.button(prefix + String(words[i]))
		b.name = "%s_%s" % [node_name.trim_suffix("s"), words[i]]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(pick.bind(words[i]))
		b.gui_input.connect(_on_word_input.bind(_rows.size() if i % COLUMNS == 0 else _rows.size() - 1, i % COLUMNS))
		if i % COLUMNS == 0:
			_rows.append([])
		_rows[-1].append(b)
		g.add_child(b)
		into[words[i]] = b
	return g


func _first_focus() -> Control:
	return _looks[_look] as Control


func _pick_look(word: StringName) -> void:
	_look = word
	_paint()


func _pick_place(word: StringName) -> void:
	_place = word
	_paint()


func _paint() -> void:
	_plate.add_theme_stylebox_override(&"panel", StudioUi.plate_box(self))
	StudioUi.set_title(_preview, StudioWords.title_key(_look, _place), StudioWords.title_args(_look, _place))
	for w: Variant in _looks.keys():
		_paint_word(_looks[w] as Button, w == _look)
	for w2: Variant in _places.keys():
		_paint_word(_places[w2] as Button, w2 == _place)
	var look_b: Button = _looks[_look]
	var place_b: Button = _places[_place]
	_link(look_b, place_b)
	_link(place_b, _again)
	_link(_again, _fix)
	_link(_fix, _finish)
	_link(_finish, look_b)
	(_content.get_node(NodePath(SPLIT)) as ColorRect).color = StudioUi.color(self, &"border")


## 고른 낱말 = 파란 테두리 · 옅은 파랑 + ✓(색만으로 가르지 않는다) · Tab 정지점
func _paint_word(b: Button, on: bool) -> void:
	StudioUi.style_chip(b, on)
	b.focus_mode = Control.FOCUS_ALL if on else Control.FOCUS_CLICK
	b.icon = StudioUi.texture("ui/fold") if on else null
	b.add_theme_constant_override(&"icon_max_width", 24)


static func _link(a: Control, b: Control) -> void:
	a.focus_next = a.get_path_to(b)
	b.focus_previous = b.get_path_to(a)


## 화살표 = 칸 옮기기(꾸미는 말 두 줄 · 장소 두 줄이 한 판). 맨 아래에서 ↓ = 완성
func _on_word_input(event: InputEvent, row: int, col: int) -> void:
	var to := Vector2i(col, row)
	if event.is_action_pressed(&"ui_left", true):
		to.x = maxi(0, col - 1)
	elif event.is_action_pressed(&"ui_right", true):
		to.x = mini(COLUMNS - 1, col + 1)
	elif event.is_action_pressed(&"ui_up", true):
		to.y = maxi(0, row - 1)
	elif event.is_action_pressed(&"ui_down", true):
		to.y = row + 1
	else:
		return
	(_rows[row][col] as Control).accept_event()
	(_finish if to.y >= _rows.size() else _rows[to.y][to.x] as Control).grab_focus()


func _relayout() -> void:
	var w: float = floorf((inner_width() - float(CHIP_GAP * (COLUMNS - 1))) / float(COLUMNS))
	for row: Array in _rows:
		for b: Variant in row:
			_fit_word(b as Button, w)


## 한 줄에 맞게 85 %까지 줄이고, 그래도 넘치면(아주 긴 번역) 두 줄로 — 잘라 숨기지 않는다
static func _fit_word(b: Button, w: float) -> void:
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.x = w
	b.size.x = w
	if AutoFit.fit_button(b):
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
	else:
		b.set_meta(AutoFit.META_OK, true)


func _notification(what: int) -> void:
	super._notification(what)
	if _finish != null and is_inside_tree() and (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED):
		_restyle.call_deferred()


func _restyle() -> void:
	if is_inside_tree():
		_paint()
		_clamp()


func _on_finish() -> void:
	var st: StudioService = _services.studio
	var r: Result = st.finish(_look, _place)
	if not r.ok:
		StudioUi.tell(_ui, StudioUi.fail_key(r))
		return
	_services.game.set_studio_back({"studio_id": st.current.studio_id, "open": &"list"})
	leave()
