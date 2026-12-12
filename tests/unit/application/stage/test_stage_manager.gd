extends GdUnitTestSuite
## StageManager P1 골격(ARCHITECTURE §5.14.5 P 행): 카드·check_open·open_stage(정의 조립·초안 복원)·close_stage(초안 저장).
## 대역: InMemoryModuleSource(Mock), flow_test_support.gd의 StubSave. 실행 연결(P3)·평가(P4)는 범위 밖. 계획 ID 없음.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")

var _registry: WorldRegistry
var _save: Support.StubSave
var _sm: StageManager


func before_test() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"stages": 3})
	var s3: Dictionary = src.get_json("alpha_world", "stages/s03.json")
	s3["kind"] = "challenge"
	s3["unlock"] = {"mode": "all", "requires": [{"type": "xp_at_least", "xp": 50}]}
	src.put_json("alpha_world", "stages/s03.json", s3)
	var b: Dictionary = Support.boot([src])
	_registry = b["registry"]
	assert_bool(_registry.has_world(&"alpha_world")).is_true()
	_save = Support.StubSave.new()
	_sm = StageManager.new(_registry, null, null, _save, null, null, null, null, Support.tracked_logger())


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(B-09 — 의도한 ERROR는 테스트가 consume으로 먼저 소비)
	Support.assert_no_unexpected_errors(self)


func _program(n: String) -> Dictionary:
	return {"format": "boko.program", "schema_version": 1, "main": {"body": [{"id": n}]}}


func test_cards_follow_stage_list_and_default_unlock() -> void:
	var cards: Array[StageCard] = _sm.list_stage_cards(&"alpha_world")
	assert_int(cards.size()).is_equal(3)
	assert_int(cards[0].number).is_equal(1)
	assert_str(cards[0].title_key).is_equal("alpha_world.stage.s01.title")
	assert_str(String(cards[0].mission_id)).is_equal("alpha_world.m01")
	assert_bool(cards[0].unlocked).is_true()
	assert_bool(cards[1].unlocked).is_false()   # 바로 앞 스테이지 미완료
	assert_bool(cards[2].unlocked).is_false()   # 조건 평가는 P4
	assert_str(String(cards[2].kind)).is_equal("challenge")
	assert_array(_sm.list_stage_cards(&"nope")).is_empty()
	assert_object(_sm.get_stage_card(&"alpha_world.s99")).is_null()


func test_progress_unlocks_next_and_marks_completed() -> void:
	_save.data = {"progress": {"stages": {"alpha_world.s01": {"completed": true, "best_stars": 2, "attempts": 4}}}}
	_save.drafts[&"alpha_world.s02"] = _program("n1")
	var c1: StageCard = _sm.get_stage_card(&"alpha_world.s01")
	var c2: StageCard = _sm.get_stage_card(&"alpha_world.s02")
	assert_bool(c1.completed).is_true()
	assert_int(c1.best_stars).is_equal(2)
	assert_bool(c2.unlocked).is_true()
	assert_bool(c2.has_draft).is_true()


func test_check_open_codes() -> void:
	assert_bool(_sm.check_open(&"alpha_world.s01").ok).is_true()
	assert_bool(_sm.check_open(&"alpha_world.s02").has_error_code(&"stage_locked")).is_true()
	assert_bool(_sm.check_open(&"nope_world.s01").has_error_code(&"stage_unknown")).is_true()


func test_open_restores_draft_and_close_saves_changes() -> void:
	_save.drafts[&"alpha_world.s01"] = _program("n7")
	var opened: Array[StageSession] = []
	var closed: Array[String] = []
	_sm.stage_opened.connect(func(s: StageSession) -> void: opened.append(s))
	_sm.stage_closed.connect(func(id: StringName, reason: StringName) -> void: closed.append("%s:%s" % [id, reason]))
	var r: Result = _sm.open_stage(&"alpha_world.s01")
	assert_bool(r.ok).is_true()
	var session: StageSession = r.value
	assert_object(_sm.get_session()).is_same(session)
	assert_int(opened.size()).is_equal(1)
	assert_str(String(session.world_id)).is_equal("alpha_world")
	assert_dict(session.get_program().to_dict()).is_equal(_program("n7"))
	assert_object(session.get_world()).is_instanceof(BoardSimulation)
	assert_str(String(session.get_run_options().goal_evaluate)).is_equal("on_program_end")
	assert_int(session.get_attempt_info().attempt_index).is_equal(1)
	assert_object(session.get_controller()).is_null()            # P3
	assert_bool(session.request_hint().has_error_code(&"no_hint")).is_true()   # P3 구현(P3-G): 힌트 없는 스테이지 = no_hint
	# 바뀌지 않았으면 초안을 다시 쓰지 않는다
	_sm.close_stage(&"leave")
	assert_bool(session.is_closed()).is_true()
	assert_object(_sm.get_session()).is_null()
	assert_array(closed).contains_exactly(["alpha_world.s01:leave"])
	assert_array(_save.calls).is_empty()
	# 두 번 불러도 안전
	_sm.close_stage(&"leave")
	assert_int(closed.size()).is_equal(1)


func test_close_writes_edited_program_as_draft() -> void:
	var r: Result = _sm.open_stage(&"alpha_world.s01")
	var session: StageSession = r.value
	var edited: Result = ProgramModel.from_dict(_program("n3"))
	assert_bool(edited.ok).is_true()
	session._program = edited.value   # 편집기(P3)가 원본을 바꾼 것처럼
	_sm.close_stage(&"quit")
	assert_array(_save.calls).contains_exactly(["put_draft:alpha_world.s01", "save_now:stage_leave"])
	assert_dict(_save.drafts[&"alpha_world.s01"]).is_equal(_program("n3"))


func test_broken_draft_is_kept_and_open_continues() -> void:
	_save.drafts[&"alpha_world.s01"] = {"format": "boko.wrong"}
	var r: Result = _sm.open_stage(&"alpha_world.s01")
	assert_bool(r.ok).is_true()
	assert_dict((r.value as StageSession).get_program().to_dict()).is_equal(ProgramModel.empty().to_dict())   # (0.2.1 — CD-1) 빈 프로그램 = ProgramModel.empty(프리셋 — 여기 없음)
	_sm.close_stage(&"leave")
	assert_dict(_save.drafts[&"alpha_world.s01"]).is_equal({"format": "boko.wrong"})   # 데이터는 지우지 않음


func test_opening_another_stage_closes_the_first_with_next() -> void:
	_save.data = {"progress": {"stages": {"alpha_world.s01": {"completed": true}}}}
	var closed: Array[String] = []
	_sm.stage_closed.connect(func(id: StringName, reason: StringName) -> void: closed.append("%s:%s" % [id, reason]))
	var first: StageSession = _sm.open_stage(&"alpha_world.s01").value
	var second: StageSession = _sm.open_stage(&"alpha_world.s02").value
	assert_bool(first.is_closed()).is_true()
	assert_bool(second.is_closed()).is_false()
	assert_array(closed).contains_exactly(["alpha_world.s01:next"])
	assert_int(second.get_serial()).is_equal(first.get_serial() + 1)
