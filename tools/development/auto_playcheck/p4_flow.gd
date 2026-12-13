extends RefCounted
## [자동 대리 점검 AUTO-P4-01 몸통 — class_name 없음, preload로 쓴다] MAN-P4-01(사람 1회 수동 플레이)의 **객관 몫**(Queen D-052·D-073 ·
## PHASE4_PLAN 부록 C · PHASE4_STEP2_BRIEF §4.3): 실제 셸(project.godot 메인 씬 → App.boot → 메인 메뉴)을 띄운 프로세스 안에서 **대본(plan)** 의
## 걸음을 사람과 같은 입력 길로 밟는다 — 마우스 누름·끌기·뗌과 키를 `Viewport.push_input`(SCN-03과 같은 길 — 뷰포트 좌표)으로만 넣는다.
## 게임 노드는 읽기만 한다(이름으로 찾기·공개 메서드 call·속성 읽기). 계층 규칙(ARCHITECTURE R-1·R-2): tools는 presentation 클래스 이름을
## 쓰지 않는다 — 화면은 Main 공개 메서드(`ui`·`content_root`·`scene_manager`)를 이름으로 불러 얻는다.
## **검출기**(걸음마다 · 실행 전체) — 판정은 `analyze_p4_flow.py`가 events.jsonl·stdout.log·종료 코드로 한 번에:
##   ① 크래시: 마지막 줄 `AUTO_P4_01 RESULT:`이 없거나 종료 코드가 0·1이 아님(분석기)
##   ② BokoLog ERROR: 표준 출력·오류의 `[BoKo ERROR]` 줄 · 엔진 `SCRIPT ERROR` 줄(분석기)
##   ③ 전환 막힘(`stuck`): 행동 뒤 기대(화면 ID·보이는 노드·개수)가 상한 안에 오지 않거나 전환이 끝나지 않음
##   ④ 누를 것 못 찾음(`not_found`): 이름이 맞는 보이는 컨트롤이 없음 · 숨음 · 꺼짐 · 넓이 없음 · 화면 밖 · **가림**(가운데로 마우스를
##      옮긴 뒤 `Viewport.gui_get_hovered_control()`이 그 컨트롤(또는 자손)이 아님)
##   ⑤ 화면별 그림(`shot`): 새 화면 열쇠마다 한 장 — 그림이 없거나(창이 그리지 못함) 거의 한 색이면 `blank`(창 실행에서만 판정 — headless는
##      "그림 판정 안 함" 표시)
##   ⑥ 값·목적지(`mismatch` — P4-FT, Queen D-086 · 반박 검토 RB-13): ①~⑤는 "구조"(멈춤·없음·빈 그림)만 봐서 화면은 열리는데 **값·목적지가 틀린**
##      고장(다른 스테이지로 들어감 · 보상 숫자 틀림)을 못 잡았다. 걸음의 `check`(기대가 맞은 뒤 — 상한 안에 맞으면 통과) = {"stage": 지금 퍼즐 세션의
##      stage_id(들어간 곳)} · {"reward": {"stars": n}}(보상 화면에 **그려진** 칠한 별 수 = n · 코인·XP·끈기 카드 글 = GameManager 마지막 보상
##      `get_last_grant()` 값의 번역 문장, 0이면 카드 없음). 맞지 않으면 `mismatch` 결과
##   ⑦ 화면 규칙(`ux` — P5-D): 대본의 `ux` 걸음(실제 데이터로 연 화면 상태 — 퍼즐 해답을 다 만든 뒤 · 보상 · 스테이지 목록 · 힌트 마지막 단계 ·
##      끝 화면 · 월드맵)에서 맨 위 화면을 ui_check.gd 판정 몸통으로 잰다: UX-A01 히트 영역 ≥ 64(보조 48) · 주 행동 크기 · 넘겨 볼 수 없는 영역에
##      다 가려진 누를 것 · UX-A02 간격 ≥ 12·겹침 0(예외 표 없음 — 화면 시험 test_screen_hit_areas와 같은 빈 예외 표). 단 크기는 **넘겨 보는 영역
##      (ScrollContainer) 가장자리에 걸린 조각을 전체 사각형으로** 잰다(play_rect — 대본이 휠로 넘긴 임의 위치라 조각이 생긴다, 넘기면 다 보인다:
##      메모 N-D03). 그 밖 자르는 조상은 CR-F4(보이는 부분) 그대로
## **P5-D 걸음 · 대상**(p4_worlds.gd — 월드 데이터 대본): 대상 "prog:<main|functions>/#<n>/List_<칸>/#<n>/Head/Chip_<입력>…" = 프로그램 영역의
##   그 자리 블록(`#n` = 그 목록의 n번째 블록 · `*` = 식 칸 안 블록 — 화면에 보이는 차례, prog_target) · 기대 {"block": {"at", "id"}}(그 자리 블록
##   종류) · 걸음 set_value(칩 글을 읽고 → 말풍선 ±1·±10 → 닫기 → 칩에 그려진 값 확인) · drag "align": "ghost"(끄는 유령 가운데를 놓을 칸 가운데에
##   맞춘 뒤 뗌 — 사람이 눈으로 맞추는 것과 같다) · ux(⑦) · check {"chip"} · {"map": 월드맵 카드에 그려진 별·진행} · {"ending": 끝 화면 별·끝낸 섬}.
## **P5-I2 칩 → 말풍선 → 타일 길**: click의 "reveal_first"(누르기 전 다른 대상을 먼저 보이게 넘김 — 말풍선이 열리면 팔레트 위 휠은 말풍선 몫) ·
##   ④ 가림 판정에서 칩 말풍선의 지나가는 사각형(pass_rect — 받개 위여도 팔레트 자리·패널 밖이면 그 누름은 아래 타일로 간다)은 가림이 아님 ·
##   click의 "fallback_drag" {to, chip, mark}: 타일이 말풍선 패널 밑이면 사람 길(닫기 → 팔레트 넘겨 패널 밖 → 칩 다시 → 타일), 그래도 밑이면
##   표시(mark — 판정 아님)를 남기고 끌기(0.2.0 길).
## **일부러 넣은 고장**(`--fault=`): crash · log_error · stuck · not_found · covered · blank · wrong_value — 그 검출기가 잡는지 보는 고장 시험
##   (`tests/unit/tools/test_auto_p4_01.gd`). 고장 구간은 events.jsonl에 `fault` 사건으로 남는다(분석기가 기대 검출기와 대조).
##   wrong_value = 그 걸음의 첫 값 관찰을 다른 값으로 바꾼다(blank가 찍은 그림을 바꾸는 것과 같은 꼴 — 판정 함수의 판별력). 실제 제품 고장(보상 카드에
##   다른 값)으로도 잡히는지는 메모 PHASE4_NOTES_FT의 변이 실행.
## **(P5-RF) 대본 밖 입력 막음 · 포커스 기록**: 창 실행 all_worlds가 1/2로 w1_s06_run ⑥(별 0 · "no grant")에서 멈췄다 — 보상 모달이 열린 뒤
##   창 포커스가 나갔다 들어오면서 **대본이 보내지 않은 입력**(사람·다른 창의 클릭·Esc·Backspace)이 보상을 닫았다(「다시 하기」/뒤로 → dismiss_result,
##   메모 PHASE5_NOTES_RF · 재현 tests/integration/ui/test_reward_focus_loss.gd). 대본이 넣는 입력(_push · PcInput 키)에는 표식 메타(OWN_INPUT_META)를
##   달고, 점검 노드(p4_driver.gd `_input` — 루트 마지막 자식이라 _input을 가장 먼저 받는다)가 표식 없는 입력을 먹고(게임에 닿지 않음)
##   `external_input` 사건으로 남긴다(마우스 움직임은 걸음마다 첫 하나 + 수). 엔진이 만든 입력(device < 0 — 내부·흉내)은 건드리지 않는다.
##   창·앱 포커스 변화는 `focus` 사건(걸음·맨 위 화면)으로 남긴다. ⑥ 결과에는 그때 맨 위 화면(screen)을 함께 적는다(닫힌 보상 = coding_editor).

const PcLog = preload("res://tools/development/auto_playcheck/pc_log.gd")
const P6Steps = preload("res://tools/development/auto_playcheck/p6_steps.gd")
const PcInput = preload("res://tools/development/auto_playcheck/pc_input.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")

const STEP_TIMEOUT_S: float = 20.0
const LOCATE_WAIT_MS: int = 5000
const SETTLE_FRAMES: int = 6
## (P5-I2) 누르기·끌기 전 기다리는 틀 — Core 0.2.2 편집기는 블록을 넣은 뒤 2틀 뒤에 그 블록이 보이게 프로그램 영역을 넘긴다(program_area_view
##   reveal_later · REVEAL_FRAMES 2). 그 전에 놓을 자리를 재면 끄는 사이에 영역이 넘어가 엉뚱한 곳에 놓인다(all_worlds W4 s04 실측 — 사람은 이렇게 빠르지 않다)
const PRODUCT_SCROLL_FRAMES: int = 3
## (P5-I2) 끌어 놓을 자리의 위아래 여백 — 편집기는 끄는 동안 프로그램 영역 위아래 64 px 띠(DropResolver SCROLL_BAND)에서 영역을 저절로 넘긴다.
##   그 띠 안에 놓으면 놓기 전에 내용이 움직여 엉뚱한 자리가 된다(all_worlds W4 s04 실측 — 놓을 자리 y 179 = 위 띠 168~232). 사람은 띠 밖 가운데 쪽에 놓는다
const DROP_MARGIN_Y: float = 80.0
const DRAG_STEPS: int = 12
## 빈 그림 판정: 격자 표본(GRID × GRID)의 휘도 최대 − 최소가 이보다 작으면 "거의 한 색"(배경만 — 화면이 그려지지 않음)
const BLANK_RANGE_MAX: float = 0.03
const GRID: int = 24
const FAULTS: PackedStringArray = ["", "crash", "log_error", "stuck", "not_found", "covered", "blank", "wrong_value"]
## walk_to(P4-I2 — w1_full): 진척 확인 간격 · 그 사이 이만큼도 못 가면 옆걸음 · 옆걸음이 이만큼 쌓이면 막힘
const WALK_CHECK_MS: int = 1200
const WALK_MIN_PROGRESS: float = 0.25
const WALK_SIDESTEP_MS: int = 600
const WALK_MAX_SIDESTEPS: int = 8
## 고장마다 그것을 잡아야 하는 검출기(분석기와 같은 표 — 고장 시험이 대조)
const FAULT_DETECTOR: Dictionary = {"crash": "crash", "log_error": "log_error", "stuck": "stuck", "not_found": "not_found",
		"covered": "not_found", "blank": "blank", "wrong_value": "mismatch"}
