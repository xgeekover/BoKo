extends RefCounted
## [AUTO-P4-01 월드 대본 — class_name 없음, preload로 쓴다] P5-D(PHASE5_STEP3_BRIEF 3절): 대본을 **월드 데이터에서** 만든다 — 월드·미션·스테이지·
## NPC 고정 목록 없음. 읽기만 하는 것: 모듈 루트(기본 res://modules)의 manifest.json(content_kind = world) · world.json(map.order · unlock ·
## completion · hub.intro_cutscene · npcs[].hub_anchor · missions[] 차례·npc_id·stage_ids·outro_keys) · stages/<id>.json(palette · starter_program ·
## tutorial · hints · reference_solutions의 ★3 해답) · Core 블록 표 core/data/blocks/blocks.json(입력·칸·기본값) · ProgramModel.AUTOFILL·FUNC_LABELS
## (편집 모델이 새 블록에 미리 채우는 값 — 다시 쓰지 않고 그 상수를 읽는다).
## 구간(segment) = 월드 하나: 들어가기(첫 실행 — 1번 월드 · 메인 메뉴 「월드맵」 — 혼자 돌리는 2번 이후 · 앞 구간 끝 월드맵 — 이어 돌리기) →
##   (오프닝이 있으면 ⏭) → 조작 카드 ✕ → 미션마다 받는 길(아래) → 「시작!」 → 스테이지마다 해답 만들기 → 「실행」 → 보상(⑥ 별·코인·XP 그린 값) →
##   주 행동(다음 단계 · 새 섬 보기 — 이 스테이지로 다른 월드가 열리면 · 섬으로 — 미션 끝) → 월드 완료 흐름(completion.cutscene·finale을 선언한 월드:
##   NPC 완료 대사 → 완료 컷신 ⏭ → (finale) 끝 화면 값 확인 → 「월드맵」) → 월드맵에서 그 섬 카드에 그려진 별·진행 확인.
## 미션 받는 길(데이터에서 정함 — W1에서 P4-I2가 손으로 고른 길과 같은 규칙): 월드 첫 미션 = 그 NPC(hub_anchor)에게 걸어가 E · 앞 미션과 NPC가 같고
##   허브 완료 대사로 끝났으면 그 자리에서 E · 앞 스테이지가 「새 섬 보기」(월드맵)로 끝났으면 월드맵 → 그 섬 → 📋 → 타일 · 그 밖 = HUD 🗺 → 📋 → 타일
##   (허브 걷기 길 찾기를 도구에 넣지 않는다 — N-I2-09).
## 해답 만들기(사람 손 길 — 편집기 ED-CUR 삽입 커서 규칙 CODING_ENGINE 3.3절): 블록 = 팔레트 타일 누르기(튜토리얼 없는 스테이지 main 첫 블록 = 끌기) ·
##   감싸는 블록 안 = 커서가 저절로(ED-CUR2) · else·함수 몸 = 그 빈 자리 누르기 · 감싸는 블록 다음 형제 = 그 블록 머리 누르기(선택 → 커서 = 바로 뒤) ·
##   빈 식 칸(◇) = 감지·식 타일 누르기(ED-CUR3·4 — 커서가 앞순서로 옮겨 간다) · 미리 채운 값(AUTOFILL)이나 숫자 칩 자리의 식 = **칩 누르기 → 말풍선이
##   열린 채 값 블록 타일 누르기**(P5-I2 — Core 0.2.1 CD-2 "칩 고르기 = 그 칩 자리가 삽입 대상" · D-103 ③ "말풍선이 열린 채 값 블록 = 그 칩 자리":
##   전에는 끌기만 있어 끌기 + 표시 drag_only였다 — P5-F1 대본 요청) · 숫자 = 칩 → 말풍선 ± → 닫기 · 함수 = 「함수 만들기」 → 그 몸 빈 자리 ·
##   변수 = 프리셋 아니면 「변수 만들기」. 튜토리얼 스테이지 = 코치 구멍 안 누르기만(칩 값은 코치가 프로그램 영역을 밝힐 때까지 미룬다 → 말풍선 「다음」).
## 월드맵 카드 ⑥(P5-I2 RB-03): 들어가기 전(번 별 0) · 미션 사이에 월드맵으로 갈 때마다(일부만 깬 진행 — 번 별 ≠ 최대 별) · 월드 끝(다 깸).
## 걸음 대상 "prog:<main|functions>/#<n>/List_<칸>/#<n>/Head/Chip_<입력>…" = 프로그램 영역의 그 자리 블록(p4_flow.prog_target — 화면에 보이는
##   차례 그대로). 기대 = 블록 머리 수(정확히) + 그 자리 블록 종류(block_id) — 블록이 **어디에** 들어갔는지까지 본다.

const MODULES_ROOT: String = "res://modules"
const BLOCKS_FILE: String = "res://core/data/blocks/blocks.json"
const DIALOGUE_PRESSES: int = 10      # 대사 한 줄 = 「다음」 두 번(글자 다 보이기 + 넘기기) — 상한
const HEAD_AT: Array = [10, 20]       # 블록 머리 누를 자리(왼쪽 여백 — 칩·식 칸을 피한다)
const ROOT_LIST: Dictionary = {"main": "List_main", "functions": "List_functions"}
const ROOT_SPEC: Dictionary = {"main": "prog:main", "functions": "prog:functions"}
## 칩 말풍선(숫자 · 칩 자리 식 넣기 — P5-I2 탭 길)
const POPOVER_PANEL: String = "ParamPopover/Panel"
## (P6-D — D-105 Q-I2-2 · 조사 구조 표 31) 말풍선이 열린 채 값 블록 타일을 누르려는데 말풍선 패널이 그 타일을 덮고 사람 길(닫기 → 팔레트 넘김 →
## 칩 다시)로도 패널 밖 자리가 없음 = **④ not_found 판정**(전에는 표시 `tap_blocked` + 끌기 — P5-I2 관찰). 탭만 쓰는 아이(페르소나 A)의 길이 막힌 것
const TAP_BLOCKED_REASON: String = "tap_blocked: chip popover panel covers the value tile in the palette and no reposition frees it (no tap path — D-105 Q-I2-2)"


# ================================================================================================ 데이터 읽기
static func read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v as Dictionary if v is Dictionary else {}


