extends GdUnitTestSuite
## (P6-F2 — BUG-0070 회귀) 보드 소리 대기열에 소리가 남은 채 퍼즐 보드(BoardPresenter)가 해제되면 그 소리는 조용히 버려진다 —
## 해제된 객체를 캐스트하는 SCRIPT ERROR("Trying to cast a freed object") 없이(GdUnit4 script_error 보고 = 켜짐 → 오류 줄이 나면 이 시험이 진다).
## 재현 꼴 = 「한 단계」 명령이 뒤 박자 소리를 대기열에 넣은 직후 「섬으로」로 퍼즐 장면이 해제됨(IT-SL-07 · T 메모 D-T3-1).
## **실물**: AudioManager·BoardPresenter(노드만 — 트리에 붙이지 않고 연결 함수로 넘긴다 — test_audio_p6와 같은 길) ·
## 실제 Core 카탈로그·자산 키. **대역**: TestServices(MemoryLogSink 등).

var _services: AppServices = null
var _mem: MemoryLogSink = null
var _audio: AudioManager = null


func before_test() -> void:
	_mem = MemoryLogSink.new()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _mem,
			"config": TestServices.default_config("user://test/audio_freed_board/")})
	_audio = AudioManager.new()
	add_child(_audio)
	_audio.setup(_services)
	_audio.set_output_enabled_for_test(true)


func after_test() -> void:
	assert_array(_mem.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_mem.unconsumed_errors())).is_empty()
	if _audio != null and is_instance_valid(_audio):
		_audio.queue_free()
	await get_tree().process_frame
	_services.dispose()


static func _ev(type: StringName, data: Dictionary = {}, seq: int = 0) -> SimulationEvent:
	var e := SimulationEvent.new()
	e.type = type
	e.seq = seq
	e.data = data
	return e


## @test-id BUG-0070
func test_queued_board_cues_are_dropped_quietly_when_the_board_is_freed() -> void:
	var presenter := BoardPresenter.new()
	_audio._on_node_added(presenter)
	_audio.clear_play_log()
	var events: Array[SimulationEvent] = [
		_ev(&"actor_moved", {"from": Vector2i(0, 0), "to": Vector2i(0, 1)}, 1),
		_ev(&"item_collected", {"entity_type": "gem"}, 2),
		_ev(&"goal_progress", {"goal_index": 0, "satisfied": true}, 3),
	]
	presenter.command_started.emit(events, 1, 0)
	assert_int(_audio.played_count(&"core.sfx.pickup_gem")).is_equal(0)        # 걷기 박자 뒤 → 대기열에 있다
	assert_bool(_audio.is_processing()).is_true()
	presenter.free()                                                            # 퍼즐 장면 해제(「섬으로」) — 대기열이 남은 채
	await get_tree().create_timer(BoardPresenter.WALK_SEC + BoardPresenter.INTERACT_SEC + 0.4).timeout
	assert_int(_audio.played_count(&"core.sfx.pickup_gem")).is_equal(0)        # 해제된 보드의 소리는 내지 않는다
	assert_int(_audio.played_count(&"core.sfx.goal")).is_equal(0)
	assert_bool(_audio.is_processing()).is_false()                             # 대기열이 비어 _process가 꺼졌다
	# 다음 보드는 평소대로 — 버린 것이 다른 보드 소리를 막지 않는다
	var next := BoardPresenter.new()
	_audio._on_node_added(next)
	next.command_started.emit(events, 2, 0)
	await get_tree().create_timer(BoardPresenter.WALK_SEC + BoardPresenter.INTERACT_SEC + 0.4).timeout
	assert_int(_audio.played_count(&"core.sfx.pickup_gem")).is_equal(1)
	next.free()
