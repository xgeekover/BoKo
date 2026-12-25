extends GdUnitTestSuite
## ProceduralBokoRig·ProceduralNpcRig가 CharacterRig 계약(ARCHITECTURE §9.1)을 지키는지: 상태 8개 전이·길이·state_finished·
## 제자리(루트 모션 없음)·재생 속도·소켓 4개·꾸미기 적용. 실물 리그 + 실물 자산 키 표(core/data/assets/asset_keys.json) — 대역 없음.
## 시간이 드는 시험은 재생 속도를 올리고 실제 프레임을 기다린다(headless에서도 트윈은 돈다).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const ONE_SHOT: Array[StringName] = [&"turn", &"jump", &"interact", &"success", &"fail"]

var _finished: Array[StringName] = []


func _factory() -> RigFactory:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(KEYS_FILE))
	var r: Result = AssetKeyTable.from_dict(j.data)
	return RigFactory.from_key_table(r.value)


func _spawn(rig_id: StringName = &"core.rig.boko", loadout: Dictionary = {}) -> ProceduralRig:
	var rig: ProceduralRig = _factory().create(rig_id, loadout) as ProceduralRig
	add_child(rig)
	_finished.clear()
	rig.state_finished.connect(_on_finished)
	return rig


func _on_finished(state: StringName) -> void:
	_finished.append(state)


func _wait_finished(count: int, timeout_ms: int) -> void:
	var start: int = Time.get_ticks_msec()
	while _finished.size() < count and Time.get_ticks_msec() - start < timeout_ms:
		await get_tree().process_frame


func _despawn(rig: Node) -> void:
	await get_tree().process_frame
	remove_child(rig)
	rig.free()


func test_durations_cover_all_eight_states() -> void:
	var rig: ProceduralRig = _spawn()
	for s: StringName in CharacterRig.STATES:
		assert_float(rig.get_state_duration(s)).override_failure_message(String(s)).is_greater(0.0)
	assert_float(rig.get_state_duration(&"walk")).is_equal_approx(0.45, 0.0001)   # GAME_DESIGN §3.3 칸당
	assert_float(rig.get_state_duration(&"nope")).is_equal(0.0)
	await _despawn(rig)


func test_locomotion_blend_selects_idle_walk_run() -> void:
	var rig: ProceduralRig = _spawn()
	assert_str(String(rig.get_current_state())).is_equal("idle")
	rig.set_locomotion(0.5)
	assert_str(String(rig.get_current_state())).is_equal("walk")
	rig.set_locomotion(1.6)
	assert_str(String(rig.get_current_state())).is_equal("run")
	rig.set_locomotion(5.0)
	assert_float(rig.get_locomotion()).is_equal(2.0)
	rig.set_locomotion(-1.0)
	assert_str(String(rig.get_current_state())).is_equal("idle")
	rig.play_state(&"walk")
	assert_float(rig.get_locomotion()).is_equal(1.0)
	rig.play_state(&"run")
	assert_str(String(rig.get_current_state())).is_equal("run")
	await _despawn(rig)


func test_each_one_shot_state_emits_state_finished_and_returns_to_loop_state() -> void:
	var rig: ProceduralRig = _spawn()
	rig.set_playback_speed(8.0)
	rig.set_locomotion(1.0)
	for s: StringName in ONE_SHOT:
		_finished.clear()
		rig.play_state(s, {"direction": &"left", "height_delta": 1, "kind": &"fall"})
		assert_str(String(rig.get_current_state())).is_equal(String(s))
		assert_bool(rig.is_playing_one_shot()).is_true()
		await _wait_finished(1, 3000)
		assert_array(_finished).override_failure_message("no state_finished for " + String(s)).contains_exactly([s])
		assert_str(String(rig.get_current_state())).is_equal("walk")
	await _despawn(rig)


func test_loop_states_never_emit_state_finished() -> void:
	var rig: ProceduralRig = _spawn()
	rig.set_playback_speed(16.0)
	for s: StringName in [&"idle", &"walk", &"run", &"walk"]:
		rig.play_state(s, {"bump": true})
		await await_millis(120)
	assert_array(_finished).is_empty()
	await _despawn(rig)


func test_interrupted_one_shot_still_reports_finished() -> void:
	var rig: ProceduralRig = _spawn()
	rig.play_state(&"success")
	rig.play_state(&"jump")
	await _wait_finished(1, 1000)
	assert_array(_finished).contains_exactly([&"success"])
	rig.set_playback_speed(8.0)
	await _wait_finished(2, 3000)
	assert_array(_finished).contains_exactly([&"success", &"jump"])
	await _despawn(rig)


