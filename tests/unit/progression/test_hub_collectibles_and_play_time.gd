extends GdUnitTestSuite
## 바람방울 줍기·허브 목록·플레이 시간(ProgressionService.pick_collectible·hub_collectibles·add_play_time · PlayTimeClock) — P6-PR 보조 시험
## (계획 ID 없음 — 정본 = DATA_MODEL §8.2.2 HubCollectible · §11.1 규칙 11·12 · §12.3 · ARCHITECTURE §5.14.10 PS-5~PS-7. 계획 ID IT-SL-14는 다른 작업자 몫).
## 조립 = TestServices(제품 CompositionRoot) + 실제 Core 데이터(CoreDataLoader — rewards.json hub_collectibles_complete 30 · achievements.json
##   core.ach_bells_all 32) + 견본 모듈 sky_garden_min(P6-T의 tests/fixtures/modules/manifest_cases/sky_garden_min — **읽기만**, ModuleFixturePatcher로
##   메모리에 담은 뒤 world.json hub.collectibles를 이 파일이 패치 — 파일은 건드리지 않는다).
## 대역(Mock): InMemoryModuleSource(견본 사본) · InMemorySaveStorage(쓰기 수·실패 주입) · FakeClock · FakePlatform · FakeTranslation · FakeAssetLoader · MemoryLogSink.

const BASE: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const WORLD: StringName = &"sky_garden_min"
const BELL_1: StringName = &"sky_garden_min.bell_01"
const BELL_2: StringName = &"sky_garden_min.bell_02"
const BELLS_ALL: StringName = &"core.ach_bells_all"

var _clock: FakeClock = null
var _log: MemoryLogSink = null
var _storage: InMemorySaveStorage = null
var _s: AppServices = null
var _changes: Array[String] = []
var _unlocked: Array[StringName] = []


func before_test() -> void:
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()
	_storage = InMemorySaveStorage.new(_clock)
	_changes.clear()
	_unlocked.clear()


func after_test() -> void:
	if _s != null:
		_s.dispose()
		_s = null
	assert_array(_log.unconsumed_errors()).is_empty()


func _source() -> InMemoryModuleSource:
	var src: InMemoryModuleSource = ModuleFixturePatcher.load_base(BASE)
	var r: Result = ModuleFixturePatcher.apply(src, String(WORLD), [{"op": "add", "file": "world.json", "path": "/hub/collectibles", "value": [
		{"collectible_id": String(BELL_1), "marker": "WindBellSpots/B1", "coins": 5},
		{"collectible_id": String(BELL_2), "marker": "WindBellSpots/B2", "coins": 5,
				"visible_when": {"mode": "all", "requires": [{"type": "xp_at_least", "xp": 10}]}},
	]}])
	assert_bool(r.ok).is_true()
	return src


func _build(load_save: bool = true) -> AppServices:
	var s: AppServices = TestServices.build({"clock": _clock, "log": _log, "save_storage": _storage,
			"core_data": CoreDataLoader.new(), "module_sources": [_source()]})
	assert_array(s.boot_errors).is_empty()
	s.modules.discover_all()
	assert_bool(s.worlds.has_world(WORLD)).override_failure_message(str(s.modules.get_report().to_dict())).is_true()
	if load_save:
		s.save.load_or_create()
	s.events.progress_changed.connect(func(c: ProgressChange) -> void: _changes.append(String(c.kind)))
	s.events.achievement_unlocked.connect(func(id: StringName) -> void: _unlocked.append(id))
	return s


func _writes() -> int:
	return _storage.write_ops_for(SaveManager.DOC)


func _code(r: Result) -> String:
	return "ok" if r.ok else String(r.error.code)


