extends GdUnitTestSuite
## 두 인스턴스 덮어쓰기 방지 2층 — 지문 대조·충돌 사본·읽지 않은 상태(ARCHITECTURE §5.4·§5.14.7 SM-7·SM-8·SM-10, ADR-0007 개정,
## TEST_PLAN SD-T25·T28·T29 — R3 AR3-005·AR3-103·AR3-202 회귀).
## 실물: FileSaveStorage(실제 파일, 테스트 루트 user://test/sd_conflict/) + SaveManager + SettingsService.
## 대역: InMemorySaveStorage(SD-T28 ①·②, SD-T29 — 실물과 같은 시나리오를 두 저장소로 돌린다) · FakeClock · FakePlatform(SD-T28 ④
##       잠금 held 주입) · MemoryLogSink.

const ROOT := "user://test/sd_conflict/"
const SLOT := &"slot_1"
const T0 := 1795833600

var _clock: FakeClock
var _sink: MemoryLogSink
var _logger: BokoLog
var _events: EventManager
var _save_failed: Array = []


func before_test() -> void:
	_wipe(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT)
	_clock = FakeClock.new(T0)
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)
	_events = EventManager.new()
	_save_failed = []
	_events.save_failed.connect(func(e: BokoError) -> void: _save_failed.append(e))


func after_test() -> void:
	if FileAccess.file_exists(ROOT + "saves/slot_1.json"):
		FileAccess.set_unix_permissions(ROOT + "saves/slot_1.json", 420)   # 권한을 뺀 테스트가 중간에 끝나도 다음 실행을 막지 않게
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


static func _save_text(coins: int, schema_version: int = 1) -> String:
	var s := SaveData.create_default(T0)
	s.coins = coins
	s.schema_version = schema_version
	return JSON.stringify(s.to_dict(), "  ")


