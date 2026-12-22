extends GdUnitTestSuite
## ES — 실행 안전 처리(TEST_PLAN §3.9 ES 표 — REQ-EXEC-022 상황 목록, ARCHITECTURE §6.6, CODING_ENGINE §6.9, UI_UX_SPEC §6.13). P3-H 단계 4.
## headless 12개: ES-T01·T02·T03·T04·T06~T11·T13·T14(ES-T05는 창 — tests/ui/test_puzzle_windowed.gd, ES-T12는 P1 test_shell_pause.gd).
## **ES-T03·ES-T10 = 원형(P4-G 단계 3 재실행 — PHASE4_PLAN 부록 B-1)**: SceneManager에 HUB·WORLD_MAP 경로가 생겨 일시정지 메뉴에 「섬으로」(퍼즐)·
##   「월드맵」(허브)이 저절로 나타난다(목적지 규칙 D-061 — 그대로). 실제 W1(adventure_island)로: 월드맵 → 허브 → s01 퍼즐(T7) → 떠나기 →
##   실제 허브·월드맵·메인 메뉴. (P3 변형 기록 = PHASE3_REPORT "변형 실행" 표 — 목적지 = 메인 메뉴였다.)
## **ES-T13·T14(P4 — R3 AR3-004)**: 실제 W1 s01 기준 해답 → ENDING(결과 연출) 동안 저장·떠나기·연타. ①의 P4 흐름 셸(tests/support/p4_shell.gd).
## 세 가지 조립(모두 제품 코드):
##   ⓪ P4 흐름 셸(p4_shell.gd — ShellFixture + 실제 res://modules W1, GameManager 흐름 요청으로 월드맵·허브·퍼즐) — ES-T03·T10·T13·T14
##   ① 실제 셸(puzzle_screen_support.gd — main.tscn·SceneManager PUZZLE·UIManager·InputManager·Main의 트리 일시정지·실제 일시정지 메뉴·
##      실제 절차 보코 리그) — 흐름·일시정지 메뉴·떠나기·종료(ES-T01·T03·T04·T10·T11)
##   ② 퍼즐 리그(puzzle_rig_harness.gd + mount_screen — 실제 coding_editor 화면 + 호스트 안 PuzzleStage, SceneManager 자리 대역으로 흐름 PUZZLE,
##      프레임 = FakeClock + Tween.custom_step + tick 결정적 진행) — 고정 시드 연타·속도·끝나지 않는 반복·편집 잠금·포커스(ES-T02·T06~T09)
## **실물**: 셸·화면(CodingEditorScreen·ControlBar·BlockEditor·BoardOverlay)·PuzzleStage·BoardPresenter·StageSession·ExecutionController·
##   ExecutionDebugger·CommandDispatcher·BoardSimulation·HeadlessRunner(기준) · **대역(VR-2 — P3-J R-α A10)**: TestServices(FakeClock·FakePlatform·
##   InMemorySaveStorage·MemoryLogSink — ES-T04는 FileSaveStorage) · 견본 모듈 tests/fixtures/modules/p3_engine/engine_lab(W1 대신 — P4) ·
##   BoardFixtures(ES-T09 보드) · ②의 SceneManager 자리 대역(route_requested → on_route_finished — 실제 화면 전환 없이 흐름만 PUZZLE) ·
##   ②의 트리 일시정지 흉내(일시정지 메뉴 동안 리그 frame()이 시계만 흘림 — Main이 트리에 거는 것과 같은 결과) · ②의 custom_step 프레임
##   (트리 프레임 대신 FakeClock + Tween.custom_step + tick + 화면 step_run_view를 같은 ms로).
## ⓪의 대역: TestServices(FakeClock·FakePlatform·InMemorySaveStorage — ES-T14는 FileSaveStorage user://test/es_t14/·MemoryLogSink) · module_probe
##   = null(허브 입구 검사 = SceneState 마커). 실제: W1 모듈·허브(WorldHubController)·퍼즐 화면·평가 사슬(StageOutcomeService)·SaveManager.

const S := preload("res://tests/integration/coding/puzzle_screen_support.gd")
const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const P := preload("res://tests/support/program_builder.gd")
const P4Shell := preload("res://tests/support/p4_shell.gd")
const ES_T04_ROOT: String = "user://test/es_t04/"
const ES_T14_ROOT: String = "user://test/es_t14/"

var _s: S = null
var _h: H = null
var _p: P4Shell = null


func after_test() -> void:
	if _p != null:
		var errs0: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errs0).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs0)).is_empty()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ES_T14_ROOT))
	if _s != null:
		var errs: Array[Dictionary] = _s.sh.mem_log.unconsumed_errors()
		await _s.close()
		_s = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()
	if _h != null:
		var errs2: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs2).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs2)).is_empty()
	assert_bool(get_tree().paused).is_false()


func _shell(stage_id: StringName = &"engine_lab.s01", program: Dictionary = S.S01_SOLUTION, overrides: Dictionary = {}) -> S:
	_s = S.new()
	await _s.open(self, overrides)
	assert_bool(await _s.enter(stage_id, program)).override_failure_message("puzzle screen did not open").is_true()
	return _s


func _pause_menu() -> Control:
	return _s.sh.ui().get_top_screen() if _s.sh.ui().top_screen_id() == &"pause" else null


# ================================================================================================ ES

