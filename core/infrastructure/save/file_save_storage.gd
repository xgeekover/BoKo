class_name FileSaveStorage
extends SaveStoragePort
## SaveStoragePort 실구현 — 실제 파일, 원자적 쓰기(ARCHITECTURE §5.4 표, ADR-0007 결정 2). 정책은 SaveManager·SettingsService.
## 루트 = AppConfig.save_root("user://", 테스트 "user://test/<suite>/" — DT-5). 이름 규칙 = SaveFileNames.
##
## write_text_atomic 5단계(기존 파일 위 rename에 기대지 않는다):
##   1 TEMP 쓰기·flush()·close() → 2 다시 읽어 바이트 확인 → (지문 대조 — PRIMARY를 건드리기 직전, 다르면 TEMP만 지우고
##   ERR_FILE_ALREADY_IN_USE) → 3 옛 BACKUP 삭제 → 4 PRIMARY → BACKUP rename → 5 TEMP → PRIMARY rename.
##   3·4·5는 실패하면 50 ms 간격 최대 3회 다시 시도(AR3-012), 최종 실패 = ERR_FILE_CANT_WRITE. 1·2 실패 = TEMP 지움.
##   PRIMARY가 없으면 3·4를 건너뛴다(BACKUP을 지우지 않고 남겨 둔다 — 바꿔 넣을 PRIMARY가 없으므로).
##   어느 단계에서 멈춰도 PRIMARY·BACKUP·TEMP 중 하나에 직전 정상본 이상이 남는다 — 단계별 상태는 §5.4 표 그대로.
## 지문 = "<size>:<modified_unix>:<sha256 hex>"(없음 FP_ABSENT, 있는데 못 읽음 FP_UNREADABLE).
## 읽기 열기(read_text·get_fingerprint): 있는 파일이 열리지 않으면 같은 간격(50 ms × 최대 3회)으로 다시 연다 — 부팅 순간 백신·색인기가
##   잠깐 잡은 파일 때문에 "저장 안 하는 실행"(SaveManager C-2)이 되지 않게. 끝내 못 열면 io_error·FP_UNREADABLE.
## 내구성: flush() 뒤 close(). fsync까지 내려가는지는 미확인(ARCHITECTURE G-13 · U-AR-21) — 대신 읽기 쪽 검증이 거른다.
## 테스트 훅: set_fault_injector(f) — f(step: StringName) -> Error. OK가 아니면 그 단계의 그 시도를 실패로 본다(SD-T22·T27).

const MAX_DOC_BYTES: int = 4 * 1024 * 1024    # DATA_MODEL §1.5 저장 파일 크기 한도(읽기 전에 크기부터 본다)
const RETRY_COUNT: int = 3                     # 다시 시도 횟수(첫 시도 + 3)
const RETRY_DELAY_MS: int = 50
const STEP_WRITE_TMP: StringName = &"write_tmp"
const STEP_VERIFY_TMP: StringName = &"verify_tmp"
const STEP_DELETE_BACKUP: StringName = &"delete_backup"
const STEP_PRIMARY_TO_BACKUP: StringName = &"primary_to_backup"
const STEP_TEMP_TO_PRIMARY: StringName = &"temp_to_primary"
const STEP_ASIDE: StringName = &"aside"
const STEP_PRESERVE: StringName = &"preserve"
const STEP_RETIRE: String = "retire_"            # + saves | studio(첫 친구를 뺄 때 두 폴더)

var _root: String
var _sleep: Callable
var _max_read_bytes: int
var _fault: Callable = Callable()
var _profile: StringName = SaveFileNames.FIRST_PROFILE


## root: "user://" 꼴(끝 "/"는 없으면 붙인다). sleep_ms: 재시도 간격 기다리기(기본 SystemClock.delay_msec — 테스트는 기록만 하는 Callable).
func _init(root: String, sleep_ms: Callable = Callable(), max_read_bytes: int = MAX_DOC_BYTES) -> void:
	_root = root if root.ends_with("/") else root + "/"
	_sleep = sleep_ms if sleep_ms.is_valid() else SystemClock.delay_msec
	_max_read_bytes = max_read_bytes


func get_root() -> String:
	return _root


## 테스트 훅(제품 경로에서는 부르지 않는다). 빈 Callable = 끔.
func set_fault_injector(f: Callable) -> void:
	_fault = f


func read_text(doc: StringName, copy: Copy = Copy.PRIMARY) -> StorageReadResult:
	return _read_at(_base(doc), doc, copy)


func read_text_of(profile: StringName, doc: StringName, copy: Copy = Copy.PRIMARY) -> StorageReadResult:
	return _read_at(_root + SaveFileNames.base_of(doc, profile), doc if SaveFileNames.is_profile(profile) else &"", copy)


