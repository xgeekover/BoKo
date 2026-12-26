class_name InstanceLock
extends RefCounted
## 단일 인스턴스 잠금(ARCHITECTURE §5.8 LK-1~LK-7, DATA_MODEL §12.1 `boko.instance_lock`, QD-13 — 두 인스턴스 덮어쓰기 방지 1층).
## GodotPlatformAdapter가 쓴다. 2층(SaveManager 지문 대조 SM-7)이 좁은 경합을 막는다.
##   LK-1 잠금 = 디렉터리 <root>boko.lock/ 을 DirAccess.make_dir_absolute()로 만든다 — 있으면 ERR_ALREADY_EXISTS(배타 생성, G-12).
##        만든 쪽이 owner.json(token 16바이트 hex·pid(정보용)·started_unix·refreshed_unix)을 쓴다.
##   LK-2 하트비트: refresh()가 refreshed_unix를 다시 쓴다(owner.json.tmp → 옛 파일 삭제 → rename). 부르는 간격(5 s)은 Main 몫.
##        삭제·rename은 실패하면 50 ms 간격 최대 3회 다시 시도(§5.4와 같은 원칙 — 백신·색인기의 일시적 공유 위반).
##   소유 기록(C-3, 수정 라운드 FX-1 — 검토 A-01): owner.json, **owner.json이 없으면 owner.json.tmp**. rename까지 끝내 실패해
##        owner.json이 없고 tmp만 남아도 그 tmp가 소유 기록이다 — 두 번째 실행은 그 기록으로 판정하고(살아 있으면 held),
##        주인의 다음 하트비트는 owner.json을 직접 다시 만든다(tmp를 덮지 않아 기록이 비는 순간이 없다).
##   LK-3 오래된 잠금 = now − refreshed > 15 s ∨ refreshed − now > 60 s(시계 되돌림) ∨ 소유 기록이 100 ms 뒤 다시 읽어도 없거나 깨짐.
##        **PID 생존은 보지 않는다**(4.7.2 OS.is_process_running은 자식 프로세스만 — G-11).
##   LK-4 회수: 판정에 쓴 token을 다시 읽어 같을 때만 지우고 make_dir를 1회 다시 시도 → 성공 acquired_stale, 경합에서 지면 held.
##        해제·회수는 잠금 디렉터리 안의 **모든 파일**(숨김 파일 `.DS_Store`·`._*` 포함 — 검토 A-03)을 지운 뒤 디렉터리를 지운다.
##        디렉터리 밖은 건드리지 않고, 안의 하위 디렉터리로는 들어가지 않는다(링크는 링크만 지운다 — 대상 불변).
##   LK-6 잠금 디렉터리를 만들 수 없음 → unavailable(잠금 없이 진행 — WARN은 App 몫).
##   LK-7 refresh()가 false = 잠금이 더는 내 것이 아님(회수당함·지워짐) — 이후 쓰기 0. 쓰기의 일시적 실패는 잃음이 아니다(true).
## 시각은 ClockPort로만(테스트 = FakeClock). 기다리기(100 ms·50 ms)는 sleep Callable(기본 SystemClock.delay_msec — 테스트는 FakeClock).
## 테스트 훅: set_fault_injector(f) — f(step) -> Error(OK가 아니면 그 단계의 그 시도를 실패로), 단계 owner_write · owner_remove · owner_rename.

const LOCK_DIR_NAME: String = "boko.lock"
const OWNER_FILE: String = "owner.json"
const FORMAT: String = "boko.instance_lock"
const HEARTBEAT_SEC: int = 5          # LK-2 — Main._process가 이 간격으로 refresh
const STALE_AFTER_SEC: int = 15       # LK-3 — 하트비트 3번 놓침
const CLOCK_BACK_SEC: int = 60        # LK-3 — refreshed가 now보다 이만큼 넘게 미래
const RECHECK_DELAY_MS: int = 100     # LK-3 — owner.json 없음·깨짐 재확인
const RETRY_COUNT: int = 3            # 삭제·rename 다시 시도 횟수(첫 시도 + 3, §5.4와 같다)
const RETRY_DELAY_MS: int = 50

