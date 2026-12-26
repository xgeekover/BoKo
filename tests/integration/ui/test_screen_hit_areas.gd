extends GdUnitTestSuite
## UX 자동 검사(A) headless — UI_UX_SPEC §11.2 UX-A01(히트 영역 크기) · UX-A02(간격·겹침) · UX-A06(화면마다 주 행동 1개), TEST_PLAN §2.1 X10.
## **원형(P4-I2 — PHASE4_PLAN 부록 B-1 VR-4)**: 원형 입력 = 실제 W1 모듈(`res://modules` — adventure_island)과 견본 W2(월드맵 잠김 카드)로 공개 흐름 요청만
##   써서 만든 실제 화면 상태(screen_tour.gd ① W1 흐름 — 월드맵 W1·W2 카드 · 오프닝 컷신 자막 · 탐험 HUD · NPC 대화 · 미션 패널 제안·진행 중·다시 보기 ·
##   허브·퍼즐 일시정지 · 스테이지 선택 12 타일(열림·잠김·별) · 새 블록 카드 · 퍼즐(실제 W1 s01 — 튜토리얼·준비·한 단계·실행·실패·같은 실패 3회·힌트·
##   둘러보기·성공) · 그 성공의 보상) + **UIManager 화면 표 자동 열거**(② — 화면이 생길 때마다 아무것도 고치지 않고 들어온다).
##   P6 몫 — 보코 상태·배움 노트·보호자 공간(그 화면이 생기는 Phase — 화면 표에 오르면 ②로 자동 포함).
## (P4-U 단계 3) 스테이지 선택은 주 행동이 없는 화면(NO_PRIMARY — WF-05). 남의 화면이 누를 것 0이면 UX-A06이 실패로 알린다(NOTHING_TO_PRESS로 숨기지 않는다).
## 퍼즐 화면은 누를 것(제어 바)이 있어 판정 대상이다 — 단계 0 자리 화면 때의 NOTHING_TO_PRESS 줄은 P3-H가 지웠다(D-061).
## 창 크기 = UIManager.window_size_override(Regular 1920×1080 · Compact 1280×720) × 언어 ko·en. 판정 몸통 = tools/development/ui_check.gd.
## **(P6-D — CR-AX-7 · PHASE6_STEP3_BRIEF §3 5)** UX-A01은 **넘긴 뒤** 잰다: 넘기는 쪽(넘길 수 있는 ScrollContainer) 안에서 일부만 보이는(접힌 자리에
##   걸린) 누를 것은 그 자리에서 재지 않고 `ensure_control_visible`로 다 보이게 넘긴 뒤 잰다(아이가 넘겨서 누르는 크기 — test_accessibility_p6과 같은 규칙,
##   넘김 자리는 잰 뒤 되돌림). 넘길 수 없는 자르는 조상에 걸린 것은 전처럼 보이는 부분으로 잰다(실패). 그래서 설정의 줄 많은 탭도 순회에 넣는다:
##   설정 멈춤(sound)마다 「보기 편하게」(accessibility) · 「보호자」(parent) 탭을 더 연다(EXTRA_TABS — 순회 표는 screen_tour 몫이라 visit 안에서).
## **실물**: 셸 전부(App.boot·SceneManager·UIManager·화면·ThemeFactory 테마·글꼴·Core 카탈로그)·실제 W1 모듈·허브·HookHost·오프닝 스크립트·
##   StageManager·평가 사슬·ExecutionController·PuzzleStage·보상. **대역(VR-2)**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink —
##   ShellFixture 기본, 기본 저장 = 첫 실행을 마친 저장) · 견본 W2(tests/fixtures/modules/p4_w2 — 잠김 카드 하나).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
## 주 행동이 없는 화면(UX-R01 "주 행동 1개"의 예외 — 정본 와이어프레임에 주 행동이 없다). 키 = 화면 ID, 값 = 근거. 이 화면도 2개 이상이면 실패
const NO_PRIMARY: Dictionary = {
	&"settings": "WF-11 §1 — 탭·슬라이더·카드 화면, 주 행동 표시 없음(← 뒤로 · 탭 · 「기본값으로」는 보조)",
	&"stage_select": "WF-05 — 미션별 스테이지 타일 목록(타일마다 같은 무게 — 주 행동 표시 없음, P4-U 단계 3)",
	&"explore_hud": "WF-04 1절 — 탐험 HUD는 가장자리 띠(≡ · 섬 이름 · 코인 · 월드맵 · 미션 추적 카드)뿐, 주 행동 표시 없음(탐험은 이동·상호작용 키)",
	&"cutscene": "WF-01 §3 — 자막 말풍선 + ⏭ 건너뛰기(160×64 보조)뿐, 주 행동 표시 없음(연출은 훅이 진행)",
	&"character_status": "WF-12 — 탭 4 · 칸 · 꾸미기·배지 타일(타일마다 같은 무게) 화면, 주 행동 표시 없음(P6-CS — 구매 확인 상자의 기본 단추는 상자 안)",
	&"parent_corner": "WF-11 §2 — 관문(「어른이 2초 꾹 누르기」 400×96 — 아이에게 누르라고 권하지 않는 보조 무게, 실수로 들어가지 않기 §10.3)과 한 줄 세로 목록 구역 화면, 주 행동 표시 없음(위험 구역 꾹은 danger — P6-PC, 등록 P6-I0)",
	&"learning_guide": "WF-13 — 탭·목록·글 화면, 주 행동 표시 없음(← 뒤로 · 탭 · 목록 카드 · 🎬 보기 · 이전/다음은 보조 — P6-LG CR-LG-2, 등록 P6-I0)",
	&"profile_select": "UI_UX_SPEC 3.5절 — 친구 카드 목록(카드마다 같은 무게, 지금 친구는 고른 것 표시 — 주 행동 표시 없음, 0.6.0)",
	&"update": "UI_UX_SPEC 3.6절 — 순회는 어른 관문에서 멈춘다(2초 꾹 = 보호자 공간과 같은 보조 무게). 관문 뒤의 주 행동 「지금 바꾸기」 1개는 test_update_screens가 센다(0.6.0)",
}
## 누를 컨트롤이 하나도 없는 화면(판정 대상 없음 — UX-R01은 "누를 것이 있는 화면의 주 행동"). 새 빈 화면은 여기에 근거와 함께 적어야 통과한다
const NOTHING_TO_PRESS: Dictionary = {
	&"boot": "WF-01 §1 — 부팅 스플래시(아무 곳 클릭 = 건너뛰기, 버튼 없음)",
	&"toast": "WF-14 §2 — 알림(누를 것 없음 — 되돌리기 버튼 토스트는 P4·P4-U, 순회 상태 save_failed는 버튼 없음)",
	&"coach": "WF-08·UI_UX_SPEC §5.12 — 코치 마크는 퍼즐 화면이 자식 오버레이로 띄우는 강조·말풍선(누를 것은 강조된 대상 — P4-R N-R05). 화면 표 등록은 열거용, 단계 없이 열면 숨김 = 누를 것 0(Queen CR-R4)",
}
## UX-A01 예외(UI_UX_SPEC §11.2 "예외 목록"). 키 = 화면 루트 기준 컨트롤 경로, 값 = 근거. **지금 없음.**
## (Queen D-066 D3, P3-K 단계 6b) P3-J가 둔 넘친 실패 패널 몸통 예외 줄(N-J06)은 지웠다 — 검사 도구 규칙(ui_check.gd `is_pressable`: 넘기는 글 영역
## ScrollContainer는 키보드 초점을 받아도 누를 것이 아님)이 대신한다.
## (Queen D-067 CR-K2, P3-J2) 결함 K-D1(Compact 1280×720 실행 중 🔒 칩이 ↷를 프로그램 영역 밖으로 밈)을 고쳤다 — 🔒 칩이 기록하기 자리에
## 그 폭(Compact = 아이콘만 64)으로 들어간다(program_area_view.gd 머리줄). 그 결함 대기 줄을 같은 커밋에서 지웠다.
const SIZE_EXEMPT: Dictionary = {}
## (P4-D — CR-J2-2) 쪽 넘김 영역 예외 표: **넘겨 볼 수 없는** 자르는 조상(ScrollContainer가 아님)에 다 가려진 누를 것은 실패다
## (ui_check.gd `clipped_away_problems` — 볼 길이가 없다). 단 ▲▼·쪽 단추로 넘기는데 ScrollContainer가 아닌 영역은 여기에 근거와 함께 적는다.
## 키 = 화면 루트 기준 조상 경로. **지금 없음** — 팔레트 타일 목록은 ScrollContainer라 규칙이 이미 통과시킨다(palette_view.gd Scroll).
const PAGED_EXEMPT: Dictionary = {}
## UX-A02 예외 — 지금 없음. 키 = "<경로> | <경로>"
const GAP_EXEMPT: Dictionary = {}
## (P6-D — CR-AX-7) 설정 멈춤에서 더 여는 탭(순회 표 screen_tour의 settings 상태 = sound · language) — 줄이 많아 넘기는 탭
const EXTRA_TABS: Dictionary = {&"settings": [&"accessibility", &"parent"]}
const EXTRA_FROM_STATE: String = ":sound"
const SCROLL_SETTLE_FRAMES: int = 2

