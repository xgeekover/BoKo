extends GdUnitTestSuite
## AudioManager P6(ARCHITECTURE §5.15 v0.9.17 P6 블록 · UI_UX_SPEC §6.14 "보드 사건" 열 · GAME_DESIGN §9.9·§10.2·§10.3 — 계획 표 밖 회귀 시험이라
## ID 태그가 없다. UI_UX_SPEC §6.14 보드 사건 소리 규칙 ① "대응 누락 = 시험 실패"가 test_every_simulation_event_type_has_a_sound_rule):
## 보드 사건 → 소리 표(16종 전부) · 한 명령 안 같은 키 한 번 · 목표는 참으로 바뀔 때만 · NPC 음높이 · 곡 고르기 표 · 교차 페이드·같은 곡 다시
## 시작 안 함 · 월드 곡 null = 멈춤 · 실행 중 소리 결(저역 통과 + −3 dB) · 창 떠나면 소리 끄기 + 읽어 주기 멈춤 · 끝 화면·대화 상자·보드 표현기
## 연결 · 편집기 제어 바 소리 · 합성 효과음·음악 파일 꼴.
## **실물**: AudioManager·ResourceManager·CoreDataLoader(실제 asset_keys.json·소리 파일)·AudioServer(헤드리스 Dummy 드라이버)·ControlBar·
## BoardPresenter·DialogueBox·EndingScreen(노드만 — 트리에 붙이지 않고 연결 함수로 넘긴다). **대역**: TestServices(MemoryLogSink 등) ·
## 이 파일 안 SpeechPort 대역 _Speech(stop 횟수만 센다 — 읽어 주기 포트 실구현은 P6-AX).

const KEYS_PATH := "res://core/data/assets/asset_keys.json"
## GAME_DESIGN §9.9 · §10.2 효과음 — 합성 파일(0.6.0 ADR-0032부터 모두 BoKo가 만든 것. foot_grass는 파일 넷의 묶음 .tres)(`assets/audio/sfx/boko_synth/`)
const SYNTH: Array[String] = ["run_start", "step", "stop", "reset", "foot_metal", "foot_moss", "foot_panel", "turn", "bump", "fall",
		"cloud_puff", "splash", "pickup_gem", "coin", "pickup_item", "switch", "bridge_extend", "door_open", "door_locked", "device_on",
		"conveyor", "deliver", "nothing", "goal", "level_up", "achievement", "unlock_world", "equip", "hint_open", "wind_bell", "npc_voice",
		"ui_tap", "block_pick", "block_snap", "block_reject", "block_delete", "param_change", "rewind", "star", "jump", "land", "interact",
		"success_1", "success_2", "success_3", "fail"]
## §9.9 "효과음(≤ 2 s)" — 진행 소리
const SHORT_2S: Array[String] = ["level_up", "achievement", "unlock_world"]
const MUSIC: Array[String] = ["title", "island", "factory", "forest", "space", "ending"]
const MUSIC_MAX_BYTES: int = 2500000    # 곡 하나 한도 2.5 MB(목표 2 MB — PERFORMANCE_PLAN에 소리 행이 없어 P6-SN이 정함, 넘는 곡은 메모 3절)


class _Speech extends SpeechPort:
	var stops: int = 0

	func list_voices(_locale: String) -> PackedStringArray:
		return PackedStringArray(["test"])

	func speak(_text: String, _locale: String, _volume: float) -> bool:
		return true

	func stop() -> void:
		stops += 1

	func is_speaking() -> bool:
		return false


var _services: AppServices = null
var _mem: MemoryLogSink = null
var _audio: AudioManager = null


func before_test() -> void:
	_mem = MemoryLogSink.new()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _mem,
			"config": TestServices.default_config("user://test/audio_p6/")})
	_audio = AudioManager.new()
	add_child(_audio)
	_audio.setup(_services)
	_audio.set_output_enabled_for_test(true)    # 헤드리스 Dummy 드라이버에서도 실제 재생 길(play·재생 위치)을 본다 — AudioManager 머리 주석


func after_test() -> void:
	assert_array(_mem.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_mem.unconsumed_errors())).is_empty()
	if _audio != null and is_instance_valid(_audio):
		_audio.set_focus_muted(false)
		_audio.queue_free()
	await get_tree().process_frame
	_services.dispose()


static func _ev(type: StringName, data: Dictionary = {}, seq: int = 0) -> SimulationEvent:
	var e := SimulationEvent.new()
	e.type = type
	e.seq = seq
	e.data = data
	return e


func _table() -> AssetKeyTable:
	var r: Result = AssetKeyTable.from_dict(JSON.parse_string(FileAccess.get_file_as_string(KEYS_PATH)) as Dictionary)
	assert_bool(r.ok).is_true()
	return r.value


