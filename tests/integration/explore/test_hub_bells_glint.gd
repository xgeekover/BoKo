extends GdUnitTestSuite
## (P7-O3 — 조사 PB C-2 "구현만", 계획 ID 없음) 허브 바람방울 반짝 비용 줄이기가 **그림 · 움직임 줄이기 대체를 바꾸지 않는지**:
##   ① 재질 공유 — 한 허브의 반짝이 입자 처리 재질 · 조각 메시를 한 벌만 쓴다(예전 = 방출기마다 새로) · 수치는 예전 생성(ProceduralFx.build)과 같다
##   ② 화면 밖 멈춤 — 반짝의 보이는 상자(visibility_aabb)가 반짝이 닿는 곳(나는 구 + 오름 + 옆 퍼짐 + 조각 + 흔들림)을 덮으면서 예전 8 m 상자보다 작다
##      (엔진은 이 상자가 화면에 들 때만 입자를 처리 · 그린다 — 실제 화면 밖 멈춤의 draw call 비교는 창 몫, 메모 PHASE7_NOTES_O3). 다른 효과는 예전 상자 그대로
##   ③ 비율 연결 — 설정 품질(허브 apply_quality → set_fx_ratio)이 이미 붙은 반짝과 다시 만든 반짝(움직임 줄이기 바뀜 · 새로 보이는 방울) 모두에 닿는다
##      ('낮음' = 0.5 그대로 — 끄지 않는다, Q-PB-7은 단계 3)
##   ④ 움직임 줄이기 대체 — 켜면 반짝 = 입자 없는 멈춘 반짝 하나(예전 build_still과 같은 메시 · 자리) · 흔들림 없음 · 끄면 입자로 돌아옴
## 월드 = 시험 전용 견본 `sample_bells`(tests/fixtures/modules/p6_bells — 바람방울 8, 진입 때 7개 그림 · B3은 s01 완료 뒤).
## **실물**: WorldHubController · HubBells · ProceduralFx · QualityPresets · SettingsService(설정 바뀜 → 허브) · ProgressionService.
## **대역**: TestServices(FakeClock · InMemorySaveStorage · MemoryLogSink).

const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const BELLS_DIR: String = "sample_bells"
const SAMPLE_HUB: String = "res://tests/fixtures/modules/p6_bells/sample_bells/scenes/hub.tscn"
const S01: String = "sample_bells.s01"
const GLINT: StringName = &"fx_bell_glint"

var _clock: FakeClock = null
var _sink: MemoryLogSink = null
var _services: AppServices = null
var _nodes: Array[Node] = []


func before_test() -> void:
	_clock = FakeClock.new()
	_sink = MemoryLogSink.new()


func after_test() -> void:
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
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())) \
			.is_empty()


func _world() -> StringName:
	return TestModuleRoots.SAMPLE_BELLS


func _build() -> AppServices:
	var s: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _sink, "clock": _clock,
			"save_storage": InMemorySaveStorage.new(_clock), "config": TestServices.default_config("user://test/hub_bells_glint/"),
			"module_sources": [ResModuleSource.new(TestModuleRoots.P6_BELLS_ROOT)]})
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.modules.discover_all()
	s.save.load_or_create()
	s.localization.set_locale("ko")
	assert_bool(s.worlds.has_world(_world())).override_failure_message(str(s.modules.get_report().to_dict())).is_true()
	return s


func _hub() -> WorldHubController:
	_services.progression.mark_world_entered(_world())
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(_services, {"world_id": _world(), "content_scene": load(SAMPLE_HUB) as PackedScene})
	add_child(hub)
	_nodes.append(hub)
	await _frames(3)
	assert_object(hub.get_bells()).is_not_null()
	return hub


func _frames(n: int) -> void:
	for i: int in range(n):
		await get_tree().physics_frame
	await get_tree().process_frame


## 그려진 방울마다 반짝 방출기(GPUParticles3D) — 방울 하나에 하나여야 한다
func _emitters(bells: HubBells) -> Array[GPUParticles3D]:
	var out: Array[GPUParticles3D] = []
	for id: StringName in bells.get_drawn_ids():
		var found: Array[Node] = bells.get_bell_node(id).find_children("*", "GPUParticles3D", true, false)
		assert_int(found.size()).override_failure_message("%s glint emitters" % id).is_equal(1)
		if found.size() == 1:
			out.append(found[0] as GPUParticles3D)
	return out


