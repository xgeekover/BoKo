extends GdUnitTestSuite
## (P6-EX) 허브 바람방울 — 계획 ID **IT-SL-14**(TEST_PLAN v0.7.23 — P6) + 보조 시험(계획 ID 없음).
## 줍기 규칙(Queen 결정 — 브리프 3.8): 보코 발과 마커의 수평 거리 ≤ 0.8 m · 마커 높이 − 발 높이 ∈ [0.3, 1.8] m. 실제 허브에서 **보코를 그 자리에 세우고
##   물리 프레임을 돌려** 줍는다(HubBells._physics_process → ProgressionService.pick_collectible — 저장 한 번 · 코인 · 보너스 · 업적 · 알림은 서비스).
## 월드 = 시험 전용 견본 모듈 `sample_bells`(P6-T — `tests/fixtures/modules/p6_bells`, modules/ 밖: 바람방울 8 · Bell01~04 · WindBellSpots/B1~B3(B3 =
##   visible_when s01 완료) · Grove/Spots/B1, 마커는 땅 위 0.6 m). "네 월드 32개째"는 다른 세 월드 24개를 저장에 미리 넣어 만든다(stats 24 —
##   지금 출시 월드에는 방울이 아직 없다: 콘텐츠 = 단계 2. 저장은 등록 안 된 월드 기록을 보존한다).
## **실물**: WorldHubController · HubBells · PlayerController · 물리 · ProgressionService · MissionService · SaveManager · CoreDataLoader(rewards.json
##   보너스 30 · achievements.json core.ach_bells_all 32) · AudioManager(헤드리스 — 재생 기록) · ExploreHud · ResModuleSource(견본 디스크).
## **대역**: TestServices(FakeClock · InMemorySaveStorage(쓰기 수 · "다시 조립" = 같은 저장소로 새 AppServices) · MemoryLogSink) ·
##   InMemoryModuleSource(마커 없음 경우만 — 견본 사본에 패치).

const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const HUD: String = "res://presentation/hud/explore_hud.tscn"
const BELLS_DIR: String = "sample_bells"
const SAMPLE_HUB: String = "res://tests/fixtures/modules/p6_bells/sample_bells/scenes/hub.tscn"
const BELLS_ALL: StringName = &"core.ach_bells_all"
const S01: String = "sample_bells.s01"
const OTHER_WORLDS_BELLS: int = 24

var _clock: FakeClock = null
var _sink: MemoryLogSink = null
var _storage: InMemorySaveStorage = null
var _services: AppServices = null
var _audio: AudioManager = null
var _nodes: Array[Node] = []
var _unlocked: Array[StringName] = []
var _picked: Array = []
var _refused: Array = []


func before_test() -> void:
	_clock = FakeClock.new()
	_sink = MemoryLogSink.new()
	_storage = InMemorySaveStorage.new(_clock)
	_unlocked.clear()
	_picked.clear()
	_refused.clear()


func after_test() -> void:
	await _close()
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())) \
			.is_empty()


func _close() -> void:
	for n: Node in _nodes:
		if is_instance_valid(n):
			if n is WorldHubController:
				(n as WorldHubController).teardown()
			n.queue_free()
	_nodes.clear()
	await get_tree().process_frame
	if _services != null:
		if _services.translation is GodotTranslationAdapter:
			(_services.translation as GodotTranslationAdapter).clear()   # DT-6
		_services.dispose()
	_services = null


func _world() -> StringName:
	return TestModuleRoots.SAMPLE_BELLS


func _bell(n: int) -> StringName:
	return StringName("%s.bell_%02d" % [String(_world()), n])


func _build(sources: Array = []) -> AppServices:
	var src: Array = sources if not sources.is_empty() else [ResModuleSource.new(TestModuleRoots.P6_BELLS_ROOT)]
	var s: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _sink, "clock": _clock,
			"save_storage": _storage, "config": TestServices.default_config("user://test/hub_bells/"), "module_sources": src})
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.modules.discover_all()
	s.save.load_or_create()
	s.localization.set_locale("ko")
	assert_bool(s.worlds.has_world(_world())).override_failure_message(str(s.modules.get_report().to_dict())).is_true()
	s.events.achievement_unlocked.connect(func(id: StringName) -> void: _unlocked.append(id))
	return s


