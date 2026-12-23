extends GdUnitTestSuite
## 스튜디오 고치기 화면의 배치(UI_UX_SPEC UX-R05 · R06 · R08 · R12, STUDIO.md S-8): 창 둘(1280×720 · 1920×1080) × ko · en × 보통 · 큰 글자(+ 고대비)에서
## 겹침 · 잘림 · 넘침 0, 누를 것 ≥ 64 px · 사이 ≥ 12 px, 8×8 칸 ≥ 48 px, 카드가 고른 칸 · 이은 것을 가리지 않음, 말 칩의 모든 문장이 들어감.

const Driver := preload("res://tests/integration/studio/studio_editor_driver.gd")
const UiCheck := preload("res://tools/development/ui_check.gd")
const LOOKS: Array[Array] = [["ko", "normal", false], ["ko", "large", false], ["en", "normal", false], ["en", "large", false], ["ko", "large", true]]
const TEXT_EPS: float = 1.0

var _d: Driver = null
var _problems: PackedStringArray = PackedStringArray()
var _measured: int = 0


func before_test() -> void:
	_d = Driver.new()
	_problems.clear()
	_measured = 0


func after_test() -> void:
	await _d.close()
	assert_array(_d.sh.mem_log.unconsumed_errors()).override_failure_message(str(_d.sh.mem_log.unconsumed_errors())).is_empty()


func test_compact_1280x720() -> void:
	await _walk(Vector2i(1280, 720), "compact")


func test_regular_1920x1080() -> void:
	await _walk(Vector2i(1920, 1080), "regular")


func _walk(window: Vector2i, mode: String) -> void:
	await _d.open(self, Driver.EVERY_BLOCK, window)
	await _d.fill_board()
	assert_str(_d.ed.get_layout_mode()).is_equal(mode)
	assert_vector(_d.ed.size).is_equal_approx(Vector2(window), Vector2(1.0, 1.0))
	for look: Array in LOOKS:
		await _d.use_locale(look[0], look[1], look[2])
		var where: String = "%s %s %s%s" % [mode, look[0], look[1], " hc" if look[2] else ""]
		_d.ed.show_page(StudioEditorScreen.Page.BOARD)
		await _d.frames(2)
		for tab: StringName in StudioPieces.TABS:
			_d.ed.board_page.tools.show_tab(tab)
			await _d.frames(1)
			_check_screen("%s tab %s" % [where, tab])
		_check_status(where + " page 1")
		if _d.ed.eraser_button.text.is_empty() or not _d.ed.size_button.tooltip_text.is_empty():
			_problems.append("%s: a button on the left lost its words" % where)       # 그림 · 숫자만 남기는 것은 더 긴 언어에서만
		await _check_cards(where)
		_d.ed.show_page(StudioEditorScreen.Page.GOALS)
		await _d.frames(2)
		_check_screen(where + " goals")
		for pack: StringName in StudioBoard.PACKS:
			if not _d.ed.goals_page.pack_row(pack).get_sub().visible:
				_problems.append("%s: the line under %s was dropped" % [where, pack])
		_check_status(where + " page 2")
	assert_int(_measured).is_greater(1000)
	assert_array(Array(_problems)).override_failure_message("%d layout problems:\n%s" % [_problems.size(), "\n".join(_problems.slice(0, 60))]).is_empty()


## 의사 로케일 xx(en보다 1.4배 긴 말) — 창 게이트 UX-A03이 화면 표의 모든 화면을 이 언어로도 잰다. 처음 연 모습의 두 쪽과
## 말 칩의 모든 문장을 같은 규칙으로(풀 길이 없다는 말처럼 나중에 오는 말도 창 게이트에 잡힌다).
## 재지 않는 것: 카드와 잠긴 묶음 줄(섬 이름까지 두 번 늘어난 말은 한 줄에 안 들어간다 — 실제 언어 ko · en은 위 시험이 모두 잰다)
func test_longer_words_xx() -> void:
	for window: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		if _d.sh != null:
			await _d.close()
		await _d.open(self, Driver.EVERY_BLOCK, window)
		assert_bool(_d.s.localization.register_pseudo_locale().ok).is_true()
		for text: String in ["normal", "large"]:
			_d.s.localization.set_locale("xx")
			_d.s.settings.set_value(&"accessibility", &"text_size", text)
			await _d.frames(3)
			for page: StudioEditorScreen.Page in [StudioEditorScreen.Page.BOARD, StudioEditorScreen.Page.GOALS]:
				_d.ed.show_page(page)
				await _d.frames(2)
				_check_screen("xx %d %s page %d" % [window.x, text, page])
				_check_status("xx %d %s page %d" % [window.x, text, page])
	assert_int(_measured).is_greater(200)
	assert_array(Array(_problems)).override_failure_message("\n".join(_problems)).is_empty()


