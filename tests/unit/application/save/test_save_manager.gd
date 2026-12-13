extends GdUnitTestSuite
## SaveManager 정책(ARCHITECTURE §5.14.7 SM-1~SM-10, DATA_MODEL §12.5, TEST_PLAN SD-T12·T14~T20).
## 대역: InMemorySaveStorage(저장소 — 실패 주입·호출 기록) · FakeClock(디바운스·시각) · MemoryLogSink(DT-12 — 소비 안 된 ERROR = 실패).
## 실제 파일 동작은 tests/integration/save/(SD-T21~T23·T25·T27~T29·IT-SL-05·06).

const T0 := 1795833600
const DEBOUNCE_PLUS := SaveManager.DEBOUNCE_MS + 1000

var _clock: FakeClock
var _storage: InMemorySaveStorage
var _sink: MemoryLogSink
var _logger: BokoLog
var _events: EventManager
var _toasts: Array = []
var _save_failed: Array = []


func before_test() -> void:
	_clock = FakeClock.new(T0)
	_storage = InMemorySaveStorage.new(_clock)
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)
	_events = EventManager.new()
	_toasts = []
	_save_failed = []
	_events.toast_requested.connect(func(key: String, _args: Dictionary) -> void: _toasts.append(key))
	_events.save_failed.connect(func(e: BokoError) -> void: _save_failed.append(e))


func after_test() -> void:
	# DT-12: 단언으로 소비되지 않은 ERROR가 남으면 실패
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())).is_empty()


## 한 테스트 안에서 새 저장소·신호로 다시 시작(앞 단계에 소비 안 된 ERROR가 없는지 먼저 확인).
func _reset() -> void:
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())).is_empty()
	before_test()


func _manager(migrator: SaveMigrator = null) -> SaveManager:
	return SaveManager.new(_storage, _clock, _events, _logger, migrator)


## 검증을 통과하는 저장 텍스트(coins로 구별).
static func _save_text(coins: int, schema_version: int = 1) -> String:
	var s := SaveData.create_default(T0)
	s.coins = coins
	s.schema_version = schema_version
	return JSON.stringify(s.to_dict(), "  ")


static func _coins_in(text: String) -> int:
	var j := JSON.new()
	if j.parse(text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return -1
	return int(((j.data as Dictionary)["wallet"] as Dictionary)["coins"])


func _writes() -> int:
	return _storage.count_ops("write:slot_1")


## @test-id SD-T12
func test_future_version_read_only() -> void:
	var newer := _save_text(77, 99)
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, newer)
	var sm := _manager()
	var read_only_events: Array = []
	sm.read_only_changed.connect(func(v: bool) -> void: read_only_events.append(v))
	var r := sm.load_or_create()
	assert_str(String(r.status)).is_equal("read_only_newer")
	assert_bool(r.read_only).is_true()
	assert_bool(sm.is_read_only()).is_true()
	assert_bool(sm.has_conflict()).is_false()
	assert_str(r.notice_key).is_equal("core.ui.notice.read_only")
	# 안내는 1회(신호) + 결과 객체의 안내 키. 불러오기 안내는 toast_requested로 보내지 않는다(D44-1 — 셸이 notice_key를 보여 준다)
	assert_array(read_only_events).is_equal([true])
	assert_array(_toasts).is_empty()
	# 메모리 진행으로 계속 논다(아는 만큼 읽음)
	assert_object(sm.get_data()).is_not_null()
	assert_int(sm.get_data().coins).is_equal(77)
	# 쓰기 0: save_now·flush = ERR_UNAVAILABLE, 디바운스도 쓰지 않음, 초안은 메모리에만(SM-2)
	sm.get_data().coins = 80
	assert_int(sm.save_now(&"stage_success")).is_equal(ERR_UNAVAILABLE)
	sm.mark_dirty(&"runs_total")
	_clock.advance(DEBOUNCE_PLUS)
	sm.poll()
	sm.put_draft(&"adventure_island.s01", {"format": "boko.program", "schema_version": 1, "next_node_seq": 1,
			"variables": [], "functions": [], "main": []})
	assert_bool(sm.get_draft(&"adventure_island.s01").is_empty()).is_false()
	assert_int(sm.flush()).is_equal(ERR_UNAVAILABLE)
	assert_int(_storage.write_attempts).is_equal(0)
	assert_str(_storage.get_text(&"slot_1")).is_equal(newer)
	assert_array(read_only_events).is_equal([true])
	assert_array(_toasts).is_empty()


