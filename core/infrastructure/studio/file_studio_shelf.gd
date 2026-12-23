class_name FileStudioShelf
extends StudioShelfPort
## StudioShelfPort 실구현 — `<save_root>/studio/`(ADR-0029). 이름은 StudioDoc.is_id만 받으므로 경로 조각이 될 수 없다.

const TRASH_DIR: String = "trash/"
const TRASH_KEEP: int = 10
const ID_BYTES: int = 4                       # hex 8자(StudioDoc.ID_HEX)

var _root: String


func _init(save_root: String) -> void:
	_root = (save_root if save_root.ends_with("/") else save_root + "/") + SaveFileNames.STUDIO_DIR


func list_docs() -> PackedStringArray:
	var out := PackedStringArray()
	if not DirAccess.dir_exists_absolute(_root):
		return out
	for f: String in DirAccess.get_files_at(_root):
		var id: String = f.trim_suffix(".json")
		if f.ends_with(".json") and StudioDoc.is_id(id):
			out.append(id)
	out.sort()
	return out


func make_id() -> String:
	var crypto := Crypto.new()
	var id: String = ""
	while id.is_empty() or FileAccess.file_exists(_path(id)) or FileAccess.file_exists(_trash_path(id)):
		id = StudioDoc.ID_PREFIX + crypto.generate_random_bytes(ID_BYTES).hex_encode()
	return id


func discard(doc: StringName) -> Error:
	var id: String = String(doc)
	if not StudioDoc.is_id(id):
		return ERR_INVALID_PARAMETER
	if not FileAccess.file_exists(_path(id)):
		return ERR_FILE_NOT_FOUND
	var made: Error = DirAccess.make_dir_recursive_absolute(_root + TRASH_DIR)
	if made != OK:
		return made
	if FileAccess.file_exists(_trash_path(id)):
		DirAccess.remove_absolute(_trash_path(id))
	var err: Error = DirAccess.rename_absolute(_path(id), _trash_path(id))
	if err != OK:
		return err
	for tail: String in [".bak", ".tmp"]:
		if FileAccess.file_exists(_path(id) + tail):
			DirAccess.remove_absolute(_path(id) + tail)
	_prune(id)
	return OK


func restore(doc: StringName) -> Error:
	var id: String = String(doc)
	if not StudioDoc.is_id(id):
		return ERR_INVALID_PARAMETER
	if not FileAccess.file_exists(_trash_path(id)):
		return ERR_FILE_NOT_FOUND
	if FileAccess.file_exists(_path(id)):
		return ERR_ALREADY_EXISTS
	return DirAccess.rename_absolute(_trash_path(id), _path(id))


## 최근 TRASH_KEEP개만(고친 시각 순). 방금 버린 것은 언제나 남긴다
func _prune(just: String) -> void:
	var olds: Array[Array] = []
	for f: String in DirAccess.get_files_at(_root + TRASH_DIR):
		var id: String = f.trim_suffix(".json")
		if id != just and StudioDoc.is_id(id):
			olds.append([FileAccess.get_modified_time(_trash_path(id)), id])
	olds.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for i: int in range(TRASH_KEEP - 1, olds.size()):
		DirAccess.remove_absolute(_trash_path(String(olds[i][1])))


func _path(id: String) -> String:
	return _root + id + ".json"


func _trash_path(id: String) -> String:
	return _root + TRASH_DIR + id + ".json"
