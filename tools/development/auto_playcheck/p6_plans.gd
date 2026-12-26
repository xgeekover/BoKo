extends RefCounted
## [자동 대리 점검 P6 대본 — class_name 없음, preload로 쓴다] (P6-I0 — PHASE6_STEP15_BRIEF §3 19 · P6-D — PHASE6_STEP3_BRIEF §3 1) 새 화면·연결을 **실제 셸**로:
##   p6_full = (P6-D) **전체 한 바퀴**: 빈 저장 → 모든 월드 처음부터 끝까지(p4_worlds all_worlds 그대로 — 기준 해답 · 월드 완료 흐름 · 마지막 월드 끝 화면) →
##     진행 확인(업적 · 레벨 · 그려진 알림 = 보상 배지 + 업적 토스트 ≥ 풀린 업적 · 레벨 업 배너) → 아래 「둘러보기」(바람방울 = **모든 월드** → 업적 core.ach_bells_all)
##   p6_full_kbd = (P6-D) 같은 둘러보기를 **키보드만**(Tab으로 닿아 Enter · Esc · 꾹 = Space 누른 채 · 섬 이름표 = ←/→ · 허브 = W·A·S·D · 팔레트 = ↑↓ Enter):
##     모든 월드를 끝낸 시작 견본(--save=worlds_done:<월드 수> + 코인 시작값 seed_coins) → 설정 읽어 주기 → 보호자 공간 → 보코 상태 네 탭 · 사기 · 입기 →
##     배움 노트 다섯 탭 · 🔊 → 첫 월드 허브(모자 · 바람방울 · 쉬어 가기 · 일시정지 📖) → 첫 스테이지 퍼즐(모자 · 📖 · 팔레트 키보드로 해답 · 실행 · 미룸 · 🎬)
##   p6_tour = 빈 저장 → 첫 월드 처음부터 끝까지 → 둘러보기(바람방울 = 첫 월드) — P6-I0 대본(차례만 아래 둘러보기로)
##   p6_menu = 첫 월드를 끝낸 저장(--save=worlds_done:1)에서 바로 둘러보기(개발 반복용)
##   p6_kbd  = 첫 월드를 끝낸 저장에서 **키보드만** 👪 · 📖 · 👕 입구와 화면 오가기(P6-I0)
##   p6_bells = 모든 월드를 끝낸 저장에서 월드마다 허브 바람방울을 모두 줍기(걸어서) — 저장 수 · HUD 「방울 n/m」 · 코인(방울 합 + 월드 보너스) → 업적
##   p6_boko = (P6-D BUG-0064 · Q-AR-1) 모든 월드를 끝낸 저장에서 월드마다 허브 · 첫 스테이지 퍼즐에 들어가 보코 ↔ 타일 화면 분리를 잰다(boko_sep.gd —
##     몸 색 = 카탈로그 전부). 숫자는 창 실행만(headless = 흐름 · 색 바꿔 입히기만 — 창 확인 대기)
## 둘러보기(마우스 — 월드맵에서): ⚙ 설정 → 보기 편하게 「읽어 주기」 켬 → 👕 보코 상태 네 탭 → 모자 칸 → 상점 모자 사기(확인 상자 「사기」) → 입음 확인 →
##   📖 배움 노트 다섯 탭 · 🔊 읽기(도구 음성) → 허브마다(대본이 받은 월드들): 들어가기 · (첫 월드) 보코 머리 꾸미기 · 바람방울 모두 줍기(코인 · 저장 · HUD) →
##   ⚙ 👪 보호자 공간(2초 꾹 · 진행 요약 · 쉬어 가기 20분) → 첫 월드 허브: 쉬어 가기(도구 시계 21분 → 카드 → 「계속」) · 일시정지 📖 →
##   월드맵 → 스테이지 목록 → 첫 스테이지 퍼즐: 머리 꾸미기 · 📖(이 스테이지로 push) · 실행 → 실행 중 📖 꺼짐 · 도구 시계 21분(실행 중 = 카드 미룸) →
##   보상(모달 = 미룸) → 🎬 보여 주기 → 끝나면 카드 → 「계속」.
##   (P6-D) 쉬어 가기 20분을 바람방울 **뒤에** 켠다 — 여러 월드를 걷는 동안 실제 시간으로 카드가 끼어들지 않게(대본이 바꾸는 시간은 time_skip뿐).
## **데이터 구동**(P6-D — 브리프 §1 "월드 열거 = 데이터"): 월드 · 첫 스테이지 · 바람방울 · 상점 모자 = 월드 데이터(p4_worlds — 모듈 루트 manifest · world.json ·
##   stages)와 Core 카탈로그(cosmetics.json · rewards.json)에서 — 고정 월드·스테이지 목록 없음. BELL_VIA = 곧장 가면 물가에 막히는 방울의 **길목 힌트 표**
##   (방울 id → 허브 마커; 데이터에 없는 id는 쓰지 않는다 — 월드 목록이 아님).
## 대상 이름은 화면에 보이는 노드 이름(p4_plans 규칙). 시간·음성 = p6_tools(tool_setup). **이 대리 점검은 MAN-P6-01(사람 전체 플레이)을 대신하지 않는다**
## — 재미 · 읽힘 · 손맛 · 연출 느낌은 사람 몫.

