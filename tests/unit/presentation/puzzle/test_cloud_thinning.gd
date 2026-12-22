extends GdUnitTestSuite
## (P8-H — 계획 ID 없음 · Phase 8 단계 1.5 항목 ⑩, UI_UX_SPEC §6.15 "곧 사라짐 = 발판이 엷어지고") 3D 구름 발판이 사라지기 **한 박자 전**에 갈라진 모습이 되는가.
## ① 박자마다 그려진 구름(EntityView.cloud_drawn) = 규칙대로(있음 = 두툼 · 곧 사라짐 = 갈라짐 · 없음 = 그리지 않음) — 주기 3 · 4 · 1박자 구름, 두 바퀴 넘게.
##    기대값은 이 시험이 주기 · 있는 박자 · 어긋남으로 따로 센다(제품 is_vanish_soon을 쓰지 않는다). 2D 예고(OverlayMarks.cloud_state)와도 늘 같다
## ② 색 없이도 갈린다: 갈라진 메시는 서로 떨어진 뭉치 셋(두툼한 메시는 이어진 한 덩어리) · 재질 · 정점 수 · 노드 수는 그대로(draw call이 늘지 않음)
## ③ 처음 자리로(sync_to) = 그 박자의 모습으로 즉시 · 표현을 도중에 끊어도 크기가 남지 않음 ④ 움직임 줄이기 = 명령 시작에 바로, 크기 변화 없음.
## **실물**: BoardPresenter · EntityView · ProceduralAssetLibrary(구름 메시) · BoardSimulation(이벤트 · 박자) · TimedPlatformRule. **대역**: RecordingRig · advance()로 앞당긴 Tween.

const PERIODS: Array = [[4, 2, 1], [3, 2, 0], [4, 1, 3]]          # W1 s10과 같은 값 · 주기 3 · 한 박자만 있는 구름


func _presenter(sim: BoardSimulation, stage: StageDefinition) -> BoardPresenter:
	var p: BoardPresenter = auto_free(BoardPresenter.new())
	add_child(p)
	var rig := RecordingRig.new()
	rig.auto_finish = false
	p.build(stage.to_dict(), sim.snapshot(), rig, ProceduralAssetLibrary.new())
	return p


func _stage(c: Array) -> StageDefinition:
	return BoardFixtures.stage(PackedStringArray(["E→ . c(%d,%d,%d) . G" % [c[0], c[1], c[2]]]))


func _sim(stage: StageDefinition) -> BoardSimulation:
	return BoardSimulation.from_stage(stage, BoardFixtures.core_mechanics()).value


## 기다리기 한 번을 실제 보드에 적용하고 그 이벤트를 표현한다
func _wait(sim: BoardSimulation, p: BoardPresenter, seq: int) -> void:
	var cmd := Command.new()
	cmd.command = &"wait"
	cmd.seq = seq
	p.play_command(sim.apply_command(cmd).events, 1, seq)


## 독립 기대값: 박자 t에 그려져야 할 모습
static func _want(c: Array, t: int) -> StringName:
	var now: bool = (t + int(c[2])) % int(c[0]) < int(c[1])
	var next: bool = (t + 1 + int(c[2])) % int(c[0]) < int(c[1])
	return &"none" if not now else (&"thick" if next else &"thin")


static func _cloud(p: BoardPresenter) -> EntityView:
	return p.get_node(^"Entities").get_children().filter(func(n: Node) -> bool: return (n as EntityView).entity_type == &"timed_platform")[0]


func test_cloud_thins_one_beat_before_it_goes() -> void:
	for c: Array in PERIODS:
		var stage: StageDefinition = _stage(c)
		var sim: BoardSimulation = _sim(stage)
		var p: BoardPresenter = _presenter(sim, stage)
		var cloud: EntityView = _cloud(p)
		var params: Dictionary = {"period": c[0], "solid_ticks": c[1], "phase": c[2]}
		var seen: Array[StringName] = []
		for t: int in range(int(c[0]) * 2 + 3):
			if t > 0:
				_wait(sim, p, t)
				p.advance(2.0)
			assert_int(p.get_tick()).is_equal(sim.snapshot().tick)
			assert_str(String(cloud.cloud_drawn())).override_failure_message("%s beat %d: drawn %s, want %s" % [str(c), t, cloud.cloud_drawn(), _want(c, t)]) \
					.is_equal(String(_want(c, t)))
			assert_bool(cloud.cloud_drawn() == &"thin").is_equal(OverlayMarks.cloud_state(params, t) == &"vanishing")
			var body: Node3D = cloud.get_node(^"Body")
			if cloud.cloud_drawn() != &"none":
				assert_vector(body.scale).is_equal_approx(Vector3.ONE, Vector3.ONE * 1e-4)
			if not seen.has(cloud.cloud_drawn()):
				seen.append(cloud.cloud_drawn())
		assert_array(seen).contains([&"thin", &"none"])


