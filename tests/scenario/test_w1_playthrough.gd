extends GdUnitTestSuite
## SCN-04 `test_w1_full_autoplay`(TEST_PLAN §3.14 · REQ-PROC-141 · PHASE4_PLAN 부록 C E-11) — P4-I2 단계 4. headless(C6).
## **새 저장** → 첫 실행(언어 ko · 별명 건너뛰기 — OD-21) → 첫 월드 허브(오프닝 컷신을 끝까지) → NPC 대화 → 미션 패널 「시작!」 → 퍼즐 →
## **W1 12 스테이지를 ★3 기준 해답으로 차례대로**(미션 m01~m05 — 보상 「다음 단계」 · 미션 끝 = 허브(완료 대사) · s10 = 「새 섬으로」 → 월드맵 →
## W1 「들어가기」) → 월드 완료 · 다음 월드 열림 · 막힘 0 · BokoLog ERROR 0.
## **지나가는 길(E-11)**: 모든 진행은 GameManager 흐름 요청(화면 단추가 부르는 그대로 — T4 · T7 · T9/T10 · T11 · T5 · T6)과 SceneManager 실제 화면
##   전이(HUB · PUZZLE · WORLD_MAP — 모듈 entry_scene 로드·입구 검사·HookHost)로. 입력 = 공개 신호(단추 pressed · InputManager.trigger interact ·
##   제품 편집 연산) — tests/support/scenario_driver.gd 머리 주석(걷기 대신 앵커 앞에 세우기 · 블록 끌기 대신 편집 연산 — 실제 GUI 입력 짝은
##   tests/ui/test_w1_playthrough_windowed.gd, E-4).
## **단언**: 스테이지마다 성공 ★3 · stage_evaluated 1회 · 보상 화면 · 미션 m01~m05 완료 · 월드 완료 기록 · 지갑 코인·XP = 받은 RewardGrant 합(0보다 큼) ·
##   월드 완료 보상(cos_hat_leaf 지급 · ach_world_complete 달성 — s12 grant) · 허브 변화(state_props — 미션마다 그 소품만 새로 켜짐, 정본 world.json
##   hub.state_props) · 월드맵 W1 카드 completed · 막힘(기다림 상한 초과) 0 · BokoLog ERROR 0.
## **SCN-04 원형(P5-I — VR-4, TEST_PLAN §5.7 Phase 4 표의 "W2 열림")**: 다음 월드 = **실제 W2**(`res://modules/robo_factory` — world.json 해금 =
##   GAME_DESIGN §7.1 `stage_completed adventure_island.s10`)의 **월드맵 카드 상태**(s10 전 locked → s10 보상 「새 섬으로」 · 카드 open · 「새 섬이 열렸어!」 ·
##   끝에도 open) + 그려진 이름표(보이는 Tag_<W2>) · 사슬의 다음 칸(W2·W3 스테이지가 문지기인 W3·W4)은 끝에도 locked. W1 12 스테이지는 P4부터 원형.
## **실물**: 셸 전부(main.tscn · App.boot · CompositionRoot · SceneManager · UIManager · InputManager · 첫 실행·월드맵·허브·HUD·대화·컷신·미션 패널·
##   퍼즐·보상 화면) · 실제 W1 모듈(ResModuleSource) · HookHost·오프닝 스크립트 · 평가 사슬(StageManager → StageOutcomeService → ProgressionService ·
##   MissionService) · 실제 Core 카탈로그·GodotTranslationAdapter. **대역**: TestServices 기본(FakeClock · FakePlatform · InMemorySaveStorage(빈 저장 —
##   "first_run": true) · MemoryLogSink).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const G := preload("res://tests/scenario/full_game_support.gd")

const W1: StringName = &"adventure_island"
## 지금의 W2(P5-T — 실제 robo_factory가 res://modules에 있으면 그것(원형), 없으면 견본 sample_w2 — TestModuleRoots)
var W2: StringName = TestModuleRoots.w2_id()
const LUMI: StringName = &"adventure_island.npc_lumi"
const BAU: StringName = &"adventure_island.npc_bau"
const SOL: StringName = &"adventure_island.npc_sol"
## W1 미션 표(정본 world.json — adventure_island.md §2.2): 미션 · NPC · 스테이지 · 끝나면 새로 켜지는 허브 소품(hub.state_props)
const PLAN: Array[Dictionary] = [
	{"mission": &"adventure_island.m01", "npc": LUMI, "stages": [&"adventure_island.s01", &"adventure_island.s02"], "props": ["FlagWaving"]},
	{"mission": &"adventure_island.m02", "npc": LUMI, "stages": [&"adventure_island.s03", &"adventure_island.s04", &"adventure_island.s05"],
		"props": ["LumiMapOnTower"]},
	{"mission": &"adventure_island.m03", "npc": BAU, "stages": [&"adventure_island.s06", &"adventure_island.s07", &"adventure_island.s08"],
		"props": ["BridgeFixed"]},
	{"mission": &"adventure_island.m04", "npc": SOL, "stages": [&"adventure_island.s09", &"adventure_island.s10"],
		"props": ["WindRoadRibbon", "BakerySmoke"]},
	{"mission": &"adventure_island.m05", "npc": LUMI, "stages": [&"adventure_island.s11", &"adventure_island.s12"], "props": ["BokoStatue"]},
]
const W2_UNLOCK_STAGE: StringName = &"adventure_island.s10"
const COS_HAT: StringName = &"adventure_island.cos_hat_leaf"
const ACH_DONE: StringName = &"adventure_island.ach_world_complete"

