class_name InMemorySaveStorage
extends SaveStoragePort
## [테스트 대역 — tests/support 전용] SaveStoragePort 대역(ARCHITECTURE §4.5, ADR-0007 후속 작업). 파일 대신 사전.
## 의미는 FileSaveStorage와 같게 맞춘다(§5.4): 파일 이름(SaveFileNames), PRIMARY → BACKUP 이동, TEMP 없음(성공 시),
## 지문 "<size>:<mtime>:<sha256>"(`""` = FP_ABSENT, FP_UNREADABLE = 언제나 불일치, FP_UNCHECKED는 settings만), 보관본 개수 규칙.
## 실패 주입: fail_next_write(err) — 다음 write_text_atomic이 아무것도 바꾸지 않고 err(1단계 실패와 같은 상태).
##           fail_next_aside / fail_next_preserve, set_unreadable(doc, copy) — 읽기 io_error·지문 FP_UNREADABLE·보관(복사) 실패.
## "디스크"를 직접 바꾸기: put_text(doc, copy, text) — 다른 인스턴스의 쓰기·손상 흉내(수정 시각도 새로).
## 기록: ops(호출 순서 — "read:slot_1:PRIMARY", "write:slot_1", "aside:slot_1:conflict-…", "preserve:slot_1:PRIMARY:…"),
##       write_attempts(쓰기 계열 호출 수 — 실패 포함).

const COPY_NAMES: Array[String] = ["PRIMARY", "BACKUP", "TEMP"]

var files: Dictionary = {}          # 상대 이름 → {"bytes": PackedByteArray, "mtime": int}
var ops: Array[String] = []
var write_attempts: int = 0
var max_read_bytes: int = FileSaveStorage.MAX_DOC_BYTES
var _clock: ClockPort
var _mtime_counter: int = 1795800000
var _fail_writes: Array[int] = []
var _fail_asides: Array[int] = []
var _fail_preserves: Array[int] = []
var _unreadable: Dictionary = {}
var _profile: StringName = SaveFileNames.FIRST_PROFILE


## clock이 있으면 수정 시각 = clock.unix_now(), 없으면 쓸 때마다 1씩 느는 수.
func _init(clock: ClockPort = null) -> void:
	_clock = clock


# ---------------------------------------------------------------- 실패 주입·직접 조작

func fail_next_write(err: Error = ERR_FILE_CANT_WRITE) -> void:
	_fail_writes.append(err)


func fail_next_aside(err: Error = ERR_FILE_CANT_WRITE) -> void:
	_fail_asides.append(err)


func fail_next_preserve(err: Error = ERR_FILE_CANT_WRITE) -> void:
	_fail_preserves.append(err)


func set_unreadable(doc: StringName, copy: Copy = Copy.PRIMARY, on: bool = true) -> void:
	var rel: String = _name(doc, copy)
	if on:
		_unreadable[rel] = true
	else:
		_unreadable.erase(rel)


func put_text(doc: StringName, copy: Copy, text: String) -> void:
	put_file(_name(doc, copy), text)


func put_file(rel_name: String, text: String) -> void:
	files[rel_name] = {"bytes": text.to_utf8_buffer(), "mtime": _next_mtime()}


func remove_copy(doc: StringName, copy: Copy) -> void:
	files.erase(_name(doc, copy))


func get_text(doc: StringName, copy: Copy = Copy.PRIMARY) -> String:
	return get_file_text(_name(doc, copy))


func get_file_text(rel_name: String) -> String:
	if not files.has(rel_name):
		return ""
	return ((files[rel_name] as Dictionary)["bytes"] as PackedByteArray).get_string_from_utf8()


func has_file(rel_name: String) -> bool:
	return files.has(rel_name)


func file_names() -> PackedStringArray:
	var out := PackedStringArray()
	for k: Variant in files.keys():
		out.append(String(k))
	out.sort()
	return out


## 이름이 prefix로 시작하는 파일 수(예: "saves/slot_1.conflict-").
func count_files(prefix: String) -> int:
	var n: int = 0
	for k: Variant in files.keys():
		if String(k).begins_with(prefix):
			n += 1
	return n


