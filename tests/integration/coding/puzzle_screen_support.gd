extends RefCounted
## [테스트 도우미 — class_name 없음, preload] P3-H 조립 시험(ES-T·VR-4·UX-A09)의 **실제 셸 퍼즐 화면**. 제품 길 그대로:
##   셸(ShellFixture — main.tscn + App.boot, 실제 SceneManager·UIManager·InputManager·Main의 트리 일시정지) + 견본 모듈 engine_lab(P3-G) →
##   시험 씬 → GameManager.enter_stage(T7 — C-4) → SceneManager PUZZLE(S3 puzzle_stage.tscn → S5 coding_editor 화면 + 3D 호스트 안 PuzzleStage,
##   실제 절차 보코 리그 core.rig.boko) → 화면이 PuzzleStage의 컨트롤러로 스스로 연결(P3-H 조립).
## 프레임 = 실제 트리 프레임(트윈은 실시간으로 흐른다 — 결과는 이산 시뮬레이션이라 같다). 기다림 상한은 벽시계(WAIT_MAX_MS — Q-D4).
## 시계 = TestServices FakeClock(advance로만) — 시험이 필요할 때 tick_clock(ms)로 흘린다.

const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const FIXTURE_ROOT: String = "res://tests/fixtures/modules/p3_engine"
const WAIT_MAX_MS: int = 20000
const END_STATES: Array[ExecutionController.State] = [ExecutionController.State.SUCCEEDED, ExecutionController.State.FAILED,
		ExecutionController.State.STOPPED, ExecutionController.State.EXPLORED, ExecutionController.State.CLOSED]
## engine_lab.s01(5×2 — 높이 1 칸을 점프로 넘어 깃발) 3별 기준 해답
const S01_SOLUTION: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 5, "variables": [], "functions": [],
		"main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}}, {"node_id": "n2", "block_id": "jump"},
				{"node_id": "n3", "block_id": "jump"}, {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}}]}
## engine_lab.s01에서 높은 칸에 두 번 막혀(비종료 경고 "앗!") 목표 미달로 끝나는 프로그램(종료 실패 — 실패 패널)
const S01_BLOCKED: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 2, "variables": [], "functions": [],
		"main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 3}}]}

var suite: Node = null
var sh: ShellFixture = null
var screen: CodingEditorScreen = null


## 셸 + 견본 모듈. overrides = ShellFixture/TestServices 키(module_sources는 이 도우미가 넣는다)
func open(p_suite: Node, overrides: Dictionary = {}) -> void:
	suite = p_suite
	sh = ShellFixture.new()
	var o: Dictionary = overrides.duplicate()
	o["module_sources"] = [ResModuleSource.new(FIXTURE_ROOT)]
	await sh.open(suite, o)


## 시험 씬 → T7 → 퍼즐 화면(실제 SceneManager PUZZLE 경로). program이 있으면 편집 원본에 넣는다(편집 연산 — 공개 길). 성공 = true.
## (P4-FP RB-03 — Q-R1 되돌림, Queen D-086) 안내(새 블록 카드·튜토리얼·한 단계 첫 말풍선)는 본 기록만으로 뜬다 — 이 도우미의 ES 시험은 "그 블록·안내를
## 이미 본 아이"라 들어가기 전에 제품이 안내를 닫을 때 남기는 같은 기록을 남긴다(mark_guides_seen). 안내 자체는 tests/integration/ui의 P4 코치 시험이 본다
func enter(stage_id: StringName, program: Dictionary = {}) -> bool:
	mark_guides_seen(sh, stage_id)
	var game: GameManager = sh.services.game
	if not game.open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await sh.idle()
	if not game.enter_stage(stage_id).ok:
		return false
	await sh.idle()
	screen = sh.ui().get_top_screen() as CodingEditorScreen
	if screen == null or stage() == null:
		return false
	stage().get_camera_rig().skip_intro()
	if not program.is_empty():
		set_program(session(), program)
	await sh.frames(2)
	return true


func services() -> AppServices:
	return sh.services


## 그 스테이지의 안내를 이미 본 아이: 팔레트 블록 전부 · "tutorial:<stage_id>" · 한 단계 첫 말풍선(ProgressionService.mark_seen — 저장 ui_state)
static func mark_guides_seen(shell: ShellFixture, stage_id: StringName) -> void:
	var prog: ProgressionService = shell.services.progression
	var st: StageDefinition = shell.services.worlds.get_stage(stage_id) if shell.services.worlds != null else null
	if st != null:
		var pal: Result = PaletteSpec.from_dict(st.palette)
		if pal.ok:
			for b: StringName in (pal.value as PaletteSpec).blocks:
				prog.mark_seen(&"block", b)
	prog.mark_seen(&"tip", TutorialDirector.seen_id(stage_id))
	prog.mark_seen(&"tip", CodingEditorScreen.STEP_TIP_ID)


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


