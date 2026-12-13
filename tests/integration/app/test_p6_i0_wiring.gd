extends GdUnitTestSuite
## (P6-I0 — Phase 6 단계 1.5 통합, 계획 ID 없음) 단계 1b 화면·서비스를 **실제 셸에 이은 것**을 셸 길로 본다(브리프 §3 번호):
##   ① 읽어 주기 포트 조립(CR-AX-1 — 제품 = GodotSpeechAdapter, headless는 음성 0 → 🔊·설정 줄 숨김) · ② 실제 실행이 블록 업적을 푼다(CR-PR-2) ·
##   ③ 불러온 직후 업적 한 번(CR-PR-3 — 두 번째 부팅은 0) · ④ 두 시계가 같은 "세는 때"(CR-PR-4 · CR-PC-3) · 끝낼 때 flush ·
##   ⑥⑦ 등록된 새 화면이 입구에서 실제로 열림(메인 메뉴 👪 · 설정 👪 · 월드맵 📖 · 허브 일시정지 📖 · 퍼즐 📖 = 이 스테이지 · 실행 중 끔) ·
##   ⑧ 진행 지우기 줄(메인 메뉴 위 · 쓸 수 있는 저장) · ⑨ 허브 보코가 갈아입음을 바로 따름 · ⑩ sfx_requested → AudioManager · 끝내기 소리 정리 ·
##   ⑪ 미션 패널 「시작!」 = 허브 start_mission(수락 → 시작 컷신 → 스테이지) · ⑫ 👕 글 키 하나.
## **실물**: 셸 전부(ShellFixture — main.tscn · App.boot · SceneManager · UIManager · 화면) · 실제 모듈 4개(res://modules) · 제품 CompositionRoot ·
##   GameManager · ProgressionService · MissionService · AudioManager · WorldHubController · PuzzleStage.
## **대역**: TestServices(FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink — 셸 기본) · 견본 저장(tests/fixtures/saves/v1) ·
##   ⑪만 W1 메모리 사본에 m01 시작 컷신 선언(ModuleFixturePatcher — test_hub_mission_cutscenes.gd와 같은 방식).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const Story = preload("res://tests/integration/ui/world_complete_support.gd")
const OPTIONAL_SAVE: String = "res://tests/fixtures/saves/v1/p6_optional_fields.json"
const W2: StringName = &"robo_factory"
const W2_S01: StringName = &"robo_factory.s01"
const W1_S01: StringName = &"adventure_island.s01"
const M01: StringName = &"adventure_island.m01"
const LUMI: StringName = &"adventure_island.npc_lumi"
const ACH_REPEAT: StringName = &"core.ach_block_repeat"
const ACH_FIRST_RUN: StringName = &"core.ach_first_run"
const STRAW: StringName = &"core.cos_hat_straw"

var _p: P4Shell = null
var _clock: FakeClock = null


func before_test() -> void:
	_clock = FakeClock.new()


func after_test() -> void:
	if _p != null:
		await _p.close()
	_p = null


## 견본 저장 문서(첫 실행 화면을 건너뛰게 ui_state.tutorial_done만 더함 — IT-SL-13과 같은 꼴)
static func _seed_text(path: String) -> String:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var ui: Dictionary = d.get("ui_state", {}) as Dictionary
	ui["tutorial_done"] = true
	d["ui_state"] = ui
	return JSON.stringify(d, "  ")


func _open(save_text: String = "", overrides: Dictionary = {}) -> P4Shell:
	var p := P4Shell.new()
	var o: Dictionary = overrides.duplicate()
	if not o.has("clock"):
		o["clock"] = _clock
	await p.open(self, o, [P4Shell.W1_ROOT], save_text)
	return p


func _ui() -> UIManager:
	return _p.sh.ui()


func _app() -> Node:
	return get_tree().root.get_node(^"App")


func _audio() -> AudioManager:
	return _p.sh.main.call(&"audio_manager") as AudioManager


