class_name CoreDataLoader
extends CoreDataPort
## CoreDataPort 실구현(ARCHITECTURE §5.14.8): Core 소유 읽기 전용 데이터(`core/data/**`)와 Core 번역 카탈로그(`localization/**`).
## - 나열 = `ResourceLoader.list_directory()` — 내보낸 빌드의 DirAccess는 `.import`·`.remap` 이름을 준다(BRIEF §8, A1 실측).
##   계층 규칙 R-11 예외는 이 파일의 `ResourceLoader.list_directory` 한 기호뿐이다(D-042) — `load()`는 쓰지 않는다.
## - 읽기 = FileAccess(텍스트). `.json`은 PCK에 그대로 들어가 내보낸 빌드에서도 같은 경로로 읽힌다(ARCHITECTURE §10.2).
## - 경로는 언제나 루트 안의 `res://` 경로만 받는다(`..`·절대 OS 경로·역슬래시 거부 → &"not_found").
## - 크기 한도: 카탈로그 1 MiB(DATA_MODEL §1.5), Core 데이터 4 MiB → &"too_large"(읽기 전에 길이부터 본다).
## 쓰기 메서드 없음. 테스트 대역 = tests/support/in_memory_core_data.gd(InMemoryCoreData).

const DEFAULT_DATA_ROOT: String = "res://core/data/"
const DEFAULT_LOCALIZATION_ROOT: String = "res://localization/"
const MAX_CATALOG_BYTES: int = 1048576
const MAX_DATA_BYTES: int = 4194304

var _data_root: String
var _loc_root: String


## 루트는 테스트가 고정 견본 폴더로 바꿀 수 있다(끝에 "/"를 붙여 정규화).
func _init(data_root: String = DEFAULT_DATA_ROOT, localization_root: String = DEFAULT_LOCALIZATION_ROOT) -> void:
	_data_root = data_root if data_root.ends_with("/") else data_root + "/"
	_loc_root = localization_root if localization_root.ends_with("/") else localization_root + "/"


## "blocks/blocks.json" → res://core/data/blocks/blocks.json
func read_core_data(relative_path: String) -> TextReadResult:
	if not _is_safe_relative(relative_path):
		return _result(&"not_found", "")
	return _read(_data_root + relative_path, MAX_DATA_BYTES)


## res://localization/ 아래 폴더 이름(정렬). 숨김 폴더는 뺀다. 로케일 형식 검사는 LocalizationManager(LC-1).
func list_catalog_locales() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for entry: String in ResourceLoader.list_directory(_loc_root):
		if entry.ends_with("/") and not entry.begins_with("."):
			out.append(entry.trim_suffix("/"))
	out.sort()
	return out


## res://localization/<locale>/*.json(정렬, 전체 res:// 경로). 하위 폴더는 보지 않는다.
func list_catalog_files(locale: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if not _is_safe_segment(locale):
		return out
	var dir: String = _loc_root + locale + "/"
	for entry: String in ResourceLoader.list_directory(dir):
		if not entry.ends_with("/") and entry.get_extension().to_lower() == "json" and not entry.begins_with("."):
			out.append(dir + entry)
	out.sort()
	return out


## list_catalog_files()가 준 경로(또는 같은 루트 안 경로)만 읽는다.
func read_catalog(path: String) -> TextReadResult:
	if not path.begins_with(_loc_root) or not _is_safe_relative(path.substr(_loc_root.length())):
		return _result(&"not_found", "")
	return _read(path, MAX_CATALOG_BYTES)


func _read(path: String, max_bytes: int) -> TextReadResult:
	if not FileAccess.file_exists(path):
		return _result(&"not_found", "")
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return _result(&"io_error", "")
	var size: int = f.get_length()
	if size > max_bytes:
		f.close()
		return _result(&"too_large", "")
	var bytes: PackedByteArray = f.get_buffer(size)
	var err: Error = f.get_error()
	f.close()
	if err != OK and err != ERR_FILE_EOF:
		return _result(&"io_error", "")
	# UTF-8 BOM: get_string_from_utf8()은 조용히 떼어 버린다(4.7.2 실측) → U+FEFF를 다시 붙여 JsonCatalogLoader가
	# JSON_BOM으로 거부하게 한다(DATA_MODEL §1.1 "BOM 없음").
	var text: String = bytes.get_string_from_utf8()
	if bytes.size() >= 3 and bytes[0] == 0xEF and bytes[1] == 0xBB and bytes[2] == 0xBF:
		text = String.chr(0xFEFF) + text
	return _result(&"ok", text)


static func _result(status: StringName, text: String) -> TextReadResult:
	var r := TextReadResult.new()
	r.status = status
	r.text = text
	return r


static func _is_safe_segment(s: String) -> bool:
	return not s.is_empty() and not s.contains("/") and not s.contains("\\") and s != "." and s != ".." and not s.contains(":")


static func _is_safe_relative(rel: String) -> bool:
	if rel.is_empty() or rel.begins_with("/") or rel.contains("\\") or rel.contains(":"):
		return false
	for part: String in rel.split("/"):
		if part.is_empty() or part == "." or part == "..":
			return false
	return true
