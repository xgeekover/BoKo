extends GdUnitTestSuite
## (그림 다듬기 — D-193 검토) **이야기 장면마다 자막이 말하는 것이 화면에 있나.** 별항구 끝 이야기의 카메라 넷이 반대쪽을 봐서 33초 내내 빈 하늘만 나왔고,
## 공장섬 완료 이야기의 셋도 좌우가 뒤집혀 있었다 — 자막 · 마커 이름만 보는 시험은 둘 다 통과했다. 그래서 카메라가 실제로 **무엇을 담는지** 잰다:
##   · 배우(말하는 이 · 보코 · 친구) = 온몸이 화면 안 · 위쪽 띠 아래 · 자막 말풍선 위(발끝 조금은 허용) · 너무 작지 않게
##   · 물건(별돛배 · 정거장 · 섬 …) = 넓이의 6할 넘게 자막 위 화면 안
##   · 배우 · 물건 가운데로 그은 줄이 다른 벽(충돌)에 막히지 않는다
##   · 말하는 이가 있는 자막 = 그 친구(보코 · 탱글이도)의 3D 초상과 그 친구 색 이름표, 이야기 = 얼굴 없음(전에는 누구나 같은 파란 동그라미 얼굴이었다)
## 자막 자리 = 1280×720(가장 낮은 화면)에서 그린 CutsceneOverlay의 말풍선(ko · en × 보통 · 큰 글자 중 가장 높이 올라온 것).
## **실물**: 등록된 모든 모듈의 world.json이 선언한 컷신 · 허브 씬 · HubProps · 훅 스크립트 · HookHost · CameraController · 카탈로그.
## **대역**: TestServices(FakeClock으로 시간을 흘림 · InMemory 저장 — 완료 이야기는 "모두 끝낸 저장", 첫 이야기는 새 저장).

const P4Main := preload("res://tools/development/auto_playcheck/p4_main.gd")
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const SCREEN := Vector2(1280.0, 720.0)
const ASPECTS: Array[float] = [16.0 / 9.0, 1900.0 / 920.0]
## 말하는 이가 있는 자막 → 그 이(나머지 = 이야기)
const SPEAKERS: Dictionary = {
	"adventure_island.cutscene.opening.5": "adventure_island.npc_lumi", "adventure_island.cutscene.opening.6": "adventure_island.npc_lumi",
	"robo_factory.cutscene.factory_complete.2": "robo_factory.npc_otto", "robo_factory.cutscene.factory_complete.3": "robo_factory.npc_do",
	"space_adventure.cutscene.ending.2": "space_adventure.npc_tangly", "space_adventure.cutscene.ending.3": "boko",
	"space_adventure.cutscene.ending.4": "space_adventure.npc_tangly", "space_adventure.cutscene.ending.6": "space_adventure.npc_nova",
}
const ACTOR_MIN: float = 0.09          # 배우 키 ÷ 화면 높이
const ACTOR_HIDDEN: float = 0.12       # 자막에 가려도 되는 발끝(키의 비율)
const PROP_SHARE: float = 0.60
const ISLAND_TOP: float = 0.35         # 떠 있는 섬에서 보는 윗부분(높이의 비율)
const PROP_MIN: float = 0.10           # 물건 긴 변 ÷ 화면 높이

## 자막 키 → [배우 …, 물건 마커 …]. 새 이야기를 넣으면 여기에 무엇을 보여 주는지 적는다(없으면 실패)
const SUBJECTS: Dictionary = {
	"adventure_island.cutscene.opening.1": [[], ["IslandGround"]],
	"adventure_island.cutscene.opening.2": [["core.rig.tangly"], []],
	"adventure_island.cutscene.opening.3": [[], ["WindRoadGate"]],
	"adventure_island.cutscene.opening.4": [["boko"], []],
	"adventure_island.cutscene.opening.5": [["boko", "adventure_island.npc_lumi"], []],
	"adventure_island.cutscene.opening.6": [["boko", "adventure_island.npc_lumi"], []],
	"robo_factory.cutscene.factory_complete.1": [[], ["WindmillTower", "WindmillBladesSpin"]],
	"robo_factory.cutscene.factory_complete.2": [["boko", "robo_factory.npc_otto"], ["FactoryHall"]],
	"robo_factory.cutscene.factory_complete.3": [["robo_factory.npc_do"], []],
	"robo_factory.cutscene.factory_complete.4": [[], ["WindRoadGate", "ForestChunk", "ForestMushrooms"]],
	"space_adventure.cutscene.ending.1": [["boko", "space_adventure.npc_nova"], ["StarshipSky"]],
	"space_adventure.cutscene.ending.2": [["boko", "space_adventure.npc_tangly"], []],
	"space_adventure.cutscene.ending.3": [["boko", "space_adventure.npc_tangly"], []],
	"space_adventure.cutscene.ending.4": [["boko", "space_adventure.npc_tangly"], []],
	"space_adventure.cutscene.ending.5": [[], ["GatherChunks", "WindRoadRibbon"]],
	"space_adventure.cutscene.ending.6": [["boko", "space_adventure.npc_nova", "space_adventure.npc_tangly"], ["NewChunk", "NewGate"]],
}