## 등록 월드(manifest content_kind = world) — map.order 차례. 항목 = {id, dir, order, world, manifest}
static func worlds(root: String = MODULES_ROOT) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: String in DirAccess.get_directories_at(root):
		var dir: String = root.path_join(d)
		var man: Dictionary = read_json(dir.path_join("manifest.json"))
		if String(man.get("content_kind", "")) != "world":
			continue
		var w: Dictionary = read_json(dir.path_join(String(man.get("world_file", "world.json"))))
		if w.is_empty():
			continue
		var mp: Dictionary = w.get("map", {}) as Dictionary if w.get("map", null) is Dictionary else {}
		out.append({"id": String(man.get("module_id", d)), "dir": dir, "order": int(mp.get("order", 0)), "world": w, "manifest": man})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["order"]) < int(b["order"]))
	return out


static func block_defs() -> Dictionary:
	var out: Dictionary = {}
	for b: Variant in (read_json(BLOCKS_FILE).get("blocks", []) as Array):
		if b is Dictionary:
			out[String((b as Dictionary).get("block_id", ""))] = b
	return out


static func short_id(full_id: String) -> String:
	return full_id.get_slice(".", 1) if full_id.contains(".") else full_id


static func stage_data(w: Dictionary, stage_id: String) -> Dictionary:
	return Progress.stage_of(w, stage_id)


## ★3 성공 기준 해답의 프로그램(없으면 빈 사전)
static func reference_program(d: Dictionary) -> Dictionary:
	for sol: Variant in d.get("reference_solutions", []):
		var s: Dictionary = sol as Dictionary
		var ex: Dictionary = s.get("expect", {}) as Dictionary
		if bool(ex.get("success", false)) and int(ex.get("stars", 0)) == 3:
			return s.get("program", {}) as Dictionary
	return {}


static func reference_expect(d: Dictionary) -> Dictionary:
	for sol: Variant in d.get("reference_solutions", []):
		var ex: Dictionary = (sol as Dictionary).get("expect", {}) as Dictionary
		if bool(ex.get("success", false)) and int(ex.get("stars", 0)) == 3:
			return ex
	return {}


static func world_stage_ids(w: Dictionary) -> Array[String]:
	return Progress.ids_of(w)


# ================================================================================================ 진행 흉내(해금 · 완료 — 대본이 기대할 화면을 정한다)
class Progress:
	extends RefCounted
	var ws: Array[Dictionary] = []
	var done: Dictionary = {}           # stage_id → true
	var missions_done: Dictionary = {}
	var worlds_done: Dictionary = {}
	var unlocked: Dictionary = {}       # world_id → true
	var seen: Dictionary = {}           # 팔레트에서 본 블록(새 블록 카드 예측 — ui_state.seen_blocks)
	var tips: Dictionary = {}           # 본 튜토리얼(seen_tips "tutorial:<stage_id>")
	var kbd_make_var: bool = false      # (P5-I2 키보드 갈래) 「변수 만들기」를 마우스 대신 키(Tab → Enter)로

	## (안쪽 클래스는 바깥 static 함수를 부르지 못한다 — 바깥 stage_data·world_stage_ids가 이것을 부른다)
	static func stage_of(w: Dictionary, stage_id: String) -> Dictionary:
		var sid: String = stage_id.get_slice(".", 1) if stage_id.contains(".") else stage_id
		var path: String = String(w["dir"]).path_join("stages/%s.json" % sid)
		if not FileAccess.file_exists(path):
			return {}
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		return v as Dictionary if v is Dictionary else {}

	static func ids_of(w: Dictionary) -> Array[String]:
		var out: Array[String] = []
		for m: Variant in ((w["world"] as Dictionary).get("missions", []) as Array):
			for s: Variant in ((m as Dictionary).get("stage_ids", []) as Array):
				out.append(String(s))
		return out

	func _init(p_ws: Array[Dictionary], worlds_before: int) -> void:
		ws = p_ws
		for i: int in range(mini(worlds_before, ws.size())):
			var w: Dictionary = ws[i]
			for m: Variant in ((w["world"] as Dictionary).get("missions", []) as Array):
				var md: Dictionary = m as Dictionary
				for s: Variant in (md.get("stage_ids", []) as Array):
					done[String(s)] = true
					var d: Dictionary = stage_of(w, String(s))
					for b: Variant in ((d.get("palette", {}) as Dictionary).get("blocks", []) as Array):
						seen[String(b)] = true
					if d.get("tutorial", null) is Array and not (d["tutorial"] as Array).is_empty():
						tips[String(s)] = true
				missions_done[String(md.get("mission_id", ""))] = true
			worlds_done[String(w["id"])] = true
		refresh_unlocks()

	## 요구가 채워진 월드를 열림으로 — 새로 열린 world_id 목록
	func refresh_unlocks() -> Array[String]:
		var fresh: Array[String] = []
		for w: Dictionary in ws:
			var wid: String = String(w["id"])
			if unlocked.has(wid):
				continue
			var u: Variant = (w["world"] as Dictionary).get("unlock", {})
			if met(u as Dictionary if u is Dictionary else {}):
				unlocked[wid] = true
				fresh.append(wid)
		return fresh

	func met(req: Dictionary) -> bool:
		var reqs: Array = req.get("requires", []) as Array if req.get("requires", null) is Array else []
		if reqs.is_empty():
			return true
		var n: int = 0
		for r: Variant in reqs:
			var rd: Dictionary = r as Dictionary if r is Dictionary else {}
			match String(rd.get("type", "")):
				"stage_completed":
					n += 1 if done.has(String(rd.get("stage_id", ""))) else 0
				"mission_completed":
					n += 1 if missions_done.has(String(rd.get("mission_id", ""))) else 0
				"world_completed":
					n += 1 if worlds_done.has(String(rd.get("world_id", ""))) else 0
		return n == reqs.size() if String(req.get("mode", "all")) == "all" else n > 0

	## 이 스테이지를 막 끝낸 뒤 그 월드가 완료되는가(completion.type all_stages · stages_count)
	func world_completes(w: Dictionary) -> bool:
		var wid: String = String(w["id"])
		if worlds_done.has(wid):
			return false
		var c: Dictionary = (w["world"] as Dictionary).get("completion", {}) as Dictionary
		var ids: Array[String] = ids_of(w)
		var n: int = 0
		for s: String in ids:
			n += 1 if done.has(s) else 0
		if String(c.get("type", "all_stages")) == "stages_count":
			return n >= int(c.get("count", ids.size()))
		return n == ids.size()

	func total_stars() -> int:
		return done.size() * 3                 # 대본은 모든 스테이지를 ★3 기준 해답으로 깬다