func test_playback_speed_scales_one_shot_length() -> void:
	var rig: ProceduralRig = _spawn()
	rig.set_playback_speed(6.0)
	var start: int = Time.get_ticks_msec()
	rig.play_state(&"success")
	await _wait_finished(1, 3000)
	var elapsed_fast: int = Time.get_ticks_msec() - start
	# 1.2 s 상태가 6배속이면 0.2 s — 프레임 여유를 두고 1.0배속 길이보다 확실히 짧다
	assert_int(elapsed_fast).is_less(int(rig.get_state_duration(&"success") * 1000.0 * 0.6))
	rig.set_playback_speed(1.0)
	_finished.clear()
	start = Time.get_ticks_msec()
	rig.play_state(&"turn")
	await _wait_finished(1, 3000)
	assert_int(Time.get_ticks_msec() - start).is_greater_equal(int(rig.get_state_duration(&"turn") * 1000.0 * 0.85))
	rig.set_playback_speed(0.0)
	assert_float(rig.get_playback_speed()).is_greater(0.0)
	await _despawn(rig)


func test_animation_is_in_place_and_parts_return_to_rest() -> void:
	var rig: ProceduralRig = _spawn()
	rig.position = Vector3(3, 1, -2)
	rig.rotation = Vector3(0, 0.7, 0)
	var root_before: Transform3D = rig.transform
	var model: Node3D = rig.get_node("Model")
	var body: Node3D = rig.get_node("Model/Body")
	var model_rest: Transform3D = model.transform
	var body_rest: Transform3D = body.transform
	rig.set_playback_speed(4.0)
	for s: StringName in ONE_SHOT:
		_finished.clear()
		rig.play_state(s, {"height_delta": 2})
		await await_millis(40)
		assert_bool(rig.transform.is_equal_approx(root_before)).override_failure_message("root moved during " + String(s)).is_true()
		await _wait_finished(1, 3000)
		assert_bool(rig.transform.is_equal_approx(root_before)).is_true()
		assert_bool(model.transform.is_equal_approx(model_rest)).override_failure_message("model not at rest after " + String(s)).is_true()
	# 반복 자세는 쉬는 자세 둘레에서만(몸 피벗 위치 차이 < 0.1 m)
	rig.set_locomotion(2.0)
	await await_millis(100)
	assert_float(body.position.distance_to(body_rest.origin)).is_less(0.1)
	await _despawn(rig)


func test_unknown_state_is_ignored_with_warning() -> void:
	var rig: ProceduralRig = _spawn()
	rig.play_state(&"dance")
	assert_str(String(rig.get_current_state())).is_equal("idle")
	assert_bool(rig.is_playing_one_shot()).is_false()
	assert_str(rig.last_warning).contains("dance")
	await _despawn(rig)


func test_every_rig_has_the_four_sockets() -> void:
	var f: RigFactory = _factory()
	for key: StringName in [&"core.rig.boko", &"core.rig.npc_basic", &"core.rig.npc_cylinder", &"core.rig.npc_box",
			&"core.rig.npc_cone", &"core.rig.npc_sphere", &"core.rig.npc_turtle", &"core.rig.tangly"]:
		var rig: CharacterRig = f.create(key)
		for s: StringName in [&"head", &"back", &"hand_r", &"face"]:
			var sock: Node3D = rig.get_socket(s)
			assert_object(sock).override_failure_message("%s missing socket %s" % [key, s]).is_not_null()
			assert_bool(rig.is_ancestor_of(sock)).is_true()
		assert_object(rig.get_socket(&"tail")).is_null()
		rig.free()


func test_boko_sockets_follow_game_design_positions() -> void:
	var rig: ProceduralRig = _spawn()
	var body: Node3D = rig.get_node("Model/Body")
	var head: Node3D = rig.get_socket(&"head")
	var back: Node3D = rig.get_socket(&"back")
	var face: Node3D = rig.get_socket(&"face")
	# 몸 중심(몸 피벗 + 몸 높이 절반) 기준 head (0, +0.33, 0) · back (0, +0.05, +0.30) — GAME_DESIGN §3.5. 앞 = −Z
	var center: Vector3 = body.position + Vector3(0.0, BokoParts.BODY_SIZE.y * 0.5, 0.0)
	assert_bool((body.position + head.position).is_equal_approx(center + Vector3(0.0, 0.33, 0.0))).is_true()
	assert_bool((body.position + back.position).is_equal_approx(center + Vector3(0.0, 0.05, 0.3))).is_true()
	assert_float(face.position.z).is_less(-BokoParts.BODY_SIZE.z * 0.5)
	await _despawn(rig)