## 규칙 ①: SimulationEventTypes.ALL 16종이 모두 표에 있고(소리 없는 사건 포함), 표가 내는 모든 키가 실제 자산 키다
func test_every_simulation_event_type_has_a_sound_rule() -> void:
	var rules: Array = AudioManager.EVENT_RULES.keys()
	assert_int(SimulationEventTypes.ALL.size()).is_equal(16)
	var missing: Array[String] = []
	for t: StringName in SimulationEventTypes.ALL:
		if not AudioManager.EVENT_RULES.has(t):
			missing.append(String(t))
	assert_array(missing).override_failure_message("event types without a sound rule: %s" % str(missing)).is_empty()
	assert_int(rules.size()).override_failure_message("rules for unknown event types: %s" % str(rules)).is_equal(16)
	var table: AssetKeyTable = _table()
	var produced: Array[StringName] = []
	for v: Variant in AudioManager.EVENT_RULES.values():
		var key: StringName = v
		if key != &"" and not String(key).begins_with("@"):
			produced.append(key)
	for sub: Dictionary in [AudioManager.FELL_SFX, AudioManager.COLLECT_SFX, AudioManager.FOOT_BY_STYLE]:
		for v2: Variant in sub.values():
			produced.append(v2 as StringName)
	for by_state: Variant in AudioManager.STATE_SFX.values():
		for v3: Variant in (by_state as Dictionary).values():
			produced.append(v3 as StringName)
	produced.append_array([AudioManager.CLOUD_PUFF, AudioManager.GOAL_SFX, AudioManager.NOTHING_SFX, AudioManager.LOCKED_SFX,
			AudioManager.NPC_VOICE, AudioManager.COLLECT_DEFAULT, AudioManager.FOOT_DEFAULT])
	for key2: StringName in produced:
		assert_bool(table.has_key(String(key2))).override_failure_message("rule key not in asset_keys.json: %s" % key2).is_true()


## UI_UX_SPEC §6.14 "보드 사건" 열 그대로(행마다)
func test_sfx_for_event_follows_the_feedback_table() -> void:
	var rows: Array = [
		[&"actor_moved", {}, &"grass", &"core.sfx.foot_grass"],
		[&"actor_moved", {}, &"metal", &"core.sfx.foot_metal"],
		[&"actor_moved", {}, &"forest", &"core.sfx.foot_moss"],
		[&"actor_moved", {}, &"space", &"core.sfx.foot_panel"],
		[&"actor_moved", {}, &"lava", &"core.sfx.foot_grass"],          # 모르는 값 = grass
		[&"actor_turned", {}, &"grass", &"core.sfx.turn"],
		[&"actor_jumped", {}, &"grass", &"core.sfx.jump"],
		[&"actor_blocked", {"reason": "wall"}, &"grass", &"core.sfx.bump"],
		[&"actor_fell", {"hazard": "fall"}, &"grass", &"core.sfx.fall"],
		[&"actor_fell", {"hazard": "water"}, &"grass", &"core.sfx.splash"],
		[&"actor_conveyed", {}, &"grass", &"core.sfx.conveyor"],
		[&"item_collected", {"entity_type": "gem"}, &"grass", &"core.sfx.pickup_gem"],
		[&"item_collected", {"entity_type": "coin"}, &"grass", &"core.sfx.coin"],
		[&"item_collected", {"entity_type": "key"}, &"grass", &"core.sfx.pickup_item"],
		[&"item_collected", {"entity_type": "package"}, &"grass", &"core.sfx.pickup_item"],
		[&"item_collected", {"entity_type": "fuel_cell"}, &"grass", &"core.sfx.pickup_item"],
		[&"item_delivered", {}, &"grass", &"core.sfx.deliver"],
		[&"entity_state_changed", {"entity_type": "switch", "to_state": "on", "cause": "interact"}, &"grass", &"core.sfx.switch"],
		[&"entity_state_changed", {"entity_type": "switch", "to_state": "off", "cause": "interact"}, &"grass", &"core.sfx.switch"],
		[&"entity_state_changed", {"entity_type": "bridge", "to_state": "extended", "cause": "link"}, &"grass", &"core.sfx.bridge_extend"],
		[&"entity_state_changed", {"entity_type": "bridge", "to_state": "retracted", "cause": "link"}, &"grass", &""],
		[&"entity_state_changed", {"entity_type": "door", "to_state": "open", "cause": "interact"}, &"grass", &"core.sfx.door_open"],
		[&"entity_state_changed", {"entity_type": "door", "to_state": "closed", "cause": "link"}, &"grass", &""],
		[&"entity_state_changed", {"entity_type": "device", "to_state": "on", "cause": "interact"}, &"grass", &"core.sfx.device_on"],
		[&"entity_state_changed", {"entity_type": "device", "to_state": "off", "cause": "link"}, &"grass", &""],
		[&"entity_state_changed", {"entity_type": "timed_platform", "to_state": "gone", "cause": "tick"}, &"grass", &"core.sfx.cloud_puff"],
		[&"entity_state_changed", {"entity_type": "npc", "to_state": "served", "cause": "interact"}, &"grass", &""],
		[&"entity_state_changed", {"entity_type": "conveyor", "to_state": "off", "cause": "link"}, &"grass", &""],
		[&"interacted_nothing", {"reason": "needs_key"}, &"grass", &"core.sfx.door_locked"],
		[&"interacted_nothing", {"reason": "nothing_here"}, &"grass", &"core.sfx.nothing"],
		[&"interacted_nothing", {"reason": "already_on"}, &"grass", &"core.sfx.nothing"],
		[&"npc_spoke", {"entity_id": "npc_a"}, &"grass", &"core.sfx.npc_voice"],
		[&"goal_progress", {"goal_index": 0, "satisfied": true}, &"grass", &"core.sfx.goal"],
		[&"goal_progress", {"goal_index": 0, "satisfied": false}, &"grass", &""],
		[&"actor_waited", {}, &"grass", &""],
		[&"out_of_fuel", {}, &"grass", &""],
		[&"resource_changed", {}, &"grass", &""],
		[&"item_used", {"item": "key"}, &"grass", &""],
	]
	for row: Array in rows:
		var got: StringName = AudioManager.sfx_for_event(_ev(row[0] as StringName, row[1] as Dictionary), row[2] as StringName)
		assert_str(String(got)).override_failure_message("%s %s → %s, want %s" % [row[0], str(row[1]), got, row[3]]).is_equal(String(row[3]))
	assert_str(String(AudioManager.sfx_for_event(null, &"grass"))).is_empty()


