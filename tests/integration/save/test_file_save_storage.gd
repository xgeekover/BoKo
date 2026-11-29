extends GdUnitTestSuite
## FileSaveStorage — 실제 파일(ARCHITECTURE §5.4 표, ADR-0007 결정 2, TEST_PLAN SD-T21~T23·T27). 대역 아님(실물).
## 테스트 루트 user://test/sd_storage/ (DT-5 — 테스트 전후 비움, CI는 격리 HOME). 재시도 간격은 FakeClock.sleep_ms로 기록만 한다
## (실제로 기다리지 않는다 — DT-2). 실패 주입 = FileSaveStorage.set_fault_injector(테스트 훅).
## 불러오기 확인에 쓰는 SaveManager도 실물(FakeClock·MemoryLogSink만 대역).

const ROOT := "user://test/sd_storage/"
const SLOT := &"slot_1"
const T0 := 1795833600

var _clock: FakeClock
var _sink: MemoryLogSink
var _logger: BokoLog


func before_test() -> void:
	_wipe(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT)
	_clock = FakeClock.new(T0)
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)


func after_test() -> void:
	_wipe(ROOT)
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())).is_empty()


## 숨김 파일까지 지운다(DirAccess.get_files_at은 숨김 파일을 뺀다 — 남은 파일이 다음 실행을 오염시키지 않게).
static func _wipe(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var d := DirAccess.open(path)
	d.include_hidden = true
	for f: String in d.get_files():
		DirAccess.remove_absolute(path.path_join(f))
	for sub: String in d.get_directories():
		_wipe(path.path_join(sub))
	DirAccess.remove_absolute(path)


static func _read(rel: String) -> String:
	return FileAccess.get_file_as_string(ROOT + rel)


static func _exists(rel: String) -> bool:
	return FileAccess.file_exists(ROOT + rel)


static func _save_text(coins: int) -> String:
	var s := SaveData.create_default(T0)
	s.coins = coins
	return JSON.stringify(s.to_dict(), "  ")


func _storage() -> FileSaveStorage:
	return FileSaveStorage.new(ROOT, _clock.sleep_ms)


func _manager(storage: SaveStoragePort) -> SaveManager:
	return SaveManager.new(storage, _clock, EventManager.new(), _logger)


## A(1) → B(2)를 차례로 쓴 상태: PRIMARY = B, BACKUP = A.
func _two_saves(st: FileSaveStorage) -> void:
	assert_int(st.write_text_atomic(SLOT, _save_text(1), SaveStoragePort.FP_ABSENT)).is_equal(OK)
	assert_int(st.write_text_atomic(SLOT, _save_text(2), st.get_fingerprint(SLOT))).is_equal(OK)


## @test-id SD-T21
func test_atomic_write_sequence() -> void:
	var st := _storage()
	var steps: Array = []
	st.set_fault_injector(func(step: StringName) -> Error:
		steps.append(String(step))
		return OK
	)
	assert_str(st.get_fingerprint(SLOT)).is_equal(SaveStoragePort.FP_ABSENT)
	var a := _save_text(1)
	var b := _save_text(2)
	assert_int(st.write_text_atomic(SLOT, a, SaveStoragePort.FP_ABSENT)).is_equal(OK)
	assert_str(_read("saves/slot_1.json")).is_equal(a)
	assert_bool(_exists("saves/slot_1.json.bak")).is_false()
	assert_bool(_exists("saves/slot_1.json.tmp")).is_false()
	assert_array(steps).is_equal(["write_tmp", "verify_tmp", "temp_to_primary"])   # PRIMARY가 없으면 3·4 건너뜀
	# 지문 = "<size>:<modified_unix>:<sha256 hex>"
	var fp1 := st.get_fingerprint(SLOT)
	var parts := fp1.split(":")
	assert_int(parts.size()).is_equal(3)
	assert_int(parts[0].to_int()).is_equal(a.to_utf8_buffer().size())
	assert_int(parts[1].to_int()).is_equal(FileAccess.get_modified_time(ROOT + "saves/slot_1.json"))
	assert_str(parts[2]).is_equal(FileSaveStorage.sha256_hex(a.to_utf8_buffer()))
	# 두 번째 저장: 본 = 새 내용, bak = 이전, tmp 없음
	steps.clear()
	assert_int(st.write_text_atomic(SLOT, b, fp1)).is_equal(OK)
	assert_str(_read("saves/slot_1.json")).is_equal(b)
	assert_str(_read("saves/slot_1.json.bak")).is_equal(a)
	assert_bool(_exists("saves/slot_1.json.tmp")).is_false()
	assert_array(steps).is_equal(["write_tmp", "verify_tmp", "primary_to_backup", "temp_to_primary"])
	# 다시 읽어 확인
	var rr := st.read_text(SLOT)
	assert_str(String(rr.status)).is_equal("ok")
	assert_str(rr.text).is_equal(b)
	assert_int(rr.modified_unix).is_equal(FileAccess.get_modified_time(ROOT + "saves/slot_1.json"))
	assert_str(st.read_text(SLOT, SaveStoragePort.Copy.BACKUP).text).is_equal(a)
	assert_str(String(st.read_text(SLOT, SaveStoragePort.Copy.TEMP).status)).is_equal("not_found")
	assert_bool(st.exists(SLOT, SaveStoragePort.Copy.BACKUP)).is_true()
	assert_bool(st.exists(SLOT, SaveStoragePort.Copy.TEMP)).is_false()
	# 세 번째: 옛 BACKUP을 먼저 지운다(3단계)
	steps.clear()
	var c := _save_text(3)
	assert_int(st.write_text_atomic(SLOT, c, st.get_fingerprint(SLOT))).is_equal(OK)
	assert_array(steps).is_equal(["write_tmp", "verify_tmp", "delete_backup", "primary_to_backup", "temp_to_primary"])
	assert_str(_read("saves/slot_1.json.bak")).is_equal(b)
	# 2단계(다시 읽어 확인) 실패 = TEMP 지우고 중단, PRIMARY·BACKUP 그대로
	st.set_fault_injector(func(step: StringName) -> Error: return ERR_FILE_CORRUPT if step == &"verify_tmp" else OK)
	assert_int(st.write_text_atomic(SLOT, _save_text(4), st.get_fingerprint(SLOT))).is_equal(ERR_FILE_CANT_WRITE)
	assert_str(_read("saves/slot_1.json")).is_equal(c)
	assert_str(_read("saves/slot_1.json.bak")).is_equal(b)
	assert_bool(_exists("saves/slot_1.json.tmp")).is_false()
	# 지문이 다르면(옛 지문) 아무것도 바꾸지 않고 ERR_FILE_ALREADY_IN_USE
	st.set_fault_injector(Callable())
	assert_int(st.write_text_atomic(SLOT, _save_text(5), fp1)).is_equal(ERR_FILE_ALREADY_IN_USE)
	assert_str(_read("saves/slot_1.json")).is_equal(c)
	assert_bool(_exists("saves/slot_1.json.tmp")).is_false()
	# 설정 문서 이름 = 루트의 settings.json
	assert_int(st.write_text_atomic(&"settings", "{}", SaveStoragePort.FP_UNCHECKED)).is_equal(OK)
	assert_str(_read("settings.json")).is_equal("{}")


## @test-id SD-T22
func test_interrupted_write_recoverable() -> void:
	# (가) "tmp만 씀" — 새 내용을 TEMP에 쓴 뒤 멈춤(3단계 옛 BACKUP 삭제가 끝내 실패): PRIMARY(B) 그대로 + TEMP(C)
	var st := _storage()
	_two_saves(st)
	st.set_fault_injector(func(step: StringName) -> Error: return ERR_FILE_CANT_WRITE if step == &"delete_backup" else OK)
	assert_int(st.write_text_atomic(SLOT, _save_text(3), st.get_fingerprint(SLOT))).is_equal(ERR_FILE_CANT_WRITE)
	assert_str(_read("saves/slot_1.json")).is_equal(_save_text(2))
	assert_str(_read("saves/slot_1.json.tmp")).is_equal(_save_text(3))
	var sm := _manager(_storage())
	var r := sm.load_or_create()
	assert_str(String(r.status)).is_equal("loaded")      # 직전 정상본(PRIMARY)
	assert_int(sm.get_data().coins).is_equal(2)
	sm.get_data().coins = 4
	assert_int(sm.save_now(&"test")).is_equal(OK)         # 다음 쓰기의 1단계가 TEMP를 덮는다
	assert_str(_read("saves/slot_1.json")).contains("\"coins\": 4")
	assert_bool(_exists("saves/slot_1.json.tmp")).is_false()
	# (나) "본→bak 이동 직후" 멈춤(5단계 TEMP → PRIMARY 실패): PRIMARY 없음 · BACKUP(B) · TEMP(C)
	before_test()
	var st2 := _storage()
	_two_saves(st2)
	st2.set_fault_injector(func(step: StringName) -> Error: return ERR_FILE_CANT_WRITE if step == &"temp_to_primary" else OK)
	assert_int(st2.write_text_atomic(SLOT, _save_text(3), st2.get_fingerprint(SLOT))).is_equal(ERR_FILE_CANT_WRITE)
	assert_bool(_exists("saves/slot_1.json")).is_false()
	assert_str(_read("saves/slot_1.json.bak")).is_equal(_save_text(2))
	assert_str(_read("saves/slot_1.json.tmp")).is_equal(_save_text(3))
	var sm2 := _manager(_storage())
	var r2 := sm2.load_or_create()
	assert_str(String(r2.status)).is_equal("recovered_tmp")   # 가장 새로운 정상본 — 손실 0
	assert_int(sm2.get_data().coins).is_equal(3)
	assert_str(r2.notice_key).is_equal("")                     # 손상이 아니라 중단 — 안내 없음
	assert_str(_read("saves/slot_1.json")).contains("\"coins\": 3")   # PRIMARY로 되살림
	assert_bool(_exists("saves/slot_1.json.tmp")).is_false()


## @test-id SD-T23
func test_save_root_isolated() -> void:
	const TEST_ROOT := "user://test/sd/"
	var real_paths := ["user://saves/slot_1.json", "user://saves/slot_1.json.bak", "user://settings.json"]
	var before := {}
	for p: String in real_paths:
		before[p] = [FileAccess.file_exists(p), FileAccess.get_modified_time(p) if FileAccess.file_exists(p) else 0]
	var real_saves_dir_existed := DirAccess.dir_exists_absolute("user://saves")
	_wipe(TEST_ROOT)
	var config := AppConfig.new()
	config.save_root = TEST_ROOT
	var st := FileSaveStorage.new(config.save_root, _clock.sleep_ms)
	var sm := _manager(st)
	sm.load_or_create()
	sm.get_data().coins = 12
	assert_int(sm.save_now(&"test")).is_equal(OK)
	sm.get_data().coins = 13
	assert_int(sm.save_now(&"test")).is_equal(OK)
	var platform := FakePlatform.new()
	var svc := SettingsService.new(st, null, platform, EventManager.new(), _logger)
	svc.load_or_default()
	assert_bool(svc.set_value(&"audio", &"music", 0.1).ok).is_true()
	# 테스트 루트에만 파일이 생긴다
	assert_bool(FileAccess.file_exists(TEST_ROOT + "saves/slot_1.json")).is_true()
	assert_bool(FileAccess.file_exists(TEST_ROOT + "saves/slot_1.json.bak")).is_true()
	assert_bool(FileAccess.file_exists(TEST_ROOT + "settings.json")).is_true()
	# 진짜 user://saves/·user://settings.json에는 생성·변경 0
	for p: String in real_paths:
		var now_state := [FileAccess.file_exists(p), FileAccess.get_modified_time(p) if FileAccess.file_exists(p) else 0]
		assert_bool(now_state == before[p]).override_failure_message("real save path touched: " + p).is_true()
	assert_bool(DirAccess.dir_exists_absolute("user://saves")).is_equal(real_saves_dir_existed)
	_wipe(TEST_ROOT)


## @test-id SD-T27
func test_atomic_write_retries_and_failure_states() -> void:
	for step: StringName in [&"delete_backup", &"primary_to_backup", &"temp_to_primary"]:
		# ① 2번 실패 후 성공 → 50 ms 간격 재시도로 정상 저장
		before_test()
		var st := _storage()
		_two_saves(st)
		var left := {"n": 2}
		st.set_fault_injector(func(s: StringName) -> Error:
			if s == step and int(left["n"]) > 0:
				left["n"] = int(left["n"]) - 1
				return ERR_FILE_CANT_WRITE
			return OK
		)
		_clock.sleeps.clear()
		assert_int(st.write_text_atomic(SLOT, _save_text(3), st.get_fingerprint(SLOT))).override_failure_message(String(step)).is_equal(OK)
		assert_array(_clock.sleeps).override_failure_message(String(step)).is_equal([50, 50])
		assert_str(_read("saves/slot_1.json")).is_equal(_save_text(3))
		assert_str(_read("saves/slot_1.json.bak")).is_equal(_save_text(2))
		assert_bool(_exists("saves/slot_1.json.tmp")).is_false()
		# ② 4번 연속 실패(최종 실패) → 단계별로 남는 파일·다음 불러오기 = §5.4 표
		before_test()
		var st2 := _storage()
		_two_saves(st2)
		var attempts := {"n": 0}
		st2.set_fault_injector(func(s: StringName) -> Error:
			if s == step:
				attempts["n"] = int(attempts["n"]) + 1
				return ERR_FILE_CANT_WRITE
			return OK
		)
		_clock.sleeps.clear()
		assert_int(st2.write_text_atomic(SLOT, _save_text(3), st2.get_fingerprint(SLOT))).is_equal(ERR_FILE_CANT_WRITE)
		assert_int(int(attempts["n"])).override_failure_message(String(step)).is_equal(4)   # 첫 시도 + 3회
		assert_array(_clock.sleeps).is_equal([50, 50, 50])
		assert_str(_read("saves/slot_1.json.tmp")).is_equal(_save_text(3))   # 새 정상본은 TEMP에 남는다
		var expect_coins := 2
		match step:
			&"delete_backup":   # PRIMARY 그대로 + TEMP(새), BACKUP 그대로
				assert_str(_read("saves/slot_1.json")).is_equal(_save_text(2))
				assert_str(_read("saves/slot_1.json.bak")).is_equal(_save_text(1))
			&"primary_to_backup":   # PRIMARY 그대로 + TEMP(새), 옛 BACKUP은 3단계에서 지워짐
				assert_str(_read("saves/slot_1.json")).is_equal(_save_text(2))
				assert_bool(_exists("saves/slot_1.json.bak")).is_false()
			&"temp_to_primary":   # PRIMARY 없음 · BACKUP(직전) · TEMP(새) → 다음 불러오기가 TEMP — 손실 0
				assert_bool(_exists("saves/slot_1.json")).is_false()
				assert_str(_read("saves/slot_1.json.bak")).is_equal(_save_text(2))
				expect_coins = 3
		var verify := _storage()
		var heal_steps: Array = []
		verify.set_fault_injector(func(s: StringName) -> Error:
			heal_steps.append(String(s))
			return OK
		)
		var sm := _manager(verify)
		var r := sm.load_or_create()
		assert_int(sm.get_data().coins).override_failure_message(String(step)).is_equal(expect_coins)
		if step == &"temp_to_primary":
			assert_str(String(r.status)).is_equal("recovered_tmp")
			# 다음 쓰기(불러오기 안의 복구 쓰기)는 PRIMARY가 없으므로 3·4단계를 건너뛴다
			assert_array(heal_steps).is_equal(["write_tmp", "verify_tmp", "temp_to_primary"])
			assert_str(_read("saves/slot_1.json")).contains("\"coins\": 3")   # 복구 쓰기(updated_at은 지금 시각)
			assert_str(_read("saves/slot_1.json.bak")).is_equal(_save_text(2))   # BACKUP은 남겨 둔다
		else:
			assert_str(String(r.status)).is_equal("loaded")
			assert_array(heal_steps).is_empty()
		sm.get_data().coins = 9
		assert_int(sm.save_now(&"test")).is_equal(OK)
		assert_bool(_exists("saves/slot_1.json.tmp")).is_false()


func test_aside_preserve_names_and_retention() -> void:
	var st := _storage()
	assert_int(st.write_text_atomic(SLOT, _save_text(1), SaveStoragePort.FP_ABSENT)).is_equal(OK)
	# 충돌 사본: 최근 3개만(SM-8), 같은 이름은 갱신
	for t: int in [100, 400, 200, 300]:
		assert_int(st.write_aside(SLOT, "conflict-%d" % t, "c%d" % t)).is_equal(OK)
	assert_int(st.write_aside(SLOT, "conflict-400", "c400b")).is_equal(OK)
	var names := Array(DirAccess.get_files_at(ROOT + "saves"))
	assert_bool(names.has("slot_1.conflict-100.json")).is_false()
	for t: int in [200, 300, 400]:
		assert_bool(names.has("slot_1.conflict-%d.json" % t)).override_failure_message(str(names)).is_true()
	assert_str(_read("saves/slot_1.conflict-400.json")).is_equal("c400b")
	assert_bool(_exists("saves/slot_1.conflict-400.json.tmp")).is_false()
	# 보관 이름: corrupt(지우지 않음) · reset(최근 1) · premigrate(최근 1, .bak 그대로)
	for suffix: String in ["corrupt-10", "corrupt-20", "reset-10", "reset-20", "v1.premigrate.bak", "v2.premigrate.bak"]:
		assert_int(st.preserve_copy(SLOT, SaveStoragePort.Copy.PRIMARY, suffix)).override_failure_message(suffix).is_equal(OK)
	names = Array(DirAccess.get_files_at(ROOT + "saves"))
	for keep: String in ["slot_1.corrupt-10.json", "slot_1.corrupt-20.json", "slot_1.reset-20.json", "slot_1.v2.premigrate.bak"]:
		assert_bool(names.has(keep)).override_failure_message(keep + " " + str(names)).is_true()
	for gone: String in ["slot_1.reset-10.json", "slot_1.v1.premigrate.bak"]:
		assert_bool(names.has(gone)).override_failure_message(gone).is_false()
	assert_str(_read("saves/slot_1.corrupt-10.json")).is_equal(_save_text(1))
	# 없는 사본 보관 = ERR_FILE_NOT_FOUND, 이상한 이름 = ERR_INVALID_PARAMETER(경로 조각 차단)
	assert_int(st.preserve_copy(SLOT, SaveStoragePort.Copy.TEMP, "corrupt-30")).is_equal(ERR_FILE_NOT_FOUND)
	assert_int(st.write_aside(SLOT, "../escape", "x")).is_equal(ERR_INVALID_PARAMETER)
	assert_int(st.write_aside(&"../escape", "conflict-1", "x")).is_equal(ERR_INVALID_PARAMETER)
	assert_int(st.write_text_atomic(&"Bad/Doc", "x", SaveStoragePort.FP_ABSENT)).is_equal(ERR_INVALID_PARAMETER)
	assert_bool(FileAccess.file_exists("user://test/escape.json")).is_false()


func test_unchecked_only_for_settings_and_read_limits() -> void:
	var st := FileSaveStorage.new(ROOT, _clock.sleep_ms, 64)
	assert_int(st.write_text_atomic(SLOT, "{}", SaveStoragePort.FP_UNCHECKED)).is_equal(ERR_INVALID_PARAMETER)
	assert_bool(_exists("saves/slot_1.json")).is_false()
	assert_bool(_exists("saves/slot_1.json.tmp")).is_false()
	assert_int(st.write_text_atomic(&"settings", "{\"a\":1}", SaveStoragePort.FP_UNCHECKED)).is_equal(OK)
	assert_int(st.write_text_atomic(&"settings", "{\"a\":2}", SaveStoragePort.FP_UNCHECKED)).is_equal(OK)   # 있는 파일도 대조 없이
	assert_str(_read("settings.json")).is_equal("{\"a\":2}")
	assert_str(String(st.read_text(SLOT).status)).is_equal("not_found")
	assert_int(st.write_text_atomic(SLOT, "x".repeat(65), SaveStoragePort.FP_ABSENT)).is_equal(OK)
	assert_str(String(st.read_text(SLOT).status)).is_equal("too_large")   # 크기부터 본다(§1.5)
	assert_str(String(st.read_text(&"../x").status)).is_equal("io_error")
	assert_str(st.get_fingerprint(&"../x")).is_equal(SaveStoragePort.FP_UNREADABLE)


## F-01(수정 라운드 FX-1) 실제 파일: 세 사본이 모두 손상이면 셋 다 보관(바이트 그대로)한 뒤 새 저장을 PRIMARY에 쓴다 —
## 되살리기 쓰기의 1단계(TEMP 덮기)·3단계(옛 BACKUP 삭제)가 읽지 못한 파일을 지우지 않게.
func test_every_unreadable_copy_preserved_on_disk() -> void:
	DirAccess.make_dir_recursive_absolute(ROOT + "saves")
	for pair: Array in [["saves/slot_1.json", "bad-primary"], ["saves/slot_1.json.tmp", "bad-tmp"], ["saves/slot_1.json.bak", "bad-bak"]]:
		var f := FileAccess.open(ROOT + String(pair[0]), FileAccess.WRITE)
		f.store_string(String(pair[1]))
		f.close()
	_clock.set_unix(T0 + 5)
	var r := _manager(_storage()).load_or_create()
	assert_str(String(r.status)).is_equal("created_after_corrupt")
	var t := T0 + 5
	assert_array(Array(r.preserved)).is_equal(["slot_1.corrupt-%d.json" % t, "slot_1.corrupt-%d-tmp.json" % t,
			"slot_1.corrupt-%d-bak.json" % t])
	assert_str(_read("saves/slot_1.corrupt-%d.json" % t)).is_equal("bad-primary")
	assert_str(_read("saves/slot_1.corrupt-%d-tmp.json" % t)).is_equal("bad-tmp")
	assert_str(_read("saves/slot_1.corrupt-%d-bak.json" % t)).is_equal("bad-bak")
	assert_bool(_exists("saves/slot_1.json.tmp")).is_false()
	var j := JSON.new()
	assert_int(j.parse(_read("saves/slot_1.json"))).is_equal(OK)   # 새 저장(되살리기 쓰기)
	assert_str(String((j.data as Dictionary)["format"])).is_equal("boko.save")


## C-2를 받치는 읽기 재시도(수정 라운드 FX-1 — 검토 A-04 "읽기에는 재시도가 없다"): 있는 파일이 잠깐 열리지 않으면(백신·색인기)
## 50 ms 간격 최대 3회 다시 연다 — 실제 권한으로 만들고, 기다리기 Callable 안에서 권한을 되돌려 "잠깐"을 흉내(실제로 기다리지 않는다).
func test_read_open_retries_transient_failure() -> void:
	var st := _storage()
	assert_int(st.write_text_atomic(SLOT, _save_text(4), SaveStoragePort.FP_ABSENT)).is_equal(OK)
	var path := ROOT + "saves/slot_1.json"
	var fp := st.get_fingerprint(SLOT)
	# ① 첫 열기만 실패 → 한 번 기다린 뒤 성공(read_text·get_fingerprint 둘 다)
	var waits: Array[int] = []
	var flaky := FileSaveStorage.new(ROOT, func(ms: int) -> void:
		waits.append(ms)
		FileAccess.set_unix_permissions(path, 420)
	)
	FileAccess.set_unix_permissions(path, 0)
	if FileAccess.open(path, FileAccess.READ) != null:
		FileAccess.set_unix_permissions(path, 420)
		fail("this file system ignores permissions — cannot make slot_1.json unreadable here")
		return
	var rr := flaky.read_text(SLOT)
	assert_str(String(rr.status)).is_equal("ok")
	assert_str(rr.text).is_equal(_save_text(4))
	assert_array(waits).is_equal([FileSaveStorage.RETRY_DELAY_MS])
	waits.clear()
	FileAccess.set_unix_permissions(path, 0)
	assert_str(flaky.get_fingerprint(SLOT)).is_equal(fp)
	assert_array(waits).is_equal([FileSaveStorage.RETRY_DELAY_MS])
	# ② 계속 열리지 않음 → 첫 시도 + 3회 뒤 io_error · FP_UNREADABLE(지문 FP_ABSENT로 착각하지 않는다)
	FileAccess.set_unix_permissions(path, 0)
	_clock.sleeps.clear()
	assert_str(String(st.read_text(SLOT).status)).is_equal("io_error")
	assert_str(st.get_fingerprint(SLOT)).is_equal(SaveStoragePort.FP_UNREADABLE)
	assert_array(_clock.sleeps).is_equal([50, 50, 50, 50, 50, 50])
	FileAccess.set_unix_permissions(path, 420)
	# 0바이트 파일(전원 끊김 흔적)의 지문 — 엔진 오류 줄 없이 빈 입력의 해시
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.close()
	assert_str(st.get_fingerprint(SLOT)).ends_with(":" + "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