static func _coins_of(text: String) -> int:
	var j := JSON.new()
	if j.parse(text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return -1
	return int(((j.data as Dictionary)["wallet"] as Dictionary)["coins"])


static func _version_of(text: String) -> int:
	var j := JSON.new()
	if j.parse(text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return -1
	return int((j.data as Dictionary)["schema_version"])


## kind = "memory"(InMemorySaveStorage 대역) | "file"(FileSaveStorage 실물 — 루트를 비우고 새로).
func _fresh(kind: String) -> SaveStoragePort:
	if kind == "memory":
		return InMemorySaveStorage.new(_clock)
	_wipe(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT)
	return FileSaveStorage.new(ROOT, _clock.sleep_ms)


## "다른 인스턴스"가 디스크의 사본을 직접 바꿈.
func _external_write(st: SaveStoragePort, copy: SaveStoragePort.Copy, text: String) -> void:
	if st is InMemorySaveStorage:
		(st as InMemorySaveStorage).put_text(SLOT, copy, text)
		return
	DirAccess.make_dir_recursive_absolute(ROOT + "saves")
	var f := FileAccess.open(ROOT + SaveFileNames.copy_name(SLOT, copy), FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _external_remove(st: SaveStoragePort, copy: SaveStoragePort.Copy) -> void:
	if st is InMemorySaveStorage:
		(st as InMemorySaveStorage).remove_copy(SLOT, copy)
		return
	DirAccess.remove_absolute(ROOT + SaveFileNames.copy_name(SLOT, copy))


func _primary_text(st: SaveStoragePort) -> String:
	var rr := st.read_text(SLOT)
	return rr.text if rr.status == &"ok" else ""


func _file_count(st: SaveStoragePort, prefix: String) -> int:
	if st is InMemorySaveStorage:
		return (st as InMemorySaveStorage).count_files("saves/" + prefix)
	var n := 0
	if not DirAccess.dir_exists_absolute(ROOT + "saves"):
		return 0
	for f: String in DirAccess.get_files_at(ROOT + "saves"):
		if f.begins_with(prefix):
			n += 1
	return n


func _manager(st: SaveStoragePort, migrator: SaveMigrator = null) -> SaveManager:
	return SaveManager.new(st, _clock, _events, _logger, migrator)


func _step_1_to_2(d: Dictionary, _now_unix: int) -> Dictionary:
	(d["stats"] as Dictionary)["migrated_marker"] = 1
	return d


## 루트 아래 모든 파일 → [크기, 수정 시각, sha256](바이트 불변 확인용).
func _snapshot(path: String, out: Dictionary) -> Dictionary:
	if not DirAccess.dir_exists_absolute(path):
		return out
	for f: String in DirAccess.get_files_at(path):
		var p := path.path_join(f)
		var bytes := FileAccess.get_file_as_bytes(p)
		out[p] = [bytes.size(), FileAccess.get_modified_time(p), FileSaveStorage.sha256_hex(bytes)]
	for d: String in DirAccess.get_directories_at(path):
		_snapshot(path.path_join(d), out)
	return out


## @test-id SD-T25
func test_write_conflict_saves_copy_not_overwrite() -> void:
	var st := FileSaveStorage.new(ROOT, _clock.sleep_ms)
	assert_int(st.write_text_atomic(SLOT, _save_text(1), SaveStoragePort.FP_ABSENT)).is_equal(OK)
	for t: int in [100, 200, 300]:   # 지난 실행들이 남긴 충돌 사본(최근 3개 규칙 확인용)
		assert_int(st.write_aside(SLOT, "conflict-%d" % t, _save_text(t))).is_equal(OK)
	var sm := _manager(st)
	var detected: Array = []
	var read_only_events: Array = []
	sm.conflict_detected.connect(func(copy_name: String) -> void: detected.append(copy_name))
	sm.read_only_changed.connect(func(v: bool) -> void: read_only_events.append(v))
	assert_str(String(sm.load_or_create().status)).is_equal("loaded")
	# 두 번째 인스턴스 흉내: 디스크의 slot_1.json을 다른 진행으로 바꿔 씀(크기·수정 시각·해시가 달라짐)
	var other := _save_text(999)
	_external_write(st, SaveStoragePort.Copy.PRIMARY, other)
	var other_bytes := FileAccess.get_file_as_bytes(ROOT + "saves/slot_1.json")
	_clock.set_unix(T0 + 500)
	sm.get_data().coins = 7
	assert_int(sm.save_now(&"stage_success")).is_equal(ERR_FILE_ALREADY_IN_USE)
	var name := "slot_1.conflict-%d.json" % (T0 + 500)
	assert_bool(FileAccess.get_file_as_bytes(ROOT + "saves/slot_1.json") == other_bytes).is_true()   # 덮어쓰기 0
	assert_bool(FileAccess.file_exists(ROOT + "saves/" + name)).is_true()
	assert_int(_coins_of(FileAccess.get_file_as_string(ROOT + "saves/" + name))).is_equal(7)   # 이 실행의 메모리 진행
	assert_array(detected).is_equal([name])
	assert_bool(name.contains("/")).is_false()   # 경로가 아니라 이름
	assert_str(sm.get_conflict_copy_name()).is_equal(name)
	assert_bool(sm.is_read_only()).is_true()
	assert_bool(sm.has_conflict()).is_true()
	assert_array(read_only_events).is_equal([true])
	assert_int(_save_failed.size()).is_equal(1)
	assert_str(String((_save_failed[0] as BokoError).code)).is_equal("save_conflict")
	assert_str((_save_failed[0] as BokoError).user_message_key).is_equal("core.parent.save_conflict")
	assert_int(sm.get_data().coins).is_equal(7)
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_conflict")).is_equal(1)
	# 최근 3개만: 가장 오래된 conflict-100이 지워짐
	assert_int(_file_count(st, "slot_1.conflict-")).is_equal(3)
	assert_bool(FileAccess.file_exists(ROOT + "saves/slot_1.conflict-100.json")).is_false()
	# 한 번 더 저장 → 같은 사본 갱신, PRIMARY 그대로, 신호·안내는 다시 나지 않음
	_clock.advance(2000)
	sm.get_data().coins = 8
	assert_int(sm.save_now(&"stage_success")).is_equal(ERR_UNAVAILABLE)   # PRIMARY에는 쓰지 않았다
	assert_bool(FileAccess.get_file_as_bytes(ROOT + "saves/slot_1.json") == other_bytes).is_true()
	assert_int(_coins_of(FileAccess.get_file_as_string(ROOT + "saves/" + name))).is_equal(8)
	assert_int(_file_count(st, "slot_1.conflict-")).is_equal(3)
	assert_array(detected).is_equal([name])
	assert_int(_save_failed.size()).is_equal(1)
	assert_array(read_only_events).is_equal([true])
	# 종료 요청(flush)도 충돌 사본에(SM-9)
	sm.get_data().coins = 9
	sm.mark_dirty(&"runs_total")
	sm.flush()
	assert_int(_coins_of(FileAccess.get_file_as_string(ROOT + "saves/" + name))).is_equal(9)
	assert_bool(FileAccess.get_file_as_bytes(ROOT + "saves/slot_1.json") == other_bytes).is_true()


## @test-id SD-T28
func test_unloaded_or_empty_fingerprint_never_overwrites() -> void:
	# ① load_or_create() 전 — 외부 API 6개: 쓰기 0, WARN not_loaded 1회(InMemorySaveStorage 대역 — 호출 기록)
	var mem := InMemorySaveStorage.new(_clock)
	mem.put_text(SLOT, SaveStoragePort.Copy.PRIMARY, _save_text(5))
	var sm := _manager(mem)
	sm.mark_dirty(&"runs_total")
	sm.put_draft(&"adventure_island.s01", {"format": "boko.program", "schema_version": 1, "next_node_seq": 1,
			"variables": [], "functions": [], "main": []})
	sm.set_last_location(&"adventure_island", &"NpcPip")
	assert_int(sm.save_now(&"stage_success")).is_equal(ERR_UNAVAILABLE)
	assert_int(sm.flush()).is_equal(OK)
	var reset := sm.reset_progress()
	assert_bool(reset.ok).is_false()
	assert_int(int(reset.error.args.get("error", OK))).is_equal(ERR_UNAVAILABLE)
	sm.poll()
	assert_bool(sm.is_loaded()).is_false()
	assert_int(mem.write_attempts).is_equal(0)
	assert_int(mem.ops.size()).is_equal(0)   # 읽기조차 없다
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"not_loaded")).is_equal(1)
	# ② 포트 직접 — 두 구현이 같은 의미(실물 FileSaveStorage · 대역 InMemorySaveStorage)
	for kind: String in ["file", "memory"]:
		var st := _fresh(kind)
		var existing := _save_text(1)
		_external_write(st, SaveStoragePort.Copy.PRIMARY, existing)
		assert_int(st.write_text_atomic(SLOT, _save_text(2), "")).override_failure_message(kind).is_equal(ERR_FILE_ALREADY_IN_USE)
		assert_str(_primary_text(st)).is_equal(existing)
		assert_bool(st.exists(SLOT, SaveStoragePort.Copy.TEMP)).is_false()
		assert_int(st.write_text_atomic(SLOT, _save_text(2), SaveStoragePort.FP_ABSENT)).is_equal(ERR_FILE_ALREADY_IN_USE)
		assert_int(st.write_text_atomic(SLOT, _save_text(2), SaveStoragePort.FP_UNCHECKED)).is_equal(ERR_INVALID_PARAMETER)
		assert_str(_primary_text(st)).is_equal(existing)
		assert_int(st.write_text_atomic(&"settings", "{}", SaveStoragePort.FP_UNCHECKED)).override_failure_message(kind).is_equal(OK)
		_external_remove(st, SaveStoragePort.Copy.PRIMARY)
		assert_int(st.write_text_atomic(SLOT, _save_text(3), "")).override_failure_message(kind).is_equal(OK)   # 없으면 만든다
		assert_int(_coins_of(_primary_text(st))).is_equal(3)
	# ③ 파일 없이 시작(created_new, 지문 = FP_ABSENT) → 그사이 다른 인스턴스가 slot_1.json을 만듦 → 덮어쓰기 0, 충돌 사본
	var st3 := _fresh("file")
	var sm3 := _manager(st3)
	assert_str(String(sm3.load_or_create().status)).is_equal("created_new")
	assert_str(st3.get_fingerprint(SLOT)).is_equal(SaveStoragePort.FP_ABSENT)
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "saves")).is_false()   # 불러오기 안에서 쓰지 않았다
	var other := _save_text(444)
	_external_write(st3, SaveStoragePort.Copy.PRIMARY, other)
	sm3.get_data().coins = 3
	assert_int(sm3.save_now(&"stage_success")).is_equal(ERR_FILE_ALREADY_IN_USE)
	assert_str(_primary_text(st3)).is_equal(other)
	assert_bool(sm3.has_conflict()).is_true()
	assert_int(_file_count(st3, "slot_1.conflict-")).is_equal(1)
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_conflict")).is_equal(1)
	# ④ 잠금 held(두 번째 실행, LK-5 — FakePlatform 주입): 저장·설정을 읽지 않은 채 T16(flush → release) → 바이트 0
	var st4 := _fresh("file")
	assert_int(st4.write_text_atomic(SLOT, _save_text(10), SaveStoragePort.FP_ABSENT)).is_equal(OK)   # 첫 인스턴스(A)의 파일들
	assert_int(st4.write_text_atomic(SLOT, _save_text(11), st4.get_fingerprint(SLOT))).is_equal(OK)
	assert_int(st4.write_text_atomic(&"settings", JSON.stringify(SettingsData.create_default("ko").to_dict()),
			SaveStoragePort.FP_UNCHECKED)).is_equal(OK)
	var before := _snapshot(ROOT.trim_suffix("/"), {})
	var platform := FakePlatform.with_lock(&"held")
	var lock := platform.acquire_instance_lock(ROOT)
	assert_str(String(lock.status)).is_equal("held")
	var b_save := _manager(st4)                     # B — App.boot은 held면 load_or_create·load_or_default를 부르지 않는다
	var b_settings := SettingsService.new(st4, null, platform, _events, _logger)
	b_save.mark_dirty(&"runs_total")
	assert_bool(b_settings.set_value(&"audio", &"master", 0.1).has_error_code(&"not_loaded")).is_true()
	assert_int(b_save.flush()).is_equal(OK)         # T16
	platform.release_instance_lock()
	assert_int(platform.release_calls).is_equal(1)
	assert_bool(_snapshot(ROOT.trim_suffix("/"), {}) == before).override_failure_message("B touched A's files").is_true()
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"not_loaded")).is_equal(2)   # SaveManager 1 + SettingsService 1


