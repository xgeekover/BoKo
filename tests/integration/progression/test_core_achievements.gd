extends GdUnitTestSuite
## 업적 판정·알림·두 번 안 줌 — RW-T19(TEST_PLAN §3.2 · DATA_MODEL §11.1 규칙 6·11 · §11 Core 카탈로그 꼴 · ARCHITECTURE §5.14.10 PS-5·PS-6). P6-PR.
## 조립 = TestServices(제품 CompositionRoot) + **실제 Core 카탈로그**(CoreDataLoader — core/data/progression/achievements.json 등) +
##   **실제 출시 모듈 4개**(res://modules — ResModuleSource). 실행 = 세션 컨트롤러 + 제품 InstantPresenter(평가 사슬 StageOutcomeService 실물).
##   프로그램 = 그 스테이지 JSON의 기준 해답(★3 `par`). 업적 알림 = EventManager.achievement_unlocked 실제 신호를 센다.
## 대역(Mock): InMemorySaveStorage · FakeClock · FakePlatform · FakeTranslation · FakeAssetLoader · MemoryLogSink.
## SceneManager 자리에서 이 suite가 GameManager.on_route_finished(route)를 바로 부른다(test_stage_mission_flow.gd와 같은 방식).

const Fixture := preload("res://tests/support/p4_world_fixture.gd")
const W1: StringName = &"adventure_island"
## (P6-I0) Core 업적 목표 수(44·44)가 맞춰진 내놓는 네 섬 — G-3 끼우기 리허설(PR1)이 예제 월드를 하나 더 꽂아도 이 셈은 그대로여야 한다
const SHIPPED_WORLDS: Array[StringName] = [&"adventure_island", &"robo_factory", &"mystery_forest", &"space_adventure"]
const S01: StringName = &"adventure_island.s01"
const ES := ExecutionController.State
const FIRST_RUN: StringName = &"core.ach_first_run"
const FIRST_CLEAR: StringName = &"core.ach_first_clear"
const GEMS_ALL: StringName = &"core.ach_gems_all"
const THREE_STARS_ALL: StringName = &"core.ach_three_stars_all"

var _clock: FakeClock = null
var _log: MemoryLogSink = null
var _storage: InMemorySaveStorage = null
var _s: AppServices = null
var _unlocked: Array[StringName] = []          # achievement_unlocked 순서대로
var _grants: Array[RewardGrant] = []


func before_test() -> void:
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()
	_storage = InMemorySaveStorage.new(_clock)
	_unlocked.clear()
	_grants.clear()


func after_test() -> void:
	if _s != null:
		_s.stage_manager.close_stage(&"leave")
		_s.dispose()
		_s = null
	assert_array(_log.unconsumed_errors()).is_empty()


func _build() -> AppServices:
	var s: AppServices = TestServices.build({"clock": _clock, "log": _log, "save_storage": _storage,
			"core_data": CoreDataLoader.new(), "module_sources": Fixture.real_sources()})
	assert_array(s.boot_errors).is_empty()
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.modules.discover_all()
	s.save.load_or_create()
	s.game.route_requested.connect(func(route: Route) -> void: s.game.on_route_finished(route))
	s.events.achievement_unlocked.connect(func(id: StringName) -> void: _unlocked.append(id))
	s.stage_manager.stage_evaluated.connect(func(r: StageResult, g: RewardGrant) -> void:
		if r != null and r.success:
			_grants.append(g))
	return s


func _count(id: StringName) -> int:
	return _unlocked.count(id)


func _coins_of(id: StringName) -> int:
	return int(_s.progression.get_achievement(id).reward.get("coins", 0))


func _to_stage(stage_id: StringName) -> StageSession:
	_s.game.start()
	assert_bool(_s.game.open_world_map().ok).is_true()
	assert_bool(_s.game.enter_world(W1).ok).is_true()
	var r: Result = _s.game.enter_stage(stage_id)
	assert_bool(r.ok).override_failure_message(str(r.error.code if not r.ok else "")).is_true()
	return _s.stage_manager.get_session()


func _par_program(stage_id: StringName) -> Dictionary:
	for sol: Dictionary in _s.worlds.get_stage(stage_id).reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(e.get("success", false)) and int(e.get("stars", 0)) == 3:
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	assert_bool(false).override_failure_message("%s has no par reference solution" % stage_id).is_true()
	return {}


