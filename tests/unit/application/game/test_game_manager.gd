extends GdUnitTestSuite
## GameManager 전이표 T1~T18·규칙 GM-1~GM-7(ARCHITECTURE §5.14.2) — 허용 전이 전부와 거부 전이(표 밖·전환 중·일시정지 중).
## 대역: InMemoryModuleSource(Mock — 모듈 3개), flow_test_support.gd의 StubSave·StubPlatform(계약 흉내) + 추적 MemoryLogSink.
## WorldManager·StageManager·ModuleService·WorldRegistry는 실물(제품 코드). 계획 ID 없음.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const F := GameState.Flow
const REQUEST_CALLS: Array[String] = ["start", "report_boot_failure", "continue_game", "finish_first_run", "open_world_map",
		"enter_world", "enter_stage", "dismiss_result", "next_stage", "leave_stage", "back_to_main_menu", "open_test_scene",
		"replay_world_intro", "replay_world_complete"]

var _registry: WorldRegistry
var _service: ModuleService


## 테스트 하나의 조립 묶음
class Ctx:
	extends RefCounted
	var gm: GameManager
	var save: Support.StubSave
	var platform: Support.StubPlatform
	var stages: StageManager
	var worlds: WorldManager
	var sink: MemoryLogSink
	var routes: Array[Route] = []
	var events: PackedStringArray = PackedStringArray()   # 신호 순서 기록

	func on_route(r: Route) -> void:
		routes.append(r)
		events.append("route:" + Route.kind_name(r.kind))

	func on_overlay(o: GameState.Overlay, active: bool) -> void:
		events.append("overlay:%s:%s" % [GameState.overlay_name(o), active])

	func on_state(prev: GameState.Flow, cur: GameState.Flow) -> void:
		events.append("state:%s>%s" % [GameState.flow_name(prev), GameState.flow_name(cur)])

	func on_stage_closed(id: StringName, reason: StringName) -> void:
		events.append("stage_closed:%s:%s" % [id, reason])

	func last() -> Route:
		return routes[routes.size() - 1] if not routes.is_empty() else null

	func finish() -> void:
		gm.on_route_finished(gm.get_pending_route())


func before_test() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"order": 1, "stages": 3})
	src.add_module("beta_world", {"order": 2, "unlock_requires": [{"type": "world_completed", "world_id": "alpha_world"}]})
	src.add_module("gamma_world", {"order": 3})
	var b: Dictionary = Support.boot([src])
	_registry = b["registry"]
	_service = b["service"]


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(B-09 — 의도한 ERROR는 테스트가 consume으로 먼저 소비)
	Support.assert_no_unexpected_errors(self)


func _ctx(profile: StringName = &"test", debug: bool = false, start_route: StringName = &"") -> Ctx:
	var c := Ctx.new()
	c.save = Support.StubSave.new()
	c.platform = Support.StubPlatform.new()
	c.platform.debug = debug
	c.sink = Support.new_sink()
	var log_: BokoLog = Support.logger(c.sink)
	c.worlds = WorldManager.new(_registry, _service, c.save, FakeAssetLoader.new(), log_)
	c.stages = StageManager.new(_registry, null, null, c.save, null, null, null, null, log_)
	var cfg := AppConfig.new()
	cfg.profile = profile
	cfg.start_route = start_route
	c.gm = GameManager.new(c.save, c.worlds, c.stages, MissionService.new(null, null, null, null), c.platform, log_, cfg)
	c.gm.route_requested.connect(c.on_route)
	c.gm.overlay_changed.connect(c.on_overlay)
	c.gm.state_changed.connect(c.on_state)
	c.stages.stage_closed.connect(c.on_stage_closed)
	return c


## BOOT에서 시작해 원하는 Flow까지 정상 경로로 간다(PUZZLE·RESULT = alpha_world.s01)
func _drive(c: Ctx, target: GameState.Flow) -> void:
	if target == F.BOOT:
		return
	c.gm.start()
	c.finish()
	if target == F.MAIN_MENU:
		return
	c.gm.open_world_map()
	c.finish()
	if target == F.WORLD_MAP:
		return
	assert_bool(c.gm.enter_world(&"alpha_world", &"Gate").ok).is_true()
	c.finish()
	if target == F.HUB:
		return
	assert_bool(c.gm.enter_stage(&"alpha_world.s01").ok).is_true()
	c.finish()
	if target == F.PUZZLE:
		return
	_succeed(c)


