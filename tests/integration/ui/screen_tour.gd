extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 화면 순회(UI_UX_SPEC §11.2 "위치" — Queen D-056 C-2): UX-A01·A02·A06(headless) · UX-A03(창) ·
## IT-LO-06·08(창) · UX-A04 · AUTO-UXH H02·H13이 쓴다.
## **원형(P4-I2 — PHASE4_PLAN 부록 B-1 VR-4)**: 원형 입력 = **실제 W1 모듈**(`res://modules` — adventure_island) + 견본 W2(`tests/fixtures/modules/p4_w2` —
##   월드맵 잠김 카드)를 단 실제 셸(ShellFixture — App.boot·SceneManager WORLD_MAP·HUB·PUZZLE·UIManager·실제 테마·글꼴·카탈로그)에서 **공개 흐름 요청·화면
##   공개 메서드만으로** 만든 실제 화면 상태(VR-2 — 저장·서비스 내부를 꾸미지 않는다). 두 부분:
##   ① **W1 흐름**(walk "w1") — 메인 메뉴 → T5 월드맵(W1 카드 · W2 잠김 카드) → T6 첫 진입(오프닝 컷신 자막 · 이미 들어온 섬이면 「이야기 다시 보기」) →
##     탐험 HUD → 루미 대화(새 미션 소개) → 미션 패널(제안) → 바우 대화(잡담) → 허브 일시정지 → 모험 게시판 스테이지 선택 → 타일 s01 → 미션 패널 「시작!」
##     (수락 + T7) → 퍼즐(새 블록 카드 · 튜토리얼 · 준비 · 한 단계 · 실행 · 실패 · 같은 실패 3회 · 힌트 · 둘러보기 · 일시정지 · 📜 다시 보기 · 성공) →
##     보상(그 성공의 RewardGrant — GameManager RESULT) → T11 허브(진행 중 미션 HUD · 루미 진행 중 제안) → T5 월드맵 → 스테이지 선택(별·새로·잠김) → T12.
##   ② **화면 표**(walk "table") — UIManager 화면 표(`UIManager.SCREENS`·`MODALS`)를 그대로 열거해 인수(states_of)로 연다(메인 메뉴 위 — 뒤에 생기는 화면도
##     아무것도 고치지 않고 들어온다) + 토스트. 퍼즐 화면은 여기서 세션 없는 한 상태(실제 세션 상태는 ①).
## **멈춤(stop)** 하나 = 화면 상태 하나: walk가 멈춤마다 at_stop(stop)을 한 번 부른다 — stop = {id, state, root: Callable → Node, ensure: Callable}.
##   크기·언어 조합은 부르는 쪽이 멈춤 **안에서** 돈다(상태 먼저 — 실제 흐름 상태를 조합마다 다시 만들지 않는다). 오래 머물지 않는 상태(실행 중)는
##   ensure가 조합마다 다시 만든다(ensure(stop)). root = 그 상태의 맨 위 화면 노드(모달이면 모달 — 아래 화면은 자기 차례에 잰다) · 토스트 = OverlayRoot/ToastHost ·
##   퍼즐 화면이 자식 오버레이로 띄우는 새 블록 카드는 그 카드(모달과 같은 규칙) · 성공 멈춤은 퍼즐 화면(배너 1.2 s 뒤 보상 모달이 위에 와도 퍼즐 화면을 잰다).
## run() = headless UX-A 조합(창 크기 = UIManager.window_size_override Regular 1920×1080 · Compact 1280×720 × 언어 ko·en — headless 창은 1280×720 고정,
##   canvas_items 늘이기라 덮어쓰기에서도 논리 화면은 그 크기).
## 결정적으로: FakeClock(셸 기본 — 컷신 훅 시간이 흐르지 않아 오프닝 첫 장면 자막에 머문다) · 퍼즐 카메라 소개 건너뜀 · 보상 카운트업 끝 모양(finish_animation).
## **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink — ShellFixture 기본, 기본 저장 = 첫 실행을 마친 저장). 그 밖 실물.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const P4Shell = preload("res://tests/support/p4_shell.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
## Regular(배율 1.0 · 논리 1920×1080) · Compact(1280×720 — 배율 1.5, D-036)
const SIZES: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 720)]
const LOCALES: Array[String] = ["ko", "en"]
const SETTLE_FRAMES: int = 3
const SETTLE_MAX_MS: int = 30000
const WAIT_MAX_MS: int = 20000
const PARTS: Array[String] = ["w1", "table"]
const W1_ROOT: String = "res://modules"
## 견본 W2 루트(P5-T — 견본 id sample_w2) · module_sources()가 TestModuleRoots로 거른다(실제 W2가 있으면 이 루트는 빠진다)
const W2_ROOT: String = TestModuleRoots.SAMPLE_W2_ROOT
const W1: StringName = &"adventure_island"
const LUMI: StringName = &"adventure_island.npc_lumi"
const BAU: StringName = &"adventure_island.npc_bau"
## 퍼즐 멈춤의 스테이지 — 모험 게시판 첫 타일(첫 미션 첫 스테이지)
const W1_STAGE: StringName = &"adventure_island.s01"
## 실제 W1 퍼즐 상태(퍼즐 화면 멈춤 — 흐름 순서) → 그때 컨트롤러 상태로 기대하는 이름. tutorial = 그 섬에 처음 들어온 아이의 첫 퍼즐(새 저장에서만)
const PUZZLE_WANT: Dictionary = {
	"tutorial": ["IDLE"], "ready": ["IDLE"], "step": ["PAUSED"], "running": ["RUNNING", "WAITING_PRESENTATION"], "failed": ["FAILED"],
	"failed_again": ["FAILED"], "hint": ["FAILED"], "explored": ["EXPLORED"], "success": ["ENDING", "SUCCEEDED"],
}
## 새 저장(첫 실행을 마친 저장 — ShellFixture 기본)에서 W1 흐름이 반드시 지나는 멈춤("<화면>:<상태>") — 시험이 모두 봤는지 단언한다
const W1_STOPS_FRESH: PackedStringArray = [
	"world_map:w1_cards", "world_map:w1_locked_card", "cutscene:w1_opening", "explore_hud:w1_hub", "dialogue:w1_lumi_intro",
	"mission_panel:w1_lumi_available", "dialogue:w1_bau", "pause:w1_hub", "stage_select:w1_board", "new_block_card:w1_s01",
	"coding_editor:tutorial", "coding_editor:ready", "coding_editor:step", "coding_editor:running", "coding_editor:failed",
	"coding_editor:failed_again", "coding_editor:hint", "coding_editor:explored", "pause:w1_puzzle", "mission_panel:w1_review",
	"coding_editor:success", "reward:w1_s01", "explore_hud:w1_in_progress", "mission_panel:w1_lumi_accepted", "stage_select:w1_progress",
]

