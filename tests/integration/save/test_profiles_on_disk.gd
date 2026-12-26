extends GdUnitTestSuite
## 놀이 친구의 진짜 파일(0.6.0 — ADR-0031): 0.5까지의 자리가 그대로인가 · 둘째 친구가 자기 폴더에만 쓰는가 · 빼면 옮겨지기만 하는가 · 오래된 것만 치우는가.
## **실물**: FileSaveStorage · FileStudioShelf · 진짜 폴더(user://test/profiles_disk/). **대역** 없음.

const ROOT: String = "user://test/profiles_disk/"

var _st: FileSaveStorage = null


func before_test() -> void:
	_wipe(ROOT)
	_st = FileSaveStorage.new(ROOT, func(_ms: int) -> void: pass)


func after_test() -> void:
	_wipe(ROOT)


static func _wipe(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	for d: String in DirAccess.get_directories_at(dir_path):
		_wipe(dir_path.path_join(d))
	for f: String in DirAccess.get_files_at(dir_path):
		DirAccess.remove_absolute(dir_path.path_join(f))
	DirAccess.remove_absolute(dir_path)


func _tree(dir_path: String = ROOT, base: String = "") -> Array[String]:
	var out: Array[String] = []
	for d: String in DirAccess.get_directories_at(dir_path):
		out.append_array(_tree(dir_path.path_join(d), base + d + "/"))
	for f: String in DirAccess.get_files_at(dir_path):
		out.append(base + f)
	out.sort()
	return out


func _write(doc: StringName, text: String) -> void:
	assert_int(_st.write_text_atomic(doc, text, _st.get_fingerprint(doc))).is_equal(OK)


func test_the_first_friend_keeps_the_place_of_version_0_5() -> void:
	_write(&"slot_1", "one")
	_write(&"slot_1", "two")
	assert_int(_st.write_text_atomic(&"settings", "s", SaveStoragePort.FP_UNCHECKED)).is_equal(OK)
	assert_array(_tree()).is_equal(["saves/slot_1.json", "saves/slot_1.json.bak", "settings.json"])
	assert_array(_st.list_profiles()).is_equal([&"p1"])


func test_the_second_friend_writes_only_in_its_own_folder() -> void:
	_write(&"slot_1", "one")
	_st.set_profile(&"p2")
	assert_str(String(_st.read_text(&"slot_1").status)).is_equal("not_found")
	assert_str(_st.get_fingerprint(&"slot_1")).is_equal(SaveStoragePort.FP_ABSENT)
	_write(&"slot_1", "uno")
	_write(&"st_0000000a", "board")
	assert_int(_st.write_text_atomic(&"profile_settings", "mine", SaveStoragePort.FP_UNCHECKED)).is_equal(OK)
	assert_int(_st.write_text_atomic(&"settings", "computer", SaveStoragePort.FP_UNCHECKED)).is_equal(OK)
	assert_int(_st.preserve_copy(&"slot_1", SaveStoragePort.Copy.PRIMARY, "reset-5")).is_equal(OK)
	assert_int(_st.write_aside(&"slot_1", "conflict-7", "c")).is_equal(OK)
	assert_array(_tree()).is_equal(["profiles/p2/saves/slot_1.conflict-7.json", "profiles/p2/saves/slot_1.json", "profiles/p2/saves/slot_1.reset-5.json",
			"profiles/p2/settings.json", "profiles/p2/studio/st_0000000a.json", "saves/slot_1.json", "settings.json"])
	assert_str(_st.read_text_of(&"p1", &"slot_1").text).is_equal("one")
	assert_str(String(_st.get_profile())).is_equal("p2")
	assert_array(_st.list_profiles()).is_equal([&"p1", &"p2"])
	_st.set_profile(&"../../evil")                                               # 모르는 이름은 아무 자리도 가리키지 않는다
	assert_str(String(_st.get_profile())).is_equal("p2")
	assert_str(String(_st.read_text_of(&"../p1", &"slot_1").status)).is_equal("io_error")


func test_the_studio_shelf_moves_with_the_friend() -> void:
	var shelf := FileStudioShelf.new(ROOT)
	_write(&"st_0000000a", "a")
	_st.set_profile(&"p3")
	shelf.set_profile(&"p3")
	assert_array(Array(shelf.list_docs())).is_empty()
	_write(&"st_0000000b", "b")
	assert_array(Array(shelf.list_docs())).is_equal(["st_0000000b"])
	assert_int(shelf.discard(&"st_0000000b")).is_equal(OK)
	assert_array(_tree()).contains(["profiles/p3/studio/trash/st_0000000b.json", "studio/st_0000000a.json"])
	assert_int(shelf.restore(&"st_0000000b")).is_equal(OK)
	shelf.set_profile(&"p1")
	assert_array(Array(shelf.list_docs())).is_equal(["st_0000000a"])


func test_removing_moves_and_only_the_oldest_are_cleared() -> void:
	_write(&"slot_1", "root")
	_write(&"st_0000000a", "a")
	assert_int(_st.write_text_atomic(&"settings", "s", SaveStoragePort.FP_UNCHECKED)).is_equal(OK)
	assert_int(_st.retire_profile(&"p1", 1)).is_equal(ERR_BUSY)
	for t: int in [10, 20, 30, 40]:
		_st.set_profile(&"p2")
		_write(&"slot_1", "two-%d" % t)
		_st.set_profile(&"p1")
		assert_int(_st.retire_profile(&"p2", t)).is_equal(OK)
	assert_array(Array(DirAccess.get_directories_at(ROOT + "profiles"))).contains_exactly_in_any_order(["removed_p2_20", "removed_p2_30", "removed_p2_40"])
	assert_str(FileAccess.get_file_as_string(ROOT + "profiles/removed_p2_40/saves/slot_1.json")).is_equal("two-40")
	_st.set_profile(&"p2")
	_write(&"slot_1", "now")
	assert_int(_st.retire_profile(&"p1", 50)).is_equal(OK)
	assert_array(_st.list_profiles()).is_equal([&"p2"])
	assert_bool(FileAccess.file_exists(ROOT + "settings.json")).is_true()
	assert_str(FileAccess.get_file_as_string(ROOT + "profiles/removed_p1_50/saves/slot_1.json")).is_equal("root")
	assert_bool(FileAccess.file_exists(ROOT + "profiles/removed_p1_50/studio/st_0000000a.json")).is_true()
	assert_int(_st.retire_profile(&"p4", 60)).is_equal(ERR_FILE_NOT_FOUND)
	_st.set_profile(&"p3")
	_write(&"slot_1", "three")
	_st.set_profile(&"p2")
	assert_int(_st.retire_profile(&"p3", 5)).is_equal(OK)                           # 시계가 뒤로 가 있어도 방금 뺀 것은 남는다
	assert_str(FileAccess.get_file_as_string(ROOT + "profiles/removed_p3_5/saves/slot_1.json")).is_equal("three")


## 첫 친구를 빼다 막히면 스튜디오에서 만든 것도 제자리에 — "그대로예요"라고 말하기 때문이다
func test_a_blocked_removal_of_the_first_friend_changes_nothing() -> void:
	_write(&"slot_1", "root")
	_write(&"st_0000000a", "a")
	_st.set_profile(&"p2")
	_write(&"slot_1", "two")
	var before: Array[String] = _tree()
	_st.set_fault_injector(func(step: StringName) -> Error: return ERR_FILE_CANT_WRITE if step == &"retire_saves" else OK)
	assert_int(_st.retire_profile(&"p1", 50)).is_equal(ERR_FILE_CANT_WRITE)
	assert_array(_tree()).is_equal(before)
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "profiles/removed_p1_50")).is_false()
	_st.set_fault_injector(Callable())
	assert_int(_st.retire_profile(&"p1", 51)).is_equal(OK)
