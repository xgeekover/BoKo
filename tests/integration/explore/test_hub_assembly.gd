extends GdUnitTestSuite
## 조립된 시험 허브 통합 시험(P2-D — 계획 표 밖 회귀 시험이라 ID 태그가 없다). SCN-01·02(창 모드, FakeRig)는 그대로 두고, 여기는 **실제 리그**:
## 허브가 받은 services.assets(ResourceManager — 실제 core/data/assets/asset_keys.json을 CoreDataLoader → AssetKeyTable로 읽은 표)로
## RigFactory를 만들어 보코(`core.rig.boko`)·NPC(마커 메타 `rig`) 절차 리그를 꽂는지, 걷기·달리기·점프·상호작용 때 그 리그의 상태가 바뀌는지,
## 효과음(AudioManager — 발소리 간격·점프·착지·상호작용)이 나오는지, 품질 low가 허브에 적용되는지, 닫은 뒤 고아 노드 0인지 본다.
## **실물**: test_hub.tscn 전체(WorldHubController·PlayerController·CameraController·NpcView·ExploreSfx·절차 소품), RigFactory·
##   ProceduralBokoRig·ProceduralNpcRig, ResourceManager·CoreDataLoader(실제 자산 키·소리 파일), AudioManager(헤드리스 오디오 드라이버),
##   InputManager·InputMap(실제 키 이벤트 — explore_driver). **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const HUB_SCENE: String = "res://presentation/explore/test_hub/test_hub.tscn"

var _d: Driver = null
var _services: AppServices = null
var _audio: AudioManager = null
var _mem: MemoryLogSink = null
var _saved_scale: float = 1.0
var _saved_msaa: Viewport.MSAA = Viewport.MSAA_DISABLED
var _orphans_before: int = 0


func before_test() -> void:
	_saved_scale = get_viewport().scaling_3d_scale
	_saved_msaa = get_viewport().msaa_3d
	_orphans_before = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_mem = MemoryLogSink.new()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _mem,
			"config": TestServices.default_config("user://test/hub_assembly/")})
	_audio = AudioManager.new()
	_audio.name = "HubAssemblyAudio"
	add_child(_audio)
	_audio.setup(_services)
	_d = Driver.new()
	_d.suite = self
	_d.input = InputManager.new()
	_d.input.name = "HubAssemblyInput"
	add_child(_d.input)
	_d.hub = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	_d.hub.setup(_services, {"input": _d.input, "audio": _audio})
	add_child(_d.hub)
	await _d.physics(10)


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(예상 밖 오류 — 수정 라운드 "자기 suite 예상 밖 ERROR")
	if _mem != null:
		assert_array(_mem.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_mem.unconsumed_errors())).is_empty()
	if _d != null:
		await _d.close()
	if _audio != null and is_instance_valid(_audio):
		_audio.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().scaling_3d_scale = _saved_scale
	get_viewport().msaa_3d = _saved_msaa
	if _services != null:
		_services.dispose()


func _proc(rig: CharacterRig) -> ProceduralRig:
	return rig as ProceduralRig


func test_hub_builds_real_rigs_from_core_asset_keys() -> void:
	# 실제 자산 키 표가 읽혔다(조립 — CompositionRoot가 CoreDataLoader → AssetKeyTable → ResourceManager)
	assert_array(_services.boot_errors).is_empty()
	assert_str(_services.assets.resolve("core.rig.boko", "")).is_equal("procedural:boko")
	assert_object(_d.hub.get_rig_factory()).is_not_null()
	# 보코 = 절차 보코 리그(구체 이름은 시험에서만 — 소비 코드는 모른다)
	var rig: CharacterRig = _d.player().get_rig()
	assert_object(rig).is_not_null()
	assert_bool(rig is ProceduralBokoRig).is_true()
	assert_bool(rig.get_parent().name == &"RigSocket").is_true()
	assert_bool((_d.player().get_node(^"Placeholder") as Node3D).visible).is_false()   # 자리 표시 몸 숨김
	# NPC 2 = 마커 메타 rig 키대로 다른 모양
	var guide: CharacterRig = _d.hub.get_npc(&"test_guide").get_rig()
	var builder: CharacterRig = _d.hub.get_npc(&"test_builder").get_rig()
	assert_bool(guide is ProceduralNpcRig and builder is ProceduralNpcRig).is_true()
	assert_str(String((guide as ProceduralNpcRig).shape)).is_equal("cylinder")
	assert_str(String((builder as ProceduralNpcRig).shape)).is_equal("box")
	# 소품(PropScatter MultiMesh)·품질 low(발밑 그림자 보임·소품 밀도 60 %·그림자 광원 0)
	var props: Array[Node] = get_tree().get_nodes_in_group(QualityPresets.PROP_GROUP)
	assert_int(props.size()).is_greater(0)
	var report: Dictionary = _d.hub.get_quality_report()
	assert_str(String(report.get("quality", ""))).is_equal("low")
	assert_int(int(report.get("shadow_lights", -1))).is_equal(0)
	assert_int(int(report.get("blob_shadows", 0))).is_greater_equal(3)       # 보코 + NPC 2
	assert_int(int(report.get("props", 0))).is_equal(props.size())
	var mm: MultiMesh = (props[0] as MultiMeshInstance3D).multimesh
	assert_int(mm.visible_instance_count).is_less(mm.instance_count)
	assert_bool((rig.find_child("BlobShadow", true, false) as Node3D).visible).is_true()
	# medium으로 바꾸면 주 방향광 하나만 그림자, 발밑 그림자 숨김(SH-1·SH-4)
	var med: Dictionary = _d.hub.apply_quality(&"medium")
	assert_int(int(med["shadow_lights"])).is_equal(1)
	assert_bool((rig.find_child("BlobShadow", true, false) as Node3D).visible).is_false()
	assert_array(_mem.unconsumed_errors()).is_empty()


