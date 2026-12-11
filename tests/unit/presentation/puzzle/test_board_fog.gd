extends GdUnitTestSuite
## (P5-P) 퍼즐 보드 안개 `presentation.fog_radius`(UI_UX_SPEC §6.16 · DATA_MODEL §7.12 · ARCHITECTURE §7.2 `BoardPresenter.set_fog_radius` ·
## Queen D-096 Q-S4 — 안개 안 엔티티·깃발 숨김). 계획 ID 없음.
## 실물: BoardPresenter·BoardView·EntityView·BoardFog·OverlayMarks + 절차 라이브러리(기본 W1 팔레트) + 대역 RecordingRig(리그 호출 기록, auto_finish 끔).
## 이벤트 = 손으로 만든 SimulationEvent(실제 엔진 경로는 tests/integration/coding/test_puzzle_fog_flow.gd). 실제 W3 모듈은 아직 없다 — 시험 안 스테이지 사전.
## 보는 것 = **그려진 상태**: 엔티티 노드가 트리에서 실제로 안 보임(is_visible_in_tree) · 타일 MultiMesh의 재질(material_override = 안개 재질)과
##   그 칸에 쓴 섞임 값(BoardView가 MultiMesh에 쓰는 같은 함수가 적는 사본 — headless 더미 렌더러는 MultiMesh 값을 돌려주지 않는다) ·
##   깃발 인스턴스에 그린 변환(크기 0 = 그리지 않음) · 칸 표시가 그리는 값(OverlayMarks.cloud_marks — _draw가 쓰는 같은 목록).

## 7 × 5 보드, 보코 (0, 2) 동쪽. 높이 1 칸 (5, 2) · 구멍 (4, 4) · 목표 (6, 2) · 구름 발판 (5, 4).
## 엔티티 거리(시작 칸에서 맨해튼): gem 2 · sw 2 · coin 3 · br 6 · npc 8 · cloud 7
const ROWS: Array[String] = [
	". . . . . . .",
	". . . . . . .",
	"E→ . . . . . G",
	". . . . . . .",
	". . . . _ c(4,2,1) .",
]
const START: Vector2i = Vector2i(0, 2)
const GOAL: Vector2i = Vector2i(6, 2)


func _stage(radius: Variant = 2) -> Dictionary:
	var entities: Array = [
		{"id": "gem_1", "type": "gem", "cell": [2, 2]},
		{"id": "coin_1", "type": "coin", "cell": [3, 2]},
		{"id": "sw_1", "type": "switch", "cell": [1, 1], "params": {"links": ["br_1"]}},
		{"id": "br_1", "type": "bridge", "cell": [4, 4], "state": "retracted", "params": {"orientation": "EW"}},
		{"id": "npc_1", "type": "npc", "cell": [6, 0], "params": {"npc_id": "x.npc", "accepts": ["package"], "line_key": "x.l"}},
	]
	var d: Dictionary = BoardFixtures.stage_dict(PackedStringArray(ROWS), [], {"entities": entities,
			"heights": ["0000000", "0000000", "0000010", "0000000", "0000000"]})
	if radius != null:
		d["presentation"] = {"fog_radius": radius}
	return d


func _presenter(stage: Dictionary) -> BoardPresenter:
	var p: BoardPresenter = auto_free(BoardPresenter.new())
	add_child(p)
	var rig := RecordingRig.new()
	rig.auto_finish = false
	p.build(stage, null, rig, ProceduralAssetLibrary.new())
	return p


func _ev(type: StringName, data: Dictionary) -> SimulationEvent:
	var e := SimulationEvent.new()
	e.type = type
	e.data = data
	return e


func _move(from: Vector2i, to: Vector2i) -> Array[SimulationEvent]:
	var out: Array[SimulationEvent] = [_ev(SimulationEventTypes.ACTOR_MOVED, {"from": from, "to": to, "from_h": 0, "to_h": 0,
			"facing": "E", "direction": "forward"})]
	return out


