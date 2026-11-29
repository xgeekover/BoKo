extends GdUnitTestSuite
## ProgressSnapshot(P1-D 임시 다리 — PHASE1_NOTES_D N-D01): boko.save 사전(DATA_MODEL §12.3)에서 P1 골격이 쓰는 질의만 읽는다.
## 대역 없음(사전을 직접 넣는다). 계획 ID 없음.


func _snap() -> ProgressSnapshot:
	return ProgressSnapshot.from_dict({
		"format": "boko.save", "schema_version": 1,
		"progress": {
			"worlds": {"alpha_world": {"unlocked": true, "completed": false}},
			"stages": {"alpha_world.s01": {"completed": true, "best_stars": 3.0, "attempts": 2.0},
					"alpha_world.s02": {"completed": false, "best_stars": 7, "attempts": -1}},
			"last_location": {"world_id": "alpha_world", "anchor": "Gate", "stage_id": "alpha_world.s02"},
		},
		"ui_state": {"tutorial_done": true},
	})


func test_reads_world_and_stage_progress() -> void:
	var s := _snap()
	assert_bool(s.world_unlocked(&"alpha_world")).is_true()
	assert_bool(s.world_completed(&"alpha_world")).is_false()
	assert_bool(s.has_world_record(&"beta_world")).is_false()
	assert_bool(s.stage_completed(&"alpha_world.s01")).is_true()
	assert_int(s.stage_best_stars(&"alpha_world.s01")).is_equal(3)   # JSON float → int
	assert_int(s.stage_best_stars(&"alpha_world.s02")).is_equal(3)   # 0~3으로 자른다
	assert_int(s.stage_attempts(&"alpha_world.s01")).is_equal(2)
	assert_int(s.stage_attempts(&"alpha_world.s02")).is_equal(0)
	assert_int(s.stage_best_stars(&"nope.s01")).is_equal(0)


func test_last_location_and_tutorial_flag() -> void:
	var loc: Dictionary = _snap().last_location()
	assert_str(String(loc["world_id"])).is_equal("alpha_world")
	assert_str(String(loc["anchor"])).is_equal("Gate")
	assert_str(String(loc["stage_id"])).is_equal("alpha_world.s02")
	assert_bool(_snap().tutorial_done()).is_true()
	var empty := ProgressSnapshot.from_dict({})
	assert_dict(empty.last_location()).is_empty()
	assert_bool(empty.tutorial_done()).is_false()
	assert_bool(ProgressSnapshot.from_save(null).world_unlocked(&"alpha_world")).is_false()


func test_first_run_needs_no_progress_and_no_tutorial() -> void:
	const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
	var save := Support.StubSave.new()
	var gm := GameManager.new(save, null, null, null, null, null, null)
	assert_bool(gm.is_first_run()).is_true()
	save.data = {"ui_state": {"tutorial_done": true}}
	assert_bool(gm.is_first_run()).is_false()
	save.data = {}
	save.progress = true
	assert_bool(gm.is_first_run()).is_false()
	assert_bool(gm.has_save()).is_true()