## 잠긴 묶음 · 고를 수 없는 목표만 있는 2쪽(긴 "어디서 만나" 줄)
func test_locked_rows_fit() -> void:
	await _d.open(self, ["move_forward"] as Array[String])
	_d.ed.show_page(StudioEditorScreen.Page.GOALS)
	for look: Array in LOOKS:
		await _d.use_locale(look[0], look[1], look[2])
		_check_screen("locked %s %s" % [look[0], look[1]])
		_d.ed.board_page.said.emit("core.studio.line.meet", {"world": _d.s.studio.meet_world_key(&"function")}, PackedStringArray(["world"]))
		_check_status_now("locked %s %s" % [look[0], look[1]])
	assert_array(Array(_problems)).override_failure_message("\n".join(_problems)).is_empty()


## 영어 낱말: 장치 = device(말마다 machine으로 부르지 않는다), 구멍 = hole
func test_english_words_are_the_same_everywhere() -> void:
	await _d.open(self)
	var messages: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/en/studio_editor.json"))["messages"]
	for key: String in messages.keys():
		var text: String = String(messages[key]).to_lower()
		assert_bool(text.contains("machine") or text.contains("gap")).override_failure_message("%s: %s" % [key, text]).is_false()


## 언어를 바꾸면 열린 화면의 글이 바로 바뀐다(말 칩 · 판 크기 단추 · 타일 · 카드)
func test_language_changes_while_open() -> void:
	await _d.open(self)
	_d.ed.board_page.toggle_size_card()
	await _d.use_locale("ko")
	var ko: Dictionary = _shown()
	await _d.use_locale("en")
	var en: Dictionary = _shown()
	assert_int(ko.size()).is_greater(20)
	for path: String in ko.keys():
		if String(ko[path]).to_int() > 0 and String(ko[path]).is_valid_int():
			continue                                          # 숫자(판 크기)는 같다
		assert_str(String(en.get(path, ""))).override_failure_message("%s still says '%s'" % [path, ko[path]]).is_not_equal(String(ko[path]))


func _shown() -> Dictionary:
	var out: Dictionary = {}
	for t: Dictionary in Driver.ShellFixture.visible_texts(_d.ed):
		out[t["path"]] = t["shown"]
	return out


# ------------------------------------------------------------------------------------------------ 재기

func _check_screen(where: String) -> void:
	var hits: Array[Control] = UiCheck.hit_controls(_d.ed)
	_measured += hits.size()
	_problems.append_array(UiCheck.min_size_problems(hits, _d.ed, where))
	_problems.append_array(UiCheck.spacing_problems(hits, _d.ed, where))
	_problems.append_array(UiCheck.clipped_away_problems(_d.ed, where))
	_check_status_now(where)
	if UiCheck.primary_count(_d.ed) != 1:
		_problems.append("%s: %d primary buttons" % [where, UiCheck.primary_count(_d.ed)])
	_check_inside(where, _d.ed)
	_check_texts(where, _d.ed)
	if _d.ed.get_page() == StudioEditorScreen.Page.BOARD:
		_check_board(where)


