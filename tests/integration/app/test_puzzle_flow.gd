extends GdUnitTestSuite
## P3 퍼즐 진입·일시정지 흐름(P3-G 단계 3) — 계획 ID 없음(ES-T·UX-A는 P3-H·V).
## ① T7 시험 씬 출발(ARCHITECTURE §5.14.2 — Queen D-056 C-4) ② 시험 씬 「견본 퍼즐」 ③ 일시정지 메뉴 「다시 실행」「처음 자리로」(WF-10)
## ④ 실제 셸의 PUZZLE 경로(SceneManager §7.4 S3·S5 — coding_editor 화면의 3D 호스트 안 PuzzleStage).
## ①~③ 흐름 = 제품 GameManager·StageManager·StageSession, SceneManager 자리에서 GameManager.on_route_finished를 부르는 대역(공개 API —
## tests/integration/save/flow_support.gd와 같은 방식). ④ = 실제 셸(ShellFixture — main.tscn + App.boot).
## 견본 모듈 = tests/fixtures/modules/p3_engine/engine_lab.

const Shell := preload("res://tests/integration/app/shell_fixture.gd")
const P := preload("res://tests/support/program_builder.gd")
const FIXTURE_ROOT: String = "res://tests/fixtures/modules/p3_engine"
const TEST_SCENE: String = "res://presentation/app/debug/test_scene.tscn"
const PAUSE_MENU: String = "res://presentation/menus/pause/pause_menu.tscn"

var _s: AppServices = null
var _log: MemoryLogSink = null
var _routes: Array[Route] = []
var _shell: Shell = null   # ④ 실제 셸


func after_test() -> void:
	if _s != null:
		_s.stage_manager.close_stage(&"leave")
		assert_array(_log.unconsumed_errors()).is_empty()
		_s.dispose()
		if _s.translation is GodotTranslationAdapter:
			(_s.translation as GodotTranslationAdapter).clear()
		TranslationServer.set_locale("ko")
		_s = null
	if _shell != null:
		await _shell.close()
		_shell = null


## 서비스(제품 조립) + SceneManager 대역(요청된 Route를 곧바로 "전환 끝"으로)
func _services(with_modules: bool = true) -> AppServices:
	_log = MemoryLogSink.new()
	var o: Dictionary = {"real_catalogs": true, "real_assets": true, "log": _log}
	if with_modules:
		o["module_sources"] = [ResModuleSource.new(FIXTURE_ROOT)]
	_s = TestServices.build(o)
	_s.localization.load_core_catalogs()
	_s.settings.load_or_default()
	_s.modules.discover_all()
	_s.save.load_or_create()
	_s.game.route_requested.connect(_on_route_requested)
	return _s


func _on_route_requested(route: Route) -> void:
	_routes.append(route)
	_s.game.on_route_finished(route)


func _to_test_scene() -> void:
	_s.game.start()
	assert_bool(_s.game.open_test_scene(TEST_SCENE).ok).is_true()
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)


func test_enter_stage_from_test_scene_t7() -> void:
	_services()
	_s.game.start()
	# 메인 메뉴에서 바로(시험 씬 아님) = 전이표 밖
	assert_bool(_s.game.enter_stage(&"engine_lab.s01").has_error_code(&"bad_transition")).is_true()
	assert_bool(_s.game.open_test_scene(TEST_SCENE).ok).is_true()
	var r: Result = _s.game.enter_stage(&"engine_lab.s01")                          # T7 시험 씬 출발(C-4 — test 프로필)
	assert_bool(r.ok).is_true()
	var route: Route = r.value
	assert_int(route.kind).is_equal(Route.Kind.PUZZLE)
	assert_str(String(route.transition)).is_equal("tile_flip")
	assert_object(route.session).is_same(_s.stage_manager.get_session())
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	assert_str(String(_s.game.get_current_world_id())).is_equal("engine_lab")
	assert_str(String(_s.save.get_progress_view().get_last_location().get("stage_id", ""))).is_equal("engine_lab.s01")   # GM-5
	# 퍼즐에서 enter_stage 다시 = 전이표 밖(T7 출발 아님)
	assert_bool(_s.game.enter_stage(&"engine_lab.s02").has_error_code(&"bad_transition")).is_true()
	assert_int(_log.consume(BokoLog.Level.WARN, &"scene")).is_greater_equal(2)


