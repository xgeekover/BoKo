extends GdUnitTestSuite
## 스튜디오 화면 셋의 자리(S-8 · UX-R05 · R06 · R08 · R01): 1280×720 · 1920×1080 × ko · en · 의사 로캘 xx × 보통 · 큰 글자 · 고대비 —
## 누를 곳 64 이상 · 사이 12 이상 · 겹침과 잘림 없음 · 화면 밖 없음 · 주 행동 하나 · 초점 고리. 화면은 열린 채로 언어 · 글자 크기 · 창 크기만 바뀐다.

const Rig := preload("res://tests/integration/studio/test_studio_list_rig.gd")
const UiCheck := preload("res://tools/development/ui_check.gd")
const Uxh := preload("res://tools/development/uxh_check.gd")
const Windowed := preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
const LOOKS: Array[String] = ["normal", "large", "large_hc"]
const LANGS: Array[String] = ["ko", "en", "xx"]
const LONG_NAME: Array = [&"sparkly", &"treasure_path"]          # 영어에서 가장 긴 짝

var _r: Rig = null


func before_test() -> void:
	_r = Rig.new()
	await _r.open(self)
	assert_bool(_r.services().localization.register_pseudo_locale().ok).is_true()


func after_test() -> void:
	await _r.close()


## 지금 맨 위 화면을 모든 조합에서 잰다. more = func(where: String) -> PackedStringArray(화면마다 더 볼 것)
func _measure(what: String, more: Callable) -> void:
	var problems := PackedStringArray()
	for size: Vector2i in SIZES:
		_r.set_size(size)
		for look: String in LOOKS:
			_r.ui().apply_text_size("normal" if look == "normal" else "large")
			_r.ui().apply_high_contrast(look == "large_hc")
			for lang: String in LANGS:
				_r.services().localization.set_locale(lang)
				await _r.sh.frames(5)
				var root: Control = _r.ui().get_top_screen()
				var where: String = "%s %dx%d/%s/%s" % [what, size.x, size.y, look, lang]
				var hits: Array[Control] = UiCheck.hit_controls(root)
				problems.append_array(UiCheck.min_size_problems(hits, root, where, {}, true))
				problems.append_array(UiCheck.spacing_problems(hits, root, where))
				problems.append_array(Windowed.clip_problems(root, root.get_viewport_rect(), where))
				if UiCheck.primary_count(root) != 1:
					problems.append("%s: %d primary actions" % [where, UiCheck.primary_count(root)])
				problems.append_array(Uxh.focus_ring(root, where)["below"] as PackedStringArray)
				problems.append_array(more.call(where) as PackedStringArray)
	assert_array(Array(problems)).override_failure_message("%d problems\n%s" % [problems.size(), "\n".join(problems.slice(0, 30))]).is_empty()