func _read_at(base: String, doc: StringName, copy: Copy) -> StorageReadResult:
	var r := StorageReadResult.new()
	if not SaveFileNames.is_valid_doc(doc):
		r.status = &"io_error"
		return r
	var path: String = base + SaveFileNames.copy_name(doc, copy)
	if not FileAccess.file_exists(path):
		r.status = &"not_found"
		return r
	var f: FileAccess = _open_read(path)
	if f == null:
		r.status = &"io_error"
		return r
	var size: int = f.get_length()
	r.modified_unix = FileAccess.get_modified_time(path)
	if size > _max_read_bytes:
		f.close()
		r.status = &"too_large"
		return r
	var bytes: PackedByteArray = f.get_buffer(size)
	var read_error: Error = f.get_error()
	f.close()
	if bytes.size() != size or (read_error != OK and read_error != ERR_FILE_EOF):
		r.status = &"io_error"
		return r
	r.text = bytes.get_string_from_utf8()
	r.status = &"ok"
	return r


func write_text_atomic(doc: StringName, text: String, expected_fingerprint: String) -> Error:
	if not SaveFileNames.is_valid_doc(doc):
		return ERR_INVALID_PARAMETER
	if expected_fingerprint == FP_UNCHECKED and doc != SaveFileNames.SETTINGS_DOC and doc != SaveFileNames.PROFILE_SETTINGS_DOC:
		return ERR_INVALID_PARAMETER   # 대조 생략은 설정 문서만(SM-7, AR3-103) — 아무것도 쓰지 않는다
	if not _ensure_dir(_base(doc) + SaveFileNames.dir_of(doc)):
		return ERR_FILE_CANT_WRITE
	var primary: String = _base(doc) + SaveFileNames.copy_name(doc, Copy.PRIMARY)
	var backup: String = _base(doc) + SaveFileNames.copy_name(doc, Copy.BACKUP)
	var temp: String = _base(doc) + SaveFileNames.copy_name(doc, Copy.TEMP)
	var bytes: PackedByteArray = text.to_utf8_buffer()
	# 1 TEMP 쓰기 · 2 다시 읽어 확인 — 실패하면 TEMP를 지우고 중단(PRIMARY·BACKUP 그대로)
	if _inject(STEP_WRITE_TMP) != OK or _write_bytes(temp, bytes) != OK:
		_remove_quiet(temp)
		return ERR_FILE_CANT_WRITE
	if _inject(STEP_VERIFY_TMP) != OK or not _same_bytes(temp, bytes):
		_remove_quiet(temp)
		return ERR_FILE_CANT_WRITE
	# 지문 대조 — PRIMARY를 건드리기 직전(SM-7). "" = FP_ABSENT, FP_UNREADABLE = 언제나 불일치
	if expected_fingerprint != FP_UNCHECKED:
		var expected: String = FP_ABSENT if expected_fingerprint == "" else expected_fingerprint
		var current: String = get_fingerprint(doc)
		if expected == FP_UNREADABLE or current == FP_UNREADABLE or current != expected:
			_remove_quiet(temp)
			return ERR_FILE_ALREADY_IN_USE
	var primary_exists: bool = FileAccess.file_exists(primary)
	if primary_exists:
		# 3 옛 BACKUP 삭제
		if FileAccess.file_exists(backup):
			if _retry(STEP_DELETE_BACKUP, func() -> Error: return DirAccess.remove_absolute(backup)) != OK:
				return ERR_FILE_CANT_WRITE   # PRIMARY 그대로 + TEMP(새 정상본)
		# 4 PRIMARY → BACKUP
		if _retry(STEP_PRIMARY_TO_BACKUP, func() -> Error: return DirAccess.rename_absolute(primary, backup)) != OK:
			return ERR_FILE_CANT_WRITE       # PRIMARY 그대로 + TEMP(새)
	# 5 TEMP → PRIMARY
	if _retry(STEP_TEMP_TO_PRIMARY, func() -> Error: return DirAccess.rename_absolute(temp, primary)) != OK:
		return ERR_FILE_CANT_WRITE           # PRIMARY 없음 · BACKUP(직전) · TEMP(새) → 다음 읽기가 TEMP
	return OK


func get_fingerprint(doc: StringName) -> String:
	if not SaveFileNames.is_valid_doc(doc):
		return FP_UNREADABLE
	var path: String = _base(doc) + SaveFileNames.copy_name(doc, Copy.PRIMARY)
	if not FileAccess.file_exists(path):
		return FP_ABSENT
	var f: FileAccess = _open_read(path)
	if f == null:
		return FP_UNREADABLE
	var size: int = f.get_length()
	var bytes: PackedByteArray = f.get_buffer(size)
	f.close()
	if bytes.size() != size:
		return FP_UNREADABLE
	return "%d:%d:%s" % [size, FileAccess.get_modified_time(path), sha256_hex(bytes)]