var _p: P4Shell = null
var _d: ScenarioDriver = null


func after_test() -> void:
	if _p != null:
		await _p.close()
		_p = null
	_d = null
	assert_bool(get_tree().paused).is_false()


## @test-id SCN-04
func test_w1_full_autoplay(timeout: int = 600000) -> void:
	var t0: int = Time.get_ticks_msec()
	assert_bool(TestModuleRoots.w2_is_sample()).override_failure_message("prototype input = the real W2 in res://modules").is_false()
	_p = P4Shell.new()
	await _p.open(self, {"first_run": true, "clock": SystemClock.new()}, [P4Shell.W1_ROOT])
	_d = ScenarioDriver.new(_p)
	var s: AppServices = _p.services()
	var ids: Array[String] = []
	for c: WorldCard in s.world_manager.list_world_cards():
		ids.append("%s:%s" % [c.world_id, c.state])
	_d.note("start: new save (timeout %d ms) — world cards %s" % [timeout, str(ids)])
	assert_bool(s.save.get_progress_view().has_progress()).is_false()
	assert_bool(s.game.is_first_run()).is_true()
	# ① 첫 실행 → 첫 월드 허브(첫 진입 = 오프닝 컷신을 끝까지 → 길 안내·조작 카드)
	assert_bool(await _d.finish_first_run("ko")).override_failure_message(_why()).is_true()
	assert_str(String(_p.sh.scenes().get_current_route().world_id)).is_equal(String(W1))
	assert_bool(_p.hub().is_first_entry()).override_failure_message("the first hub visit is not a first entry").is_true()
	assert_bool(await _d.settle_hub(false)).override_failure_message(_why()).is_true()
	assert_bool(s.save.get_progress_view().get_world_record(W1).get("first_entered_at", null) != null).is_true()
	var props_seen: Dictionary = _p.hub().get_state_props()
	_d.note("hub props at first entry: %s" % str(props_seen))
	for k: Variant in props_seen.keys():
		assert_bool(bool(props_seen[k])).override_failure_message("hub prop %s already on at first entry" % k).is_false()
	var w2_before: WorldCard = s.world_manager.get_world_card(W2)
	assert_object(w2_before).override_failure_message("W2 not registered").is_not_null()
	assert_str(String(w2_before.state)).override_failure_message("W2 open before s10").is_equal("locked")
	# ② 미션 m01~m05 · 스테이지 s01~s12
	var expect_on: Array[String] = []
	for m: Dictionary in PLAN:
		var mission: StringName = m["mission"]
		var stages: Array = m["stages"]
		var offer: MissionOffer = await _d.talk_to(m["npc"])
		assert_object(offer).override_failure_message(_why()).is_not_null()
		assert_str(String(offer.mission.mission_id)).is_equal(String(mission))
		assert_str(String(offer.state)).is_equal("available")
		assert_bool(await _d.start_mission_stage(mission, stages[0])).override_failure_message(_why()).is_true()
		assert_str(String(s.save.get_progress_view().get_mission_state(mission))).is_equal("accepted")
		for i: int in range(stages.size()):
			var sid: StringName = stages[i]
			var res: StageResult = await _d.solve_current_stage(3)
			assert_object(res).override_failure_message(_why()).is_not_null()
			assert_bool(res.success).is_true()
			assert_int(res.stars).override_failure_message("%s stars" % sid).is_equal(3)
			assert_int(s.save.get_progress_view().get_stage_best_stars(sid)).is_equal(3)
			if i + 1 < stages.size():
				assert_bool(await _d.next_stage_arrive(stages[i + 1])).override_failure_message(_why()).is_true()
				continue
			# 미션 마지막 스테이지: 주 행동(아이가 누를 가장 큰 단추)
			assert_bool(s.save.get_progress_view().is_mission_completed(mission)).override_failure_message("%s not completed" % mission).is_true()
			# (P5-T — G-3 리허설에서 드러남) 이 스테이지 성공이 연 섬 = 그 평가의 보상 기록(RewardGrant.unlocked.worlds). s10은 W2를 반드시 연다.
			# 콘텐츠가 더해져 다른 스테이지가 섬을 열 수도 있다(예: 리허설 sky_garden — 해금 = W1 완료 → s12) — 그때도 같은 「새 섬으로」 길
			var last_grant: RewardGrant = (_d.evaluated[_d.evaluated.size() - 1] as Array)[2]
			var opened: Array = Array(last_grant.unlocked.get(&"worlds", [])) if last_grant != null else []
			if sid == W2_UNLOCK_STAGE:
				assert_array(opened).override_failure_message("s10 must open W2: %s" % str(opened)).contains([String(W2)])
			var act: StringName = await _d.finish_reward()
			if not opened.is_empty():
				# 다음 섬 해금(GAME_DESIGN §7.1) → 「새 섬으로」 → 월드맵 · 연 섬 카드 open + 「새 섬이 열렸어!」 (s10 = W2 — P4 변형이면 견본 W2)
				assert_str(String(act)).override_failure_message(_why()).is_equal("new_world")
				assert_bool(await _d.wait_top(&"world_map", "world map after new_world")).override_failure_message(_why()).is_true()
				for wid: Variant in opened:
					var wc: WorldMapModel.Entry = _d.world_card(StringName(String(wid)))
					assert_object(wc).override_failure_message("no %s card on the world map" % String(wid)).is_not_null()
					assert_str(String(wc.state)).is_equal("open")
					assert_bool(wc.is_new).override_failure_message("%s card not marked new" % String(wid)).is_true()
					_d.note("world map after %s: %s card state=%s new=%s · W1 state=%s" % [sid, String(wid), wc.state, wc.is_new, _d.world_card(W1).state])
				assert_bool(await _d.enter_world_from_map(W1)).override_failure_message(_why()).is_true()
			else:
				assert_str(String(act)).override_failure_message(_why()).is_equal("mission_end")
				assert_bool(await _d.wait_route(Route.Kind.HUB, "mission end → hub")).override_failure_message(_why()).is_true()
				var hub_route: Route = _p.sh.scenes().get_current_route()
				assert_str(String(hub_route.args.get("outro_mission", ""))).is_equal(String(mission))    # T10 미션 끝 = 허브 + 완료 대사
				assert_str(String(hub_route.anchor)).is_equal(String(s.worlds.get_world(W1).world.find_npc(m["npc"]).hub_anchor))
				_d.note("mission end %s → hub anchor=%s outro=%s" % [mission, hub_route.anchor, hub_route.args.get("outro_mission", "")])
			assert_bool(await _d.settle_hub(false)).override_failure_message(_why()).is_true()
		# 허브 변화: 이 미션이 켠 소품만 새로 켜짐(그 앞 미션 것은 그대로)
		var props_now: Dictionary = _p.hub().get_state_props()
		for k: Variant in m["props"]:
			expect_on.append(String(k))
		_d.note("hub props after %s: %s" % [mission, str(props_now)])
		for k: Variant in props_now.keys():
			assert_bool(bool(props_now[k])).override_failure_message("hub prop %s after %s" % [k, mission]).is_equal(expect_on.has(String(k)))
	# ③ 끝: 월드 완료 · 진행 기록 · 보상 합 · 꾸미기·업적 · 월드맵 카드
	var view: ProgressView = s.save.get_progress_view()
	assert_int(_d.evaluated.size()).is_equal(12)
	var coins: int = 0
	var xp: int = 0
	for e: Array in _d.evaluated:
		var g: RewardGrant = e[2]
		assert_object(g).is_not_null()
		assert_bool(g.first_clear).override_failure_message("%s not a first clear" % e[0]).is_true()
		coins += g.coins
		xp += g.xp
	assert_int(coins).is_greater(0)
	assert_int(xp).is_greater(0)
	# (P6-PR — DATA_MODEL §11.1 규칙 11 · PS-5) 실행 시작 때 판정한 Core 업적(평가 사슬 밖 — core.ach_first_run 등)의 코인도 지갑에 든다
	var in_grants: Dictionary = {}
	for e3: Array in _d.evaluated:
		for aid: String in (e3[2] as RewardGrant).achievements:
			in_grants[aid] = true
	var outside: int = 0
	var outside_ids: Array = []
	for aid2: String in view.get_achievement_ids():
		if not in_grants.has(aid2):
			outside_ids.append(aid2)
			outside += int(s.progression.get_achievement(StringName(aid2)).reward.get("coins", 0))
	# (P6-F2 BUG-0082 · RA-02) grant 밖 = 실행 시작 길뿐 — 새 게임에서 W1만 하면 정확히 「보코가 움직였다!」(core.ach_first_run). 스테이지 문턱 업적
	# (10스테이지 · 힌트 없이 10번 …)이 보상 화면 배지에서 다음 실행 토스트로 밀리면 여기서 진다
	assert_array(G.misplaced_outside(s, outside_ids)).override_failure_message("achievements unlocked outside the stage grant: %s" % str(outside_ids)) \
			.is_empty()
	assert_array(outside_ids).override_failure_message("outside the stage grants: %s" % str(outside_ids)).is_equal(["core.ach_first_run"])
	assert_int(view.get_coins()).override_failure_message("wallet %d ≠ grants %d + run-start achievements %d" % [view.get_coins(), coins, outside]) \
			.is_equal(coins + outside)
	assert_int(view.get_xp_total()).override_failure_message("xp %d ≠ grants %d" % [view.get_xp_total(), xp]).is_equal(xp)
	var last: RewardGrant = _d.evaluated[11][2]
	assert_bool(last.items.has(String(COS_HAT))).override_failure_message("world complete item: %s" % str(last.items)).is_true()
	assert_bool(last.achievements.has(String(ACH_DONE))).override_failure_message("world achievement: %s" % str(last.achievements)).is_true()
	assert_bool(view.is_world_completed(W1)).is_true()
	assert_int(view.stages_completed_in_world(W1)).is_equal(12)
	assert_int(view.stars_in_world(W1)).is_equal(36)
	for m2: Dictionary in PLAN:
		assert_bool(view.is_mission_completed(m2["mission"])).is_true()
	assert_bool(view.owns_cosmetic(COS_HAT)).is_true()
	assert_bool(view.has_achievement(ACH_DONE)).is_true()
	assert_bool(await _d.open_world_map_from_hub()).override_failure_message(_why()).is_true()
	var w1c: WorldMapModel.Entry = _d.world_card(W1)
	var w2e: WorldMapModel.Entry = _d.world_card(W2)
	assert_str(String(w1c.state)).is_equal("completed")
	assert_int(w1c.stars_earned).is_equal(36)
	assert_str(String(w2e.state)).is_equal("open")                       # 원형(P5-I) — 실제 W2
	var w2_tag: Button = _d.world_map_screen().get_tag(W2)
	assert_bool(w2_tag != null and w2_tag.is_visible_in_tree()).override_failure_message("W2 tag not drawn on the world map").is_true()
	# 사슬의 다음 칸: W2·W3 스테이지가 문지기인 월드는 W1을 다 끝내도 locked(데이터 — world.json 해금 조건이 W1 밖 스테이지)
	var later_locked: Array[String] = []
	for rw: RegisteredWorld in s.worlds.list_worlds():
		if rw.module_id == W1 or rw.module_id == W2:
			continue
		var reqs: Array = rw.world.unlock.get("requires", []) as Array
		var gated_outside_w1: bool = false
		for c: Variant in reqs:
			var cd: Dictionary = c
			var target: String = String(cd.get("stage_id", "")).get_slice(".", 0) if cd.has("stage_id") else String(cd.get("world_id", ""))
			if not target.is_empty() and target != String(W1):
				gated_outside_w1 = true
		if gated_outside_w1:
			assert_str(String(_d.world_card(rw.module_id).state)).override_failure_message("%s opened by W1" % rw.module_id).is_equal("locked")
			later_locked.append(String(rw.module_id))
	_d.note("end: later worlds still locked %s" % str(later_locked))
	_d.note("end: W1 card=%s stars=%d/%d · W2 card=%s · coins=%d xp=%d · cosmetics=%s · achievements=%s · %d ms" % [w1c.state,
			w1c.stars_earned, w1c.stars_total, w2e.state, view.get_coins(), view.get_xp_total(), str(view.get_cosmetics_owned()),
			str(view.get_achievement_ids()), Time.get_ticks_msec() - t0])
	# ④ 막힘 0 · BokoLog ERROR 0
	for line: String in _d.trace:
		print("SCN_04 ", line)
	assert_array(Array(_d.stuck)).override_failure_message("stuck: %s" % str(_d.stuck)).is_empty()
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	assert_array(errs).override_failure_message("BokoLog ERROR: %s" % str(errs)).is_empty()
	print("SCN_04 RESULT: stages=%d stuck=%d errors=%d ms=%d" % [_d.evaluated.size(), _d.stuck.size(), errs.size(), Time.get_ticks_msec() - t0])


func _why() -> String:
	var tail: PackedStringArray = _d.trace.slice(maxi(0, _d.trace.size() - 4)) if _d != null else PackedStringArray()
	return "stuck=%s | last=%s | %s" % [str(_d.stuck) if _d != null else "-", str(tail), _d.where() if _d != null else "-"]
