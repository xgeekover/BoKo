extends GdUnitTestSuite
## IT-SL-07 `test_each_of_seven_items_persists`(TEST_PLAN §3.7 — P6 · REQ-PROC-162) — P6-T 단계 3.
## 원문 §11.1의 저장 7항목 = 설정 · 완료 월드 · 완료 스테이지 · 획득 보상(코인 · 꾸미기 · 업적 · 바람방울) · 경험치 · 캐릭터 설정(장착) · 진행 중 미션.
## **표 구동 7행** — 한 저장(실제 FileSaveStorage, 시험 루트 user://test/it_sl_07/)에서 행마다:
##   ① 셸 부팅(App.boot — 메인 메뉴) → ② 그 항목을 **게임 흐름으로** 바꿈(화면 단추 pressed · 입력 의도 · 이동 액션 · 편집 연산 — 저장을 손으로 쓰지 않음, VR-2)
##   → ③ 그 항목이 바뀌었고 **바뀐 때 이미 파일에 있음**(즉시 쓰기 — 설정 문서 · save_now) → ④ **게임 길로 끝내기**(메인 메뉴 「끝내기」 → 확인 또는
##   창 닫기 요청 → App T16: 스테이지 닫기 · flush · 잠금 풀기 · platform.request_quit(0)) → ⑤ 셸 폐기 → **같은 루트로 다시 조립** → 7항목(+ P6 선택 키 —
##   바람방울 목록 · 합계 · 플레이 시간) 모두 끝낼 때와 같음 + 그 행 항목 = 바꾼 값 + 문서 전체 = 끝낼 때 파일. 다음 행은 이 다시 조립한 셸에서 시작한다.
## 행(차례 = 앞 행이 뒤 행의 전제를 만든다):
##   설정        메인 메뉴 「설정」 → 게임 탭 실행 속도 슬라이더 끝까지 · 단계 번호 켜고 끄기 → 뒤로 → 메인 메뉴 「끝내기」 → 확인
##   진행 중 미션 월드맵 → W1 「스테이지」 → 다음 미션 첫 스테이지 타일 → 미션 패널 「시작!」(수락 — save_now mission_accept) → 퍼즐 → 창 닫기
##   완료 스테이지 같은 길로 그 스테이지 → 기준 해답(★3)을 편집 연산으로 → 「실행」 → 성공 → 보상 화면 → 창 닫기
##   경험치      월드맵 → 「스테이지」 → 이미 깬 스테이지(끝낸 미션 — NPC가 지금 다른 미션을 제안하는 것을 먼저, BUG-0071) 다시 하기 → 성공(다시 하기 보상 — XP만) → 창 닫기
##   완료 월드    미션 남은 스테이지 → 성공 → 보상 「섬으로」 → 허브 완료 대사 → (월드 완료) → 창 닫기(이 완료가 다른 섬을 열면 — 리허설
##               다섯째 월드 등 데이터 — 보상 「새 섬으로」 → 월드맵에서 닫기)
##   획득 보상    「스테이지」 → 이미 깬 스테이지 → 「한 단계」로 시작 · 「멈춤」을 업적 조건 수만큼(업적 — 실행 시작 판정) → 일시정지 「섬으로」 →
##               허브에서 **걸어서** 가장 가까운 바람방울 줍기(제품 판정 — 수평 ≤ 0.8 m · 높이 0.3~1.8 m — 바람방울 · 코인) → HUD 👕 → 보코 상태 →
##               살 수 있는 상점 타일 → 확인 「사기」(꾸미기 · 코인) → 창 닫기
##   캐릭터 설정  월드맵 👕 → 보코 상태 → 가졌지만 안 입은 꾸미기 타일 → 입힘(save_now cosmetic_equipped) → 창 닫기 → (다시 조립 뒤) 허브 보코 리그 = 기준
## 획득 보상 행은 네 갈래(코인 · 꾸미기 · 업적 · 바람방울)를 모두 바꾼다(행 판정에 더해 갈래마다 확인). 다른 행이 함께 바꾼 갈래(예: 월드 완료 업적 ·
##   보상 꾸미기)도 기록한다.
## **시작 저장**(입력 견본 — 부팅 전 파일): tests/fixtures/saves/v1/p6_w1_m01_m04_by_flow.json — 제품이 쓴 파일 그대로(새 게임 → 실제 셸 흐름으로 W1
##   m01~m04 · s01~s10 ★3 → 「새 섬으로」 → W1 → 창 닫기). 손으로 쓴 진행이 아니라서 미션 기록 · 업적 · 통계가 서로 맞는다.
## **실물**: FileSaveStorage · 셸 전부(ShellFixture — App.boot · SceneManager · UIManager · 화면) · 실제 모듈(res://modules — W1 콘텐츠 바람방울 포함) ·
##   SystemClock(허브 연출 · 디바운스가 실제 시간). **대역**: FakePlatform(끝내기 요청 기록) · MemoryLogSink.
## 실측(단계 3 — 노트 PHASE6_NOTES_T 단계 3): 약 23 s → timeout 240 s.

