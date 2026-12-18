extends GdUnitTestSuite
## **SCN-06 `test_full_game_autoplay` — 새 게임 → 출시 4개 월드 44스테이지를 한 저장으로 → 보상 · 업적 · 꾸미기 구매 · 장착 → 저장 → 다시 조립 → 상태 동일**
## (TEST_PLAN §3.14 SCN-06 — headless · REQ-PROC-161 · P6-T 단계 3). SCN-04(W1) · SCN-07(W2~W4) 몸통을 한 저장으로 잇는다:
##   ① 새 게임(빈 시험 루트 — 실제 FileSaveStorage user://test/scn_06/): 첫 실행(ko · 별명 건너뛰기) → W1 허브(오프닝 컷신 ⏭) → 일시정지 「설정」 →
##      게임 탭 실행 속도 최대(설정 항목도 이 흐름이 바꾼다 — 44스테이지 실행 시간을 줄인다, 노트 단계 3) → 뒤로 → 「계속」
##   ② 출시 월드(content_rules.json release_worlds — world.json map.order 차례, 다섯째 리허설 월드는 열거하지 않음)마다: 월드맵 「들어가기」 →
##      허브 첫 진입(컷신 ⏭ · 조작 카드 ✕) → **걸어서 바람방울 하나**(이동 액션 — 가장 가까운 주울 수 있는 방울, 제품 판정) → world.json 미션 차례대로
##      NPC 대화 → 미션 패널 「시작!」 → 스테이지마다 ★3 기준 해답(편집 연산) 「실행」 → 보상(그린 별 3 · 그린 코인 글 · 배지 카드) → 「다음 단계」 ·
##      「새 섬으로」(해금 → 월드맵 → 이 섬으로 다시) · 「섬으로」 → 월드 완료(이야기 있는 섬 = 완료 컷신 ⏭ → finale = 끝 화면 → 「월드맵」)
##   ③ 첫 월드를 끝낸 허브에서 HUD 👕 → 보코 상태: 칸마다 살 수 있는 가장 싼 상점 꾸미기를 「사기」(자동 장착) + 그 월드 완료 보상 꾸미기를 입힘 →
##      허브 보코 리그 = 기준 리그(LoadoutResolver — IT-SL-13 꼴) · 다음 퍼즐 보코 리그 = 기준
##   ④ 마지막 월드 뒤 월드맵 ← 뒤로 → 메인 메뉴 「끝내기」 → 확인(T16 — flush · platform.request_quit(0)) → 셸 폐기 → **같은 루트로 다시 조립** →
##      원문 §11.1 7항목 + P6 선택 키(바람방울 목록 · 합계 · 플레이 시간) + 문서 전체 = 끝낼 때 파일 → 허브 · 퍼즐 보코 리그 = 기준
## 판정(데이터에서 센 기대값 — 고정 목록 없음): 출시 월드 모두 완료 · 스테이지 = 출시 월드 stage_list 합(44) 모두 ★3 · 미션 모두 완료 ·
##   지갑 = 보상 합 + 바람방울 코인 + 평가 사슬 밖 업적 코인 − 산 값 · XP = 보상 합 · 가진 꾸미기 = 보상 품목 ∪ 산 것 ·
##   **업적: 저장된 것 = 이 흐름이 단 것(events.achievement_unlocked 한 번씩) = 알린 것**(보상 화면 배지 카드 또는 토스트 「새 배지!」 — 둘 중 하나만,
##   배지 카드는 한 번) = 카탈로그 조건을 최종 진행으로 센 기대 집합 · 막힘 0 · BokoLog ERROR 0.
## **사람 몸짓 대신 한 것**: ScenarioDriver 머리 주석 그대로(NPC 앞 = 앵커 앞에 세우기 · 블록 끌기 = 편집 연산). 바람방울은 실제로 걷는다(이동 액션 세기).
## **실물**: 셸 전부 · 실제 출시 모듈(res://modules) · FileSaveStorage · 평가 사슬 · Core 카탈로그 · SystemClock. **대역**: FakePlatform · MemoryLogSink.
## **되풀이**(P7 "SCN-06 3회"): 시험 루트를 매번 새로 만들고 지운다 — 같은 결과.