## 규칙 ②: 한 명령의 사건 열에서 같은 키는 한 번 · 목표 소리는 그 목표가 참으로 바뀔 때만(세대가 바뀌면 다시)
func test_play_for_events_plays_each_key_once_and_goal_only_when_it_becomes_satisfied() -> void:
	_audio.clear_play_log()
	var events: Array[SimulationEvent] = [
		_ev(&"entity_state_changed", {"entity_type": "switch", "to_state": "on", "cause": "interact"}, 1),
		_ev(&"entity_state_changed", {"entity_type": "switch", "to_state": "off", "cause": "link"}, 2),
		_ev(&"actor_turned", {}, 3),
		_ev(&"goal_progress", {"goal_index": 0, "satisfied": true}, 4),
		_ev(&"goal_progress", {"goal_index": 1, "satisfied": true}, 5),
	]
	_audio.play_for_events(events)
	assert_int(_audio.played_count(&"core.sfx.switch")).is_equal(1)
	assert_int(_audio.played_count(&"core.sfx.turn")).is_equal(1)
	assert_int(_audio.played_count(&"core.sfx.goal")).is_equal(1)
	var again: Array[SimulationEvent] = [_ev(&"goal_progress", {"goal_index": 0, "satisfied": true}, 6)]
	_audio.play_for_events(again)
	assert_int(_audio.played_count(&"core.sfx.goal")).is_equal(1)              # 이미 참 → 소리 없음
	var off: Array[SimulationEvent] = [_ev(&"goal_progress", {"goal_index": 0, "satisfied": false}, 7)]
	_audio.play_for_events(off)
	_audio.play_for_events(again)
	assert_int(_audio.played_count(&"core.sfx.goal")).is_equal(2)              # 거짓 → 참으로 다시 바뀜
	var silent: Array[SimulationEvent] = [_ev(&"actor_waited"), _ev(&"resource_changed"), _ev(&"out_of_fuel"), _ev(&"item_used")]
	var before: int = _audio.get_play_log().size()
	_audio.play_for_events(silent)
	assert_int(_audio.get_play_log().size()).is_equal(before)
	assert_int(_mem.count(BokoLog.Level.WARN, &"scene")).is_equal(0)


