extends GdUnitTestSuite
## 월드맵 `world_map`(WF-03 · Queen D-074 Q-P4-8) **화면 기능 시험(계획 ID 없음 — PHASE4_PLAN 부록 C E-8)** — 카드 상태(열림 · 잠김(남은 조건 안내) ·
## 완료 · 쉬는 중 · 간주) · 등록된 월드만 그림(이름표·3D 섬) · "새 섬이 열렸어!"는 등록된 다음 월드가 있을 때만 · 들어가기·스테이지 목록 흐름 요청 ·
## 이야기 다시 보기 버튼 조건 · presets `map_anchor` 이름 일치(Queen D-076 Q-S10 — 코드 상수 WorldMapModel.MAP_ANCHORS).
## **실물**: 실제 W1 모듈 + 견본 W2(부록 B-2 — W2 해금 = GAME_DESIGN §7.1 `stage_completed adventure_island.s10`)·제품 화면·UIManager·
##   WorldManager(P4-A 카드)·WorldMap3D. **대역**: TestServices 기본(test_menu_p4.gd Rig). 진행은 저장 SaveData를 시험이 직접 채운다.

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")
const W1: StringName = &"adventure_island"
## 지금의 W2(P5-T — 실제 robo_factory가 res://modules에 있으면 그것, 없으면 견본 sample_w2 — TestModuleRoots). Rig가 고른 월드만 싣는다
var W2: StringName = TestModuleRoots.w2_id()

var _rig: Dictionary = {}


func after_test() -> void:
	Rig.close_rig(_rig)
	_rig = {}


func _open(with: Array = ["w1", "w2"], world_map_flow: bool = false) -> WorldMapScreen:
	_rig = Rig.open_rig(self, with)
	var s: AppServices = _rig["services"]
	if world_map_flow:
		Rig.to_world_map(s)
	else:
		Rig.to_main_menu(s)
	return _screen()


func _screen() -> WorldMapScreen:
	return (_rig["ui"] as UIManager).push(&"world_map", {}) as WorldMapScreen


func _s() -> AppServices:
	return _rig["services"]


func _entry(screen: WorldMapScreen, id: StringName) -> WorldMapModel.Entry:
	for e: WorldMapModel.Entry in screen.get_entries():
		if e.world_id == id:
			return e
	return null


func test_map_anchor_names_match_presets() -> void:
	var raw: String = FileAccess.get_file_as_string("res://core/data/presentation/presets.json")
	var r: Result = PresentationPresets.from_dict(JSON.parse_string(raw) as Dictionary)
	assert_bool(r.ok).is_true()
	var data_names: Array = Array((r.value as PresentationPresets).names(&"map_anchor"))
	var code_names: Array = []
	for k: Variant in WorldMapModel.MAP_ANCHORS.keys():
		code_names.append(String(k))
	assert_array(code_names).contains_exactly_in_any_order(data_names)
	# 자리 번호 = presets 파일 순서(island_1 = 왼쪽 첫 자리)
	for i: int in range(data_names.size()):
		assert_int(int(WorldMapModel.MAP_ANCHORS[StringName(data_names[i])])).is_equal(i)


func test_only_registered_worlds_become_islands_with_open_and_locked_cards() -> void:
	var screen: WorldMapScreen = _open()
	assert_array(screen.get_tag_ids()).contains_exactly([W1, W2])   # 등록 월드 2개 — 미등록 자리 표시 없음
	assert_array(screen.get_card_world_ids()).contains_exactly([W1, W2])   # CR-G1(P4-G IT-MR-01) — 보이는 카드 순서
	var w1: WorldMapModel.Entry = _entry(screen, W1)
	var w2: WorldMapModel.Entry = _entry(screen, W2)
	assert_str(String(w1.state)).is_equal("open")
	assert_str(String(w1.anchor)).is_equal("island_1")
	assert_str(String(w2.state)).is_equal("locked")
	assert_str(String(w2.anchor)).is_equal("island_2")
	assert_str(String(screen.get_selected())).is_equal(String(W1))      # 들어갈 수 있는 첫 섬
	assert_bool(screen.get_enter_button().disabled).is_false()
	assert_bool(screen.get_stages_button().visible).is_true()
	# 잠긴 섬: 🔒 표식 + 남은 조건 한 줄(stage_completed s10) + 들어가기 비활성 + 스테이지 목록 없음
	assert_object(screen.get_tag(W2).find_child("Mark", true, false)).is_not_null()
	screen.select_world(W2)
	assert_array(Array(screen.get_status_keys())).contains(["core.unlock.stage_completed"])
	assert_bool(screen.get_enter_button().disabled).is_true()
	assert_bool(screen.get_stages_button().visible).is_false()
	assert_str(String(screen.get_tag(W2).theme_type_variation)).is_equal("SelectedButton")
	# 조건 문장의 이름 인수 = 스테이지 제목 키(언어가 바뀌면 다시 번역 — LocText key_arg)
	var line: Dictionary = WorldMapModel.unlock_line(w2.unmet[0], _s().worlds)
	assert_str(String((line["args"] as Dictionary)["stage"])).is_equal("adventure_island.stage.s10.title")