const P4Shell := preload("res://tests/support/p4_shell.gd")
const G := preload("res://tests/scenario/full_game_support.gd")
const ROOT: String = "user://test/it_sl_07/"
const SEED: String = "res://tests/fixtures/saves/v1/p6_w1_m01_m04_by_flow.json"
const W1: StringName = &"adventure_island"
const ITEMS: Array[String] = ["settings", "worlds_completed", "stages_completed", "rewards", "xp", "character", "missions", "p6"]
const REWARD_PARTS: Array[String] = ["coins", "cosmetics", "achievements", "bells"]
## 표(7행): item = 원문 §11.1 항목(G.seven 키) · flow = 그 항목을 바꾸는 게임 흐름 · quit = 끝내는 게임 길
const ROWS: Array[Dictionary] = [
	{"item": "settings", "flow": &"_row_settings", "quit": "main_menu"},
	{"item": "missions", "flow": &"_row_mission_in_progress", "quit": "window"},
	{"item": "stages_completed", "flow": &"_row_stage_completed", "quit": "window"},
	{"item": "xp", "flow": &"_row_xp", "quit": "window"},
	{"item": "worlds_completed", "flow": &"_row_world_completed", "quit": "window"},
	{"item": "rewards", "flow": &"_row_rewards", "quit": "window"},
	{"item": "character", "flow": &"_row_character", "quit": "window"},
]

var _p: P4Shell = null
var _d: ScenarioDriver = null
var _platform: FakePlatform = null
var _log: MemoryLogSink = null
var _mission: MissionDefinition = null    # 진행 중 미션 행이 수락한 미션(다음 행들이 이어서)
var _trace: PackedStringArray = PackedStringArray()


func after_test() -> void:
	G.release_walk()
	if _p != null:
		await _p.close()
	_p = null
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))


func _boot() -> void:
	_platform = FakePlatform.new()
	_log = MemoryLogSink.new()
	_p = P4Shell.new()
	await _p.open(self, {"clock": SystemClock.new(), "config": TestServices.default_config(ROOT), "platform": _platform,
			"save_storage": FileSaveStorage.new(ROOT), "log": _log})
	_d = ScenarioDriver.new(_p)


func _close() -> void:
	for line: String in _d.trace:
		_trace.append(line)
	await _p.close()
	_p = null
	assert_array(_log.unconsumed_errors()).override_failure_message("BokoLog ERROR: %s" % str(_log.unconsumed_errors())).is_empty()


## 견본 저장을 시험 루트 PRIMARY로(부팅 전 — "이미 있던 저장 파일")
func _seed_disk() -> void:
	var storage := FileSaveStorage.new(ROOT)
	assert_int(storage.write_text_atomic(SaveManager.DOC, FileAccess.get_file_as_string(SEED), SaveStoragePort.FP_ABSENT)).is_equal(OK)


