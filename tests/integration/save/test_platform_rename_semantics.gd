extends GdUnitTestSuite
## SD-T24 `test_platform_rename_semantics` — 저장 파일 rename 의미, **시험을 돌린 OS 몫만**(TEST_PLAN §3.3 v0.7.35 · ADR-0007 결정 2 ·
## ARCHITECTURE U-AR-03 · Queen D-166 결정 1, P8-T). SD-T21(두 번 저장 → 본 · bak · tmp) · SD-T22(중단 흉내 두 자리 → 다음 불러오기) 순서를
## 실제 파일로 되풀이하고 로그에 OS 표식 줄 하나를 남긴다: `SD_T24_HOST os=<OS.get_name()> result=PASS|FAIL`.
## 이 줄이 말하는 것은 **그 OS 하나**다. 다른 OS 몫은 그 OS에서 이 시험을 돌린 기록이 없는 동안 판정 불가다(맥에서 R3 통과 ≠ Windows · Linux 통과).
## **실물**: FileSaveStorage(재시도 간격도 실제로 기다림 — 그 OS의 일시적 공유 위반까지) · 실제 파일 · SaveManager. **대역**: FakeClock(시각) · MemoryLogSink.
## 테스트 루트 user://test/sd_t24/(DT-5 — 테스트 전후 비움, CI는 격리 HOME). 중단 흉내 = FileSaveStorage.set_fault_injector(SD-T22와 같은 훅).
## 확인을 assert로 바로 하지 않고 모으는 까닭: 실패해도 표식 줄이 `result=FAIL`로 남아야 한다(줄 없음 = 돌지 않음과 구분).

const ROOT := "user://test/sd_t24/"
const SLOT := &"slot_1"
const T0 := 1795833600
const PRIMARY := "saves/slot_1.json"
const BACKUP := "saves/slot_1.json.bak"
const TEMP := "saves/slot_1.json.tmp"

var _clock: FakeClock
var _sink: MemoryLogSink
var _logger: BokoLog


func before_test() -> void:
	_clock = FakeClock.new(T0)
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)
	_fresh_root()


func after_test() -> void:
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))


static func _fresh_root() -> void:
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))
	DirAccess.make_dir_recursive_absolute(ROOT)


static func _text(coins: int) -> String:
	var s := SaveData.create_default(T0)
	s.coins = coins
	return JSON.stringify(s.to_dict(), "  ")


## 디스크의 파일 하나 = 내용, 없으면 "(none)"
static func _disk(rel: String) -> String:
	return FileAccess.get_file_as_string(ROOT + rel) if FileAccess.file_exists(ROOT + rel) else "(none)"


static func _host_line(problems: PackedStringArray) -> String:
	return "SD_T24_HOST os=%s result=%s" % [OS.get_name(), "PASS" if problems.is_empty() else "FAIL"]


## fail_step = 그 단계에서 멈춤(모든 시도 실패) · sabotage = 판별력 시험이 그 OS의 rename이 틀린 것처럼 만드는 훅(본 시험에서는 빈 Callable)
func _storage(sabotage: Callable, fail_step: StringName = &"") -> FileSaveStorage:
	var st := FileSaveStorage.new(ROOT)
	st.set_fault_injector(func(step: StringName) -> Error:
		if sabotage.is_valid():
			sabotage.call(step)
		return ERR_FILE_CANT_WRITE if step == fail_step else OK
	)
	return st