## 카드 안의 것은 모두 카드 안에(단추는 그릇이 아니라서 넘쳐도 커지지 않는다) · 그림 칸이 남아 있음 · 넘김 칸이 카드 한 줄은 다 보임
func _list_extra(where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var list: StudioListScreen = _r.list()
	for id: String in Array(list.get_card_ids()) + [StudioCard.NEW_ID]:
		var card: StudioCard = list.get_card(id)
		for c: Node in card.find_children("*", "Control", true, false):
			if (c as Control).is_visible_in_tree() and not card.get_global_rect().grow(0.5).encloses((c as Control).get_global_rect()):
				out.append("%s: %s/%s %s is outside its card %s" % [where, card.name, c.name, (c as Control).get_global_rect(), card.get_global_rect()])
		for l: Node in card.find_children("*", "Label", true, false):                # 넘김 칸 밖의 카드도(보이는 것만 재면 넘긴 자리에 따라 통과한다)
			var over: String = Windowed.text_overflow(l as Label)
			if not over.is_empty():
				out.append("%s: %s/%s %s" % [where, card.name, l.name, over])
		if card.get_picture() != null and card.get_picture().size.y < (20.0 if where.ends_with("xx") else 80.0):
			out.append("%s: picture of %s is only %.0f px high" % [where, card.name, card.get_picture().size.y])
	var chosen: Rect2 = list.get_card(list.get_selected_id()).get_global_rect()
	if not _r.node("Scroll").get_global_rect().grow(0.5).encloses(chosen):
		out.append("%s: the chosen card %s is not fully in view %s" % [where, chosen, _r.node("Scroll").get_global_rect()])
	if _r.node("Scroll").size.y < list.get_card(StudioCard.NEW_ID).size.y + 16.0:
		out.append("%s: not even one row fits" % where)
	return out


func test_list_with_every_kind_of_card(_timeout := 120000) -> void:
	_r.add_stage(LONG_NAME, 1)
	_r.add_stage()
	_r.add_stage([&"cool", &"playground"], 3)
	for i: int in range(6):
		_r.add_stage()
	_r.add_broken()
	var list: StudioListScreen = await _r.to_studio()
	await _measure("list", _list_extra)
	list.get_card("st_000000ff").grab_focus()                                       # 읽을 수 없는 카드를 고른 아래 막대
	await _measure("list_unreadable", _list_extra)


func test_empty_and_full_lists(_timeout := 120000) -> void:
	await _r.to_studio()
	await _measure("list_empty", _list_extra)
	for i: int in range(StudioService.MAX_DOCS):
		_r.add_broken("st_%08x" % (i + 256))
	_r.studio().list_changed.emit()
	await _r.sh.frames(2)
	_r.list().get_card(StudioCard.NEW_ID).grab_focus()
	await _measure("list_full", _list_extra)


## 모달 카드가 화면 안에 다 들어온다. 낱말 카드는 넘기지 않아도 다 보인다(ko · en — 의사 로캘만 넘길 수 있다)
func _modal_extra(where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var root: Control = _r.ui().get_top_screen()
	var card: Control = root.find_child("Card", true, false)
	if not root.get_viewport_rect().encloses(card.get_global_rect()):
		out.append("%s: the card %s is outside the screen" % [where, card.get_global_rect()])
	var body := root.find_child("Body", true, false) as ScrollContainer
	var bar: VScrollBar = body.get_v_scroll_bar()
	if not where.ends_with("xx") and bar.max_value > bar.page + 0.5:
		out.append("%s: the body needs scrolling (%.0f > %.0f)" % [where, bar.max_value, bar.page])
	return out


func test_name_card(_timeout := 120000) -> void:
	await _r.to_studio()
	await _r.press("New")
	_r.services().game.play_studio_stage(_r.studio().playable_stage(StudioService.PROVE), {}, {})
	await _r.sh.idle()
	await _r.solve()
	var card := _r.ui().get_top_screen() as StudioNameCard
	card.get_word_button(LONG_NAME[0]).pressed.emit()
	card.get_word_button(LONG_NAME[1]).pressed.emit()
	await _measure("name", _modal_extra)


## 고치기 화면이 연 이름 카드(단추 둘)
func test_name_card_over_the_editor(_timeout := 120000) -> void:
	_r.add_stage(LONG_NAME)
	await _r.to_studio()
	await _r.press("Edit")
	_r.ui().open_modal(&"studio_name", {"from": &"editor"})
	await _r.sh.frames(3)
	await _measure("name_editor", _modal_extra)


## 낱말과 카드 테두리 사이가 넉넉하다(글이 테두리에 닿지 않게) — 가장 긴 낱말이 골라져 있을 때와 아닐 때
func test_words_keep_clear_of_the_border() -> void:
	_r.set_size(Vector2i(1280, 720))
	_r.services().settings.set_value(&"accessibility", &"text_size", "large")
	_r.services().settings.set_locale("en")
	_r.add_stage(LONG_NAME)
	await _r.to_studio()
	await _r.press("Edit")
	_r.ui().open_modal(&"studio_name", {"from": &"editor"})
	await _r.sh.frames(5)
	assert_str(_r.ui().get_text_size()).is_equal("large")
	var card := _r.ui().get_top_screen() as StudioNameCard
	for place: StringName in [&"treasure_path", &"maze"]:
		card.get_word_button(place).pressed.emit()
		await _r.sh.frames(2)
		for w: StringName in StudioWords.LOOKS + StudioWords.PLACES:
			var b: Button = card.get_word_button(w)
			var free: float = b.size.x - AutoFit.text_width(b, AutoFit.shown_text(b), b.get_theme_font_size(&"font_size"))
			assert_float(free).override_failure_message("%s has only %.0f px around it" % [w, free]).is_greater_equal(24.0)


func test_result_card_with_the_question(_timeout := 120000) -> void:
	_r.add_stage(LONG_NAME, 3, Rig.LONG_PROGRAM)
	await _r.to_studio()
	await _r.press("Play")
	await _r.sh.idle()
	await _r.solve()
	(_r.ui().get_top_screen() as StudioResultCard).finish_animation()
	await _measure("result", _modal_extra)
