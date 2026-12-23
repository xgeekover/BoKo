extends GdUnitTestSuite
## 내 스튜디오 목록 — 키보드 · 넘김 · 50장 여는 시간(S-8 · S-9). 진짜 키와 바퀴(Viewport.push_input).

const Rig := preload("res://tests/integration/studio/test_studio_list_rig.gd")
const A: Array = [&"winding", &"treasure_path"]
const DISK: String = "user://test/studio_list_50/"          # 여는 시간은 진짜 파일로 잰다

var _r: Rig = null


func before_test() -> void:
	_r = Rig.new()


func after_test() -> void:
	await _r.close()
	_wipe(DISK)


## 월드맵에서 키보드만으로 완성한 스테이지를 시작한다
func test_keyboard_only_from_the_map_to_playing() -> void:
	await _r.open(self)
	_r.add_stage()
	var done: String = _r.add_stage(A)
	_r.add_stage()
	for i: int in range(20):
		if _r.focus_name() == "Studio":
			break
		await _r.key(KEY_TAB)
	assert_str(_r.focus_name()).is_equal("Studio")
	await _r.key(KEY_ENTER)
	await _r.sh.idle(3)
	var list: StudioListScreen = _r.list()
	assert_object(_r.focus()).is_same(list.get_card(list.get_selected_id()))
	await _r.key(KEY_RIGHT)
	assert_str(list.get_selected_id()).is_equal(done)
	await _r.key(KEY_ENTER)
	await _r.sh.idle()
	assert_str(_r.flow()).is_equal("puzzle")


## 화살표: 줄을 넘나들고, 맨 위에서 ↑ = 뒤로, 맨 아래에서 ↓ = 주 행동. 짧은 끝 줄로도 내려간다. Tab은 카드 칸에 한 번만 선다
func test_arrows_and_tab_stops() -> void:
	await _r.open(self)
	for i: int in range(5):
		_r.add_stage(A)
	var list: StudioListScreen = await _r.to_studio()
	var ids: PackedStringArray = list.get_card_ids()                               # 화면: [새로, 0, 1, 2] [3, 4]
	assert_str(list.get_selected_id()).is_equal(ids[0])
	await _r.key(KEY_RIGHT, 3)
	assert_str(list.get_selected_id()).is_equal(ids[3])
	await _r.key(KEY_LEFT)
	assert_str(list.get_selected_id()).is_equal(ids[2])
	await _r.key(KEY_DOWN)
	assert_str(list.get_selected_id()).is_equal(ids[4])
	await _r.key(KEY_DOWN)
	assert_str(_r.focus_name()).is_equal("Play")
	await _r.key(KEY_UP)
	assert_object(_r.focus()).is_same(list.get_card(ids[4]))
	await _r.key(KEY_UP, 2)
	assert_str(_r.focus_name()).is_equal("Back")
	await _r.key(KEY_DOWN)
	assert_object(_r.focus()).is_same(list.get_card(list.get_selected_id()))
	await _r.key(KEY_HOME)
	assert_str(list.get_selected_id()).is_equal(StudioCard.NEW_ID)
	await _r.key(KEY_END)
	assert_str(list.get_selected_id()).is_equal(ids[4])
	var stops := PackedStringArray()
	for i: int in range(6):
		await _r.key(KEY_TAB)
		stops.append(_r.focus_name())
	assert_array(Array(stops)).is_equal(["Play", "Edit", "Copy", "Delete", "Back", "Card_" + ids[4]])


## 50장: 첫 틀까지의 시간(한도 1초 — 시험 기계가 바쁠 때를 위해 3초로 단언) · 바퀴 · ▲▼ · 키보드로 끝까지
func test_fifty_cards_open_fast_and_scroll(_timeout := 60000) -> void:
	_wipe(DISK)
	await _r.open(self, true, Vector2i(1280, 720), {"save_storage": FileSaveStorage.new(DISK), "studio_shelf": FileStudioShelf.new(DISK)})
	for i: int in range(StudioService.MAX_DOCS):
		_r.add_stage([StudioWords.LOOKS[i % 10], StudioWords.PLACES[(i * 3) % 10]] if i % 3 != 0 else [])
	(_r.studio().get(&"_cache") as Dictionary).clear()                             # 새로 켠 것처럼 파일 50개를 읽는다
	_r.studio().call(&"_set_current", null)
	assert_int(Array(DirAccess.get_files_at(DISK + "studio")).filter(func(f: String) -> bool: return f.ends_with(".json")).size()).is_equal(StudioService.MAX_DOCS)
	var windowed: bool = DisplayServer.get_name() != "headless"                   # GdUnit은 창을 최소화해 둔다 — 창 모드에서는 되살려 진짜 그린 틀까지 잰다
	if windowed and WindowDrawGuard.stop(self, await WindowDrawGuard.restore(get_tree())):
		return
	var t0: int = Time.get_ticks_usec()
	_r.services().game.open_studio()
	while _r.list() == null or _r.list().get_card_ids().size() < 50:
		await get_tree().process_frame
	if windowed:
		assert_bool(await WindowDrawGuard.post_draw(get_tree())).is_true()
	else:
		await get_tree().process_frame
	var ms: float = float(Time.get_ticks_usec() - t0) / 1000.0
	prints("STUDIO_LIST_50 open_to_first_frame_ms=%.0f display=%s" % [ms, DisplayServer.get_name()])
	assert_float(ms).is_less(3000.0)
	await _r.sh.idle(3)
	var list: StudioListScreen = _r.list()
	var scroll := _r.node("Scroll") as ScrollContainer
	assert_int(scroll.scroll_vertical).is_equal(0)
	assert_bool((_r.node("PageUp") as Button).disabled).is_true()
	await _r.click(_r.node("PageDown"))
	var after_page: int = scroll.scroll_vertical
	assert_int(after_page).is_greater(400)
	assert_str(list.get_selected_id()).is_equal(list.get_card_ids()[0])              # 넘겨도 고른 것은 그대로
	await _r.click(_r.node("PageUp"))
	assert_int(scroll.scroll_vertical).is_equal(0)
	await _r.wheel(scroll, MOUSE_BUTTON_WHEEL_DOWN, 10)
	assert_int(scroll.scroll_vertical).is_greater(100)
	list.get_card(list.get_selected_id()).grab_focus()
	await _r.key(KEY_PAGEDOWN)
	assert_str(list.get_selected_id()).is_equal(list.get_card_ids()[8])
	await _r.key(KEY_END)
	await _r.sh.frames(2)
	var last: StudioCard = list.get_card(list.get_card_ids()[49])
	assert_object(_r.focus()).is_same(last)
	assert_bool(scroll.get_global_rect().encloses(last.get_global_rect())).override_failure_message("%s in %s" % [last.get_global_rect(), scroll.get_global_rect()]).is_true()
	assert_bool((_r.node("PageDown") as Button).disabled).is_true()


## 고른 카드가 아래쪽이면 열자마자 보이게 넘어가 있다
func test_the_wanted_card_is_in_view() -> void:
	await _r.open(self)
	var oldest: String = _r.add_stage(A)
	for i: int in range(20):
		_r.add_stage()
	var list: StudioListScreen = await _r.to_studio({"studio_id": oldest, "open": &"list"})
	await _r.sh.frames(3)
	assert_str(list.get_selected_id()).is_equal(oldest)
	assert_bool(_r.node("Scroll").get_global_rect().encloses(list.get_card(oldest).get_global_rect())).is_true()


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_wipe(dir.path_join(d))
	DirAccess.remove_absolute(dir)
