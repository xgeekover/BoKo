class_name WebUpdateAdapter
extends UpdatePort
## UpdatePort 실구현(ADR-0033). **`HTTPRequest`를 쓰는 유일한 파일**(R-12 예외 한 줄). 묻는 곳 · 받는 곳 · 공개 열쇠 = core/data/update/update_feed.json.
## 보내는 것: GET 요청과 `User-Agent: BoKo`뿐(GitHub API가 요구한다). 이름 · 기록 · 버전 · 컴퓨터 정보는 보내지 않는다.
## 받는 자리 = `user://update/`(꾸러미 · stage/ — 다음에 켤 때 치운다). 확인과 풀기는 뒤 스레드.

const ROOT: String = "user://update/"
const STAGE: String = "stage/"
const TEXT_TIMEOUT_SEC: float = 10.0
const STALL_MS: int = 30000                     # 한 바이트도 오지 않으면 그만둔다
const NEED_BYTES: int = 500 * 1000 * 1000       # 꾸러미 + 푼 것 + 앞 버전을 남길 자리
const PROBE: String = "boko_update_check.tmp"
const WORKING_SEC: int = 120                    # 바꾸기 일은 길어야 이만큼(기다림 40초 + 되돌리기 20초 + 쓰기)

var _host: Node
var _clock: ClockPort
var _logger: BokoLog
var _args: PackedStringArray
var _os_family: StringName
var _exe: String
var _feed: Dictionary = {}
var _key: CryptoKey = null
var _http: HTTPRequest = null
var _file: String = ""
var _want: int = 0
var _seen: int = 0
var _seen_msec: int = 0
var _thread: Thread = null
var _hold: FileAccess = null                    # 켜져 있는 동안 BoKo.pck를 쥔다(아래)


## host = 요청 노드를 붙일 곳(SceneTree root — 조립 루트가 준다). exe = 이 실행 파일(시험만 바꾼다)
func _init(feed: Dictionary, host: Node, platform: PlatformPort, clock: ClockPort, logger: BokoLog, exe: String = "") -> void:
	_feed = feed
	_host = host
	_clock = clock
	_logger = logger
	_args = platform.get_user_args()
	_os_family = platform.get_os_family()
	_exe = exe if exe != "" else OS.get_executable_path()
	if _os_family == &"windows":                                 # 엔진은 pck를 읽을 때만 연다 — 열어 두어야 윈도우가 이름 바꾸기를 막는다.
		var pck: String = _exe.get_base_dir().path_join(UpdateFiles.PCK)   # 한 게임 폴더를 두 윈도우 사용자가 함께 쓸 때, 남이 노는 중에 파일이 바뀌지 않게
		_hold = FileAccess.open(pck, FileAccess.READ) if FileAccess.file_exists(pck) else null
	var key := CryptoKey.new()
	if key.load_from_string(String(feed.get("public_key", "")), true) == OK:
		_key = key


func releases_url() -> String:
	return String(_feed.get("releases_url", ""))


func file_url(version: String, file_name: String) -> String:
	return "%s%s%s/%s" % [_feed.get("download_base", ""), UpdateDocs.TAG_PREFIX, version, file_name]


func fetch_text(url: String, max_bytes: int) -> void:
	_drop_request()
	_begin.call_deferred(url, "", max_bytes, TEXT_TIMEOUT_SEC)   # 화면이 만들어지는 중일 수 있다 — 다음 틈에 붙인다


func is_signed(payload: String, signature: String) -> bool:
	if _key == null or not _is_base64(signature):                # 꼴이 틀린 글은 풀어 보지 않는다(엔진이 오류 줄을 남긴다)
		return false
	var raw: PackedByteArray = Marshalls.base64_to_raw(signature)
	return not raw.is_empty() and Crypto.new().verify(HashingContext.HASH_SHA256, payload.sha256_buffer(), raw, _key)


func install_block() -> StringName:
	var dir: String = _exe.get_base_dir()
	if _os_family != &"windows" or _exe.get_file() != UpdateFiles.EXE or not UpdateFiles.has_game(dir):
		return &"not_here"
	var probe: FileAccess = FileAccess.open(dir.path_join(PROBE), FileAccess.WRITE)
	if probe == null:
		return &"read_only"
	probe.close()
	DirAccess.remove_absolute(dir.path_join(PROBE))
	for at: String in ["user://", dir]:
		var d: DirAccess = DirAccess.open(at)
		if d == null or d.get_space_left() < NEED_BYTES:
			return &"no_space"
	return &""


func download(url: String, file_name: String, size: int) -> void:
	_drop_request()
	_file = ROOT + file_name
	_want = size
	_seen = 0
	_seen_msec = _clock.now_msec()
	if DirAccess.make_dir_recursive_absolute(ROOT) != OK:
		download_ended.emit.call_deferred(&"no_space")
		return
	_begin.call_deferred(url, _file, size, 0.0)


func downloaded_bytes() -> int:
	return _http.get_downloaded_bytes() if _http != null else 0


func unpack(file_name: String, sha256: String) -> void:
	_thread = Thread.new()
	_thread.start(UpdateFiles.unpack.bind(ROOT + file_name, ROOT + STAGE, sha256))