## 보드 표현기 연결: 명령 시작 때 0초 사건은 바로, 뒤 박자 사건은 plan 시각에(목표 = 앞 단계가 끝나는 때) · 표현이 취소되면(보드 즉시 배치 sync_to —
## 멈춤·처음 자리로) 남은 소리는 내지 않는다 · 새 세대 = 목표 기록 새로
func test_board_presenter_commands_play_on_the_beat_and_drop_cancelled_cues() -> void:
	var presenter := BoardPresenter.new()
	_audio._on_node_added(presenter)
	_audio.clear_play_log()
	var events: Array[SimulationEvent] = [
		_ev(&"actor_moved", {"from": Vector2i(0, 0), "to": Vector2i(0, 1)}, 1),
		_ev(&"item_collected", {"entity_type": "gem"}, 2),
		_ev(&"goal_progress", {"goal_index": 0, "satisfied": true}, 3),
	]
	presenter.command_started.emit(events, 1, 0)
	assert_int(_audio.played_count(&"core.sfx.foot_grass")).is_equal(1)        # t = 0 → 바로
	assert_int(_audio.played_count(&"core.sfx.pickup_gem")).is_equal(0)        # 걷기 박자 뒤 → 아직
	await get_tree().create_timer(BoardPresenter.WALK_SEC + BoardPresenter.INTERACT_SEC + 0.4).timeout
	assert_int(_audio.played_count(&"core.sfx.pickup_gem")).is_equal(1)        # 제 시각에 났다
	assert_int(_audio.played_count(&"core.sfx.goal")).is_equal(1)              # 마지막 박자 끝 — 명령이 제 시간에 끝나도 낸다
	var again: Array[SimulationEvent] = [
		_ev(&"actor_moved", {"from": Vector2i(0, 1), "to": Vector2i(0, 2)}, 4),
		_ev(&"item_collected", {"entity_type": "coin"}, 5),
	]
	presenter.command_started.emit(again, 1, 1)
	presenter.sync_to(null)                                                     # 멈춤·처음 자리로 = 즉시 배치 → 남은 소리 취소
	await get_tree().create_timer(BoardPresenter.WALK_SEC + BoardPresenter.INTERACT_SEC + 0.4).timeout
	assert_int(_audio.played_count(&"core.sfx.coin")).is_equal(0)
	var turn: Array[SimulationEvent] = [_ev(&"actor_turned", {}, 6), _ev(&"goal_progress", {"goal_index": 0, "satisfied": true}, 7)]
	presenter.command_started.emit(turn, 2, 0)                                  # 새 세대 — 목표 기록이 비어 다시 참으로 바뀜
	assert_int(_audio.played_count(&"core.sfx.turn")).is_equal(1)
	await get_tree().create_timer(BoardPresenter.TURN_SEC + 0.3).timeout
	assert_int(_audio.played_count(&"core.sfx.goal")).is_equal(2)
	presenter.free()


func test_npc_voice_pitch_is_deterministic_and_in_range() -> void:
	var ids: Array[StringName] = [&"adventure_island.npc_lumi", &"adventure_island.npc_bau", &"robo_factory.npc_gear", &"", &"한글.npc"]
	var seen: Dictionary = {}
	for id: StringName in ids:
		var p: float = AudioManager.npc_voice_pitch(id)
		assert_float(p).is_between(AudioManager.NPC_PITCH_MIN, AudioManager.NPC_PITCH_MAX)
		assert_float(AudioManager.npc_voice_pitch(id)).is_equal(p)
		seen[snappedf(p, 0.0001)] = true
	assert_int(seen.size()).override_failure_message("pitches should differ between NPCs").is_greater_equal(4)
	_audio.play_npc_voice(&"adventure_island.npc_lumi")
	var found: bool = false
	for c: Node in _audio.get_children():
		var pl := c as AudioStreamPlayer
		if pl != null and pl.playing and String(pl.name).begins_with("Sfx"):
			assert_float(pl.pitch_scale).is_equal_approx(AudioManager.npc_voice_pitch(&"adventure_island.npc_lumi"), 0.0001)
			found = true
	assert_bool(found).is_true()
	_audio.play_sfx(&"core.sfx.coin")                                           # 다음 효과음은 음높이 1배로 돌아온다
	for c2: Node in _audio.get_children():
		var pl2 := c2 as AudioStreamPlayer
		if pl2 != null and pl2.playing and pl2.stream == _services.assets.load_now(_services.assets.resolve("core.sfx.coin", ""), AssetLoaderPort.SCOPE_CORE):
			assert_float(pl2.pitch_scale).is_equal(1.0)


## 대화 상자 한 줄 = NPC 옹알이(그 NPC 음높이)
func test_dialogue_line_plays_npc_babble() -> void:
	var box := DialogueBox.new()
	_audio._on_node_added(box)
	_audio.clear_play_log()
	box.line_started.emit(0, "x.line")
	assert_int(_audio.played_count(AudioManager.NPC_VOICE)).is_equal(1)
	box.free()


