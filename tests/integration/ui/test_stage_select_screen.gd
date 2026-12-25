extends GdUnitTestSuite
## 스테이지 선택 `stage_select`(WF-05) **화면 기능 시험(계획 ID 없음 — PHASE4_PLAN 부록 C E-8)**: 잠김(StageManager 잠금 = UnlockEvaluator) ·
## 별(최고 기록) · 표식(🎓 튜토리얼 · 👑 도전 · 🔒 · 새로) · 진입 = StageManager 잠금 **그리고** WorldManager.check_enter(Q-P4-2 — 이번 실행
## unavailable이면 막힘) · 열린 타일 = 미션 패널 모달(mission_panel) · 잠긴 타일 = 모달 없음 + 남은 조건 안내 · 미션 묶음·상태 배지.
## **실물**: 실제 W1 모듈(stage_list 12 · 미션 5) + 제품 화면·UIManager·StageManager·MissionService·WorldManager·ModuleService.
## **대역**: TestServices 기본(test_menu_p4.gd Rig). 진행은 저장 SaveData를 시험이 직접 채운다.

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")
const W1: StringName = &"adventure_island"

var _rig: Dictionary = {}


func after_test() -> void:
	Rig.close_rig(_rig)
	_rig = {}


func _open(args: Dictionary = {"world_id": W1}) -> StageSelectScreen:
	var ui: UIManager = _rig["ui"]
	if ui.get_stack_ids().is_empty():
		ui.replace(&"world_map", {})                                         # 월드맵 📋에서 push한 것처럼
	return ui.push(&"stage_select", args) as StageSelectScreen


func _sid(n: int) -> StringName:
	return StringName("adventure_island.s%02d" % n)


func test_locks_stars_and_marks_follow_progress() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var s: AppServices = _rig["services"]
	Rig.to_world_map(s)
	Rig.put_stage(s, "adventure_island.s01", 3)
	Rig.put_stage(s, "adventure_island.s02", 1)
	var screen: StageSelectScreen = _open()
	assert_int(screen.get_tile_ids().size()).is_equal(12)                     # manifest.stage_list 순서
	assert_int(screen.get_tile_stars(_sid(1))).is_equal(3)
	assert_int(screen.get_tile_stars(_sid(2))).is_equal(1)
	assert_array(Array(screen.get_tile_marks(_sid(1)))).contains(["cap"])     # s01 = 튜토리얼
	assert_bool(screen.is_enterable(_sid(3))).is_true()                       # 바로 앞(s02) 완료 → 열림
	assert_array(Array(screen.get_tile_marks(_sid(3)))).contains(["new"])     # 처음 하는 열린 타일
	assert_bool(screen.is_enterable(_sid(4))).is_false()                      # s03 미완료 → 잠김
	assert_array(Array(screen.get_tile_marks(_sid(4)))).contains(["lock"])
	assert_array(Array(screen.get_tile_marks(_sid(12)))).contains(["lock"])   # 도전도 잠겨 있으면 🔒 먼저
	# 미션 묶음 5개(미션 제목 + 상태 배지)
	var groups: Array[Node] = screen.find_children("Mission_*", "PanelContainer", true, false)
	assert_int(groups.size()).is_equal(5)
	assert_object(groups[0].find_child("MissionState", true, false)).is_not_null()


func test_challenge_tile_has_crown_when_open() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var s: AppServices = _rig["services"]
	Rig.to_world_map(s)
	for i: int in range(1, 12):
		Rig.put_stage(s, "adventure_island.s%02d" % i, 2)
	var screen: StageSelectScreen = _open()
	assert_bool(screen.is_enterable(_sid(12))).is_true()
	assert_array(Array(screen.get_tile_marks(_sid(12)))).contains(["crown"])
	assert_object(screen.get_tile(_sid(12)).find_child("Challenge", true, false)).is_not_null()   # 「도전」 글(색만으로 구분하지 않음)


func test_open_tile_opens_mission_panel_and_locked_tile_explains() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	Rig.to_world_map(s)
	var screen: StageSelectScreen = _open()
	# 잠긴 타일: 모달 없음 + 남은 조건(바로 앞 스테이지) 안내
	screen.press_tile(_sid(2))
	assert_str(String(ui.top_screen_id())).is_equal("stage_select")
	assert_str(screen.get_hint_key()).is_equal("core.unlock.stage_completed")
	# 열린 타일: 미션 패널 모달(「시작!」 = 미션 패널 → GameManager.enter_stage — P4-R)
	screen.press_tile(_sid(1))
	assert_str(String(ui.top_screen_id())).is_equal("mission_panel")
	assert_object(s.game.get_pending_route()).is_null()                       # 화면은 흐름을 직접 바꾸지 않는다
	ui.close_modal(&"mission_panel")
	# ← = pop(push 화면)
	assert_bool(screen.handle_back()).is_false()
	assert_bool(ui.back()).is_true()
	assert_str(String(ui.top_screen_id())).is_equal("world_map")


func test_runtime_unavailable_world_blocks_every_tile() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	Rig.to_world_map(s)
	s.modules.mark_unavailable(W1, ModuleIssue.error(&"REF_ENTRY_SCENE_FAILED", "", "$", "test: entry failed", {"reason": "test"}))
	var screen: StageSelectScreen = _open()
	assert_bool(s.stage_manager.check_open(_sid(1)).ok).is_true()             # StageManager만 보면 열림(Q-P4-2 — 레지스트리에 있음)
	assert_bool(screen.is_enterable(_sid(1))).is_false()                      # 화면은 WorldManager.check_enter도 본다
	assert_str(screen.get_hint_key()).is_equal("core.module.resting.title")
	screen.press_tile(_sid(1))
	assert_str(String(ui.top_screen_id())).is_equal("stage_select")


