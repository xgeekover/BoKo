extends GdUnitTestSuite
## FileStudioShelf — 실제 파일(user://test/studio_shelf/). 목록은 `st_<8 hex>.json`만, 버리기 · 되살리기 · 최근 10개, FileSaveStorage와 같은 자리.

const ROOT: String = "user://test/studio_shelf/"


func before_test() -> void:
	_wipe(ROOT)


func after_test() -> void:
	_wipe(ROOT)


func test_lists_only_studio_docs_written_by_the_storage() -> void:
	var shelf := FileStudioShelf.new(ROOT)
	assert_array(Array(shelf.list_docs())).is_empty()
	var storage := FileSaveStorage.new(ROOT)
	for id: String in ["st_0000000b", "st_0000000a"]:
		assert_int(storage.write_text_atomic(StringName(id), "{}", SaveStoragePort.FP_ABSENT)).is_equal(OK)
	assert_int(storage.write_text_atomic(&"slot_1", "{}", SaveStoragePort.FP_ABSENT)).is_equal(OK)
	for junk: String in ["notes.json", "st_XYZ.json", "st_0000000A.json", "st_0000000a.txt"]:
		_put(ROOT + "studio/" + junk)
	assert_array(Array(shelf.list_docs())).is_equal(["st_0000000a", "st_0000000b"])
	assert_bool(FileAccess.file_exists(ROOT + "saves/slot_1.json")).is_true()


func test_ids_are_new_and_valid() -> void:
	var shelf := FileStudioShelf.new(ROOT)
	var seen: Dictionary = {}
	for i: int in range(200):
		var id: String = shelf.make_id()
		assert_bool(StudioDoc.is_id(id)).is_true()
		seen[id] = true
	assert_int(seen.size()).is_equal(200)


func test_discard_restore_and_keep_ten() -> void:
	var shelf := FileStudioShelf.new(ROOT)
	var storage := FileSaveStorage.new(ROOT)
	var id: StringName = &"st_0000000a"
	storage.write_text_atomic(id, "1", SaveStoragePort.FP_ABSENT)
	storage.write_text_atomic(id, "2", storage.get_fingerprint(id))
	assert_bool(storage.exists(id, SaveStoragePort.Copy.BACKUP)).is_true()
	assert_int(shelf.discard(id)).is_equal(OK)
	assert_bool(storage.exists(id) or storage.exists(id, SaveStoragePort.Copy.BACKUP)).is_false()
	assert_int(shelf.discard(id)).is_equal(ERR_FILE_NOT_FOUND)
	assert_int(shelf.restore(id)).is_equal(OK)
	assert_str(storage.read_text(id).text).is_equal("2")
	for i: int in range(13):
		var x := StringName("st_%08x" % (100 + i))
		storage.write_text_atomic(x, "x", SaveStoragePort.FP_ABSENT)
		assert_int(shelf.discard(x)).is_equal(OK)
	assert_int(DirAccess.get_files_at(ROOT + "studio/trash/").size()).is_equal(FileStudioShelf.TRASH_KEEP)
	assert_int(shelf.restore(&"st_00000070")).is_equal(OK)                    # 마지막에 버린 것(100 + 12)


## 원본 없이 사본만 남은 것도 목록에 있고(이름을 바꾸는 사이에 꺼짐), 지우고 되살릴 때 사본이 함께 다닌다
func test_copies_count_and_travel_together() -> void:
	var shelf := FileStudioShelf.new(ROOT)
	var storage := FileSaveStorage.new(ROOT)
	var id: StringName = &"st_0000000a"
	for text: String in ["1", "2"]:
		storage.write_text_atomic(id, text, storage.get_fingerprint(id))
	storage.set_fault_injector(func(step: StringName) -> Error: return ERR_FILE_CANT_WRITE if step == FileSaveStorage.STEP_TEMP_TO_PRIMARY else OK)
	assert_int(storage.write_text_atomic(id, "3", storage.get_fingerprint(id))).is_equal(ERR_FILE_CANT_WRITE)
	assert_bool(storage.exists(id)).is_false()
	assert_array(Array(shelf.list_docs())).is_equal(["st_0000000a"])
	assert_int(shelf.discard(id)).is_equal(OK)
	assert_array(Array(shelf.list_docs())).is_empty()
	assert_int(shelf.restore(id)).is_equal(OK)
	assert_str(storage.read_text(id, SaveStoragePort.Copy.TEMP).text).is_equal("3")
	assert_str(storage.read_text(id, SaveStoragePort.Copy.BACKUP).text).is_equal("2")


## 이름이 경로가 될 수 없다
func test_bad_names_are_refused() -> void:
	var shelf := FileStudioShelf.new(ROOT)
	for bad: String in ["../slot_1", "slot_1", "st_", "st_0000000", "st_0000000g", "st_000000000", "st_../../aa", "ST_0000000a"]:
		assert_int(shelf.discard(StringName(bad))).is_equal(ERR_INVALID_PARAMETER)
		assert_int(shelf.restore(StringName(bad))).is_equal(ERR_INVALID_PARAMETER)


static func _put(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{}")
	f.close()


static func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_wipe(dir.path_join(d))
	DirAccess.remove_absolute(dir)
