extends GdUnitTestSuite
## **SCN-07 `test_w2_w4_full_autoplay` — W2~W4 처음부터 끝까지**(TEST_PLAN §3.14 v0.7.20 · Queen Q-I-1 · P5-I 단계 3 — PHASE5_STEP3_BRIEF §2-4, SCN-04 W1 꼴 그대로 — headless C6). 월드마다:
##   저장(그 섬이 막 열린 아이) → 메인 메뉴 「🗺 월드맵」 → 그 섬 카드 open(그린 이름표·별 0/3n) → 「들어가기」 → 허브 첫 진입(조작 카드 ✕) →
##   **world.json 미션 차례대로** NPC 대화(앵커 앞에 세우고 E) → 미션 패널 「시작!」 → 그 미션의 스테이지를 **★3 기준 해답**으로(편집 연산 — 함수·변수 포함,
##   ProgramFill) 「실행」 → 보상(그린 별 3개 · 그린 코인 글 = 받은 코인) → 「다음 단계」/「섬으로」/「새 섬으로」 → 허브 변화(state_props — 데이터에서 센 기대값) →
##   해금(다음 월드 문지기 스테이지 = 보상 「새 섬으로」 → 월드맵 · 그 섬 카드 open·새 섬) → 마지막 스테이지 = **월드 완료 흐름**(completion.cutscene ·
##   finale이 있는 월드: 보상 "섬에 이야기가 기다려!" 한 줄 → 미션 대사 → 완료 컷신(실제 훅 — 끝까지) → finale = 끝 화면(그린 제목·별·섬 수) → 「월드맵」) →
##   월드맵(그 섬 카드 completed · 그린 별 3n/3n · ✓ 표시 · 🎬 다시 보기 = 이야기 있는 섬만) → 다시 허브(마지막 미션 소품) → 막힘 0 · BokoLog ERROR 0.
## 데이터에서 읽는 것(고정 목록 없음): 미션·NPC·스테이지 차례(world.json missions · manifest stage_list) · 허브 소품 보임 규칙(hub.state_props
##   visible_when·hidden_when — 이 시험이 따로 평가) · 해금(다음 월드 world.json unlock) · 월드 완료 보상(world.json rewards.world_complete.items ·
##   achievements condition world_completed) · 이야기 유무(completion.cutscene · finale).
## **시작 저장**(입력 견본 — "이미 있던 저장 파일", P4Shell save_text): tests/fixtures/saves/v1/p4_w1_through_s10.json(W1 s01~s10 ★3 — W2가 열림) +
##   그 섬 해금 사슬의 앞 스테이지 기록(예: W3 = W2 s01~s09 ★3 — 그 world.json unlock이 가리키는 스테이지까지, 데이터에서 셈). 진행을 만드는 공개 경로를
##   대신하지 않는다 — 시험하는 섬의 진행은 전부 화면 단추·입력 의도·편집 연산으로 만든다(VR-2). W1 → W2 해금 길은 SCN-04가, 여기는 W2 → W3 · W3 → W4.
## **사람 몸짓 대신 한 것**: ScenarioDriver 머리 주석 그대로(걷기 = 앵커 앞에 세우기 · 블록 끌기 = 편집 연산). 창 모드 짝(실제 GUI 입력)은 자동 대리 점검
##   (P5-D — tools/development/auto_playcheck w2~w4 대본)이 맡는다 — 창 확인 대기.
## **실물**: 셸 전부(main.tscn · App.boot · SceneManager · UIManager · InputManager · 월드맵·허브·HUD·대화·미션 패널·퍼즐·보상·컷신·끝 화면) · 실제
##   W2~W4 모듈(ResModuleSource res://modules) · HookHost·완료 컷신 훅 · 평가 사슬 · Core 카탈로그 · GodotTranslationAdapter. **대역**: TestServices 기본
##   (FakePlatform · InMemorySaveStorage(시작 저장) · MemoryLogSink) · 시계 = 제품 SystemClock(HookHost 예약 — SCN-04와 같음).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const G := preload("res://tests/scenario/full_game_support.gd")
const SAVE_BASE: String = "res://tests/fixtures/saves/v1/p4_w1_through_s10.json"
const W1: StringName = &"adventure_island"

var _p: P4Shell = null
var _d: ScenarioDriver = null