func test_without_world_id_falls_back_to_the_first_world() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_main_menu(_rig["services"])
	var screen: StageSelectScreen = _open({})
	assert_str(String(screen.get_world_id())).is_equal(String(W1))
	assert_int(screen.get_tile_ids().size()).is_equal(12)


## @test-id BUG-0071
## (P6-F1) 끝낸 미션의 타일(m01 s01 — 같은 NPC 루미의 지금 제안은 m02) = 그 미션의 다시 하기 제안: 패널 미션 = m01 · 상태 completed ·
## 「시작!」 = 그 스테이지로(전환 요청 s01) · **m02를 수락하지 않음**(미션 상태 · 저장 그대로). NPC 지금 제안과 같은 미션의 타일(m02 s03)은 예전 그대로.
## 변이: 타일이 NPC의 지금 제안을 넘김(옛 동작) → 패널 미션 m02 · 「시작!」이 m02 수락
func test_finished_mission_tile_offers_a_replay_without_accepting_the_next_mission() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	Rig.to_world_map(s)
	var m01: StringName = &"adventure_island.m01"
	var m02: StringName = &"adventure_island.m02"
	assert_bool(s.missions.accept(m01).ok).is_true()
	for n: int in [1, 2]:
		Rig.put_stage(s, String(_sid(n)), 3)
		s.missions.on_stage_completed(_sid(n))
	assert_str(String(s.missions.mission_state(m01))).is_equal("completed")
	assert_str(String(s.missions.get_offer(&"adventure_island.npc_lumi").mission.mission_id)).is_equal(String(m02))   # 루미는 다음 미션으로
	var screen: StageSelectScreen = _open()
	# 같은 미션(NPC 지금 제안 = m02) — s03
	screen.press_tile(_sid(3))
	var same: MissionPanel = ui.get_top_screen() as MissionPanel
	assert_object(same).is_not_null()
	assert_str(String(same.get_shown()["mission_id"])).is_equal(String(m02))
	assert_str(String(same.get_shown()["state"])).is_equal("available")
	ui.close_modal(&"mission_panel")
	# 끝낸 미션 — s01
	screen.press_tile(_sid(1))
	var panel: MissionPanel = ui.get_top_screen() as MissionPanel
	assert_object(panel).is_not_null()
	var shown: Dictionary = panel.get_shown()
	assert_str(String(shown["mission_id"])).is_equal(String(m01))
	assert_str(String(shown["state"])).is_equal("completed")
	assert_str(String(shown["stage_id"])).is_equal(String(_sid(1)))
	assert_bool(bool(shown["start_enabled"])).is_true()
	var accepted_before: Dictionary = s.save.get_data().missions.duplicate(true)
	(panel.find_child("Start", true, false) as Button).pressed.emit()
	var route: Route = s.game.get_pending_route()
	assert_object(route).override_failure_message("Start did not ask for the stage").is_not_null()
	assert_str(String(route.stage_id)).is_equal(String(_sid(1)))
	assert_str(String(s.missions.mission_state(m02))).override_failure_message("replaying m01 accepted m02").is_equal("available")
	assert_dict(s.save.get_data().missions).is_equal(accepted_before)
	await Rig.finish_route(s)


## 한 미션에 스테이지가 많아도(모듈 규칙에 상한이 없다) 타일이 화면 밖으로 나가지 않는다 — 여러 줄로 나눈다
func test_long_mission_wraps_into_several_rows() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_world_map(_rig["services"])
	var screen: StageSelectScreen = _open()
	var cards: Array = []
	for i: int in range(14):
		var c := StageCard.new()
		c.stage_id = StringName("demo.s%02d" % (i + 1))
		cards.append(c)
	var panel: PanelContainer = screen.call(&"_mission_group", &"", cards, null)
	auto_free(panel)
	var rows: Array[int] = []
	for n: Node in panel.find_children("*", "HBoxContainer", true, false):
		if n is StageSelectScreen.BridgeRow:
			rows.append(n.get_child_count())
	assert_array(rows).is_equal([6, 6, 2])
	assert_int(int(panel.get_meta(&"tiles"))).is_equal(StageSelectScreen.GROUP_ROW_MAX)


## 칸이 남는 줄도 모두 왼쪽에서 시작한다(전에는 짝수째 줄이 오른쪽에 붙어 어긋나 보였다) · 타일 이름은 테두리에서 떨어진다
func test_every_row_starts_at_the_left_and_names_keep_off_the_edge() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_world_map(_rig["services"])
	var screen: StageSelectScreen = _open()
	for i: int in range(2):
		var one: Array[PanelContainer] = [PanelContainer.new()]
		screen.call(&"_add_line", one, 3)                                     # 세 칸이 남는 줄 둘(홀 · 짝)
	for i: int in range(3):
		await get_tree().process_frame
	var groups: Control = screen.get(&"_groups") as Control
	for row: Node in groups.get_children():
		assert_float((row.get_child(0) as Control).position.x).override_failure_message("%s does not start at the left" % row.name).is_equal(0.0)
		assert_bool(row.get_child(0) is PanelContainer).override_failure_message("%s starts with an empty gap" % row.name).is_true()
	for id: StringName in screen.get_tile_ids():
		var tile: Control = groups.find_child("Tile_" + String(id).get_slice(".", 1), true, false) as Control
		var title: Control = tile.find_child("Title", true, false) as Control
		assert_float(title.global_position.x - tile.global_position.x).is_greater_equal(8.0)
		assert_float(tile.get_global_rect().end.x - title.get_global_rect().end.x).is_greater_equal(8.0)
