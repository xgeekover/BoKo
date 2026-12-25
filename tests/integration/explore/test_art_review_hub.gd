extends GdUnitTestSuite
## (그래픽 점검 0.5.0 — 계획 ID 없음) 허브에서 **보코와 친구가 가려지지 않는다**를 네 섬 실물로 잰다(화소가 아니라 자리):
##   · 대화 투샷: 친구 열셋 모두, 두 사람의 발끝 ~ 머리 꼭대기가 화면에서 위쪽 막대 아래 · 대화 상자 위 — 1280×720(보통 · 큰 글자) · 1920×1080 · 1920×1200.
##     전에는 1280×720에서 상자가 두 사람을 덮어 정수리만 보였다 · 두 사람과 카메라 사이에 벽 · 다른 친구가 없다
##   · 머리 위 표시: 꼬리 끝이 머리 꼭대기 바로 위(전에는 키와 상관없이 2.2 m) · 값마다 다른 그림 · 멀면 커진다(`…`는 옅어지다 사라진다) · 말하는 동안 숨는다
##   · 바람 리본: 문 둘레 어디에 서서 카메라를 어느 쪽으로 돌려도 보코를 가리지 않고, 앞뒤가 같은 빛깔이다
##   · 바람개비: 미 앞에 서도 카메라가 도는 날개 뒤로 가지 않는다
##   · 첫 이야기 다시 보기: 섬이 처음 모습으로 돌아가고(바람길 끊김) 끝나면 지금 모습으로 돌아온다
## **실물**: WorldHubController · 네 모듈 · DialogueBox · CameraController · HubProps · HubDecor · 물리. **대역**: TestServices(InMemory 저장 · MemoryLogSink).

const P4Main := preload("res://tools/development/auto_playcheck/p4_main.gd")
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const WORLDS: Array[String] = ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]
const TOP_BAR: float = 88.0 / 720.0

var _sink: MemoryLogSink = null
var _services: AppServices = null
var _view: SubViewport = null
var _hub: WorldHubController = null


func after_test() -> void:
	await _close()


func _close() -> void:
	if _hub != null and is_instance_valid(_hub):
		_hub.teardown()
	_hub = null
	if _view != null and is_instance_valid(_view):
		_view.queue_free()
	_view = null
	await get_tree().process_frame
	if _services != null:
		assert_array(_sink.unconsumed_errors()).override_failure_message(str(_sink.unconsumed_errors())).is_empty()
		(_services.translation as GodotTranslationAdapter).clear()
		_services.dispose()
	_services = null


## 섬을 그 크기의 화면에 연다(모두 끝낸 저장 = 허브 변화가 다 나타난 모습)
func _open(world_id: String, screen := Vector2i(1280, 720), large_text: bool = false) -> void:
	await _close()
	_sink = MemoryLogSink.new()
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, JSON.stringify(P4Main.worlds_done_data(clock.unix_now(), 99).to_dict()))
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "clock": clock, "log": _sink, "save_storage": storage,
			"config": TestServices.default_config("user://test/art_review_hub/"), "module_sources": [ResModuleSource.new("res://modules")]})
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.settings.set_value(&"accessibility", &"reduce_motion", true)          # 카메라가 바로 그 자리로(혼합 없음)
	if large_text:
		_services.settings.set_value(&"accessibility", &"text_size", "large")
	_services.modules.discover_all()
	_services.save.load_or_create()
	_view = SubViewport.new()
	_view.size = screen
	_view.own_world_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	_hub = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	_hub.setup(_services, {"world_id": StringName(world_id), "content_scene": load("res://modules/%s/scenes/hub.tscn" % world_id) as PackedScene})
	_view.add_child(_hub)
	await _frames(3)


func _frames(n: int) -> void:
	for i: int in range(n):
		await get_tree().physics_frame
	await get_tree().process_frame


func _camera() -> Camera3D:
	return _hub.get_camera_controller().get_camera()