# ================================================================================================ 대본 입구
## n = map.order 차례 1부터. 혼자 돌리기: n = 1은 빈 저장(첫 실행 화면부터), n ≥ 2는 앞 월드를 모두 끝낸 저장(p4_main --save=worlds_done:<n-1>)
static func world_plan(n: int, root: String = MODULES_ROOT, kbd_make_var: bool = false) -> Array:
	var ws: Array[Dictionary] = worlds(root)
	if n < 1 or n > ws.size():
		return []
	var pr := Progress.new(ws, n - 1)
	pr.kbd_make_var = kbd_make_var
	return segment(ws, n - 1, false, pr)


## 모든 월드를 한 실행으로(빈 저장 → 1번 월드 첫 실행 → … → 마지막 월드 끝 화면 → 월드맵)
static func all_worlds(root: String = MODULES_ROOT) -> Array:
	var ws: Array[Dictionary] = worlds(root)
	var pr := Progress.new(ws, 0)
	var out: Array = []
	for i: int in range(ws.size()):
		var seg: Array = segment(ws, i, i > 0, pr)
		if seg.is_empty():
			return []
		out.append_array(seg)
	return out


# ================================================================================================ 구간 = 월드 하나
static func segment(ws: Array[Dictionary], i: int, chain: bool, pr: Progress) -> Array:
	var w: Dictionary = ws[i]
	var wid: String = String(w["id"])
	var world: Dictionary = w["world"]
	var p: String = "w%d" % (i + 1)
	var hub: Dictionary = world.get("hub", {}) as Dictionary if world.get("hub", null) is Dictionary else {}
	var intro: bool = hub.get("intro_cutscene", null) != null and String(hub.get("intro_cutscene", "")) != ""
	var arrive: Dictionary = {"screen": "cutscene"} if intro else {"screen": "explore_hud", "visible": "Close"}
	var steps: Array = []
	if i == 0 and not chain:
		steps.append_array([
			{"id": "first_run", "do": "wait", "expect": {"screen": "first_run", "visible": "Locale_ko"}, "timeout_s": 60.0},
			{"id": "first_run_ko", "do": "click", "target": "Locale_ko", "expect": {"screen": "first_run"}, "timeout_s": 10.0, "fault_at": true},
			{"id": "first_run_next", "do": "click", "target": "Next", "expect": {"visible": "NicknameCard"}, "timeout_s": 10.0},
			{"id": "shot_first_run", "do": "shot", "name": "01_first_run"},
			{"id": "first_run_skip", "do": "click", "target": "Buttons/Skip", "expect": arrive, "timeout_s": 60.0},
		])
	else:
		if not chain:
			steps.append({"id": p + "_menu", "do": "wait", "expect": {"screen": "main_menu", "visible": "WorldMap"}, "timeout_s": 60.0})
			steps.append({"id": p + "_menu_map", "do": "click", "target": "WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0,
				"fault_at": true})
		steps.append_array(_select_tag(p + "_enter", wid))
		steps.append(_card_step(p + "_enter_card", w, pr))        # (P5-I2 RB-03) 들어가기 전 = 번 별 0 / 최대
		steps.append({"id": p + "_enter", "do": "click", "target": "Buttons/Enter", "expect": arrive, "timeout_s": 60.0})
	if intro:
		steps.append({"id": p + "_intro_wait", "do": "wait", "expect": {"visible": "Subtitle"}, "timeout_s": 20.0})
		steps.append({"id": p + "_shot_intro", "do": "shot", "name": p + "_02_intro"})
		steps.append({"id": p + "_intro_skip", "do": "click", "target": "Skip", "expect": {"screen": "explore_hud", "visible": "Close"},
			"timeout_s": 20.0})
	steps.append({"id": p + "_shot_hub_first", "do": "shot", "name": p + "_03_hub_first_entry"})
	steps.append({"id": p + "_controls_close", "do": "click", "target": "Close", "expect": {"screen": "explore_hud", "not_visible": "Controls"},
		"timeout_s": 10.0})
	var npc_marker: Dictionary = {}
	for n: Variant in (world.get("npcs", []) as Array):
		npc_marker[String((n as Dictionary).get("npc_id", ""))] = String((n as Dictionary).get("hub_anchor", ""))
	var missions: Array = world.get("missions", []) as Array
	var prev_end: String = "enter"          # enter · hub_outro · map
	var prev_npc: String = ""
	var defs: Dictionary = block_defs()
	var hinted: bool = false
	for mi: int in range(missions.size()):
		var m: Dictionary = missions[mi]
		var mid: String = "%s_m%02d" % [p, mi + 1]
		var npc: String = String(m.get("npc_id", ""))
		var sids: Array = m.get("stage_ids", []) as Array
		if sids.is_empty():
			return []
		var first: String = String(sids[0])
		if prev_end == "map":
			steps.append_array(_board_steps(mid, wid, first, _card_step(mid + "_card", w, pr)))
		elif prev_end == "enter" and npc_marker.has(npc):
			steps.append({"id": mid + "_walk", "do": "walk_to", "npc": npc, "marker": npc_marker[npc], "timeout_s": 60.0})
			steps.append_array(_talk_steps(mid))
		elif prev_end == "hub_outro" and npc == prev_npc:
			steps.append({"id": mid + "_in_front", "do": "wait", "expect": {"screen": "explore_hud", "focus": npc}, "timeout_s": 10.0})
			steps.append_array(_talk_steps(mid))
		else:
			steps.append({"id": mid + "_hud_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"},
				"timeout_s": 40.0})
			steps.append_array(_board_steps(mid, wid, first, _card_step(mid + "_card", w, pr)))
		steps.append({"id": mid + "_start", "do": "click", "target": "Buttons/Start", "expect": {"screen": "coding_editor",
			"visible": "ControlBar/Run"}, "check": {"stage": first}, "timeout_s": 40.0})
		for si: int in range(sids.size()):
			var sid: String = String(sids[si])
			var d: Dictionary = stage_data(w, sid)
			if d.is_empty():
				return []
			var sp: String = "%s_%s" % [p, short_id(sid)]
			var hints: Array = d.get("hints", []) as Array if d.get("hints", null) is Array else []
			var tut_here: bool = d.get("tutorial", null) is Array and not (d["tutorial"] as Array).is_empty()
			var hint_here: bool = not hinted and mi >= 1 and not tut_here and hints.size() >= 2
			var built: Array = stage_steps(sp, sid, d, pr, defs, hint_here)
			if built.is_empty():
				return []
			hinted = hinted or hint_here
			steps.append_array(built)
			pr.done[sid] = true
			var last_in_mission: bool = si == sids.size() - 1
			if last_in_mission:
				pr.missions_done[String(m.get("mission_id", ""))] = true
			var completes: bool = pr.world_completes(w)
			var opened: Array[String] = pr.refresh_unlocks()
			if completes:
				pr.worlds_done[wid] = true
			if mi == 0 and si == 0:
				steps.append({"id": sp + "_shot_reward", "do": "shot", "name": sp + "_05_reward"})
			if not opened.is_empty():
				if not last_in_mission:
					return []                     # 미션 가운데서 새 월드가 열리는 꼴 — 지금 데이터에 없다(대본이 이어 갈 길을 모른다)
				steps.append({"id": sp + "_new_world", "do": "click", "target": "Buttons/NewWorld", "expect": {"screen": "world_map",
					"visible": "Tag_" + opened[0]}, "timeout_s": 40.0})
				steps.append({"id": sp + "_shot_new_island", "do": "shot", "name": sp + "_07_new_island_card"})
				prev_end = "map"
			elif not last_in_mission:
				steps.append({"id": sp + "_next", "do": "click", "target": "Buttons/Next", "expect": {"screen": "coding_editor",
					"visible": "ControlBar/Run"}, "check": {"stage": String(sids[si + 1])}, "timeout_s": 40.0})
			else:
				var c: Dictionary = world.get("completion", {}) as Dictionary
				var cut: bool = completes and c.get("cutscene", null) != null and String(c.get("cutscene", "")) != ""
				var finale: bool = completes and bool(c.get("finale", false))
				var has_outro: bool = not (m.get("outro_keys", []) as Array).is_empty()
				var after: Dictionary = {"screen": "explore_hud"}
				if cut:
					after = {"screen": "cutscene"}
				elif finale:
					after = {"screen": "ending"}
				if cut or finale:
					steps.append({"id": sp + "_world_story", "do": "wait", "expect": {"visible": "WorldStory"}, "timeout_s": 10.0})
				steps.append({"id": sp + "_mission_end", "do": "click", "target": "Buttons/MissionEnd",
					"expect": {"screen": "dialogue"} if has_outro else after, "timeout_s": 40.0})
				if has_outro:
					steps.append({"id": mid + "_outro", "do": "click", "target": "Next", "repeat": DIALOGUE_PRESSES, "until": after,
						"expect": after, "timeout_s": 30.0})
				if cut:
					steps.append({"id": mid + "_shot_complete_cutscene", "do": "shot", "name": p + "_08_complete_cutscene"})
					steps.append({"id": mid + "_cutscene_skip", "do": "click", "target": "Skip",
						"expect": {"screen": "ending"} if finale else {"screen": "world_map"}, "timeout_s": 70.0})
				if finale:
					var done_n: int = pr.worlds_done.size()
					steps.append({"id": mid + "_ending", "do": "wait", "expect": {"screen": "ending", "visible": "ToMap"},
						"check": {"ending": {"stars": pr.total_stars(), "done": done_n, "total": ws.size()}}, "timeout_s": 20.0})
					steps.append({"id": mid + "_ux_ending", "do": "ux", "name": p + "_ending"})
					steps.append({"id": mid + "_shot_ending", "do": "shot", "name": p + "_09_ending"})
					steps.append({"id": mid + "_ending_to_map", "do": "click", "target": "ToMap", "expect": {"screen": "world_map"},
						"timeout_s": 40.0})
				if cut or finale:
					prev_end = "map"
				else:
					steps.append({"id": "%s_shot_hub_after_m%02d" % [p, mi + 1], "do": "shot", "name": "%s_06_hub_after_m%02d" % [p, mi + 1]})
					prev_end = "hub_outro"
		prev_npc = npc
	if prev_end != "map":
		steps.append({"id": p + "_end_hud_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"}, "timeout_s": 40.0})
	var n_stages: int = world_stage_ids(w).size()
	steps.append_array(_select_tag(p + "_end", wid))
	steps.append({"id": p + "_end_card", "do": "wait", "expect": {"screen": "world_map", "visible": "CardStars"},
		"check": {"map": {"stars": n_stages * 3, "stars_total": n_stages * 3, "done": n_stages, "total": n_stages}}, "timeout_s": 15.0})
	if i + 1 < ws.size() and pr.unlocked.has(String(ws[i + 1]["id"])):
		steps.append({"id": p + "_end_next_tag", "do": "wait", "expect": {"visible": "Tag_" + String(ws[i + 1]["id"])}, "timeout_s": 10.0})
	steps.append({"id": p + "_ux_end_map", "do": "ux", "name": p + "_world_map_end"})
	steps.append({"id": p + "_shot_end_map", "do": "shot", "name": p + "_99_world_map_end"})
	return steps


