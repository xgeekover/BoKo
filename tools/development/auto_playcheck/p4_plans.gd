extends RefCounted
## [AUTO-P4-01 대본 — class_name 없음, preload로 쓴다] 걸음 = {"id", "do": wait|click|drag|key|walk_to|shot, "target"(이름 경로 조각 —
## "last:<아래 조각>><이름>" = 그 아래에서 그 이름의 **마지막** 보이는 컨트롤), "to"(끌어 놓을 곳), "to_offset"([x, y] — 음수 = 오른쪽·아래 끝에서),
## "at"(click — 대상 안 누를 자리, to_offset과 같은 꼴 · 없으면 가운데), "key", "repeat"(click — 같은 대상을 n번 · "until" 기대가 오면 멈춤),
## "unless"(click — 이 기대가 이미 맞으면 누르지 않고 넘어감), "expect"({"screen"}·{"visible"}·
## {"not_visible"}·{"count": {"under", "name", "n"}}·{"text": {"under", "key"}}·{"focus": 허브 상호작용 대상 id}·{"variation": {"target", "is"}}), "timeout_s", "fault_at"(고장 시험이 고장을 넣을 걸음),
## "check"(P4-FT ⑥ — 기대가 맞은 뒤 값·목적지: {"stage": 들어간 퍼즐 stage_id} · {"reward": {"stars": n}} — 보상 화면에 그려진 별·코인·XP·끈기, p4_flow.check_values),
## walk_to = {"npc": 대상 id, "marker": 허브 마커 이름}(키보드 W·A·S·D로 그 NPC가 상호작용 대상이 될 때까지 걷기 — p4_flow.walk_to),
## shot = {"name"}(지금 화면 그림을 그 이름으로 한 장 — 시연 기록)}. 대상은 **화면에 보이는 이름**(노드 이름)으로만 — 대본은 화면 코드가 아니라 사람이
## 보는 길을 적는다.
## 대본: `p3_shell`(P4-D — 메뉴·시험 씬·견본 퍼즐·일시정지) · **`w1_full`(P4-I2 — CR-D3 · E-4: W1 처음부터 끝까지, SCN-04 창 짝 시험과 같은 길)**.
## 견본 퍼즐 = 개발 인수 `--module-root=res://tests/fixtures/modules/p3_engine`(engine_lab.s01 — 기준 해답 앞으로·점프·점프·앞으로).
## w1_full 루트 = `--module-root=res://modules --module-root=res://tests/fixtures/modules/p4_w2`(W1 + 견본 W2 — s10 「새 섬으로」) · 시작 저장 = 빈 저장(`--save=empty`).

const PLANS: PackedStringArray = ["p3_shell", "w1_full"]
const W1_ID: String = "adventure_island"
const W1_DIR: String = "res://modules/adventure_island"
## p3_shell 견본 퍼즐(시험 씬 「견본」 단추가 여는 곳 — ⑥ 목적지 확인)
const SAMPLE_STAGE: String = "engine_lab.s01"
## w1_full 미션 차례 · 미션을 받는 길: npc = 허브에서 NPC에게 걸어가 E(m01) · npc_here = 미션 끝 도착 자리(그 NPC 앞)에서 바로 E(m02) ·
## board = 허브 HUD 🗺 → 월드맵 W1 → 📋 스테이지 → 그 미션 첫 스테이지 타일 → 미션 패널(m03·m04 — WF-05 길) ·
## map = (이미 월드맵) W1 → 📋 → 타일(m05 — s10 「새 섬으로」 뒤)
const W1_MISSIONS: Array[Dictionary] = [
	{"mission": "m01", "via": "npc", "npc": "adventure_island.npc_lumi", "marker": "NpcLumi", "stages": ["s01", "s02"]},
	{"mission": "m02", "via": "npc_here", "npc": "adventure_island.npc_lumi", "marker": "NpcLumi", "stages": ["s03", "s04", "s05"]},
	{"mission": "m03", "via": "board", "stages": ["s06", "s07", "s08"]},
	{"mission": "m04", "via": "board", "stages": ["s09", "s10"]},
	{"mission": "m05", "via": "map", "stages": ["s11", "s12"]},
]
const W2_UNLOCK_STAGE: String = "s10"
const DIALOGUE_PRESSES: int = 10      # 대사 한 줄 = 「다음」 두 번(글자 다 보이기 + 넘기기) — 상한


static func plan(plan_name: String) -> Array:
	match plan_name:
		"p3_shell":
			return p3_shell()
		"w1_full":
			return w1_full()
	return []