## ⑥ 값 확인 상한(보상 별 채움 0.4 s × 3 + 카운트업 0.6 s가 끝날 때까지 기다린다 — 그 뒤에도 다르면 mismatch)
const CHECK_TIMEOUT_S: float = 8.0
## 보상 화면 칠한 별 그림(그린 것 — 빈 별은 테두리 그림)
const FILLED_STAR_FILE: String = "banner_star"
## (P5-D) 프로그램 영역 자리 대상: 뿌리 목록 이름 · 블록 노드 이름 앞 · 숫자 말풍선 · 끄는 유령
const PROG_PREFIX: String = "prog:"
const PROG_ROOTS: Dictionary = {"main": "List_main", "functions": "List_functions"}
const BLOCK_NODE_PREFIX: String = "Block_"
const POPOVER: String = "ParamPopover"
const POPOVER_PANEL: String = "ParamPopover/Panel"
const DRAG_GHOST: String = "Layer/Ghost"
const STEP_BUTTON: String = "Step%d"
const WIDE_STEP: int = 10
## (P5-D) 그린 값 확인 문장 키(제품 화면이 쓰는 키 — 월드맵 카드 진행 · 끝 화면 별·끝낸 섬)
const KEY_MAP_PROGRESS: String = "core.ui.status.map_progress"
const KEY_ENDING_STARS: String = "core.ui.banner.ending_stars"
const KEY_ENDING_WORLDS: String = "core.ui.banner.ending_worlds"
## (P5-D ⑦) 화면 규칙 판정 전 기다림(모달 들어오는 움직임·카운트업이 끝나게) · 한 상태에서 남길 문제 줄 상한
const UX_SETTLE_S: float = 0.8
const UX_MAX_LINES: int = 12
## (P5-RF) 대본이 넣은 입력 표식(InputEvent 메타 — PcInput과 같은 이름) · 대본 밖 입력 사건 상한(수는 모두 센다)
const OWN_INPUT_META: StringName = PcInput.OWN_INPUT_META
const EXTERNAL_EVENT_CAP: int = 200
## (P5-RF) 포커스 알림 → 사건 이름(점검 노드 _notification이 넘긴다)
const FOCUS_WHAT: Dictionary = {
	Node.NOTIFICATION_APPLICATION_FOCUS_OUT: "app_out", Node.NOTIFICATION_APPLICATION_FOCUS_IN: "app_in",
	Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT: "window_out", Node.NOTIFICATION_WM_WINDOW_FOCUS_IN: "window_in",
}

var tree: SceneTree = null
var main: Node = null
var rec := PcLog.new()
var fault: String = ""
var fault_step: String = ""              # 고장을 넣을 걸음 id(대본 표의 "fault_at"이 있는 걸음 — 없으면 첫 클릭 걸음)
var can_capture: bool = true             # 그림을 얻을 수 있는가(첫 시도에서 정함 — headless = false)
var findings: Array[Dictionary] = []     # 이 프로세스 안 검출기 결과(stuck · not_found · blank)
var steps_done: int = 0
var screens: Dictionary = {}             # 화면 열쇠 → 그림 파일(상대 경로) 또는 ""(그림 없음)
var ux_judged: int = 0                   # (P5-D ⑦) 잰 화면 상태 수 · 잰 누를 것 수
var ux_controls: int = 0
var current_step: String = ""            # (P5-RF) 지금 걸음 id(대본 밖 입력·포커스 사건에 적는다)
var external_inputs: int = 0             # (P5-RF) 먹은 대본 밖 입력(마우스 움직임 밖 — 누름·뗌·키·휠) · 마우스 움직임 · 포커스 변화 수
var external_moves: int = 0
var focus_changes: int = 0
var _moves_logged_step: String = "<none>"     # 마우스 움직임을 사건으로 남긴 마지막 걸음(걸음마다 첫 하나만)
var _cover: Control = null
var p6 := P6Steps.new()                  # (P6-I0) P6 걸음(tool_setup · time_skip · hold · kbd_hold · walk_pick · probe — p6_steps.gd)


# ================================================================================================ 대본 실행
## 대본(걸음 배열)을 처음부터 끝까지. 검출기가 하나라도 걸리면 그 걸음에서 멈춘다(뒤 걸음은 앞 화면에 기대므로). → 끝까지 갔는가
func run_plan(steps: Array) -> bool:
	for s: Variant in steps:
		var step: Dictionary = s
		var sid: String = String(step.get("id", "step%d" % steps_done))
		current_step = sid
		rec.event({"type": "step", "id": sid, "do": String(step.get("do", ""))})
		if step.has("mark"):                     # (P5-D) 대본이 남기는 표시(예: 끌기 말고 길이 없는 걸음 — 메모 CD-2)
			rec.event({"type": "mark", "step": sid, "mark": String(step["mark"])})
		if fault != "" and _fault_here(step):
			await _inject_before(step)
		var ok: bool = await _do(step)
		if ok and step.has("check"):
			ok = await check_values(step.get("check", {}) as Dictionary, sid)
		if ok:
			await _visit_screen()
		if not ok:
			rec.event({"type": "step_end", "id": sid, "ok": false})
			return false
		rec.event({"type": "step_end", "id": sid, "ok": true})
		steps_done += 1
	return true


func _fault_here(step: Dictionary) -> bool:
	if fault_step != "":
		return String(step.get("id", "")) == fault_step
	return bool(step.get("fault_at", false))


func _do(step: Dictionary) -> bool:
	var what: String = String(step.get("do", ""))
	var timeout: float = float(step.get("timeout_s", STEP_TIMEOUT_S))
	match what:
		"wait":
			return await expect(step.get("expect", {}) as Dictionary, timeout, String(step.get("id", "")))
		"click":
			var unless: Dictionary = step.get("unless", {}) as Dictionary
			if not unless.is_empty():
				await frames(SETTLE_FRAMES)
				if expectation_met(unless):                  # 이미 그 상태(예: 그 섬이 이미 골라져 있음 — 다시 누르면 들어가 버린다)
					rec.event({"type": "skip", "step": String(step.get("id", "")), "reason": "unless met"})
					return true
			var times: int = maxi(1, int(step.get("repeat", 1)))
			var until: Dictionary = step.get("until", {}) as Dictionary
			var at: Array = step.get("at", []) as Array
			if step.has("reveal_first"):                       # (P5-I2) 누르기 전에 다른 대상을 먼저 보이게(칩 → 말풍선 → 타일 길: 말풍선이 열리면
				await reveal(String(step["reveal_first"]))      # 팔레트 위 휠은 말풍선 몫이라 — 사람도 타일을 먼저 보이게 넘긴 뒤 칩을 누른다)
			if step.has("fallback_drag") and await popover_panel_covers(String(step.get("target", ""))):
				var moved: int = await reposition_and_tap(step, timeout)
				if moved >= 0:
					return moved == 1
				return await fallback_drag(step, timeout)
			await frames(PRODUCT_SCROLL_FRAMES)                 # (P5-I2) 같은 까닭 — 누를 자리를 재기 전에 제품의 미룬 넘김이 끝나게
			for k: int in range(times):
				if not until.is_empty():
					await frames(SETTLE_FRAMES)
					if not transitioning() and expectation_met(until):
						break
				var c: Control = await locate(String(step.get("target", "")), String(step.get("id", "")), at, not until.is_empty() and k > 0)
				if c == null:
					if not until.is_empty() and k > 0 and expectation_met(until):
						break
					if not until.is_empty() and k > 0:
						_finding("not_found", String(step.get("id", "")), {"target": String(step.get("target", "")), "reason": "missing"})
					return false
				await click(c, at)
			return await expect(step.get("expect", {}) as Dictionary, timeout, String(step.get("id", "")))
		"walk_to":
			return await walk_to(step, timeout)
		"shot":
			await shot(String(step.get("name", step.get("id", "shot"))))
			return true
		"drag":
			var drag_id: String = String(step.get("id", ""))
			var to_spec: String = String(step.get("to", ""))
			await frames(PRODUCT_SCROLL_FRAMES)                 # (P5-I2) 앞 걸음이 넣은 블록으로 제품이 미뤄 둔 넘김(0.2.2 RB-06 — 2틀 뒤)이 끝난 뒤 자리를 잰다
			var to: Control = await reveal(to_spec, step.get("to_offset", []) as Array, DROP_MARGIN_Y)
			if to == null:
				_finding("not_found", drag_id, {"target": to_spec, "reason": "missing"})
				return false
			var from: Control = await locate(String(step.get("target", "")), drag_id)
			if from == null:
				return false
			to = await reveal(to_spec, step.get("to_offset", []) as Array, DROP_MARGIN_Y)   # 팔레트를 넘겨 보았으면 다시 찾고, 그 사이 영역이 넘어갔으면 다시 보이게(P5-I2)
			if to == null:
				_finding("not_found", drag_id, {"target": to_spec, "reason": "missing"})
				return false
			var align: bool = String(step.get("align", "")) == "ghost"
			var to_at: Vector2 = center_of(to) if align else drop_point(to, step.get("to_offset", [60, 140]) as Array)
			var to_rect := Rect2(to.get_global_transform_with_canvas().origin, to.size)
			await drag(center_of(from), to_at, to if align else null)
			var dropped: bool = await expect(step.get("expect", {}) as Dictionary, timeout, drag_id)
			if not dropped:                                    # (P5-I2) 진단 — 놓은 자리 · 놓을 곳 사각형 · 그 자리의 넘김 칸 보이는 사각형
				var dsc: ScrollContainer = scroll_owner(to) if is_instance_valid(to) else null
				rec.event({"type": "drop_miss", "step": drag_id, "at": str(to_at), "to_rect": str(to_rect),
					"view": str(_scroll_view(dsc)) if dsc != null else "", "v": dsc.scroll_vertical if dsc != null else -1})
			return dropped
		"set_value":
			return await set_value(step, timeout)
		"kbd_press":
			return await kbd_press(step, timeout)
		"ux":
			await ux_judge(String(step.get("name", step.get("id", ""))), String(step.get("id", "")))
			return true
		"key":
			await key(String(step.get("key", "")))
			return await expect(step.get("expect", {}) as Dictionary, timeout, String(step.get("id", "")))
	if P6Steps.handles(what):
		return await p6.run(self, step, timeout)
	rec.event({"type": "fatal", "reason": "unknown_step", "do": what})
	return false