## 편집 원본을 program의 main 문장으로(제품 편집 연산) → 실행 끝까지(제품 InstantPresenter — 결과 연출까지 같은 호출 안)
func _play_par() -> void:
	var session: StageSession = _s.stage_manager.get_session()
	var m: ProgramModel = session.get_program()
	var ids: Array[String] = []
	for n: ProgramNode in m.get_main():
		ids.append(n.node_id)
	for id: String in ids:
		assert_bool(m.apply(EditOp.remove_node(id)).ok).is_true()
	var src: ProgramModel = ProgramModel.from_dict(_par_program(session.stage.stage_id)).value
	var i: int = 0
	for n2: ProgramNode in src.get_main():
		var at := SlotAddress.new()
		at.slot = &"main"
		at.index = i
		assert_bool(m.apply(EditOp.insert_node(n2.to_dict(), at)).ok).is_true()
		i += 1
	var c: ExecutionController = session.bind_presenter(InstantPresenter.new())
	assert_bool(ProgramValidator.has_errors(session.prepare())).is_false()
	c.run()
	for k: int in range(500):
		if c.get_state() == ES.SUCCEEDED or c.get_state() == ES.FAILED:
			break
		c.tick(0.016)
	assert_int(c.get_state()).is_equal(ES.SUCCEEDED)


## @test-id RW-T19
func test_achievement_awarded_once_and_notified() -> void:
	_s = _build()
	var view: ProgressView = _s.save.get_progress_view()
	# ④ 업적 목표 수 = 콘텐츠에서 센 값(데이터에서 읽음 — 지금 44·44, 콘텐츠가 바뀌면 다시 셈): 보석 엔티티 총수 · 스테이지 수
	var gems: int = 0
	var stages: int = 0
	var shipped: Array[StringName] = []
	for w: RegisteredWorld in _s.worlds.list_worlds():
		if not SHIPPED_WORLDS.has(w.module_id):        # 끼운 예제 월드(PR1 sky_garden)는 Core 카탈로그 셈 밖
			continue
		shipped.append(w.module_id)
		for st: StageDefinition in w.stages:
			stages += 1
			for e: Variant in (st.to_dict().get("entities", []) as Array):
				if typeof(e) == TYPE_DICTIONARY and String((e as Dictionary).get("type", "")) == "gem":
					gems += 1
	assert_array(shipped).contains_exactly_in_any_order(SHIPPED_WORLDS)            # 네 섬 모두 실려 있다(하나라도 빠지면 셈이 틀림)
	assert_int(int(_s.progression.get_achievement(GEMS_ALL).condition["count"])).is_equal(gems)
	assert_int(int(_s.progression.get_achievement(THREE_STARS_ALL).condition["count"])).is_equal(stages)
	# ① 조건을 처음 채우는 스테이지 성공: 실행 시작 = core.ach_first_run(평가 사슬 밖 — PS-5), 성공 = core.ach_first_clear(규칙 6 — RewardGrant)
	_to_stage(S01)
	_play_par()
	assert_int(_grants.size()).is_equal(1)
	var g1: RewardGrant = _grants[0]
	assert_bool(g1.achievements.has(String(FIRST_CLEAR))).is_true()
	assert_bool(g1.achievements.has(String(FIRST_RUN))).is_false()                     # 실행 시작에서 이미 받았다 — 두 번 안 줌
	assert_bool(view.has_achievement(FIRST_RUN)).is_true()
	assert_bool(view.has_achievement(FIRST_CLEAR)).is_true()
	assert_int(_count(FIRST_RUN)).is_equal(1)                                           # 알림 1회
	assert_int(_count(FIRST_CLEAR)).is_equal(1)
	for id: String in g1.achievements:
		assert_int(_count(StringName(id))).override_failure_message(id).is_equal(1)
	assert_int(view.get_coins()).is_equal(g1.coins + _coins_of(FIRST_RUN))            # 보상 1회(지갑 = 평가 보상 + 실행 시작 업적)
	var recorded: Array = Array(view.get_achievement_ids())
	var coins_after_first: int = view.get_coins()
	var notified: int = _unlocked.size()
	# ② 같은 조건을 다시 채움 — 재성공 · evaluate_achievements(&"load") · &"run_started": 기록·보상·알림 0(저장 기록이 열쇠)
	assert_bool(_s.game.dismiss_result().ok).is_true()
	_play_par()
	assert_int(_grants.size()).is_equal(2)
	var g2: RewardGrant = _grants[1]
	assert_array(Array(g2.achievements)).is_empty()
	assert_int(view.get_coins()).is_equal(coins_after_first + g2.coins)                 # 재성공 보상(replay)만
	assert_array(_s.progression.evaluate_achievements(&"load")).is_empty()
	_s.progression.record_run_started(S01, &"run")
	assert_array(Array(view.get_achievement_ids())).contains_exactly_in_any_order(recorded)
	assert_int(_unlocked.size()).is_equal(notified)
	assert_int(view.get_coins()).is_equal(coins_after_first + g2.coins)
	# ③ 읽기 전용 저장(M-5 — 새 빌드가 쓴 저장)에서 처음 채움: 기록·보상·알림 0
	_s.stage_manager.close_stage(&"leave")
	_s.dispose()
	_storage = InMemorySaveStorage.new(_clock)
	var newer := SaveData.create_default(_clock.unix_now())
	newer.schema_version = 99
	newer.stats = {"runs_total": 3, "gems_collected_total": 50, "hub_collectibles_total": 40}
	_storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, JSON.stringify(newer.to_dict()))
	_unlocked.clear()
	_s = _build()
	assert_bool(_s.save.is_read_only()).is_true()
	var ro: ProgressView = _s.save.get_progress_view()
	assert_array(_s.progression.evaluate_achievements(&"load")).is_empty()
	_s.progression.record_run_started(S01, &"run")
	assert_array(Array(ro.get_achievement_ids())).is_empty()
	assert_int(ro.get_coins()).is_equal(0)
	assert_array(_unlocked).is_empty()
	_log.consume_all_errors()