func after_test() -> void:
	if _p != null:
		await _p.close()
		_p = null
	_d = null
	assert_bool(get_tree().paused).is_false()


## @test-id SCN-07
## 월드마다(출시 4개 중 W1 다음 — content_rules.json release_worlds를 world.json map.order 차례로) 셸을 새로 띄워 처음부터 끝까지 — 한 월드가 막혀도
## (그 자리에서 실패로 적고) 다음 월드를 돈다. 단계 4 실측: W2 184 s · W3 141 s · W4 232 s(합 약 9.3분).
## 한도 = `timeout` 인수 **2,900 s**(P8-T · D-168 — 실측 최대 557.8 s(hvvs 556.4) × 5 = 2,789 이상, TEST_PLAN §4.1. 이전 1,800 s)
func test_w2_w4_full_autoplay(timeout: int = 2900000) -> void:
	var order: Array[StringName] = _later_release_worlds()
	assert_array(order).override_failure_message("no release world after W1 — content_rules.json release_worlds").is_not_empty()
	var played: Array[String] = []
	for wid: StringName in order:
		await _play_world(wid, timeout)
		played.append(String(wid))
		if _p != null:
			await _p.close()
			_p = null
		_d = null
	print("SCN_07 RESULT: worlds=%s" % str(played))


## 출시 월드(content_rules.json release_worlds) 중 W1을 뺀 것 — world.json map.order → module_id 차례
func _later_release_worlds() -> Array[StringName]:
	var keyed: Array = []
	for rid: String in TestModuleRoots.release_worlds():
		if rid == String(W1):
			continue
		keyed.append([int((_world_json(rid).get("map", {}) as Dictionary).get("order", 0)), rid])
	keyed.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]) or (int(a[0]) == int(b[0]) and String(a[1]) < String(b[1])))
	var out: Array[StringName] = []
	for e: Array in keyed:
		out.append(StringName(String(e[1])))
	return out