var _clock: ClockPort
var _sleep: Callable
var _root: String = ""
var _token: String = ""
var _started_unix: int = 0
var _held: bool = false
var _lost: bool = false
var _fault: Callable = Callable()


func _init(clock: ClockPort, sleep_ms: Callable = Callable()) -> void:
	_clock = clock
	_sleep = sleep_ms if sleep_ms.is_valid() else SystemClock.delay_msec


## root = AppConfig.save_root("user://" · "user://dev/" · 테스트 "user://test/<suite>/"). 어떤 user:// 저장 읽기·쓰기보다 먼저 1회.
func acquire(root: String) -> InstanceLockResult:
	var res := InstanceLockResult.new()
	_root = root if root.ends_with("/") else root + "/"
	_held = false
	_lost = false
	if not DirAccess.dir_exists_absolute(_root):
		# 길 중간이 파일이면 만들 수 없다 — 엔진 오류 줄을 남기지 않게 먼저 본다(EngineErrorCapture 오류 수를 늘리지 않음)
		if _blocked_by_file(_root) or DirAccess.make_dir_recursive_absolute(_root) != OK:
			return _unavailable(res, &"lock_root_unavailable", "save root could not be created")
	var err: Error = DirAccess.make_dir_absolute(lock_dir())
	if err == OK:
		return _take(res, &"acquired")
	if err != ERR_ALREADY_EXISTS:
		return _unavailable(res, &"lock_create_failed", "lock directory could not be created (error %d)" % err)
	if not DirAccess.dir_exists_absolute(lock_dir()):
		# 같은 이름의 "파일"이 자리를 막고 있다 — 다른 인스턴스의 잠금이 아니므로 held로 거부하지 않는다(LK-6)
		return _unavailable(res, &"lock_path_blocked", "lock path is occupied by a file")
	# 이미 있음 — 살아 있는 잠금인가, 오래된 잠금인가(LK-3)
	var owner: Dictionary = read_owner()
	if owner.is_empty():
		_sleep.call(RECHECK_DELAY_MS)
		owner = read_owner()
	if not owner.is_empty() and not is_stale(owner, _clock.unix_now()):
		res.status = &"held"
		res.holder_started_unix = int(owner["started_unix"])
		return res
	# 회수(LK-4): 판정에 쓴 token(없으면 "")이 그대로일 때만 지운다
	var judged_token: String = String(owner.get("token", ""))
	var again: Dictionary = read_owner()
	if String(again.get("token", "")) != judged_token:
		res.status = &"held"
		res.holder_started_unix = int(again.get("started_unix", 0))
		return res
	if not _remove_lock_dir():
		return _unavailable(res, &"lock_reclaim_failed", "stale lock could not be removed")
	if DirAccess.make_dir_absolute(lock_dir()) != OK:
		res.status = &"held"   # 회수 경합에서 짐 — 다른 인스턴스가 먼저 만들었다
		var winner: Dictionary = read_owner()
		res.holder_started_unix = int(winner.get("started_unix", 0))
		return res
	return _take(res, &"acquired_stale")


## LK-2 하트비트 + LK-7 판정. 잠금을 쥐고 있고 owner.json의 token이 내 것이면 refreshed_unix를 다시 쓰고 true.
## 쥔 적이 없거나(held·unavailable) 잃었으면 false(쓰기 0). 일시적 쓰기 실패는 잠금을 잃은 것이 아니라 true.
func refresh() -> bool:
	if not _held or _lost:
		return false
	var owner: Dictionary = read_owner()
	if owner.is_empty() or String(owner["token"]) != _token:
		_lost = true
		_held = false
		return false
	_write_owner(_clock.unix_now())   # 실패해도 소유 기록(owner.json 또는 tmp)은 남는다 — 일시적 실패 = true(LK-7)
	return true


## 내 token일 때만 지운다(남의 잠금은 건드리지 않는다 — T16 마지막).
func release() -> void:
	if not _held:
		return
	var owner: Dictionary = read_owner()
	_held = false
	if owner.is_empty() or String(owner["token"]) != _token:
		_lost = true
		return
	_remove_lock_dir()


