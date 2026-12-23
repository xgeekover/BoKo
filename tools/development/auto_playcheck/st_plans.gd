extends RefCounted
## [자동 대리 점검 — 스튜디오 대본. class_name 없음, preload로 쓴다] (STUDIO.md 완료 기준 S-1 · S-3 · S-5) 진짜 게임을 **두 번 켜서** 걷는다(런처 run_studio_walk.sh가 같은
## 저장 폴더로 차례대로 띄운다):
##   st_make  = 첫 섬에 들렀다가 월드맵 「스튜디오」 → 새로 만들기 → 물길 끌어 칠하기 · 다리 · 보석 · 스위치 → (잇지 않아 풀 수 없음을 말하는가) → 잇기 → 목표 · 블록 →
##              풀어 보기 → 블록 조립 → 성공 → 이름 고르기 → 완성 → 목록 → 고치기에서 한 칸 잘못 누르고 되돌려도 완성 그대로인가 → 월드맵 → 메인 메뉴
##   st_again = 다시 켠 게임: 목록에 그대로 있는가 → 해 보기 → 하던 블록 없이 처음부터 풀기 → 결과 카드 → 복사 → 지우기 → 되돌리기 → 섬 진행이 st_make 앞과 같은가 →
##              메인 메뉴 「이어하기」가 섬으로 가는가
## 입력은 모두 마우스(블록 = 팔레트 누르기). 걸음 종류 st_* = st_steps.gd. **사람 확인을 대신하지 않는다**(재미 · 읽힘은 사람 몫).

const P4Worlds = preload("res://tools/development/auto_playcheck/p4_worlds.gd")
const PLANS: PackedStringArray = ["st_make", "st_again"]
## 6×5 새 판(출발 (0,4) 동쪽 · 깃발 (5,0)): 둘째 줄을 물로 막고 (4,2)에 다리, 스위치 (4,4), 길 위 (2,4)에 보석
const WATER_FROM: Array = [0, 2]
const WATER_TO: Array = [5, 2]
const BRIDGE: Array = [4, 2]
const SWITCH: Array = [4, 4]
const GEM: Array = [2, 4]
const STRAY: Array = [3, 4]
const WAY: Array = [["move_forward", 2], ["interact"], ["move_forward", 2], ["interact"], ["turn_left"], ["move_forward", 4], ["turn_right"], ["move_forward", 1]]
const LOOK: String = "Look_rainbow"
const PLACE: String = "Place_treasure_path"


static func owns(plan_name: String) -> bool:
	return PLANS.has(plan_name)


static func plan(plan_name: String) -> Array:
	return _make() if plan_name == "st_make" else _again()