## @test-id SD-T14
func test_recovery_order_primary_tmp_bak_new() -> void:
	const P := SaveStoragePort.Copy.PRIMARY
	const B := SaveStoragePort.Copy.BACKUP
	const TMP := SaveStoragePort.Copy.TEMP
	# (가) 본 손상 → tmp 정상 → tmp 사용
	_storage.put_text(&"slot_1", P, "{ \"format\": \"boko.save\", ")
	_storage.put_text(&"slot_1", TMP, _save_text(5))
	_storage.put_text(&"slot_1", B, _save_text(3))
	var r1 := _manager().load_or_create()
	assert_str(String(r1.status)).is_equal("recovered_tmp")
	assert_str(r1.notice_key).is_equal("core.ui.notice.recovered_backup")
	assert_int(_coins_in(_storage.get_text(&"slot_1", P))).is_equal(5)   # 복구 쓰기 — PRIMARY가 되살아남
	# (나) tmp도 손상 → bak 사용
	_reset()
	_storage.put_text(&"slot_1", P, "garbage")
	_storage.put_text(&"slot_1", TMP, "[1, 2")
	_storage.put_text(&"slot_1", B, _save_text(3))
	var sm2 := _manager()
	var r2 := sm2.load_or_create()
	assert_str(String(r2.status)).is_equal("recovered_backup")
	assert_int(sm2.get_data().coins).is_equal(3)
	assert_str(r2.notice_key).is_equal("core.ui.notice.recovered_backup")
	assert_int(r2.errors.size()).is_equal(2)
	assert_array(_toasts).is_empty()   # D44-1: 안내는 notice_key로만
	# (다) 모두 손상 → 새 저장 + 알림
	_reset()
	_storage.put_text(&"slot_1", P, "garbage")
	_storage.put_text(&"slot_1", TMP, "garbage")
	_storage.put_text(&"slot_1", B, "{\"format\": \"boko.settings\", \"schema_version\": 1}")
	var sm3 := _manager()
	var r3 := sm3.load_or_create()
	assert_str(String(r3.status)).is_equal("created_after_corrupt")
	assert_str(r3.notice_key).is_equal("core.ui.notice.created_after_corrupt")
	assert_int(sm3.get_data().coins).is_equal(0)
	assert_int(r3.errors.size()).is_equal(3)
	assert_array(_toasts).is_empty()   # D44-1
	assert_int(_coins_in(_storage.get_text(&"slot_1", P))).is_equal(0)   # 새 저장이 PRIMARY에
	# (라) 본이 정상이면 tmp·bak은 보지 않는다(본 = 직전 정상본, §5.4 표)
	_reset()
	_storage.put_text(&"slot_1", P, _save_text(9))
	_storage.put_text(&"slot_1", TMP, _save_text(10))
	_storage.put_text(&"slot_1", B, _save_text(8))
	var r4 := _manager().load_or_create()
	assert_str(String(r4.status)).is_equal("loaded")
	assert_str(r4.notice_key).is_equal("")
	assert_int(_writes()).is_equal(0)
	assert_array(_toasts).is_empty()
	# (마) 본이 없고 tmp만(5단계 중단 — 손실 없음) → tmp 사용, 안내 없음
	_reset()
	_storage.put_text(&"slot_1", TMP, _save_text(11))
	_storage.put_text(&"slot_1", B, _save_text(10))
	var r5 := _manager().load_or_create()
	assert_str(String(r5.status)).is_equal("recovered_tmp")
	assert_str(r5.notice_key).is_equal("")
	assert_int(_coins_in(_storage.get_text(&"slot_1", P))).is_equal(11)
	# (바) 아무 파일도 없음 → created_new, 불러오기 안에서 쓰지 않음
	_reset()
	var sm6 := _manager()
	var r6 := sm6.load_or_create()
	assert_str(String(r6.status)).is_equal("created_new")
	assert_int(_storage.write_attempts).is_equal(0)
	assert_bool(sm6.is_loaded()).is_true()
	assert_object(sm6.get_data()).is_not_null()


## @test-id SD-T15
func test_corrupt_file_preserved() -> void:
	_clock.set_unix(T0 + 4321)
	var t := T0 + 4321
	var corrupt := "{ \"format\": \"boko.save\", \"wallet\": "
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, corrupt)
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.BACKUP, _save_text(3))
	var r := _manager().load_or_create()
	var name := "slot_1.corrupt-%d.json" % t
	assert_array(Array(r.preserved)).contains([name])
	assert_bool(_storage.has_file("saves/" + name)).is_true()
	assert_str(_storage.get_file_text("saves/" + name)).is_equal(corrupt)   # 바이트 그대로
	# 손상 파일을 지우지 않는다: 보관본은 그대로 남고, 복구 쓰기로 옛 본은 BACKUP으로 밀려나 있다
	assert_int(_storage.count_files("saves/slot_1.corrupt-")).is_equal(1)
	assert_str(_storage.get_text(&"slot_1", SaveStoragePort.Copy.BACKUP)).is_equal(corrupt)
	# 모두 손상이어도 같은 이름 규칙으로 보관
	_reset()
	_clock.set_unix(T0 + 99)
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, "garbage")
	var r2 := _manager().load_or_create()
	assert_str(String(r2.status)).is_equal("created_after_corrupt")
	assert_array(Array(r2.preserved)).contains(["slot_1.corrupt-%d.json" % (T0 + 99)])
	assert_str(_storage.get_file_text("saves/slot_1.corrupt-%d.json" % (T0 + 99))).is_equal("garbage")