var _clock: FakeClock = null
var _sink: MemoryLogSink = null
var _services: AppServices = null
var _hub: WorldHubController = null
var _caption_top: Dictionary = {}       # 자막 키 → 말풍선 위 끝(화면 높이 비율)


func after_test() -> void:
	if _hub != null and is_instance_valid(_hub):
		_hub.teardown()
		_hub.queue_free()
	_hub = null
	await get_tree().process_frame
	if _services != null:
		assert_array(_sink.unconsumed_errors()).override_failure_message(str(_sink.unconsumed_errors())).is_empty()
		(_services.translation as GodotTranslationAdapter).clear()
		_services.dispose()
	_services = null


func _boot(all_done: bool) -> void:
	_clock = FakeClock.new()
	_sink = MemoryLogSink.new()
	var storage := InMemorySaveStorage.new(_clock)
	if all_done:
		var d: SaveData = P4Main.worlds_done_data(_clock.unix_now(), 99)
		storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, JSON.stringify(d.to_dict()))
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "clock": _clock, "log": _sink, "save_storage": storage,
			"config": TestServices.default_config("user://test/cutscene_framing/"), "module_sources": [ResModuleSource.new("res://modules")]})
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.settings.set_value(&"accessibility", &"reduce_motion", true)      # 카메라 · 배우가 그 자리로 바로 — 장면의 마지막 모습
	_services.modules.discover_all()
	_services.save.load_or_create()


## 등록된 월드가 선언한 이야기 → [월드, script_id, trigger, 모두 끝낸 저장인가]
func _stories() -> Array[Array]:
	var out: Array[Array] = []
	for rw: RegisteredWorld in _services.worlds.list_worlds():
		var w: WorldDefinition = rw.world
		if w.hub_intro_cutscene != &"":
			out.append([w.world_id, w.hub_intro_cutscene, &"world_intro", false])
		if w.completion_cutscene != &"":
			out.append([w.world_id, w.completion_cutscene, &"world_complete", true])
		for m: MissionDefinition in w.missions:
			if m.intro_cutscene != &"":
				out.append([w.world_id, m.intro_cutscene, &"mission_intro", false])
			if m.outro_cutscene != &"":
				out.append([w.world_id, m.outro_cutscene, &"mission_outro", false])
	return out


## @test-id BUG-0144
func test_every_caption_shows_its_subject_above_the_caption_box() -> void:
	_boot(false)
	var stories: Array[Array] = _stories()
	assert_int(stories.size()).is_greater_equal(3)         # 모험섬 첫 이야기 · 공장섬 완료 · 별항구 끝
	await after_test()
	var seen: Dictionary = {}
	var bad := PackedStringArray()
	for s: Array in stories:
		_boot(bool(s[3]))
		await _measure_captions()
		await _play(s, seen, bad)
		await after_test()
	assert_array(bad).override_failure_message("\n".join(bad)).is_empty()
	for key: String in SUBJECTS.keys():                      # 표에만 남은 자막(없어진 이야기)도 잡는다
		assert_bool(seen.has(key)).override_failure_message("caption never shown: " + key).is_true()


func _play(story: Array, seen: Dictionary, bad: PackedStringArray) -> void:
	var world: RegisteredWorld = _services.worlds.get_world(story[0])
	_hub = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	_hub.setup(_services, {"world_id": story[0], "content_scene": load("res://modules/%s/%s" % [story[0], world.manifest.entry_scene]) as PackedScene})
	add_child(_hub)
	await get_tree().process_frame
	var host: HookHost = _hub.get_hook_host()
	if not host.is_cutscene_playing():
		assert_bool(_hub.play_cutscene(story[1], story[2])).is_true()
	assert_bool(host.is_cutscene_fallback()).override_failure_message("%s plays the fallback card" % story[1]).is_false()
	var last: String = ""
	var spent: int = 0
	while host.is_cutscene_playing() and spent < 60000:
		var key: String = _hub.get_cutscene_view().get_line_key()
		if key != last:
			last = key
			seen[key] = true
			await get_tree().physics_frame
			await get_tree().physics_frame                     # 카메라 · 배우 · 충돌이 새 자리로
			await get_tree().process_frame
			_judge(key, bad)
		_clock.advance(250)
		spent += 250
		host.tick()
	assert_bool(host.is_cutscene_playing()).is_false()


