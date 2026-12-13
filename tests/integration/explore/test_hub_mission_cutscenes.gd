extends GdUnitTestSuite
## (P6-EX — 보조 시험, 계획 ID 없음) 미션 시작·끝 컷신(MODULE_SYSTEM §6.2 "미션 수락 직후 / 미션 완료 직후" — `missions[].intro_cutscene`/`outro_cutscene`,
## CutsceneContext.trigger mission_intro · mission_outro):
##   · start_mission(미션 패널이 args start_mission으로 받는 것 — CR-EX-1): 처음 받는 미션 = 수락(저장) → 컷신(그려진 오버레이 문맥 trigger·mission_id) →
##     Esc 건너뛰기 → 그 스테이지로 흐름 요청(Route PUZZLE) · 컷신 선언 없음 = 바로 스테이지 · 이미 받은 미션 = 컷신 없이 스테이지
##   · 미션 끝(args outro_mission): 완료 대사 → 미션 끝 컷신(trigger mission_outro) → 보코는 NPC 앞 그대로(시작 지점으로 옮기지 않음) ·
##     월드 완료 흐름이면 → 완료 컷신(world_complete) → 신호
## **실물**: WorldHubController · HookHost(실제 W1 오프닝 훅을 미션 컷신 자리에) · CutsceneOverlay·DialogueBox(허브가 그린 것) · GameManager(흐름 —
##   이 시험이 route_requested를 받아 곧바로 on_route_finished: SceneManager 대역) · MissionService · ProgressionService.
## **대역**: TestServices(InMemory 저장 · FakeClock · MemoryLogSink) · 견본 월드 = W1 메모리 사본(world_complete_support.gd) + m01 컷신 필드 패치.

const Story := preload("res://tests/integration/ui/world_complete_support.gd")
const W1: StringName = &"adventure_island"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"
const M01: StringName = &"adventure_island.m01"
const S01: StringName = &"adventure_island.s01"
const LUMI: StringName = &"adventure_island.npc_lumi"

var _sink: MemoryLogSink = null
var _services: AppServices = null
var _hubs: Array[WorldHubController] = []
var _routes: Array[Route] = []
var _finished: Array = []


func _boot(intro: String, outro: String, story: Dictionary = {}) -> void:
	_sink = MemoryLogSink.new()
	var src: InMemoryModuleSource = Story.source(story)
	var patches: Array = []
	if intro != "":
		patches.append({"op": "add", "file": "world.json", "path": "/missions/0/intro_cutscene", "value": intro})
	if outro != "":
		patches.append({"op": "add", "file": "world.json", "path": "/missions/0/outro_cutscene", "value": outro})
	if not patches.is_empty():
		assert_bool(ModuleFixturePatcher.apply(src, Story.W1, patches).ok).is_true()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _sink,
			"config": TestServices.default_config("user://test/hub_mission_cutscenes/"), "module_sources": [src]})
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.settings.set_locale("ko")
	_services.modules.discover_all()
	_services.save.load_or_create()
	assert_bool(_services.worlds.has_world(W1)).override_failure_message(str(_services.modules.get_report().to_dict())).is_true()
	_services.progression.mark_world_entered(W1)
	_services.game.route_requested.connect(_on_route)


func _on_route(route: Route) -> void:
	_routes.append(route)
	_services.game.on_route_finished(route)              # SceneManager 대역 — 곧바로 도착


## 흐름을 허브까지(T1 → T5 → T6) — enter_stage가 허용되는 Flow
func _to_hub_flow() -> void:
	_services.game.start()
	assert_bool(_services.game.open_world_map().ok).is_true()
	assert_bool(_services.game.enter_world(W1).ok).is_true()
	assert_int(_services.game.get_state()).is_equal(GameState.Flow.HUB)
	_routes.clear()


func after_test() -> void:
	for h: WorldHubController in _hubs:
		if is_instance_valid(h):
			h.teardown()
			h.queue_free()
	_hubs.clear()
	_routes.clear()
	_finished.clear()
	await get_tree().process_frame
	if _services != null:
		assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())) \
				.is_empty()
		(_services.translation as GodotTranslationAdapter).clear()
		_services.dispose()
	_services = null


func _hub(extra: Dictionary) -> WorldHubController:
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	var args: Dictionary = {"world_id": W1, "content_scene": load(W1_HUB) as PackedScene}
	args.merge(extra, true)
	hub.setup(_services, args)
	hub.world_complete_finished.connect(func(w: StringName, then: StringName) -> void: _finished.append([String(w), String(then)]))
	add_child(hub)
	_hubs.append(hub)
	return hub


func _frames(n: int) -> void:
	for i: int in range(n):
		await get_tree().process_frame


func _puzzle_routes() -> Array[String]:
	var out: Array[String] = []
	for r: Route in _routes:
		if r.kind == Route.Kind.PUZZLE:
			out.append(String(r.stage_id))
	return out


