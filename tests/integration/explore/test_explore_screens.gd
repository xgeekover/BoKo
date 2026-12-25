extends GdUnitTestSuite
## 탐험 화면 3종 기능 시험(P4-H — 계획 ID 없음, E-8): 대화 상자 `dialogue`(WF-04 §2) · 컷신 띠 `cutscene`(WF-01 §3) · 탐험 HUD `explore_hud`(WF-04 §1).
## 누를 것 ≥ 64×64(UX-A01 몫) · 타자 효과·움직임 줄이기 · 넘기기·건너뛰기·Esc · HUD ↔ 허브 서로 찾기 · 컷신 동안 HUD 숨김 · 건너뛴 뒤 토스트 ·
## 미션 추적 카드. **실물**: 세 화면 씬(.tscn)·실제 카탈로그·W1 모듈·WorldHubController·MissionService. **대역**: TestServices(FakeClock·InMemory·
## MemoryLogSink). UIManager 없이 연다(화면 표 등록은 P4-U — 등록 뒤 셸 순회는 P4-U·P4-D 몫).

const W1: StringName = &"adventure_island"
const LUMI: StringName = &"adventure_island.npc_lumi"
const DIALOGUE: String = "res://presentation/hud/dialogue_box.tscn"
const CUTSCENE: String = "res://presentation/hud/cutscene_overlay.tscn"
const HUD: String = "res://presentation/hud/explore_hud.tscn"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"

var _sink: MemoryLogSink = null
var _services: AppServices = null
var _nodes: Array[Node] = []
var _toasts: Array[String] = []


func before_test() -> void:
	_sink = MemoryLogSink.new()
	_toasts.clear()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _sink,
			"config": TestServices.default_config("user://test/explore_screens/"),
			"module_sources": [ResModuleSource.new("res://modules")]})
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.modules.discover_all()
	_services.save.load_or_create()
	_services.localization.set_locale("ko")
	_services.events.toast_requested.connect(_on_toast)


func after_test() -> void:
	for n: Node in _nodes:
		if is_instance_valid(n):
			if n is WorldHubController:
				(n as WorldHubController).teardown()
			n.queue_free()
	_nodes.clear()
	await get_tree().process_frame
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())) \
			.is_empty()
	(_services.translation as GodotTranslationAdapter).clear()   # DT-6
	_services.dispose()


func _on_toast(key: String, _args: Dictionary) -> void:
	_toasts.append(key)


func _screen(path: String, args: Dictionary) -> Control:
	var node: Control = (load(path) as PackedScene).instantiate() as Control
	node.call("setup", _services, args)
	add_child(node)
	_nodes.append(node)
	return node


func _hub() -> WorldHubController:
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(_services, {"world_id": W1, "content_scene": load(W1_HUB) as PackedScene})
	add_child(hub)
	_nodes.append(hub)
	return hub


func _key(code: Key) -> InputEventKey:
	var k := InputEventKey.new()
	k.keycode = code
	k.pressed = true
	return k


func test_dialogue_box_types_advances_and_finishes() -> void:
	var lines := PackedStringArray(["adventure_island.mission.m01.intro.1", "adventure_island.mission.m01.intro.2"])
	var started: Array[int] = []
	var done: Array[bool] = []
	var box: DialogueBox = (load(DIALOGUE) as PackedScene).instantiate() as DialogueBox
	box.setup(_services, {"npc_id": LUMI, "line_keys": lines, "mission_id": &"adventure_island.m01"})
	box.line_started.connect(func(i: int, _k: String) -> void: started.append(i))
	box.finished.connect(func(s: bool) -> void: done.append(s))
	add_child(box)
	_nodes.append(box)
	await get_tree().process_frame
	assert_array(started).is_equal([0])
	assert_bool(box.get_next_button().custom_minimum_size.x >= 176.0 and box.get_next_button().custom_minimum_size.y >= 72.0).is_true()
	assert_bool(box.get_skip_button().custom_minimum_size.y >= 64.0).is_true()
	assert_bool(box.is_line_complete()).is_false()          # 타자 효과(초당 40자)
	box._unhandled_key_input(_key(KEY_SPACE))               # Space = 남은 글자 다 보이기
	assert_bool(box.is_line_complete()).is_true()
	box._unhandled_key_input(_key(KEY_ENTER))               # 다 보였으면 다음 줄
	assert_array(started).is_equal([0, 1])
	box.advance()
	box.advance()
	assert_array(done).is_equal([false])
	assert_bool(box.is_queued_for_deletion()).is_true()     # UIManager 없이 열었으면 스스로 닫힌다


