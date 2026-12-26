class_name UpdateFiles
extends RefCounted
## 새 버전 파일 다루기(ADR-0033) — 상태 없는 함수만. 게임 파일이 반쯤 바뀐 채로 남지 않게 하는 것이 전부다:
##   ① unpack: 내려받은 zip의 sha256이 서명된 목록과 같을 때만 푼다.  ② put_new: 게임 폴더에 `<이름>.new`로 먼저 다 쓴다(느린 일 — 이때 끊겨도 옛 게임은 그대로).
##   ③ swap: 이름만 바꾼다(옛것 → `<이름>.old`, 새것 → `<이름>`). 하나라도 안 되면 바꾼 것을 모두 되돌린다. 되돌리기까지 막히면 &"half" — 남은 이름을
##      돌려주고 부른 쪽이 put_back을 다시 한다.  ④ 새 버전이 켜진 뒤 `.old`를 치운다(제 파일이 없으면 지우지 않고 제자리로).
## 윈도우: 열려 있는 파일은 이름을 바꿀 수 없다 → 옛 게임이 꺼질 때까지 swap = &"busy". 게임은 켜져 있는 동안 BoKo.pck를 열어 쥐고 있고
## (WebUpdateAdapter — 엔진은 읽을 때만 연다), 그래서 BoKo.pck부터 바꾼다.

const EXE: String = "BoKo.exe"
const PCK: String = "BoKo.pck"
const NEW: String = ".new"
const OLD: String = ".old"
const MAX_FILES: int = 200
const RENAME_TRIES: int = 5
const RENAME_WAIT_MS: int = 100         # 백신이 방금 쓴 파일을 잠깐 붙드는 동안


## &"" | &"bad_file" | &"no_space". 뒤 스레드에서 부른다
static func unpack(zip_path: String, stage_dir: String, sha256: String) -> StringName:
	if sha256.length() != 64 or FileAccess.get_sha256(zip_path) != sha256:
		return &"bad_file"
	if not remove_tree(stage_dir) or DirAccess.make_dir_recursive_absolute(stage_dir) != OK:
		return &"no_space"
	var zip := ZIPReader.new()
	if zip.open(zip_path) != OK:
		return &"bad_file"
	var code: StringName = _unpack_all(zip, stage_dir)
	zip.close()
	if code == &"" and not has_game(stage_dir):
		code = &"bad_file"
	return code


static func _unpack_all(zip: ZIPReader, stage_dir: String) -> StringName:
	var names: PackedStringArray = zip.get_files()
	var top: String = ""
	for n: String in names:                       # 꾸러미 안의 게임 폴더(`BoKo/`)
		if n == EXE or n.ends_with("/" + EXE):
			top = n.trim_suffix(EXE)
	if names.size() > MAX_FILES:
		return &"bad_file"
	for n: String in names:
		if n.ends_with("/") or not n.begins_with(top):
			continue
		var rel: String = n.substr(top.length())
		if not is_safe_name(rel):
			return &"bad_file"
		var to: String = stage_dir.path_join(rel)
		if DirAccess.make_dir_recursive_absolute(to.get_base_dir()) != OK:
			return &"no_space"
		var bytes: PackedByteArray = zip.read_file(n)
		var f: FileAccess = FileAccess.open(to, FileAccess.WRITE)
		if f == null or not f.store_buffer(bytes):
			return &"no_space"
		f.close()
		if size_of(to) != bytes.size():
			return &"no_space"
	return &""


## 폴더 밖으로 나가지 않는 상대 이름만(`a/b.txt`). 드라이브 글자 · `..` · 역슬래시 · 우리가 쓰는 꼬리(.new · .old)는 안 된다
static func is_safe_name(rel: String) -> bool:
	if rel == "" or rel.length() > 200 or rel.begins_with("/") or rel.contains("\\") or rel.contains(":") or rel.ends_with(NEW) or rel.ends_with(OLD):
		return false
	for part: String in rel.split("/"):
		if part == "" or part == "." or part == "..":
			return false
	return true


static func has_game(dir: String) -> bool:
	return size_of(dir.path_join(EXE)) > 0 and size_of(dir.path_join(PCK)) > 0


## 폴더 안의 파일(상대 이름, 하위 폴더 포함 — 링크는 따라가지 않는다). BoKo.pck · BoKo.exe가 맨 앞
static func list_names(dir: String) -> PackedStringArray:
	var rest := PackedStringArray()
	_collect(dir, "", rest)
	rest.sort()
	var out := PackedStringArray()
	for first: String in [PCK, EXE]:
		if rest.has(first):
			out.append(first)
	for n: String in rest:
		if not out.has(n):
			out.append(n)
	return out


static func _collect(dir: String, rel: String, out: PackedStringArray) -> void:
	var d: DirAccess = DirAccess.open(dir.path_join(rel))
	if d == null:
		return
	for n: String in d.get_files():
		out.append(rel.path_join(n))
	for n: String in d.get_directories():
		if not d.is_link(n):
			_collect(dir, rel.path_join(n), out)