## 한 명령을 끝까지(완료 신호 직전·직후로 나눠 — 안개는 완료 바로 앞에서 다시 계산된다)
func _play(p: BoardPresenter, a: BoardPresenterAdapter, events: Array[SimulationEvent], seq: int) -> void:
	a.present(events, 1, seq)
	var total: float = float(BoardPresenter.plan(events)["total"])
	p.advance(total - 0.01)
	assert_int(p.get_active_count()).override_failure_message("command finished too early").is_equal(1)
	p.advance(0.02)
	assert_int(p.get_active_count()).is_equal(0)


func _visible(p: BoardPresenter, id: String) -> bool:
	return p.get_entity_view(id).is_visible_in_tree()


func _count(node: Node, cls: String) -> int:
	var n: int = 1 if node.is_class(cls) else 0
	for c: Node in node.get_children():
		n += _count(c, cls)
	return n


## 칸마다 그린 섞임(타일 있는 칸만 — void는 조각이 없다)
func _fog_map(view: BoardView) -> Dictionary:
	var out: Dictionary = {}
	var size: Vector2i = view.get_board_size()
	for z: int in range(size.y):
		for x: int in range(size.x):
			var c := Vector2i(x, z)
			if view.get_tile(c) != BoardView.VOID_TILE:
				out[c] = view.get_cell_fog(c)
	return out


# ------------------------------------------------------------------------------------------------ 순수 계산 · 재질

func test_radius_of_reads_stage_presentation_like_stage_definition() -> void:
	assert_int(BoardFog.radius_of({})).is_equal(0)
	assert_int(BoardFog.radius_of({"presentation": {}})).is_equal(0)
	assert_int(BoardFog.radius_of({"presentation": {"fog_radius": null}})).is_equal(0)
	assert_int(BoardFog.radius_of({"presentation": {"fog_radius": 3}})).is_equal(3)
	assert_int(BoardFog.radius_of({"presentation": {"fog_radius": 3.0}})).is_equal(3)          # JSON 숫자 = float
	assert_int(BoardFog.radius_of({"presentation": {"fog_radius": "3"}})).is_equal(0)
	assert_int(BoardFog.radius_of({"presentation": {"fog_radius": 2.5}})).is_equal(0)          # 정수가 아님 = 없음(StageDefinition.fog_radius와 같게)
	assert_int(BoardFog.radius_of({"presentation": {"fog_radius": 99}})).is_equal(BoardFog.RADIUS_MAX)
	assert_int(BoardFog.radius_of({"presentation": {"fog_radius": -4}})).is_equal(0)
	# 같은 원본을 StageDefinition 접근자가 읽은 값과 같다(1~16 범위 안)
	var sd: StageDefinition = StageDefinition.from_dict(_stage(5)).value
	assert_int(BoardFog.radius_of(sd.to_dict())).is_equal(sd.fog_radius())


func test_hidden_cells_are_outside_manhattan_radius() -> void:
	var hidden: Array[Vector2i] = BoardFog.hidden_cells(Vector2i(5, 5), Vector2i(2, 2), 1)
	assert_int(hidden.size()).is_equal(25 - 5)                    # 가운데 + 네 이웃만 맑음(계단 모양 — 칸 단위)
	assert_bool(hidden.has(Vector2i(2, 1))).is_false()
	assert_bool(hidden.has(Vector2i(3, 3))).is_true()               # 대각선 = 거리 2(체비쇼프 1이 아님)
	assert_bool(hidden.has(Vector2i(2, 0))).is_true()
	assert_array(BoardFog.hidden_cells(Vector2i(5, 5), Vector2i(2, 2), 0)).is_empty()
	assert_bool(BoardFog.is_fogged(Vector2i(4, 2), Vector2i(2, 2), 2)).is_false()   # 정확히 r칸 = 맑음(> r만 안개)
	assert_bool(BoardFog.is_fogged(Vector2i(4, 3), Vector2i(2, 2), 2)).is_true()