func test_walk_run_jump_interact_drive_the_real_rig_and_sounds() -> void:
	var p: PlayerController = _d.player()
	var rig: ProceduralRig = _proc(p.get_rig())
	var seen: Dictionary = {}
	var finished: Array[StringName] = []
	rig.state_finished.connect(func(s: StringName) -> void: finished.append(s))
	assert_str(String(rig.get_current_state())).is_equal("idle")
	_audio.clear_play_log()
	# --- 걷기 2 s: 리그 walk, 발소리 = 보폭(0.9 m)마다 — 걸은 거리 / 보폭 근처
	var start: Vector3 = p.global_position
	_d.key(&"walk_forward", true)
	for i: int in range(120):
		await _d.physics(1)
		seen[rig.get_current_state()] = true
	assert_str(String(rig.get_current_state())).is_equal("walk")
	assert_float(rig.get_locomotion()).is_between(0.9, 1.01)
	var walked: float = Vector2(p.global_position.x - start.x, p.global_position.z - start.z).length()
	var walk_steps: int = _audio.played_count(ExploreSfx.FOOT)
	var expected: float = walked / ExploreSfx.stride_for(PlayerTuning.WALK_SPEED)
	assert_float(float(walk_steps)).is_between(expected - 1.5, expected + 1.5)
	assert_float(ExploreSfx.interval_for(PlayerTuning.WALK_SPEED)).is_between(0.25, 0.35)
	# --- 달리기 1.5 s: 리그 run(혼합 값 > 1), 발소리 간격이 더 짧다
	_d.key(&"run", true)
	for i: int in range(90):
		await _d.physics(1)
		seen[rig.get_current_state()] = true
	assert_str(String(rig.get_current_state())).is_equal("run")
	assert_float(rig.get_locomotion()).is_greater(1.5)
	assert_float(ExploreSfx.interval_for(PlayerTuning.RUN_SPEED)).is_less(ExploreSfx.interval_for(PlayerTuning.WALK_SPEED))
	_d.key(&"run", false)
	_d.key(&"walk_forward", false)
	assert_bool(await _d.until(func() -> bool: return p.get_horizontal_speed() < 0.01, 1.0)).is_true()
	await _d.physics(3)
	assert_str(String(rig.get_current_state())).is_equal("idle")
	var steps_when_stopped: int = _audio.played_count(ExploreSfx.FOOT)
	await _d.physics(30)
	assert_int(_audio.played_count(ExploreSfx.FOOT)).is_equal(steps_when_stopped)   # 멈추면 발소리 없음
	# --- 점프: 리그 jump(한 번 재생) → 끝나면 state_finished(jump) → idle, 점프·착지 소리 1번씩
	_d.key(&"jump", true)
	var saw_jump: bool = false
	for i: int in range(6):
		await _d.physics(1)
		saw_jump = saw_jump or rig.get_current_state() == &"jump"
	_d.key(&"jump", false)
	for i: int in range(60):
		await _d.physics(1)
		saw_jump = saw_jump or rig.get_current_state() == &"jump"
	assert_bool(saw_jump).is_true()
	assert_int(p.jumps).is_equal(1)
	assert_bool(finished.has(&"jump")).is_true()
	assert_str(String(rig.get_current_state())).is_equal("idle")
	assert_int(_audio.played_count(ExploreSfx.JUMP)).is_equal(1)
	assert_int(_audio.played_count(ExploreSfx.LAND)).is_equal(1)
	# --- NPC 상호작용(루미 자리 test_guide): 보코 리그 interact, NPC 리그 interact, 상호작용 소리
	var npc: NpcView = _d.hub.get_npc(&"test_guide")
	var npc_rig: ProceduralRig = _proc(npc.get_rig())
	var npc_seen: Dictionary = {}
	var stand: Vector3 = npc.global_position + Vector3(-1.3, 0.0, 0.0)
	assert_bool(await _d.go_to(stand, false, 10.0, 0.25)).is_true()
	await _d.go_to(stand + Vector3(0.2, 0.0, 0.0), false, 1.0, 0.1)
	await _d.physics(5)
	assert_str(String(p.get_focus_target_id())).is_equal("test_guide")
	_d.key(&"interact", true)
	for i: int in range(20):
		await _d.physics(1)
		seen[rig.get_current_state()] = true
		npc_seen[npc_rig.get_current_state()] = true
	_d.key(&"interact", false)
	await _d.seconds(0.8)
	assert_bool(seen.has(&"interact")).is_true()
	assert_bool(npc_seen.has(&"interact")).is_true()
	assert_bool(finished.has(&"interact")).is_true()
	assert_int(_audio.played_count(ExploreSfx.INTERACT)).is_equal(1)
	assert_bool(seen.has(&"walk") and seen.has(&"run")).is_true()
	assert_array(_mem.unconsumed_errors()).is_empty()


