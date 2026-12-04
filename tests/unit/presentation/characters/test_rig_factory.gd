extends GdUnitTestSuite
## RigFactory(ADR-0010 결정 5): core.rig.* 키 → 구현 선택, 그리고 **리그 교체 시험** — 리그 구현을 데이터(asset_keys source)나
## 코드(register_builder)로 바꿔도 소비 쪽 코드(아래 RigConsumer — PlayerController·ActorView가 리그를 쓰는 방식 그대로)는 한 줄도
## 바뀌지 않는다. 대역: FakeAssetLoader(tests/support — 자산 키 해석만), 이 파일 안 SwapRig(CharacterRig 최소 구현, class_name 없음).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"


## 소비 코드 흉내: CharacterRig 타입만 안다(구현 이름 없음). 걷다가 점프하고 끝날 때까지 기다린 뒤 모자 소켓을 확인한다.
class RigConsumer:
	extends RefCounted
	var trace: PackedStringArray = PackedStringArray()

	func drive(rig: CharacterRig, tree: SceneTree) -> bool:
		rig.set_playback_speed(8.0)
		rig.set_locomotion(1.0)
		rig.apply_cosmetics({})
		var done: Array[StringName] = []
		var cb := func(s: StringName) -> void: done.append(s)
		rig.state_finished.connect(cb)
		rig.play_state(&"jump", {"height_delta": 1})
		var start: int = Time.get_ticks_msec()
		while done.is_empty() and Time.get_ticks_msec() - start < 3000:
			await tree.process_frame
		rig.state_finished.disconnect(cb)
		trace.append("finished:" + ",".join(done))
		trace.append("walk_len:%.2f" % rig.get_state_duration(&"walk"))
		var ok: bool = done.size() == 1 and done[0] == &"jump"
		for s: StringName in [&"head", &"back", &"hand_r", &"face"]:
			ok = ok and rig.get_socket(s) != null
		return ok


## 다른 구현(최종 마스코트 GLB 리그를 흉내) — 메시 없음, 타이머로 상태를 끝낸다
class SwapRig:
	extends CharacterRig
	var played: Array[StringName] = []
	var _sockets: Dictionary = {}
	var _speed: float = 1.0

	func _init() -> void:
		for s: StringName in [&"head", &"back", &"hand_r", &"face"]:
			var n := Node3D.new()
			n.name = String(s)
			add_child(n)
			_sockets[s] = n

	func play_state(state: StringName, _params: Dictionary = {}) -> void:
		played.append(state)
		if state in [&"turn", &"jump", &"interact", &"success", &"fail"]:
			get_tree().create_timer(get_state_duration(state) / _speed).timeout.connect(func() -> void: state_finished.emit(state))

	func get_state_duration(_state: StringName) -> float:
		return 0.2

	func set_locomotion(_speed_ratio: float) -> void:
		pass

	func set_playback_speed(multiplier: float) -> void:
		_speed = maxf(multiplier, 0.01)

	func apply_cosmetics(_loadout: Dictionary) -> void:
		pass

	func get_socket(socket: StringName) -> Node3D:
		return _sockets.get(socket, null)


func _table() -> AssetKeyTable:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(KEYS_FILE))
	var r: Result = AssetKeyTable.from_dict(j.data)
	return r.value


func test_rig_keys_select_procedural_implementations() -> void:
	var f: RigFactory = RigFactory.from_key_table(_table())
	var boko: CharacterRig = f.create(&"core.rig.boko")
	assert_bool(boko is ProceduralBokoRig).is_true()
	assert_str(f.last_warning).is_empty()
	boko.free()
	var shapes: Dictionary = {&"core.rig.npc_basic": "basic", &"core.rig.npc_cylinder": "cylinder", &"core.rig.npc_box": "box",
			&"core.rig.npc_cone": "cone", &"core.rig.npc_sphere": "sphere", &"core.rig.npc_turtle": "turtle", &"core.rig.tangly": "tangly"}
	for key: StringName in shapes.keys():
		var npc: CharacterRig = f.create(key)
		assert_bool(npc is ProceduralNpcRig).override_failure_message(String(key)).is_true()
		assert_str(String((npc as ProceduralNpcRig).shape)).is_equal(String(shapes[key]))
		npc.free()