# ================================================================================================ 대본
func _play_world(world_id: StringName, timeout_ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	var start: Dictionary = _start_save(world_id)
	assert_bool(bool(start["ok"])).override_failure_message(String(start.get("why", ""))).is_true()
	_p = P4Shell.new()
	await _p.open(self, {"clock": SystemClock.new()}, [P4Shell.W1_ROOT], JSON.stringify(start["doc"]))
	_d = ScenarioDriver.new(_p)
	var s: AppServices = _p.services()
	var rw: RegisteredWorld = s.worlds.get_world(world_id)
	assert_object(rw).override_failure_message("%s not registered: %s" % [world_id, str(s.modules.get_report().to_dict())]).is_not_null()
	if rw == null:
		return
	var w: WorldDefinition = rw.world
	var stage_list: Array[StringName] = rw.manifest.stage_list
	var n: int = stage_list.size()
	var story: bool = w.completion_cutscene != &"" or w.completion_finale
	var coins0: int = s.save.get_progress_view().get_coins()
	var xp0: int = s.save.get_progress_view().get_xp_total()
	var ach0: PackedStringArray = s.save.get_progress_view().get_achievement_ids()   # (P6-PR) 평가 사슬 밖 업적 코인 셈(아래 ④)
	var done_stages: Dictionary = {}
	for k: Variant in (start["stages"] as Array):
		done_stages[String(k)] = true
	var done_missions: Dictionary = {}
	_d.note("start %s (timeout %d ms): save = %s + %d prerequisite stages · %d stages · %d missions · story=%s (cutscene=%s finale=%s)" % [world_id, timeout_ms,
			SAVE_BASE.get_file(), (start["added"] as Array).size(), n, w.missions.size(), story, w.completion_cutscene, w.completion_finale])
	# ① 메인 메뉴 → 월드맵: 이 섬 카드 open · 그린 이름표 · 별 0/3n
	if not _ok(await _d.main_menu_to_world_map()):
		return
	var card0: WorldMapModel.Entry = _d.world_card(world_id)
	assert_object(card0).override_failure_message("no %s card" % world_id).is_not_null()
	assert_str(String(card0.state)).override_failure_message("%s card before play" % world_id).is_equal("open")
	var drawn0: Dictionary = _d.world_map_drawn(world_id)
	assert_bool(bool(drawn0["tag"])).override_failure_message("%s tag not drawn: %s" % [world_id, str(drawn0)]).is_true()
	assert_str(String(drawn0["tag_stars"])).is_equal("0/%d" % (3 * n))
	assert_str(String(drawn0["mark"])).override_failure_message("open card shows a mark: %s" % str(drawn0)).is_equal("")
	# (P5-I2 RB-03) 시작 때 골라진 카드(맨 앞 새 섬 — W2 시작 = 이 섬 0 / 3n · W3·W4 시작 = 아직 안 들어간 앞 섬 W2의 일부 진행)의 별 글 =
	# 시작 저장에서 센 번 별 / 3 × stage_list(끝에서만 보면 earned = total이라 "번 별 대신 최대 별" 꼴을 못 가른다)
	var sel: StringName = _d.world_map_screen().get_selected()
	var sel_rw: RegisteredWorld = s.worlds.get_world(sel)
	assert_object(sel_rw).override_failure_message("selected %s not registered" % sel).is_not_null()
	if sel_rw != null:
		var doc_stages: Dictionary = (((start["doc"] as Dictionary)["progress"] as Dictionary)["stages"]) as Dictionary
		var earned0: int = 0
		for sid: StringName in sel_rw.manifest.stage_list:
			var rec0: Variant = doc_stages.get(String(sid), null)
			if rec0 is Dictionary and bool((rec0 as Dictionary).get("completed", false)):
				earned0 += int((rec0 as Dictionary).get("best_stars", 0))
		if sel == world_id:
			assert_int(earned0).is_equal(0)
		assert_str(String(drawn0["card_stars"])).override_failure_message("card stars before play (selected %s): %s" % [sel, str(drawn0)]) \
				.is_equal("%d/%d" % [earned0, 3 * sel_rw.manifest.stage_list.size()])
	_d.note("world map before: %s" % str(drawn0))
	# ② 들어가기 → 허브(첫 진입)
	if not _ok(await _d.enter_world_from_map(world_id)):
		return
	assert_bool(_p.hub().is_first_entry()).override_failure_message("first visit to %s is not a first entry" % world_id).is_true()
	if not _ok(await _d.settle_hub(false)):
		return
	_check_props(w, done_stages, done_missions, "first entry")
	# ③ 미션 차례대로
	var coins_seen: int = 0
	var xp_seen: int = 0
	var unlock_seen: Array[String] = []
	for m: MissionDefinition in w.missions:
		var offer: MissionOffer = await _d.talk_to(m.npc_id)
		if not _ok(offer != null):
			return
		assert_str(String(offer.mission.mission_id)).is_equal(String(m.mission_id))
		assert_str(String(offer.state)).is_equal("available")
		if not _ok(await _d.start_mission_stage(m.mission_id, m.stage_ids[0])):
			return
		for i: int in range(m.stage_ids.size()):
			var sid: StringName = m.stage_ids[i]
			var res: StageResult = await _d.solve_current_stage(3)
			if not _ok(res != null):
				return
			assert_bool(res.success).is_true()
			assert_int(res.stars).override_failure_message("%s stars" % sid).is_equal(3)
			done_stages[String(sid)] = true
			var grant: RewardGrant = (_d.evaluated[_d.evaluated.size() - 1] as Array)[2]
			coins_seen += grant.coins
			xp_seen += grant.xp
			var rd: Dictionary = await _d.reward_drawn()
			if not _ok(bool(rd["ok"])):
				return
			assert_int(int(rd["stars"])).override_failure_message("%s drawn stars %s" % [sid, str(rd)]).is_equal(3)
			if grant.coins > 0:
				assert_str(String(rd["coins_text"])).override_failure_message("%s drawn coins" % sid).is_equal(
						tr("core.ui.reward.coins").format({"n": grant.coins}))
			if i + 1 < m.stage_ids.size():
				if not _ok(await _d.next_stage_arrive(m.stage_ids[i + 1])):
					return
				continue
			# 미션 마지막 스테이지
			done_missions[String(m.mission_id)] = true
			assert_bool(s.save.get_progress_view().is_mission_completed(m.mission_id)).override_failure_message("%s not completed" % m.mission_id) \
					.is_true()
			var opened: Array = Array(grant.unlocked.get(&"worlds", []))
			var world_done: bool = s.save.get_progress_view().is_world_completed(world_id)
			assert_bool(bool(rd["story"])).override_failure_message("%s story line %s (world_done=%s story=%s)" % [sid, str(rd), world_done, story]) \
					.is_equal(world_done and story)
			if not opened.is_empty():
				# 해금(GAME_DESIGN §7.1 — 다음 월드 문지기) → 「새 섬으로」 → 월드맵 · 연 섬 카드 open + 새 섬 → 이 섬으로 돌아감
				if not _ok((await _d.finish_reward()) == &"new_world") or not _ok(await _d.wait_top(&"world_map", "world map after new_world")):
					return
				for wid: Variant in opened:
					var wc: WorldMapModel.Entry = _d.world_card(StringName(String(wid)))
					assert_object(wc).override_failure_message("no %s card" % String(wid)).is_not_null()
					assert_str(String(wc.state)).is_equal("open")
					assert_bool(wc.is_new).override_failure_message("%s card not marked new" % String(wid)).is_true()
					assert_bool(bool(_d.world_map_drawn(StringName(String(wid)))["tag"])).override_failure_message("%s tag not drawn" % wid).is_true()
					unlock_seen.append("%s→%s" % [sid, String(wid)])
					_d.note("unlock: %s opened %s (state=%s new=%s)" % [sid, String(wid), wc.state, wc.is_new])
				if not _ok(await _d.enter_world_from_map(world_id)) or not _ok(await _d.settle_hub(false)):
					return
			elif world_done and story:
				# 월드 완료 흐름(UI_UX_SPEC §2.4): 「섬으로」(미션 끝) → 허브 → 미션 대사 → 완료 컷신 → (finale) 끝 화면 → 월드맵
				assert_str(String(rd["primary"])).is_equal("mission_end")
				if not _ok((await _d.finish_reward()) == &"mission_end"):
					return
				var wcf: Dictionary = await _d.world_complete_flow(false)
				_d.note("world complete flow: %s" % str(wcf))
				if not _ok(bool(wcf["ok"])):
					return
				if w.completion_cutscene != &"":
					assert_str(String(wcf["cutscene_script"])).is_equal(String(w.completion_cutscene))
					assert_str(String(wcf["cutscene_trigger"])).is_equal("world_complete")
					assert_bool(bool(wcf["cutscene_fallback"])).override_failure_message("the hook did not run (fallback cards)").is_false()
				var e: Dictionary = wcf["ending"]
				if w.completion_finale:
					var want: Dictionary = _ending_expect(s, done_stages)
					assert_dict(e).override_failure_message("finale world but no ending screen").is_not_empty()
					if e.is_empty():
						return
					assert_str(String(e["title"])).is_equal(tr("core.ui.ending.title"))
					assert_str(String(e["stars_text"])).is_equal(tr("core.ui.banner.ending_stars").format({"n": int(want["stars"])}))
					assert_str(String(e["worlds_text"])).is_equal(tr("core.ui.banner.ending_worlds").format(
							{"done": int(want["worlds_done"]), "total": int(want["worlds_total"])}))
				else:
					assert_dict(e).override_failure_message("ending screen on a world without finale").is_empty()
				if not _ok(await _d.enter_world_from_map(world_id)) or not _ok(await _d.settle_hub(false)):
					return
			else:
				if not _ok((await _d.finish_reward()) == &"mission_end") or not _ok(await _d.wait_route(Route.Kind.HUB, "mission end → hub")):
					return
				var hub_route: Route = _p.sh.scenes().get_current_route()
				assert_str(String(hub_route.args.get("outro_mission", ""))).is_equal(String(m.mission_id))
				assert_str(String(hub_route.anchor)).is_equal(String(w.find_npc(m.npc_id).hub_anchor))
				if not _ok(await _d.settle_hub(false)):
					return
		_check_props(w, done_stages, done_missions, "after " + String(m.mission_id))
	# ④ 끝: 진행 · 보상 합 · 월드 완료 보상 · 월드맵 그린 값
	var view: ProgressView = s.save.get_progress_view()
	assert_int(_d.evaluated.size()).is_equal(n)
	for e2: Array in _d.evaluated:
		assert_bool((e2[2] as RewardGrant).first_clear).override_failure_message("%s not a first clear" % e2[0]).is_true()
	assert_bool(view.is_world_completed(world_id)).is_true()
	assert_int(view.stages_completed_in_world(world_id)).is_equal(n)
	assert_int(view.stars_in_world(world_id)).is_equal(3 * n)
	for m2: MissionDefinition in w.missions:
		assert_bool(view.is_mission_completed(m2.mission_id)).is_true()
	# (P6-PR — DATA_MODEL §11.1 규칙 11 · PS-5) 실행 시작 때 판정한 Core 업적(평가 사슬 밖 — 예: 시작 저장의 진행으로 이미 채운 조건)의 코인도 지갑에 든다
	var in_grants: Dictionary = {}
	for e3: Array in _d.evaluated:
		for aid: String in (e3[2] as RewardGrant).achievements:
			in_grants[aid] = true
	var outside: int = 0
	var outside_ids: Array = []
	for aid2: String in view.get_achievement_ids():
		if not ach0.has(aid2) and not in_grants.has(aid2):
			outside_ids.append(aid2)
			outside += int(s.progression.get_achievement(StringName(aid2)).reward.get("coins", 0))
	# (P6-F2 BUG-0082 · RA-02) grant 밖에서 새로 풀린 것은 실행 시작 · 바람방울 길 종류뿐 — 스테이지 문턱 업적이 토스트로 밀리면 진다
	assert_array(G.misplaced_outside(s, outside_ids)).override_failure_message("%s: achievements unlocked outside the stage grant: %s" % [world_id,
			str(outside_ids)]).is_empty()
	assert_int(view.get_coins()).override_failure_message("wallet %d ≠ start %d + grants %d + run-start achievements %d" % [view.get_coins(), coins0,
			coins_seen, outside]).is_equal(coins0 + coins_seen + outside)
	assert_int(view.get_xp_total()).is_equal(xp0 + xp_seen)
	var last: RewardGrant = (_d.evaluated[n - 1] as Array)[2]
	for item: Variant in ((w.rewards.get("world_complete", {}) as Dictionary).get("items", []) as Array):
		assert_bool(last.items.has(String(item))).override_failure_message("world complete item %s: %s" % [item, str(last.items)]).is_true()
		assert_bool(view.owns_cosmetic(StringName(String(item)))).is_true()
	for aid: StringName in _world_complete_achievements(world_id):
		assert_bool(last.achievements.has(String(aid))).override_failure_message("achievement %s: %s" % [aid, str(last.achievements)]).is_true()
		assert_bool(view.has_achievement(aid)).is_true()
	if not _ok(await _d.open_world_map_from_hub()):
		return
	if _d.world_map_screen().get_selected() != world_id:                      # 고른 섬 이름표를 다시 누르면 = 들어가기(WF-03) — 고르기만
		assert_bool(await _d.press(_d.world_map_screen().get_tag(world_id), "world map tag " + String(world_id))).override_failure_message(_why()).is_true()
	assert_str(String(_d.world_map_screen().get_selected())).is_equal(String(world_id))
	var card1: WorldMapModel.Entry = _d.world_card(world_id)
	assert_str(String(card1.state)).is_equal("completed")
	assert_int(card1.stars_earned).is_equal(3 * n)
	var drawn1: Dictionary = _d.world_map_drawn(world_id)
	assert_str(String(drawn1["tag_stars"])).is_equal("%d/%d" % [3 * n, 3 * n])
	assert_str(String(drawn1["mark"])).override_failure_message("completed mark %s" % str(drawn1)).is_equal("check")
	assert_str(String(drawn1["top_coins"])).is_equal(str(view.get_coins()))
	assert_str(String(drawn1["top_stars"])).is_equal(str(view.total_stars()))
	assert_str(String(drawn1["card_stars"])).is_equal("%d/%d" % [3 * n, 3 * n])
	var replayable: bool = w.completion_cutscene != &"" or w.hub_intro_cutscene != &""      # 다시 볼 이야기(완료 컷신 · 첫 진입 컷신)
	assert_bool(bool(drawn1["replay"])).override_failure_message("🎬 replay %s (replayable=%s)" % [str(drawn1), replayable]).is_equal(replayable)
	_d.note("end %s: card=%s %s · coins %d→%d xp %d→%d · unlocks %s · %d ms" % [world_id, card1.state, str(drawn1), coins0, view.get_coins(),
			xp0, view.get_xp_total(), str(unlock_seen), Time.get_ticks_msec() - t0])
	# ⑤ 막힘 0 · BokoLog ERROR 0
	for line: String in _d.trace:
		print("W2W4_PLAY %s %s" % [world_id, line])
	assert_array(Array(_d.stuck)).override_failure_message("stuck: %s" % str(_d.stuck)).is_empty()
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	assert_array(errs).override_failure_message("BokoLog ERROR: %s" % str(errs)).is_empty()
	print("W2W4_PLAY RESULT: world=%s stages=%d missions=%d unlocks=%d story=%s stuck=%d errors=%d ms=%d" % [world_id, _d.evaluated.size(),
			w.missions.size(), unlock_seen.size(), story, _d.stuck.size(), errs.size(), Time.get_ticks_msec() - t0])


# ================================================================================================ 데이터에서 센 기대값
## 시작 저장: 기본 견본 + 이 섬 해금 사슬의 앞 스테이지 기록(그 world.json unlock의 stage_completed가 가리키는 스테이지까지 그 월드 stage_list 차례로 —
## 그 앞 월드도 같은 규칙으로 거슬러). {ok, doc, stages(기록된 모든 stage_id), added(더한 것), why}
func _start_save(world_id: StringName) -> Dictionary:
	var out: Dictionary = {"ok": false, "doc": {}, "stages": [], "added": [], "why": ""}
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_BASE))
	if not (doc is Dictionary):
		out["why"] = "cannot read " + SAVE_BASE
		return out
	var stages: Dictionary = ((doc as Dictionary)["progress"] as Dictionary)["stages"]
	var proto: Dictionary = (stages.values()[0] as Dictionary).duplicate(true)
	var added: Array = []
	var seen: Dictionary = {}
	var todo: Array[String] = [String(world_id)]
	while not todo.is_empty():
		var wid: String = todo.pop_back()
		if seen.has(wid):
			continue
		seen[wid] = true
		var unlock: Variant = _world_json(wid).get("unlock", null)
		if not (unlock is Dictionary):
			continue
		for c: Variant in (unlock as Dictionary).get("requires", []):
			var cd: Dictionary = c
			if String(cd.get("type", "")) != "stage_completed":
				out["why"] = "%s unlock condition %s is not stage_completed" % [wid, str(cd)]
				return out
			var gate: String = String(cd["stage_id"])
			var y: String = gate.get_slice(".", 0)
			var order: Array = _manifest_json(y).get("stage_list", [])
			var at: int = order.find(gate)
			if at < 0:
				out["why"] = "%s gate %s not in %s stage_list" % [wid, gate, y]
				return out
			for i: int in range(at + 1):
				var sid: String = String(order[i])
				if not stages.has(sid):
					var rec: Dictionary = proto.duplicate(true)
					rec["first_cleared_at"] = int(rec.get("first_cleared_at", 0)) + 100 * (added.size() + 1)
					stages[sid] = rec
					added.append(sid)
			if y != String(W1):
				todo.append(y)
	out["ok"] = true
	out["doc"] = _ints(doc)                     # JSON 정수 그대로(파싱이 만든 3.0을 3으로 — 저장 파일 꼴 그대로)
	out["stages"] = stages.keys()
	out["added"] = added
	return out


