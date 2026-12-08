extends RefCounted
## [테스트 도우미 — class_name 없음, preload] P3-G 퍼즐 엔진 리그(IT-CE·LK-T06 공용). 제품 코드 그대로 조립한다:
##   서비스 = TestServices(제품 CompositionRoot — real_catalogs: 실제 core/data(blocks·mechanics·asset_keys)·카탈로그, real_assets: 제품
##   ResourceManager → RigFactory가 실제 ProceduralBokoRig를 만든다) + FakeClock(시간원 — LIM-T0) + MemoryLogSink(ERROR 세기).
##   세션 = ① 모듈 경로(StageManager.open_stage — 공개 API: 견본 모듈 engine_lab, 또는 (P4-I2) 실제 W1 res://modules — IT-CE-01·15 원형) 또는
##   ② 시험 보드(BoardFixtures 스테이지 → StageManager가 하는 것과 같은 조립: BoardSimulation.from_stage + StageSession + attach_engine).
##   모듈 경로의 세션에는 StageManager 평가 사슬(StageOutcomeService → ProgressionService · MissionService · 저장)이 그대로 붙는다 — 성공하면
##   다음 스테이지가 열린다(stage_list 순서 해금).
##   퍼즐 = 실제 puzzle_stage.tscn을 SubViewport(own_world_3d — 화면의 BoardViewport와 같은 꼴) 안에 setup(services, {session, rig?}) → add_child.
##   PuzzleStage가 session.bind_presenter(BoardPresenterAdapter)로 컨트롤러를 만든다(제품 경로).
## 프레임 = 결정적 진행(트리 프레임을 기다리지 않는다): frame(ms)마다 FakeClock.advance(ms) → BoardPresenter.advance(ms 초 — Tween.custom_step,
##   속도 배율은 Tween이 적용) → controller.tick. (TEST_PLAN §3.4의 "씬 러너 simulate_frames" 대신 — 실시간 프레임 대기 없이 같은 Tween·tick 경로,
##   메모 N-G10.) 그동안 PuzzleStage._process는 불리지 않는다(트리 프레임을 기다리지 않으므로 — tick은 여기 한 곳).
## (P3-H 단계 4 — 더하기만) **퍼즐 화면 조립** mount_screen(): 실제 coding_editor 화면(CodingEditorScreen)을 세우고 그 3D 호스트(BoardViewport)
##   안에 PuzzleStage — SceneManager S5와 같은 순서(화면 setup → 트리 → PuzzleStage setup → 호스트에 add_child). 화면은 호스트에 들어온
##   PuzzleStage의 컨트롤러로 스스로 연결한다(조립). **흐름** enter_flow(): 시험 씬 → T7(C-4) — SceneManager 자리 대역(route_requested →
##   on_route_finished, flow_support와 같은 방식)으로 GameManager를 PUZZLE에 둔다(일시정지 메뉴 T14가 PUZZLE에서만 열린다).
##   frame()은 GameManager PAUSED(일시정지 메뉴)이면 트리 일시정지처럼 시계만 흐른다(PAUSABLE 퍼즐 노드·트윈·tick 멈춤 — Main이 트리에
##   적용하는 것과 같은 결과, ARCHITECTURE §7.1).
## (P3-J 단계 6) 화면 프레임 = screen.step_run_view(ms) — 화면 표시 시계(강조 최소 표시 250 ms ÷ 배속 — UI_UX_SPEC §6.2)도 같은 ms만큼 흐른다.

const PUZZLE_SCENE: String = "res://presentation/puzzle/puzzle_stage.tscn"
const SCREEN_SCENE: String = "res://presentation/editor/coding_editor_screen.tscn"
const TEST_SCENE: String = "res://presentation/app/debug/test_scene.tscn"
const FIXTURE_ROOT: String = "res://tests/fixtures/modules/p3_engine"
## (P4-I2) 실제 W1 모듈 루트(adventure_island) — IT-CE-01·15 원형 입력
const W1_ROOT: String = "res://modules"
const END_STATES: Array[ExecutionController.State] = [ExecutionController.State.SUCCEEDED, ExecutionController.State.FAILED,
		ExecutionController.State.STOPPED, ExecutionController.State.EXPLORED, ExecutionController.State.CLOSED]

var services: AppServices = null
var clock: FakeClock = null
var log_sink: MemoryLogSink = null
var session: StageSession = null
var stage_node: PuzzleStage = null
var viewport: SubViewport = null
var screen: CodingEditorScreen = null       # mount_screen()(P3-H)
var routes: Array[Route] = []               # enter_flow()의 Route 기록
var _parent: Node = null