## 출력 장치 없음(Dummy 드라이버 — 헤드리스 CI·벤치): play()는 하지 않지만 기록·곡 고르기·음량은 그대로(종료 때 재생 객체가 남지 않게 — N-SN-16)
func test_no_output_driver_records_without_starting_playbacks() -> void:
	_audio.set_output_enabled_for_test(false)
	_audio.clear_play_log()
	assert_bool(_audio.play_sfx(&"core.sfx.coin")).is_true()
	assert_int(_audio.played_count(&"core.sfx.coin")).is_equal(1)
	_audio.play_music(&"core.sfx.wind_bell", 0.0)
	assert_str(String(_audio.get_music_ref())).is_equal("core.sfx.wind_bell")
	assert_object(_audio.get_music_player().stream).is_not_null()
	for c: Node in _audio.get_children():
		var pl := c as AudioStreamPlayer
		if pl != null:
			assert_bool(pl.playing).override_failure_message(String(pl.name) + " started without an output driver").is_false()
	_audio.stop_music(0.0)
	assert_str(String(_audio.get_music_ref())).is_empty()


## 곡 고르기 표(GAME_DESIGN §10.3)
func test_music_for_picks_the_track_by_flow() -> void:
	var w: StringName = &"core.music.island"
	assert_str(String(AudioManager.music_for(GameState.Flow.MAIN_MENU, w, false))).is_equal("core.music.title")
	assert_str(String(AudioManager.music_for(GameState.Flow.WORLD_MAP, w, false))).is_equal("core.music.title")
	for f: GameState.Flow in [GameState.Flow.HUB, GameState.Flow.PUZZLE, GameState.Flow.RESULT]:
		assert_str(String(AudioManager.music_for(f, w, false))).is_equal("core.music.island")
		assert_str(String(AudioManager.music_for(f, &"", false))).is_empty()        # theme.music null → 멈춤(N-S-09)
	assert_str(String(AudioManager.music_for(GameState.Flow.HUB, w, true))).is_equal("core.music.ending")
	assert_str(String(AudioManager.music_for(GameState.Flow.WORLD_MAP, w, true))).is_equal("core.music.ending")
	assert_str(String(AudioManager.music_for(GameState.Flow.BOOT, w, false))).is_empty()


## 교차 페이드: 다른 곡 = 다른 플레이어, 같은 곡 = 다시 시작하지 않음, 빈 참조 = 멈춤. 곡 파일과 무관하게 재생 길을 보려고 효과음 키를 곡처럼 쓴다
func test_play_music_crossfades_and_keeps_the_same_track() -> void:
	var changes: Array[StringName] = []
	_audio.music_changed.connect(func(r: StringName) -> void: changes.append(r))
	_audio.play_music(&"core.sfx.wind_bell", 0.0)
	var first: AudioStreamPlayer = _audio.get_music_player()
	assert_bool(first.playing).is_true()
	assert_str(String(first.bus)).is_equal("Music")
	assert_str(String(_audio.get_music_ref())).is_equal("core.sfx.wind_bell")
	_audio.play_music(&"core.sfx.wind_bell", 0.0)
	assert_object(_audio.get_music_player()).is_same(first)                       # 같은 곡 — 다시 시작 없음
	_audio.play_music(&"core.sfx.level_up", 0.5)
	var second: AudioStreamPlayer = _audio.get_music_player()
	assert_object(second).is_not_same(first)
	assert_bool(second.playing).is_true()
	assert_bool(first.playing).is_true()                                          # 페이드 동안 둘 다
	await get_tree().create_timer(0.7).timeout
	assert_bool(first.playing).is_false()                                         # 페이드 끝 = 앞 곡 멈춤
	assert_float(second.volume_db).is_equal_approx(0.0, 0.01)
	_audio.play_music(&"", 0.0)
	assert_str(String(_audio.get_music_ref())).is_empty()
	assert_bool(second.playing).is_false()
	assert_array(changes).contains_exactly([&"core.sfx.wind_bell", &"core.sfx.level_up", &""])


## 풀 수 없는 곡 = WARN 한 번 + 멈춤(소리 없이 진행)
func test_unresolvable_music_stops_with_one_warning() -> void:
	_audio.play_music(&"core.sfx.coin", 0.0)
	_audio.play_music(&"core.music.no_such_track", 0.0)
	assert_str(String(_audio.get_music_ref())).is_empty()
	assert_bool(_audio.get_music_player().playing).is_false()
	_audio.play_music(&"core.music.no_such_track", 0.0)
	assert_int(_mem.consume(BokoLog.Level.WARN, &"scene", &"sfx_unresolved")).is_equal(1)