const P4Worlds = preload("res://tools/development/auto_playcheck/p4_worlds.gd")
const PLANS: PackedStringArray = ["p6_tour", "p6_menu", "p6_kbd", "p6_bells", "p6_full", "p6_full_kbd", "p6_boko"]
const REWARDS_JSON: String = "res://core/data/progression/rewards.json"
const COSMETICS_JSON: String = "res://core/data/progression/cosmetics.json"
const ACH_BELLS_ALL: String = "core.ach_bells_all"
const BELLS_FROM: String = "p6_bells:"
## 보코 상태 탭 → 그 탭이 열렸다는 표지(보이는 노드 이름). collection 표지 = "World_<첫 월드 id>"(데이터)
const CS_TAB_MARK: Dictionary = {"record": "RecordXp", "achievements": "Count", "wardrobe": "Slots"}
const CS_TAB_ORDER: PackedStringArray = ["record", "achievements", "collection", "wardrobe"]
const GUIDE_TABS: PackedStringArray = ["blocks", "learned", "journal", "parents", "tutorial"]
const HOLD_S: float = 2.5
## 곧장 가면 물가에 막히는 방울의 길목(허브 마커 + 수평 옮김 m) — 사람도 다리로 건넌다(머리 주석 — 힌트 표)
const BELL_VIA: Dictionary = {
	"adventure_island.bell_06": [{"marker": "LandingPlaza", "offset": [0.0, 0.0]}, {"marker": "NpcBau", "offset": [2.0, -2.0]},
		{"marker": "NpcBau", "offset": [-3.0, 0.0]},
		{"marker": "BridgeFixed", "offset": [5.0, 0.0], "near": 0.3},       # 다리 입구 가운데(난간 사이 1.6 m) — 비스듬히 들어가면 난간 끝 기둥 바깥으로 미끄러져 떨어졌다(2026-12-26, 6번에 4번)
		{"marker": "BridgeFixed", "offset": [-5.5, 0.0]}],
}
const BREAK_SKIP_MIN: float = 21.0
## 키보드 대본 시작 코인(시작 견본 — 상점 모자를 살 만큼. 모든 월드를 끝낸 저장 견본은 코인 0)
const KBD_SEED_COINS: int = 300


## 이 파일 대본인가(`p6_bells:<k>` = k번째 월드부터 — 개발 반복용)
static func owns(plan_name: String) -> bool:
	return PLANS.has(plan_name) or plan_name.begins_with(BELLS_FROM)