func _top() -> String:
	return String(_ui().top_screen_id())


# ================================================================================================ ① 읽어 주기 조립
func test_speech_port_is_assembled_in_the_product_and_hidden_without_voices() -> void:
	var product: AppServices = TestServices.build({"product_speech": true})
	assert_object(product.speech).override_failure_message("product CompositionRoot must assemble a SpeechPort (CR-AX-1)").is_not_null()
	assert_bool(product.speech is GodotSpeechAdapter).is_true()
	assert_int(product.speech.list_voices("ko").size()).is_equal(0)   # headless — 운영체제 음성 없음
	product.dispose()
	var fake := FakeSpeechPort.new()
	var given: AppServices = TestServices.build({"speech": fake})
	assert_object(given.speech).is_same(fake)                            # 시험 대역 = overrides["speech"]
	given.dispose()
	# 셸: 음성이 없으면 설정 읽어 주기 줄 숨김(SP-1)
	_p = await _open("", {"product_speech": true})
	assert_bool(_p.services().speech is GodotSpeechAdapter).is_true()
	_p.services().game.set_overlay(GameState.Overlay.SETTINGS, true)
	await _p.idle()
	var settings: Control = _ui().get_top_screen()
	assert_str(_top()).is_equal("settings")
	assert_bool(bool(settings.call(&"is_read_aloud_available"))).is_false()


# ================================================================================================ ② 블록 업적 · ③ 불러온 직후 업적
## 견본 저장(W1 s01~s10 ★3 · runs_total 12 · 업적 기록 없음)으로 부팅 → 불러온 직후 runs_total 업적이 한 번 풀림(저장 · 알림) →
## W2 s01(반복 블록 기준 해답)을 실행 단추로 → 반복 블록 업적 → 같은 저장소로 다시 부팅하면 새로 풀리는 업적 0
func test_load_and_block_achievements_unlock_once_in_the_real_shell() -> void:
	var storage := InMemorySaveStorage.new(_clock)
	var unlocked: Array[String] = []
	_p = await _open(_seed_text(OPTIONAL_SAVE), {"save_storage": storage})
	var d: SaveData = _p.services().save.get_data()
	assert_bool(d.achievements.has(String(ACH_FIRST_RUN))).override_failure_message(
			"load did not evaluate achievements (CR-PR-3): %s" % str(d.achievements.keys())).is_true()
	var after_load: Dictionary = d.achievements.duplicate(true)
	var coins_after_load: int = d.coins
	assert_bool(d.achievements.has(String(ACH_REPEAT))).is_false()
	_p.services().events.achievement_unlocked.connect(func(id: StringName) -> void: unlocked.append(String(id)))
	# ② 실제 실행 — 반복 블록이 든 기준 해답
	assert_bool(await _p.to_world_map()).is_true()
	_p.mark_stage_guides_seen(W2_S01)
	var program: Dictionary = _p.reference_program(W2_S01)
	assert_dict(program).is_not_empty()
	assert_bool(await _p.enter_stage(W2_S01, program)).override_failure_message(str(_p.transitions)).is_true()
	_p.press_run()
	assert_bool(await _p.wait_end(60000)).is_true()
	await _p.idle()
	d = _p.services().save.get_data()
	assert_bool(d.achievements.has(String(ACH_REPEAT))).override_failure_message(
			"a real run with repeat_times did not unlock %s (CR-PR-2): %s" % [ACH_REPEAT, str(d.achievements.keys())]).is_true()
	assert_array(unlocked).contains([String(ACH_REPEAT)])
	assert_int(d.coins).is_greater(coins_after_load)
	var after_run: Dictionary = d.achievements.duplicate(true)
	# ③ 다시 부팅(같은 저장소): 이미 기록된 업적은 다시 풀리지 않는다
	await _p.close()
	_p = await _open("", {"save_storage": storage})
	var d2: SaveData = _p.services().save.get_data()
	assert_dict(d2.achievements).is_equal(after_run)
	for k: Variant in after_load.keys():
		assert_bool(d2.achievements.has(k)).is_true()


