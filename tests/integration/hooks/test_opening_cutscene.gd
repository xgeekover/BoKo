extends GdUnitTestSuite
## W1 오프닝 컷신 연결(P4-H — 계획 ID 없음): world.json hub.intro_cutscene "opening" + manifest scripts + scripts/opening_cutscene.gd(CutsceneHook,
## schedule 사슬)가 실제 허브에서 끝까지 돈다 · 건너뛰기 · 첫 진입 1회 · 다시 보기 · 훅을 쓸 수 없을 때 Core 기본 그림 카드 + 자막 키 차례(Q-P4-9) ·
## 컷신 배우 core.rig.tangly(Q-P4-18 — 컷신 동안만) · 움직임 줄이기 때 한 번 터지는 효과 건너뜀(UX-R20 · N-W08).
## **실물**: WorldHubController + W1 허브 씬 + 제품 HookHost·ModuleScriptLoader(기본 스캐너 = P4-K 실제 S-4 검사)·CutsceneOverlay(허브가 직접 그린 것 —
##   UIManager 등록은 P4-U)·실제 W1 모듈 등록(ResModuleSource)·ProgressionService.mark_world_entered·실제 카탈로그(ko).
## **대역**: TestServices(FakeClock — advance + HookHost.tick로 시간을 흘린다, InMemory 저장·MemoryLogSink).

const W1: StringName = &"adventure_island"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"
const LUMI: StringName = &"adventure_island.npc_lumi"

var _clock: FakeClock = null
var _sink: MemoryLogSink = null
var _services: AppServices = null
var _hubs: Array[WorldHubController] = []
var _ended: Array = []


class FxHook extends HubPresentationHook:
	var results: Array[bool] = []

	func on_hub_entered(hub: HubFacade, _progress: HubProgressView) -> void:
		results.append(hub.spawn_effect(&"core.fx.sparkle", &"Fountain"))


class FxLoader extends ModuleScriptLoader:
	var hook: ModuleScriptHook = null

	func instantiate(_root: String, _trust: StringName, decl: ModuleScriptDecl, expected_hook: StringName) -> ModuleScriptHook:
		return hook if decl != null and decl.hook == expected_hook else null


func before_test() -> void:
	_clock = FakeClock.new()
	_sink = MemoryLogSink.new()
	_ended.clear()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "clock": _clock, "log": _sink,
			"config": TestServices.default_config("user://test/opening_cutscene/"),
			"module_sources": [ResModuleSource.new("res://modules")]})
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.modules.discover_all()
	_services.save.load_or_create()
	_services.localization.set_locale("ko")


func after_test() -> void:
	for h: WorldHubController in _hubs:
		if is_instance_valid(h):
			h.teardown()
			h.queue_free()
	_hubs.clear()
	await get_tree().process_frame
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())) \
			.is_empty()
	(_services.translation as GodotTranslationAdapter).clear()   # DT-6
	_services.dispose()


func _hub(extra: Dictionary = {}) -> WorldHubController:
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	var args: Dictionary = {"world_id": W1, "content_scene": load(W1_HUB) as PackedScene}
	args.merge(extra, true)
	hub.setup(_services, args)
	add_child(hub)
	_hubs.append(hub)
	hub.cutscene_ended.connect(_on_ended)
	return hub


func _on_ended(script_id: StringName, skipped: bool) -> void:
	_ended.append([script_id, skipped])


## FakeClock을 step ms씩 흘리며 HookHost를 돌린다 — 컷신이 끝나거나 limit ms가 지나면 멈춤. 흘린 ms를 돌려준다
func _run(hub: WorldHubController, step: int, limit: int) -> int:
	var host: HookHost = hub.get_hook_host()
	var spent: int = 0
	while host.is_cutscene_playing() and spent < limit:
		_clock.advance(step)
		spent += step
		host.tick()
	return spent


func _overlay(hub: WorldHubController) -> CutsceneOverlay:
	var layer: Node = hub.get_node_or_null(^"HubOverlays")
	if layer == null:
		return null
	for c: Node in layer.get_children():
		if c is CutsceneOverlay and not c.is_queued_for_deletion():
			return c as CutsceneOverlay
	return null


