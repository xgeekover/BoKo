extends GdUnitTestSuite
## AudioManager P2 기본(ARCHITECTURE §5.15 — 계획 표 밖 회귀 시험이라 ID 태그가 없다): 효과음 키 해석·풀 8개·실패 = false + WARN 한 번·
## 버스(Sfx·Music·Voice) 음량·버튼 소리 · 충돌 층 이름(project.godot — Queen Q-B2). **실물**: AudioManager·ResourceManager·CoreDataLoader
## (실제 asset_keys.json·소리 파일)·AudioServer(헤드리스 오디오 드라이버). **대역**: TestServices(MemoryLogSink 등).

var _services: AppServices = null
var _mem: MemoryLogSink = null
var _audio: AudioManager = null


func before_test() -> void:
	_mem = MemoryLogSink.new()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _mem,
			"config": TestServices.default_config("user://test/audio_manager/")})
	_audio = AudioManager.new()
	add_child(_audio)
	_audio.setup(_services)


func after_test() -> void:
	if _audio != null and is_instance_valid(_audio):
		_audio.queue_free()
	await get_tree().process_frame
	_services.dispose()


func test_core_sfx_keys_play_through_the_pool() -> void:
	for key: StringName in [&"core.sfx.foot_grass", &"core.sfx.jump", &"core.sfx.land", &"core.sfx.interact", &"core.sfx.ui_tap"]:
		assert_bool(_audio.play_sfx(key)).override_failure_message(String(key)).is_true()
	assert_int(_audio.get_pool_size()).is_equal(AudioManager.SFX_POOL_SIZE)
	for i: int in range(AudioManager.SFX_POOL_SIZE + 3):   # 풀보다 많이 — 가장 오래된 것을 끊고 계속 재생(실패 없음)
		assert_bool(_audio.play_sfx(&"core.sfx.foot_grass")).is_true()
	assert_int(_audio.get_pool_size()).is_equal(AudioManager.SFX_POOL_SIZE)
	assert_int(_audio.played_count(&"core.sfx.foot_grass")).is_equal(AudioManager.SFX_POOL_SIZE + 4)
	var foot: AudioStream = _services.assets.get_loaded("res://assets/audio/sfx/foot_grass.tres") as AudioStream
	assert_bool(foot is AudioStreamRandomizer).is_true()                 # core 범위에 쥐었다(공용 효과음 §7.3)
	assert_array(Array(_services.assets.list_scope(AssetLoaderPort.SCOPE_CORE))).contains(["res://assets/audio/sfx/foot_grass.tres"])
	assert_int(_mem.count(BokoLog.Level.WARN, &"scene")).is_equal(0)


func test_unknown_sound_is_false_with_one_warning() -> void:
	assert_bool(_audio.play_sfx(&"core.sfx.no_such_sound")).is_false()
	assert_bool(_audio.play_sfx(&"core.sfx.no_such_sound")).is_false()
	assert_int(_mem.consume(BokoLog.Level.WARN, &"scene", &"sfx_unresolved")).is_equal(1)   # 참조마다 한 번
	assert_int(_audio.played_count(&"core.sfx.no_such_sound")).is_equal(0)


func test_buses_follow_audio_settings() -> void:
	for bus: StringName in [&"Music", &"Sfx", &"Voice"]:
		assert_int(AudioServer.get_bus_index(bus)).is_greater(0)
	var before: int = AudioServer.bus_count
	_audio.setup(_services)                                                # 두 번째 조립이 버스를 또 만들지 않는다
	assert_int(AudioServer.bus_count).is_equal(before)
	_audio.apply_volumes({"master": 0.8, "sfx": 0.5, "music": 0.0})
	var sfx: int = AudioServer.get_bus_index(&"Sfx")
	assert_float(db_to_linear(AudioServer.get_bus_volume_db(sfx))).is_equal_approx(0.5, 0.001)
	assert_bool(AudioServer.is_bus_mute(sfx)).is_false()
	assert_bool(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music"))).is_true()
	assert_float(_audio.get_applied_volume("sfx")).is_equal_approx(0.5, 0.001)
	_audio.preview_volume(&"sfx", 0.25)
	assert_float(db_to_linear(AudioServer.get_bus_volume_db(sfx))).is_equal_approx(0.25, 0.001)
	assert_str(String((_audio.get_child(0) as AudioStreamPlayer).bus)).is_equal("Sfx")   # 효과음 풀은 Sfx 버스


func test_any_button_press_plays_the_tap_sound() -> void:
	_audio.clear_play_log()
	var b := Button.new()
	add_child(b)                                                           # 트리에 들어오는 버튼(node_added)
	b.pressed.emit()
	assert_int(_audio.played_count(&"core.sfx.ui_tap")).is_equal(1)
	_audio.play_ui(&"back")
	assert_int(_audio.played_count(&"core.sfx.ui_tap")).is_equal(2)
	b.queue_free()


func test_physics_layer_names_match_player_tuning() -> void:
	# Q-B2: 편집기 표시용 이름(동작 무관) — PlayerTuning.LAYER_* 번호와 같은 자리
	var want: Dictionary = {PlayerTuning.LAYER_WORLD: "World", PlayerTuning.LAYER_PLAYER: "Player", PlayerTuning.LAYER_NPC: "NPC",
			PlayerTuning.LAYER_INTERACT: "Interact", PlayerTuning.LAYER_BOUNDARY: "Boundary", PlayerTuning.LAYER_CAMERA: "Camera"}
	for layer: int in want.keys():
		assert_str(String(ProjectSettings.get_setting("layer_names/3d_physics/layer_%d" % layer, ""))).is_equal(String(want[layer]))
