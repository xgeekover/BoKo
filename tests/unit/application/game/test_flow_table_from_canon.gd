extends GdUnitTestSuite
## (P8-N N5 — 계획 ID 없음, 회귀 시험) REQ-ARCH-012: 게임 흐름 전이표를 **정본에서 손으로 옮겨** 견준다(ARCHITECTURE 5.14.2절 T1~T20 · GM-1).
## test_game_manager.gd의 표 시험은 기대 값을 제품 상수 `GameManager.ALLOWED_FLOWS`에서 읽는다 — 상수를 잘못 바꾸면 시험의 기대도 같이 바뀌어
## 통과한다(R-γ 2차 5절). 여기 표(TABLE · PAUSED_TABLE · FALLBACK)는 제품 상수를 하나도 읽지 않는다. 정본이 바뀌면 이 표를 손으로 고친다.
## 한 칸 = (지금 있는 곳 × 호출) → [요청하는 화면, 끝난 뒤 Flow]. 적지 않은 칸 = 거절(bad_transition · 화면 요청 0 · 상태 · 세션 그대로).
## 실물: GameManager · WorldManager · StageManager · ModuleService · WorldRegistry. 대역: InMemoryModuleSource · StubSave · StubPlatform(flow_test_support.gd).

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const Kit := preload("res://tests/support/studio_kit.gd")
const F := GameState.Flow
const CANON: String = "res://docs/architecture/ARCHITECTURE.md"
## 정본 표의 줄 이름 전부 — 줄이 더해지면 test_the_canon_table_has_no_row_this_suite_does_not_know가 알린다
const ROWS: Array[String] = ["T1", "T1d", "T2", "T3", "T4", "T5", "T6", "T6c", "T6r", "T7", "T8", "T9", "T10", "T11", "T12", "T13", "T14",
		"T15", "T16", "T17", "T18", "T19", "T20"]
## 있는 곳: Flow 여섯 + 시험 씬(Flow는 main_menu — T7 · T12 · T14가 따로 다룬다)
## + 스튜디오 셋(0.4.0): 스튜디오 · 스튜디오 스테이지를 푸는 퍼즐 · 그 결과(Flow는 puzzle · result)
const PLACES: Array[String] = ["boot", "main_menu", "test_scene", "world_map", "hub", "puzzle", "result", "studio", "studio_puzzle", "studio_result"]
const NO_ROUTE: String = ""