## @test-id SD-T16
func test_premigrate_backup_before_write() -> void:
	var v1 := _save_text(21, 1)
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, v1)
	var migrator := SaveMigrator.new(2, {1: _test_step_1_to_2})
	var sm := _manager(migrator)
	var r := sm.load_or_create()
	assert_str(String(r.status)).is_equal("loaded")
	assert_int(r.migrated_from).is_equal(1)
	assert_array(Array(r.preserved)).contains(["slot_1.v1.premigrate.bak"])
	# 쓰기 전에 보관(M-4): 호출 순서 preserve → write
	var i_preserve := _storage.ops.find("preserve:slot_1:PRIMARY:v1.premigrate.bak")
	var i_write := _storage.ops.find("write:slot_1")
	assert_int(i_preserve).is_greater_equal(0)
	assert_int(i_write).is_greater(i_preserve)
	assert_str(_storage.get_file_text("saves/slot_1.v1.premigrate.bak")).is_equal(v1)   # 원본 그대로
	var j := JSON.new()
	assert_int(j.parse(_storage.get_text(&"slot_1"))).is_equal(OK)
	assert_int(int((j.data as Dictionary)["schema_version"])).is_equal(2)
	assert_int(sm.get_data().coins).is_equal(21)
	assert_int(int(sm.get_data().stats.get("migrated_marker", 0))).is_equal(1)
	# 이미 현재 버전이면 보관·쓰기 없음
	_reset()
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, _save_text(5, 2))
	var r2 := _manager(SaveMigrator.new(2, {1: _test_step_1_to_2})).load_or_create()
	assert_int(r2.migrated_from).is_equal(0)
	assert_int(_storage.write_attempts).is_equal(0)


## 테스트 전용 단계(SD-T10과 같은 방식) — stats에 표지를 남긴다.
func _test_step_1_to_2(d: Dictionary, _now_unix: int) -> Dictionary:
	(d["stats"] as Dictionary)["migrated_marker"] = 1
	return d


## @test-id SD-T17
func test_write_failure_keeps_memory_progress() -> void:
	var sm := _manager()
	sm.load_or_create()
	var write_failed: Array = []
	var written: Array = []
	sm.write_failed.connect(func(e: BokoError) -> void: write_failed.append(e))
	sm.written.connect(func(reason: StringName) -> void: written.append(reason))
	sm.get_data().coins = 50
	_storage.fail_next_write(ERR_FILE_CANT_WRITE)
	assert_int(sm.save_now(&"stage_success")).is_equal(ERR_FILE_CANT_WRITE)
	assert_int(_save_failed.size()).is_equal(1)
	assert_str(String((_save_failed[0] as BokoError).code)).is_equal("save_write_failed")
	assert_str((_save_failed[0] as BokoError).user_message_key).is_equal("core.ui.toast.save_failed")
	assert_int(write_failed.size()).is_equal(1)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"save", &"save_write_failed")).is_equal(1)
	assert_int(sm.get_data().coins).is_equal(50)   # 메모리 진행 유지
	assert_bool(_storage.has_file("saves/slot_1.json")).is_false()
	# 다음 저장은 성공
	assert_int(sm.save_now(&"stage_success")).is_equal(OK)
	assert_int(_coins_in(_storage.get_text(&"slot_1"))).is_equal(50)
	assert_int(_save_failed.size()).is_equal(1)
	assert_array(written).is_equal([&"stage_success"])
	assert_bool(sm.has_conflict()).is_false()
	# 연속 실패해도 멈추지 않는다
	_storage.fail_next_write()
	_storage.fail_next_write()
	sm.get_data().coins = 60
	assert_int(sm.save_now(&"a")).is_not_equal(OK)
	assert_int(sm.save_now(&"b")).is_not_equal(OK)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"save", &"save_write_failed")).is_equal(2)
	assert_int(sm.flush()).is_equal(OK)   # 더러움이 남아 있어 flush가 다시 시도
	assert_int(_coins_in(_storage.get_text(&"slot_1"))).is_equal(60)


