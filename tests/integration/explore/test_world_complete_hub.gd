extends GdUnitTestSuite
## (P5-E1 — 흐름 시험, 계획 ID 없음) **허브 몫의 월드 완료 흐름**(ARCHITECTURE GM-8 · UI_UX_SPEC §2.4) + **허브 변화 hidden_when**(DATA_MODEL §8.2.2 v0.7.11):
##   · args world_complete {script_id, then} = ① 미션 대사(outro_mission) → ② 완료 컷신(trigger world_complete — 그려진 오버레이의 문맥) → 신호
##     world_complete_finished(world_id, then) 1회 · 탐험 HUD가 없으면(F6·시험) 허브에 머문다(흐름 요청 0)
##   · 훅 없음(선언만 — 디스크에 스크립트 없음) = 대체 카드(그려진 자막 키 차례) · finale만(컷신 선언 없음) = ②를 건너뜀
##   · 처음 온 섬이면 첫 진입 기록만(오프닝 없음) · 다시 보기 args {play_cutscene, cutscene_trigger} = 그 trigger로 틀고 머묾(신호 없음)
##   · hidden_when: 보임 = visible_when 충족(없으면 참) ∧ hidden_when 미충족(없으면 참) — 그려진 visible · 충돌 disabled
## 실물: WorldHubController · HookHost · ModuleScriptLoader · CutsceneOverlay·DialogueBox(허브가 직접 그린 것 — HUD 없음) · 실제 W1 허브 씬·자산·
##   오프닝 훅(디스크) · ModuleService·MissionService·ProgressionService. 대역: TestServices(InMemory 저장·FakeClock·MemoryLogSink) ·
##   시험 견본 월드 = W1 world.json completion만 바꾼 메모리 출처(world_complete_support.gd).

const Story := preload("res://tests/integration/ui/world_complete_support.gd")
const W1: StringName = &"adventure_island"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"
const M01: StringName = &"adventure_island.m01"
const S01: String = "adventure_island.s01"
const S02: String = "adventure_island.s02"

var _sink: MemoryLogSink = null
var _services: AppServices = null
var _hubs: Array[WorldHubController] = []
var _finished: Array = []


func _boot(opts: Dictionary) -> void:
	_sink = MemoryLogSink.new()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _sink,
			"config": TestServices.default_config("user://test/world_complete_hub/"),
			"module_sources": [Story.source(opts)]})
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.settings.set_locale("ko")      # 대체 카드 = 지금 언어 카탈로그의 키(기본 = OS 언어 — 시험 기계마다 다르다)
	_services.modules.discover_all()
	_services.save.load_or_create()
	assert_bool(_services.worlds.has_world(W1)).override_failure_message(str(_services.modules.get_report().to_dict())).is_true()


func after_test() -> void:
	for h: WorldHubController in _hubs:
		if is_instance_valid(h):
			h.teardown()
			h.queue_free()
	_hubs.clear()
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


func _flow(script_id: String, then: StringName) -> Dictionary:
	return {"world_complete": {"script_id": StringName(script_id), "then": then}}


# ------------------------------------------------------------------------------------------------ 흐름 순서