## 허브 소품 보임(DATA_MODEL §8.2.2 v0.7.11 — 이 시험이 따로 평가): (visible_when 없음 ∨ 충족) ∧ (hidden_when 없음 ∨ 미충족). 조건 = mission_completed ·
## stage_completed(이 시험이 아는 종류 — 다른 종류면 실패로 알린다)
func _check_props(w: WorldDefinition, stages: Dictionary, missions: Dictionary, when: String) -> void:
	var now: Dictionary = _p.hub().get_state_props()
	var want: Dictionary = {}
	for sp: Variant in w.state_props:
		var d: Dictionary = sp
		var marker: String = String(d.get("node", ""))                 # DATA_MODEL §8.2.2 — 허브 씬 노드(마커) 이름
		var vis: bool = _met(d.get("visible_when", null), stages, missions, true)
		var hid: bool = _met(d.get("hidden_when", null), stages, missions, false)
		want[marker] = vis and not hid
	_d.note("hub props %s: %s" % [when, str(now)])
	assert_int(now.size()).override_failure_message("%s: hub props %s vs data %s" % [when, str(now.keys()), str(want.keys())]).is_equal(want.size())
	for k: Variant in want.keys():
		assert_bool(now.has(k)).override_failure_message("%s: hub prop %s missing" % [when, k]).is_true()
		assert_bool(bool(now.get(k, false))).override_failure_message("%s: hub prop %s" % [when, k]).is_equal(bool(want[k]))