## @test-id IT-SL-07
func test_each_of_seven_items_persists(timeout: int = 240000) -> void:
	var t0: int = Time.get_ticks_msec()
	SubprocessRunner.fresh_dir("test/it_sl_07")
	_seed_disk()
	await _boot()
	var reward_parts_changed: Dictionary = {}
	for row: Dictionary in ROWS:
		var item: String = row["item"]
		var r0: int = Time.get_ticks_msec()
		var s: AppServices = _p.services()
		var before: Dictionary = G.seven_now(s)
		# ② 게임 흐름으로 바꿈
		var done: bool = await _run_row(row["flow"])
		assert_bool(done).override_failure_message("%s: flow stuck — %s" % [item, _why()]).is_true()
		if not done:
			return
		var after: Dictionary = G.seven_now(s)
		# ③ 바뀜 + 바뀐 때 이미 파일에(즉시 쓰기)
		assert_str(G.canon(after[item])).override_failure_message("%s did not change: %s" % [item, G.canon(after[item])]) \
				.is_not_equal(G.canon(before[item]))
		var disk: Dictionary = G.seven_on_disk(ROOT)
		assert_str(G.canon(disk.get(item))).override_failure_message("%s not on disk right after the change" % item) \
				.is_equal(G.canon(after[item]))
		for part: String in REWARD_PARTS:
			if G.canon((before["rewards"] as Dictionary)[part]) != G.canon((after["rewards"] as Dictionary)[part]):
				reward_parts_changed[part] = reward_parts_changed.get(part, []) + [item]
		# ④ 게임 길로 끝내기
		var quit_ok: bool = false
		if row["quit"] == "main_menu":
			quit_ok = await G.quit_from_main_menu(_d, _platform)
		else:
			quit_ok = await G.quit_by_window_close(_d, _platform)
		assert_bool(quit_ok).override_failure_message("%s: quit (%s) — %s" % [item, row["quit"], _why()]).is_true()
		assert_array(_platform.quit_calls).is_equal([0])
		var at_quit: Dictionary = G.seven_now(s)
		var doc_at_quit: Dictionary = G.disk_doc(ROOT, SaveManager.DOC)
		assert_str(G.canon(at_quit[item])).is_equal(G.canon(after[item]))
		# ⑤ 폐기 → 같은 루트로 다시 조립
		await _close()
		await _boot()
		var back: Dictionary = G.seven_now(_p.services())
		for k: String in ITEMS:
			assert_str(G.canon(back[k])).override_failure_message("row %s: %s not restored\n back=%s\n quit=%s" % [item, k,
					G.canon(back[k]), G.canon(at_quit[k])]).is_equal(G.canon(at_quit[k]))
		assert_str(G.canon(_p.services().save.get_data().to_dict())).override_failure_message("row %s: whole document differs" % item) \
				.is_equal(G.canon(doc_at_quit))
		_trace.append("ROW %s: %s → %s · quit=%s · %d ms" % [item, G.canon(before[item]).left(160), G.canon(after[item]).left(240),
				row["quit"], Time.get_ticks_msec() - r0])
	# 캐릭터 설정: 다시 조립한 셸의 허브 보코가 저장된 장착을 입음(기준 리그와 같은 모습)
	assert_bool(await _d.main_menu_to_world_map()).override_failure_message(_why()).is_true()
	assert_bool(await G.enter_world(_d, W1)).override_failure_message(_why()).is_true()
	assert_bool(await _d.settle_hub(false)).override_failure_message(_why()).is_true()
	assert_dict(G.hub_look(_p)).is_equal(G.reference_look(_p.services()))
	for part: String in REWARD_PARTS:
		assert_bool((reward_parts_changed.get(part, []) as Array).has("rewards")).override_failure_message("reward part %s not changed by the rewards row: %s" % [
				part, str(reward_parts_changed)]).is_true()
	await _close()
	for line: String in _trace:
		print("IT_SL_07 ", line)
	print("IT_SL_07 RESULT: rows=%d reward_parts=%s · %d ms" % [ROWS.size(), str(reward_parts_changed), Time.get_ticks_msec() - t0])


# ================================================================================================ 행: 게임 흐름
func _run_row(flow: StringName) -> bool:
	match flow:
		&"_row_settings":
			return await _row_settings()
		&"_row_mission_in_progress":
			return await _row_mission_in_progress()
		&"_row_stage_completed":
			return await _row_stage_completed()
		&"_row_xp":
			return await _row_xp()
		&"_row_world_completed":
			return await _row_world_completed()
		&"_row_rewards":
			return await _row_rewards()
		&"_row_character":
			return await _row_character()
	return false


