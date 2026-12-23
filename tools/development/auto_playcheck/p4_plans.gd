extends RefCounted
## [AUTO-P4-01 대본 — class_name 없음, preload로 쓴다] 걸음 = {"id", "do": wait|click|drag|key|walk_to|shot|set_value|ux|kbd_press, "target"(이름 경로 조각 —
## "last:<아래 조각>><이름>" = 그 아래에서 그 이름의 **마지막** 보이는 컨트롤), "to"(끌어 놓을 곳), "to_offset"([x, y] — 음수 = 오른쪽·아래 끝에서),
## "at"(click — 대상 안 누를 자리, to_offset과 같은 꼴 · 없으면 가운데), "key", "repeat"(click — 같은 대상을 n번 · "until" 기대가 오면 멈춤),
## "unless"(click — 이 기대가 이미 맞으면 누르지 않고 넘어감), "expect"({"screen"}·{"visible"}·
## {"not_visible"}·{"count": {"under", "name", "n"}}·{"text": {"under", "key"}}·{"focus": 허브 상호작용 대상 id}·{"variation": {"target", "is"}}), "timeout_s", "fault_at"(고장 시험이 고장을 넣을 걸음),
## "check"(P4-FT ⑥ — 기대가 맞은 뒤 값·목적지: {"stage": 들어간 퍼즐 stage_id} · {"reward": {"stars": n}} — 보상 화면에 그려진 별·코인·XP·끈기, p4_flow.check_values),
## walk_to = {"npc": 대상 id, "marker": 허브 마커 이름}(키보드 W·A·S·D로 그 NPC가 상호작용 대상이 될 때까지 걷기 — p4_flow.walk_to),
## shot = {"name"}(지금 화면 그림을 그 이름으로 한 장 — 시연 기록)}. 대상은 **화면에 보이는 이름**(노드 이름)으로만 — 대본은 화면 코드가 아니라 사람이
## 보는 길을 적는다.
## 대본: `p3_shell`(P4-D — 메뉴·시험 씬·견본 퍼즐·일시정지) · **월드 대본**(P5-D — p4_worlds.gd: 월드 데이터에서 만든다, 고정 목록 없음):
##   `w<n>_full` = map.order n번째 월드 처음부터 끝까지(n = 1: 빈 저장 첫 실행부터 — `--save=empty` · n ≥ 2: 앞 월드를 모두 끝낸 저장 —
##   `--save=worlds_done:<n-1>`, 메인 메뉴 「월드맵」에서 시작) · `all_worlds` = 모든 월드를 한 실행으로(빈 저장 → 마지막 월드 끝 화면 → 월드맵).
##   (P5-I2) `w<n>_kbd` = `w<n>_full`과 같되 「변수 만들기」를 마우스 대신 키보드(Tab으로 닿아 Enter — p4_flow.kbd_press)로 — 키보드 대리 점검 갈래
##   (Core 0.2.2 RB-01 길 · 닿지 못하면 ④ not_found "keyboard: Tab never reached"). 대본 목록(plans)에는 넣지 않는다(변수 월드에서만 뜻이 있다).
##   (P6-I0) `p6_tour` · `p6_menu` · `p6_kbd` = 단계 1b 새 화면·연결 대리 점검(p6_plans.gd — 걸음 tool_setup·time_skip·hold·kbd_hold·walk_pick·probe = p6_steps.gd).
##   (0.4.0) `st_make` · `st_again` = 스튜디오를 껐다 켜며 걷기(st_plans.gd — 걸음 st_steps.gd, 런처 run_studio_walk.sh).
##   루트 = `--module-root=res://modules`(실제 모듈 — 런처 run_p4_flow.sh 기본). W1 길은 P4-I2 w1_full과 같은 규칙으로 데이터에서 다시 만든다.
## 견본 퍼즐 = 개발 인수 `--module-root=res://tests/fixtures/modules/p3_engine`(engine_lab.s01 — 기준 해답 앞으로·점프·점프·앞으로).

const P4Worlds = preload("res://tools/development/auto_playcheck/p4_worlds.gd")
const P6Plans = preload("res://tools/development/auto_playcheck/p6_plans.gd")
const StPlans = preload("res://tools/development/auto_playcheck/st_plans.gd")
const FIXED_PLANS: PackedStringArray = ["p3_shell", "all_worlds"]
const WORLD_PLAN_PREFIX: String = "w"
const WORLD_PLAN_SUFFIX: String = "_full"
const KBD_PLAN_SUFFIX: String = "_kbd"
## p3_shell 견본 퍼즐(시험 씬 「견본」 단추가 여는 곳 — ⑥ 목적지 확인)
const SAMPLE_STAGE: String = "engine_lab.s01"


## 대본 이름 목록(월드 대본 수 = 실제 월드 수)
static func plans() -> PackedStringArray:
	var out := PackedStringArray(FIXED_PLANS)
	for i: int in range(P4Worlds.worlds().size()):
		out.append("%s%d%s" % [WORLD_PLAN_PREFIX, i + 1, WORLD_PLAN_SUFFIX])
	out.append_array(P6Plans.PLANS)
	out.append_array(StPlans.PLANS)
	return out


## w<n>_full → n(아니면 0)
static func world_index(plan_name: String) -> int:
	if not plan_name.begins_with(WORLD_PLAN_PREFIX) or not plan_name.ends_with(WORLD_PLAN_SUFFIX):
		return 0
	var mid: String = plan_name.substr(WORLD_PLAN_PREFIX.length(), plan_name.length() - WORLD_PLAN_PREFIX.length() - WORLD_PLAN_SUFFIX.length())
	return mid.to_int() if mid.is_valid_int() else 0


static func plan(plan_name: String) -> Array:
	if plan_name == "p3_shell":
		return p3_shell()
	if plan_name == "all_worlds":
		return P4Worlds.all_worlds()
	if StPlans.owns(plan_name):           # (0.4.0) 스튜디오(st_plans.gd)
		return StPlans.plan(plan_name)
	if P6Plans.owns(plan_name):           # (P6-I0) 단계 1b 새 화면 대리 점검(p6_plans.gd)
		return P6Plans.plan(plan_name)
	if plan_name.begins_with(WORLD_PLAN_PREFIX) and plan_name.ends_with(KBD_PLAN_SUFFIX):
		var k: int = world_index(plan_name.trim_suffix(KBD_PLAN_SUFFIX) + WORLD_PLAN_SUFFIX)
		return P4Worlds.world_plan(k, P4Worlds.MODULES_ROOT, true) if k > 0 else []
	var n: int = world_index(plan_name)
	return P4Worlds.world_plan(n) if n > 0 else []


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