## 호출 → {있는 곳: [Route, 다음 Flow]}. 이 시험의 저장 = 1탄 섬을 끝까지 깬 아이(모든 호출의 세부 조건이 채워져 있어 "흐름" 때문에만 거절된다)
const TABLE: Dictionary = {
	"start": {"boot": ["main_menu", "main_menu"]},                                                                       # T1
	"report_boot_failure": {"boot": ["boot_error", "boot"]},                                                             # T2
	"continue_game": {"main_menu": ["hub", "hub"], "test_scene": ["hub", "hub"]},                                        # T3
	"finish_first_run": {"main_menu": ["hub", "hub"], "test_scene": ["hub", "hub"]},                                     # T4
	"open_world_map": {"main_menu": ["world_map", "world_map"], "test_scene": ["world_map", "world_map"],
			"hub": ["world_map", "world_map"], "studio": ["world_map", "world_map"]},                                    # T5(+ T19에서 돌아가기)
	"open_studio": {"world_map": ["studio", "studio"]},                                                                  # T19
	"play_studio_stage": {"studio": ["puzzle", "puzzle"]},                                                               # T20
	"enter_world": {"world_map": ["hub", "hub"]},                                                                        # T6
	"replay_world_complete": {"world_map": ["hub", "hub"], "hub": ["hub", "hub"]},                                       # T6c
	"replay_world_intro": {"world_map": ["hub", "hub"], "hub": ["hub", "hub"]},                                          # T6r
	"enter_stage": {"world_map": ["puzzle", "puzzle"], "hub": ["puzzle", "puzzle"], "test_scene": ["puzzle", "puzzle"]}, # T7
	"stage_success": {"puzzle": [NO_ROUTE, "result"], "studio_puzzle": [NO_ROUTE, "result"]},                                                                   # T8
	"dismiss_result": {"result": [NO_ROUTE, "puzzle"], "studio_result": [NO_ROUTE, "puzzle"]},                                                                  # T9
	"next_stage": {"result": ["puzzle", "puzzle"], "studio_result": ["studio", "studio"]},                                                                      # T10
	"leave_to_hub": {"puzzle": ["hub", "hub"], "result": ["hub", "hub"], "studio_puzzle": ["studio", "studio"], "studio_result": ["studio", "studio"]},                                                # T11
	"leave_to_world_map": {"puzzle": ["world_map", "world_map"], "result": ["world_map", "world_map"], "studio_puzzle": ["studio", "studio"],
			"studio_result": ["studio", "studio"]},                  # T11
	"leave_to_main_menu": {"puzzle": ["main_menu", "main_menu"], "result": ["main_menu", "main_menu"], "studio_puzzle": ["main_menu", "main_menu"],
			"studio_result": ["main_menu", "main_menu"]},                  # T11
	"leave_to_puzzle": {},                                                                                               # T11 "to가 셋 밖"
	"back_to_main_menu": {"world_map": ["main_menu", "main_menu"], "hub": ["main_menu", "main_menu"],
			"test_scene": ["main_menu", "main_menu"]},                                                                   # T12
	"open_test_scene": {"main_menu": ["test_scene", "main_menu"], "test_scene": ["test_scene", "main_menu"]},            # T13
	"pause": {"hub": [NO_ROUTE, "hub"], "puzzle": [NO_ROUTE, "puzzle"], "result": [NO_ROUTE, "result"],
			"test_scene": [NO_ROUTE, "main_menu"], "studio_puzzle": [NO_ROUTE, "puzzle"], "studio_result": [NO_ROUTE, "result"]},   # T14
	"settings": {"main_menu": [NO_ROUTE, "main_menu"], "test_scene": [NO_ROUTE, "main_menu"], "world_map": [NO_ROUTE, "world_map"],
			"hub": [NO_ROUTE, "hub"], "puzzle": [NO_ROUTE, "puzzle"], "result": [NO_ROUTE, "result"], "studio": [NO_ROUTE, "studio"],
			"studio_puzzle": [NO_ROUTE, "puzzle"], "studio_result": [NO_ROUTE, "result"]},                               # T15
}
## T14 "일시정지 중 허용 흐름 호출 = T5 · T11 · T12 · T16 · T6r · T6c" — 그 밖의 흐름 호출은 일시정지 중 거절. 자리 = 일시정지할 수 있는 여섯 곳
const PAUSABLE: Array[String] = ["hub", "puzzle", "result", "test_scene", "studio_puzzle", "studio_result"]
const PAUSED_CALLS: Array[String] = ["open_world_map", "leave_to_hub", "leave_to_world_map", "leave_to_main_menu", "back_to_main_menu",
		"replay_world_intro", "replay_world_complete"]
## 일시정지 표에서 보지 않는 호출: 흐름 호출이 아닌 것(T8 평가 신호 · T14 · T15 덮개)
const NOT_FLOW_CALLS: Array[String] = ["stage_success", "pause", "settings"]
## T18: [떠난 곳, 호출] → 그 화면이 뜨지 못했을 때 요청하는 화면("quit3" = 종료 코드 3)
const FALLBACK: Array[Array] = [
	["world_map", "enter_world", "world_map"], ["main_menu", "finish_first_run", "world_map"],                           # HUB 실패
	["hub", "enter_stage", "hub"], ["world_map", "enter_stage", "world_map"], ["test_scene", "enter_stage", "main_menu"],
	["result", "next_stage", "hub"],                                                                                     # PUZZLE 실패 → 이전 Flow
	["main_menu", "open_world_map", "boot_error"], ["hub", "back_to_main_menu", "boot_error"],                           # WORLD_MAP · MAIN_MENU 실패
	["world_map", "open_studio", "world_map"], ["studio", "play_studio_stage", "studio"],                                # 스튜디오 실패
	["main_menu", "open_test_scene", "main_menu"], ["boot", "report_boot_failure", "quit3"],
]

var _registry: WorldRegistry
var _service: ModuleService