## 테스트 훅(제품 경로에서는 부르지 않는다). f(step) -> Error. 빈 Callable = 끔.
func set_fault_injector(f: Callable) -> void:
	_fault = f


func is_held() -> bool:
	return _held and not _lost


func get_token() -> String:
	return _token


func lock_dir() -> String:
	return _root + LOCK_DIR_NAME


func owner_path() -> String:
	return lock_dir() + "/" + OWNER_FILE


## 소유 기록을 읽어 검증한 값({token, pid, started_unix, refreshed_unix}): owner.json, 없거나 깨졌으면 owner.json.tmp
## (하트비트의 rename이 끝내 실패한 자리 — C-3). 둘 다 없거나 깨졌으면 {}.
func read_owner() -> Dictionary:
	var owner: Dictionary = _read_owner_file(owner_path())
	if owner.is_empty():
		owner = _read_owner_file(owner_path() + ".tmp")
	return owner


## owner.json 텍스트 → 검증된 사전(형식·버전·token 32 hex·정수 필드). 아니면 {}.
static func parse_owner(text: String) -> Dictionary:
	var j := JSON.new()
	if j.parse(text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return {}
	var d: Dictionary = j.data
	if String(d.get("format", "")) != FORMAT or SchemaMigrator.version_of(d) != 1:
		return {}
	var token: Variant = d.get("token", "")
	if typeof(token) != TYPE_STRING or not _is_token(token):
		return {}
	for key: String in ["pid", "started_unix", "refreshed_unix"]:
		if not Ids.is_json_int(d.get(key, null)):
			return {}
	return {"token": token, "pid": Ids.to_json_int(d["pid"]), "started_unix": Ids.to_json_int(d["started_unix"]),
			"refreshed_unix": Ids.to_json_int(d["refreshed_unix"])}


## LK-3 시각 판정(owner = parse_owner 결과).
static func is_stale(owner: Dictionary, now_unix: int) -> bool:
	var refreshed: int = int(owner.get("refreshed_unix", 0))
	return now_unix - refreshed > STALE_AFTER_SEC or refreshed - now_unix > CLOCK_BACK_SEC


## 그 잠금 폴더의 주인이 살아 있는가(ADR-0033 바꾸기 일 — 잠금을 쥐지 않고 보기만 한다). 폴더만 남았거나(지우다 막힘) 하트비트가 끊겼으면 false —
## 다음에 켜지는 게임이 LK-4로 회수한다. 막 만든 폴더일 수 있어 기록이 없으면 RECHECK_DELAY_MS 뒤 한 번 더 본다
static func is_alive_at(dir: String, now_unix: int) -> bool:
	for attempt: int in range(2):
		if not DirAccess.dir_exists_absolute(dir):
			return false
		for file_name: String in [OWNER_FILE, OWNER_FILE + ".tmp"]:
			var owner: Dictionary = _read_owner_file(dir.path_join(file_name))
			if not owner.is_empty():
				return not is_stale(owner, now_unix)
		if attempt == 0:
			SystemClock.delay_msec(RECHECK_DELAY_MS)
	return false


static func owner_text(token: String, pid: int, started_unix: int, refreshed_unix: int) -> String:
	return JSON.stringify({"format": FORMAT, "schema_version": 1, "token": token, "pid": pid,
			"started_unix": started_unix, "refreshed_unix": refreshed_unix}, "  ")


# ---------------------------------------------------------------- 내부

func _take(res: InstanceLockResult, status: StringName) -> InstanceLockResult:
	_token = Crypto.new().generate_random_bytes(16).hex_encode()
	_started_unix = _clock.unix_now()
	if not _write_owner(_started_unix):
		_remove_lock_dir()
		return _unavailable(res, &"lock_owner_write_failed", "owner.json could not be written")
	_held = true
	res.status = status
	return res


func _unavailable(res: InstanceLockResult, code: StringName, message: String) -> InstanceLockResult:
	res.status = &"unavailable"
	res.error = BokoError.make(code, message)
	return res


## owner.json이 있으면: owner.json.tmp에 쓰고 → 옛 owner.json 삭제 → rename(기존 파일 위 rename에 기대지 않음 — ADR-0007과 같은 원칙).
##   삭제·rename은 다시 시도(RETRY_COUNT × RETRY_DELAY_MS). 삭제가 끝내 실패 = 옛 owner.json 그대로(tmp 지움).
##   rename이 끝내 실패 = owner.json 없음 + tmp(새 기록) — read_owner가 tmp를 소유 기록으로 읽는다(C-3).
## owner.json이 없거나 깨졌으면(처음 잡을 때, 또는 지난 하트비트의 rename 실패로 tmp만 남은 자리): owner.json을 직접 쓴다 —
##   쓰는 동안 깨진 owner.json은 읽는 쪽이 tmp(직전 기록)로 대신하고, 다 쓴 뒤 tmp를 지운다(기록이 비는 순간이 없다).
func _write_owner(refreshed_unix: int) -> bool:
	var path: String = owner_path()
	var tmp: String = path + ".tmp"
	var text: String = owner_text(_token, OS.get_process_id(), _started_unix, refreshed_unix)
	if _read_owner_file(path).is_empty():
		if not _write_text(path, text):
			return false
		_remove_quiet(tmp)
		return true
	if not _write_text(tmp, text):
		_remove_quiet(tmp)
		return false
	if _retry(&"owner_remove", func() -> Error: return DirAccess.remove_absolute(path)) != OK:
		_remove_quiet(tmp)
		return false
	return _retry(&"owner_rename", func() -> Error: return DirAccess.rename_absolute(tmp, path)) == OK


func _write_text(path: String, text: String) -> bool:
	if _inject(&"owner_write") != OK:
		return false
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	var err: Error = f.get_error()
	f.close()
	return err == OK


static func _read_owner_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text: String = f.get_as_text()
	f.close()
	return parse_owner(text)


## 첫 시도 + 최대 RETRY_COUNT번 다시 시도, 사이마다 RETRY_DELAY_MS(sleep Callable). 성공 OK, 최종 실패 ERR_FILE_CANT_WRITE.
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


static func _remove_quiet(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _inject(step: StringName) -> Error:
	if not _fault.is_valid():
		return OK
	var v: Variant = _fault.call(step)
	if typeof(v) != TYPE_INT:
		return OK
	return v


## 잠금 디렉터리 안의 파일을 모두(숨김 파일 포함) 지우고 디렉터리를 지운다. 하위 디렉터리로는 들어가지 않는다 — 있으면 디렉터리
## 삭제가 실패해 false(회수 = unavailable). 링크 파일은 링크만 지운다(remove = unlink — 대상 불변). 디렉터리 밖은 건드리지 않는다.
func _remove_lock_dir() -> bool:
	var dir: String = lock_dir()
	if not DirAccess.dir_exists_absolute(dir):
		return true
	var d := DirAccess.open(dir)
	if d != null:
		d.include_hidden = true
		for file_name: String in d.get_files():
			DirAccess.remove_absolute(dir + "/" + file_name)
	return DirAccess.remove_absolute(dir) == OK


## "user://a/b/c/"의 앞 조각(user://a, user://a/b, …) 중 하나라도 파일이면 true.
static func _blocked_by_file(path: String) -> bool:
	var scheme_end: int = path.find("://")
	var head: String = path.substr(0, scheme_end + 3) if scheme_end >= 0 else ""
	var rest: String = path.substr(head.length())
	var cur: String = head
	for seg: String in rest.split("/", false):
		cur = seg if cur == "" else (cur + seg if cur.ends_with("/") else cur + "/" + seg)
		if FileAccess.file_exists(cur):
			return true
	return false


static func _is_token(s: String) -> bool:
	if s.length() != 32:
		return false
	for i: int in range(32):
		var c: int = s.unicode_at(i)
		if not ((c >= 48 and c <= 57) or (c >= 97 and c <= 102)):
			return false
	return true