## 그 방울의 멈춘 반짝(움직임 줄이기) 메시 노드 — 없으면 null
func _still(bells: HubBells, id: StringName) -> MeshInstance3D:
	return bells.get_bell_node(id).find_child(ProceduralFx.STILL_NODE, true, false) as MeshInstance3D


## 예전 생성(자원 공유 없음 — 그대로의 기준)과 수치가 같은가: 방출기 · 처리 재질 · 크기 곡선 · 조각 메시
func _assert_same_glint(got: GPUParticles3D, want: GPUParticles3D, label: String) -> void:
	for prop: String in ["amount", "lifetime", "explosiveness", "one_shot", "fixed_fps", "use_fixed_seed", "seed", "cast_shadow"]:
		assert_str(str(got.get(prop))).override_failure_message("%s %s" % [label, prop]).is_equal(str(want.get(prop)))
	var a: ParticleProcessMaterial = got.process_material as ParticleProcessMaterial
	var b: ParticleProcessMaterial = want.process_material as ParticleProcessMaterial
	assert_object(a).is_not_null()
	for prop2: String in ["color", "gravity", "emission_shape", "emission_sphere_radius", "emission_shape_offset", "direction", "spread",
			"initial_velocity_min", "initial_velocity_max", "angular_velocity_min", "angular_velocity_max", "particle_flag_rotate_y",
			"damping_min", "damping_max", "scale_min", "scale_max"]:
		assert_str(str(a.get(prop2))).override_failure_message("%s material %s" % [label, prop2]).is_equal(str(b.get(prop2)))
	var ca: Curve = (a.scale_curve as CurveTexture).curve
	var cb: Curve = (b.scale_curve as CurveTexture).curve
	assert_int(ca.point_count).is_equal(cb.point_count)
	for t: float in [0.0, 0.1, 0.25, 0.5, 0.75, 0.9, 1.0]:
		assert_float(ca.sample(t)).override_failure_message("%s scale curve at %.2f" % [label, t]).is_equal_approx(cb.sample(t), 0.0001)
	assert_int(LowPolyMeshBuilder.count_triangles(got.draw_pass_1)).is_equal(LowPolyMeshBuilder.count_triangles(want.draw_pass_1))
	assert_bool(got.draw_pass_1.get_aabb().is_equal_approx(want.draw_pass_1.get_aabb())).override_failure_message(label).is_true()


## ① 한 허브의 반짝 7개가 처리 재질 · 조각 메시를 한 벌만 쓴다 + 수치는 예전 생성과 같다(그림이 같다)
func test_glints_share_one_material_and_keep_values() -> void:
	_services = _build()
	var hub: WorldHubController = await _hub()
	var bells: HubBells = hub.get_bells()
	var es: Array[GPUParticles3D] = _emitters(bells)
	assert_int(es.size()).is_equal(7)
	var mats: Dictionary = {}
	var meshes: Dictionary = {}
	var curves: Dictionary = {}
	for e: GPUParticles3D in es:
		mats[e.process_material.get_instance_id()] = true
		meshes[e.draw_pass_1.get_instance_id()] = true
		curves[(e.process_material as ParticleProcessMaterial).scale_curve.get_instance_id()] = true
	assert_int(mats.size()).override_failure_message("process materials per hub").is_equal(1)
	assert_int(meshes.size()).override_failure_message("piece meshes per hub").is_equal(1)
	assert_int(curves.size()).override_failure_message("scale curves per hub").is_equal(1)
	var reference: Node3D = ProceduralFx.build(GLINT, LowPolyPalette.new(), true, 1.0)
	_assert_same_glint(es[0], reference.get_child(0) as GPUParticles3D, "hub glint")
	reference.free()
	# 공유 사전을 주지 않는 길(다른 효과 · 다른 화면이 쓰는 길)은 예전처럼 따로 — 같은 사전이면 같은 것
	var p := LowPolyPalette.new()
	var x: Node3D = ProceduralFx.build(GLINT, p, true, 1.0)
	var y: Node3D = ProceduralFx.build(GLINT, p, true, 1.0)
	assert_bool((x.get_child(0) as GPUParticles3D).process_material == (y.get_child(0) as GPUParticles3D).process_material).is_false()
	var shared: Dictionary = {}
	var u: Node3D = ProceduralFx.build(GLINT, p, true, 1.0, shared)
	var v: Node3D = ProceduralFx.build(GLINT, p, true, 0.5, shared)
	var w: Node3D = ProceduralFx.build(&"fx_sparkle", p, true, 1.0, shared)
	assert_bool((u.get_child(0) as GPUParticles3D).process_material == (v.get_child(0) as GPUParticles3D).process_material).is_true()
	assert_bool((u.get_child(0) as GPUParticles3D).draw_pass_1 == (v.get_child(0) as GPUParticles3D).draw_pass_1).is_true()
	assert_bool((u.get_child(0) as GPUParticles3D).process_material == (w.get_child(0) as GPUParticles3D).process_material).is_false()
	assert_float((v.get_child(0) as GPUParticles3D).amount_ratio).is_equal(0.5)     # 비율은 노드 값 — 재질을 나눠 써도 방출기마다
	_assert_same_glint(u.get_child(0) as GPUParticles3D, x.get_child(0) as GPUParticles3D, "shared build")
	for n: Node3D in [x, y, u, v, w]:
		n.free()


