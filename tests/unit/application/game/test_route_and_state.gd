extends GdUnitTestSuite
## Route(값 객체)·GameState(ARCHITECTURE §5.14.2) — 생성 함수·target_flow·to_dict. 계획 ID 없음.


func test_factories_and_target_flow() -> void:
	assert_int(Route.main_menu({"first_run": true}).target_flow()).is_equal(GameState.Flow.MAIN_MENU)
	assert_int(Route.world_map().target_flow()).is_equal(GameState.Flow.WORLD_MAP)
	var hub: Route = Route.hub(&"alpha_world", &"Gate")
	assert_int(hub.target_flow()).is_equal(GameState.Flow.HUB)
	assert_str(String(hub.anchor)).is_equal("Gate")
	assert_str(String(hub.transition)).is_equal("cloud_wipe")
	var err: Route = Route.boot_error(BokoError.make(&"x", "y"))
	assert_int(err.target_flow()).is_equal(GameState.Flow.BOOT)           # BOOT_ERROR → BOOT
	assert_int(Route.test_scene("res://a.tscn").target_flow()).is_equal(GameState.Flow.MAIN_MENU)   # 유지
	var pz: Route = Route.puzzle(null)
	assert_int(pz.target_flow()).is_equal(GameState.Flow.PUZZLE)
	assert_str(String(pz.transition)).is_equal("tile_flip")


func test_puzzle_route_takes_ids_from_session() -> void:
	var issues: Array[SchemaIssue] = []
	var st: StageDefinition = StageDefinition.parse(InMemoryModuleSource.stage_doc("alpha_world.s01", ""), issues, "alpha_world")
	var session := StageSession.new(st, &"alpha_world", ProgramModel.new(), BoardSimulation.new(), AttemptInfo.new(), 1)
	var r: Route = Route.puzzle(session)
	assert_str(String(r.world_id)).is_equal("alpha_world")
	assert_str(String(r.stage_id)).is_equal("alpha_world.s01")
	var d: Dictionary = r.to_dict()
	assert_str(String(d["kind"])).is_equal("puzzle")
	assert_str(String(d["stage_id"])).is_equal("alpha_world.s01")
	assert_bool(d.has("session")).is_false()   # 로그·비교용 — 세션 대신 stage_id


func test_main_menu_args_are_copied() -> void:
	var args: Dictionary = {"first_run": true}
	var r: Route = Route.main_menu(args)
	args["first_run"] = false
	assert_bool(bool(r.args["first_run"])).is_true()


func test_flow_names() -> void:
	assert_str(String(GameState.flow_name(GameState.Flow.HUB))).is_equal("hub")
	assert_str(String(GameState.flow_name(GameState.Flow.RESULT))).is_equal("result")
	assert_str(String(GameState.overlay_name(GameState.Overlay.SETTINGS))).is_equal("settings")