func count_ops(prefix: String) -> int:
	var n: int = 0
	for op: String in ops:
		if op.begins_with(prefix):
			n += 1
	return n


## 그 문서에 대한 쓰기 계열 호출(write·aside·preserve) 수.
func write_ops_for(doc: StringName) -> int:
	return count_ops("write:%s" % doc) + count_ops("aside:%s:" % doc) + count_ops("preserve:%s:" % doc)


## 그 문서에 대한 모든 호출(읽기·지문·존재 포함) 수.
func all_ops_for(doc: StringName) -> int:
	var n: int = 0
	for op: String in ops:
		var parts: PackedStringArray = op.split(":")
		if parts.size() >= 2 and parts[1] == String(doc):
			n += 1
	return n


# ---------------------------------------------------------------- SaveStoragePort

func read_text(doc: StringName, copy: Copy = Copy.PRIMARY) -> StorageReadResult:
	ops.append("read:%s:%s" % [doc, COPY_NAMES[copy]])
	return _read_rel(_name(doc, copy))


func read_text_of(profile: StringName, doc: StringName, copy: Copy = Copy.PRIMARY) -> StorageReadResult:
	ops.append("read_of:%s:%s:%s" % [profile, doc, COPY_NAMES[copy]])
	return _read_rel(SaveFileNames.base_of(doc, profile) + SaveFileNames.copy_name(doc, copy))


func _read_rel(rel: String) -> StorageReadResult:
	var r := StorageReadResult.new()
	if _unreadable.has(rel):
		r.status = &"io_error"
		return r
	if not files.has(rel):
		r.status = &"not_found"
		return r
	var rec: Dictionary = files[rel]
	var bytes: PackedByteArray = rec["bytes"]
	r.modified_unix = int(rec["mtime"])
	if bytes.size() > max_read_bytes:
		r.status = &"too_large"
		return r
	r.text = bytes.get_string_from_utf8()
	r.status = &"ok"
	return r


func write_text_atomic(doc: StringName, text: String, expected_fingerprint: String) -> Error:
	ops.append("write:%s" % doc)
	write_attempts += 1
	if not SaveFileNames.is_valid_doc(doc):
		return ERR_INVALID_PARAMETER
	if expected_fingerprint == FP_UNCHECKED and doc != SaveFileNames.SETTINGS_DOC and doc != SaveFileNames.PROFILE_SETTINGS_DOC:
		return ERR_INVALID_PARAMETER
	if not _fail_writes.is_empty():
		var e: int = _fail_writes.pop_front()
		return e as Error
	if expected_fingerprint != FP_UNCHECKED:
		var expected: String = FP_ABSENT if expected_fingerprint == "" else expected_fingerprint
		var current: String = _fingerprint_of(doc)
		if expected == FP_UNREADABLE or current == FP_UNREADABLE or current != expected:
			return ERR_FILE_ALREADY_IN_USE
	var primary: String = _name(doc, Copy.PRIMARY)
	if files.has(primary):
		files[_name(doc, Copy.BACKUP)] = files[primary]
	files[primary] = {"bytes": text.to_utf8_buffer(), "mtime": _next_mtime()}
	files.erase(_name(doc, Copy.TEMP))
	return OK


func get_fingerprint(doc: StringName) -> String:
	ops.append("fingerprint:%s" % doc)
	return _fingerprint_of(doc)


func write_aside(doc: StringName, suffix: String, text: String) -> Error:
	ops.append("aside:%s:%s" % [doc, suffix])
	write_attempts += 1
	if not SaveFileNames.is_valid_doc(doc) or not SaveFileNames.is_valid_suffix(suffix):
		return ERR_INVALID_PARAMETER
	if not _fail_asides.is_empty():
		var e: int = _fail_asides.pop_front()
		return e as Error
	var rel: String = _base(doc) + SaveFileNames.aside_name(doc, suffix)
	files[rel] = {"bytes": text.to_utf8_buffer(), "mtime": _next_mtime()}
	_prune(doc, rel)
	return OK