static func _expect(problems: PackedStringArray, ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _write(st: FileSaveStorage, coins: int) -> Error:
	return st.write_text_atomic(SLOT, _text(coins), st.get_fingerprint(SLOT))


func _load(problems: PackedStringArray, sabotage: Callable, where: String, status: String, coins: int) -> SaveManager:
	var sm := SaveManager.new(_storage(sabotage), _clock, EventManager.new(), _logger)
	var r := sm.load_or_create()
	_expect(problems, String(r.status) == status, "%s: load status %s, want %s" % [where, r.status, status])
	_expect(problems, sm.get_data() != null and sm.get_data().coins == coins, "%s: loaded coins want %d" % [where, coins])
	return sm


## SD-T21 · SD-T22 순서 → 어긋난 것 목록(빈 목록 = 이 OS 몫 통과)
func _run_sequences(sabotage: Callable) -> PackedStringArray:
	var problems := PackedStringArray()
	_sink.clear()
	# SD-T21: 두 번 저장 → 본 = 새 내용 · bak = 이전 · tmp 없음, 세 번째는 옛 bak이 있는 채로 바꿔치기
	_fresh_root()
	var st := _storage(sabotage)
	_expect(problems, _write(st, 1) == OK, "t21 first save")
	_expect(problems, _disk(PRIMARY) == _text(1) and _disk(BACKUP) == "(none)" and _disk(TEMP) == "(none)", "t21 files after the first save")
	_expect(problems, _write(st, 2) == OK, "t21 second save")
	_expect(problems, _disk(PRIMARY) == _text(2), "t21 primary is not the new text")
	_expect(problems, _disk(BACKUP) == _text(1), "t21 backup is not the previous text")
	_expect(problems, _disk(TEMP) == "(none)", "t21 temp left behind")
	_expect(problems, st.read_text(SLOT).text == _text(2) and st.read_text(SLOT, SaveStoragePort.Copy.BACKUP).text == _text(1), "t21 read back")
	_expect(problems, _write(st, 3) == OK, "t21 third save over an old backup")
	_expect(problems, _disk(PRIMARY) == _text(3) and _disk(BACKUP) == _text(2) and _disk(TEMP) == "(none)", "t21 files after the third save")
	# SD-T22 (가): tmp만 쓰고 멈춤 → 직전 정상본(본)을 읽고, 다음 저장이 tmp를 덮는다
	_fresh_root()
	st = _storage(sabotage)
	_expect(problems, _write(st, 1) == OK and _write(st, 2) == OK, "t22a two saves")
	_expect(problems, _write(_storage(sabotage, FileSaveStorage.STEP_DELETE_BACKUP), 3) == ERR_FILE_CANT_WRITE, "t22a stop after temp")
	_expect(problems, _disk(PRIMARY) == _text(2) and _disk(TEMP) == _text(3), "t22a files after the stop")
	var sm := _load(problems, sabotage, "t22a", "loaded", 2)
	sm.get_data().coins = 4
	_expect(problems, sm.save_now(&"test") == OK, "t22a next save")
	_expect(problems, _disk(PRIMARY).contains("\"coins\": 4") and _disk(TEMP) == "(none)", "t22a files after the next save")
	# SD-T22 (나): 본 → bak 이동 직후 멈춤 → 본이 없고 tmp가 가장 새 정상본 — 되살림(손실 0)
	_fresh_root()
	st = _storage(sabotage)
	_expect(problems, _write(st, 1) == OK and _write(st, 2) == OK, "t22b two saves")
	_expect(problems, _write(_storage(sabotage, FileSaveStorage.STEP_TEMP_TO_PRIMARY), 3) == ERR_FILE_CANT_WRITE, "t22b stop after primary moved")
	_expect(problems, _disk(PRIMARY) == "(none)" and _disk(BACKUP) == _text(2) and _disk(TEMP) == _text(3), "t22b files after the stop")
	_load(problems, sabotage, "t22b", "recovered_tmp", 3)
	_expect(problems, _disk(PRIMARY).contains("\"coins\": 3") and _disk(TEMP) == "(none)", "t22b primary restored")
	for e: Variant in _sink.unconsumed_errors():
		problems.append("BokoLog ERROR %s" % str(e))
	return problems


## @test-id SD-T24
func test_platform_rename_semantics() -> void:
	var problems := _run_sequences(Callable())
	print(_host_line(problems))
	assert_array(Array(problems)).override_failure_message("%s\n%s" % [_host_line(problems), "\n".join(problems)]).is_empty()


## 판별력(계획 표 밖): 그 OS의 rename이 틀린 것처럼 파일을 없애면 어긋난 것이 나오고 표식은 FAIL이어야 한다. 표식 줄은 찍지 않는다(로그에 한 줄만).
func test_wrong_rename_semantics_are_reported_as_fail() -> void:
	for victim: String in [BACKUP, TEMP]:
		var problems := _run_sequences(func(step: StringName) -> void:
			if step == FileSaveStorage.STEP_TEMP_TO_PRIMARY and FileAccess.file_exists(ROOT + victim):
				DirAccess.remove_absolute(ROOT + victim)
		)
		assert_array(Array(problems)).override_failure_message("losing %s was not noticed" % victim).is_not_empty()
		assert_str(_host_line(problems)).is_equal("SD_T24_HOST os=%s result=FAIL" % OS.get_name())
	assert_str(_host_line(PackedStringArray())).is_equal("SD_T24_HOST os=%s result=PASS" % OS.get_name())
