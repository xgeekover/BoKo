extends GdUnitTestSuite
## (P5-I0 — Queen D-098) 안개 속 덫 · 화면 배선 — 제품 실행 경로. 계획 ID 없음.
##   ① CR-C3-5 `presentation.fog_reveal`: 그 엔티티는 안개 칸이어도 **그린다**(노드 실제 보임) · 타일은 안개 그대로 · 나머지 엔티티는 숨김
##   ② CR-P1 퍼즐 화면이 BoardPresenter.fog_changed를 보드 위 칸 표시(OverlayMarks)에 잇는다 — 처음 값 + 걸을 때마다(구름 박자 구슬이 안개 칸에서 빠짐)
##   ③ Q-C3-2 ① 스위치 → 받는 엔티티 연결 표시(점선 + 화살촉 — UI_UX_SPEC §6.17): 두 끝이 보일 때만(안개 속 끝이면 그리지 않음 — 자리가 새지 않게)
##   ④ CR-C3-6 덫(스위치를 눌러 다리를 접고 빠짐) → 실패 패널이 원인 문장(core.fail.fell_water.bridge_folded + .hint)을 그린다
## 실물: StageDefinition → PuzzleStage(puzzle_stage.tscn) → BoardPresenter · CodingEditorScreen(BoardFrame SubViewport) · ExecutionController ·
##   BoardSimulation · 실제 절차 리그. 프레임 = 리그 도우미(FakeClock + Tween.custom_step).

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const P := preload("res://tests/support/program_builder.gd")
## 7 × 2: 보코 (0, 0) 동쪽 · 스위치(켜짐) (2, 0) → 다리(펼침, 물 위) (4, 0) · 목표 (6, 0) · 동전 (6, 1) · 구름 발판 (5, 1). r = 1이면 처음엔 모두 안개
const ROWS: Array[String] = ["E→ . . . ~ . G", ". . . . . c(2,1,0) ."]
const SWITCH: Vector2i = Vector2i(2, 0)
const BRIDGE: Vector2i = Vector2i(4, 0)

var _h: H = null


func after_test() -> void:
	if _h != null:
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


func _stage(reveal: Variant) -> StageDefinition:
	var d: Dictionary = BoardFixtures.stage_dict(PackedStringArray(ROWS), [{"type": "reach"}], {"entities": [
			{"id": "switch_1", "type": "switch", "cell": [SWITCH.x, SWITCH.y], "state": "on", "params": {"links": ["bridge_1"]}},
			{"id": "bridge_1", "type": "bridge", "cell": [BRIDGE.x, BRIDGE.y], "state": "extended"},
			{"id": "coin_1", "type": "coin", "cell": [6, 1]}]})
	d["presentation"] = {"fog_radius": 1}
	if reveal != null:
		d["presentation"]["fog_reveal"] = reveal
	var r: Result = StageDefinition.from_dict(d)
	assert_bool(r.ok).override_failure_message("fixture stage invalid").is_true()
	return r.value


func _drawn(id: String) -> bool:
	return _h.presenter().get_entity_view(id).is_visible_in_tree()


func _cloud_id() -> String:
	for v: Variant in _h.presenter().get_node(^"Entities").get_children():
		if v is EntityView and (v as EntityView).entity_type == &"timed_platform":
			return (v as EntityView).entity_id
	return ""


static func _sorted(cells: Array[Vector2i]) -> Array:
	var out: Array = []
	for c: Vector2i in cells:
		out.append([c.y, c.x])
	out.sort()
	return out


## ① 덫 스위치·다리 = 안개 칸인데 그려짐 · 그 칸 타일은 안개 1 · 동전·구름(목록 밖) = 숨김. fog_reveal 없는 같은 보드 = 모두 숨김(판별)
func test_fog_reveal_keeps_listed_entities_drawn() -> void:
	_h = H.new(self)
	assert_object(_h.session_for(_stage(["switch_1", "bridge_1"]), P.main([P.move(1)]))).is_not_null()
	_h.mount()
	var p: BoardPresenter = _h.presenter()
	assert_bool(p.is_cell_fogged(SWITCH) and p.is_cell_fogged(BRIDGE)).override_failure_message("trap cells must be fog cells").is_true()
	assert_array(p.get_fog_reveal()).is_equal([&"bridge_1", &"switch_1"] as Array[StringName])
	assert_bool(_drawn("switch_1")).override_failure_message("revealed switch hidden in fog").is_true()
	assert_bool(_drawn("bridge_1")).override_failure_message("revealed bridge hidden in fog").is_true()
	assert_bool(_drawn("coin_1")).override_failure_message("unlisted coin drawn in fog").is_false()
	assert_bool(_drawn(_cloud_id())).override_failure_message("unlisted cloud drawn in fog").is_false()
	p.advance_fog(BoardPresenter.FOG_FADE_SEC)
	assert_float(p.get_board_view().get_cell_fog(SWITCH)).override_failure_message("tile under revealed entity must stay fogged").is_equal(1.0)
	# 목록을 비우면 즉시 숨고, 다시 주면 다시 그린다(set_fog_reveal)
	p.set_fog_reveal([] as Array[StringName])
	assert_bool(_drawn("switch_1") or _drawn("bridge_1")).is_false()
	p.set_fog_reveal([&"switch_1"] as Array[StringName])
	assert_bool(_drawn("switch_1")).is_true()
	assert_bool(_drawn("bridge_1")).is_false()
	_h.dispose()
	# 판별: fog_reveal 없는 같은 보드 — 덫이 안개에 숨는다
	_h = H.new(self)
	assert_object(_h.session_for(_stage(null), P.main([P.move(1)]))).is_not_null()
	_h.mount()
	assert_bool(_drawn("switch_1") or _drawn("bridge_1")).override_failure_message("without fog_reveal the trap hides").is_false()
	assert_array(_h.presenter().get_fog_reveal()).is_empty()