# ------------------------------------------------------------------------------------------------ 미션 시작
func test_start_mission_plays_the_intro_cutscene_then_enters_the_stage() -> void:
	_boot("opening", "")
	_to_hub_flow()
	var hub: WorldHubController = _hub({})
	await _frames(3)
	assert_str(String(_services.missions.mission_state(M01))).is_equal("available")
	assert_bool(hub.start_mission(M01, S01)).is_true()
	assert_str(String(_services.missions.mission_state(M01))).is_equal("accepted")   # 수락은 컷신 전(저장 — 서비스)
	assert_str(String(hub.get_busy())).is_equal("cutscene")
	var view: CutsceneOverlay = hub.get_cutscene_view()
	assert_object(view).is_not_null()
	assert_str(String(view.get_context().trigger)).is_equal("mission_intro")
	assert_str(String(view.get_context().mission_id)).is_equal(String(M01))
	assert_str(String(view.get_script_id())).is_equal("opening")
	assert_array(_puzzle_routes()).is_empty()                                          # 컷신이 끝나기 전에는 스테이지로 가지 않는다
	assert_str(String(hub.get_pending_stage())).is_equal(String(S01))
	assert_bool(hub.handle_back()).is_true()                                           # Esc = 건너뛰기
	await _frames(2)
	assert_array(_puzzle_routes()).is_equal([String(S01)])
	assert_object(hub.get_cutscene_view()).is_null()
	assert_str(String(hub.get_pending_stage())).is_equal("")


func test_start_mission_without_a_cutscene_enters_at_once() -> void:
	_boot("", "")
	_to_hub_flow()
	var hub: WorldHubController = _hub({})
	await _frames(3)
	var started: Array[StringName] = []
	hub.cutscene_started.connect(func(s: StringName) -> void: started.append(s))
	assert_bool(hub.start_mission(M01, S01)).is_true()
	assert_array(started).is_empty()
	assert_array(_puzzle_routes()).is_equal([String(S01)])


## 이미 받은 미션(이어서 하기) = 수락 직후가 아니다 → 컷신 없이 스테이지
func test_start_mission_already_accepted_skips_the_cutscene() -> void:
	_boot("opening", "")
	assert_bool(_services.missions.accept(M01).ok).is_true()
	_to_hub_flow()
	var hub: WorldHubController = _hub({})
	await _frames(3)
	assert_bool(hub.start_mission(M01, S01)).is_true()
	assert_object(hub.get_cutscene_view()).is_null()
	assert_array(_puzzle_routes()).is_equal([String(S01)])


# ------------------------------------------------------------------------------------------------ 미션 끝
func test_mission_end_plays_outro_lines_then_the_outro_cutscene() -> void:
	_boot("", "opening")
	var hub: WorldHubController = _hub({"outro_mission": M01, "anchor": &"NpcLumi"})
	await _frames(3)
	assert_str(String(hub.get_busy())).is_equal("dialogue")
	var box: DialogueBox = hub.find_child("HubOverlays", true, false).get_child(0) as DialogueBox
	assert_array(box.get_line_keys()).is_equal(PackedStringArray(_services.worlds.get_world(W1).world.find_mission(M01).outro_keys))
	var at: Vector3 = hub.get_player().global_position
	box.skip()
	await _frames(2)
	assert_str(String(hub.get_busy())).is_equal("cutscene")
	var view: CutsceneOverlay = hub.get_cutscene_view()
	assert_str(String(view.get_context().trigger)).is_equal("mission_outro")
	assert_str(String(view.get_context().mission_id)).is_equal(String(M01))
	hub.get_hook_host().skip_cutscene()
	await _frames(2)
	assert_str(String(hub.get_busy())).is_equal("")
	assert_float(hub.get_player().global_position.distance_to(at)).is_less(0.3)     # NPC 앞 그대로(시작 지점으로 옮기지 않음)
	assert_array(_finished).is_empty()


## 월드 완료 흐름: ① 완료 대사 → ② 미션 끝 컷신(mission_outro) → ③ 완료 컷신(world_complete) → 신호 1회
func test_world_complete_flow_puts_the_mission_outro_cutscene_before_the_complete_cutscene() -> void:
	_boot("", "opening", {"cutscene": "opening"})
	var hub: WorldHubController = _hub({"outro_mission": M01, "world_complete": {"script_id": &"opening", "then": &"world_map"}})
	await _frames(3)
	assert_str(String(hub.get_world_complete_stage())).is_equal("outro")
	(hub.find_child("HubOverlays", true, false).get_child(0) as DialogueBox).skip()
	await _frames(2)
	assert_str(String(hub.get_cutscene_view().get_context().trigger)).is_equal("mission_outro")
	assert_str(String(hub.get_world_complete_stage())).is_equal("outro")
	hub.get_hook_host().skip_cutscene()
	await _frames(2)
	assert_str(String(hub.get_world_complete_stage())).is_equal("cutscene")
	assert_str(String(hub.get_cutscene_view().get_context().trigger)).is_equal("world_complete")
	assert_array(_finished).is_empty()
	hub.get_hook_host().skip_cutscene()
	await _frames(2)
	assert_array(_finished).is_equal([[String(W1), "world_map"]])
