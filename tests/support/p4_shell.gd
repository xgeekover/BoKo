extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다 — P4-G 단계 3] **P4 흐름 셸**: 실제 셸(ShellFixture — main.tscn + App.boot, 실제 SceneManager
## WORLD_MAP·HUB·PUZZLE 경로 · UIManager · InputManager · Main의 트리 일시정지 · 실제 일시정지 메뉴) + **실제 모듈 루트**(기본 res://modules = W1
## adventure_island — 브리프 §2 "새 시험은 가능하면 실제 모듈"). 들어가는 길 = GameManager 흐름 요청만(T5·T6·T7·T11 …) — 서비스 내부를 꾸미지 않는다.
## 저장 = 넘긴 save_storage(없으면 TestServices 기본 InMemorySaveStorage). save_text를 주면 부팅 전에 그 저장 문서를 PRIMARY로 둔다(입력 견본 —
## tests/fixtures/saves/v1/*.json, 진행을 만드는 공개 경로를 대신하지 않는 "이미 있던 저장 파일"). save_text가 없으면 ShellFixture 기본 = "첫 실행을
## 마친 저장"(P4-I1 — Queen D-084 묶음 A), 첫 실행 화면을 보는 시험만 overrides "first_run": true(빈 저장).
## 프레임 = 실제 트리 프레임(전환 연출 길이 0 — ShellFixture). 기다림 상한 = 벽시계(WAIT_MAX_MS).
## 쓰는 곳: tests/integration/{module,scene,save,coding}의 P4-G 시험(IT-MR · LK-T02·T04·T07 · IT-SL-09 · ES-T03·T10·T13·T14). P4-I가 다시 써도 된다.

const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const Puzzle := preload("res://tests/integration/coding/puzzle_screen_support.gd")
const W1_ROOT: String = "res://modules"
## 견본 W2 루트(P4 변형 — 견본 module_id `sample_w2`, P5-T). open()이 TestModuleRoots.filter로 거른다 — 실제 W2(`robo_factory`)가
## res://modules에 있으면 이 루트는 빠지고 실제 W2가 쓰인다. W2 id는 상수가 아니라 w2()(지금의 W2)
const W2_ROOT: String = TestModuleRoots.SAMPLE_W2_ROOT
const W1: StringName = &"adventure_island"
const W1_S01: StringName = &"adventure_island.s01"
const WAIT_MAX_MS: int = 20000
const END_STATES: Array[ExecutionController.State] = [ExecutionController.State.SUCCEEDED, ExecutionController.State.FAILED,
		ExecutionController.State.STOPPED, ExecutionController.State.EXPLORED, ExecutionController.State.CLOSED]

var suite: Node = null
var sh: ShellFixture = null
var screen: CodingEditorScreen = null
## 셸 SceneManager 전환 기록(시작 순) — {kind, world_id, ok, code}
var transitions: Array[Dictionary] = []


## 지금의 W2 id — 실제 robo_factory가 res://modules에 있으면 그것, 없으면 견본 sample_w2(TestModuleRoots)
static func w2() -> StringName:
	return TestModuleRoots.w2_id()


## roots = 모듈 루트(ResModuleSource) — overrides에 module_sources가 있으면 그것. save_text = 부팅 전에 둘 저장 문서(PRIMARY).
## overrides = ShellFixture/TestServices 키(config·clock·platform·save_storage·module_probe …)
func open(p_suite: Node, overrides: Dictionary = {}, roots: Array = [W1_ROOT], save_text: String = "") -> void:
	suite = p_suite
	sh = ShellFixture.new()
	var o: Dictionary = overrides.duplicate()
	if not o.has("module_sources"):
		o["module_sources"] = TestModuleRoots.sources(roots)
	if not save_text.is_empty():
		var storage: SaveStoragePort = o.get("save_storage", null) as SaveStoragePort
		if storage == null:
			var clock: ClockPort = o.get("clock", null) as ClockPort
			if clock == null:
				clock = FakeClock.new()
				o["clock"] = clock
			storage = InMemorySaveStorage.new(clock)
			o["save_storage"] = storage
		if storage is InMemorySaveStorage:
			(storage as InMemorySaveStorage).put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, save_text)
	await sh.open(suite, o)
	sh.scenes().transition_finished.connect(_on_transition_finished)
	sh.scenes().transition_failed.connect(_on_transition_failed)


func services() -> AppServices:
	return sh.services


func game() -> GameManager:
	return sh.services.game


func flow() -> GameState.Flow:
	return sh.services.game.get_state()


func idle(extra: int = 2) -> void:
	await sh.idle(extra)


## T5(메인 메뉴·허브 → 월드맵) → 전환 끝까지. 도착 = true
func to_world_map() -> bool:
	if not game().open_world_map().ok:
		return false
	await sh.idle()
	return flow() == GameState.Flow.WORLD_MAP


## (월드맵이 아니면 먼저 T5) → T6 그 섬 → 전환 끝까지. 허브 도착 = true(실패면 T18 대체 경로까지 기다리고 false)
func enter_world(world_id: StringName, anchor: StringName = &"") -> bool:
	if flow() != GameState.Flow.WORLD_MAP and not await to_world_map():
		return false
	if not game().enter_world(world_id, anchor).ok:
		return false
	await sh.idle()
	return flow() == GameState.Flow.HUB and hub() != null


## 지금 허브(ContentRoot의 WorldHubController — 없으면 null)
func hub() -> WorldHubController:
	return sh.scenes().get_current_content() as WorldHubController