## 그 친구 앞(이야기할 때 서는 자리)에 보코를 세운다
func _stand_before(npc: NpcView, gap: float = 1.25) -> void:
	var front: Vector3 = -npc.global_basis.z
	_hub.get_player().place_at(npc.global_position + front * gap, -front)


# ------------------------------------------------------------------------------------------------ 대화
func _judge_talks(screen: Vector2i, large_text: bool) -> void:
	var bad := PackedStringArray()
	var talks: int = 0
	for w: String in WORLDS:
		await _open(w, screen, large_text)
		for id: StringName in _hub.get_npc_ids():
			var npc: NpcView = _hub.get_npc(id)
			_stand_before(npc)
			_hub.get_camera_controller().snap(true)
			await _frames(3)
			var box: DialogueBox = _hub.talk_to(id)
			assert_object(box).override_failure_message(String(id)).is_not_null()
			await _frames(4)
			talks += 1
			var panel: Control = box.find_child("Panel", true, false) as Control
			var box_top: float = panel.get_global_rect().position.y
			assert_float(box_top).override_failure_message("%s: the dialogue box is not laid out" % id).is_between(200.0, float(screen.y))
			for who: Array in [["Boko", _hub.get_player(), CameraTuning.HEAD_HEIGHT], [String(id), npc, npc.get_head_top()]]:
				var at: Vector3 = (who[1] as Node3D).global_position
				var feet: Vector2 = _camera().unproject_position(at)
				var head: Vector2 = _camera().unproject_position(at + Vector3.UP * float(who[2]))
				if feet.y > box_top:
					bad.append("%s %s: %s stands behind the box (feet %.0f, box %.0f)" % [w, id, who[0], feet.y, box_top])
				if head.y < TOP_BAR * float(screen.y) - 1.0:
					bad.append("%s %s: %s's head is under the top bar (%.0f)" % [w, id, who[0], head.y])
				if head.x < screen.x * 0.06 or head.x > screen.x * 0.94:
					bad.append("%s %s: %s is off to the side (%.0f)" % [w, id, who[0], head.x])
				if (feet.y - head.y) / float(screen.y) < 0.12 * minf(float(who[2]) / CameraTuning.HEAD_HEIGHT, 1.0):
					bad.append("%s %s: %s is tiny (%.2f of the screen)" % [w, id, who[0], (feet.y - head.y) / float(screen.y)])
				if _hidden(at + Vector3.UP * float(who[2]) * 0.8, npc):
					bad.append("%s %s: something stands between the camera and %s" % [w, id, who[0]])
			assert_bool(npc.get_mark_view().visible).override_failure_message("%s keeps its mark while talking" % id).is_false()
			box.skip()
			await _frames(1)
			if _hub.get_busy() != &"":
				_hub.handle_back()
				await _frames(1)
	assert_int(talks).is_greater_equal(12)
	assert_array(bad).override_failure_message("\n".join(bad)).is_empty()


func _hidden(point: Vector3, npc: NpcView) -> bool:
	var q := PhysicsRayQueryParameters3D.create(_camera().global_position, point)
	q.collision_mask = CameraController.VIEW_MASK | PlayerTuning.bit(PlayerTuning.LAYER_NPC)
	q.exclude = [_hub.get_player().get_rid(), (npc.get_node(^"Body") as StaticBody3D).get_rid()]
	return not _hub.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func test_both_speakers_stand_above_the_box_at_1280x720() -> void:
	await _judge_talks(Vector2i(1280, 720), false)


func test_both_speakers_stand_above_the_box_with_large_text() -> void:
	await _judge_talks(Vector2i(1280, 720), true)


func test_both_speakers_stand_above_the_box_at_1920x1080() -> void:
	await _judge_talks(Vector2i(1920, 1080), false)


func test_both_speakers_stand_above_the_box_at_1920x1200() -> void:
	await _judge_talks(Vector2i(1920, 1200), false)