## 불러온 직후 평가가 읽기 전용 저장에서는 아무것도 쓰지 않는다(ProgressionService가 막음 — 빈 목록)
func test_load_achievements_skip_a_read_only_save() -> void:
	_p = await _open(_seed_text(OPTIONAL_SAVE))
	var prog: ProgressionService = _p.services().progression
	var before: Dictionary = _p.services().save.get_data().achievements.duplicate(true)
	assert_array(prog.evaluate_achievements_after_load()).is_empty()     # 이미 부팅 때 풀림 — 두 번째 호출 = 0
	assert_dict(_p.services().save.get_data().achievements).is_equal(before)


# ================================================================================================ ④ 두 시계
func test_play_clock_and_break_clock_share_one_counting_rule() -> void:
	_p = await _open()
	var s: AppServices = _p.services()
	assert_object(s.play_clock).override_failure_message("AppServices.play_clock is not assembled (CR-PR-4)").is_not_null()
	var clock: BreakReminderClock = _ui().find_child("BreakReminderClock", true, false) as BreakReminderClock
	if clock == null:
		for c: Node in _ui().get_children():
			if c is BreakReminderClock:
				clock = c
	assert_object(clock).override_failure_message("the shell did not attach a BreakReminderClock (CR-PC-3)").is_not_null()
	# 메인 메뉴 = 세지 않음(두 시계 같음)
	assert_bool(s.play_clock.is_running()).is_false()
	assert_bool(clock.call(&"_is_counting_state")).is_false()
	assert_bool(await _p.to_world_map()).is_true()
	assert_bool(s.play_clock.is_running()).is_true()
	assert_bool(clock.call(&"_is_counting_state")).is_true()
	# 창을 떠남(App 알림 길) = 둘 다 멈춤
	_app().notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	clock.set_focused(false)
	assert_bool(s.play_clock.is_running()).is_false()
	assert_bool(clock.call(&"_is_counting_state")).is_false()
	_app().notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	clock.set_focused(true)
	assert_bool(s.play_clock.is_running()).is_true()
	# 세는 동안 시간이 흐르면 셸 poll이 쌓고, 끝내기 전 flush가 저장에 넣는다
	var before: int = int(s.save.get_data().stats.get("play_time_sec", 0))
	_clock.advance(65000)
	await _p.sh.frames(2)
	assert_int(int(s.save.get_data().stats.get("play_time_sec", 0))).override_failure_message(
			"Main._process did not poll the play clock (60 s rule)").is_greater_equal(before + 65)
	_clock.advance(2500)
	s.play_clock.flush()                                                       # 끝낼 때(T16 앞) — 60 s 안 된 나머지도
	assert_int(int(s.save.get_data().stats.get("play_time_sec", 0))).is_greater_equal(before + 67)
	# 규칙 표 — 한 곳(PlayTimeClock.counts)
	for flow: GameState.Flow in [GameState.Flow.BOOT, GameState.Flow.MAIN_MENU]:
		assert_bool(PlayTimeClock.counts(flow, false, true)).is_false()
	for flow2: GameState.Flow in [GameState.Flow.WORLD_MAP, GameState.Flow.HUB, GameState.Flow.PUZZLE, GameState.Flow.RESULT]:
		assert_bool(PlayTimeClock.counts(flow2, false, true)).is_true()
		assert_bool(PlayTimeClock.counts(flow2, true, true)).is_false()
		assert_bool(PlayTimeClock.counts(flow2, false, false)).is_false()