## @test-id ES-T01
## 실행 중(걷기 표현 도중) Esc → 일시정지 메뉴(T14 — 트리 일시정지는 Main, 실행 일시정지 중계는 PuzzleStage 한 곳) → VM·트윈 정지 →
## 「계속하기」 → 멈춘 자리에서 이어 같은 결과(HeadlessRunner 기준과 명령 결과·끝 스냅숏 같음)
func test_pause_menu_during_run() -> void:
	var s: S = await _shell()
	s.set_speed(2.0)
	var ref: RunReport = s.reference_run()
	s.press_run()
	assert_bool(await s.wait_walking()).override_failure_message("Boko never started walking (%s)" % s.state_name()).is_true()
	var c: ExecutionController = s.controller()
	var p: BoardPresenter = s.presenter()
	var completed: Array[int] = [0]
	s.stage().get_adapter().presentation_completed.connect(func(_g: int, _seq: int) -> void: completed[0] += 1)
	assert_bool(s.sh.input().trigger(&"ui_back")).is_true()                      # 아이의 Esc — UIManager 뒤로 → 화면 handle_back → T14
	await s.sh.frames(2)
	assert_bool(s.services().game.has_overlay(GameState.Overlay.PAUSED)).is_true()
	assert_bool(get_tree().paused).is_true()
	assert_object(_pause_menu()).is_not_null()
	assert_bool(s.stage().can_process()).is_false()                               # PAUSABLE — tick 없음
	var pos: Vector3 = p.get_actor_view().position
	var trace_n: int = s.session().get_debugger().get_trace().size()
	var state_paused: ExecutionController.State = c.get_state()
	await s.sh.frames(30)
	assert_vector(p.get_actor_view().position).is_equal(pos)                     # 트윈 정지(그 자리에서 멈춤)
	assert_int(s.session().get_debugger().get_trace().size()).is_equal(trace_n)  # VM 정지
	assert_int(completed[0]).is_equal(0)
	assert_int(c.get_state()).is_equal(state_paused)
	# 「계속하기」 → 트리 재개 · resume(menu) → 이어서 끝까지
	(_pause_menu().find_child("Resume", true, false) as Button).pressed.emit()
	await s.sh.frames(2)
	assert_bool(get_tree().paused).is_false()
	assert_bool(await s.wait_end()).override_failure_message("run did not end (%s)" % s.state_name()).is_true()
	assert_int(c.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_dict(S.signature(c.get_last_report())).is_equal(S.signature(ref))
	assert_array(s.board_matches_simulation()).is_empty()


## @test-id ES-T02
## 창 포커스 잃음(설정 auto_pause_on_focus_loss 켬 — 기본) → PuzzleStage가 pause(&"focus") → 지금 명령 표현이 끝나면 PAUSED, 그대로 멈춰 있음 →
## 포커스 돌아옴 → resume(&"focus")로 저절로 이어 감(CODING_ENGINE §6.9 설계: "돌아오면 resume" — 아이가 다시 누를 필요 없음) → 같은 결과.
## 설정을 끄면 멈추지 않는다(시간은 1배속 환산이라 불이익 없음)
func test_focus_loss_auto_pause() -> void:
	for auto_pause: bool in [true, false]:
		_h = H.new(self, true)
		_h.services.settings.set_value(&"gameplay", &"auto_pause_on_focus_loss", auto_pause)
		assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_SOLUTION)).is_not_null()
		_h.mount_screen()
		var ref: RunReport = _reference(_h)
		var c: ExecutionController = _h.controller()
		assert_object(_h.screen.get_controller()).is_same(c)                        # 화면이 PuzzleStage의 컨트롤러로 연결(조립)
		_h.screen.control_bar.run_button.pressed.emit()
		for i: int in range(3):
			_h.frame()
		assert_int(c.get_state()).is_equal(ExecutionController.State.WAITING_PRESENTATION)
		_h.screen.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)       # 엔진이 트리 뿌리에서 내려보내는 것과 같은 알림
		for i: int in range(60):                                                     # 지금 명령의 표현은 끝까지(그 자리에서 멈춤)
			_h.frame()
		if auto_pause:
			assert_int(c.get_state()).is_equal(ExecutionController.State.PAUSED)
			var trace_n: int = _h.session.get_debugger().get_trace().size()
			for i: int in range(120):
				_h.frame()
			assert_int(c.get_state()).override_failure_message("must stay paused while unfocused").is_equal(ExecutionController.State.PAUSED)
			assert_int(_h.session.get_debugger().get_trace().size()).is_equal(trace_n)
			_h.screen.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
			assert_int(c.get_state()).is_equal(ExecutionController.State.RUNNING)    # 저절로 이어 감(설계 — 사용자 재개 불필요)
		else:
			assert_bool(c.get_state() != ExecutionController.State.PAUSED).is_true()
			_h.screen.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		assert_int(_h.run_to_end()).is_greater_equal(0)
		assert_int(c.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
		assert_dict(S.signature(c.get_last_report())).is_equal(S.signature(ref))
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).is_empty()


## P4 흐름 셸: 실제 W1 — 월드맵 → 허브(NpcLumi 앞) → s01 퍼즐(T7)에 기준 해답. 돌아갈 허브가 이 섬이다
## (P4-I1 — Queen D-084 묶음 B) 허브 첫 진입이 그 섬 첫 진입 기록을 남겨 퍼즐이 s01 안내(새 블록 카드 → 튜토리얼)를 띄운다(Q-R1 — 제품이 맞다:
## Esc = 맨 위 덮개 닫기). 이 파일의 시험은 실행 안전성(Esc·일시정지·떠나기)을 보는 것이라 그 스테이지 안내를 이미 본 아이로 준비한다
## (P4Shell.mark_stage_guides_seen — 제품이 안내를 닫을 때 남기는 같은 기록). 안내 자체 = P4-R 시험
func _w1_puzzle(overrides: Dictionary = {}, anchor: StringName = &"NpcLumi") -> P4Shell:
	_p = P4Shell.new()
	await _p.open(self, overrides)
	_p.mark_stage_guides_seen(P4Shell.W1_S01)
	assert_bool(await _p.enter_world(P4Shell.W1, anchor)).override_failure_message("hub: %s" % str(_p.transitions)).is_true()
	assert_bool(await _p.enter_stage(P4Shell.W1_S01, _p.reference_program(P4Shell.W1_S01))).override_failure_message(
			"puzzle screen did not open").is_true()
	return _p