func test_sample_puzzle_button() -> void:
	_services()
	_to_test_scene()
	var scene: Node = (load(TEST_SCENE) as PackedScene).instantiate()
	scene.call(&"setup", _s, {})
	add_child(scene)
	assert_str(String(scene.call(&"sample_stage_id"))).is_equal("engine_lab.s01")   # 첫 월드의 첫 열린 스테이지
	var button: Button = scene.find_child("OpenSample", true, false) as Button
	assert_object(button).is_not_null()
	assert_bool(button.disabled).is_false()
	button.pressed.emit()                                                           # 「견본 퍼즐」 → T7
	assert_int(_s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	assert_str(String(_routes[-1].stage_id)).is_equal("engine_lab.s01")
	scene.queue_free()


func test_sample_puzzle_button_disabled_without_stages() -> void:
	_services(false)
	_to_test_scene()
	var scene: Node = (load(TEST_SCENE) as PackedScene).instantiate()
	scene.call(&"setup", _s, {})
	add_child(scene)
	assert_str(String(scene.call(&"sample_stage_id"))).is_equal("")
	assert_bool((scene.find_child("OpenSample", true, false) as Button).disabled).is_true()
	assert_bool((scene.call(&"open_sample") as Result).has_error_code(&"stage_unknown")).is_true()
	scene.queue_free()


func _pause_menu() -> Control:
	var menu: Control = (load(PAUSE_MENU) as PackedScene).instantiate() as Control
	menu.call(&"setup", _s, {})
	add_child(menu)
	return menu


func test_pause_menu_restart_and_reset_in_puzzle() -> void:
	_services()
	_to_test_scene()
	assert_bool(_s.game.enter_stage(&"engine_lab.s01").ok).is_true()
	var session: StageSession = _s.stage_manager.get_session()
	var c: ExecutionController = session.bind_presenter(InstantPresenter.new())
	var at := SlotAddress.new()
	at.slot = &"main"
	at.index = 0
	assert_bool(session.get_program().apply(EditOp.insert_node(P.move(3), at)).ok).is_true()
	session.prepare()
	c.run()
	for i: int in range(20):
		c.tick(0.016)
	assert_int(c.get_state()).is_equal(ExecutionController.State.FAILED)            # 높은 칸에 막혀 목표 미달
	var started: Array[String] = []
	session.run_started.connect(func(_g: int, by: StringName) -> void: started.append(String(by)))
	# 「⟳ 다시 실행」: 메뉴를 닫고(PAUSED 해제) prepare → restart(started_by = restart)
	assert_bool(_s.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	var menu: Control = _pause_menu()
	var restart: Button = menu.find_child("Restart", true, false) as Button
	var reset: Button = menu.find_child("Reset", true, false) as Button
	assert_object(restart).is_not_null()
	assert_object(reset).is_not_null()
	assert_bool(restart.disabled).is_false()
	assert_str(restart.text).is_equal("core.ui.restart")                            # 키는 P3-V 카탈로그(puzzle.json — QD-8)
	assert_str(reset.text).is_equal("core.ui.reset")
	restart.pressed.emit()
	assert_bool(_s.game.has_overlay(GameState.Overlay.PAUSED)).is_false()
	assert_array(started).is_equal(["restart"])
	for i: int in range(20):
		c.tick(0.016)
	assert_int(c.get_state()).is_equal(ExecutionController.State.FAILED)
	# 「↺ 처음 자리로」: reset() 후 닫기(실행 안 함, 블록 그대로)
	var before: Dictionary = session.get_program().to_dict()
	assert_bool(_s.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	reset.pressed.emit()
	assert_bool(_s.game.has_overlay(GameState.Overlay.PAUSED)).is_false()
	assert_int(c.get_state()).is_equal(ExecutionController.State.IDLE)
	assert_vector(Vector2i(session.get_world().snapshot().actor["cell"])).is_equal(Vector2i(0, 0))
	assert_dict(session.get_program().to_dict()).is_equal(before)
	assert_array(started).is_equal(["restart"])
	menu.queue_free()


func test_pause_menu_restart_disabled_for_empty_program_and_hidden_outside_puzzle() -> void:
	_services()
	_to_test_scene()
	assert_bool(_s.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()     # 시험 씬 일시정지(T14)
	var outside: Control = _pause_menu()
	assert_object(outside.find_child("RunRow", true, false)).is_null()              # 퍼즐 밖 = 없음(WF-10 "(퍼즐)")
	outside.queue_free()
	assert_bool(_s.game.set_overlay(GameState.Overlay.PAUSED, false).ok).is_true()
	assert_bool(_s.game.enter_stage(&"engine_lab.s01").ok).is_true()
	_s.stage_manager.get_session().bind_presenter(InstantPresenter.new())
	assert_bool(_s.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	var menu: Control = _pause_menu()
	assert_bool((menu.find_child("Restart", true, false) as Button).disabled).is_true()   # 빈 프로그램
	assert_bool((menu.find_child("Reset", true, false) as Button).disabled).is_false()
	menu.queue_free()


## ④ 실제 셸: 시험 씬 → 「견본 퍼즐」 → SceneManager PUZZLE(S3 puzzle_stage.tscn → S5 coding_editor 화면 + 3D 호스트 안 PuzzleStage).
## 화면의 3D 호스트(CodingEditorScreen.get_3d_host — P3-V 단계 3)가 아직 없으면 S6 `puzzle_host_missing` → T18(세션 닫고 이전 흐름 화면)이
## 계약이다 — 지금 화면 구현으로 어느 쪽인지 먼저 정하고 그 계약을 확인한다(P3-V 병합 뒤 성공 쪽, 메모 N-G13).
func test_puzzle_route_through_real_shell() -> void:
	var probe: CodingEditorScreen = (load("res://presentation/editor/coding_editor_screen.tscn") as PackedScene).instantiate()
	probe.setup(null, {})
	add_child(probe)
	var host_ready: bool = probe.get_3d_host() != null
	probe.queue_free()
	_shell = Shell.new()
	await _shell.open(self, {"module_sources": [ResModuleSource.new(FIXTURE_ROOT)]})
	var svc: AppServices = _shell.services
	assert_bool(svc.game.open_test_scene(TEST_SCENE).ok).is_true()
	await _shell.idle()
	var scene: Node = _shell.scenes().get_current_content()
	assert_bool(scene.has_method(&"open_sample")).is_true()
	assert_bool((scene.call(&"open_sample") as Result).ok).is_true()
	await _shell.idle()
	if host_ready:
		assert_int(_shell.content_root().get_child_count()).is_equal(0)              # PUZZLE의 ContentRoot = 비움(D-037)
		assert_int(svc.game.get_state()).is_equal(GameState.Flow.PUZZLE)
		var stage: PuzzleStage = _shell.scenes().get_current_content() as PuzzleStage
		assert_object(stage).is_not_null()
		assert_object(stage.get_viewport()).is_instanceof(SubViewport)
		assert_bool((stage.get_viewport() as SubViewport).own_world_3d).is_true()
		assert_object(stage.get_controller()).is_same(svc.stage_manager.get_session().get_controller())
		assert_str(String(_shell.ui().top_screen_id())).is_equal("coding_editor")
		assert_bool(svc.game.back_to_main_menu().ok).is_false()                     # 퍼즐에서 T12 아님
		assert_bool(svc.game.leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
		await _shell.idle()
		assert_bool(is_instance_valid(stage)).is_false()
		assert_object(svc.stage_manager.get_session()).is_null()
	else:
		assert_int(_shell.mem_log.consume(BokoLog.Level.WARN, &"scene")).is_greater_equal(1)   # transition failed puzzle_host_missing
		assert_object(svc.stage_manager.get_session()).is_null()                    # T18 PUZZLE 실패 → 세션 close
		assert_int(svc.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
		assert_bool(_shell.scenes().get_current_content() is PuzzleStage).is_false()  # 이전 흐름 화면(메인 메뉴 배경)
		assert_str(String(_shell.ui().top_screen_id())).is_equal("main_menu")
	assert_array(_shell.mem_log.unconsumed_errors()).is_empty()