func test_fog_shader_compiles_and_keeps_tile_light() -> void:
	var base: StandardMaterial3D = LowPolyPalette.new().vertex_material()
	var m: ShaderMaterial = BoardFog.make_material(Color("#DCD3F7"), base)
	var names: Array[String] = []
	for u: Dictionary in m.shader.get_shader_uniform_list():
		names.append(String(u["name"]))
	# 셰이더가 깨지면 엔진이 uniform 목록을 비운다(headless 더미 렌더러도 셰이더 글을 해석한다)
	assert_array(names).contains(["fog_color", "roughness", "specular", "side_shade", "wave_depth", "wave_per_m"])
	var fc: Color = m.get_shader_parameter(&"fog_color")
	assert_bool(fc == Color("#DCD3F7")).is_true()
	assert_float(float(m.get_shader_parameter(&"roughness"))).is_equal_approx(base.roughness, 1e-5)
	assert_float(float(m.get_shader_parameter(&"specular"))).is_equal_approx(base.metallic_specular, 1e-5)
	assert_str(m.shader.code).contains("INSTANCE_CUSTOM.r")
	assert_str(m.shader.code).not_contains("hint_screen_texture")   # 화면 읽기 없음(PERFORMANCE_PLAN §5.5)
	assert_str(m.shader.code).not_contains("TIME")                  # 결은 움직이지 않는다(움직임 줄이기와 무관)


# ------------------------------------------------------------------------------------------------ 처음 자리(IDLE) 그림

## 시작 칸에서 r = 2: 먼 엔티티·깃발은 그리지 않고, 먼 칸 타일은 안개 재질에 섞임 1, 가까운 칸은 0. 노드·MultiMesh 수는 안개 없는 보드와 같다
func test_idle_board_draws_fog_from_start_cell() -> void:
	var plain: BoardPresenter = _presenter(_stage(null))
	var p: BoardPresenter = _presenter(_stage(2))
	assert_int(p.get_fog_radius()).is_equal(2)
	assert_vector(p.get_fog_center()).is_equal(START)
	# 엔티티: 2칸 안(보석·스위치)은 보이고 그 밖(동전·다리·NPC·구름)은 트리에서 안 보임
	for id: String in ["gem_1", "sw_1"]:
		assert_bool(_visible(p, id)).override_failure_message("%s should be visible" % id).is_true()
	for id2: String in ["coin_1", "br_1", "npc_1", "cloud_1"]:
		assert_bool(_visible(p, id2)).override_failure_message("%s is drawn inside the fog" % id2).is_false()
		assert_bool(p.get_entity_view(id2).fog_hidden).is_true()
	# 깃발: 목표 (6, 2)는 거리 6 → 크기 0 변환(그리지 않음)
	var view: BoardView = p.get_board_view()
	assert_bool(view.is_goal_flag_hidden(GOAL)).is_true()
	assert_bool(view.get_flag_drawn_transform(0).basis.get_scale().is_zero_approx()).is_true()
	# 타일: 깃발 밖 조각 MultiMesh 모두 안개 재질 · 깃발은 예전 재질
	assert_bool(view.is_fog_enabled()).is_true()
	var layers: Dictionary = view.get_layers()
	for piece: Variant in layers.keys():
		var mmi: MultiMeshInstance3D = layers[piece]
		if piece == BoardView.GOAL_FLAG_PIECE:
			assert_object(mmi.material_override).is_null()
		else:
			assert_object(mmi.material_override).override_failure_message("%s not fogged" % String(piece)).is_same(view.get_fog_material())
			assert_bool(mmi.multimesh.use_custom_data).is_true()
			# Compatibility(4.7.2 창 실측): 사용자 값만 켜고 인스턴스 색을 끄면 셰이더 COLOR가 0 → 맑은 칸이 검게 그려졌다. 흰 인스턴스 색을 함께 켠다
			assert_bool(mmi.multimesh.use_colors).override_failure_message("%s: custom data without instance colours draws black" % String(piece)) \
					.is_true()
	var fog_c: Color = view.get_fog_material().get_shader_parameter(&"fog_color")
	assert_bool(fog_c == LowPolyPalette.new().fog).override_failure_message("fog colour %s" % str(fog_c)).is_true()
	# 칸마다 섞임 = 거리 > 2이면 1, 아니면 0(높이 기둥도 그 칸 값 — 기둥 칸 (5, 2) 조각 2개)
	var fog: Dictionary = _fog_map(view)
	for c: Variant in fog.keys():
		var want: float = 1.0 if BoardFog.is_fogged(c as Vector2i, START, 2) else 0.0
		assert_float(float(fog[c])).override_failure_message("cell %s fog %.2f" % [str(c), float(fog[c])]).is_equal(want)
	assert_int(view.get_cell_slots(Vector2i(5, 2)).size()).is_equal(2)
	assert_bool(p.is_cell_fogged(Vector2i(4, 4))).is_true()          # 구멍 칸도 안개 칸 목록에(구름·다리가 그 위에 있다)
	# 성능 계약: 칸마다 노드를 만들지 않는다 — MultiMesh 수·타일 MeshInstance3D 0·엔티티 노드 수 = 안개 없는 보드와 같다
	assert_int(_count(view, "MultiMeshInstance3D")).is_equal(_count(plain.get_board_view(), "MultiMeshInstance3D"))
	assert_int(_count(view, "MeshInstance3D")).is_equal(0)
	assert_int(_count(p, "Node")).is_equal(_count(plain, "Node"))
	# 소개 반짝임: 안개 속 깃발·물건은 빼고 보석 하나만(안개 없는 보드 = 깃발 1 + 보석 + 동전 + NPC)
	assert_int(plain.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)).is_equal(4)
	assert_int(p.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)).is_equal(1)