# ================================================================================================ 화면 · 대상
## 지금 화면 열쇠: UIManager 맨 위 화면 ID, 없으면 콘텐츠 루트 첫 자식 이름("content:<이름>")
func screen_key() -> String:
	var ui: Node = main.call(&"ui") as Node
	if ui != null:
		var top: String = String(ui.call(&"top_screen_id"))
		if top != "":
			return top
	var content: Node = main.call(&"content_root") as Node
	if content != null:
		for c: Node in content.get_children():
			return "content:" + String(c.name)
	return "none"


func transitioning() -> bool:
	var sm: Node = main.call(&"scene_manager") as Node
	return sm != null and bool(sm.call(&"is_transitioning"))


## 이름 경로 조각(예 "OpenSample" · "ControlBar/Run")으로 **보이는** Control 하나(main 아래 전체 — 화면·콘텐츠 CanvasLayer 포함). 없으면 null
func find_target(spec: String) -> Control:
	if spec == "" or main == null:
		return null
	if spec.begins_with(PROG_PREFIX):
		return prog_target(spec.substr(PROG_PREFIX.length()))
	if spec.begins_with("last:"):                       # "last:<아래 조각>><이름>" — 그 아래 그 이름의 마지막 보이는 컨트롤(예: 방금 넣은 블록의 숫자 칩)
		var parts: PackedStringArray = spec.substr(5).split(">")
		var under: Control = find_target(parts[0]) if parts.size() == 2 else null
		if under == null:
			return null
		var last: Control = null
		for n: Node in under.find_children(parts[1], "Control", true, false):
			if (n as Control).is_visible_in_tree():
				last = n as Control
		return last
	var leaf: String = spec.get_file()
	var best: Control = null
	for n: Node in main.find_children(leaf, "Control", true, false):
		var path: String = String(main.get_path_to(n))
		if not (path == spec or path.ends_with("/" + spec)):
			continue
		var c: Control = n as Control
		if c.is_visible_in_tree():
			return c
		if best == null:
			best = c
	return best


## (P5-D) 프로그램 영역 자리: "<main|functions>/#n/List_body/#k/Head/Chip_steps" — 뿌리 목록(List_main·List_functions)에서 조각마다 내려간다.
## `#n` = 그 노드 자식 중 n번째 블록(이름 Block_… — 목록 안 차례 = 화면 위→아래) · `*` = 첫 블록(식 칸 안) · 그 밖 = 그 이름의 자식
func prog_target(path: String) -> Control:
	var parts: PackedStringArray = path.split("/")
	if parts.is_empty() or not PROG_ROOTS.has(parts[0]):
		return null
	var cur: Node = find_target(String(PROG_ROOTS[parts[0]]))
	for i: int in range(1, parts.size()):
		if cur == null:
			return null
		var seg: String = parts[i]
		if seg == "*":
			cur = nth_block(cur, 0)
		elif seg.begins_with("#"):
			cur = nth_block(cur, seg.substr(1).to_int())
		else:
			cur = cur.get_node_or_null(NodePath(seg))
	return cur as Control


static func nth_block(n: Node, k: int) -> Node:
	var i: int = 0
	for c: Node in n.get_children():
		if String(c.name).begins_with(BLOCK_NODE_PREFIX):
			if i == k:
				return c
			i += 1
	return null


## 놓을 곳 보이게(넘겨 보는 영역 안이면 휠 — locate와 같은 길, 가림 검사 없음: 놓을 자리는 누르는 대상이 아니다)
## (P5-I2) margin_y = 위아래 여백(놓을 곳 — 편집기가 끄는 동안 프로그램 영역 위아래 64 px 띠에서 저절로 넘기므로(DropResolver.auto_scroll) 놓을 자리를
## 그 띠 밖으로: DROP_MARGIN_Y). 휠을 굴려도 넘김 값이 그대로면(끝에 닿음) 멈춘다
func reveal(spec: String, at: Array = [], margin_y: float = 8.0) -> Control:
	var c: Control = null
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LOCATE_WAIT_MS:
		c = find_target(spec)
		if c != null and c.is_visible_in_tree():
			break
		await tree.process_frame
	var turns: int = 0
	while c != null and c.is_visible_in_tree() and turns < REVEAL_MAX_TURNS:
		var sc: ScrollContainer = scroll_owner(c)
		var dir: Vector2i = scroll_need_xy(sc, c, at, margin_y)
		if dir == Vector2i.ZERO:
			break
		var before := Vector2i(sc.scroll_horizontal, sc.scroll_vertical)
		if dir.y != 0:
			await wheel(sc, dir.y)
		else:
			await wheel_x(sc, dir.x)
		turns += 1
		c = find_target(spec)
		if margin_y > 8.0 and is_instance_valid(sc) and Vector2i(sc.scroll_horizontal, sc.scroll_vertical) == before:
			break                                        # 끝에 닿아 더 넘어가지 않음(넓은 여백만 — 보통 여백은 전과 같이 상한까지)
	if turns > 0:
		rec.event({"type": "scroll", "target": spec, "wheel_turns": turns})
	return c if c != null and c.is_visible_in_tree() else null


## 걸음의 대상 찾기 + 누를 수 있는지(④). 못 누르면 not_found 결과를 남기고 null. at = 누를 자리(drop_point 꼴 — 없으면 가운데) ·
## quiet = 대상이 없을 때 결과를 남기지 않음(repeat … until — 부르는 쪽이 판단)
func locate(spec: String, step_id: String, at: Array = [], quiet: bool = false) -> Control:
	var c: Control = null
	var t0: int = Time.get_ticks_msec()
	var wait_ms: int = 600 if quiet else LOCATE_WAIT_MS
	while Time.get_ticks_msec() - t0 < wait_ms:   # 화면이 막 열려 대상이 아직 없을 수 있다 — 상한 안에 보이면 된다
		c = find_target(spec)
		if c != null and c.is_visible_in_tree():
			break
		await tree.process_frame
	var vp: Viewport = tree.root
	var turns: int = 0
	while c != null and c.is_visible_in_tree() and turns < REVEAL_MAX_TURNS:   # 넘겨 보는 영역 밖이면 휠로 보이게(사람처럼) — 매번 다시 찾는다
		var sc: ScrollContainer = scroll_owner(c)
		var dir: Vector2i = scroll_need_xy(sc, c, at)
		if dir == Vector2i.ZERO:
			break
		if dir.y != 0:
			await wheel(sc, dir.y)
		else:
			await wheel_x(sc, dir.x)
		turns += 1
		c = find_target(spec)
	if turns > 0:
		rec.event({"type": "scroll", "target": spec, "wheel_turns": turns})
	var why: String = target_problem(c, vp.get_visible_rect())
	if why == "":
		move_to(press_point(c, at))
		await tree.process_frame
		var hovered: Control = vp.gui_get_hovered_control()
		why = cover_problem(c, hovered)
		if why != "" and passes_through(hovered, press_point(c, at)):
			rec.event({"type": "pass_through", "step": step_id, "target": spec, "over": String(hovered.name)})
			why = ""
	if why != "":
		if quiet and (why == "missing" or why == "hidden"):
			return null
		var info: Dictionary = {"target": spec, "reason": why}
		if c != null and is_instance_valid(c):
			info["rect"] = str(Rect2(c.get_global_transform_with_canvas().origin, c.size))
			var osc: ScrollContainer = scroll_owner(c)
			if osc != null:
				info["scroll"] = {"name": String(osc.name), "rect": str(Rect2(osc.get_global_transform_with_canvas().origin, osc.size)),
					"v": osc.scroll_vertical, "max": osc.get_v_scroll_bar().max_value, "page": osc.get_v_scroll_bar().page,
					"h": osc.scroll_horizontal, "h_max": osc.get_h_scroll_bar().max_value, "h_page": osc.get_h_scroll_bar().page,
					"h_mode": osc.horizontal_scroll_mode}
		_finding("not_found", step_id, info)
		return null
	return c


## 사람처럼 넘겨 보기(P4-I2 — w1_full): 대상이 넘겨 보는 영역(ScrollContainer) 안에 있고 누를 자리가 그 영역의 보이는 사각형 밖이면
## 그 영역 위에서 마우스 휠을 굴린다(Viewport.push_input) — Compact 팔레트의 아래쪽 타일·긴 프로그램의 마지막 블록. 굴린 뒤 대상은 다시 찾는다
## (목록이 다시 만들어질 수 있다)
const REVEAL_MAX_TURNS: int = 80               # (P5-D) W4 팔레트 30타일 — 넘김 길이 약 2,700 px(휠 한 번 ≈ 70 px)


static func scroll_owner(c: Control) -> ScrollContainer:
	var n: Node = c.get_parent()
	while n != null:
		if n is ScrollContainer:
			return n as ScrollContainer
		n = n.get_parent()
	return null