## 새 파일을 모두 `<이름>.new`로 쓴다. &"" | &"copy_failed"(쓴 것은 지운다)
static func put_new(stage_dir: String, target_dir: String, names: PackedStringArray) -> StringName:
	for n: String in names:
		var from: String = stage_dir.path_join(n)
		var to: String = target_dir.path_join(n) + NEW
		if not is_safe_name(n) or DirAccess.make_dir_recursive_absolute(to.get_base_dir()) != OK or DirAccess.copy_absolute(from, to) != OK \
				or FileAccess.get_sha256(from) != FileAccess.get_sha256(to):
			drop(target_dir, names, NEW)
			return &"copy_failed"
	return &""


## 이름 바꾸기. &"" | &"busy"(옛 게임이 아직 파일을 붙들고 있다 — 조금 뒤 다시) | &"swap_failed" — 여기까지는 됐거나, 아니면 처음 그대로다.
## &"half" = 되돌리기도 막혔다: left에 아직 제자리가 아닌 이름(put_back을 다시 부른다. `.new` · `.old`를 지우면 안 된다)
static func swap(target_dir: String, names: PackedStringArray, left: Array[String] = []) -> StringName:
	var moved := PackedStringArray()
	var placed := PackedStringArray()
	var code: StringName = &""
	for n: String in names:
		var at: String = target_dir.path_join(n)
		if FileAccess.file_exists(at):
			if FileAccess.file_exists(at + OLD):
				DirAccess.remove_absolute(at + OLD)
			if moved.is_empty():
				if DirAccess.rename_absolute(at, at + OLD) != OK:    # 첫 파일 = 옛 게임이 꺼졌나(부른 쪽이 기다렸다 다시)
					code = &"busy"
					break
			elif not _rename(at, at + OLD):
				code = &"swap_failed"
				break
			moved.append(n)
		if not _rename(at + NEW, at):
			code = &"swap_failed"
			break
		placed.append(n)
	if code == &"":
		return code
	left.clear()
	for n: String in names:
		if placed.has(n) or moved.has(n):
			left.append(n)
	return code if put_back(target_dir, left) else &"half"


## 바꾸다 만 이름들(left)을 처음대로: 새것은 `.new`로, 옛것은 제자리로. 된 이름은 left에서 뺀다. true = 모두 처음 그대로
static func put_back(target_dir: String, left: Array[String]) -> bool:
	for i: int in range(left.size() - 1, -1, -1):
		var at: String = target_dir.path_join(left[i])
		var ok: bool = not FileAccess.file_exists(at) or _rename(at, at + NEW)
		if ok and FileAccess.file_exists(at + OLD):
			ok = _rename(at + OLD, at)
		if ok:
			left.remove_at(i)
	return left.is_empty()


static func _rename(from: String, to: String) -> bool:
	for i: int in range(RENAME_TRIES):
		if DirAccess.rename_absolute(from, to) == OK:
			return true
		OS.delay_msec(RENAME_WAIT_MS)
	return false


## `<이름><꼬리>`들을 지운다(꼬리 = NEW · OLD뿐 — 게임 파일 자신은 지울 수 없다). `.old`인데 제 파일이 없으면 그것이 하나뿐인 원본이다 — 제자리로 돌린다
static func drop(target_dir: String, names: PackedStringArray, tail: String) -> void:
	if tail != NEW and tail != OLD:
		return
	for n: String in names:
		var at: String = target_dir.path_join(n) + tail
		if not is_safe_name(n) or not FileAccess.file_exists(at):
			continue
		if tail == OLD and not FileAccess.file_exists(target_dir.path_join(n)):
			_rename(at, target_dir.path_join(n))
		else:
			DirAccess.remove_absolute(at)


## 우리가 만든 임시 폴더만 지운다: `user://` 아래, 이름이 update인 폴더의 안. 링크는 링크만 지운다. 없으면 true
static func remove_tree(dir: String) -> bool:
	if not dir.begins_with("user://") or not dir.trim_suffix("/").contains("/update/") or dir.contains(".."):
		return false
	if not DirAccess.dir_exists_absolute(dir):
		return true
	return _remove_all(dir.trim_suffix("/"))


static func _remove_all(dir: String) -> bool:
	var d: DirAccess = DirAccess.open(dir)
	if d == null:
		return false
	d.include_hidden = true
	var ok: bool = true
	for n: String in d.get_files():
		ok = d.remove(n) == OK and ok
	for n: String in d.get_directories():
		if d.is_link(n):
			ok = d.remove(n) == OK and ok
		else:
			ok = _remove_all(dir.path_join(n)) and ok
	return DirAccess.remove_absolute(dir) == OK and ok


static func size_of(path: String) -> int:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return -1
	var n: int = f.get_length()
	f.close()
	return n