class Ctx:
	extends RefCounted
	var gm: GameManager
	var stages: StageManager
	var platform: Support.StubPlatform
	var sink: MemoryLogSink
	var log_: PackedStringArray = PackedStringArray()

	func on_route(r: Route) -> void:
		log_.append("route:" + Route.kind_name(r.kind))

	func on_overlay(o: GameState.Overlay, active: bool) -> void:
		log_.append("%s:%s" % [GameState.overlay_name(o), "on" if active else "off"])

	func on_closed(_id: StringName, reason: StringName) -> void:
		log_.append("closed:" + reason)

	func flow() -> String:
		return String(GameState.flow_name(gm.get_state()))

	func finish() -> void:
		gm.on_route_finished(gm.get_pending_route())


func before_test() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"order": 1, "stages": 3})
	var b: Dictionary = Support.boot([src])
	_registry = b["registry"]
	_service = b["service"]
	var w: WorldDefinition = _registry.get_world(&"alpha_world").world
	w.hub_intro_cutscene = &"opening"
	w.completion_cutscene = &"finale"


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


func _ctx() -> Ctx:
	var c := Ctx.new()
	var save := Support.StubSave.new()
	save.progress = true
	save.data = {"progress": {"last_location": {"world_id": "alpha_world", "anchor": "Gate"},
			"worlds": {"alpha_world": {"unlocked": true, "first_entered_at": 100, "completed": true}},
			"stages": {"alpha_world.s01": {"completed": true}, "alpha_world.s02": {"completed": true}, "alpha_world.s03": {"completed": true}}}}
	c.platform = Support.StubPlatform.new()
	c.sink = Support.new_sink()
	var logger: BokoLog = Support.logger(c.sink)
	var worlds := WorldManager.new(_registry, _service, save, FakeAssetLoader.new(), logger)
	c.stages = StageManager.new(_registry, null, null, save, null, null, null, null, logger)
	var cfg := AppConfig.new()
	cfg.profile = &"test"
	c.gm = GameManager.new(save, worlds, c.stages, MissionService.new(null, null, null, null), c.platform, logger, cfg)
	c.gm.route_requested.connect(c.on_route)
	c.gm.overlay_changed.connect(c.on_overlay)
	c.stages.stage_closed.connect(c.on_closed)
	return c


## BOOT에서 그 자리까지 걸어간다(가는 길도 표의 칸들이다)
func _at(place: String) -> Ctx:
	var c: Ctx = _ctx()
	var steps: Array = {"boot": [], "main_menu": ["start"], "test_scene": ["start", "open_test_scene"], "world_map": ["start", "open_world_map"],
			"hub": ["start", "open_world_map", "enter_world"], "puzzle": ["start", "open_world_map", "enter_world", "enter_stage"],
			"result": ["start", "open_world_map", "enter_world", "enter_stage", "stage_success"], "studio": ["start", "open_world_map", "open_studio"],
			"studio_puzzle": ["start", "open_world_map", "open_studio", "play_studio_stage"],
			"studio_result": ["start", "open_world_map", "open_studio", "play_studio_stage", "stage_success"]}[place]
	for s: String in steps:
		_call(c, s)
		if c.gm.get_pending_route() != null:
			c.finish()
	assert_str(c.flow()).override_failure_message("could not walk to %s" % place).is_equal(
			{"test_scene": "main_menu", "studio_puzzle": "puzzle", "studio_result": "result"}.get(place, place))
	c.log_.clear()
	return c


