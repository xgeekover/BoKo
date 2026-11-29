extends GdUnitTestSuite
## InstanceLock — 실제 파일(ARCHITECTURE §5.8 LK-1~LK-7, DATA_MODEL §12.1 boko.instance_lock). 대역 아님(실물 잠금).
## 시간은 FakeClock으로만 흐른다(하트비트 5 s·오래됨 15 s·시계 되돌림 60 s·100 ms 재확인 — 실제로 기다리지 않는다, DT-2).
## 같은 프로세스 안의 InstanceLock 두 개 = 두 인스턴스 흉내(디렉터리 배타 생성 G-12는 같은 파일 시스템 동작).
## 두 프로세스로 실제 부팅하는 판정(IT-SL-11·12)은 P1-E 하네스 몫 — 여기서는 그 하네스가 기댈 파일 동작을 확인한다.
## 계획 ID 없음.

const ROOT := "user://test/lock/"
const T0 := 1795833600

var _clock: FakeClock


func before_test() -> void:
	_wipe(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT)
	_clock = FakeClock.new(T0)


func after_test() -> void:
	_wipe(ROOT)


static func _wipe(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		if FileAccess.file_exists(path.trim_suffix("/")):
			DirAccess.remove_absolute(path.trim_suffix("/"))
		return
	for f: String in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	for d: String in DirAccess.get_directories_at(path):
		_wipe(path.path_join(d))
	DirAccess.remove_absolute(path)


func _lock() -> InstanceLock:
	return InstanceLock.new(_clock, _clock.sleep_ms)


static func _owner_bytes() -> PackedByteArray:
	return FileAccess.get_file_as_bytes(ROOT + "boko.lock/owner.json")


## 다른 인스턴스가 남긴 owner.json을 손으로 심는다.
static func _plant_owner(text: String) -> void:
	DirAccess.make_dir_recursive_absolute(ROOT + "boko.lock")
	var f := FileAccess.open(ROOT + "boko.lock/owner.json", FileAccess.WRITE)
	f.store_string(text)
	f.close()


static func _token(c: String) -> String:
	return c.repeat(32)


func test_acquire_creates_lock_dir_and_owner() -> void:
	var lock := _lock()
	var r := lock.acquire(ROOT)
	assert_str(String(r.status)).is_equal("acquired")
	assert_object(r.error).is_null()
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "boko.lock")).is_true()
	assert_bool(lock.is_held()).is_true()
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(ROOT + "boko.lock/owner.json"))).is_equal(OK)
	var raw: Dictionary = j.data
	assert_str(String(raw["format"])).is_equal("boko.instance_lock")
	assert_int(int(raw["schema_version"])).is_equal(1)
	var owner := lock.read_owner()
	assert_str(owner["token"]).is_equal(lock.get_token())
	assert_int(lock.get_token().length()).is_equal(32)
	assert_int(owner["pid"]).is_equal(OS.get_process_id())   # 정보용
	assert_int(owner["started_unix"]).is_equal(T0)
	assert_int(owner["refreshed_unix"]).is_equal(T0)
	assert_bool(FileAccess.file_exists(ROOT + "boko.lock/owner.json.tmp")).is_false()
	# 끝 "/" 없는 root도 같다 · 저장 루트가 없으면 만든다(user://dev/ 등)
	lock.release()
	var lock2 := _lock()
	assert_str(String(lock2.acquire(ROOT + "nested/dev").status)).is_equal("acquired")
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "nested/dev/boko.lock")).is_true()
	lock2.release()


func test_second_instance_held_while_fresh() -> void:
	var a := _lock()
	assert_str(String(a.acquire(ROOT).status)).is_equal("acquired")
	var a_bytes := _owner_bytes()
	_clock.advance_sec(14)
	var b := _lock()
	var r := b.acquire(ROOT)
	assert_str(String(r.status)).is_equal("held")
	assert_int(r.holder_started_unix).is_equal(T0)
	assert_bool(b.is_held()).is_false()
	assert_bool(_owner_bytes() == a_bytes).is_true()   # B는 A의 잠금을 건드리지 않는다
	assert_bool(b.refresh()).is_false()                 # 쥔 적 없음 → 쓰기 0
	b.release()
	assert_bool(_owner_bytes() == a_bytes).is_true()
	assert_bool(a.refresh()).is_true()