var visited: PackedStringArray = PackedStringArray()        # "<화면>:<상태>" — 멈춘 차례대로
var open_failures: PackedStringArray = PackedStringArray()  # 열지 못한 화면 · 만들지 못한 W1 상태(이유)
var puzzle_reached: Dictionary = {}                          # 퍼즐 상태 → 멈춘 순간의 컨트롤러 상태 이름(상태를 실제로 만들었는지)
var stops_by_id: Dictionary = {}                             # 화면 ID → 멈춤 수


## 모듈 루트(실제 res://modules — 출시 4개: W2는 실제 robo_factory, P5-I가 견본 W2 루트를 뺐다) — 셸 overrides "module_sources"
static func module_sources() -> Array:
	return TestModuleRoots.sources([W1_ROOT])


## 셸(실제 W1 + 견본 W2)을 띄우고 메인 메뉴까지 기다린다 — 벽시계 상한(SETTLE_MAX_MS). ShellFixture.idle()의 600프레임 상한은 headless 프레임이 아주 빨라
## 다른 작업으로 CPU가 바쁠 때 부팅 로딩(스레드)보다 먼저 닳는다(실측). 끝나지 않으면 null이 아니라 실패를 시험이 단언한다.
static func open_shell(suite: Node, overrides: Dictionary = {}) -> ShellFixture:
	var sh := ShellFixture.new()
	var o: Dictionary = overrides.duplicate()
	if not o.has("module_sources"):
		o["module_sources"] = module_sources()
	await sh.open(suite, o, false)
	var t0: int = Time.get_ticks_msec()
	while sh.services.game.is_transitioning() or sh.scenes().is_transitioning():
		if Time.get_ticks_msec() - t0 > SETTLE_MAX_MS:
			push_warning("screen_tour: shell did not reach the main menu in %d ms" % SETTLE_MAX_MS)
			break
		await suite.get_tree().process_frame
	await sh.frames(2)
	return sh