## ① 미션 대사(m01 outro — 그려진 대화 상자의 키) → ② 완료 컷신(오버레이 문맥 trigger = world_complete, 실제 오프닝 훅) → ⏭(Esc = handle_back) →
## 신호 1회(world_map) · 단계 done · HUD 없음 = 흐름 요청 0(허브에 머묾) · 진행 불변
func test_outro_then_the_complete_cutscene_then_the_signal_without_a_hud() -> void:
	_boot({"cutscene": "opening"})
	_services.progression.mark_world_entered(W1)
	var outro_keys: PackedStringArray = PackedStringArray(_services.worlds.get_world(W1).world.find_mission(M01).outro_keys)
	assert_int(outro_keys.size()).is_greater(0)
	var args: Dictionary = _flow("opening", &"world_map")
	args["outro_mission"] = M01
	var hub: WorldHubController = _hub(args)
	await _frames(3)
	assert_str(String(hub.get_world_complete_stage())).is_equal("outro")
	assert_str(String(hub.get_busy())).is_equal("dialogue")
	var box: DialogueBox = hub.find_child("HubOverlays", true, false).get_child(0) as DialogueBox
	assert_object(box).is_not_null()
	assert_array(box.get_line_keys()).is_equal(outro_keys)
	assert_array(_finished).is_empty()
	box.skip()
	await _frames(2)
	assert_str(String(hub.get_world_complete_stage())).is_equal("cutscene")
	assert_str(String(hub.get_busy())).is_equal("cutscene")
	var view: CutsceneOverlay = hub.get_cutscene_view()
	assert_object(view).is_not_null()
	assert_str(String(view.get_context().trigger)).override_failure_message("trigger %s" % view.get_context().trigger).is_equal("world_complete")
	assert_str(String(view.get_script_id())).is_equal("opening")
	assert_bool(hub.get_hook_host().is_cutscene_fallback()).is_false()   # 실제 훅
	assert_array(_finished).is_empty()
	var saved: String = JSON.stringify(_services.save.get_data().to_dict())
	assert_bool(hub.handle_back()).is_true()                                # Esc = 건너뛰기(오프닝 규칙과 같음)
	await _frames(2)
	assert_array(_finished).is_equal([[String(W1), "world_map"]])
	assert_str(String(hub.get_world_complete_stage())).is_equal("done")
	assert_object(hub.get_cutscene_view()).is_null()
	assert_bool(_services.game.is_transitioning()).override_failure_message("no HUD must stay in the hub").is_false()
	assert_str(JSON.stringify(_services.save.get_data().to_dict())).is_equal(saved)   # 흐름은 진행을 바꾸지 않는다(PS-1)


## 훅 없음(선언만 — 디스크에 파일 없음) = 대체 카드: 그려진 자막 키 = ending_card.1 → (넘기기) .2 → 끝 → 신호(ending). 오류 = HOOK_LOAD_FAILED 1(아이에게 표시 없음)
func test_missing_hook_plays_the_fallback_cards_then_signals_the_ending() -> void:
	_boot({"cutscene": Story.CARD_SCRIPT, "finale": true})
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub(_flow(Story.CARD_SCRIPT, &"ending"))
	await _frames(3)
	var view: CutsceneOverlay = hub.get_cutscene_view()
	assert_object(view).is_not_null()
	assert_bool(hub.get_hook_host().is_cutscene_fallback()).is_true()
	assert_bool(view.is_card_visible()).is_true()
	assert_str(view.get_line_key()).is_equal(Story.card_key(1))
	assert_str(String(view.get_context().trigger)).is_equal("world_complete")
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_LOAD_FAILED")).is_equal(1)
	for i: int in range(2):                                                # 첫 누름 = 남은 글자 · 둘째 = 다음 카드
		view.reveal_all()
		view.advance_requested.emit()
		await _frames(1)
		if i == 0:
			assert_str(view.get_line_key()).is_equal(Story.card_key(2))
	await _frames(2)
	assert_array(_finished).is_equal([[String(W1), "ending"]])
	assert_object(hub.get_cutscene_view()).is_null()


## finale만(completion.cutscene 선언 없음) = ② 건너뜀 — 컷신 없이 바로 신호(ending)
func test_finale_without_a_cutscene_skips_straight_to_the_end() -> void:
	_boot({"finale": true})
	_services.progression.mark_world_entered(W1)
	var started: Array[StringName] = []
	var hub: WorldHubController = _hub(_flow("", &"ending"))
	hub.cutscene_started.connect(func(s: StringName) -> void: started.append(s))
	await _frames(3)
	assert_array(started).is_empty()
	assert_object(hub.get_cutscene_view()).is_null()
	assert_array(_finished).is_equal([[String(W1), "ending"]])