## parent = 시험 suite(Node) — SubViewport를 붙일 곳. fixture_modules = true면 module_root(기본 견본 모듈 engine_lab, W1_ROOT = 실제 W1)를
## 등록해 부팅한다
func _init(parent: Node, fixture_modules: bool = false, module_root: String = FIXTURE_ROOT) -> void:
	_parent = parent
	clock = FakeClock.new()
	log_sink = MemoryLogSink.new()
	var o: Dictionary = {"real_catalogs": true, "real_assets": true, "clock": clock, "log": log_sink}
	if fixture_modules:
		o["module_sources"] = [ResModuleSource.new(module_root)]
	services = TestServices.build(o)
	services.localization.load_core_catalogs()
	services.settings.load_or_default()
	if fixture_modules:
		services.modules.discover_all()
	services.save.load_or_create()


## 모듈 스테이지(견본 또는 실제 W1)를 StageManager로 연다(공개 API — open_stage가 잠금 확인·BoardSimulation.from_stage·attach_engine을 한다).
## 잠겼으면(stage_locked) null
func open_fixture_stage(stage_id: StringName, program: Dictionary = {}) -> StageSession:
	var r: Result = services.stage_manager.open_stage(stage_id)
	if not r.ok:
		return null
	session = r.value
	if not program.is_empty():
		_set_program(program)
	return session


## 시험 보드 스테이지(BoardFixtures) → StageManager.open_stage와 같은 조립(월드 = BoardSimulation.from_stage, attach_engine)
func session_for(stage: StageDefinition, program: Dictionary) -> StageSession:
	var wr: Result = BoardSimulation.from_stage(stage, services.mechanics)
	if not wr.ok:
		return null
	var pr: Result = ProgramModel.from_dict(program)
	if not pr.ok:
		return null
	session = StageSession.new(stage, StringName(String(stage.stage_id).get_slice(".", 0)), pr.value, wr.value, AttemptInfo.new(), 1)
	session.attach_engine(services.blocks, services.mechanics, services.clock, services.logger)
	return session


## 실제 PuzzleStage를 SubViewport(own_world_3d) 안에 세운다. rig를 주면 args.rig(시험 리그), 아니면 RigFactory(core.rig.boko — 실제 절차 리그)
func mount(rig: CharacterRig = null) -> PuzzleStage:
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.size = Vector2i(320, 240)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_parent.add_child(viewport)
	var packed: PackedScene = load(PUZZLE_SCENE) as PackedScene
	stage_node = packed.instantiate() as PuzzleStage
	var args: Dictionary = {"session": session}
	if rig != null:
		args["rig"] = rig
	stage_node.setup(services, args)
	viewport.add_child(stage_node)
	return stage_node


## 시험 씬 → T7(C-4) — SceneManager 자리 대역으로 흐름 = PUZZLE. 세션 = StageManager.open_stage(공개 경로 — 견본 모듈이 필요)
func enter_flow(stage_id: StringName, program: Dictionary = {}) -> StageSession:
	if not services.game.route_requested.is_connected(_on_route_requested):
		services.game.route_requested.connect(_on_route_requested)
	services.game.start()
	if not services.game.open_test_scene(TEST_SCENE).ok:
		return null
	var r: Result = services.game.enter_stage(stage_id)
	if not r.ok:
		return null
	session = services.stage_manager.get_session()
	if not program.is_empty():
		_set_program(program)
	return session


func _on_route_requested(route: Route) -> void:
	routes.append(route)
	services.game.on_route_finished(route)


## 실제 퍼즐 화면 + 그 3D 호스트 안 PuzzleStage(SceneManager S5 순서). size = 화면 논리 크기(1280×720 = Compact — headless 창 안)
## (P4-FP RB-03 — Q-R1 되돌림, Queen D-086) 안내(새 블록 카드·튜토리얼·한 단계 첫 말풍선)는 본 기록만으로 뜬다 — 이 하네스의 시험은 "그 블록·안내를
## 이미 본 아이"라 화면을 붙이기 전에 제품이 안내를 닫을 때 남기는 같은 기록(ProgressionService.mark_seen)을 남긴다(안내 자체는 P4 코치 시험이 본다)
func mount_screen(rig: CharacterRig = null, size: Vector2 = Vector2(1280.0, 720.0)) -> CodingEditorScreen:
	_mark_guides_seen()
	screen = (load(SCREEN_SCENE) as PackedScene).instantiate() as CodingEditorScreen
	screen.setup(services, {"session": session})
	_parent.add_child(screen)
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	screen.position = Vector2.ZERO
	screen.size = size
	stage_node = (load(PUZZLE_SCENE) as PackedScene).instantiate() as PuzzleStage
	var args: Dictionary = {"session": session}
	if rig != null:
		args["rig"] = rig
	stage_node.setup(services, args)
	viewport = screen.get_3d_host()
	viewport.add_child(stage_node)
	stage_node.get_camera_rig().skip_intro()
	return screen


func controller() -> ExecutionController:
	return session.get_controller() if session != null else null


func presenter() -> BoardPresenter:
	return stage_node.get_presenter() if is_instance_valid(stage_node) else null


