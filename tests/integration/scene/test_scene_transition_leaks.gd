extends GdUnitTestSuite
## 씬 전환 누수(TEST_PLAN §3.9 LK — P1-E 몫 LK-T01·T03·T05) — headless. 지표 = Performance OBJECT_NODE_COUNT·OBJECT_ORPHAN_NODE_COUNT
## (PERFORMANCE_PLAN §1.2), EventManager.connection_count()(§4.4). **실물**: 셸 전부(main.tscn·App.boot·SceneManager S1~S7·UIManager·
## 화면·시험 씬) + GodotTranslationAdapter·CoreDataLoader·제품 ResourceManager. **대역**: TestServices(FakeClock·FakePlatform·
## InMemorySaveStorage·MemoryLogSink). 전환 연출 길이 0(같은 S1~S7 순서). (LK-T08·T09 = P1-D, LK-T10 = P1-C — 다른 파일)

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)


func after_test() -> void:
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func _nodes() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))


func _orphans() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


## @test-id LK-T01
func test_menu_scene_menu_no_residual_nodes() -> void:
	var game: GameManager = _sh.services.game
	assert_int(game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	var menu_screen: Control = _sh.ui().get_top_screen()
	var backdrop: Node = _sh.scenes().get_current_content()
	assert_object(backdrop).is_not_null()
	await _sh.frames(3)
	var nodes_menu: int = _nodes()
	var orphans_menu: int = _orphans()
	# 메인 메뉴 → 시험 씬
	assert_bool(game.open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _sh.idle(3)
	var test_scene: Node = _sh.scenes().get_current_content()
	assert_object(test_scene).is_not_null()
	assert_str(test_scene.scene_file_path).is_equal(ShellFixture.TEST_SCENE)
	assert_bool(is_instance_valid(menu_screen)).override_failure_message("previous menu screen still alive").is_false()
	assert_bool(is_instance_valid(backdrop)).override_failure_message("previous menu backdrop still alive").is_false()
	assert_str(String(_sh.ui().top_screen_id())).is_equal("")   # TEST_SCENE: UIRoot clear()
	# 시험 씬 → 메인 메뉴(T13 돌아오기)
	assert_bool(game.back_to_main_menu().ok).is_true()
	await _sh.idle(3)
	assert_int(game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_str(String(_sh.ui().top_screen_id())).is_equal("main_menu")
	assert_bool(is_instance_valid(test_scene)).override_failure_message("test scene still alive").is_false()
	assert_int(_nodes()).override_failure_message("node_count %d != first menu %d" % [_nodes(), nodes_menu]).is_equal(nodes_menu)
	assert_int(_orphans()).override_failure_message("orphans %d (menu %d)" % [_orphans(), orphans_menu]).is_equal(orphans_menu)
	# 자원 범위: 시험 씬은 stage 범위였고 떠나면서 풀렸다(§7.3)
	assert_array(Array(_sh.services.assets.list_scope(AssetLoaderPort.SCOPE_STAGE))).is_empty()


## @test-id LK-T03
func test_event_bus_connections_restored() -> void:
	var events: EventManager = _sh.services.events
	var game: GameManager = _sh.services.game
	await _sh.frames(2)
	var before: int = events.connection_count()
	var before_each: Dictionary = events.connection_counts()
	assert_int(before).is_greater(0)   # 셸·메인 메뉴가 메서드 Callable로 구독 중
	# 설정(T15) 열고 닫기
	assert_bool(game.set_overlay(GameState.Overlay.SETTINGS, true).ok).is_true()
	await _sh.frames(2)
	assert_int(events.connection_count()).is_greater(before)   # 설정 화면 구독이 붙었다
	assert_bool(game.set_overlay(GameState.Overlay.SETTINGS, false).ok).is_true()
	await _sh.frames(2)
	# 모달 열고 닫기
	_sh.ui().open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	_sh.ui().close_modal()
	_sh.ui().open_modal(&"notice", {"key": "core.ui.notice.recovered_backup"})
	_sh.ui().close_modal()
	# 주 화면 교체(메인 메뉴 → 시험 씬 → 메인 메뉴)
	game.open_test_scene(ShellFixture.TEST_SCENE)
	await _sh.idle(2)
	game.back_to_main_menu()
	await _sh.idle(3)
	assert_dict(events.connection_counts()).is_equal(before_each)
	assert_int(events.connection_count()).is_equal(before)


## @test-id LK-T05
func test_ui_stack_push_pop() -> void:
	var ui: UIManager = _sh.ui()
	var events: EventManager = _sh.services.events
	var err := BokoError.make(&"boot_failed", "x", "core.ui.notice.boot_failed")
	var screen_args: Dictionary = {&"boot": {}, &"main_menu": {}, &"settings": {}, &"boot_error": {"error": err}}
	var modal_args: Dictionary = {&"pause": {}, &"notice": {"key": "core.ui.notice.read_only"},
			&"confirm": {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
				"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"}}
	await _sh.frames(3)
	var base_nodes: int = _nodes()
	var base_conn: int = events.connection_count()
	var base_stack: PackedStringArray = ui.get_stack_ids()
	for id: Variant in UIManager.SCREENS.keys():
		for i: int in range(20):
			assert_object(ui.push(StringName(id), screen_args[id])).is_not_null()
			ui.pop()
		await _sh.frames(2)
		assert_array(Array(ui.get_stack_ids())).is_equal(Array(base_stack))
		assert_int(_nodes()).override_failure_message("%s: nodes %d != %d" % [id, _nodes(), base_nodes]).is_equal(base_nodes)
		assert_int(events.connection_count()).override_failure_message("%s: connections" % id).is_equal(base_conn)
	for id: Variant in UIManager.MODALS.keys():
		for i: int in range(20):
			assert_object(ui.open_modal(StringName(id), modal_args[id])).is_not_null()
			ui.close_modal()
		await _sh.frames(2)
		assert_array(Array(ui.get_stack_ids())).is_equal(Array(base_stack))
		assert_int(_nodes()).override_failure_message("%s: nodes %d != %d" % [id, _nodes(), base_nodes]).is_equal(base_nodes)
		assert_int(events.connection_count()).override_failure_message("%s: connections" % id).is_equal(base_conn)
	assert_bool(_sh.input().has_context()).is_false()   # 모달 문맥(UI_MODAL)도 남지 않음