## 저장을 불러온 직후 평가(&"load" — 새로 정의된 업적을 옛 저장에 한 번): 조건을 이미 채운 옛 진행 → 한 번 받고(보상 = 코인·꾸미기), 두 번째는 0.
## 숨김 업적 core.ach_three_stars_all의 보상 = 꾸미기 core.cos_hat_crown(코인 0). 저장 쓰기·알림은 부른 쪽(App — 변경 요청) 몫이라 여기서는 기록만 본다
func test_load_evaluation_grants_old_progress_once() -> void:
	_s = _build()
	var data: SaveData = _s.save.get_data()
	for i: int in range(44):
		data.stages["old_world.s%02d" % (i + 1)] = {"completed": true, "best_stars": 3, "attempts": 1}
	data.stats["gems_collected_total"] = 44
	data.stats["hub_collectibles_total"] = 32
	var fresh: Array[StringName] = _s.progression.evaluate_achievements(&"load")
	for id: StringName in [THREE_STARS_ALL, GEMS_ALL, &"core.ach_gems_10", &"core.ach_bells_all", FIRST_CLEAR, &"core.ach_stages_30",
			&"core.ach_stars_60", &"core.ach_three_stars_20"]:
		assert_bool(fresh.has(id)).override_failure_message(String(id)).is_true()
	assert_bool(fresh.has(FIRST_RUN)).is_false()                                       # runs_total 0
	assert_bool(_s.progression.get_achievement(THREE_STARS_ALL).hidden).is_true()
	assert_bool(data.cosmetics_owned.has("core.cos_hat_crown")).is_true()
	var expected_coins: int = 0
	for id2: StringName in fresh:
		expected_coins += _coins_of(id2)
	assert_int(data.coins).is_equal(expected_coins)
	assert_int(int((data.achievements[String(GEMS_ALL)] as Dictionary)["unlocked_at"])).is_equal(_clock.unix_now())
	# 카탈로그 순서(Core 파일 순 → 모듈 등록 순)
	var order: Array[StringName] = []
	for a: AchievementDefinition in _s.progression.all_achievements():
		if fresh.has(a.achievement_id):
			order.append(a.achievement_id)
	assert_array(fresh).is_equal(order)
	assert_array(_s.progression.evaluate_achievements(&"load")).is_empty()
	assert_int(data.coins).is_equal(expected_coins)
	assert_array(_unlocked).is_empty()
	# Core 카탈로그 + 모듈 정의 합치기(DATA_MODEL §11 — 꾸미기 Core 19 + 모듈 4 = 23 · 업적 Core 21 + 모듈 4 = 25, Core 먼저)
	var all_cos: Array[CosmeticDefinition] = _s.progression.all_cosmetics()
	var ach: Array[AchievementDefinition] = _s.progression.all_achievements()
	assert_int(all_cos.size()).is_equal(23)
	assert_int(ach.size()).is_equal(25)
	for i2: int in range(all_cos.size()):
		assert_bool(String(all_cos[i2].cosmetic_id).begins_with("core.")).is_equal(i2 < 19)
	for i3: int in range(ach.size()):
		assert_bool(String(ach[i3].achievement_id).begins_with("core.")).is_equal(i3 < 21)
	assert_int(_s.progression.list_cosmetics(&"hat").size()).is_equal(4 + 4)          # Core 모자 4 + 모듈 월드 완료 모자 4
	var module_hat: CosmeticDefinition = all_cos[19]
	assert_str(String(_s.progression.get_cosmetic(module_hat.cosmetic_id).cosmetic_id)).is_equal(String(module_hat.cosmetic_id))                                                 # evaluate_achievements는 알리지 않는다(PS-5 — 부른 쪽)