## 화면 ID → 화면 표 상태들. "args" = UIManager에 넘길 인수, "call" = [메서드, 인수…](연 뒤 화면 노드에 — 공개 메서드만) ·
## "calls" = 그런 [메서드, 인수…] 여럿(차례대로 — P6-I1).
## 표에 없는 화면은 [{"state": "default", "args": {}}] — 인수가 꼭 필요한 새 화면은 여기에 한 줄 더한다(열지 못하면 순회가 실패로 알린다).
## 실제 W1 상태(월드맵 카드·스테이지 타일·미션 제안·보상·대화·컷신·HUD·일시정지·퍼즐)는 W1 흐름 멈춤이 만든다(이 표는 인수 없이 여는 자동 열거).
static func states_of(screen_id: StringName) -> Array[Dictionary]:
	match screen_id:
		&"boot_error":
			return [{"state": "boot_failed", "args": {"error": BokoError.make(&"core_catalog_invalid", "ux-a tour", "core.ui.notice.boot_failed")}},
					{"state": "already_running", "args": {"error": BokoError.make(&"already_running", "ux-a tour", "core.ui.notice.already_running")}}]
		&"settings":   # (P6-I1 — 요청 R-F3-6) ℹ 정보 탭: 「만든 사람들」(접힘) · 라이선스 전문 펼침(BUG-0084 — 원문 안 웹 주소는 UX-H10 예외, Queen D-120 Q-F3-2)
			# (P7-O2 — BUG-0093 고침과 같은 커밋, PHASE7_PLAN 부록 A) 설정 탭 일곱 모두 — 화면 · 보기 편하게 · 게임 · 보호자 탭을 더했다(선택 단추 줄이 넘치던 탭.
			# 고치기 전에 더하면 창 게이트 UX-A03이 그 넘침으로 실패한다)
			return [{"state": "sound", "args": {}}, {"state": "display", "args": {}, "call": [&"select_tab", &"display"]},
					{"state": "language", "args": {}, "call": [&"select_tab", &"language"]},
					{"state": "accessibility", "args": {}, "call": [&"select_tab", &"accessibility"]},
					{"state": "gameplay", "args": {}, "call": [&"select_tab", &"gameplay"]},
					{"state": "parent", "args": {}, "call": [&"select_tab", &"parent"]},
					{"state": "info", "args": {}, "call": [&"select_tab", &"info"]},
					{"state": "info_licenses", "args": {}, "calls": [[&"select_tab", &"info"], [&"set_licenses_shown", true]]}]
		&"notice":
			return [{"state": "read_only", "args": {"key": "core.ui.notice.read_only"}}]
		&"confirm":
			return [{"state": "quit", "args": {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
					"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"}}]
		&"first_run":
			return [{"state": "language", "args": {}}, {"state": "nickname", "args": {}, "call": [&"press_next"]}]
		&"character_status":   # (P6-CS) WF-12 탭 넷 — 탭마다 내용이 다르다(args {tab})
			return [{"state": "wardrobe", "args": {"tab": &"wardrobe"}}, {"state": "record", "args": {"tab": &"record"}},
					{"state": "achievements", "args": {"tab": &"achievements"}}, {"state": "collection", "args": {"tab": &"collection"}}]
		&"learning_guide":   # (P6-LG CR-LG-3 · 등록 P6-I0) WF-13 탭 다섯 — 탭마다 내용이 다르다(args {tab})
			return [{"state": "blocks", "args": {"tab": &"blocks"}}, {"state": "learned", "args": {"tab": &"learned"}},
					{"state": "journal", "args": {"tab": &"journal"}}, {"state": "parents", "args": {"tab": &"parents"}},
					{"state": "tutorial", "args": {"tab": &"tutorial"}}]
		&"parent_corner":   # (P6-PC CR-PC-7 · 등록 P6-I0) WF-11 §2 관문(2초 꾹) · 관문을 지난 내용(한 줄 목록)
			return [{"state": "gate", "args": {}}, {"state": "content", "args": {}, "call": [&"pass_gate"]}]
		&"break_reminder":   # (P6-PC CR-PC-7 · 등록 P6-I0) WF-14 §5 쉬어 가기 카드
			return [{"state": "card", "args": {"minutes": 20}}]
	return [{"state": "default", "args": {}}]


## 표 순서를 고정(사전 키 순서에 기대지 않게)
static func screen_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: Variant in UIManager.SCREENS.keys():
		out.append(StringName(id))
	out.sort()
	return out


static func modal_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: Variant in UIManager.MODALS.keys():
		out.append(StringName(id))
	out.sort()
	return out


## 멈춤의 상태가 지금도 그대로인지 확인하고 아니면 다시 만든다(실행 중처럼 오래 머물지 않는 상태 — 조합을 재기 전에 부른다)
static func ensure(stop: Dictionary) -> void:
	var e: Callable = stop.get("ensure", Callable()) as Callable
	if e.is_valid():
		await e.call()


## 멈춤의 판정 단위 노드(맨 위 화면·모달·카드·토스트 자리)
static func root_of(stop: Dictionary) -> Node:
	var r: Callable = stop.get("root", Callable()) as Callable
	return r.call() as Node if r.is_valid() else null


# ================================================================================================ 순회