static func plan(plan_name: String) -> Array:
	if plan_name.begins_with(BELLS_FROM):
		return all_bells(plan_name.substr(BELLS_FROM.length()).to_int())
	var ws: Array[Dictionary] = P4Worlds.worlds()
	if ws.is_empty():
		return []
	match plan_name:
		"p6_full":
			return full(ws)
		"p6_full_kbd":
			return full_keyboard(ws)
		"p6_tour":
			var w1: Array = P4Worlds.world_plan(1)
			if w1.is_empty():
				return []
			var out: Array = _with_tools(w1)
			out.append({"id": "p6_progress", "do": "probe", "probe": "progress",
				"want": {"achievements_at_least": 1, "level_at_least": 2, "events_at_least": 1}, "timeout_s": 5.0})
			out.append({"id": "p6_notices", "do": "probe", "probe": "notices", "want": {"unlocks_drawn": true, "level_banners_at_least": 1},
				"timeout_s": 45.0})
			out.append_array(tour_from_map(ws, [ws[0]]))
			return out
		"p6_menu":
			var out2: Array = [
				{"id": "p6_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0},
				{"id": "p6_tools", "do": "tool_setup"},
				{"id": "p6_progress", "do": "probe", "probe": "progress", "want": {"achievements_at_least": 1}, "timeout_s": 5.0},
				{"id": "p6_seed_coins", "do": "seed_coins", "coins": KBD_SEED_COINS},
				{"id": "p6_menu_map", "do": "click", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
			]
			out2.append_array(tour_from_map(ws, [ws[0]]))
			return out2
		"p6_kbd":
			return keyboard(ws)
		"p6_bells":
			return all_bells()
		"p6_boko":
			return boko_sep(ws)
	return []


## 첫 화면을 기다린 뒤(부팅 스플래시가 다 그려지기 전 그림을 「빈 화면」으로 재지 않게) 제품 읽어 주기 포트 확인 · 도구 시계·음성을 끼운다
static func _with_tools(body: Array) -> Array:
	var out: Array = [body[0]]
	out.append_array([               # 제품 포트(GodotSpeechAdapter)에 이 컴퓨터 한국어 음성이 잡히는가(1 — 창 실행에서만 판정)
		{"id": "p6_product_voices", "do": "probe", "probe": "voices", "want": {"locale": "ko", "at_least": 1}, "timeout_s": 10.0},
		{"id": "p6_tools", "do": "tool_setup"},
	])
	out.append_array(body.slice(1))
	return out


# ================================================================================================ 전체 한 바퀴(마우스)
static func full(ws: Array[Dictionary]) -> Array:
	var all: Array = P4Worlds.all_worlds()
	if all.is_empty():
		return []
	var out: Array = _with_tools(all)
	out.append_array([
		{"id": "f_progress", "do": "probe", "probe": "progress",
			"want": {"achievements_at_least": 1, "level_at_least": 2, "events_at_least": 1}, "timeout_s": 5.0},
		# 업적 알림 = 그려졌는가(보상 화면 배지 + 보상 밖 업적 토스트 ≥ 풀린 업적 사건) · 레벨 업 배너 ≥ 1(토스트가 줄을 서면 다 지나갈 때까지 기다림)
		{"id": "f_notices", "do": "probe", "probe": "notices", "want": {"unlocks_drawn": true, "level_banners_at_least": 1}, "timeout_s": 45.0},
		{"id": "f_ux_map", "do": "ux", "name": "f_world_map_all_done"},
	])
	out.append_array(tour_from_map(ws, ws))
	return out


# ================================================================================================ 둘러보기(마우스 — 월드맵에서 시작)
## bell_worlds = 허브에 들어가 바람방울을 모두 주울 월드(차례대로 — 첫째 = 둘러보기의 허브·퍼즐 월드). 모든 월드면 끝에 업적 core.ach_bells_all
static func tour_from_map(ws: Array[Dictionary], bell_worlds: Array[Dictionary]) -> Array:
	var w0: Dictionary = bell_worlds[0] if not bell_worlds.is_empty() else ws[0]
	var wid0: String = String(w0["id"])
	var s0: String = first_stage(w0)
	var hat: String = shop_hat()
	var s: Array = []
	# ⚙ 설정 → 읽어 주기 켬
	s.append_array([
		{"id": "p6_settings", "do": "click", "target": "TopBar/Settings", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "p6_settings_a11y", "do": "click", "target": "Tab_accessibility", "expect": {"visible": "Choice_read_aloud_true"}, "timeout_s": 10.0},
		{"id": "p6_read_aloud_on", "do": "click", "target": "Choice_read_aloud_true",
			"expect": {"variation": {"target": "Choice_read_aloud_true", "is": "SelectedButton"}}, "timeout_s": 10.0},
		{"id": "p6_shot_settings_a11y", "do": "shot", "name": "p6_01_settings_read_aloud"},
		{"id": "p6_ux_settings_a11y", "do": "ux", "name": "p6_settings_accessibility"},
		{"id": "p6_settings_back0", "do": "click", "target": "Back", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
	])
	# 👕 보코 상태 네 탭 → 모자 칸 → 상점 모자 사기 → 입음
	s.append({"id": "p6_cs", "do": "click", "target": "TopBar/Character", "expect": {"screen": "character_status"}, "timeout_s": 20.0})
	for t: String in CS_TAB_ORDER:
		var mark: String = String(CS_TAB_MARK.get(t, "World_" + wid0))
		s.append({"id": "p6_cs_tab_" + t, "do": "click", "target": "Tab_" + t, "expect": {"visible": mark}, "timeout_s": 10.0})
		s.append({"id": "p6_shot_cs_" + t, "do": "shot", "name": "p6_04_cs_" + t})
		s.append({"id": "p6_ux_cs_" + t, "do": "ux", "name": "p6_cs_" + t})
	var tile: String = "Item_" + hat.replace(".", "_")
	s.append_array([
		{"id": "p6_cs_slot_hat", "do": "click", "target": "Slot_hat", "expect": {"visible": tile}, "timeout_s": 10.0},
		{"id": "p6_hat_default", "do": "probe", "probe": "hat", "want": {"where": "status", "mark": "default"}, "timeout_s": 5.0},
		{"id": "p6_coins_before_buy", "do": "probe", "probe": "coins_mark", "want": {"name": "buy"}},
		{"id": "p6_cs_tile", "do": "click", "target": tile, "expect": {"visible": "BuyConfirm"}, "timeout_s": 10.0},
		{"id": "p6_shot_buy", "do": "shot", "name": "p6_05_buy_confirm"},
		{"id": "p6_cs_buy", "do": "click", "target": "Buy", "expect": {"not_visible": "BuyConfirm"}, "timeout_s": 10.0},
		{"id": "p6_equipped", "do": "probe", "probe": "equipped", "want": {"slot": "hat", "id": hat}, "timeout_s": 5.0},
		{"id": "p6_paid", "do": "probe", "probe": "coins_gain", "want": {"since": "buy", "at_most": -shop_price(hat)}, "timeout_s": 5.0},
		{"id": "p6_hat_preview", "do": "probe", "probe": "hat", "want": {"where": "status", "differs_from": "default"}, "timeout_s": 5.0},
		{"id": "p6_hat_mark", "do": "probe", "probe": "hat", "want": {"where": "status", "mark": "bought"}, "timeout_s": 1.0},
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
		s.append({"id": "p6_ux_guide_" + t2, "do": "ux", "name": "p6_guide_" + t2})
	s.append_array([
		{"id": "p6_guide_blocks", "do": "click", "target": "Tab_blocks", "expect": {"visible": "SpeakButton"}, "timeout_s": 10.0},
		{"id": "p6_speak", "do": "click", "target": "SpeakButton", "expect": {}, "timeout_s": 10.0},
		{"id": "p6_spoken", "do": "probe", "probe": "spoken", "want": {"at_least": 1}, "timeout_s": 5.0},
		{"id": "p6_guide_back", "do": "click", "target": "Back", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
	])
	# 허브마다 바람방울(첫 월드 = 보코 머리 꾸미기도)
	var bonus: int = bell_bonus()
	var picked_worlds: int = 0
	for wi: int in range(bell_worlds.size()):
		var w: Dictionary = bell_worlds[wi]
		var wid: String = String(w["id"])
		var p: String = "p6_" + P4Worlds.short_id(wid)
		s.append_array(P4Worlds._select_tag(p + "_hub", wid))
		s.append({"id": p + "_hub_enter", "do": "click", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0})
		if wi == 0:
			s.append_array([
				{"id": "p6_hub_hat", "do": "probe", "probe": "hat", "want": {"where": "hub", "same_as": "bought"}, "timeout_s": 5.0},
				{"id": "p6_shot_hub_hat", "do": "shot", "name": "p6_08_hub_boko_hat"},
			])
		var bells: Array[Dictionary] = bells_of(w)
		if not bells.is_empty():
			s.append_array(_bell_steps(p, w, bells, bonus))
			picked_worlds += 1
		s.append({"id": p + "_hud_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0})
	if picked_worlds > 0 and bell_worlds.size() == ws.size():
		s.append({"id": "p6_ach_bells_all", "do": "probe", "probe": "achievement", "want": {"id": ACH_BELLS_ALL}, "timeout_s": 5.0})
	# ⚙ 👪 보호자 공간(2초 꾹 · 요약 · 쉬어 가기 20분)
	s.append_array([
		{"id": "p6_settings2", "do": "click", "target": "TopBar/Settings", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "p6_settings_parent", "do": "click", "target": "Tab_parent", "expect": {"visible": "OpenParentCorner"}, "timeout_s": 10.0},
		{"id": "p6_ux_settings_parent", "do": "ux", "name": "p6_settings_parent"},
		{"id": "p6_open_parent", "do": "click", "target": "OpenParentCorner", "expect": {"screen": "parent_corner", "visible": "GateHold"},
			"timeout_s": 20.0},
		{"id": "p6_shot_gate", "do": "shot", "name": "p6_02_parent_gate"},
		{"id": "p6_gate_hold", "do": "hold", "target": "GateHold", "hold_s": HOLD_S, "expect": {"screen": "parent_corner", "visible": "SummaryLine"},
			"timeout_s": 10.0},
		{"id": "p6_shot_parent", "do": "shot", "name": "p6_03_parent_corner"},
		{"id": "p6_ux_parent", "do": "ux", "name": "p6_parent_corner"},
		{"id": "p6_break_20", "do": "click", "target": "Break_20", "expect": {"variation": {"target": "Break_20", "is": "SelectedButton"}},
			"timeout_s": 10.0},
		{"id": "p6_parent_back", "do": "click", "target": "Back", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "p6_settings_back", "do": "click", "target": "Back", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
	])
	# 첫 월드 허브: 쉬어 가기 · 일시정지 📖
	s.append_array(P4Worlds._select_tag("p6_hub2", wid0))
	s.append_array([
		{"id": "p6_hub2_enter", "do": "click", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0},
		{"id": "p6_break_hub", "do": "time_skip", "minutes": BREAK_SKIP_MIN, "expect": {"visible": "Continue"}, "timeout_s": 10.0},
		{"id": "p6_shot_break", "do": "shot", "name": "p6_10_break_reminder"},
		{"id": "p6_ux_break", "do": "ux", "name": "p6_break_reminder"},
		{"id": "p6_break_continue", "do": "click", "target": "Continue", "expect": {"screen": "explore_hud", "not_visible": "Continue"},
			"timeout_s": 10.0},
		# (BUG-0152) 마우스로 ≡ → 설정 → 뒤로 → 계속하기 다음의 Space = 점프뿐. 메뉴가 다시 열렸으면 바로 뒤 Esc가 그것을 닫아 p6_pause가 떨어진다
		{"id": "p6_mouse_pause", "do": "click", "target": "Pause", "expect": {"screen": "pause", "visible": "Settings"}, "timeout_s": 10.0},
		{"id": "p6_mouse_settings", "do": "click", "target": "Settings", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "p6_mouse_settings_back", "do": "click", "target": "Back", "expect": {"screen": "pause"}, "timeout_s": 20.0},
		{"id": "p6_mouse_resume", "do": "click", "target": "Resume", "expect": {"screen": "explore_hud"}, "timeout_s": 10.0},
		{"id": "p6_space_after_mouse", "do": "key", "key": "SPACE", "expect": {"screen": "explore_hud"}, "timeout_s": 5.0},
		{"id": "p6_pause", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause", "visible": "Guide"}, "timeout_s": 10.0},
		{"id": "p6_pause_guide", "do": "click", "target": "Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "p6_shot_pause_guide", "do": "shot", "name": "p6_11_pause_guide"},
		{"id": "p6_pause_guide_back", "do": "click", "target": "Back", "expect": {"screen": "pause"}, "timeout_s": 20.0},
		{"id": "p6_resume", "do": "click", "target": "Resume", "expect": {"screen": "explore_hud"}, "timeout_s": 10.0},
		{"id": "p6_hud_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
	])
	# 첫 스테이지 퍼즐: 머리 꾸미기 · 📖 push · 실행 중 📖 꺼짐 · 쉬어 가기 미룸 · 보상 · 🎬
	s.append_array(P4Worlds._board_steps("p6_m01", wid0, s0))
	s.append_array([
		{"id": "p6_puzzle", "do": "click", "target": "Buttons/Start", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run"},
			"check": {"stage": s0}, "timeout_s": 40.0},
		{"id": "p6_puzzle_hat", "do": "probe", "probe": "hat", "want": {"where": "puzzle", "same_as": "bought"}, "timeout_s": 5.0},
		{"id": "p6_puzzle_guide", "do": "click", "target": "Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "p6_puzzle_guide_stage", "do": "probe", "probe": "guide_stage", "want": {"stage_id": s0}, "timeout_s": 5.0},
		{"id": "p6_puzzle_guide_back", "do": "click", "target": "Back", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run"},
			"timeout_s": 20.0},
		# 그 월드를 실제로 끝낸 진행이면 첫 스테이지 초안(풀었던 프로그램)이 되살아난다(StageManager 초안 복원 — 제품 동작) = ⋯ 「모두 지우기」로 비우고 쌓는다
		{"id": "p6_more", "do": "click", "target": "More", "expect": {"visible": "ClearAll"}, "timeout_s": 10.0},
		{"id": "p6_clear_all", "do": "click", "target": "ClearAll", "expect": {"visible": "Confirm"}, "timeout_s": 10.0},
		{"id": "p6_clear_confirm", "do": "click", "target": "Confirm", "expect": {"screen": "coding_editor", "not_visible": "Confirm",
			"count": {"name": "Head", "under": "List_main", "n": 0, "exact": true}}, "timeout_s": 10.0},
	])
	s.append_array(stage_build(ws, w0, s0))
	s.append_array(_puzzle_tail("p6"))
	return s


## 실행 → 실행 중 📖 꺼짐 → 쉬어 가기 미룸(실행 중 · 보상) → 🎬 보여 주기 → 끝나면 카드 → 「계속」(press = 마우스 click 또는 키보드 kbd_press)
static func _puzzle_tail(p: String, press: String = "click") -> Array:
	return [
		{"id": p + "_puzzle_run", "do": press, "target": "ControlBar/Run", "expect": {}, "timeout_s": 10.0},
		{"id": p + "_guide_off_running", "do": "probe", "probe": "disabled", "want": {"target": "Guide", "disabled": true}, "timeout_s": 3.0},
		{"id": p + "_break_puzzle", "do": "time_skip", "minutes": BREAK_SKIP_MIN, "expect": {}, "timeout_s": 5.0},
		{"id": p + "_break_deferred_run", "do": "probe", "probe": "break_card", "want": {"showing": false}, "timeout_s": 0.5},
		{"id": p + "_reward", "do": "wait", "expect": {"screen": "reward", "visible": "Replay"}, "check": {"reward": {"stars": 3}}, "timeout_s": 60.0},
		{"id": p + "_break_deferred_reward", "do": "probe", "probe": "break_card", "want": {"showing": false}, "timeout_s": 0.5},
		{"id": p + "_shot_reward_replay", "do": "shot", "name": p + "_12_reward_replay"},
		# 연출이 끝난 뒤 누른다(키보드 Enter는 연출 중 = 연출 끝내기 — 보상 화면 RB-10. 마우스 누름은 단추가 먼저 받는다)
		{"id": p + "_reward_idle", "do": "probe", "probe": "reward_idle", "want": {}, "timeout_s": 20.0},
		{"id": p + "_replay", "do": press, "target": "Replay", "expect": {"screen": "coding_editor"}, "timeout_s": 20.0},
		{"id": p + "_break_after_replay", "do": "wait", "expect": {"visible": "Continue"}, "timeout_s": 60.0},
		{"id": p + "_shot_break_puzzle", "do": "shot", "name": p + "_13_break_after_replay"},
		{"id": p + "_break_continue2", "do": press, "target": "Continue", "expect": {"screen": "coding_editor", "not_visible": "Continue"},
			"timeout_s": 10.0},
	]


## 한 월드 허브의 바람방울 모두(들어간 뒤): HUD 시작 값 · 코인 표지 → 걸어서 줍기 → 저장 수 · HUD "m/m" · 코인(방울 합 + 보너스)
static func _bell_steps(p: String, w: Dictionary, bells: Array[Dictionary], bonus: int) -> Array:
	var wid: String = String(w["id"])
	var sum: int = 0
	for c: Dictionary in bells:
		sum += int(c.get("coins", 0))
	var s: Array = [
		{"id": p + "_hud0", "do": "probe", "probe": "label", "want": {"target": "TopRight/BellChip/Bells", "contains": "/%d" % bells.size()},
			"timeout_s": 5.0},
		{"id": p + "_mark", "do": "probe", "probe": "coins_mark", "want": {"name": wid}},
	]
	for c: Dictionary in bells:
		var bid: String = String(c.get("collectible_id", ""))
		s.append({"id": p + "_" + bid.get_slice(".", 1), "do": "walk_pick", "bell": bid, "via": BELL_VIA.get(bid, []), "timeout_s": 90.0})
	s.append_array([
		{"id": p + "_saved", "do": "probe", "probe": "bells", "want": {"world": wid, "picked_at_least": bells.size()}, "timeout_s": 5.0},
		{"id": p + "_hud", "do": "probe", "probe": "label", "want": {"target": "TopRight/BellChip/Bells",
			"contains": "%d/%d" % [bells.size(), bells.size()]}, "timeout_s": 5.0},
		{"id": p + "_coins", "do": "probe", "probe": "coins_gain", "want": {"since": wid, "at_least": sum + bonus}, "timeout_s": 5.0},
		{"id": p + "_shot", "do": "shot", "name": "%s_all_bells" % p},
	])
	return s


## 스테이지 해답 쌓기(p4_worlds 스테이지 한 판 대본에서 「실행」 앞까지 — 그 월드를 끝낸 진행이라 새 블록 카드·코치 없음). 못 만들면 빈 목록
static func stage_build(ws: Array[Dictionary], w: Dictionary, stage_id: String, prefix: String = "p6_s01") -> Array:
	var pr := P4Worlds.Progress.new(ws, ws.find(w) + 1)
	var built: Array = P4Worlds.stage_steps(prefix, stage_id, P4Worlds.stage_data(w, stage_id), pr, P4Worlds.block_defs(), false)
	while not built.is_empty() and String((built[-1] as Dictionary).get("id", "")) in [prefix + "_run", prefix + "_ux_reward"]:
		built.pop_back()
	return built


## 그 월드 첫 미션 첫 스테이지 id(world.json missions — 데이터)
static func first_stage(w: Dictionary) -> String:
	var ids: Array[String] = P4Worlds.world_stage_ids(w)
	return ids[0] if not ids.is_empty() else ""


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


## 상점 모자(Core cosmetics.json — slot hat · source shop · 풀림 조건 없음 · 가장 싼 것). 없으면 ""
static func shop_hat() -> String:
	var best: String = ""
	var best_price: int = 1 << 30
	var cat: Variant = JSON.parse_string(FileAccess.get_file_as_string(COSMETICS_JSON))
	for c: Variant in ((cat as Dictionary).get("cosmetics", []) as Array if cat is Dictionary else []):
		var d: Dictionary = c as Dictionary
		if String(d.get("slot", "")) != "hat" or String(d.get("source", "")) != "shop" or d.get("unlock", null) != null:
			continue
		if d.get("price_coins", null) != null and int(d["price_coins"]) < best_price:
			best_price = int(d["price_coins"])
			best = String(d.get("cosmetic_id", ""))
	return best


static func shop_price(cosmetic_id: String) -> int:
	var cat: Variant = JSON.parse_string(FileAccess.get_file_as_string(COSMETICS_JSON))
	for c: Variant in ((cat as Dictionary).get("cosmetics", []) as Array if cat is Dictionary else []):
		if String((c as Dictionary).get("cosmetic_id", "")) == cosmetic_id and (c as Dictionary).get("price_coins", null) != null:
			return int((c as Dictionary)["price_coins"])
	return 0


# ================================================================================================ 바람방울 모든 월드(마우스 + 걷기)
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
		var p: String = "b_" + P4Worlds.short_id(wid)
		s.append_array(P4Worlds._select_tag(p, wid))
		s.append({"id": p + "_enter", "do": "click", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0})
		s.append_array(_bell_steps(p, w, bells, bonus))
		s.append({"id": p + "_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0})
		total += bells.size()
	if total > 0 and from_world <= 1:
		s.append({"id": "b_ach_all", "do": "probe", "probe": "achievement", "want": {"id": ACH_BELLS_ALL}, "timeout_s": 5.0})
	return s


# ================================================================================================ 키보드만(첫 월드를 끝낸 저장 — 메인 메뉴에서, P6-I0)
static func keyboard(ws: Array[Dictionary]) -> Array:
	var wid0: String = String(ws[0]["id"])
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
		{"id": "k_tag", "do": "kbd_tag", "world": wid0, "expect": {"variation": {"target": "Tag_" + wid0, "is": "SelectedButton"},
			"visible": "Buttons/Enter"}, "timeout_s": 10.0},
		{"id": "k_enter", "do": "kbd_press", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0},
		{"id": "k_pause", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause", "visible": "Guide"}, "timeout_s": 10.0},
		{"id": "k_pause_guide", "do": "kbd_press", "target": "Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "k_shot_pause_guide", "do": "shot", "name": "k_04_pause_guide"},
		{"id": "k_pause_guide_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause"}, "timeout_s": 20.0},
		{"id": "k_resume", "do": "key", "key": "ESCAPE", "expect": {"screen": "explore_hud"}, "timeout_s": 10.0},
	]


# ================================================================================================ 전체 둘러보기 — 키보드만(P6-D)
## 모든 월드를 끝낸 시작 견본(머리 주석). 마우스 누름·끌기 0 — 걸음은 kbd_press · kbd_hold · kbd_tag · kbd_tile · key · walk_pick(W·A·S·D · Space) ·
## time_skip(도구 시계) · probe(값 확인)뿐
static func full_keyboard(ws: Array[Dictionary]) -> Array:
	var w0: Dictionary = ws[0]
	var wid0: String = String(w0["id"])
	var s0: String = first_stage(w0)
	var hat: String = shop_hat()
	var item: String = "Item_" + hat.replace(".", "_")
	var s: Array = [
		{"id": "kf_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0},
		{"id": "kf_tools", "do": "tool_setup"},
		{"id": "kf_seed_coins", "do": "seed_coins", "coins": KBD_SEED_COINS},           # 시작 견본(코인) — 바꾸는 것은 아래 게임 흐름
		# ⚙ 읽어 주기 켬(키보드)
		{"id": "kf_settings", "do": "kbd_press", "target": "Settings", "expect": {"screen": "settings"}, "timeout_s": 20.0},
		{"id": "kf_settings_a11y", "do": "kbd_press", "target": "Tab_accessibility", "expect": {"visible": "Choice_read_aloud_true"}, "timeout_s": 10.0},
		{"id": "kf_read_aloud_on", "do": "kbd_press", "target": "Choice_read_aloud_true",
			"expect": {"variation": {"target": "Choice_read_aloud_true", "is": "SelectedButton"}}, "timeout_s": 10.0},
		{"id": "kf_settings_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "main_menu"}, "timeout_s": 20.0},
		# 👪 보호자 공간(Space 꾹) · 쉬어 가기 20분
		{"id": "kf_parent", "do": "kbd_press", "target": "Parent", "expect": {"screen": "parent_corner", "visible": "GateHold"}, "timeout_s": 20.0},
		{"id": "kf_gate", "do": "kbd_hold", "target": "GateHold", "key": "SPACE", "hold_s": HOLD_S,
			"expect": {"screen": "parent_corner", "visible": "SummaryLine"}, "timeout_s": 10.0},
		{"id": "kf_break_20", "do": "kbd_press", "target": "Break_20", "expect": {"variation": {"target": "Break_20", "is": "SelectedButton"}},
			"timeout_s": 10.0},
		{"id": "kf_shot_parent", "do": "shot", "name": "kf_01_parent_corner"},
		{"id": "kf_parent_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "main_menu"}, "timeout_s": 20.0},
		{"id": "kf_map", "do": "kbd_press", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
		# 👕 보코 상태 네 탭 → 모자 칸 → 사기 → 입음
		{"id": "kf_cs", "do": "kbd_press", "target": "TopBar/Character", "expect": {"screen": "character_status"}, "timeout_s": 20.0},
	]
	for t: String in CS_TAB_ORDER:
		s.append({"id": "kf_cs_tab_" + t, "do": "kbd_press", "target": "Tab_" + t, "expect": {"visible": String(CS_TAB_MARK.get(t, "World_" + wid0))},
			"timeout_s": 10.0})
	s.append_array([
		# 옷장 탭의 처음 칸 = 모자(화면 기본) — 여기서는 칸 단추를 누르지 않는다(칸 누른 뒤 초점은 대본 끝 kf_slot_focus가 본다 — CD-P6-10 · BUG-0072 0.3.1에서 고침)
		{"id": "kf_cs_hat_tiles", "do": "probe", "probe": "focus", "want": {"owner": true}, "timeout_s": 2.0},
		{"id": "kf_hat_default", "do": "probe", "probe": "hat", "want": {"where": "status", "mark": "default"}, "timeout_s": 5.0},
		{"id": "kf_coins_before_buy", "do": "probe", "probe": "coins_mark", "want": {"name": "buy"}},
		{"id": "kf_cs_tile", "do": "kbd_press", "target": item, "expect": {"visible": "BuyConfirm"}, "timeout_s": 10.0},
		{"id": "kf_cs_buy", "do": "kbd_press", "target": "Buy", "expect": {"not_visible": "BuyConfirm"}, "timeout_s": 10.0},
		{"id": "kf_equipped", "do": "probe", "probe": "equipped", "want": {"slot": "hat", "id": hat}, "timeout_s": 5.0},
		{"id": "kf_paid", "do": "probe", "probe": "coins_gain", "want": {"since": "buy", "at_most": -shop_price(hat)}, "timeout_s": 5.0},
		{"id": "kf_hat_mark", "do": "probe", "probe": "hat", "want": {"where": "status", "mark": "bought"}, "timeout_s": 1.0},
		{"id": "kf_shot_wearing", "do": "shot", "name": "kf_02_cs_wearing"},
		{"id": "kf_cs_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
		# 📖 배움 노트 다섯 탭 · 🔊
		{"id": "kf_guide", "do": "kbd_press", "target": "TopBar/Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
	])
	for t2: String in GUIDE_TABS:
		s.append({"id": "kf_guide_tab_" + t2, "do": "kbd_press", "target": "Tab_" + t2,
			"expect": {"variation": {"target": "Tab_" + t2, "is": "SelectedButton"}}, "timeout_s": 10.0})
	s.append_array([
		{"id": "kf_guide_blocks", "do": "kbd_press", "target": "Tab_blocks", "expect": {"visible": "SpeakButton"}, "timeout_s": 10.0},
		{"id": "kf_speak", "do": "kbd_press", "target": "SpeakButton", "expect": {}, "timeout_s": 10.0},
		{"id": "kf_spoken", "do": "probe", "probe": "spoken", "want": {"at_least": 1}, "timeout_s": 5.0},
		{"id": "kf_guide_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
		# 첫 월드 허브(이름표 ←/→ · Enter) — 모자 · 바람방울(W·A·S·D) · 쉬어 가기 · 일시정지 📖 → 메인 메뉴(키보드 길 = 일시정지 「메인 메뉴」)
		{"id": "kf_tag", "do": "kbd_tag", "world": wid0, "expect": {"variation": {"target": "Tag_" + wid0, "is": "SelectedButton"},
			"visible": "Buttons/Enter"}, "timeout_s": 10.0},
		{"id": "kf_enter", "do": "kbd_press", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0},
		{"id": "kf_hub_hat", "do": "probe", "probe": "hat", "want": {"where": "hub", "same_as": "bought"}, "timeout_s": 5.0},
	])
	var bells: Array[Dictionary] = bells_of(w0)
	if not bells.is_empty():
		s.append_array(_bell_steps("kf_" + P4Worlds.short_id(wid0), w0, bells, bell_bonus()))
	s.append_array([
		{"id": "kf_break_hub", "do": "time_skip", "minutes": BREAK_SKIP_MIN, "expect": {"visible": "Continue"}, "timeout_s": 10.0},
		{"id": "kf_break_continue", "do": "kbd_press", "target": "Continue", "expect": {"screen": "explore_hud", "not_visible": "Continue"},
			"timeout_s": 10.0},
		{"id": "kf_pause", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause", "visible": "Guide"}, "timeout_s": 10.0},
		{"id": "kf_pause_guide", "do": "kbd_press", "target": "Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "kf_pause_guide_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause"}, "timeout_s": 20.0},
		{"id": "kf_to_main", "do": "kbd_press", "target": "ToMain", "expect": {"screen": "main_menu"}, "timeout_s": 40.0},
		{"id": "kf_map2", "do": "kbd_press", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
		# 첫 스테이지 퍼즐(키보드): 📋 → 타일 → 「시작!」 → 모자 · 📖 · 팔레트 ↑↓ Enter로 해답 → 실행 · 미룸 · 🎬
		{"id": "kf_tag2", "do": "kbd_tag", "world": wid0, "expect": {"variation": {"target": "Tag_" + wid0, "is": "SelectedButton"},
			"visible": "Buttons/Stages"}, "timeout_s": 10.0},
		{"id": "kf_stages", "do": "kbd_press", "target": "Buttons/Stages", "expect": {"screen": "stage_select",
			"visible": "Tile_" + P4Worlds.short_id(s0)}, "timeout_s": 20.0},
		{"id": "kf_tile", "do": "kbd_press", "target": "Tile_" + P4Worlds.short_id(s0), "expect": {"screen": "mission_panel",
			"visible": "Buttons/Start"}, "timeout_s": 15.0},
		{"id": "kf_start", "do": "kbd_press", "target": "Buttons/Start", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run"},
			"check": {"stage": s0}, "timeout_s": 40.0},
		{"id": "kf_puzzle_hat", "do": "probe", "probe": "hat", "want": {"where": "puzzle", "same_as": "bought"}, "timeout_s": 5.0},
		{"id": "kf_puzzle_guide", "do": "kbd_press", "target": "Guide", "expect": {"screen": "learning_guide"}, "timeout_s": 20.0},
		{"id": "kf_puzzle_guide_stage", "do": "probe", "probe": "guide_stage", "want": {"stage_id": s0}, "timeout_s": 5.0},
		{"id": "kf_puzzle_guide_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run"},
			"timeout_s": 20.0},
	])
	var built: Array = kbd_build(w0, s0)
	if built.is_empty():
		return []
	s.append_array(built)
	s.append_array(_puzzle_tail("kf", "kbd_press"))
	# 끝: 옷장 다른 칸을 키보드로 고른 뒤에도 초점이 남는가(칸 단추가 다시 만들어지며 초점이 사라지면 ④ — CD-P6-10)
	s.append_array([
		{"id": "kf_end_pause", "do": "kbd_press", "target": "TopBar/Pause", "expect": {"screen": "pause", "visible": "ToMain"}, "timeout_s": 10.0},
		{"id": "kf_end_main", "do": "kbd_press", "target": "ToMain", "expect": {"screen": "main_menu"}, "timeout_s": 40.0},
		{"id": "kf_end_map", "do": "kbd_press", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
		{"id": "kf_end_cs", "do": "kbd_press", "target": "TopBar/Character", "expect": {"screen": "character_status"}, "timeout_s": 20.0},
		{"id": "kf_end_wardrobe", "do": "kbd_press", "target": "Tab_wardrobe", "expect": {"visible": "Slots"}, "timeout_s": 10.0},
		{"id": "kf_end_slot", "do": "kbd_press", "target": "Slot_body_color", "expect": {"visible": "Tiles"}, "timeout_s": 10.0},
		{"id": "kf_slot_focus", "do": "probe", "probe": "focus", "want": {"owner": true}, "timeout_s": 2.0},
		{"id": "kf_end_cs_esc", "do": "key", "key": "ESCAPE", "expect": {"screen": "world_map"}, "timeout_s": 20.0},
	])
	return s


## 키보드 해답(팔레트 ↑↓ Enter — 커서 자리에 넣기): 기준 해답 main이 **평평한 문장 블록 줄**(감싸기·식·칩 값 바꾸기 없음 — 미리 채운 값 그대로)이고
## 시작 프로그램·함수·변수가 없는 스테이지만. 그 밖이면 빈 목록(대본이 키보드 편집 길을 모름 — 메모 N-D: 칩·감싸기 키보드 몸통은 P5 w<n>_kbd 몫)
static func kbd_build(w: Dictionary, stage_id: String) -> Array:
	var d: Dictionary = P4Worlds.stage_data(w, stage_id)
	var ref: Dictionary = P4Worlds.reference_program(d)
	if ref.is_empty() or not (ref.get("functions", []) as Array).is_empty() or not (ref.get("variables", []) as Array).is_empty():
		return []
	var starter: Dictionary = d.get("starter_program", {}) as Dictionary if d.get("starter_program", null) is Dictionary else {}
	if not (starter.get("main", []) as Array).is_empty():
		return []
	var defs: Dictionary = P4Worlds.block_defs()
	var out: Array = []
	var main: Array = ref.get("main", []) as Array
	for k: int in range(main.size()):
		var n: Dictionary = main[k] as Dictionary
		var bid: String = String(n.get("block_id", ""))
		if P4Worlds.count_nodes(n) != 1 or not _defaults_match(defs.get(bid, {}) as Dictionary, n.get("params", {}) as Dictionary):
			return []
		out.append({"id": "kf_b%02d_%s" % [k + 1, bid], "do": "kbd_tile", "block": bid,
			"expect": {"count": {"under": "List_main", "name": "Head", "n": k + 1, "exact": true}}, "timeout_s": 10.0})
	return out


## 블록 정의의 입력 기본값(또는 입력 한도 하나뿐)과 해답 값이 같은가 — 칩을 바꾸지 않아도 되는가
static func _defaults_match(def: Dictionary, params: Dictionary) -> bool:
	for inp: Variant in (def.get("inputs", []) as Array):
		var id: Dictionary = inp as Dictionary
		var nm: String = String(id.get("name", id.get("input_id", "")))
		if params.has(nm) and str(params[nm]) != str(id.get("default", params[nm])):
			return false
	return true


# ================================================================================================ BUG-0064 실측(모든 월드 허브 · 첫 스테이지 퍼즐)
static func boko_sep(ws: Array[Dictionary]) -> Array:
	var s: Array = [
		{"id": "bs_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0},
		{"id": "bs_map", "do": "click", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
	]
	for w: Dictionary in ws:
		var wid: String = String(w["id"])
		var p: String = "bs_" + P4Worlds.short_id(wid)
		var s0: String = first_stage(w)
		s.append_array(P4Worlds._select_tag(p + "_hub", wid))
		s.append_array([
			{"id": p + "_hub_enter", "do": "click", "target": "Buttons/Enter", "expect": {"screen": "explore_hud"}, "timeout_s": 60.0},
			{"id": p + "_hub_shot", "do": "shot", "name": p + "_hub"},
			{"id": p + "_hub_sep", "do": "boko_sep", "where": "hub", "world": wid, "timeout_s": 240.0},
			{"id": p + "_hub_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
		])
		if s0 == "":
			continue
		s.append_array(P4Worlds._board_steps(p + "_pz", wid, s0))
		s.append_array([
			{"id": p + "_pz_start", "do": "click", "target": "Buttons/Start", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run"},
				"check": {"stage": s0}, "timeout_s": 40.0},
			{"id": p + "_pz_shot", "do": "shot", "name": p + "_puzzle"},
			{"id": p + "_pz_sep", "do": "boko_sep", "where": "puzzle", "world": wid, "timeout_s": 240.0},
			{"id": p + "_pz_pause", "do": "click", "target": "TopBar/Pause", "expect": {"screen": "pause", "visible": "ToMain"}, "timeout_s": 10.0},
			{"id": p + "_pz_main", "do": "click", "target": "ToMain", "expect": {"screen": "main_menu"}, "timeout_s": 40.0},
			{"id": p + "_pz_map", "do": "click", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0},
		])
	return s
