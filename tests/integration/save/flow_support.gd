extends RefCounted
## [테스트 도우미 — class_name 없음, preload] 화면 없이 서비스만으로 부팅·흐름을 도는 도우미(P1 변형 실행에서 시작 — D-045. P4-I2부터 IT-SL-01·02
##   원형의 첫 실행도 이것으로 — 실제 W1).
## - boot(s): App.boot의 화면 밖 단계(§6.1)를 같은 순서로 — Core 카탈로그 → 설정 load_or_default·apply_all → 모듈 discover_all →
##   저장 load_or_create. (셸 부팅 자체는 tests/integration/app/shell_fixture.gd가 실제 App.boot로 시험한다.)
## - 흐름: 화면 없이 도는 시험이라(실제 HUB·WORLD_MAP·PUZZLE 화면 경로는 tests/support/p4_shell.gd 셸 시험이 본다)
##   이 도우미가 **SceneManager 자리에서** GameManager.on_route_finished(route)를 부른다(공개 API — §5.14.2 "SceneManager가 부른다").
##   그래서 GameManager·StageManager·SaveManager의 흐름·저장 경로(GM-1·GM-4·GM-5·T3·T5~T7·T11·T16)는 제품 코드 그대로 돈다.
## 고정 견본 모듈 = tests/fixtures/modules/valid(alpha_world·beta_world — P1-D) — 기본. extra에 module_sources를 주면 그것(P4-I2: 실제 W1 = W1_ROOT).
## (P4-I2 — 더하기만) 실제 W1 진행 도우미: reference_program(★ 기준 해답) · play(지금 세션을 편집 연산으로 바꿔 제품 InstantPresenter로 끝까지 실행 —
##   평가 사슬 run_concluded → StageManager → StageOutcomeService가 그대로 돈다). tests/integration/stage/test_stage_mission_flow.gd `_play`와 같은 길.

const FIXTURE_MODULES: String = "res://tests/fixtures/modules/valid"
const W1_ROOT: String = "res://modules"
const DRAFT: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 3, "variables": [], "functions": [],
		"main": [{"node_id": 1, "block": "move_forward"}, {"node_id": 2, "block": "turn_right"}]}

var game: GameManager = null
var routes: Array[Route] = []


static func services_for(root: String, clock: FakeClock, mem_log: MemoryLogSink, extra: Dictionary = {}) -> AppServices:
	var o: Dictionary = extra.duplicate()
	o["config"] = TestServices.default_config(root)
	o["clock"] = clock
	o["save_storage"] = FileSaveStorage.new(root, clock.sleep_ms)
	if not o.has("module_sources"):
		o["module_sources"] = [ResModuleSource.new(FIXTURE_MODULES)]
	o["real_catalogs"] = true
	o["log"] = mem_log
	if not o.has("platform"):
		var p := FakePlatform.new()
		p.preferred_locale = "ko"
		o["platform"] = p
	return TestServices.build(o)


## §6.1 화면 밖 단계(같은 순서)
static func boot(s: AppServices) -> SaveLoadResult:
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.settings.apply_all()
	s.modules.discover_all()
	return s.save.load_or_create()


## SceneManager 자리: 요청된 Route를 곧바로 "전환 끝"으로 보고한다(메서드 Callable 구독).
func attach(p_game: GameManager) -> void:
	game = p_game
	game.route_requested.connect(_on_route_requested)


func _on_route_requested(route: Route) -> void:
	routes.append(route)
	game.on_route_finished(route)


static func dispose(s: AppServices) -> void:
	s.dispose()
	if s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()
	TranslationServer.set_locale("ko")


## 스테이지의 기준 해답 프로그램(expect.success ∧ stars — 없으면 {})
static func reference_program(worlds: WorldRegistry, stage_id: StringName, stars: int = 3) -> Dictionary:
	var st: StageDefinition = worlds.get_stage(stage_id) if worlds != null else null
	if st == null:
		return {}
	for sol: Dictionary in st.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(e.get("success", false)) and int(e.get("stars", 0)) == stars:
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	return {}


## 지금 세션의 편집 원본을 program으로(편집 연산 — 편집기와 같은 길) → 제품 InstantPresenter로 끝까지 실행. 끝 보고서(끝나지 않으면 null).
## 편집 연산이 거부되거나 검증 오류면 null
static func play(session: StageSession, program: Dictionary) -> RunReport:
	if session == null:
		return null
	var pm: ProgramModel = session.get_program()
	var src: Result = ProgramModel.from_dict(program)
	if not src.ok:
		return null
	var ids: Array[String] = []
	for n: ProgramNode in pm.get_main():
		ids.append(n.node_id)
	for id: String in ids:
		if not pm.apply(EditOp.remove_node(id)).ok:
			return null
	var main: Array[ProgramNode] = (src.value as ProgramModel).get_main()
	for i: int in range(main.size()):
		var at := SlotAddress.new()
		at.slot = &"main"
		at.index = i
		if not pm.apply(EditOp.insert_node(main[i].to_dict(), at)).ok:
			return null
	var c: ExecutionController = session.bind_presenter(InstantPresenter.new())
	if c == null or ProgramValidator.has_errors(session.prepare()):
		return null
	c.run()
	for i: int in range(1000):
		var st: ExecutionController.State = c.get_state()
		if st == ExecutionController.State.SUCCEEDED or st == ExecutionController.State.FAILED or st == ExecutionController.State.STOPPED:
			return c.get_last_report()
		c.tick(0.016)
	return null
