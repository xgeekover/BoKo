class_name FileStudioShelf
extends StudioShelfPort
## StudioShelfPort 실구현 — `<save_root>/studio/`(ADR-0029). 이름은 StudioDoc.is_id만 받으므로 경로 조각이 될 수 없다.

const TRASH_DIR: String = "trash/"
const TRASH_KEEP: int = 10
const TAILS: Array[String] = [".bak", ".tmp", ""]     # 원본은 맨 나중에 — 옮기다 멈춰도 원본이 있는 쪽이 온전하다
const ID_BYTES: int = 4                       # hex 8자(StudioDoc.ID_HEX)

var _save_root: String
var _root: String


func _init(save_root: String) -> void:
	_save_root = save_root if save_root.ends_with("/") else save_root + "/"
	set_profile(SaveFileNames.FIRST_PROFILE)


func set_profile(profile: StringName) -> void:
	if SaveFileNames.is_profile(profile):
		_root = _save_root + SaveFileNames.profile_dir(profile) + SaveFileNames.STUDIO_DIR


## 원본이 없어도 사본이 있으면 있는 것이다 — 이름을 바꾸는 사이에 꺼지면 `.bak`과 `.tmp`만 남는다(읽는 쪽이 되살린다)
func list_docs() -> PackedStringArray:
	return _ids_in(_root)


func make_id() -> String:
	var crypto := Crypto.new()
	var id: String = ""
	while id.is_empty() or _has_any(_path(id)) or _has_any(_trash_path(id)):
		id = StudioDoc.ID_PREFIX + crypto.generate_random_bytes(ID_BYTES).hex_encode()
	return id


## 사본까지 함께 옮긴다 — 원본이 깨지고 사본만 성한 것을 지웠다 되살려도 읽을 수 있어야 한다
func discard(doc: StringName) -> Error:
	var id: String = String(doc)
	if not StudioDoc.is_id(id):
		return ERR_INVALID_PARAMETER
	if not _has_any(_path(id)):
		return ERR_FILE_NOT_FOUND
	var made: Error = DirAccess.make_dir_recursive_absolute(_root + TRASH_DIR)
	if made != OK:
		return made
	var err: Error = _move_all(_path(id), _trash_path(id))
	if err == OK:
		_prune(id)
	return err


func restore(doc: StringName) -> Error:
	var id: String = String(doc)
	if not StudioDoc.is_id(id):
		return ERR_INVALID_PARAMETER
	if not _has_any(_trash_path(id)):
		return ERR_FILE_NOT_FOUND
	if _has_any(_path(id)):
		return ERR_ALREADY_EXISTS
	return _move_all(_trash_path(id), _path(id))


func _move_all(from: String, to: String) -> Error:
	_remove_all(to)
	for tail: String in TAILS:
		if FileAccess.file_exists(from + tail):
			var err: Error = DirAccess.rename_absolute(from + tail, to + tail)
			if err != OK:
				return err
	return OK


func _remove_all(path: String) -> void:
	for tail: String in TAILS:
		if FileAccess.file_exists(path + tail):
			DirAccess.remove_absolute(path + tail)


func _has_any(path: String) -> bool:
	return TAILS.any(func(tail: String) -> bool: return FileAccess.file_exists(path + tail))


static func _ids_in(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	if not DirAccess.dir_exists_absolute(dir):
		return out
	for f: String in DirAccess.get_files_at(dir):
		for tail: String in TAILS:
			var id: String = f.trim_suffix(".json" + tail)
			if f.ends_with(".json" + tail) and StudioDoc.is_id(id) and not out.has(id):
				out.append(id)
	out.sort()
	return out


## 최근 TRASH_KEEP개만(고친 시각 순). 방금 버린 것은 언제나 남긴다
func _prune(just: String) -> void:
	var olds: Array[Array] = []
	for id: String in _ids_in(_root + TRASH_DIR):
		if id != just:
			olds.append([maxi(FileAccess.get_modified_time(_trash_path(id)), FileAccess.get_modified_time(_trash_path(id) + ".bak")), id])
	olds.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for i: int in range(TRASH_KEEP - 1, olds.size()):
		_remove_all(_trash_path(String(olds[i][1])))


func _path(id: String) -> String:
	return _root + id + ".json"


func _trash_path(id: String) -> String:
	return _root + TRASH_DIR + id + ".json"
