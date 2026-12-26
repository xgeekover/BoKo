extends GdUnitTestSuite
## 새 버전 파일 다루기(ADR-0033) — 진짜 파일로(user://test/update/). 반쯤 바뀐 게임이 남지 않는 것이 핵심이다.

const ROOT: String = "user://test/update/files/"
const STAGE: String = ROOT + "stage"
const GAME: String = ROOT + "game"
const ZIP: String = ROOT + "p.zip"
const NOTE: String = ROOT + "last.json"
const LOCK: String = ROOT + "boko.lock"


func before_test() -> void:
	UpdateFiles.remove_tree(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT)


func after_test() -> void:
	UpdateFiles.remove_tree(ROOT)


func _put(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _text_of(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else "<none>"


func _zip(entries: Dictionary) -> String:
	var z := ZIPPacker.new()
	assert_int(z.open(ZIP)).is_equal(OK)
	for n: String in entries.keys():
		z.start_file(n)
		z.write_file(String(entries[n]).to_utf8_buffer())
		z.close_file()
	z.close()
	return FileAccess.get_sha256(ZIP)


func _old_game() -> void:
	_put(GAME + "/BoKo.exe", "old exe")
	_put(GAME + "/BoKo.pck", "old pck")
	_put(GAME + "/README_ko.txt", "old readme")
	_put(GAME + "/내 메모.txt", "아이의 파일")


func _new_game(at: String = STAGE) -> void:
	_put(at + "/BoKo.exe", "new exe")
	_put(at + "/BoKo.pck", "new pck")
	_put(at + "/README_ko.txt", "new readme")
	_put(at + "/licenses/a.txt", "license")


func test_a_package_is_unpacked_without_its_top_folder() -> void:
	var sha: String = _zip({"BoKo/BoKo.exe": "e", "BoKo/BoKo.pck": "p", "BoKo/licenses/a.txt": "l"})
	assert_str(String(UpdateFiles.unpack(ZIP, STAGE, sha))).is_empty()
	assert_array(Array(UpdateFiles.list_names(STAGE))).contains_exactly(["BoKo.pck", "BoKo.exe", "licenses/a.txt"])


func test_a_changed_package_is_never_unpacked() -> void:
	var sha: String = _zip({"BoKo/BoKo.exe": "e", "BoKo/BoKo.pck": "p"})
	assert_str(String(UpdateFiles.unpack(ZIP, STAGE, "0".repeat(64)))).is_equal("bad_file")
	assert_str(String(UpdateFiles.unpack(ZIP, STAGE, ""))).is_equal("bad_file")
	assert_str(String(UpdateFiles.unpack(ROOT + "none.zip", STAGE, sha))).is_equal("bad_file")
	assert_bool(DirAccess.dir_exists_absolute(STAGE)).is_false()


func test_a_package_without_the_game_or_with_paths_that_leave_is_refused() -> void:
	assert_str(String(UpdateFiles.unpack(ZIP, STAGE, _zip({"BoKo/BoKo.exe": "e"})))).is_equal("bad_file")
	assert_str(String(UpdateFiles.unpack(ZIP, STAGE, _zip({"BoKo/BoKo.exe": "e", "BoKo/BoKo.pck": "p", "BoKo/../../out.txt": "x"})))).is_equal("bad_file")
	assert_bool(FileAccess.file_exists("user://test/update/out.txt")).is_false()


func test_safe_names() -> void:
	for ok: String in ["a.txt", "a/b.txt", "licenses/font-Jua-OFL.txt"]:
		assert_bool(UpdateFiles.is_safe_name(ok)).override_failure_message(ok).is_true()
	for bad: String in ["", "/a", "../a", "a/../b", "a//b", "a\\b", "C:/a", "./a", "a.old", "a.new"]:
		assert_bool(UpdateFiles.is_safe_name(bad)).override_failure_message(bad).is_false()


func test_swap_puts_the_new_game_in_and_keeps_the_old_one_aside() -> void:
	_old_game()
	_new_game()
	var names: PackedStringArray = UpdateFiles.list_names(STAGE)
	assert_str(String(UpdateFiles.put_new(STAGE, GAME, names))).is_empty()
	assert_str(_text_of(GAME + "/BoKo.pck")).is_equal("old pck")                     # 여기까지는 옛 게임 그대로
	assert_str(String(UpdateFiles.swap(GAME, names))).is_empty()
	assert_str(_text_of(GAME + "/BoKo.exe")).is_equal("new exe")
	assert_str(_text_of(GAME + "/BoKo.pck")).is_equal("new pck")
	assert_str(_text_of(GAME + "/licenses/a.txt")).is_equal("license")
	assert_str(_text_of(GAME + "/BoKo.exe.old")).is_equal("old exe")
	assert_str(_text_of(GAME + "/내 메모.txt")).is_equal("아이의 파일")
	UpdateFiles.drop(GAME, names, UpdateFiles.OLD)
	assert_str(_text_of(GAME + "/BoKo.exe.old")).is_equal("<none>")
	assert_str(_text_of(GAME + "/BoKo.exe")).is_equal("new exe")


## 도중에 하나라도 안 되면 바꾼 것을 모두 되돌린다
func test_a_broken_swap_is_undone() -> void:
	_old_game()
	_new_game()
	var names: PackedStringArray = UpdateFiles.list_names(STAGE)
	UpdateFiles.put_new(STAGE, GAME, names)
	DirAccess.remove_absolute(GAME + "/README_ko.txt.new")                       # 셋째 파일에서 막힌다
	assert_str(String(UpdateFiles.swap(GAME, names))).is_equal("swap_failed")
	assert_str(_text_of(GAME + "/BoKo.exe")).is_equal("old exe")
	assert_str(_text_of(GAME + "/BoKo.pck")).is_equal("old pck")
	assert_str(_text_of(GAME + "/README_ko.txt")).is_equal("old readme")
	assert_str(_text_of(GAME + "/BoKo.exe.old")).is_equal("<none>")


## 되돌리기까지 막히면(백신이 붙듦) 남은 이름을 알고, 풀리면 끝까지 되돌린다
func test_a_blocked_undo_can_be_finished_later() -> void:
	_put(GAME + "/BoKo.pck", "new pck")                                            # pck · exe를 바꾼 뒤에 멈춘 모습(새 파일 하나도 더해졌다)
	_put(GAME + "/BoKo.pck.old", "old pck")
	_put(GAME + "/BoKo.exe.old", "old exe")
	_put(GAME + "/licenses/a.txt", "license")
	DirAccess.make_dir_recursive_absolute(GAME + "/BoKo.pck.new/x")               # 이름을 바꿀 수 없게
	var left: Array[String] = ["BoKo.pck", "BoKo.exe", "licenses/a.txt"]
	assert_bool(UpdateFiles.put_back(GAME, left)).is_false()
	assert_array(left).is_equal(["BoKo.pck"])
	assert_str(_text_of(GAME + "/BoKo.exe")).is_equal("old exe")
	assert_str(_text_of(GAME + "/BoKo.pck.old")).override_failure_message("the only old copy must stay").is_equal("old pck")
	DirAccess.remove_absolute(GAME + "/BoKo.pck.new/x")
	DirAccess.remove_absolute(GAME + "/BoKo.pck.new")
	assert_bool(UpdateFiles.put_back(GAME, left)).is_true()
	assert_str(_text_of(GAME + "/BoKo.pck")).is_equal("old pck")
	assert_str(_text_of(GAME + "/licenses/a.txt")).is_equal("<none>")


func test_drop_never_removes_the_game_itself() -> void:
	_old_game()
	UpdateFiles.drop(GAME, PackedStringArray(["BoKo.exe", "BoKo.pck"]), "")
	assert_str(_text_of(GAME + "/BoKo.exe")).is_equal("old exe")
	DirAccess.rename_absolute(GAME + "/BoKo.pck", GAME + "/BoKo.pck.old")         # 하나뿐인 원본이면 지우지 않고 제자리로
	UpdateFiles.drop(GAME, PackedStringArray(["BoKo.exe", "BoKo.pck"]), UpdateFiles.OLD)
	assert_str(_text_of(GAME + "/BoKo.pck")).is_equal("old pck")


func test_remove_tree_only_touches_our_own_folder() -> void:
	for bad: String in ["", "user://", "user://saves", "user://update", "/tmp/update/x", "res://update/x", "user://update/../saves", "user://update/"]:
		assert_bool(UpdateFiles.remove_tree(bad)).override_failure_message(bad).is_false()
	assert_bool(UpdateFiles.remove_tree(ROOT + "never/made")).is_true()


# ------------------------------------------------------------------------------------------------ 바꾸기 일
func _job(wait_ms: int = 600, target: String = GAME) -> UpdateFinishJob:
	return UpdateFinishJob.new(PackedStringArray([UpdateLauncher.FINISH, UpdateLauncher.TARGET + target, UpdateLauncher.FROM + "0.5.9"]), STAGE, wait_ms, LOCK, NOTE)


func test_the_job_changes_the_game_and_writes_what_to_clean() -> void:
	_old_game()
	_new_game()
	assert_str(String(_job().run())).is_empty()
	assert_str(_text_of(GAME + "/BoKo.exe")).is_equal("new exe")
	var note: Dictionary = JSON.parse_string(_text_of(NOTE))
	assert_str(String(note["from"])).is_equal("0.5.9")
	assert_str(String(note["code"])).is_empty()
	assert_array(note["files"] as Array).contains(["BoKo.exe", "licenses/a.txt"])
	assert_bool(_text_of(NOTE).contains("/game")).override_failure_message("the note must not hold a path").is_false()


## 옛 게임이 꺼지지 않으면 기다리다 그만둔다 — 한 파일도 바뀌지 않고 임시 파일도 남지 않는다
func test_the_job_waits_for_the_old_game() -> void:
	_old_game()
	_new_game()
	_put(LOCK + "/" + InstanceLock.OWNER_FILE, _owner(int(Time.get_unix_time_from_system())))
	assert_str(String(_job().run())).is_equal("busy")
	assert_str(_text_of(GAME + "/BoKo.exe")).is_equal("old exe")
	assert_str(_text_of(GAME + "/BoKo.exe.new")).is_equal("<none>")
	_put(LOCK + "/" + InstanceLock.OWNER_FILE, _owner(int(Time.get_unix_time_from_system()) - 60))   # 주인이 죽었다(하트비트 끊김)
	assert_str(String(_job().run())).is_empty()


## 옛 게임이 꺼지며 잠금 폴더를 다 못 지웠다(백신이 붙듦) — 빈 폴더 때문에 기다리다 아무것도 켜지 않는 일이 없게
func test_an_empty_lock_folder_is_not_a_running_game() -> void:
	_old_game()
	_new_game()
	DirAccess.make_dir_recursive_absolute(LOCK)
	assert_bool(InstanceLock.is_alive_at(LOCK, 100)).is_false()
	assert_str(String(_job().run())).is_empty()
	assert_str(_text_of(GAME + "/BoKo.exe")).is_equal("new exe")
	assert_bool(InstanceLock.is_alive_at(ROOT + "no_such_folder", 100)).is_false()


static func _owner(refreshed_unix: int) -> String:
	return InstanceLock.owner_text("0123456789abcdef0123456789abcdef", 1, refreshed_unix, refreshed_unix)


func test_the_job_refuses_other_folders() -> void:
	_new_game()
	_put(ROOT + "photos/cat.jpg", "cat")
	assert_str(String(_job(0, ROOT + "photos").run())).is_equal("not_a_game_folder")
	assert_str(String(_job(0, STAGE).run())).is_equal("not_a_game_folder")
	assert_str(_text_of(ROOT + "photos/cat.jpg")).is_equal("cat")
	assert_bool(FileAccess.file_exists(ROOT + "photos/BoKo.exe.new")).is_false()


func test_only_the_finish_argument_starts_the_job() -> void:
	assert_bool(UpdateFinishJob.wanted(PackedStringArray([]))).is_false()
	assert_bool(UpdateFinishJob.wanted(PackedStringArray(["--finish-update"]))).is_false()
	assert_bool(UpdateFinishJob.wanted(PackedStringArray(["--updated"]))).is_false()
	assert_bool(UpdateFinishJob.wanted(PackedStringArray(["--finish-update", "--target=C:/games/BoKo"]))).is_true()


func test_the_launcher_opens_nothing_but_boko() -> void:
	_put(ROOT + "calc.exe", "x")
	assert_int(UpdateLauncher.start(ROOT + "calc.exe", PackedStringArray())).is_equal(ERR_FILE_NOT_FOUND)
	assert_int(UpdateLauncher.start(GAME + "/BoKo.exe", PackedStringArray())).is_equal(ERR_FILE_NOT_FOUND)