# ================================================================================================ ⑥⑦⑧ 새 화면 입구
## 📖에 포커스 → 열고 뒤로 → 포커스가 📖로 돌아옴(BUG-0067 — 키보드만 대리 점검 CD-P6-02)
## @test-id BUG-0067
func test_new_screens_are_registered_and_open_from_their_entrances() -> void:
	_p = await _open(_seed_text(OPTIONAL_SAVE))
	for id: StringName in [&"learning_guide", &"parent_corner"]:
		assert_bool(UIManager.SCREENS.has(id)).override_failure_message(String(id)).is_true()
	assert_bool(UIManager.MODALS.has(&"break_reminder")).is_true()
	# 메인 메뉴 👪 → 보호자 공간(관문) → 지나면 진행 지우기 가능(메인 메뉴 위 · 쓸 수 있는 저장 — CR-PC-1)
	var menu: Control = _ui().get_top_screen()
	var parent_btn: Button = menu.find_child("Parent", true, false) as Button
	assert_object(parent_btn).is_not_null()
	assert_bool(parent_btn.visible).is_true()
	parent_btn.pressed.emit()
	await _p.idle()
	assert_str(_top()).is_equal("parent_corner")
	var pc: ParentCornerScreen = _ui().get_top_screen() as ParentCornerScreen
	assert_bool(pc.is_unlocked()).is_false()
	pc.pass_gate()
	assert_bool(pc.is_unlocked()).is_true()
	assert_bool(pc.can_erase()).override_failure_message("the shell did not inject the erase executor (CR-PC-1)").is_true()
	assert_bool(_ui().back()).is_true()
	await _p.idle()
	# 월드맵 📖 → 배움 노트(블록 사전 · 스테이지 없음) · 월드맵 ⚙ → 설정 👪 탭 → 보호자 공간(지우기 = 메인 메뉴 위가 아니라 꺼짐)
	assert_bool(await _p.to_world_map()).is_true()
	var map: WorldMapScreen = _ui().get_top_screen() as WorldMapScreen
	assert_bool(map.get_guide_button().visible).is_true()
	map.get_guide_button().grab_focus()                                          # 키보드로 닿아 누른 것처럼(CD-P6-02)
	map.get_guide_button().pressed.emit()
	await _p.idle()
	assert_str(_top()).is_equal("learning_guide")
	assert_str(String(_ui().get_top_screen().call(&"get_tab"))).is_equal("blocks")
	assert_str(String(_ui().get_top_screen().call(&"get_stage_id"))).is_equal("")
	assert_bool(_ui().back()).is_true()
	await _p.idle()
	assert_object(map.get_viewport().gui_get_focus_owner()).override_failure_message(
			"back from 📖 must give the keyboard focus back to 📖 (CD-P6-02)").is_same(map.get_guide_button())
	_p.game().set_overlay(GameState.Overlay.SETTINGS, true)
	await _p.idle()
	var settings: Control = _ui().get_top_screen()
	assert_array(Array(settings.call(&"get_tab_ids"))).contains([&"parent"])
	settings.call(&"select_tab", &"parent")
	var open_pc: Button = settings.call(&"get_parent_button") as Button
	assert_bool(open_pc.is_visible_in_tree()).is_true()
	open_pc.pressed.emit()
	await _p.idle()
	assert_str(_top()).is_equal("parent_corner")
	var pc2: ParentCornerScreen = _ui().get_top_screen() as ParentCornerScreen
	pc2.pass_gate()
	assert_bool(pc2.can_erase()).is_false()                                    # 메인 메뉴 위가 아님(N-PC-06)
	_ui().back()
	await _p.idle()
	_p.game().set_overlay(GameState.Overlay.SETTINGS, false)
	await _p.idle()
	# 허브 일시정지 📖 → 배움 노트 · 이야기 다시 보기 켜짐(허브 — CR-LG-5)
	assert_bool(await _p.enter_world(P4Shell.W1)).is_true()
	var pause: Control = await _p.open_pause()
	var guide: Button = pause.call(&"get_guide_button") as Button
	assert_object(guide).is_not_null()
	guide.pressed.emit()
	await _p.idle()
	assert_str(_top()).is_equal("learning_guide")
	assert_bool(LearningGuideModel.story_available(_p.services(), "replay_world_intro", false)).is_true()
	_ui().back()
	await _p.idle()
	_p.game().set_overlay(GameState.Overlay.PAUSED, false)
	await _p.idle()
	# 퍼즐 📖 = 이 스테이지(push) · 실행 중 꺼짐(편집 중만)
	_p.mark_stage_guides_seen(W1_S01)
	assert_bool(await _p.enter_stage(W1_S01, _p.reference_program(W1_S01))).is_true()
	var top_bar: Variant = _p.screen.top_bar
	assert_bool((top_bar.guide_button as Button).disabled).is_false()
	_p.press_run()
	assert_bool(await _p.wait_until(func() -> bool: return _p.controller().is_editing_locked())).is_true()
	assert_bool((top_bar.guide_button as Button).disabled).override_failure_message("📖 must be off while running (CR-LG-4)").is_true()
	assert_bool(await _p.wait_end(60000)).is_true()
	await _p.idle()
	if _p.flow() == GameState.Flow.RESULT:
		_ui().close_modal()
		_p.game().dismiss_result()
		await _p.idle()
	if not (top_bar.guide_button as Button).disabled and _p.flow() == GameState.Flow.PUZZLE:
		(top_bar.guide_button as Button).pressed.emit()
		await _p.idle()
		assert_str(_top()).is_equal("learning_guide")
		assert_str(String(_ui().get_top_screen().call(&"get_stage_id"))).is_equal(String(W1_S01))