## 실행 속도(설정 gameplay.execution_speed — PuzzleStage가 controller.set_speed로 옮긴다, 다음 표현부터 — LIM-T5)
func set_speed(multiplier: float) -> void:
	sh.services.settings.set_value(&"gameplay", &"execution_speed", multiplier)


## 편집 원본을 이 프로그램으로 — 편집 연산(EditOp.insert_node, 되돌리기 기록 포함). 화면의 편집기도 같은 연산을 쓴다
static func set_program(s: StageSession, program: Dictionary) -> void:
	var pm: ProgramModel = s.get_program()
	var src: ProgramModel = ProgramModel.from_dict(program).value
	for old: ProgramNode in pm.get_main():
		pm.apply(EditOp.remove_node(old.node_id))
	var i: int = 0
	for n: ProgramNode in src.get_main():
		var at := SlotAddress.new()
		at.parent_id = ""
		at.slot = &"main"
		at.index = i
		pm.apply(EditOp.insert_node(n.to_dict(), at))
		i += 1


## 제어 바 단추 누르기(버튼 pressed — 화면의 의도 길: 제어 바 → 화면 → prepare → 컨트롤러)
func press_run() -> void:
	screen.control_bar.run_button.pressed.emit()


func press_step() -> void:
	screen.control_bar.step_button.pressed.emit()


## 조건이 참이 될 때까지 실제 프레임(벽시계 상한). 시간이 넘으면 false
func wait_until(cond: Callable, max_ms: int = WAIT_MAX_MS) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > max_ms:
			return false
		await suite.get_tree().process_frame
	return true


func wait_end(max_ms: int = WAIT_MAX_MS) -> bool:
	return await wait_until(func() -> bool: return controller() == null or END_STATES.has(controller().get_state()), max_ms)


## 보코가 걷는 중(명령 표현 대기 + 리그가 처음 자리에서 조금이라도 움직임)
func wait_walking(max_ms: int = WAIT_MAX_MS) -> bool:
	var p: BoardPresenter = presenter()
	var start: Vector3 = p.get_actor_view().position
	return await wait_until(func() -> bool:
		return controller().get_state() == ExecutionController.State.WAITING_PRESENTATION \
				and p.get_actor_view().position.distance_to(start) > 0.05, max_ms)


## 같은 스테이지·지금 편집 원본을 화면 없이(HeadlessRunner — 제품 코드) — "같은 결과"의 기준
func reference_run() -> RunReport:
	var s: StageSession = session()
	var runner := HeadlessRunner.new(sh.services.blocks, sh.services.mechanics)
	return runner.run(s.stage, s.get_program().duplicate_deep(), s.get_limits())


## 실행 결과 서명: 끝 방식 · 실패 코드 · 명령 수 · 명령마다 결과(문장·단위·ok/blocked/failed) · 끝 스냅숏
static func signature(report: RunReport) -> Dictionary:
	if report == null:
		return {}
	var outcomes: Array = []
	for e: TraceEntry in report.trace:
		if e.kind == &"command":
			outcomes.append([e.statement_id, e.unit_index, String(e.outcome)])
	return {
		"ended_by": String(report.ended_by), "failure": String(report.failure.code) if report.failure != null else "",
		"commands": report.commands_executed, "outcomes": outcomes,
		"final": report.final_snapshot.to_dict() if report.final_snapshot != null else {},
	}


## 화면의 보코가 시뮬레이션 스냅숏 자리·방향에 있는가(보드 = 시뮬레이션). 어긋남 = 문제 줄
func board_matches_simulation() -> Array:
	var out: Array = []
	var snap: BoardSnapshot = session().get_world().snapshot()
	var actor: ActorView = presenter().get_actor_view()
	var cell: Vector2i = EntityView.cell_of(snap.actor.get("cell", Vector2i.ZERO))
	var want: Vector3 = BoardView.cell_to_local(cell, int(snap.actor.get("h", 0)))
	if actor.position.distance_to(want) > 0.01:
		out.append("actor at %s but the simulation says %s (cell %s)" % [actor.position, want, cell])
	var yaw: float = ActorView.facing_yaw(String(snap.actor.get("facing", "N")))
	if absf(wrapf(actor.get_yaw() - yaw, -PI, PI)) > 0.01:
		out.append("actor faces yaw %.2f but the simulation says %s" % [actor.get_yaw(), snap.actor.get("facing", "")])
	return out


## 그 아래 첫 문장 라벨(LocText)의 키("" = 없음) — 말풍선·패널이 어떤 문장을 보이는지
static func first_key(root: Node) -> String:
	for c: Node in root.find_children("*", "Label", true, false):
		if c is LocText and not (c as LocText).get_key().is_empty():
			return (c as LocText).get_key()
	return ""


func close() -> void:
	if sh != null:
		await sh.close()
