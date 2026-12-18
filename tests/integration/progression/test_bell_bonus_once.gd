extends GdUnitTestSuite
## (P6-F2 — BUG-0081 · RA-01) 바람방울 월드 보너스(rewards.json hub_collectibles_complete 30) = **월드마다 한 번**(DATA_MODEL §8.2.2 · §11.1 규칙 12).
## 지급 표시 = 선택 필드 `progress.worlds.<id>.hub_collectibles_bonus`(bool — 없으면 false · boko.save v1 그대로 M-1).
##   ㉠ 견본 모듈 판 올림으로 바람방울을 **더함**(1.0 = 2개 → 1.1 = 3개): 1.0에서 다 모아 보너스를 받았으면 1.1에서 셋째를 주워도 보너스 0
##   ㉡ 판 올림으로 **뺌**(1.0 = 2개 → 1.1 = 1개): 1.0에서 남은 하나만 주웠으면 1.1을 불러온 직후 한 번 보충(저장 1회 · 알림) → 다시 불러와도 0
##   ㉢ 옛 0.3.0 저장(표시 없음 · 지금 목록을 다 모음) → 불러온 직후 한 번(브리프 §3-1 — 메모 N-F2) · 저장 왕복(파일 → 다시 조립)에서 표시가 남음
## 조립 = TestServices(제품 CompositionRoot) + 실제 Core 데이터(CoreDataLoader) + 견본 모듈 sky_garden_min(P6-T 고정물 — **읽기만**,
##   ModuleFixturePatcher로 메모리에서 world.json hub.collectibles · manifest module_version을 고침). 같은 InMemorySaveStorage로 다시 조립 = 다음 실행.
## 대역(Mock): InMemoryModuleSource · InMemorySaveStorage · FakeClock · FakePlatform · FakeTranslation · FakeAssetLoader · MemoryLogSink.

const BASE: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const WORLD: StringName = &"sky_garden_min"
const B1: String = "sky_garden_min.bell_01"
const B2: String = "sky_garden_min.bell_02"
const B3: String = "sky_garden_min.bell_03"

var _clock: FakeClock = null
var _log: MemoryLogSink = null
var _storage: InMemorySaveStorage = null
var _s: AppServices = null
var _changes: Array[String] = []


func before_test() -> void:
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()
	_storage = InMemorySaveStorage.new(_clock)
	_changes.clear()


func after_test() -> void:
	if _s != null:
		_s.dispose()
		_s = null
	assert_array(_log.unconsumed_errors()).is_empty()


## 모듈 판(version)과 바람방울 id 목록(각 5코인 · 보이는 조건 없음)
func _source(version: String, bells: Array[String]) -> InMemoryModuleSource:
	var src: InMemoryModuleSource = ModuleFixturePatcher.load_base(BASE)
	var list: Array = []
	for i: int in range(bells.size()):
		list.append({"collectible_id": bells[i], "marker": "WindBellSpots/B%d" % (i + 1), "coins": 5})
	var r: Result = ModuleFixturePatcher.apply(src, String(WORLD), [
		{"op": "add", "file": "world.json", "path": "/hub/collectibles", "value": list},
		{"op": "replace", "file": "manifest.json", "path": "/module_version", "value": version},
	])
	assert_bool(r.ok).is_true()
	return src


## 다음 실행 = 같은 저장소로 새로 조립 → 불러오기 → 불러온 직후 평가(App.boot와 같은 차례)
func _run(version: String, bells: Array[String]) -> AppServices:
	if _s != null:
		_s.dispose()
	_changes.clear()
	_s = TestServices.build({"clock": _clock, "log": _log, "save_storage": _storage,
			"core_data": CoreDataLoader.new(), "module_sources": [_source(version, bells)]})
	assert_array(_s.boot_errors).is_empty()
	_s.modules.discover_all()
	assert_bool(_s.worlds.has_world(WORLD)).override_failure_message(str(_s.modules.get_report().to_dict())).is_true()
	assert_str(str(_s.worlds.get_world(WORLD).manifest.module_version)).is_equal(version)
	_s.save.load_or_create()
	_s.events.progress_changed.connect(func(c: ProgressChange) -> void: _changes.append(String(c.kind)))
	_s.progression.evaluate_achievements_after_load()
	return _s


## Core 보상 표 값(rewards.json hub_collectibles_complete.coins — 데이터에서 읽음)
func _bonus() -> int:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://core/data/progression/rewards.json"))
	return int((d["hub_collectibles_complete"] as Dictionary)["coins"])