func start_swap(from_version: String) -> Error:
	return UpdateLauncher.start(ROOT + STAGE + UpdateFiles.EXE, PackedStringArray([UpdateLauncher.FINISH,
			UpdateLauncher.TARGET + _exe.get_base_dir(), UpdateLauncher.FROM + from_version]))


func cancel() -> void:
	_drop_request()
	_file = ""


func close() -> void:
	cancel()
	_hold = null
	if _thread != null:
		_thread.wait_to_finish()
		_thread = null


func last_result() -> StringName:
	if _args.has(UpdateLauncher.UPDATED):
		return &"updated"
	return &"failed" if _args.has(UpdateLauncher.FAILED) else &""


func clean_up() -> void:
	if not DirAccess.dir_exists_absolute(ROOT):
		return
	var j := JSON.new()
	if FileAccess.file_exists(UpdateFinishJob.NOTE) and j.parse(FileAccess.get_file_as_string(UpdateFinishJob.NOTE)) == OK and typeof(j.data) == TYPE_DICTIONARY:
		if str((j.data as Dictionary).get("code", "")) == UpdateFinishJob.STARTED \
				and absi(_clock.unix_now() - int(FileAccess.get_modified_time(UpdateFinishJob.NOTE))) < WORKING_SEC:
			return                                               # 바꾸는 중에 아이가 게임을 또 켰다 — 쓰고 있는 파일을 치우지 않는다(다음에)
		var names := PackedStringArray()
		var files: Variant = (j.data as Dictionary).get("files", [])
		if typeof(files) == TYPE_ARRAY:
			for n: Variant in (files as Array).slice(0, UpdateFiles.MAX_FILES):
				names.append(String(n) if typeof(n) == TYPE_STRING else "")
		for tail: String in [UpdateFiles.OLD, UpdateFiles.NEW]:
			UpdateFiles.drop(_exe.get_base_dir(), names, tail)
		_logger.info(&"boot", "last update", {"from": str((j.data as Dictionary).get("from", "")), "to": str((j.data as Dictionary).get("to", "")),
				"code": str((j.data as Dictionary).get("code", ""))})
	if _exe.get_base_dir().simplify_path() == ProjectSettings.globalize_path(ROOT + STAGE).simplify_path():
		return                                                   # 풀어 둔 곳에서 놀고 있다(마지막 길) — 지우지 않는다
	UpdateFiles.remove_tree(ROOT + STAGE)
	var d: DirAccess = DirAccess.open(ROOT)
	for n: String in d.get_files():                              # 꾸러미 · 쪽지(안 지워지면 다음에)
		d.remove(n)


func poll() -> void:
	if _thread != null and not _thread.is_alive():
		var code: StringName = _thread.wait_to_finish()
		_thread = null
		unpack_ended.emit(code)
	if _file == "" or _http == null:
		return
	var n: int = _http.get_downloaded_bytes()
	if n != _seen:
		_seen = n
		_seen_msec = _clock.now_msec()
	elif _clock.now_msec() - _seen_msec > STALL_MS:
		cancel()
		download_ended.emit(&"download_failed")


# ------------------------------------------------------------------------------------------------
static func _is_base64(text: String) -> bool:
	var n: int = text.length()
	if n == 0 or n > 2048 or n % 4 != 0:
		return false
	var body: String = text.trim_suffix("=").trim_suffix("=")
	for i: int in range(body.length()):
		var c: int = body.unicode_at(i)
		if not ((c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 43 or c == 47):
			return false
	return true


func _begin(url: String, file: String, limit: int, timeout_sec: float) -> void:
	if not is_instance_valid(_host) or not _host.is_inside_tree() or (file != "" and _file != file):   # 그 사이 그만뒀다
		return
	_drop_request()
	_http = HTTPRequest.new()
	_http.name = "BokoUpdate"
	_http.process_mode = Node.PROCESS_MODE_ALWAYS
	_http.use_threads = true
	_http.max_redirects = 4                                      # GitHub의 내려받기는 저장 서버로 넘긴다
	_http.body_size_limit = limit
	_http.timeout = timeout_sec
	_http.download_file = file
	_http.request_completed.connect(_on_completed.bind(url, file))
	_host.add_child(_http)
	if _http.request(url, PackedStringArray(["User-Agent: BoKo"])) != OK:
		_finish(url, file, false, "")


func _on_completed(result: int, response: int, _headers: PackedStringArray, body: PackedByteArray, url: String, file: String) -> void:
	var ok: bool = result == HTTPRequest.RESULT_SUCCESS and response == 200
	if not ok:
		_logger.info(&"boot", "update request did not finish", {"result": result, "response": response})
	_finish(url, file, ok, body.get_string_from_utf8() if ok and file == "" else "")


func _finish(url: String, file: String, ok: bool, text: String) -> void:
	_drop_request()
	if file == "":
		text_ready.emit(url, ok, text)
		return
	_file = ""
	download_ended.emit(&"" if ok and UpdateFiles.size_of(file) == _want else &"download_failed")


func _drop_request() -> void:
	if _http != null and is_instance_valid(_http):
		_http.cancel_request()
		_http.queue_free()
	_http = null
