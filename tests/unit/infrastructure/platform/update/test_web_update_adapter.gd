extends GdUnitTestSuite
## WebUpdateAdapter(ADR-0033) — **실물** HTTPRequest · Crypto · 파일. 인터넷에는 나가지 않는다: 이 시험이 127.0.0.1에 작은 서버를 연다.
## 실제 GitHub · 윈도우 실행 파일로 끝까지 바꾸기는 `.github/workflows/update-windows.yml`(윈도우 컴퓨터)과 공개 뒤 확인이 맡는다.

const EXE_DIR: String = "user://test/update/web/game"

var _server: TCPServer = null
var _peers: Array[StreamPeerTCP] = []
var _pages: Dictionary = {}               # 길 → PackedByteArray
var _requests: Array[String] = []
var _a: WebUpdateAdapter = null
var _key: CryptoKey = null
var _text: Array = []
var _ended: Array[StringName] = []
var _unpacked: Array[StringName] = []


func before() -> void:
	_key = Crypto.new().generate_rsa(2048)


func before_test() -> void:
	_server = TCPServer.new()
	assert_int(_server.listen(0, "127.0.0.1")).is_equal(OK)
	_pages = {}
	_requests = []
	_text = []
	_ended = []
	_unpacked = []
	UpdateFiles.remove_tree("user://test/update/web")
	_put(EXE_DIR + "/BoKo.exe", "old exe")
	_put(EXE_DIR + "/BoKo.pck", "old pck")
	_a = _adapter(&"windows")


func after_test() -> void:
	_a.close()
	_peers.clear()
	_server.stop()
	_a.clean_up()
	UpdateFiles.remove_tree("user://test/update/web")
	await get_tree().process_frame


func _adapter(os_family: StringName, args: PackedStringArray = PackedStringArray(), clock: ClockPort = SystemClock.new()) -> WebUpdateAdapter:
	var base: String = "http://127.0.0.1:%d/" % _server.get_local_port()
	var p := FakePlatform.new()
	p.os_family = os_family
	p.user_args = args
	var logs: Array[LogSinkPort] = [MemoryLogSink.new()]
	var a := WebUpdateAdapter.new({"releases_url": base + "releases", "download_base": base + "download/", "public_key": _key.save_to_string(true)},
			self, p, clock, BokoLog.new(logs, BokoLog.Level.INFO), ProjectSettings.globalize_path(EXE_DIR + "/BoKo.exe"))
	a.text_ready.connect(func(url: String, ok: bool, text: String) -> void: _text.append([url, ok, text]))
	a.download_ended.connect(func(code: StringName) -> void: _ended.append(code))
	a.unpack_ended.connect(func(code: StringName) -> void: _unpacked.append(code))
	return a