## 프레임 1개: 시계 → 트윈 → tick(같은 경과). 일시정지 메뉴(GameManager PAUSED) 동안은 트리 일시정지처럼 시계만(PAUSABLE 노드 멈춤)
func frame(ms: int = 33) -> void:
	clock.advance(ms)
	if services != null and services.game != null and services.game.has_overlay(GameState.Overlay.PAUSED):
		return
	var p: BoardPresenter = presenter()
	if p != null:
		p.advance(float(ms) / 1000.0)
	var c: ExecutionController = controller()
	if c != null:
		c.tick(float(ms) / 1000.0)
	if screen != null and is_instance_valid(screen):
		screen.step_run_view(float(ms) / 1000.0)           # 화면의 프레임 반영(_process 몫 — 트리 프레임을 기다리지 않으므로). 표시 시계도 ms만큼(P3-J)


## 끝 상태(SUCCEEDED·FAILED·STOPPED·EXPLORED·CLOSED)까지 프레임 진행. 돌려주는 값 = 쓴 프레임 수(guard 넘으면 −1)
func run_to_end(ms: int = 33, guard: int = 20000) -> int:
	for i: int in range(guard):
		if END_STATES.has(controller().get_state()):
			return i
		frame(ms)
	return -1


## prepare(세션 값) → run. 검증 오류면 false
func start(speed: float = 3.0) -> bool:
	var c: ExecutionController = controller()
	c.set_speed(speed)
	var issues: Array[ValidationIssue] = session.prepare()
	if ProgramValidator.has_errors(issues):
		return false
	c.run()
	return c.get_state() != ExecutionController.State.IDLE


## ActorView의 칸(위치 ÷ CELL_SIZE 반올림)과 방향(yaw → N/E/S/W)
func actor_cell() -> Vector2i:
	var pos: Vector3 = presenter().get_actor_view().position
	return Vector2i(roundi(pos.x / BoardView.CELL_SIZE), roundi(pos.z / BoardView.CELL_SIZE))


func actor_facing() -> String:
	var yaw: float = presenter().get_actor_view().get_yaw()
	for f: String in ["N", "E", "S", "W"]:
		if absf(wrapf(yaw - ActorView.facing_yaw(f), -PI, PI)) < 0.01:
			return f
	return "?"


## 퍼즐 노드·뷰포트만 내린다(세션은 그대로 — 다음 스테이지를 같은 서비스로)
func unmount() -> void:
	if screen != null and is_instance_valid(screen):
		screen.teardown()
		screen.get_parent().remove_child(screen)
		screen.free()                                      # 호스트(BoardViewport)·PuzzleStage도 함께
	elif is_instance_valid(viewport):
		viewport.get_parent().remove_child(viewport)
		viewport.free()
	screen = null
	stage_node = null
	viewport = null


## 해제: (세션이 열려 있으면 StageManager가 닫는다 · 직접 만든 세션이면 컨트롤러 close) → 퍼즐 노드·뷰포트 → 서비스
func dispose() -> void:
	if services != null and services.stage_manager.get_session() != null:
		services.stage_manager.close_stage(&"leave")
	elif session != null and session.get_controller() != null:
		session.get_controller().close()
	unmount()
	session = null                                         # 시험 람다가 이 도우미를 붙잡아도 엔진 객체와 순환이 남지 않게
	if services != null:
		services.dispose()
		if services.translation is GodotTranslationAdapter:
			(services.translation as GodotTranslationAdapter).clear()
		TranslationServer.set_locale("ko")
	services = null


## (P3-H) 편집 원본을 이 프로그램으로(편집 연산 — 공개 길)
func set_program(program: Dictionary) -> void:
	_set_program(program)


func _set_program(program: Dictionary) -> void:
	var pm: ProgramModel = session.get_program()
	var pr: Result = ProgramModel.from_dict(program)
	if not pr.ok:
		return
	# 편집 원본을 바꾸는 공개 길은 편집 연산뿐이다 — 기준 해답은 main 문장들을 InsertNode로 넣는다(되돌리기 기록 포함)
	var src: ProgramModel = pr.value
	if JSON.stringify(pm.to_dict().get("main", [])) == JSON.stringify(src.to_dict().get("main", [])):
		return                                             # 같은 스테이지를 다시 열어 초안(= 이 해답)이 복원됨
	for old: ProgramNode in pm.get_main():                 # 다른 초안이 복원됐으면 비운다
		pm.apply(EditOp.remove_node(old.node_id))
	var i: int = 0
	for n: ProgramNode in src.get_main():
		var at := SlotAddress.new()
		at.parent_id = ""
		at.slot = &"main"
		at.index = i
		pm.apply(EditOp.insert_node(n.to_dict(), at))
		i += 1


func _mark_guides_seen() -> void:
	if services == null or services.progression == null or session == null or session.stage == null:
		return
	var pal: PaletteSpec = session.get_palette()
	if pal != null:
		for b: StringName in pal.blocks:
			services.progression.mark_seen(&"block", b)
	services.progression.mark_seen(&"tip", TutorialDirector.seen_id(session.stage.stage_id))
	services.progression.mark_seen(&"tip", CodingEditorScreen.STEP_TIP_ID)
