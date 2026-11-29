extends GdUnitTestSuite
## WorldManager P1 골격(ARCHITECTURE §5.14.4): 카드(open·locked, 저장 별 그대로)·check_enter·entry_scene·첫 월드·진입 실패 보고.
## 대역: InMemoryModuleSource·FakeAssetLoader(Mock), flow_test_support.gd의 StubSave(SaveManager 계약 흉내). 계획 ID 없음.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")

var _boot: Dictionary
var _save: Support.StubSave
var _assets: FakeAssetLoader
var _wm: WorldManager


func before_test() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"order": 1, "stages": 2})
	src.add_module("beta_world", {"order": 2, "unlock_requires": [{"type": "world_completed", "world_id": "alpha_world"}]})
	src.add_module("gamma_world", {"order": 3, "unlock_requires": [{"type": "always"}]})
	_boot = Support.boot([src])
	_save = Support.StubSave.new()
	_assets = FakeAssetLoader.new()
	_wm = WorldManager.new(_boot["registry"], _boot["service"], _save, _assets, Support.tracked_logger())


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(B-09 — 의도한 ERROR는 테스트가 consume으로 먼저 소비)
	Support.assert_no_unexpected_errors(self)


func test_cards_in_map_order_with_lock_state() -> void:
	var cards: Array[WorldCard] = _wm.list_world_cards()
	var view := PackedStringArray()
	for c: WorldCard in cards:
		view.append("%s:%s" % [c.world_id, c.state])
	assert_array(view).contains_exactly(["alpha_world:open", "beta_world:locked", "gamma_world:open"])
	assert_str(cards[0].display_name_key).is_equal("alpha_world.world.name")
	assert_str(cards[0].thumbnail_ref).is_equal("mem://modules/alpha_world/assets/ui/thumbnail.png")
	assert_int(cards[0].stars_total).is_equal(6)
	assert_object(_wm.get_world_card(&"nope")).is_null()


func test_saved_stars_and_sv4_unlock() -> void:
	_save.data = {"progress": {
		"worlds": {"beta_world": {"unlocked": true}},
		"stages": {"alpha_world.s01": {"completed": true, "best_stars": 3.0}, "alpha_world.s02": {"completed": true, "best_stars": 2}},
	}}
	var card: WorldCard = _wm.get_world_card(&"alpha_world")
	assert_int(card.stars_earned).is_equal(5)
	assert_str(String(_wm.get_world_card(&"beta_world").state)).is_equal("open")
	assert_bool(_wm.get_unlock_status(&"beta_world").unlocked).is_true()


func test_check_enter_codes() -> void:
	assert_bool(_wm.check_enter(&"alpha_world").ok).is_true()
	assert_object(_wm.check_enter(&"alpha_world").value).is_instanceof(RegisteredWorld)
	assert_bool(_wm.check_enter(&"nope_world").has_error_code(&"world_unknown")).is_true()
	assert_bool(_wm.check_enter(&"beta_world").has_error_code(&"world_locked")).is_true()
	assert_bool(_wm.can_enter(&"beta_world")).is_false()


func test_entry_scene_and_first_world() -> void:
	assert_str(_wm.get_entry_scene_path(&"alpha_world")).is_equal("mem://modules/alpha_world/scenes/hub.tscn")
	assert_str(_wm.get_entry_scene_path(&"nope")).is_equal("")
	assert_str(String(_wm.get_first_world_id())).is_equal("alpha_world")


func test_entry_failure_marks_unavailable_for_this_run() -> void:
	var issue := ModuleIssue.error(&"REF_ENTRY_SCENE_FAILED", "", "$", "entering world failed: marker_missing",
			{"reason": "marker_missing"})
	_wm.report_entry_failure(&"alpha_world", issue)
	assert_bool(_wm.check_enter(&"alpha_world").has_error_code(&"world_unavailable")).is_true()
	assert_str(String(_wm.get_first_world_id())).is_equal("gamma_world")
	var service: ModuleService = _boot["service"]
	var entry: Dictionary = service.get_report().get_module(&"alpha_world")
	assert_str(String((entry["issues"] as Array)[0]["code"])).is_equal("REF_ENTRY_SCENE_FAILED")
	assert_str(String((entry["issues"] as Array)[0]["phase"])).is_equal("entry")


func test_no_world_open_gives_empty_first_world() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("beta_world", {"unlock_requires": [{"type": "xp_at_least", "xp": 100}]})
	var b: Dictionary = Support.boot([src])
	var wm := WorldManager.new(b["registry"], b["service"], Support.StubSave.new(), _assets, Support.tracked_logger())
	assert_str(String(wm.get_first_world_id())).is_equal("")