## 엷어짐은 사라지는 명령이 아니라 **그 앞 명령 동안** 보인다(자동 실행에서도 미리) — 명령 중간에는 아직 두툼, 끝나면 갈라짐
func test_thinning_happens_during_the_command_before_the_vanish() -> void:
	var c: Array = PERIODS[0]
	var stage: StageDefinition = _stage(c)
	var sim: BoardSimulation = _sim(stage)
	var p: BoardPresenter = _presenter(sim, stage)
	var cloud: EntityView = _cloud(p)
	for t: int in range(1, 4):
		_wait(sim, p, t)
		p.advance(2.0)
	assert_str(String(cloud.cloud_drawn())).is_equal("thick")
	_wait(sim, p, 4)
	p.advance(0.1)
	assert_str(String(cloud.cloud_drawn())).is_equal("thick")
	assert_float((cloud.get_node(^"Body") as Node3D).scale.x).is_less(0.99)             # 줄어드는 중(움직임이 있다)
	p.advance(2.0)
	assert_str(String(cloud.cloud_drawn())).is_equal("thin")
	# 도중에 끊고 처음 자리로 = 박자 0의 모습, 줄다 만 크기가 남지 않음
	_wait(sim, p, 5)
	p.advance(0.05)
	p.sync_to(_sim(stage).snapshot())
	assert_int(p.get_tick()).is_equal(0)
	assert_str(String(cloud.cloud_drawn())).is_equal(String(_want(c, 0)))
	assert_vector((cloud.get_node(^"Body") as Node3D).scale).is_equal(Vector3.ONE)


func test_thin_cloud_is_a_different_shape_not_a_new_material() -> void:
	var thick: ArrayMesh = ProceduralAssetLibrary.new().build_mesh(&"cloud") as ArrayMesh
	var thin: ArrayMesh = EntityView.thin_cloud_mesh(thick)
	assert_object(thin).is_not_same(thick)
	assert_object(EntityView.thin_cloud_mesh(thick)).is_same(thin)                         # 한 번만 만든다
	assert_int(thin.get_surface_count()).is_equal(1)
	assert_object(thin.surface_get_material(0)).is_same(thick.surface_get_material(0))
	assert_int(thin.surface_get_array_len(0)).is_equal(thick.surface_get_array_len(0))
	assert_int(_pieces_along_x(thick)).is_equal(1)
	assert_int(_pieces_along_x(thin)).override_failure_message("thin cloud must read as separate puffs").is_equal(3)


## x축에 비춘 삼각형들이 이어진 조각 수(사이가 비면 다른 조각 — 앞에서 본 실루엣이 몇 덩어리인가)
static func _pieces_along_x(mesh: ArrayMesh) -> int:
	var v: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var spans: Array = []
	for t: int in range(int(v.size() / 3.0)):
		var a: float = minf(v[t * 3].x, minf(v[t * 3 + 1].x, v[t * 3 + 2].x))
		var b: float = maxf(v[t * 3].x, maxf(v[t * 3 + 1].x, v[t * 3 + 2].x))
		spans.append([a, b])
	spans.sort_custom(func(l: Array, r: Array) -> bool: return float(l[0]) < float(r[0]))
	var n: int = 0
	var reach: float = -INF
	for s: Array in spans:
		if float(s[0]) > reach:
			n += 1
		reach = maxf(reach, float(s[1]))
	return n


func test_reduced_motion_changes_the_shape_at_once_without_scaling() -> void:
	var stage: StageDefinition = _stage(PERIODS[0])
	var sim: BoardSimulation = _sim(stage)
	var p: BoardPresenter = _presenter(sim, stage)
	p.set_reduce_motion(true)
	var cloud: EntityView = _cloud(p)
	var body: Node3D = cloud.get_node(^"Body")
	for t: int in range(1, 5):
		_wait(sim, p, t)
		p.advance(0.001)
		assert_str(String(cloud.cloud_drawn())).override_failure_message("beat %d" % t).is_equal(String(_want(PERIODS[0], t)))
		for _i: int in range(6):
			p.advance(0.1)
			if cloud.cloud_drawn() != &"none":
				assert_vector(body.scale).is_equal(Vector3.ONE)