## 모든 멈춤 × 크기 × 언어(headless UX-A). visit = func(where: String, root: Node, screen_id: StringName) -> void(await 가능)
func run(sh: ShellFixture, visit: Callable, sizes: Array[Vector2i] = SIZES, locales: Array[String] = LOCALES) -> void:
	var ui: UIManager = sh.ui()
	var each := func(stop: Dictionary) -> void:
		for size: Vector2i in sizes:
			ui.window_size_override = size
			ui.recompute_scale()
			await sh.frames(SETTLE_FRAMES)
			for loc: String in locales:
				sh.services.settings.set_locale(loc)
				await sh.frames(SETTLE_FRAMES)
				await ensure(stop)
				var where: String = "%dx%d/%s/%s:%s" % [size.x, size.y, loc, String(stop["id"]), String(stop["state"])]
				await visit.call(where, root_of(stop), stop["id"] as StringName)
	await walk(sh, each)
	ui.window_size_override = Vector2i.ZERO
	ui.recompute_scale()
	sh.services.settings.set_locale("ko")
	await sh.frames(2)


## 멈춤을 차례로 만든다(parts = "w1" · "table" — PARTS 순서로). at_stop = func(stop: Dictionary) -> void(await 가능) — 멈춤마다 한 번
func walk(sh: ShellFixture, at_stop: Callable, parts: Array[String] = PARTS) -> void:
	if parts.has("w1"):
		await _walk_w1(sh, at_stop)
		await _back_to_menu(sh)
	if parts.has("table"):
		await _walk_table(sh, at_stop)


## 멈춤 하나 — 기록하고 at_stop을 부른다. root 없으면 맨 위 화면
func _stop(sh: ShellFixture, at_stop: Callable, id: StringName, state: String, root: Callable = Callable(), ensure_fn: Callable = Callable()) -> void:
	var ui: UIManager = sh.ui()
	var r: Callable = root if root.is_valid() else func() -> Node: return ui.get_top_screen()
	var stop: Dictionary = {"id": id, "state": state, "root": r, "ensure": ensure_fn}
	await ensure(stop)
	visited.append("%s:%s" % [id, state])
	stops_by_id[id] = int(stops_by_id.get(id, 0)) + 1
	if id == &"coding_editor" and PUZZLE_WANT.has(state):
		var screen := root_of(stop) as CodingEditorScreen
		var c: ExecutionController = screen.get_controller() if screen != null else null
		puzzle_reached[state] = ExecutionController.State.keys()[c.get_state()] if c != null else "none"
	await at_stop.call(stop)


func _fail(step: String, why: String) -> void:
	open_failures.append("w1/%s: %s" % [step, why])


## 조건이 참이 될 때까지 실제 프레임(벽시계 상한). 넘으면 false
func _until(sh: ShellFixture, cond: Callable, max_ms: int = WAIT_MAX_MS) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > max_ms:
			return false
		await sh.suite.get_tree().process_frame
	return true


func _top_is(sh: ShellFixture, id: StringName) -> bool:
	return await _until(sh, func() -> bool: return sh.ui().top_screen_id() == id)


## 흐름이 메인 메뉴가 아니면 공개 요청으로 돌아간다(모달 닫기 · 일시정지 풀기 · T11/T12)
func _back_to_menu(sh: ShellFixture) -> void:
	var game: GameManager = sh.services.game
	await sh.idle()
	if game.has_overlay(GameState.Overlay.PAUSED):
		game.set_overlay(GameState.Overlay.PAUSED, false)
	var flow: GameState.Flow = game.get_state()
	if flow == GameState.Flow.PUZZLE or flow == GameState.Flow.RESULT:
		game.leave_stage(Route.Kind.MAIN_MENU)
	elif flow == GameState.Flow.HUB or flow == GameState.Flow.WORLD_MAP:
		game.back_to_main_menu()
	await sh.idle()
	while sh.ui().top_screen_id() != &"main_menu" and sh.ui().get_stack_ids().size() > 1:
		sh.ui().pop()
	await sh.frames(2)


# ------------------------------------------------------------------------------------------------ ① W1 흐름