func test_dialogue_box_skip_esc_and_reduce_motion() -> void:
	_services.settings.set_value(&"accessibility", &"reduce_motion", true)
	var done: Array[bool] = []
	var box: DialogueBox = _screen(DIALOGUE, {"npc_id": LUMI, "line_keys": PackedStringArray(["adventure_island.npc.npc_lumi.idle.1"]),
			"mission_id": &""}) as DialogueBox
	box.finished.connect(func(s: bool) -> void: done.append(s))
	await get_tree().process_frame
	assert_bool(box.is_line_complete()).is_true()           # 움직임 줄이기 = 한 번에
	assert_bool(box.handle_back()).is_true()                # Esc = 건너뛰기
	assert_array(done).is_equal([true])


## (그림 다듬기 — D-193) 대화 상자 얼굴 = 그 NPC의 3D 리그 초상: 몸 색 · 액세서리 = world.json, 표정 = set_emote, 글자가 나타나는 동안만 입을 움직인다,
## 움직임 줄이기 = 입 · 통통 없음(초상 장면 멈춤), 닫으면 3D 장면도 함께 사라진다
func test_dialogue_portrait_is_the_npc_rig_and_follows_emotes() -> void:
	var box: DialogueBox = _screen(DIALOGUE, {"npc_id": LUMI, "line_keys": PackedStringArray(["adventure_island.mission.m01.intro.1"]),
			"mission_id": &""}) as DialogueBox
	await get_tree().process_frame
	var face: PortraitView = box.find_child("Face", true, false) as PortraitView
	assert_object(face).is_not_null()
	var look: Dictionary = (_services.worlds.get_npc(LUMI).to_dict()["appearance"] as Dictionary)
	var rig: ProceduralNpcRig = face.get_rig() as ProceduralNpcRig
	assert_object(rig).override_failure_message("portrait has no rig").is_not_null()
	assert_str(rig.get_body_color().to_html(false)).is_equal(Color.html(String(look["body_color"])).to_html(false))
	assert_object(rig.get_cosmetic_node(&"accessory")).is_not_null()
	assert_bool(face.is_talking()).is_true()
	box.set_emote(LUMI, &"happy")
	assert_str(String(face.get_emote())).is_equal("happy")
	box.set_emote(LUMI, &"no_such_emote")
	assert_str(String(face.get_emote())).is_equal("neutral")
	box.advance()                                           # 글자 다 보이기 = 말 끝
	assert_bool(face.is_talking()).is_false()
	var viewport: SubViewport = face.find_children("*", "SubViewport", true, false)[0] as SubViewport
	assert_bool(viewport.own_world_3d).is_true()
	box.skip()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(is_instance_valid(viewport)).override_failure_message("portrait scene outlived the dialogue").is_false()
	_services.settings.set_value(&"accessibility", &"reduce_motion", true)
	var still: DialogueBox = _screen(DIALOGUE, {"npc_id": LUMI, "line_keys": PackedStringArray(["adventure_island.mission.m01.intro.1"]),
			"mission_id": &""}) as DialogueBox
	await get_tree().process_frame
	var calm: PortraitView = still.find_child("Face", true, false) as PortraitView
	assert_bool(calm.is_talking()).is_false()
	assert_int((calm.find_children("*", "SubViewport", true, false)[0] as SubViewport).process_mode).is_equal(Node.PROCESS_MODE_DISABLED)


## (D-193) 퍼즐 말풍선도 NPC를 넘겨받으면 같은 초상을 쓴다 — 같은 친구가 이어 말하면 다시 만들지 않고, 색만 받으면 예전 얼굴 배지
func test_npc_bubble_uses_the_portrait_when_it_knows_the_npc() -> void:
	var bubble := NpcBubble.new()
	add_child(bubble)
	_nodes.append(bubble)
	var npc: NpcDefinition = _services.worlds.get_npc(LUMI)
	bubble.say("adventure_island.mission.m01.intro.1", npc.name_key, Color.WHITE, npc, _services)
	await get_tree().process_frame
	var shown: PortraitView = bubble.find_child("Portrait", true, false) as PortraitView
	assert_object(shown).is_not_null()
	assert_object(shown.get_rig()).is_not_null()
	assert_bool((bubble.find_child("NpcFace", true, false) as Control).visible).is_false()
	bubble.say("adventure_island.mission.m01.intro.2", npc.name_key, Color.WHITE, npc, _services)
	assert_object(bubble.find_child("Portrait", true, false)).is_same(shown)
	bubble.say("adventure_island.mission.m01.intro.1", npc.name_key, Color.WHITE)
	assert_object(bubble.find_child("Portrait", true, false)).is_null()
	assert_bool((bubble.find_child("NpcFace", true, false) as Control).visible).is_true()


