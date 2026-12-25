extends GdUnitTestSuite
## P4-FH(Phase 4 단계 6 — 허브 화면) **판별력 시험(계획 ID 없음)**: 반박 검토 R-β 변이 R22·R23·R26과 지적 RB-04(클릭 말하기)·RB-11(추적 카드 문장)·
## R-α RA-08(잠긴 미션은 스테이지 완료로 진행하지 않음 — DATA_MODEL §8.3)을 **그려진 값 · 실제 입력 길**로 본다(PHASE4_STEP6_BRIEF §1):
##   · NPC 머리 위 그림: 새 미션 ! · 진행 중 ? · 모두 끝 …(R22 — WF-04 모양이 모두 다름) · 허브 안에서 진행이 바뀌면 다시 그림(R23)
##   · 탐험 HUD 미션 추적 카드의 그려진 「스테이지 n / m」 글(R26) · 줄 미션이 없으면 "! 친구" 문장을 쓰지 않음(RB-11)
##   · NPC를 **실제 마우스 클릭**(Viewport.push_input → 허브 _unhandled_input → 카메라 시선 · 물리 질의) → 가까우면 대화, 멀면 (P6-EX OD-11)
##     걸어가서 대화 · 빈 땅 = 그 자리로 걷기 · 말풍선 "E · 클릭 말하기" 클릭도 말 걸기(RB-04 — WF-04 "E·Enter·클릭")
##   · 미션 unlock이 스테이지 잠금보다 엄한 월드(메모리 견본)에서 그 미션의 스테이지를 깨도 미션은 locked 그대로(RA-08)
## **실물**: WorldHubController + 실제 W1 모듈(ResModuleSource) · ExploreHud · MissionService · ProgressionService · PlayerController · 물리(Jolt/Godot 3D).
## RA-08만 메모리 견본(tests/support/p4_world_fixture.gd — W1 대역 구조, m02 unlock을 바꿈). **대역**: TestServices(FakeClock·InMemory 저장·MemoryLogSink).

const Fixture = preload("res://tests/support/p4_world_fixture.gd")
const W1: StringName = &"adventure_island"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"
const HUD: String = "res://presentation/hud/explore_hud.tscn"
const LUMI: StringName = &"adventure_island.npc_lumi"
const BAU: StringName = &"adventure_island.npc_bau"
const M01: StringName = &"adventure_island.m01"
const GO_CLOSER: String = "core.ui.toast.hub_go_closer"

var _sink: MemoryLogSink = null
var _services: AppServices = null
var _nodes: Array[Node] = []
var _toasts: Array[String] = []


func before_test() -> void:
	_toasts.clear()
	_sink = MemoryLogSink.new()
	_services = _build([ResModuleSource.new("res://modules")])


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
	_dispose(_services)
	_services = null


func _build(sources: Array) -> AppServices:
	var s: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _sink,
			"config": TestServices.default_config("user://test/fh_hub/"), "module_sources": sources})
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.modules.discover_all()
	s.save.load_or_create()
	s.localization.set_locale("ko")
	s.events.toast_requested.connect(_on_toast)
	return s


func _dispose(s: AppServices) -> void:
	if s == null:
		return
	if s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()   # DT-6
	s.dispose()


func _on_toast(key: String, _args: Dictionary) -> void:
	_toasts.append(key)


func _hub(extra: Dictionary = {}) -> WorldHubController:
	_services.progression.mark_world_entered(W1)          # 첫 진입 아님 — 오프닝 컷신 없이 바로 조작
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	var args: Dictionary = {"world_id": W1, "content_scene": load(W1_HUB) as PackedScene}
	args.merge(extra, true)
	hub.setup(_services, args)
	add_child(hub)
	_nodes.append(hub)
	return hub


func _hud() -> ExploreHud:
	var hud: ExploreHud = (load(HUD) as PackedScene).instantiate() as ExploreHud
	hud.setup(_services, {"world_id": W1})
	add_child(hud)
	_nodes.append(hud)
	return hud


func _settle(physics_frames: int = 6) -> void:
	for i: int in range(physics_frames):
		await get_tree().physics_frame
	await get_tree().process_frame


func _complete(mission_locals: Array[String]) -> void:
	for m: String in mission_locals:
		_services.save.get_data().missions["adventure_island." + m] = {"state": "completed"}


## 실제 마우스 왼쪽 누름·뗌(화면 좌표 — 뷰포트 입력 길: GUI가 안 받으면 _unhandled_input)
func _click_at(at: Vector2) -> void:
	var mv := InputEventMouseMotion.new()
	mv.position = at
	mv.global_position = at
	get_viewport().push_input(mv, true)
	await get_tree().process_frame
	for down: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await get_tree().process_frame


