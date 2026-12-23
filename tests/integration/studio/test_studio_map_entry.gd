extends GdUnitTestSuite
## 월드맵의 스튜디오 들어가는 단추(STUDIO.md 3절 · U-ST-1 · WF-03): 언제나 보임 · 잠겼으면 자물쇠와 여는 법 · 열렸으면 내 스튜디오로 ·
## 위 막대가 화면 안에 들고 겹치지 않음(두 크기 × ko · en × 글자 크기 × 큰 숫자) · 키보드로 닿음.

const Rig := preload("res://tests/integration/studio/test_studio_list_rig.gd")
const UiCheck := preload("res://tools/development/ui_check.gd")
const Windowed := preload("res://tests/ui/test_puzzle_layout_windowed.gd")

var _r: Rig = null


func before_test() -> void:
	_r = Rig.new()


func after_test() -> void:
	await _r.close()
	assert_array(_r.sh.mem_log.unconsumed_errors() if _r.sh != null else []).is_empty()


func _map() -> WorldMapScreen:
	return _r.ui().get_top_screen() as WorldMapScreen


## 잠김: 자물쇠가 보이고, 누르면 스튜디오로 가지 않고 첫 미션 이름(데이터의 제목)을 말한다. 거듭 눌러도 말이 쌓이지 않는다
func test_locked_button_shows_a_lock_and_says_how_to_open_it() -> void:
	await _r.open(self, false)
	var b: Button = _map().get_studio_button()
	assert_bool(b.is_visible_in_tree()).is_true()
	assert_bool(b.disabled).is_false()
	assert_bool(_map().is_studio_locked()).is_true()
	for i: int in range(3):
		await _r.click(b)
	assert_str(_r.flow()).is_equal("world_map")
	assert_array(Array(_r.ui().get_toast_keys())).is_equal(["core.ui.toast.studio_locked"])
	var said: String = (_r.ui().get_toast_node().find_child("Text", true, false) as Label).text
	assert_str(said).contains(tr(_r.first_mission().title_key))
	assert_str(said).not_contains("{").not_contains(".")


func test_open_button_goes_to_the_studio_and_back() -> void:
	await _r.open(self, true)
	assert_bool(_map().is_studio_locked()).is_false()
	await _r.click(_map().get_studio_button())
	await _r.sh.idle()
	assert_str(_r.top()).is_equal("studio")
	assert_str(_r.flow()).is_equal("studio")
	assert_array(Array(_r.ui().get_toast_keys())).is_empty()
	await _r.key(KEY_ESCAPE)
	await _r.sh.idle()
	assert_str(_r.top()).is_equal("world_map")


## 미션을 끝내고 돌아오면(다른 화면이 위에 있다가 다시 보일 때) 자물쇠가 사라진다
func test_the_lock_goes_away_when_the_map_is_shown_again() -> void:
	await _r.open(self, false)
	_r.ui().push(&"learning_guide", {"tab": &"blocks"})
	_r.unlock()
	_r.ui().pop()
	assert_bool(_map().is_studio_locked()).is_false()


## 자리: 📖 다음, 👕 앞 — 보이는 차례와 Tab 차례가 같다
func test_order_and_keyboard() -> void:
	await _r.open(self, true)
	var names: Array = _map().get_node(^"TopBar").get_children().filter(func(c: Node) -> bool: return c is Button).map(func(c: Node) -> String: return String(c.name))
	assert_array(names).is_equal(["Back", "Guide", "Studio", "Character", "Settings"])
	(_map().find_child("Guide", true, false) as Control).grab_focus()
	await _r.key(KEY_TAB)
	assert_str(_r.focus_name()).is_equal("Studio")
	await _r.key(KEY_TAB)
	assert_str(_r.focus_name()).is_equal("Character")
	await _r.key(KEY_TAB, 1)
	_map().get_studio_button().grab_focus()
	await _r.key(KEY_ENTER)
	await _r.sh.idle()
	assert_str(_r.top()).is_equal("studio")


## 넘치지 않음: 막대의 모든 것이 화면 안(오른쪽 여백 48 안쪽) · 겹치지 않음 · 누를 곳 64 이상 · 사이 12 이상. 글을 숨긴 단추에는 툴팁이 있고, 넉넉하면 모두 글이 보인다.
## 별 · 코인은 큰 수로(오래 논 아이)
func test_the_top_bar_fits_everywhere(_timeout := 120000) -> void:
	await _r.open(self, false)
	_r.services().save.get_data().coins = 98765
	_map().visible = false
	_map().visible = true
	var problems := PackedStringArray()
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		_r.set_size(size)
		for text_size: String in ["normal", "large"]:
			_r.ui().apply_text_size(text_size)
			for lang: String in ["ko", "en"]:
				_r.services().localization.set_locale(lang)
				await _r.sh.frames(4)
				var where: String = "%s/%s/%s" % [size, text_size, lang]
				var bar: Control = _map().get_node(^"TopBar")
				var room := Rect2(Vector2(float(UiTokens.GAP_XL), 0.0), Vector2(_map().size.x - 2.0 * float(UiTokens.GAP_XL), _map().size.y)).grow(1.0)
				var end: float = -INF
				for c: Node in bar.get_children():
					var r: Rect2 = (c as Control).get_global_rect()
					if (c as Control).visible and not room.encloses(r):
						problems.append("%s: %s %s is outside" % [where, c.name, r])
					if (c as Control).visible and r.position.x < end:
						problems.append("%s: %s overlaps the one before" % [where, c.name])
					end = r.end.x if (c as Control).visible else end
					var b := c as Button
					if b != null and b.text.is_empty() and b.tooltip_text.is_empty():
						problems.append("%s: %s has neither text nor tooltip" % [where, b.name])
					if b != null and b.text.is_empty() and size.x == 1920:
						problems.append("%s: %s lost its text although there is room" % [where, b.name])
				problems.append_array(UiCheck.min_size_problems(UiCheck.hit_controls(bar), bar, where))
				problems.append_array(UiCheck.spacing_problems(UiCheck.hit_controls(bar), bar, where))
				problems.append_array(Windowed.clip_problems(bar, _map().get_viewport_rect(), where))
				var lock: Rect2 = (_map().get_studio_button().get_node(^"Lock") as Control).get_global_rect()
				if not _map().get_studio_button().get_global_rect().encloses(lock):
					problems.append("%s: the lock %s is outside its button" % [where, lock])
				if not (bar.get_node(^"Title") as Control).visible:
					problems.append("%s: the title is gone" % where)
				if text_size == "normal" and _map().get_character_button().text.is_empty():
					problems.append("%s: 👕 lost its text at normal size" % where)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