const P4Shell := preload("res://tests/support/p4_shell.gd")
const G := preload("res://tests/scenario/full_game_support.gd")
const ROOT: String = "user://test/scn_06/"
const ITEMS: Array[String] = ["settings", "worlds_completed", "stages_completed", "rewards", "xp", "character", "missions", "p6"]
const TOAST_DRAIN_MS: int = 60000

var _p: P4Shell = null
var _d: ScenarioDriver = null
var _platform: FakePlatform = null
var _log: MemoryLogSink = null
var _name_to_id: Dictionary = {}
var _emitted: Dictionary = {}      # achievement_id → events.achievement_unlocked 횟수
var _badged: Dictionary = {}       # achievement_id → 보상 화면이 배지 카드로 그린 횟수
var _toasted: Dictionary = {}      # achievement_id → 업적 토스트 노드가 붙은 횟수(보상 모달이 잠시 거둔 뒤 다시 보이면 다시 셈)
var _toast_nodes: Array[Node] = []
var _grants: Array[RewardGrant] = []
var _bell_coins: int = 0
var _bells: Array[String] = []
var _spent: int = 0
var _bought: Array[String] = []
var _want_look: Dictionary = {}    # 장착 뒤 기준 리그 모습(다음 퍼즐에서 대조)
var _puzzle_look_due: bool = false
var _looks: PackedStringArray = PackedStringArray()
var _trace: PackedStringArray = PackedStringArray()


func after_test() -> void:
	G.release_walk()
	if get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)
	if _p != null:
		await _p.close()
	_p = null
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))
	assert_bool(get_tree().paused).is_false()


func _boot(first_run: bool) -> void:
	_platform = FakePlatform.new()
	_log = MemoryLogSink.new()
	_p = P4Shell.new()
	var o: Dictionary = {"clock": SystemClock.new(), "config": TestServices.default_config(ROOT), "platform": _platform,
			"save_storage": FileSaveStorage.new(ROOT), "log": _log}
	if first_run:
		o["first_run"] = true
	await _p.open(self, o)
	_d = ScenarioDriver.new(_p)