var _sh: ShellFixture = null
var _tour: ScreenTour = null


func before_test() -> void:
	_sh = await ScreenTour.open_shell(self)
	_tour = ScreenTour.new()


func after_test() -> void:
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## 순회가 표 전체를 돌았는가(자동 포함) · 잰 것이 있었는가
func _assert_tour_complete(measured: int) -> void:
	assert_array(Array(_tour.open_failures)).override_failure_message("screens/states that did not open: %s" % str(_tour.open_failures)).is_empty()
	assert_array(Array(_tour.not_visited())).override_failure_message("screen table ids not visited: %s" % str(_tour.not_visited())).is_empty()
	assert_array(Array(_tour.w1_missing())).override_failure_message("W1 flow states not reached: %s" % str(_tour.w1_missing())).is_empty()
	assert_array(Array(_tour.puzzle_state_problems())).is_empty()                     # 퍼즐 상태를 실제 W1 스테이지에서 실제로 만들었다
	assert_int(measured).override_failure_message("nothing was measured").is_greater(0)


## @test-id UX-A01
## 누를 수 있는 모든 컨트롤 히트 영역 ≥ 64×64 논리 px(편집기 보조 대상 그룹 ≥ 48), 주 행동 높이 ≥ 80·너비 ≥ 200(UX-R05·R08).
## (P4-D — CR-J2-2) 넘겨 볼 수 없는 영역에 다 가려진 누를 것도 실패(크기 검사 목록에서 빠지는 사각지대 — 변이 J01).
func test_hit_areas_min_size() -> void:
	var problems: Array = []
	var counted: Array[int] = [0]
	var extra: Array[int] = [0]
	var visit := func(where: String, root: Node, id: StringName) -> void:
		counted[0] += await _measure_min_size(root, where, problems)
		if EXTRA_TABS.has(id) and where.ends_with(EXTRA_FROM_STATE) and root.has_method(&"select_tab"):
			var was: StringName = root.call(&"get_tab") as StringName
			for tab: StringName in (EXTRA_TABS[id] as Array):
				root.call(&"select_tab", tab)
				await _sh.frames(SCROLL_SETTLE_FRAMES)
				counted[0] += await _measure_min_size(root, "%s+%s" % [where, tab], problems)
				extra[0] += 1
			root.call(&"select_tab", was)
			await _sh.frames(SCROLL_SETTLE_FRAMES)
	await _tour.run(_sh, visit)
	_assert_tour_complete(counted[0])
	assert_int(extra[0]).override_failure_message("settings extra tabs were not measured").is_greater(0)
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