## @test-id SD-T18
func test_save_points_and_debounce() -> void:
	var sm := _manager()
	sm.load_or_create()
	var written: Array = []
	sm.written.connect(func(reason: StringName) -> void: written.append(reason))
	# 스테이지 성공 = 즉시 쓰기
	sm.get_data().stages["adventure_island.s01"] = {"completed": true, "best_stars": 3}
	assert_int(sm.save_now(&"stage_success")).is_equal(OK)
	assert_int(_writes()).is_equal(1)
	# 실행 횟수 변경 = 디바운스: 29 s 쓰기 0 → 30 s 1회
	sm.get_data().stats["runs_total"] = 1
	sm.mark_dirty(&"runs_total")
	_clock.advance(29000)
	sm.poll()
	assert_int(_writes()).is_equal(1)
	sm.mark_dirty(&"runs_total")   # 이미 대기 중이면 그대로(늦춰지지 않음)
	_clock.advance(1000)
	sm.poll()
	assert_int(_writes()).is_equal(2)
	assert_array(written).is_equal([&"stage_success", &"debounce"])
	sm.poll()
	assert_int(_writes()).is_equal(2)   # 한 번만
	# 사이에 즉시 저장이 있었으면 대기 중인 디바운스는 버린다(SM-4)
	sm.mark_dirty(&"runs_total")
	_clock.advance(10000)
	assert_int(sm.save_now(&"mission_accept")).is_equal(OK)
	assert_int(_writes()).is_equal(3)
	_clock.advance(25000)
	sm.poll()
	assert_int(_writes()).is_equal(3)
	# 더러운 것이 없으면 flush는 쓰지 않는다, 더러우면 동기 저장(SM-9)
	assert_int(sm.flush()).is_equal(OK)
	assert_int(_writes()).is_equal(3)
	sm.mark_dirty(&"runs_total")
	assert_int(sm.flush()).is_equal(OK)
	assert_int(_writes()).is_equal(4)
	assert_str(String(written[-1])).is_equal("flush")


## @test-id SD-T19
func test_size_and_draft_limits() -> void:
	# (가) 4 MiB 초과 파일 = 읽기 거부(too_large) → 다음 사본으로
	var big := SaveData.create_default(T0)
	big.ui_state["x_blob"] = "a".repeat(SaveManager.MAX_SAVE_BYTES + 10)
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, JSON.stringify(big.to_dict()))
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.BACKUP, _save_text(4))
	var sm := _manager()
	var r := sm.load_or_create()
	assert_str(String(r.status)).is_equal("recovered_backup")
	assert_str(String(r.errors[0].code)).is_equal("save_too_large")
	assert_int(sm.get_data().coins).is_equal(4)
	# (나) 4 MiB를 넘게 될 저장 = 쓰기 거부, PRIMARY 그대로, 실패 알림
	var before := _storage.get_text(&"slot_1")
	sm.get_data().ui_state["x_blob"] = "b".repeat(SaveManager.MAX_SAVE_BYTES)
	assert_int(sm.save_now(&"stage_success")).is_equal(ERR_PARAMETER_RANGE_ERROR)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"save", &"save_too_large")).is_equal(1)
	assert_int(_save_failed.size()).is_equal(1)
	assert_str(_storage.get_text(&"slot_1")).is_equal(before)
	sm.get_data().ui_state.erase("x_blob")
	# (다) 초안 201개 → 가장 오래된 것부터 버려 200
	for i: int in range(201):
		_clock.advance(1000)
		sm.put_draft(StringName("adventure_island.s%03d" % i), _program(2))
	var data := sm.get_data()
	assert_int(data.drafts.size()).is_equal(200)
	assert_bool(data.drafts.has("adventure_island.s000")).is_false()   # 가장 오래된 것
	assert_bool(data.drafts.has("adventure_island.s001")).is_true()
	assert_bool(data.drafts.has("adventure_island.s200")).is_true()
	# 다시 넣으면 가장 최근이 된다 → 다음에 버려지는 것은 그다음으로 오래된 것
	_clock.advance(1000)
	sm.put_draft(&"adventure_island.s001", _program(3))
	_clock.advance(1000)
	sm.put_draft(&"adventure_island.s999", _program(1))
	assert_bool(data.drafts.has("adventure_island.s001")).is_true()
	assert_bool(data.drafts.has("adventure_island.s002")).is_false()
	# (라) 노드 300 초과 초안은 넣지 않는다(기존 초안 유지)
	var before_draft := sm.get_draft(&"adventure_island.s010")
	sm.put_draft(&"adventure_island.s010", _program(SaveData.DRAFT_MAX_NODES + 1))
	assert_bool(sm.get_draft(&"adventure_island.s010") == before_draft).is_true()
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"draft_too_large")).is_equal(1)
	sm.put_draft(&"adventure_island.s011", _program(SaveData.DRAFT_MAX_NODES))   # 경계 = 통과
	assert_int(SaveData.count_program_nodes(sm.get_draft(&"adventure_island.s011"))).is_equal(SaveData.DRAFT_MAX_NODES)
	assert_int(sm.save_now(&"stage_exit")).is_equal(OK)


## 노드 n개 프로그램(main에 n-1개 + 마지막 repeat 하나에 중첩 1개 — 슬롯 안 노드도 센다).
static func _program(nodes: int) -> Dictionary:
	var main: Array = []
	for i: int in range(maxi(nodes - 2, 0)):
		main.append({"node_id": "n%d" % (i + 1), "block_id": "move_forward", "params": {"steps": 1}})
	if nodes >= 2:
		main.append({"node_id": "n%d" % (nodes - 1), "block_id": "repeat_times", "params": {"count": 2},
				"body": [{"node_id": "n%d" % nodes, "block_id": "jump"}]})
	elif nodes == 1:
		main.append({"node_id": "n1", "block_id": "jump"})
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": nodes + 1, "variables": [],
			"functions": [], "main": main}