## @test-id SCN-06
## 실측(단계 3 — 노트 PHASE6_NOTES_T 16절): 411 s(4월드 · 다른 Godot 작업과 함께 돈 기계) → 한도 1,500 s(약 3.6배 — 느린 기계 · P7 3회)
func test_full_game_autoplay(timeout: int = 2200000) -> void:  # (P6-M) 표본 최대 427.1 s × 5 = 2,135 → 2,200 s(위 1,500 s는 옛 한도 — PHASE6_NOTES_M 7절)
	var t0: int = Time.get_ticks_msec()
	SubprocessRunner.fresh_dir("test/scn_06")
	get_tree().node_added.connect(_on_node_added)
	await _boot(true)
	var s: AppServices = _p.services()
	for a: AchievementDefinition in s.progression.all_achievements():
		_name_to_id[a.name_key] = a.achievement_id
	s.events.achievement_unlocked.connect(_on_unlocked)
	var worlds: Array[StringName] = _release_worlds()
	assert_int(worlds.size()).override_failure_message("release_worlds empty").is_greater(0)
	var stage_total: int = 0
	for wid: StringName in worlds:
		assert_object(s.worlds.get_world(wid)).override_failure_message("%s not registered" % wid).is_not_null()
		stage_total += s.worlds.get_world(wid).manifest.stage_list.size()
	# ① 새 게임 → 첫 월드 허브 → 설정(실행 속도)
	if not _ok(await _d.finish_first_run("ko")) or not _ok(await _d.settle_hub(true)):
		return
	if not _ok(await _speed_up()):
		return
	# ② 월드마다
	for i: int in range(worlds.size()):
		var wid: StringName = worlds[i]
		if i > 0:
			if _d.flow() == GameState.Flow.HUB and not _ok(await _d.open_world_map_from_hub()):
				return
			if not _ok(await G.enter_world(_d, wid)) or not _ok(await _d.settle_hub(true)):
				return
		var bell: StringName = await G.pick_nearest_bell(_d)
		if not _ok(bell != &""):
			return
		_bells.append(String(bell))
		_bell_coins += _bell_value(s, wid, bell)
		if not await _play_world(wid):
			return
		if i == 0:
			if not _ok(await _shop_and_wear(wid)):
				return
	# ③ 끝: 진행 · 보상 · 업적 알림
	await _drain_toasts()
	var data: SaveData = s.save.get_data()
	_check_progress(s, worlds, stage_total)
	_check_wallet(s)
	_check_achievements(s)
	var at_end: Dictionary = G.seven_now(s)
	# ④ 게임 길로 끝내기 → 다시 조립
	if _d.flow() == GameState.Flow.HUB and not _ok(await _d.open_world_map_from_hub()):
		return
	if not _ok(await _d.wait_top(&"world_map", "world map at the end")):
		return
	_p.sh.input().trigger(&"ui_back")
	if not _ok(await G.quit_from_main_menu(_d, _platform)):
		return
	assert_array(_platform.quit_calls).is_equal([0])
	var at_quit: Dictionary = G.seven_now(s)
	var doc_at_quit: Dictionary = G.disk_doc(ROOT, SaveManager.DOC)
	for k: String in ["worlds_completed", "stages_completed", "rewards", "xp", "character", "missions", "settings"]:
		assert_str(G.canon(at_quit[k])).override_failure_message("%s changed between the end of play and quitting" % k).is_equal(G.canon(at_end[k]))
	_close()
	await _p.close()
	_p = null
	await _boot(false)
	var s2: AppServices = _p.services()
	var back: Dictionary = G.seven_now(s2)
	for k2: String in ITEMS:
		assert_str(G.canon(back[k2])).override_failure_message("%s not restored\n back=%s\n quit=%s" % [k2, G.canon(back[k2]).left(600),
				G.canon(at_quit[k2]).left(600)]).is_equal(G.canon(at_quit[k2]))
	assert_str(G.canon(s2.save.get_data().to_dict())).override_failure_message("whole document differs after reassembly").is_equal(G.canon(doc_at_quit))
	# 다시 조립한 셸: 허브 · 퍼즐 보코 = 저장된 장착
	var want: Dictionary = G.reference_look(s2)
	assert_dict(want).is_equal(_want_look)
	if not _ok(await _d.main_menu_to_world_map()) or not _ok(await G.enter_world(_d, worlds[0])) or not _ok(await _d.settle_hub(true)):
		return
	assert_dict(G.hub_look(_p)).override_failure_message("hub rig after reassembly").is_equal(want)
	if not _ok(await _replay_any(worlds[0])):
		return
	assert_dict(G.puzzle_look(_p)).override_failure_message("puzzle rig after reassembly").is_equal(want)
	_looks.append("after reassembly: hub = puzzle = %s" % str(want))
	_close()
	for line: String in _looks:
		_trace.append("look: " + line)
	for line: String in _trace:
		print("SCN_06 ", line)
	print("SCN_06 RESULT: worlds=%d stages=%d bells=%s bought=%s achievements=%d (badges %d · toasts %d) coins=%d xp=%d stuck=%d ms=%d" % [
			worlds.size(), _grants.size(), str(_bells), str(_bought), data.achievements.size(), _badged.size(), _toasted.size(), data.coins,
			data.xp_total, _d.stuck.size(), Time.get_ticks_msec() - t0])