## (P5-I2 RB-03) 골라진 섬 카드에 그려진 별 "번/최대"·진행 — 대본 진행 흉내(pr.done — 모든 스테이지 ★3)에서 센 그 월드 값.
## 미션 사이(일부만 깬 진행)에서 보면 번 별 ≠ 최대 별이라 "번 별 대신 최대 별" 꼴 고장을 가른다(월드 끝 카드만으로는 못 가름)
static func _card_step(step_id: String, w: Dictionary, pr: Progress) -> Dictionary:
	var ids: Array[String] = world_stage_ids(w)
	var k: int = 0
	for sid: String in ids:
		if pr.done.has(sid):
			k += 1
	return {"id": step_id, "do": "wait", "expect": {"screen": "world_map", "visible": "CardStars"},
		"check": {"map": {"stars": 3 * k, "stars_total": 3 * ids.size(), "done": k, "total": ids.size()}}, "timeout_s": 15.0}


## 월드맵: 그 섬 이름표가 골라져 있지 않을 때만 누름(골라진 이름표를 다시 누르면 그 섬에 들어가 버린다 — P4-I2) — 골라짐 = SelectedButton
static func _select_tag(step_prefix: String, wid: String) -> Array:
	var picked: Dictionary = {"variation": {"target": "Tag_" + wid, "is": "SelectedButton"}}
	return [{"id": step_prefix + "_tag", "do": "click", "target": "Tag_" + wid, "unless": picked,
		"expect": {"screen": "world_map", "visible": "Buttons/Stages", "variation": picked["variation"]}, "timeout_s": 15.0}]


