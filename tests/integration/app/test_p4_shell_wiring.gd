extends GdUnitTestSuite
## P4-I1 통합 수정(계획 ID 없음 — PHASE4_STEP4_BRIEF §1.1 남은 변경 요청): 단계 3 화면이 처음 붙으며 남은 연결 둘을 **실제 셸**에서 본다.
##   CR-U1 월드맵 「🎬 이야기 다시 보기」(UI_UX_SPEC §2.4 · WF-03) → GameManager.replay_world_intro → 그 섬 허브(args play_cutscene) → 오프닝 컷신,
##         첫 진입 기록·진행은 그대로(다시 보기는 진행을 바꾸지 않는다). 아직 들어간 적 없는 섬에는 단추가 없다.
##   CR-U2 SceneManager가 UIManager 콘텐츠 알림을 건다(set_content_provider) → 허브 일시정지 「🏠 출발점으로」가 계속하기 바로 아래(WF-10) →
##         누르면 보코가 생성 지점 · 메뉴 닫힘(트리 재개). 퍼즐 일시정지에는 없다(콘텐츠에 respawn 없음).
## **실물**: P4 흐름 셸(tests/support/p4_shell.gd — main.tscn·App.boot·SceneManager WORLD_MAP·HUB·PUZZLE·UIManager·실제 W1 모듈·월드맵 화면·허브·
##   HookHost·오프닝 스크립트·일시정지 메뉴). **대역**: TestServices 기본(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink — ShellFixture 기본 저장 =
##   첫 실행을 마친 저장). "이 섬에 이미 들어와 오프닝을 본 아이" = 허브가 첫 진입 때 남기는 같은 기록(ProgressionService.mark_world_entered).

const P4Shell := preload("res://tests/support/p4_shell.gd")

var _p: P4Shell = null


func after_test() -> void:
	if _p != null:
		_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
		var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()
	assert_bool(get_tree().paused).is_false()


func _open_entered() -> AppServices:
	_p = P4Shell.new()
	await _p.open(self)
	var s: AppServices = _p.services()
	assert_bool(s.progression.mark_world_entered(P4Shell.W1)).is_true()
	return s


# ------------------------------------------------------------------------------------------------ CR-U1
func test_world_map_replay_story_plays_the_opening_without_touching_progress() -> void:
	var s: AppServices = await _open_entered()
	var entered_at: Variant = s.save.get_progress_view().get_world_record(P4Shell.W1).get("first_entered_at", null)
	assert_bool(await _p.to_world_map()).override_failure_message(str(_p.transitions)).is_true()
	var screen: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	assert_object(screen).is_not_null()
	screen.select_world(P4Shell.W1)
	var replay: Button = screen.get_replay_button()
	assert_bool(replay.visible).override_failure_message("replay button hidden for an entered island with an intro").is_true()
	replay.pressed.emit()
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	var route: Route = _p.sh.scenes().get_current_route()
	assert_str(String(route.world_id)).is_equal(String(P4Shell.W1))
	assert_str(String(route.args.get("play_cutscene", ""))).is_equal("opening")
	assert_str(String(route.reason)).is_equal("replay_world_intro")
	await _p.sh.frames(3)                                                         # 허브 진입 흐름 = 한 프레임 뒤
	var hub: WorldHubController = _p.hub()
	assert_object(hub).is_not_null()
	assert_str(String(hub.get_busy())).override_failure_message("replay did not start the opening").is_equal("cutscene")
	assert_bool(hub.is_first_entry()).is_false()                                 # 첫 진입 흐름(길 안내·조작 카드)이 아니다
	assert_that(s.save.get_progress_view().get_world_record(P4Shell.W1).get("first_entered_at", null)).is_equal(entered_at)
	hub.get_hook_host().skip_cutscene()
	await _p.sh.frames(3)
	assert_str(String(hub.get_busy())).is_not_equal("cutscene")


func test_replay_story_button_hidden_for_an_island_never_entered() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	assert_bool(await _p.to_world_map()).override_failure_message(str(_p.transitions)).is_true()
	var screen: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	screen.select_world(P4Shell.W1)
	assert_bool(screen.get_replay_button().visible).is_false()
	assert_bool(_p.game().replay_world_intro(P4Shell.W1).has_error_code(&"not_entered")).is_true()
	assert_object(_p.game().get_pending_route()).is_null()