## @test-id SD-T29
func test_migration_and_recovery_writes_keep_fingerprint() -> void:
	for kind: String in ["memory", "file"]:
		# ① 옛 schema_version(v1) → 테스트 전용 단계 v1→v2 → 불러오기 안의 마이그레이션 쓰기가 PRIMARY에 성공
		var st := _fresh(kind)
		var migrator := SaveMigrator.new(2, {1: _step_1_to_2})
		_external_write(st, SaveStoragePort.Copy.PRIMARY, _save_text(21, 1))
		var sm := _manager(st, migrator)
		var detected: Array = []
		sm.conflict_detected.connect(func(n: String) -> void: detected.append(n))
		var r := sm.load_or_create()
		assert_int(r.migrated_from).override_failure_message(kind).is_equal(1)
		assert_int(_version_of(_primary_text(st))).override_failure_message(kind).is_equal(2)   # PRIMARY = 현재 버전
		assert_int(_file_count(st, "slot_1.v1.premigrate.bak")).is_equal(1)
		assert_bool(sm.has_conflict()).override_failure_message(kind).is_false()
		assert_bool(sm.is_read_only()).is_false()
		assert_int(_file_count(st, "slot_1.conflict-")).is_equal(0)
		# ② 이어서 일반 저장이 PRIMARY에(충돌 사본 0) → 다시 실행 흉내(같은 저장소, 새 SaveManager) → loaded, 저장 OK
		sm.get_data().coins = 22
		assert_int(sm.save_now(&"test")).override_failure_message(kind).is_equal(OK)
		assert_int(_coins_of(_primary_text(st))).is_equal(22)
		assert_array(detected).is_empty()
		var sm2 := _manager(st, migrator)
		var r2 := sm2.load_or_create()
		assert_str(String(r2.status)).is_equal("loaded")
		assert_int(r2.migrated_from).is_equal(0)
		sm2.get_data().coins = 23
		assert_int(sm2.save_now(&"test")).is_equal(OK)
		assert_int(_coins_of(_primary_text(st))).is_equal(23)
		assert_int(_file_count(st, "slot_1.conflict-")).is_equal(0)
		# ③ 복구 세 갈래 뒤 첫 save_now = OK, 충돌 0
		var setups := {
			"recovered_tmp": [["garbage"], [_save_text(5)], []],
			"recovered_backup": [["garbage"], ["garbage"], [_save_text(4)]],
			"created_after_corrupt": [["garbage"], ["garbage"], ["garbage"]],
		}
		for expected: String in setups.keys():
			var st3 := _fresh(kind)
			var files: Array = setups[expected]
			var copies := [SaveStoragePort.Copy.PRIMARY, SaveStoragePort.Copy.TEMP, SaveStoragePort.Copy.BACKUP]
			for i: int in range(3):
				for text: String in (files[i] as Array):
					_external_write(st3, copies[i], text)
			var sm3 := _manager(st3)
			assert_str(String(sm3.load_or_create().status)).override_failure_message(kind + " " + expected).is_equal(expected)
			sm3.get_data().coins = 77
			assert_int(sm3.save_now(&"test")).override_failure_message(kind + " " + expected).is_equal(OK)
			assert_int(_coins_of(_primary_text(st3))).is_equal(77)
			assert_bool(sm3.has_conflict()).is_false()
			assert_int(_file_count(st3, "slot_1.conflict-")).is_equal(0)
		# ④ 음성 대조: 마이그레이션 쓰기 뒤 다른 인스턴스가 PRIMARY를 바꿈 → 지문 대조가 꺼지지 않았으므로 충돌
		var st4 := _fresh(kind)
		_external_write(st4, SaveStoragePort.Copy.PRIMARY, _save_text(30, 1))
		var sm4 := _manager(st4, migrator)
		assert_int(sm4.load_or_create().migrated_from).is_equal(1)
		var other := _save_text(31, 2)
		_external_write(st4, SaveStoragePort.Copy.PRIMARY, other)
		sm4.get_data().coins = 32
		assert_int(sm4.save_now(&"test")).override_failure_message(kind).is_equal(ERR_FILE_ALREADY_IN_USE)
		assert_str(_primary_text(st4)).is_equal(other)
		assert_bool(sm4.has_conflict()).is_true()
		assert_int(_file_count(st4, "slot_1.conflict-")).is_equal(1)
		assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_conflict")).is_equal(1)
		# ⑤ 포트 직접: FP_UNREADABLE = 언제나 불일치(파일 있음·없음) → 쓰기 0
		var st5 := _fresh(kind)
		assert_int(st5.write_text_atomic(SLOT, _save_text(1), SaveStoragePort.FP_UNREADABLE)).is_equal(ERR_FILE_ALREADY_IN_USE)
		assert_bool(st5.exists(SLOT)).override_failure_message(kind).is_false()
		_external_write(st5, SaveStoragePort.Copy.PRIMARY, _save_text(2))
		assert_int(st5.write_text_atomic(SLOT, _save_text(3), SaveStoragePort.FP_UNREADABLE)).is_equal(ERR_FILE_ALREADY_IN_USE)
		assert_int(_coins_of(_primary_text(st5))).is_equal(2)
		assert_bool(st5.exists(SLOT, SaveStoragePort.Copy.TEMP)).is_false()
	# 대역에서 읽지 못하는 PRIMARY → 지문 FP_UNREADABLE → 덮어쓰지 않는다. 수정 라운드 C-2(검토 A-04): "열 수 없음 ≠ 충돌" —
	# 이번 쓰기는 SM-5(ERR_FILE_CANT_OPEN, 충돌 사본 0). 다시 열리면 그 파일은 남이 만든 것이므로 그때 지문 대조가 충돌로 잡는다.
	var mem := InMemorySaveStorage.new(_clock)
	var sm6 := _manager(mem)
	sm6.load_or_create()
	var foreign := _save_text(50)
	mem.put_text(SLOT, SaveStoragePort.Copy.PRIMARY, foreign)
	mem.set_unreadable(SLOT)
	assert_str(mem.get_fingerprint(SLOT)).is_equal(SaveStoragePort.FP_UNREADABLE)
	assert_int(sm6.save_now(&"test")).is_equal(ERR_FILE_CANT_OPEN)
	assert_bool(sm6.has_conflict()).is_false()
	assert_str(mem.get_text(SLOT)).is_equal(foreign)   # 덮어쓰기 0
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"save", &"save_write_failed")).is_equal(1)
	mem.set_unreadable(SLOT, SaveStoragePort.Copy.PRIMARY, false)
	assert_int(sm6.save_now(&"test")).is_equal(ERR_FILE_ALREADY_IN_USE)
	assert_bool(sm6.has_conflict()).is_true()
	assert_str(mem.get_text(SLOT)).is_equal(foreign)
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_conflict")).is_equal(1)


