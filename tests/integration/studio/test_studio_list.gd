extends GdUnitTestSuite
## 내 스튜디오 목록(STUDIO.md 3.1절 · 6.2절) — 새로 만들기 · 고르기와 주 행동 · 복사 · 지우기와 되돌리기 · 읽을 수 없는 파일 · 꽉 참 · 실패를 아이 말로 · 돌아오는 자리.
## 실물: 셸 · 화면 · StudioService · GameManager 흐름 · 네 섬. 대역: 시계 · 저장소.

const Rig := preload("res://tests/integration/studio/test_studio_list_rig.gd")
const A: Array = [&"winding", &"treasure_path"]
const B: Array = [&"secret", &"garden"]

var _r: Rig = null


func before_test() -> void:
	_r = Rig.new()


func after_test() -> void:
	await _r.close()


func _visible_actions() -> Array:
	return ["New", "Play", "Edit", "Copy", "Delete"].filter(func(n: String) -> bool: return (_r.node(n) as Button).visible and not (_r.node(n) as Button).disabled)


func _primary() -> Array:
	return ["New", "Play", "Edit"].filter(func(n: String) -> bool: return (_r.node(n) as Button).visible and _r.node(n).theme_type_variation == &"PrimaryButton")


func _toast() -> String:
	return ",".join(_r.ui().get_toast_keys())


# ------------------------------------------------------------------------------------------------ 만들기

func test_empty_studio_invites_and_creates_into_the_editor() -> void:
	await _r.open(self)
	var list: StudioListScreen = await _r.to_studio()
	assert_int(list.get_card_ids().size()).is_equal(0)
	assert_bool(_r.node("Empty").visible).is_true()
	assert_array(_visible_actions()).is_equal([])                                # (D-193 검토 — 옛 기대는 ["New"]) 큰 카드가 곧 단추 — 「새로 만들기」가 두 번 보이지 않는다
	assert_str(String(list.get_card(StudioCard.NEW_ID).theme_type_variation)).is_equal("PrimaryButton")
	assert_object(_r.focus()).is_same(list.get_card(StudioCard.NEW_ID))          # Enter 하나로 만든다
	await _r.click(list.get_card(StudioCard.NEW_ID))                             # 한 번에 만든다
	assert_str(_r.top()).is_equal("studio_editor")
	_r.ui().pop()                                                                # 손대지 않고 나옴 → 아무것도 남지 않는다('이름 없는 판'이 쌓이지 않게)
	await _r.sh.frames(2)
	assert_int(list.get_card_ids().size()).is_equal(0)
	await _r.click(list.get_card(StudioCard.NEW_ID))
	var id: String = _r.studio().current.studio_id
	_r.studio().current.board.place_tile(Vector2i(2, 2), &"wall")
	_r.studio().touch()
	_r.studio().flush()
	assert_int(_r.studio().count()).is_equal(1)
	_r.ui().pop()                                                                # 고치기 화면이 닫힘 → 만든 카드가 골라져 있다
	await _r.sh.frames(2)
	assert_array(Array(list.get_card_ids())).is_equal([id])
	assert_str(list.get_selected_id()).is_equal(id)
	assert_object(_r.focus()).is_same(list.get_card(id))
	assert_bool(_r.node("Empty").visible).is_false()


func test_new_button_creates_too() -> void:
	await _r.open(self)
	_r.add_stage()
	var list: StudioListScreen = await _r.to_studio()
	list.get_card(StudioCard.NEW_ID).grab_focus()                                # 다른 카드가 있으면 새 카드를 골랐을 때 아래 단추가 주 행동
	await _r.sh.frames(1)
	assert_array(_visible_actions()).is_equal(["New"])
	assert_array(_primary()).is_equal(["New"])
	await _r.press("New")
	assert_str(_r.top()).is_equal("studio_editor")


# ------------------------------------------------------------------------------------------------ 카드

func test_cards_newest_first_with_title_and_state() -> void:
	await _r.open(self)
	var old: String = _r.add_stage(A, 2)
	var draft: String = _r.add_stage()
	var newest: String = _r.add_stage(B, 3)
	var list: StudioListScreen = await _r.to_studio()
	assert_array(Array(list.get_card_ids())).is_equal([newest, draft, old])
	assert_str((_r.node("Count").get_child(0) as Label).text).is_equal("3 / 50")
	assert_str(list.get_selected_id()).is_equal(newest)
	assert_str(list.get_card(old).get_title().text).is_equal("꼬불꼬불 보물길")
	assert_int(list.get_card(old).get_stars()).is_equal(2)
	assert_str(list.get_card(old).get_state_key()).is_equal("core.studio.sub.ready")
	assert_str(list.get_card(draft).get_title().text).is_equal(tr("core.studio.untitled"))
	assert_int(list.get_card(draft).get_stars()).is_equal(-1)
	assert_str(list.get_card(draft).get_state_key()).is_equal("core.studio.sub.draft")
	assert_int(list.get_columns()).is_equal(4)