# ------------------------------------------------------------------------------------------------ CR-U2
func test_hub_pause_respawn_returns_boko_to_the_spawn() -> void:
	await _open_entered()
	assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message(str(_p.transitions)).is_true()
	await _p.sh.frames(3)
	var hub: WorldHubController = _p.hub()
	assert_object(_p.sh.ui().get_current_content()).is_same(hub)                 # 콘텐츠 알림이 걸렸다(SceneManager.setup)
	var spawn: Vector3 = hub.get_spawn_transform().origin
	var player: PlayerController = hub.get_player()
	player.place_at(spawn + Vector3(4.0, 0.0, 4.0), Vector3.FORWARD)
	await _p.sh.frames(2)
	assert_float(player.global_position.distance_to(spawn)).is_greater(2.0)
	var menu: Control = await _p.open_pause()
	assert_object(menu).override_failure_message("no pause menu in the hub").is_not_null()
	var respawn: Button = menu.find_child("Respawn", true, false) as Button
	assert_object(respawn).override_failure_message("hub pause lacks 「출발점으로」").is_not_null()
	assert_int(respawn.get_index()).is_equal((menu.find_child("Resume", true, false) as Button).get_index() + 1)
	respawn.pressed.emit()
	await _p.sh.frames(3)
	assert_float(player.global_position.distance_to(spawn)).is_less(0.6)
	assert_str(String(_p.sh.ui().top_screen_id())).is_not_equal("pause")
	assert_bool(get_tree().paused).is_false()


func test_puzzle_pause_has_no_respawn() -> void:
	await _open_entered()
	_p.mark_stage_guides_seen(P4Shell.W1_S01)
	assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message(str(_p.transitions)).is_true()
	assert_bool(await _p.enter_stage(P4Shell.W1_S01)).is_true()
	assert_object(_p.sh.ui().get_current_content()).is_same(_p.stage())
	var menu: Control = await _p.open_pause()
	assert_object(menu).is_not_null()
	assert_object(menu.find_child("Respawn", true, false)).is_null()
	_p.game().set_overlay(GameState.Overlay.PAUSED, false)
	await _p.sh.frames(2)


# ------------------------------------------------------------------------------------------------ P4-I2 N-I2-01 · N-I2-02
## 실제 셸(UIManager 모달): W1 허브에서 루미에게 말 걸기(상호작용 의도) → 수락 대사 「다음」 끝까지 → **미션 패널이 열린 채 남는다**.
## (고치기 전: 대화가 finished를 먼저 알리고 그 뒤 자기 모달을 닫아, 허브가 finished 안에서 연 미션 패널까지 함께 닫혔다 — N-I2-02.)
## 도착 자리(미션 끝 앵커 = 마커 앞 ANCHOR_STAND_OFF)에서 바로 그 NPC가 상호작용 대상이 된다(N-I2-01 — 1.6 m = 한계와 같아 안 잡혔다).
func test_npc_intro_dialogue_leaves_the_mission_panel_open() -> void:
	await _open_entered()
	assert_bool(await _p.enter_world(P4Shell.W1, &"NpcLumi")).override_failure_message(str(_p.transitions)).is_true()
	await _p.sh.frames(3)
	var hub: WorldHubController = _p.hub()
	assert_str(String(hub.get_busy())).is_equal("")
	var player: PlayerController = hub.get_player()
	for i: int in range(6):
		await get_tree().physics_frame
	assert_str(String(player.get_focus_target_id())).is_equal("adventure_island.npc_lumi")
	assert_bool(_p.sh.input().trigger(&"interact")).is_true()
	await _p.sh.frames(2)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("dialogue")
	var box: DialogueBox = _p.sh.ui().get_top_screen() as DialogueBox
	var guard: int = 0
	while is_instance_valid(box) and box.is_inside_tree() and guard < 20:
		box.get_next_button().pressed.emit()
		await _p.sh.frames(2)
		guard += 1
	await _p.sh.frames(3)
	assert_array(Array(_p.sh.ui().get_stack_ids())).is_equal(["explore_hud", "mission_panel"])
	var shown: Dictionary = (_p.sh.ui().get_top_screen() as MissionPanel).get_shown()
	assert_str(String(shown.get("mission_id", ""))).is_equal("adventure_island.m01")
	assert_bool(bool(shown.get("start_enabled", false))).is_true()