# ---------------------------------------------------------------- 수정 라운드 FX-1 회귀(검토 A-02 — 계약 변경 C-1)

## 쓰기 실패를 한 번 주입한다: 대역 = fail_next_write(1단계 실패와 같은 상태), 실물 = 1단계(TEMP 쓰기) 1회 실패.
func _fail_next_write(st: SaveStoragePort) -> void:
	if st is InMemorySaveStorage:
		(st as InMemorySaveStorage).fail_next_write()
		return
	var once := [true]
	(st as FileSaveStorage).set_fault_injector(func(step: StringName) -> Error:
		if step == &"write_tmp" and bool(once[0]):
			once[0] = false
			return ERR_FILE_CANT_WRITE
		return OK
	)


## A가 불러온 뒤 다른 인스턴스 B가 PRIMARY를 바꾸고, A의 다음 쓰기가 지문 대조 전(1단계)에 실패한다 → A가 B의 지문을 기억하면
## A의 그다음 저장이 B의 진행을 충돌 사본 없이 덮는다. C-1: 실패 뒤에는 디스크 내용이 방금 쓰려던 바이트와 같을 때만 다시 기억한다.
func test_failed_write_does_not_adopt_foreign_fingerprint() -> void:
	for kind: String in ["memory", "file"]:
		var st := _fresh(kind)
		_save_failed.clear()
		_external_write(st, SaveStoragePort.Copy.PRIMARY, _save_text(10))
		var sm := _manager(st)
		assert_str(String(sm.load_or_create().status)).is_equal("loaded")
		_clock.advance_sec(3)
		var other := _save_text(500)
		_external_write(st, SaveStoragePort.Copy.PRIMARY, other)   # B의 진행
		_fail_next_write(st)
		sm.get_data().coins = 11
		assert_int(sm.save_now(&"test")).override_failure_message(kind).is_equal(ERR_FILE_CANT_WRITE)
		assert_int(_sink.consume(BokoLog.Level.ERROR, &"save", &"save_write_failed")).is_equal(1)
		assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_fingerprint_kept")).override_failure_message(kind).is_equal(1)
		_clock.advance_sec(3)
		var e2 := sm.save_now(&"test")
		assert_bool(sm.has_conflict()).override_failure_message("%s: no conflict detected: save_now -> %d, disk coins now %d (other instance's 500 overwritten)" % [kind, e2, _coins_of(_primary_text(st))]).is_true()
		assert_int(e2).is_equal(ERR_FILE_ALREADY_IN_USE)
		assert_str(_primary_text(st)).override_failure_message(kind).is_equal(other)   # B의 진행 그대로
		assert_int(_file_count(st, "slot_1.conflict-")).is_equal(1)
		assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_conflict")).is_equal(1)