## NPC 몸 가운데의 화면 자리(지금 화면 카메라)
func _npc_screen_point(hub: WorldHubController, npc_id: StringName) -> Vector2:
	var cam: Camera3D = get_viewport().get_camera_3d()
	assert_object(cam).is_same(hub.get_camera_controller().get_camera())
	var p: Vector3 = hub.get_npc(npc_id).global_position + Vector3.UP * (NpcView.BODY_HEIGHT * 0.5)
	assert_bool(cam.is_position_in_frustum(p)).override_failure_message("npc %s is not on screen" % String(npc_id)).is_true()
	return cam.unproject_position(p)


# ================================================================================================ 머리 위 표시(R22 · R23)
func _mark(hub: WorldHubController) -> String:
	var view: Sprite3D = hub.get_npc(LUMI).get_mark_view()
	return view.texture.resource_path.get_file() if view.visible else ""


## R22(WF-04 "! 새 미션 · ? 진행 중 · … 완료" — 모양이 모두 다름): 그려진 그림
func test_indicator_glyph_differs_for_new_in_progress_and_done() -> void:
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	assert_str(_mark(hub)).is_equal("mark_new.svg")
	hub.teardown()
	assert_bool(_services.missions.accept(M01).ok).is_true()
	var hub2: WorldHubController = _hub()
	await get_tree().process_frame
	assert_str(_mark(hub2)).is_equal("mark_progress.svg")
	hub2.teardown()
	_complete(["m01", "m02", "m05"])                                         # 루미의 미션 셋 모두 끝
	var hub3: WorldHubController = _hub()
	await get_tree().process_frame
	hub3.get_player().place_at(hub3.get_npc(LUMI).global_position + Vector3(0.0, 0.0, 3.0), Vector3.FORWARD)      # `…`는 가까이에서만 보인다
	hub3.get_camera_controller().snap(true)
	await _settle(2)
	assert_str(String(hub3.get_npc_indicator(LUMI))).is_equal("done")
	assert_str(_mark(hub3)).is_equal("mark_chat.svg")


## R23: 허브 안에 있는 채로 진행이 바뀌면(미션 수락 → progress_changed) 머리 위 표시를 다시 그린다(! → ?) — 다시 들어오지 않아도
func test_indicator_redraws_when_progress_changes_inside_the_hub() -> void:
	var hub: WorldHubController = _hub()
	await get_tree().process_frame
	assert_str(_mark(hub)).is_equal("mark_new.svg")
	assert_bool(_services.missions.accept(M01).ok).is_true()
	assert_str(_mark(hub)).override_failure_message("indicator was not redrawn after accept").is_equal("mark_progress.svg")
	assert_str(String(hub.get_npc_indicator(LUMI))).is_equal("in_progress")


# ================================================================================================ 탐험 HUD 추적 카드(R26 · RB-11)
## R26: 추적 카드에 그려진 진행 글 = tr(진행 키).format({n: 끝낸 수, m: 전체}) — 수락 직후 0/2, s01을 깨면 1/2
func test_tracker_card_draws_done_over_total() -> void:
	var hub: WorldHubController = _hub()
	var hud: ExploreHud = _hud()
	await get_tree().process_frame
	assert_object(hud.get_hub()).is_same(hub)
	var progress: LocText = hud.get_tracker_button().find_child("Progress", true, false) as LocText
	var title: Label = hud.get_tracker_button().find_child("Title", true, false) as Label
	assert_bool(_services.missions.accept(M01).ok).is_true()                # progress_changed → HUD refresh
	assert_bool(progress.visible).is_true()
	assert_str(title.text).is_equal("adventure_island.mission.m01.title")
	assert_str(progress.text).is_equal(tr(ExploreHud.KEY_PROGRESS).format({"n": 0, "m": 2}))
	_services.save.get_data().stages["adventure_island.s01"] = {"completed": true, "best_stars": 3, "attempts": 1}
	hud.refresh()
	assert_str(progress.text).is_equal(tr(ExploreHud.KEY_PROGRESS).format({"n": 1, "m": 2}))
	# 아이 말 사전(RB-11 — §9.4): 스테이지는 "스테이지"(한 단계 = Step 버튼과 섞지 않는다)
	assert_bool(progress.text.contains("스테이지")).override_failure_message("'%s'" % progress.text).is_true()