## 호출 하나 → 거절 코드("" = 받음). 반환값이 없는 호출(start · report_boot_failure · 평가 신호)은 "?"
func _call(c: Ctx, what: String) -> String:
	var r: Result = null
	match what:
		"start":
			c.gm.start()
			return "?"
		"report_boot_failure":
			c.gm.report_boot_failure(BokoError.make(&"core_data_missing", "x"))
			return "?"
		"stage_success":
			var res := StageResult.new()
			res.success = true
			res.stage_id = &"alpha_world.s01"
			c.stages.stage_evaluated.emit(res, null)
			return "?"
		"continue_game": r = c.gm.continue_game()
		"finish_first_run": r = c.gm.finish_first_run()
		"open_world_map": r = c.gm.open_world_map()
		"open_studio": r = c.gm.open_studio()
		"play_studio_stage": r = c.gm.play_studio_stage(Kit.parse(StudioStageBuilder.build(Kit.board(), "st_00000001", &"", &"", ["move_forward"], {})))
		"enter_world": r = c.gm.enter_world(&"alpha_world")
		"replay_world_complete": r = c.gm.replay_world_complete(&"alpha_world")
		"replay_world_intro": r = c.gm.replay_world_intro(&"alpha_world")
		"enter_stage": r = c.gm.enter_stage(&"alpha_world.s01")
		"dismiss_result": r = c.gm.dismiss_result()
		"next_stage": r = c.gm.next_stage()
		"leave_to_hub": r = c.gm.leave_stage(Route.Kind.HUB)
		"leave_to_world_map": r = c.gm.leave_stage(Route.Kind.WORLD_MAP)
		"leave_to_main_menu": r = c.gm.leave_stage(Route.Kind.MAIN_MENU)
		"leave_to_puzzle": r = c.gm.leave_stage(Route.Kind.PUZZLE)
		"back_to_main_menu": r = c.gm.back_to_main_menu()
		"open_test_scene": r = c.gm.open_test_scene("res://tests/manual/x.tscn")
		"pause": r = c.gm.set_overlay(GameState.Overlay.PAUSED, true)
		"settings": r = c.gm.set_overlay(GameState.Overlay.SETTINGS, true)
	assert_object(r).override_failure_message("unknown call %s" % what).is_not_null()
	return "" if r.ok else String(r.error.code)


func _routes(c: Ctx) -> Array[String]:
	var out: Array[String] = []
	for line: String in c.log_:
		if line.begins_with("route:"):
			out.append(line.trim_prefix("route:"))
	return out


## 한 칸을 본다. want = [Route, 다음 Flow], null = 거절이어야 함
func _check(c: Ctx, what: String, want: Variant, tag: String) -> void:
	var before: String = c.flow()
	var session: StageSession = c.stages.get_session()
	var code: String = _call(c, what)
	if what == "report_boot_failure" and want != null:
		assert_int(c.sink.consume(BokoLog.Level.ERROR, &"boot", &"core_data_missing")).override_failure_message(tag).is_equal(1)
	if want == null:
		if code != "?":
			assert_str(code).override_failure_message("%s must be refused, got \"%s\"" % [tag, code]).is_equal("bad_transition")
		assert_array(_routes(c)).override_failure_message("%s asked for a screen %s" % [tag, c.log_]).is_empty()
		assert_str(c.flow()).override_failure_message("%s changed the flow" % tag).is_equal(before)
		assert_object(c.stages.get_session()).override_failure_message("%s touched the open stage" % tag).is_same(session)
		assert_array(Array(c.log_)).override_failure_message("%s did something: %s" % [tag, c.log_]).is_empty()
		return
	if code != "?":
		assert_str(code).override_failure_message("%s must be allowed, got \"%s\"" % [tag, code]).is_empty()
	var route: String = want[0]
	var next: String = want[1]
	if route == NO_ROUTE:
		assert_array(_routes(c)).override_failure_message(tag).is_empty()
	else:
		assert_array(_routes(c)).override_failure_message(tag).is_equal([route])
		assert_str(c.flow()).override_failure_message("%s: the flow must wait for the screen (GM-1)" % tag).is_equal(before)
		c.finish()
	assert_str(c.flow()).override_failure_message(tag).is_equal(next)
	assert_bool(c.gm.is_transitioning()).override_failure_message(tag).is_false()


## 표의 모든 칸(호출 22 × 자리 10) — 받는 칸은 어느 화면 · 다음 Flow까지, 나머지는 거절
func test_every_cell_of_the_transition_table() -> void:
	for what: String in TABLE.keys():
		for place: String in PLACES:
			_check(_at(place), what, (TABLE[what] as Dictionary).get(place, null), "%s in %s" % [what, place])