## @test-id SD-T20
func test_draft_has_program_only() -> void:
	var sm := _manager()
	sm.load_or_create()
	var program := _program(3)
	var original := program.duplicate(true)
	# 실행 중 저장: 화면·실행 상태가 아니라 편집 원본(ProgramModel.to_dict())만 넘어온다 — SaveManager는 프로그램만 담는다
	sm.put_draft(&"adventure_island.s02", program)
	program["main"] = []   # 넘긴 뒤 원본을 바꿔도 저장된 초안은 그대로(복사)
	assert_int(sm.save_now(&"stage_exit")).is_equal(OK)
	var j := JSON.new()
	assert_int(j.parse(_storage.get_text(&"slot_1"))).is_equal(OK)
	var draft: Dictionary = ((j.data as Dictionary)["drafts"] as Dictionary)["adventure_island.s02"]
	var keys: Array = draft.keys()
	keys.sort()
	assert_array(keys).is_equal(["program", "saved_at"])
	assert_int(int(draft["saved_at"])).is_equal(T0)
	assert_bool(DocFieldReader.normalize_ints(draft["program"]) == original).is_true()
	# 실행 상태 키가 어디에도 없다(PRD I-32)
	var text := JSON.stringify(draft)
	for word: String in ["\"pc\"", "\"stack\"", "\"tick\"", "\"run_state\"", "\"execution\"", "\"generation\"", "\"snapshot\""]:
		assert_bool(text.contains(word)).override_failure_message("runtime key in draft: " + word).is_false()
	assert_bool(sm.get_draft(&"adventure_island.s02") == original).is_true()
	assert_bool(sm.get_draft(&"adventure_island.nope").is_empty()).is_true()
	# boko.program이 아니면 넣지 않는다
	sm.put_draft(&"adventure_island.s03", {"main": []})
	assert_bool(sm.get_draft(&"adventure_island.s03").is_empty()).is_true()
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"draft_bad_program")).is_equal(1)


func test_last_location_progress_view_and_reset() -> void:
	var sm := _manager()
	assert_bool(sm.get_progress_view().has_progress()).is_false()   # 불러오기 전에도 빈 보기(null 아님)
	assert_object(sm.get_data()).is_null()
	sm.load_or_create()
	sm.set_last_location(&"adventure_island", &"NpcPip", &"adventure_island.s02")
	_assert_dict(sm.get_progress_view().get_last_location(),
			{"world_id": "adventure_island", "anchor": "NpcPip", "stage_id": "adventure_island.s02"})
	sm.set_last_location(&"adventure_island", &"Spawn")
	_assert_dict(sm.get_progress_view().get_last_location(), {"world_id": "adventure_island", "anchor": "Spawn"})
	assert_bool(sm.has_progress()).is_false()
	sm.get_data().worlds["adventure_island"] = {"unlocked": true}
	assert_bool(sm.has_progress()).is_true()
	assert_bool(sm.get_progress_view().is_world_unlocked(&"adventure_island")).is_true()
	assert_int(sm.save_now(&"t")).is_equal(OK)
	# 두 번째 불러오기는 첫 결과(경고만)
	var again := sm.load_or_create()
	assert_str(String(again.status)).is_equal("created_new")
	# 진행 처음부터: reset-<t> 보관(최근 1개) → 새 저장
	_clock.advance(5000)
	var t1 := _clock.unix_now()
	assert_bool(sm.reset_progress().ok).is_true()
	assert_bool(_storage.has_file("saves/slot_1.reset-%d.json" % t1)).is_true()
	assert_bool(sm.has_progress()).is_false()
	assert_bool(sm.get_progress_view().get_last_location().is_empty()).is_true()
	_clock.advance(5000)
	assert_bool(sm.reset_progress().ok).is_true()
	assert_int(_storage.count_files("saves/slot_1.reset-")).is_equal(1)


func _assert_dict(actual: Dictionary, expected: Dictionary) -> void:
	assert_bool(actual == expected).override_failure_message("%s != %s" % [str(actual), str(expected)]).is_true()


# ---------------------------------------------------------------- 수정 라운드 FX-1 회귀(F-01 · F-02)