## 언어를 바꾸면 열린 화면의 이름 · 상태 · 단추 · 고른 이름이 함께 바뀐다
func test_texts_follow_the_language() -> void:
	await _r.open(self)
	var id: String = _r.add_stage(A)
	var list: StudioListScreen = await _r.to_studio()
	_r.services().localization.set_locale("en")
	await _r.sh.frames(3)
	assert_str(list.get_card(id).get_title().text).is_equal("Winding Treasure Trail")
	assert_str((_r.node("Picked").get_node(^"Title") as Label).text).is_equal("Winding Treasure Trail")
	for t: Dictionary in Rig.ShellFixture.visible_texts(list):
		assert_str(String(t["shown"])).override_failure_message(str(t)).not_contains("core.").not_contains("{")
		assert_bool(RegEx.create_from_string("[가-힣]").search(String(t["shown"])) == null).override_failure_message(str(t)).is_true()


## 고르기: 첫 누름은 고르기만, 고른 것을 다시 누르면 주 행동(완성 = 해 보기 · 만드는 중 = 고치기)
func test_press_selects_then_acts() -> void:
	await _r.open(self)
	var draft: String = _r.add_stage()
	var done: String = _r.add_stage(A)
	var list: StudioListScreen = await _r.to_studio()
	assert_array(_primary()).is_equal(["Play"])
	assert_array(_visible_actions()).is_equal(["Play", "Edit", "Copy", "Delete"])
	await _r.click(list.get_card(draft))
	assert_str(_r.top()).is_equal("studio")
	assert_str(list.get_selected_id()).is_equal(draft)
	assert_bool(list.get_card(draft).is_selected() and not list.get_card(done).is_selected()).is_true()
	assert_array(_primary()).is_equal(["Edit"])
	assert_array(_visible_actions()).is_equal(["Edit", "Copy", "Delete"])
	await _r.click(list.get_card(draft))
	assert_str(_r.top()).is_equal("studio_editor")
	assert_str(_r.studio().current.studio_id).is_equal(draft)
	_r.ui().pop()
	await _r.sh.frames(2)
	await _r.click(list.get_card(done))
	assert_str(_r.flow()).is_equal("studio")
	await _r.click(list.get_card(done))
	await _r.sh.idle()
	assert_str(_r.flow()).is_equal("puzzle")
	assert_str(String(_r.studio().play_mode)).is_equal("play")
	assert_str(_r.top()).is_equal("coding_editor")


# ------------------------------------------------------------------------------------------------ 복사 · 지우기

func test_copy_selects_the_copy() -> void:
	await _r.open(self)
	var id: String = _r.add_stage(A, 2)
	_r.clock.advance(3600 * 1000)
	var list: StudioListScreen = await _r.to_studio()
	await _r.press("Copy")
	assert_int(list.get_card_ids().size()).is_equal(2)
	var copy: String = list.get_selected_id()
	assert_str(copy).is_not_equal(id)
	assert_str(list.get_card_ids()[0]).is_equal(copy)
	assert_str(list.get_card(copy).get_title().text).is_equal(list.get_card(id).get_title().text)
	assert_int(list.get_card(copy).get_stars()).is_equal(0)                       # 기록은 비어 있다
	assert_str(_toast()).is_equal("core.ui.toast.studio_copied")                  # 이름도 그림도 같다 — 하나 더 생겼다고 말한다
	assert_object(_r.focus()).is_same(list.get_card(copy))


