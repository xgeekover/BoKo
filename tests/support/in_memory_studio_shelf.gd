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
		var id: String = rel.trim_prefix(SaveFileNames.STUDIO_DIR).trim_suffix(".json")
		if rel.begins_with(SaveFileNames.STUDIO_DIR) and rel.ends_with(".json") and StudioDoc.is_id(id):
			out.append(id)
	out.sort()
	return out


func make_id() -> String:
	_n += 1
	return StudioDoc.ID_PREFIX + "%08x" % _n


func discard(doc: StringName) -> Error:
	var rel: String = SaveFileNames.primary_name(doc)
	if not _files.has(rel):
		return ERR_FILE_NOT_FOUND
	_trash[rel] = _files[rel]
	_files.erase(rel)
	_files.erase(rel + ".bak")
	return OK


func restore(doc: StringName) -> Error:
	var rel: String = SaveFileNames.primary_name(doc)
	if not _trash.has(rel):
		return ERR_FILE_NOT_FOUND
	if _files.has(rel):
		return ERR_ALREADY_EXISTS
	_files[rel] = _trash[rel]
	_trash.erase(rel)
	return OK