## 누를 것 · 글이 화면 안에, 도구 칸의 것은 도구 칸 안에, 줄은 카드 안에
func _check_inside(where: String, root: Control) -> void:
	var tools: Control = _d.ed.board_page.tools
	var cards: Array[Node] = _d.ed.goals_page.get_children()
	for c: Control in UiCheck.hit_controls(root):
		var home: Control = _d.ed
		if tools.is_ancestor_of(c):
			home = tools
		for p: Node in cards:
			if p.is_ancestor_of(c):
				home = p as Control
		if not home.get_global_rect().grow(UiCheck.EPS).encloses(c.get_global_rect()):
			_problems.append("%s: %s %s is outside %s %s" % [where, _d.ed.get_path_to(c), c.get_global_rect(), home.name, home.get_global_rect()])


## 글자가 제 칸에 들어가는가: 한 줄 글 = 폭, 여러 줄 글 = 높이, 단추 = 그림 + 글 폭. 같은 부모의 글끼리 겹치지 않는가
func _check_texts(where: String, root: Control) -> void:
	for n: Node in root.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree() or not (c is Label or c is Button):
			continue
		var text: String = AutoFit.shown_text(c)
		if text.is_empty():
			continue
		_measured += 1
		var path: String = String(_d.ed.get_path_to(c))
		if text.contains("core."):
			_problems.append("%s: %s shows a key '%s'" % [where, path, text])
		var px: int = c.get_theme_font_size(&"font_size")
		if px < UiCheck.FONT_MIN:
			_problems.append("%s: %s font %d" % [where, path, px])
		if c is Button:
			if AutoFit.needed_width(c as Button, px) > c.size.x + TEXT_EPS:
				_problems.append("%s: button %s '%s' needs %.0f, has %.0f" % [where, path, text, AutoFit.needed_width(c as Button, px), c.size.x])
			continue
		var l := c as Label
		var home: Control = _home_of(l)                           # 한 줄 라벨은 글 폭만큼 스스로 넓어진다 → 제 칸(타일 · 줄 · 카드) 밖으로 나갔는지로 본다
		if not home.get_global_rect().grow(TEXT_EPS).encloses(l.get_global_rect()):
			_problems.append("%s: label %s '%s' %s leaves %s %s" % [where, path, text, l.get_global_rect(), home.name, home.get_global_rect()])
		if l.autowrap_mode == TextServer.AUTOWRAP_OFF:
			if AutoFit.text_width(l, text, px) > l.size.x + TEXT_EPS:
				_problems.append("%s: label %s '%s' needs %.0f, has %.0f" % [where, path, text, AutoFit.text_width(l, text, px), l.size.x])
		var lines: int = 1 if l.autowrap_mode == TextServer.AUTOWRAP_OFF else AutoFit.wrapped_lines(l, text, px, l.size.x)
		if AutoFit.label_height(l, lines) > l.size.y + TEXT_EPS:
			_problems.append("%s: label %s '%s' needs height %.0f, has %.0f" % [where, path, text, AutoFit.label_height(l, lines), l.size.y])
		for other: Node in l.get_parent().get_children():
			var o := other as Control
			if o == null or o == l or not o.is_visible_in_tree() or o is Panel or o.get_index() < l.get_index() or l.get_parent() is Container:
				continue
			if o is Label or o is Button or o is TextureRect or o is GridContainer or o is StudioToggleRow.Switch:
				if l.get_global_rect().intersection(o.get_global_rect()).get_area() > 2.0 and not (o is Label and (o as Label).text.is_empty()):
					_problems.append("%s: %s '%s' (%.0f px) overlaps %s" % [where, path, text, l.size.x, o.name])


## 글이 들어 있는 칸: 가장 가까운 단추 · 판(없으면 화면)
func _home_of(l: Label) -> Control:
	var n: Node = l.get_parent()
	while n != _d.ed:
		if n is Button or n is Panel or n is PanelContainer:
			return n as Control
		n = n.get_parent()
	return _d.ed


func _check_board(where: String) -> void:
	_d.canvas().settle()
	var p: StudioProjection = _d.canvas().get_projection()
	if minf(p.cell_px().x, p.cell_px().y) < UiCheck.AUX_HIT_MIN - 0.01:                    # 8×8에서도(판이 작으면 더 크다)
		_problems.append("%s: 8x8 cells are %s" % [where, p.cell_px()])
	if not _d.canvas().view_rect().grow(UiCheck.EPS).encloses(p.board_rect()):
		_problems.append("%s: the board %s leaves the view %s" % [where, p.board_rect(), _d.canvas().view_rect()])