# ------------------------------------------------------------------------------------------------ 보코가 움직인 뒤

## 명령 연출이 끝나면 그 끝 칸 기준으로 다시: 엔티티·깃발은 즉시, 경계가 바뀐 타일은 0.2 s 동안 엷어지고 짙어짐
func test_fog_follows_boko_when_each_command_finishes() -> void:
	var p: BoardPresenter = _presenter(_stage(2))
	var a := BoardPresenterAdapter.new(p)
	var seen: Array = []
	p.fog_changed.connect(func(cells: Array[Vector2i]) -> void: seen.append(cells.duplicate()))
	var view: BoardView = p.get_board_view()
	a.present(_move(START, Vector2i(1, 2)), 1, 1)
	p.advance(0.2)                                              # 걷는 중 — 아직 시작 칸 기준
	assert_vector(p.get_fog_center()).is_equal(START)
	assert_bool(_visible(p, "coin_1")).is_false()
	p.advance(1.0)                                              # 끝(완료 신호 + 0.2 s 엷어짐까지)
	assert_vector(p.get_fog_center()).is_equal(Vector2i(1, 2))
	assert_bool(_visible(p, "coin_1")).override_failure_message("coin within 2 cells must appear").is_true()
	assert_bool(_visible(p, "gem_1")).is_true()
	assert_int(seen.size()).is_equal(1)
	assert_array(seen[0]).is_equal(p.get_fog_hidden_cells())
	# 두 번째 걸음: 완료 직후 = 엔티티는 이미 바뀜, 경계 타일은 아직 엷어지는 중 → 0.2 s 뒤 끝 모습
	_play(p, a, _move(Vector2i(1, 2), Vector2i(2, 2)), 2)
	assert_vector(p.get_fog_center()).is_equal(Vector2i(2, 2))
	assert_bool(p.is_fog_fading()).is_true()
	var edge: Vector2i = Vector2i(4, 2)                         # 거리 3 → 2: 안개 → 맑음
	assert_float(view.get_cell_fog(edge)).override_failure_message("edge fog %.2f" % view.get_cell_fog(edge)).is_between(0.05, 0.95)
	var behind: Vector2i = Vector2i(0, 1)                       # 거리 2 → 3: 맑음 → 안개
	assert_float(view.get_cell_fog(behind)).is_between(0.05, 0.95)
	p.advance_fog(BoardPresenter.FOG_FADE_SEC)
	assert_bool(p.is_fog_fading()).is_false()
	for c: Variant in _fog_map(view).keys():
		assert_float(view.get_cell_fog(c as Vector2i)).is_equal(1.0 if BoardFog.is_fogged(c as Vector2i, Vector2i(2, 2), 2) else 0.0)
	assert_bool(_visible(p, "sw_1")).is_true()                  # (1, 1) = 거리 2
	assert_bool(_visible(p, "npc_1")).is_false()                # (6, 0) = 거리 6


