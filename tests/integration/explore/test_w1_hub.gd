extends GdUnitTestSuite
## 모험섬(W1) 모듈 허브 조립(P4-H — 계획 ID 없음): world.json 대로 배치기(hub.props 28)·NPC(hub_anchor)·모험 게시판·바람길 정거장·허브 변화
## (state_props — 충돌 함께)·NPC 머리 위 표시(MissionService)·NPC 대화(새 미션 → 미션 패널 차례 · 잡담)·도착 자리(anchor)·미션 끝 대사(outro)·
## 첫 진입 길 안내. **실물**: WorldHubController + 실제 W1 모듈(ResModuleSource — world.json·hub.tscn·로캘)·HubProps·RigFactory(ResourceManager
##   실제 자산 키)·MissionService·ProgressionService·DialogueBox(허브가 직접 그린 것 — UIManager 등록은 P4-U).
## **대역**: TestServices(FakeClock·InMemory 저장·MemoryLogSink). 진행(미션 완료 등)은 시험이 SaveData 칸을 직접 채운다.

const W1: StringName = &"adventure_island"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"
const LUMI: StringName = &"adventure_island.npc_lumi"
const BAU: StringName = &"adventure_island.npc_bau"
const SOL: StringName = &"adventure_island.npc_sol"
const STATE_NODES: Array[String] = ["FlagWaving", "LumiMapOnTower", "BridgeFixed", "WindRoadRibbon", "BokoStatue", "BakerySmoke"]

var _sink: MemoryLogSink = null
var _services: AppServices = null
var _hubs: Array[WorldHubController] = []


func before_test() -> void:
	_sink = MemoryLogSink.new()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _sink,
			"config": TestServices.default_config("user://test/w1_hub/"),
			"module_sources": [ResModuleSource.new("res://modules")]})
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.modules.discover_all()
	_services.save.load_or_create()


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
	return hub


func _complete_missions(ids: Array[String]) -> void:
	var data: SaveData = _services.save.get_data()
	for m: String in ids:
		data.missions["adventure_island." + m] = {"state": "completed"}


func test_world_json_builds_the_hub_props_npcs_board_and_gate() -> void:
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	var report: Dictionary = hub.get_props_report()
	assert_int(int(report["placed"])).is_equal(28)
	assert_int(int(report["skipped"])).is_equal(0)
	assert_array(report["warnings"] as PackedStringArray).is_empty()
	# NPC = world.json npcs[].hub_anchor 마커 자리 · 절차 리그(world.json rig·appearance)
	var content: Node3D = hub.get_content()
	for pair: Array in [[LUMI, "NpcLumi"], [BAU, "NpcBau"], [SOL, "NpcSol"]]:
		var npc: NpcView = hub.get_npc(pair[0])
		assert_object(npc).override_failure_message("npc %s" % str(pair[0])).is_not_null()
		var marker: Node3D = content.find_child(String(pair[1]), true, false) as Node3D
		assert_bool(npc.global_position.is_equal_approx(marker.global_position)).is_true()
		assert_object(npc.get_rig()).is_not_null()
	assert_int(hub.get_npc_ids().size()).is_equal(3)
	# 게시판(hub.stage_board_anchor = MissionBoard)·정거장(WindRoadGate) 상호작용 — 몸은 소품이 그렸다(자리 표시 상자 없음)
	var board: ExploreObjectView = hub.get_board()
	var gate: ExploreObjectView = hub.get_gate()
	assert_object(board).is_not_null()
	assert_object(gate).is_not_null()
	assert_object(board.get_node_or_null(^"Body")).is_null()
	assert_bool(board.global_position.is_equal_approx((content.find_child("MissionBoard", true, false) as Node3D).global_position)).is_true()
	# 생성 지점 = hub.player_spawn
	assert_bool(hub.get_player().global_position.distance_to(Vector3.ZERO) < 0.6).is_true()
	# NPC 머리 위: 루미 = 새 미션(!) · 바우·솔 = 잠김(표시 없음)
	assert_str(String(hub.get_npc_indicator(LUMI))).is_equal("new")
	assert_str(hub.get_npc(LUMI).get_mark_view().texture.resource_path).contains("mark_new")
	assert_str(String(hub.get_npc_indicator(BAU))).is_equal("")
	assert_str(String(hub.get_npc_indicator(SOL))).is_equal("")