func _hub(with_audio: bool = true) -> WorldHubController:
	if not _services.save.is_read_only():
		_services.progression.mark_world_entered(_world())        # 첫 진입 흐름 없이 바로 조작
	var args: Dictionary = {"world_id": _world(), "content_scene": load(SAMPLE_HUB) as PackedScene}
	if with_audio:
		if _audio == null or not is_instance_valid(_audio):
			_audio = AudioManager.new()
			_audio.name = "BellsAudio"
			add_child(_audio)
			_nodes.append(_audio)
		_audio.setup(_services)
		args["audio"] = _audio
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(_services, args)
	add_child(hub)
	_nodes.append(hub)
	await _frames(3)
	var bells: HubBells = hub.get_bells()
	assert_object(bells).is_not_null()
	bells.bell_picked.connect(func(id: StringName, v: Dictionary) -> void: _picked.append([id, v]))
	bells.bell_refused.connect(func(id: StringName, code: StringName) -> void: _refused.append([id, code]))
	return hub


func _frames(n: int) -> void:
	for i: int in range(n):
		await get_tree().physics_frame
	await get_tree().process_frame


## 보코를 그 방울 마커 옆(수평 offset m, 땅 위)에 세우고 물리 프레임을 돌린다
func _stand_by(hub: WorldHubController, id: StringName, offset: float) -> void:
	var m: Vector3 = hub.get_bells().get_marker(id).global_position
	hub.get_player().place_at(Vector3(m.x + offset, 0.0, m.z), Vector3.FORWARD)
	await _frames(4)


func _coins() -> int:
	return _services.save.get_progress_view().get_coins()


func _writes() -> int:
	return _storage.write_ops_for(SaveManager.DOC)


func _ach_coins(ids: Array) -> int:
	var total: int = 0
	for a: AchievementDefinition in _services.progression.all_achievements():
		if ids.has(a.achievement_id):
			total += int(a.reward.get("coins", 0))
	return total


func _saved_doc() -> Dictionary:
	return JSON.parse_string(_storage.get_text(SaveManager.DOC)) as Dictionary