## 0 = 이미 보임(또는 넘겨 보는 영역 밖) · 1 = 아래로 · -1 = 위로
static func scroll_need(sc: ScrollContainer, c: Control, at: Array) -> int:
	return scroll_need_xy(sc, c, at).y if scroll_need_xy(sc, c, at).y != 0 else 0


## (P5-D) 세로 먼저, 세로가 맞으면 가로(Compact 프로그램 영역 400 px — 변수 블록 머리·깊은 중첩이 옆으로 넘친다): (dx, dy) ∈ {-1, 0, 1}²
static func scroll_need_xy(sc: ScrollContainer, c: Control, at: Array, margin_y: float = 8.0) -> Vector2i:
	if sc == null:
		return Vector2i.ZERO
	var view := _scroll_view(sc)
	var p: Vector2 = press_point(c, at)
	var inner: Rect2 = view.grow(-8.0)
	if margin_y > 8.0 and view.size.y > 2.0 * margin_y + 16.0:
		inner = inner.grow_individual(0.0, 8.0 - margin_y, 0.0, 8.0 - margin_y)
	if p.y < inner.position.y or p.y > inner.end.y:
		return Vector2i(0, 1 if p.y > view.get_center().y else -1)
	if (p.x < inner.position.x or p.x > inner.end.x) and sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		return Vector2i(1 if p.x > view.get_center().x else -1, 0)
	return Vector2i.ZERO


## 넘겨 보는 영역의 보이는 사각형(스크롤 막대 띠를 뺀 곳)
static func _scroll_view(sc: ScrollContainer) -> Rect2:
	var view := Rect2(sc.get_global_transform_with_canvas().origin, sc.size)
	# (P5-D) 보이는 영역 = 스크롤 막대 띠를 뺀 곳(누를 자리가 가로 막대 밑이면 막대를 누르게 된다 — W3 깊은 중첩에서 가로 막대가 생김)
	var hb: HScrollBar = sc.get_h_scroll_bar()
	if hb != null and hb.is_visible_in_tree():
		view.size.y = maxf(0.0, view.size.y - hb.size.y)
	var vb: VScrollBar = sc.get_v_scroll_bar()
	if vb != null and vb.is_visible_in_tree():
		view.size.x = maxf(0.0, view.size.x - vb.size.x)
	return view


## 휠은 세로 막대 위에서 굴린다(막대가 없으면 영역 오른쪽 끝) — 블록의 숫자 칩 위에서 굴리면 숫자가 바뀐다(편집기 설계 — 칩 휠 = 값 ±1)
func wheel(sc: ScrollContainer, dir: int) -> void:
	var bar: VScrollBar = sc.get_v_scroll_bar()
	var view := Rect2(sc.get_global_transform_with_canvas().origin, sc.size)
	var at_v: Vector2 = Vector2(view.end.x - 6.0, view.get_center().y)
	if bar != null and bar.is_visible_in_tree() and bar.size.x > 0.0:
		at_v = Rect2(bar.get_global_transform_with_canvas().origin, bar.size).get_center()
	move_to(at_v)
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_WHEEL_DOWN if dir > 0 else MOUSE_BUTTON_WHEEL_UP
		ev.pressed = pressed
		ev.factor = 1.0
		ev.position = at_v
		ev.global_position = at_v
		_push(ev)
	await frames(2)


## (P5-D) 가로로 넘기기 — 가로 막대 위에서 휠(막대는 휠 ↓·↑로 제 값을 옮긴다 — 영역 위 가로 휠은 막대가 받지 않았다: 실측). 막대가 없으면 영역 아래 끝에서 가로 휠
func wheel_x(sc: ScrollContainer, dir: int) -> void:
	var bar: HScrollBar = sc.get_h_scroll_bar()
	var view := Rect2(sc.get_global_transform_with_canvas().origin, sc.size)
	var at_h: Vector2 = Vector2(view.get_center().x, view.end.y - 6.0)
	var on_bar: bool = bar != null and bar.is_visible_in_tree() and bar.size.y > 0.0
	if on_bar:
		at_h = Rect2(bar.get_global_transform_with_canvas().origin, bar.size).get_center()
	move_to(at_h)
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		if on_bar:
			ev.button_index = MOUSE_BUTTON_WHEEL_DOWN if dir > 0 else MOUSE_BUTTON_WHEEL_UP
		else:
			ev.button_index = MOUSE_BUTTON_WHEEL_RIGHT if dir > 0 else MOUSE_BUTTON_WHEEL_LEFT
		ev.pressed = pressed
		ev.factor = 1.0
		ev.position = at_h
		ev.global_position = at_h
		_push(ev)
	await frames(2)


static func press_point(c: Control, at: Array) -> Vector2:
	return drop_point(c, at) if not at.is_empty() else center_of(c)


## 누를 수 없는 이유("" = 누를 수 있음). view = 뷰포트 보이는 사각형
static func target_problem(c: Control, view: Rect2) -> String:
	if c == null:
		return "missing"
	if not c.is_visible_in_tree():
		return "hidden"
	if c is BaseButton and (c as BaseButton).disabled:
		return "disabled"
	var r: Rect2 = Rect2(c.get_global_transform_with_canvas().origin, c.size)
	if not r.has_area():
		return "no_area"
	if not view.encloses(Rect2(r.get_center(), Vector2.ONE)):
		return "outside"
	return ""


## 가운데로 옮긴 마우스가 닿은 컨트롤이 대상(또는 그 자손)이 아니면 "covered by <이름>"
## (P5-I2) 칩 → 말풍선 → 타일 길에서 그 타일(보이게 넘긴 뒤)이 **말풍선 패널 밑**인가 — 말풍선이 열린 동안 팔레트 휠은 말풍선 몫(받개 = 닫기 ·
## 패널 = 값 ±)이라 사람도 그 타일을 누를 수 없다. 참이면 걸음은 fallback_drag(표시 남김 — 판정 아님, 메모 P5-I2 관찰)로 간다
func popover_panel_covers(spec: String) -> bool:
	var panel: Control = find_target(POPOVER_PANEL)
	if panel == null or not panel.is_visible_in_tree():
		return false
	await settle_size(panel)                           # 말풍선 패널 배치가 끝난 뒤 크기(막 열린 틀에는 패널이 크게 잡힐 때가 있다 — 관찰 기록)
	var c: Control = await reveal(spec)
	if c == null:
		return false
	var pr := Rect2(panel.get_global_transform_with_canvas().origin, panel.size)
	return pr.has_point(center_of(c))


## 크기가 3틀 잇달아 같을 때까지(상한 90틀) 기다린다 — 처음 크기와 다르면 사건 panel_resize(처음 → 끝 · 틀 수)로 남긴다(판정 아님 — 관찰)
func settle_size(c: Control) -> void:
	var first: Vector2 = c.size
	var last: Vector2 = c.size
	var same: int = 0
	var n: int = 0
	while n < 90 and same < 3:
		await tree.process_frame
		n += 1
		if not is_instance_valid(c):
			return
		same = same + 1 if c.size == last else 0
		last = c.size
	if last != first:
		rec.event({"type": "panel_resize", "node": String(c.name), "first": str(first), "settled": str(last), "frames": n})


## 말풍선 패널이 타일을 덮을 때 사람이 할 길: 말풍선 닫기(받개) → 팔레트를 넘겨 그 타일을 패널 자리 밖으로(아래로 먼저 · 안 되면 위로) → 칩 다시 누르기 →
## 타일 누르기. → 1 = 넣음(걸음 기대 통과) · 0 = 실패(결과 남김) · -1 = 패널 밖 자리가 없음(부르는 쪽이 끌기로)
func reposition_and_tap(step: Dictionary, timeout: float) -> int:
	var sid: String = String(step.get("id", ""))
	var spec: String = String(step.get("target", ""))
	var chip_spec: String = String((step["fallback_drag"] as Dictionary).get("chip", ""))
	var panel: Control = find_target(POPOVER_PANEL)
	if chip_spec == "" or panel == null:
		return -1
	var pr := Rect2(panel.get_global_transform_with_canvas().origin, panel.size)
	var tile: Control = find_target(spec)
	var sc: ScrollContainer = scroll_owner(tile) if tile != null else null
	if sc == null:
		return -1
	var catcher: Control = await locate(POPOVER + "/Catcher", sid, [12, 12])
	if catcher == null:
		return 0
	await click(catcher, [12, 12])
	if not await expect({"not_visible": POPOVER_PANEL}, timeout, sid):
		return 0
	var found: bool = false
	var turns: int = 0
	for dir: int in [1, -1]:
		while turns < 2 * REVEAL_MAX_TURNS:
			tile = find_target(spec)
			if tile == null:
				break
			var p: Vector2 = center_of(tile)
			if _scroll_view(sc).grow(-8.0).has_point(p) and not pr.has_point(p):
				found = true
				break
			var before: int = sc.scroll_vertical
			await wheel(sc, dir)
			turns += 1
			if sc.scroll_vertical == before:
				break
		if found:
			break
	rec.event({"type": "reposition", "step": sid, "target": spec, "found": found, "wheel_turns": turns, "panel": str(pr)})
	var chip: Control = await locate(chip_spec, sid)
	if chip == null:
		return 0
	await click(chip)
	if not await expect({"visible": POPOVER_PANEL}, timeout, sid):
		return 0
	if not found or await popover_panel_covers(spec):
		rec.event({"type": "reposition_failed", "step": sid, "found": found, "panel_now": str(Rect2(panel.get_global_transform_with_canvas().origin,
			panel.size)) if is_instance_valid(panel) else ""})
		return -1
	var t: Control = await locate(spec, sid)
	if t == null:
		return 0
	await click(t)
	return 1 if await expect(step.get("expect", {}) as Dictionary, timeout, sid) else 0