func test_pick_collectible_rewards_once_and_world_bonus() -> void:
	_s = _build()
	var data: SaveData = _s.save.get_data()
	var view: ProgressView = _s.save.get_progress_view()
	# 허브 목록 = 파일 순서 · 두 번째는 visible_when(XP 10 — 다른 업적 조건을 건드리지 않는 조건) 전이라 안 보임
	var list: Array[Dictionary] = _s.progression.hub_collectibles(WORLD)
	assert_int(list.size()).is_equal(2)
	assert_dict(list[0]).is_equal({"collectible_id": BELL_1, "marker": "WindBellSpots/B1", "collected": false, "visible": true})
	assert_bool(bool(list[1]["visible"])).is_false()
	assert_array(_s.progression.hub_collectibles(&"no_world")).is_empty()
	var w0: int = _writes()
	assert_str(_code(_s.progression.pick_collectible(WORLD, BELL_2))).is_equal("collectible_hidden")
	assert_str(_code(_s.progression.pick_collectible(WORLD, &"sky_garden_min.bell_99"))).is_equal("collectible_unknown")
	assert_str(_code(_s.progression.pick_collectible(&"no_world", BELL_1))).is_equal("collectible_unknown")
	assert_int(_writes()).is_equal(w0)
	# 처음 줍기 → 원소 coins · 통계 +1 · 저장 1회 · 알림(world · wallet)
	var r: Result = _s.progression.pick_collectible(WORLD, BELL_1)
	assert_str(_code(r)).is_equal("ok")
	var v: Dictionary = r.value
	assert_array(v.keys()).contains_exactly_in_any_order(["coins", "bonus_coins", "world_done", "achievements"])
	assert_int(int(v["coins"])).is_equal(5)
	assert_int(int(v["bonus_coins"])).is_equal(0)
	assert_bool(bool(v["world_done"])).is_false()
	assert_int((v["achievements"] as Array).size()).is_equal(0)
	assert_int(_writes()).is_equal(w0 + 1)
	assert_int(data.coins).is_equal(5)
	assert_int(view.get_stat(&"hub_collectibles_total")).is_equal(1)
	assert_array(Array(view.get_hub_collectibles(WORLD))).is_equal([String(BELL_1)])
	assert_array(_changes).contains(["world", "wallet"])
	assert_bool(bool(_s.progression.hub_collectibles(WORLD)[0]["collected"])).is_true()
	# 이미 주운 것 = ok · 전부 0 · 쓰기 없음
	r = _s.progression.pick_collectible(WORLD, BELL_1)
	assert_str(_code(r)).is_equal("ok")
	assert_int(int(r.value["coins"])).is_equal(0)
	assert_int(_writes()).is_equal(w0 + 1)
	assert_int(data.coins).is_equal(5)
	# XP 10 → 둘째가 보임. 마지막 하나 = 원소 코인 + 월드 보너스 30(rewards.json) · 업적 core.ach_bells_all(32번째) 한 번 · 알림은 저장 뒤 1회
	data.xp_total = 10
	data.stats["hub_collectibles_total"] = 31
	assert_bool(bool(_s.progression.hub_collectibles(WORLD)[1]["visible"])).is_true()
	_changes.clear()
	r = _s.progression.pick_collectible(WORLD, BELL_2)
	assert_str(_code(r)).is_equal("ok")
	assert_int(int(r.value["coins"])).is_equal(5)
	assert_int(int(r.value["bonus_coins"])).is_equal(30)
	assert_bool(bool(r.value["world_done"])).is_true()
	var fresh: Array = r.value["achievements"]
	assert_int(fresh.size()).is_equal(1)
	assert_str(String(fresh[0])).is_equal(String(BELLS_ALL))
	assert_int(_writes()).is_equal(w0 + 2)                                             # 업적 기록도 같은 쓰기 한 번(규칙 11)
	var bells_coins: int = int(_s.progression.get_achievement(BELLS_ALL).reward["coins"])
	assert_int(data.coins).is_equal(5 + 5 + 30 + bells_coins)
	assert_bool(view.has_achievement(BELLS_ALL)).is_true()
	assert_int(_unlocked.size()).is_equal(1)                                           # 알림 1회
	assert_str(String(_unlocked[0])).is_equal(String(BELLS_ALL))
	assert_array(_changes).contains(["world", "achievement", "wallet"])
	assert_int(_changes.count("wallet")).is_equal(1)
	assert_int(view.get_stat(&"hub_collectibles_total")).is_equal(32)


