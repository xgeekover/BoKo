extends GdUnitTestSuite
## 「누가 놀까?」(0.6.0 — ADR-0031): 켤 때 · 메인 메뉴에서 · 보호자 공간에서 — 진짜 화면과 진짜 입력 길로.
## **실물**: 셸 전부(ShellFixture — main.tscn · App.boot · SceneManager · UIManager · 메인 메뉴 · 첫 실행 · 고르기 · 보호자 공간).
## **대역**: TestServices(FakeClock · InMemorySaveStorage · MemoryLogSink) — "디스크"에 미리 놓은 저장 파일.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const NAMES: Array[String] = ["하늘", "바다", "열두글자나되는긴별명임", "Kkkkkkkkkkkk", "", "별"]

var _sh: ShellFixture = null
var _disk: InMemorySaveStorage = null


func after_test() -> void:
	if _sh == null:
		return
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	_sh = null
	assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


## friends명의 저장을 디스크에 놓고 켠다(마지막에 논 친구 = last번째, 1부터)
func _open(friends: int, last: int = 1, window: Vector2i = Vector2i.ZERO) -> void:
	var clock := FakeClock.new()
	var disk := InMemorySaveStorage.new(clock)
	_disk = disk
	for i: int in range(friends):
		var d: SaveData = SaveData.create_default(clock.unix_now())
		d.ui_state = {"tutorial_done": true}
		d.nickname = NAMES[i]
		d.coins = 1000 * (i + 1) + i                                             # 서로 헷갈릴 수 없는 수(업적 상 10이 더해져도 구별된다)
		d.achievements = {"core.ach_first_clear": {"unlocked_at": 1795834100}}
		d.stages = {"adventure_island.s01": {"completed": true, "best_stars": 3, "best_blocks": 4, "best_commands": 6, "attempts": 1,
				"first_cleared_at": 1795834100, "gems_collected": [], "hints_used_max_level": 0}}
		d.cosmetics_owned = ["core.cos_color_coral", "core.cos_color_ocean", "core.cos_color_lavender"]   # 입은 것은 가진 것이어야 읽힌다
		d.equipped["body_color"] = ["core.cos_color_coral", "core.cos_color_ocean", "core.cos_color_lavender"][i % 3]
		d.updated_at = clock.unix_now() + (1000 if i + 1 == last else i)
		disk.put_file(SaveFileNames.profile_dir(SaveFileNames.PROFILE_IDS[i]) + "saves/slot_1.json", JSON.stringify(d.to_dict()))
	_sh = ShellFixture.new()
	var o: Dictionary = {"clock": clock, "save_storage": disk}
	if window != Vector2i.ZERO:
		o["window_size"] = window
	await _sh.open(self, o)
	await _sh.frames(3)


func _top() -> String:
	return String(_sh.ui().top_screen_id())


func _screen() -> ProfileSelectScreen:
	return _sh.ui().get_top_screen() as ProfileSelectScreen


func _nick() -> String:
	return _sh.services.save.get_progress_view().get_nickname()


func _click(c: Control) -> void:
	assert_object(c).is_not_null()
	var at: Vector2 = c.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.pressed = pressed
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev)
		await _sh.frames(1)
	await _sh.idle(4)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev)
		await _sh.frames(1)
	await _sh.idle(4)


## 혼자 노는 집은 예전 그대로 — 묻지 않는다
func test_a_home_with_one_child_is_not_asked() -> void:
	await _open(1)
	assert_str(_top()).is_equal("main_menu")
	assert_str(_nick()).is_equal("하늘")
	var chip: Button = _sh.ui().get_top_screen().find_child("Profile", true, false) as Button
	assert_bool(chip.is_visible_in_tree()).is_true()
	assert_str(chip.text).contains("하늘")


func test_two_children_are_asked_and_the_last_one_is_ready() -> void:
	await _open(2, 2)
	assert_str(_top()).is_equal("profile_select")
	assert_str(_nick()).is_equal("바다")
	assert_object(get_viewport().gui_get_focus_owner()).is_same(_screen().get_card(&"p2"))
	assert_bool(_screen().get_card(&"p2").clip_contents).is_false()             # 초점 테두리는 카드 밖에 그린다 — 자르면 모서리만 남는다
	await _key(KEY_ENTER)                                                        # Enter 한 번 = 이어서 놀기
	assert_str(_top()).is_equal("main_menu")
	assert_str(_nick()).is_equal("바다")