## 지우기 = 물어보고(기본 초점 = 그대로 두기) → 지움 → 다음 카드를 고름 → 5초 되돌리기
func test_delete_asks_then_offers_undo() -> void:
	await _r.open(self)
	var a: String = _r.add_stage(A)
	var b: String = _r.add_stage(B)
	var c: String = _r.add_stage()
	var list: StudioListScreen = await _r.to_studio({"studio_id": b})
	assert_str(list.get_selected_id()).is_equal(b)
	await _r.press("Delete")
	assert_str(_r.top()).is_equal("confirm")
	assert_str(_r.focus_name()).is_equal("Cancel")
	assert_str((_r.node("Body") as Label).text).contains("「비밀의 정원」")           # 무엇을 지우는지 이름으로
	assert_str((_r.node("Confirm") as Button).icon.resource_path.get_file()).is_equal("trash.svg")
	await _r.press("Cancel")
	assert_array(Array(list.get_card_ids())).is_equal([c, b, a])
	await _r.press("Delete")
	await _r.press("Confirm")
	assert_array(Array(list.get_card_ids())).is_equal([c, a])
	assert_int(_r.studio().count()).is_equal(2)
	assert_str(list.get_selected_id()).is_equal(a)
	assert_object(_r.focus()).is_same(list.get_card(a))
	assert_str(_toast()).is_equal("core.ui.toast.studio_deleted")
	assert_str((_r.ui().get_toast_node().find_child("Text", true, false) as Label).text).contains("「비밀의 정원」")
	(_r.ui().get_toast_node().find_child("Action", true, false) as Button).pressed.emit()
	await _r.sh.frames(2)
	assert_array(Array(list.get_card_ids())).is_equal([c, b, a])
	assert_str(list.get_selected_id()).is_equal(b)
	assert_str(list.get_card(b).get_title().text).is_equal("비밀의 정원")


## 되돌리기는 키보드(Ctrl+Z)로도, 스튜디오를 떠난 뒤에도 된다
func test_undo_by_keyboard_and_after_leaving() -> void:
	await _r.open(self)
	var a: String = _r.add_stage(A)
	var list: StudioListScreen = await _r.to_studio()
	await _r.press("Delete")
	await _r.press("Confirm")
	assert_str(list.get_selected_id()).is_equal(StudioCard.NEW_ID)
	await _r.key(KEY_Z, 1, true)
	assert_array(Array(list.get_card_ids())).is_equal([a])
	await _r.sh.frames(3)
	await _r.press("Delete")
	await _r.press("Confirm")
	await _r.sh.frames(3)
	list.handle_back()
	await _r.sh.idle()
	assert_str(_r.flow()).is_equal("world_map")
	assert_int(_r.studio().count()).is_equal(0)
	(_r.ui().get_toast_node().find_child("Action", true, false) as Button).pressed.emit()
	assert_int(_r.studio().count()).is_equal(1)


# ------------------------------------------------------------------------------------------------ 읽을 수 없음 · 꽉 참 · 실패

func test_unreadable_card_can_only_be_deleted() -> void:
	await _r.open(self)
	var ok: String = _r.add_stage(A)
	var broken: String = _r.add_broken()
	var list: StudioListScreen = await _r.to_studio()
	assert_array(Array(list.get_card_ids())).is_equal([ok, broken])                # 끝에
	assert_str(list.get_card(broken).get_title().text).is_equal("읽을 수 없는 스테이지")
	await _r.click(list.get_card(broken))
	assert_array(_visible_actions()).is_equal(["Delete"])
	await _r.click(list.get_card(broken))
	assert_str(_r.top()).is_equal("studio")
	assert_str(_toast()).is_equal("core.ui.toast.studio_unreadable")
	await _r.press("Delete")
	assert_str((_r.node("Body") as Label).text).is_equal("core.studio.line.delete_unreadable")
	await _r.press("Confirm")
	assert_array(Array(list.get_card_ids())).is_equal([ok])
	assert_array(Array(_r.ui().get_toast_keys())).contains(["core.ui.toast.studio_deleted_unreadable"])
	await _r.key(KEY_Z, 1, true)
	assert_array(Array(list.get_card_ids())).is_equal([ok, broken])


func test_full_shelf_says_how_to_make_room() -> void:
	await _r.open(self)
	for i: int in range(StudioService.MAX_DOCS):
		_r.add_broken("st_%08x" % (i + 256))
	var list: StudioListScreen = await _r.to_studio()
	var new_card: StudioCard = list.get_card(StudioCard.NEW_ID)
	assert_bool(new_card.is_full_card()).is_true()
	assert_str((new_card.find_child("Text", true, false) as Label).text).is_equal("core.studio.sub.full")
	await _r.click(new_card)
	assert_str(_r.top()).is_equal("studio")
	assert_str(_toast()).is_equal("core.ui.toast.studio_full")
	assert_int(_r.studio().count()).is_equal(50)
	_r.studio().remove("st_00000100")
	await _r.sh.frames(2)
	assert_bool(list.get_card(StudioCard.NEW_ID).is_full_card()).is_false()