func _walk_w1(sh: ShellFixture, at_stop: Callable) -> void:
	var p := P4Shell.new()
	p.suite = sh.suite
	p.sh = sh
	var ui: UIManager = sh.ui()
	var game: GameManager = sh.services.game
	# --- 월드맵(T5 — 메인 메뉴 「🗺 월드맵」과 같은 요청): W1 열린 카드 · W2 잠김 카드(남은 조건 한 줄)
	if not await p.to_world_map():
		_fail("world_map", "T5 did not reach WORLD_MAP (flow %s)" % GameState.flow_name(game.get_state()))
		return
	var map := ui.get_top_screen() as WorldMapScreen
	if map == null:
		_fail("world_map", "top screen is %s" % ui.top_screen_id())
		return
	await _stop(sh, at_stop, &"world_map", "w1_cards")
	var w2: StringName = TestModuleRoots.w2_id()   # 지금의 W2(P5-T)
	if map.get_tag_ids().has(w2):
		map.select_world(w2)
		await sh.frames(2)
		await _stop(sh, at_stop, &"world_map", "w1_locked_card")
	map.select_world(W1)
	await sh.frames(2)
	# --- 허브: 첫 진입(「들어가기」 T6 → 오프닝) · 이미 들어온 섬이면 「🎬 이야기 보기」(replay_world_intro → 같은 오프닝)
	var entered: bool = sh.services.save.get_progress_view().get_world_record(W1).get("first_entered_at", null) != null
	if entered and map.get_replay_button().visible:
		map.get_replay_button().pressed.emit()
	else:
		map.press_enter()
	await sh.idle()
	var hub: WorldHubController = p.hub()
	if hub == null:
		_fail("hub", "no hub after entering (flow %s, transitions %s)" % [GameState.flow_name(game.get_state()), str(p.transitions)])
		return
	if not await _until(sh, func() -> bool: return hub.get_busy() == &"cutscene" and ui.top_screen_id() == &"cutscene"):
		_fail("cutscene", "the opening did not start (busy %s, top %s)" % [hub.get_busy(), ui.top_screen_id()])
		return
	await _stop(sh, at_stop, &"cutscene", "w1_opening")
	hub.get_hook_host().skip_cutscene()                                 # ⏭ 건너뛰기와 같은 길
	if not await _until(sh, func() -> bool: return hub.get_busy() == &"" and ui.top_screen_id() == &"explore_hud"):
		_fail("explore_hud", "cutscene did not end into the HUD (busy %s, top %s)" % [hub.get_busy(), ui.top_screen_id()])
		return
	await sh.frames(2)
	await _stop(sh, at_stop, &"explore_hud", "w1_hub")
	# --- 루미: 새 미션이면 소개 대사 → 끝나면 허브가 미션 패널(제안)을 연다 · 진행 중이면 바로 미션 패널
	if not await _talk_and_offer(sh, at_stop, hub, LUMI, "lumi"):
		return
	# --- 바우: 대사(미션이 잠겼으면 잡담 — 데이터가 정함) → 건너뛰기
	var bau: DialogueBox = hub.talk_to(BAU)
	if bau == null:
		_fail("dialogue", "talking to Bau opened no dialogue (busy %s)" % hub.get_busy())
		return
	await sh.frames(2)
	await _stop(sh, at_stop, &"dialogue", "w1_bau")
	bau.skip()
	await sh.frames(3)
	if ui.top_screen_id() == &"mission_panel":                          # 바우 미션이 열려 있었으면 소개 뒤 패널 — 나중에
		ui.close_modal(&"mission_panel")
		await sh.frames(2)
	# --- 허브 일시정지(Esc → T14): 계속하기 · 🏠 출발점으로 · 월드맵 · 설정 · 메인 메뉴
	# (P6-F1 BUG-0079) 첫 방문 「조작 안내」 카드가 떠 있으면 첫 Esc는 카드를 닫는다(뒤로 규칙 — 맨 위 것부터) — 그다음 Esc가 일시정지
	var hud_now: ExploreHud = ui.get_top_screen() as ExploreHud
	if hud_now != null and hud_now.is_controls_card_visible():
		sh.input().trigger(&"ui_back")
		await sh.frames(2)
		if hud_now.is_controls_card_visible() or ui.top_screen_id() != &"explore_hud":
			_fail("explore_hud", "Esc did not close the controls card first (top %s)" % ui.top_screen_id())
			return
	if await p.open_pause() == null:
		_fail("pause", "Esc in the hub did not open the pause menu (top %s)" % ui.top_screen_id())
		return
	await _stop(sh, at_stop, &"pause", "w1_hub")
	game.set_overlay(GameState.Overlay.PAUSED, false)
	await sh.frames(3)
	# --- 모험 게시판 → 스테이지 선택 → 타일 → 미션 패널 「시작!」(처음이면 수락) → T7 퍼즐
	if hub.open_stage_select() == null or not await _top_is(sh, &"stage_select"):
		_fail("stage_select", "the adventure board did not open the stage list (top %s)" % ui.top_screen_id())
		return
	await sh.frames(2)
	await _stop(sh, at_stop, &"stage_select", "w1_board")
	(ui.get_top_screen() as StageSelectScreen).press_tile(W1_STAGE)
	if not await _top_is(sh, &"mission_panel"):
		_fail("stage_select", "tile %s opened no mission panel (top %s)" % [W1_STAGE, ui.top_screen_id()])
		return
	var start: Button = ui.get_top_screen().find_child("Start", true, false) as Button
	if start == null or start.disabled:
		_fail("mission_panel", "no enabled 「시작!」 for %s" % W1_STAGE)
		return
	start.pressed.emit()
	await sh.idle()
	var screen := ui.get_top_screen() as CodingEditorScreen
	if screen == null or p.stage() == null:
		_fail("puzzle", "「시작!」 did not open the puzzle (flow %s, top %s)" % [GameState.flow_name(game.get_state()), ui.top_screen_id()])
		return
	p.screen = screen
	p.stage().get_camera_rig().skip_intro()
	await sh.frames(3)                                                  # 안내(새 블록 카드 → 튜토리얼)는 화면이 다음 틀에 띄운다
	if not await _walk_puzzle(sh, at_stop, p, screen):
		return
	# --- 보상 뒤 T11 허브: 진행 중 미션 HUD · 루미 = 진행 중 제안
	if not game.leave_stage(Route.Kind.HUB).ok:
		_fail("hub_return", "T11 to the hub was rejected (flow %s)" % GameState.flow_name(game.get_state()))
		return
	await sh.idle()
	hub = p.hub()
	if hub == null or not await _top_is(sh, &"explore_hud"):
		_fail("hub_return", "no hub HUD after T11 (top %s)" % ui.top_screen_id())
		return
	await sh.frames(3)
	await _until(sh, func() -> bool: return hub.get_busy() == &"")
	await _stop(sh, at_stop, &"explore_hud", "w1_in_progress")
	if not await _talk_and_offer(sh, at_stop, hub, LUMI, "lumi"):
		return
	# --- HUD 「월드맵」(T5) → 「스테이지」 → 스테이지 선택(별·새로·잠김) → ← → T12
	var hud := ui.get_top_screen() as ExploreHud
	if hud == null:
		_fail("world_map_return", "HUD is not on top (%s)" % ui.top_screen_id())
		return
	hud.get_world_map_button().pressed.emit()
	await sh.idle()
	map = ui.get_top_screen() as WorldMapScreen
	if map == null:
		_fail("world_map_return", "HUD 「월드맵」 did not open the world map (top %s)" % ui.top_screen_id())
		return
	map.select_world(W1)
	map.get_stages_button().pressed.emit()
	if not await _top_is(sh, &"stage_select"):
		_fail("stage_select", "「스테이지」 did not open the stage list (top %s)" % ui.top_screen_id())
		return
	await sh.frames(2)
	await _stop(sh, at_stop, &"stage_select", "w1_progress")
	ui.pop()
	await sh.frames(2)


