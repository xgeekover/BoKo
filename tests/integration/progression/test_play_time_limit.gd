extends GdUnitTestSuite
## (P6-F2 BUG-0085 보조 — 회귀 표지는 SaveData 쪽 하나) stats.play_time_sec 등 누적 통계는 저장 int 상한(SaveData.INT_MAX = 2^31 − 1)에서 멈춘다 —
## 고치기 전: 상한을 넘으면 쓰기 전 검증이 그 뒤 **모든 쓰기**를 막았다(사기 · 줍기 save_write_failed, save_now = ERR_INVALID_DATA — 검토 RA-06).
## 조립 = TestServices(제품 CompositionRoot) + 실제 Core 데이터 + 견본 모듈 sky_garden_min(읽기만). 대역: InMemorySaveStorage · FakeClock · MemoryLogSink 등.

const BASE: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"

var _clock: FakeClock = null
var _log: MemoryLogSink = null
var _storage: InMemorySaveStorage = null
var _s: AppServices = null


func before_test() -> void:
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()
	_storage = InMemorySaveStorage.new(_clock)


func after_test() -> void:
	if _s != null:
		_s.dispose()
		_s = null
	assert_array(_log.unconsumed_errors()).is_empty()


func test_play_time_stops_at_the_save_int_limit_and_writes_keep_working() -> void:
	_s = TestServices.build({"clock": _clock, "log": _log, "save_storage": _storage,
			"core_data": CoreDataLoader.new(), "module_sources": [ModuleFixturePatcher.load_base(BASE)]})
	assert_array(_s.boot_errors).is_empty()
	_s.modules.discover_all()
	_s.save.load_or_create()
	var data: SaveData = _s.save.get_data()
	data.stats["play_time_sec"] = SaveData.INT_MAX - 40
	_s.progression.add_play_time(60)
	assert_int(int(data.stats["play_time_sec"])).is_equal(SaveData.INT_MAX)
	_s.progression.add_play_time(3600)
	assert_int(int(data.stats["play_time_sec"])).is_equal(SaveData.INT_MAX)
	assert_array(data.validate()).is_empty()
	assert_int(_s.save.save_now(&"stage_success")).is_equal(OK)
	data.stats["runs_total"] = SaveData.INT_MAX
	_s.progression.record_run_started(&"sky_garden_min.s01", &"run")              # 다른 통계도 같은 길(_add_stat)
	assert_int(int(data.stats["runs_total"])).is_equal(SaveData.INT_MAX)
	assert_int(_s.save.flush()).is_equal(OK)