## 움직임 줄이기 = 경계도 즉시(엷어짐 없음 — UI_UX_SPEC §6.16), 엷어지는 도중에 켜면 바로 끝 모습
func test_reduce_motion_applies_fog_at_once() -> void:
	var p: BoardPresenter = _presenter(_stage(2))
	var a := BoardPresenterAdapter.new(p)
	var view: BoardView = p.get_board_view()
	_play(p, a, _move(START, Vector2i(1, 2)), 1)
	assert_bool(p.is_fog_fading()).is_true()
	p.set_reduce_motion(true)
	assert_bool(p.is_fog_fading()).is_false()
	assert_float(view.get_cell_fog(Vector2i(3, 2))).is_equal(0.0)
	_play(p, a, _move(Vector2i(1, 2), Vector2i(2, 2)), 2)
	assert_bool(p.is_fog_fading()).is_false()
	assert_float(view.get_cell_fog(Vector2i(4, 2))).is_equal(0.0)
	assert_float(view.get_cell_fog(Vector2i(0, 0))).is_equal(1.0)


## 처음 자리로·멈춤·되돌림(sync_to) = 그 스냅숏 칸 기준으로 즉시. 낙하(fell)는 떨어진 칸이 기준
func test_sync_to_restores_fog_at_once() -> void:
	var stage: Dictionary = _stage(2)
	var p: BoardPresenter = _presenter(stage)
	var a := BoardPresenterAdapter.new(p)
	_play(p, a, _move(START, Vector2i(1, 2)), 1)
	_play(p, a, _move(Vector2i(1, 2), Vector2i(2, 2)), 2)
	assert_bool(_visible(p, "coin_1")).is_true()
	a.sync_to(BoardPresenter.start_snapshot(stage))
	assert_vector(p.get_fog_center()).is_equal(START)
	assert_bool(p.is_fog_fading()).is_false()
	assert_bool(_visible(p, "coin_1")).override_failure_message("reset must re-hide the coin").is_false()
	assert_bool(p.get_board_view().is_goal_flag_hidden(GOAL)).is_true()
	for c: Variant in _fog_map(p.get_board_view()).keys():
		assert_float(p.get_board_view().get_cell_fog(c as Vector2i)).is_equal(1.0 if BoardFog.is_fogged(c as Vector2i, START, 2) else 0.0)
	# 엷어지는 도중에 멈춤(cancel → sync_to)도 같은 칸 즉시
	_play(p, a, _move(START, Vector2i(1, 2)), 3)
	assert_bool(p.is_fog_fading()).is_true()
	a.cancel(1)
	var snap: BoardSnapshot = BoardPresenter.start_snapshot(stage)
	snap.actor["cell"] = Vector2i(1, 2)
	a.sync_to(snap)
	assert_bool(p.is_fog_fading()).is_false()
	assert_float(p.get_board_view().get_cell_fog(Vector2i(3, 2))).is_equal(0.0)
	# 낙하: 구멍 (4, 4)로 떨어지면 그 칸 기준(다리 (4, 4)가 보인다)
	var b := BoardPresenterAdapter.new(p)
	snap.actor["cell"] = Vector2i(4, 3)
	b.sync_to(snap)
	var fell: Array[SimulationEvent] = [_ev(SimulationEventTypes.ACTOR_FELL, {"into": Vector2i(4, 4), "hazard": "fall", "by_command": "move"})]
	_play(p, b, fell, 1)
	assert_vector(p.get_fog_center()).is_equal(Vector2i(4, 4))
	assert_bool(_visible(p, "br_1")).is_true()