## RB-11: 받을 수 있는 새 미션(!)이 하나도 없으면 추적 카드가 "! 표시 친구를 찾아봐"를 쓰지 않는다 — 게시판 안내(길 안내 목표도 게시판)
func test_tracker_card_without_new_missions_points_to_the_board() -> void:
	_complete(["m01", "m02", "m03", "m04", "m05"])
	for i: int in range(1, 13):
		_services.save.get_data().stages["adventure_island.s%02d" % i] = {"completed": true, "best_stars": 3, "attempts": 1}
	var hub: WorldHubController = _hub()
	var hud: ExploreHud = _hud()
	await get_tree().process_frame
	var title: Label = hud.get_tracker_button().find_child("Title", true, false) as Label
	assert_str(title.text).is_not_equal(ExploreHud.KEY_FIND_NPC)
	assert_str(title.text).is_equal(ExploreHud.KEY_FIND_BOARD)
	assert_str(String(hub.guide_target())).is_equal(String(WorldHubController.BOARD_TARGET))
	hub.teardown()
	hud.queue_free()
	await get_tree().process_frame
	# 새 미션이 있으면 그대로 "! 친구"
	_services.save.get_data().missions.clear()
	_services.save.get_data().stages.clear()
	var hud2: ExploreHud = _hud()
	await get_tree().process_frame
	var title2: Label = hud2.get_tracker_button().find_child("Title", true, false) as Label
	assert_str(title2.text).is_equal(ExploreHud.KEY_FIND_NPC)


# ================================================================================================ 클릭 말하기(RB-04)
## RB-04(WF-04 "E·Enter·클릭(NPC를 직접 클릭해도 됨)"): 보코가 루미 앞(상호작용 거리 안)에 섰을 때 루미를 **실제로 클릭** → 대화(새 미션 소개)
func test_clicking_a_near_npc_talks_to_it() -> void:
	var hub: WorldHubController = _hub({"anchor": &"NpcLumi"})
	await _settle()
	var talked: Array[StringName] = []
	hub.npc_interacted.connect(func(id: StringName) -> void: talked.append(id))
	await _click_at(_npc_screen_point(hub, LUMI))
	assert_array(talked).override_failure_message("click on Lumi did not talk").is_equal([LUMI])
	assert_str(String(hub.get_busy())).is_equal("dialogue")
	assert_array(_toasts).not_contains([GO_CLOSER])
	# 대화 중 클릭은 무시(두 번 열지 않음)
	await _click_at(_npc_screen_point(hub, LUMI))
	assert_array(talked).is_equal([LUMI])


## RB-04 + (P6-EX OD-11 클릭 이동 — T 메모 "없음 단언" 4 뒤집음): 멀리 있는 NPC를 클릭 → 보코가 그리로 **걸어가서**(PlayerController.walk_to —
## 키 입력 없이) 상호작용 거리 안에 들면 말을 건다(대화). 안내 토스트 없음. 빈 땅 클릭 = 그 자리로 걷기(GROUND_TARGET · 자리 표시) — 토스트 없음
func test_clicking_a_far_npc_walks_there_and_talks() -> void:
	var hub: WorldHubController = _hub({"anchor": &"NpcLumi"})
	await _settle()
	var lumi: Vector3 = hub.get_npc(LUMI).global_position
	var player: PlayerController = hub.get_player()
	var away: Vector3 = player.global_position - lumi
	away.y = 0.0
	away = away.normalized()
	player.place_at(lumi + away * 5.0, -away)                                 # 5 m 뒤에서 루미를 본다
	hub.get_camera_controller().snap(true)
	await _settle()
	var talked: Array[StringName] = []
	hub.npc_interacted.connect(func(id: StringName) -> void: talked.append(id))
	await _click_at(_npc_screen_point(hub, LUMI))
	assert_array(talked).is_empty()                                           # 아직 멀다 — 걷는 중
	assert_bool(player.is_walking()).override_failure_message("the far click did not start walking").is_true()
	for i: int in range(300):
		if not talked.is_empty():
			break
		await get_tree().physics_frame
	assert_array(talked).override_failure_message("Boko did not reach Lumi and talk").is_equal([LUMI])
	assert_str(String(hub.get_busy())).is_equal("dialogue")
	var flat := Vector3(lumi.x - player.global_position.x, 0.0, lumi.z - player.global_position.z)
	assert_float(flat.length()).is_less_equal(PlayerTuning.INTERACT_DISTANCE)
	assert_array(_toasts).not_contains([GO_CLOSER])
	assert_bool(player.is_walking()).is_false()