## F-02: 충돌을 알아챈 그 호출에서 충돌 사본 쓰기까지 실패하면 이 실행의 진행은 어디에도 없다 — 그 호출에서 바로
## save_failed(save_write_failed, core.ui.toast.save_failed)를 보낸다(다음 쓰기까지 미루지 않는다). 충돌 안내도 그대로 1회.
func test_conflict_copy_failure_reported_in_same_call() -> void:
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, _save_text(5))
	var sm := _manager()
	sm.load_or_create()
	var write_failed: Array = []
	sm.write_failed.connect(func(e: BokoError) -> void: write_failed.append(String(e.code)))
	var other := _save_text(999)
	_clock.advance(2000)
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, other)   # 다른 인스턴스
	_storage.fail_next_aside()
	sm.get_data().coins = 7
	assert_int(sm.save_now(&"stage_success")).is_equal(ERR_FILE_ALREADY_IN_USE)
	var codes: Array = []
	for e: BokoError in _save_failed:
		codes.append(String(e.code))
	assert_array(codes).override_failure_message("save_failed events in the detecting call: %s" % str(codes)) \
			.is_equal(["save_conflict", "save_write_failed"])
	if _save_failed.size() == 2:
		assert_str((_save_failed[1] as BokoError).user_message_key).is_equal("core.ui.toast.save_failed")
	assert_array(write_failed).is_equal(["save_write_failed"])
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_conflict")).is_equal(1)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"save", &"save_write_failed")).is_equal(1)
	assert_bool(sm.has_conflict()).is_true()
	assert_str(_storage.get_text(&"slot_1")).is_equal(other)   # PRIMARY 덮어쓰기 0
	assert_int(_storage.count_files("saves/slot_1.conflict-")).is_equal(0)
	# 다음 저장 시점에 사본을 다시 시도(더러움 유지) → 성공하면 새 안내 없음
	assert_int(sm.flush()).is_equal(ERR_UNAVAILABLE)
	assert_int(_storage.count_files("saves/slot_1.conflict-")).is_equal(1)
	assert_int(_coins_in(_storage.get_file_text("saves/" + sm.get_conflict_copy_name()))).is_equal(7)
	assert_int(_save_failed.size()).is_equal(2)


## F-01: 읽지 못한 파일은 PRIMARY 하나가 아니라 **전부** 보관(DATA_MODEL §12.5) — 되살리기 쓰기가 TEMP(1단계)·BACKUP(3단계)을
## 지우기 전에. 이름: PRIMARY = slot_1.corrupt-<t>.json(그대로), TEMP = slot_1.corrupt-<t>-tmp.json, BACKUP = slot_1.corrupt-<t>-bak.json.
func test_every_unreadable_copy_preserved() -> void:
	const P := SaveStoragePort.Copy.PRIMARY
	const B := SaveStoragePort.Copy.BACKUP
	const TMP := SaveStoragePort.Copy.TEMP
	var t := T0 + 77
	_clock.set_unix(t)
	# (가) PRIMARY·TEMP 손상, BACKUP 정상 → 둘 다 보관 뒤 BACKUP에서 되살림
	_storage.put_text(&"slot_1", P, "garbage-primary")
	_storage.put_text(&"slot_1", TMP, "[1, 2")
	_storage.put_text(&"slot_1", B, _save_text(3))
	var r := _manager().load_or_create()
	assert_str(String(r.status)).is_equal("recovered_backup")
	assert_array(Array(r.preserved)).override_failure_message(str(r.preserved)) \
			.is_equal(["slot_1.corrupt-%d.json" % t, "slot_1.corrupt-%d-tmp.json" % t])
	assert_str(_storage.get_file_text("saves/slot_1.corrupt-%d-tmp.json" % t)).is_equal("[1, 2")
	assert_str(_storage.get_file_text("saves/slot_1.corrupt-%d.json" % t)).is_equal("garbage-primary")
	assert_int(_coins_in(_storage.get_text(&"slot_1", P))).is_equal(3)
	# (나) 셋 다 손상 → 셋 다 보관(되살리기 쓰기가 옛 BACKUP을 지우기 전에)
	_reset()
	_clock.set_unix(t)
	_storage.put_text(&"slot_1", P, "garbage-primary")
	_storage.put_text(&"slot_1", TMP, "garbage-tmp")
	_storage.put_text(&"slot_1", B, "garbage-bak")
	var r2 := _manager().load_or_create()
	assert_str(String(r2.status)).is_equal("created_after_corrupt")
	assert_array(Array(r2.preserved)).override_failure_message(str(r2.preserved)) \
			.is_equal(["slot_1.corrupt-%d.json" % t, "slot_1.corrupt-%d-tmp.json" % t, "slot_1.corrupt-%d-bak.json" % t])
	assert_str(_storage.get_file_text("saves/slot_1.corrupt-%d-bak.json" % t)).is_equal("garbage-bak")
	assert_str(_storage.get_file_text("saves/slot_1.corrupt-%d-tmp.json" % t)).is_equal("garbage-tmp")
	# (다) PRIMARY 없음 + TEMP 손상 + BACKUP 정상 → TEMP만 보관(읽지 않은 것은 보관하지 않는다)
	_reset()
	_clock.set_unix(t)
	_storage.put_text(&"slot_1", TMP, "garbage-tmp")
	_storage.put_text(&"slot_1", B, _save_text(4))
	var r3 := _manager().load_or_create()
	assert_str(String(r3.status)).is_equal("recovered_backup")
	assert_array(Array(r3.preserved)).is_equal(["slot_1.corrupt-%d-tmp.json" % t])
	# (라) PRIMARY 손상 + TEMP 정상 → BACKUP은 읽지 않으므로 보관하지 않는다
	_reset()
	_clock.set_unix(t)
	_storage.put_text(&"slot_1", P, "garbage-primary")
	_storage.put_text(&"slot_1", TMP, _save_text(5))
	_storage.put_text(&"slot_1", B, "garbage-bak")
	var r4 := _manager().load_or_create()
	assert_str(String(r4.status)).is_equal("recovered_tmp")
	assert_array(Array(r4.preserved)).is_equal(["slot_1.corrupt-%d.json" % t])