## @test-id ES-T03
## 원형(P4-G 단계 3 — PHASE4_PLAN 부록 B-1, P3 변형은 목적지 = 메인 메뉴였다): 실제 W1 허브 → s01 퍼즐, 실행 중(걷기 도중) Esc → 일시정지 메뉴
## 「섬으로」(T11 leave_stage(HUB)) → stop(보고서 1) → close → 초안 저장 → 퍼즐 씬 해제 → **실제 허브**(같은 섬, 떠나온 마커), BokoLog ERROR 0
func test_exit_to_hub_during_run() -> void:
	var p: P4Shell = await _w1_puzzle()
	p.set_speed(1.0)
	var sid: StringName = p.session().stage.stage_id
	var draft: Dictionary = p.session().get_program().to_dict()
	assert_dict(p.services().save.get_draft(sid)).is_not_equal(draft)                 # 아직 초안 없음(편집 디바운스 1.5 s — FakeClock 정지)
	var reports: Array[String] = []
	p.session().run_finished.connect(func(r: RunReport) -> void: reports.append(String(r.ended_by)))
	var c: ExecutionController = p.controller()
	var stage: PuzzleStage = p.stage()
	var screen: CodingEditorScreen = p.screen
	p.press_run()
	assert_bool(await p.wait_walking()).is_true()
	var menu: Control = await p.open_pause()
	assert_object(menu).is_not_null()
	var to_hub: Button = menu.find_child("ToHub", true, false) as Button
	assert_object(to_hub).override_failure_message("섬으로 must appear once HUB·WORLD_MAP have screens (D-061)").is_not_null()
	to_hub.pressed.emit()
	await p.idle(3)
	assert_array(reports).is_equal(["stopped"])                                      # stop 보고서 1개
	assert_int(c.get_state()).is_equal(ExecutionController.State.CLOSED)
	assert_dict(p.services().save.get_draft(sid)).is_equal(draft)                    # 초안 저장(close_stage — 편집 원본)
	assert_bool(is_instance_valid(stage)).is_false()                                 # 씬 해제
	assert_bool(is_instance_valid(screen)).is_false()
	assert_int(p.flow()).is_equal(GameState.Flow.HUB)                                # 목적지 = 실제 허브
	var hub: WorldHubController = p.hub()
	assert_object(hub).is_not_null()
	assert_str(hub.get_content().scene_file_path).is_equal("res://modules/adventure_island/scenes/hub.tscn")
	assert_str(String(p.sh.scenes().get_current_route().anchor)).is_equal("NpcLumi")   # 떠나온 마커로(GM-5 · T11)
	assert_str(String(p.sh.scenes().get_current_route().transition)).is_equal("tile_flip")
	assert_bool(get_tree().paused).is_false()
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## @test-id ES-T04
## 실행 중 앱 종료 요청(창 닫기 → App → GameManager.request_quit T16) → close_stage(quit): stop(보고서 1)·close → 초안·진행 동기 저장(flush) →
## 종료(request_quit(0)). 손상 0 = 디스크의 저장 파일을 같은 루트로 다시 조립해 읽으면 그대로 읽히고(복구·새로 만듦 아님) 초안이 같다
func test_quit_request_during_run() -> void:
	SubprocessRunner.fresh_dir("test/es_t04")
	var clock := FakeClock.new()
	var platform := FakePlatform.new()
	var s: S = await _shell(&"engine_lab.s01", S.S01_SOLUTION, {"clock": clock, "platform": platform,
			"save_storage": FileSaveStorage.new(ES_T04_ROOT, clock.sleep_ms), "config": TestServices.default_config(ES_T04_ROOT)})
	var sid: StringName = s.session().stage.stage_id
	var draft: Dictionary = s.session().get_program().to_dict()
	var reports: Array[String] = []
	s.session().run_finished.connect(func(r: RunReport) -> void: reports.append(String(r.ended_by)))
	var c: ExecutionController = s.controller()
	s.press_run()
	assert_bool(await s.wait_walking()).is_true()
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)          # 엔진이 루트 창에서 하는 것과 같은 전파(App auto_accept_quit = false)
	assert_array(platform.quit_calls).is_equal([0])                                  # T16 끝 = request_quit(0)(같은 호출 안)
	assert_array(reports).is_equal(["stopped"])
	assert_int(c.get_state()).is_equal(ExecutionController.State.CLOSED)
	var text: String = FileAccess.get_file_as_string(ES_T04_ROOT + "saves/slot_1.json")
	assert_str(text).contains(String(sid))                                           # 종료 전 동기 저장(flush)
	assert_object(JSON.parse_string(text)).is_not_null()
	var errs: Array[Dictionary] = s.sh.mem_log.unconsumed_errors()
	await s.close()
	_s = null
	assert_array(errs).is_empty()
	# 손상 0: 같은 루트로 다시 조립 → 그대로 읽힘(loaded) · 초안 같음
	var again: AppServices = TestServices.build({"clock": FakeClock.new(), "save_storage": FileSaveStorage.new(ES_T04_ROOT, clock.sleep_ms),
			"config": TestServices.default_config(ES_T04_ROOT)})
	var loaded: SaveLoadResult = again.save.load_or_create()
	assert_str(String(loaded.status)).is_equal("loaded")
	assert_array(loaded.errors).is_empty()
	assert_dict(again.save.get_draft(sid)).is_equal(draft)
	again.dispose()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ES_T04_ROOT))