## 다른 카드를 누르면 메인 메뉴가 그 친구의 것이 된다(이름 · 이어하기 · 보코의 색)
func test_choosing_another_card_opens_that_childs_menu() -> void:
	await _open(2, 2)
	await _click(_screen().get_card(&"p1"))
	assert_str(_top()).is_equal("main_menu")
	assert_str(_nick()).is_equal("하늘")
	assert_int(_sh.services.save.get_progress_view().get_coins()).is_equal(1000)
	var menu: Control = _sh.ui().get_top_screen()
	assert_object(menu.find_child("Continue", true, false)).is_not_null()
	assert_str((menu.find_child("Profile", true, false) as Button).text).contains("하늘")
	# 메뉴에서 다시 바꾸기
	await _click(menu.find_child("Profile", true, false) as Control)
	assert_str(_top()).is_equal("profile_select")
	await _click(_screen().get_card(&"p2"))
	assert_str(_nick()).is_equal("바다")
	assert_str(_top()).is_equal("main_menu")


## 새 친구: 언어 · 별명부터. 그만두면 아무도 늘지 않고, 정하면 카드가 하나 는다
func test_a_new_friend_starts_from_the_beginning() -> void:
	await _open(1)
	await _click(_sh.ui().get_top_screen().find_child("Profile", true, false) as Control)
	assert_str(_top()).is_equal("profile_select")
	await _click(_screen().get_card(&""))
	assert_str(_top()).is_equal("first_run")
	assert_str(_nick()).is_empty()
	await _key(KEY_ESCAPE)                                                       # 그만둠 → 새 친구의 빈 메뉴
	assert_str(_top()).is_equal("main_menu")
	assert_int(_sh.services.profiles.count()).is_equal(1)
	await _click(_sh.ui().get_top_screen().find_child("Profile", true, false) as Control)
	assert_int(_screen().card_profiles().size()).is_equal(2)                   # 하늘 + 새 친구
	await _click(_screen().get_card(&"p1"))
	assert_str(_nick()).is_equal("하늘")                                         # 앞 친구로 돌아올 수 있다


## 방금 이름을 지은 친구(아직 디스크에 없다)도 고르는 화면에 있고, 그 다음 새 친구는 다른 자리에 앉는다
func test_a_friend_made_a_moment_ago_has_a_card() -> void:
	await _open(1)
	assert_bool(_sh.services.game.play_as(&"").ok).is_true()
	await _sh.idle()
	assert_bool(_sh.services.progression.set_nickname("미나").ok).is_true()
	_sh.ui().push(&"profile_select", {})
	await _sh.frames(3)
	assert_array(_screen().card_profiles()).is_equal([&"p1", &"p2", &""])
	_screen().get_card(&"").pressed.emit()
	await _sh.idle()
	assert_str(String(_sh.services.profiles.current())).is_equal("p3")
	assert_str(_nick()).is_empty()


## 깨진 저장을 백업으로 되살린 것은 켤 때만이 아니라 친구를 바꿀 때도 한 번 알린다
func test_a_repaired_save_is_told_when_that_friend_sits_down() -> void:
	await _open(2)
	var slot: String = SaveFileNames.profile_dir(&"p2") + "saves/slot_1.json"
	_disk.put_file(slot + ".bak", _disk.get_file_text(slot))
	_disk.put_file(slot, "{ broken")
	assert_bool(_sh.services.game.play_as(&"p2").ok).is_true()
	await _sh.idle()
	await _sh.frames(3)
	assert_str(_top()).is_equal("notice")
	assert_str(String(_sh.ui().get_top_screen().call(&"get_key"))).is_equal(SaveManager.NOTICE_RECOVERED)
	_sh.input().trigger(&"ui_back")
	await _sh.frames(2)
	assert_str(_nick()).is_equal(NAMES[1])
	assert_bool(_sh.services.game.play_as(&"p1").ok).is_true()
	await _sh.idle()
	assert_str(_top()).is_equal("main_menu")


func test_a_failed_save_says_so_and_stays() -> void:
	await _open(2, 2)
	_sh.services.save.get_data().coins = 77
	_sh.services.save.mark_dirty(&"test")
	(_sh.services.save_storage as InMemorySaveStorage).fail_next_write()
	var said: Array[String] = []
	_sh.services.events.toast_requested.connect(func(key: String, _a: Dictionary) -> void: said.append(key))
	await _click(_screen().get_card(&"p1"))
	assert_array(said).contains(["core.ui.toast.profile_failed"])
	assert_str(_top()).is_equal("profile_select")
	assert_str(_nick()).is_equal("바다")
	_sh.mem_log.consume_all_errors()