## NPC에게 말 걸기 → (대사가 있으면) 대화 멈춤 → 끝까지 「다음」 → 허브가 연 미션 패널 멈춤 → 나중에(닫기). 상태 이름 = 그 제안 상태
func _talk_and_offer(sh: ShellFixture, at_stop: Callable, hub: WorldHubController, npc: StringName, tag: String) -> bool:
	var ui: UIManager = sh.ui()
	var box: DialogueBox = hub.talk_to(npc)
	if box != null:
		await sh.frames(2)
		await _stop(sh, at_stop, &"dialogue", "w1_%s_intro" % tag)
		for i: int in range(64):                                         # 「다음 ▶」: 글자 다 보이기 → 다음 줄 → 마지막 다음 = 끝(스스로 닫힘)
			if not is_instance_valid(box) or not box.is_inside_tree():
				break
			box.advance()
			await sh.frames(1)
	if not await _top_is(sh, &"mission_panel"):
		_fail("mission_panel", "talking to %s opened no mission panel (top %s, busy %s)" % [npc, ui.top_screen_id(), hub.get_busy()])
		return false
	await sh.frames(2)
	var panel := ui.get_top_screen() as MissionPanel
	var state: String = String(panel.get_shown().get("state", "")) if panel != null else ""
	await _stop(sh, at_stop, &"mission_panel", "w1_%s_%s" % [tag, state])
	ui.close_modal(&"mission_panel")
	await sh.frames(2)
	return true