func test_pick_collectible_read_only_and_write_failure() -> void:
	_s = _build()
	var data: SaveData = _s.save.get_data()
	data.stats["hub_collectibles_total"] = 31
	# 쓰기 실패 → 모두 되돌림(지갑·통계·월드 기록·업적 기록) · 알림 0
	var before: Dictionary = data.to_dict()
	_storage.fail_next_write()
	var r: Result = _s.progression.pick_collectible(WORLD, BELL_1)
	assert_str(_code(r)).is_equal("save_write_failed")
	assert_dict(data.to_dict()).is_equal(before)
	assert_array(_unlocked).is_empty()
	assert_array(_changes).is_empty()
	_log.consume_all_errors()
	# 읽기 전용 저장 → save_read_only · 아무것도 안 바뀜 · add_play_time·evaluate_achievements도 무시(PS-6)
	_s.dispose()
	_storage = InMemorySaveStorage.new(_clock)
	var newer := SaveData.create_default(_clock.unix_now())
	newer.schema_version = 99
	newer.stats = {"hub_collectibles_total": 40, "runs_total": 2}
	_storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, JSON.stringify(newer.to_dict()))
	_s = _build()
	assert_bool(_s.save.is_read_only()).is_true()
	var ro: SaveData = _s.save.get_data()
	var ro_before: Dictionary = ro.to_dict()
	assert_str(_code(_s.progression.pick_collectible(WORLD, BELL_1))).is_equal("save_read_only")
	_s.progression.add_play_time(60)
	assert_array(_s.progression.evaluate_achievements(&"load")).is_empty()
	assert_dict(ro.to_dict()).is_equal(ro_before)
	_log.consume_all_errors()


## stats.play_time_sec(DATA_MODEL §12.3): ≤ 0 무시 · 더하기 · PlayTimeClock = Flow가 메인 메뉴 밖 ∧ 일시정지 아님 ∧ 창 앞일 때만 흐른다
## (60초 넘게 쌓이면 poll이 더함 · 멈출 때·flush 때 쌓인 정수 초를 더함 · 밀리초 나머지는 남김)
func test_play_time_clock_counts_only_active_play() -> void:
	_s = _build()
	var view: ProgressView = _s.save.get_progress_view()
	_s.progression.add_play_time(0)
	_s.progression.add_play_time(-5)
	assert_int(view.get_stat(&"play_time_sec")).is_equal(0)
	_s.progression.add_play_time(7)
	assert_int(view.get_stat(&"play_time_sec")).is_equal(7)
	var pc := PlayTimeClock.new(_s.progression, _clock)
	var disconnect_clock: Callable = pc.connect_to(_s.game)
	_clock.advance(5000)                                                              # 메인 메뉴(BOOT) — 안 셈
	pc.poll()
	assert_bool(pc.is_running()).is_false()
	pc.on_flow_changed(GameState.Flow.MAIN_MENU, GameState.Flow.HUB)
	assert_bool(pc.is_running()).is_true()
	_clock.advance(30000)
	pc.poll()                                                                         # 60초 전 — 아직 안 더함
	assert_int(view.get_stat(&"play_time_sec")).is_equal(7)
	_clock.advance(31500)
	pc.poll()                                                                         # 61.5초 → 61초 더함, 0.5초 남김
	assert_int(view.get_stat(&"play_time_sec")).is_equal(68)
	assert_int(pc.pending_msec()).is_equal(500)
	pc.on_overlay_changed(GameState.Overlay.PAUSED, true)                             # 일시정지 = 멈춤
	_clock.advance(100000)
	pc.poll()
	assert_int(view.get_stat(&"play_time_sec")).is_equal(68)
	pc.on_overlay_changed(GameState.Overlay.PAUSED, false)
	_clock.advance(2600)
	pc.on_focus_changed(false)                                                        # 창 떠남 = 멈춤 + 쌓인 초(3.1초 → 3초) 더함
	assert_int(view.get_stat(&"play_time_sec")).is_equal(71)
	_clock.advance(50000)
	pc.on_focus_changed(true)
	_clock.advance(1900)
	pc.flush()                                                                        # 종료 때 — 0.1 + 1.9 = 2초
	assert_int(view.get_stat(&"play_time_sec")).is_equal(73)
	pc.on_flow_changed(GameState.Flow.HUB, GameState.Flow.MAIN_MENU)
	_clock.advance(90000)
	pc.flush()
	assert_int(view.get_stat(&"play_time_sec")).is_equal(73)
	disconnect_clock.call()
	disconnect_clock.call()                                                           # 두 번 불러도 안전
