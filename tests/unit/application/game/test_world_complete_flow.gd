extends GdUnitTestSuite
## (P5-E1 — 흐름 시험, 계획 ID 없음) GameManager **월드 완료 흐름 GM-8 · 전이표 T6c**(ARCHITECTURE §5.14.2 v0.9.15 · UI_UX_SPEC §2.4 "월드 완료 흐름 ·
## 엔딩"): 대기 값 ① 정함 T8(grant.world_completed ∧ 그 월드 world.json completion.cutscene·finale 중 하나) ② 유지 T9 ③ 씀 T10·T11(HUB·WORLD_MAP) —
## 다음 스테이지를 열지 않고 **실제 Route**(종류·월드·전환·args.world_complete {script_id, then}) ④ 버림 T11(MAIN_MENU)·T12·T16·T18 ·
## T6c replay_world_complete(입구 검사·코드·args {play_cutscene, cutscene_trigger}). 본 것 = GameManager가 **요청한 Route 값**(SceneManager가 받는 그대로).
## 실물: GameManager · WorldManager · StageManager · ModuleService · WorldRegistry(제품 코드). 대역(Mock): InMemoryModuleSource(모듈 3개 —
## alpha_world 스테이지 3·미션 1) · flow_test_support StubSave·StubPlatform · MemoryLogSink. 월드의 completion.cutscene·finale은 이 시험의
## 레지스트리(before_test마다 새로)에서 바꾼다 — 실제 W2~W4는 아직 없다(흐름은 데이터만 본다, R-8).

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const F := GameState.Flow
const W: StringName = &"alpha_world"
const S01: StringName = &"alpha_world.s01"
const S02: StringName = &"alpha_world.s02"
const S03: StringName = &"alpha_world.s03"
const M01: String = "alpha_world.m01"
const STORY: StringName = &"alpha_finale_story"

var _registry: WorldRegistry
var _service: ModuleService


class Ctx:
	extends RefCounted
	var gm: GameManager
	var save: Support.StubSave
	var platform: Support.StubPlatform
	var stages: StageManager
	var worlds: WorldManager
	var sink: MemoryLogSink
	var routes: Array[Route] = []
	var closed: PackedStringArray = PackedStringArray()

	func on_route(r: Route) -> void:
		routes.append(r)

	func on_stage_closed(id: StringName, reason: StringName) -> void:
		closed.append("%s:%s" % [id, reason])

	func last() -> Route:
		return routes[routes.size() - 1] if not routes.is_empty() else null

	func finish() -> void:
		gm.on_route_finished(gm.get_pending_route())


func before_test() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"order": 1, "stages": 3})
	src.add_module("beta_world", {"order": 2, "unlock_requires": [{"type": "world_completed", "world_id": "alpha_world"}]})
	var b: Dictionary = Support.boot([src])
	_registry = b["registry"]
	_service = b["service"]


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


func _ctx() -> Ctx:
	var c := Ctx.new()
	c.save = Support.StubSave.new()
	c.platform = Support.StubPlatform.new()
	c.sink = Support.new_sink()
	var log_: BokoLog = Support.logger(c.sink)
	c.worlds = WorldManager.new(_registry, _service, c.save, FakeAssetLoader.new(), log_)
	c.stages = StageManager.new(_registry, null, null, c.save, null, null, null, null, log_)
	var cfg := AppConfig.new()
	cfg.profile = &"test"
	c.gm = GameManager.new(c.save, c.worlds, c.stages, MissionService.new(null, null, null, null), c.platform, log_, cfg)
	c.gm.route_requested.connect(c.on_route)
	c.stages.stage_closed.connect(c.on_stage_closed)
	return c


func _world() -> WorldDefinition:
	return _registry.get_world(W).world


## 이 시험의 월드 데이터(completion.cutscene · completion.finale)
func _declare(cutscene: StringName, finale: bool) -> void:
	_world().completion_cutscene = cutscene
	_world().completion_finale = finale