func test_unknown_rig_key_falls_back_with_warning() -> void:
	var sink := MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [sink]
	var f: RigFactory = RigFactory.from_key_table(_table(), null, BokoLog.new(sinks, BokoLog.Level.DEBUG))
	var rig: CharacterRig = f.create(&"core.rig.does_not_exist")
	assert_object(rig).is_not_null()
	assert_bool(rig is ProceduralNpcRig).is_true()
	assert_str(f.last_warning).contains("core.rig.does_not_exist")
	assert_int(sink.consume(BokoLog.Level.WARN, &"scene", &"rig_unknown_key")).is_equal(1)
	assert_array(sink.unconsumed_errors()).is_empty()     # DT-12 ②: 경고 경로에 예상 밖 ERROR 없음(수정 라운드 — 자기 suite)
	rig.free()


func test_factory_resolves_keys_through_asset_loader_port() -> void:
	var assets := FakeAssetLoader.new()
	assets.asset_keys = {"core.rig.boko": "procedural:boko", "core.mesh.hat_straw": "procedural:hat_straw"}
	var f: RigFactory = RigFactory.from_assets(assets)
	var rig: ProceduralRig = f.create(&"core.rig.boko", {&"hat": {"kind": "procedural", "key": "core.mesh.hat_straw"}}) as ProceduralRig
	assert_object((rig.get_cosmetic_node(&"hat") as MeshInstance3D).mesh).is_same(f.library().build_mesh(&"hat_straw"))
	assert_bool(assets.calls.has("resolve:core.rig.boko")).is_true()
	assert_bool(assets.calls.has("resolve:core.mesh.hat_straw")).is_true()
	rig.free()


func test_rig_swap_by_data_keeps_consumer_code_unchanged() -> void:
	# 같은 키 core.rig.boko — asset_keys의 source만 바꾼다(데이터 교체)
	var consumer := RigConsumer.new()
	var results: Array[String] = []
	for source: String in ["procedural:boko", "procedural:npc_box"]:
		var assets := FakeAssetLoader.new()
		assets.asset_keys = {"core.rig.boko": source}
		var rig: CharacterRig = RigFactory.from_assets(assets).create(&"core.rig.boko")
		add_child(rig)
		var ok: bool = await consumer.drive(rig, get_tree())
		assert_bool(ok).override_failure_message("consumer failed with " + source).is_true()
		results.append(rig.get_class() + ":" + String(rig.get_script().get_global_name()))
		await get_tree().process_frame
		remove_child(rig)
		rig.free()
	assert_array(results).contains_exactly(["Node3D:ProceduralBokoRig", "Node3D:ProceduralNpcRig"])


func test_rig_swap_by_registered_builder_keeps_consumer_code_unchanged() -> void:
	# 코드로 다른 구현을 등록(향후 GltfCharacterRig 자리) — 소비 코드(RigConsumer)는 같은 것을 그대로 쓴다
	var f: RigFactory = RigFactory.from_key_table(_table())
	var made: Array[SwapRig] = []
	f.register_builder("procedural:boko", func() -> CharacterRig:
		var r := SwapRig.new()
		made.append(r)
		return r)
	var rig: CharacterRig = f.create(&"core.rig.boko")
	assert_bool(rig is SwapRig).is_true()
	add_child(rig)
	var consumer := RigConsumer.new()
	var ok: bool = await consumer.drive(rig, get_tree())
	assert_bool(ok).is_true()
	assert_array(made[0].played).contains_exactly([&"jump"])
	assert_str(consumer.trace[0]).is_equal("finished:jump")
	await get_tree().process_frame
	remove_child(rig)
	rig.free()


func test_consumer_code_does_not_name_rig_implementations() -> void:
	# 구현 클래스 이름(ProceduralBokoRig·ProceduralNpcRig·ProceduralRig)은 리그 구현 모듈(characters/·procedural/) 밖에서 쓰지 않는다 —
	# PlayerController(explore)·ActorView(puzzle)·조립(app)은 CharacterRig·RigFactory만 안다(ADR-0010 결정 5)
	var hits: PackedStringArray = PackedStringArray()
	_scan("res://presentation", hits)
	assert_array(Array(hits)).override_failure_message("implementation names outside characters/: " + ", ".join(hits)).is_empty()


func _scan(dir: String, hits: PackedStringArray) -> void:
	if dir.begins_with("res://presentation/characters") or dir.begins_with("res://presentation/procedural"):
		return
	for f: String in DirAccess.get_files_at(dir):
		if not f.ends_with(".gd") and not f.ends_with(".tscn"):
			continue
		var text: String = FileAccess.get_file_as_string(dir.path_join(f))
		for token: String in ["ProceduralBokoRig", "ProceduralNpcRig", "ProceduralRig"]:
			if text.contains(token):
				hits.append("%s:%s" % [dir.path_join(f), token])
	for d: String in DirAccess.get_directories_at(dir):
		_scan(dir.path_join(d), hits)
