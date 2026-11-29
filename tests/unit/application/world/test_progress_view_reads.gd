extends GdUnitTestSuite
## 진행 읽기는 한 곳 — SaveManager.get_progress_view() → ProgressView(ARCHITECTURE §5.14.7, F-06: 임시 다리 ProgressSnapshot 통합).
## ① ProgressView에 더한 읽기(시도 수·튜토리얼 끝남) ② WorldManager·StageManager·GameManager가 get_data() 사전이 아니라
## get_progress_view()만 읽는가(아래 ViewOnlySave는 get_data()가 null — 사전을 읽으면 진행이 안 보인다).
## 대역: InMemoryModuleSource(Mock), 이 파일 안 ViewOnlySave(SaveManager 계약 메서드만 — P1-B 소유 클래스라 class_name 없음). 계획 ID 없음.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(B-09 — 의도한 ERROR는 테스트가 consume으로 먼저 소비)
	Support.assert_no_unexpected_errors(self)


## get_data()는 null, 진행은 get_progress_view()로만 보이는 SaveManager
class ViewOnlySave:
	extends SaveManager
	var view_data: SaveData = SaveData.new()
	var progress: bool = true

	func _init() -> void:
		super(null, null, null, null)

	func get_data() -> SaveData:
		return null

	func get_progress_view() -> ProgressView:
		return ProgressView.new(view_data)

	func has_progress() -> bool:
		return progress

	func get_draft(_stage_id: StringName) -> Dictionary:
		return {}


func _sample() -> SaveData:
	var s := SaveData.create_default(1795833600)
	s.worlds = {"beta_world": {"unlocked": true, "completed": false}}
	s.stages = {"alpha_world.s01": {"completed": true, "best_stars": 3, "attempts": 4},
			"alpha_world.s02": {"completed": false, "best_stars": 0, "attempts": 0}}
	s.last_location = {"world_id": "alpha_world", "anchor": "Gate", "stage_id": "alpha_world.s02"}
	s.ui_state = {"tutorial_done": true}
	return s


func test_progress_view_reads_attempts_and_tutorial_flag() -> void:
	var v := ProgressView.new(_sample())
	assert_int(v.get_stage_attempts(&"alpha_world.s01")).is_equal(4)
	assert_int(v.get_stage_attempts(&"alpha_world.s02")).is_equal(0)
	assert_int(v.get_stage_attempts(&"nope_world.s01")).is_equal(0)
	assert_bool(v.is_tutorial_done()).is_true()
	assert_bool(ProgressView.new().is_tutorial_done()).is_false()
	assert_int(ProgressView.new().get_stage_attempts(&"alpha_world.s01")).is_equal(0)


func test_managers_read_progress_only_through_the_progress_view() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"order": 1, "stages": 2})
	src.add_module("beta_world", {"order": 2, "unlock_requires": [{"type": "world_completed", "world_id": "alpha_world"}]})
	var b: Dictionary = Support.boot([src])
	var registry: WorldRegistry = b["registry"]
	var save := ViewOnlySave.new()
	save.view_data = _sample()
	var worlds := WorldManager.new(registry, b["service"], save, FakeAssetLoader.new(), Support.tracked_logger())
	var stages := StageManager.new(registry, null, null, save, null, null, null, null, Support.tracked_logger())
	# WorldManager — SV-4 기록으로 열린 월드, 별 합
	assert_bool(worlds.check_enter(&"beta_world").ok).override_failure_message("beta_world unlock record not read").is_true()
	assert_int(worlds.get_world_card(&"alpha_world").stars_earned).is_equal(3)
	# StageManager — 완료·별·다음 스테이지 열림·시도 번호
	var cards: Array[StageCard] = stages.list_stage_cards(&"alpha_world")
	assert_bool(cards[0].completed).is_true()
	assert_int(cards[0].best_stars).is_equal(3)
	assert_bool(cards[1].unlocked).is_true()
	var opened: Result = stages.open_stage(&"alpha_world.s01")
	assert_bool(opened.ok).is_true()
	if opened.ok:
		assert_int((opened.value as StageSession).get_attempt_info().attempt_index).is_equal(5)
	stages.close_stage()
	# GameManager — 튜토리얼 끝남(is_first_run), 이어하기 = last_location
	var gm := GameManager.new(save, worlds, stages, null, Support.StubPlatform.new(), Support.tracked_logger(), null)
	save.progress = false
	assert_bool(gm.is_first_run()).override_failure_message("tutorial_done not read").is_false()
	save.progress = true
	gm.start()
	gm.on_route_finished(gm.get_pending_route())
	var cont: Result = gm.continue_game()
	assert_bool(cont.ok).is_true()
	if cont.ok:
		var r: Route = cont.value
		assert_int(r.kind).is_equal(Route.Kind.HUB)
		assert_str(String(r.world_id)).is_equal("alpha_world")
		assert_str(String(r.anchor)).is_equal("Gate")


## is_first_run = 진행 기록 없음 ∧ ui_state.tutorial_done == false(§5.14.2) — 공용 StubSave(사전 → ProgressView)로
## (옛 ProgressSnapshot 시험에서 옮김)
func test_first_run_needs_no_progress_and_no_tutorial() -> void:
	var save := Support.StubSave.new()
	var gm := GameManager.new(save, null, null, null, null, Support.tracked_logger(), null)
	assert_bool(gm.is_first_run()).is_true()
	save.data = {"ui_state": {"tutorial_done": true}}
	assert_bool(gm.is_first_run()).is_false()
	save.data = {}
	save.progress = true
	assert_bool(gm.is_first_run()).is_false()
	assert_bool(gm.has_save()).is_true()