## T7(허브·월드맵) → 퍼즐 화면(실제 SceneManager PUZZLE). program이 있으면 편집 원본에 넣는다(편집 연산). 도착 = true
func enter_stage(stage_id: StringName, program: Dictionary = {}) -> bool:
	if not game().enter_stage(stage_id).ok:
		return false
	await sh.idle()
	screen = sh.ui().get_top_screen() as CodingEditorScreen
	if screen == null or stage() == null:
		return false
	stage().get_camera_rig().skip_intro()
	if not program.is_empty():
		Puzzle.set_program(session(), program)
	await sh.frames(2)
	return true


## (P4-I1 — Queen D-084 묶음 B) 이 스테이지의 안내(새 블록 카드 · 튜토리얼 · 한 단계 첫 말풍선 — 그 섬 첫 진입 기록이 있으면 퍼즐 화면이 띄운다,
## Q-R1)를 **이미 본 아이**로: 제품이 안내를 닫거나 끝낼 때 남기는 같은 기록(ProgressionService.mark_seen — 저장 ui_state.seen_blocks · seen_tips)을
## 퍼즐에 들어가기 전에 남긴다. Esc·단축키를 쓰는 흐름 시험(ES-T)이 맨 위 덮개(카드)에 가리지 않게 — 안내 자체를 보는 시험은 P4-R 시험이 맡는다
## (tests/integration/ui/test_coach_tutorial.gd 등). 남긴 것: 팔레트 블록 전부 · "tutorial:<stage_id>" · 한 단계 첫 말풍선
func mark_stage_guides_seen(stage_id: StringName) -> void:
	var prog: ProgressionService = sh.services.progression
	var st: StageDefinition = sh.services.worlds.get_stage(stage_id)
	if st != null:
		var pal: Result = PaletteSpec.from_dict(st.palette)
		if pal.ok:
			for b: StringName in (pal.value as PaletteSpec).blocks:
				prog.mark_seen(&"block", b)
	prog.mark_seen(&"tip", TutorialDirector.seen_id(stage_id))
	prog.mark_seen(&"tip", CodingEditorScreen.STEP_TIP_ID)


## 스테이지의 기준 해답 프로그램(expect.success ∧ stars — 없으면 {})
func reference_program(stage_id: StringName, stars: int = 3) -> Dictionary:
	var st: StageDefinition = sh.services.worlds.get_stage(stage_id)
	if st == null:
		return {}
	for sol: Dictionary in st.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(e.get("success", false)) and int(e.get("stars", 0)) == stars:
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	return {}


func session() -> StageSession:
	return sh.services.stage_manager.get_session()


func stage() -> PuzzleStage:
	return sh.scenes().get_current_content() as PuzzleStage


func controller() -> ExecutionController:
	return screen.get_controller() if screen != null and is_instance_valid(screen) else null


func presenter() -> BoardPresenter:
	var st: PuzzleStage = stage()
	return st.get_presenter() if st != null else null


func state_name() -> String:
	var c: ExecutionController = controller()
	return ExecutionController.State.keys()[c.get_state()] if c != null else "none"


func set_speed(multiplier: float) -> void:
	sh.services.settings.set_value(&"gameplay", &"execution_speed", multiplier)


func press_run() -> void:
	screen.control_bar.run_button.pressed.emit()


func press_step() -> void:
	screen.control_bar.step_button.pressed.emit()


## 맨 위 화면이 일시정지 메뉴면 그 노드(아니면 null)
func pause_menu() -> Control:
	return sh.ui().get_top_screen() if sh.ui().top_screen_id() == &"pause" else null


## 아이의 Esc(UIManager 뒤로 → 화면 handle_back → T14) → 일시정지 메뉴가 뜰 때까지
func open_pause() -> Control:
	if not sh.input().trigger(&"ui_back"):
		return null
	await sh.frames(2)
	return pause_menu()


func wait_until(cond: Callable, max_ms: int = WAIT_MAX_MS) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > max_ms:
			return false
		await suite.get_tree().process_frame
	return true


func wait_state(state: ExecutionController.State, max_ms: int = WAIT_MAX_MS) -> bool:
	return await wait_until(func() -> bool: return controller() != null and controller().get_state() == state, max_ms)


func wait_end(max_ms: int = WAIT_MAX_MS) -> bool:
	return await wait_until(func() -> bool: return controller() == null or END_STATES.has(controller().get_state()), max_ms)


## 보코가 걷는 중(명령 표현 대기 + 리그가 처음 자리에서 조금이라도 움직임)
func wait_walking(max_ms: int = WAIT_MAX_MS) -> bool:
	var p: BoardPresenter = presenter()
	var start: Vector3 = p.get_actor_view().position
	return await wait_until(func() -> bool:
		return controller().get_state() == ExecutionController.State.WAITING_PRESENTATION \
				and p.get_actor_view().position.distance_to(start) > 0.05, max_ms)


## 퍼즐 실행 중 ENDING 진입 순간을 잡는 기록기: 컨트롤러 state_changed에서 ENDING이면 그 자리에서(같은 호출) on_ending을 부른다
func on_ending(callback: Callable) -> void:
	var c: ExecutionController = controller()
	c.state_changed.connect(func(st: ExecutionController.State) -> void:
		if st == ExecutionController.State.ENDING:
			callback.call())


func close() -> void:
	if sh != null:
		await sh.close()


func _on_transition_finished(route: Route, _gen: int) -> void:
	transitions.append({"kind": Route.kind_name(route.kind), "world_id": String(route.world_id), "ok": true, "code": ""})


func _on_transition_failed(route: Route, _gen: int, error: BokoError) -> void:
	transitions.append({"kind": Route.kind_name(route.kind), "world_id": String(route.world_id), "ok": false,
			"code": String(error.code) if error != null else ""})