func test_first_entry_plays_the_real_opening_to_the_end() -> void:
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	var host: HookHost = hub.get_hook_host()
	assert_bool(hub.is_first_entry()).is_true()
	assert_bool(_services.save.get_progress_view().get_world_record(W1).get("first_entered_at", null) != null).is_true()
	assert_bool(host.is_cutscene_playing()).is_true()
	assert_bool(host.is_cutscene_fallback()).is_false()        # 실제 훅(오프닝 스크립트)
	assert_str(String(hub.get_busy())).is_equal("cutscene")
	assert_bool(hub.get_player().is_input_enabled()).is_false()
	var ov: CutsceneOverlay = _overlay(hub)
	assert_object(ov).is_not_null()
	assert_str(ov.get_line_key()).is_equal("adventure_island.cutscene.opening.1")
	var lumi_home: Vector3 = hub.get_npc(LUMI).global_position
	# 장면 둘: 컷신 배우 탱글이(core.rig.tangly)를 Core가 만들었다
	_clock.advance(5600)
	host.tick()
	var actors: Array[Node] = hub.find_children("CutsceneActor*", "Node3D", false, false)
	assert_int(actors.size()).is_equal(1)
	var spent: int = 5600 + _run(hub, 250, 60000)
	assert_bool(host.is_cutscene_playing()).is_false()
	# 30~40 s · 자막 키 1~6 차례 · 끝까지(건너뛰지 않음)
	assert_int(spent).is_between(30000, 40000)
	var expect := PackedStringArray()
	for n: int in range(1, 7):
		expect.append("adventure_island.cutscene.opening.%d" % n)
	assert_array(host.get_line_log()).is_equal(expect)
	assert_array(_ended).is_equal([[&"opening", false]])
	# 끝: 컷신 배우 지움 · 루미 제자리 · 조작 돌아옴 · 오버레이 닫힘 · 첫 진입 길 안내(루미 — 새 미션 !)
	await get_tree().process_frame
	assert_int(hub.find_children("CutsceneActor*", "Node3D", false, false).size()).is_equal(0)
	assert_bool(hub.get_npc(LUMI).global_position.is_equal_approx(lumi_home)).is_true()
	assert_str(String(hub.get_busy())).is_equal("")
	assert_bool(hub.get_player().is_input_enabled()).is_true()
	assert_object(_overlay(hub)).is_null()
	assert_bool(hub.is_guide_visible()).is_true()
	assert_str(String(hub.get_guide_target())).is_equal(String(LUMI))
	assert_array(_sink.find(BokoLog.Level.WARN, &"module", &"HOOK_FACADE_REJECTED")).is_empty()   # 파사드 거부 0(마커·배우·키가 모두 맞다)


func test_skip_at_first_frame_ends_at_once_and_entry_is_recorded_once() -> void:
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	var ov: CutsceneOverlay = _overlay(hub)
	assert_object(ov).is_not_null()
	var skip: Button = ov.get_skip_button()
	assert_bool(skip.custom_minimum_size.x >= 160.0 and skip.custom_minimum_size.y >= 64.0).is_true()
	skip.pressed.emit()
	assert_bool(hub.get_hook_host().is_cutscene_playing()).is_false()
	assert_array(_ended).is_equal([[&"opening", true]])
	assert_array(hub.get_hook_host().get_line_log()).is_equal(PackedStringArray(["adventure_island.cutscene.opening.1"]))
	assert_bool(hub.is_guide_visible()).is_true()
	# 다시 들어오면 첫 진입이 아니다 — 컷신 없음
	hub.teardown()
	var again: WorldHubController = _hub()
	await get_tree().process_frame
	assert_bool(again.is_first_entry()).is_false()
	assert_bool(again.get_hook_host().is_cutscene_playing()).is_false()
	assert_str(String(again.get_busy())).is_equal("")


## BUG-0142: 컷신이 끝나고(끝까지 · 건너뜀 · 재생 중 떠남) 섬을 떠나면 컷신 스크립트가 남지 않는다 — 스크립트는 받은 파사드를 쥐고(_cs), 파사드는 세션을,
## 세션은 스크립트를 쥐어 고리가 남던 자리
## @test-id BUG-0142
func test_cutscene_script_is_gone_after_the_island() -> void:
	for how: String in ["finished", "skipped", "left while playing"]:
		await _leave_and_expect_no_script(how)
		await after_test()                                         # 새 저장 — 컷신은 섬에 처음 들어갈 때만 돈다
		before_test()