func test_completed_and_resting_cards() -> void:
	_rig = Rig.open_rig(self)
	var s: AppServices = _rig["services"]
	Rig.to_main_menu(s)
	for i: int in range(1, 13):
		Rig.put_stage(s, "adventure_island.s%02d" % i, 3)
	Rig.put_world(s, "adventure_island", {"unlocked": true, "completed": true, "first_entered_at": 100})
	Rig.put_stage(s, "old_isle.s01", 2)                               # 진행 기록이 있는 미등록 월드 → 쉬는 중(SV-2)
	var screen: WorldMapScreen = _screen()
	assert_array(screen.get_tag_ids()).contains_exactly([W1, W2, &"old_isle"])
	var w1: WorldMapModel.Entry = _entry(screen, W1)
	assert_str(String(w1.state)).is_equal("completed")
	assert_int(w1.stars_earned).is_equal(36)
	assert_int(w1.stages_done).is_equal(12)
	screen.select_world(W1)
	assert_array(Array(screen.get_status_keys())).contains(["core.ui.map.state.completed"])
	assert_bool(screen.get_enter_button().disabled).is_false()           # 완료한 섬도 들어갈 수 있다
	var rest: WorldMapModel.Entry = _entry(screen, &"old_isle")
	assert_str(String(rest.state)).is_equal("resting")
	assert_int(rest.stars_earned).is_equal(2)
	screen.select_world(&"old_isle")
	assert_array(Array(screen.get_status_keys())).contains(["core.module.resting.title", "core.module.resting.body"])
	assert_bool(screen.get_enter_button().disabled).is_true()
	assert_bool(screen.get_stages_button().visible).is_false()
	# W2: s10 완료로 열렸고 아직 안 들어감 → 새 섬(등록된 다음 월드)
	var w2: WorldMapModel.Entry = _entry(screen, W2)
	assert_str(String(w2.state)).is_equal("open")
	assert_bool(w2.is_new).is_true()


## (P5-I2 RB-03) 일부만 깬 진행에서 **그린** 별 글 — 카드(CardStars)·이름표(Stars) = 번 별 / 최대 별. 번 별 ≠ 최대 별이라야
## "번 별 대신 최대 별"(변이 M1)·"이름표 별 −1"(M2) 꼴을 가른다(전에는 모든 시험이 earned = total일 때만 카드 글을 봤다).
## 최대 별 = 3 × 그 월드 manifest `stage_list` 수(등록 데이터에서 셈 — 화면 모델 값이 아님).
func test_partial_progress_draws_earned_over_total_on_card_and_tag() -> void:
	_rig = Rig.open_rig(self)
	var s: AppServices = _rig["services"]
	Rig.to_main_menu(s)
	Rig.put_stage(s, "adventure_island.s01", 3)
	Rig.put_stage(s, "adventure_island.s02", 1)
	var screen: WorldMapScreen = _screen()
	var total1: int = 3 * s.worlds.get_world(W1).manifest.stage_list.size()
	var total2: int = 3 * s.worlds.get_world(W2).manifest.stage_list.size()
	assert_int(total1).is_greater(4)
	screen.select_world(W1)
	var card: Label = screen.find_child("CardStars", true, false) as Label
	assert_object(card).is_not_null()
	assert_str(card.text).is_equal("4/%d" % total1)
	var tag1: Label = screen.get_tag(W1).find_child("Stars", true, false) as Label
	assert_str(tag1.text).is_equal("4/%d" % total1)
	var tag2: Label = screen.get_tag(W2).find_child("Stars", true, false) as Label
	assert_str(tag2.text).is_equal("0/%d" % total2)
	# 다른 섬을 고르면 카드 글도 그 섬 값으로(잠긴 섬 0 / 최대)
	screen.select_world(W2)
	assert_str(card.text).is_equal("0/%d" % total2)
	screen.select_world(W1)
	assert_str(card.text).is_equal("4/%d" % total1)