# ================================================================================================ 대본
## 일시정지 → 「설정」 → 게임 탭 실행 속도 최대 → 뒤로(일시정지) → 「계속」
func _speed_up() -> bool:
	var pause: Control = await _p.open_pause()
	if pause == null or not await _d.press_named(pause, "Settings", "pause settings"):
		return false
	if not await _d.wait_top(&"settings", "settings screen"):
		return false
	var ss: Control = _d.top_node()
	ss.call(&"select_tab", &"gameplay")
	await _p.sh.frames(2)
	var speed: HSlider = ss.find_child("Slider_execution_speed", true, false) as HSlider
	if speed == null or not speed.is_visible_in_tree():
		_d.stuck.append("settings: no execution speed slider")
		return false
	speed.value = speed.max_value
	await _p.sh.frames(2)
	_p.sh.input().trigger(&"ui_back")
	if not await _d.wait_top(&"pause", "settings → pause"):
		return false
	if not await _d.press_named(_d.top_node(), "Resume", "pause resume"):
		return false
	_d.note("settings: execution speed %.2f" % float(_p.services().settings.get_settings().to_dict()["gameplay"]["execution_speed"]))
	return await _d.wait_until(func() -> bool: return _d.top_screen() != &"pause" and _d.hub().get_busy() == &"", "back to the hub")


## 한 월드: world.json 미션 차례대로(SCN-07 몸통) — 끝나면 허브(이야기 없는 섬) 또는 월드맵(이야기 있는 섬). 해금이 생기면 「새 섬으로」 → 이 섬으로 다시
func _play_world(world_id: StringName) -> bool:
	var s: AppServices = _p.services()
	var w: WorldDefinition = s.worlds.get_world(world_id).world
	var story: bool = w.completion_cutscene != &"" or w.completion_finale
	var t0: int = Time.get_ticks_msec()
	for m: MissionDefinition in w.missions:
		var offer: MissionOffer = await _d.talk_to(m.npc_id)
		if not _ok(offer != null) or not _ok(offer.mission != null and offer.mission.mission_id == m.mission_id):
			return false
		if not _ok(await _d.start_mission_stage(m.mission_id, m.stage_ids[0])):
			return false
		for i: int in range(m.stage_ids.size()):
			if _puzzle_look_due:
				_puzzle_look_due = false
				assert_dict(G.puzzle_look(_p)).override_failure_message("puzzle rig after shopping").is_equal(_want_look)
				_looks.append("puzzle %s: %s" % [String(m.stage_ids[i]), str(G.puzzle_look(_p))])
			var res: StageResult = await _d.solve_current_stage(3)
			if not _ok(res != null):
				return false
			assert_int(res.stars).override_failure_message("%s stars" % m.stage_ids[i]).is_equal(3)
			var grant: RewardGrant = (_d.evaluated[_d.evaluated.size() - 1] as Array)[2]
			_grants.append(grant)
			var rd: Dictionary = await _d.reward_drawn()
			if not _ok(bool(rd["ok"])):
				return false
			assert_int(int(rd["stars"])).override_failure_message("%s drawn stars %s" % [m.stage_ids[i], str(rd)]).is_equal(3)
			if grant.coins > 0:
				assert_str(String(rd["coins_text"])).is_equal(tr("core.ui.reward.coins").format({"n": grant.coins}))
			_read_badges(grant)
			if i + 1 < m.stage_ids.size():
				if not _ok(await _d.next_stage_arrive(m.stage_ids[i + 1])):
					return false
				continue
			var opened: Array = Array(grant.unlocked.get(&"worlds", []))
			var world_done: bool = s.save.get_progress_view().is_world_completed(world_id)
			if not opened.is_empty():
				if not _ok((await _d.finish_reward()) == &"new_world") or not _ok(await _d.wait_top(&"world_map", "world map after new_world")):
					return false
				_d.note("unlock: %s opened %s" % [m.stage_ids[i], str(opened)])
				if world_done:
					return true
				if not _ok(await G.enter_world(_d, world_id)) or not _ok(await _d.settle_hub(true)):
					return false
			elif world_done and story:
				if not _ok((await _d.finish_reward()) == &"mission_end"):
					return false
				var wcf: Dictionary = await _d.world_complete_flow(true)
				_d.note("world complete %s: %s" % [world_id, str(wcf)])
				if not _ok(bool(wcf["ok"])):
					return false
				assert_bool((wcf["ending"] as Dictionary).is_empty()).is_equal(not w.completion_finale)
			else:
				if not _ok((await _d.finish_reward()) == &"mission_end") or not _ok(await _d.wait_route(Route.Kind.HUB, "mission end → hub")):
					return false
				if not _ok(await _d.settle_hub(true)):
					return false
	_d.note("world %s done in %d ms" % [world_id, Time.get_ticks_msec() - t0])
	return _ok(s.save.get_progress_view().is_world_completed(world_id))