func _leave_and_expect_no_script(how: String) -> void:
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	var host: HookHost = hub.get_hook_host()
	assert_bool(host.is_cutscene_playing()).override_failure_message("no cutscene: " + how).is_true()
	assert_bool(host.is_cutscene_fallback()).is_false()
	var session: HookSession = host.get(&"_cutscene") as HookSession
	var script: WeakRef = weakref(session.hook)
	var kept: WeakRef = weakref(session)
	session = null
	assert_bool(script.get_ref() != null).is_true()                # assert_object는 받은 객체를 쥐고 있어 쓰지 않는다
	match how:
		"finished":
			_run(hub, 250, 60000)
			assert_bool(host.is_cutscene_playing()).is_false()
		"skipped":
			host.skip_cutscene()
	host = null
	hub.teardown()
	await get_tree().process_frame
	assert_bool(script.get_ref() == null).override_failure_message("cutscene script still alive: " + how).is_true()
	assert_bool(kept.get_ref() == null).override_failure_message("cutscene session still alive: " + how).is_true()


func test_replay_plays_without_touching_first_entry() -> void:
	_services.progression.mark_world_entered(W1)
	var before: Variant = _services.save.get_progress_view().get_world_record(W1).get("first_entered_at", null)
	var hub: WorldHubController = _hub({"play_cutscene": &"opening"})
	await get_tree().process_frame
	assert_bool(hub.get_hook_host().is_cutscene_playing()).is_true()
	_run(hub, 500, 60000)
	assert_array(_ended).is_equal([[&"opening", false]])
	assert_bool(hub.is_first_entry()).is_false()
	assert_bool(hub.is_guide_visible()).is_false()
	assert_that(_services.save.get_progress_view().get_world_record(W1).get("first_entered_at", null)).is_equal(before)


func test_hook_unavailable_falls_back_to_core_card_with_subtitle_keys() -> void:
	_services.worlds.get_world(W1).manifest.scripts.clear()   # 데이터는 컷신을 선언했는데 훅을 쓸 수 없음
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	var host: HookHost = hub.get_hook_host()
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_LOAD_FAILED")).is_equal(1)
	assert_bool(host.is_cutscene_playing()).is_true()
	assert_bool(host.is_cutscene_fallback()).is_true()
	var ov: CutsceneOverlay = _overlay(hub)
	assert_bool(ov.is_card_visible()).is_true()
	assert_str(ov.get_line_key()).is_equal("adventure_island.cutscene.opening.1")
	# 클릭으로 글자를 다 본 뒤 한 번 더 = 다음 카드(대체 경로만)
	ov.reveal_all()
	ov.advance_requested.emit()
	assert_str(ov.get_line_key()).is_equal("adventure_island.cutscene.opening.2")
	# 나머지는 5 s마다 — 6장 뒤 끝
	_run(hub, 500, 60000)
	assert_array(host.get_line_log()).is_equal(host.fallback_keys(W1, &"opening"))
	assert_int(host.get_line_log().size()).is_equal(6)
	assert_array(_ended).is_equal([[&"opening", false]])


func test_reduce_motion_skips_one_shot_effects() -> void:
	_services.progression.mark_world_entered(W1)
	_services.settings.set_value(&"accessibility", &"reduce_motion", true)
	var rw: RegisteredWorld = _services.worlds.get_world(W1)
	rw.manifest.scripts.append(ModuleScriptDecl.from_dict({"script_id": "fx_demo", "hook": "hub_presentation",
			"path": "scripts/fx_demo.gd"}).value)
	rw.world.hub_presentation_hook = &"fx_demo"
	var loader := FxLoader.new()
	var hook := FxHook.new()
	loader.hook = hook
	var host := HookHost.new()
	host.setup(_services, loader)
	var hub: WorldHubController = _hub({"hook_host": host})
	await get_tree().process_frame
	assert_array(hook.results).is_equal([true])   # 요청은 받아들이되
	var fountain: Node = hub.get_content().find_child("Fountain", true, false)
	assert_int(fountain.find_children("HookFx*", "", false, false).size()).is_equal(0)   # 그리지 않는다