## BOOT → 메뉴 → 월드맵 → 허브(정상 경로)
func _to_hub(c: Ctx) -> void:
	c.gm.start()
	c.finish()
	c.gm.open_world_map()
	c.finish()
	assert_bool(c.gm.enter_world(W, &"Gate").ok).is_true()
	c.finish()


## 허브 → T7 그 스테이지 → 성공(grant.world_completed = completed) → RESULT
func _to_result(c: Ctx, sid: StringName, completed: StringName) -> void:
	assert_bool(c.gm.enter_stage(sid).ok).override_failure_message("enter %s" % sid).is_true()
	c.finish()
	_succeed(c, sid, completed)


func _succeed(c: Ctx, sid: StringName, completed: StringName) -> void:
	var res := StageResult.new()
	res.success = true
	res.stage_id = sid
	var g := RewardGrant.empty()
	g.world_completed = completed
	c.stages.stage_evaluated.emit(res, g)
	assert_int(c.gm.get_state()).is_equal(F.RESULT)


# ------------------------------------------------------------------------------------------------ ① 정함(T8)

## 처음 완료 ∧ 선언(cutscene·finale 중 하나)일 때만 대기 값. 선언이 없는 월드(W1처럼)는 지금 흐름 그대로 · world_completed가 비면 없음
func test_t8_sets_the_pending_flow_only_for_a_declared_world_completion() -> void:
	var cases: Array = [
		[&"", false, W, &""],              # 선언 없음 — 흐름 없음(W1)
		[STORY, false, W, W],             # 완료 컷신만
		[&"", true, W, W],                # finale만
		[STORY, true, W, W],              # 둘 다
		[STORY, true, &"", &""],          # 이번 결과가 월드를 완료하지 않음
	]
	for row: Array in cases:
		_declare(row[0], row[1])
		var c := _ctx()
		_to_hub(c)
		_to_result(c, S01, row[2])
		assert_str(String(c.gm.get_pending_world_complete())).override_failure_message(str(row)).is_equal(String(row[3]))


# ------------------------------------------------------------------------------------------------ ③ 씀(T10·T11)

## T10 「다음으로」: 같은 미션에 다음 스테이지(s02)가 있어도 열지 않는다 — 그 월드 허브(tile_flip) + world_complete {script_id, then: world_map}.
## 미션이 끝나지 않았으니 미션 대사 없음 · 세션은 leave로 닫힘 · 대기 값 지움
func test_t10_next_goes_to_the_hub_flow_instead_of_the_next_stage() -> void:
	_declare(STORY, false)
	var c := _ctx()
	_to_hub(c)
	_to_result(c, S01, W)
	var r: Result = c.gm.next_stage()
	assert_bool(r.ok).is_true()
	var route: Route = c.last()
	assert_int(route.kind).override_failure_message("next opened %s" % Route.kind_name(route.kind)).is_equal(Route.Kind.HUB)
	assert_str(String(route.world_id)).is_equal(String(W))
	assert_str(String(route.transition)).is_equal("tile_flip")
	assert_str(String(route.stage_id)).is_equal("")
	assert_dict(route.args).is_equal({"world_complete": {"script_id": STORY, "then": &"world_map"}})
	assert_bool(c.closed.has("%s:leave" % S01)).override_failure_message(str(c.closed)).is_true()
	assert_object(c.stages.get_session()).is_null()
	assert_str(String(c.gm.get_pending_world_complete())).is_equal("")
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.HUB)


## T10 미션의 마지막 스테이지(s03) + finale만: args = {outro_mission: m01, world_complete: {script_id: "", then: ending}} · 도착 = 미션 NPC 마커 쪽(T10과 같음)
func test_t10_mission_end_carries_the_outro_and_the_ending_then() -> void:
	_declare(&"", true)
	var c := _ctx()
	_to_hub(c)
	c.save.data = {"progress": {"stages": {String(S01): {"completed": true}, String(S02): {"completed": true}}}}
	_to_result(c, S03, W)
	assert_bool(c.gm.next_stage().ok).is_true()
	var route: Route = c.last()
	assert_int(route.kind).is_equal(Route.Kind.HUB)
	assert_dict(route.args).is_equal({"outro_mission": StringName(M01), "world_complete": {"script_id": &"", "then": &"ending"}})