## 대화 중에 창을 줄이면 다시 맞춘다
func test_the_shot_follows_the_box_when_the_window_changes() -> void:
	await _open("adventure_island", Vector2i(1920, 1080))
	var id: StringName = _hub.get_npc_ids()[0]
	_stand_before(_hub.get_npc(id))
	await _frames(2)
	var box: DialogueBox = _hub.talk_to(id)
	await _frames(3)
	_view.size = Vector2i(1280, 720)
	await _frames(4)
	var feet: Vector2 = _camera().unproject_position(_hub.get_player().global_position)
	assert_float(feet.y).is_less((box.find_child("Panel", true, false) as Control).get_global_rect().position.y)
	assert_float(_hub.get_camera_controller().get_shot_band().y).is_equal_approx(box.get_cover_top(), 0.001)


# ------------------------------------------------------------------------------------------------ 머리 위 표시
func test_the_mark_belongs_to_the_friend() -> void:
	var pictures: Dictionary = {}
	for w: String in WORLDS:
		await _open(w)
		for id: StringName in _hub.get_npc_ids():
			var npc: NpcView = _hub.get_npc(id)
			_stand_before(npc, 4.0)
			_hub.get_camera_controller().snap(true)
			await _frames(1)
			for value: StringName in [&"new", &"in_progress", &"done"]:
				npc.set_mark(value)
				var mark: Sprite3D = npc.get_mark_view()
				assert_str(String(npc.get_mark())).is_equal(String(value))
				assert_float(mark.position.y - npc.get_head_top()).override_failure_message("%s %s floats away from the head" % [id, value]).is_between(0.0, 0.25)
				pictures[value] = mark.texture.resource_path
			npc.set_mark(&"")
			assert_bool(npc.get_mark_view().visible).is_false()
	assert_int(pictures.size()).is_equal(3)
	assert_int((pictures.values() as Array).filter(func(p: String) -> bool: return pictures.values().count(p) == 1).size()).is_equal(3)


func test_marks_stay_readable_far_away_and_the_quiet_one_fades() -> void:
	await _open("adventure_island")
	var npc: NpcView = _hub.get_npc(_hub.get_npc_ids()[0])
	var cam: Camera3D = _camera()
	var tall: Dictionary = {}
	for value: StringName in [&"new", &"in_progress"]:
		for away: float in [6.0, 20.0]:
			cam.global_position = npc.global_position + Vector3(0.0, 1.0, away)
			npc.set_mark(value)
			assert_bool(npc.get_mark_view().visible).is_true()
			tall[away] = npc.get_mark_view().scale.y / away
		assert_float(float(tall[20.0]) / float(tall[6.0])).override_failure_message("%s shrinks to a dot far away" % value).is_greater(0.6)
	cam.global_position = npc.global_position + Vector3(0.0, 1.0, 6.0)
	npc.set_mark(&"done")
	assert_bool(npc.get_mark_view().visible).is_true()
	assert_float(npc.get_mark_view().pixel_size * npc.get_mark_view().texture.get_height()).is_less(0.5)
	cam.global_position = npc.global_position + Vector3(0.0, 1.0, 20.0)
	npc.set_mark(&"done")
	assert_bool(npc.get_mark_view().visible).is_false()


## 골라진 친구: `!`는 노란 화살표를 대신하고 말하기 말풍선은 그 위 — 겹치지 않는다
func test_the_mark_and_the_talk_bubble_do_not_overlap() -> void:
	await _open("adventure_island")
	var npc: NpcView = _hub.get_npc(_hub.get_npc_ids()[0])
	_stand_before(npc)
	await _frames(6)
	npc.set_mark(&"new")
	npc.get_interactable().set_focused(true)
	var mark: Sprite3D = npc.get_mark_view()
	assert_bool(mark.visible).is_true()
	assert_bool((npc.get_bubble_anchor().get_node(^"FocusCue") as Node3D).visible).is_false()
	assert_float(npc.get_bubble_position().y).is_greater_equal(mark.global_position.y + mark.pixel_size * mark.texture.get_height() * mark.scale.y - 0.001)
	npc.set_mark(&"done")
	assert_bool(mark.visible).is_false()
	assert_bool((npc.get_bubble_anchor().get_node(^"FocusCue") as Node3D).visible).is_true()