## 일시정지 위에서: 정본이 적은 흐름 호출만 받고, 받으면 화면을 요청하기 전에 일시정지를 푼다(T14 떠나는 순서). 거절이면 일시정지 그대로
func test_every_flow_call_while_paused() -> void:
	for place: String in PAUSABLE:
		for what: String in TABLE.keys():
			if NOT_FLOW_CALLS.has(what):
				continue
			var c: Ctx = _at(place)
			assert_str(_call(c, "pause")).is_empty()
			c.log_.clear()
			var tag: String = "%s in paused %s" % [what, place]
			var want: Variant = (TABLE[what] as Dictionary).get(place, null) if PAUSED_CALLS.has(what) else null
			_check(c, what, want, tag)
			assert_bool(c.gm.has_overlay(GameState.Overlay.PAUSED)).override_failure_message(tag).is_equal(want == null)
			if want != null:
				var off: int = c.log_.find("paused:off")
				assert_int(off).override_failure_message("%s: %s" % [tag, c.log_]).is_greater(-1)
				assert_int(off).override_failure_message("%s: %s" % [tag, c.log_]).is_less(c.log_.find("route:%s" % want[0]))


## T16: 어디서든(일시정지 · 전환 중 포함) 끝낼 수 있다 — 종료 코드 0, 그 뒤에는 어떤 요청도 받지 않는다
func test_quit_is_possible_everywhere() -> void:
	for place: String in PLACES:
		for how: String in ["plain", "paused", "busy"]:
			var c: Ctx = _at(place)
			if how == "paused":
				if not PAUSABLE.has(place):
					continue
				_call(c, "pause")
			elif how == "busy":
				if not (TABLE["open_world_map"] as Dictionary).has(place):
					continue
				_call(c, "open_world_map")
			c.gm.request_quit()
			var tag: String = "quit from %s (%s)" % [place, how]
			assert_array(c.platform.quit_codes).override_failure_message(tag).is_equal([0])
			assert_object(c.stages.get_session()).override_failure_message(tag).is_null()
			c.log_.clear()
			for what: String in TABLE.keys():
				_call(c, what)
			assert_array(Array(c.log_)).override_failure_message("%s: still answers %s" % [tag, c.log_]).is_empty()


## T18: 화면이 뜨지 못하면 어디로 가는가
func test_where_a_failed_screen_falls_back_to() -> void:
	for row: Array in FALLBACK:
		before_test()                      # 섬이 "이번에는 못 들어감"으로 남지 않게 새로
		var c: Ctx = _at(row[0])
		_call(c, row[1])
		var tag: String = "%s from %s failed" % [row[1], row[0]]
		var failed: Route = c.gm.get_pending_route()
		assert_object(failed).override_failure_message(tag).is_not_null()
		if String(row[1]) == "report_boot_failure":
			c.sink.consume(BokoLog.Level.ERROR, &"boot", &"core_data_missing")
		c.log_.clear()
		c.gm.on_route_failed(failed, BokoError.make(&"load_failed", "x"))
		if String(row[2]) == "quit3":
			assert_array(c.platform.quit_codes).override_failure_message(tag).is_equal([3])
			assert_array(_routes(c)).override_failure_message(tag).is_empty()
			continue
		assert_array(_routes(c)).override_failure_message(tag).is_equal([row[2]])
		if failed.kind == Route.Kind.PUZZLE:
			assert_object(c.stages.get_session()).override_failure_message(tag).is_null()
		assert_array(c.platform.quit_codes).override_failure_message(tag).is_empty()


## 정본 표에 줄이 더해지거나 빠지면 알린다 — 그때 위 표를 정본을 보고 고친다(ROWS도)
func test_the_canon_table_has_no_row_this_suite_does_not_know() -> void:
	var text: String = FileAccess.get_file_as_string(CANON)
	var from: int = text.find("**전이표(정본)**")
	var to: int = text.find("| GM-1 |", from)
	assert_int(from).override_failure_message("the transition table left ARCHITECTURE 5.14.2").is_greater(-1)
	assert_int(to).is_greater(from)
	var rows: Array[String] = []
	for line: String in text.substr(from, to - from).split("\n"):
		if line.begins_with("| T"):
			rows.append(line.get_slice("|", 1).strip_edges())
	assert_array(rows).is_equal(ROWS)