## (P6-EX OD-11) 빈 땅 클릭(화면 아래 가운데 — 보코 앞 땅) = 그 자리로 걷기: 자리 표시가 보이고, 다 오면 arrived · 표시 사라짐 · 토스트 없음
func test_clicking_the_ground_walks_there() -> void:
	var hub: WorldHubController = _hub({"anchor": &"NpcLumi"})
	await _settle()
	var player: PlayerController = hub.get_player()
	var start: Vector3 = player.global_position
	var screen := Vector2(get_viewport().get_visible_rect().size.x * 0.5, get_viewport().get_visible_rect().size.y - 12.0)
	await _click_at(screen)
	assert_bool(player.is_walking()).override_failure_message("ground click did not start walking").is_true()
	assert_object(hub.get_click_mark()).is_not_null()
	var target: Vector3 = player.get_walk_target()
	var reasons: Array[StringName] = []
	player.walk_finished.connect(func(r: StringName) -> void: reasons.append(r))
	for i: int in range(240):
		if not reasons.is_empty():
			break
		await get_tree().physics_frame
	assert_array(reasons).is_equal([&"arrived"])
	assert_float(Vector2(target.x - player.global_position.x, target.z - player.global_position.z).length()) \
			.is_less_equal(PlayerController.WALK_ARRIVE_RADIUS + 0.15)
	assert_float(player.global_position.distance_to(start)).is_greater(0.5)
	assert_object(hub.get_click_mark()).is_null()
	assert_array(_toasts).is_empty()


## RB-04: 탐험 HUD 말풍선 "E · 클릭 말하기"를 클릭 → 그 대상과 말하기(E와 같은 길)
func test_clicking_the_prompt_bubble_talks_to_the_focused_npc() -> void:
	var hub: WorldHubController = _hub({"anchor": &"NpcBau"})
	var hud: ExploreHud = _hud()
	await _settle(8)
	assert_str(String(hud.get_prompt_target())).is_equal(String(BAU))
	var bubble: Control = hud.find_child("Prompt", true, false) as Control
	assert_bool(bubble.is_visible_in_tree()).is_true()
	assert_float(bubble.size.y).is_greater_equal(64.0)
	var talked: Array[StringName] = []
	hub.npc_interacted.connect(func(id: StringName) -> void: talked.append(id))
	await _click_at(bubble.get_global_rect().get_center())
	assert_array(talked).override_failure_message("click on the talk bubble did not talk").is_equal([BAU])
	assert_str(String(hub.get_busy())).is_equal("dialogue")


# ================================================================================================ RA-08
## RA-08(DATA_MODEL §8.3 locked → available → accepted → completed): 미션 unlock이 스테이지 잠금보다 엄한 월드에서 그 미션의 스테이지를 깨도
## 잠긴 미션은 진행(accepted·completed)으로 바뀌지 않는다 — 스테이지 완료 기록은 그대로. 조건이 채워지면 그때 available
func test_stage_completion_does_not_advance_a_locked_mission() -> void:
	var src: InMemoryModuleSource = Fixture.source(false)
	var world: Dictionary = src.get_json("adventure_island", "world.json")
	var missions: Array = world["missions"]
	for m: Variant in missions:
		var md: Dictionary = m as Dictionary
		if String(md["mission_id"]) == "adventure_island.m02":
			md["unlock"] = {"mode": "all", "requires": [{"type": "xp_at_least", "xp": 100000}]}
	src.put_json("adventure_island", "world.json", world)
	_dispose(_services)
	_services = _build([src])
	assert_bool(_services.worlds.has_world(W1)).override_failure_message(str(_services.modules.get_report().to_dict())).is_true()
	var m02 := &"adventure_island.m02"
	var data: SaveData = _services.save.get_data()
	for i: int in range(1, 4):                                                # s01~s03 완료(s03 = m02 첫 스테이지 — 스테이지는 열려 있었다)
		data.stages["adventure_island.s%02d" % i] = {"completed": true, "best_stars": 3, "attempts": 1}
	assert_str(String(_services.missions.mission_state(m02))).is_equal("locked")
	_services.missions.on_stage_completed(&"adventure_island.s03")
	assert_str(String(_services.missions.mission_state(m02))).override_failure_message("locked mission advanced by a stage clear") \
			.is_equal("locked")
	var rec: Variant = data.missions.get("adventure_island.m02", null)
	assert_bool(rec == null or String((rec as Dictionary).get("state", "")) == "locked") \
			.override_failure_message("saved record %s" % str(rec)).is_true()
	assert_str(String(_services.missions.npc_indicator(LUMI))).is_not_equal("in_progress")
	# 그 미션의 마지막 스테이지까지 깨도 completed로 건너뛰지 않는다
	for j: int in range(4, 6):
		data.stages["adventure_island.s%02d" % j] = {"completed": true, "best_stars": 3, "attempts": 1}
	_services.missions.on_stage_completed(&"adventure_island.s05")
	assert_str(String(_services.missions.mission_state(m02))).is_equal("locked")
	# 열린 미션은 전처럼 스테이지 완료로 진행(수락 없이 스테이지 선택으로 깬 경우도 — IT-SM 규칙 그대로): m01 = s01·s02 모두 완료 → completed
	_services.missions.on_stage_completed(&"adventure_island.s01")
	assert_str(String(_services.missions.mission_state(M01))).is_equal("completed")