## 대조(C-1이 막지 말아야 할 것): 자기 쓰기 실패는 충돌로 오인하지 않는다 — ① 1단계 실패(디스크 그대로) ② 5단계가 끝내 실패
## (PRIMARY 없음 · TEMP = 방금 쓰려던 바이트 — §5.4 표 "손실 없음, 다음 쓰기는 4단계 건너뜀") ③ 5단계 rename이 실제로는 됐는데
## 실패로 보고됨(PRIMARY = 방금 쓰려던 바이트). 셋 다 다음 저장 = OK, PRIMARY = 새 진행, 충돌 사본 0.
func test_own_failed_write_is_not_mistaken_for_conflict() -> void:
	var cases: Array[String] = ["memory_step1", "file_step1", "file_step5", "file_step5_renamed"]
	for c: String in cases:
		var st := _fresh("memory" if c.begins_with("memory") else "file")
		_external_write(st, SaveStoragePort.Copy.PRIMARY, _save_text(1))
		var sm := _manager(st)
		sm.load_or_create()
		_clock.advance_sec(2)
		match c:
			"memory_step1", "file_step1":
				_fail_next_write(st)
			"file_step5":
				(st as FileSaveStorage).set_fault_injector(func(step: StringName) -> Error:
					return ERR_FILE_CANT_WRITE if step == &"temp_to_primary" else OK
				)
			"file_step5_renamed":
				var done := [false]
				(st as FileSaveStorage).set_fault_injector(func(step: StringName) -> Error:
					if step != &"temp_to_primary":
						return OK
					if not bool(done[0]):
						done[0] = true
						DirAccess.rename_absolute(ROOT + "saves/slot_1.json.tmp", ROOT + "saves/slot_1.json")
					return ERR_FILE_CANT_WRITE
				)
		sm.get_data().coins = 2
		assert_int(sm.save_now(&"test")).override_failure_message(c).is_equal(ERR_FILE_CANT_WRITE)
		assert_int(_sink.consume(BokoLog.Level.ERROR, &"save", &"save_write_failed")).is_equal(1)
		assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_fingerprint_kept")).override_failure_message(c).is_equal(0)
		if st is FileSaveStorage:
			(st as FileSaveStorage).set_fault_injector(Callable())
		_clock.advance_sec(2)
		sm.get_data().coins = 3
		assert_int(sm.save_now(&"test")).override_failure_message(c).is_equal(OK)
		assert_int(_coins_of(_primary_text(st))).override_failure_message(c).is_equal(3)
		assert_bool(sm.has_conflict()).override_failure_message(c).is_false()
		assert_int(_file_count(st, "slot_1.conflict-")).override_failure_message(c).is_equal(0)