# ================================================================================================ IT-SL-14
## @test-id IT-SL-14
func test_bell_pickup_saved_and_counted() -> void:
	_services = _build()
	_services.save.get_data().stats["hub_collectibles_total"] = OTHER_WORLDS_BELLS   # 다른 세 월드 24개(등록 안 된 월드 — 보존)
	var hub: WorldHubController = await _hub()
	var bells: HubBells = hub.get_bells()
	assert_int(bells.get_drawn_ids().size()).is_equal(7)                             # B3 = visible_when s01 전 → 안 그림
	assert_bool(bells.get_drawn_ids().has(_bell(7))).is_false()
	# ① 수평 1.0 m(> 0.8) = 줍지 않음 → 0.5 m = 줍기: 코인 +5 · 기록 · 통계 +1 · 저장 한 번(collectible_picked) · 소리 1 · 방울 사라짐
	var coins0: int = _coins()
	var w0: int = _writes()
	await _stand_by(hub, _bell(1), 1.0)
	assert_array(_picked).is_empty()
	assert_int(_writes()).is_equal(w0)
	await _stand_by(hub, _bell(1), 0.5)
	assert_int(_picked.size()).is_equal(1)
	assert_str(String(_picked[0][0])).is_equal(String(_bell(1)))
	assert_int(_coins()).is_equal(coins0 + 5)
	assert_int(_writes()).is_equal(w0 + 1)
	var saved: Dictionary = _saved_doc()
	var rec: Dictionary = ((saved["progress"] as Dictionary)["worlds"] as Dictionary)[String(_world())] as Dictionary
	assert_array(Array(rec["hub_collectibles"])).is_equal([String(_bell(1))])
	assert_int(int((saved["stats"] as Dictionary)["hub_collectibles_total"])).is_equal(OTHER_WORLDS_BELLS + 1)
	assert_int(_audio.played_count(ExploreSfx.WIND_BELL)).is_equal(1)              # 소리 짝(CR-SN-2)
	await _frames(40)
	assert_object(bells.get_bell_node(_bell(1))).is_null()                          # 화면 짝: 방울이 사라짐
	assert_bool(hub.get_bells().get_children().any(func(c: Node) -> bool: return c.has_meta(HubBells.META_COLLECTIBLE) \
			and StringName(c.get_meta(HubBells.META_COLLECTIBLE)) == _bell(1))).is_false()
	# ② 다시 조립(같은 저장소로 새 AppServices · 새 허브) → 주운 방울은 그리지 않고, 같은 방울을 다시 주워도 0 · 쓰기 없음
	await _close()
	_services = _build()
	hub = await _hub()
	bells = hub.get_bells()
	assert_bool(bells.get_drawn_ids().has(_bell(1))).is_false()
	assert_int(bells.get_drawn_ids().size()).is_equal(6)
	var coins1: int = _coins()
	var w1: int = _writes()
	var again: Result = _services.progression.pick_collectible(_world(), _bell(1))
	assert_bool(again.ok).is_true()
	assert_dict(again.value as Dictionary).is_equal({"coins": 0, "bonus_coins": 0, "world_done": false, "achievements": []})
	await _stand_by(hub, _bell(1), 0.2)
	assert_int(_coins()).is_equal(coins1)
	assert_int(_writes()).is_equal(w1)
	# ③ 나머지 줍기(B3은 s01 완료 뒤 나타남) → 그 월드 마지막 = 보너스 +30 한 번 · 네 월드 32개째 = core.ach_bells_all 1회 + 알림 1회
	_services.save.get_data().stages[S01] = {"completed": true, "best_stars": 3, "attempts": 1}
	var change := ProgressChange.new()
	change.kind = &"stage"
	change.world_id = _world()
	_services.events.progress_changed.emit(change)
	assert_bool(bells.get_drawn_ids().has(_bell(7))).is_true()
	_picked.clear()
	for n: int in range(2, 9):
		var before: int = _coins()
		var owned: Array = _services.save.get_data().cosmetics_owned.duplicate()
		await _stand_by(hub, _bell(n), 0.3)
		assert_int(_picked.size()).override_failure_message("bell %d not picked" % n).is_equal(n - 1)
		var v: Dictionary = _picked[n - 2][1]
		var last: bool = n == 8
		assert_int(int(v["coins"])).is_equal(5)
		assert_int(int(v["bonus_coins"])).is_equal(30 if last else 0)
		assert_bool(bool(v["world_done"])).is_equal(last)
		assert_bool((v["achievements"] as Array).has(BELLS_ALL)).is_equal(last)
		# 지갑 = 방울 5 + 보너스 + 이번에 단 업적 보상(s01 완료를 넣었으니 첫 줍기에 core.ach_first_clear가 함께 달릴 수 있다 — 서비스 규칙)
		assert_int(_coins()).is_equal(before + 5 + int(v["bonus_coins"]) + _ach_coins(v["achievements"] as Array))
		assert_array(_services.save.get_data().cosmetics_owned).is_equal(owned)      # 보너스에 꾸미기 없음
	assert_int(_unlocked.count(BELLS_ALL)).is_equal(1)
	assert_int(int(_services.save.get_data().stats["hub_collectibles_total"])).is_equal(32)
	assert_bool(_services.save.get_progress_view().has_achievement(BELLS_ALL)).is_true()
	assert_int(bells.get_drawn_ids().size()).is_equal(0)
	assert_int(_audio.played_count(ExploreSfx.WIND_BELL)).is_equal(7)
	# ④ 읽기 전용 저장(더 새 버전) = 줍지 않음: 방울 그대로 · 저장 쓰기 0 · 소리 0 · 거절은 한 번만(그 자리에 서 있는 동안 다시 묻지 않음)
	await _close()
	_storage = InMemorySaveStorage.new(_clock)
	var newer := SaveData.create_default(_clock.unix_now())
	newer.schema_version = 99
	_storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, JSON.stringify(newer.to_dict()))
	_services = _build()
	assert_bool(_services.save.is_read_only()).is_true()
	hub = await _hub()
	bells = hub.get_bells()
	var ro_before: Dictionary = _services.save.get_data().to_dict()
	var ro_writes: int = _writes()
	_audio.clear_play_log()
	await _stand_by(hub, _bell(1), 0.3)
	await _frames(10)
	assert_bool(bells.get_drawn_ids().has(_bell(1))).is_true()
	assert_array(_refused).is_equal([[_bell(1), &"save_read_only"]])
	assert_dict(_services.save.get_data().to_dict()).is_equal(ro_before)
	assert_int(_writes()).is_equal(ro_writes)
	assert_int(_audio.played_count(ExploreSfx.WIND_BELL)).is_equal(0)
	_sink.consume_all_errors()


