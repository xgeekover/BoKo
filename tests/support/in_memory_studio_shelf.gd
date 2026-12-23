class_name InMemoryStudioShelf
extends StudioShelfPort
## [테스트 대역 — tests/support 전용] StudioShelfPort 대역. InMemorySaveStorage의 files 사전을 함께 본다(파일 쓰기는 그쪽).

var _files: Dictionary = {}
var _trash: Dictionary = {}
var _n: int = 0


func _init(storage: InMemorySaveStorage) -> void:
	_files = storage.files


func list_docs() -> PackedStringArray:
	var out := PackedStringArray()
	for rel: String in _files.keys():
		var id: String = rel.trim_prefix(SaveFileNames.STUDIO_DIR).trim_suffix(".bak").trim_suffix(".tmp").trim_suffix(".json")
		if rel.begins_with(SaveFileNames.STUDIO_DIR) and StudioDoc.is_id(id) and not out.has(id):
			out.append(id)
	out.sort()
	return out


func make_id() -> String:
	_n += 1
	return StudioDoc.ID_PREFIX + "%08x" % _n


func discard(doc: StringName) -> Error:
	return _move(_files, _trash, SaveFileNames.primary_name(doc))


func restore(doc: StringName) -> Error:
	var rel: String = SaveFileNames.primary_name(doc)
	return ERR_ALREADY_EXISTS if _files.has(rel) else _move(_trash, _files, rel)


static func _move(from: Dictionary, to: Dictionary, rel: String) -> Error:
	var found: bool = false
	for tail: String in FileStudioShelf.TAILS:
		to.erase(rel + tail)
		if from.has(rel + tail):
			to[rel + tail] = from[rel + tail]
			from.erase(rel + tail)
			found = true
	return OK if found else ERR_FILE_NOT_FOUND