## @test-id ES-T06
## 고정 시드 200회 무작위 Run·Step·Stop·Reset·Restart·Pause(제어 바 의도·일시정지 메뉴 겹침 — 화면이 컨트롤러로 중계) → 허용 안 된 전이는
## 무시 + 로그(DEBUG ignored_call), 오류 0, 끝 상태 일관: 멈추고 표현이 가라앉으면 보드 = 시뮬레이션, 그 뒤 깨끗한 실행은 기준과 같은 결과
func test_button_mashing_fuzz() -> void:
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_SOLUTION)).is_not_null()
	_h.mount_screen()
	var ref: RunReport = _reference(_h)
	var c: ExecutionController = _h.controller()
	var bar: ControlBar = _h.screen.control_bar
	var game: GameManager = _h.services.game
	var ignored: Array[int] = [0]
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261207
	var counts: Dictionary = {}
	for i: int in range(200):
		var action: int = rng.randi_range(0, 5)
		counts[action] = int(counts.get(action, 0)) + 1
		var before: int = _h.log_sink.count(BokoLog.Level.DEBUG, &"exec")
		match action:
			0:
				bar.run_pressed.emit(&"run")
			1:
				bar.step_pressed.emit()
			2:
				bar.stop_pressed.emit(&"stop")
			3:
				bar.reset_pressed.emit()
			4:
				bar.run_pressed.emit(&"restart")
			5:
				game.set_overlay(GameState.Overlay.PAUSED, not game.has_overlay(GameState.Overlay.PAUSED))
		ignored[0] += _h.log_sink.count(BokoLog.Level.DEBUG, &"exec") - before
		for f: int in range(rng.randi_range(0, 4)):
			_h.frame()
	assert_int(counts.size()).is_equal(6)                                            # 여섯 가지가 모두 나왔다
	print("ES_T06 actions=%s ignored_logs=%d" % [str(counts), ignored[0]])
	assert_int(ignored[0]).is_greater(0)                                             # 허용 안 된 전이 = 무시 + 로그(오류 아님)
	if game.has_overlay(GameState.Overlay.PAUSED):
		game.set_overlay(GameState.Overlay.PAUSED, false)
	bar.stop_pressed.emit(&"stop")
	for f: int in range(200):                                                        # 결과 연출·남은 표현 가라앉힘
		_h.frame()
	var settled: Array[ExecutionController.State] = [ExecutionController.State.IDLE, ExecutionController.State.STOPPED,
			ExecutionController.State.SUCCEEDED, ExecutionController.State.FAILED, ExecutionController.State.EXPLORED]
	assert_bool(settled.has(c.get_state())).override_failure_message("stuck in %s" % ExecutionController.State.keys()[c.get_state()]).is_true()
	assert_int(_h.presenter().get_active_count()).is_equal(0)
	var snap: BoardSnapshot = _h.session.get_world().snapshot()
	assert_vector(_h.actor_cell()).is_equal(EntityView.cell_of(snap.actor["cell"]))   # 보드 = 시뮬레이션
	assert_str(_h.actor_facing()).is_equal(String(snap.actor["facing"]))
	assert_bool(_h.screen.editor.is_locked()).is_false()
	# 깨끗한 실행 = 기준과 같은 결과(연타가 상태를 꼬아 놓지 않았다)
	bar.reset_pressed.emit()
	bar.run_pressed.emit(&"run")
	assert_int(_h.run_to_end()).is_greater_equal(0)
	assert_int(c.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_dict(S.signature(c.get_last_report())).is_equal(S.signature(ref))


## @test-id ES-T07
## 실행 중 블록 끌기(실제 GUI 입력 — 팔레트 타일을 프로그램 영역으로) → 거부 + "멈추고 고쳐 볼까?"(core.editor.drop.edit_locked) 말풍선
## + [멈추기], 프로그램 불변. 탭 넣기도 같다. [멈추기] = stop()
func test_edit_locked_while_running() -> void:
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_SOLUTION)).is_not_null()
	_h.services.settings.set_value(&"gameplay", &"execution_speed", 0.5)              # 실제 프레임 동안 실행이 계속되게(느리게)
	var ed: BlockEditor = _h.mount_screen().editor
	await _frames(4)
	var before: Dictionary = _h.session.get_program().to_dict()
	_h.screen.control_bar.run_button.pressed.emit()
	await _frames(2)
	var c: ExecutionController = _h.controller()
	assert_bool(c.is_editing_locked()).override_failure_message("not running: %s" % ExecutionController.State.keys()[c.get_state()]).is_true()
	assert_bool(ed.is_locked()).is_true()
	# 끌기: 팔레트 "점프" → 프로그램 영역
	var tile: Control = ed.palette_tile(&"jump")
	assert_object(tile).is_not_null()
	await _drag(tile.get_global_rect().get_center(), ed.program_area.get_global_rect().get_center())
	assert_bool(c.is_editing_locked()).is_true()
	assert_dict(_h.session.get_program().to_dict()).is_equal(before)
	assert_str(ed.last_notice_key()).is_equal("core.editor.drop.edit_locked")
	assert_bool(ed.is_dragging()).is_false()                                         # 떠 있는 블록 없음
	# 탭 넣기
	await _click(ed.palette_tile(&"turn_left").get_global_rect().get_center())
	assert_dict(_h.session.get_program().to_dict()).is_equal(before)
	assert_str(ed.last_notice_key()).is_equal("core.editor.drop.edit_locked")
	# 말풍선 [멈추기] = stop()
	var stop_button: Button = ed.find_child("BubbleAction", true, false) as Button
	assert_bool(stop_button.is_visible_in_tree()).is_true()
	stop_button.pressed.emit()
	assert_int(c.get_state()).is_equal(ExecutionController.State.STOPPED)
	assert_bool(ed.is_locked()).is_false()