## ②③ 실제 퍼즐 화면: 처음 값부터 보드 위 칸 표시의 안개 칸 = 보드 안개 칸(CR-P1) · 안개 속 구름의 박자 구슬은 그리기 목록에서 빠짐 ·
## 연결 표시 = 스위치 → 다리 하나(둘 다 보임). 한 칸 걸은 뒤에도 같은 값(신호 연결) · fog_reveal 없으면 연결은 안 그림(두 끝이 안개)
func test_screen_wires_fog_and_link_marks() -> void:
	_h = H.new(self)
	assert_object(_h.session_for(_stage(["switch_1", "bridge_1"]), P.main([P.move(1)]))).is_not_null()
	_h.mount_screen()
	var p: BoardPresenter = _h.presenter()
	var marks: OverlayMarks = _h.screen.board_frame.get_overlay().marks
	assert_array(_sorted(marks.get_fog_cells())).override_failure_message("marks fog cells != board fog cells at start") \
			.is_equal(_sorted(p.get_fog_hidden_cells()))
	assert_int(marks.get_fog_cells().size()).is_greater(0)
	var cloud: String = _cloud_id()
	var drawn_clouds: Array = []
	for cm: Dictionary in marks.cloud_marks():
		drawn_clouds.append(String(cm["id"]))
	assert_array(drawn_clouds).override_failure_message("fogged cloud beads leaked").not_contains([cloud])
	var links: Array[Dictionary] = marks.link_marks()
	assert_int(links.size()).is_equal(1)
	assert_str(String(links[0]["from_id"])).is_equal("switch_1")
	assert_str(String(links[0]["to_id"])).is_equal("bridge_1")
	assert_vector(links[0]["from_cell"] as Vector2i).is_equal(SWITCH)
	assert_vector(links[0]["to_cell"] as Vector2i).is_equal(BRIDGE)
	assert_bool(_h.start(3.0)).is_true()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	assert_vector(p.get_fog_center()).is_equal(Vector2i(1, 0))
	assert_array(_sorted(marks.get_fog_cells())).override_failure_message("marks did not follow fog_changed") \
			.is_equal(_sorted(p.get_fog_hidden_cells()))
	_h.dispose()
	_h = H.new(self)
	assert_object(_h.session_for(_stage(null), P.main([P.move(1)]))).is_not_null()
	_h.mount_screen()
	assert_array(_h.screen.board_frame.get_overlay().marks.link_marks()).override_failure_message("link drawn into fog").is_empty()


## ④ 덫: 스위치 위에서 손(다리 접힘) → 물로 걸어 들어감 → 실패 패널 = 원인 문장 키(메시지 · 팁) — 그려진 LocText 키를 본다
func test_trap_failure_panel_names_the_folded_bridge() -> void:
	_h = H.new(self)
	var prog: Dictionary = P.main([P.move(2), P.interact(), P.move(2)])
	assert_object(_h.session_for(_stage(["switch_1", "bridge_1"]), prog)).is_not_null()
	_h.mount_screen()
	assert_bool(_h.start(3.0)).is_true()
	assert_int(_h.run_to_end()).is_greater_equal(0)
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.FAILED)
	var panel: FailurePanel = _h.screen.board_frame.get_overlay().failure_panel
	assert_bool(panel.is_visible_in_tree()).override_failure_message("failure panel not shown").is_true()
	var msg: LocText = panel.find_child("Message", true, false) as LocText
	var tip: LocText = panel.find_child("Tip", true, false) as LocText
	assert_str(msg.get_key()).is_equal("core.fail.fell_water.bridge_folded")
	assert_str(tip.get_key()).is_equal("core.fail.fell_water.bridge_folded.hint")
	assert_str(tr(msg.get_key())).override_failure_message("cause sentence missing from the catalog").is_not_equal(msg.get_key())
