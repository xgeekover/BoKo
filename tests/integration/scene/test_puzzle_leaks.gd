extends GdUnitTestSuite
## LK-T06 — 퍼즐 실행 중 씬 해제 → 해제된 노드의 트윈 0·오류 0(TEST_PLAN §3.9, ARCHITECTURE §6.4 "트윈은 노드에 묶는다" · §7.4 SC-5). P3-G 단계 3.
## 실물: PuzzleStage(BoardPresenter의 명령 Tween·소개 반짝임·카메라 소개 — 모두 node.create_tween()) + StageSession 컨트롤러 + BoardSimulation,
## 리그 = 실제 절차 리그(RigFactory core.rig.boko). 리그 도우미 = tests/integration/coding/puzzle_rig_harness.gd(IT-CE와 같은 조립).

const H := preload("res://tests/integration/coding/puzzle_rig_harness.gd")
const P := preload("res://tests/support/program_builder.gd")

var _h: H = null


func after_test() -> void:
	if _h != null:
		_h.dispose()
		_h = null


## @test-id LK-T06
func test_tweens_die_with_nodes() -> void:
	_h = H.new(self)
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . . . . . G"]), [{"type": "reach"}], {"entities": [
		{"id": "belt_1", "type": "conveyor", "cell": [3, 0], "params": {"dir": "E"}},
		{"id": "gem_1", "type": "gem", "cell": [2, 0]}]})                              # 목표 깃발·보석 = 소개 반짝임 트윈도 생긴다
	assert_object(_h.session_for(st, P.main([P.move(5)]))).is_not_null()
	var stage: PuzzleStage = _h.mount()
	assert_bool(_h.start(1.0)).is_true()
	for i: int in range(6):
		_h.frame(33)                                                                   # 걷기 표현 도중
	assert_int(_h.controller().get_state()).is_equal(ExecutionController.State.WAITING_PRESENTATION)
	var presenter: BoardPresenter = _h.presenter()
	assert_int(presenter.get_active_count()).is_greater(0)
	# 이 퍼즐 씬이 만든(그 노드들에 묶인) 처리 중 트윈 — 해제 전에 모은다
	var before: Array[Tween] = get_tree().get_processed_tweens()
	var mine: Array[Tween] = []
	for tw: Tween in before:
		if tw.is_valid():
			mine.append(tw)
	assert_int(mine.size()).is_greater(0)
	var errors_before: int = _h.log_sink.count(BokoLog.Level.ERROR)
	stage.queue_free()                                                                 # 실행 중 씬 해제
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(is_instance_valid(stage)).is_false()
	var after: Array[Tween] = get_tree().get_processed_tweens()
	for tw2: Tween in mine:
		assert_bool(after.has(tw2) and tw2.is_valid()).override_failure_message("a tween bound to the freed puzzle is still processed") \
				.is_false()
	# 해제 뒤 프레임이 더 돌아도(늦은 트윈 콜백·완료 신호가 없어야) 오류 0
	for i: int in range(5):
		await get_tree().process_frame
		_h.clock.advance(33)
		_h.controller().tick(0.033)
	assert_int(_h.log_sink.count(BokoLog.Level.ERROR)).is_equal(errors_before)
	assert_int(errors_before).is_equal(0)
