extends RefCounted
## [자동 대리 점검 P6 대본 — class_name 없음, preload로 쓴다] (P6-I0 — PHASE6_STEP15_BRIEF §3 19) 단계 1b 새 화면·연결을 **실제 셸**로 한 바퀴:
##   p6_tour = 빈 저장 → W1 처음부터 끝까지(p4_worlds w1 대본 그대로 — 업적 알림 · 레벨 업 · 바람방울 HUD가 끼어도 끝까지 가는가) → 아래 「둘러보기」
##   p6_menu = W1을 모두 끝낸 저장(--save=worlds_done:1)에서 바로 「둘러보기」(개발 반복용 — 같은 걸음)
##   p6_kbd  = W1을 끝낸 저장에서 **키보드만**(Tab으로 닿아 Enter · Esc · 꾹 = Space 누른 채 · 섬 이름표 = ←/→): 👪 · 📖 · 👕 입구와 화면 오가기
## 둘러보기(마우스): 진행 확인(업적 ≥ 1 · 레벨 ≥ 2) → 월드맵 ⚙ 설정 → 보기 편하게 「읽어 주기」 켬 → 👪 보호자 탭 → 보호자 공간(2초 꾹 · 진행 요약 ·
##   쉬어 가기 20분) → 월드맵 👕 보코 상태 네 탭 → 꾸미기 모자 칸 → 밀짚 모자 사기(확인 상자 「사기」) → 입음 확인 → 📖 배움 노트 다섯 탭 · 🔊 읽기(도구 음성) →
##   W1 허브: 보코 머리에 꾸미기 · 바람방울 줍기(모두 — 코인 · 저장) · 쉬어 가기(도구 시계 21분 → 카드 → 「계속」) · 일시정지 📖 →
##   월드맵 → 스테이지 목록 → s01 퍼즐: 보코 머리에 꾸미기 · 📖(이 스테이지로 push) · 실행 → 실행 중 📖 꺼짐 · 도구 시계 21분(실행 중 = 카드 미룸) →
##   보상(모달 = 미룸) → 🎬 보여 주기 → 끝나면 카드 → 「계속」.
##   p6_bells = 네 월드를 모두 끝낸 저장(--save=worlds_done:4)에서 월드마다 허브에 들어가 바람방울을 모두 줍기(걸어서) — 저장 수 · HUD 「방울 n/m」 ·
##   코인(방울 합 + 월드 보너스 rewards.json hub_collectibles_complete) → 넷 다 = 업적 core.ach_bells_all(PHASE6_STEP15_BRIEF §2)
## 대상 이름은 화면에 보이는 노드 이름(p4_plans 규칙). 시간·음성 = p6_tools(tool_setup) — MAN-P6-01(사람 전체 플레이)을 대신하지 않는다.

const P4Worlds = preload("res://tools/development/auto_playcheck/p4_worlds.gd")
const PLANS: PackedStringArray = ["p6_tour", "p6_menu", "p6_kbd", "p6_bells"]
const REWARDS_JSON: String = "res://core/data/progression/rewards.json"
const ACH_BELLS_ALL: String = "core.ach_bells_all"
const BELLS_FROM: String = "p6_bells:"
const W1: String = "adventure_island"
const S01: String = "adventure_island.s01"
const STRAW: String = "core.cos_hat_straw"
const CS_TABS: Array = [["record", "RecordXp"], ["achievements", "Count"], ["collection", "World_" + W1], ["wardrobe", "Slots"]]
const GUIDE_TABS: PackedStringArray = ["blocks", "learned", "journal", "parents", "tutorial"]
const HOLD_S: float = 2.5
## 곧장 가면 물가에 막히는 방울의 길목(허브 마커 + 수평 옮김 m) — 사람도 다리로 건넌다
const BELL_VIA: Dictionary = {
	"adventure_island.bell_06": [{"marker": "LandingPlaza", "offset": [0.0, 0.0]}, {"marker": "NpcBau", "offset": [2.0, -2.0]},
		{"marker": "NpcBau", "offset": [-3.0, 0.0]}, {"marker": "BridgeFixed", "offset": [-5.5, 0.0]}],
}
const BREAK_SKIP_MIN: float = 21.0


## 이 파일 대본인가(`p6_bells:<k>` = k번째 월드부터 — 개발 반복용)
static func owns(plan_name: String) -> bool:
	return PLANS.has(plan_name) or plan_name.begins_with(BELLS_FROM)