# ================================================================================================ ⑨ 허브 보코 · ⑫ 👕 키
func test_hub_boko_follows_a_wardrobe_change_and_one_wardrobe_key() -> void:
	_p = await _open(_seed_text("res://tests/fixtures/saves/v1/p6_old_level_reward_items.json"))
	assert_bool(await _p.to_world_map()).is_true()
	var map: WorldMapScreen = _ui().get_top_screen() as WorldMapScreen
	var map_key: String = map.get_character_button().text
	assert_str(map_key).is_equal("core.ui.character")
	assert_bool(await _p.enter_world(P4Shell.W1)).is_true()
	var hud: ExploreHud = _ui().get_top_screen() as ExploreHud
	assert_object(hud).is_not_null()
	assert_str(hud.get_boko_button().text).is_equal(map_key)                 # 👕 글 키 하나(Q-EX-2)
	for loc: String in ["ko", "en"]:
		var n: int = 0
		for f: String in DirAccess.get_files_at("res://localization/%s" % loc):
			if f.ends_with(".json") and FileAccess.get_file_as_string("res://localization/%s/%s" % [loc, f]).contains('"core.ui.character":'):
				n += 1
		assert_int(n).override_failure_message("%s: core.ui.character defined in %d files" % [loc, n]).is_equal(1)
	var prog: ProgressionService = _p.services().progression
	var rig: CharacterRig = _p.hub().get_player().get_rig()
	assert_dict(LoadoutResolver.describe(rig)).is_equal(_reference(prog))
	assert_bool(prog.buy_cosmetic(STRAW).ok).is_true()
	assert_bool(prog.equip_cosmetic(STRAW).ok).is_true()
	await _p.sh.frames(2)
	var want: Dictionary = _reference(prog)
	assert_dict(want).contains_keys(["hat"])
	assert_dict(LoadoutResolver.describe(_p.hub().get_player().get_rig())).override_failure_message(
			"hub Boko did not follow the equip (CR-CS-1)").is_equal(want)
	# 퍼즐 보코도 같은 모습(CR-CS-2)
	_p.mark_stage_guides_seen(W1_S01)
	assert_bool(await _p.enter_stage(W1_S01)).is_true()
	assert_dict(LoadoutResolver.describe(_p.presenter().get_actor_view().get_rig())).is_equal(want)


func _reference(prog: ProgressionService) -> Dictionary:
	var s: AppServices = _p.services()
	var ref: CharacterRig = RigFactory.from_assets(s.assets, null, s.logger).create(&"core.rig.boko", LoadoutResolver.visuals(prog))
	var out: Dictionary = LoadoutResolver.describe(ref)
	ref.free()
	return out