func _succeed(c: Ctx) -> void:
	var res := StageResult.new()
	res.success = true
	res.stage_id = &"alpha_world.s01"
	c.stages.stage_evaluated.emit(res, null)


func _call(c: Ctx, call_name: String) -> Variant:
	match call_name:
		"start":
			c.gm.start()
			return null
		"report_boot_failure":
			c.gm.report_boot_failure(BokoError.make(&"core_data_missing", "x"))
			return null
		"continue_game":
			return c.gm.continue_game()
		"finish_first_run":
			return c.gm.finish_first_run()
		"open_world_map":
			return c.gm.open_world_map()
		"enter_world":
			return c.gm.enter_world(&"alpha_world")
		"enter_stage":
			return c.gm.enter_stage(&"alpha_world.s01")
		"dismiss_result":
			return c.gm.dismiss_result()
		"next_stage":
			return c.gm.next_stage()
		"leave_stage":
			return c.gm.leave_stage(Route.Kind.HUB)
		"back_to_main_menu":
			return c.gm.back_to_main_menu()
		"open_test_scene":
			return c.gm.open_test_scene("res://tests/manual/x.tscn")
		"replay_world_intro":
			return c.gm.replay_world_intro(&"alpha_world")
		"replay_world_complete":   # (P5-E1) T6c — 표 열("현재 Flow" = WORLD_MAP)만 이 표 시험이 본다. 흐름 = test_world_complete_flow.gd
			return c.gm.replay_world_complete(&"alpha_world")
	return null


func _flows() -> Array[GameState.Flow]:
	return [F.BOOT, F.MAIN_MENU, F.WORLD_MAP, F.HUB, F.PUZZLE, F.RESULT]


# ---------------------------------------------------------------------------------------------
func test_transition_table_allows_and_rejects_by_flow() -> void:
	for flow: GameState.Flow in _flows():
		for call_name: String in REQUEST_CALLS:
			var c := _ctx()
			_drive(c, flow)
			assert_int(c.gm.get_state()).is_equal(flow)
			var before_routes: int = c.routes.size()
			var r: Variant = _call(c, call_name)
			var allowed: bool = (GameManager.ALLOWED_FLOWS[call_name] as Array).has(flow)
			var label: String = "%s in %s" % [call_name, GameState.flow_name(flow)]
			if allowed:
				if r is Result:
					assert_bool((r as Result).has_error_code(&"bad_transition")).override_failure_message(label).is_false()
				assert_bool(c.gm.is_transitioning() or c.gm.get_state() != flow or r is Result) \
						.override_failure_message(label + " should act").is_true()
				if call_name == "report_boot_failure":   # T2는 ERROR 1줄을 남긴다(§8 — 의도한 오류)
					assert_int(c.sink.consume(BokoLog.Level.ERROR, &"boot", &"core_data_missing")).override_failure_message(label).is_equal(1)
			else:
				if r is Result:
					assert_bool((r as Result).has_error_code(&"bad_transition")).override_failure_message(label).is_true()
				assert_int(c.routes.size()).override_failure_message(label + " must not request a route").is_equal(before_routes)
				assert_int(c.gm.get_state()).override_failure_message(label + " must not change flow").is_equal(flow)
				assert_bool(c.gm.is_transitioning()).override_failure_message(label).is_false()


func test_t1_start_main_menu_and_gm1_flow_changes_only_on_finish() -> void:
	var c := _ctx()
	c.gm.start()
	assert_int(c.last().kind).is_equal(Route.Kind.MAIN_MENU)
	assert_bool(bool(c.last().args["first_run"])).is_true()
	assert_int(c.gm.get_state()).is_equal(F.BOOT)          # GM-1: 아직 바뀌지 않는다
	assert_object(c.gm.get_pending_route()).is_same(c.last())
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.MAIN_MENU)
	assert_array(c.events).contains_exactly(["route:main_menu", "state:boot>main_menu"])
	c.gm.on_route_finished(c.last())                       # 대기 중인 Route가 아니면 무시
	assert_int(c.gm.get_state()).is_equal(F.MAIN_MENU)
	# 진행이 있으면 first_run 아님
	var c2 := _ctx()
	c2.save.progress = true
	c2.gm.start()
	assert_bool(bool(c2.last().args["first_run"])).is_false()