func test_copy_on_a_full_shelf_is_told_too() -> void:
	await _r.open(self)
	_r.add_stage(A)
	for i: int in range(StudioService.MAX_DOCS - 1):
		_r.add_broken("st_%08x" % (i + 256))
	await _r.to_studio()
	await _r.press("Copy")
	assert_str(_toast()).is_equal("core.ui.toast.studio_full")


func test_write_failure_is_told_in_child_words() -> void:
	await _r.open(self)
	_r.add_stage(A)
	await _r.to_studio()
	(_r.services().save_storage as InMemorySaveStorage).fail_next_write()
	await _r.press("Copy")
	assert_str(_r.top()).is_equal("studio")
	assert_str(_toast()).is_equal("core.ui.toast.studio_write_failed")
	assert_str((_r.ui().get_toast_node().find_child("Text", true, false) as Label).text).not_contains("studio_")


## 코드가 새로 생겨도 화면에는 말이 나온다
func test_every_failure_code_has_words() -> void:
	for code: StringName in [&"studio_full", &"studio_unreadable", &"studio_write_failed", &"studio_not_solved", &"studio_unavailable", &"something_new"]:
		var key: String = StudioUi.fail_key(Result.failure_code(code))
		assert_str(key).starts_with("core.ui.toast.studio_")
	assert_str(StudioUi.fail_key(Result.failure_code(&"studio_unavailable"))).is_equal("core.ui.toast.studio_unavailable")


## 이름 없는 것 · 영어도 이름 자리가 채워진다
func test_delete_names_untitled_stages_and_english() -> void:
	await _r.open(self)
	_r.add_stage(A)
	_r.add_stage()
	await _r.to_studio()
	await _r.press("Delete")
	assert_str((_r.node("Body") as Label).text).contains("「%s」" % tr("core.studio.untitled"))
	await _r.press("Cancel")
	_r.services().localization.set_locale("en")
	await _r.key(KEY_RIGHT)
	(_r.list().get_card(_r.list().get_card_ids()[1])).grab_focus()
	await _r.press("Delete")
	assert_str((_r.node("Body") as Label).text).contains("\"Winding Treasure Trail\"").not_contains("{")


## 완성했는데 이제 안 풀리는 스테이지(손으로 고친 파일 · 규칙이 바뀐 새 판)를 새로 켠 것처럼 둔다 → id
func _outdated_stage() -> String:
	var id: String = _r.add_stage(A)
	var store := _r.services().save_storage as InMemorySaveStorage
	var text: String = store.get_text(StringName(id))
	assert_str(text).contains("\"steps\": 5")
	store.put_text(StringName(id), SaveStoragePort.Copy.PRIMARY, text.replace("\"steps\": 5", "\"steps\": 2"))
	_r.studio().call(&"_set_current", null)
	(_r.studio().get(&"_cache") as Dictionary).clear()                             # 새로 켠 것처럼 파일에서
	return id


## 「고치기」로 열어도 까닭을 말한다(별이 사라진 까닭을 모른 채 판만 보지 않게)
func test_editing_an_outdated_stage_says_why() -> void:
	await _r.open(self)
	_outdated_stage()
	await _r.to_studio()
	await _r.press("Edit")
	assert_str(_r.top()).is_equal("studio_editor")
	assert_str(_toast()).is_equal("core.ui.toast.studio_changed")


## 「해 보기」로 열면: 시작하지 않고 까닭과 고치기를 권한다. 「나중에」여도 카드는 만드는 중 · 주 행동 = 고치기로 남는다
func test_play_of_a_stage_that_no_longer_works_offers_fixing() -> void:
	await _r.open(self)
	var id: String = _outdated_stage()
	var list: StudioListScreen = await _r.to_studio()
	assert_array(_primary()).is_equal(["Play"])
	await _r.press("Play")
	assert_str(_r.flow()).is_equal("studio")
	assert_str(_r.top()).is_equal("confirm")
	assert_str((_r.node("Title") as Label).text).is_equal("core.dialog.studio_changed.title")
	assert_str(list.get_card(id).get_state_key()).is_equal("core.studio.sub.draft")
	await _r.press("Cancel")
	assert_array(_primary()).is_equal(["Edit"])
	assert_object(_r.focus()).is_not_null()
	await _r.press("Edit")
	assert_str(_r.top()).is_equal("studio_editor")
	assert_str(_r.studio().current.studio_id).is_equal(id)


# ------------------------------------------------------------------------------------------------ 들어오는 길