# ================================================================================================ ⑩ 소리
func test_sfx_requests_reach_the_audio_manager_and_quit_stops_sound_first() -> void:
	_p = await _open()
	var audio: AudioManager = _audio()
	assert_object(audio).is_not_null()
	audio.clear_play_log()
	_ui().request_sfx(&"core.sfx.unlock_world")
	assert_int(audio.played_count(&"core.sfx.unlock_world")).override_failure_message(
			"UIManager.sfx_requested is not connected to AudioManager (CR-CS-3)").is_equal(1)
	# 출력 없음(headless Dummy) = 바로
	var order: Array[String] = []
	_app().call(&"stop_sound_then", func() -> void: order.append("done"))
	assert_array(order).is_equal(["done"])
	# 출력 있음 = 소리를 먼저 모두 멈추고 QUIT_SOUND_SETTLE_SEC(≥ 100 ms) 뒤
	audio.set_output_enabled_for_test(true)
	audio.play_music(&"core.music.title", 0.0)
	var t0: int = Time.get_ticks_msec()
	var at: Array[int] = []
	_app().call(&"stop_sound_then", func() -> void: at.append(Time.get_ticks_msec()))
	assert_array(at).is_empty()
	assert_bool(audio.is_any_playing()).is_false()
	assert_str(String(audio.get_music_ref())).is_equal("")
	assert_bool(await _p.wait_until(func() -> bool: return not at.is_empty(), 3000)).is_true()
	assert_int(at[0] - t0).is_greater_equal(100)
	audio.set_output_enabled_for_test(false)


# ================================================================================================ ⑪ 미션 패널 「시작!」
func test_mission_panel_start_goes_through_the_hub_intro_cutscene() -> void:
	var src: InMemoryModuleSource = Story.source({})
	assert_bool(ModuleFixturePatcher.apply(src, Story.W1, [{"op": "add", "file": "world.json", "path": "/missions/0/intro_cutscene",
			"value": "opening"}]).ok).is_true()
	_p = await _open("", {"module_sources": [src]})
	assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message(str(_p.transitions)).is_true()
	var hub: WorldHubController = _p.hub()
	await _p.idle()
	if hub.get_busy() == &"cutscene":                                           # 첫 진입 오프닝 — 건너뛰기
		hub.handle_back()
		await _p.idle()
	var box: DialogueBox = hub.talk_to(LUMI)
	for i: int in range(64):
		if box == null or not is_instance_valid(box) or not box.is_inside_tree():
			break
		box.advance()
		await _p.sh.frames(1)
	assert_bool(await _p.wait_until(func() -> bool: return _top() == "mission_panel", 5000)).override_failure_message(_top()).is_true()
	var panel: MissionPanel = _ui().get_top_screen() as MissionPanel
	var start: Button = panel.find_child("Start", true, false) as Button
	assert_object(start).is_not_null()
	assert_str(String(_p.services().missions.mission_state(M01))).is_equal("available")
	start.pressed.emit()
	await _p.sh.frames(2)
	assert_str(String(_p.services().missions.mission_state(M01))).is_equal("accepted")
	assert_str(String(hub.get_busy())).override_failure_message("「시작!」 did not play the mission intro cutscene (CR-EX-1)").is_equal("cutscene")
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	assert_str(String(hub.get_pending_stage())).is_equal(String(W1_S01))
	assert_bool(Array(_ui().get_stack_ids()).has("mission_panel")).override_failure_message(str(_ui().get_stack_ids())).is_false()
	hub.handle_back()                                                           # 컷신 건너뛰기 → 스테이지
	assert_bool(await _p.wait_until(func() -> bool: return _p.flow() == GameState.Flow.PUZZLE, 10000)).is_true()
	assert_str(String(_p.session().stage.stage_id)).is_equal(String(W1_S01))