## 허브 HUD 👕 → 보코 상태: 칸마다 살 수 있는 가장 싼 상점 꾸미기 「사기」 + 이 월드 완료 보상 꾸미기 입기 → 허브 보코 = 기준
func _shop_and_wear(world_id: StringName) -> bool:
	var s: AppServices = _p.services()
	if _d.flow() != GameState.Flow.HUB:
		if not await G.enter_world(_d, world_id) or not await _d.settle_hub(true):
			return false
	var cs: CharacterStatusScreen = await G.open_status_from_hud(_d)
	if cs == null:
		return false
	var states: Dictionary = await G.tile_states(_d, cs)
	for slot: StringName in G.SLOTS:
		var pick: String = ""
		var price: int = 0
		for id: Variant in states.keys():
			var st: Dictionary = states[id]
			if st["slot"] == slot and st["state"] == "buy" and int(st["price"]) <= s.save.get_data().coins \
					and (pick == "" or int(st["price"]) < price):
				pick = String(id)
				price = int(st["price"])
		if pick == "":
			continue
		var coins0: int = s.save.get_data().coins
		var got: String = await G.wear(_d, cs, slot, StringName(pick))
		if not _ok(got == "wearing" and s.save.get_progress_view().owns_cosmetic(StringName(pick))):
			return false
		assert_int(coins0 - s.save.get_data().coins).is_equal(price)
		_spent += price
		_bought.append(pick)
	if not _ok(not _bought.is_empty()):
		return false
	for it: Variant in ((s.worlds.get_world(world_id).world.rewards.get("world_complete", {}) as Dictionary).get("items", []) as Array):
		var cd: CosmeticDefinition = s.progression.get_cosmetic(StringName(String(it)))
		if cd != null and s.save.get_progress_view().owns_cosmetic(cd.cosmetic_id):
			if not _ok(await G.wear(_d, cs, cd.slot, cd.cosmetic_id) == "wearing"):
				return false
	_want_look = G.reference_look(s)
	assert_dict(LoadoutResolver.describe(cs.get_preview_rig())).override_failure_message("status preview rig").is_equal(_want_look)
	if not _ok(await _d.press(cs.get_back_button(), "status back")):
		return false
	if not _ok(await _d.wait_until(func() -> bool: return _d.top_screen() != &"character_status", "status closed")):
		return false
	await _p.sh.frames(2)
	assert_dict(G.hub_look(_p)).override_failure_message("hub rig after shopping").is_equal(_want_look)
	_looks.append("hub after shopping: %s · equipped %s" % [str(G.hub_look(_p)), str(s.save.get_data().equipped)])
	_puzzle_look_due = true
	_d.note("shop: bought %s (spent %d) · equipped %s" % [str(_bought), _spent, str(s.save.get_data().equipped)])
	return true


## 다시 조립 뒤 퍼즐 하나(월드맵 → 「스테이지」 → 첫 스테이지 → 미션 패널 「시작!」)
func _replay_any(world_id: StringName) -> bool:
	if not await _d.open_world_map_from_hub():
		return false
	var wm: WorldMapScreen = _d.world_map_screen()
	if not await G.select_on_map(_d, world_id):
		return false
	if not await _d.press(wm.get_stages_button(), "map stages") or not await _d.wait_top(&"stage_select", "stage select"):
		return false
	var s: AppServices = _p.services()
	var first: MissionDefinition = s.worlds.get_world(world_id).world.missions[0]
	var ss: StageSelectScreen = _d.top_node() as StageSelectScreen
	if not await _d.press(ss.get_tile(first.stage_ids[0]), "stage tile") or not await _d.wait_top(&"mission_panel", "mission panel"):
		return false
	var shown: Dictionary = _d.top_node().call(&"get_shown") as Dictionary
	return await _d.start_mission_stage(StringName(String(shown.get("mission_id", ""))), first.stage_ids[0])