func test_heartbeat_keeps_lock_alive_and_stale_after_15s() -> void:
	var a := _lock()
	a.acquire(ROOT)
	var a_token := a.get_token()
	# LK-2 하트비트: 5 s마다 refreshed_unix를 다시 쓴다
	_clock.advance_sec(InstanceLock.HEARTBEAT_SEC)
	assert_bool(a.refresh()).is_true()
	assert_int(int(a.read_owner()["refreshed_unix"])).is_equal(T0 + 5)
	assert_int(int(a.read_owner()["started_unix"])).is_equal(T0)
	assert_bool(FileAccess.file_exists(ROOT + "boko.lock/owner.json.tmp")).is_false()
	# 마지막 하트비트 + 15 s = 아직 살아 있음(경계는 "15 s 초과")
	_clock.advance_sec(15)
	assert_str(String(_lock().acquire(ROOT).status)).is_equal("held")
	# + 16 s = 하트비트 3번 놓침 → 오래된 잠금 회수(LK-3·LK-4)
	_clock.advance_sec(1)
	var b := _lock()
	var r := b.acquire(ROOT)
	assert_str(String(r.status)).is_equal("acquired_stale")
	assert_str(b.get_token()).is_not_equal(a_token)
	assert_str(String(b.read_owner()["token"])).is_equal(b.get_token())
	assert_int(int(b.read_owner()["started_unix"])).is_equal(T0 + 21)
	# A(노트북 잠자기에서 깨어남): 잠금을 잃었다(LK-7) → false, 이후 쓰기 0, 남의 잠금은 지우지 않는다
	var b_bytes := _owner_bytes()
	assert_bool(a.refresh()).is_false()
	assert_bool(a.is_held()).is_false()
	assert_bool(a.refresh()).is_false()
	a.release()
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "boko.lock")).is_true()
	assert_bool(_owner_bytes() == b_bytes).is_true()
	# B의 해제는 자기 잠금을 지운다
	b.release()
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "boko.lock")).is_false()
	assert_bool(b.refresh()).is_false()


func test_clock_rollback_missing_or_broken_owner_are_stale() -> void:
	# 시계 되돌림: refreshed가 지금보다 60 s 넘게 미래 → 오래됨, 59 s 미래 → 살아 있음
	_plant_owner(InstanceLock.owner_text(_token("a"), 4242, T0, T0 + 61))
	var r1 := _lock().acquire(ROOT)
	assert_str(String(r1.status)).is_equal("acquired_stale")
	_wipe(ROOT)
	_plant_owner(InstanceLock.owner_text(_token("a"), 4242, T0, T0 + 59))
	assert_str(String(_lock().acquire(ROOT).status)).is_equal("held")
	# 깨진 owner.json → 100 ms 뒤 다시 읽어도 깨짐 → 오래됨
	_wipe(ROOT)
	_plant_owner("{ not json")
	_clock.sleeps.clear()
	assert_str(String(_lock().acquire(ROOT).status)).is_equal("acquired_stale")
	assert_array(_clock.sleeps).is_equal([InstanceLock.RECHECK_DELAY_MS])
	# 형식이 다른 owner.json(다른 문서·짧은 token)도 깨진 것으로 본다
	for bad: String in ["{\"format\": \"boko.save\", \"schema_version\": 1}",
			InstanceLock.owner_text("abc", 1, T0, T0)]:
		_wipe(ROOT)
		_plant_owner(bad)
		assert_str(String(_lock().acquire(ROOT).status)).override_failure_message(bad).is_equal("acquired_stale")
	# 디렉터리만 있고 owner.json 없음(만든 쪽이 쓰기 전에 죽음) → 오래됨
	_wipe(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT + "boko.lock")
	_clock.sleeps.clear()
	assert_str(String(_lock().acquire(ROOT).status)).is_equal("acquired_stale")
	assert_array(_clock.sleeps).is_equal([InstanceLock.RECHECK_DELAY_MS])
	# 100 ms 사이에 만든 쪽이 owner.json을 다 썼다 → 살아 있는 잠금(held)
	_wipe(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT + "boko.lock")
	var late := InstanceLock.new(_clock, func(ms: int) -> void:
		_clock.advance(ms)
		_plant_owner(InstanceLock.owner_text(_token("b"), 7, _clock.unix_now(), _clock.unix_now()))
	)
	assert_str(String(late.acquire(ROOT).status)).is_equal("held")
	assert_str(String(late.read_owner()["token"])).is_equal(_token("b"))