func test_t1d_start_route_is_debug_only() -> void:
	var hub := _ctx(&"debug", true, &"hub")
	hub.gm.start()
	assert_int(hub.last().kind).is_equal(Route.Kind.HUB)
	assert_str(String(hub.last().world_id)).is_equal("alpha_world")
	var stage := _ctx(&"debug", true, &"stage:alpha_world.s01")
	stage.gm.start()
	assert_int(stage.last().kind).is_equal(Route.Kind.PUZZLE)
	assert_object(stage.last().session).is_not_null()
	var release := _ctx(&"release", false, &"hub")
	release.gm.start()
	assert_int(release.last().kind).is_equal(Route.Kind.MAIN_MENU)
	assert_int(release.sink.count(BokoLog.Level.WARN, &"scene")).is_greater(0)
	var bad := _ctx(&"debug", true, &"stage:nope_world.s01")
	bad.gm.start()
	assert_int(bad.last().kind).is_equal(Route.Kind.MAIN_MENU)


func test_t2_boot_failure_route() -> void:
	var c := _ctx()
	c.gm.report_boot_failure(BokoError.make(&"already_running", "lock held"))
	assert_int(c.last().kind).is_equal(Route.Kind.BOOT_ERROR)
	assert_str(String(c.last().error.code)).is_equal("already_running")
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.BOOT)
	assert_int(c.sink.consume(BokoLog.Level.ERROR, &"boot", &"already_running")).is_equal(1)   # 의도한 ERROR 1줄(§8)


func test_t3_continue_game_routes() -> void:
	var c := _ctx()
	_drive(c, F.MAIN_MENU)
	assert_bool(c.gm.continue_game().has_error_code(&"no_save")).is_true()
	c.save.progress = true
	c.save.data = {"progress": {"last_location": {"world_id": "alpha_world", "anchor": "Gate", "stage_id": "alpha_world.s01"}}}
	c.save.drafts[&"alpha_world.s01"] = {"format": "boko.program", "schema_version": 1, "main": {}}
	assert_bool(c.gm.continue_game().ok).is_true()
	assert_int(c.last().kind).is_equal(Route.Kind.PUZZLE)
	assert_str(String(c.last().stage_id)).is_equal("alpha_world.s01")
	c.finish()
	assert_array(c.save.last_location).contains_exactly([&"alpha_world", &"Gate", &"alpha_world.s01"])
	c.gm.leave_stage(Route.Kind.HUB)
	assert_str(String(c.last().anchor)).is_equal("Gate")
	var c2 := _ctx()
	_drive(c2, F.MAIN_MENU)
	c2.save.progress = true
	c2.save.data = {"progress": {"last_location": {"world_id": "alpha_world", "anchor": "Gate"}}}
	c2.gm.continue_game()
	assert_int(c2.last().kind).is_equal(Route.Kind.HUB)
	assert_str(String(c2.last().anchor)).is_equal("Gate")
	var c3 := _ctx()
	_drive(c3, F.MAIN_MENU)
	c3.save.progress = true
	c3.save.data = {"progress": {"last_location": {"world_id": "removed_world", "anchor": "Gate"}}}
	c3.gm.continue_game()
	assert_int(c3.last().kind).is_equal(Route.Kind.WORLD_MAP)   # SV-7


func test_t4_finish_first_run() -> void:
	var c := _ctx()
	_drive(c, F.MAIN_MENU)
	assert_bool(c.gm.finish_first_run().ok).is_true()
	assert_int(c.last().kind).is_equal(Route.Kind.HUB)
	assert_str(String(c.last().world_id)).is_equal("alpha_world")
	# 열린 월드가 0이면 no_world(메인 메뉴 유지)
	var src := InMemoryModuleSource.new()
	src.add_module("beta_world", {"unlock_requires": [{"type": "xp_at_least", "xp": 9}]})
	var b: Dictionary = Support.boot([src])
	var save := Support.StubSave.new()
	var gm := GameManager.new(save, WorldManager.new(b["registry"], b["service"], save, null, Support.tracked_logger()),
			StageManager.new(b["registry"], null, null, save, null, null, null, null, Support.tracked_logger()), null,
			Support.StubPlatform.new(), Support.tracked_logger(), null)
	gm.start()
	gm.on_route_finished(gm.get_pending_route())
	assert_bool(gm.finish_first_run().has_error_code(&"no_world")).is_true()
	assert_int(gm.get_state()).is_equal(F.MAIN_MENU)
	assert_bool(gm.is_transitioning()).is_false()


