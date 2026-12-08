extends RefCounted
## [AUTO-P4-01 대본 — class_name 없음, preload로 쓴다] 걸음 = {"id", "do": wait|click|drag|key, "target"(이름 경로 조각), "to"(끌어 놓을 곳),
## "to_offset"([x, y] — 음수 = 오른쪽·아래 끝에서), "key", "expect"({"screen"}·{"visible"}·{"count": {"under", "name", "n"}}), "timeout_s",
## "fault_at"(고장 시험이 고장을 넣을 걸음)}. 대상은 **화면에 보이는 이름**(노드 이름)으로만 — 대본은 화면 코드가 아니라 사람이 보는 길을 적는다.
## **지금 있는 화면**(P4 단계 2 — 메인 메뉴 · 시험 씬 · 퍼즐 · 일시정지)으로 만든 대본 `p3_shell` 하나. 월드맵 → 허브 → NPC → 미션 → 보상 →
## 다음의 W1 전체 대본(`w1_full`)은 그 화면이 생기는 단계 3·4에 P4-I가 같은 꼴로 더한다(PHASE4_STEP2_BRIEF §4.3 — 실제 W1 실행은 단계 4).
## 견본 퍼즐 = 개발 인수 `--module-root=res://tests/fixtures/modules/p3_engine`(engine_lab.s01 — 기준 해답 앞으로·점프·점프·앞으로).

const PLANS: PackedStringArray = ["p3_shell"]


static func plan(plan_name: String) -> Array:
	match plan_name:
		"p3_shell":
			return p3_shell()
	return []


## 메뉴 → 시험 씬 → 견본 퍼즐 → 팔레트에서 블록 넷을 끌어 놓기 → 실행 → 성공 배너 → Esc(일시정지) → 메인 메뉴로
static func p3_shell() -> Array:
	var steps: Array = [
		{"id": "menu", "do": "wait", "expect": {"screen": "main_menu"}, "timeout_s": 60.0},
		{"id": "open_test_scene", "do": "click", "target": "TestScene", "expect": {"visible": "OpenSample"}, "timeout_s": 30.0,
			"fault_at": true},
		{"id": "open_puzzle", "do": "click", "target": "OpenSample", "expect": {"screen": "coding_editor", "visible": "ControlBar/Run",
			"count": {"under": "List_main", "name": "Head", "n": 0, "exact": true}}, "timeout_s": 40.0},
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