## 퍼즐(실제 W1 스테이지 — 실제 SceneManager PUZZLE · 컨트롤러 · PuzzleStage) 멈춤들. 프로그램 = 그 스테이지 기준 해답(★3 · 실패 해답) — 편집 연산으로
func _walk_puzzle(sh: ShellFixture, at_stop: Callable, p: P4Shell, screen: CodingEditorScreen) -> bool:
	var ui: UIManager = sh.ui()
	var game: GameManager = sh.services.game
	var sid: StringName = W1_STAGE
	var par: Dictionary = p.reference_program(sid, 3)
	var fail: Dictionary = _failing_program(sh, sid)
	if par.is_empty() or fail.is_empty():
		_fail("puzzle", "%s has no ★3 / failing reference solution" % sid)
		return false
	var session: StageSession = p.session()
	var bar: ControlBar = screen.control_bar
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	# 새 블록 카드(그 섬 첫 진입 기록이 있고 아직 본 적 없는 블록) → 「알겠어」 → 튜토리얼 1단계(코치 마크) → ⏭ 건너뛰기
	if is_instance_valid(screen.new_block_card):
		var card: NewBlockCard = screen.new_block_card
		await _stop(sh, at_stop, &"new_block_card", "w1_s01", func() -> Node: return card if is_instance_valid(card) else null)
		card.ok_button().pressed.emit()
		await sh.frames(3)
	if screen.tutorial.is_active():
		await _stop(sh, at_stop, &"coding_editor", "tutorial")
		screen.coach.skip_button().pressed.emit()
		await sh.frames(2)
	# 준비: ★3 해답을 놓은 상태
	Puzzle.set_program(session, par)
	await sh.frames(3)
	await _stop(sh, at_stop, &"coding_editor", "ready")
	# 한 단계(처음이면 한 단계 코치 말풍선 → 「다음」으로 닫음) → PAUSED
	bar.step_button.pressed.emit()
	if not await _until(sh, func() -> bool: return screen.get_controller().get_state() == ExecutionController.State.PAUSED):
		_fail("puzzle", "one step did not end in PAUSED (%s)" % p.state_name())
		return false
	if screen.is_step_tip_open():
		screen.coach.next_button().pressed.emit()
	await sh.frames(2)
	await _stop(sh, at_stop, &"coding_editor", "step")
	# 실행 중(실패 해답 — 걷는 도중): 조합마다 아직 걷는 중인지 보고 아니면 처음 자리로 → 다시 실행
	var running := func() -> void:
		var c: ExecutionController = screen.get_controller()
		if c != null and (c.get_state() == ExecutionController.State.RUNNING or c.get_state() == ExecutionController.State.WAITING_PRESENTATION):
			return
		await _start_walking(sh, p, screen, fail)
	await _start_walking(sh, p, screen, fail)
	await _stop(sh, at_stop, &"coding_editor", "running", Callable(), running)
	# 실패(실패 패널) → 같은 실패 3회(힌트 미리 보기) → 💡 힌트(1단계 카드)
	if not await p.wait_state(ExecutionController.State.FAILED):
		_fail("puzzle", "the failing solution did not fail (%s)" % p.state_name())
		return false
	await sh.frames(2)
	await _stop(sh, at_stop, &"coding_editor", "failed")
	for i: int in range(2):
		var before: int = overlay.get_failure_repeat()
		bar.run_button.pressed.emit()
		if not await _until(sh, func() -> bool: return overlay.get_failure_repeat() > before and \
				screen.get_controller().get_state() == ExecutionController.State.FAILED):
			_fail("puzzle", "the same failure again did not fail (%s, repeat %d)" % [p.state_name(), overlay.get_failure_repeat()])
			return false
	await sh.frames(2)
	await _stop(sh, at_stop, &"coding_editor", "failed_again")
	bar.hint_button.pressed.emit()
	await sh.frames(2)
	if not overlay.hint_card.visible:
		_fail("puzzle", "💡 did not show the hint card")
		return false
	await _stop(sh, at_stop, &"coding_editor", "hint")
	overlay.hide_hint()
	# 둘러보기(▶ 해 보기 즉시 실행 — EXPLORED)
	screen.editor.instant_requested.emit(ProgramBuilder.program(ProgramBuilder.main([ProgramBuilder.move(1)])))
	if not await p.wait_state(ExecutionController.State.EXPLORED):
		_fail("puzzle", "instant run did not end in EXPLORED (%s)" % p.state_name())
		return false
	await sh.frames(2)
	await _stop(sh, at_stop, &"coding_editor", "explored")
	# 퍼즐 일시정지(Esc → T14 — 다시 실행·처음 자리로 · 👪 어른과 함께)
	if await p.open_pause() == null:
		_fail("pause", "Esc in the puzzle did not open the pause menu (top %s)" % ui.top_screen_id())
		return false
	await _stop(sh, at_stop, &"pause", "w1_puzzle")
	game.set_overlay(GameState.Overlay.PAUSED, false)
	await sh.frames(3)
	# 📜 미션 다시 보기(review)
	screen.open_mission_review()
	if not await _top_is(sh, &"mission_panel"):
		_fail("mission_panel", "📜 did not open the mission review (top %s)" % ui.top_screen_id())
		return false
	await sh.frames(2)
	await _stop(sh, at_stop, &"mission_panel", "w1_review")
	ui.close_modal(&"mission_panel")
	await sh.frames(2)
	# 성공(★3 해답 → 평가 사슬 → RESULT) → 배너 1.2 s 뒤 보상(그 성공의 RewardGrant)
	bar.reset_pressed.emit()
	await sh.frames(2)
	Puzzle.set_program(session, par)
	await sh.frames(2)
	bar.run_button.pressed.emit()
	if not await _until(sh, func() -> bool: return game.get_state() == GameState.Flow.RESULT):
		_fail("puzzle", "the ★3 solution did not reach RESULT (%s)" % p.state_name())
		return false
	await sh.frames(2)
	await _stop(sh, at_stop, &"coding_editor", "success", func() -> Node: return screen if is_instance_valid(screen) else null)
	if not await _top_is(sh, &"reward"):
		_fail("reward", "no reward after the success (top %s)" % ui.top_screen_id())
		return false
	var reward := ui.get_top_screen() as RewardScreen
	if reward == null or game.get_last_grant() == null:
		_fail("reward", "reward screen without the GameManager grant")
		return false
	reward.finish_animation()
	await sh.frames(2)
	await _stop(sh, at_stop, &"reward", "w1_s01")
	return true