## 설정: 메인 메뉴 「설정」 → 게임 탭(실행 속도 슬라이더 반대 끝 · 단계 번호 반대로) → 뒤로(Esc 의도)
func _row_settings() -> bool:
	if not await _d.wait_top(&"main_menu", "main menu"):
		return false
	if not await _d.press_named(_d.top_node(), "Settings", "main menu settings"):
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
	speed.value = speed.max_value if speed.value < speed.max_value else speed.min_value
	var steps: String = String(ss.call(&"selected_choice", "gameplay", "show_step_numbers"))
	if not bool(ss.call(&"press_choice", "gameplay", "show_step_numbers", "false" if steps == "true" else "true")):
		_d.stuck.append("settings: no step numbers choice (%s)" % steps)
		return false
	await _p.sh.frames(2)
	_p.sh.input().trigger(&"ui_back")
	return await _d.wait_top(&"main_menu", "settings → main menu")


## 월드맵 → W1 → 「스테이지」 → 그 타일 → 미션 패널(뜬 미션 · 스테이지가 맞는지까지)
func _stage_panel(stage_id: StringName, mission_id: StringName) -> bool:
	if not await _d.main_menu_to_world_map():
		return false
	var wm: WorldMapScreen = _d.world_map_screen()
	if not await G.select_on_map(_d, W1):
		return false
	if not await _d.press(wm.get_stages_button(), "map stages"):
		return false
	if not await _d.wait_top(&"stage_select", "stage select"):
		return false
	var ss: StageSelectScreen = _d.top_node() as StageSelectScreen
	if not await _d.press(ss.get_tile(stage_id), "stage tile " + String(stage_id)):
		return false
	if not await _d.wait_top(&"mission_panel", "mission panel " + String(stage_id)):
		return false
	var shown: Dictionary = (_d.top_node().call(&"get_shown") as Dictionary)
	_d.note("panel %s: %s" % [String(stage_id), str(shown)])
	return await _d.start_mission_stage(mission_id, stage_id)


## 진행 중 미션: W1 missions 순서에서 첫 "열림"(available) 미션 → 그 첫 스테이지 타일 → 「시작!」(수락)
func _row_mission_in_progress() -> bool:
	var s: AppServices = _p.services()
	for m: MissionDefinition in s.worlds.list_missions(W1):
		if s.missions.mission_state(m.mission_id) == &"available":
			_mission = m
			break
	if _mission == null:
		_d.stuck.append("no available mission in W1")
		return false
	if not await _stage_panel(_mission.stage_ids[0], _mission.mission_id):
		return false
	return s.missions.mission_state(_mission.mission_id) == &"accepted"


## 완료 스테이지: 수락한 미션의 첫 미완료 스테이지 → 기준 해답 ★3 → 보상 화면
func _row_stage_completed() -> bool:
	var sid: StringName = _next_stage()
	if sid == &"" or not await _stage_panel(sid, _mission.mission_id):
		return false
	var res: StageResult = await _d.solve_current_stage(3)
	return res != null and _p.services().save.get_progress_view().is_stage_completed(sid)


## 경험치: 이미 깬 스테이지 다시 하기(타일이 그 스테이지의 미션을 띄운다 — BUG-0071) → 성공(다시 하기 보상)
func _row_xp() -> bool:
	var pick: Array = _replayable()
	if pick.is_empty():
		return false
	if not await _stage_panel(pick[0], pick[1]):
		return false
	var res: StageResult = await _d.solve_current_stage(3)
	if res == null:
		return false
	var grant: RewardGrant = (_d.evaluated[_d.evaluated.size() - 1] as Array)[2]
	_d.note("xp: replay %s → coins+%d xp+%d first_clear=%s" % [String(pick[0]), grant.coins, grant.xp, grant.first_clear])
	return grant != null and not grant.first_clear and grant.xp > 0