func preserve_copy(doc: StringName, from_copy: Copy, suffix: String) -> Error:
	ops.append("preserve:%s:%s:%s" % [doc, COPY_NAMES[from_copy], suffix])
	write_attempts += 1
	if not SaveFileNames.is_valid_doc(doc) or not SaveFileNames.is_valid_suffix(suffix):
		return ERR_INVALID_PARAMETER
	if not _fail_preserves.is_empty():
		var e: int = _fail_preserves.pop_front()
		return e as Error
	var src: String = _name(doc, from_copy)
	if not files.has(src):
		return ERR_FILE_NOT_FOUND
	if _unreadable.has(src):
		return ERR_FILE_CANT_WRITE   # 실물과 같다 — 열리지 않는 파일은 복사도 못 한다(copy_absolute가 읽어야 함)
	var rel: String = _base(doc) + SaveFileNames.preserve_name(doc, suffix)
	files[rel] = (files[src] as Dictionary).duplicate(true)
	_prune(doc, rel)
	return OK


func exists(doc: StringName, copy: Copy = Copy.PRIMARY) -> bool:
	ops.append("exists:%s:%s" % [doc, COPY_NAMES[copy]])
	return files.has(_name(doc, copy))


func set_profile(profile: StringName) -> void:
	if SaveFileNames.is_profile(profile):
		_profile = profile


func get_profile() -> StringName:
	return _profile


func list_profiles() -> Array[StringName]:
	var out: Array[StringName] = []
	for p: StringName in SaveFileNames.PROFILE_IDS:
		for copy: Copy in [Copy.PRIMARY, Copy.TEMP, Copy.BACKUP]:
			if files.has(SaveFileNames.profile_dir(p) + SaveFileNames.copy_name(SaveManager.DOC, copy)):
				out.append(p)
				break
	return out


func retire_profile(profile: StringName, unix: int) -> Error:
	ops.append("retire:%s" % profile)
	if not SaveFileNames.is_profile(profile):
		return ERR_INVALID_PARAMETER
	if profile == _profile:
		return ERR_BUSY
	var home: String = SaveFileNames.profile_dir(profile)
	var to: String = SaveFileNames.PROFILES_DIR + SaveFileNames.removed_name(profile, unix) + "/"
	var moved: int = 0
	for rel: String in files.keys():
		var part: String = rel.substr(home.length())
		var mine: bool = rel.begins_with(home) if home != "" else part.begins_with(SaveFileNames.SAVES_DIR) or part.begins_with(SaveFileNames.STUDIO_DIR)
		if mine:
			files[to + part] = files[rel]
			files.erase(rel)
			moved += 1
	return OK if moved > 0 or home == "" else ERR_FILE_NOT_FOUND


# ---------------------------------------------------------------- 내부

func _base(doc: StringName) -> String:
	return SaveFileNames.base_of(doc, _profile)


func _name(doc: StringName, copy: int) -> String:
	return _base(doc) + SaveFileNames.copy_name(doc, copy)


func _fingerprint_of(doc: StringName) -> String:
	var rel: String = _name(doc, Copy.PRIMARY)
	if _unreadable.has(rel):
		return FP_UNREADABLE
	if not files.has(rel):
		return FP_ABSENT
	var rec: Dictionary = files[rel]
	var bytes: PackedByteArray = rec["bytes"]
	return "%d:%d:%s" % [bytes.size(), int(rec["mtime"]), FileSaveStorage.sha256_hex(bytes)]


func _next_mtime() -> int:
	if _clock != null:
		return _clock.unix_now()
	_mtime_counter += 1
	return _mtime_counter


func _prune(doc: StringName, rel: String) -> void:
	var dir_rel: String = _base(doc) + SaveFileNames.dir_of(doc)
	var names := PackedStringArray()
	for k: Variant in files.keys():
		var key: String = k
		if key.begins_with(dir_rel) and not key.substr(dir_rel.length()).contains("/"):
			names.append(key.substr(dir_rel.length()))
	for victim: String in SaveFileNames.prune_victims(doc, rel.substr(dir_rel.length()), names):
		files.erase(dir_rel + victim)