## T9 「다시 하기」 = 미룸(대기 값 그대로 — 다시 성공해 world_completed가 비어도 덮어쓰지 않음) → 그다음 T11 섬으로 = 흐름(미션 대사 없음)
func test_t9_retry_defers_and_the_next_leave_to_the_island_writes_the_flow() -> void:
	_declare(STORY, true)
	var c := _ctx()
	_to_hub(c)
	_to_result(c, S01, W)
	var routes_before: int = c.routes.size()
	assert_bool(c.gm.dismiss_result().ok).is_true()
	assert_int(c.gm.get_state()).is_equal(F.PUZZLE)
	assert_int(c.routes.size()).is_equal(routes_before)
	assert_str(String(c.gm.get_pending_world_complete())).is_equal(String(W))
	_succeed(c, S01, &"")                                          # 같은 세션 다시 성공(이미 완료 — world_completed 빔)
	assert_str(String(c.gm.get_pending_world_complete())).override_failure_message("a later success cleared the pending flow").is_equal(String(W))
	assert_bool(c.gm.dismiss_result().ok).is_true()
	assert_bool(c.gm.leave_stage(Route.Kind.HUB).ok).is_true()     # 일시정지 「섬으로」와 같은 T11
	var route: Route = c.last()
	assert_int(route.kind).is_equal(Route.Kind.HUB)
	assert_str(String(route.world_id)).is_equal(String(W))
	assert_dict(route.args).is_equal({"world_complete": {"script_id": STORY, "then": &"ending"}})
	assert_str(String(c.gm.get_pending_world_complete())).is_equal("")


## T11 월드맵(보상 「새 섬 보기」·일시정지 「월드맵」)도 흐름을 쓴다 — 월드맵이 아니라 그 섬 허브(흐름이 끝나면 허브가 월드맵으로)
func test_t11_world_map_also_writes_the_flow_to_the_hub() -> void:
	_declare(STORY, false)
	var c := _ctx()
	_to_hub(c)
	_to_result(c, S01, W)
	assert_bool(c.gm.leave_stage(Route.Kind.WORLD_MAP).ok).is_true()
	assert_int(c.last().kind).override_failure_message("went to %s" % Route.kind_name(c.last().kind)).is_equal(Route.Kind.HUB)
	assert_dict(c.last().args).is_equal({"world_complete": {"script_id": STORY, "then": &"world_map"}})


## 흐름이 쓰이는 것은 한 번 — 허브에 다녀와 다른 스테이지를 깨도 다시 없다(완료 기록이 world_completed를 다시 만들지 않는다 — 규칙 5)
func test_the_flow_is_written_once() -> void:
	_declare(STORY, false)
	var c := _ctx()
	_to_hub(c)
	_to_result(c, S01, W)
	assert_bool(c.gm.leave_stage(Route.Kind.HUB).ok).is_true()
	c.finish()
	_to_result(c, S01, &"")
	assert_bool(c.gm.leave_stage(Route.Kind.HUB).ok).is_true()
	assert_dict(c.last().args).override_failure_message("the flow came back").is_equal({})


# ------------------------------------------------------------------------------------------------ ④ 버림

