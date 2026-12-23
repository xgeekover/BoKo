class_name SaveFileNames
extends RefCounted
## 저장 문서 이름 → 저장 루트 기준 상대 파일 이름(DATA_MODEL §12.1, ARCHITECTURE §5.4 포트 주석의 이름 규칙).
## 이름(글자)만 다루고 I/O는 없다 — application에 두어 SaveManager(SaveLoadResult.preserved·충돌 사본 이름 — 경로 아님, SM-6)와
## FileSaveStorage(infrastructure → application 참조 허용), 테스트 대역 InMemorySaveStorage가 같은 규칙을 쓴다(출처 하나).
##   &"settings" → settings.json(+ .bak · .tmp) / 스튜디오(&"st_4f9a1c7e") → studio/<doc>.json / 그 밖 문서(&"slot_1") → saves/<doc>.json(+ .bak · .tmp)
##   write_aside(doc, suffix) → <dir><doc>.<suffix>.json (예: saves/slot_1.conflict-1764400000.json)
##   preserve_copy(doc, copy, suffix) → suffix가 .bak·.json으로 끝나면 <dir><doc>.<suffix>(예: saves/slot_1.v1.premigrate.bak),
##                                     아니면 <dir><doc>.<suffix>.json(예: saves/slot_1.corrupt-1764400000.json)
## 보관본 개수(DATA_MODEL §12.1): conflict-* 최근 3개 · reset-* 최근 1개 · v<N>.premigrate.bak 최근 1개 · corrupt-* 지우지 않음.

const SETTINGS_DOC: StringName = &"settings"
const SAVES_DIR: String = "saves/"
const STUDIO_DIR: String = "studio/"          # 스튜디오 문서 `st_<8 hex>`(ADR-0029)
const MAX_SUFFIX_LENGTH: int = 64
const KEEP_CONFLICT: int = 3
const KEEP_RESET: int = 1
const KEEP_PREMIGRATE: int = 1


## 문서 이름 = CoreId 꼴(^[a-z][a-z0-9_]{0,31}$) — 경로 조각이 될 수 없는 이름만(../ 등 차단).
static func is_valid_doc(doc: StringName) -> bool:
	return Ids.is_core_id(String(doc))


## 보관 접미 = [a-z0-9._-], 1~64자, 점으로 시작·끝나지 않고 ".." 없음.
static func is_valid_suffix(suffix: String) -> bool:
	var n: int = suffix.length()
	if n < 1 or n > MAX_SUFFIX_LENGTH or suffix.begins_with(".") or suffix.ends_with(".") or suffix.contains(".."):
		return false
	for i: int in range(n):
		var c: int = suffix.unicode_at(i)
		var ok: bool = (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 46 or c == 45 or c == 95
		if not ok:
			return false
	return true


static func dir_of(doc: StringName) -> String:
	if doc == SETTINGS_DOC:
		return ""
	return STUDIO_DIR if StudioDoc.is_id(String(doc)) else SAVES_DIR


static func primary_name(doc: StringName) -> String:
	return dir_of(doc) + String(doc) + ".json"


## SaveStoragePort.Copy 값(0 = PRIMARY, 1 = BACKUP, 2 = TEMP) → 상대 이름.
static func copy_name(doc: StringName, copy: int) -> String:
	match copy:
		SaveStoragePort.Copy.BACKUP:
			return primary_name(doc) + ".bak"
		SaveStoragePort.Copy.TEMP:
			return primary_name(doc) + ".tmp"
	return primary_name(doc)


static func aside_name(doc: StringName, suffix: String) -> String:
	return dir_of(doc) + String(doc) + "." + suffix + ".json"


static func preserve_name(doc: StringName, suffix: String) -> String:
	if suffix.ends_with(".bak") or suffix.ends_with(".json"):
		return dir_of(doc) + String(doc) + "." + suffix
	return aside_name(doc, suffix)


## 상대 이름에서 폴더를 뗀 파일 이름(보호자 안내·결과 객체용 — 경로 아님).
static func base_name(rel_name: String) -> String:
	var i: int = rel_name.rfind("/")
	return rel_name if i < 0 else rel_name.substr(i + 1)


## 보관본 가족·남길 개수·정렬 수: ["conflict", 3, unix] · ["reset", 1, unix] · ["premigrate", 1, 버전] · ["", 0, 0](= 모두 남김 — corrupt 등)
static func family_of(file_name: String, doc: StringName) -> Array:
	var stem: String = String(doc) + "."
	if not file_name.begins_with(stem):
		return ["", 0, 0]
	var rest: String = file_name.substr(stem.length())
	if rest.begins_with("conflict-") and rest.ends_with(".json"):
		var t: String = rest.substr(9, rest.length() - 9 - 5)
		if _digits(t):
			return ["conflict", KEEP_CONFLICT, t.to_int()]
	if rest.begins_with("reset-") and rest.ends_with(".json"):
		var t2: String = rest.substr(6, rest.length() - 6 - 5)
		if _digits(t2):
			return ["reset", KEEP_RESET, t2.to_int()]
	if rest.begins_with("v") and rest.ends_with(".premigrate.bak"):
		var v: String = rest.substr(1, rest.length() - 1 - 15)
		if _digits(v):
			return ["premigrate", KEEP_PREMIGRATE, v.to_int()]
	return ["", 0, 0]


## 같은 폴더의 파일 이름 목록(이름만)에서, 방금 쓴 new_file_name과 같은 가족 중 지울 것들.
## 정렬 열쇠 = 이름 속 숫자(conflict·reset의 unix 시각, premigrate의 버전). 방금 쓴 것은 언제나 남긴다.
static func prune_victims(doc: StringName, new_file_name: String, names_in_dir: PackedStringArray) -> PackedStringArray:
	var victims := PackedStringArray()
	var fam: Array = family_of(new_file_name, doc)
	var keep: int = fam[1]
	if String(fam[0]) == "" or keep <= 0:
		return victims
	var others: Array = []
	for entry: String in names_in_dir:
		if entry == new_file_name:
			continue
		var f: Array = family_of(entry, doc)
		if String(f[0]) == String(fam[0]):
			others.append([int(f[2]), entry])
	others.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))   # 새 것(큰 수)부터
	for i: int in range(others.size()):
		if i >= keep - 1:
			victims.append(String((others[i] as Array)[1]))
	return victims


static func _digits(s: String) -> bool:
	if s.is_empty():
		return false
	for i: int in range(s.length()):
		var c: int = s.unicode_at(i)
		if c < 48 or c > 57:
			return false
	return true