## 월드맵(그 섬) → (그 섬 카드 ⑥ — card 걸음) → 📋 스테이지 → 미션 첫 스테이지 타일 → 미션 패널(WF-05 길)
static func _board_steps(mid: String, wid: String, first_stage: String, card: Dictionary = {}) -> Array:
	var out: Array = _select_tag(mid, wid)
	if not card.is_empty():
		out.append(card)
	var tile: String = "Tile_" + short_id(first_stage)
	out.append_array([
		{"id": mid + "_stages", "do": "click", "target": "Buttons/Stages", "expect": {"screen": "stage_select", "visible": tile}, "timeout_s": 20.0},
		{"id": mid + "_ux_stage_select", "do": "ux", "name": mid + "_stage_select"},
		{"id": mid + "_tile", "do": "click", "target": tile, "expect": {"screen": "mission_panel", "visible": "Buttons/Start"}, "timeout_s": 15.0},
	])
	return out


## NPC 앞에서 E → 수락 대사 「다음」 끝까지 → 미션 패널
static func _talk_steps(mid: String) -> Array:
	return [
		{"id": mid + "_talk", "do": "key", "key": "E", "expect": {"screen": "dialogue"}, "timeout_s": 10.0},
		{"id": mid + "_intro", "do": "click", "target": "Next", "repeat": DIALOGUE_PRESSES, "until": {"screen": "mission_panel"},
			"expect": {"screen": "mission_panel", "visible": "Buttons/Start"}, "timeout_s": 20.0},
	]


# ================================================================================================ 스테이지 한 판
## 새 블록 카드 → (튜토리얼: 실행 끝 먼저) → (힌트 2·3단계 들르기) → 변수 → 함수 → main → (코치 「다음」) → 「실행」 → 보상 ★3
static func stage_steps(sp: String, sid: String, d: Dictionary, pr: Progress, defs: Dictionary, hint_detour: bool) -> Array:
	var b := Builder.new()
	b.p = sp
	b.defs = defs
	b.kbd_make_var = pr.kbd_make_var
	var palette: Dictionary = d.get("palette", {}) as Dictionary if d.get("palette", null) is Dictionary else {}
	var fresh: bool = false
	for blk: Variant in (palette.get("blocks", []) as Array):
		if not pr.seen.has(String(blk)):
			fresh = true
			pr.seen[String(blk)] = true
	if fresh:
		b.steps.append({"id": sp + "_card_ok", "do": "click", "target": "Box/Ok", "expect": {"not_visible": "NewBlockCard"}, "timeout_s": 15.0})
	var tut: Array = d.get("tutorial", []) as Array if d.get("tutorial", null) is Array else []
	if not pr.tips.has(sid):
		for t: Variant in tut:
			var td: Dictionary = t as Dictionary
			b.coach.append(String(td.get("advance_on", "")))
			b.coach_text.append(String(td.get("text_key", "")))
			var hl: Variant = (td.get("highlight", {}) as Dictionary).get("ui", null) if td.get("highlight", null) is Dictionary else null
			b.coach_hl.append(String(hl) if hl != null else "")
		pr.tips[sid] = true
	b.drag_first = b.coach.is_empty()
	var ref: Dictionary = reference_program(d)
	if ref.is_empty():
		return []
	var starter: Dictionary = d.get("starter_program", {}) as Dictionary if d.get("starter_program", null) is Dictionary else {}
	b.counts["main"] = count_nodes(starter.get("main", []))
	b.counts["functions"] = count_nodes(starter.get("functions", []))
	b.coach_run_first()
	if hint_detour:
		b.hint_detour(d)
	# 변수(프리셋 = 팔레트 preset_variables — 이미 있음) → 함수(시작 프로그램에 없는 것) → main
	var preset: Array = palette.get("preset_variables", []) as Array if palette.get("preset_variables", null) is Array else []
	b.variables(ref.get("variables", []) as Array, preset)
	var have_fn: Dictionary = {}
	for f: Variant in (starter.get("functions", []) as Array):
		have_fn[str(((f as Dictionary).get("params", {}) as Dictionary).get("function_id", ""))] = true
	var fns: Array = ref.get("functions", []) as Array
	var fn_index: int = (starter.get("functions", []) as Array).size()
	for f: Variant in fns:
		var fd: Dictionary = f as Dictionary
		if have_fn.has(str((fd.get("params", {}) as Dictionary).get("function_id", ""))):
			continue
		b.function_def(fn_index, fd)
		fn_index += 1
	var main: Array = ref.get("main", []) as Array
	var smain: Array = starter.get("main", []) as Array
	for k: int in range(smain.size()):
		if k >= main.size() or String((smain[k] as Dictionary).get("block_id", "")) != String((main[k] as Dictionary).get("block_id", "")):
			return []                          # 해답이 시작 프로그램으로 시작하지 않는 꼴 — 대본이 지우기를 모른다
	for k: int in range(smain.size(), main.size()):
		b.statement("main", ROOT_SPEC["main"], k, main[k] as Dictionary, "main", main[k - 1] as Dictionary if k > 0 else {})
	b.coach_settle()
	b.flush()
	if not b.problems.is_empty():
		push_warning("p4_worlds: %s cannot be scripted — %s" % [sid, ", ".join(b.problems)])
		return []
	b.steps.append({"id": sp + "_ux_built", "do": "ux", "name": sp + "_built"})
	b.steps.append({"id": sp + "_run", "do": "click", "target": "ControlBar/Run", "expect": {"screen": "reward", "visible": "Buttons"},
		"check": {"reward": {"stars": 3}}, "timeout_s": 90.0})                       # ★3 기준 해답 → 그려진 별 3 · 코인·XP 카드 = 그 보상
	b.steps.append({"id": sp + "_ux_reward", "do": "ux", "name": sp + "_reward"})
	return b.steps


## 노드 수(블록 머리 수 — 문장·식·미리 채운 값 모두): 사전 = block_id가 있으면 1 + 값 속 노드, 배열 = 합
static func count_nodes(v: Variant) -> int:
	if v is Array:
		var s: int = 0
		for x: Variant in (v as Array):
			s += count_nodes(x)
		return s
	if v is Dictionary:
		var dd: Dictionary = v
		var n: int = 1 if dd.has("block_id") else 0
		for k: Variant in dd.keys():
			if String(k) != "block_id":
				n += count_nodes(dd[k])
		return n
	return 0