## 말풍선 패널이 타일을 덮을 때(넘겨도 패널 밖 자리가 없음): 표시(mark) → 받개 누름으로 말풍선 닫기 → 타일을 칩 위로 끌어 놓기(0.2.0부터 있던
## 끌기 길) → 걸음 기대
func fallback_drag(step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var fb: Dictionary = step["fallback_drag"] as Dictionary
	var panel: Control = find_target(POPOVER_PANEL)
	var tile: Control = find_target(String(step.get("target", "")))
	rec.event({"type": "mark", "step": sid, "mark": String(fb.get("mark", "tap_blocked: popover panel covers the tile — drag fallback")),
		"panel": str(Rect2(panel.get_global_transform_with_canvas().origin, panel.size)) if panel != null else "",
		"tile": str(Rect2(tile.get_global_transform_with_canvas().origin, tile.size)) if tile != null else ""})
	var catcher: Control = await locate(POPOVER + "/Catcher", sid, [12, 12])
	if catcher == null:
		return false
	await click(catcher, [12, 12])
	if not await expect({"not_visible": POPOVER_PANEL}, timeout, sid):
		return false
	var to_spec: String = String(fb.get("to", ""))
	var to: Control = await reveal(to_spec)
	var from: Control = await locate(String(step.get("target", "")), sid)
	if from == null:
		return false
	to = find_target(to_spec)
	if to == null:
		_finding("not_found", sid, {"target": to_spec, "reason": "missing"})
		return false
	await drag(center_of(from), center_of(to), to)
	return await expect(step.get("expect", {}) as Dictionary, timeout, sid)


## (P5-I2) 칩 말풍선의 지나가는 사각형(Core 0.2.1 CD-2 — param_popover `pass_rect`: 팔레트 자리 누름은 말풍선만 닫고 그 아래 타일로 간다).
## 마우스가 받개(Catcher) 위여도 누를 자리가 그 사각형 안이고 말풍선 패널 밖이면 가려진 것이 아니다(제품 `_input`과 같은 판정 — 그 함수를 부른다)
static func passes_through(hovered: Control, p: Vector2) -> bool:
	if hovered == null or String(hovered.name) != "Catcher":
		return false
	var pop: Control = hovered.get_parent() as Control
	if pop == null or not pop.has_method(&"pass_rect") or not pop.has_method(&"panel_rect"):
		return false
	var local: Vector2 = pop.get_global_transform_with_canvas().affine_inverse() * p
	var pass_r: Rect2 = pop.call(&"pass_rect") as Rect2
	var panel_r: Rect2 = pop.call(&"panel_rect") as Rect2
	return pass_r.has_area() and pass_r.has_point(local) and not panel_r.has_point(local)


static func cover_problem(c: Control, hovered: Control) -> String:
	if hovered == null:
		return "covered by nothing (mouse reaches no control)"
	if hovered == c or c.is_ancestor_of(hovered):
		return ""
	return "covered by %s" % String(hovered.name)


static func center_of(c: Control) -> Vector2:
	return c.get_global_transform_with_canvas() * (c.size * 0.5)


## 놓을 자리: 대상 컨트롤 왼쪽 위 + 오프셋(음수 = 오른쪽·아래 끝에서 안쪽으로; 대상보다 크면 가운데)
static func drop_point(c: Control, offset: Array) -> Vector2:
	var off := Vector2(float(offset[0]) if offset.size() > 0 else 60.0, float(offset[1]) if offset.size() > 1 else 140.0)
	if off.x < 0.0:
		off.x = c.size.x + off.x
	if off.y < 0.0:
		off.y = c.size.y + off.y
	if off.x < 0.0 or off.y < 0.0 or off.x > c.size.x or off.y > c.size.y:
		off = c.size * 0.5
	return c.get_global_transform_with_canvas() * off


# ================================================================================================ 기대(③ 전환 막힘)
## 기대 = {"screen": id} · {"visible": 이름 조각} · {"count": {"under": 이름 조각, "name": 이름, "n": 수, "exact": bool}} ·
## {"text": {"under": 이름 조각, "key": 번역 키}}(그 아래 보이는 글 = 번역된 글) (여럿이면 모두). 상한 안에 오지 않거나
## 전환이 끝나지 않으면 stuck 결과
func expect(want: Dictionary, timeout_s: float, step_id: String) -> bool:
	if want.is_empty():
		await frames(SETTLE_FRAMES)
		return true
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		if not transitioning() and expectation_met(want):
			await frames(SETTLE_FRAMES)
			return true
		await tree.process_frame
	_finding("stuck", step_id, {"want": want, "screen": screen_key(), "transitioning": transitioning(),
			"waited_s": snappedf(float(Time.get_ticks_msec() - t0) / 1000.0, 0.01)})
	return false


func expectation_met(want: Dictionary) -> bool:
	if want.has("screen") and screen_key() != String(want["screen"]):
		return false
	if want.has("visible"):
		var v: Control = find_target(String(want["visible"]))
		if v == null or not v.is_visible_in_tree():
			return false
	if want.has("focus"):                               # 허브 보코의 상호작용 대상 id(P4-I2 — NPC 앞에 섰는가)
		var hub: Node = hub_node()
		var pl: Node = hub.call(&"get_player") as Node if hub != null else null
		if pl == null or String(pl.call(&"get_focus_target_id")) != String(want["focus"]):
			return false
	if want.has("variation"):                           # {"target", "is"} — 그 컨트롤의 테마 변형(예: 골라진 섬 태그 = SelectedButton — 화면이 그리는 표시)
		var vs: Dictionary = want["variation"]
		var vc: Control = find_target(String(vs.get("target", "")))
		if vc == null or String(vc.theme_type_variation) != String(vs.get("is", "")):
			return false
	if want.has("not_visible"):
		var nv: Control = find_target(String(want["not_visible"]))
		if nv != null and nv.is_visible_in_tree():
			return false
	if want.has("block"):                               # (P5-D) {"at": prog 자리, "id": block_id} — 그 자리에 그 블록이 그려져 있다
		var bs: Dictionary = want["block"]
		var bv: Control = find_target(String(bs.get("at", "")))
		if bv == null or not bv.is_visible_in_tree() or str(bv.get(&"block_id")) != String(bs.get("id", "")):
			return false
	if want.has("count"):
		var spec: Dictionary = want["count"]
		var under: Control = find_target(String(spec.get("under", "")))
		if under == null:
			return false
		var got: int = count_named(under, String(spec.get("name", "")))
		if got < int(spec.get("n", 1)) or (bool(spec.get("exact", false)) and got != int(spec.get("n", 1))):
			return false
	if want.has("text"):
		var tspec: Dictionary = want["text"]
		var holder: Control = find_target(String(tspec.get("under", "")))
		if holder == null or not holder.is_visible_in_tree() or not has_text(holder, tree.root.tr(String(tspec.get("key", ""))),
				String(tspec.get("key", ""))):
			return false
	return true


# ================================================================================================ 값·목적지(⑥ mismatch — RB-13)
## 걸음의 값 확인. 상한(CHECK_TIMEOUT_S) 안에 모두 맞으면 true, 아니면 맞지 않은 것마다 mismatch 결과 + false
func check_values(want: Dictionary, step_id: String) -> bool:
	var t0: int = Time.get_ticks_msec()
	var bad: Array[Dictionary] = []
	while true:
		bad = value_problems(want, _wrong_armed)        # 고장 wrong_value: 이 걸음의 관찰을 다른 값으로(비교가 다름을 잡는가)
		if bad.is_empty() or Time.get_ticks_msec() - t0 > int(CHECK_TIMEOUT_S * 1000.0):
			break
		await tree.process_frame
	_wrong_armed = false
	var top: String = screen_key() if not bad.is_empty() else ""
	for b: Dictionary in bad:
		var f: Dictionary = b.duplicate()
		f["screen"] = top                                   # (P5-RF) 그때 맨 위 화면(보상이 닫혔으면 coding_editor — 값이 아니라 화면이 바뀐 것)
		_finding("mismatch", step_id, f)
	if bad.is_empty():
		rec.event({"type": "check", "step": step_id, "ok": true, "want": want})
	return bad.is_empty()


## 지금 관찰과 기대의 다른 점(빈 = 맞음) — {"check", "want", "got"}. tamper = 고장 wrong_value(관찰한 stage_id·별 수를 바꿔 넣는다)
func value_problems(want: Dictionary, tamper: bool = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if want.has("stage"):
		var got_stage: String = session_stage_id() + ("#wrong" if tamper else "")
		if got_stage != String(want["stage"]):
			out.append({"check": "stage", "want": String(want["stage"]), "got": got_stage})
	if want.has("chip"):                                # (P5-D) 숫자 칩에 그려진 값(말풍선을 닫은 뒤 — 다시 만든 칩)
		var cs: Dictionary = want["chip"]
		var chip: Control = find_target(String(cs.get("at", "")))
		var got_v: Variant = chip_value(chip) if chip != null else null
		if tamper and got_v != null:
			got_v = int(got_v) + 1
		if got_v == null or int(got_v) != int(cs.get("value", 0)):
			out.append({"check": "chip", "want": int(cs.get("value", 0)), "got": got_v})
	if want.has("map"):                                 # (P5-D) 월드맵 골라진 카드에 그려진 별 "n/m" · 진행 문장
		var mp: Dictionary = want["map"]
		var got_stars: String = label_text("CardStars")
		if tamper:
			got_stars += "#wrong"
		var want_stars: String = "%d/%d" % [int(mp.get("stars", 0)), int(mp.get("stars_total", 0))]
		if got_stars != want_stars:
			out.append({"check": "map.stars", "want": want_stars, "got": got_stars})
		var got_prog: String = label_text("Head/Progress")
		var want_prog: String = tree.root.tr(KEY_MAP_PROGRESS).format({"done": int(mp.get("done", 0)), "total": int(mp.get("total", 0))})
		if got_prog != want_prog:
			out.append({"check": "map.progress", "want": want_prog, "got": got_prog})
	if want.has("ending"):                              # (P5-D) 끝 화면에 그려진 모은 별 · 끝낸 섬 n / m(데이터에서 센 값과)
		var en: Dictionary = want["ending"]
		var got_es: String = label_text("Stats/Stars/Value")
		if tamper:
			got_es += "#wrong"
		var want_es: String = tree.root.tr(KEY_ENDING_STARS).format({"n": int(en.get("stars", 0))})
		if got_es != want_es:
			out.append({"check": "ending.stars", "want": want_es, "got": got_es})
		var got_ew: String = label_text("Stats/Worlds/Value")
		var want_ew: String = tree.root.tr(KEY_ENDING_WORLDS).format({"done": int(en.get("done", 0)), "total": int(en.get("total", 0))})
		if got_ew != want_ew:
			out.append({"check": "ending.worlds", "want": want_ew, "got": got_ew})
	if want.has("reward"):
		var rw: Dictionary = want["reward"]
		var drawn: Dictionary = reward_drawn()
		if tamper:
			drawn["stars"] = int(drawn["stars"]) - 1
		var expected: Dictionary = reward_expected(rw)
		for k: Variant in expected.keys():
			if str(drawn.get(k, null)) != str(expected[k]):
				out.append({"check": "reward." + String(k), "want": expected[k], "got": drawn.get(k, null)})
	return out


## 보이는 라벨 글(없으면 "")
func label_text(spec: String) -> String:
	var l: Label = find_target(spec) as Label
	return String(l.text) if l != null and l.is_visible_in_tree() else ""


## 숫자 칩에 그려진 값(칩 안 첫 정수 글 — 없으면 null)
static func chip_value(chip: Control) -> Variant:
	if chip == null:
		return null
	for n: Node in chip.find_children("*", "Label", true, false):
		var t: String = String((n as Label).text).strip_edges()
		if t.is_valid_int():
			return t.to_int()
	return null


## 셸 서비스(App 자동 로드 — 공개 get_services, 부르는 쪽은 속성을 이름으로만 읽는다)
func services() -> Object:
	var app: Node = tree.root.get_node_or_null(^"App")
	return app.call(&"get_services") as Object if app != null and app.has_method(&"get_services") else null


## 지금 퍼즐 세션의 stage_id(들어간 곳 — 없으면 "")
func session_stage_id() -> String:
	var svc: Object = services()
	var sm: Object = svc.get(&"stage_manager") as Object if svc != null else null
	var session: Object = sm.call(&"get_session") as Object if sm != null else null
	var st: Object = session.get(&"stage") as Object if session != null else null
	return String(st.get(&"stage_id")) if st != null else ""


## 보상 화면(맨 위 화면)에 **그려진** 값: stars = 칠한 별 그림 수 · coins·xp·persistence = 카드 글(없으면 "")
func reward_drawn() -> Dictionary:
	var out: Dictionary = {"stars": -1, "coins": "", "xp": "", "persistence": ""}
	var ui: Node = main.call(&"ui") as Node
	var top: Node = ui.call(&"get_top_screen") as Node if ui != null else null
	if top == null:
		return out
	var filled: int = 0
	for i: int in range(1, 4):
		for col: Node in top.find_children("Star%d" % i, "", true, false):
			for icon: Node in col.find_children("Icon", "TextureRect", true, false):
				var tex: Texture2D = (icon as TextureRect).texture
				if (icon as TextureRect).is_visible_in_tree() and tex != null and tex.resource_path.get_file().begins_with(FILLED_STAR_FILE):
					filled += 1
	out["stars"] = filled
	for k: String in ["Coins", "Xp", "Persistence"]:
		out[k.to_lower()] = card_text(top, k)
	return out


## 기대값: 별 = 대본 값 · 코인·XP·끈기 = GameManager 마지막 보상(get_last_grant)의 번역 문장(0이면 카드 없음 = "")
func reward_expected(rw: Dictionary) -> Dictionary:
	var out: Dictionary = {"stars": int(rw.get("stars", 3))}
	var svc: Object = services()
	var game: Object = svc.get(&"game") as Object if svc != null else null
	var grant: Object = game.call(&"get_last_grant") as Object if game != null else null
	var coins: int = int(grant.get(&"coins")) if grant != null else -1
	var xp: int = int(grant.get(&"xp")) if grant != null else -1
	var breakdown: Dictionary = grant.get(&"xp_breakdown") as Dictionary if grant != null else {}
	var persist: int = int(breakdown.get(&"persistence", 0))
	out["coins"] = tree.root.tr("core.ui.reward.coins").format({"n": coins}) if coins > 0 else ("" if coins == 0 else "no grant")
	out["xp"] = tree.root.tr("core.ui.reward.xp").format({"n": xp}) if xp > 0 else ("" if xp == 0 else "no grant")
	out["persistence"] = tree.root.tr("core.ui.reward.persist").format({"n": persist}) if persist > 0 else ""
	return out


## 카드(이름) 아래 보이는 글 중 숫자가 든 것(코인·XP = Value, 끈기 = 그 줄의 글) — 없으면 ""
static func card_text(top: Node, card_name: String) -> String:
	for card: Node in top.find_children(card_name, "", true, false):
		if not card is CanvasItem or not (card as CanvasItem).is_visible_in_tree():
			continue
		for n: Node in card.find_children("*", "Label", true, false):
			var s: String = String((n as Label).text).strip_edges()
			if (n as Label).is_visible_in_tree() and s.contains("+"):
				return s
	return ""


## 그 아래 보이는 Label·RichTextLabel·Button 중 글이 want인 것이 있는가(번역된 글 — 화면이 보여 주는 것 그대로).
## raw_key(P5-D) = 자동 번역 라벨(글 칸에 키를 두고 그릴 때 번역 — 편집기 이름표)이면 글 칸이 그 키여도 화면에는 want로 그려진다
static func has_text(root: Node, want: String, raw_key: String = "") -> bool:
	if want == "":
		return false
	for n: Node in root.find_children("*", "", true, false):
		if (n is Label or n is RichTextLabel or n is Button) and (n as CanvasItem).is_visible_in_tree():
			var t: String = String(n.get(&"text")).strip_edges()
			if t == want.strip_edges() or (raw_key != "" and t == raw_key and n.can_auto_translate()):
				return true
	return false


static func count_named(root: Node, node_name: String) -> int:
	return root.find_children(node_name, "", true, false).size()


# ================================================================================================ 입력(사람과 같은 길 — Viewport.push_input, 뷰포트 좌표)
func _push(ev: InputEvent) -> void:
	ev.set_meta(OWN_INPUT_META, true)                   # (P5-RF) 대본 입력 표식 — 점검 노드가 표식 없는 입력(대본 밖)을 먹는다
	tree.root.push_input(ev, true)


# ================================================================================================ (P5-RF) 대본 밖 입력 · 포커스
## 대본이 넣은 입력인가: 표식 메타(_push · PcInput 키) 또는 엔진이 만든 입력(device < 0 — 내부 갱신·흉내). 그 밖 = 창에 들어온 OS 입력(사람·다른 창)
static func is_script_input(ev: InputEvent) -> bool:
	return ev == null or ev.has_meta(OWN_INPUT_META) or ev.device < 0


## 점검 노드 _input이 부른다. 대본 밖 입력이면 세고 기록(마우스 움직임 = 걸음마다 첫 하나, 그 밖 = 상한까지 모두)한 뒤 true(점검 노드가 먹는다)
func on_external_input(ev: InputEvent) -> bool:
	if is_script_input(ev):
		return false
	if ev is InputEventMouseMotion:
		external_moves += 1
		if _moves_logged_step == current_step:
			return true
		_moves_logged_step = current_step
	else:
		external_inputs += 1
		if external_inputs > EXTERNAL_EVENT_CAP:
			return true
	var e: Dictionary = describe_input(ev)
	e["type"] = "external_input"
	e["step"] = current_step
	e["blocked"] = true
	rec.event(e)
	return true


## 입력 한 줄(사건용): kind · 키 이름 / 단추 · 눌림 · 자리
static func describe_input(ev: InputEvent) -> Dictionary:
	var out: Dictionary = {"kind": ev.get_class(), "pressed": ev.is_pressed()}
	if ev is InputEventKey:
		var k := ev as InputEventKey
		out["kind"] = "key"
		out["key"] = k.as_text_keycode() if k.keycode != KEY_NONE else k.as_text_physical_keycode()   # OS 질의 없이(R-16)
		out["echo"] = k.echo
	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		out["kind"] = "mouse_button"
		out["button"] = int(mb.button_index)
	elif ev is InputEventMouseMotion:
		out["kind"] = "mouse_motion"
	if ev is InputEventMouse:
		var p: Vector2 = (ev as InputEventMouse).position
		out["x"] = snappedf(p.x, 0.1)
		out["y"] = snappedf(p.y, 0.1)
	return out


## 점검 노드 _notification이 부른다(앱·창 포커스 잃음·되찾음) — 걸음·맨 위 화면과 함께 남긴다
func on_focus(what: int) -> void:
	if not FOCUS_WHAT.has(what):
		return
	focus_changes += 1
	rec.event({"type": "focus", "what": String(FOCUS_WHAT[what]), "step": current_step,
		"screen": screen_key() if main != null and is_instance_valid(main) else ""})


func move_to(at: Vector2, held: bool = false) -> void:
	var ev := InputEventMouseMotion.new()
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	ev.position = at
	ev.global_position = at
	_push(ev)


func button(at: Vector2, down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	ev.position = at
	ev.global_position = at
	_push(ev)
	rec.event({"type": "mouse", "down": down, "x": snappedf(at.x, 0.1), "y": snappedf(at.y, 0.1)})


func click(c: Control, where: Array = []) -> void:
	var at: Vector2 = press_point(c, where)
	move_to(at)
	await frames(1)
	if fault == "stuck" and _stuck_armed:
		rec.event({"type": "fault", "fault": "stuck", "note": "click swallowed (button does nothing)"})
		_stuck_armed = false
		return
	button(at, true)
	await frames(2)
	button(at, false)
	await frames(2)


## align_to(P5-D) = 놓을 칸: 끌어 온 뒤 끄는 유령(Layer/Ghost)의 가운데가 그 칸 가운데에 오게 마저 옮기고 뗀다(식 칸 판정 = 유령 가운데 거리 —
## DropResolver, 사람이 유령을 칸에 눈으로 맞추는 것과 같다)
func drag(from: Vector2, to: Vector2, align_to: Control = null) -> void:
	move_to(from)
	await frames(1)
	button(from, true)
	await frames(1)
	for i: int in range(1, DRAG_STEPS + 1):
		move_to(from.lerp(to, float(i) / float(DRAG_STEPS)), true)
		await frames(1)
	await frames(1)
	var end: Vector2 = to
	if align_to != null and is_instance_valid(align_to):
		var ghost: Control = find_target(DRAG_GHOST)
		if ghost != null and ghost.is_visible_in_tree():
			end = to + (center_of(align_to) - center_of(ghost))
			for i: int in range(1, 5):
				move_to(to.lerp(end, float(i) / 4.0), true)
				await frames(1)
			rec.event({"type": "drag_align", "dx": snappedf(end.x - to.x, 0.1), "dy": snappedf(end.y - to.y, 0.1)})
		await frames(1)
	button(end, false)
	await frames(3)


const KEYS: Dictionary = {"ESCAPE": KEY_ESCAPE, "ENTER": KEY_ENTER, "SPACE": KEY_SPACE, "TAB": KEY_TAB, "F5": KEY_F5, "E": KEY_E,
		"RIGHT": KEY_RIGHT, "LEFT": KEY_LEFT, "DOWN": KEY_DOWN, "UP": KEY_UP, "BACKSPACE": KEY_BACKSPACE}


func key(key_name: String) -> void:
	var code: Key = KEYS.get(key_name, KEY_NONE)
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	_push(ev)
	await frames(1)
	var up := ev.duplicate() as InputEventKey
	up.pressed = false
	_push(up)
	await frames(2)
	rec.event({"type": "key", "key": key_name})


## (P5-I2 — 키보드 갈래) 마우스 없이 그 대상에 닿기: Tab을 눌러 초점이 대상(또는 그 자손)에 올 때까지(상한 KBD_MAX_TABS) → 그 키(기본 Enter).
## 닿지 못하면 ④ not_found(이유 "keyboard: Tab never reached") — 키보드 길이 없다는 뜻(UX-H09)
const KBD_MAX_TABS: int = 60


func kbd_press(step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var spec: String = String(step.get("target", ""))
	var c: Control = null
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LOCATE_WAIT_MS:   # 마우스를 옮기지 않는다(locate는 휠·호버를 쓴다) — 찾기만
		c = find_target(spec)
		if c != null and c.is_visible_in_tree():
			break
		await tree.process_frame
	if c == null or not c.is_visible_in_tree():
		_finding("not_found", sid, {"target": spec, "reason": "missing"})
		return false
	var tabs: int = 0
	while tabs < KBD_MAX_TABS:
		var owner: Control = tree.root.gui_get_focus_owner()
		if owner != null and (owner == c or c.is_ancestor_of(owner)):
			break
		await key("TAB")
		tabs += 1
		c = find_target(spec)
		if c == null:
			break
	var focused: Control = tree.root.gui_get_focus_owner()
	if c == null or focused == null or not (focused == c or c.is_ancestor_of(focused)):
		_finding("not_found", sid, {"target": spec, "reason": "keyboard: Tab never reached", "tabs": tabs,
			"focus": String(focused.name) if focused != null else ""})
		return false
	rec.event({"type": "kbd_focus", "step": sid, "target": spec, "tabs": tabs})
	await key(String(step.get("key", "ENTER")))
	return await expect(step.get("expect", {}) as Dictionary, timeout, sid)


func frames(n: int) -> void:
	for i: int in range(n):
		await tree.process_frame


# ================================================================================================ (P5-D) 숫자 칩 · 화면 규칙
## 숫자 칩: 칩에 그려진 값을 읽고 → 같으면 넘어감 · 다르면 칩 → 말풍선 ±10·±1(말풍선이 보이는 값까지) → 바깥 누름으로 닫기 → 칩에 그려진 값 확인(⑥)
func set_value(step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var spec: String = String(step.get("target", ""))
	var want: int = int(step.get("value", 0))
	var chip: Control = await locate(spec, sid)
	if chip == null:
		return false
	var shown: Variant = chip_value(chip)
	if shown != null and int(shown) == want:
		rec.event({"type": "skip", "step": sid, "reason": "chip already %d" % want})
		return true
	await click(chip)
	if not await expect({"visible": POPOVER_PANEL}, timeout, sid):
		return false
	var pop: Control = find_target(POPOVER)
	var presses: int = 0
	while pop != null and int(pop.get(&"value")) != want and presses < 60:
		var delta: int = want - int(pop.get(&"value"))
		var by: int = (WIDE_STEP if delta > 0 else -WIDE_STEP) if absi(delta) >= WIDE_STEP else (1 if delta > 0 else -1)
		var b: Control = find_target(STEP_BUTTON % by)
		if b == null or not b.is_visible_in_tree():
			by = 1 if delta > 0 else -1
		var bc: Control = await locate(STEP_BUTTON % by, sid)
		if bc == null:
			return false
		var before: int = int(pop.get(&"value"))
		await click(bc)
		presses += 1
		if int(pop.get(&"value")) == before:          # 범위 끝 — 바뀌지 않음(값을 못 맞춤 = 막힘)
			_finding("stuck", sid, {"reason": "value did not change", "want": want, "value": before, "button": STEP_BUTTON % by})
			return false
	if not await expect({"text": {"under": POPOVER_PANEL, "key": str(want)}}, timeout, sid):
		return false
	var catcher: Control = await locate(POPOVER + "/Catcher", sid, [12, 12])
	if catcher == null:
		return false
	await click(catcher, [12, 12])
	if not await expect({"not_visible": POPOVER_PANEL}, timeout, sid):
		return false
	rec.event({"type": "set_value", "step": sid, "value": want, "presses": presses})
	return await check_values({"chip": {"at": spec, "value": want}}, sid)


## ⑦ 맨 위 화면을 화면 규칙으로 잰다(ui_check.gd — UX-A01·A02 · 넘겨 볼 수 없는 영역에 다 가려진 누를 것). 예외 표 없음(화면 시험과 같음)
func ux_judge(state_name: String, step_id: String) -> void:
	await tree.create_timer(UX_SETTLE_S, true, false, true).timeout
	var ui: Node = main.call(&"ui") as Node
	var root: Control = ui.call(&"get_top_screen") as Control if ui != null else null
	if root == null:
		rec.event({"type": "ux", "state": state_name, "screen": screen_key(), "judged": false, "note": "no top screen"})
		return
	var where: String = "%s:%s" % [screen_key(), state_name]
	var controls: Array[Control] = UiCheck.hit_controls(root)
	var problems: PackedStringArray = PackedStringArray()
	problems.append_array(play_size_problems(controls, root, where))
	problems.append_array(UiCheck.clipped_away_problems(root, where, {}))
	problems.append_array(UiCheck.spacing_problems(controls, root, where, {}))
	ux_judged += 1
	ux_controls += controls.size()
	rec.event({"type": "ux", "state": state_name, "screen": screen_key(), "judged": true, "controls": controls.size(),
		"problems": problems.size()})
	for i: int in range(mini(problems.size(), UX_MAX_LINES)):
		_finding("ux", step_id, {"state": state_name, "problem": problems[i]})
	if problems.size() > UX_MAX_LINES:
		_finding("ux", step_id, {"state": state_name, "problem": "… %d more" % (problems.size() - UX_MAX_LINES)})


## ⑦ 크기(UX-A01 — UiCheck.min_size_problems와 같은 수치·문장, 사각형만 play_rect)
static func play_size_problems(controls: Array[Control], root: Node, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	for c: Control in controls:
		var s: Vector2 = play_rect(c, root).size
		var need: float = UiCheck.AUX_HIT_MIN if c.is_in_group(UiCheck.AUX_GROUP) else UiCheck.HIT_MIN
		var label: String = UiCheck.label_of(c, root)
		if s.x + UiCheck.EPS < need or s.y + UiCheck.EPS < need:
			out.append("%s: %s hit area %.1fx%.1f < %dx%d" % [where, label, s.x, s.y, int(need), int(need)])
		if UiCheck.is_primary(c) and (s.y + UiCheck.EPS < UiCheck.PRIMARY_MIN_H or s.x + UiCheck.EPS < UiCheck.PRIMARY_MIN_W):
			out.append("%s: %s primary action %.1fx%.1f < %dx%d (UX-R08)" % [where, label, s.x, s.y, int(UiCheck.PRIMARY_MIN_W),
					int(UiCheck.PRIMARY_MIN_H)])
	return out


## 잴 사각형: 가장 가까운 넘길 수 있는 ScrollContainer 안이면 그 사이의 자르는 조상만 겹친다(스크롤 가장자리 조각 = 전체), 아니면 CR-F4 보이는 사각형
static func play_rect(c: Control, root: Node) -> Rect2:
	var r: Rect2 = c.get_global_rect()
	var stop: Node = root.get_parent() if root != null else null
	var n: Node = c.get_parent()
	while n != null and n != stop:
		if n is ScrollContainer:
			var sc: ScrollContainer = n
			if sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED or sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				return r
		if n is Control and (n as Control).clip_contents:
			r = r.intersection((n as Control).get_global_rect())
		n = n.get_parent()
	return r


# ================================================================================================ 허브 걷기(P4-I2 — w1_full)
## 지금 허브(콘텐츠 루트의 자식 중 get_player가 있는 노드 — presentation 클래스 이름을 쓰지 않는다)
func hub_node() -> Node:
	var content: Node = main.call(&"content_root") as Node
	if content == null:
		return null
	for c: Node in content.get_children():
		if c.has_method(&"get_player"):
			return c
	return null


## 키보드(W·A·S·D — Input.parse_input_event, 사람 손과 같은 길: InputMap → InputManager → PlayerController)로 그 NPC 쪽으로 걸어
## 그 NPC가 상호작용 대상(get_focus_target_id)이 될 때까지. 길 = 곧장(막히면 옆걸음 — 상한 넘으면 stuck). 걸음 기록 = events.jsonl walk
func walk_to(step: Dictionary, timeout_s: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var hub: Node = hub_node()
	var player: Node3D = hub.call(&"get_player") as Node3D if hub != null else null
	var cam: Node = hub.call(&"get_camera_controller") as Node if hub != null else null
	var content: Node = hub.call(&"get_content") as Node if hub != null else null
	var marker: Node3D = content.find_child(String(step.get("marker", "")), true, false) as Node3D if content != null else null
	var npc: StringName = StringName(String(step.get("npc", "")))
	if player == null or cam == null or marker == null:
		_finding("stuck", sid, {"reason": "no hub, player, camera or marker", "marker": String(step.get("marker", ""))})
		return false
	var inp := PcInput.new()
	var t0: int = Time.get_ticks_msec()
	var start: Vector3 = player.global_position
	var last_check: int = t0
	var last_pos: Vector3 = start
	var sidesteps: int = 0
	var side_until: int = 0
	var side_dir: Vector3 = Vector3.ZERO
	while Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		if StringName(String(player.call(&"get_focus_target_id"))) == npc:
			inp.release_all()
			await frames(SETTLE_FRAMES)
			rec.event({"type": "walk", "step": sid, "npc": String(npc), "ok": true, "ms": Time.get_ticks_msec() - t0, "sidesteps": sidesteps,
				"from": _v2(start), "to": _v2(player.global_position)})
			return true
		var to: Vector3 = marker.global_position - player.global_position
		to.y = 0.0
		var now: int = Time.get_ticks_msec()
		if now < side_until:
			inp.steer(side_dir, false, float(cam.call(&"get_view_yaw")))
		else:
			inp.steer(to, false, float(cam.call(&"get_view_yaw")))
		inp.guard()
		if now - last_check >= WALK_CHECK_MS:
			var moved: float = Vector2(player.global_position.x - last_pos.x, player.global_position.z - last_pos.z).length()
			if moved < WALK_MIN_PROGRESS and now >= side_until:
				sidesteps += 1
				if sidesteps > WALK_MAX_SIDESTEPS:
					break
				side_dir = to.cross(Vector3.UP) * (1.0 if sidesteps % 2 == 1 else -1.0)
				side_until = now + WALK_SIDESTEP_MS
			last_check = now
			last_pos = player.global_position
		await tree.physics_frame
	inp.release_all()
	_finding("stuck", sid, {"reason": "npc never became the interaction target", "npc": String(npc), "sidesteps": sidesteps,
		"at": _v2(player.global_position), "target": _v2(marker.global_position), "focus": String(player.call(&"get_focus_target_id"))})
	return false


static func _v2(p: Vector3) -> Array:
	return [snappedf(p.x, 0.01), snappedf(p.z, 0.01)]


## 이름 붙인 그림 한 장(시연 기록 — 대본의 shot 걸음). 창이 그리지 못하면 그림 없음 기록만
func shot(shot_name: String) -> void:
	await frames(4)
	var img: Image = await capture()
	if img == null:
		rec.event({"type": "shot", "screen": screen_key(), "name": shot_name, "file": "", "judged": false,
			"note": "no picture (headless or the window cannot draw)"})
		return
	var rel: String = "shots/%s.png" % safe_name(shot_name)
	img.save_png(rec.out_dir.path_join(rel))
	var stats: Dictionary = picture_stats(img)
	rec.event({"type": "shot", "screen": screen_key(), "name": shot_name, "file": rel, "judged": true, "lum_range": stats["range"],
		"lum_mean": stats["mean"]})
	if is_blank(stats):
		_finding("blank", "shot:" + shot_name, {"screen": screen_key(), "file": rel, "lum_range": stats["range"]})


# ================================================================================================ ⑤ 화면별 그림
## 새 화면 열쇠면 한 장 — 그림 통계로 빈 그림 판정(창 실행에서만)
func _visit_screen() -> void:
	var k: String = screen_key()
	if screens.has(k):
		return
	await frames(2)
	var img: Image = await capture()
	var rel: String = ""
	if img == null:
		screens[k] = ""
		rec.event({"type": "shot", "screen": k, "file": "", "judged": false, "note": "no picture (headless or the window cannot draw)"})
		return
	if fault == "blank" and _blank_armed:
		img = Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGB8)
		img.fill(Color(0.2, 0.2, 0.2))
		rec.event({"type": "fault", "fault": "blank", "note": "picture replaced by one colour (window drew nothing)"})
		_blank_armed = false
	var stats: Dictionary = picture_stats(img)
	rel = "shots/%02d_%s.png" % [screens.size(), safe_name(k)]
	img.save_png(rec.out_dir.path_join(rel))
	screens[k] = rel
	rec.event({"type": "shot", "screen": k, "file": rel, "judged": true, "lum_range": stats["range"], "lum_mean": stats["mean"]})
	if is_blank(stats):
		_finding("blank", "screen:" + k, {"screen": k, "file": rel, "lum_range": stats["range"]})


## 그린 다음 프레임의 뷰포트 그림(얻지 못하면 null — headless·그리지 못하는 창)
func capture() -> Image:
	if not can_capture:
		return null
	var got: Array[bool] = [false]
	var cb := func() -> void: got[0] = true
	RenderingServer.frame_post_draw.connect(cb, CONNECT_ONE_SHOT)
	for i: int in range(30):
		await tree.process_frame
		if got[0]:
			break
	if RenderingServer.frame_post_draw.is_connected(cb):
		RenderingServer.frame_post_draw.disconnect(cb)
	var img: Image = tree.root.get_texture().get_image() if got[0] else null
	if img == null or img.is_empty():
		can_capture = false
		return null
	return img


## 격자 표본 휘도 → {"range": 최대−최소, "mean": 평균}
static func picture_stats(img: Image) -> Dictionary:
	var lo: float = INF
	var hi: float = -INF
	var sum: float = 0.0
	var n: int = 0
	for gy: int in range(GRID):
		for gx: int in range(GRID):
			var px: int = clampi(int((float(gx) + 0.5) / float(GRID) * float(img.get_width())), 0, img.get_width() - 1)
			var py: int = clampi(int((float(gy) + 0.5) / float(GRID) * float(img.get_height())), 0, img.get_height() - 1)
			var l: float = img.get_pixel(px, py).get_luminance()
			lo = minf(lo, l)
			hi = maxf(hi, l)
			sum += l
			n += 1
	return {"range": snappedf(hi - lo, 0.0001), "mean": snappedf(sum / float(maxi(1, n)), 0.0001)}


static func is_blank(stats: Dictionary) -> bool:
	return float(stats.get("range", 0.0)) < BLANK_RANGE_MAX


static func safe_name(s: String) -> String:
	var out: String = s.to_lower()
	for ch: String in [" ", "/", ":", "(", ")", ",", "#", "@", "."]:
		out = out.replace(ch, "_")
	return out.left(40)


# ================================================================================================ 고장 넣기
var _stuck_armed: bool = false
var _blank_armed: bool = false
var _wrong_armed: bool = false


func _inject_before(step: Dictionary) -> void:
	var sid: String = String(step.get("id", ""))
	match fault:
		"crash":
			rec.event({"type": "fault", "fault": "crash", "step": sid, "note": "process ends abruptly without the result line"})
			rec.close()
			tree.quit(134)                       # 결과 줄 없이 끝 — 크래시와 같은 모습(분석기 ①)
			await frames(600)                    # quit 뒤 더 걷지 않게
		"log_error":
			rec.event({"type": "fault", "fault": "log_error", "step": sid})
			push_error("[BoKo ERROR] auto_p4_01: injected fault (log_error) — same line form as ConsoleLogSink")
		"stuck":
			_stuck_armed = true                  # 이 걸음의 클릭을 삼킨다 — 아무 일도 하지 않는 단추(③)
		"not_found":
			var c: Control = find_target(String(step.get("target", "")))
			if c != null:
				c.visible = false                # 대상이 사라짐(④ hidden/missing)
			rec.event({"type": "fault", "fault": "not_found", "step": sid, "target": String(step.get("target", ""))})
		"covered":
			_cover = Control.new()               # 대상 위를 덮는 투명 판(마우스를 막음 — ④ covered)
			_cover.name = "AutoP4FaultCover"
			_cover.mouse_filter = Control.MOUSE_FILTER_STOP
			_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
			var layer := CanvasLayer.new()
			layer.layer = 120
			layer.name = "AutoP4FaultLayer"
			layer.add_child(_cover)
			tree.root.add_child(layer)
			await frames(2)
			rec.event({"type": "fault", "fault": "covered", "step": sid})
		"blank":
			_blank_armed = true
		"wrong_value":
			_wrong_armed = true                  # 이 걸음의 값 확인 첫 관찰을 바꾼다(⑥ — blank와 같은 관찰 고장)
			rec.event({"type": "fault", "fault": "wrong_value", "step": sid})


func _finding(detector: String, step_id: String, data: Dictionary) -> void:
	var f: Dictionary = {"type": "finding", "detector": detector, "step": step_id}
	f.merge(data)
	findings.append(f)
	rec.event(f)


func meta() -> Dictionary:
	return {"format": "boko.auto_p4_01", "fault": fault, "steps_done": steps_done, "screens": screens, "findings": findings,
		"can_capture": can_capture, "ux_judged": ux_judged, "ux_controls": ux_controls,
		"external_inputs": external_inputs, "external_moves": external_moves, "focus_changes": focus_changes}