func test_pid_is_not_used_for_liveness() -> void:
	# 살아 있는 PID(이 프로세스)라도 시각이 오래됐으면 회수한다
	_plant_owner(InstanceLock.owner_text(_token("c"), OS.get_process_id(), T0 - 100, T0 - 40))
	assert_str(String(_lock().acquire(ROOT).status)).is_equal("acquired_stale")
	# 없는 PID라도 시각이 새로우면 held
	_wipe(ROOT)
	_plant_owner(InstanceLock.owner_text(_token("d"), 99999999, T0 - 3, T0 - 5))
	var r := _lock().acquire(ROOT)
	assert_str(String(r.status)).is_equal("held")
	assert_int(r.holder_started_unix).is_equal(T0 - 3)


func test_unavailable_when_lock_cannot_be_created() -> void:
	# 저장 루트를 만들 수 없음(부모가 파일) → unavailable(잠금 없이 진행 — LK-6)
	var blocker := FileAccess.open(ROOT + "blocker", FileAccess.WRITE)
	blocker.store_string("x")
	blocker.close()
	var lock := _lock()
	var r := lock.acquire(ROOT + "blocker/sub/")
	assert_str(String(r.status)).is_equal("unavailable")
	assert_object(r.error).is_not_null()
	assert_bool(lock.refresh()).is_false()
	# 잠금 자리를 파일이 막고 있음 → held가 아니라 unavailable(아이가 "켜지지 않는 게임"을 겪지 않게)
	var occupied := FileAccess.open(ROOT + "boko.lock", FileAccess.WRITE)
	occupied.store_string("not a dir")
	occupied.close()
	var r2 := _lock().acquire(ROOT)
	assert_str(String(r2.status)).is_equal("unavailable")
	assert_str(String(r2.error.code)).is_equal("lock_path_blocked")
	assert_str(FileAccess.get_file_as_string(ROOT + "boko.lock")).is_equal("not a dir")


func test_release_then_reacquire() -> void:
	var lock := _lock()
	assert_str(String(lock.acquire(ROOT).status)).is_equal("acquired")
	lock.release()
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "boko.lock")).is_false()
	lock.release()   # 두 번 불러도 안전
	var again := _lock()
	assert_str(String(again.acquire(ROOT).status)).is_equal("acquired")   # 정상 종료 뒤 다음 실행은 바로 잡는다
	again.release()


func test_platform_adapter_delegates_lock() -> void:
	var adapter := GodotPlatformAdapter.new(_clock, Callable(), _clock.sleep_ms)
	var r := adapter.acquire_instance_lock(ROOT)
	assert_str(String(r.status)).is_equal("acquired")
	assert_bool(adapter.get_instance_lock().is_held()).is_true()
	_clock.advance_sec(5)
	assert_bool(adapter.refresh_instance_lock()).is_true()
	var other := GodotPlatformAdapter.new(_clock, Callable(), _clock.sleep_ms)
	assert_str(String(other.acquire_instance_lock(ROOT).status)).is_equal("held")
	other.release_instance_lock()
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "boko.lock")).is_true()
	adapter.release_instance_lock()
	assert_bool(DirAccess.dir_exists_absolute(ROOT + "boko.lock")).is_false()