## 메뉴 → 시험 씬 → 견본 퍼즐 → 팔레트에서 블록 넷을 끌어 놓기 → 실행 → 성공 배너 → Esc(일시정지) → 메인 메뉴로
static func p3_shell() -> Array:
	var steps: Array = [
		{"id": "menu", "do": "wait", "expect": {"screen": "main_menu"}, "timeout_s": 60.0},
		{"id": "open_test_scene", "do": "click", "target": "TestScene", "expect": {"visible": "OpenSample"}, "timeout_s": 30.0,
			"fault_at": true},
		{"id": "open_puzzle", "do": "click", "target": "OpenSample", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run",
			"count": {"under": "List_main", "name": "Head", "n": 0, "exact": true}}, "check": {"stage": SAMPLE_STAGE}, "timeout_s": 40.0},
		# (P4-FT — D-088 CR-FP3) 첫 실행을 마친 저장엔 본 블록이 없다 → 견본 퍼즐 첫 진입에 새 블록 카드(안내 = 본 기록만, Q-R1 되돌림) — 「알았어!」
		{"id": "new_block_ok", "do": "click", "target": "Box/Ok", "expect": {"not_visible": "NewBlockCard"}, "timeout_s": 15.0},
	]
	var blocks: Array[String] = ["move_forward", "jump", "jump", "move_forward"]
	for i: int in range(blocks.size()):
		steps.append({"id": "block%d_%s" % [i + 1, blocks[i]], "do": "drag", "target": "Tile_" + blocks[i], "to": "List_main",
			"to_offset": [40, -6], "expect": {"count": {"under": "List_main", "name": "Head", "n": i + 1, "exact": true}}, "timeout_s": 10.0})
	steps.append_array([
		{"id": "run", "do": "click", "target": "ControlBar/Run", "expect": {"text": {"under": "Banner", "key": "core.ui.success.header"}},
			"timeout_s": 60.0},
		{"id": "pause", "do": "key", "key": "ESCAPE", "expect": {"screen": "pause"}, "timeout_s": 15.0},
		{"id": "to_menu", "do": "click", "target": "ToMain", "expect": {"screen": "main_menu"}, "timeout_s": 40.0},
	])
	return steps