func _put(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## done이 참이 될 때까지 서버를 돌린다(최대 8초)
func _serve(done: Callable) -> void:
	var t0: int = Time.get_ticks_msec()
	while not bool(done.call()) and Time.get_ticks_msec() - t0 < 8000:
		if _server.is_connection_available():
			_peers.append(_server.take_connection())
		for p: StreamPeerTCP in _peers.duplicate():
			p.poll()
			if p.get_status() == StreamPeerTCP.STATUS_CONNECTED and p.get_available_bytes() > 0:
				_answer(p, p.get_utf8_string(p.get_available_bytes()))
		_a.poll()
		await get_tree().process_frame
	assert_bool(bool(done.call())).override_failure_message("no answer in 8 s; requests: %s" % str(_requests)).is_true()


func _answer(p: StreamPeerTCP, request: String) -> void:
	_requests.append(request)
	var path: String = request.split(" ")[1]
	var found: bool = _pages.has(path)
	var body: PackedByteArray = _pages.get(path, PackedByteArray())
	p.put_data(("HTTP/1.1 %s\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % ["200 OK" if found else "404 Not Found", body.size()]).to_utf8_buffer())
	p.put_data(body)


func test_a_text_is_fetched_and_only_the_name_boko_is_sent() -> void:
	_pages["/releases"] = "[]".to_utf8_buffer()
	_a.fetch_text(_a.releases_url(), 1000)
	await _serve(func() -> bool: return not _text.is_empty())
	assert_array(_text[0] as Array).contains_exactly([_a.releases_url(), true, "[]"])
	var asked: String = _requests[0]
	assert_str(asked).contains("User-Agent: BoKo\r\n")
	for never: String in [CoreInfo.CORE_VERSION, "Godot", "Cookie", OS.get_unique_id()]:
		assert_bool(never != "" and asked.contains(never)).override_failure_message("sent: " + never).is_false()


func test_missing_and_too_big_texts_are_not_ok() -> void:
	_a.fetch_text(_a.releases_url(), 1000)
	await _serve(func() -> bool: return _text.size() == 1)
	assert_bool(bool((_text[0] as Array)[1])).is_false()
	_pages["/releases"] = "x".repeat(5000).to_utf8_buffer()
	_a.fetch_text(_a.releases_url(), 1000)
	await _serve(func() -> bool: return _text.size() == 2)
	assert_bool(bool((_text[1] as Array)[1])).is_false()


func test_nobody_there() -> void:
	_server.stop()
	_a.fetch_text(_a.releases_url(), 1000)
	var t0: int = Time.get_ticks_msec()
	while _text.is_empty() and Time.get_ticks_msec() - t0 < 12000:
		await get_tree().process_frame
	assert_bool(bool((_text[0] as Array)[1])).is_false()


## 받기 → 해시 확인 → 풀기까지 진짜 파일로
func test_a_package_is_downloaded_and_unpacked() -> void:
	var zip_path: String = "user://test/update/web/p.zip"
	var z := ZIPPacker.new()
	z.open(zip_path)
	for n: String in ["BoKo/BoKo.exe", "BoKo/BoKo.pck"]:
		z.start_file(n)
		z.write_file(n.to_utf8_buffer())
		z.close_file()
	z.close()
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(zip_path)
	_pages["/download/core-v9.0.0/p.zip"] = bytes
	_a.download(_a.file_url("9.0.0", "p.zip"), "p.zip", bytes.size())
	await _serve(func() -> bool: return not _ended.is_empty())
	assert_str(String(_ended[0])).is_empty()
	_a.unpack("p.zip", FileAccess.get_sha256(zip_path))
	await _serve(func() -> bool: return not _unpacked.is_empty())
	assert_str(String(_unpacked[0])).is_empty()
	assert_str(FileAccess.get_file_as_string(WebUpdateAdapter.ROOT + WebUpdateAdapter.STAGE + "BoKo.exe")).is_equal("BoKo/BoKo.exe")
	_a.clean_up()
	assert_bool(DirAccess.dir_exists_absolute(WebUpdateAdapter.ROOT + WebUpdateAdapter.STAGE)).is_false()


## 바꾸는 중에 아이가 게임을 또 켜면 쓰고 있는 파일을 치우지 않는다. 오래된 쪽지(도중에 꺼진 컴퓨터)는 치운다
func test_a_running_change_is_left_alone() -> void:
	var stage: String = WebUpdateAdapter.ROOT + WebUpdateAdapter.STAGE + "BoKo.exe"
	var fresh: String = EXE_DIR + "/BoKo.exe.new"
	var clock := FakeClock.new()
	var a: WebUpdateAdapter = _adapter(&"windows", PackedStringArray(), clock)
	for age: int in [5, WebUpdateAdapter.WORKING_SEC + 60]:
		_put(stage, "new")
		_put(fresh, "new")
		_put(UpdateFinishJob.NOTE, JSON.stringify({"code": UpdateFinishJob.STARTED, "files": ["BoKo.exe"]}))
		clock.set_unix(int(FileAccess.get_modified_time(UpdateFinishJob.NOTE)) + age)
		a.clean_up()
		assert_bool(FileAccess.file_exists(stage)).override_failure_message("stage after %d s" % age).is_equal(age == 5)
		assert_bool(FileAccess.file_exists(fresh)).override_failure_message(".new after %d s" % age).is_equal(age == 5)
	assert_bool(FileAccess.file_exists(EXE_DIR + "/BoKo.exe")).is_true()
	a.close()


func test_a_short_download_is_a_failure() -> void:
	_pages["/download/core-v9.0.0/p.zip"] = "short".to_utf8_buffer()
	_a.download(_a.file_url("9.0.0", "p.zip"), "p.zip", 500)
	await _serve(func() -> bool: return not _ended.is_empty())
	assert_str(String(_ended[0])).is_equal("download_failed")


func test_signatures() -> void:
	var payload: String = '{"version": "9.0.0", "말": "한글"}'
	var good: String = Marshalls.raw_to_base64(Crypto.new().sign(HashingContext.HASH_SHA256, payload.sha256_buffer(), _key))
	assert_bool(_a.is_signed(payload, good)).is_true()
	assert_bool(_a.is_signed(payload + " ", good)).is_false()
	assert_bool(_a.is_signed(payload, "")).is_false()
	var other: String = good.left(10) + ("A" if good[10] != "A" else "B") + good.substr(11)
	for bad: String in ["AAAA", other, "A" + good, good + "\n", "한글글자", "====", "=".repeat(8), "A".repeat(4096)]:
		assert_bool(_a.is_signed(payload, bad)).override_failure_message(bad.left(40)).is_false()


## 게임에 든 공개 열쇠가 읽히고, 다른 열쇠의 서명은 받지 않는다. 묻는 곳은 https의 우리 저장소뿐
func test_the_shipped_feed() -> void:
	var feed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://core/data/update/update_feed.json"))
	assert_str(String(feed["releases_url"])).starts_with("https://api.github.com/repos/xgeekover/BoKo/releases")
	assert_str(String(feed["download_base"])).is_equal("https://github.com/xgeekover/BoKo/releases/download/")
	var key := CryptoKey.new()
	assert_int(key.load_from_string(String(feed["public_key"]), true)).is_equal(OK)
	assert_bool(key.is_public_only()).is_true()
	assert_str(String(feed["public_key"])).not_contains("PRIVATE")
	var logs: Array[LogSinkPort] = [MemoryLogSink.new()]
	var real := WebUpdateAdapter.new(feed, self, FakePlatform.new(), SystemClock.new(), BokoLog.new(logs, BokoLog.Level.INFO))
	var payload: String = "{}"
	assert_bool(real.is_signed(payload, Marshalls.raw_to_base64(Crypto.new().sign(HashingContext.HASH_SHA256, payload.sha256_buffer(), _key)))).is_false()


func test_where_the_game_can_update_itself() -> void:
	assert_str(String(_a.install_block())).is_empty()
	assert_bool(FileAccess.file_exists(EXE_DIR + "/" + WebUpdateAdapter.PROBE)).is_false()
	assert_str(String(_adapter(&"macos").install_block())).is_equal("not_here")
	assert_str(String(_adapter(&"linux").install_block())).is_equal("not_here")
	DirAccess.remove_absolute(EXE_DIR + "/BoKo.pck")
	assert_str(String(_a.install_block())).is_equal("not_here")


func test_the_last_result_comes_from_the_arguments() -> void:
	assert_str(String(_a.last_result())).is_empty()
	assert_str(String(_adapter(&"windows", PackedStringArray(["--updated"])).last_result())).is_equal("updated")
	assert_str(String(_adapter(&"windows", PackedStringArray(["--update-failed"])).last_result())).is_equal("failed")