static func plan(plan_name: String) -> Array:
	if plan_name.begins_with(BELLS_FROM):
		return all_bells(plan_name.substr(BELLS_FROM.length()).to_int())
	match plan_name:
		"p6_tour":
			var w1: Array = P4Worlds.world_plan(1)
			if w1.is_empty():
				return []
			var out: Array = [w1[0]]         # 첫 화면을 기다린 뒤(부팅 스플래시가 다 그려지기 전 그림을 「빈 화면」으로 재지 않게)
			out.append_array([               # 제품 포트(GodotSpeechAdapter)에 이 컴퓨터 한국어 음성이 잡히는가(1 — 창 실행에서만 판정)
				{"id": "p6_product_voices", "do": "probe", "probe": "voices", "want": {"locale": "ko", "at_least": 1}, "timeout_s": 10.0},
				{"id": "p6_tools", "do": "tool_setup"},
			])
			out.append_array(w1.slice(1))
			out.append({"id": "p6_progress", "do": "probe", "probe": "progress",
				"want": {"achievements_at_least": 1, "level_at_least": 2, "events_at_least": 1}, "timeout_s": 5.0})
			out.append_array(tour_from_map())
			return out
		"p6_menu":
			var out2: Array = [
				{"id": "p6_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0},
				{"id": "p6_tools", "do": "tool_setup"},
				{"id": "p6_progress", "do": "probe", "probe": "progress", "want": {"achievements_at_least": 1}, "timeout_s": 5.0},
				{"id": "p6_seed_coins", "do": "seed_coins", "coins": 300},
				{"id": "p6_menu_map", "do": "click", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
			]
			out2.append_array(tour_from_map())
			return out2
		"p6_kbd":
			return keyboard()
		"p6_bells":
			return all_bells()
	return []


# ================================================================================================ 둘러보기(마우스 — 월드맵에서 시작)
static func tour_from_map() -> Array:
	var s: Array = []
	# ⚙ 설정 → 읽어 주기 켬 → 👪 보호자 탭 → 보호자 공간(2초 꾹 · 요약 · 쉬어 가기 20분)
	s.append_array([
		{"id": "p6_settings", "do": "click", "target": "TopBar/Settings", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "p6_settings_a11y", "do": "click", "target": "Tab_accessibility", "expect": {"visible": "Choice_read_aloud_true"}, "timeout_s": 10.0},
		{"id": "p6_read_aloud_on", "do": "click", "target": "Choice_read_aloud_true",
			"expect": {"variation": {"target": "Choice_read_aloud_true", "is": "SelectedButton"}}, "timeout_s": 10.0},
		{"id": "p6_shot_settings_a11y", "do": "shot", "name": "p6_01_settings_read_aloud"},
		{"id": "p6_settings_parent", "do": "click", "target": "Tab_parent", "expect": {"visible": "OpenParentCorner"}, "timeout_s": 10.0},
		{"id": "p6_open_parent", "do": "click", "target": "OpenParentCorner", "expect": {"screen": "parent_corner", "visible": "GateHold"},
			"timeout_s": 20.0},
		{"id": "p6_shot_gate", "do": "shot", "name": "p6_02_parent_gate"},
		{"id": "p6_gate_hold", "do": "hold", "target": "GateHold", "hold_s": HOLD_S, "expect": {"screen": "parent_corner", "visible": "SummaryLine"},
			"timeout_s": 10.0},
		{"id": "p6_shot_parent", "do": "shot", "name": "p6_03_parent_corner"},
		{"id": "p6_break_20", "do": "click", "target": "Break_20", "expect": {"variation": {"target": "Break_20", "is": "SelectedButton"}},
			"timeout_s": 10.0},
		{"id": "p6_parent_back", "do": "click", "target": "Back", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "p6_settings_back", "do": "click", "target": "Back", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
	])
	# 👕 보코 상태 네 탭 → 모자 칸 → 밀짚 모자 사기 → 입음
	s.append({"id": "p6_cs", "do": "click", "target": "TopBar/Character", "expect": {"screen": "character_status"}, "timeout_s": 20.0})
	for t: Array in CS_TABS:
		s.append({"id": "p6_cs_tab_" + String(t[0]), "do": "click", "target": "Tab_" + String(t[0]), "expect": {"visible": String(t[1])},
			"timeout_s": 10.0})
		s.append({"id": "p6_shot_cs_" + String(t[0]), "do": "shot", "name": "p6_04_cs_" + String(t[0])})
	var tile: String = "Item_" + STRAW.replace(".", "_")
	s.append_array([
		{"id": "p6_cs_slot_hat", "do": "click", "target": "Slot_hat", "expect": {"visible": tile}, "timeout_s": 10.0},
		{"id": "p6_hat_default", "do": "probe", "probe": "hat", "want": {"where": "status", "mark": "default"}, "timeout_s": 5.0},
		{"id": "p6_coins_before_buy", "do": "probe", "probe": "coins_mark", "want": {"name": "buy"}},
		{"id": "p6_cs_tile", "do": "click", "target": tile, "expect": {"visible": "BuyConfirm"}, "timeout_s": 10.0},
		{"id": "p6_shot_buy", "do": "shot", "name": "p6_05_buy_confirm"},
		{"id": "p6_cs_buy", "do": "click", "target": "Buy", "expect": {"not_visible": "BuyConfirm"}, "timeout_s": 10.0},
		{"id": "p6_equipped", "do": "probe", "probe": "equipped", "want": {"slot": "hat", "id": STRAW}, "timeout_s": 5.0},
		{"id": "p6_hat_preview", "do": "probe", "probe": "hat", "want": {"where": "status", "differs_from": "default"}, "timeout_s": 5.0},
		{"id": "p6_hat_mark", "do": "probe", "probe": "hat", "want": {"where": "status", "mark": "straw"}, "timeout_s": 1.0},
		{"id": "p6_shot_wearing", "do": "shot", "name": "p6_06_cs_wearing"},
		{"id": "p6_cs_back", "do": "click", "target": "Back", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
	])
	# 📖 배움 노트 다섯 탭 · 🔊
	s.append({"id": "p6_guide", "do": "click", "target": "TopBar/Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0})
	s.append({"id": "p6_guide_map_stage", "do": "probe", "probe": "guide_stage", "want": {"stage_id": ""}, "timeout_s": 5.0})
	for t2: String in GUIDE_TABS:
		s.append({"id": "p6_guide_tab_" + t2, "do": "click", "target": "Tab_" + t2,
			"expect": {"variation": {"target": "Tab_" + t2, "is": "SelectedButton"}}, "timeout_s": 10.0})
		s.append({"id": "p6_shot_guide_" + t2, "do": "shot", "name": "p6_07_guide_" + t2})
	s.append_array([
		{"id": "p6_guide_blocks", "do": "click", "target": "Tab_blocks", "expect": {"visible": "SpeakButton"}, "timeout_s": 10.0},
		{"id": "p6_speak", "do": "click", "target": "SpeakButton", "expect": {}, "timeout_s": 10.0},
		{"id": "p6_spoken", "do": "probe", "probe": "spoken", "want": {"at_least": 1}, "timeout_s": 5.0},
		{"id": "p6_guide_back", "do": "click", "target": "Back", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
	])
	# W1 허브: 머리 꾸미기 · 바람방울 · 쉬어 가기 · 일시정지 📖
	s.append_array(P4Worlds._select_tag("p6_hub", W1))
	s.append_array([
		{"id": "p6_hub_enter", "do": "click", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0},
		{"id": "p6_hub_hat", "do": "probe", "probe": "hat", "want": {"where": "hub", "same_as": "straw"}, "timeout_s": 5.0},
		{"id": "p6_shot_hub_hat", "do": "shot", "name": "p6_08_hub_boko_hat"},
		{"id": "p6_coins_before_bells", "do": "probe", "probe": "coins_mark", "want": {"name": "bells"}},
	])
	var bells: PackedStringArray = w1_bells()
	for b: String in bells:
		s.append({"id": "p6_bell_" + b.get_slice(".", 1), "do": "walk_pick", "bell": b, "via": BELL_VIA.get(b, []), "timeout_s": 60.0})
	if not bells.is_empty():
		s.append_array([
			{"id": "p6_bells_saved", "do": "probe", "probe": "bells", "want": {"world": W1, "picked_at_least": bells.size()}, "timeout_s": 5.0},
			{"id": "p6_bells_hud", "do": "probe", "probe": "label", "want": {"target": "TopRight/BellChip/Bells",
				"contains": "%d/%d" % [bells.size(), bells.size()]}, "timeout_s": 5.0},
			{"id": "p6_bells_coins", "do": "probe", "probe": "coins_gain", "want": {"since": "bells", "at_least": w1_bell_coins() + bell_bonus()},
				"timeout_s": 5.0},
			{"id": "p6_shot_bells", "do": "shot", "name": "p6_09_hub_bells_done"},
		])
	s.append_array([
		{"id": "p6_break_hub", "do": "time_skip", "minutes": BREAK_SKIP_MIN, "expect": {"visible": "Continue"}, "timeout_s": 10.0},
		{"id": "p6_shot_break", "do": "shot", "name": "p6_10_break_reminder"},
		{"id": "p6_break_continue", "do": "click", "target": "Continue", "expect": {"screen": "explore_hud", "not_visible": "Continue"},
			"timeout_s": 10.0},
		{"id": "p6_pause", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause", "visible": "Guide"}, "timeout_s": 10.0},
		{"id": "p6_pause_guide", "do": "click", "target": "Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "p6_shot_pause_guide", "do": "shot", "name": "p6_11_pause_guide"},
		{"id": "p6_pause_guide_back", "do": "click", "target": "Back", "expect": {"screen": "pause"}, "timeout_s": 20.0},
		{"id": "p6_resume", "do": "click", "target": "Resume", "expect": {"screen": "explore_hud"}, "timeout_s": 10.0},
		{"id": "p6_hud_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
	])
	# s01 퍼즐: 머리 꾸미기 · 📖 push · 실행 중 📖 꺼짐 · 쉬어 가기 미룸 · 보상 · 🎬
	s.append_array(P4Worlds._board_steps("p6_m01", W1, S01))
	s.append_array([
		{"id": "p6_puzzle", "do": "click", "target": "Buttons/Start", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run"},
			"check": {"stage": S01}, "timeout_s": 40.0},
		{"id": "p6_puzzle_hat", "do": "probe", "probe": "hat", "want": {"where": "puzzle", "same_as": "straw"}, "timeout_s": 5.0},
		{"id": "p6_puzzle_guide", "do": "click", "target": "Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "p6_puzzle_guide_stage", "do": "probe", "probe": "guide_stage", "want": {"stage_id": S01}, "timeout_s": 5.0},
		{"id": "p6_puzzle_guide_back", "do": "click", "target": "Back", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run"},
			"timeout_s": 20.0},
		# W1을 실제로 끝낸 진행이면 s01 초안(풀었던 프로그램)이 되살아난다(StageManager 초안 복원 — 제품 동작) = ⋯ 「모두 지우기」로 비우고 쌓는다
		{"id": "p6_more", "do": "click", "target": "More", "expect": {"visible": "ClearAll"}, "timeout_s": 10.0},
		{"id": "p6_clear_all", "do": "click", "target": "ClearAll", "expect": {"visible": "Confirm"}, "timeout_s": 10.0},
		{"id": "p6_clear_confirm", "do": "click", "target": "Confirm", "expect": {"screen": "coding_editor", "not_visible": "Confirm",
			"count": {"name": "Head", "under": "List_main", "n": 0, "exact": true}}, "timeout_s": 10.0},
	])
	s.append_array(s01_build())
	s.append_array([
		{"id": "p6_puzzle_run", "do": "click", "target": "ControlBar/Run", "expect": {}, "timeout_s": 10.0},
		{"id": "p6_guide_off_running", "do": "probe", "probe": "disabled", "want": {"target": "Guide", "disabled": true}, "timeout_s": 3.0},
		{"id": "p6_break_puzzle", "do": "time_skip", "minutes": BREAK_SKIP_MIN, "expect": {}, "timeout_s": 5.0},
		{"id": "p6_break_deferred_run", "do": "probe", "probe": "break_card", "want": {"showing": false}, "timeout_s": 0.5},
		{"id": "p6_reward", "do": "wait", "expect": {"screen": "reward", "visible": "Replay"}, "timeout_s": 60.0},
		{"id": "p6_break_deferred_reward", "do": "probe", "probe": "break_card", "want": {"showing": false}, "timeout_s": 0.5},
		{"id": "p6_shot_reward_replay", "do": "shot", "name": "p6_12_reward_replay"},
		{"id": "p6_replay", "do": "click", "target": "Replay", "expect": {"screen": "coding_editor"}, "timeout_s": 20.0},
		{"id": "p6_break_after_replay", "do": "wait", "expect": {"visible": "Continue"}, "timeout_s": 60.0},
		{"id": "p6_shot_break_puzzle", "do": "shot", "name": "p6_13_break_after_replay"},
		{"id": "p6_break_continue2", "do": "click", "target": "Continue", "expect": {"screen": "coding_editor", "not_visible": "Continue"},
			"timeout_s": 10.0},
	])
	return s


## s01 해답 쌓기(p4_worlds 스테이지 한 판 대본에서 「실행」 앞까지 — W1을 끝낸 진행이라 새 블록 카드·코치 없음). 못 만들면 빈 목록
static func s01_build() -> Array:
	var ws: Array[Dictionary] = P4Worlds.worlds()
	for w: Dictionary in ws:
		if String(w["id"]) != W1:
			continue
		var pr := P4Worlds.Progress.new(ws, ws.find(w) + 1)
		var built: Array = P4Worlds.stage_steps("p6_s01", S01, P4Worlds.stage_data(w, S01), pr, P4Worlds.block_defs(), false)
		while not built.is_empty() and String((built[-1] as Dictionary).get("id", "")) in ["p6_s01_run", "p6_s01_ux_reward"]:
			built.pop_back()
		return built
	return []


## W1 허브 바람방울 id(world.json hub.collectibles — 데이터에서, 고정 목록 없음)
static func w1_bells() -> PackedStringArray:
	var out := PackedStringArray()
	for w: Dictionary in P4Worlds.worlds():
		if String(w["id"]) == W1:
			for c: Dictionary in bells_of(w):
				out.append(String(c.get("collectible_id", "")))
	return out


static func w1_bell_coins() -> int:
	var sum: int = 0
	for w: Dictionary in P4Worlds.worlds():
		if String(w["id"]) == W1:
			for c: Dictionary in bells_of(w):
				sum += int(c.get("coins", 0))
	return sum


## 그 월드 바람방울(데이터 차례 — 길목이 있는 방울은 맨 뒤: 건너간 섬에서 돌아오지 않게)
static func bells_of(w: Dictionary) -> Array[Dictionary]:
	var near: Array[Dictionary] = []
	var far: Array[Dictionary] = []
	var hub: Dictionary = (w["world"] as Dictionary).get("hub", {}) as Dictionary
	for c: Variant in (hub.get("collectibles", []) as Array if hub.get("collectibles", null) is Array else []):
		if c is Dictionary:
			(far if BELL_VIA.has(String((c as Dictionary).get("collectible_id", ""))) else near).append(c as Dictionary)
	near.append_array(far)
	return near


## 월드 바람방울을 다 주웠을 때 보너스 코인(core rewards.json hub_collectibles_complete.coins)
static func bell_bonus() -> int:
	var rewards: Variant = JSON.parse_string(FileAccess.get_file_as_string(REWARDS_JSON))
	return int(((rewards as Dictionary).get("hub_collectibles_complete", {}) as Dictionary).get("coins", 0)) if rewards is Dictionary else 0


# ================================================================================================ 바람방울 넷 월드(마우스 + 걷기)
static func all_bells(from_world: int = 1) -> Array:
	var bonus: int = bell_bonus()
	var s: Array = [
		{"id": "b_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0},
		{"id": "b_tools", "do": "tool_setup"},
		{"id": "b_map", "do": "click", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
	]
	var total: int = 0
	var ws: Array[Dictionary] = P4Worlds.worlds()
	for wi: int in range(maxi(0, from_world - 1), ws.size()):
		var w: Dictionary = ws[wi]
		var wid: String = String(w["id"])
		var bells: Array[Dictionary] = bells_of(w)
		if bells.is_empty():
			continue
		var sum: int = 0
		for c: Dictionary in bells:
			sum += int(c.get("coins", 0))
		var p: String = "b_" + P4Worlds.short_id(wid)
		s.append_array(P4Worlds._select_tag(p, wid))
		s.append_array([
			{"id": p + "_enter", "do": "click", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0},
			{"id": p + "_hud0", "do": "probe", "probe": "label", "want": {"target": "TopRight/BellChip/Bells", "contains": "0/%d" % bells.size()},
				"timeout_s": 5.0},
			{"id": p + "_mark", "do": "probe", "probe": "coins_mark", "want": {"name": wid}},
		])
		for c: Dictionary in bells:
			s.append({"id": p + "_" + String(c.get("collectible_id", "")).get_slice(".", 1), "do": "walk_pick",
				"bell": String(c.get("collectible_id", "")), "via": BELL_VIA.get(String(c.get("collectible_id", "")), []), "timeout_s": 90.0})
		total += bells.size()
		s.append_array([
			{"id": p + "_saved", "do": "probe", "probe": "bells", "want": {"world": wid, "picked_at_least": bells.size()}, "timeout_s": 5.0},
			{"id": p + "_hud", "do": "probe", "probe": "label", "want": {"target": "TopRight/BellChip/Bells",
				"contains": "%d/%d" % [bells.size(), bells.size()]}, "timeout_s": 5.0},
			{"id": p + "_coins", "do": "probe", "probe": "coins_gain", "want": {"since": wid, "at_least": sum + bonus}, "timeout_s": 5.0},
			{"id": p + "_shot", "do": "shot", "name": "b_%s_all_bells" % P4Worlds.short_id(wid)},
			{"id": p + "_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
		])
	if total > 0 and from_world <= 1:
		s.append({"id": "b_ach_all", "do": "probe", "probe": "achievement", "want": {"id": ACH_BELLS_ALL}, "timeout_s": 5.0})
	return s


# ================================================================================================ 키보드만(W1을 끝낸 저장 — 메인 메뉴에서)
static func keyboard() -> Array:
	return [
		{"id": "k_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0},
		{"id": "k_tools", "do": "tool_setup"},
		# 👪 메인 메뉴 → 보호자 공간(Space 누른 채 2초 — 관문 단추가 첫 초점)
		{"id": "k_parent", "do": "kbd_press", "target": "Parent", "expect": {"screen": "parent_corner", "visible": "GateHold"}, "timeout_s": 20.0},
		{"id": "k_gate", "do": "kbd_hold", "target": "GateHold", "key": "SPACE", "hold_s": HOLD_S,
			"expect": {"screen": "parent_corner", "visible": "SummaryLine"}, "timeout_s": 10.0},
		{"id": "k_shot_parent", "do": "shot", "name": "k_01_parent_corner"},
		{"id": "k_parent_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "main_menu"}, "timeout_s": 20.0},
		# 월드맵 📖 · 👕 · ⚙ 👪
		{"id": "k_map", "do": "kbd_press", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
		{"id": "k_guide", "do": "kbd_press", "target": "TopBar/Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "k_guide_tab", "do": "kbd_press", "target": "Tab_journal", "expect": {"variation": {"target": "Tab_journal", "is": "SelectedButton"}},
			"timeout_s": 10.0},
		{"id": "k_shot_guide", "do": "shot", "name": "k_02_guide_journal"},
		{"id": "k_guide_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
		{"id": "k_cs", "do": "kbd_press", "target": "TopBar/Character", "expect": {"screen": "character_status"}, "timeout_s": 20.0},
		{"id": "k_cs_tab", "do": "kbd_press", "target": "Tab_achievements", "expect": {"visible": "Badges"}, "timeout_s": 10.0},
		{"id": "k_shot_cs", "do": "shot", "name": "k_03_cs_achievements"},
		{"id": "k_cs_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
		{"id": "k_settings", "do": "kbd_press", "target": "TopBar/Settings", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "k_settings_parent", "do": "kbd_press", "target": "Tab_parent", "expect": {"visible": "OpenParentCorner"}, "timeout_s": 10.0},
		{"id": "k_open_parent", "do": "kbd_press", "target": "OpenParentCorner", "expect": {"screen": "parent_corner", "visible": "GateHold"},
			"timeout_s": 20.0},
		{"id": "k_parent_esc2", "do": "key", "key": "ESCAPE", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "k_settings_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
		# 허브(Enter로 들어가기) → 일시정지 📖. HUD 단추(👕 · 🗺)는 Tab 정지점이 아니다 — 탐험 = 원래 키보드 조작(W·A·S·D · E · Esc — UI_UX_SPEC
		# 접근성 표 「키보드만으로」), 키보드 사용자의 👕 길 = 월드맵 👕(위)
		{"id": "k_tag", "do": "kbd_tag", "world": W1, "expect": {"variation": {"target": "Tag_" + W1, "is": "SelectedButton"},
			"visible": "Buttons/Enter"}, "timeout_s": 10.0},
		{"id": "k_enter", "do": "kbd_press", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0},
		{"id": "k_pause", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause", "visible": "Guide"}, "timeout_s": 10.0},
		{"id": "k_pause_guide", "do": "kbd_press", "target": "Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "k_shot_pause_guide", "do": "shot", "name": "k_04_pause_guide"},
		{"id": "k_pause_guide_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause"}, "timeout_s": 20.0},
		{"id": "k_resume", "do": "key", "key": "ESCAPE", "expect": {"screen": "explore_hud"}, "timeout_s": 10.0},
	]