# ================================================================================================ w1_full
## 새 저장 → 첫 실행(ko · 별명 건너뛰기) → 오프닝 ⏭ → 조작 카드 ✕ → 미션 5개(W1_MISSIONS 길) — 스테이지마다: 새 블록 카드 「좋아!」 →
## (튜토리얼이 실행 끝을 먼저 기다리면 「실행」 먼저) → 팔레트에서 블록(첫 블록 = 끌기, 나머지 = 누르기 — 튜토리얼 스테이지는 코치 구멍 안
## 누르기만) → 숫자 칩 → 말풍선 ± → 닫기 → 「실행」 → 보상 → 주 행동 단추(다음 단계 · 섬으로 · 새 섬으로) → 허브 완료 대사 「다음」 …
## 기준 해답 = 스테이지 JSON의 ★3 해답(읽기만 — 대본을 만들 때). 시작 프로그램이 있으면 그 뒤만 더한다(해답의 앞부분이어야 함).
static func w1_full() -> Array:
	var stages: Dictionary = {}
	for m: Dictionary in W1_MISSIONS:
		for sid: Variant in m["stages"]:
			var d: Dictionary = _read_json("%s/stages/%s.json" % [W1_DIR, sid])
			if d.is_empty():
				return []
			stages[String(sid)] = d
	var steps: Array = [
		{"id": "first_run", "do": "wait", "expect": {"screen": "first_run", "visible": "Locale_ko"}, "timeout_s": 60.0},
		{"id": "first_run_ko", "do": "click", "target": "Locale_ko", "expect": {"screen": "first_run"}, "timeout_s": 10.0, "fault_at": true},
		{"id": "first_run_next", "do": "click", "target": "Next", "expect": {"visible": "NicknameCard"}, "timeout_s": 10.0},
		{"id": "shot_first_run", "do": "shot", "name": "01_first_run"},
		{"id": "first_run_skip", "do": "click", "target": "Buttons/Skip", "expect": {"screen": "cutscene"}, "timeout_s": 60.0},
		{"id": "opening_wait", "do": "wait", "expect": {"visible": "Subtitle"}, "timeout_s": 20.0},
		{"id": "shot_opening", "do": "shot", "name": "02_opening"},
		{"id": "opening_skip", "do": "click", "target": "Skip", "expect": {"screen": "explore_hud", "visible": "Close"}, "timeout_s": 20.0},
		{"id": "shot_hub_first", "do": "shot", "name": "03_hub_first_entry"},
		{"id": "controls_close", "do": "click", "target": "Close", "expect": {"screen": "explore_hud", "not_visible": "Controls"},
			"timeout_s": 10.0},
	]
	var seen: Dictionary = {}           # 지금까지 팔레트에 나온 블록(새 블록 카드 예측 — 처음 보는 블록이면 카드)
	for mi: int in range(W1_MISSIONS.size()):
		var m: Dictionary = W1_MISSIONS[mi]
		var mid: String = String(m["mission"])
		var first: String = String((m["stages"] as Array)[0])
		match String(m["via"]):
			"npc":
				steps.append({"id": mid + "_walk", "do": "walk_to", "npc": m["npc"], "marker": m["marker"], "timeout_s": 60.0})
				steps.append_array(_talk_steps(mid))
			"npc_here":
				steps.append({"id": mid + "_in_front", "do": "wait", "expect": {"screen": "explore_hud", "focus": m["npc"]}, "timeout_s": 10.0})
				steps.append_array(_talk_steps(mid))
			"board":
				steps.append({"id": mid + "_hud_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map"},
					"timeout_s": 40.0})
				steps.append_array(_board_steps(mid, first, false))
			"map":
				steps.append_array(_board_steps(mid, first, true))
		steps.append({"id": mid + "_start", "do": "click", "target": "Buttons/Start", "expect": {"screen": "coding_editor",
			"visible": "ControlBar/Run"}, "check": {"stage": "%s.%s" % [W1_ID, first]}, "timeout_s": 40.0})
		var list: Array = m["stages"]
		for si: int in range(list.size()):
			var sid: String = String(list[si])
			var d: Dictionary = stages[sid]
			steps.append_array(_stage_steps(sid, d, seen))
			if mi == 0 and si == 0:
				steps.append({"id": "shot_s01_reward", "do": "shot", "name": "05_s01_reward"})
			var last: bool = si == list.size() - 1
			if not last:
				steps.append({"id": sid + "_next", "do": "click", "target": "Buttons/Next", "expect": {"screen": "coding_editor",
					"visible": "ControlBar/Run"}, "check": {"stage": "%s.%s" % [W1_ID, String(list[si + 1])]}, "timeout_s": 40.0})
			elif sid == W2_UNLOCK_STAGE:
				steps.append({"id": sid + "_new_world", "do": "click", "target": "Buttons/NewWorld", "expect": {"screen": "world_map",
					"visible": "Tag_robo_factory"}, "timeout_s": 40.0})
				steps.append({"id": "shot_next_island", "do": "shot", "name": "07_next_island_card"})
			else:
				steps.append({"id": sid + "_mission_end", "do": "click", "target": "Buttons/MissionEnd", "expect": {"screen": "dialogue"},
					"timeout_s": 40.0})
				steps.append({"id": mid + "_outro", "do": "click", "target": "Next", "repeat": DIALOGUE_PRESSES,
					"until": {"screen": "explore_hud"}, "expect": {"screen": "explore_hud"}, "timeout_s": 20.0})
				steps.append({"id": "shot_hub_after_" + mid, "do": "shot", "name": "06_hub_after_" + mid})
	steps.append({"id": "end_hud_map", "do": "click", "target": "TopRight/WorldMap", "expect": {"screen": "world_map",
		"visible": "Tag_robo_factory"}, "timeout_s": 40.0})
	steps.append({"id": "shot_end_map", "do": "shot", "name": "99_world_map_end"})
	return steps


## NPC 앞에서 E → 수락 대사 「다음」 끝까지 → 미션 패널
static func _talk_steps(mid: String) -> Array:
	return [
		{"id": mid + "_talk", "do": "key", "key": "E", "expect": {"screen": "dialogue"}, "timeout_s": 10.0},
		{"id": mid + "_intro", "do": "click", "target": "Next", "repeat": DIALOGUE_PRESSES, "until": {"screen": "mission_panel"},
			"expect": {"screen": "mission_panel", "visible": "Buttons/Start"}, "timeout_s": 20.0},
	]


## 월드맵: (select_w1 — W1 태그가 골라져 있지 않을 때만 누름: 골라진 태그를 다시 누르면 그 섬에 들어가 버린다) → 📋 스테이지 → 그 타일 → 미션 패널.
## 허브 HUD에서 온 월드맵은 지금 섬(W1)이 골라져 있다. s10 「새 섬으로」 뒤는 화면이 고른 섬 그대로 확인(unless — 골라진 태그 = SelectedButton)
static func _board_steps(mid: String, first_stage: String, select_w1: bool) -> Array:
	var out: Array = []
	if select_w1:
		var picked: Dictionary = {"variation": {"target": "Tag_adventure_island", "is": "SelectedButton"}}
		out.append({"id": mid + "_tag_w1", "do": "click", "target": "Tag_adventure_island", "unless": picked,
			"expect": {"screen": "world_map", "visible": "Buttons/Stages", "variation": picked["variation"]}, "timeout_s": 15.0})
	out.append_array([
		{"id": mid + "_stages", "do": "click", "target": "Buttons/Stages", "expect": {"screen": "stage_select", "visible": "Tile_" + first_stage},
			"timeout_s": 20.0},
		{"id": mid + "_tile", "do": "click", "target": "Tile_" + first_stage, "expect": {"screen": "mission_panel", "visible": "Buttons/Start"},
			"timeout_s": 15.0},
	])
	return out