## (CR-AX-7) 한 화면의 UX-A01: 넘기는 쪽에 일부만 보이는 누를 것 = 넘겨 다 보이게 한 뒤(되돌림), 그 밖 = 그 자리 보이는 사각형. → 잰 컨트롤 수
func _measure_min_size(root: Node, where: String, problems: Array) -> int:
	var controls: Array[Control] = UiCheck.hit_controls(root)
	var here: Array[Control] = []
	var scrolled: Array[Control] = []
	for c: Control in controls:
		var vr: Rect2 = UiCheck.visible_rect(c, root)
		var full: Rect2 = c.get_global_rect()
		var cut: bool = vr.size.x + UiCheck.EPS < full.size.x or vr.size.y + UiCheck.EPS < full.size.y
		(scrolled if cut and scroll_of(c, root) != null else here).append(c)
	problems.append_array(Array(UiCheck.min_size_problems(here, root, where, SIZE_EXEMPT)))
	problems.append_array(Array(UiCheck.clipped_away_problems(root, where, PAGED_EXEMPT)))
	problems.append_array(header_outside_area(root, where))
	if scrolled.is_empty():
		return controls.size()
	var saved: Dictionary = {}
	for n: Node in root.find_children("*", "ScrollContainer", true, false):
		saved[n] = Vector2i((n as ScrollContainer).scroll_horizontal, (n as ScrollContainer).scroll_vertical)
	for c2: Control in scrolled:
		if not is_instance_valid(c2):
			continue
		scroll_of(c2, root).ensure_control_visible(c2)
		await _sh.frames(SCROLL_SETTLE_FRAMES)
		problems.append_array(Array(UiCheck.min_size_problems([c2] as Array[Control], root, where + " (scrolled into view)", SIZE_EXEMPT)))
	for s2: Variant in saved.keys():
		if is_instance_valid(s2):
			(s2 as ScrollContainer).scroll_horizontal = (saved[s2] as Vector2i).x
			(s2 as ScrollContainer).scroll_vertical = (saved[s2] as Vector2i).y
	await _sh.frames(SCROLL_SETTLE_FRAMES)
	return controls.size()


## c를 넘겨 보이게 할 수 있는 가장 가까운 조상 ScrollContainer(넘길 수 있고 보이는 것 — 화면 루트까지). 없으면 null
static func scroll_of(c: Control, root: Node) -> ScrollContainer:
	var n: Node = c.get_parent()
	while n != null and n != root.get_parent():
		if n is ScrollContainer:
			var s: ScrollContainer = n
			if (s.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED or s.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED) \
					and UiCheck.visible_rect(s, root).has_area():
				return s
		n = n.get_parent()
	return null