## (P4-I1 — P4-U CR-U1) 이야기 다시 보기: WORLD_MAP(· P6-I0 CR-LG-5 HUB — 허브 일시정지 위 포함, PAUSED를 지우고 요청) · T6 입구 검사 그대로 · 오프닝 없는 섬 = no_intro · 아직 안 들어간 섬 = not_entered
## (거절은 경로 요청 0) · 받으면 그 섬 HUB + args {play_cutscene: hub.intro_cutscene}(첫 진입 기록·진행은 허브가 바꾸지 않는다 — P4-H)
func test_replay_world_intro_requests_hub_with_play_cutscene() -> void:
	var c := _ctx()
	_drive(c, F.WORLD_MAP)
	var before: int = c.routes.size()
	assert_bool(c.gm.replay_world_intro(&"alpha_world").has_error_code(&"no_intro")).is_true()
	_registry.get_world(&"alpha_world").world.hub_intro_cutscene = &"opening"     # 이 시험의 레지스트리만(before_test마다 새로)
	assert_bool(c.gm.replay_world_intro(&"alpha_world").has_error_code(&"not_entered")).is_true()
	assert_bool(c.gm.replay_world_intro(&"beta_world").has_error_code(&"world_locked")).is_true()   # T6 코드 그대로
	assert_bool(c.gm.replay_world_intro(&"nowhere").has_error_code(&"world_unknown")).is_true()
	assert_int(c.routes.size()).is_equal(before)
	assert_bool(c.gm.is_transitioning()).is_false()
	c.save.data = {"progress": {"worlds": {"alpha_world": {"unlocked": true, "first_entered_at": 100}}}}
	var r: Result = c.gm.replay_world_intro(&"alpha_world")
	assert_bool(r.ok).is_true()
	assert_object(r.value).is_same(c.last())
	assert_int(c.last().kind).is_equal(Route.Kind.HUB)
	assert_str(String(c.last().world_id)).is_equal("alpha_world")
	assert_dict(c.last().args).is_equal({"play_cutscene": &"opening"})
	assert_str(String(c.last().reason)).is_equal("replay_world_intro")
	assert_int(c.gm.get_state()).is_equal(F.WORLD_MAP)                            # GM-1: 끝 보고 전에는 그대로
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.HUB)
	# (P6-I0 CR-LG-5) 허브 일시정지 메뉴 위 배움 노트 🎬: 허브에서도 같은 요청 — PAUSED를 먼저 지우고 그 섬 허브 Route(WF-13 "섬에서 볼 수 있어")
	assert_bool(c.gm.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	var from_hub: Result = c.gm.replay_world_intro(&"alpha_world")
	assert_bool(from_hub.ok).override_failure_message(str(from_hub.error)).is_true()
	assert_bool(c.gm.has_overlay(GameState.Overlay.PAUSED)).is_false()
	assert_int(c.last().kind).is_equal(Route.Kind.HUB)
	assert_dict(c.last().args).is_equal({"play_cutscene": &"opening"})
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.HUB)
	# 퍼즐(일시정지 포함)에서는 여전히 없음 — 퍼즐에서 연 노트는 늘 비활성(WF-13)
	assert_bool(c.gm.enter_stage(&"alpha_world.s01").ok).is_true()
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.PUZZLE)
	assert_bool(c.gm.replay_world_intro(&"alpha_world").has_error_code(&"bad_transition")).is_true()
	assert_bool(c.gm.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	assert_bool(c.gm.replay_world_intro(&"alpha_world").has_error_code(&"bad_transition")).is_true()


func test_t5_t12_world_map_and_main_menu() -> void:
	var c := _ctx()
	_drive(c, F.MAIN_MENU)
	assert_bool(c.gm.open_world_map().ok).is_true()
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.WORLD_MAP)
	assert_bool(c.gm.back_to_main_menu().ok).is_true()
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.MAIN_MENU)
	var h := _ctx()
	_drive(h, F.HUB)
	assert_bool(h.gm.open_world_map().ok).is_true()
	h.finish()
	assert_int(h.gm.get_state()).is_equal(F.WORLD_MAP)
	var h2 := _ctx()
	_drive(h2, F.HUB)
	assert_bool(h2.gm.back_to_main_menu().ok).is_true()
	h2.finish()
	assert_int(h2.gm.get_state()).is_equal(F.MAIN_MENU)
	assert_str(String(h2.gm.get_current_world_id())).is_equal("")