## 다시 할 스테이지 [stage_id, mission_id]: 끝낸(completed) 미션의 ★3 스테이지. 그 미션 NPC가 지금 **다른** 미션을 제안하는 것을 먼저 고른다 —
## 끝낸 스테이지 타일은 그 스테이지의 미션(다시 하기)을 띄워야 한다(BUG-0071 — P6-I1이 "NPC 지금 제안 = 그 미션"만 고르던 우회를 걷음, 요청 R-F1-3).
## 미션 패널 · 시작은 `_stage_panel` → `start_mission_stage(mission_id, stage_id)`가 그 미션인지 본다.
func _replayable() -> Array:
	var s: AppServices = _p.services()
	var view: ProgressView = s.save.get_progress_view()
	var fallback: Array = []
	for m: MissionDefinition in s.worlds.list_missions(W1):
		if s.missions.mission_state(m.mission_id) != &"completed":
			continue
		var offer: MissionOffer = s.missions.get_offer(m.npc_id)
		var npc_offers_other: bool = offer.mission == null or offer.mission.mission_id != m.mission_id
		for st: StringName in m.stage_ids:
			if view.is_stage_completed(st) and view.get_stage_best_stars(st) >= 3:
				if npc_offers_other:
					_d.note("replay %s: npc %s now offers %s" % [String(st), String(m.npc_id),
							"-" if offer.mission == null else String(offer.mission.mission_id)])
					return [st, m.mission_id]
				if fallback.is_empty():
					fallback = [st, m.mission_id]
	if fallback.is_empty():
		_d.stuck.append("no replayable stage")
	return fallback


## 완료 월드: 수락한 미션의 남은 스테이지 → 성공 → 보상 「섬으로」 → 허브(완료 대사) — 그 월드 완료
func _row_world_completed() -> bool:
	var sid: StringName = _next_stage()
	if sid == &"" or not await _stage_panel(sid, _mission.mission_id):
		return false
	while true:
		if await _d.solve_current_stage(3) == null:
			return false
		var nxt: StringName = _next_stage()
		if nxt == &"":
			break
		if not await _d.next_stage_arrive(nxt):
			return false
	var act: StringName = await _d.finish_reward()
	if act == &"new_world":                  # 이 월드 완료가 다른 섬을 연 경우(리허설 다섯째 월드 등 — 데이터) = 「새 섬으로」 → 월드맵
		if not await _d.wait_top(&"world_map", "world map after new_world"):
			return false
	elif act != &"mission_end" or not await _d.wait_route(Route.Kind.HUB, "mission end → hub") or not await _d.settle_hub(false):
		_d.stuck.append("world: reward action %s" % String(act))
		return false
	return _p.services().save.get_progress_view().is_world_completed(W1)


## 획득 보상(네 갈래 모두 이 행에서): 월드맵 → 「스테이지」 → 이미 깬 스테이지 → 「한 단계」로 시작 · 「멈춤」 × 업적 조건 수(업적 — 실행 시작 판정,
## 쓰기 = mark_dirty) → Esc → 일시정지 「섬으로」 → 허브에서 걸어서 바람방울 하나(바람방울 · 코인 — save_now가 앞 업적까지 함께 씀) → HUD 👕 →
## 살 수 있는 상점 타일 → 확인 「사기」(꾸미기 · 코인)
func _row_rewards() -> bool:
	var s: AppServices = _p.services()
	var step_ach: AchievementDefinition = null
	for a: AchievementDefinition in s.progression.all_achievements():
		if String(a.condition.get("type", "")) == "step_mode_runs_total" and not s.save.get_progress_view().has_achievement(a.achievement_id):
			step_ach = a
			break
	if step_ach == null:
		_d.stuck.append("rewards: no step-mode achievement left in the catalog")
		return false
	var pick: Array = _replayable()
	if pick.is_empty() or not await _stage_panel(pick[0], pick[1]):
		return false
	var need: int = int(step_ach.condition.get("count", 0)) - int(s.save.get_data().stats.get("step_mode_runs_total", 0))
	if not await _step_runs(need) or not s.save.get_progress_view().has_achievement(step_ach.achievement_id):
		_d.stuck.append("rewards: %s not unlocked after %d step runs" % [step_ach.achievement_id, need])
		return false
	var pause: Control = null
	for _i: int in range(4):                   # Esc가 먼저 닫는 것(한 단계 팁 등 — handle_back 차례)을 닫고 일시정지까지
		pause = await _p.open_pause()
		if pause != null:
			break
	if pause == null or not await _d.press_named(pause, "ToHub", "pause to hub"):
		return false
	if not await _d.wait_route(Route.Kind.HUB, "pause → hub") or not await _d.settle_hub(false):
		return false
	var coins0: int = s.save.get_data().coins
	var bell: StringName = await G.pick_nearest_bell(_d)
	if bell == &"" or not s.save.get_progress_view().has_hub_collectible(W1, bell) or s.save.get_data().coins <= coins0:
		return false
	var cs: CharacterStatusScreen = await G.open_status_from_hud(_d)
	if cs == null:
		return false
	var buy: StringName = &""
	var slot: StringName = &""
	var states: Dictionary = await G.tile_states(_d, cs)
	for id: Variant in states.keys():
		var st: Dictionary = states[id]
		if st["state"] == "buy" and int(st["price"]) <= s.save.get_data().coins:
			buy = StringName(String(id))
			slot = st["slot"]
			break
	if buy == &"":
		_d.stuck.append("rewards: no buyable tile %s (coins %d)" % [str(states), s.save.get_data().coins])
		return false
	var after_state: String = await G.wear(_d, cs, slot, buy)
	_d.note("rewards: %s after %d step runs · bell %s · bought %s (%s) → %s" % [step_ach.achievement_id, need, String(bell), String(buy),
			String(slot), after_state])
	return s.save.get_progress_view().owns_cosmetic(buy)


