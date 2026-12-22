extends GdUnitTestSuite
## (P8-N N9 — 계획 ID 없음, 회귀 시험) IT-CE-01 "3D 끝 칸 = 엔진 끝 칸"을 **네 섬 모두의** 기준 해답으로. IT-CE-01은 1탄 섬 12개만 보아서, 다른 섬에만
## 있는 것(장치 · 컨베이어 · 문 · 열쇠 · 연료 전지 · 함수와 변수로 짠 긴 길)에서 화면과 엔진이 어긋나도 알아챌 시험이 없었다(R-γ 2차 4절).
## 고른 것: 고르지 않았다 — 게임에 든 스테이지 전부 × 적힌 해답 전부(★3 · 다른 길 · 일부러 실패하는 것 — 몇 초면 끝난다). 실패하는 해답이 있어야
## 다리가 접히는 모습이 나온다(접는 것은 덫이라 성공하는 해답에는 없다). 메커닉도 Core 표의 물건 종류 전부가 나온다(아래에서 셈).
## 보는 것: ① 명령 하나의 움직임이 끝날 때마다 보코의 3D 칸 · 방향 · 높이 = 그때 엔진의 칸 · 방향 · 높이 ② 다 끝난 뒤 물건마다 그려진 모습 =
## 엔진의 끝 상태를 바로 놓은 모습(움직여서 간 끝과 한 번에 놓은 끝이 같다 — EntityView.tween_state의 약속).
## 실물: PuzzleStage · BoardPresenter · 엔진 · 실제 리그 · StageManager.open_stage(잠금만 개발용 무시). 프레임 = 하네스의 결정적 진행.

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
## 이 까닭으로 끝나면 보코는 칸 밖(구멍 · 물 아래)에 그려진다 — 엔진의 칸은 떨어지기 전 그대로. 그 마지막 명령의 자리만 견주지 않는다
const FALLS: Array[String] = ["fell_void", "fell_water"]

var _h: H = null


func after_test() -> void:
	if _h != null:
		_h.services.stage_manager.allow_locked = false
		var errs: Array[Dictionary] = _h.log_sink.unconsumed_errors()
		_h.dispose()
		_h = null
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()


## 지금 그려진 보코와 엔진의 보코가 다른 점("" = 같음)
func _actor_gap() -> String:
	var a: Dictionary = _h.session.get_world().snapshot().actor
	var view: ActorView = _h.presenter().get_actor_view()
	var want: Vector3 = BoardView.cell_to_local(Vector2i(a["cell"]), int(a["h"]))
	if view.position.distance_to(want) > 0.01:
		return "drawn at %s, the engine says cell %s height %d (%s)" % [view.position, a["cell"], int(a["h"]), want]
	if _h.actor_facing() != String(a["facing"]):
		return "drawn facing %s, the engine says %s" % [_h.actor_facing(), a["facing"]]
	return ""


## 물건 하나가 그려진 모습: 아래 노드마다 보임 · 자리 · 돌림 · 크기 · 재질. 스스로 도는 것(친구의 리그 · 코인 원판)은 뺀다.
## 안 보이는 노드의 아래는 적지 않는다(줍는 움직임이 끝난 물건은 숨은 채 작아져 있다 — 아이에게 같은 모습)
func _pose(v: EntityView) -> Array:
	var out: Array = []
	var stack: Array[Node] = [v]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CharacterRig or n == v.get_spin_node() or not (n is Node3D):
			continue
		var n3: Node3D = n
		if not n3.visible:
			out.append("%s hidden" % v.get_path_to(n3))
			continue
		var look: String = ""
		if n3 is MeshInstance3D and (n3 as MeshInstance3D).material_override != null:
			look = str((n3 as MeshInstance3D).material_override.get_instance_id())
		out.append("%s %s %s %s %s" % [v.get_path_to(n3), n3.position.snappedf(0.001), n3.rotation.snappedf(0.001), n3.scale.snappedf(0.001), look])
		stack.append_array(n3.get_children())
	return out


## 앞 해답의 초안이 복원돼 있다 — 잠기지 않은 main과 함수를 비운다(남은 함수 안의 블록도 개수 한도에 들어가 다음 해답을 못 넣는다)
func _clear_program(pm: ProgramModel) -> void:
	for list: Array in [pm.get_main(), pm.get_functions()]:
		for n: ProgramNode in list.duplicate():
			if not n.locked:
				var r: Result = pm.apply(EditOp.remove_node(n.node_id))
				assert_bool(r.ok).override_failure_message("clear %s: %s" % [n.block_id, r.error]).is_true()