# ================================================================================================ 보조(계획 ID 없음)
## 줍기 판정 경계(Queen 결정 수치): 수평 0.8 m 안 · 높이 0.3~1.8 m
func test_pick_range_boundaries() -> void:
	var feet := Vector3.ZERO
	assert_bool(HubBells.in_pick_range(feet, Vector3(0.79, 1.0, 0.0))).is_true()
	assert_bool(HubBells.in_pick_range(feet, Vector3(0.81, 1.0, 0.0))).is_false()
	assert_bool(HubBells.in_pick_range(feet, Vector3(0.0, 0.3, 0.0))).is_true()
	assert_bool(HubBells.in_pick_range(feet, Vector3(0.0, 0.29, 0.0))).is_false()
	assert_bool(HubBells.in_pick_range(feet, Vector3(0.0, 1.8, 0.0))).is_true()
	assert_bool(HubBells.in_pick_range(feet, Vector3(0.0, 1.81, 0.0))).is_false()
	assert_bool(HubBells.in_pick_range(Vector3(0.0, 2.0, 0.0), Vector3(0.0, 1.3, 0.0))).is_false()   # 위에서(발이 방울보다 높음)


## CR-PR-5 · N-S-05 · MT-046 통합 몫: 마커 경로가 없는 방울(WindBellSpots/B9) = 그 방울만 빼고 런타임 문제 REF_MARKER_MISSING 하나(issues[]) ·
## 월드는 그대로 열림(다른 방울은 그리고 주울 수 있다)
func test_missing_bell_marker_is_skipped_and_reported() -> void:
	var src := InMemoryModuleSource.new(&"p6_bells_patched", &"builtin", TestModuleRoots.P6_BELLS_ROOT)
	ModuleFixturePatcher.load_base(TestModuleRoots.P6_BELLS_ROOT.path_join(BELLS_DIR), BELLS_DIR, src)
	var r: Result = ModuleFixturePatcher.apply(src, BELLS_DIR, [{"op": "replace", "file": "world.json",
			"path": "/hub/collectibles/1/marker", "value": "WindBellSpots/B9"}])
	assert_bool(r.ok).is_true()
	_services = _build([src])
	var hub: WorldHubController = await _hub(false)
	var bells: HubBells = hub.get_bells()
	var skipped: Array[Dictionary] = bells.get_skipped()
	assert_int(skipped.size()).is_equal(1)
	assert_str(String(skipped[0]["collectible_id"])).is_equal(String(_bell(2)))
	assert_str(String(skipped[0]["code"])).is_equal("REF_MARKER_MISSING")
	assert_bool(bells.get_drawn_ids().has(_bell(2))).is_false()
	assert_int(bells.get_drawn_ids().size()).is_equal(6)
	var issues: Array = []
	for i: ModuleIssue in _services.modules.get_record(_world()).issues:
		if String(i.code) == "REF_MARKER_MISSING":
			issues.append([String(i.phase), i.json_path, String(i.severity)])
	assert_array(issues).is_equal([["runtime", "$.hub.collectibles[1].marker", "error"]])
	assert_bool(_services.worlds.has_world(_world())).is_true()                  # 월드는 열린 그대로
	await _stand_by(hub, _bell(1), 0.4)
	assert_int(_picked.size()).is_equal(1)