## 조각마다 카드(스위치 = 잇는 중) + 판 크기 카드
func _check_cards(where: String) -> void:
	var b: StudioBoard = _d.board()
	var page: StudioBoardPage = _d.ed.board_page
	var cells: Array[Vector2i] = b.entity_cells()
	cells.append(b.get_start())
	for cell: Vector2i in cells:
		page.select(cell)
		await _d.frames(1)
		var type: String = String(b.entity_at(cell).get("type", "start"))
		_check_card("%s card %s" % [where, type])
		_check_board("%s card %s" % [where, type])
		var important: Array[Vector2i] = [cell]
		important.append_array(b.links_of(cell))
		for c: Vector2i in important:
			if Rect2(page.card.position, page.card.size).intersects(_d.canvas().get_projection().top_rect(c)):
				_problems.append("%s card %s covers %s" % [where, type, c])
	page.close_card()
	page.toggle_size_card()
	await _d.frames(1)
	_check_card(where + " size card")
	_check_board(where + " size card")
	page.close_card()


func _check_card(where: String) -> void:
	var card: StudioPieceCard = _d.ed.board_page.card
	var hits: Array[Control] = UiCheck.hit_controls(card)
	_measured += hits.size()
	_problems.append_array(UiCheck.min_size_problems(hits, card, where))
	_problems.append_array(UiCheck.spacing_problems(hits, card, where))
	_check_texts(where, card)
	if not Rect2(Vector2.ZERO, _d.canvas().size).encloses(Rect2(card.position, card.size)):
		_problems.append("%s: the card %s leaves the canvas %s" % [where, Rect2(card.position, card.size), _d.canvas().size])
	for h: Control in hits:
		if not card.get_global_rect().encloses(h.get_global_rect()):
			_problems.append("%s: %s leaves the card" % [where, h.name])


## 말 칩에 나올 수 있는 모든 문장(카탈로그의 no · problem · dropped · line)이 두 줄 안에 들어간다
func _check_status(where: String) -> void:
	for file: String in ["studio", "studio_editor"]:
		var messages: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/ko/%s.json" % file))["messages"]
		for key: String in messages.keys():
			var kind: String = key.get_slice(".", 2)
			if not (["no", "problem", "dropped"] as Array[String]).has(kind) and (kind != "line" or key.contains("card_")):
				continue
			_d.ed.say(key, {"piece": "core.mechanic.conveyor.name", "world": _d.s.worlds.list_worlds()[3].manifest.display_name,
					"pack": "core.studio.pack.condition"}, PackedStringArray(["piece", "world", "pack"]))
			_check_status_now("%s says %s" % [where, key])
	_d.ed.board_page.say_hint()


## 지금 말이 두 줄 안에 들어가고, 글은 칩 안에, 칩은 왼쪽 단추와 큰 단추 사이 제자리에(긴 말이 왔다 가도 자라지 않는다)
func _check_status_now(where: String) -> void:
	var box := _d.ed.find_child("Status", true, false) as Control
	var l := box.find_child("Text", true, false) as Label
	_measured += 1
	if not AutoFit.is_fit(l):
		_problems.append("%s: '%s' does not fit the status chip" % [where, l.text])
	if not box.get_global_rect().encloses(l.get_global_rect()):
		_problems.append("%s: '%s' %s leaves the status chip %s" % [where, l.text, l.get_global_rect(), box.get_global_rect()])
	for b: Button in [_d.ed.undo_button, _d.ed.redo_button, _d.ed.eraser_button, _d.ed.size_button, _d.ed.to_board_button, _d.ed.primary_button]:
		if b.is_visible_in_tree() and box.get_global_rect().grow(UiCheck.GAP_MIN - UiCheck.EPS).intersects(b.get_global_rect()):
			_problems.append("%s: the status chip %s is too close to %s %s ('%s')" % [where, box.get_global_rect(), b.name, b.get_global_rect(), l.text])