# ================================================================================================ 업적 알림 기록
func _on_unlocked(id: StringName) -> void:
	_emitted[String(id)] = int(_emitted.get(String(id), 0)) + 1


func _on_node_added(n: Node) -> void:
	if not n.has_meta(&"toast_kind") or StringName(n.get_meta(&"toast_kind")) != &"achievement":
		return
	_toast_nodes.append(n)
	var label: LocText = n.call(&"get_text_label") as LocText if n.has_method(&"get_text_label") else null
	var name_key: String = String(label.get_args().get("name", "")) if label != null else ""
	var id: String = String(_name_to_id.get(name_key, "?" + name_key))
	_toasted[id] = int(_toasted.get(id, 0)) + 1


## 보상 화면이 그린 배지 카드(get_shown badges + 노드 Badge_<id> 보임) — 그 평가의 RewardGrant.achievements와 같아야
func _read_badges(grant: RewardGrant) -> void:
	var rs: RewardScreen = _d.top_node() as RewardScreen
	if rs == null:
		return
	var shown: Array = (rs.get_shown().get("badges", []) as Array)
	for id: Variant in shown:
		var node: Control = rs.find_child("Badge_" + String(id).replace(".", "_"), true, false) as Control
		assert_bool(node != null and node.is_visible_in_tree()).override_failure_message("badge card %s not drawn" % id).is_true()
		_badged[String(id)] = int(_badged.get(String(id), 0)) + 1
	var want: Array = Array(grant.achievements)
	want.sort()
	var got: Array = shown.map(func(v: Variant) -> String: return String(v))
	got.sort()
	assert_array(got).override_failure_message("reward badges %s ≠ grant achievements %s" % [str(got), str(want)]).is_equal(want)


## 토스트 대기열이 빌 때까지(마지막 토스트가 사라지고 새 토스트 없이 한 토스트 시간이 지남)
func _drain_toasts() -> void:
	var t0: int = Time.get_ticks_msec()
	var quiet_since: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < TOAST_DRAIN_MS:
		var live: bool = false
		for n: Node in _toast_nodes:
			if is_instance_valid(n) and n.is_inside_tree():
				live = true
		if live:
			quiet_since = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - quiet_since > int((UiTokens.TOAST_SEC + 1.0) * 1000.0):
			return
		await get_tree().process_frame


# ================================================================================================ 판정
func _check_progress(s: AppServices, worlds: Array[StringName], stage_total: int) -> void:
	var view: ProgressView = s.save.get_progress_view()
	assert_int(_grants.size()).is_equal(stage_total)
	var three: int = 0
	for wid: StringName in worlds:
		var rw: RegisteredWorld = s.worlds.get_world(wid)
		assert_bool(view.is_world_completed(wid)).override_failure_message("%s not completed" % wid).is_true()
		for sid: StringName in rw.manifest.stage_list:
			assert_int(view.get_stage_best_stars(sid)).override_failure_message("%s stars" % sid).is_equal(3)
			three += 1
		for m: MissionDefinition in rw.world.missions:
			assert_bool(view.is_mission_completed(m.mission_id)).override_failure_message("%s not completed" % m.mission_id).is_true()
		var picked: PackedStringArray = view.get_hub_collectibles(wid)
		assert_int(picked.size()).override_failure_message("%s bells %s" % [wid, str(picked)]).is_equal(1)
	assert_int(three).is_equal(stage_total)
	for g: RewardGrant in _grants:
		assert_bool(g.first_clear).is_true()
	var data: SaveData = s.save.get_data()
	assert_int(int(data.stats.get("hub_collectibles_total", 0))).is_equal(_bells.size())
	assert_int(int(data.stats.get("play_time_sec", 0))).override_failure_message("play time not counted").is_greater(0)