func write_aside(doc: StringName, suffix: String, text: String) -> Error:
	if not SaveFileNames.is_valid_doc(doc) or not SaveFileNames.is_valid_suffix(suffix):
		return ERR_INVALID_PARAMETER
	var dir_rel: String = SaveFileNames.dir_of(doc)
	if not _ensure_dir(_base(doc) + dir_rel):
		return ERR_FILE_CANT_WRITE
	var rel: String = SaveFileNames.aside_name(doc, suffix)
	var path: String = _base(doc) + rel
	var temp: String = path + ".tmp"
	var bytes: PackedByteArray = text.to_utf8_buffer()
	if _inject(STEP_ASIDE) != OK or _write_bytes(temp, bytes) != OK or not _same_bytes(temp, bytes):
		_remove_quiet(temp)
		return ERR_FILE_CANT_WRITE
	if FileAccess.file_exists(path):
		if _retry(STEP_ASIDE, func() -> Error: return DirAccess.remove_absolute(path)) != OK:
			_remove_quiet(temp)
			return ERR_FILE_CANT_WRITE
	if _retry(STEP_ASIDE, func() -> Error: return DirAccess.rename_absolute(temp, path)) != OK:
		return ERR_FILE_CANT_WRITE
	_prune(doc, rel)
	return OK


func preserve_copy(doc: StringName, from_copy: Copy, suffix: String) -> Error:
	if not SaveFileNames.is_valid_doc(doc) or not SaveFileNames.is_valid_suffix(suffix):
		return ERR_INVALID_PARAMETER
	var src: String = _base(doc) + SaveFileNames.copy_name(doc, from_copy)
	if not FileAccess.file_exists(src):
		return ERR_FILE_NOT_FOUND
	var rel: String = SaveFileNames.preserve_name(doc, suffix)
	if _inject(STEP_PRESERVE) != OK or DirAccess.copy_absolute(src, _base(doc) + rel) != OK:
		return ERR_FILE_CANT_WRITE
	_prune(doc, rel)
	return OK


func exists(doc: StringName, copy: Copy = Copy.PRIMARY) -> bool:
	if not SaveFileNames.is_valid_doc(doc):
		return false
	return FileAccess.file_exists(_base(doc) + SaveFileNames.copy_name(doc, copy))


func set_profile(profile: StringName) -> void:
	if SaveFileNames.is_profile(profile):
		_profile = profile


func get_profile() -> StringName:
	return _profile


func list_profiles() -> Array[StringName]:
	var out: Array[StringName] = []
	for p: StringName in SaveFileNames.PROFILE_IDS:
		var base: String = _root + SaveFileNames.profile_dir(p)
		for copy: Copy in [Copy.PRIMARY, Copy.TEMP, Copy.BACKUP]:
			if FileAccess.file_exists(base + SaveFileNames.copy_name(SaveManager.DOC, copy)):
				out.append(p)
				break
	return out


func retire_profile(profile: StringName, unix: int) -> Error:
	if not SaveFileNames.is_profile(profile):
		return ERR_INVALID_PARAMETER
	if profile == _profile:
		return ERR_BUSY
	var to: String = _root + SaveFileNames.PROFILES_DIR + SaveFileNames.removed_name(profile, unix)
	if DirAccess.dir_exists_absolute(to):
		return ERR_ALREADY_EXISTS
	var err: Error = OK
	if profile == SaveFileNames.FIRST_PROFILE:                      # 루트는 통째로 옮길 수 없다 — 이 친구의 두 폴더만. 진행 저장이 마지막(멈춰도 카드가 남아 다시 지울 수 있다)
		if not _ensure_dir(to):
			return ERR_FILE_CANT_WRITE
		var moved: Array[String] = []
		for part: String in [SaveFileNames.STUDIO_DIR, SaveFileNames.SAVES_DIR]:
			var folder: String = part.trim_suffix("/")
			if err == OK and DirAccess.dir_exists_absolute(_root + folder):
				err = _inject(StringName(STEP_RETIRE + folder))
				if err == OK:
					err = DirAccess.rename_absolute(_root + folder, to + "/" + folder)
				if err == OK:
					moved.append(folder)
		if err != OK:                                               # 반만 옮긴 채로 두지 않는다 — 만든 것이 사라진 것처럼 보인다
			for folder: String in moved:
				DirAccess.rename_absolute(to + "/" + folder, _root + folder)
			DirAccess.remove_absolute(to)                           # 빈 폴더일 때만 지워진다
	else:
		var home: String = _root + SaveFileNames.profile_dir(profile).trim_suffix("/")
		if not DirAccess.dir_exists_absolute(home):
			return ERR_FILE_NOT_FOUND
		err = DirAccess.rename_absolute(home, to)
	if err != OK:
		return ERR_FILE_CANT_WRITE
	var shelf: String = _root + SaveFileNames.PROFILES_DIR
	for victim: String in SaveFileNames.removed_victims(DirAccess.get_directories_at(shelf)):
		if shelf + victim != to:                                    # 방금 옮긴 것은 시계가 뒤로 가 있어도 남긴다
			_remove_tree(shelf + victim)
	return OK