## 섬 밖 낙하 → 1.0 s 뒤 복귀 지점에서 구름 퐁(수정 라운드 A-05): 실제 보코 리그가 fail(쏙 → 퐁)을 재생하고 끝나면 idle,
## 발밑 구름이 보였다 사라지고, 구름 퐁 소리(ExploreSfx.CLOUD_POP) 한 번
func test_falling_off_pops_the_real_rig_on_a_cloud_with_a_sound() -> void:
	var p: PlayerController = _d.player()
	var rig: ProceduralRig = _proc(p.get_rig())
	var finished: Array[StringName] = []
	rig.state_finished.connect(func(s: StringName) -> void: finished.append(s))
	p.place_at(Vector3(0.0, 0.0, 17.5), Vector3.BACK)
	await _d.physics(5)
	_audio.clear_play_log()
	_d.key(&"walk_forward", true)
	assert_bool(await _d.until(func() -> bool: return p.recoveries > 0, 5.0)).is_true()
	_d.key(&"walk_forward", false)
	assert_str(String(rig.get_current_state())).is_equal("fail")
	assert_bool((p.get_node(^"CloudPuff") as Node3D).visible).is_true()
	assert_int(_audio.played_count(ExploreSfx.CLOUD_POP)).is_equal(1)
	assert_bool(await _d.until(func() -> bool: return finished.has(&"fail"), 2.0)).is_true()
	await _d.physics(3)
	assert_str(String(rig.get_current_state())).is_equal("idle")
	assert_bool((p.get_node(^"CloudPuff") as Node3D).visible).is_false()
	assert_bool(p.is_on_floor()).is_true()


func test_closing_the_hub_leaves_no_orphans() -> void:
	var rig: CharacterRig = _d.player().get_rig()
	assert_bool(is_instance_valid(rig)).is_true()
	await _d.close()
	_d = null
	_audio.queue_free()
	_audio = null
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(is_instance_valid(rig)).is_false()
	assert_int(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))).is_less_equal(_orphans_before)


func test_player_physics_time_reaches_the_perf_sampler() -> void:
	# PERFORMANCE_PLAN §1.2 cpu_script_ms(player_ms) — 허브가 받은 표본기에 플레이어 물리 처리 시간이 쌓인다(오버레이·벤치)
	var sampler := PerfSampler.new(GodotPerfSource.new())
	_d.hub.set_perf_sampler(sampler)
	sampler.frame()
	_d.key(&"walk_forward", true)
	await _d.physics(10)
	sampler.frame()
	_d.key(&"walk_forward", false)
	assert_float(float(sampler.snapshot()["player_ms"])).is_greater(0.0)
	_d.hub.set_perf_sampler(null)
	sampler.frame()
	await _d.physics(5)
	sampler.frame()
	assert_float(float(sampler.snapshot()["player_ms"])).is_equal(0.0)