# ---------------------------------------------------------------- 수정 라운드 FX-1 회귀(검토 A-04 — 계약 변경 C-2)

## C-2: "열 수 없음(I/O 오류)" ≠ "깨짐" ≠ "충돌". 있는 PRIMARY가 열리지 않으면 읽을 수 있는 최선본(BACKUP 등)으로 놀되 이번 실행은
## 저장하지 않는다 — 쓰기·충돌 사본·보관본 정리 0, 보호자 안내(core.ui.notice.save_unavailable) 1회(불러오기 결과의 notice_key).
func test_unopenable_primary_runs_without_saving() -> void:
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, _save_text(10))
	_storage.set_unreadable(&"slot_1", SaveStoragePort.Copy.PRIMARY)
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.BACKUP, _save_text(5))
	var sm := _manager()
	var conflicts: Array = []
	var read_only_events: Array = []
	sm.conflict_detected.connect(func(n: String) -> void: conflicts.append(n))
	sm.read_only_changed.connect(func(v: bool) -> void: read_only_events.append(v))
	var r := sm.load_or_create()
	assert_str(String(r.status)).override_failure_message("status=%s conflict=%s writes=%d" % [r.status, sm.has_conflict(),
			_storage.write_attempts]).is_equal("unavailable")
	assert_str(r.notice_key).is_equal("core.ui.notice.save_unavailable")
	assert_bool(sm.is_save_unavailable()).is_true()
	assert_int(sm.get_data().coins).is_equal(5)   # 읽을 수 있는 최선본
	assert_bool(sm.has_conflict()).is_false()
	assert_bool(sm.is_read_only()).is_false()    # M-5·SM-8 뜻의 읽기 전용이 아니다(메인 메뉴 "업데이트해 주세요" 문구가 뜨지 않게)
	assert_int(_storage.write_attempts).is_equal(0)
	# 이번 실행 저장 0: 디바운스·즉시 저장·초안·종료 flush·진행 처음부터
	sm.get_data().coins = 105
	sm.mark_dirty(&"runs_total")
	_clock.advance(DEBOUNCE_PLUS)
	sm.poll()
	assert_int(sm.save_now(&"stage_success")).is_equal(ERR_UNAVAILABLE)
	sm.put_draft(&"adventure_island.s01", {"format": "boko.program", "schema_version": 1, "next_node_seq": 1,
			"variables": [], "functions": [], "main": []})
	assert_bool(sm.get_draft(&"adventure_island.s01").is_empty()).is_false()   # 메모리에는 있다
	assert_int(sm.flush()).is_equal(ERR_UNAVAILABLE)
	var reset := sm.reset_progress()
	assert_bool(reset.has_error_code(&"save_unavailable")).is_true()
	assert_int(_storage.write_attempts).is_equal(0)
	assert_int(_storage.count_files("saves/slot_1.conflict-")).is_equal(0)
	assert_int(_storage.count_files("saves/slot_1.corrupt-")).is_equal(0)
	assert_array(conflicts).is_empty()
	assert_array(read_only_events).is_empty()
	assert_array(_save_failed).is_empty()   # "다른 창" 안내도, 쓰기 실패 토스트도 없다 — 안내는 notice_key 하나
	assert_array(_toasts).is_empty()
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_unavailable")).is_equal(1)
	# 다음 실행에 파일이 다시 열리면 원래 PRIMARY 그대로 — 진행이 되돌아가지 않았다
	_storage.set_unreadable(&"slot_1", SaveStoragePort.Copy.PRIMARY, false)
	var sm2 := _manager()
	assert_str(String(sm2.load_or_create().status)).is_equal("loaded")
	assert_int(sm2.get_data().coins).is_equal(10)
	sm2.get_data().coins = 11
	assert_int(sm2.save_now(&"stage_success")).is_equal(OK)