## 숨긴 동안의 상태 변화·수집은 그대로 적용되고, 걷히면 그 상태로 보인다(주운 동전은 안 나타남)
func test_hidden_entities_keep_state_and_collection() -> void:
	var stage: Dictionary = _stage(2)
	var p: BoardPresenter = _presenter(stage)
	var snap: BoardSnapshot = BoardPresenter.start_snapshot(stage)
	for e: Dictionary in snap.entities:
		if e["id"] == "coin_1":
			e["collected"] = true
		if e["id"] == "br_1":
			e["state"] = "extended"
	p.sync_to(snap)                                              # 보코 시작 칸: 동전·다리 모두 안개
	assert_bool(_visible(p, "coin_1")).is_false()
	assert_bool(_visible(p, "br_1")).is_false()
	snap.actor["cell"] = Vector2i(4, 3)                          # 동전 (3, 2) 거리 2 · 다리 (4, 4) 거리 1
	p.sync_to(snap)
	assert_bool(_visible(p, "coin_1")).override_failure_message("collected coin reappeared out of the fog").is_false()
	assert_bool(_visible(p, "br_1")).is_true()
	var moving: Node3D = p.get_entity_view("br_1").get_child(0).get_child(0) as Node3D
	assert_bool(moving.is_visible_in_tree()).override_failure_message("bridge state lost while hidden").is_true()
	# 숨긴 채 상태 바꾸기 트윈(멀리 있는 다리를 스위치로) — 걷히면 바뀐 상태
	snap.actor["cell"] = START
	for e2: Dictionary in snap.entities:
		if e2["id"] == "br_1":
			e2["state"] = "retracted"
	p.sync_to(snap)
	var a := BoardPresenterAdapter.new(p)
	var link: Array[SimulationEvent] = [_ev(SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": "br_1", "from_state": "retracted",
			"to_state": "extended", "cause": "link"})]
	_play(p, a, link, 1)
	assert_bool(_visible(p, "br_1")).is_false()
	assert_str(String(p.get_entity_view("br_1").state)).is_equal("extended")
	assert_bool(moving.visible).override_failure_message("state tween skipped while hidden").is_true()
	p.set_fog_radius(BoardFog.RADIUS_MAX)                        # 걷힘(스냅숏 없이 — 트윈이 남긴 상태 그대로 보여야 한다)
	assert_bool(moving.is_visible_in_tree()).is_true()
	assert_vector(moving.scale).is_equal_approx(Vector3.ONE, Vector3.ONE * 1e-4)


# ------------------------------------------------------------------------------------------------ 0 = 끔(예전과 같음)

## r = 0(없음·null·끔)이면 재질·버퍼·엔티티·깃발·반짝임이 안개 없는 보드와 같다. 켰다 끄면 되돌아간다
func test_radius_zero_draws_like_a_board_without_fog() -> void:
	var plain: BoardPresenter = _presenter(_stage(null))
	var zero: BoardPresenter = _presenter(_stage(0))
	var off: BoardPresenter = _presenter(_stage(2))
	off.set_fog_radius(0)
	for p: BoardPresenter in [zero, off]:
		assert_int(p.get_fog_radius()).is_equal(0)
		assert_array(p.get_fog_hidden_cells()).is_empty()
		assert_bool(p.get_board_view().is_fog_enabled()).is_false()
		for id: String in ["gem_1", "coin_1", "sw_1", "br_1", "npc_1", "cloud_1"]:
			assert_bool(_visible(p, id)).override_failure_message("%s visibility differs" % id).is_equal(_visible(plain, id))
			assert_bool(p.get_entity_view(id).fog_hidden).is_false()
		assert_bool(p.get_board_view().get_flag_drawn_transform(0) == plain.get_board_view().get_flag_drawn_transform(0)) \
				.override_failure_message("flag transform differs").is_true()
		for mmi: Variant in p.get_board_view().get_layers().values():
			assert_object((mmi as MultiMeshInstance3D).material_override).is_null()
		assert_int(p.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)).is_equal(plain.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC))
	# 안개를 켜지 않은 보드는 MultiMesh 버퍼 꼴도 그대로(사용자 값 없음 — P3·P4 보드와 같은 그리기)
	for mmi2: Variant in zero.get_board_view().get_layers().values():
		assert_bool((mmi2 as MultiMeshInstance3D).multimesh.use_custom_data).is_false()
	# 끈 뒤 다시 켜면 지금 칸 기준으로 즉시
	off.set_fog_radius(1)
	assert_bool(_visible(off, "gem_1")).is_false()
	assert_bool(off.get_board_view().is_fog_enabled()).is_true()


# ------------------------------------------------------------------------------------------------ 소개 반짝임 · 칸 표시

## 반짝임 도중에 안개가 깃발을 덮으면 강조 고리가 켜지지 않는다(움직임 줄이기 — 고정 테두리 길)
func test_intro_outline_never_lights_a_fogged_flag() -> void:
	var p: BoardPresenter = _presenter(_stage(16))                 # 처음엔 모두 맑음
	p.set_reduce_motion(true)
	assert_int(p.play_intro_sparkle(CameraTuning.BOARD_INTRO_SEC)).is_equal(4)
	p.set_fog_radius(2)                                          # 깃발 (6, 2)가 안개로
	for i: int in range(80):
		p.advance_sparkle(0.02)
		for r: MeshInstance3D in p.get_flag_rings():
			assert_bool(r.visible).override_failure_message("flag outline lit inside the fog at %d" % i).is_false()


