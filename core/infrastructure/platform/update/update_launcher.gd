class_name UpdateLauncher
extends RefCounted
## 다른 BoKo를 켜는 **유일한 곳**(ADR-0033 — R-12 `OS.create_process` 예외 한 줄). 켜는 것은 둘뿐이다: 풀어 둔 새 게임(바꾸기 일) · 게임 폴더의 BoKo.exe.
## 인수는 모두 `--` 뒤에 둔다(엔진이 아니라 우리가 읽는다). 창 없이 도는 시험이면 켜는 것도 창 없이.

const FINISH: String = "--finish-update"
const TARGET: String = "--target="
const FROM: String = "--from="
const UPDATED: String = "--updated"
const FAILED: String = "--update-failed"


static func start(exe: String, args: PackedStringArray) -> Error:
	if exe.get_file() != UpdateFiles.EXE or not FileAccess.file_exists(exe):
		return ERR_FILE_NOT_FOUND
	var all := PackedStringArray()
	if DisplayServer.get_name() == "headless":
		all.append("--headless")
	all.append("--")
	all.append_array(args)
	return OK if OS.create_process(ProjectSettings.globalize_path(exe), all) > 0 else ERR_CANT_FORK


## `--target=…` 꼴의 값. 없으면 ""
static func value_of(args: PackedStringArray, key: String) -> String:
	for a: String in args:
		if a.begins_with(key):
			return a.substr(key.length())
	return ""