## @test-id ES-T08
## 실행 중 속도 0.5 → 3.0(설정 — PuzzleStage가 controller.set_speed) → 지금 걷는 표현은 0.5 그대로 끝나고 다음 표현부터 3.0(LIM-T5), 결과 같음
func test_speed_change_during_run() -> void:
	_h = H.new(self, true)
	assert_object(_h.enter_flow(&"engine_lab.s01", S.S01_SOLUTION)).is_not_null()
	_h.services.settings.set_value(&"gameplay", &"execution_speed", 0.5)
	_h.mount_screen()
	var ref: RunReport = _reference(_h)
	var c: ExecutionController = _h.controller()
	var p: BoardPresenter = _h.presenter()
	var speeds: Array[float] = []
	var started_frame: Array[int] = []
	var done_frame: Array[int] = []
	var frame_no: Array[int] = [0]
	p.command_started.connect(func(_e: Array[SimulationEvent], _g: int, _seq: int) -> void:
		speeds.append(p.get_speed())
		started_frame.append(frame_no[0]))
	_h.stage_node.get_adapter().presentation_completed.connect(func(_g: int, _seq: int) -> void: done_frame.append(frame_no[0]))
	_h.screen.control_bar.run_button.pressed.emit()
	for i: int in range(4):
		frame_no[0] += 1
		_h.frame()
	assert_array(speeds).is_equal([0.5])                                             # 첫 걸음 도중
	_h.services.settings.set_value(&"gameplay", &"execution_speed", 3.0)              # 설정·속도 → 바로 set_speed(다음 트윈부터)
	assert_float(p.get_speed()).is_equal(3.0)
	for i: int in range(4000):
		if c.get_state() == ExecutionController.State.SUCCEEDED or c.get_state() == ExecutionController.State.FAILED:
			break
		frame_no[0] += 1
		_h.frame()
	assert_int(c.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_float(speeds[0]).is_equal(0.5)
	for k: int in range(1, speeds.size()):
		assert_float(speeds[k]).override_failure_message("command %d" % k).is_equal(3.0)
	# 첫 걸음(1칸 0.45 s ÷ 0.5배속 = 0.9 s ≈ 27 프레임)은 도중에 빨라지지 않았다 · 둘째(점프)는 3배속
	var first: int = done_frame[0] - started_frame[0]
	var second: int = done_frame[1] - started_frame[1]
	assert_int(first).override_failure_message("first walk took %d frames" % first).is_greater_equal(25)
	assert_int(second * 3).override_failure_message("second took %d frames vs first %d" % [second, first]).is_less(first)
	assert_dict(S.signature(c.get_last_report())).is_equal(S.signature(ref))


## @test-id ES-T09
## 명령 없는 repeat_forever(변수만 바꿈) — 실행 중 프레임마다 VM 보이는 단계 ≤ frame_step_budget(200), 그 사이 누른 [멈춤]은 그 프레임에 처리
## (입력 지연 1프레임 이내 — 한 프레임의 일이 예산으로 묶여 화면이 돈다), 멈추지 않으면 step_limit로 끝남, 크래시·오류 0(REQ-PROC-135)
func test_endless_program_keeps_ui_responsive() -> void:
	_h = H.new(self)
	var palette: Dictionary = {"blocks": ["move_forward", "turn_left", "turn_right", "repeat_forever", "variable_change", "value_number"],
			"max_variables": 2}
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . . G"]), [{"type": "reach"}], {"palette": palette})
	var prog: Dictionary = P.main([P.forever([P.change_var("v1", 1)])], [], [{"variable_id": "v1", "label": "칸", "initial": 0}])
	assert_object(_h.session_for(st, prog)).is_not_null()
	_h.mount_screen()
	var c: ExecutionController = _h.controller()
	var budget: int = _h.session.get_limits().frame_step_budget
	var entered: Array[int] = [0]
	c.node_entered.connect(func(_id: String, _g: int) -> void: entered[0] += 1)
	var bar: ControlBar = _h.screen.control_bar
	bar.run_button.pressed.emit()
	assert_int(c.get_state()).is_equal(ExecutionController.State.RUNNING)
	var per_frame_max: int = 0
	var tick_us: Array[int] = []
	for i: int in range(10):
		var e0: int = entered[0]
		var t0: int = Time.get_ticks_usec()
		_h.frame()
		tick_us.append(Time.get_ticks_usec() - t0)
		per_frame_max = maxi(per_frame_max, entered[0] - e0)
	assert_int(per_frame_max).is_greater(0)
	assert_int(per_frame_max).override_failure_message("visible steps in one frame %d > budget %d" % [per_frame_max, budget]).is_less_equal(budget)
	tick_us.sort()
	# 프레임 tick 벽시계는 기록 전용(판정 아님 — 기기·부하에 따라 흔들린다: 조용한 M4 4.2 ms, 부하 걸린 CI 27 ms 실측). 판정은 예산(단계 수)과
	# 같은 프레임 [멈춤] 처리 — 시간 측정은 P3-M(BENCH-07·실제 퍼즐 frame_step_budget 비용, Q-G2)
	print("ES_T09 tick_us median=%d max=%d budget=%d (record only)" % [tick_us[tick_us.size() / 2], tick_us[-1], budget])
	# 실행 중 [멈춤] — 같은 프레임 안에서 처리
	assert_bool(bar.stop_button.disabled).is_false()
	bar.stop_button.pressed.emit()
	assert_int(c.get_state()).is_equal(ExecutionController.State.STOPPED)
	assert_int(bar.get_ui_state()).is_equal(ControlBar.UiState.STOPPED)
	# 멈추지 않으면 step_limit(max_steps 10,000) — 프레임 수 × 예산 ≥ 단계
	bar.run_pressed.emit(&"restart")
	var frames: int = _h.run_to_end()
	assert_int(frames).is_greater(0)
	var report: RunReport = c.get_last_report()
	assert_str(String(report.failure.code)).is_equal("step_limit")
	assert_int(frames * budget).override_failure_message("%d steps in %d frames" % [report.steps_executed, frames]).is_greater_equal(report.steps_executed)
	assert_int(c.get_state()).is_equal(ExecutionController.State.FAILED)
	assert_bool(_h.screen.board_frame.get_overlay().failure_panel.visible).is_true()  # "왜 안 되는지"가 보인다


## @test-id ES-T10
## R3 AR3-003 재현 — **원형**(P4-G 단계 3, PHASE4_PLAN 부록 B-1): 실제 W1. 퍼즐 실행 중(걷기 표현 도중 · 한 단계 멈춤) Esc → 일시정지 메뉴 →
## 「섬으로」(→ 실제 허브) / 「메인 메뉴」 + **허브 일시정지** → 「월드맵」(→ 실제 월드맵) / 「메인 메뉴」(WF-10: 퍼즐 일시정지의 떠나는 항목 =
## 섬으로, 허브 일시정지 = 월드맵 — 메모 N-G06) → ① transition_finished 도착(벽시계 상한 안 — 로딩 화면 영구 정지 0) ② paused == false
## ③ 호출 순서 = 오버레이 닫힘 → (퍼즐) stop → close → 트리 일시정지 해제 → SceneManager.request(T14 순서, QD-11) ④ (퍼즐) CLOSED·stop 보고서 1개
## ⑤ 떠난 화면(퍼즐 화면·PuzzleStage / 허브) 노드 잔존 0·고아 0·BokoLog ERROR 0
func test_pause_menu_leave_completes_transition() -> void:
	# [이름, 어디서, 퍼즐 실행 상태, 누를 단추, 도착 Route]
	var rows: Array = [["puzzle to_hub", "puzzle", "walking", "ToHub", Route.Kind.HUB],
			["puzzle to_hub (step paused)", "puzzle", "step_paused", "ToHub", Route.Kind.HUB],
			["puzzle to_main", "puzzle", "walking", "ToMain", Route.Kind.MAIN_MENU],
			["hub world_map", "hub", "", "WorldMap", Route.Kind.WORLD_MAP],
			["hub to_main", "hub", "", "ToMain", Route.Kind.MAIN_MENU]]
	for row: Array in rows:
		var p: P4Shell = null
		var c: ExecutionController = null
		var leaving: Array[Node] = []
		var reports: Array[String] = []
		if String(row[1]) == "puzzle":
			p = await _w1_puzzle()
			p.set_speed(1.0)
			c = p.controller()
			p.session().run_finished.connect(func(r: RunReport) -> void: reports.append(String(r.ended_by)))
			if String(row[2]) == "walking":
				p.press_run()
				assert_bool(await p.wait_walking()).is_true()
			else:
				p.press_step()                                                        # 한 단계 → 표현 뒤 PAUSED{user}
				assert_bool(await p.wait_until(func() -> bool: return c.get_state() == ExecutionController.State.PAUSED)).is_true()
			leaving.append(p.stage())
			leaving.append(p.screen)
		else:
			_p = P4Shell.new()
			p = _p
			await p.open(self)
			# (P4-I1 — Queen D-084 묶음 B) 허브 첫 진입이면 오프닝 컷신이 맨 위 덮개로 뜨고 Esc = 건너뛰기(WF-01 §3 — 제품이 맞다). 이 행은 허브
			# 일시정지의 떠나기를 보는 것이라 이 섬에 이미 들어와 오프닝을 본 아이로 준비한다(허브가 첫 진입 때 남기는 같은 기록 — mark_world_entered)
			assert_bool(p.services().progression.mark_world_entered(P4Shell.W1)).is_true()
			assert_bool(await p.enter_world(P4Shell.W1)).override_failure_message(str(p.transitions)).is_true()
			leaving.append(p.hub())
		var orphans_before: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		var order: Array[String] = []
		var probe := PauseProbe.new()
		probe.order = order
		add_child(probe)
		var menu: Control = await p.open_pause()
		assert_object(menu).override_failure_message("%s: no pause menu" % row[0]).is_not_null()
		assert_bool(get_tree().paused).is_true()
		var button: Button = menu.find_child(String(row[3]), true, false) as Button
		assert_object(button).override_failure_message("%s: pause menu lacks %s" % [row[0], row[3]]).is_not_null()
		var finished: Array[Route] = []
		p.sh.scenes().transition_finished.connect(func(r: Route, _g: int) -> void: finished.append(r))
		p.sh.scenes().transition_started.connect(func(_r: Route, _g: int) -> void: order.append("request"))
		p.sh.ui().screen_changed.connect(func(top: StringName) -> void:
			if top != &"pause" and not order.has("overlay_closed"):
				order.append("overlay_closed"))
		if c != null:
			c.state_changed.connect(func(st: ExecutionController.State) -> void:
				if st == ExecutionController.State.STOPPED:
					order.append("stop")
				elif st == ExecutionController.State.CLOSED:
					order.append("close"))
		button.pressed.emit()
		assert_bool(await p.wait_until(func() -> bool: return not finished.is_empty(), 10000)).override_failure_message(
				"%s: transition never finished (loading screen stuck)" % row[0]).is_true()          # ①
		await p.idle(3)
		assert_int(finished[0].kind).override_failure_message(str(row[0])).is_equal(int(row[4]))
		assert_bool(get_tree().paused).is_false()                                     # ②
		var want: Array = ["overlay_closed", "stop", "close", "tree_unpaused", "request"] if c != null \
				else ["overlay_closed", "tree_unpaused", "request"]
		assert_array(order).override_failure_message("%s: %s" % [row[0], str(order)]).is_equal(want)   # ③ T14 순서(QD-11)
		if c != null:
			assert_int(c.get_state()).is_equal(ExecutionController.State.CLOSED)     # ④
			assert_array(reports).is_equal(["stopped"])
		for n: Node in leaving:                                                       # ⑤
			assert_bool(is_instance_valid(n)).override_failure_message("%s: %s still alive" % [row[0], n]).is_false()
		probe.free()
		await p.sh.frames(2)
		assert_int(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))).override_failure_message(
				"%s: orphan nodes" % row[0]).is_less_equal(orphans_before)
		p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
		var errs: Array[Dictionary] = p.sh.mem_log.unconsumed_errors()
		await p.close()
		_p = null
		assert_array(errs).override_failure_message("%s: %s" % [row[0], errs]).is_empty()