# ------------------------------------------------------------------------------------------------ 리본 · 바람개비
## 카메라와 보코 몸 세 점 사이를 지나는 리본의 진하기(정점 알파 × 가까이서 사라짐)
## @test-id BUG-0150
func test_the_wind_ribbon_never_hides_boko() -> void:
	for w: String in WORLDS:
		await _open(w)
		var node: MeshInstance3D = _hub.get_content().find_child("WindRoadRibbon", true, false).find_child("Mesh", true, false) as MeshInstance3D
		assert_bool(node.is_visible_in_tree()).override_failure_message(w).is_true()
		var arrays: Array = node.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = node.global_transform * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var look: BaseMaterial3D = node.mesh.surface_get_material(0) as BaseMaterial3D
		var gate: Vector3 = _hub.get_gate().global_position
		var worst: float = 0.0
		for zoom: float in [CameraTuning.ZOOM_MIN, CameraTuning.FOLLOW_DISTANCE, CameraTuning.ZOOM_MAX]:
			for ring: float in [0.0, 1.5, 3.0]:
				for k: int in range(8):
					var feet: Vector3 = gate + Vector3(cos(TAU * k / 8.0), 0.0, sin(TAU * k / 8.0)) * ring + Vector3.UP * 0.25
					for turn: int in range(12):
						var yaw: float = TAU * turn / 12.0
						var pitch: float = deg_to_rad(CameraTuning.PITCH_DEG)
						var eye: Vector3 = feet + Vector3.UP * CameraTuning.PIVOT_HEIGHT + Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)) * zoom
						for h: float in CameraTuning.BODY_POINT_HEIGHTS:
							worst = maxf(worst, _cover(eye, feet + Vector3.UP * h, verts, colors, look))
		assert_float(worst).override_failure_message("%s: the wind road covers Boko by %.2f" % [w, worst]).is_less(0.35)


func _cover(eye: Vector3, target: Vector3, verts: PackedVector3Array, colors: PackedColorArray, look: BaseMaterial3D) -> float:
	var clear: float = 1.0
	for i: int in range(0, verts.size(), 3):
		var hit: Variant = Geometry3D.segment_intersects_triangle(eye, target, verts[i], verts[i + 1], verts[i + 2])
		if hit == null:
			continue
		var bary: Vector3 = Geometry3D.get_triangle_barycentric_coords(hit, verts[i], verts[i + 1], verts[i + 2])
		var a: float = 1.0
		if look.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
			a = (colors[i].a * bary.x + colors[i + 1].a * bary.y + colors[i + 2].a * bary.z) * look.albedo_color.a
		if look.distance_fade_mode == BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA:
			a *= smoothstep(look.distance_fade_min_distance, look.distance_fade_max_distance, eye.distance_to(hit))
		clear *= 1.0 - a
	return 1.0 - clear


func test_the_wind_ribbon_glows_the_same_on_both_sides() -> void:
	for w: String in WORLDS:
		await _open(w)
		var node: MeshInstance3D = _hub.get_content().find_child("WindRoadRibbon", true, false).find_child("Mesh", true, false) as MeshInstance3D
		var look: BaseMaterial3D = node.mesh.surface_get_material(0) as BaseMaterial3D
		assert_int(look.cull_mode).is_equal(BaseMaterial3D.CULL_DISABLED)
		assert_int(look.shading_mode).is_equal(BaseMaterial3D.SHADING_MODE_UNSHADED)
		var p: LowPolyPalette = LowPolyPalette.from_theme(_hub.get_world_definition().theme["palette"])
		for c: Color in (node.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray):
			if c.a > 0.3:                                                # 하늘과 같은 색이면 그림에 난 구멍으로 보인다
				var gap: float = Vector3(c.r - p.sky_bottom.r, c.g - p.sky_bottom.g, c.b - p.sky_bottom.b).length()
				assert_float(gap).override_failure_message("%s: the ribbon has the colour of the sky (%s)" % [w, c]).is_greater(0.12)