func test_state_props_follow_progress_with_collision() -> void:
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	var st: Dictionary = hub.get_state_props()
	for n: String in STATE_NODES:
		assert_bool(st.has(n)).override_failure_message("state prop %s" % n).is_true()
		assert_bool(bool(st[n])).is_false()
	var fixed: Node3D = hub.get_content().find_child("BridgeFixed", true, false) as Node3D
	assert_bool(fixed.visible).is_false()
	var shapes: Array[Node] = fixed.find_children("*", "CollisionShape3D", true, false)
	assert_int(shapes.size()).is_greater(0)
	for s: Node in shapes:
		assert_bool((s as CollisionShape3D).disabled).is_true()
	hub.teardown()
	# 미션 m01~m05 완료 + s10 완료 → 다시 들어오면 모두 보임(충돌 켜짐)
	_complete_missions(["m01", "m02", "m03", "m04", "m05"])
	_services.save.get_data().stages["adventure_island.s10"] = {"completed": true}
	var hub2: WorldHubController = _hub()
	await get_tree().process_frame
	var st2: Dictionary = hub2.get_state_props()
	for n: String in STATE_NODES:
		assert_bool(bool(st2[n])).override_failure_message("state prop %s after progress" % n).is_true()
	var fixed2: Node3D = hub2.get_content().find_child("BridgeFixed", true, false) as Node3D
	assert_bool(fixed2.visible).is_true()
	for s2: Node in fixed2.find_children("*", "CollisionShape3D", true, false):
		assert_bool((s2 as CollisionShape3D).disabled).is_false()


func test_new_mission_dialogue_then_mission_offer_and_idle_chat() -> void:
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	var offers: Array[MissionOffer] = []
	hub.mission_offer_ready.connect(func(o: MissionOffer) -> void: offers.append(o))
	var finished: Array = []
	hub.dialogue_finished.connect(func(n: StringName, m: StringName, s: bool) -> void: finished.append([n, m, s]))
	# 루미 = 새 미션 m01 → intro 3줄
	var box: DialogueBox = hub.talk_to(LUMI)
	assert_object(box).is_not_null()
	await get_tree().process_frame
	assert_array(box.get_line_keys()).is_equal(PackedStringArray(["adventure_island.mission.m01.intro.1",
			"adventure_island.mission.m01.intro.2", "adventure_island.mission.m01.intro.3"]))
	assert_str(String(hub.get_busy())).is_equal("dialogue")
	assert_bool(hub.get_player().is_input_enabled()).is_false()
	for i: int in range(6):   # 줄마다: 글자 다 보이기 → 다음
		box.advance()
	assert_array(finished).is_equal([[LUMI, &"adventure_island.m01", false]])
	assert_int(offers.size()).is_equal(1)
	assert_str(String(offers[0].state)).is_equal("available")
	assert_str(String(offers[0].next_stage_id)).is_equal("adventure_island.s01")
	assert_str(String(hub.get_busy())).is_equal("")
	assert_bool(hub.get_player().is_input_enabled()).is_true()
	# 바우 = 미션 잠김 → 잡담(idle_line_keys), 미션 패널 없음
	var chat: DialogueBox = hub.talk_to(BAU)
	assert_object(chat).is_not_null()
	await get_tree().process_frame
	assert_array(chat.get_line_keys()).is_equal(PackedStringArray(["adventure_island.npc.npc_bau.idle.1",
			"adventure_island.npc.npc_bau.idle.2"]))
	chat.skip()
	assert_int(offers.size()).is_equal(1)
	assert_array(finished[1]).is_equal([BAU, &"", true])


func test_board_and_gate_interactions_request_their_flows() -> void:
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	var used: Array[String] = []
	hub.board_used.connect(func() -> void: used.append("board"))
	hub.gate_used.connect(func() -> void: used.append("gate"))
	# 플레이어 상호작용(E — PlayerController.interacted가 고른 대상 id를 낸다)
	assert_str(String(hub.get_board().get_interactable().target_id)).is_equal(String(WorldHubController.BOARD_TARGET))
	hub.get_player().interacted.emit(WorldHubController.BOARD_TARGET)
	hub.get_player().interacted.emit(WorldHubController.GATE_TARGET)
	assert_array(used).is_equal(["board", "gate"])
	assert_object(hub.open_stage_select()).is_null()   # 탐험 HUD(UIManager)가 없으면 열지 않는다
	_sink.consume(BokoLog.Level.WARN, &"game")