func _check_wallet(s: AppServices) -> void:
	var data: SaveData = s.save.get_data()
	var coins: int = 0
	var xp: int = 0
	var items: Dictionary = {}
	var in_grants: Dictionary = {}
	for g: RewardGrant in _grants:
		coins += g.coins
		xp += g.xp
		for it: String in g.items:
			items[it] = true
		for aid: String in g.achievements:
			in_grants[aid] = true
	var outside: int = 0
	var outside_ids: Array = []
	for aid2: Variant in data.achievements.keys():
		if in_grants.has(String(aid2)):
			continue
		outside_ids.append(String(aid2))
		var def: AchievementDefinition = s.progression.get_achievement(StringName(String(aid2)))
		if def == null:
			continue
		outside += int(def.reward.get("coins", 0))
		xp += int(def.reward.get("xp", 0))
		for it2: Variant in (def.reward.get("items", []) as Array):
			items[String(it2)] = true
	for b: String in _bought:
		items[b] = true
	# (P6-F2 BUG-0082 · RA-02) grant 밖 코인은 실행 시작 · 바람방울 길 업적만 — 스테이지 문턱 업적이 다음 실행으로 밀리면 진다
	assert_array(G.misplaced_outside(s, outside_ids)).override_failure_message("achievements unlocked outside the stage grants: %s" % str(outside_ids)) \
			.is_empty()
	assert_int(data.coins).override_failure_message("wallet %d ≠ grants %d + bells %d + outside achievements %d − spent %d" % [data.coins,
			coins, _bell_coins, outside, _spent]).is_equal(coins + _bell_coins + outside - _spent)
	assert_int(data.xp_total).is_equal(xp)
	var owned: Array = data.cosmetics_owned.duplicate()
	owned.sort()
	var want: Array = items.keys()
	want.sort()
	assert_array(owned).is_equal(want)
	_trace.append("wallet: coins %d = grants %d + bells %d + outside %d − spent %d · xp %d · owned %s" % [data.coins, coins, _bell_coins, outside,
			_spent, data.xp_total, str(owned)])


## 업적: 저장 = 단 것(한 번씩) = 알린 것(배지 카드 한 번 또는 토스트 — 둘 중 하나) = 카탈로그 조건을 최종 진행으로 센 기대 집합.
## (P6-F2 BUG-0082 · RA-02) **알린 자리도 정확히**: 스테이지 성공에서 조건이 처음 참이 되는 업적 = 그 보상 화면 배지 카드(토스트 0) ·
## 실행 시작 · 바람방울 길 업적(full_game_support OUTSIDE_GRANT_TYPES) = 토스트(배지 0)
func _check_achievements(s: AppServices) -> void:
	var data: SaveData = s.save.get_data()
	var saved: Array = data.achievements.keys().map(func(v: Variant) -> String: return String(v))
	saved.sort()
	var emitted: Array = _emitted.keys()
	emitted.sort()
	assert_array(emitted).override_failure_message("unlocked events %s ≠ saved %s" % [str(emitted), str(saved)]).is_equal(saved)
	for id: String in saved:
		assert_int(int(_emitted.get(id, 0))).override_failure_message("%s unlocked %d times" % [id, int(_emitted.get(id, 0))]).is_equal(1)
		var badge: int = int(_badged.get(id, 0))
		var toast: int = int(_toasted.get(id, 0))
		assert_bool(badge + toast > 0).override_failure_message("%s saved but never notified" % id).is_true()
		assert_bool(badge > 0 and toast > 0).override_failure_message("%s notified twice (badge %d · toast %d)" % [id, badge, toast]).is_false()
		assert_int(badge).override_failure_message("%s badge drawn %d times" % [id, badge]).is_less_equal(1)
		if G.unlocks_outside_grant(s, id):
			assert_int(badge).override_failure_message("%s (run start · bell) drawn as a reward badge" % id).is_equal(0)
		else:
			assert_int(badge).override_failure_message("%s not on the reward screen of the stage that met it (badge %d · toast %d)" % [id, badge,
					toast]).is_equal(1)
	for id2: Variant in _toasted.keys():
		assert_bool(saved.has(String(id2))).override_failure_message("toast for %s which is not saved" % id2).is_true()
	var expect: Array = _expected_achievements(s)
	assert_array(saved).override_failure_message("saved %s ≠ expected by the catalog %s" % [str(saved), str(expect)]).is_equal(expect)
	_trace.append("achievements: %d saved · badges %s · toasts %s" % [saved.size(), str(_badged.keys()), str(_toasted)])