## 「한 단계」로 실행을 시작하고(StageManager → record_run_started(step)) 「멈춤」 — n번
func _step_runs(n: int) -> bool:
	var s: AppServices = _p.services()
	var bar: ControlBar = _p.screen.control_bar
	_p.stage().get_camera_rig().skip_intro()
	for i: int in range(n):
		var before: int = int(s.save.get_data().stats.get("step_mode_runs_total", 0))
		if not await _d.wait_until(func() -> bool: return bar.step_button.is_visible_in_tree() and not bar.step_button.disabled, "step ready %d" % i):
			return false
		if not await _d.press(bar.step_button, "step %d" % i):
			return false
		if not await _d.wait_until(func() -> bool: return int(s.save.get_data().stats.get("step_mode_runs_total", 0)) > before, "step run %d" % i):
			return false
		if not await _d.wait_until(func() -> bool: return bar.stop_button.is_visible_in_tree() and not bar.stop_button.disabled, "stop ready %d" % i):
			return false
		if not await _d.press(bar.stop_button, "stop %d" % i):
			return false
		if not await _d.wait_until(func() -> bool: return [ExecutionController.State.IDLE, ExecutionController.State.STOPPED] \
				.has(_p.controller().get_state()), "stopped %d" % i):
			return false
	# (P6-F2) 멈춘 실행의 보드 소리가 대기열에 남은 채 곧바로 퍼즐을 떠난다 — BUG-0070을 고쳐 2 s 기다림(N-T-09)을 뺐다
	return true


## 캐릭터 설정: 월드맵 👕 → 보코 상태 → 가졌지만 안 입은 타일(owned) → 입힘
func _row_character() -> bool:
	var s: AppServices = _p.services()
	if not await _d.main_menu_to_world_map():
		return false
	if not await _d.press(_d.world_map_screen().get_character_button(), "map character"):
		return false
	if not await _d.wait_until(func() -> bool: return _d.top_node() is CharacterStatusScreen, "status screen"):
		return false
	var cs: CharacterStatusScreen = _d.top_node() as CharacterStatusScreen
	cs.finish_animation()
	var states: Dictionary = await G.tile_states(_d, cs)
	var ids: Array = states.keys()
	var owned: Array = s.save.get_data().cosmetics_owned
	ids.sort_custom(func(a: Variant, b: Variant) -> bool: return owned.has(String(a)) and not owned.has(String(b)))   # 산 것·받은 것 먼저(기본 꾸미기는 뒤)
	for id: Variant in ids:
		var st: Dictionary = states[id]
		if st["state"] == "owned":
			var got: String = await G.wear(_d, cs, st["slot"], StringName(String(id)))
			_d.note("character: wear %s (%s) → %s · equipped %s" % [String(id), String(st["slot"]), got, str(s.save.get_data().equipped)])
			return got == "wearing"
	_d.stuck.append("character: no owned-but-not-worn tile %s" % str(states))
	return false


## 수락한 미션의 첫 미완료 스테이지(없으면 &"")
func _next_stage() -> StringName:
	var view: ProgressView = _p.services().save.get_progress_view()
	for st: StringName in _mission.stage_ids:
		if not view.is_stage_completed(st):
			return st
	return &""


func _why() -> String:
	if _d == null:
		return "-"
	var tail: PackedStringArray = _d.trace.slice(maxi(0, _d.trace.size() - 4))
	return "stuck=%s | last=%s | %s" % [str(_d.stuck), str(tail), _d.where()]