func _judge(key: String, bad: PackedStringArray) -> void:
	if not SUBJECTS.has(key):
		bad.append("%s: no subject listed in this test" % key)
		return
	_judge_face(key, bad)
	var cam: Transform3D = _hub.get_camera_controller().get_camera().global_transform
	var top: float = CutsceneOverlay.BAR / SCREEN.y
	var bottom: float = float(_caption_top[key])
	for aspect: float in ASPECTS:
		for actor: String in SUBJECTS[key][0]:
			var node: Node3D = _actor(actor)
			if node == null:
				bad.append("%s: no actor %s" % [key, actor])
				continue
			var r: Rect2 = _on_screen(cam, _boxes(node), aspect)
			var why: String = ""
			if r.size.y < ACTOR_MIN:
				why = "too small or behind the camera"
			elif r.position.x < 0.0 or r.end.x > 1.0 or r.position.y < top or r.end.y > bottom + r.size.y * ACTOR_HIDDEN:
				why = "outside the free area (%.2f~%.2f)" % [top, bottom]
			elif _blocked(cam.origin, _center(_boxes(node)), node):
				why = "something stands in front"
			if why != "":
				bad.append("%s: actor %s %s — %s (aspect %.2f)" % [key, actor, why, str(r), aspect])
		for prop: String in SUBJECTS[key][1]:
			var marker: Node3D = _hub.get_content().find_child(prop, true, false) as Node3D
			if marker == null or not marker.is_visible_in_tree():
				bad.append("%s: prop %s is missing or hidden" % [key, prop])
				continue
			for box: AABB in _prop_boxes(marker):
				var p: Rect2 = _on_screen(cam, [box], aspect)
				var free := Rect2(0.0, top, 1.0, bottom - top)
				var share: float = p.intersection(free).get_area() / maxf(p.get_area(), 1e-6)
				if maxf(p.size.x * aspect, p.size.y) < PROP_MIN or share < PROP_SHARE:
					bad.append("%s: prop %s shows %.0f%% — %s (aspect %.2f)" % [key, prop, share * 100.0, str(p), aspect])
				elif box.get_longest_axis_size() < 30.0 and _blocked(cam.origin, box.get_center(), marker):
					bad.append("%s: something stands in front of %s" % [key, prop])


func _judge_face(key: String, bad: PackedStringArray) -> void:
	var view: CutsceneOverlay = _hub.get_cutscene_view()
	var who: String = String(SPEAKERS.get(key, ""))
	if String(view.get_speaker()) != who:
		bad.append("%s: speaker '%s', want '%s'" % [key, view.get_speaker(), who])
		return
	var face: PortraitView = view.get_portrait()
	if who == "":
		if face != null or (view.find_child("Face", true, false) as Control).visible:
			bad.append("%s: narration shows a face" % key)
		return
	if face == null or not face.is_visible_in_tree() or face.get_rig() == null:
		bad.append("%s: no 3D face for %s" % [key, who])
		return
	var tag := (view.find_child("NameTag", true, false) as Control).get_theme_stylebox(&"panel") as StyleBoxFlat
	var want: Color = LowPolyPalette.BOKO_BODY if who == "boko" else PortraitView.color_of(_services.worlds.get_npc(StringName(who)), Color.BLACK)
	if not tag.bg_color.is_equal_approx(PortraitView.tag_color(want)):
		bad.append("%s: name tag %s is not the colour of %s" % [key, tag.bg_color.to_html(false), who])


func _actor(actor: String) -> Node3D:
	if actor == "boko":
		return _hub.get_player().get_rig()
	var npc: NpcView = _hub.get_npc(StringName(actor))
	if npc != null:
		return npc.get_rig()
	for n: Node in _hub.find_children("CutsceneActor*", "Node3D", false, false):
		if String(n.get_meta(&"boko_actor_key", "")) == actor:
			return n as Node3D
	return null


## 보이는 메시들의 세계 상자(발밑 그림자 빼고)
func _boxes(root: Node3D) -> Array[AABB]:
	var out: Array[AABB] = []
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree() and not mi.is_in_group(QualityPresets.BLOB_SHADOW_GROUP):
			out.append(mi.global_transform * mi.get_aabb())
	return out