## 같은 규칙의 다른 자리: 되살리기 순서에서 정상본보다 앞에 있는 사본이 열리지 않으면 그 사본이 가장 새것일 수 있다 —
## 되살리기 쓰기가 그것을 덮거나(1단계 TEMP) 지우지(3단계 BACKUP) 않게 저장하지 않는다. 읽을 사본이 하나도 없으면 기본값으로.
func test_unopenable_copy_before_a_good_one_disables_saving() -> void:
	const P := SaveStoragePort.Copy.PRIMARY
	const B := SaveStoragePort.Copy.BACKUP
	const TMP := SaveStoragePort.Copy.TEMP
	# (가) PRIMARY 없음 + TEMP 열리지 않음(5단계 중단 흔적일 수 있다) + BACKUP 정상
	_storage.put_text(&"slot_1", TMP, _save_text(9))
	_storage.set_unreadable(&"slot_1", TMP)
	_storage.put_text(&"slot_1", B, _save_text(4))
	var r := _manager().load_or_create()
	assert_str(String(r.status)).is_equal("unavailable")
	assert_int(_storage.write_attempts).is_equal(0)
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_unavailable")).is_equal(1)
	# (나) PRIMARY 손상 + BACKUP 열리지 않음 → 기본값으로 놀되 손상본 보관·새 저장 쓰기도 없다(옛 BACKUP을 지우지 않게)
	_reset()
	_storage.put_text(&"slot_1", P, "garbage")
	_storage.put_text(&"slot_1", B, _save_text(4))
	_storage.set_unreadable(&"slot_1", B)
	var sm2 := _manager()
	var r2 := sm2.load_or_create()
	assert_str(String(r2.status)).is_equal("unavailable")
	assert_int(sm2.get_data().coins).is_equal(0)
	assert_int(_storage.write_attempts).is_equal(0)
	assert_str(_storage.get_text(&"slot_1", P)).is_equal("garbage")
	assert_int(_sink.consume(BokoLog.Level.WARN, &"save", &"save_unavailable")).is_equal(1)
	# (다) 열리지 않는 사본이 정상본 **뒤**에 있으면(읽지 않음) 평소대로
	_reset()
	_storage.put_text(&"slot_1", P, _save_text(6))
	_storage.put_text(&"slot_1", B, _save_text(4))
	_storage.set_unreadable(&"slot_1", B)
	var sm3 := _manager()
	assert_str(String(sm3.load_or_create().status)).is_equal("loaded")
	assert_bool(sm3.is_save_unavailable()).is_false()
	assert_int(sm3.save_now(&"x")).is_equal(OK)


## (P6-F2 BUG-0085 보조 — 회귀 표지는 SaveData 쪽 하나) 주 파일만 있고 선택 키가 틀려도 "새 저장"이 아니라 불러옴 + WARN(field) ·
## 다음 쓰기는 고친 꼴로 · 통계가 상한을 넘은 메모리 값이어도 쓰기가 막히지 않는다(검토 RA-06의 save_now = 30 꼴)
func test_broken_optional_key_still_loads_and_writes() -> void:
	var s := SaveData.create_default(T0)
	s.coins = 42
	var d: Dictionary = s.to_dict()
	(d["stats"] as Dictionary)["play_time_sec"] = -1
	(d["stats"] as Dictionary)["blocks_succeeded_with"] = "move_forward"
	(d["progress"] as Dictionary)["worlds"] = {"w": {"unlocked": true, "completed": false, "completed_at": null, "first_entered_at": null,
			"hub_collectibles": ["w.bell_01", "w.bell_01"], "hub_collectibles_bonus": 1}}
	_storage.put_text(&"slot_1", SaveStoragePort.Copy.PRIMARY, JSON.stringify(d))
	var sm := _manager()
	var r := sm.load_or_create()
	assert_str(String(r.status)).is_equal("loaded")
	assert_int(sm.get_data().coins).is_equal(42)
	var warns: Array[Dictionary] = _sink.find(BokoLog.Level.WARN, SaveManager.LOG_CATEGORY, SaveData.OPTIONAL_REPAIRED)
	var fields: Array = []
	for e: Dictionary in warns:
		fields.append(String((e["data"] as Dictionary).get("field", "")))
	assert_array(fields).contains_exactly_in_any_order(["stats.play_time_sec", "stats.blocks_succeeded_with",
			"progress.worlds.w.hub_collectibles", "progress.worlds.w.hub_collectibles_bonus"])
	sm.get_data().stats["play_time_sec"] = SaveData.INT_MAX + 60
	assert_int(sm.save_now(&"stage_success")).is_equal(OK)
	var back := JSON.new()
	assert_int(back.parse(_storage.get_text(&"slot_1"))).is_equal(OK)
	var again := SaveData.from_dict(back.data)
	assert_bool(again.ok).is_true()
	assert_dict((again.value as SaveData).worlds["w"]).contains_keys(["hub_collectibles"])
	assert_array((again.value as SaveData).worlds["w"]["hub_collectibles"]).is_equal(["w.bell_01"])
	assert_int(int((again.value as SaveData).stats["play_time_sec"])).is_equal(SaveData.INT_MAX)
	assert_array(_save_failed).is_empty()