static func _make() -> Array:
	var ws: Array[Dictionary] = P4Worlds.worlds()
	if ws.is_empty():
		return []
	var s: Array = [
		{"id": "sm_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0},
		_click("sm_map", "WorldMap", {"screen": "world_map"}, 40.0),
	]
	s.append_array(P4Worlds._select_tag("sm_isle", String(ws[0]["id"])))          # 섬에 들러 '마지막 장소'를 만든다(S-5 「이어하기」)
	s.append_array([
		_click("sm_hub", "Buttons/Enter", {"screen": "explore_hud"}, 60.0),
		_click("sm_hub_map", "TopRight/WorldMap", {"screen": "world_map"}, 40.0),
		{"id": "sm_before", "do": "st_mark"},
		_click("sm_studio", "TopBar/Studio", {"screen": "studio", "visible": "NewCard"}, 30.0),
		{"id": "sm_ux_empty", "do": "ux", "name": "st_list_empty"},
		_click("sm_new", "NewCard", {"screen": "studio_editor", "visible": "Canvas"}, 20.0),
		{"id": "sm_ux_board", "do": "ux", "name": "st_board_new"},
		_click("sm_water", "Piece_water", {}),
		{"id": "sm_river", "do": "st_drag", "from": WATER_FROM, "to": WATER_TO, "want": {"tile": [WATER_FROM, "water"], "tile2": [WATER_TO, "water"]}},
		{"id": "sm_told_no_way", "do": "wait", "expect": {"text": {"under": "Status", "key": "core.studio.problem.no_way"}}, "timeout_s": 20.0},     # S-3: 까닭은 한 번만 말한다
		_click("sm_tab_machines", "Tab_machines", {"visible": "Piece_bridge"}),
		_click("sm_bridge", "Piece_bridge", {}),
		{"id": "sm_put_bridge", "do": "st_cell", "cell": BRIDGE, "want": {"entity": [BRIDGE, "bridge"]}},
		{"id": "sm_told_no_link", "do": "wait", "expect": {"text": {"under": "Status", "key": "core.studio.problem.no_link"}}, "timeout_s": 20.0},
		{"id": "sm_shot_dead", "do": "shot", "name": "st_01_not_linked"},
		_click("sm_switch", "Piece_switch", {}),
		{"id": "sm_put_switch", "do": "st_cell", "cell": SWITCH, "want": {"entity": [SWITCH, "switch"]}},
		_click("sm_tab_items", "Tab_items", {"visible": "Piece_gem"}),
		_click("sm_gem", "Piece_gem", {}),
		{"id": "sm_put_gem", "do": "st_cell", "cell": GEM, "want": {"entity": [GEM, "gem"]}},
		_click("sm_gem_down", "Piece_gem", {}),                                       # 도구 내려놓기 → 물건을 누르면 카드
		{"id": "sm_pick_switch", "do": "st_cell", "cell": SWITCH, "expect": {"visible": "Buttons/Act"}},
		{"id": "sm_shot_card", "do": "shot", "name": "st_02_switch_card"},
		{"id": "sm_link_bridge", "do": "st_cell", "cell": BRIDGE, "want": {"link": [SWITCH, BRIDGE]}},
		{"id": "sm_shot_linked", "do": "shot", "name": "st_03_linked"},
		{"id": "sm_rest1", "do": "st_rest", "seconds": 0.8},
		_click("sm_next", "Primary", {"visible": "GoalsPage"}),
		{"id": "sm_rest2", "do": "st_rest", "seconds": 0.8},
		{"id": "sm_ux_goals", "do": "ux", "name": "st_goals"},
		_click("sm_try", "Primary", {"screen": "coding_editor", "visible": "ControlBar/Run"}, 40.0),
		{"id": "sm_ux_puzzle", "do": "ux", "name": "st_puzzle"},
	])
	s.append_array(_blocks("sm"))
	s.append_array([
		_click("sm_run", "ControlBar/Run", {"screen": "studio_name", "visible": "Finish"}, 90.0),
		{"id": "sm_rest3", "do": "st_rest", "seconds": 1.6},
		{"id": "sm_ux_name", "do": "ux", "name": "st_name_card"},
		_click("sm_look", LOOK, {}),
		_click("sm_place", PLACE, {}),
		{"id": "sm_shot_name", "do": "shot", "name": "st_04_named"},
		_click("sm_finish", "Finish", {"screen": "studio", "visible": "Play"}, 30.0),
		{"id": "sm_finished", "do": "st_check", "want": {"count": 1, "ready": 1, "stars": 3, "shown_title": true}},
		{"id": "sm_ux_list", "do": "ux", "name": "st_list_one"},
		# 완성한 것을 고치기로 열어(처음 도구 = 벽) 길 위를 한 번 누름 → 별이 사라짐 → 되돌리기 → 그대로
		_click("sm_edit", "Edit", {"screen": "studio_editor", "visible": "Canvas"}, 20.0),
		_click("sm_tab_ground", "Tab_land", {"visible": "Piece_wall"}),
		{"id": "sm_stray", "do": "st_cell", "cell": STRAY, "want": {"tile": [STRAY, "wall"], "solved": false}},
		{"id": "sm_rest4", "do": "st_rest", "seconds": 1.6},
		_click("sm_undo", "Undo", {}),
		{"id": "sm_back_again", "do": "st_check", "want": {"tile": [STRAY, "ground"], "solved": true, "stars": 3}},
		{"id": "sm_shot_undo", "do": "shot", "name": "st_05_restored"},
		_click("sm_leave", "Back", {"screen": "studio", "visible": "Play"}, 20.0),
		{"id": "sm_still_ready", "do": "st_check", "want": {"count": 1, "ready": 1, "stars": 3, "shown_title": true}},
		_click("sm_to_map", "TopBar/Back", {"screen": "world_map"}, 30.0),
		{"id": "sm_same_progress", "do": "st_same"},
		{"id": "sm_rest5", "do": "st_rest", "seconds": 1.6},
	])
	return s


static func _again() -> Array:
	var s: Array = [
		{"id": "sa_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0},
		_click("sa_map", "WorldMap", {"screen": "world_map"}, 40.0),
		_click("sa_studio", "TopBar/Studio", {"screen": "studio", "visible": "Play"}, 30.0),
		{"id": "sa_kept", "do": "st_check", "want": {"count": 1, "ready": 1, "stars": 3, "shown_title": true}},
		{"id": "sa_shot_list", "do": "shot", "name": "st_06_after_restart"},
		_click("sa_play", "Play", {"screen": "coding_editor", "visible": "ControlBar/Run"}, 40.0),
		{"id": "sa_clear", "do": "st_clear"},
	]
	s.append_array(_blocks("sa"))
	s.append_array([
		_click("sa_run", "ControlBar/Run", {"screen": "studio_result", "visible": "ToStudio"}, 90.0),
		{"id": "sa_rest1", "do": "st_rest", "seconds": 1.6},
		{"id": "sa_ux_result", "do": "ux", "name": "st_result"},
		_click("sa_to_studio", "ToStudio", {"screen": "studio", "visible": "Copy"}, 30.0),
		_click("sa_copy", "Copy", {}),
		{"id": "sa_copied", "do": "st_check", "want": {"count": 2, "ready": 2}},
		_click("sa_delete", "Delete", {"screen": "confirm"}),
		{"id": "sa_shot_delete", "do": "shot", "name": "st_07_delete"},
		_click("sa_delete_yes", "Confirm", {"screen": "studio"}),
		{"id": "sa_deleted", "do": "st_check", "want": {"count": 1}},
		_click("sa_undo", "Action", {}),
		{"id": "sa_undone", "do": "st_check", "want": {"count": 2, "ready": 2}},
		{"id": "sa_ux_two", "do": "ux", "name": "st_list_two"},
		_click("sa_to_map", "TopBar/Back", {"screen": "world_map"}, 30.0),
		{"id": "sa_same_progress", "do": "st_same"},
		_click("sa_to_menu", "TopBar/Back", {"screen": "main_menu", "visible": "Continue"}, 30.0),
		_click("sa_continue", "Continue", {"screen": "explore_hud"}, 60.0),           # 스튜디오에서 놀아도 「이어하기」는 섬으로
		{"id": "sa_rest2", "do": "st_rest", "seconds": 1.0},
	])
	return s


static func _click(id: String, target: String, expect: Dictionary, timeout: float = 10.0) -> Dictionary:
	return {"id": id, "do": "click", "target": target, "expect": expect, "timeout_s": timeout}


## 블록 조립(팔레트 누르기 · 숫자 말풍선) — p4_worlds의 해답 → 손 걸음을 그대로 쓴다
static func _blocks(p: String) -> Array:
	var b := P4Worlds.Builder.new()
	b.p = p
	b.defs = P4Worlds.block_defs()
	var prev: Dictionary = {}
	for i: int in range(WAY.size()):
		var row: Array = WAY[i]
		var node: Dictionary = {"block_id": row[0], "params": {"steps": row[1]} if row.size() > 1 else {}}
		b.statement("main", P4Worlds.ROOT_SPEC["main"], i, node, "main", prev)
		prev = node
	b.flush()
	return b.steps if b.problems.is_empty() else []