func test_t6_enter_world_codes_and_gm5_location() -> void:
	var c := _ctx()
	_drive(c, F.WORLD_MAP)
	assert_bool(c.gm.enter_world(&"beta_world").has_error_code(&"world_locked")).is_true()
	assert_bool(c.gm.enter_world(&"nope_world").has_error_code(&"world_unknown")).is_true()
	assert_bool(c.gm.is_transitioning()).is_false()
	assert_bool(c.gm.enter_world(&"alpha_world", &"Gate").ok).is_true()
	assert_str(String(c.last().anchor)).is_equal("Gate")
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.HUB)
	assert_str(String(c.gm.get_current_world_id())).is_equal("alpha_world")
	assert_array(c.save.last_location).contains_exactly([&"alpha_world", &"Gate", &""])


func test_t7_enter_stage() -> void:
	var c := _ctx()
	_drive(c, F.HUB)
	assert_bool(c.gm.enter_stage(&"alpha_world.s02").has_error_code(&"stage_locked")).is_true()
	assert_bool(c.gm.enter_stage(&"nope_world.s01").has_error_code(&"stage_unknown")).is_true()
	assert_object(c.stages.get_session()).is_null()
	assert_bool(c.gm.enter_stage(&"alpha_world.s01").ok).is_true()
	assert_int(c.last().kind).is_equal(Route.Kind.PUZZLE)
	assert_str(String(c.last().transition)).is_equal("tile_flip")
	assert_object(c.last().session).is_same(c.stages.get_session())
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.PUZZLE)
	assert_array(c.save.last_location).contains_exactly([&"alpha_world", &"Gate", &"alpha_world.s01"])   # GM-5
	# WORLD_MAP에서도 허용, 이번 실행 unavailable 월드는 world_unavailable
	var m := _ctx()
	_drive(m, F.WORLD_MAP)
	m.worlds.report_entry_failure(&"gamma_world", null)
	assert_bool(m.gm.enter_stage(&"gamma_world.s01").has_error_code(&"world_unavailable")).is_true()
	assert_bool(m.gm.enter_stage(&"alpha_world.s01").ok).is_true()


func test_t8_t9_result_and_retry() -> void:
	var c := _ctx()
	_drive(c, F.PUZZLE)
	var fail := StageResult.new()
	fail.success = false
	c.stages.stage_evaluated.emit(fail, null)
	assert_int(c.gm.get_state()).is_equal(F.PUZZLE)
	assert_object(c.gm.get_last_result()).is_null()
	var routes_before: int = c.routes.size()
	_succeed(c)
	assert_int(c.gm.get_state()).is_equal(F.RESULT)             # Route 없음(GM-3)
	assert_int(c.routes.size()).is_equal(routes_before)
	assert_bool(c.gm.get_last_result().success).is_true()
	assert_str(String(c.gm.get_current_world_id())).is_equal("alpha_world")
	assert_bool(c.gm.dismiss_result().ok).is_true()
	assert_int(c.gm.get_state()).is_equal(F.PUZZLE)
	assert_object(c.gm.get_last_result()).is_null()
	assert_int(c.routes.size()).is_equal(routes_before)
	assert_object(c.stages.get_session()).is_not_null()          # 같은 세션


