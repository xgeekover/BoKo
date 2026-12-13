extends GdUnitTestSuite
## (P6-F2 — BUG-0086 · RA-07) 실행 시작에서 풀린 업적(core.ach_first_run — ProgressionService.record_run_started, PS-5)은 **알림 전에 저장**된다.
## 고치기 전: mark_dirty(30 s 디바운스)만 → 토스트는 이미 떴는데 30 s 안 강제 종료면 기록이 사라져, 다시 켜고 실행하면 같은 「새 배지!」가 또 떴다(지갑은 한 번).
## 시험: 실행 시작 → achievement_unlocked가 오는 순간 이미 쓰기 1회 → **flush 없이 버림**(강제 종료와 같음 — AppServices.dispose는 저장하지 않는다) →
##   같은 저장소로 다시 조립 → 불러온 직후 평가 · 다시 실행 시작 = 알림 0 · 지갑 = 한 번. 쓰기 실패면 업적은 메모리에 남고 다음 저장(디바운스)에 쓰인다.
## 조립 = TestServices(제품 CompositionRoot) + 실제 Core 데이터(CoreDataLoader — achievements.json core.ach_first_run) + 견본 모듈 sky_garden_min(읽기만).
## 대역(Mock): InMemoryModuleSource · InMemorySaveStorage(쓰기 수 · 실패 주입) · FakeClock · FakePlatform · FakeTranslation · FakeAssetLoader · MemoryLogSink.

const BASE: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const STAGE: StringName = &"sky_garden_min.s01"
const FIRST_RUN: StringName = &"core.ach_first_run"

var _clock: FakeClock = null
var _log: MemoryLogSink = null
var _storage: InMemorySaveStorage = null
var _s: AppServices = null
var _unlocked: Array[StringName] = []
var _writes_at_toast: Array[int] = []


func before_test() -> void:
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()
	_storage = InMemorySaveStorage.new(_clock)
	_unlocked.clear()
	_writes_at_toast.clear()


func after_test() -> void:
	if _s != null:
		_s.dispose()
		_s = null
	assert_array(_log.unconsumed_errors()).is_empty()


func _build() -> AppServices:
	var s: AppServices = TestServices.build({"clock": _clock, "log": _log, "save_storage": _storage,
			"core_data": CoreDataLoader.new(), "module_sources": [ModuleFixturePatcher.load_base(BASE)]})
	assert_array(s.boot_errors).is_empty()
	s.modules.discover_all()
	s.save.load_or_create()
	s.events.achievement_unlocked.connect(func(id: StringName) -> void:
		_unlocked.append(id)
		_writes_at_toast.append(_storage.write_ops_for(SaveManager.DOC)))
	return s


## @test-id BUG-0086
func test_run_start_badge_is_saved_before_its_toast() -> void:
	_s = _build()
	assert_array(_s.progression.evaluate_achievements_after_load()).is_empty()
	var w0: int = _storage.write_ops_for(SaveManager.DOC)
	_s.progression.record_run_started(STAGE, &"run")
	assert_array(_unlocked).is_equal([FIRST_RUN])
	assert_array(_writes_at_toast).override_failure_message("the badge toast came before its record was written").is_equal([w0 + 1])
	var coins: int = _s.save.get_data().coins
	assert_int(coins).is_equal(int(_s.progression.get_achievement(FIRST_RUN).reward.get("coins", 0)))
	# 강제 종료(30 s 디바운스 전 — flush 없음) → 다음 실행
	_s.dispose()
	_s = null
	_unlocked.clear()
	_s = _build()
	var view: ProgressView = _s.save.get_progress_view()
	assert_bool(view.has_achievement(FIRST_RUN)).is_true()
	assert_int(int(view.get_stat(&"runs_total"))).is_equal(1)
	assert_array(_s.progression.evaluate_achievements_after_load()).is_empty()
	_s.progression.record_run_started(STAGE, &"run")
	assert_array(_unlocked).override_failure_message("the same new badge was announced again after a kill").is_empty()
	assert_int(view.get_coins()).is_equal(coins)
	# 새 업적이 없는 실행 시작 = 예전처럼 mark_dirty만(즉시 쓰기 없음)
	var w1: int = _storage.write_ops_for(SaveManager.DOC)
	_s.progression.record_run_started(STAGE, &"run")
	assert_int(_storage.write_ops_for(SaveManager.DOC)).is_equal(w1)


## 쓰기가 실패하면 업적은 메모리에 남고(되돌리지 않음 — 알림이 겹치지 않게) 다음 저장 기회(디바운스)에 쓰인다
func test_run_start_badge_kept_for_the_next_save_when_the_write_fails() -> void:
	_s = _build()
	_storage.fail_next_write()
	_s.progression.record_run_started(STAGE, &"step")
	assert_array(_unlocked).is_equal([FIRST_RUN])
	assert_bool(_s.save.get_progress_view().has_achievement(FIRST_RUN)).is_true()
	_log.consume_all_errors()
	_clock.advance(SaveManager.DEBOUNCE_MS + 1000)
	_s.save.poll()
	var j := JSON.new()
	assert_int(j.parse(_storage.get_text(SaveManager.DOC))).is_equal(OK)
	assert_bool(((j.data as Dictionary)["achievements"] as Dictionary).has(String(FIRST_RUN))).is_true()
	assert_int(int(((j.data as Dictionary)["stats"] as Dictionary)["step_mode_runs_total"])).is_equal(1)