## 퍼즐 한 판: 카드 → (튜토리얼 실행 먼저) → 블록 → 칩 값 → 실행 → 보상 화면
static func _stage_steps(sid: String, d: Dictionary, seen: Dictionary) -> Array:
	var out: Array = []
	var palette: Array = ((d.get("palette", {}) as Dictionary).get("blocks", []) as Array)
	var fresh: bool = false
	for b: Variant in palette:
		if not seen.has(String(b)):
			fresh = true
			seen[String(b)] = true
	var tutorial: Array = d.get("tutorial", []) if d.get("tutorial", null) is Array else []
	if fresh:
		out.append({"id": sid + "_card_ok", "do": "click", "target": "Box/Ok", "expect": {"not_visible": "NewBlockCard"},
			"timeout_s": 15.0})
	var starter: Array = []
	var sp: Variant = d.get("starter_program", null)
	if sp is Dictionary:
		starter = (sp as Dictionary).get("main", []) as Array
	var program: Array = _reference_main(d)
	var count: int = starter.size()
	if not tutorial.is_empty() and String((tutorial[0] as Dictionary).get("advance_on", "")) == "run_finished":
		# 코치 첫 단계가 실행 끝을 기다린다(s02 — 시작 프로그램 그대로 실행해 보기, Q-P4-16: 실패 패널 없이 다음 단계)
		out.append({"id": sid + "_try_run", "do": "click", "target": "ControlBar/Run", "expect": {"text": {"under": "CoachOverlay",
			"key": String((tutorial[1] as Dictionary).get("text_key", ""))}}, "timeout_s": 60.0})
	for i: int in range(starter.size(), program.size()):
		var node: Dictionary = program[i]
		var bid: String = String(node.get("block_id", ""))
		var use_drag: bool = tutorial.is_empty() and i == starter.size()
		count += 1
		var add: Dictionary = {"id": "%s_b%02d_%s" % [sid, count, bid], "target": "Tile_" + bid,
			"expect": {"count": {"under": "List_main", "name": "Head", "n": count, "exact": true}}, "timeout_s": 10.0}
		if use_drag:
			add["do"] = "drag"
			add["to"] = "List_main"
			add["to_offset"] = [40, -6]
		else:
			add["do"] = "click"
		out.append(add)
		var params: Dictionary = node.get("params", {}) if node.get("params", null) is Dictionary else {}
		var steps_v: int = int(params.get("steps", 1))
		if params.has("steps") and steps_v > 1:
			out.append({"id": "%s_b%02d_chip" % [sid, count], "do": "click", "target": "last:List_main>Chip_steps",
				"expect": {"visible": "ParamPopover/Panel"}, "timeout_s": 10.0})
			out.append({"id": "%s_b%02d_plus" % [sid, count], "do": "click", "target": "Step1", "repeat": steps_v - 1,
				"expect": {"text": {"under": "ParamPopover/Panel", "key": str(steps_v)}}, "timeout_s": 10.0})
			out.append({"id": "%s_b%02d_close" % [sid, count], "do": "click", "target": "ParamPopover/Catcher", "at": [12, 12],
				"expect": {"not_visible": "ParamPopover/Panel"}, "timeout_s": 10.0})
	out.append({"id": sid + "_run", "do": "click", "target": "ControlBar/Run", "expect": {"screen": "reward", "visible": "Buttons"},
		"check": {"reward": {"stars": 3}}, "timeout_s": 90.0})                   # ★3 기준 해답 → 그려진 별 3 · 코인·XP 카드 = 그 보상
	return out


static func _reference_main(d: Dictionary) -> Array:
	for sol: Variant in d.get("reference_solutions", []):
		var s: Dictionary = sol as Dictionary
		var ex: Dictionary = s.get("expect", {}) as Dictionary
		if bool(ex.get("success", false)) and int(ex.get("stars", 0)) == 3:
			return ((s.get("program", {}) as Dictionary).get("main", []) as Array)
	return []


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v as Dictionary if v is Dictionary else {}