## 실행 중 소리 결(N-S-14): 편집 중 = Music 버스 저역 통과 ≈ 3,000 Hz + 음악 −3 dB · 실행 중 = 풀림(효과 꺼짐) + 0 dB · 0.5 s
func test_run_intensity_filters_music_while_editing() -> void:
	_audio.play_music(&"core.sfx.wind_bell", 0.0)
	_audio.set_run_intensity(false)
	assert_int(_audio.get_run_state()).is_equal(AudioManager.RUN_EDITING)
	await get_tree().create_timer(AudioManager.RUN_FILTER_SEC + 0.2).timeout
	assert_object(_audio.get_music_filter()).is_not_null()
	assert_bool(_audio.is_music_filter_enabled()).is_true()
	assert_float(_audio.get_music_filter().cutoff_hz).is_equal_approx(AudioManager.RUN_FILTER_HZ, 1.0)
	assert_float(_audio.get_music_run_db()).is_equal_approx(AudioManager.RUN_EDIT_DB, 0.01)
	assert_float(_audio.get_music_player().volume_db).is_equal_approx(AudioManager.RUN_EDIT_DB, 0.01)
	var bus: int = AudioServer.get_bus_index(&"Music")
	var count: int = AudioServer.get_bus_effect_count(bus)
	_audio.set_run_intensity(true)
	await get_tree().create_timer(AudioManager.RUN_FILTER_SEC + 0.2).timeout
	assert_int(_audio.get_run_state()).is_equal(AudioManager.RUN_RUNNING)
	assert_bool(_audio.is_music_filter_enabled()).is_false()
	assert_float(_audio.get_music_cutoff_hz()).is_equal_approx(AudioManager.FILTER_OPEN_HZ, 1.0)
	assert_float(_audio.get_music_player().volume_db).is_equal_approx(0.0, 0.01)
	_audio.set_run_intensity(false)
	await get_tree().create_timer(AudioManager.RUN_FILTER_SEC + 0.2).timeout
	assert_int(AudioServer.get_bus_effect_count(bus)).is_equal(count)          # 필터는 하나만(다시 더하지 않음)
	_audio._on_flow_changed(GameState.Flow.PUZZLE, GameState.Flow.HUB)           # 퍼즐 밖 = 필터 없음
	await get_tree().create_timer(AudioManager.RUN_FILTER_SEC + 0.2).timeout
	assert_int(_audio.get_run_state()).is_equal(AudioManager.RUN_NONE)
	assert_bool(_audio.is_music_filter_enabled()).is_false()


## 창 떠나면 소리 끄기(P6 규칙 ③ · SP-5): 설정 켬 → Master 음소거 + 읽어 주기 stop, 돌아오면 풀림 · 설정 끔 → 그대로
func test_focus_out_mutes_everything_and_stops_speech() -> void:
	var speech := _Speech.new()
	_services.speech = speech
	_audio.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_bool(AudioServer.is_bus_mute(AudioManager.MASTER_BUS)).is_true()
	assert_bool(_audio.is_focus_muted()).is_true()
	assert_int(speech.stops).is_equal(1)
	_audio.apply_volumes({"master": 0.8})                                       # 설정이 다시 걸려도 창 밖이면 음소거 그대로
	assert_bool(AudioServer.is_bus_mute(AudioManager.MASTER_BUS)).is_true()
	_audio.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	assert_bool(AudioServer.is_bus_mute(AudioManager.MASTER_BUS)).is_false()
	_services.settings.load_or_default()
	assert_bool(_services.settings.set_value(&"audio", &"mute_when_unfocused", false).ok).is_true()
	_audio.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_bool(AudioServer.is_bus_mute(AudioManager.MASTER_BUS)).is_false()
	assert_int(speech.stops).is_equal(1)
	_services.speech = null


## 끝 화면이 트리에 들어오면 엔딩 곡을 고르고, 나가면 흐름 곡으로 돌아간다
func test_ending_screen_switches_to_the_ending_track_and_back() -> void:
	_audio._on_flow_changed(GameState.Flow.BOOT, GameState.Flow.WORLD_MAP)
	assert_str(String(_audio.get_music_ref())).is_equal(_expected(&"core.music.title"))
	var ending := EndingScreen.new()
	_audio._on_node_added(ending)
	assert_str(String(_audio.get_music_ref())).is_equal(_expected(&"core.music.ending"))
	ending.tree_exiting.emit()
	assert_str(String(_audio.get_music_ref())).is_equal(_expected(&"core.music.title"))
	ending.free()
	_mem.consume(BokoLog.Level.WARN, &"scene", &"sfx_unresolved")


## 업적이 풀리면(이벤트 버스) 업적 소리 — 토스트가 화면 짝
func test_achievement_unlocked_plays_the_achievement_sound() -> void:
	_audio.clear_play_log()
	_services.events.achievement_unlocked.emit(&"first_run")
	assert_int(_audio.played_count(AudioManager.ACHIEVEMENT_SFX)).is_equal(1)