## T11 메인 메뉴 = 버림(DEBUG 1줄) — 메인 메뉴 Route 그대로 · 그 뒤 다시 들어가도 흐름 없음(다시 보기로 볼 수 있다)
func test_t11_main_menu_discards_the_flow() -> void:
	_declare(STORY, true)
	var c := _ctx()
	_to_hub(c)
	_to_result(c, S01, W)
	assert_bool(c.gm.leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
	assert_int(c.last().kind).is_equal(Route.Kind.MAIN_MENU)
	assert_dict(c.last().args).is_equal({})
	assert_str(String(c.gm.get_pending_world_complete())).is_equal("")
	assert_int(c.sink.consume_message(BokoLog.Level.DEBUG, &"scene", "world complete flow dropped")).is_greater_equal(1)
	c.finish()
	c.gm.open_world_map()
	c.finish()
	assert_bool(c.gm.enter_world(W).ok).is_true()
	assert_dict(c.last().args).is_equal({})


## T16 끝내기 = 버림(대기 값 지움 — 다음 실행에서 다시 틀지 않는다)
func test_t16_quit_discards_the_flow() -> void:
	_declare(STORY, false)
	var c := _ctx()
	_to_hub(c)
	_to_result(c, S01, W)
	c.gm.request_quit()
	assert_str(String(c.gm.get_pending_world_complete())).is_equal("")
	assert_array(c.platform.quit_codes).is_equal([0])


## T18 허브 전환 실패 → 월드맵 대체 경로(흐름 args 없음 — 대기 값은 이미 비었고 되살아나지 않는다)
func test_t18_failure_of_the_flow_hub_route_falls_back_without_the_flow() -> void:
	_declare(STORY, false)
	var c := _ctx()
	_to_hub(c)
	_to_result(c, S01, W)
	assert_bool(c.gm.next_stage().ok).is_true()
	c.gm.on_route_failed(c.gm.get_pending_route(), BokoError.make(&"marker_missing", "x"))
	assert_int(c.last().kind).is_equal(Route.Kind.WORLD_MAP)
	assert_bool(c.last().args.has("world_complete")).is_false()
	assert_str(String(c.gm.get_pending_world_complete())).is_equal("")
	assert_int(c.sink.consume_message(BokoLog.Level.WARN, &"scene", "route failed")).is_greater_equal(1)


# ------------------------------------------------------------------------------------------------ T6c 다시 보기

## WORLD_MAP(· P6-I0 CR-LG-5 HUB) · T6 입구 검사 그대로 · 완료 컷신 없음 = no_complete_cutscene · 완료 기록 없음 = not_completed(거절은 Route 0) ·
## 받으면 그 섬 HUB + args {play_cutscene, cutscene_trigger: world_complete} · reason replay_world_complete · 대기 값과 무관
func test_t6c_replay_world_complete_codes_and_route() -> void:
	var c := _ctx()
	c.gm.start()
	c.finish()
	c.gm.open_world_map()
	c.finish()
	var before: int = c.routes.size()
	assert_bool(c.gm.replay_world_complete(W).has_error_code(&"no_complete_cutscene")).is_true()
	_declare(STORY, true)
	assert_bool(c.gm.replay_world_complete(W).has_error_code(&"not_completed")).is_true()
	assert_bool(c.gm.replay_world_complete(&"beta_world").has_error_code(&"world_locked")).is_true()
	assert_bool(c.gm.replay_world_complete(&"nowhere").has_error_code(&"world_unknown")).is_true()
	assert_int(c.routes.size()).is_equal(before)
	c.save.data = {"progress": {"worlds": {String(W): {"unlocked": true, "completed": true, "first_entered_at": 100}}}}
	var r: Result = c.gm.replay_world_complete(W)
	assert_bool(r.ok).is_true()
	assert_object(r.value).is_same(c.last())
	assert_int(c.last().kind).is_equal(Route.Kind.HUB)
	assert_str(String(c.last().world_id)).is_equal(String(W))
	assert_dict(c.last().args).is_equal({"play_cutscene": STORY, "cutscene_trigger": &"world_complete"})
	assert_str(String(c.last().reason)).is_equal("replay_world_complete")
	assert_str(String(c.gm.get_pending_world_complete())).is_equal("")
	c.finish()
	assert_int(c.gm.get_state()).is_equal(F.HUB)
	# (P6-I0 CR-LG-5) 허브(일시정지 위 배움 노트 🎬 포함)에서도 — PAUSED를 지우고 같은 Route
	assert_bool(c.gm.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	assert_bool(c.gm.replay_world_complete(W).ok).is_true()
	assert_bool(c.gm.has_overlay(GameState.Overlay.PAUSED)).is_false()
	assert_dict(c.last().args).is_equal({"play_cutscene": STORY, "cutscene_trigger": &"world_complete"})