## 칸 표시(OverlayMarks): 안개 칸의 구름 박자 구슬·예고는 그리지 않고, 힌트 별빛·실패 고리·발자국은 안개 위에 그대로(UI_UX_SPEC §6.16)
func test_overlay_marks_hide_entity_marks_but_keep_guidance() -> void:
	var marks: OverlayMarks = auto_free(OverlayMarks.new())
	add_child(marks)
	marks.size = Vector2(800, 600)
	marks.set_projector(func(cell: Vector2i) -> Vector2: return Vector2(40.0 + 60.0 * float(cell.x), 40.0 + 60.0 * float(cell.y)))
	var params: Dictionary = {"period": 4, "solid_ticks": 2, "phase": 1}
	var near_cloud: Dictionary = {"id": "cloud_a", "cell": Vector2i(1, 2), "params": params}
	var far_cloud: Dictionary = {"id": "cloud_b", "cell": Vector2i(5, 4), "params": params}
	var clouds: Array[Dictionary] = [near_cloud, far_cloud]
	marks.set_cloud_beads(clouds)
	var hint: Array[Vector2i] = [Vector2i(5, 4)]
	marks.set_hint_cells(hint)
	var ring: Array[Vector2i] = [Vector2i(6, 2)]
	marks.set_failure_rings(ring, &"")
	var path: Array[Vector2i] = [Vector2i(5, 4), Vector2i(6, 4)]
	marks.set_path(path)
	assert_int(marks.cloud_marks().size()).is_equal(2)
	var p: BoardPresenter = _presenter(_stage(2))
	marks.set_fog_cells(p.get_fog_hidden_cells())                # 화면이 잇는 값 그대로(BoardPresenter.fog_changed)
	var drawn: Array[Dictionary] = marks.cloud_marks()
	assert_int(drawn.size()).is_equal(1)
	assert_str(String(drawn[0]["id"])).is_equal("cloud_a")
	assert_array(marks.get_failure_rings()).is_equal(ring)
	assert_array(marks.get_hint_cells()).is_equal(hint)
	assert_dict(marks.get_path_numbers()).is_equal({Vector2i(5, 4): 1, Vector2i(6, 4): 2})
	await await_idle_frame()                                    # _draw가 안개 칸을 건너뛰며 오류 없이 그린다
	var none: Array[Vector2i] = []
	marks.set_fog_cells(none)
	assert_int(marks.cloud_marks().size()).is_equal(2)


## fog_changed = 안개 칸 목록이 바뀔 때만, OverlayMarks에 그대로 이으면 칸 표시가 보코를 따라간다(화면 배선 계약 — P5-E2 몫)
func test_fog_changed_drives_overlay_marks() -> void:
	var p: BoardPresenter = _presenter(_stage(2))
	var marks: OverlayMarks = auto_free(OverlayMarks.new())
	var count: Array[int] = [0]
	p.fog_changed.connect(func(_c: Array[Vector2i]) -> void: count[0] += 1)
	p.fog_changed.connect(marks.set_fog_cells)
	marks.set_fog_cells(p.get_fog_hidden_cells())
	var a := BoardPresenterAdapter.new(p)
	var turn: Array[SimulationEvent] = [_ev(SimulationEventTypes.ACTOR_TURNED, {"from_facing": "E", "to_facing": "S", "turn": "right"})]
	_play(p, a, turn, 1)
	assert_int(count[0]).override_failure_message("turning in place must not re-send the same fog").is_equal(0)
	_play(p, a, _move(START, Vector2i(1, 2)), 2)
	assert_int(count[0]).is_equal(1)
	var got: Array[Vector2i] = marks.get_fog_cells()
	got.sort()
	var want: Array[Vector2i] = p.get_fog_hidden_cells()
	want.sort()
	assert_array(got).is_equal(want)
	assert_bool(got.has(Vector2i(5, 4))).is_true()               # 구름 칸(구멍 위)도 목록에