# ================================================================================================ 해답 → 사람 손 걸음
class Builder:
	extends RefCounted
	var p: String = ""
	var defs: Dictionary = {}
	var steps: Array = []
	var counts: Dictionary = {"main": 0, "functions": 0}
	var coach: Array[String] = []          # 튜토리얼 단계 advance_on
	var coach_text: Array[String] = []
	var coach_hl: Array[String] = []
	var ci: int = 0                        # 지금 코치 단계
	var deferred: Array = []               # 코치가 프로그램 영역을 가리는 동안 미룬 칩·이름 걸음
	var drag_first: bool = false
	var kbd_make_var: bool = false
	var main_started: bool = false
	var cursor_in_main: bool = true
	var first_var: String = ""
	var seq: int = 0
	var problems: PackedStringArray = PackedStringArray()

	func next_id(what: String) -> String:
		seq += 1
		return "%s_b%02d_%s" % [p, seq, what]

	# ---------------------------------------------------------------- 코치(튜토리얼)
	func coach_active() -> bool:
		return ci < coach.size()

	## 코치가 프로그램 영역 밖을 밝히는 동안(구멍 밖 = 어둠) — 칩·빈 자리·머리는 누를 수 없다
	func blocked() -> bool:
		return coach_active() and coach_hl[ci] != "program_area"

	## 첫 단계가 실행 끝을 기다리면(시작 프로그램 그대로 실행해 보기 — W1 s02, Q-P4-16: 실패 패널 없이 다음 단계) 「실행」 먼저
	func coach_run_first() -> void:
		while coach_active() and coach[ci] == "run_finished":
			var nk: String = coach_text[ci + 1] if ci + 1 < coach.size() else ""
			steps.append({"id": p + "_try_run", "do": "click", "target": "ControlBar/Run",
				"expect": {"text": {"under": "CoachOverlay", "key": nk}} if nk != "" else {"not_visible": "CoachOverlay/Bubble"}, "timeout_s": 60.0})
			ci += 1

	func coach_after(event: String) -> void:
		if coach_active() and coach[ci] == event:
			ci += 1
		coach_settle()

	## 지금 코치 단계가 tap(말풍선 「다음」)이면: 미뤄 둔 칩 값 → 「다음」(구멍 = 프로그램 영역이면 그 안에서 바꾼다)
	func coach_settle() -> void:
		while coach_active() and coach[ci] == "tap":
			flush()
			var nk: String = coach_text[ci + 1] if ci + 1 < coach.size() else ""
			steps.append({"id": "%s_coach_next%d" % [p, ci + 1], "do": "click", "target": "last:CoachOverlay>Next",
				"expect": {"text": {"under": "CoachOverlay", "key": nk}} if nk != "" else {"not_visible": "CoachOverlay/Bubble"}, "timeout_s": 10.0})
			ci += 1

	func flush() -> void:
		steps.append_array(deferred)
		deferred.clear()

	## 칩·이름 고르기 걸음(커서를 옮기지 않음 — 코치가 가리면 미룬다)
	func param(st: Dictionary) -> void:
		if blocked():
			deferred.append(st)
		else:
			steps.append(st)

	## 프로그램 영역 걸음(끌어 놓기 — 블록 수 기대가 차례에 묶여 미룰 수 없다). 코치가 가리면 대본으로 못 만든다(튜토리얼이 그런 길을 요구하지 않아야)
	func area(st: Dictionary) -> void:
		if blocked():
			problems.append("%s needs the program area while the coach covers it" % String(st.get("id", "")))
		steps.append(st)

	## 커서 옮기기 걸음(빈 자리·머리·끝 타일)
	func cursor(target: String, at: Array, expect: Dictionary, what: String) -> void:
		var st: Dictionary = {"id": next_id("cursor_" + what), "do": "click", "target": target, "expect": expect, "timeout_s": 10.0}
		if not at.is_empty():
			st["at"] = at
		area(st)

	# ---------------------------------------------------------------- 블록 표
	func def_of(bid: String) -> Dictionary:
		return defs.get(bid, {}) as Dictionary

	func slots_of(bid: String, kind: String) -> Array[String]:
		var out: Array[String] = []
		for s: Variant in (def_of(bid).get("slots", []) as Array):
			if String((s as Dictionary).get("kind", "")) == kind:
				out.append(String((s as Dictionary).get("name", "")))
		return out

	func is_wrapper(node: Dictionary) -> bool:
		return not node.is_empty() and not slots_of(String(node.get("block_id", "")), "statements").is_empty()

	## 편집 모델이 새 블록에 미리 채우는 식(ProgramModel.AUTOFILL — 칸 → value_number 값)
	static func autofill(bid: String) -> Dictionary:
		return ProgramModel.AUTOFILL.get(bid, {}) as Dictionary

	func int_default(bid: String, input_name: String) -> int:
		for ip: Variant in (def_of(bid).get("inputs", []) as Array):
			var d: Dictionary = ip as Dictionary
			if String(d.get("name", "")) == input_name:
				var lo: int = int(d.get("min", -9999)) if d.get("min", null) != null else -9999
				var hi: int = int(d.get("max", 9999)) if d.get("max", null) != null else 9999
				var dv: int = int(d.get("default", lo)) if d.get("default", null) != null else lo
				return dv if dv >= lo and dv <= hi else lo
		return 0

	func tile_of(node: Dictionary) -> String:
		var bid: String = String(node.get("block_id", ""))
		if bid == "function_call":
			return "Tile_function_call_" + str((node.get("params", {}) as Dictionary).get("function_id", ""))
		return "Tile_" + bid

	func expect_at(root: String, at: String, bid: String) -> Dictionary:
		return {"count": {"under": ROOT_LIST[root], "name": "Head", "n": int(counts[root]), "exact": true}, "block": {"at": at, "id": bid}}

	# ---------------------------------------------------------------- 변수 · 함수
	func variables(ref_vars: Array, preset: Array) -> void:
		var have: Dictionary = {}
		for v: Variant in preset:
			var vd: Dictionary = v as Dictionary
			have[String(vd.get("variable_id", ""))] = true
			if first_var == "":
				first_var = String(vd.get("variable_id", ""))
		for v: Variant in ref_vars:
			var vd: Dictionary = v as Dictionary
			var vid: String = String(vd.get("variable_id", ""))
			if have.has(vid):
				continue
			if int(vd.get("initial", 0)) != 0:
				problems.append("variable %s initial %d has no editor control" % [vid, int(vd.get("initial", 0))])
			# 「변수 만들기」(variables_band — 이름 = 쓰지 않은 첫 그림 이름, 처음 값 0) · (P5-I2 키보드 갈래) Tab으로 닿아 Enter
			if kbd_make_var:
				area({"id": next_id("kbd_make_" + vid), "do": "kbd_press", "target": "MakeVariable", "key": "ENTER",
					"expect": {"visible": "Var_" + vid}, "timeout_s": 10.0})
			else:
				cursor("MakeVariable", [], {"visible": "Var_" + vid}, "make_" + vid)
			var lk: String = String(vd.get("label_key", ""))
			if lk != "":
				var same: Dictionary = {"text": {"under": "Var_" + vid, "key": lk}}
				param({"id": next_id("var_name_" + vid), "do": "click", "target": "Var_" + vid, "unless": same,
					"expect": {"visible": "NamePicker/Panel"}, "timeout_s": 10.0})
				param({"id": next_id("var_pick_" + vid), "do": "click", "target": "Pick_" + lk.replace(".", "_"), "unless": same,
					"expect": same, "timeout_s": 10.0})
			have[vid] = true
			if first_var == "":
				first_var = vid

	## 「함수 만들기」 → (이름이 기본과 다르면 이름 칩 → 고르기) → 몸 빈 자리 → 몸 블록
	func function_def(index: int, fn: Dictionary) -> void:
		var at: String = "%s/#%d" % [ROOT_SPEC["functions"], index]
		counts["functions"] = int(counts["functions"]) + 1
		steps.append({"id": next_id("function_define"), "do": "click", "target": "Tile_function_define",
			"expect": expect_at("functions", at, "function_define"), "timeout_s": 10.0})
		coach_after("block_added")
		var params: Dictionary = fn.get("params", {}) as Dictionary
		var fid: String = str(params.get("function_id", ""))
		var want: String = str(params.get("label_key", ""))
		var k: int = fid.substr(1).to_int()
		var dflt: String = ProgramModel.FUNC_LABELS[k - 1] if k >= 1 and k <= ProgramModel.FUNC_LABELS.size() else ""
		if want != "" and want != dflt:
			param({"id": next_id("fn_name"), "do": "click", "target": at + "/Head/Name_label_key", "expect": {"visible": "NamePicker/Panel"},
				"timeout_s": 10.0})
			param({"id": next_id("fn_pick"), "do": "click", "target": "Pick_" + want.replace(".", "_"), "expect": {"not_visible": "NamePicker/Panel"},
				"timeout_s": 10.0})
		var body: Array = fn.get("body", []) as Array
		for j: int in range(body.size()):
			statement("functions", at + "/List_body", j, body[j] as Dictionary, "other", body[j - 1] as Dictionary if j > 0 else {})
		cursor_in_main = false

	# ---------------------------------------------------------------- 문장
	## list_kind: main(프로그램 첫 목록) · first(감싸는 블록 첫 목록 — 커서가 저절로) · other(else·함수 몸 — 빈 자리 누르기)
	func statement(root: String, list_path: String, index: int, node: Dictionary, list_kind: String, prev: Dictionary) -> void:
		var bid: String = String(node.get("block_id", ""))
		if def_of(bid).is_empty():
			problems.append("unknown block " + bid)
			return
		var at: String = "%s/#%d" % [list_path, index]
		var use_drag: bool = false
		if index == 0:
			if list_kind == "main":
				if drag_first and not main_started:
					use_drag = true
				elif not cursor_in_main:
					cursor("EndTile", [], {}, "main_end")
			elif list_kind == "other":
				cursor(list_path + "/Empty", [], {}, "empty")
		elif is_wrapper(prev):
			cursor("%s/#%d/Head" % [list_path, index - 1], HEAD_AT, {"visible": "SelectionTools"}, "after_" + String(prev.get("block_id", "")))
		if root == "main":
			main_started = true
			cursor_in_main = true
		var fill: Dictionary = autofill(bid)
		counts[root] = int(counts[root]) + 1 + fill.size()
		var st: Dictionary = {"id": next_id(bid), "target": tile_of(node), "expect": expect_at(root, at, bid), "timeout_s": 10.0}
		if use_drag:
			st["do"] = "drag"
			st["to"] = ROOT_SPEC["main"]
			st["to_offset"] = [40, -6]
		else:
			st["do"] = "click"
		steps.append(st)
		coach_after("block_added")
		inputs(root, at, node)
		var state: Dictionary = {}
		for s: Variant in fill.keys():
			state[String(s)] = {"block_id": "value_number", "value": int(fill[s])}
		for s: String in slots_of(bid, "expression"):
			fill_socket(root, at + "/Head/Socket_" + s, node.get(s, null), state.get(s, null))
		var lists: Array[String] = slots_of(bid, "statements")
		for li: int in range(lists.size()):
			var items: Array = node.get(lists[li], []) as Array if node.get(lists[li], null) is Array else []
			for j: int in range(items.size()):
				statement(root, at + "/List_" + lists[li], j, items[j] as Dictionary, "first" if li == 0 else "other",
						items[j - 1] as Dictionary if j > 0 else {})

	## 입력: int = 칩(기본값과 다르면 말풍선 ±) 또는 그 자리에 식(끌어 놓기) · variable_ref = 첫 변수가 아니면 이름 칩 → 고르기
	func inputs(root: String, at: String, node: Dictionary) -> void:
		var bid: String = String(node.get("block_id", ""))
		var params: Dictionary = node.get("params", {}) as Dictionary if node.get("params", null) is Dictionary else {}
		for ip: Variant in (def_of(bid).get("inputs", []) as Array):
			var ipd: Dictionary = ip as Dictionary
			var nm: String = String(ipd.get("name", ""))
			var v: Variant = params.get(nm, null)
			match String(ipd.get("type", "")):
				"int":
					if v is Dictionary:
						expr_into_chip(root, at, nm, v as Dictionary)
					elif v != null and int(v) != int_default(bid, nm):
						param({"id": next_id("%s_%s" % [nm, str(v)]), "do": "set_value", "target": at + "/Head/Chip_" + nm, "value": int(v),
							"timeout_s": 10.0})
				"variable_ref":
					pick_variable(at, nm, str(v) if v != null else "")

	func pick_variable(at: String, nm: String, vid: String) -> void:
		if vid == "" or vid == first_var:
			return
		param({"id": next_id("var_ref"), "do": "click", "target": at + "/Head/Name_" + nm, "expect": {"visible": "NamePicker/Panel"},
			"timeout_s": 10.0})
		param({"id": next_id("var_ref_pick"), "do": "click", "target": "Pick_" + vid.replace(".", "_"), "expect": {"not_visible": "NamePicker/Panel"},
			"timeout_s": 10.0})

	## 숫자 칩 자리에 식(예: 앞으로 가기 칸 수 = 변수) — 탭 길(P5-I2 · Core 0.2.1 CD-2 · D-103 ③): 칩 누르기(말풍선 — 삽입 대상 = 그 칩 자리) →
	## 말풍선이 열린 채 값 블록 타일 누르기 = 그 칩 자리에 들어감(말풍선은 닫힘). 칩 누르기 걸음의 기대 = 말풍선이 열림(블록 수 그대로)
	func expr_into_chip(root: String, at: String, nm: String, v: Dictionary) -> void:
		var rbid: String = String(v.get("block_id", ""))
		var fill: Dictionary = autofill(rbid)
		var child: String = at + "/Head/Socket_input_" + nm + "/*"
		tap_into_chip(root, at + "/Head/Chip_" + nm, child, v, rbid, "%s_into_%s" % [rbid, nm], 1 + fill.size(), at + "/Head/Chip_" + nm)
		expr_body(root, child, v, _state_of(fill), -1)

	## 칩 → 말풍선 → 값 블록 타일(같은 길 — 칩 자리 식 넣기 · 미리 채운 숫자 바꿔 끼우기). added = 블록 머리 수 변화 ·
	## _drag_to = (P6-D부터 쓰지 않음 — 끌기 대체를 걷음) 말풍선 패널이 타일을 덮을 때 0.2.0 끌기 길로 놓던 곳
	func tap_into_chip(root: String, chip: String, child: String, v: Dictionary, rbid: String, what: String, added: int, _drag_to: String) -> void:
		area({"id": next_id(what + "_chip"), "do": "click", "target": chip, "reveal_first": tile_of(v), "expect": {"visible": POPOVER_PANEL},
			"timeout_s": 10.0})
		counts[root] = int(counts[root]) + added
		var ex: Dictionary = expect_at(root, child, rbid)
		ex["not_visible"] = POPOVER_PANEL
		# 말풍선 패널이 그 타일을 덮으면(Compact — 칩이 프로그램 영역 오른쪽 끝) 사람 길(닫기 → 팔레트 넘김 → 칩 다시)을 해 보고, 그래도 덮으면
		# ④ not_found(tap_blocked — P6-D 승격, D-105 Q-I2-2). 끌기로 대신하지 않는다
		area({"id": next_id(what), "do": "click", "target": tile_of(v), "expect": ex, "timeout_s": 10.0,
			"tap_path": {"chip": chip, "reason": TAP_BLOCKED_REASON}})

	## 식 칸 채우기(앞순서): 빈 칸 = 타일 누르기(커서가 그 칸 — ED-CUR2·4) · 미리 채운 value_number = 같으면 칩만, 다르면 그 숫자 칩 누르기 →
	## 말풍선이 열린 채 타일 누르기(바꿔 끼우기 — P5-I2 탭 길, N-F1-02. 전에는 그 칸에 끌어 놓기)
	func fill_socket(root: String, socket: String, ref: Variant, current: Variant) -> void:
		if not (ref is Dictionary):
			return
		var r: Dictionary = ref
		var rbid: String = String(r.get("block_id", ""))
		var cur: Dictionary = current as Dictionary if current is Dictionary else {}
		var child: String = socket + "/*"
		var fill: Dictionary = autofill(rbid)
		var cur_value: int = int_default("value_number", "value")
		if cur.is_empty():
			counts[root] = int(counts[root]) + 1 + fill.size()
			steps.append({"id": next_id(rbid), "do": "click", "target": tile_of(r), "expect": expect_at(root, child, rbid), "timeout_s": 10.0})
		elif String(cur.get("block_id", "")) == rbid and rbid == "value_number":
			cur_value = int(cur.get("value", cur_value))
			fill = {}
		else:
			tap_into_chip(root, child + "/Head/Chip_value", child, r, rbid, rbid + "_swap", fill.size(), socket)
		expr_body(root, child, r, _state_of(fill), cur_value)

	## 식 블록 자신의 값(숫자 칩 · 변수 이름)과 그 안 칸
	func expr_body(root: String, at: String, r: Dictionary, state: Dictionary, cur_value: int) -> void:
		var rbid: String = String(r.get("block_id", ""))
		var params: Dictionary = r.get("params", {}) as Dictionary if r.get("params", null) is Dictionary else {}
		if rbid == "value_number":
			var want: int = int(params.get("value", 0))
			var now: int = cur_value if cur_value != -1 else int_default("value_number", "value")
			if want != now:
				param({"id": next_id("value_%d" % want), "do": "set_value", "target": at + "/Head/Chip_value", "value": want, "timeout_s": 10.0})
		else:
			for ip: Variant in (def_of(rbid).get("inputs", []) as Array):
				var ipd: Dictionary = ip as Dictionary
				if String(ipd.get("type", "")) == "variable_ref":
					var v: Variant = params.get(String(ipd.get("name", "")), null)
					pick_variable(at, String(ipd.get("name", "")), str(v) if v != null else "")
		for s: String in slots_of(rbid, "expression"):
			fill_socket(root, at + "/Head/Socket_" + s, r.get(s, null), state.get(s, null))

	static func _state_of(fill: Dictionary) -> Dictionary:
		var out: Dictionary = {}
		for s: Variant in fill.keys():
			out[String(s)] = {"block_id": "value_number", "value": int(fill[s])}
		return out

	# ---------------------------------------------------------------- 힌트 2·3단계 들르기(UI_UX_SPEC 6.10절 — P5-E2 보조 표시를 실제 데이터로)
	func hint_detour(d: Dictionary) -> void:
		var hints: Array = d.get("hints", []) as Array
		steps.append({"id": p + "_hint_open", "do": "click", "target": "ControlBar/Hint", "expect": {"visible": "HintCard"}, "timeout_s": 10.0})
		steps.append({"id": p + "_hint_more", "do": "click", "target": "last:HintCard>More", "repeat": hints.size() - 1,
			"until": {"not_visible": "last:HintCard>More"}, "expect": {"visible": "HintCard", "not_visible": "last:HintCard>More"}, "timeout_s": 15.0})
		var last: Dictionary = hints[hints.size() - 1] as Dictionary if hints[hints.size() - 1] is Dictionary else {}
		if last.get("reveal_solution_prefix", null) != null and int(last.get("reveal_solution_prefix", 0)) > 0:
			steps.append({"id": p + "_hint_ghosts", "do": "wait", "expect": {"visible": "GhostStrip"}, "timeout_s": 10.0})
		steps.append({"id": p + "_ux_hint_last", "do": "ux", "name": p + "_hint_level%d" % hints.size()})
		steps.append({"id": p + "_shot_hint", "do": "shot", "name": p + "_04_hint_level%d" % hints.size()})
		steps.append({"id": p + "_hint_close", "do": "click", "target": "last:HintCard>Close", "expect": {"not_visible": "HintCard"},
			"timeout_s": 10.0})