func _met(spec: Variant, stages: Dictionary, missions: Dictionary, if_null: bool) -> bool:
	if not (spec is Dictionary):
		return if_null
	var mode: String = String((spec as Dictionary).get("mode", "all"))
	var any_ok: bool = false
	var all_ok: bool = true
	for c: Variant in (spec as Dictionary).get("requires", []):
		var cd: Dictionary = c
		var ok: bool = false
		match String(cd.get("type", "")):
			"mission_completed":
				ok = missions.has(String(cd.get("mission_id", "")))
			"stage_completed":
				ok = stages.has(String(cd.get("stage_id", "")))
			_:
				assert_bool(false).override_failure_message("hub prop condition type %s is not modelled by this test" % cd.get("type", "")).is_true()
		any_ok = any_ok or ok
		all_ok = all_ok and ok
	return any_ok if mode == "any" else all_ok


## 끝 화면 기대값(데이터·이 시험이 센 기록에서): 별 = 저장 견본 기록 + 이 시험이 끝낸 스테이지(모두 ★3) · 끝낸 섬 = 이 섬 하나(견본은 W1을 다 끝내지 않음) ·
## 섬 수 = 열거한 실제 모듈 수
func _ending_expect(s: AppServices, done_stages: Dictionary) -> Dictionary:
	var stars: int = 0
	for sid: Variant in done_stages.keys():
		stars += s.save.get_progress_view().get_stage_best_stars(StringName(String(sid)))
	var done: int = 0
	for rw: RegisteredWorld in s.worlds.list_worlds():
		if s.save.get_progress_view().is_world_completed(rw.module_id):
			done += 1
	assert_int(done_stages.size() * 3).override_failure_message("all recorded stages are ★3").is_equal(stars)
	return {"stars": stars, "worlds_done": done, "worlds_total": TestModuleRoots.real_ids().size()}