func test_t10_next_stage_same_mission_then_hub() -> void:
	var c := _ctx()
	_drive(c, F.RESULT)
	c.save.data = {"progress": {"stages": {"alpha_world.s01": {"completed": true}, "alpha_world.s02": {"completed": true}}}}
	var first: StageSession = c.stages.get_session()
	assert_bool(c.gm.next_stage().ok).is_true()
	assert_int(c.last().kind).is_equal(Route.Kind.PUZZLE)
	assert_str(String(c.last().stage_id)).is_equal("alpha_world.s02")
	assert_bool(first.is_closed()).is_true()
	assert_bool(c.events.has("stage_closed:alpha_world.s01:next")).is_true()
	c.finish()
	_succeed(c)
	assert_bool(c.gm.next_stage().ok).is_true()
	c.finish()
	_succeed(c)
	# 미션의 마지막(s03) — 허브로 + outro
	var r: Result = c.gm.next_stage()
	assert_bool(r.ok).is_true()
	assert_int(c.last().kind).is_equal(Route.Kind.HUB)
	assert_str(String(c.last().args["outro_mission"])).is_equal("alpha_world.m01")
	assert_object(c.stages.get_session()).is_null()
	# 다음이 잠김 → 허브로 + stage_locked
	var l := _ctx()
	_drive(l, F.RESULT)
	var locked: Result = l.gm.next_stage()
	assert_bool(locked.has_error_code(&"stage_locked")).is_true()
	assert_int(l.last().kind).is_equal(Route.Kind.HUB)
	assert_object(l.stages.get_session()).is_null()


## T10에서 다음 스테이지를 열 수 없으면 원인 코드를 그대로 — check_open의 코드, 그리고 T7처럼 이번 실행 unavailable 월드는
## world_unavailable(ARCHITECTURE §5.14.2 T7·T10, F-16). 모두 stage_locked로 바꾸면 원인 안내가 틀린다(F-03). 이동은 T10 실패 그대로
## 세션을 닫고 허브(그 월드에 못 들어가면 월드맵)로.
func test_t10_next_stage_failure_keeps_the_cause() -> void:
	var c := _ctx()
	_drive(c, F.RESULT)
	c.save.data = {"progress": {"stages": {"alpha_world.s01": {"completed": true}}}}   # s02가 열려 있다
	assert_bool(c.stages.check_open(&"alpha_world.s02").ok).is_true()
	c.worlds.report_entry_failure(&"alpha_world", null)                                  # 이번 실행 동안 unavailable
	var r: Result = c.gm.next_stage()
	assert_bool(r.ok).is_false()
	assert_str(String(r.error.code) if r.error != null else "").is_equal("world_unavailable")
	assert_str(r.error.user_message_key if r.error != null else "").is_equal("core.module.resting.title")
	assert_int(c.last().kind).is_equal(Route.Kind.WORLD_MAP)    # 그 월드 허브에 못 들어간다 → 월드맵
	assert_object(c.stages.get_session()).is_null()
	assert_bool(c.events.has("stage_closed:alpha_world.s01:leave")).is_true()


func test_t11_leave_stage_targets() -> void:
	for to: Route.Kind in [Route.Kind.HUB, Route.Kind.WORLD_MAP, Route.Kind.MAIN_MENU]:
		var c := _ctx()
		_drive(c, F.PUZZLE)
		assert_bool(c.gm.leave_stage(to).ok).is_true()
		assert_int(c.last().kind).is_equal(to)
		assert_object(c.stages.get_session()).is_null()        # GM-4: Route 전에 close_stage
		var close_i: int = c.events.find("stage_closed:alpha_world.s01:leave")
		assert_int(close_i).is_greater(-1)
		assert_int(close_i).is_less(c.events.rfind("route:" + Route.kind_name(to)))
	var bad := _ctx()
	_drive(bad, F.PUZZLE)
	assert_bool(bad.gm.leave_stage(Route.Kind.PUZZLE).has_error_code(&"bad_transition")).is_true()
	assert_object(bad.stages.get_session()).is_not_null()
	var res := _ctx()
	_drive(res, F.RESULT)
	assert_bool(res.gm.leave_stage(Route.Kind.HUB).ok).is_true()
	assert_str(String(res.last().transition)).is_equal("tile_flip")


