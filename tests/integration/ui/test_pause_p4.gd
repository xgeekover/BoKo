extends GdUnitTestSuite
## 일시정지 P4 원형(WF-10) **화면 기능 시험(계획 ID 없음 — PHASE4_PLAN 부록 C E-8)**: (퍼즐) 「👪 어른과 함께」 상자 = 배우는 것(스테이지 첫 학습
## 목표 설명) · 물어볼 질문(힌트 1단계 — GAME_DESIGN §7.10) / (허브) 「🏠 출발점으로」 = 콘텐츠 respawn() — 흐름 HUB이고 UIManager 콘텐츠 알림
## (set_content_provider — SceneManager가 건다, P4-G CR-U2)에 respawn이 있을 때만 / 떠나는 항목은 목적지가 있을 때만(D-061 — 기존 규칙 그대로).
## **실물**: 실제 W1 모듈 s01(learning.objectives · hints) + 제품 일시정지 메뉴·UIManager·GameManager·StageManager(세션).
## **대역**: TestServices 기본(test_menu_p4.gd Rig) · 허브 콘텐츠 = 이 파일 안 FakeHubContent(respawn 횟수만 센다 — class_name 없음).

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")


class FakeHubContent:
	extends Node
	var respawns: int = 0

	func respawn() -> void:
		respawns += 1


var _rig: Dictionary = {}


func after_test() -> void:
	var s: AppServices = _rig.get("services", null) as AppServices
	if s != null and s.stage_manager != null:
		s.stage_manager.close_stage()
	Rig.close_rig(_rig)
	_rig = {}


func test_parent_box_in_puzzle_shows_objective_and_first_hint() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	Rig.to_world_map(s)
	assert_bool(s.game.enter_stage(&"adventure_island.s01").ok).is_true()
	Rig.finish_route(s)
	assert_int(s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	var menu: Control = ui.open_modal(&"pause", {})
	var box: PanelContainer = menu.call(&"get_parent_box")
	assert_object(box).is_not_null()
	var learn: LocText = box.find_child("Learn", true, false) as LocText
	var ask: LocText = box.find_child("Ask", true, false) as LocText
	assert_str(learn.get_key()).is_equal("core.parent.pause.learn")
	assert_str(String(learn.get_args()["what"])).is_equal("adventure_island.obj.obj_move.desc")   # s01 첫 목표의 설명 키
	assert_str(ask.get_key()).is_equal("core.parent.pause.ask")
	assert_str(String(ask.get_args()["question"])).is_equal("adventure_island.stage.s01.hint.1")   # 힌트 1단계(새 필드 없음)
	assert_bool(learn.text.contains("{what}")).is_false()                     # 이름 인수가 번역돼 들어갔다
	assert_object(menu.find_child("Respawn", true, false)).is_null()           # 퍼즐에는 출발점으로가 없다
	# CR-G1: 떠나는 단추 노드 이름 유지(P4-G 시험이 이 이름으로 찾는다) — 섬으로 = HUB·WORLD_MAP 목적지가 둘 다 있을 때만(D-061)
	assert_object(menu.find_child("ToMain", true, false)).is_not_null()
	var has_hub: bool = SceneManager.has_destination(Route.Kind.HUB) and SceneManager.has_destination(Route.Kind.WORLD_MAP)
	assert_bool(menu.find_child("ToHub", true, false) != null).is_equal(has_hub)


func test_respawn_only_in_hub_when_the_content_can_respawn() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var s: AppServices = _rig["services"]
	var ui: UIManager = _rig["ui"]
	Rig.to_world_map(s)
	assert_bool(s.game.enter_world(&"adventure_island").ok).is_true()
	Rig.finish_route(s)
	assert_int(s.game.get_state()).is_equal(GameState.Flow.HUB)
	# 콘텐츠 알림이 없으면(경로 연결 전) 항목 없음
	var menu: Control = ui.open_modal(&"pause", {})
	assert_object(menu.find_child("Respawn", true, false)).is_null()
	assert_object(menu.call(&"get_parent_box")).is_null()                      # 허브에는 어른과 함께 상자가 없다
	assert_bool(menu.find_child("WorldMap", true, false) != null).is_equal(SceneManager.has_destination(Route.Kind.WORLD_MAP))   # CR-G1 이름
	ui.close_modal(&"pause")
	var hub := FakeHubContent.new()
	add_child(hub)
	(_rig["nodes"] as Array).append(hub)
	ui.set_content_provider(func() -> Node: return hub)
	assert_bool(s.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()   # UIManager가 overlay_changed로 메뉴를 연다
	menu = ui.get_top_screen()
	assert_str(String(ui.top_screen_id())).is_equal("pause")
	var respawn: Button = menu.find_child("Respawn", true, false) as Button
	assert_object(respawn).is_not_null()
	assert_int(respawn.get_index()).is_equal((menu.find_child("Resume", true, false) as Button).get_index() + 1)   # 계속하기 바로 아래(WF-10)
	respawn.pressed.emit()
	assert_int(hub.respawns).is_equal(1)
	assert_bool(s.game.has_overlay(GameState.Overlay.PAUSED)).is_false()      # 닫고 트리 재개(T14)
	ui.set_content_provider(Callable())