## 곡 키가 표에 있으면 그 참조, 없으면(곡을 못 구한 자리) 멈춤
func _expected(key: StringName) -> String:
	return String(key) if _table().has_key(String(key)) else ""


## 편집기: 제어 바 의도 신호 → 실행·한 단계·멈춤(건너뛰기 제외)·처음 자리로·힌트 소리 · 실행 상태 → 소리 결
func test_editor_controls_play_run_sounds_and_drive_run_intensity() -> void:
	var sfx := EditorSfx.new()
	add_child(sfx)
	var bar := ControlBar.new()
	sfx.bind_controls(bar)
	sfx.bind_controls(bar)                                                      # 두 번 = 한 번
	sfx.set_audio(_audio)
	_audio.clear_play_log()
	bar.run_pressed.emit(&"run")
	bar.step_pressed.emit()
	bar.stop_pressed.emit(&"stop")
	bar.stop_pressed.emit(&"skip")
	bar.reset_pressed.emit()
	bar.hint_pressed.emit()
	for key: StringName in [&"core.sfx.run_start", &"core.sfx.step", &"core.sfx.stop", &"core.sfx.reset", &"core.sfx.hint_open"]:
		assert_int(_audio.played_count(key)).override_failure_message(String(key)).is_equal(1)
	assert_array(sfx.get_log()).contains_exactly([&"core.sfx.run_start", &"core.sfx.step", &"core.sfx.stop", &"core.sfx.reset",
			&"core.sfx.hint_open"])
	sfx._on_state_changed(ExecutionController.State.RUNNING)
	assert_int(sfx.get_run_flag()).is_equal(1)
	assert_int(_audio.get_run_state()).is_equal(AudioManager.RUN_RUNNING)
	sfx._on_state_changed(ExecutionController.State.WAITING_PRESENTATION)      # 실행 중 그대로 — 다시 부르지 않음
	assert_int(_audio.get_run_state()).is_equal(AudioManager.RUN_RUNNING)
	sfx._on_state_changed(ExecutionController.State.FAILED)
	assert_int(sfx.get_run_flag()).is_equal(0)
	assert_int(_audio.get_run_state()).is_equal(AudioManager.RUN_EDITING)
	bar.free()
	sfx.queue_free()


## 탐험: 발소리는 그 월드 tile_style(월드 없음 = grass) · 구름 퐁 = cloud_puff · 바람방울 소리
func test_explore_foot_and_cloud_keys() -> void:
	assert_str(String(AudioManager.foot_key_for_style(&"metal"))).is_equal("core.sfx.foot_metal")
	assert_str(String(AudioManager.foot_key_for_style(&""))).is_equal("core.sfx.foot_grass")
	assert_str(String(_audio.current_foot_key())).is_equal("core.sfx.foot_grass")
	assert_str(String(ExploreSfx.CLOUD_POP)).is_equal("core.sfx.cloud_puff")
	var ex := ExploreSfx.new()
	add_child(ex)
	assert_str(String(ex.foot_key())).is_equal(String(ExploreSfx.FOOT))       # AudioManager 없음 = 기본
	ex.play_wind_bell()                                                         # AudioManager 없음 = 아무 일 없음
	ex.queue_free()


## 합성 효과음 31(GAME_DESIGN §9.9): 키 → boko_synth WAV, 16비트 PCM 원본(가져오기 QOA), 모노 44.1 kHz, 반복 꺼짐, 길이 상한
func test_synth_sfx_files_match_the_name_contract() -> void:
	var table: AssetKeyTable = _table()
	for name: String in SYNTH:
		var key: String = "core.sfx." + name
		assert_bool(table.has_key(key)).override_failure_message("missing " + key).is_true()
		var src: String = table.get_source(key)
		assert_str(src).is_equal("res://assets/audio/sfx/boko_synth/%s.wav" % name)
		var wav := load(src) as AudioStreamWAV
		assert_object(wav).override_failure_message(src).is_not_null()
		if wav == null:
			continue
		assert_int(wav.loop_mode).is_equal(AudioStreamWAV.LOOP_DISABLED)
		assert_int(wav.mix_rate).is_equal(44100)
		assert_bool(wav.stereo).is_false()
		assert_float(wav.get_length()).override_failure_message(name + " too long").is_less_equal(2.0 if SHORT_2S.has(name) else 3.0)
		var head: PackedByteArray = FileAccess.get_file_as_bytes(src).slice(0, 44)
		assert_str(head.slice(0, 4).get_string_from_ascii()).is_equal("RIFF")
		assert_int(head.decode_u16(20)).is_equal(1)                              # PCM
		assert_int(head.decode_u16(34)).is_equal(16)                             # 16비트
	for old: String in ["ui_press", "step_tick", "reset_whoosh", "goal_ding", "success_fanfare", "oops", "bonk"]:   # §6.14 규칙 ④: 옛 이름은 키가 아니다
		assert_bool(table.has_key("core.sfx." + old)).override_failure_message("old name is a key: " + old).is_false()


