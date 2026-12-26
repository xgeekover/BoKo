class_name UpdateFinishJob
extends RefCounted
## 바꾸기 일(ADR-0033): 풀어 둔 **새 게임**이 `-- --finish-update --target=<게임 폴더>`로 켜지면 게임 대신 이 일만 한다.
##   ① 새 파일을 게임 폴더에 `.new`로 다 쓴다 → ② 옛 게임이 꺼지기를 기다린다(잠금이 풀리고 BoKo.pck가 놓일 때까지) → ③ 이름을 바꾼다 →
##   ④ 게임 폴더의 BoKo.exe를 켜고 끝낸다. 안 되면 되돌리고 옛 게임을 `--update-failed`로 켠다.
## 스크립트 · 설치 프로그램을 쓰지 않는다(백신이 막기 쉽고, 권한을 묻는다). 새 게임이 이 컴퓨터에서 켜진다는 것도 이 일이 먼저 보여 준다.

const WAIT_MS: int = 40000
const STEP_MS: int = 250
const NOTE: String = "user://update/last.json"
const LOCK: String = "user://" + InstanceLock.LOCK_DIR_NAME

var _args: PackedStringArray
var _stage: String = ""
var _target: String = ""
var _thread: Thread = null
var _wait_ms: int = WAIT_MS
var _lock: String = LOCK
var _note: String = NOTE


static func wanted(args: PackedStringArray) -> bool:
	return args.has(UpdateLauncher.FINISH) and UpdateLauncher.value_of(args, UpdateLauncher.TARGET) != ""


## stage · wait_ms · lock · note는 시험이 바꾼다. 제품 = 이 실행 파일의 폴더
func _init(args: PackedStringArray, stage: String = "", wait_ms: int = WAIT_MS, lock: String = LOCK, note: String = NOTE) -> void:
	_args = args
	_target = UpdateLauncher.value_of(args, UpdateLauncher.TARGET)
	_stage = stage if stage != "" else OS.get_executable_path().get_base_dir()
	_wait_ms = wait_ms
	_lock = lock
	_note = note


func start() -> void:
	_thread = Thread.new()
	_thread.start(run)


## 매 프레임. true = 끝났다(다음 게임도 켰다)
func step() -> bool:
	if _thread == null:
		return true
	if _thread.is_alive():
		return false
	var code: StringName = _thread.wait_to_finish()
	_thread = null
	_start_next(code)
	return true


## 파일 일 전부. &"" = 바뀜
func run() -> StringName:
	var names: PackedStringArray = UpdateFiles.list_names(_stage)
	var code: StringName = &""
	if not UpdateFiles.has_game(_stage) or not UpdateFiles.has_game(_target) or _same(_stage, _target):
		code = &"not_a_game_folder"
	else:
		code = UpdateFiles.put_new(_stage, _target, names)
	if code == &"":
		code = _swap_when_free(names)
		if code != &"":
			UpdateFiles.drop(_target, names, UpdateFiles.NEW)
	_write_note(code, names)
	return code


func _swap_when_free(names: PackedStringArray) -> StringName:
	var waited: int = 0
	while true:
		var code: StringName = &"busy" if DirAccess.dir_exists_absolute(_lock) else UpdateFiles.swap(_target, names)
		if code != &"busy" or waited >= _wait_ms:
			return code
		OS.delay_msec(STEP_MS)
		waited += STEP_MS
	return &"busy"


func _start_next(code: StringName) -> void:
	if code == &"busy" and DirAccess.dir_exists_absolute(_lock):
		return                                    # 옛 게임이 아직 켜져 있다 — 하나 더 켜지 않는다(파일은 처음 그대로)
	var note := PackedStringArray([UpdateLauncher.UPDATED if code == &"" else UpdateLauncher.FAILED])
	if UpdateLauncher.start(_target.path_join(UpdateFiles.EXE), note) != OK:
		UpdateLauncher.start(_stage.path_join(UpdateFiles.EXE), note)   # 마지막 길: 풀어 둔 새 게임 그대로 논다


static func _same(a: String, b: String) -> bool:
	return ProjectSettings.globalize_path(a).simplify_path() == ProjectSettings.globalize_path(b).simplify_path()


## 다음 게임이 치울 것과 결과(보호자가 보낼 기록에도 남게). 자리는 적지 않는다 — 사용자 이름이 들어 있다
func _write_note(code: StringName, names: PackedStringArray) -> void:
	DirAccess.make_dir_recursive_absolute(_note.get_base_dir())
	var f: FileAccess = FileAccess.open(_note, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"format": "boko.update_note", "schema_version": 1, "from": UpdateLauncher.value_of(_args, UpdateLauncher.FROM),
				"to": CoreInfo.CORE_VERSION, "code": String(code), "files": Array(names)}, "  "))
		f.close()