func test_the_camera_stops_before_the_windmill_blades() -> void:
	await _open("robo_factory")
	var npc: NpcView = _hub.get_npc(&"robo_factory.npc_mi")
	var blades: Node3D = _hub.get_content().find_child("WindmillBladesSpin", true, false) as Node3D
	assert_bool(blades.is_visible_in_tree()).is_true()
	var disc: AABB = (blades.find_child("Mesh", true, false) as MeshInstance3D).mesh.get_aabb()
	var reach: float = disc.size.y * 0.5
	var axis: Vector3 = blades.global_basis.z.normalized()
	var swept := PackedStringArray()
	for x: float in [-9.6, -9.36, -9.1]:                                   # 미와 바람개비 사이에서 말을 거는 자리들
		for facing: float in [-90.0, -98.0, -105.0, -112.0, -120.0]:
			var ahead := Vector3(sin(deg_to_rad(facing)), 0.0, cos(deg_to_rad(facing)))
			_hub.get_player().place_at(Vector3(x, 0.05, -2.55), ahead)
			_hub.get_camera_controller().snap(true)
			await _frames(3)
			var eye: Vector3 = _camera().global_position
			var aside: Vector3 = _camera().global_basis.x * 0.3                  # 몸의 폭
			var nearest: float = INF
			for body: Vector3 in [_hub.get_player().global_position, npc.global_position]:
				for to: Vector3 in [body + Vector3.UP * 0.4 - aside, body + Vector3.UP * 0.4 + aside, body + Vector3.UP * 1.2]:
					var a: float = (eye - blades.global_position).dot(axis)
					var b: float = (to - blades.global_position).dot(axis)
					if signf(a) != signf(b):
						nearest = minf(nearest, (eye.lerp(to, a / (a - b)) - blades.global_position).length())
			if nearest < reach:
				swept.append("x %.2f facing %.0f: %.2f m from the axis" % [x, facing, nearest])
	assert_array(swept).override_failure_message("the blades sweep between the camera and Boko or Mi: %s" % ", ".join(swept)).is_empty()
	# 날개는 몸을 막지 않는다 — 카메라 층에만 있다
	for body: Node in blades.find_children("*", "CollisionObject3D", true, false):
		assert_int((body as CollisionObject3D).collision_layer).is_equal(PlayerTuning.bit(PlayerTuning.LAYER_CAMERA))
	assert_int(_hub.get_player().collision_mask & PlayerTuning.bit(PlayerTuning.LAYER_CAMERA)).is_equal(0)


# ------------------------------------------------------------------------------------------------ 이야기 다시 보기
func test_replaying_the_opening_shows_the_island_as_it_was() -> void:
	await _open("adventure_island")
	var ribbon: Node3D = _hub.get_content().find_child("WindRoadRibbon", true, false) as Node3D
	var now: Dictionary = _hub.get_state_props()
	assert_bool(ribbon.visible).is_true()
	assert_bool(_hub.play_cutscene(_hub.get_world_definition().hub_intro_cutscene, WorldHubController.TRIGGER_WORLD_INTRO)).is_true()
	assert_bool(ribbon.visible).override_failure_message("the story says the Wind Road broke, the ribbon still stands").is_false()
	_hub.handle_back()
	await _frames(1)
	assert_str(String(_hub.get_busy())).is_equal("")
	assert_bool(ribbon.visible).is_true()
	assert_dict(_hub.get_state_props()).is_equal(now)