func test_t13_test_scene_profiles_and_return() -> void:
	var c := _ctx(&"test")
	_drive(c, F.MAIN_MENU)
	assert_bool(c.gm.open_test_scene("res://tests/manual/x.tscn").ok).is_true()
	assert_int(c.last().kind).is_equal(Route.Kind.TEST_SCENE)
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.MAIN_MENU)
	assert_bool(c.gm.back_to_main_menu().ok).is_true()           # 시험 씬에서 돌아오기(N-D16)
	c.finish()
	assert_bool(c.gm.back_to_main_menu().has_error_code(&"bad_transition")).is_true()   # 진짜 메인 메뉴에선 T12 밖
	var rel := _ctx(&"release")
	_drive(rel, F.MAIN_MENU)
	assert_bool(rel.gm.open_test_scene("res://tests/manual/x.tscn").has_error_code(&"not_allowed")).is_true()
	assert_bool(rel.gm.is_transitioning()).is_false()


func test_t14_pause_owner_and_leave_order() -> void:
	var c := _ctx()
	_drive(c, F.MAIN_MENU)
	assert_bool(c.gm.set_overlay(GameState.Overlay.PAUSED, true).has_error_code(&"bad_transition")).is_true()
	var h := _ctx()
	_drive(h, F.HUB)
	h.events.clear()
	assert_bool(h.gm.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	assert_bool(h.gm.has_overlay(GameState.Overlay.PAUSED)).is_true()
	assert_bool(h.gm.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()   # 같은 값 — 신호 없음
	assert_array(h.events).contains_exactly(["overlay:paused:true"])
	assert_bool(h.gm.enter_stage(&"alpha_world.s01").has_error_code(&"bad_transition")).is_true()   # 일시정지 중 T7 금지
	assert_bool(h.gm.open_world_map().ok).is_true()                                   # T5는 허용
	assert_array(h.events).contains_exactly(["overlay:paused:true", "overlay:paused:false", "route:world_map"])
	assert_bool(h.gm.has_overlay(GameState.Overlay.PAUSED)).is_false()
	# PUZZLE에서 일시정지 → 나가기: ② close_stage ③ PAUSED 해제 ④ route_requested
	var p := _ctx()
	_drive(p, F.PUZZLE)
	p.gm.set_overlay(GameState.Overlay.PAUSED, true)
	p.events.clear()
	assert_bool(p.gm.leave_stage(Route.Kind.HUB).ok).is_true()
	assert_array(p.events).contains_exactly(["stage_closed:alpha_world.s01:leave", "overlay:paused:false", "route:hub"])
	var r := _ctx()
	_drive(r, F.RESULT)
	assert_bool(r.gm.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()        # 연출 중 일시정지 = RESULT 허용


func test_t15_settings_overlay() -> void:
	var c := _ctx()
	assert_bool(c.gm.set_overlay(GameState.Overlay.SETTINGS, true).has_error_code(&"bad_transition")).is_true()   # BOOT
	_drive(c, F.MAIN_MENU)
	assert_bool(c.gm.set_overlay(GameState.Overlay.SETTINGS, true).ok).is_true()
	assert_bool(c.gm.has_overlay(GameState.Overlay.SETTINGS)).is_true()
	assert_bool(c.gm.set_overlay(GameState.Overlay.SETTINGS, false).ok).is_true()
	var h := _ctx()
	_drive(h, F.HUB)
	h.gm.set_overlay(GameState.Overlay.PAUSED, true)
	assert_bool(h.gm.set_overlay(GameState.Overlay.SETTINGS, true).ok).is_true()      # 일시정지 위에 설정
	assert_bool(h.gm.has_overlay(GameState.Overlay.PAUSED) and h.gm.has_overlay(GameState.Overlay.SETTINGS)).is_true()


func test_t16_quit_order_and_once() -> void:
	var c := _ctx()
	_drive(c, F.PUZZLE)
	c.gm.set_overlay(GameState.Overlay.PAUSED, true)
	c.save.calls.clear()
	c.events.clear()
	c.save.flush_result = ERR_FILE_CANT_WRITE   # 저장 실패도 종료는 한다
	c.gm.request_quit()
	assert_array(c.events).contains_exactly(["stage_closed:alpha_world.s01:quit", "overlay:paused:false"])
	assert_array(c.save.calls).contains(["flush"])
	assert_array(c.platform.calls).contains_exactly(["release_instance_lock", "request_quit:0"])
	c.gm.request_quit()
	assert_int(c.platform.quit_codes.size()).is_equal(1)
	assert_bool(c.gm.open_world_map().has_error_code(&"bad_transition")).is_true()
	# 전환 중에도 종료는 된다(T16 "전부")
	var t := _ctx()
	t.gm.start()
	assert_bool(t.gm.is_transitioning()).is_true()
	t.gm.request_quit()
	assert_array(t.platform.quit_codes).contains_exactly([0])


func test_t17_busy_rejects_everything_but_quit() -> void:
	var c := _ctx()
	_drive(c, F.MAIN_MENU)
	assert_bool(c.gm.open_world_map().ok).is_true()
	var routes_before: int = c.routes.size()
	for call_name: String in REQUEST_CALLS:
		var r: Variant = _call(c, call_name)
		if r is Result:
			assert_bool((r as Result).has_error_code(&"transition_busy")).override_failure_message(call_name).is_true()
	assert_bool(c.gm.set_overlay(GameState.Overlay.SETTINGS, true).has_error_code(&"transition_busy")).is_true()
	assert_int(c.routes.size()).is_equal(routes_before)
	assert_int(c.gm.get_state()).is_equal(F.MAIN_MENU)
	assert_int(c.gm.get_pending_route().kind).is_equal(Route.Kind.WORLD_MAP)


func test_t18_failure_fallbacks() -> void:
	# HUB 실패 → 이번 실행 unavailable + 월드맵(안내 키)
	var h := _ctx()
	_drive(h, F.WORLD_MAP)
	h.gm.enter_world(&"alpha_world")
	h.gm.on_route_failed(h.gm.get_pending_route(), BokoError.make(&"marker_missing", "no PlayerSpawn"))
	assert_int(h.last().kind).is_equal(Route.Kind.WORLD_MAP)
	assert_str(String(h.last().args["notice_key"])).is_equal("core.module.resting.title")
	assert_bool(_service.is_available(&"alpha_world")).is_false()
	assert_bool(h.worlds.check_enter(&"alpha_world").has_error_code(&"world_unavailable")).is_true()
	h.finish()
	assert_int(h.gm.get_state()).is_equal(F.WORLD_MAP)
	# PUZZLE 실패 → 세션 close + 이전 Flow(HUB)의 Route
	before_test()
	var p := _ctx()
	_drive(p, F.HUB)
	p.gm.enter_stage(&"alpha_world.s01")
	p.gm.on_route_failed(p.gm.get_pending_route(), BokoError.make(&"load_failed", "x"))
	assert_object(p.stages.get_session()).is_null()
	assert_bool(p.events.has("stage_closed:alpha_world.s01:error")).is_true()
	assert_int(p.last().kind).is_equal(Route.Kind.HUB)
	assert_str(String(p.last().reason)).is_equal("fallback")
	# WORLD_MAP 실패 → boot_error / BOOT_ERROR 실패 → 종료(3)
	var w := _ctx()
	_drive(w, F.MAIN_MENU)
	w.gm.open_world_map()
	w.gm.on_route_failed(w.gm.get_pending_route(), BokoError.make(&"scene_missing", "x"))
	assert_int(w.last().kind).is_equal(Route.Kind.BOOT_ERROR)
	w.gm.on_route_failed(w.gm.get_pending_route(), BokoError.make(&"scene_missing", "x"))
	assert_array(w.platform.quit_codes).contains_exactly([3])
	# 시험 씬 실패 → 메인 메뉴, 대기 중이 아닌 Route의 실패는 무시
	var t := _ctx()
	_drive(t, F.MAIN_MENU)
	t.gm.open_test_scene("res://tests/manual/x.tscn")
	var stale := Route.world_map()
	t.gm.on_route_failed(stale, BokoError.make(&"x", "x"))
	assert_int(t.gm.get_pending_route().kind).is_equal(Route.Kind.TEST_SCENE)
	t.gm.on_route_failed(t.gm.get_pending_route(), BokoError.make(&"x", "x"))
	assert_int(t.last().kind).is_equal(Route.Kind.MAIN_MENU)