func test_new_island_banner_only_when_the_next_world_is_registered() -> void:
	_rig = Rig.open_rig(self)
	var s: AppServices = _rig["services"]
	Rig.to_main_menu(s)
	for i: int in range(1, 11):
		Rig.put_stage(s, "adventure_island.s%02d" % i, 1)
	Rig.put_world(s, "adventure_island", {"unlocked": true, "first_entered_at": 100})
	var screen: WorldMapScreen = _screen()
	assert_str(String(screen.get_selected())).is_equal(String(W2))         # 새 섬을 먼저 고른다
	assert_array(Array(screen.get_status_keys())).contains(["core.ui.banner.new_island"])
	Rig.close_rig(_rig)
	# 다음 월드가 등록되지 않았으면(W1만) 새 섬 안내는 어디에도 없다(Q-P4-8)
	_rig = Rig.open_rig(self, ["w1"])
	s = _rig["services"]
	Rig.to_main_menu(s)
	for i: int in range(1, 11):
		Rig.put_stage(s, "adventure_island.s%02d" % i, 1)
	Rig.put_world(s, "adventure_island", {"unlocked": true, "first_entered_at": 100})
	screen = _screen()
	assert_array(screen.get_tag_ids()).contains_exactly([W1])
	for e: WorldMapModel.Entry in screen.get_entries():
		assert_bool(e.is_new).is_false()
	assert_array(Array(screen.get_status_keys())).not_contains(["core.ui.banner.new_island"])


func test_assumed_unlock_opens_the_island_when_the_target_module_is_missing() -> void:
	var screen: WorldMapScreen = _open(["w2"])                            # W1 없음 → W2 조건(adventure_island.s10) 충족 간주(U-DM-09)
	assert_array(screen.get_tag_ids()).contains_exactly([W2])
	var w2: WorldMapModel.Entry = _entry(screen, W2)
	assert_str(String(w2.state)).is_equal("open")
	assert_bool(w2.assumed).is_true()
	assert_bool(screen.get_enter_button().disabled).is_false()            # 아이에게는 열린 섬과 같다
	assert_object(screen.get_tag(W2).find_child("Mark", true, false)).is_null()


func test_enter_and_stage_list_and_back_requests() -> void:
	var screen: WorldMapScreen = _open(["w1", "w2"], true)
	var s: AppServices = _s()
	var ui: UIManager = _rig["ui"]
	assert_int(s.game.get_state()).is_equal(GameState.Flow.WORLD_MAP)
	screen.get_stages_button().pressed.emit()
	assert_str(String(ui.top_screen_id())).is_equal("stage_select")
	assert_str(String((ui.get_top_screen() as StageSelectScreen).get_world_id())).is_equal(String(W1))
	ui.pop()
	screen.get_enter_button().pressed.emit()                             # T6 enter_world
	var r: Route = s.game.get_pending_route()
	assert_object(r).is_not_null()
	assert_int(r.kind).is_equal(Route.Kind.HUB)
	assert_str(String(r.world_id)).is_equal(String(W1))
	Rig.finish_route(s)
	# 잠긴 섬은 들어가기를 눌러도 요청하지 않는다
	Rig.close_rig(_rig)
	screen = _open(["w1", "w2"], true)
	s = _s()
	screen.select_world(W2)
	screen.press_enter()
	assert_object(s.game.get_pending_route()).is_null()
	# ← = 월드맵 흐름이면 메인 메뉴(T12)
	assert_bool(screen.handle_back()).is_true()
	assert_int(s.game.get_pending_route().kind).is_equal(Route.Kind.MAIN_MENU)