## 처음 자리로 → 프로그램 → 실행 → 보코가 걷기 시작할 때까지
func _start_walking(sh: ShellFixture, p: P4Shell, screen: CodingEditorScreen, program: Dictionary) -> void:
	screen.control_bar.reset_pressed.emit()
	await sh.frames(2)
	Puzzle.set_program(p.session(), program)
	await sh.frames(1)
	screen.control_bar.run_button.pressed.emit()
	if not await p.wait_walking():
		_fail("puzzle", "Boko did not start walking (%s)" % p.state_name())


## 스테이지의 실패 기준 해답(expect.success = false — 데이터가 정한 실패 프로그램, 첫째)
static func _failing_program(sh: ShellFixture, stage_id: StringName) -> Dictionary:
	var st: StageDefinition = sh.services.worlds.get_stage(stage_id)
	if st == null:
		return {}
	for sol: Dictionary in st.reference_solutions():
		if not bool((sol.get("expect", {}) as Dictionary).get("success", true)):
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	return {}


# ------------------------------------------------------------------------------------------------ ② 화면 표

func _walk_table(sh: ShellFixture, at_stop: Callable) -> void:
	var ui: UIManager = sh.ui()
	for id: StringName in screen_ids():
		for st: Dictionary in states_of(id):
			var node: Control = ui.push(id, st["args"] as Dictionary)
			if node == null:
				open_failures.append("%s:%s" % [id, st["state"]])
				continue
			await _after_open(sh, node, st)
			await _stop(sh, at_stop, id, String(st["state"]))
			ui.pop()
			await sh.frames(1)
	for id: StringName in modal_ids():
		for st: Dictionary in states_of(id):
			var node: Control = ui.open_modal(id, st["args"] as Dictionary)
			if node == null:
				open_failures.append("%s:%s" % [id, st["state"]])
				continue
			await _after_open(sh, node, st)
			await _stop(sh, at_stop, id, String(st["state"]))
			ui.close_modal(id)
			await sh.frames(1)
	# 토스트(UIManager.TOAST_SCENE — 화면 표 밖의 알림 층) — 멈춤 동안 머물게 길게
	ui.show_toast("core.ui.toast.save_failed", {}, 3600.0)
	await sh.frames(SETTLE_FRAMES)
	var toast_host: Node = (sh.main.call(&"overlay_root") as Node).get_node_or_null(^"ToastHost")
	if toast_host != null:
		await _stop(sh, at_stop, &"toast", "save_failed", func() -> Node: return toast_host)


func _after_open(sh: ShellFixture, node: Control, st: Dictionary) -> void:
	if st.has("call"):
		var c: Array = st["call"]
		node.callv(StringName(c[0]), c.slice(1))
	for c2: Variant in (st.get("calls", []) as Array):
		node.callv(StringName((c2 as Array)[0]), (c2 as Array).slice(1))
	await sh.frames(SETTLE_FRAMES)


# ================================================================================================ 확인

## 퍼즐 상태를 실제로 만들었는가(컨트롤러 상태) — 어긋난 줄(빈 = 통과). 새 저장 흐름의 퍼즐 멈춤 전부
func puzzle_state_problems() -> PackedStringArray:
	var out := PackedStringArray()
	for k: Variant in PUZZLE_WANT.keys():
		if not (PUZZLE_WANT[k] as Array).has(String(puzzle_reached.get(k, "none"))):
			out.append("puzzle state %s: controller was %s" % [k, puzzle_reached.get(k, "none")])
	return out


## 새 저장 W1 흐름의 멈춤 중 지나지 않은 것(빈 = 통과)
func w1_missing() -> PackedStringArray:
	var out := PackedStringArray()
	for s: String in W1_STOPS_FRESH:
		if not visited.has(s):
			out.append(s)
	return out


## 표의 모든 화면·모달이 적어도 한 상태로 열렸는지(자동 포함이 실제로 일어났는지) — 빠진 ID 목록
func not_visited() -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array[StringName] = screen_ids()
	ids.append_array(modal_ids())
	for id: StringName in ids:
		var seen := false
		for v: String in visited:
			if v.begins_with(String(id) + ":"):
				seen = true
				break
		if not seen:
			out.append(String(id))
	return out