## 움직임 줄이기: 방울 반짝 = 멈춘 반짝(입자 없음) · 흔들림 없음 · 허브 리그에 set_reduce_motion(has_method) — 켜고 끄면 다시 맞춘다
func test_reduce_motion_stills_bells_and_rigs() -> void:
	_services = _build()
	_services.settings.set_value("accessibility", "reduce_motion", true)
	var hub: WorldHubController = await _hub(false)
	var bell: Node3D = hub.get_bells().get_bell_node(_bell(1))
	assert_int(bell.find_children("*", "GPUParticles3D", true, false).size()).is_equal(0)
	assert_object(bell.find_child("Still", true, false)).is_not_null()
	await _frames(30)
	assert_vector(bell.rotation).is_equal(Vector3.ZERO)
	var rig: CharacterRig = hub.get_player().get_rig()
	assert_bool(rig != null and rig.has_method(&"get_reduce_motion")).is_true()
	assert_bool(bool(rig.call(&"get_reduce_motion"))).is_true()
	_services.settings.set_value("accessibility", "reduce_motion", false)
	assert_bool(bool(rig.call(&"get_reduce_motion"))).is_false()
	assert_int(bell.find_children("*", "GPUParticles3D", true, false).size()).is_greater(0)
	await _frames(30)
	assert_float(absf(bell.rotation.z)).is_greater(0.0)


## 탐험 HUD: 🔔 칩 = 그려진 「방울 n/m」(주우면 오름) · 방울 없는 월드 = 숨김 · 👕 = UIManager에 character_status가 등록돼 있을 때만 보임
## (지금은 P6-CS 등록 전이면 숨김 — 등록 뒤에도 같은 단언) · 누르면 {tab: wardrobe}로 push
func test_hud_bell_chip_and_boko_entry() -> void:
	_services = _build()
	var hub: WorldHubController = await _hub(false)
	var hud: ExploreHud = (load(HUD) as PackedScene).instantiate() as ExploreHud
	hud.setup(_services, {"world_id": _world()})
	add_child(hud)
	_nodes.append(hud)
	await _frames(2)
	var label: Label = hud.get_bell_chip().find_child("Bells", true, false) as Label
	assert_bool(hud.get_bell_chip().visible).is_true()
	assert_str(label.text).is_equal("방울 0/8")
	await _stand_by(hub, _bell(1), 0.4)
	assert_str(label.text).is_equal("방울 1/8")
	var other: ExploreHud = (load(HUD) as PackedScene).instantiate() as ExploreHud
	other.setup(_services, {"world_id": &"no_such_world"})
	add_child(other)
	_nodes.append(other)
	assert_bool(other.get_bell_chip().visible).is_false()
	# 👕
	var overlay := CanvasLayer.new()
	add_child(overlay)
	_nodes.append(overlay)
	var ui := UIManager.new()
	add_child(ui)
	_nodes.append(ui)
	ui.setup(_services, null, overlay)
	assert_bool(hud.get_boko_button().visible).is_false()                         # UIManager 없음
	hud.bind_ui(ui)
	var registered: bool = ui.has_screen(&"character_status")
	assert_bool(hud.get_boko_button().visible).is_equal(registered)
	assert_int(hud.get_boko_button().focus_mode).is_equal(Control.FOCUS_NONE)       # 섬 화면의 단추는 초점을 받지 않는다(Q-I0-2 · BUG-0152 — 키보드 길은 월드맵 👕)
	if registered:
		hud.get_boko_button().pressed.emit()
		await _frames(2)
		assert_str(String(ui.top_screen_id())).is_equal("character_status")