func _entity_views() -> Dictionary:
	var out: Dictionary = {}
	for e: Dictionary in _h.session.get_world().snapshot().entities:
		out[String(e["id"])] = _h.presenter().get_entity_view(String(e["id"]))
	return out


func test_the_board_shows_what_the_engine_did_in_every_shipped_stage() -> void:
	_h = H.new(self, true, "res://modules")
	_h.services.stage_manager.allow_locked = true
	var kinds: Dictionary = {}
	var runs: Dictionary = {}
	for world: String in DirAccess.get_directories_at("res://modules"):
		for card: StageCard in _h.services.stage_manager.list_stage_cards(StringName(world)):
			var st: StageDefinition = _h.services.worlds.get_stage(card.stage_id)
			for sol: Dictionary in st.reference_solutions():
				var expect: Dictionary = sol["expect"]
				var tag: String = "%s (%s)" % [card.stage_id, sol["solution_id"]]
				assert_object(_h.open_fixture_stage(card.stage_id)).override_failure_message("open %s" % tag).is_not_null()
				_clear_program(_h.session.get_program())
				var filled: Result = ProgramFill.fill(_h.session.get_program(), sol["program"])
				assert_bool(filled.ok).override_failure_message("%s: %s" % [tag, filled.error]).is_true()
				_h.mount()
				var gaps: PackedStringArray = PackedStringArray()
				var shown: Array[int] = []
				_h.stage_node.get_adapter().presentation_completed.connect(func(_g: int, seq: int) -> void:
					if seq >= 0:
						shown.append(seq)
						gaps.append(_actor_gap()))
				assert_bool(_h.start(3.0)).override_failure_message("%s did not start" % tag).is_true()
				assert_int(_h.run_to_end()).override_failure_message("%s did not end" % tag).is_greater_equal(0)
				var rep: RunReport = _h.controller().get_last_report()
				assert_int(_h.controller().get_state()).override_failure_message(tag).is_equal(
						ExecutionController.State.SUCCEEDED if bool(expect["success"]) else ExecutionController.State.FAILED)
				assert_int(shown.size()).override_failure_message("%s: commands shown" % tag).is_equal(rep.commands_executed)
				var fell: bool = rep.failure != null and FALLS.has(String(rep.failure.code))
				for i: int in range(shown.size() - (1 if fell else 0)):
					assert_str(gaps[i]).override_failure_message("%s command %d: %s" % [tag, shown[i], gaps[i]]).is_empty()
				if not fell:
					assert_str(_actor_gap()).override_failure_message("%s at the end: %s" % [tag, _actor_gap()]).is_empty()
				_h.presenter().set_fog_radius(0)      # 안개는 빼고 본다 — 떨어진 뒤에는 보코가 빠진 칸이 안개의 가운데라 가리는 물건이 다르다(안개 = test_board_fog.gd)
				var drawn: Dictionary = {}
				var views: Dictionary = _entity_views()
				for id: String in views.keys():
					drawn[id] = _pose(views[id])
					kinds[String((views[id] as EntityView).entity_type)] = true
				_h.presenter().sync_to(rep.final_snapshot)
				for id: String in views.keys():
					assert_array(drawn[id]).override_failure_message("%s: %s was drawn as %s, its end state %s looks like %s" % [tag, id, drawn[id],
							(views[id] as EntityView).state, _pose(views[id])]).is_equal(_pose(views[id]))
				_h.unmount()
				runs[world] = int(runs.get(world, 0)) + 1
	print("P8N_N9 runs=%s kinds=%s" % [runs, kinds.keys()])
	# 빠진 것이 없는가: 스테이지마다 해답이 하나 이상 · Core 표의 물건 종류 전부
	for world: String in DirAccess.get_directories_at("res://modules"):
		assert_int(int(runs.get(world, 0))).override_failure_message(world).is_greater_equal(_h.services.stage_manager.list_stage_cards(StringName(world)).size())
	assert_int(runs.size()).is_greater_equal(4)
	for m: MechanicDefinition in _h.services.mechanics.get_entities():
		assert_bool(kinds.has(String(m.mechanic_id))).override_failure_message("no shipped stage shows a %s" % m.mechanic_id).is_true()