func test_replay_story_button_needs_entry_intro_and_flow_request() -> void:
	_rig = Rig.open_rig(self)
	var s: AppServices = _rig["services"]
	Rig.to_main_menu(s)
	Rig.put_world(s, "adventure_island", {"unlocked": true, "first_entered_at": 100})
	var screen: WorldMapScreen = _screen()
	var w1: WorldMapModel.Entry = _entry(screen, W1)
	screen.select_world(W1)
	var want: bool = w1.entered and w1.has_intro and s.game.has_method(WorldMapScreen.REPLAY_METHOD)
	assert_bool(screen.get_replay_button().visible).override_failure_message("replay visible=%s entered=%s intro=%s api=%s" % [
			screen.get_replay_button().visible, w1.entered, w1.has_intro, s.game.has_method(WorldMapScreen.REPLAY_METHOD)]).is_equal(want)
	screen.select_world(W2)                                               # 들어가 본 적 없는 섬 → 없음
	assert_bool(screen.get_replay_button().visible).is_false()


func test_3d_map_draws_registered_islands_and_follows_selection() -> void:
	var screen: WorldMapScreen = _open()
	var map := (load("res://presentation/menus/world_map/world_map_3d.tscn") as PackedScene).instantiate() as WorldMap3D
	map.setup(_s(), {})
	add_child(map)
	(_rig["nodes"] as Array).append(map)
	assert_array(map.get_island_ids()).contains_exactly_in_any_order([W1, W2])
	assert_object(map.get_island(W2).find_child("Clouds", true, false)).is_not_null()   # 잠김 = 구름 덮개
	assert_object(map.get_island(W1).find_child("Clouds", true, false)).is_null()
	await Rig.frames(self, 3)                                             # 화면이 그룹으로 3D를 찾아 잇는다(call_deferred)
	assert_object(screen.get_map()).is_same(map)
	assert_array(map.get_visible_ids()).contains_exactly([W1, W2])
	screen.select_world(W2)
	assert_str(String(map.get_selected())).is_equal(String(W2))
	map.island_pressed.emit(W1)                                           # 섬 클릭 = 선택
	assert_str(String(screen.get_selected())).is_equal(String(W1))
	# 보이는 섬은 왼쪽부터 같은 간격(화면 이름표 줄과 같은 칸)
	assert_float(map.get_island(W1).position.x).is_less(map.get_island(W2).position.x)
	assert_float(map.get_island(W1).position.x + map.get_island(W2).position.x).is_equal_approx(0.0, 0.01)


## T18 대체 경로(P4-G — GameManager: 허브 진입 실패 → 월드맵 args {notice_key, world_id}): 그 섬을 골라 두고 안내 토스트 한 번
func test_entry_failure_fallback_args_select_island_and_toast() -> void:
	_rig = Rig.open_rig(self)
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	Rig.to_main_menu(s)
	var screen := ui.push(&"world_map", {"notice_key": "core.module.resting.title", "world_id": String(W2)}) as WorldMapScreen
	assert_str(String(screen.get_selected())).is_equal(String(W2))
	assert_array(Array(ui.get_toast_keys())).contains(["core.module.resting.title"])


## (P4-I2 N-I2-08) **실제 마우스 누름**(Viewport.push_input — 누름이 포커스를 먼저 옮긴다): 안 골라진 이름표를 한 번 누르면 **고르기만**(WF-03 "클릭 =
## 선택" — 카드·「스테이지 목록」을 볼 수 있다), 골라진 이름표를 다시 누르면 들어가기. 고치기 전에는 포커스가 먼저 골라 버려 한 번에 들어갔다
## (AUTO-P4-01 w1_full이 찾음). pressed만 오는 길(키보드 Enter와 같은 꼴)은 그대로 들어가기.
func test_mouse_click_on_an_unselected_tag_selects_without_entering() -> void:
	var screen: WorldMapScreen = _open(["w1", "w2"], true)
	var s: AppServices = _s()
	for i: int in range(4):
		await get_tree().process_frame
	screen.select_world(W2)
	assert_str(String(screen.get_selected())).is_equal(String(W2))
	await _click(screen.get_tag(W1))
	assert_str(String(screen.get_selected())).is_equal(String(W1))
	assert_object(s.game.get_pending_route()).override_failure_message("one click on an unselected tag entered the island").is_null()
	await _click(screen.get_tag(W1))
	var r: Route = s.game.get_pending_route()
	assert_object(r).is_not_null()
	assert_int(r.kind).is_equal(Route.Kind.HUB)
	assert_str(String(r.world_id)).is_equal(String(W1))


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_transform_with_canvas() * (c.size * 0.5)
	var mv := InputEventMouseMotion.new()
	mv.position = at
	mv.global_position = at
	get_viewport().push_input(mv, true)
	await get_tree().process_frame
	for down: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await get_tree().process_frame
		await get_tree().process_frame