## world.json achievements 중 condition = world_completed(이 섬)
func _world_complete_achievements(world_id: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for a: Variant in _world_json(String(world_id)).get("achievements", []):
		var cond: Dictionary = (a as Dictionary).get("condition", {}) as Dictionary
		if String(cond.get("type", "")) == "world_completed" and String(cond.get("world_id", "")) == String(world_id):
			out.append(StringName(String((a as Dictionary)["achievement_id"])))
	return out


static func _ints(v: Variant) -> Variant:
	if v is Dictionary:
		var d: Dictionary = {}
		for k: Variant in (v as Dictionary).keys():
			d[k] = _ints((v as Dictionary)[k])
		return d
	if v is Array:
		var a: Array = []
		for e: Variant in v as Array:
			a.append(_ints(e))
		return a
	if v is float and is_equal_approx(float(v), roundf(float(v))):
		return int(v)
	return v


func _manifest_json(module_id: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("%s/%s/manifest.json" % [P4Shell.W1_ROOT, module_id]))
	return d if d is Dictionary else {}


func _world_json(module_id: String) -> Dictionary:
	var wf: String = String(_manifest_json(module_id).get("world_file", "world.json"))
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("%s/%s/%s" % [P4Shell.W1_ROOT, module_id, wf]))
	return d if d is Dictionary else {}


## 대본 한 걸음이 됐는가 — 아니면 그 자리에서 실패로 적고(막힘·마지막 기록 줄 포함) 대본을 멈추게 false(다음 걸음이 상한까지 기다리지 않게)
func _ok(done: bool) -> bool:
	assert_bool(done).override_failure_message(_why()).is_true()
	return done


func _why() -> String:
	var tail: PackedStringArray = _d.trace.slice(maxi(0, _d.trace.size() - 4)) if _d != null else PackedStringArray()
	return "stuck=%s | last=%s | %s" % [str(_d.stuck) if _d != null else "-", str(tail), _d.where() if _d != null else "-"]
