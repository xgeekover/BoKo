class_name FileLogSink
extends LogSinkPort
## 파일 로그 싱크(ARCHITECTURE §8, ADR-0028): `user://logs/boko.log`, 1 MiB × 3 회전(boko.log → boko.1.log → boko.2.log).
## - **첫 기록 때** 폴더·파일을 연다(만들기만 하고 안 쓰면 파일 0 — 단일 인스턴스 잠금이 held면 CompositionRoot가 이 싱크를 만들지 않는다, §4.2).
## - 한 줄 = `<UTC 시각> <수준> <범주> <메시지> <data JSON>`. 메시지·data는 BokoLog가 이미 redact()했다.
##   EngineErrorCapture가 직접 옮기는 엔진 줄도 redact된 것만 온다. 여기서는 줄바꿈만 한 줄로 접는다.
## - 줄마다 flush — 비정상 종료 직전 줄도 남게(로그 양이 적다).
## 개인정보: 닉네임·OS 절대 경로·사용자 이름을 쓰지 않는다(LG-T01이 실제 파일로 확인 — P1-E).
## 스레드(수정 라운드 B-06 — ARCHITECTURE §5.10): EngineErrorCapture가 엔진이 부른 스레드(스레드 로딩 등)에서, BokoLog가 메인 스레드에서
##   같은 싱크에 쓴다 → 한 줄 쓰기(열기·크기 계산·회전·store·flush)와 close()를 Mutex 하나로 묶는다(Godot Mutex는 재귀 — 회전이 close를 부름).

const DEFAULT_DIR: String = "user://logs/"
const FILE_NAME: String = "boko.log"
const MAX_BYTES: int = 1048576
const KEEP_FILES: int = 3

var _dir: String
var _max_bytes: int
var _keep: int
var _file: FileAccess = null
var _size: int = 0
var _open_failed: bool = false
var _mutex := Mutex.new()


func _init(dir: String = DEFAULT_DIR, max_bytes: int = MAX_BYTES, keep_files: int = KEEP_FILES) -> void:
	_dir = dir if dir.ends_with("/") else dir + "/"
	_max_bytes = maxi(256, max_bytes)
	_keep = maxi(1, keep_files)


func path() -> String:
	return _dir + FILE_NAME


## 회전된 파일 경로(index 0 = boko.log, 1 = boko.1.log …).
func rotated_path(index: int) -> String:
	if index <= 0:
		return path()
	return _dir + "boko.%d.log" % index


func write(level: int, category: StringName, message: String, data: Dictionary) -> void:
	var line: String = format_line(level, category, message, data, Time.get_datetime_string_from_system(true) + "Z")
	var bytes: int = line.to_utf8_buffer().size() + 1
	_mutex.lock()
	if not _ensure_open():
		_mutex.unlock()
		return
	if _size > 0 and _size + bytes > _max_bytes:
		_rotate()
		if not _ensure_open():
			_mutex.unlock()
			return
	_file.store_line(line)
	_file.flush()
	_size += bytes
	_mutex.unlock()


func close() -> void:
	_mutex.lock()
	if _file != null:
		_file.close()
		_file = null
	_mutex.unlock()


static func format_line(level: int, category: StringName, message: String, data: Dictionary, stamp: String) -> String:
	var line: String = "%s %s %s %s" % [stamp, BokoLog.level_name(level), String(category), message]
	if not data.is_empty():
		line += " " + JSON.stringify(data, "", true)
	return line.replace("\r", " ").replace("\n", " ")


func _ensure_open() -> bool:
	if _file != null:
		return true
	if _open_failed:
		return false
	if not DirAccess.dir_exists_absolute(_dir):
		var mk: Error = DirAccess.make_dir_recursive_absolute(_dir)
		if mk != OK:
			_open_failed = true
			return false
	var p: String = path()
	if FileAccess.file_exists(p):
		_file = FileAccess.open(p, FileAccess.READ_WRITE)
		if _file != null:
			_file.seek_end()
			_size = _file.get_position()
	else:
		_file = FileAccess.open(p, FileAccess.WRITE)
		_size = 0
	if _file == null:
		_open_failed = true
		return false
	return true


func _rotate() -> void:
	close()
	var last: String = rotated_path(_keep - 1)
	if _keep > 1 and FileAccess.file_exists(last):
		DirAccess.remove_absolute(last)
	for k: int in range(_keep - 2, 0, -1):
		var src: String = rotated_path(k)
		if FileAccess.file_exists(src):
			DirAccess.rename_absolute(src, rotated_path(k + 1))
	if _keep > 1:
		DirAccess.rename_absolute(path(), rotated_path(1))
	else:
		DirAccess.remove_absolute(path())
	_size = 0