## 처음 온 섬(첫 진입 기록 없음)에 흐름으로 오면 기록만 남기고 오프닝(world_intro)은 틀지 않는다 — 완료 컷신만
func test_first_arrival_records_the_entry_without_the_opening() -> void:
	_boot({"cutscene": Story.CARD_SCRIPT})
	assert_bool(_services.save.get_progress_view().get_world_record(W1).get("first_entered_at", null) == null).is_true()
	var hub: WorldHubController = _hub(_flow(Story.CARD_SCRIPT, &"world_map"))
	await _frames(3)
	assert_bool(_services.save.get_progress_view().get_world_record(W1).get("first_entered_at", null) != null) \
			.override_failure_message("the first entry was not recorded").is_true()
	assert_bool(hub.is_first_entry()).is_false()
	var view: CutsceneOverlay = hub.get_cutscene_view()
	assert_str(String(view.get_script_id())).override_failure_message("the opening played instead").is_equal(Story.CARD_SCRIPT)
	assert_str(String(view.get_context().trigger)).is_equal("world_complete")
	_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_LOAD_FAILED")
	hub.get_hook_host().skip_cutscene()
	await _frames(2)
	assert_array(_finished).is_equal([[String(W1), "world_map"]])


## 다시 보기(T6c args): trigger = world_complete로 틀고, 끝나도 신호·흐름 없음(허브에 머묾) — 오프닝 다시 보기 꼴 그대로(trigger 인수 없으면 world_intro)
func test_replay_args_play_with_the_given_trigger_and_stay() -> void:
	_boot({"cutscene": "opening"})
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub({"play_cutscene": &"opening", "cutscene_trigger": &"world_complete"})
	await _frames(3)
	assert_str(String(hub.get_cutscene_view().get_context().trigger)).is_equal("world_complete")
	hub.get_hook_host().skip_cutscene()
	await _frames(2)
	assert_array(_finished).is_empty()
	assert_str(String(hub.get_world_complete_stage())).is_equal("")
	var intro: WorldHubController = _hub({"play_cutscene": &"opening"})
	await _frames(3)
	assert_str(String(intro.get_cutscene_view().get_context().trigger)).is_equal("world_intro")


# ------------------------------------------------------------------------------------------------ hidden_when

## hidden_when만 · visible_when만 · 둘 다(나타났다가 사라짐) — 진행 단계마다 다시 들어와 그려진 visible·충돌을 본다
func test_hidden_when_hides_and_visible_when_shows_with_collision() -> void:
	var s01_done: Dictionary = {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": S01}]}
	var s02_done: Dictionary = {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": S02}]}
	_boot({"count": 12, "state_props": [
		{"node": "BridgeFixed", "visible_when": s01_done, "hidden_when": s02_done},   # s01 뒤 나타나고 s02 뒤 사라짐
		{"node": "FlagWaving", "hidden_when": s01_done},                              # 사라지는 변화(visible_when 없음)
		{"node": "BokoStatue", "visible_when": s01_done},                             # 옛 꼴 그대로
	]})
	_services.progression.mark_world_entered(W1)
	var want: Array = [
		[[], {"BridgeFixed": false, "FlagWaving": true, "BokoStatue": false}],
		[[S01], {"BridgeFixed": true, "FlagWaving": false, "BokoStatue": true}],
		[[S01, S02], {"BridgeFixed": false, "FlagWaving": false, "BokoStatue": true}],
	]
	for row: Array in want:
		for sid: String in row[0]:
			_services.save.get_data().stages[sid] = {"completed": true}
		var hub: WorldHubController = _hub({})
		await _frames(2)
		var expect: Dictionary = row[1]
		for n: Variant in expect.keys():
			var node: Node3D = hub.get_content().find_child(String(n), true, false) as Node3D
			var on: bool = bool(expect[n])
			var where: String = "%s after %s" % [String(n), str(row[0])]
			assert_bool(node.visible).override_failure_message(where + " drawn").is_equal(on)
			assert_bool(bool(hub.get_state_props()[String(n)])).override_failure_message(where).is_equal(on)
			for s: Node in node.find_children("*", "CollisionShape3D", true, false):
				assert_bool((s as CollisionShape3D).disabled).override_failure_message(where + " collision").is_equal(not on)
		hub.teardown()