## @test-id ES-T13
## 목표 도달 → ENDING 진입 직후(결과 연출 첫 프레임 — 연출 완료 전): save_now(&"stage_success") 쓰기 1회가 이미 끝나 있고, 저장 문서(저장소에
## 쓴 텍스트)에 별·코인·XP·미션 진행이 반영, stage_evaluated 1회 — CE EC-END1(run_concluded → 평가·저장 → 연출). 실제 W1 s01 · InMemorySaveStorage
func test_success_saved_before_outcome_presentation() -> void:
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	var p: P4Shell = await _w1_puzzle({"clock": clock, "save_storage": storage})
	var written: Array[StringName] = []
	p.services().save.written.connect(func(reason: StringName) -> void: written.append(reason))
	var evaluated: Array[StageResult] = []
	var grants: Array[RewardGrant] = []
	p.services().stage_manager.stage_evaluated.connect(func(r: StageResult, g: RewardGrant) -> void:
		evaluated.append(r)
		grants.append(g))
	var finished: Array[int] = [0]
	p.session().run_finished.connect(func(_r: RunReport) -> void: finished[0] += 1)
	var ended: Array[bool] = [false]
	p.on_ending(func() -> void: ended[0] = true)
	p.press_run()
	assert_bool(await p.wait_until(func() -> bool: return ended[0])).override_failure_message("no ENDING (%s)" % p.state_name()).is_true()
	# 결과 연출 첫 프레임: 아직 ENDING, 연출 완료(run_finished) 전
	assert_int(p.controller().get_state()).is_equal(ExecutionController.State.ENDING)
	assert_int(finished[0]).is_equal(0)
	assert_int(written.count(&"stage_success")).is_equal(1)
	assert_int(evaluated.size()).is_equal(1)
	assert_bool(evaluated[0].success).is_true()
	assert_int(p.game().get_state()).is_equal(GameState.Flow.RESULT)               # T8 — 평가 즉시
	var doc: Variant = JSON.parse_string(storage.get_text(SaveManager.DOC))
	assert_bool(typeof(doc) == TYPE_DICTIONARY).is_true()
	var st: Dictionary = (doc as Dictionary)["progress"]["stages"].get(String(P4Shell.W1_S01), {})
	assert_bool(bool(st.get("completed", false))).is_true()
	assert_int(int(st.get("best_stars", 0))).is_equal(3)
	# (P6-PR — DATA_MODEL §11.1 규칙 11 · PS-5) 실행 시작 업적 core.ach_first_run(평가 사슬 밖)의 코인도 같은 문서에
	var run_start_coins: int = 0
	if ((doc as Dictionary)["achievements"] as Dictionary).has("core.ach_first_run"):
		run_start_coins = int(p.services().progression.get_achievement(&"core.ach_first_run").reward.get("coins", 0))
	assert_int(int((doc as Dictionary)["wallet"]["coins"])).is_equal(grants[0].coins + run_start_coins)
	assert_int(int((doc as Dictionary)["xp_total"])).is_equal(grants[0].xp)
	var mission: String = String(p.services().worlds.get_stage(P4Shell.W1_S01).mission_id)
	var m: Dictionary = (doc as Dictionary)["progress"]["missions"].get(mission, {})
	assert_str(String(m.get("state", ""))).override_failure_message(str(doc["progress"]["missions"])).is_not_empty()
	# 연출이 끝나도 쓰기·평가는 그대로 한 번
	assert_bool(await p.wait_end()).is_true()
	assert_int(p.controller().get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_int(finished[0]).is_equal(1)
	assert_int(written.count(&"stage_success")).is_equal(1)
	assert_int(evaluated.size()).is_equal(1)
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## @test-id ES-T14
## 성공 연출(ENDING) 중 ① Esc → 일시정지 메뉴 → 「섬으로」 ② 상단 ☰(일시정지) 단추 → 「메인 메뉴」 ③ Stop·Reset·Restart 연타(고정 시드 20회) →
## 같은 저장 루트로 다시 조립한 서비스에서 그 스테이지 성공 기록·별·보상 **1회**(평가 사슬이 준 RewardGrant 그대로), 초안 보존, 결과 화면 상태 일관
## (떠난 화면에 보상 모달 없음 · 연타에는 보상 모달 하나 · run_finished 1회 · 갇힘 없음 — EC-END2). R3 AR3-004 재현. FileSaveStorage(user://test/es_t14/<사례>/)
func test_leave_during_ending_keeps_success() -> void:
	for case_name: String in ["esc_to_hub", "pause_button_to_main", "mash"]:
		var root: String = ES_T14_ROOT + case_name + "/"
		SubprocessRunner.fresh_dir("test/es_t14/" + case_name)
		var clock := FakeClock.new()
		var platform := FakePlatform.new()
		var p: P4Shell = await _w1_puzzle({"config": TestServices.default_config(root), "clock": clock, "platform": platform,
				"save_storage": FileSaveStorage.new(root, clock.sleep_ms)})
		var sid: StringName = P4Shell.W1_S01
		var grants: Array[RewardGrant] = []
		p.services().stage_manager.stage_evaluated.connect(func(r: StageResult, g: RewardGrant) -> void:
			if r != null and r.success:
				grants.append(g))
		var finished: Array[int] = [0]
		p.session().run_finished.connect(func(_r: RunReport) -> void: finished[0] += 1)
		var ended: Array[bool] = [false]
		p.on_ending(func() -> void: ended[0] = true)
		var draft: Dictionary = p.session().get_program().to_dict()
		p.press_run()
		assert_bool(await p.wait_until(func() -> bool: return ended[0])).override_failure_message("%s: no ENDING" % case_name).is_true()
		assert_int(p.controller().get_state()).is_equal(ExecutionController.State.ENDING)
		assert_int(grants.size()).is_equal(1)
		var c: ExecutionController = p.controller()
		match case_name:
			"esc_to_hub":
				var menu: Control = await p.open_pause()
				assert_object(menu).is_not_null()
				(menu.find_child("ToHub", true, false) as Button).pressed.emit()
				await p.idle(3)
				assert_int(p.flow()).is_equal(GameState.Flow.HUB)
			"pause_button_to_main":
				p.screen.top_bar.pause_button.pressed.emit()
				await p.sh.frames(2)
				var menu2: Control = p.pause_menu()
				assert_object(menu2).is_not_null()
				(menu2.find_child("ToMain", true, false) as Button).pressed.emit()
				await p.idle(3)
				assert_int(p.flow()).is_equal(GameState.Flow.MAIN_MENU)
			"mash":
				var rng := RandomNumberGenerator.new()
				rng.seed = 20261208
				var bar: ControlBar = p.screen.control_bar
				for i: int in range(20):
					match rng.randi_range(0, 2):
						0:
							bar.stop_pressed.emit(&"stop")
						1:
							bar.reset_pressed.emit()
						_:
							bar.run_pressed.emit(&"restart")
					for f: int in range(rng.randi_range(0, 2)):
						await get_tree().process_frame
				bar.stop_pressed.emit(&"stop")
				await p.sh.frames(3)
				var settled: Array[ExecutionController.State] = [ExecutionController.State.IDLE, ExecutionController.State.STOPPED,
						ExecutionController.State.SUCCEEDED, ExecutionController.State.FAILED]
				assert_bool(settled.has(c.get_state())).override_failure_message("stuck in %s" % ExecutionController.State.keys()[c.get_state()]).is_true()
				assert_array([GameState.Flow.RESULT, GameState.Flow.PUZZLE]).contains([p.flow()])
				p.game().request_quit()                                                # T16 — 초안·진행 flush
				assert_array(platform.quit_calls).is_equal([0])
		assert_int(grants.size()).override_failure_message("%s: evaluated again" % case_name).is_equal(1)
		# (P8-L BUG-0129) 연타는 떠나는 것이 아니다 — 처음 자리로 · 다시 실행을 눌러도 그 성공의 보상이 **하나** 뜬다. 떠난 화면에는 여전히 없음
		assert_int(p.sh.ui().get_stack_ids().count("reward")).override_failure_message("%s: reward modals %s" % [case_name, p.sh.ui().get_stack_ids()]) \
				.is_equal(1 if case_name == "mash" else 0)
		if case_name != "mash":
			assert_int(finished[0]).override_failure_message("%s: run_finished" % case_name).is_equal(1)
			assert_bool(is_instance_valid(c)).is_true()
			assert_int(c.get_state()).is_equal(ExecutionController.State.CLOSED)
		var grant: RewardGrant = grants[0]
		p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")
		p.sh.mem_log.consume(BokoLog.Level.DEBUG, &"exec")
		var errs: Array[Dictionary] = p.sh.mem_log.unconsumed_errors()
		await p.close()
		_p = null
		assert_array(errs).override_failure_message("%s: %s" % [case_name, errs]).is_empty()
		# 같은 루트로 다시 조립 → 성공·별·보상 1회·초안
		var s: AppServices = TestServices.build({"config": TestServices.default_config(root), "clock": FakeClock.new(),
				"save_storage": FileSaveStorage.new(root, clock.sleep_ms), "module_sources": [ResModuleSource.new(P4Shell.W1_ROOT)],
				"real_catalogs": true})
		s.localization.load_core_catalogs()
		s.modules.discover_all()
		var loaded: SaveLoadResult = s.save.load_or_create()
		assert_str(String(loaded.status)).is_equal("loaded")
		var view: ProgressView = s.save.get_progress_view()
		assert_bool(view.is_stage_completed(sid)).override_failure_message(case_name).is_true()
		assert_int(view.get_stage_best_stars(sid)).is_equal(3)
		var run_start_coins: int = int(s.progression.get_achievement(&"core.ach_first_run").reward.get("coins", 0)) \
				if view.has_achievement(&"core.ach_first_run") else 0                    # (P6-PR — 규칙 11) 실행 시작 업적
		assert_int(view.get_coins()).override_failure_message("%s: coins" % case_name).is_equal(grant.coins + run_start_coins)
		assert_int(view.get_xp_total()).override_failure_message("%s: xp" % case_name).is_equal(grant.xp)
		assert_dict(s.save.get_draft(sid)).override_failure_message("%s: draft" % case_name).is_equal(draft)
		s.dispose()
		if s.translation is GodotTranslationAdapter:
			(s.translation as GodotTranslationAdapter).clear()
		TranslationServer.set_locale("ko")


## @test-id ES-T11
## 걷기 표현 도중 일시정지 메뉴를 10 s 열어 둠(실제 트리 프레임 + FakeClock 10.2 s — 표현 감시 문턱 8 s보다 길게) → 닫기 →
## presentation_timeout 0 · sync_to 0(순간 이동 없음) · 같은 명령 결과·끝 스냅숏 · 시간 한도 누적에 10 s 없음 · PAUSED{menu}에 갇히지 않음(EC-W2)
func test_long_pause_during_presentation_no_timeout() -> void:
	var s: S = await _shell()
	s.set_speed(1.0)
	var clock: FakeClock = s.services().clock as FakeClock
	var ref: RunReport = s.reference_run()
	var c: ExecutionController = s.controller()
	var p: BoardPresenter = s.presenter()
	s.press_run()
	assert_bool(await s.wait_walking()).is_true()
	var syncs: int = p.sync_calls
	assert_bool(s.sh.input().trigger(&"ui_back")).is_true()
	await s.sh.frames(2)
	assert_bool(get_tree().paused).is_true()
	var pos: Vector3 = p.get_actor_view().position
	for i: int in range(300):                                                        # 10.2 s(씬 러너 프레임 + 시계)
		clock.advance(34)
		await get_tree().process_frame
	assert_vector(p.get_actor_view().position).is_equal(pos)
	(_pause_menu().find_child("Resume", true, false) as Button).pressed.emit()
	assert_bool(await s.wait_end()).override_failure_message("stuck in %s after closing the menu" % s.state_name()).is_true()
	assert_int(c.get_state()).is_equal(ExecutionController.State.SUCCEEDED)
	assert_int(s.sh.mem_log.consume(BokoLog.Level.WARN, &"exec", &"presentation_timeout")).is_equal(0)
	assert_int(p.sync_calls).override_failure_message("Boko teleported (sync_to) after the pause").is_equal(syncs)
	assert_dict(S.signature(c.get_last_report())).is_equal(S.signature(ref))
	# 시계는 일시정지 동안에만 흘렀다(실행 프레임은 FakeClock 정지) → 시간 한도 누적 = 0이어야 한다. 일시정지 시간을 세면 10 s, 다시 잡기(anchor)를
	# 빠뜨려도 첫 tick의 프레임 상한(LIM-T2 250 ms)만큼 남는다 — 둘 다 잡는다
	assert_float(c.get_normalized_run_ms()).override_failure_message("the 10 s pause was (partly) counted: %.0f ms" % c.get_normalized_run_ms()).is_less(1.0)


# ================================================================================================ 도우미

## 트리 일시정지가 실제로 풀린 순간(PAUSABLE 노드의 NOTIFICATION_UNPAUSED — Main의 쓰기와 같은 호출 안)
class PauseProbe extends Node:
	var order: Array[String] = []

	func _init() -> void:
		process_mode = Node.PROCESS_MODE_PAUSABLE

	func _notification(what: int) -> void:
		if what == NOTIFICATION_UNPAUSED and not order.has("tree_unpaused"):
			order.append("tree_unpaused")


## 같은 스테이지·편집 원본을 화면 없이(HeadlessRunner) — "같은 결과"의 기준
static func _reference(h: H) -> RunReport:
	return HeadlessRunner.new(h.services.blocks, h.services.mechanics).run(h.session.stage, h.session.get_program().duplicate_deep(),
			h.session.get_limits())


func _frames(n: int) -> void:
	for i: int in range(n):
		await get_tree().process_frame


func _push(ev: InputEvent) -> void:
	get_viewport().push_input(ev, true)


func _mouse(at: Vector2, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	ev.position = at
	ev.global_position = at
	_push(ev)


func _drag(from: Vector2, to: Vector2) -> void:
	_mouse(from, true)
	await _frames(1)
	for i: int in range(1, 11):
		var ev := InputEventMouseMotion.new()
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT
		ev.position = from.lerp(to, float(i) / 10.0)
		ev.global_position = ev.position
		_push(ev)
		await _frames(1)
	_mouse(to, false)
	await _frames(3)


func _click(at: Vector2) -> void:
	_mouse(at, true)
	await _frames(1)
	_mouse(at, false)
	await _frames(3)