# ---------------------------------------------------------------- 수정 라운드 FX-1 회귀(검토 A-04 — 계약 변경 C-2, 실물)

## 검토 A-04 재현(실물 FileSaveStorage + 실제 권한): slot_1.json(coins 10)이 읽기 권한 없음, .bak = coins 5. 네 번 실행하며
## 실행마다 진행을 바꿔 저장·종료 → 고치기 전: 실행마다 옛 BACKUP에서 시작, "다른 창" 충돌 사본으로만 가다가 4번째에 첫 사본이 지워짐.
## C-2: 실행마다 status unavailable(BACKUP으로 놀기)·저장 0·충돌 사본 0·saves/ 바이트 불변, 권한이 돌아오면 PRIMARY(coins 10) 그대로.
func test_unopenable_primary_is_not_a_conflict_on_disk() -> void:
	var st := _fresh("file")
	_external_write(st, SaveStoragePort.Copy.BACKUP, _save_text(5))
	_external_write(st, SaveStoragePort.Copy.PRIMARY, _save_text(10))
	var primary_path := ROOT + "saves/slot_1.json"
	var before := _snapshot(ROOT.trim_suffix("/"), {})   # 권한을 빼기 전에(열리지 않는 파일은 해시할 수 없다)
	assert_int(FileAccess.set_unix_permissions(primary_path, 0)).is_equal(OK)
	if FileAccess.open(primary_path, FileAccess.READ) != null:
		FileAccess.set_unix_permissions(primary_path, 420)
		fail("this file system ignores permissions — cannot make slot_1.json unreadable here")
		return
	var seen: Array = []
	for run: int in range(4):
		_clock.advance_sec(100)
		_save_failed.clear()
		var sm := _manager(FileSaveStorage.new(ROOT, _clock.sleep_ms))
		var r := sm.load_or_create()
		seen.append("run%d:%s coins=%d conflict=%s" % [run, r.status, sm.get_data().coins, sm.has_conflict()])
		sm.get_data().coins += 100 * (run + 1)
		sm.mark_dirty(&"runs_total")
		assert_int(sm.save_now(&"test")).is_equal(ERR_UNAVAILABLE)
		assert_int(sm.flush()).is_equal(ERR_UNAVAILABLE)
		assert_str(r.notice_key).is_equal("core.ui.notice.save_unavailable")
		assert_array(_save_failed).override_failure_message(str(seen)).is_empty()
		assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_unavailable")).is_equal(1)
	assert_array(seen).override_failure_message(str(seen)).is_equal(["run0:unavailable coins=5 conflict=false",
			"run1:unavailable coins=5 conflict=false", "run2:unavailable coins=5 conflict=false", "run3:unavailable coins=5 conflict=false"])
	assert_int(_file_count(st, "slot_1.conflict-")).is_equal(0)
	assert_bool(_clock.sleeps.has(FileSaveStorage.RETRY_DELAY_MS)).is_true()   # 읽기도 다시 시도했다(기다림은 FakeClock — 실제 0)
	# 권한이 돌아오면 원래 PRIMARY 그대로 — 진행이 되돌아가지 않았고 저장 루트의 어떤 파일도 바뀌거나 생기지 않았다
	FileAccess.set_unix_permissions(primary_path, 420)
	assert_bool(_snapshot(ROOT.trim_suffix("/"), {}) == before).override_failure_message("save root changed while unopenable").is_true()
	var sm5 := _manager(FileSaveStorage.new(ROOT, _clock.sleep_ms))
	assert_str(String(sm5.load_or_create().status)).is_equal("loaded")
	assert_int(sm5.get_data().coins).is_equal(10)
	sm5.get_data().coins = 11
	assert_int(sm5.save_now(&"test")).is_equal(OK)
	assert_int(_coins_of(_primary_text(st))).is_equal(11)