## 소품 자리마다 상자 하나(단일 메시 = 마커 자리 · 여러 자리 = 마커 아래 Marker3D — 창 없는 렌더러는 MultiMesh 변환을 돌려주지 않는다).
## 떠 있는 섬은 윗부분만 본다 — 긴 바위 뿌리는 자막 뒤로 들어가도 된다
func _prop_boxes(marker: Node3D) -> Array[AABB]:
	var out: Array[AABB] = []
	for holder: Node in marker.get_children():
		if not holder.has_meta(HubProps.META_PROP_INDEX):
			continue
		var mesh: Mesh = null
		if holder.get_node_or_null(^"Mesh") != null:
			mesh = (holder.get_node(^"Mesh") as MeshInstance3D).mesh
		elif holder.get_node_or_null(^"MultiMesh") != null:
			mesh = (holder.get_node(^"MultiMesh").get_child(0) as MultiMeshInstance3D).multimesh.mesh
		if mesh == null:
			continue
		var box: AABB = mesh.get_aabb()
		if String(holder.name).contains("_island_"):
			var root: float = box.size.y * (1.0 - ISLAND_TOP)
			box = AABB(box.position + Vector3(0.0, root, 0.0), box.size - Vector3(0.0, root, 0.0))
		var spots: Array[Node] = marker.get_children().filter(func(n: Node) -> bool: return n is Marker3D)
		for s: Node in (spots if not spots.is_empty() else [marker] as Array[Node]):
			out.append((s as Node3D).global_transform * box)
	return out


func _center(boxes: Array[AABB]) -> Vector3:
	var all: AABB = boxes[0]
	for b: AABB in boxes:
		all = all.merge(b)
	return all.get_center()


## 상자들을 화면 비율(0~1, y는 아래로)로. 한 점이라도 카메라 뒤면 빈 사각형
func _on_screen(cam: Transform3D, boxes: Array[AABB], aspect: float) -> Rect2:
	var inv: Transform3D = cam.affine_inverse()
	var t: float = tan(deg_to_rad(CameraTuning.FOV_DEG * 0.5))
	var out := Rect2()
	var first: bool = true
	for b: AABB in boxes:
		for k: int in range(8):
			var v: Vector3 = inv * b.get_endpoint(k)
			if v.z > -CameraTuning.NEAR:
				return Rect2()
			var at := Vector2(0.5 + v.x / (-v.z * t * aspect) * 0.5, 0.5 - v.y / (-v.z * t) * 0.5)
			out = Rect2(at, Vector2.ZERO) if first else out.expand(at)
			first = false
	return out


## 카메라 → 대상 가운데 사이에 다른 벽이 있나(대상 자신의 충돌은 뺀다)
func _blocked(from: Vector3, to: Vector3, own: Node3D) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, PlayerTuning.bit(PlayerTuning.LAYER_WORLD))
	var hit: Dictionary = _hub.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or (hit["position"] as Vector3).distance_to(to) < 0.6:
		return false
	return not own.is_ancestor_of(hit["collider"] as Node)


## 가장 낮은 화면(1280×720)에서 자막 말풍선이 가장 높이 올라온 자리 — ko · en × 보통 · 큰 글자
func _measure_captions() -> void:
	for locale: String in ["ko", "en"]:
		_services.localization.set_locale(locale)
		for scale: float in [1.0, UiTokens.TEXT_LARGE_SCALE]:
			var opts := ThemeOptions.new()
			opts.text_scale = scale
			var screen := Control.new()
			screen.theme = ThemeFactory.build(opts)
			add_child(screen)
			screen.size = SCREEN
			var ov := (load("res://presentation/hud/cutscene_overlay.tscn") as PackedScene).instantiate() as CutsceneOverlay
			ov.setup(_services, {})
			screen.add_child(ov)
			for key: String in SUBJECTS.keys():
				ov.show_line(_speaker_key(key), key, {}, &"")
				await get_tree().process_frame
				await get_tree().process_frame
				var at: float = ov.get_bubble_rect().position.y / SCREEN.y
				assert_float(at).is_between(0.5, 0.9)
				_caption_top[key] = minf(at, float(_caption_top.get(key, 1.0)))
			screen.queue_free()
	_services.localization.set_locale("ko")


## 이름표가 있는 줄은 말풍선이 더 높다 — 말하는 이가 없는 줄(첫 배우 없음)만 이름 없이
func _speaker_key(key: String) -> String:
	return "" if (SUBJECTS[key][0] as Array).is_empty() else "core.ui.hub.boko_name"