## Route args {studio_id, open: editor} = 열고 곧바로 고치기 화면. 닫으면 그 카드가 골라진 목록
func test_open_editor_argument() -> void:
	await _r.open(self)
	var a: String = _r.add_stage(A)
	_r.add_stage(B)
	_r.services().game.open_studio({"studio_id": a, "open": &"editor"})
	await _r.sh.idle(3)
	assert_array(Array(_r.ui().get_stack_ids())).is_equal(["studio", "studio_editor"])
	assert_str(_r.studio().current.studio_id).is_equal(a)
	_r.ui().pop()
	await _r.sh.frames(2)
	assert_str(_r.list().get_selected_id()).is_equal(a)
	assert_int(_r.list().get_card_ids().size()).is_equal(2)


func test_open_editor_argument_with_a_missing_stage_stays_on_the_list() -> void:
	await _r.open(self)
	_r.add_stage(A)
	_r.services().game.open_studio({"studio_id": "st_deadbeef", "open": &"editor"})
	await _r.sh.idle(3)
	assert_str(_r.top()).is_equal("studio")
	assert_int(_r.list().get_card_ids().size()).is_equal(1)
	assert_str(_toast()).is_equal("core.ui.toast.studio_unreadable")
	_r.sh.mem_log.clear()


func test_back_goes_to_the_world_map() -> void:
	await _r.open(self)
	await _r.to_studio()
	await _r.press("Back")
	await _r.sh.idle()
	assert_str(_r.flow()).is_equal("world_map")


# ------------------------------------------------------------------------------------------------ 그림

## 그리지 않는 실행에서는 3D를 만들지 않고 작은 지도를 보인다. 그리는 실행(대역: 그린 틀 수 · 꺼낸 그림)에서는 한 번에 하나씩 만들고, 다 되면 장면을 버리고, 기억해 둔다
func test_pictures_one_at_a_time_then_cached() -> void:
	await _r.open(self)
	var ids: Array = [_r.add_stage(A), _r.add_stage(B), _r.add_stage()]
	ids.reverse()
	var list: StudioListScreen = await _r.to_studio()
	await _r.sh.frames(3)
	var th: StudioThumbnails = list.get_thumbnails()
	assert_bool(th.is_busy() or th.has_scene()).is_false()
	assert_bool(list.get_card(ids[0]).get_picture().has_picture()).is_false()
	var made: Array = []
	th.picture_ready.connect(func(id: String, _t: Texture2D) -> void: made.append(id))
	th.frames_drawn_source = func() -> int: return Engine.get_process_frames()
	th.grab_source = func() -> Image: return Image.create_empty(48, 26, false, Image.FORMAT_RGBA8)
	th.request(_r.studio().list_entries())
	await _r.sh.frames(2)
	assert_int(made.size()).is_less_equal(1)
	assert_bool(th.has_scene()).is_true()
	await _r.sh.frames(8)
	assert_array(made).is_equal(ids)                                               # 새것부터
	assert_bool(th.is_busy() or th.has_scene()).is_false()
	assert_bool(list.get_card(ids[2]).get_picture().has_picture()).is_true()
	# 나갔다 들어와도 다시 만들지 않는다 — 고친 것만
	_r.services().game.open_world_map()
	await _r.sh.idle()
	_r.studio().open(ids[2])
	_r.clock.advance(5000)
	_r.studio().touch()
	_r.studio().flush()
	list = await _r.to_studio()
	assert_bool(list.get_card(ids[0]).get_picture().has_picture()).is_true()
	assert_bool(list.get_card(ids[2]).get_picture().has_picture()).is_false()


## 그림이 남았는데 떠나도 오류 · 누수가 없다(고아 노드는 GdUnit이 센다)
func test_leaving_while_pictures_are_pending() -> void:
	await _r.open(self)
	for i: int in range(4):
		_r.add_stage(A)
	var list: StudioListScreen = await _r.to_studio()
	var th: StudioThumbnails = list.get_thumbnails()
	th.frames_drawn_source = func() -> int: return Engine.get_process_frames()
	th.grab_source = func() -> Image: return Image.create_empty(48, 26, false, Image.FORMAT_RGBA8)
	th.request(_r.studio().list_entries())
	await _r.sh.frames(1)
	assert_bool(th.is_busy() and th.has_scene()).is_true()
	var scene: WeakRef = weakref(th.get_child(0))
	list.handle_back()
	await _r.sh.idle(4)
	assert_bool(is_instance_valid(list)).is_false()
	assert_object(scene.get_ref()).is_null()
	assert_array(_r.sh.mem_log.unconsumed_errors()).is_empty()