## 실행 중에 PRIMARY가 열리지 않게 됨(백신이 잠깐 잡음·권한 바뀜) — 대역·실물: 충돌로 보지 않는다(C-2). 이번 쓰기는 SM-5
## (save_write_failed — 덮어쓰기 0, 메모리 유지)이고, 다시 열리면 다음 저장이 PRIMARY에 쓴다(충돌 사본 0).
func test_primary_unopenable_mid_run_is_a_write_failure_not_conflict() -> void:
	for kind: String in ["memory", "file"]:
		var st := _fresh(kind)
		_save_failed.clear()
		_external_write(st, SaveStoragePort.Copy.PRIMARY, _save_text(1))
		var sm := _manager(st)
		sm.load_or_create()
		sm.get_data().coins = 2
		assert_int(sm.save_now(&"test")).is_equal(OK)
		var on_disk := _primary_text(st)
		_set_unopenable(st, true)
		sm.get_data().coins = 3
		var e := sm.save_now(&"test")
		assert_bool(sm.has_conflict()).override_failure_message("%s: unopenable PRIMARY became a conflict (save_now -> %d)" % [kind, e]).is_false()
		assert_int(e).override_failure_message(kind).is_equal(ERR_FILE_CANT_OPEN)
		assert_int(_save_failed.size()).is_equal(1)
		if _save_failed.size() == 1:
			assert_str(String((_save_failed[0] as BokoError).code)).is_equal("save_write_failed")
		assert_int(_sink.consume(BokoLog.Level.ERROR, &"save", &"save_write_failed")).is_equal(1)
		assert_int(_file_count(st, "slot_1.conflict-")).is_equal(0)
		_set_unopenable(st, false)
		assert_str(_primary_text(st)).is_equal(on_disk)   # 덮어쓰기 0
		assert_int(sm.flush()).override_failure_message(kind).is_equal(OK)   # 더러움 유지 → 다시 시도
		assert_int(_coins_of(_primary_text(st))).is_equal(3)
		assert_bool(sm.has_conflict()).is_false()
		_sink.consume(BokoLog.Level.WARN, &"save", &"save_conflict")


func _set_unopenable(st: SaveStoragePort, on: bool) -> void:
	if st is InMemorySaveStorage:
		(st as InMemorySaveStorage).set_unreadable(SLOT, SaveStoragePort.Copy.PRIMARY, on)
		return
	FileAccess.set_unix_permissions(ROOT + "saves/slot_1.json", 0 if on else 420)