## 지운 친구 가운데 오래된 것(removed_victims가 고른 폴더만)을 비운다. 링크는 따라가지 않는다
static func _remove_tree(dir_path: String) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.include_hidden = true
	for sub: String in dir.get_directories():
		if dir.is_link(sub):
			dir.remove(sub)
		else:
			_remove_tree(dir_path + "/" + sub)
	for f: String in dir.get_files():
		dir.remove(f)
	DirAccess.remove_absolute(dir_path)


## 이 문서가 놓이는 폴더(절대 자리) — 지금 친구
func _base(doc: StringName) -> String:
	return _root + SaveFileNames.base_of(doc, _profile)


static func sha256_hex(bytes: PackedByteArray) -> String:
	var hc := HashingContext.new()
	hc.start(HashingContext.HASH_SHA256)
	if not bytes.is_empty():   # 빈 배열 update는 엔진 오류 줄을 찍는다(0바이트 저장 파일 — 전원 끊김 흔적). 빈 입력의 해시는 그대로 맞다
		hc.update(bytes)
	return hc.finish().hex_encode()


# ---------------------------------------------------------------- 내부

func _inject(step: StringName) -> Error:
	if not _fault.is_valid():
		return OK
	var v: Variant = _fault.call(step)
	if typeof(v) != TYPE_INT:
		return OK
	return v


## 있는 파일 읽기 열기 — 첫 시도 + 최대 RETRY_COUNT번 다시 시도(사이마다 RETRY_DELAY_MS). 끝내 못 열면 null.
## (실패 주입 단계 없음 — 쓰기 단계 기록을 흐리지 않게. 테스트는 실제 권한으로 연다·못 연다를 만든다.)
func _open_read(path: String) -> FileAccess:
	for attempt: int in range(RETRY_COUNT + 1):
		if attempt > 0:
			_sleep.call(RETRY_DELAY_MS)
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			return f
	return null


## 첫 시도 + 최대 RETRY_COUNT번 다시 시도, 사이마다 RETRY_DELAY_MS. 성공 OK, 최종 실패 ERR_FILE_CANT_WRITE.
func _retry(step: StringName, op: Callable) -> Error:
	for attempt: int in range(RETRY_COUNT + 1):
		if attempt > 0:
			_sleep.call(RETRY_DELAY_MS)
		if _inject(step) != OK:
			continue
		var v: Variant = op.call()
		if typeof(v) == TYPE_INT and int(v) == OK:
			return OK
	return ERR_FILE_CANT_WRITE


func _ensure_dir(dir_path: String) -> bool:
	if DirAccess.dir_exists_absolute(dir_path):
		return true
	return DirAccess.make_dir_recursive_absolute(dir_path) == OK


func _write_bytes(path: String, bytes: PackedByteArray) -> Error:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error() if FileAccess.get_open_error() != OK else ERR_FILE_CANT_OPEN
	f.store_buffer(bytes)
	f.flush()
	var err: Error = f.get_error()
	f.close()
	return OK if err == OK else ERR_FILE_CANT_WRITE


func _same_bytes(path: String, expected: PackedByteArray) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var size: int = f.get_length()
	var back: PackedByteArray = f.get_buffer(size)
	f.close()
	return size == expected.size() and back == expected


func _remove_quiet(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## 보관본 개수 규칙(SaveFileNames.prune_victims) — conflict 3 · reset 1 · premigrate 1. 지우기 실패는 무시(다음 기회).
func _prune(doc: StringName, new_rel: String) -> void:
	var dir_rel: String = SaveFileNames.dir_of(doc)
	var new_name: String = new_rel.substr(dir_rel.length())
	var names: PackedStringArray = DirAccess.get_files_at(_base(doc) + dir_rel)
	for victim: String in SaveFileNames.prune_victims(doc, new_name, names):
		DirAccess.remove_absolute(_base(doc) + dir_rel + victim)