## ② 보이는 상자: 반짝이 닿는 곳을 덮고(값에서 계산 — 수치를 바꾸면 이 시험이 알린다) 예전 8 m 상자보다 훨씬 작다 · 다른 효과는 예전 상자 그대로
func test_glint_visibility_box_covers_the_glint_and_is_small() -> void:
	var box: AABB = ProceduralFx.visibility_box(GLINT)
	var node: Node3D = ProceduralFx.build(GLINT, LowPolyPalette.new(), true, 1.0)
	var e: GPUParticles3D = node.get_child(0) as GPUParticles3D
	assert_bool(e.visibility_aabb.is_equal_approx(box)).is_true()
	var m: ParticleProcessMaterial = e.process_material as ParticleProcessMaterial
	var life: float = maxf(float((ProceduralFx.SPEC[GLINT] as Dictionary)["lifetime"][0]), float((ProceduralFx.SPEC[GLINT] as Dictionary)["lifetime"][1]))
	var rise: float = m.initial_velocity_max * life                     # 중력 0 · 감쇠 0
	var side: float = rise * sin(deg_to_rad(m.spread))
	var piece: Vector3 = e.draw_pass_1.get_aabb().size * 0.5            # 크기 곡선 최대 1
	var c: Vector3 = m.emission_shape_offset
	var r: float = m.emission_sphere_radius
	var sway: float = c.length() * sin(HubBells.SWAY_RAD) * 2.0          # 흔들림 양 끝 — 입자는 세계 좌표에 남는다
	var reach := AABB(c - Vector3(r + side + piece.x + sway, r + piece.y, r + side + piece.z + sway),
			Vector3.ZERO)
	reach = reach.expand(c + Vector3(r + side + piece.x + sway, r + rise + piece.y, r + side + piece.z + sway))
	assert_bool(box.encloses(reach)).override_failure_message("box %s must enclose reach %s" % [box, reach]).is_true()
	assert_float(box.get_volume()).override_failure_message("box %s" % box).is_less(ProceduralFx.DEFAULT_VISIBILITY_BOX.get_volume() / 50.0)
	node.free()
	for fx: StringName in ProceduralFx.effects():
		if fx == GLINT:
			continue
		var n: Node3D = ProceduralFx.build(fx, null, true, 1.0)
		for em: Node in n.find_children("*", "GPUParticles3D", true, false):
			assert_bool((em as GPUParticles3D).visibility_aabb.is_equal_approx(ProceduralFx.DEFAULT_VISIBILITY_BOX)) \
					.override_failure_message(String(fx)).is_true()
		n.free()


## ② 허브에 붙은 반짝도 같은 상자
func test_hub_glints_use_the_fitted_box() -> void:
	_services = _build()
	var hub: WorldHubController = await _hub()
	for e: GPUParticles3D in _emitters(hub.get_bells()):
		assert_bool(e.visibility_aabb.is_equal_approx(ProceduralFx.visibility_box(GLINT))).is_true()