## (0.6.0 — ADR-0032) 가락이 있는 소리는 지금 곡의 조로 옮겨 튼다 — 가장 멀어야 반음 넷, 가락 없는 소리와 모르는 곡은 그대로. 곡 여섯이 모두 표에 있다
func test_melodic_sounds_follow_the_key_of_the_music() -> void:
	for name: String in MUSIC:
		var song := StringName("core.music." + name)
		assert_bool(AudioManager.MUSIC_KEY_SHIFT.has(song)).override_failure_message(name).is_true()
		assert_float(absf(12.0 * log(AudioManager.tuned_pitch(&"core.sfx.coin", song)) / log(2.0))).is_between(0.5, 4.01)
		assert_float(AudioManager.tuned_pitch(&"core.sfx.ui_tap", song)).is_equal(1.0)
		assert_float(AudioManager.tuned_pitch(&"core.sfx.foot_grass", song)).is_equal(1.0)
	assert_float(AudioManager.tuned_pitch(&"core.sfx.coin", &"")).is_equal(1.0)
	assert_float(AudioManager.tuned_pitch(&"core.sfx.coin", &"some.module.song")).is_equal(1.0)
	for key: StringName in AudioManager.TUNED_SFX:
		assert_bool(AudioManager.SFX_TABLE.has(key)).override_failure_message(String(key)).is_true()
	_audio.play_music(&"core.music.island", 0.0)
	_audio.play_sfx(&"core.sfx.coin")
	var heard: bool = false
	for p: Node in _audio.get_children():
		var pl := p as AudioStreamPlayer
		if pl != null and pl.stream != null and pl.stream.resource_path.ends_with("coin.wav"):
			heard = true
			assert_float(pl.pitch_scale).is_equal_approx(pow(2.0, 3.0 / 12.0), 0.0001)
	assert_bool(heard).is_true()


## 음악(GAME_DESIGN §9.9 · §10.3): 표에 있는 곡 키마다 OGG Vorbis · 반복 켬 · 파일 ≤ 2.5 MB(목표 2 MB) · 서드파티 대장에 파일 행 · 곡 음량 행
func test_music_keys_are_looping_ogg_within_budget() -> void:
	var table: AssetKeyTable = _table()
	var ledger: String = FileAccess.get_file_as_string("res://assets/THIRD_PARTY.md")
	for name: String in MUSIC:
		var key: String = "core.music." + name
		if not table.has_key(key):
			continue
		var src: String = table.get_source(key)
		assert_str(src).is_equal("res://assets/audio/music/%s.ogg" % name)
		var ogg := load(src) as AudioStreamOggVorbis
		assert_object(ogg).override_failure_message(src).is_not_null()
		if ogg == null:
			continue
		assert_bool(ogg.loop).override_failure_message(key + " must loop").is_true()
		assert_float(ogg.get_length()).is_between(20.0, 300.0)
		var f := FileAccess.open(src, FileAccess.READ)
		assert_int(f.get_length()).override_failure_message(key + " over the 2.5 MB cap").is_less_equal(MUSIC_MAX_BYTES)
		f.close()
		assert_bool(ledger.contains("`%s`" % src.trim_prefix("res://"))).override_failure_message(src + " not in ledger").is_true()
		assert_bool(AudioManager.MUSIC_TABLE.has(StringName(key))).override_failure_message(key + " has no volume row").is_true()
		assert_float(AudioManager.music_volume_db(StringName(key))).is_between(-12.0, 12.0)


## 곡 표 음량이 플레이어 음량에 더해진다(편집 중 −3 dB와 함께)
func test_music_table_volume_is_applied_to_the_player() -> void:
	var table: AssetKeyTable = _table()
	if not table.has_key("core.music.forest"):
		return
	_audio.play_music(&"core.music.forest", 0.0)
	assert_float(_audio.get_music_player().volume_db).is_equal_approx(AudioManager.music_volume_db(&"core.music.forest"), 0.01)
	_audio.set_run_intensity(false)
	await get_tree().create_timer(AudioManager.RUN_FILTER_SEC + 0.2).timeout
	assert_float(_audio.get_music_player().volume_db).is_equal_approx(AudioManager.music_volume_db(&"core.music.forest") + AudioManager.RUN_EDIT_DB, 0.01)
	_audio.stop_music(0.0)