func _flag() -> Variant:
	return (_s.save.get_data().worlds.get(String(WORLD), {}) as Dictionary).get("hub_collectibles_bonus", null)


func _pick(id: String) -> Dictionary:
	var r: Result = _s.progression.pick_collectible(WORLD, StringName(id))
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	return r.value as Dictionary if r.ok else {}


func _disk_world() -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(_storage.get_text(SaveManager.DOC))).is_equal(OK)
	return (((j.data as Dictionary)["progress"] as Dictionary)["worlds"] as Dictionary).get(String(WORLD), {})


## @test-id BUG-0081
func test_world_bell_bonus_is_paid_once_per_world() -> void:
	# ㉠ 더함: 1.0(2개)에서 다 모음 → 보너스 1번 + 표시(파일에도) → 1.1(3개) 셋째 = 보너스 0
	_run("1.0.0", [B1, B2])
	assert_int(_bonus()).is_greater(0)
	assert_int(int(_pick(B1)["bonus_coins"])).is_equal(0)
	assert_object(_flag()).is_null()
	var v: Dictionary = _pick(B2)
	assert_bool(bool(v["world_done"])).is_true()
	assert_int(int(v["bonus_coins"])).is_equal(_bonus())
	assert_bool(_flag() == true).is_true()
	assert_bool(_disk_world().get("hub_collectibles_bonus", null) == true).override_failure_message(str(_disk_world())).is_true()
	var coins: int = _s.save.get_data().coins
	_run("1.1.0", [B1, B2, B3])
	assert_int(_s.save.get_data().coins).is_equal(coins)                                     # 불러온 직후 = 아무것도(다 안 모음)
	v = _pick(B3)
	assert_bool(bool(v["world_done"])).is_true()
	assert_int(int(v["bonus_coins"])).override_failure_message("bonus paid twice for one world").is_equal(0)
	assert_int(_s.save.get_data().coins).is_equal(coins + 5)
	# ㉡ 뺌: 1.0(2개)에서 하나만 → 1.1(1개) 불러온 직후 한 번 보충(저장 · 알림) → 다시 불러와도 0 · 다시 줍기 = 0
	before_test()
	_run("1.0.0", [B1, B2])
	_pick(B1)
	coins = _s.save.get_data().coins
	var writes: int = _storage.write_ops_for(SaveManager.DOC)
	_run("1.1.0", [B1])
	assert_int(_s.save.get_data().coins).override_failure_message("a removed bell left the world bonus unreachable").is_equal(coins + _bonus())
	assert_bool(_flag() == true).is_true()
	assert_int(_storage.write_ops_for(SaveManager.DOC)).is_equal(writes + 1)                 # 보충 = 저장 한 번(다음 실행에서 다시 안 줌)
	assert_bool(_disk_world().get("hub_collectibles_bonus", null) == true).is_true()
	assert_array(_changes).contains(["world", "wallet"])
	_run("1.1.0", [B1])
	assert_int(_s.save.get_data().coins).is_equal(coins + _bonus())
	assert_array(_changes).is_empty()
	v = _pick(B1)
	assert_int(int(v["coins"]) + int(v["bonus_coins"])).is_equal(0)
	# ㉢ 옛 0.3.0 저장(표시 없음 · 2개 다 주움) → 불러온 직후 한 번 · 표시는 저장 왕복(문서 → SaveData → 문서)에서 그대로
	before_test()
	var old := SaveData.create_default(_clock.unix_now())
	old.core_version = "0.3.0"
	old.worlds[String(WORLD)] = {"unlocked": true, "completed": false, "completed_at": null, "first_entered_at": null,
			"hub_collectibles": [B1, B2]}
	old.stats = {"hub_collectibles_total": 2}
	old.coins = 10
	_storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, JSON.stringify(old.to_dict()))
	_run("1.0.0", [B1, B2])
	assert_int(_s.save.get_data().coins).is_equal(10 + _bonus())
	_run("1.0.0", [B1, B2])
	assert_int(_s.save.get_data().coins).is_equal(10 + _bonus())
	var back: Result = SaveData.from_dict(JSON.parse_string(JSON.stringify(_s.save.get_data().to_dict())) as Dictionary)
	assert_bool(back.ok).is_true()
	assert_int(back.warnings.size()).is_equal(0)
	assert_bool(((back.value as SaveData).worlds[String(WORLD)] as Dictionary)["hub_collectibles_bonus"] == true).is_true()
	assert_bool(SaveData.schema_field_paths().has("progress.worlds.*.hub_collectibles_bonus")).is_true()