func test_arrival_anchor_places_boko_in_front_of_the_npc() -> void:
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub({"anchor": &"NpcBau"})
	await get_tree().process_frame
	var bau: Node3D = hub.get_content().find_child("NpcBau", true, false) as Node3D
	var p: Vector3 = hub.get_player().global_position
	var flat := Vector3(p.x - bau.global_position.x, 0.0, p.z - bau.global_position.z)
	assert_float(flat.length()).is_equal_approx(WorldHubController.ANCHOR_STAND_OFF, 0.2)
	var facing: Vector3 = hub.get_player().get_facing()
	assert_float(facing.dot(-flat.normalized())).is_greater(0.9)   # 바우 쪽을 본다
	# 도착 자리에서 바로 말을 걸 수 있다(상호작용 대상 = 바우 — P4-I2 N-I2-01: 거리가 상호작용 한계와 같으면 잡히지 않았다)
	assert_float(WorldHubController.ANCHOR_STAND_OFF).is_less(PlayerTuning.INTERACT_DISTANCE)
	for i: int in range(6):
		await get_tree().physics_frame
	assert_str(String(hub.get_player().get_focus_target_id())).is_equal("adventure_island.npc_bau")


func test_mission_end_return_plays_outro_lines() -> void:
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub({"outro_mission": &"adventure_island.m01", "anchor": &"NpcLumi"})
	await get_tree().process_frame
	await get_tree().process_frame
	assert_str(String(hub.get_busy())).is_equal("dialogue")
	var layer: Node = hub.get_node(^"HubOverlays")
	var box: DialogueBox = null
	for c: Node in layer.get_children():
		if c is DialogueBox:
			box = c as DialogueBox
	assert_object(box).is_not_null()
	assert_array(box.get_line_keys()).is_equal(PackedStringArray(["adventure_island.mission.m01.outro.1"]))
	assert_str(String(box.get_mission_id())).is_equal("")


func test_first_entry_without_cutscene_shows_guide_for_five_seconds() -> void:
	_services.worlds.get_world(W1).world.hub_intro_cutscene = &""
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	assert_bool(hub.is_first_entry()).is_true()
	assert_bool(hub.is_guide_visible()).is_true()
	assert_str(String(hub.get_guide_target())).is_equal(String(LUMI))
	assert_int(hub.get_guide_dot_count()).is_greater(5)
	hub._process(WorldHubController.GUIDE_SEC + 0.1)
	assert_bool(hub.is_guide_visible()).is_false()
	# 미션 추적 카드처럼 켜고 끄기(시간 제한 없음)
	hub.toggle_guide()
	assert_bool(hub.is_guide_visible()).is_true()
	hub._process(10.0)
	assert_bool(hub.is_guide_visible()).is_true()
	hub.toggle_guide()
	assert_bool(hub.is_guide_visible()).is_false()



## PERFORMANCE_PLAN OFF-2(LK-T07 — P4-G CR-G2 ④): 카메라 시야 밖 NPC는 처리하지 않는다(can_process false), 안은 돈다. 충돌은 남는다. 컷신 동안은 모두 돈다
func test_offscreen_npcs_stop_processing_but_keep_collision() -> void:
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub()
	for i: int in range(3):
		await get_tree().process_frame
	var cam: Camera3D = hub.get_camera_controller().get_camera()
	var off: Array[NpcView] = []
	var on: Array[NpcView] = []
	for id: StringName in hub.get_npc_ids():
		var npc: NpcView = hub.get_npc(id)
		if cam.is_position_in_frustum(npc.global_position):
			on.append(npc)
		else:
			off.append(npc)
	assert_int(off.size()).override_failure_message("생성 지점(북쪽을 봄)에서 솔 할머니는 등 뒤 — 시야 밖 NPC가 있어야 한다").is_greater(0)
	assert_int(on.size()).is_greater(0)
	for npc: NpcView in off:
		assert_bool(npc.can_process()).override_failure_message("off-screen %s" % String(npc.npc_id)).is_false()
		var body: StaticBody3D = npc.get_node(^"Body") as StaticBody3D
		assert_int(body.disable_mode).is_equal(CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE)
	for npc2: NpcView in on:
		assert_bool(npc2.can_process()).is_true()
	# 컷신 동안은 모두 돈다(배우 이동 트윈이 멈추지 않게)
	assert_bool(hub.play_cutscene(&"opening", &"world_intro")).is_true()
	await get_tree().process_frame
	for id2: StringName in hub.get_npc_ids():
		assert_bool(hub.get_npc(id2).can_process()).is_true()
	hub.get_hook_host().skip_cutscene()


## args anchor = 생성 지점 이름이면 그 자리 그대로(이어하기 기본 — last_location.anchor = PlayerSpawn)
func test_arrival_anchor_equal_to_spawn_stays_on_spawn() -> void:
	_services.progression.mark_world_entered(W1)
	var hub: WorldHubController = _hub({"anchor": &"PlayerSpawn"})
	await get_tree().process_frame
	assert_float(hub.get_player().global_position.distance_to(hub.get_spawn_transform().origin)).is_less(0.6)