func test_default_loadout_is_explorer_hat_and_coral() -> void:
	var rig: ProceduralRig = _spawn()
	var hat: Node3D = rig.get_cosmetic_node(&"hat")
	assert_object(hat).is_not_null()
	assert_object(hat.get_parent()).is_same(rig.get_socket(&"head"))
	assert_object((hat as MeshInstance3D).mesh).is_same(rig.library.build_mesh(&"hat_explorer"))
	assert_str(rig.get_body_color().to_html(false)).is_equal(LowPolyPalette.BOKO_BODY.to_html(false))
	assert_object(rig.get_cosmetic_node(&"outfit")).is_null()
	await _despawn(rig)


func test_apply_cosmetics_attaches_to_sockets_and_recolors_body() -> void:
	var rig: ProceduralRig = _spawn()
	var head: Node3D = rig.get_socket(&"head")
	rig.apply_cosmetics({
		&"hat": {"kind": "procedural", "key": "core.mesh.hat_straw", "color": null, "socket": null},
		&"outfit": {"kind": "procedural", "key": "core.mesh.outfit_scarf"},
		&"accessory": {"kind": "procedural", "key": "core.mesh.outfit_glasses", "socket": "face"},
		&"body_color": {"kind": "procedural", "key": "", "color": "#4D8BFF"},
	})
	assert_object(rig.get_cosmetic_node(&"hat").get_parent()).is_same(head)
	assert_object((rig.get_cosmetic_node(&"hat") as MeshInstance3D).mesh).is_same(rig.library.build_mesh(&"hat_straw"))
	assert_int(head.get_child_count()).is_equal(1)   # 기본 모자는 대체되었다
	assert_object(rig.get_cosmetic_node(&"accessory").get_parent()).is_same(rig.get_socket(&"face"))
	assert_str(String(rig.get_cosmetic_node(&"outfit").get_parent().name)).is_equal("OutfitAnchor")
	assert_str(rig.get_body_color().to_html(false)).is_equal("4d8bff")
	# 손 소켓 + 모자 색 물들이기, 다시 입히면 이전 장식은 사라진다(쌓이지 않음)
	rig.apply_cosmetics({&"accessory": {"kind": "procedural", "key": "core.mesh.acc_flag"},
			&"hat": {"kind": "procedural", "key": "core.mesh.cloud", "color": "#5FBF4A"}})
	assert_object(rig.get_cosmetic_node(&"accessory").get_parent()).is_same(rig.get_socket(&"hand_r"))
	assert_object(rig.get_cosmetic_node(&"outfit")).is_null()
	var tinted: MeshInstance3D = rig.get_cosmetic_node(&"hat") as MeshInstance3D
	assert_object(tinted.get_surface_override_material(0)).override_failure_message("hat colour not applied").is_not_null()   # (P5-I0 CR-WB1) 표면별 물들이기
	assert_object(tinted.material_override).is_null()
	assert_int(head.get_child_count()).is_equal(1)
	assert_int(rig.get_socket(&"face").get_child_count()).is_equal(0)
	assert_str(rig.get_body_color().to_html(false)).is_equal(LowPolyPalette.BOKO_BODY.to_html(false))
	await _despawn(rig)