## 카탈로그(Core + 모듈) 조건을 최종 진행으로 센 기대 집합(DATA_MODEL §11.3 13종 — 이 시험이 따로 센다)
func _expected_achievements(s: AppServices) -> Array:
	var data: SaveData = s.save.get_data()
	var view: ProgressView = s.save.get_progress_view()
	var done: int = 0
	var three: int = 0
	var stars: int = 0
	for sid: Variant in data.stages.keys():
		var rec: Dictionary = data.stages[sid]
		if bool(rec.get("completed", false)):
			done += 1
			stars += int(rec.get("best_stars", 0))
			if int(rec.get("best_stars", 0)) >= 3:
				three += 1
	var out: Array = []
	for a: AchievementDefinition in s.progression.all_achievements():
		var c: Dictionary = a.condition
		var n: int = int(c.get("count", 0))
		var met: bool = false
		match String(c.get("type", "")):
			"stages_completed_total":
				met = done >= n
			"stage_completed":
				met = view.is_stage_completed(StringName(String(c.get("stage_id", ""))))
			"world_completed":
				met = view.is_world_completed(StringName(String(c.get("world_id", ""))))
			"stars_total":
				met = stars >= n
			"three_stars_total":
				met = three >= n
			"first_success_with_block":
				met = (data.stats.get("blocks_succeeded_with", []) as Array).has(String(c.get("block_id", "")))
			_:
				met = int(data.stats.get(String(c.get("type", "")), 0)) >= n
		if met:
			out.append(String(a.achievement_id))
	out.sort()
	return out


# ================================================================================================ 데이터
## 출시 월드(content_rules.json release_worlds) — world.json map.order 차례
func _release_worlds() -> Array[StringName]:
	var keyed: Array = []
	var s: AppServices = _p.services()
	for rid: String in TestModuleRoots.release_worlds():
		var rw: RegisteredWorld = s.worlds.get_world(StringName(rid))
		keyed.append([rw.world.map_order if rw != null else 0, rid])
	keyed.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]) or (int(a[0]) == int(b[0]) and String(a[1]) < String(b[1])))
	var out: Array[StringName] = []
	for e: Array in keyed:
		out.append(StringName(String(e[1])))
	for rid2: String in TestModuleRoots.real_ids():        # 표에 없는 월드(리허설 다섯째 등) = 경고만 — 놀지 않는다(결과가 달라지지 않게)
		if not TestModuleRoots.release_worlds().has(rid2):
			print("SCN_06 WARNING: world %s is not in release_worlds — not played" % rid2)
			_trace.append("warning: %s not in release_worlds — not played" % rid2)
	return out


static func _bell_value(s: AppServices, world_id: StringName, id: StringName) -> int:
	for c: HubCollectible in s.worlds.get_world(world_id).world.hub_collectibles:
		if c.collectible_id == id:
			return c.coins
	return 0


func _close() -> void:
	for line: String in _d.trace:
		_trace.append(line)
	assert_array(Array(_d.stuck)).override_failure_message("stuck: %s" % str(_d.stuck)).is_empty()
	assert_array(_log.unconsumed_errors()).override_failure_message("BokoLog ERROR: %s" % str(_log.unconsumed_errors())).is_empty()


func _ok(done: bool) -> bool:
	assert_bool(done).override_failure_message(_why()).is_true()
	return done


func _why() -> String:
	var tail: PackedStringArray = _d.trace.slice(maxi(0, _d.trace.size() - 5)) if _d != null else PackedStringArray()
	return "stuck=%s | last=%s | %s" % [str(_d.stuck) if _d != null else "-", str(tail), _d.where() if _d != null else "-"]