func test_cutscene_overlay_skip_button_reveal_and_card() -> void:
	var ctx := CutsceneContext.new()
	var ov: CutsceneOverlay = _screen(CUTSCENE, {"world_id": W1, "script_id": &"opening", "context": ctx}) as CutsceneOverlay
	await get_tree().process_frame
	assert_str(String(ov.get_script_id())).is_equal("opening")
	assert_object(ov.get_context()).is_same(ctx)
	var skip: Button = ov.get_skip_button()
	assert_bool(skip.custom_minimum_size.x >= 160.0 and skip.custom_minimum_size.y >= 64.0).is_true()
	var vp: Rect2 = ov.get_viewport_rect()
	assert_float(skip.get_global_rect().end.x).is_greater(vp.size.x - 200.0)   # 오른쪽 위
	assert_float(skip.get_global_rect().position.y).is_less(100.0)
	var skips: Array[int] = [0]
	var advances: Array[int] = [0]
	ov.skip_requested.connect(func() -> void: skips[0] += 1)
	ov.advance_requested.connect(func() -> void: advances[0] += 1)
	ov.show_line("", "adventure_island.cutscene.opening.1")
	assert_bool(ov.is_line_complete()).is_false()
	ov._unhandled_key_input(_key(KEY_SPACE))
	assert_bool(ov.is_line_complete()).is_true()
	assert_int(advances[0]).is_equal(0)                     # 첫 누름은 글자 보이기만(연타로 건너뛰기 없음)
	ov._unhandled_key_input(_key(KEY_SPACE))
	assert_int(advances[0]).is_equal(1)
	assert_int(skips[0]).is_equal(0)
	skip.pressed.emit()
	assert_bool(ov.handle_back()).is_true()                 # Esc
	assert_int(skips[0]).is_equal(2)
	ov.fade(true, 0.0)
	assert_float(ov.get_fade_alpha()).is_equal(1.0)
	ov.show_card(true)
	assert_bool(ov.is_card_visible()).is_true()


func test_explore_hud_finds_hub_hides_during_cutscene_and_tracks_mission() -> void:
	var hub: WorldHubController = _hub()       # 첫 진입 — 오프닝 컷신이 한 프레임 뒤 시작
	var hud: ExploreHud = _screen(HUD, {"world_id": W1}) as ExploreHud
	await get_tree().process_frame
	assert_object(hud.get_hub()).is_same(hub)
	assert_object(hub.get_ui_host()).is_same(hud)
	# 누를 것 ≥ 64×64 · 월드맵 160×64 · 추적 카드 440×88
	assert_bool(hud.get_pause_button().custom_minimum_size.x >= 64.0 and hud.get_pause_button().custom_minimum_size.y >= 64.0).is_true()
	assert_bool(hud.get_world_map_button().custom_minimum_size.x >= 160.0).is_true()
	assert_bool(hud.get_tracker_button().size.x >= 440.0 and hud.get_tracker_button().size.y >= 88.0).is_true()
	assert_object(hud.open_overlay(&"dialogue", {})).is_null()   # UIManager 없이 = 허브가 직접 그린다
	# 컷신 동안 숨김 → 건너뛰면 다시 보임 + 토스트 "섬 카드에서 다시 볼 수 있어"
	assert_bool(hub.get_hook_host().is_cutscene_playing()).is_true()
	assert_bool(hud.visible).is_false()
	hub.get_hook_host().skip_cutscene()
	assert_bool(hud.visible).is_true()
	assert_array(_toasts).contains([ExploreHud.KEY_STORY_REPLAY])
	assert_bool(hud.is_controls_card_visible()).is_true()   # 첫 방문 조작 안내
	# 미션 추적: 없으면 ! 친구 찾기 → m01 수락 뒤 제목·0/2
	assert_bool(hud.tracked_mission().is_empty()).is_true()
	assert_bool(_services.missions.accept(&"adventure_island.m01").ok).is_true()
	hud.refresh()
	var t: Dictionary = hud.tracked_mission()
	assert_str(String(t["title_key"])).is_equal("adventure_island.mission.m01.title")
	assert_int(int(t["done"])).is_equal(0)
	assert_int(int(t["total"])).is_equal(2)
	# 추적 카드 = 길 안내 켜기/끄기
	hub.hide_guide()
	hud.get_tracker_button().pressed.emit()
	assert_bool(hub.is_guide_visible()).is_true()
	hud.get_tracker_button().pressed.emit()
	assert_bool(hub.is_guide_visible()).is_false()


func test_hud_created_before_the_hub_binds_when_the_hub_enters() -> void:
	_services.progression.mark_world_entered(W1)
	var hud: ExploreHud = _screen(HUD, {"world_id": W1}) as ExploreHud
	await get_tree().process_frame
	assert_object(hud.get_hub()).is_null()
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	assert_object(hud.get_hub()).is_same(hub)
	assert_bool(hud.visible).is_true()
	assert_bool(hud.is_controls_card_visible()).is_false()   # 첫 방문이 아니다