## (P5-I0 — Queen D-098 CR-WB1) 꾸미기 색은 불투명 표면만 — 우주 헬멧(hat_bubble) 유리 구(두 번째 표면, 반투명 재질)는 색을 줘도 반투명 그대로.
## 그려진 값 = 표면별 덮어쓰기 재질: 표면 0(몸) = 그 색 · 표면 1(유리) = 덮어쓰기 없음(메시 재질 = 투명도 켜짐) · material_override 없음
func test_cosmetic_colour_keeps_glass_surfaces_transparent() -> void:
	var rig: ProceduralRig = _spawn()
	rig.apply_cosmetics({&"hat": {"kind": "procedural", "key": "core.mesh.hat_bubble", "color": "#E46F9C"}})
	var mi: MeshInstance3D = rig.get_cosmetic_node(&"hat") as MeshInstance3D
	assert_int(mi.mesh.get_surface_count()).is_equal(2)
	assert_object(mi.material_override).override_failure_message("whole-mesh override paints the glass").is_null()
	# (D-193 검토 — 옛 기대는 "표면 0 = 그 색"이었다) 우주 헬멧은 여러 색을 스스로 지녀 색을 곱하지 않는다. 물들이기 자체는 유리를 비켜 간다
	assert_object(mi.get_surface_override_material(0)).is_null()
	var tint: StandardMaterial3D = LowPolyPalette.make_vertex_material(Color("#E46F9C"))
	ProceduralRig._tint_opaque_surfaces(mi, tint)
	assert_object(mi.get_surface_override_material(0)).is_same(tint)
	assert_object(mi.get_surface_override_material(1)).override_failure_message("glass surface was tinted").is_null()
	var glass: Material = mi.mesh.surface_get_material(1)
	assert_bool(glass is BaseMaterial3D and (glass as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED) \
			.override_failure_message("glass surface lost its transparency").is_true()
	# 색 없음 = 덮어쓰기 없음(예전 그대로)
	rig.apply_cosmetics({&"hat": {"kind": "procedural", "key": "core.mesh.hat_bubble", "color": null}})
	var plain: MeshInstance3D = rig.get_cosmetic_node(&"hat") as MeshInstance3D
	assert_object(plain.get_surface_override_material(0)).is_null()
	assert_object(plain.get_surface_override_material(1)).is_null()
	await _despawn(rig)


## (D-193 검토) 색을 스스로 지닌 꾸미기는 visual.color를 곱하지 않는다 — 톱니 헬멧의 강철 · 청록이 흙빛 · 풀빛으로, 잎사귀 모자가 시커먼 풀빛으로 변했다. 출시 모듈의
## 월드 모자 넷과 Core 모자 모두가 그런 메시다(그려진 색 = 메시의 색 그대로). 흰 바탕 메시(구름)는 전처럼 물든다
func test_a_colour_never_muddies_a_hat_that_has_its_own_colours() -> void:
	var rig: ProceduralRig = _spawn()
	for key: String in ["hat_gear", "hat_leaf", "hat_mushroom", "hat_bubble", "hat_explorer", "hat_straw", "hat_captain", "hat_crown"]:
		rig.apply_cosmetics({&"hat": {"kind": "procedural", "key": "core.mesh." + key, "color": "#D9A441"}})
		var hat: MeshInstance3D = rig.get_cosmetic_node(&"hat") as MeshInstance3D
		assert_object(hat.get_surface_override_material(0)).override_failure_message(key + " is tinted all over").is_null()
	rig.apply_cosmetics({&"hat": {"kind": "procedural", "key": "core.mesh.cloud", "color": "#D9A441"}})
	assert_object((rig.get_cosmetic_node(&"hat") as MeshInstance3D).get_surface_override_material(0)).is_not_null()
	await _despawn(rig)


func test_unbuildable_cosmetic_keeps_default_hat_and_logs_warning() -> void:
	var rig: ProceduralRig = _spawn()
	var sink := MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [sink]
	rig.logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)
	rig.apply_cosmetics({&"hat": {"kind": "procedural", "key": "core.mesh.no_such_hat"},
			&"accessory": {"kind": "scene", "key": "assets/hat.tscn"}})
	assert_object((rig.get_cosmetic_node(&"hat") as MeshInstance3D).mesh).is_same(rig.library.build_mesh(&"hat_explorer"))
	assert_object(rig.get_cosmetic_node(&"accessory")).is_null()
	assert_int(sink.consume(BokoLog.Level.WARN, &"scene", &"cosmetic_unbuildable")).is_equal(2)
	assert_array(sink.unconsumed_errors()).is_empty()     # DT-12 ②: 경고 경로에 예상 밖 ERROR 없음(수정 라운드 — 자기 suite)
	await _despawn(rig)


func test_npc_appearance_maps_to_loadout() -> void:
	var loadout: Dictionary = RigFactory.loadout_from_appearance({"body_color": "#E8B04A", "accessory": "core.mesh.acc_hardhat"})
	var rig: ProceduralRig = _spawn(&"core.rig.npc_box", loadout)
	assert_bool(rig is ProceduralNpcRig).is_true()
	assert_str(String((rig as ProceduralNpcRig).shape)).is_equal("box")
	assert_str(rig.get_body_color().to_html(false)).is_equal("e8b04a")
	# 안전모는 accessory 칸이지만 생성기 기본 자리 = head
	assert_object(rig.get_cosmetic_node(&"accessory").get_parent()).is_same(rig.get_socket(&"head"))
	assert_object(rig.get_cosmetic_node(&"hat")).is_null()
	assert_dict(RigFactory.loadout_from_appearance({})).is_empty()
	await _despawn(rig)


func test_play_state_before_entering_tree_is_applied_on_ready() -> void:
	var rig: ProceduralRig = _factory().create(&"core.rig.boko") as ProceduralRig
	_finished.clear()
	rig.state_finished.connect(_on_finished)
	rig.play_state(&"jump")
	rig.play_state(&"run")
	assert_str(String(rig.get_current_state())).is_equal("run")
	rig.play_state(&"interact")
	add_child(rig)
	rig.set_playback_speed(8.0)
	assert_str(String(rig.get_current_state())).is_equal("interact")
	await _wait_finished(1, 3000)
	assert_array(_finished).contains_exactly([&"interact"])
	await _despawn(rig)