## ③ 비율 연결: 설정 품질 → 허브 apply_quality → 이미 붙은 반짝 · 다시 만든 반짝 · 새로 보이는 방울의 반짝 모두 같은 비율('낮음' = 0.5 — 끄지 않음)
func test_fx_ratio_reaches_existing_and_rebuilt_glints() -> void:
	_services = _build()
	var hub: WorldHubController = await _hub()
	var bells: HubBells = hub.get_bells()
	var low: float = float(QualityPresets.values(&"low")["particle_ratio"])
	var high: float = float(QualityPresets.values(&"high")["particle_ratio"])
	assert_float(low).is_greater(0.0)                                   # '낮음'에서 끄지 않는다(단계 3 Q-PB-7까지)
	_services.settings.set_value("display", "quality", "low")
	assert_float(bells.get_fx_ratio()).is_equal_approx(low, 0.0001)
	for e: GPUParticles3D in _emitters(bells):
		assert_float(e.amount_ratio).is_equal_approx(low, 0.0001)
	_services.settings.set_value("display", "quality", "high")
	for e2: GPUParticles3D in _emitters(bells):
		assert_float(e2.amount_ratio).is_equal_approx(high, 0.0001)
	# 허브를 거치지 않고 바로 넘겨도 이미 붙은 반짝에 닿는다
	bells.set_fx_ratio(0.25)
	for e3: GPUParticles3D in _emitters(bells):
		assert_float(e3.amount_ratio).is_equal_approx(0.25, 0.0001)
	# 다시 만든 반짝(움직임 줄이기 켬 → 끔)
	bells.set_reduce_motion(true)
	bells.set_reduce_motion(false)
	for e4: GPUParticles3D in _emitters(bells):
		assert_float(e4.amount_ratio).is_equal_approx(0.25, 0.0001)
	# 새로 보이는 방울(B3 — s01 완료 뒤)
	var before: Array[StringName] = bells.get_drawn_ids()
	_services.save.get_data().stages[S01] = {"completed": true, "best_stars": 3, "attempts": 1}
	var change := ProgressChange.new()
	change.kind = &"stage"
	change.world_id = _world()
	_services.events.progress_changed.emit(change)
	var after: Array[StringName] = bells.get_drawn_ids()
	assert_int(after.size()).is_equal(before.size() + 1)
	var es: Array[GPUParticles3D] = _emitters(bells)
	var mats: Dictionary = {}
	for e5: GPUParticles3D in es:
		assert_float(e5.amount_ratio).is_equal_approx(0.25, 0.0001)
		mats[e5.process_material.get_instance_id()] = true
	assert_int(mats.size()).override_failure_message("new bell must reuse the hub material").is_equal(1)


## ④ 움직임 줄이기 대체 그대로: 켜면 방울마다 멈춘 반짝 하나(입자 없음 · 예전 build_still과 같은 메시 · 자리) · 흔들림 없음 → 끄면 입자 · 다시 켜면 같은 멈춘 반짝
func test_reduce_motion_still_glint_is_unchanged() -> void:
	_services = _build()
	_services.settings.set_value("accessibility", "reduce_motion", true)
	var hub: WorldHubController = await _hub()
	var bells: HubBells = hub.get_bells()
	var ref: Node3D = ProceduralFx.build_still(GLINT, LowPolyPalette.new(), true)
	var ref_mi: MeshInstance3D = ref.get_node(NodePath(ProceduralFx.STILL_NODE)) as MeshInstance3D
	var stills: Dictionary = {}
	for id: StringName in bells.get_drawn_ids():
		var bell: Node3D = bells.get_bell_node(id)
		assert_int(bell.find_children("*", "GPUParticles3D", true, false).size()).override_failure_message(String(id)).is_equal(0)
		var mi: MeshInstance3D = _still(bells, id)
		assert_object(mi).override_failure_message(String(id)).is_not_null()
		if mi == null:
			continue
		stills[mi.mesh.get_instance_id()] = true
		assert_vector(mi.position).is_equal_approx(ref_mi.position, Vector3.ONE * 0.0001)
		assert_int(LowPolyMeshBuilder.count_triangles(mi.mesh)).is_equal(LowPolyMeshBuilder.count_triangles(ref_mi.mesh))
		assert_bool(mi.mesh.get_aabb().is_equal_approx(ref_mi.mesh.get_aabb())).is_true()
		assert_int(mi.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert_object(bell.get_node_or_null(^"Glint/Expire")).override_failure_message("still glint on a bell must not expire").is_null()
	assert_int(stills.size()).override_failure_message("still meshes per hub").is_equal(1)
	ref.free()
	var any: StringName = bells.get_drawn_ids()[0]
	await _frames(30)
	assert_vector(bells.get_bell_node(any).rotation).is_equal(Vector3.ZERO)
	_services.settings.set_value("accessibility", "reduce_motion", false)
	assert_int(_emitters(bells).size()).is_equal(bells.get_drawn_ids().size())
	assert_object(_still(bells, any)).is_null()
	_services.settings.set_value("accessibility", "reduce_motion", true)
	assert_int(bells.get_bell_node(any).find_children("*", "GPUParticles3D", true, false).size()).is_equal(0)
	var again: MeshInstance3D = _still(bells, any)
	assert_object(again).is_not_null()
	if again != null:
		assert_bool(stills.has(again.mesh.get_instance_id())).override_failure_message("still mesh must be reused").is_true()