## (P3-J2 — 결함 K-D1 꼴, Queen D-067) 프로그램 영역 머리줄의 누를 것(기록하기·↶·↷)은 영역 안에 **다** 들어온다. 영역(clip_contents)은 넘겨서
## 보는 스크롤이 아니라서 밀려 나간 단추는 다시 볼 길이 없다 — 그리고 다 밀려 나가면 보이는 사각형 규칙(CR-F4)으로는 판정 목록에서 빠져
## 크기 검사가 보지 못한다(K-D1 en은 11 px만 보였고, 칩이 조금만 더 넓었으면 0 px — 목록 밖). 그래서 머리줄은 따로 본다.
## (P4-D) 다 밀린 경우는 이제 일반 규칙 `clipped_away_problems`도 잡는다 — 이 단언은 "일부라도 밀림"까지 보는 더 엄한 머리줄 몫으로 남긴다
static func header_outside_area(root: Node, where: String) -> Array:
	var out: Array = []
	var area: Control = root.get_node_or_null(^"BlockEditor/Columns/ProgramAreaView") as Control
	var header: Node = root.get_node_or_null(^"BlockEditor/Columns/ProgramAreaView/Column/Header")
	if area == null or header == null or not area.is_visible_in_tree():
		return out
	var inside: Rect2 = area.get_global_rect().grow(UiCheck.EPS)
	for c: Node in header.get_children():
		if c is Control and (c as Control).is_visible_in_tree() and UiCheck.is_pressable(c as Control) \
				and not inside.encloses((c as Control).get_global_rect()):
			out.append("%s: %s is pushed outside the program area %s (rect %s)" % [where, String(root.get_path_to(c)), str(area.get_global_rect()),
					str((c as Control).get_global_rect())])
	return out


## @test-id UX-A02
## 히트 영역 사이 간격 ≥ 12 논리 px(퍼즐 하단 제어 바 버튼끼리 ≥ 16), 겹침 0(UX-R06).
func test_hit_area_spacing_no_overlap() -> void:
	var problems: Array = []
	var multi: Array[int] = [0]
	var visit := func(where: String, root: Node, _id: StringName) -> void:
		var controls: Array[Control] = UiCheck.hit_controls(root)
		if controls.size() > 1:
			multi[0] += 1
		problems.append_array(Array(UiCheck.spacing_problems(controls, root, where, GAP_EXEMPT)))
	await _tour.run(_sh, visit)
	_assert_tour_complete(multi[0])
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


## @test-id UX-A06
## 화면마다 주 행동(PrimaryButton·RunButton 변형) = 1(UX-R01). 누를 컨트롤이 없는 화면은 NOTHING_TO_PRESS(근거)에 있어야 하고,
## 와이어프레임에 주 행동이 없는 화면은 NO_PRIMARY(근거) — 0개여야 한다(그 화면도 2개 이상이면 실패).
func test_one_primary_action_per_screen() -> void:
	var problems: Array = []
	var judged: Array[int] = [0]
	var judged_puzzle: Array[int] = [0]
	var seen_puzzle: Array[int] = [0]
	var visit := func(where: String, root: Node, id: StringName) -> void:
		if id == &"coding_editor":
			seen_puzzle[0] += 1
		var n: int = UiCheck.primary_count(root)
		if UiCheck.hit_controls(root).is_empty():
			if not NOTHING_TO_PRESS.has(id):
				problems.append("%s: no pressable control at all — add it to NOTHING_TO_PRESS with a reason, or give it a primary action" % where)
			return
		judged[0] += 1
		if id == &"coding_editor":
			judged_puzzle[0] += 1
		var want: int = 0 if NO_PRIMARY.has(id) else 1
		if n != want:
			problems.append("%s: %d primary actions (want %d%s)" % [where, n, want, "" if want == 1 else " — " + String(NO_PRIMARY[id])])
	await _tour.run(_sh, visit)
	_assert_tour_complete(judged[0])
	assert_int(seen_puzzle[0]).override_failure_message("puzzle stops %d" % seen_puzzle[0]).is_equal(
			int(_tour.stops_by_id.get(&"coding_editor", 0)) * ScreenTour.SIZES.size() * ScreenTour.LOCALES.size())
	assert_int(judged_puzzle[0]).override_failure_message("the puzzle screen was not judged").is_equal(seen_puzzle[0])   # 퍼즐 화면 = 판정 대상(D-061)
	assert_int(int(_tour.stops_by_id.get(&"coding_editor", 0))).is_greater(ScreenTour.PUZZLE_WANT.size())   # 표의 한 상태 + 실제 W1 퍼즐 상태
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