## 여섯이 다 찬 집: 두 줄 카드가 화면 안에 다 보이고, 글과 초상이 카드 밖으로 나가지 않는다(두 창 × 두 언어 × 큰 글씨)
func test_six_cards_fit_every_window() -> void:
	for window: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		await _open(6, 1, window)
		for loc: String in ["ko", "en"]:
			for text: String in ["normal", "large"]:
				_sh.services.settings.set_locale(loc)
				_sh.services.settings.set_value(&"accessibility", &"text_size", text)
				await _sh.frames(4)
				var where: String = "%s %s %s" % [window, loc, text]
				var screen: ProfileSelectScreen = _screen()
				assert_int(screen.card_profiles().size()).override_failure_message(where).is_equal(6)
				var view: Rect2 = screen.get_global_rect()
				for p: StringName in screen.card_profiles():
					var card: Button = screen.get_card(p)
					assert_bool(view.encloses(card.get_global_rect())).override_failure_message("%s: card %s leaves the screen %s" % [where, p, card.get_global_rect()]).is_true()
					for part: Node in card.get_node(^"Inner").get_children():
						var r: Rect2 = (part as Control).get_global_rect()
						assert_bool(card.get_global_rect().grow(1.0).encloses(r)).override_failure_message("%s: %s of %s leaves its card" % [where, part.name, p]).is_true()
				var full: Control = screen.find_child("Full", true, false) as Control
				assert_bool(full.is_visible_in_tree()).is_true()
				assert_bool(view.encloses(full.get_global_rect())).override_failure_message(where + ": the note is cut").is_true()
		var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
		assert_array(errs).is_empty()
		await _sh.close()
		_sh = null


## 카드의 보코는 그 친구가 고른 색이다(글을 못 읽어도 찾는다)
func test_each_card_wears_its_own_colour() -> void:
	await _open(3, 1)
	var colours: Dictionary = {}
	for p: StringName in [&"p1", &"p2", &"p3"]:
		var face: PortraitView = _screen().get_card(p).find_children("*", "PortraitView", true, false)[0] as PortraitView
		colours[LoadoutResolver.describe(face.get_rig())[LoadoutResolver.BODY_COLOR_KEY]] = true
	assert_int(colours.size()).override_failure_message(str(colours)).is_equal(3)


## 별명은 번역 키로 읽히지 않는다
func test_a_nickname_is_shown_as_typed() -> void:
	await _open(2, 1)
	var label: Label = _screen().get_card(&"p1").find_child("Name", true, false) as Label
	assert_str(label.text).is_equal("하늘")
	assert_int(label.auto_translate_mode).is_equal(Node.AUTO_TRANSLATE_MODE_DISABLED)


## 보호자 공간: 둘 이상일 때만 목록 · 지금 친구에게는 빼기가 없다 · 3초 → 확인 → 빼고 목록이 준다
func test_the_grown_ups_corner_can_remove_a_friend() -> void:
	await _open(3, 1)
	await _key(KEY_ESCAPE)
	var parent: ParentCornerScreen = _sh.ui().push(&"parent_corner", {}) as ParentCornerScreen
	parent.pass_gate()
	await _sh.frames(3)
	var box: Control = parent.find_child("Friends", true, false) as Control
	assert_bool(box.is_visible_in_tree()).is_true()
	assert_object(box.find_child("Friend_p1", true, false).get_node_or_null(^"Remove")).is_null()
	var hold: ParentHoldButton = box.find_child("Friend_p2", true, false).get_node(^"Remove") as ParentHoldButton
	hold.held.emit()
	await _sh.frames(2)
	assert_str(_top()).is_equal("confirm")
	assert_int(_sh.services.profiles.count()).is_equal(3)                       # 확인 전에는 그대로
	_sh.ui().get_top_screen().emit_signal(&"confirmed")
	await _sh.frames(3)
	assert_int(_sh.services.profiles.count()).is_equal(2)
	assert_object(box.find_child("Friend_p2", true, false)).is_null()
	assert_str(_nick()).is_equal("하늘")


func test_the_list_is_hidden_for_an_only_child() -> void:
	await _open(1)
	var parent: ParentCornerScreen = _sh.ui().push(&"parent_corner", {}) as ParentCornerScreen
	parent.pass_gate()
	await _sh.frames(3)
	assert_bool((parent.find_child("Friends", true, false) as Control).visible).is_false()


## 바꾼 뒤 앞 친구의 화면 · 신호가 남지 않는다: 여러 번 오가도 노드 수가 늘지 않는다
func test_switching_back_and_forth_leaves_nothing_behind() -> void:
	await _open(2, 1)
	for i: int in range(3):
		_sh.services.game.play_as(&"p2")
		await _sh.idle(4)
		_sh.services.game.play_as(&"p1")
		await _sh.idle(4)
	var before: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	for i: int in range(3):
		_sh.services.game.play_as(&"p2")
		await _sh.idle(4)
		_sh.services.game.play_as(&"p1")
		await _sh.idle(4)
	assert_int(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))).is_less_equal(before + 2)
